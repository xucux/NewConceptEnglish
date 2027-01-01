"""DeepSeek 词表生成 provider：候选集闭集约束 + 严格校验 + 重试 + 缓存 + 失败回退离线选词。"""

from __future__ import annotations

import hashlib
import json
import time
from dataclasses import dataclass
from datetime import datetime, timezone
from pathlib import Path
from typing import Any, Callable

from .ecdict import CONTENT_POS, POS_NAMES, is_valid_phonetic
from .llm_client import LlmClient, LlmError, extract_json
from .word_candidates import Candidate, tokenize_sentence
from .word_offline import _exam_tags, _forms_for, select_offline_words
from .word_validate import CEFR_LEVELS, validate_lesson_words

PROMPT_VERSION = "word-llm-v1"
TARGET_LLM_WORDS = {1: 10, 2: 10, 3: 12, 4: 12}
MAX_LLM_WORDS = 15
MAX_CANDIDATES_IN_PROMPT = 120
MAX_RETRIES = 2
LLM_MAX_TOKENS = 2200

SYSTEM_PROMPT = """你是一名资深英语教材编辑，负责为新概念英语各课挑选应掌握的核心词汇。
必须严格遵守：
1. 只能从用户给出的候选词列表（candidates）中挑选，输出的 lemma 必须与候选词列表中的 lemma 完全一致，不得新增候选之外的词。
2. 每课挑选 5–12 个词（候选不足则尽量多选）；优先本课语境下真正值得学习的实词（名词/动词/形容词/副词），跳过已在前面课次反复学过的过于基础的词。
3. meaningCn 为结合本课语境的简明中文释义，2–30 个汉字，不含英文整句；多个义项用中文分号“；”分隔，最多 2 个。
4. pos 只能是 n./v./adj./adv. 之一；cefr 只能是 A1/A2/B1/B2/C1/C2 之一。
5. tags 为 1–3 个中文短标签（如 "核心词"、"高频词"、"易错词"、"熟词僻义"）。
6. exampleSeq 必须是给出的句子 seq 之一，且该句确实包含该词或其词形（优先直接引用课文原句）。
7. 只输出一个 JSON 对象，不要输出解释文字或 Markdown 代码块。
格式示例：
{"words":[{"lemma":"handbag","pos":"n.","meaningCn":"（女用）手提包","cefr":"A1","tags":["核心词","名词"],"exampleSeq":2}]}"""

_POS_ALIASES = {
    "n": "n.", "n.": "n.", "noun": "n.",
    "v": "v.", "v.": "v.", "vt": "v.", "vi": "v.", "verb": "v.",
    "adj": "adj.", "adj.": "adj.", "a": "adj.", "a.": "adj.", "adjective": "adj.",
    "adv": "adv.", "adv.": "adv.", "ad": "adv.", "ad.": "adv.", "adverb": "adv.",
}


def _iso_now() -> str:
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def _normalize_pos(value: Any) -> str:
    if not isinstance(value, str):
        return ""
    return _POS_ALIASES.get(value.strip().lower(), "")


def _sentence_by_seq(sentences: list[dict]) -> dict[int, dict]:
    return {int(s["seq"]): s for s in sentences if s.get("seq") is not None}


def _pick_example_seq(cand: Candidate, sentences_by_seq: dict[int, dict]) -> int:
    for occ in cand.occurrences:
        if occ.sentence_seq in sentences_by_seq:
            cn = str(sentences_by_seq[occ.sentence_seq].get("cn") or "")
            if any("\u4e00" <= ch <= "\u9fff" for ch in cn):
                return occ.sentence_seq
    for occ in cand.occurrences:
        if occ.sentence_seq in sentences_by_seq:
            return occ.sentence_seq
    return min(sentences_by_seq) if sentences_by_seq else 0


def build_messages(
    book_id: int,
    lesson_id: int,
    title: str,
    sentences: list[dict],
    candidates: list[Candidate],
) -> tuple[list[dict[str, str]], dict[str, Candidate], list[Candidate]]:
    """构造提示词；返回 (messages, candidate_map, 提示词中实际列出的候选)。"""
    target = TARGET_LLM_WORDS.get(book_id, 10)
    # 候选按出现次数 + 词典质量排序，最多列 120 个控制 token
    ranked = sorted(
        candidates,
        key=lambda c: (
            -c.count,
            0 if (c.entry.tags or c.entry.oxford or c.entry.collins) else 1,
            c.lemma,
        ),
    )[:MAX_CANDIDATES_IN_PROMPT]
    listed = [c for c in ranked if c.entry.pos in CONTENT_POS]
    if len(listed) < 5:
        listed = ranked
    candidate_map = {c.lemma: c for c in listed}

    sentence_lines = []
    for s in sentences:
        if s.get("kind") == "title":
            continue
        sentence_lines.append(f"{s.get('seq')}|{s.get('en') or ''}|{s.get('cn') or ''}")
    cand_lines = []
    for c in listed:
        e = c.entry
        cand_lines.append(
            f"{c.lemma}|{e.pos or '-'}|{e.meaning_cn or '-'}|{e.cefr}|{c.count}"
        )
    user_prompt = (
        f"册别：新概念英语第{book_id}册（bookId={book_id}）\n"
        f"课次：Lesson {lesson_id}《{title}》（lessonId={lesson_id}）\n"
        f"本课句子（seq|英文|中文）：\n" + "\n".join(sentence_lines) + "\n\n"
        f"候选词（lemma|词典词性|词典释义|CEFR|出现次数）：\n" + "\n".join(cand_lines) + "\n\n"
        f"请从以上候选词中挑选约 {target} 个（5–{min(12, MAX_LLM_WORDS)} 个）本课核心词汇，"
        "输出 JSON 对象 {\"words\": [...]}。"
    )
    messages = [
        {"role": "system", "content": SYSTEM_PROMPT},
        {"role": "user", "content": user_prompt},
    ]
    return messages, candidate_map, listed


def merge_llm_words(
    raw_words: Any,
    candidate_map: dict[str, Candidate],
    sentences: list[dict],
) -> tuple[list[dict], list[str]]:
    """把模型返回的 words 合并为 PackWord；返回 (words, errors)。errors 非空 → 触发重试。"""
    errors: list[str] = []
    if not isinstance(raw_words, list) or not raw_words:
        return [], ["输出缺少非空 words 数组"]
    if len(raw_words) > MAX_LLM_WORDS:
        errors.append(f"输出词数 {len(raw_words)} 超过上限 {MAX_LLM_WORDS}")

    sentences_by_seq = _sentence_by_seq(sentences)
    out: list[dict] = []
    seen: set[str] = set()
    for i, item in enumerate(raw_words):
        if not isinstance(item, dict):
            errors.append(f"#{i + 1} 不是对象")
            continue
        lemma = str(item.get("lemma") or item.get("word") or "").strip().lower()
        if not lemma:
            errors.append(f"#{i + 1} 缺少 lemma")
            continue
        if lemma in seen:
            errors.append(f"#{i + 1} lemma 重复：{lemma}")
            continue
        cand = candidate_map.get(lemma)
        if cand is None:
            errors.append(f"#{i + 1} {lemma} 不在候选集 C（只允许候选词）")
            continue
        seen.add(lemma)
        base = cand.entry

        pos = _normalize_pos(item.get("pos"))
        if not pos:
            if base.pos in CONTENT_POS:
                pos = base.pos
            else:
                errors.append(f"#{i + 1} {lemma} pos 非法：{item.get('pos')!r}")
                continue

        meaning = item.get("meaningCn")
        if meaning is None:
            meaning = item.get("meaning")
        meaning = str(meaning).strip() if isinstance(meaning, (str, int, float)) else ""

        cefr_raw = str(item.get("cefr") or "").strip().upper()
        cefr = cefr_raw if cefr_raw in CEFR_LEVELS else base.cefr
        if cefr_raw and cefr_raw not in CEFR_LEVELS:
            errors.append(f"#{i + 1} {lemma} cefr 非法：{item.get('cefr')!r}")

        # 标签：统一前置 [核心词, 词性名] + 模型给的 1–2 个短标签
        tags = ["核心词", POS_NAMES.get(pos, pos)]
        raw_tags = item.get("tags")
        if isinstance(raw_tags, list):
            for t in raw_tags:
                if isinstance(t, str):
                    t = t.strip()
                    if t and len(t) <= 8 and t not in tags and len(tags) < 4:
                        tags.append(t)

        # 音标：模型给的合法则采用，否则回填 ECDICT
        uk = item.get("phoneticUk")
        us = item.get("phoneticUs")
        uk = uk.strip() if isinstance(uk, str) and is_valid_phonetic(uk.strip()) else base.phonetic
        us = us.strip() if isinstance(us, str) and is_valid_phonetic(us.strip()) else base.phonetic

        # 例句：模型给的 seq 有效且该句含该词/词形则采用，否则修正为候选首现句
        seq_raw = item.get("exampleSeq")
        if seq_raw is None:
            seq_raw = item.get("exampleRefSeq")
        seq: int | None = None
        if isinstance(seq_raw, int) and not isinstance(seq_raw, bool) and seq_raw in sentences_by_seq:
            ex_tokens = set(tokenize_sentence(str(sentences_by_seq[seq_raw].get("en") or "")))
            keys = {lemma, *cand.surfaces, *_forms_for(cand)}
            if keys & ex_tokens:
                seq = seq_raw
        if seq is None:
            seq = _pick_example_seq(cand, sentences_by_seq)
        example = sentences_by_seq.get(seq, {})

        out.append(
            {
                "word": lemma,
                "lemma": lemma,
                "pos": pos,
                "phoneticUk": uk or "",
                "phoneticUs": us or "",
                "meaningCn": meaning,
                "cefr": cefr,
                "tags": tags,
                "forms": _forms_for(cand),
                "exampleEn": str(example.get("en") or ""),
                "exampleCn": str(example.get("cn") or ""),
                "exampleRefSeq": seq,
            }
        )
    errors.extend(validate_lesson_words(out, sentences))
    return out, errors


@dataclass
class LlmLessonMeta:
    source: str  # llm | llm-cache | fallback-offline
    calls: int = 0
    retries: int = 0
    cache_hit: bool = False
    prompt_tokens: int = 0
    completion_tokens: int = 0
    total_tokens: int = 0
    errors: list[str] | None = None


class LlmWordProvider:
    def __init__(
        self,
        client: LlmClient,
        *,
        cache_dir: Path | None = None,
        refresh: bool = False,
        max_retries: int = MAX_RETRIES,
        sleep: Callable[[float], None] = time.sleep,
    ):
        self.client = client
        self.cache_dir = cache_dir
        self.refresh = refresh
        self.max_retries = max_retries
        self._sleep = sleep

    @property
    def model(self) -> str:
        return self.client.config.model

    def _cache_path(self, book_id: int, lesson_id: int) -> Path | None:
        if self.cache_dir is None:
            return None
        return self.cache_dir / f"NCE{book_id}" / f"L{lesson_id:03d}.json"

    def _load_cache(self, path: Path | None, key: str) -> list[dict] | None:
        if path is None or self.refresh or not path.exists():
            return None
        try:
            data = json.loads(path.read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError):
            return None
        if data.get("key") != key or not isinstance(data.get("words"), list):
            return None
        return data["words"]

    def _save_cache(self, path: Path | None, key: str, book_id: int, lesson_id: int, words: list[dict]) -> None:
        if path is None:
            return
        path.parent.mkdir(parents=True, exist_ok=True)
        payload = {
            "key": key,
            "model": self.model,
            "promptVersion": PROMPT_VERSION,
            "bookId": book_id,
            "lessonId": lesson_id,
            "generatedAt": _iso_now(),
            "words": words,
        }
        path.write_text(json.dumps(payload, ensure_ascii=False, indent=2), encoding="utf-8")

    def generate_lesson(
        self,
        *,
        book_id: int,
        lesson_id: int,
        title: str,
        sentences: list[dict],
        candidates: list[Candidate],
        used_lemmas: set[str] | None = None,
    ) -> tuple[list[dict], LlmLessonMeta]:
        messages, candidate_map, listed = build_messages(
            book_id, lesson_id, title, sentences, candidates
        )
        if not listed:
            return [], LlmLessonMeta(source="fallback-offline", errors=["无候选词"])

        key = hashlib.sha256(
            json.dumps(
                {
                    "promptVersion": PROMPT_VERSION,
                    "model": self.model,
                    "messages": messages,
                },
                ensure_ascii=False,
                sort_keys=True,
            ).encode("utf-8")
        ).hexdigest()
        cache_path = self._cache_path(book_id, lesson_id)
        cached = self._load_cache(cache_path, key)
        if cached is not None:
            return cached, LlmLessonMeta(source="llm-cache", cache_hit=True)

        convo = list(messages)
        meta = LlmLessonMeta(source="llm")
        last_errors: list[str] = []
        for attempt in range(self.max_retries + 1):
            meta.calls += 1
            try:
                resp = self.client.chat(
                    convo,
                    max_tokens=LLM_MAX_TOKENS,
                    temperature=0.2,
                )
            except LlmError as exc:
                last_errors = [f"调用失败：{exc}"]
                if attempt < self.max_retries:
                    meta.retries += 1
                    self._sleep(min(8.0, 1.5 * (2**attempt)))
                    continue
                break

            usage = resp.usage
            meta.prompt_tokens += int(usage.get("prompt_tokens") or 0)
            meta.completion_tokens += int(usage.get("completion_tokens") or 0)
            meta.total_tokens += int(usage.get("total_tokens") or 0)

            try:
                data = extract_json(resp.content)
            except LlmError as exc:
                last_errors = [f"JSON 解析失败：{exc}"]
                data = None
            if isinstance(data, dict):
                raw_words = data.get("words")
            elif isinstance(data, list):
                raw_words = data
            else:
                raw_words = None

            if raw_words is not None:
                words, errors = merge_llm_words(raw_words, candidate_map, sentences)
                if not errors:
                    self._save_cache(cache_path, key, book_id, lesson_id, words)
                    meta.errors = []
                    return words, meta
                last_errors = errors
            elif data is not None:
                last_errors = ["输出缺少 words 字段"]

            if attempt < self.max_retries:
                meta.retries += 1
                convo = list(messages)
                if isinstance(resp.content, str) and resp.content.strip():
                    convo.append({"role": "assistant", "content": resp.content})
                convo.append(
                    {
                        "role": "user",
                        "content": (
                            "上一次输出未通过校验，错误如下：\n- "
                            + "\n- ".join(last_errors[:10])
                            + "\n请修正后重新只输出 JSON 对象 {\"words\": [...]}，"
                            "不要输出解释文字；lemma 必须来自候选词列表。"
                        ),
                    }
                )

        # 重试后仍失败：回退离线 ECDICT 选词（保证覆盖率），不写 LLM 缓存
        fallback = select_offline_words(candidates, book_id, used_lemmas=used_lemmas)
        meta.source = "fallback-offline"
        meta.errors = last_errors
        return fallback, meta

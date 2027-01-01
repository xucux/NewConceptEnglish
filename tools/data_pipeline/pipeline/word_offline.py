"""离线选词生成器：仅用 ECDICT + 候选集 C(lesson) 产出 PackWord 列表。

无 DeepSeek Key 时的兜底 provider（与 LLM provider 输出同一 PackWord schema）：
- 候选过滤：只保留实词词性（n./v./adj./adv.）、有中文释义、有合法音标、非停用词；
- 难度对齐：按册给出目标词频中心（NCE1 偏常见词 → NCE4 偏低频词），
  以 BNC/FRQ 词频排名的高斯距离打分，避免 NCE4 选出一堆极基础词；
- 去重：优先本册前面课次未选过的词；重复出现的词仍可入选但降权，并在合并阶段打 `recurring`；
- 例句：直接取课文原句（包含该词/词形的首句），保证 exampleEn 是课文句子子串；
- 释义为词典义（非语境义），CEFR 为启发式，音标 UK/US 共用（ECDICT 仅一套音标）；
  DeepSeek 模式下这些字段由模型输出覆盖。
"""

from __future__ import annotations

import math
from dataclasses import dataclass

from .ecdict import CONTENT_POS, EXAM_TAG_CN, POS_NAMES, DictEntry
from .word_candidates import Candidate

TARGET_WORDS = {1: 10, 2: 10, 3: 12, 4: 12}
MIN_WORDS = 3
MAX_WORDS = 15
RANK_CENTER = {1: 1400.0, 2: 2600.0, 3: 4500.0, 4: 7000.0}


@dataclass(frozen=True)
class OfflineChoice:
    word: dict
    score: float


def _score_candidate(
    cand: Candidate,
    book_id: int,
    used_lemmas: set[str],
) -> float:
    entry = cand.entry
    center = RANK_CENTER.get(book_id, 3000.0)
    rank = entry.rank
    if rank > 0:
        # 词频越接近本册目标中心越高；偏离一个数量级约 -1.4
        score = -abs(math.log(rank / center))
    else:
        score = -2.6
    score += min(cand.count, 4) * 0.45
    if entry.oxford:
        score += 0.6
    if entry.collins:
        score += 0.35
    if entry.tags:
        score += 0.45
    if len(cand.lemma) >= 4:
        score += 0.25
    if entry.pos == "n.":
        score += 0.3
    elif entry.pos == "v.":
        score += 0.25
    elif entry.pos == "adj.":
        score += 0.15
    if cand.lemma in used_lemmas:
        score -= 2.6
    return score


def _is_eligible(cand: Candidate) -> bool:
    entry = cand.entry
    if not cand.lemma.isalpha() or len(cand.lemma) < 2:
        return False
    if entry.pos not in CONTENT_POS:
        return False
    if not entry.phonetic or not entry.meaning_cn:
        return False
    if not entry.meaning_cn.strip():
        return False
    return True


def _exam_tags(entry: DictEntry, limit: int = 2) -> list[str]:
    out: list[str] = []
    for tag in entry.tags:
        cn = EXAM_TAG_CN.get(tag)
        if cn and cn not in out:
            out.append(cn)
        if len(out) >= limit:
            break
    return out


def _forms_for(cand: Candidate) -> list[str]:
    forms: list[str] = []
    for form in cand.entry.forms:
        if form != cand.lemma and form not in forms:
            forms.append(form)
    for surface in sorted(cand.surfaces):
        if surface != cand.lemma and surface not in forms:
            forms.append(surface)
    return forms[:8]


def build_word_entry(cand: Candidate) -> dict:
    """Candidate → PackWord JSON（字段与 App 端 PackWord / 数据库 words 表对齐）。"""
    entry = cand.entry
    occ = cand.occurrences[0]
    pos_name = POS_NAMES.get(entry.pos, entry.pos)
    tags: list[str] = ["核心词", pos_name]
    for tag in _exam_tags(entry):
        if tag not in tags:
            tags.append(tag)
    return {
        "word": cand.lemma,
        "lemma": cand.lemma,
        "pos": entry.pos,
        "phoneticUk": entry.phonetic,
        "phoneticUs": entry.phonetic,
        "meaningCn": entry.meaning_cn,
        "cefr": entry.cefr,
        "tags": tags,
        "forms": _forms_for(cand),
        "exampleEn": occ.sentence_en,
        "exampleCn": occ.sentence_cn,
        "exampleRefSeq": occ.sentence_seq,
    }


def select_offline_words(
    candidates: list[Candidate],
    book_id: int,
    *,
    used_lemmas: set[str] | None = None,
    max_words: int | None = None,
) -> list[dict]:
    """按规则从候选中选出一课的词表（确定性）。

    used_lemmas：本册前面课次已选过的 lemma（用于降权，减少同册重复）。
    """
    used = used_lemmas or set()
    target = max_words or TARGET_WORDS.get(book_id, 10)
    target = max(MIN_WORDS, min(target, MAX_WORDS))

    eligible = [c for c in candidates if _is_eligible(c)]
    # 优先只选本册未出现过的生词；新词不足 5 个时才用已出现过的词补足
    fresh = [c for c in eligible if c.lemma not in used]
    pool = fresh if len(fresh) >= 5 else eligible
    scored = [(_score_candidate(c, book_id, used), c) for c in pool]
    scored.sort(key=lambda item: (-item[0], item[1].lemma))

    chosen: list[Candidate] = []
    seen: set[str] = set()
    for _, cand in scored:
        if cand.lemma in seen:
            continue
        chosen.append(cand)
        seen.add(cand.lemma)
        if len(chosen) >= target:
            break
    return [build_word_entry(c) for c in chosen]


def add_recurring_tags(lessons_words: dict[int, list[dict]]) -> None:
    """同一册内出现在 ≥2 课的词表里 → 追加 `recurring` 标签（原地修改）。"""
    counts: dict[str, int] = {}
    for words in lessons_words.values():
        for w in words:
            lemma = w.get("lemma") or w.get("word")
            if lemma:
                counts[lemma] = counts.get(lemma, 0) + 1
    for words in lessons_words.values():
        for w in words:
            lemma = w.get("lemma") or w.get("word")
            if not lemma or counts.get(lemma, 0) < 2:
                continue
            tags = list(w.get("tags") or [])
            if "recurring" not in tags:
                tags.append("recurring")
                w["tags"] = tags

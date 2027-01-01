"""词表质量门禁（对应计划 §4.4）：供管线构建期校验、LLM 输出校验与单测复用。"""

from __future__ import annotations

import re
from typing import Any

from .ecdict import CONTENT_POS, is_valid_phonetic
from .word_candidates import tokenize_sentence

CEFR_LEVELS = ("A1", "A2", "B1", "B2", "C1", "C2")
MIN_WORDS = 3
MAX_WORDS = 25
LOW_CONFIDENCE_WORDS = 5
MEANING_MIN_LEN = 2
MEANING_MAX_LEN = 30

_WORD_RE = re.compile(r"^[a-z][a-z'-]*$")
_CJK_RE = re.compile(r"[\u4e00-\u9fff]")
_EN_SENTENCE_RE = re.compile(r"[A-Za-z]{2,}(?:\s+[A-Za-z']{2,}){2,}")
_REQUIRED_KEYS = (
    "word",
    "lemma",
    "pos",
    "meaningCn",
    "cefr",
    "tags",
    "forms",
    "exampleEn",
    "exampleCn",
    "exampleRefSeq",
)


def _word_keys(word: dict) -> set[str]:
    keys = {str(word.get("lemma") or "").lower(), str(word.get("word") or "").lower()}
    forms = word.get("forms")
    if isinstance(forms, list):
        keys.update(str(f).lower() for f in forms if isinstance(f, str))
    keys.discard("")
    return keys


def validate_word_entry(
    word: Any,
    sentences_by_seq: dict[int, dict],
    lesson_tokens: set[str],
) -> list[str]:
    """校验单个词条（不校验课级数量/重复）；返回错误列表（空表示通过）。"""
    errors: list[str] = []
    if not isinstance(word, dict):
        return ["词条不是 JSON 对象"]

    for key in _REQUIRED_KEYS:
        if key not in word:
            errors.append(f"缺少字段 {key}")
    if errors:
        return errors

    display = word.get("word")
    lemma = word.get("lemma")
    if not isinstance(display, str) or not _WORD_RE.match(display):
        errors.append("word 非法（需小写英文单词）")
    if not isinstance(lemma, str) or not _WORD_RE.match(lemma):
        errors.append("lemma 非法（需小写英文单词）")
    if isinstance(display, str) and isinstance(lemma, str) and display != lemma:
        errors.append("word 与 lemma 不一致")

    pos = word.get("pos")
    if pos not in CONTENT_POS:
        errors.append(f"pos 非法: {pos!r}")

    meaning = word.get("meaningCn")
    if not isinstance(meaning, str):
        errors.append("meaningCn 不是字符串")
    else:
        m = meaning.strip()
        if m != meaning:
            errors.append("meaningCn 含首尾空白")
        if not (MEANING_MIN_LEN <= len(m) <= MEANING_MAX_LEN):
            errors.append(f"meaningCn 长度 {len(m)} 不在 {MEANING_MIN_LEN}-{MEANING_MAX_LEN}")
        if not _CJK_RE.search(m):
            errors.append("meaningCn 不含中文")
        if _EN_SENTENCE_RE.search(m):
            errors.append("meaningCn 含英文整句")
        if "\n" in m or "\r" in m:
            errors.append("meaningCn 含换行")

    cefr = word.get("cefr")
    if cefr not in CEFR_LEVELS:
        errors.append(f"cefr 非法: {cefr!r}")

    tags = word.get("tags")
    if not isinstance(tags, list) or not tags or not all(isinstance(t, str) and t for t in tags):
        errors.append("tags 需为非空字符串数组")

    forms = word.get("forms")
    if not isinstance(forms, list) or not all(isinstance(f, str) and f for f in forms):
        errors.append("forms 需为字符串数组")

    phonetic_uk = word.get("phoneticUk")
    phonetic_us = word.get("phoneticUs")
    if not phonetic_uk and not phonetic_us:
        errors.append("缺少音标（phoneticUk/phoneticUs 至少一个非空）")
    for label, value in (("phoneticUk", phonetic_uk), ("phoneticUs", phonetic_us)):
        if value:
            if not isinstance(value, str) or not is_valid_phonetic(value):
                errors.append(f"{label} 不是合法 IPA 格式: {value!r}")

    example_en = word.get("exampleEn")
    example_cn = word.get("exampleCn")
    seq = word.get("exampleRefSeq")
    if not isinstance(example_en, str) or not example_en.strip():
        errors.append("exampleEn 为空")
    if not isinstance(example_cn, str) or not example_cn.strip():
        errors.append("exampleCn 为空")
    if not isinstance(seq, int) or isinstance(seq, bool) or seq not in sentences_by_seq:
        errors.append(f"exampleRefSeq 未指向本课句子: {seq!r}")
    else:
        sentence_en = str(sentences_by_seq[seq].get("en") or "")
        if isinstance(example_en, str) and example_en:
            if example_en not in sentence_en:
                errors.append("exampleEn 不是所引用课文句子的原文子串")
            ex_tokens = set(tokenize_sentence(sentence_en))
            keys = _word_keys(word)
            if keys and not (keys & ex_tokens):
                # 例句所在句必须实际出现该词或其词形（允许屈折形在 forms 中）
                errors.append("例句句中没有出现该词或其词形")

    # 词必须出自本课文本（闭集/无幻觉的最低要求）
    keys = _word_keys(word)
    if keys and not (keys & lesson_tokens):
        errors.append("词未在本课课文中出现（疑似幻觉词）")
    return errors


def validate_lesson_words(words: Any, sentences: list[dict]) -> list[str]:
    """校验一课词表（数量、逐词门禁、lemma/释义去重）。"""
    if not isinstance(words, list):
        return ["words 不是数组"]
    sentences_by_seq = {int(s["seq"]): s for s in sentences if "seq" in s}
    lesson_tokens: set[str] = set()
    for s in sentences:
        lesson_tokens.update(tokenize_sentence(str(s.get("en") or "")))

    errors: list[str] = []
    if len(words) < MIN_WORDS:
        errors.append(f"词数 {len(words)} 少于下限 {MIN_WORDS}")
    if len(words) > MAX_WORDS:
        errors.append(f"词数 {len(words)} 超过上限 {MAX_WORDS}")

    seen_lemmas: set[str] = set()
    seen_meanings: dict[str, str] = {}
    for i, word in enumerate(words):
        label = word.get("lemma") or word.get("word") if isinstance(word, dict) else "?"
        for err in validate_word_entry(word, sentences_by_seq, lesson_tokens):
            errors.append(f"#{i + 1}[{label}] {err}")
        if not isinstance(word, dict):
            continue
        lemma = str(word.get("lemma") or "")
        if lemma in seen_lemmas:
            errors.append(f"#{i + 1}[{lemma}] lemma 重复")
        seen_lemmas.add(lemma)
        meaning = word.get("meaningCn")
        if isinstance(meaning, str) and meaning:
            other = seen_meanings.get(meaning)
            if other and other != lemma:
                errors.append(f"#{i + 1}[{lemma}] meaningCn 与 {other} 完全重复")
            else:
                seen_meanings[meaning] = lemma
    return errors


def validate_pack_words(pack: dict) -> tuple[list[str], dict]:
    """校验整册词表；返回 (violations, stats)。"""
    stats = {"words": 0, "lessonsWithWords": 0, "lowConfidence": [], "empty": []}
    violations: list[str] = []
    for lesson in pack.get("lessons") or []:
        lid = lesson.get("id")
        words = lesson.get("words") or []
        stats["words"] += len(words)
        if len(words) < MIN_WORDS:
            stats["empty"].append(lid)
        else:
            stats["lessonsWithWords"] += 1
            if len(words) < LOW_CONFIDENCE_WORDS:
                stats["lowConfidence"].append(lid)
        for err in validate_lesson_words(words, lesson.get("sentences") or []):
            violations.append(f"L{lid}: {err}")
    return violations, stats

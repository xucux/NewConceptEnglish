"""英文口播文本归一化（强制对齐用）。

对齐前把目标文本与 ASR 输出归一到同一词形空间：
- 数字展开为英文读法（Lesson 1 → lesson one；12 → twelve；21 → twenty one）；
- 缩写展开（don't → do not，I'm → i am，it's → it is），与 Whisper 输出保持一致；
- 只保留字母/数字，统一小写（去标点、引号、连字符）。
"""

from __future__ import annotations

import re

_ONES = [
    "zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine",
    "ten", "eleven", "twelve", "thirteen", "fourteen", "fifteen", "sixteen",
    "seventeen", "eighteen", "nineteen",
]
_TENS = ["", "", "twenty", "thirty", "forty", "fifty", "sixty", "seventy", "eighty", "ninety"]

_CONTRACTIONS = {
    "don't": "do not",
    "doesn't": "does not",
    "didn't": "did not",
    "won't": "will not",
    "can't": "can not",
    "cannot": "can not",
    "isn't": "is not",
    "aren't": "are not",
    "wasn't": "was not",
    "weren't": "were not",
    "haven't": "have not",
    "hasn't": "has not",
    "hadn't": "had not",
    "i'm": "i am",
    "i've": "i have",
    "i'll": "i will",
    "i'd": "i would",
    "you're": "you are",
    "you've": "you have",
    "you'll": "you will",
    "we're": "we are",
    "we've": "we have",
    "they're": "they are",
    "they've": "they have",
    "he's": "he is",
    "she's": "she is",
    "it's": "it is",
    "that's": "that is",
    "there's": "there is",
    "what's": "what is",
    "who's": "who is",
    "where's": "where is",
    "here's": "here is",
    "let's": "let us",
}

_NUM_RE = re.compile(r"\d+(?:\.\d+)?")
_APOSTROPHES = "\u2019\u2018`"
_TOKEN_RE = re.compile(r"[a-z]+")


def int_to_words(n: int) -> list[str]:
    """0 ≤ n ≤ 999999 的英文读法（不处理 and，与 Whisper 常见输出更接近）。"""
    if n < 0:
        return []
    if n < 20:
        return [_ONES[n]]
    if n < 100:
        tens, rem = divmod(n, 10)
        return [_TENS[tens]] + ([_ONES[rem]] if rem else [])
    if n < 1000:
        hundreds, rem = divmod(n, 100)
        out = [_ONES[hundreds], "hundred"]
        if rem:
            out.extend(int_to_words(rem))
        return out
    if n < 1_000_000:
        thousands, rem = divmod(n, 1000)
        out = int_to_words(thousands) + ["thousand"]
        if rem:
            out.extend(int_to_words(rem))
        return out
    return [str(n)]


def number_to_words(text: str) -> str:
    """展开整数/小数（小数逐位读）。英文年份如 1990 按整数读作 nineteen ninety 的少，
    此处保持整数读法（one thousand nine hundred ninety）；对齐失败时可由编辑距离吸收。"""

    def repl(m: re.Match[str]) -> str:
        raw = m.group(0)
        if "." in raw:
            whole, frac = raw.split(".", 1)
            parts = int_to_words(int(whole)) + ["point"] + [_ONES[int(d)] for d in frac if d.isdigit()]
            return " ".join(parts)
        return " ".join(int_to_words(int(raw)))

    return _NUM_RE.sub(repl, text)


def normalize_text(text: str) -> str:
    """把英文句子归一成可比较的词串（小写、展开数字与缩写、去标点）。"""
    s = text.replace("’", "'").replace("‘", "'").replace("`", "'")
    # 先处理缩写（带撇号），大小写不敏感
    def contraction_repl(m: re.Match[str]) -> str:
        word = m.group(0)
        return _CONTRACTIONS.get(word.lower(), word)

    s = re.sub(r"[A-Za-z]+(?:'[A-Za-z]+)?", contraction_repl, s)
    s = number_to_words(s)
    s = s.lower()
    # 撇号去掉后再切词（剩余的所有格等）
    s = s.replace("'", "")
    return " ".join(_TOKEN_RE.findall(s))


def normalize_words(text: str) -> list[str]:
    return normalize_text(text).split()


def sentence_words(sentence: dict) -> list[str]:
    """一句课文的目标词序列；标题行（kind=title，中文如“第1课”）只取英文。"""
    return normalize_words(str(sentence.get("en") or ""))


def tokenize_with_spans(text: str) -> list[tuple[str, int, int]]:
    """返回 [(归一化词, 原文起始偏移, 原文结束偏移)]，供构建映射/调试。"""
    out: list[tuple[str, int, int]] = []
    for m in _TOKEN_RE.finditer(text.lower()):
        out.append((m.group(0), m.start(), m.end()))
    return out

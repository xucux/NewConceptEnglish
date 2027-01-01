"""ECDICT 开源英汉词典读取与规范化（M3 词表清洗：离线兜底 + LLM 结果回填）。

词典文件（ecdict.csv，约 66MB / 77 万词条）默认从：
  https://github.com/skywind3000/ECDICT
缓存到 `tools/.cache/ecdict.csv`（由 `run_word_pipeline.py --download-ecdict` 下载，
或运行 `python tools/data_pipeline/fetch_ecdict.py`）。

本模块只做“把一条 ECDICT 记录变成可用的结构化词条”：
- 音标：ECDICT 音标混用 `ә/:'^` 等历史符号 → 归一成标准 IPA 并包 `/.../`，不合法则置空；
- 释义：剥离词性前缀/领域标记/多行噪音，取前 1–2 个义项，控制在 2–30 字；
- 词性：优先从释义前缀（n./vt./a./adv.…）提取并归一；
- 词形：解析 `exchange`（p/d/i/3/r/t/s）与 `0:lemma`（屈折形→原形）；
- CEFR：离线启发式（tag 考试标签 + Collins/Oxford + BNC/FRQ 词频），DeepSeek 模式会用模型结果覆盖。
"""

from __future__ import annotations

import csv
import hashlib
import re
from dataclasses import dataclass, field
from pathlib import Path
from typing import Iterable, Mapping

csv.field_size_limit(10**9)

ALLOWED_POS = ("n.", "v.", "adj.", "adv.", "prep.", "pron.", "conj.", "num.", "int.", "art.", "aux.", "abbr.", "phr.")
CONTENT_POS = ("n.", "v.", "adj.", "adv.")

POS_NAMES = {
    "n.": "名词",
    "v.": "动词",
    "adj.": "形容词",
    "adv.": "副词",
    "prep.": "介词",
    "pron.": "代词",
    "conj.": "连词",
    "num.": "数词",
    "int.": "感叹词",
    "art.": "冠词",
    "aux.": "助动词",
    "abbr.": "缩写",
    "phr.": "短语",
}

# ECDICT 释义前缀 → 统一词性
_POS_PREFIX_MAP = {
    "n": "n.",
    "v": "v.",
    "vt": "v.",
    "vi": "v.",
    "a": "adj.",
    "adj": "adj.",
    "ad": "adv.",
    "adv": "adv.",
    "prep": "prep.",
    "pron": "pron.",
    "conj": "conj.",
    "num": "num.",
    "int": "int.",
    "interj": "int.",
    "art": "art.",
    "aux": "aux.",
    "abbr": "abbr.",
    "phr": "phr.",
    "pl": "n.",
    "na": "adj.",
}

# 考试标签 → 简短中文标签（喂给 App 标签展示，最多取 2 个）
EXAM_TAG_CN = {
    "zk": "中考",
    "gk": "高考",
    "cet4": "四级",
    "cet6": "六级",
    "ky": "考研",
    "ielts": "雅思",
    "toefl": "托福",
    "gre": "GRE",
}

_GAKKI_PREFIX_RE = re.compile(r"^\s*([A-Za-z]+)\.\s*")
_DOMAIN_TAG_RE = re.compile(r"^\[[^\]]{1,12}\]\s*")
_CJK_RE = re.compile(r"[\u4e00-\u9fff]")

# 音标合法字符集： ASCII 字母 + 常见 IPA 字符
_IPA_ALLOWED = set("abcdefghijklmnopqrstuvwxyzæɑɒɔəɜɛɪʊʌʃʒθðŋɹɚɝɡːˈˌ")
_PHONETIC_TRANS = str.maketrans(
    {
        "ә": "ə",
        "є": "ɛ",
        "ε": "ɛ",
        "ɵ": "ə",
        "ɚ": "ə",
        "ɝ": "ɜ",
        "ɡ": "g",
        "ɹ": "r",
        "'": "ˈ",
        "’": "ˈ",
        "ʹ": "ˈ",
        "ˊ": "ˈ",
        ",": "ˌ",
        "ˋ": "ˌ",
        ":": "ː",
    }
)


def normalize_phonetic(raw: str | None) -> str:
    """把 ECDICT 的 `phonetic` 归一为 `/.../` 标准 IPA；不合法返回空串。"""
    if not raw:
        return ""
    s = raw.strip()
    if not s:
        return ""
    # 只取第一个变体（如 "ɪg'zem(p)t; eg-" → "ɪg'zem(p)t"；"gə'rɑ:ʒ 'gærɑ:ʒ" → "gə'rɑ:ʒ"）
    s = re.split(r"\s*;\s*", s)[0]
    s = re.split(r"\s+", s.strip())[0]
    # 去掉可选音/注释括号
    s = re.sub(r"\([^)]*\)", "", s)
    s = re.sub(r"\[[^\]]*\]", "", s)
    s = s.replace("\\r", "").replace("\\", "")
    s = s.translate(_PHONETIC_TRANS)
    # 去掉空白与分隔符
    for ch in " \t/.-^@=?!,[]()（）":
        s = s.replace(ch, "")
    if not s or len(s) > 40:
        return ""
    if any(ch not in _IPA_ALLOWED for ch in s):
        return ""
    return f"/{s}/"


def is_valid_phonetic(value: str | None) -> bool:
    """校验 `/.../` 格式与 IPA 字符集。"""
    if not value or len(value) < 3 or not (value.startswith("/") and value.endswith("/")):
        return False
    inner = value[1:-1]
    if not inner or len(inner) > 40:
        return False
    return all(ch in _IPA_ALLOWED for ch in inner)


def _clean_translation_lines(raw: str | None) -> list[str]:
    if not raw:
        return []
    text = (
        raw.replace("\\r\\n", "\n")
        .replace("\\n", "\n")
        .replace("\\r", "\n")
        .replace("\r\n", "\n")
        .replace("\r", "\n")
    )
    lines: list[str] = []
    for line in text.split("\n"):
        line = line.strip()
        if line:
            lines.append(line)
    return lines


def _split_pos_prefix(line: str) -> tuple[str, str]:
    """从释义行提取前缀词性：`n. 手提包` → ('n.', '手提包')。"""
    m = _GAKKI_PREFIX_RE.match(line)
    if not m:
        return "", line.strip()
    raw_prefix = m.group(1).lower()
    pos = _POS_PREFIX_MAP.get(raw_prefix, "")
    rest = line[m.end() :].strip()
    return pos, rest


def _extract_pos(lines: list[str]) -> str:
    for line in lines:
        clean = _DOMAIN_TAG_RE.sub("", line)
        pos, _ = _split_pos_prefix(clean)
        if pos:
            return pos
    return ""


def _clean_meaning_line(line: str) -> str:
    """剥掉领域标记/词性前缀，捡出中文义项，最多保留 2 个义项且 ≤30 字。"""
    line = _DOMAIN_TAG_RE.sub("", line).strip()
    _, rest = _split_pos_prefix(line)
    rest = _DOMAIN_TAG_RE.sub("", rest).strip()
    if not rest:
        return ""
    # 去掉“网络/专业”等释义里的英文整句/长英文解释
    parts = re.split(r"[,，;；]", rest)
    senses: list[str] = []
    for part in parts:
        seg = part.strip().strip("。.;；，, ")
        if not seg or not _CJK_RE.search(seg):
            continue
        # 过滤 "网络释义" 之类纯标签
        if seg in ("网络", "专业", "医", "经", "计", "法", "化", "机", "电", "建", "农", "军", "生物", "物"):
            continue
        if re.search(r"[A-Za-z]{3,}\s+[A-Za-z]{3,}\s+[A-Za-z]{3,}", seg):
            continue
        senses.append(seg)
        if len(senses) >= 2:
            break
    if not senses:
        return ""
    meaning = "，".join(senses)
    if len(meaning) > 30:
        meaning = senses[0][:30]
    meaning = meaning.strip("。.;；，, ")
    if len(meaning) < 2 or not _CJK_RE.search(meaning):
        return ""
    return meaning


def _extract_meaning(raw_translation: str | None) -> str:
    lines = _clean_translation_lines(raw_translation)
    if not lines:
        return ""
    # 优先取带词性或不带领域标签的义项行
    ordered = sorted(
        enumerate(lines),
        key=lambda item: (
            1 if _DOMAIN_TAG_RE.match(item[1]) else 0,
            item[0],
        ),
    )
    for _, line in ordered:
        meaning = _clean_meaning_line(line)
        if meaning:
            return meaning
    return ""


def _parse_exchange(raw: str | None, word_lower: str) -> tuple[dict[str, str], tuple[str, ...], str | None]:
    exchange: dict[str, str] = {}
    if not raw:
        return exchange, (), None
    for chunk in raw.split("/"):
        if ":" not in chunk:
            continue
        k, v = chunk.split(":", 1)
        k = k.strip()
        v = v.strip()
        if not k or not v:
            continue
        exchange.setdefault(k, v)
    lemma_hint: str | None = None
    if "0" in exchange:
        base = exchange["0"].strip().lower()
        if base and base != word_lower:
            lemma_hint = base
    forms: list[str] = []
    for key in ("p", "d", "i", "3", "r", "t", "s"):
        value = exchange.get(key)
        if not value:
            continue
        for form in re.split(r"[,/]", value):
            form = form.strip().lower()
            if form and form != word_lower and form.isalpha() and form not in forms:
                forms.append(form)
    return exchange, tuple(forms[:8]), lemma_hint


def _to_int(value: str | None) -> int:
    try:
        return int(str(value).strip())
    except (TypeError, ValueError):
        return 0


def estimate_cefr(
    tags: tuple[str, ...],
    collins: int,
    oxford: bool,
    bnc: int,
    frq: int,
) -> str:
    """离线 CEFR 启发式（DeepSeek 模式会被模型结果覆盖）。"""
    tag_set = set(tags)
    if "zk" in tag_set:
        return "A2"
    if "gk" in tag_set:
        return "B1"
    if "cet4" in tag_set:
        return "B1"
    if "cet6" in tag_set:
        return "B2"
    if tag_set & {"ky", "toefl", "ielts", "gre"}:
        return "C1"
    if collins in (1, 2):
        return "A2"
    if collins == 3:
        return "B1"
    if collins == 4:
        return "B2"
    if collins == 5:
        return "C1"
    ranks = [r for r in (bnc, frq) if r > 0]
    rank = min(ranks) if ranks else 0
    if oxford:
        return "B2"
    if rank <= 0:
        return "B1"
    if rank <= 1500:
        return "A2"
    if rank <= 3000:
        return "B1"
    if rank <= 6000:
        return "B2"
    if rank <= 12000:
        return "C1"
    return "C2"


@dataclass(frozen=True)
class DictEntry:
    word: str
    key: str
    phonetic: str  # '/.../' 或 ''
    translation: str
    meaning_cn: str
    pos: str
    collins: int
    oxford: bool
    tags: tuple[str, ...]
    bnc: int
    frq: int
    exchange: Mapping[str, str] = field(default_factory=dict)
    forms: tuple[str, ...] = ()
    lemma_hint: str | None = None
    cefr: str = "B1"

    @property
    def rank(self) -> int:
        ranks = [r for r in (self.bnc, self.frq) if r > 0]
        return min(ranks) if ranks else 0


def parse_entry(row: Mapping[str, str]) -> DictEntry | None:
    word = (row.get("word") or "").strip()
    if not word:
        return None
    key = word.lower()
    translation_raw = row.get("translation") or ""
    phonetic = normalize_phonetic(row.get("phonetic"))
    meaning_cn = _extract_meaning(translation_raw)
    lines = _clean_translation_lines(translation_raw)
    pos = _extract_pos(lines)
    tags = tuple(t for t in (row.get("tag") or "").split() if t)
    collins = _to_int(row.get("collins"))
    oxford = _to_int(row.get("oxford")) == 1
    bnc = _to_int(row.get("bnc"))
    frq = _to_int(row.get("frq"))
    exchange, forms, lemma_hint = _parse_exchange(row.get("exchange"), key)
    return DictEntry(
        word=word,
        key=key,
        phonetic=phonetic,
        translation=translation_raw,
        meaning_cn=meaning_cn,
        pos=pos,
        collins=collins,
        oxford=oxford,
        tags=tags,
        bnc=bnc,
        frq=frq,
        exchange=exchange,
        forms=forms,
        lemma_hint=lemma_hint,
        cefr=estimate_cefr(tags, collins, oxford, bnc, frq),
    )


class Ecdict:
    """精简词库：key 为小写单词，value 为 [DictEntry]。"""

    def __init__(self, entries: dict[str, DictEntry]):
        self._entries = entries

    def __len__(self) -> int:
        return len(self._entries)

    def get(self, word: str | None) -> DictEntry | None:
        if not word:
            return None
        return self._entries.get(word.lower())

    def __contains__(self, word: object) -> bool:
        return isinstance(word, str) and word.lower() in self._entries

    @classmethod
    def from_rows(cls, rows: Iterable[Mapping[str, str]]) -> "Ecdict":
        entries: dict[str, DictEntry] = {}
        for row in rows:
            entry = parse_entry(row)
            if entry is not None:
                entries.setdefault(entry.key, entry)
        return cls(entries)

    @classmethod
    def load(
        cls,
        csv_path: str | Path,
        needed_words: Iterable[str] | None = None,
    ) -> "Ecdict":
        """读取 ECDICT CSV。

        needed_words 非空时只保留这些词（小写）以及被 `exchange 0:` 指向的原形词条，
        避免把 77 万词条全量放进内存（全量约 600MB+）。
        """
        path = Path(csv_path)
        if needed_words is None:
            with path.open("r", encoding="utf-8", newline="") as f:
                return cls.from_rows(csv.DictReader(f))

        needed = {w.lower() for w in needed_words if w}
        rows_by_key: dict[str, dict[str, str]] = {}
        referenced: set[str] = set()
        with path.open("r", encoding="utf-8", newline="") as f:
            for row in csv.DictReader(f):
                word = (row.get("word") or "").strip()
                if not word:
                    continue
                key = word.lower()
                if key in needed:
                    rows_by_key.setdefault(key, row)
                    exchange = row.get("exchange") or ""
                    for chunk in exchange.split("/"):
                        if chunk.startswith("0:"):
                            base = chunk[2:].strip().lower()
                            if base and base not in needed:
                                referenced.add(base)
        missing = referenced - set(rows_by_key)
        if missing:
            with path.open("r", encoding="utf-8", newline="") as f:
                for row in csv.DictReader(f):
                    word = (row.get("word") or "").strip()
                    if not word:
                        continue
                    key = word.lower()
                    if key in missing:
                        rows_by_key.setdefault(key, row)
                        missing.discard(key)
                        if not missing:
                            break
        return cls.from_rows(rows_by_key.values())


ECDICT_URLS = (
    "https://gh-proxy.com/https://raw.githubusercontent.com/skywind3000/ECDICT/master/ecdict.csv",
    "https://raw.githubusercontent.com/skywind3000/ECDICT/master/ecdict.csv",
)


def download_ecdict(
    dest: str | Path,
    urls: tuple[str, ...] = ECDICT_URLS,
    timeout_s: float = 120.0,
) -> Path:
    """下载 ECDICT 到 `dest`（已存在且文件头正确则跳过）。仅用标准库。"""
    import urllib.request

    target = Path(dest)
    if target.exists() and target.stat().st_size > 1_000_000:
        with target.open("r", encoding="utf-8", errors="ignore") as f:
            header = f.readline()
        if header.startswith("word,phonetic"):
            return target
    target.parent.mkdir(parents=True, exist_ok=True)
    last_error: Exception | None = None
    for url in urls:
        try:
            tmp = target.with_suffix(target.suffix + ".part")
            request = urllib.request.Request(url, headers={"User-Agent": "nce-word-pipeline/1.0"})
            with urllib.request.urlopen(request, timeout=timeout_s) as resp, tmp.open("wb") as out:
                while True:
                    chunk = resp.read(1024 * 1024)
                    if not chunk:
                        break
                    out.write(chunk)
            with tmp.open("r", encoding="utf-8", errors="ignore") as f:
                header = f.readline()
            if not header.startswith("word,phonetic") or tmp.stat().st_size < 1_000_000:
                tmp.unlink(missing_ok=True)
                raise ValueError("下载内容不是有效的 ecdict.csv")
            tmp.replace(target)
            return target
        except Exception as exc:  # noqa: BLE001 - 逐个镜像尝试
            last_error = exc
            continue
    raise RuntimeError(f"下载 ECDICT 失败：{last_error}")


def file_sha256(path: str | Path) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def collect_tokens(sentences: Iterable[Mapping[str, object]]) -> set[str]:
    """从课次句子里收集需要查词典的小写 token（供 Ecdict.load 做精简加载）。"""
    tokens: set[str] = set()
    for s in sentences:
        en = str(s.get("en") or "")
        for m in re.finditer(r"[A-Za-z]+(?:['’][A-Za-z]+)?", en):
            raw = m.group(0).lower()
            if "'" in raw or "’" in raw:
                head = re.split(r"['’]", raw)[0]
                if head:
                    tokens.add(head)
                continue
            tokens.add(raw)
    return tokens

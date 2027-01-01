"""候选词抽取：课文句子 → 候选集 C(lesson)（tokenize + 原形还原 + 停用词/专名过滤）。

纯标准库实现（不依赖 spaCy）：
- tokenize：`[A-Za-z]+(?:['’][A-Za-z]+)?`，缩写词直接跳过（多为功能词）；
- 专名/编号行过滤：`kind=title` 的 "Lesson N" 行不参与；句中首字母大写但非句首的词视为专名跳过；
- 原形还原：优先用 ECDICT 的 `exchange 0:lemma`（如 went→go, talked→talk, handbags→handbag），
  其次规则（-s/-es/-ies/-ed/-ing/-er/-est 与双写辅音、去 e、y→i）与不规则动词表；
- 输出 [Candidate]：lemma + 词典词条 + 出现次数 + 首次出现句子（seq/en/cn）+ 观察到词形。
"""

from __future__ import annotations

import re
from dataclasses import dataclass, field

from .ecdict import Ecdict, DictEntry

TOKEN_RE = re.compile(r"[A-Za-z]+(?:['’][A-Za-z]+)?")

# 英文停用词（功能词/极高频虚词）；宁可略多，避免把 the/is/very 选成“生词”
STOPWORDS = frozenset(
    """
    a an the this that these those there here
    i me my mine myself you your yours yourself yourselves
    he him his himself she her hers herself it its itself
    we us our ours ourselves they them their theirs themselves
    who whom whose which what whatever who whoever
    am is are was were be been being have has had having
    do does did doing done will would shall should can could may might must ought
    and or but nor so yet for because though although while whereas if unless until
    of in on at to from by with without about above below under over between among
    through during before after since against across along around behind beyond into onto upon
    up down out off away back
    as than then when where why how
    not no yes okay ok oh ah um er well
    very too also just only even still already always never ever often sometimes usually
    more most many much few little less least some any all both each every either neither
    other another such same own than
    mr mrs ms miss sir madam lady ladies gentleman gentlemen
    one two three four five six seven eight nine ten
    let lets get got getting
    """.split()
)

# 常见不规则动词/名词 → 原形（规则兜底之外的补充）
IRREGULAR = {
    "went": "go", "gone": "go", "goes": "go",
    "did": "do", "done": "do", "does": "do",
    "was": "be", "were": "be", "been": "be", "am": "be", "is": "be", "are": "be",
    "had": "have", "has": "have",
    "said": "say", "made": "make", "took": "take", "taken": "take",
    "came": "come", "saw": "see", "seen": "see", "gave": "give", "given": "give",
    "found": "find", "thought": "think", "told": "tell", "became": "become",
    "left": "leave", "felt": "feel", "brought": "bring", "began": "begin", "begun": "begin",
    "kept": "keep", "held": "hold", "wrote": "write", "written": "write",
    "stood": "stand", "heard": "hear", "meant": "mean", "met": "meet",
    "ran": "run", "paid": "pay", "sat": "sit", "spoke": "speak", "spoken": "speak",
    "lay": "lie", "led": "lead", "grew": "grow", "grown": "grow", "lost": "lose",
    "fell": "fall", "fallen": "fall", "sent": "send", "built": "build",
    "understood": "understand", "drew": "draw", "drawn": "draw",
    "broke": "break", "broken": "break", "spent": "spend", "rose": "rise", "risen": "rise",
    "drove": "drive", "driven": "drive", "bought": "buy", "wore": "wear", "worn": "wear",
    "chose": "choose", "chosen": "choose", "ate": "eat", "eaten": "eat",
    "threw": "throw", "thrown": "throw", "caught": "catch", "taught": "teach",
    "flew": "fly", "flown": "fly", "sang": "sing", "sung": "sing",
    "drank": "drink", "drunk": "drink", "slept": "sleep", "swam": "swim", "swum": "swim",
    "rang": "ring", "rung": "ring", "won": "win", "sold": "sell",
    "fought": "fight", "forgot": "forget", "forgotten": "forget",
    "struck": "strike", "hung": "hang", "hid": "hide", "hidden": "hide",
    "shook": "shake", "shaken": "shake", "stole": "steal", "stolen": "steal",
    "woke": "wake", "woken": "wake", "rode": "ride", "ridden": "ride",
    "shone": "shine", "shot": "shoot", "children": "child", "men": "man",
    "women": "woman", "feet": "foot", "teeth": "tooth", "mice": "mouse",
    "geese": "goose", "people": "people", "knives": "knife", "wives": "wife",
    "lives": "life", "leaves": "leaf", "halves": "half", "wolves": "wolf",
    "shelves": "shelf", "thieves": "thief", "loaves": "loaf",
}


@dataclass
class Occurrence:
    surface: str
    sentence_seq: int
    sentence_en: str
    sentence_cn: str


@dataclass
class Candidate:
    lemma: str
    entry: DictEntry
    count: int = 0
    occurrences: list[Occurrence] = field(default_factory=list)
    surfaces: set[str] = field(default_factory=set)


def _doubled_base(stem: str) -> str | None:
    """running→run / stopped→stop：去掉末尾双写辅音。"""
    if len(stem) >= 3 and stem[-1] == stem[-2] and stem[-1] in "bcdfghjklmnpqrstvwxz":
        return stem[:-1]
    return None


def lemma_candidates(token: str) -> list[str]:
    """规则生成可能的原形（按优先级），仅作为词典查不到的兜底。"""
    out: list[str] = []
    w = token

    def add(x: str | None) -> None:
        if x and len(x) >= 2 and x not in out and x != w:
            out.append(x)

    if w in IRREGULAR:
        add(IRREGULAR[w])
    if w.endswith("ies") and len(w) > 3:
        add(w[:-3] + "y")
    if w.endswith("ves") and len(w) > 3:
        add(w[:-3] + "f")
        add(w[:-3] + "fe")
    if w.endswith("es") and len(w) > 2:
        add(w[:-2])
        add(w[:-1])
    elif w.endswith("s") and not w.endswith("ss") and len(w) > 2:
        add(w[:-1])
    if w.endswith("ied") and len(w) > 3:
        add(w[:-3] + "y")
    if w.endswith("ed") and len(w) > 2:
        add(w[:-2])
        add(w[:-1])
        add(_doubled_base(w[:-2]))
    if w.endswith("ying") and len(w) > 4:
        add(w[:-4] + "ie")
    if w.endswith("ing") and len(w) > 3:
        add(w[:-3])
        add(w[:-3] + "e")
        add(_doubled_base(w[:-3]))
    if w.endswith("ier") and len(w) > 3:
        add(w[:-3] + "y")
    if w.endswith("iest") and len(w) > 4:
        add(w[:-4] + "y")
    if w.endswith("er") and len(w) > 2:
        add(w[:-2])
        add(_doubled_base(w[:-2]))
    if w.endswith("est") and len(w) > 3:
        add(w[:-3])
        add(_doubled_base(w[:-3]))
    if w.endswith("ly") and len(w) > 3:
        add(w[:-2])
        if w.endswith("ily"):
            add(w[:-3] + "y")
    return out


def _is_strong_headword(entry: DictEntry) -> bool:
    """词条本身是成熟词头（有 Collins/Oxford/考试标签/词频）而非纯屈折形条目。

    例：ECDICT 的 `number` 条目带 `0:numb`（也是 numb 的比较级），但它同时是 Collins 5 星词头，
    应保留 `number` 自身；而 `went/talked/heard` 这类无词频无标签的屈折条目才还原到原形。
    """
    return bool(entry.oxford or entry.collins > 0 or entry.tags or entry.rank > 0)


def resolve_lemma(token_lower: str, entry: DictEntry | None, ecdict: Ecdict) -> str | None:
    """token → 词典原形 lemma；无法还原返回 None。"""
    if token_lower in STOPWORDS or len(token_lower) < 2:
        return None
    # 词条明确标注为某原形的屈折形（“find的过去式和过去分词”）→ 优先还原原形，
    # 即使该词形同时有独立义项（found=建立 / saw=锯子 / left=左边），课文中按屈折义处理
    if entry is not None and entry.lemma_hint:
        base = entry.lemma_hint
        base_entry = ecdict.get(base)
        if base_entry is not None and not base_entry.lemma_hint:
            if re.search(
                rf"{re.escape(base)}的(?:过去|现在|复数|第三|比较|最高)",
                entry.translation,
            ):
                return base
    # 0) 本身是词典词条（非屈折形条目或成熟词头）→ 直接作为原形
    if entry is not None and (not entry.lemma_hint or _is_strong_headword(entry)):
        return token_lower
    # 1) 词典明确给出屈折形原形（went→go, talked→talk, handbags→handbag）
    if entry is not None and entry.lemma_hint:
        base = entry.lemma_hint
        base_entry = ecdict.get(base)
        if base_entry is not None and not base_entry.lemma_hint:
            return base
    # 2) 规则还原（要求还原结果在词典中存在且本身不是屈折形）
    for cand in lemma_candidates(token_lower):
        cand_entry = ecdict.get(cand)
        if cand_entry is not None and not cand_entry.lemma_hint:
            return cand
    return None


def _is_proper_token(raw: str, start: int, entry: DictEntry | None) -> bool:
    """专名/缩写过滤：句首大写但词条原形以大写开头（English/Tim）或句中大写（Tim）"""
    if entry is not None and entry.word[:1].isupper():
        # 词条本身就是大写开头（English/Tim/TV）：除句首全大写缩写外都视为专名
        if start > 0 or not raw.isupper():
            return True
    if start > 0 and raw[:1].isupper():
        return True
    return False


def extract_candidates(
    sentences: list[dict],
    ecdict: Ecdict,
    *,
    allow_proper: bool = False,
) -> list[Candidate]:
    """抽取一课候选词（按出现次数降序、lemma 升序）。"""
    by_lemma: dict[str, Candidate] = {}
    for sentence in sentences:
        if sentence.get("kind") == "title":
            continue
        seq = int(sentence.get("seq") or 0)
        en = str(sentence.get("en") or "")
        cn = str(sentence.get("cn") or "")
        for m in TOKEN_RE.finditer(en):
            raw = m.group(0)
            start = m.start()
            if "'" in raw or "’" in raw:
                continue
            # 连字符复合词/人名的一部分（如 Chang-woo → woo）跳过
            if (start > 0 and en[start - 1] == "-") or (
                m.end() < len(en) and en[m.end()] == "-"
            ):
                continue
            lower = raw.lower()
            if lower in STOPWORDS or len(lower) < 2:
                continue
            entry = ecdict.get(lower)
            if not allow_proper and _is_proper_token(raw, start, entry):
                continue
            lemma = resolve_lemma(lower, entry, ecdict)
            if lemma is None or lemma in STOPWORDS:
                continue
            base_entry = ecdict.get(lemma)
            if base_entry is None:
                continue
            # 人名/地名条目（如 ECDICT 的 sophie/tim）不作为课文生词
            if any(marker in base_entry.translation for marker in ("女子名", "男子名", "人名", "姓氏", "地名")):
                continue
            cand = by_lemma.get(lemma)
            if cand is None:
                cand = Candidate(lemma=lemma, entry=base_entry)
                by_lemma[lemma] = cand
            cand.count += 1
            cand.surfaces.add(lower)
            if len(cand.occurrences) < 6:
                cand.occurrences.append(
                    Occurrence(
                        surface=lower,
                        sentence_seq=seq,
                        sentence_en=en,
                        sentence_cn=cn,
                    )
                )
    return sorted(by_lemma.values(), key=lambda c: (-c.count, c.lemma))


def tokenize_sentence(en: str) -> list[str]:
    """供校验器/例句匹配使用的小写 token 列表（保留缩写完整形式）。"""
    return [m.group(0).lower() for m in TOKEN_RE.finditer(en or "")]

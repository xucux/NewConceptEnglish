"""LRC 解析：`[mm:ss.xx]英文|中文`，并处理折行（中文为空的行并入上一句）。"""

from __future__ import annotations

import re
from dataclasses import dataclass, field

_TIME_TAG = re.compile(r"^\[(\d+):(\d+(?:\.\d+)?)\](.*)$")
_META_TAG = re.compile(r"^\[(ti|ar|al|by):(.*)\]$")


def time_to_ms(text: str) -> int:
    minutes, seconds = text.split(":")
    return int(round((int(minutes) * 60 + float(seconds)) * 1000))


@dataclass
class LrcLine:
    time_ms: int
    en: str
    cn: str


@dataclass
class LrcDoc:
    title: str = ""
    lines: list[LrcLine] = field(default_factory=list)


def parse_lrc(text: str) -> LrcDoc:
    doc = LrcDoc()
    for raw in text.lstrip("\ufeff").splitlines():
        line = raw.strip()
        if not line:
            continue
        meta = _META_TAG.match(line)
        if meta:
            if meta.group(1) == "ti":
                doc.title = meta.group(2).strip()
            continue
        m = _TIME_TAG.match(line)
        if not m:
            continue
        time_ms = time_to_ms(f"{m.group(1)}:{m.group(2)}")
        body = m.group(3)
        if "|" in body:
            en, cn = body.split("|", 1)
        else:
            en, cn = body, ""
        doc.lines.append(LrcLine(time_ms=time_ms, en=en.strip(), cn=cn.strip()))
    return doc


def lines_to_raw_sentences(lines: list[LrcLine]) -> list[dict]:
    """把带时间的行转成句子；中文为空的折行并入上一句（LRC 侧 D10 处理）。

    每条句子: {en, cn, startMs, endMs}（endMs 由下一句 startMs 决定，末句为 None）。
    """
    merged: list[dict] = []
    for line in lines:
        if not line.en:
            continue
        if not line.cn and merged:
            prev = merged[-1]
            prev["en"] = f"{prev['en']} {line.en}".strip()
            prev["endMs"] = None
            continue
        merged.append(
            {"en": line.en, "cn": line.cn, "startMs": line.time_ms, "endMs": None}
        )
    for i in range(len(merged) - 1):
        merged[i]["endMs"] = merged[i + 1]["startMs"]
    return merged

"""把 v2 数据（learn_data_parsed.json + mp3/lrc）规范化为 v3 资源包结构。

解决的问题（对应计划 §2.4）：
- D1  音频路径全部对不上磁盘 → 按「课号 key」重映射到真实文件，并规范成 posix 相对路径；
- D3  每课末句缺 timeEnd → 用音频时长兜底生成合法 endMs（M5 强制对齐会覆盖）；
- D6  NCE2 缺第 4 课 → 从磁盘 LRC 补录；
- D7  字段分叉 → 统一为 title / indexText / displayNo；
- D8  编号行混在句子里 → kind=title；
- D10 LRC 折行碎片 → 首字母小写且前句无句末标点时合并为完整句。
"""

from __future__ import annotations

import copy
import json
import os
import re
from pathlib import Path

from .lrc import lines_to_raw_sentences, parse_lrc, time_to_ms
from .mp3 import mp3_duration_ms

BOOK_DIRS = {1: "NCE1", 2: "NCE2", 3: "NCE3", 4: "NCE4"}
EXPECTED_LESSONS = {1: 72, 2: 96, 3: 60, 4: 48}

_TERMINAL_CHARS = ".?!…"
_TRAILING_QUOTES = "\"'”’)]"
_NUM_PREFIX = re.compile(r"^(\d+)(?:&(\d+))?")
_LESSON_TITLE = re.compile(r"^Lesson\s+\d+\b", re.IGNORECASE)
_KEY_RE = re.compile(r"^(\d+)(?:&(\d+))?$")


def normalize_key(text: str) -> str | None:
    """把 `001&002` / `01` / `1&2` 归一成 `1&2` / `1`。"""
    m = _KEY_RE.match(str(text).strip().replace(" ", ""))
    if not m:
        return None
    if m.group(2):
        return f"{int(m.group(1))}&{int(m.group(2))}"
    return str(int(m.group(1)))


def leading_key(filename: str) -> str | None:
    """从文件名取课号 key，如 `001&002_Excuse Me.mp3` → `1&2`，`04_An Exciting Trip.mp3` → `4`。"""
    m = _NUM_PREFIX.match(os.path.basename(filename))
    if not m:
        return None
    if m.group(2):
        return f"{int(m.group(1))}&{int(m.group(2))}"
    return str(int(m.group(1)))


def load_v2(source_dir: Path) -> list[dict]:
    return json.loads((source_dir / "learn_data_parsed.json").read_text(encoding="utf-8"))


def backfill_missing_lessons(books: list[dict], source_dir: Path) -> list[dict]:
    """D6：JSON 缺录但磁盘有 lrc+mp3 的课，按 lrc 解析补回。返回补录报告列表。"""
    reports: list[dict] = []
    for book in books:
        book_id = book["book_id"]
        folder = source_dir / BOOK_DIRS[book_id]
        existing_ids = {lesson["id"] for lesson in book["book_lessons"]}
        lrc_by_key: dict[str, Path] = {}
        for p in sorted(folder.glob("*.lrc")):
            key = leading_key(p.name)
            if key:
                lrc_by_key[key] = p
        for key, lrc_path in sorted(lrc_by_key.items(), key=lambda kv: kv[0]):
            if "&" in key:
                continue
            lesson_id = int(key)
            if lesson_id in existing_ids:
                continue
            doc = parse_lrc(lrc_path.read_text(encoding="utf-8-sig", errors="ignore"))
            raw_sentences = lines_to_raw_sentences(doc.lines)
            if not raw_sentences:
                continue
            title = doc.title or lrc_path.stem.split("_", 1)[-1].strip()
            book["book_lessons"].append(
                {
                    "id": lesson_id,
                    "title": title,
                    "indexName": str(lesson_id),
                    "audioPath": None,
                    "britishAudioPath": None,
                    "sentences": [
                        {
                            "id": i + 1,
                            "en": s["en"],
                            "cn": s["cn"],
                            "startMs": s["startMs"],
                            "endMs": s["endMs"],
                        }
                        for i, s in enumerate(raw_sentences)
                    ],
                    "keyWords": [],
                    "_backfilled": True,
                }
            )
            existing_ids.add(lesson_id)
            reports.append(
                {
                    "bookId": book_id,
                    "lessonId": lesson_id,
                    "title": title,
                    "lrcFile": lrc_path.name,
                    "sentences": len(raw_sentences),
                    "note": "LRC 内折行（中文为空）已并入上一句",
                }
            )
        book["book_lessons"].sort(key=lambda l: l["id"])
        book["book_total_lessons"] = len(book["book_lessons"])
    return reports


def index_audio_files(folder: Path) -> dict[str, Path]:
    """目录内 mp3 按课号 key 建索引。"""
    index: dict[str, Path] = {}
    if not folder.exists():
        return index
    for p in sorted(folder.iterdir()):
        if p.is_file() and p.suffix.lower() == ".mp3":
            key = leading_key(p.name)
            if key:
                index[key] = p
    return index


def remap_audio(book: dict, source_dir: Path) -> dict:
    """D1：把每课（美音/英音）映射到磁盘真实文件。返回 {files: {lessonId: {us,uk}}, errors: []}。"""
    book_id = book["book_id"]
    folder = source_dir / BOOK_DIRS[book_id]
    us_index = index_audio_files(folder)
    uk_index = index_audio_files(folder / "British")

    files: dict[int, dict[str, Path]] = {}
    errors: list[str] = []
    for lesson in book["book_lessons"]:
        key = normalize_key(lesson.get("indexName") or str(lesson["id"]))
        us = us_index.get(key) if key else None
        uk = uk_index.get(key) if key else None
        if us is None:
            errors.append(f"NCE{book_id} lesson {lesson['id']} 找不到美音文件（key={key}）")
        if uk is None:
            errors.append(f"NCE{book_id} lesson {lesson['id']} 找不到英音文件（key={key}）")
        if us is not None and uk is not None:
            files[lesson["id"]] = {"us": us, "uk": uk}

    # 磁盘上存在但没被任何课认领的 mp3
    claimed_us = {p.name for f in files.values() for p in [f["us"]]}
    claimed_uk = {p.name for f in files.values() for p in [f["uk"]]}
    unclaimed = {
        "us": sorted(p.name for p in us_index.values() if p.name not in claimed_us),
        "uk": sorted(p.name for p in uk_index.values() if p.name not in claimed_uk),
    }
    return {
        "files": files,
        "errors": errors,
        "usCount": len(us_index),
        "ukCount": len(uk_index),
        "unclaimed": unclaimed,
    }


def ends_with_terminal(text: str) -> bool:
    s = text.strip().rstrip(_TRAILING_QUOTES)
    return bool(s) and s[-1] in _TERMINAL_CHARS


def _estimate_speech_ms(en: str) -> int:
    words = [w for w in re.split(r"\s+", en.strip()) if w]
    return len(words) * 380 + 700


def clean_sentences(raw_sentences: list[dict]) -> tuple[list[dict], list[dict]]:
    """句子清洗 + D10 断句合并。

    raw_sentences: [{en, cn, startMs, endMs?}]（来自 v2 字符串时间或补录的 ms 时间）。
    返回 (cleaned, merged_records)。cleaned 每项: {en, cn, startMs, endMs, lrcStartMs, lrcEndMs}。
    """
    prepared: list[dict] = []
    for s in raw_sentences:
        en = (s.get("en") or "").strip()
        if not en:
            continue
        start_ms = s.get("startMs")
        if start_ms is None and s.get("timeStart"):
            start_ms = time_to_ms(s["timeStart"])
        end_ms = s.get("endMs")
        if end_ms is None and s.get("timeEnd"):
            end_ms = time_to_ms(s["timeEnd"])
        if start_ms is None:
            continue
        prepared.append(
            {
                "en": en,
                "cn": (s.get("cn") or "").strip(),
                "startMs": int(start_ms),
                "endMs": int(end_ms) if end_ms is not None else None,
            }
        )
    prepared.sort(key=lambda x: x["startMs"])

    out: list[dict] = []
    merged_records: list[dict] = []
    for item in prepared:
        if (
            out
            and item["en"][0].islower()
            and not ends_with_terminal(out[-1]["en"])
        ):
            prev = out[-1]
            merged_records.append(
                {
                    "before": [prev["en"], item["en"]],
                    "after": f"{prev['en']} {item['en']}",
                    "startMs": prev["startMs"],
                }
            )
            prev["en"] = f"{prev['en']} {item['en']}"
            if item["cn"] and item["cn"] != prev["cn"]:
                prev["cn"] = f"{prev['cn']}{item['cn']}"
            prev["endMs"] = item["endMs"]
            continue
        out.append(dict(item))

    for i in range(len(out) - 1):
        if out[i]["endMs"] is None:
            out[i]["endMs"] = out[i + 1]["startMs"]

    for s in out:
        s["lrcStartMs"] = s["startMs"]
        s["lrcEndMs"] = s["endMs"]
    return out, merged_records


def finalize_lesson(
    lesson_id: int,
    title: str,
    index_text: str,
    cleaned: list[dict],
    duration_ms: int,
    uk_duration_ms: int | None,
    us_rel: str,
    uk_rel: str | None,
) -> dict:
    """给句子编号 / 打 kind / 填充末句 endMs（D3/D8）。

    时间轴以美音（LRC 的来源）为准；英音为独立录音、时长与节奏不同（M1 实测 132 课比美音短、
    42 课 LRC 末句已超出英音时长），M5 需对英音单独做强制对齐，这里只记录 ukDurationMs。
    """
    sentences: list[dict] = []
    duration_limit = duration_ms if duration_ms and duration_ms > 0 else 0
    for i, s in enumerate(cleaned):
        seq = i + 1
        kind = "title" if _LESSON_TITLE.match(s["en"]) else "sentence"
        sentences.append(
            {
                "seq": seq,
                "kind": kind,
                "en": s["en"],
                "cn": s["cn"],
                "startMs": s["startMs"],
                "endMs": s["endMs"],
                "lrcStartMs": s["lrcStartMs"],
                "lrcEndMs": s["lrcEndMs"],
            }
        )

    # 末句 endMs 兜底：估算朗读时长，夹到音频时长内（M5 对齐会覆盖）
    last = sentences[-1]
    if last["endMs"] is None:
        estimate = last["startMs"] + _estimate_speech_ms(last["en"])
        if duration_limit > 0:
            end = min(estimate, duration_limit - 80)
        else:
            end = estimate
        if end <= last["startMs"]:
            end = last["startMs"] + 500
        last["endMs"] = end

    # 中间句子保证 endMs > startMs（数据脏时紧贴下一句起点收敛）
    for i, s in enumerate(sentences):
        if s["endMs"] is None or s["endMs"] <= s["startMs"]:
            if i + 1 < len(sentences) and sentences[i + 1]["startMs"] > s["startMs"]:
                s["endMs"] = sentences[i + 1]["startMs"]
            else:
                s["endMs"] = s["startMs"] + 400

    display_no = index_text.replace("&", "-") if index_text else str(lesson_id)
    return {
        "id": lesson_id,
        "title": title,
        "indexText": index_text,
        "displayNo": display_no,
        "usAudio": us_rel,
        "ukAudio": uk_rel,
        "durationMs": duration_ms,
        "ukDurationMs": uk_duration_ms,
        "sentences": sentences,
        "words": [],
    }


def build_pack(
    book: dict,
    audio: dict,
    data_version: int,
    voices: list[str] | None = None,
    cover_file: str | None = None,
) -> dict:
    """构建单册 pack（不含 stage/zip）。同时返回 audio_facts（时长/大小）供校验。

    cover_file：随包封面的相对路径（如 "cover.jpg"），打包时由 package.stage_pack 复制进包；
    为 None 时 pack 不带 coverFile（旧客户端回退 coverUrl / 渐变占位）。
    """
    voices = list(voices or ["us", "uk"])
    book_id = book["book_id"]
    lessons_out: list[dict] = []
    audio_facts: dict[int, dict[str, dict]] = {}
    merge_records_all: list[dict] = []

    for lesson in book["book_lessons"]:
        lesson_id = lesson["id"]
        files = audio["files"][lesson_id]
        us_duration = mp3_duration_ms(files["us"])
        uk_duration = mp3_duration_ms(files["uk"])
        cleaned, merges = clean_sentences(lesson.get("sentences") or [])
        for m in merges:
            m["lessonId"] = lesson_id
        merge_records_all.extend(merges)

        index_text = str(lesson.get("indexName") or lesson_id)
        us_rel = f"audio/us/l{lesson_id:03d}.mp3"
        uk_rel = f"audio/uk/l{lesson_id:03d}.mp3" if "uk" in voices else None
        pack_lesson = finalize_lesson(
            lesson_id=lesson_id,
            title=(lesson.get("title") or "").strip(),
            index_text=index_text,
            cleaned=cleaned,
            duration_ms=us_duration,
            uk_duration_ms=uk_duration,
            us_rel=us_rel,
            uk_rel=uk_rel,
        )
        # 教材原有 keyWords 全空；保留字段给 M3 词表清洗回填
        pack_lesson["words"] = list(lesson.get("keyWords") or [])
        lessons_out.append(pack_lesson)
        audio_facts[lesson_id] = {
            "us": {
                "sourcePath": str(files["us"]),
                "sourceName": files["us"].name,
                "sizeBytes": os.path.getsize(files["us"]),
                "durationMs": us_duration,
                "relPath": us_rel,
            },
            "uk": {
                "sourcePath": str(files["uk"]),
                "sourceName": files["uk"].name,
                "sizeBytes": os.path.getsize(files["uk"]),
                "durationMs": uk_duration,
                "relPath": uk_rel,
            }
            if uk_rel
            else None,
        }

    pack = {
        "schemaVersion": 3,
        "dataVersion": data_version,
        "packKey": f"NCE{book_id}",
        "bookId": book_id,
        "name": book.get("book_name") or f"新概念英语第{book_id}册",
        "subtitle": book.get("book_subtitle") or "",
        "totalLessons": len(lessons_out),
        "coverUrl": book.get("book_cover"),
        "voices": voices,
        "lessons": lessons_out,
    }
    if cover_file:
        pack["coverFile"] = cover_file
    return {"pack": pack, "audioFacts": audio_facts, "mergeRecords": merge_records_all}


def pack_us_only(pack: dict) -> dict:
    """基于完整 pack 派生「仅美音」精简包（去掉 uk 音频引用）。"""
    us = copy.deepcopy(pack)
    us["voices"] = ["us"]
    for lesson in us["lessons"]:
        lesson["ukAudio"] = None
    return us

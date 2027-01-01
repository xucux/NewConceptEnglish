"""资源包校验：数据层（课/句/时间/音频文件）+ 包产物（zip 大小/sha256/条目）。"""

from __future__ import annotations

import json
import re
import zipfile
from pathlib import Path

from .normalize import ends_with_terminal
from .package import sha256_file

_LESSON_TITLE = re.compile(r"^Lesson\s+\d+\b", re.IGNORECASE)


def add_check(checks: list[dict], name: str, ok: bool, detail: object = None) -> None:
    checks.append({"name": name, "pass": bool(ok), "detail": detail})


def _unsafe_entry(name: str) -> bool:
    if name.startswith("/") or "\\" in name or ":" in name:
        return True
    return ".." in name.split("/")


def validate_pack(
    pack: dict,
    audio_facts: dict[int, dict],
    expected_lessons: int,
    staging_root: Path,
    checks: list[dict],
) -> dict:
    """数据层校验；返回该册统计。"""
    key = pack["packKey"]
    lessons = pack["lessons"]
    stats = {
        "packKey": key,
        "bookId": pack["bookId"],
        "lessons": len(lessons),
        "sentences": 0,
        "titleSentences": 0,
        "words": 0,
        "ukShorterThanUs": 0,
        "ukLrcOverflow": 0,
    }
    add_check(checks, f"{key}:课次数={expected_lessons}", len(lessons) == expected_lessons, len(lessons))
    add_check(
        checks,
        f"{key}:课次 id 连续 1..N",
        [l["id"] for l in lessons] == list(range(1, expected_lessons + 1)),
    )

    violations: list[str] = []
    d10_left: list[str] = []
    title_count = 0

    for lesson in lessons:
        lid = lesson["id"]
        ss = lesson["sentences"]
        facts = audio_facts[lid]
        if not lesson.get("title") or not lesson.get("indexText"):
            violations.append(f"L{lid}: title/indexText 为空")
        if lesson.get("ukAudio") is None:
            violations.append(f"L{lid}: ukAudio 为空")
        if not ss:
            violations.append(f"L{lid}: 无句子")
            continue

        for voice in ("us", "uk"):
            rel = lesson.get(f"{voice}Audio")
            fact = facts.get(voice)
            if not rel or not fact:
                violations.append(f"L{lid}: 缺少 {voice} 音频记录")
                continue
            if not (staging_root / rel).exists():
                violations.append(f"L{lid}: staging 缺少 {rel}")
            if fact["durationMs"] <= 0:
                violations.append(f"L{lid}: {voice} 时长解析失败")
            if fact["sizeBytes"] < 10_000:
                violations.append(f"L{lid}: {voice} 文件过小 {fact['sizeBytes']}")

        # LRC 时间轴以美音为准；英音是独立录音，M5 单独对齐（这里只记录差异供报告）
        us_dur = facts.get("us", {}).get("durationMs", 0)
        uk_dur = facts.get("uk", {}).get("durationMs", 0)
        duration_limit = us_dur if us_dur > 0 else 0
        if uk_dur > 0 and uk_dur < us_dur:
            stats["ukShorterThanUs"] += 1
        last_sentence = ss[-1] if ss else None
        if uk_dur > 0 and last_sentence and last_sentence["startMs"] > uk_dur:
            # LRC 末句起点已晚于英音音频结束 → 英音用这套时间轴永远播不到末句
            stats["ukLrcOverflow"] += 1

        stats["sentences"] += len(ss)
        if [s["seq"] for s in ss] != list(range(1, len(ss) + 1)):
            violations.append(f"L{lid}: seq 不连续")

        for i, s in enumerate(ss):
            en, cn = s.get("en") or "", s.get("cn") or ""
            if not en or not cn:
                violations.append(f"L{lid}#{s['seq']}: en/cn 为空")
            if not (0 <= s["startMs"] < s["endMs"]):
                violations.append(f"L{lid}#{s['seq']}: 非法区间 {s['startMs']}-{s['endMs']}")
            if duration_limit and s["endMs"] > duration_limit:
                violations.append(
                    f"L{lid}#{s['seq']}: endMs {s['endMs']} 超出音频时长 {duration_limit}"
                )
            if i > 0:
                prev = ss[i - 1]
                if s["startMs"] < prev["endMs"]:
                    violations.append(f"L{lid}#{s['seq']}: 与上一句时间重叠")
                if en[:1].islower() and not ends_with_terminal(prev["en"]):
                    d10_left.append(f"L{lid}#{s['seq']}: {prev['en'][-30:]} + {en[:30]}")
            is_title = bool(_LESSON_TITLE.match(en))
            if s.get("kind") == "title":
                title_count += 1
                if not is_title:
                    violations.append(f"L{lid}#{s['seq']}: kind=title 但文本不是 Lesson N")
            elif is_title:
                violations.append(f"L{lid}#{s['seq']}: 编号行未标 kind=title")

    cover_file = pack.get("coverFile")
    if cover_file:
        cover_path = staging_root / cover_file
        cover_ok = cover_path.exists() and cover_path.stat().st_size > 1000
        add_check(
            checks,
            f"{key}:随包封面已暂存",
            cover_ok,
            {"coverFile": cover_file, "sizeBytes": cover_path.stat().st_size if cover_path.exists() else 0},
        )
    else:
        add_check(checks, f"{key}:随包封面已暂存", False, "pack 缺少 coverFile")

    stats["titleSentences"] = title_count
    stats["words"] = sum(len(l.get("words") or []) for l in lessons)
    add_check(checks, f"{key}:句子结构与时间合法", not violations, violations[:8] or None)
    add_check(checks, f"{key}:D10 断句无残留碎片", not d10_left, d10_left[:5] or None)
    return stats


def validate_zip(dist_dir: Path, meta: dict, pack: dict, checks: list[dict]) -> None:
    """zip 产物完整性：大小、sha256、zip-slip、条目数、pack.json 一致性。"""
    key = pack["packKey"]
    variant = meta["variant"]
    zip_path = dist_dir / meta["relPath"]
    problems: list[str] = []

    if not zip_path.exists():
        problems.append("zip 文件不存在")
    else:
        if zip_path.stat().st_size != meta["sizeBytes"]:
            problems.append("sizeBytes 不一致")
        if sha256_file(zip_path) != meta["sha256"]:
            problems.append("sha256 不一致")
        try:
            with zipfile.ZipFile(zip_path) as zf:
                names = zf.namelist()
                bad = [n for n in names if _unsafe_entry(n)]
                if bad:
                    problems.append(f"危险路径: {bad[:3]}")
                if len(names) != meta["entries"]:
                    problems.append(f"条目数 {len(names)} != {meta['entries']}")
                if any(not n.startswith(f"{key}/") for n in names):
                    problems.append("存在不在册目录下的条目")
                us_count = sum(1 for n in names if n.startswith(f"{key}/audio/us/") and n.endswith(".mp3"))
                uk_count = sum(1 for n in names if n.startswith(f"{key}/audio/uk/") and n.endswith(".mp3"))
                expect_lessons = len(pack["lessons"])
                if us_count != expect_lessons:
                    problems.append(f"美音条目 {us_count} != {expect_lessons}")
                expect_uk = expect_lessons if "uk" in meta["voices"] else 0
                if uk_count != expect_uk:
                    problems.append(f"英音条目 {uk_count} != {expect_uk}")
                if f"{key}/pack.json" not in names:
                    problems.append("缺少 pack.json")
                else:
                    inner = json.loads(zf.read(f"{key}/pack.json").decode("utf-8"))
                    if inner.get("bookId") != pack["bookId"]:
                        problems.append("pack.json bookId 不一致")
                    if inner.get("voices") != meta["voices"]:
                        problems.append("pack.json voices 不一致")
                    if len(inner.get("lessons", [])) != expect_lessons:
                        problems.append("pack.json lessons 数量不一致")
                    cover_file = inner.get("coverFile")
                    if not cover_file:
                        problems.append("pack.json 缺少 coverFile")
                    elif f"{key}/{cover_file}" not in names:
                        problems.append(f"zip 缺少封面 {cover_file}")
        except zipfile.BadZipFile as exc:  # pragma: no cover
            problems.append(f"zip 损坏: {exc}")

    add_check(
        checks,
        f"{key}:{variant} 包产物完整",
        not problems,
        problems
        or {
            "sizeBytes": meta["sizeBytes"],
            "entries": meta["entries"],
            "sha256": meta["sha256"][:12] + "…",
        },
    )


def validate_manifest(dist_dir: Path, checks: list[dict]) -> dict:
    """回读 manifest.json，校验每册 packUrl/usOnly 文件存在且大小/sha 一致。"""
    manifest_path = dist_dir / "manifest.json"
    problems: list[str] = []
    if not manifest_path.exists():
        add_check(checks, "manifest:存在", False, "manifest.json 缺失")
        return {}
    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    books = manifest.get("books") or []
    if manifest.get("schemaVersion") != 3:
        problems.append("schemaVersion != 3")
    if len(books) != 4:
        problems.append(f"books 数量 {len(books)} != 4")
    for entry in books:
        targets = [("pack", entry)]
        if "usOnly" in (entry.get("variants") or {}):
            us = entry["variants"]["usOnly"]
            targets.append(("usOnly", {"packUrl": us["packUrl"], "sizeBytes": us["sizeBytes"], "sha256": us["sha256"]}))
        for label, t in targets:
            p = dist_dir / t["packUrl"]
            if not p.exists():
                problems.append(f"book{entry['bookId']}.{label} 文件缺失 {t['packUrl']}")
                continue
            if p.stat().st_size != t["sizeBytes"]:
                problems.append(f"book{entry['bookId']}.{label} sizeBytes 不一致")
            if sha256_file(p) != t["sha256"]:
                problems.append(f"book{entry['bookId']}.{label} sha256 不一致")
    add_check(checks, "manifest:校验通过", not problems, problems[:6] or {"books": len(books)})
    return manifest


def validate_words(pack: dict, checks: list[dict]) -> dict:
    """词表门禁（M3）：数量/结构/释义/音标/例句子串/闭集出现/去重 + 全课覆盖。"""
    from .word_validate import validate_pack_words

    key = pack["packKey"]
    violations, stats = validate_pack_words(pack)
    add_check(
        checks,
        f"{key}:词表门禁（数量/释义/音标/例句/去重）",
        not violations,
        violations[:8] or {"words": stats["words"], "lessonsWithWords": stats["lessonsWithWords"]},
    )
    add_check(
        checks,
        f"{key}:词表覆盖全部课次",
        not stats["empty"],
        stats["empty"][:10] or {"lessons": len(pack.get("lessons") or []), "words": stats["words"]},
    )
    return stats

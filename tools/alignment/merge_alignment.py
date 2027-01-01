"""把 tools/alignment 的对齐产物合入 pack.json，并提供构建期对齐校验。

pack.json 新课（dataVersion 5）字段约定：

```jsonc
lesson.alignment = {
  "us": { "source": "asr-v1", "model": "...", "confidence": 0.98,
          "sentences": [{"seq": 1, "startMs": 430, "endMs": 2670, "conf": 0.97}],
          "words": [{"sentenceSeq": 1, "seq": 1, "word": "lesson", "startMs": 430, "endMs": 1350}],
          "silences": [{"startMs": 0, "endMs": 430}] },
  "uk": { ... 独立对齐 ... }
}
```

同时把美音对齐结果写入 ``sentences[].startMs/endMs/alignConf``（App 主时间轴），
英音写入 ``sentences[].ukStartMs/ukEndMs``；``lrcStartMs/lrcEndMs`` 保留原始 LRC 备查。
旧版 pack（无 alignment 字段）App 仍可导入并回退 LRC / 英音缩放。
"""

from __future__ import annotations

from pathlib import Path

VOICES = ("us", "uk")


def compact_alignment(voice_alignment: dict) -> dict:
    """裁剪对齐产物为 pack.json 所需字段（去掉 stats/warnings 等调试信息）。"""
    return {
        "source": voice_alignment.get("source", "asr-v1"),
        "model": voice_alignment.get("model"),
        "confidence": voice_alignment.get("confidence", 0.0),
        "sentences": [
            {
                "seq": s["seq"],
                "startMs": int(s["startMs"]),
                "endMs": int(s["endMs"]),
                "conf": s.get("conf"),
            }
            for s in voice_alignment.get("sentences", [])
        ],
        "words": [
            {
                "sentenceSeq": w["sentenceSeq"],
                "seq": w["seq"],
                "word": w["word"],
                "startMs": int(w["startMs"]),
                "endMs": int(w["endMs"]),
            }
            for w in voice_alignment.get("words", [])
        ],
        "silences": [
            {"startMs": int(s["startMs"]), "endMs": int(s["endMs"])}
            for s in voice_alignment.get("silences", [])
        ],
    }


def apply_alignment_to_pack(pack: dict, book_alignment: dict | None) -> dict:
    """把单册对齐产物合入 pack。返回统计 {lessons, us, uk, missing}。"""
    stats = {"lessons": 0, "us": 0, "uk": 0, "missing": []}
    lessons_al = (book_alignment or {}).get("lessons", {})
    for lesson in pack.get("lessons", []):
        lid = str(lesson["id"])
        entry = lessons_al.get(lid) or {}
        us = entry.get("us")
        uk = entry.get("uk")
        stats["lessons"] += 1
        if not us or not uk:
            stats["missing"].append(lid)
            continue
        stats["us"] += 1
        stats["uk"] += 1
        lesson["alignment"] = {
            "us": compact_alignment(us),
            "uk": compact_alignment(uk),
        }
        lesson["alignSource"] = "asr-v1"
        lesson["alignConfidence"] = us.get("confidence", 0.0)
        us_by_seq = {int(s["seq"]): s for s in us.get("sentences", [])}
        uk_by_seq = {int(s["seq"]): s for s in uk.get("sentences", [])}
        for sent in lesson.get("sentences", []):
            seq = int(sent["seq"])
            us_s = us_by_seq.get(seq)
            uk_s = uk_by_seq.get(seq)
            if us_s is not None:
                sent["startMs"] = int(us_s["startMs"])
                sent["endMs"] = int(us_s["endMs"])
                sent["alignConf"] = us_s.get("conf")
            if uk_s is not None:
                sent["ukStartMs"] = int(uk_s["startMs"])
                sent["ukEndMs"] = int(uk_s["endMs"])
    return stats


def validate_pack_alignment(pack: dict, checks: list, add_check) -> None:
    """构建期对齐断言：每课双语对齐齐全、句边界合法、英音不越界、词在句内。

    ``add_check(checks, name, ok, actual)`` 与 ``tools/data_pipeline/pipeline/validate.py`` 一致。
    """
    key = f"NCE{pack['bookId']}"
    lessons = pack.get("lessons", [])
    missing_voices: list[str] = []
    bad_bounds: list[str] = []
    uk_overflow: list[str] = []
    words_outside: list[str] = []
    identical_uk = 0
    for lesson in lessons:
        lid = lesson["id"]
        al = lesson.get("alignment") or {}
        for voice in VOICES:
            if not al.get(voice) or not al[voice].get("sentences"):
                missing_voices.append(f"{lid}:{voice}")
        us = al.get("us")
        uk = al.get("uk")
        sentences = lesson.get("sentences", [])
        if not sentences:
            bad_bounds.append(f"{lid}:empty")
            continue
        for voice, obj in (("us", us), ("uk", uk)):
            if not obj:
                continue
            sents = obj.get("sentences", [])
            if len(sents) != len(sentences):
                bad_bounds.append(f"{lid}:{voice}:count")
                continue
            for i, s in enumerate(sents):
                if not (int(s["endMs"]) > int(s["startMs"]) >= 0):
                    bad_bounds.append(f"{lid}:{voice}:{s['seq']}")
                if i + 1 < len(sents) and int(s["endMs"]) > int(sents[i + 1]["startMs"]) + 50:
                    bad_bounds.append(f"{lid}:{voice}:{s['seq']}:overlap")
            dur = int(lesson.get("ukDurationMs") or lesson.get("durationMs") or 0) if voice == "uk" else int(lesson.get("durationMs") or 0)
            if dur and int(sents[-1]["startMs"]) > dur:
                if voice == "uk":
                    uk_overflow.append(str(lid))
                else:
                    bad_bounds.append(f"{lid}:us:last_overflow")
            # 词级时间戳须落在所属句区间内
            by_seq = {int(s["seq"]): s for s in sents}
            for w in obj.get("words", []):
                ss = by_seq.get(int(w["sentenceSeq"]))
                if ss is None or int(w["startMs"]) < int(ss["startMs"]) or int(w["endMs"]) > int(ss["endMs"]):
                    words_outside.append(f"{lid}:{voice}:{w['sentenceSeq']}:{w['seq']}")
                    break
        if us and uk:
            same = all(
                int(a["startMs"]) == int(b["startMs"]) and int(a["endMs"]) == int(b["endMs"])
                for a, b in zip(us["sentences"], uk["sentences"])
            )
            if same:
                identical_uk += 1
    add_check(checks, f"{key}:美音/英音对齐齐全（每课双语）", not missing_voices, {"lessons": len(lessons), "missing": missing_voices[:10]})
    add_check(checks, f"{key}:对齐句边界单调且不越界", not bad_bounds, {"bad": bad_bounds[:10]})
    add_check(checks, f"{key}:英音末句起点 <= ukDurationMs", not uk_overflow, {"overflow": uk_overflow[:10]})
    add_check(checks, f"{key}:词级时间戳落在所属句区间内", not words_outside, {"bad": words_outside[:10]})
    add_check(checks, f"{key}:英音为独立对齐（非复用美音时间轴）", identical_uk == 0, {"identicalLessons": identical_uk})

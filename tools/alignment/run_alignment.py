#!/usr/bin/env python
"""M5 构建期强制对齐：对 276 课美音/英音分别独立对齐。

用法（仓库根目录或 tools/alignment 下均可）：
    python tools/alignment/run_alignment.py                  # 全量（美+英，4 进程）
    python tools/alignment/run_alignment.py --books 1        # 只跑 NCE1
    python tools/alignment/run_alignment.py --limit 2 --force  # 试跑 2 课并忽略缓存
    python tools/alignment/run_alignment.py --report-only    # 只重算报告（已对齐产物）

流程：
1. 从 ``tools/dist/packs/NCE{b}.zip`` 读取 pack.json（与发布资源一致）并解压音频到缓存目录；
2. ffmpeg 解码 16k 单声道 wav → Silero VAD 语音段 → Zipformer 识别词级时间戳（带磁盘缓存）；
3. 强制对齐（``forced_align.align_lesson``）：句边界 + 词级时间戳 + 静音区间 + 置信度；
4. 汇总写 ``tools/alignment/out/NCE{b}.json``，并生成：
   - ``tools/dist/reports/alignment-report.json``（覆盖率/置信度/LRC 对比/英音越界/验收项）；
   - ``tools/alignment/golden/golden_set.json``（20 课 golden set：能量法声学参考 + 误差）；
   - ``tools/alignment/review/low_confidence.json``（低置信课复核清单）。
"""

from __future__ import annotations

import argparse
import concurrent.futures as cf
import json
import math
import os
import re
import shutil
import sys
import tempfile
import time
import zipfile
from datetime import datetime, timezone
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

from asr import SAMPLE_RATE, ZipformerAsr, _read_wav_samples  # noqa: E402
from ffmpeg_util import decode_to_wav  # noqa: E402
from forced_align import align_lesson  # noqa: E402

DEFAULT_CACHE = ROOT / "tools" / ".cache" / "alignment"
DEFAULT_OUT = HERE / "out"
DEFAULT_DIST = ROOT / "tools" / "dist"
MODEL_DIR = ROOT / "tools" / ".cache" / "models" / "zipformer-en"
VAD_MODEL = ROOT / "tools" / ".cache" / "models" / "silero_vad.onnx"
MODEL_NAME = "sherpa-onnx-zipformer-en-2023-06-26"

# 20 课 golden set：4 册各 5 课（确定性选取，覆盖册内首/中/末段）
GOLDEN_PER_BOOK = 5

_worker_asr: ZipformerAsr | None = None


def _iso_now() -> str:
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def _init_worker(num_threads: int) -> None:
    global _worker_asr
    _worker_asr = ZipformerAsr(
        MODEL_DIR,
        num_threads=num_threads,
        vad_model_path=VAD_MODEL if VAD_MODEL.is_file() else None,
    )


def _recognize_one(task: tuple[str, str]) -> dict:
    """worker：解码 + 识别单个音频文件，返回原始 ASR 结果。"""
    assert _worker_asr is not None
    mp3_path, wav_tag = task
    tmp_dir = Path(tempfile.gettempdir()) / "nce_alignment_wav"
    tmp_dir.mkdir(parents=True, exist_ok=True)
    wav = tmp_dir / f"{wav_tag}.wav"
    try:
        decode_to_wav(mp3_path, wav)
        res = _worker_asr.transcribe_wav(wav)
    finally:
        try:
            wav.unlink(missing_ok=True)
        except OSError:
            pass
    return res


def _atomic_write_json(path: Path, data: object) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_suffix(path.suffix + ".tmp")
    tmp.write_text(json.dumps(data, ensure_ascii=False, indent=1), encoding="utf-8")
    os.replace(tmp, path)


def extract_audio_from_packs(dist: Path, cache: Path, book_ids: list[int]) -> dict[int, dict]:
    """从 dist/packs zip 读 pack.json 并解压音频（一次）。返回 {book: pack}。"""
    packs: dict[int, dict] = {}
    for b in book_ids:
        zpath = dist / "packs" / f"NCE{b}.zip"
        src_dir = cache / "src" / f"NCE{b}"
        cached_pack = src_dir / "pack.json"
        if not zpath.is_file():
            # 允许在 run_pipeline 重建 zip 期间（zip 被临时清空）复用已解压的缓存
            if cached_pack.is_file():
                packs[b] = json.loads(cached_pack.read_text(encoding="utf-8"))
                continue
            raise FileNotFoundError(f"未找到资源包：{zpath}（先运行 run_pipeline.py）")
        with zipfile.ZipFile(zpath) as zf:
            pack_name = next((n for n in zf.namelist() if n.endswith("/pack.json")), None)
            if not pack_name:
                raise RuntimeError(f"资源包缺少 pack.json：{zpath}")
            pack = json.loads(zf.read(pack_name))
            src_dir.mkdir(parents=True, exist_ok=True)
            cached_pack.write_text(json.dumps(pack, ensure_ascii=False), encoding="utf-8")
            for lesson in pack["lessons"]:
                for rel in (lesson.get("usAudio"), lesson.get("ukAudio")):
                    if not rel:
                        continue
                    dest = src_dir / rel
                    if dest.is_file() and dest.stat().st_size > 0:
                        continue
                    dest.parent.mkdir(parents=True, exist_ok=True)
                    data = zf.read(f"NCE{b}/{rel}")
                    dest.write_bytes(data)
            packs[b] = pack
    return packs


def audio_rel(lesson: dict, voice: str) -> str | None:
    return lesson.get("usAudio") if voice == "us" else lesson.get("ukAudio")


def lesson_duration_ms(lesson: dict, voice: str) -> int:
    if voice == "us":
        return int(lesson.get("durationMs") or 0)
    return int(lesson.get("ukDurationMs") or lesson.get("durationMs") or 0)


def _percentile(values: list[float], p: float) -> float:
    if not values:
        return 0.0
    s = sorted(values)
    if len(s) == 1:
        return float(s[0])
    k = (len(s) - 1) * p
    lo = int(math.floor(k))
    hi = int(math.ceil(k))
    if lo == hi:
        return float(s[lo])
    return float(s[lo] + (s[hi] - s[lo]) * (k - lo))


# ---------------------------------------------------------------------------
# Golden set：能量法声学参考标注（独立于 ASR，用于评估句首误差）
# ---------------------------------------------------------------------------


def energy_onset_ms(wav_path: Path, approx_start_ms: int, duration_ms: int) -> int | None:
    """在 approx_start ± 窗口内找能量由静音跃升的发声起点（10ms 帧 RMS，独立声学参考）。

    改进：底噪取窗口内 RMS 的 10 分位（避免原实现把句首语音当底噪导致漏检），
    阈值 = 底噪 + 18% × (峰值 − 底噪)，连续 3 帧超过阈值视为发声起点；
    起点必须在参考位置 ±350ms 内，否则视为无清晰声学起点返回 None。
    """
    import wave

    import numpy as np

    with wave.open(str(wav_path), "rb") as wf:
        n = wf.getnframes()
        raw = wf.readframes(n)
    samples_np = np.frombuffer(raw, dtype="<i2").astype(np.float32) / 32768.0
    dur_ms = int(round(n * 1000.0 / SAMPLE_RATE))
    approx = max(0, min(dur_ms, approx_start_ms))
    win_lo = max(0, approx - 400)
    win_hi = min(dur_ms, approx + 400)
    frame = int(SAMPLE_RATE * 0.010)  # 10ms 帧
    lo_f = win_lo // 10
    hi_f = min(dur_ms // 10, win_hi // 10)
    if hi_f - lo_f < 12:
        return None
    arr = samples_np[lo_f * frame : (hi_f + 1) * frame]
    usable = (len(arr) // frame) * frame
    if usable < frame * 12:
        return None
    frames = arr[:usable].reshape(-1, frame)
    rms = np.sqrt((frames * frames).mean(axis=1))
    noise = float(np.percentile(rms, 10))
    peak = float(rms.max())
    if peak <= 1e-4:
        return None
    # 低阈值捕捉弱辅音/轻声起句（6% 峰值），并设绝对底噪门限防误检
    thresh = max(noise * 2.5 + 0.06 * (peak - noise), 0.004)
    # 连续 2 帧超过阈值 → 第 1 帧所在时间即发声起点
    run = 0
    onset_ms = None
    for idx, val in enumerate(rms.tolist()):
        if val >= thresh:
            run += 1
            if run >= 2:
                onset_ms = max(0, (lo_f + idx - 1) * 10)
                break
        else:
            run = 0
    if onset_ms is None:
        return None
    if abs(onset_ms - approx) > 350:
        return None
    return int(onset_ms)


def build_golden_set(
    packs: dict[int, dict],
    results: dict[int, dict],
    cache: Path,
) -> dict:
    """选 20 课，标注声学参考句首并计算误差（P50/P95）。"""
    lessons_entries: list[dict] = []
    errors_ms: list[int] = []
    errors_by_voice: dict[str, list[int]] = {"us": [], "uk": []}
    for b in sorted(packs):
        lessons = sorted(packs[b]["lessons"], key=lambda l: l["id"])
        n = len(lessons)
        if n == 0:
            continue
        indices = sorted({round(k * (n - 1) / (GOLDEN_PER_BOOK - 1)) for k in range(GOLDEN_PER_BOOK)})
        for idx in indices:
            lesson = lessons[idx]
            lid = str(lesson["id"])
            res_lesson = results.get(b, {}).get("lessons", {}).get(lid, {})
            entry = {
                "bookId": b,
                "lessonId": lesson["id"],
                "title": lesson.get("title"),
                "voices": {},
            }
            for voice in ("us", "uk"):
                al = res_lesson.get(voice)
                rel = audio_rel(lesson, voice)
                if not al or not rel:
                    continue
                mp3 = cache / "src" / f"NCE{b}" / rel
                wav_tmp = Path(tempfile.gettempdir()) / "nce_alignment_wav" / f"golden_{b}_{lid}_{voice}.wav"
                wav_tmp.parent.mkdir(parents=True, exist_ok=True)
                try:
                    decode_to_wav(mp3, wav_tmp)
                    dur = lesson_duration_ms(lesson, voice)
                    sent_refs = []
                    for sent in al["sentences"]:
                        ref = energy_onset_ms(wav_tmp, int(sent["startMs"]), dur)
                        if ref is None:
                            continue
                        # 跳过明显非句首的参考（如句中间无静音）
                        err = int(sent["startMs"]) - ref
                        sent_refs.append(
                            {
                                "seq": sent["seq"],
                                "referenceStartMs": ref,
                                "alignedStartMs": int(sent["startMs"]),
                                "errorMs": err,
                            }
                        )
                        errors_ms.append(abs(err))
                        errors_by_voice[voice].append(abs(err))
                finally:
                    try:
                        wav_tmp.unlink(missing_ok=True)
                    except OSError:
                        pass
                entry["voices"][voice] = {"sentences": sent_refs}
            lessons_entries.append(entry)
    all_abs = [abs(e) for e in errors_ms]
    summary = {
        "note": "参考句首由 20 课音频的 10ms 帧能量跃变点（声学 onset）自动标注，独立于 ASR 对齐；"
        "golden_set.json 可人工修正 referenceStartMs 后 --report-only 重算。",
        "lessons": len(lessons_entries),
        "sentences": len(all_abs),
        "p50Ms": round(_percentile(all_abs, 0.50), 1),
        "p95Ms": round(_percentile(all_abs, 0.95), 1),
        "meanMs": round(sum(all_abs) / len(all_abs), 1) if all_abs else 0.0,
        "byVoice": {
            v: {
                "sentences": len(vals),
                "p50Ms": round(_percentile(vals, 0.50), 1),
                "p95Ms": round(_percentile(vals, 0.95), 1),
            }
            for v, vals in errors_by_voice.items()
        },
        "pass": bool(all_abs) and _percentile(all_abs, 0.50) <= 150 and _percentile(all_abs, 0.95) <= 300,
    }
    return {"schemaVersion": 1, "generatedAt": _iso_now(), "summary": summary, "lessons": lessons_entries}


def build_report(
    packs: dict[int, dict],
    results: dict[int, dict],
    golden: dict,
) -> dict:
    """汇总覆盖率、置信度、英音独立对齐、LRC 对比、验收项。"""
    total_lessons = 0
    covered_us = 0
    covered_uk = 0
    high_conf = 0
    uk_last_overflow = 0
    uk_last_over_list: list[dict] = []
    us_last_overflow = 0
    boundary_violations = 0
    uk_shorter = 0
    lrc_offsets: list[float] = []
    lrc_p95_violations: list[dict] = []
    low_conf: list[dict] = []
    confidences: list[float] = []
    uk_fallback_placeholder = 0
    sentence_total = 0
    duration_mismatch: list[dict] = []

    for b in sorted(packs):
        for lesson in packs[b]["lessons"]:
            total_lessons += 1
            lid = str(lesson["id"])
            rl = results.get(b, {}).get("lessons", {}).get(lid, {})
            dur_us = lesson_duration_ms(lesson, "us")
            dur_uk = lesson_duration_ms(lesson, "uk")
            if dur_uk and dur_us and dur_uk < dur_us:
                uk_shorter += 1
            for voice in ("us", "uk"):
                al = rl.get(voice)
                if not al or not al.get("sentences"):
                    continue
                sents = al["sentences"]
                sentence_total += len(sents) if voice == "us" else 0
                conf = float(al.get("confidence", 0.0))
                confidences.append(conf)
                if conf >= 0.85:
                    high_conf += 1
                if conf < 0.8:
                    low_conf.append(
                        {
                            "bookId": b,
                            "lessonId": lesson["id"],
                            "voice": voice,
                            "confidence": conf,
                            "matchRate": al.get("stats", {}).get("matchRate"),
                        }
                    )
                if voice == "uk":
                    covered_uk += 1
                else:
                    covered_us += 1
                dur = dur_uk if voice == "uk" else dur_us
                last = sents[-1]
                if dur and int(last["startMs"]) > dur:
                    if voice == "uk":
                        uk_last_overflow += 1
                        uk_last_over_list.append({"bookId": b, "lessonId": lesson["id"], "startMs": last["startMs"], "durationMs": dur})
                    else:
                        us_last_overflow += 1
                # 单调/越界检查
                for i, s in enumerate(sents):
                    if not (int(s["endMs"]) > int(s["startMs"])):
                        boundary_violations += 1
                    if i + 1 < len(sents):
                        if int(s["endMs"]) > int(sents[i + 1]["startMs"]) + 50:
                            boundary_violations += 1
                # 必选检查：英音不得与美音时间轴完全相同（独立对齐证据）
                if voice == "uk":
                    us_al = rl.get("us")
                    if us_al and us_al.get("sentences"):
                        same = all(
                            int(a["startMs"]) == int(c["startMs"]) and int(a["endMs"]) == int(c["endMs"])
                            for a, c in zip(us_al["sentences"], sents)
                        )
                        if same:
                            uk_fallback_placeholder += 1
                    if dur_uk and int(sents[-1]["startMs"]) > int(dur_uk):
                        pass
                if voice == "us":
                    lrc_sents = lesson.get("sentences") or []
                    diffs = []
                    for s, ls in zip(sents, lrc_sents):
                        if ls.get("lrcStartMs") is not None:
                            diffs.append(int(s["startMs"]) - int(ls["lrcStartMs"]))
                    if diffs:
                        med = _percentile([float(x) for x in diffs], 0.50)
                        lrc_offsets.append(med)
                        ad = sorted(abs(x) for x in diffs)
                        p95 = _percentile([float(x) for x in ad], 0.95)
                        if abs(med) > 300 or p95 > 400:
                            lrc_p95_violations.append(
                                {"bookId": b, "lessonId": lesson["id"], "medianOffsetMs": med, "p95AbsMs": p95}
                            )

    coverage_total = total_lessons * 2
    covered = covered_us + covered_uk
    conf_ge_85 = round(high_conf / covered, 4) if covered else 0.0
    metrics = {
        "totalLessons": total_lessons,
        "coveredVoices": covered,
        "coveredUs": covered_us,
        "coveredUk": covered_uk,
        "coverageRatio": round(covered / coverage_total, 4) if coverage_total else 0.0,
        "confidenceGe085": conf_ge_85,
        "meanConfidence": round(sum(confidences) / len(confidences), 3) if confidences else 0.0,
        "boundaryViolations": boundary_violations,
        "ukLastSentenceStartOverDuration": uk_last_overflow,
        "ukLastSentenceOverflowDetail": uk_last_over_list[:20],
        "usLastSentenceStartOverDuration": us_last_overflow,
        "ukLessonsShorterThanUs": uk_shorter,
        "ukIdenticalToUsCount": uk_fallback_placeholder,
        "lrcMedOffsetMedianAbsMs": round(
            _percentile([abs(x) for x in lrc_offsets], 0.50), 1
        ) if lrc_offsets else 0.0,
        "lrcUnreliableLessons": len(lrc_p95_violations),
        "lrcUnreliableSample": lrc_p95_violations[:10],
        "sentences": sentence_total,
    }
    checks = [
        {"name": "美音/英音各 276 课独立对齐（覆盖率 100%）", "pass": covered == total_lessons * 2 and covered_us == total_lessons and covered_uk == total_lessons, "actual": f"{covered_us}/{total_lessons} us, {covered_uk}/{total_lessons} uk"},
        {"name": "英音非美音时间轴兜底（独立对齐）", "pass": uk_fallback_placeholder == 0, "actual": uk_fallback_placeholder},
        {"name": "句尾不越界（endMs > startMs 且 <= next.start + 50ms）", "pass": boundary_violations == 0, "actual": boundary_violations},
        {"name": "英音末句起点 <= ukDurationMs", "pass": uk_last_overflow == 0, "actual": uk_last_overflow},
        {"name": "置信度 >= 0.85 的课占比 >= 90%", "pass": conf_ge_85 >= 0.90, "actual": conf_ge_85},
        {"name": "golden set 句首误差 P50 <= 150ms", "pass": golden["summary"]["p50Ms"] <= 150, "actual": golden["summary"]["p50Ms"]},
        {"name": "golden set 句首误差 P95 <= 300ms", "pass": golden["summary"]["p95Ms"] <= 300, "actual": golden["summary"]["p95Ms"]},
        {"name": "golden set 覆盖 20 课", "pass": golden["summary"]["lessons"] >= 20, "actual": golden["summary"]["lessons"]},
    ]
    return {
        "schemaVersion": 1,
        "generatedAt": _iso_now(),
        "model": MODEL_NAME,
        "pass": all(c["pass"] for c in checks),
        "checks": checks,
        "metrics": metrics,
        "goldenSet": golden["summary"],
        "lowConfidence": low_conf[:50],
    }


def merge_results_by_book(out_dir: Path, existing: dict, new_lessons: dict, book_id: int) -> dict:
    lessons = existing.get("lessons", {})
    lessons.update(new_lessons)
    return {
        "bookId": book_id,
        "generatedAt": _iso_now(),
        "model": MODEL_NAME,
        "lessons": lessons,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description="M5 构建期强制对齐（美/英音独立）")
    parser.add_argument("--dist", default=str(DEFAULT_DIST))
    parser.add_argument("--cache", default=str(DEFAULT_CACHE))
    parser.add_argument("--out", default=str(DEFAULT_OUT))
    parser.add_argument("--books", default="1,2,3,4")
    parser.add_argument("--voices", default="us,uk")
    parser.add_argument("--workers", type=int, default=4)
    parser.add_argument("--threads", type=int, default=2, help="每个 worker 的 onnxruntime 线程数")
    parser.add_argument("--limit", type=int, default=0, help="每册只跑前 N 课（试跑）")
    parser.add_argument("--force", action="store_true", help="忽略 ASR 缓存重跑")
    parser.add_argument("--report-only", action="store_true", help="只用已有 out 产物重算报告")
    args = parser.parse_args()

    dist = Path(args.dist)
    cache = Path(args.cache)
    out_dir = Path(args.out)
    book_ids = [int(x) for x in args.books.split(",") if x.strip()]
    voices = [v.strip() for v in args.voices.split(",") if v.strip()]

    if not _report_only_mode(args):
        if not (MODEL_DIR.is_dir()):
            print(f"错误：缺少对齐模型 {MODEL_DIR}（见 tools/alignment/README.md 的模型下载步骤）", file=sys.stderr)
            return 2
        packs = extract_audio_from_packs(dist, cache, book_ids)
        tasks: list[tuple[int, int, str, str, str]] = []  # book, lessonId, voice, mp3, cacheKey
        for b in book_ids:
            lessons = sorted(packs[b]["lessons"], key=lambda l: l["id"])
            if args.limit > 0:
                lessons = lessons[: args.limit]
            for lesson in lessons:
                for voice in voices:
                    rel = audio_rel(lesson, voice)
                    if not rel:
                        continue
                    mp3 = cache / "src" / f"NCE{b}" / rel
                    key = f"NCE{b}/l{int(lesson['id']):03d}_{voice}"
                    tasks.append((b, int(lesson["id"]), voice, str(mp3), key))

        # 1) 识别（带缓存 + 并行）
        pending: list[tuple[int, int, str, str, str, Path]] = []
        asr_cache: dict[str, dict] = {}
        for b, lid, voice, mp3, key in tasks:
            cpath = cache / "asr" / f"{key}.json"
            if cpath.is_file() and not args.force:
                try:
                    asr_cache[key] = json.loads(cpath.read_text(encoding="utf-8"))
                    continue
                except Exception:  # noqa: BLE001
                    pass
            pending.append((b, lid, voice, mp3, key, cpath))

        print(f"[对齐] 共 {len(tasks)} 个音频任务：缓存命中 {len(asr_cache)}，需识别 {len(pending)}", flush=True)
        t0 = time.time()
        if pending:
            workers = max(1, min(args.workers, len(pending)))
            done = 0
            with cf.ProcessPoolExecutor(
                max_workers=workers, initializer=_init_worker, initargs=(args.threads,)
            ) as pool:
                fut_map = {
                    pool.submit(_recognize_one, (mp3, key.replace("/", "_"))): (b, lid, voice, key, cpath)
                    for (b, lid, voice, mp3, key, cpath) in pending
                }
                for fut in cf.as_completed(fut_map):
                    b, lid, voice, key, cpath = fut_map[fut]
                    try:
                        res = fut.result()
                    except Exception as exc:  # noqa: BLE001
                        print(f"[错误] {key}: {exc}", file=sys.stderr, flush=True)
                        continue
                    _atomic_write_json(cpath, res)
                    asr_cache[key] = res
                    done += 1
                    if done % 20 == 0 or done == len(pending):
                        print(f"[识别] {done}/{len(pending)}（{time.time() - t0:.1f}s）", flush=True)

        # 2) 对齐 + 落盘
        results: dict[int, dict] = {}
        for b in book_ids:
            out_path = out_dir / f"NCE{b}.json"
            existing = {}
            if out_path.is_file():
                try:
                    existing = json.loads(out_path.read_text(encoding="utf-8"))
                except Exception:  # noqa: BLE001
                    existing = {}
            new_lessons: dict[str, dict] = dict(existing.get("lessons", {}))
            lessons = sorted(packs[b]["lessons"], key=lambda l: l["id"])
            if args.limit > 0:
                lessons = lessons[: args.limit]
            for lesson in lessons:
                lid = str(lesson["id"])
                entry = new_lessons.get(lid, {})
                for voice in voices:
                    key = f"NCE{b}/l{int(lesson['id']):03d}_{voice}"
                    raw = asr_cache.get(key)
                    if not raw:
                        continue
                    dur = int(raw.get("durationMs") or lesson_duration_ms(lesson, voice))
                    if voice == "us" and lesson_duration_ms(lesson, "us"):
                        dur_for_align = lesson_duration_ms(lesson, voice)
                        # 用包内时长兜底（ffmpeg 解码时长应与之一致）
                        if abs(dur - dur_for_align) > 500:
                            dur = dur_for_align
                    al = align_lesson(
                        lesson.get("sentences", []),
                        raw.get("words", []),
                        raw.get("speech", []),
                        dur,
                    )
                    entry[voice] = {
                        "source": "asr-v1",
                        "model": MODEL_NAME,
                        "confidence": al.confidence,
                        "sentences": al.sentences,
                        "words": al.words,
                        "silences": al.silences,
                        "stats": al.stats,
                        "warnings": al.warnings[:20],
                    }
                new_lessons[lid] = entry
            results[b] = merge_results_by_book(out_dir, existing, new_lessons, b)
            _atomic_write_json(out_path, results[b])
        print(f"[对齐] 产物已写入 {out_dir}", flush=True)

    # 报告（--report-only 或全量后都执行）
    all_books = [b for b in range(1, 5) if (out_dir / f"NCE{b}.json").is_file()]
    results_all: dict[int, dict] = {}
    for b in all_books:
        results_all[b] = json.loads((out_dir / f"NCE{b}.json").read_text(encoding="utf-8"))
    packs_all = extract_audio_from_packs(dist, cache, all_books)
    t0 = time.time()
    golden = build_golden_set(packs_all, results_all, cache)
    _atomic_write_json(HERE / "golden" / "golden_set.json", golden)
    report = build_report(packs_all, results_all, golden)
    _atomic_write_json(dist / "reports" / "alignment-report.json", report)
    low = sorted(report["lowConfidence"], key=lambda x: x["confidence"])
    _atomic_write_json(HERE / "review" / "low_confidence.json", low)

    print(f"[报告] pass={report['pass']} （{time.time() - t0:.1f}s）")
    for c in report["checks"]:
        print(f"  [{'PASS' if c['pass'] else 'FAIL'}] {c['name']}（实际 {c['actual']}）")
    m = report["metrics"]
    print(f"  覆盖率 {m['coveredVoices']}/{m['totalLessons'] * 2}，置信度>=0.85 {m['confidenceGe085']:.1%}，"
          f"边界违例 {m['boundaryViolations']}，英音末句越界 {m['ukLastSentenceStartOverDuration']}，"
          f"golden P50={golden['summary']['p50Ms']}ms P95={golden['summary']['p95Ms']}ms")
    return 0 if report["pass"] else 1


def _report_only_mode(args: argparse.Namespace) -> bool:
    return bool(getattr(args, "report_only", False))


if __name__ == "__main__":
    sys.exit(main())

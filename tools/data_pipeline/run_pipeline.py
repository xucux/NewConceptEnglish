#!/usr/bin/env python
"""M1 数据管线：v2 离线资源 → v3 资源包（manifest + 分册 zip + 校验报告）。

用法（在仓库任意位置执行均可）：
    python tools/data_pipeline/run_pipeline.py
    python tools/data_pipeline/run_pipeline.py --variants full,us --keep-staging
"""

from __future__ import annotations

import argparse
import json
import shutil
import sys
import time
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent
ROOT = SCRIPT_DIR.parents[1]
sys.path.insert(0, str(SCRIPT_DIR))
sys.path.insert(0, str(ROOT / "tools" / "alignment"))

from pipeline import normalize, package, validate, word_generate  # noqa: E402
try:  # M5：构建期对齐产物合入（tools/alignment）
    import merge_alignment  # noqa: E402
except Exception:  # noqa: BLE001
    merge_alignment = None

DEFAULT_SOURCE = ROOT / "learn_data" / "v2"
DEFAULT_OUT = ROOT / "tools" / "dist"
EXPECTED_TOTAL_LESSONS = 276


def _p(msg: str) -> None:
    print(msg, flush=True)


def main() -> int:
    parser = argparse.ArgumentParser(description="v2 → v3 资源包构建")
    parser.add_argument("--source", default=str(DEFAULT_SOURCE), help="v2 资源目录（含 learn_data_parsed.json）")
    parser.add_argument("--out", default=str(DEFAULT_OUT), help="输出目录（dist）")
    parser.add_argument("--variants", default="full,us", help="打包变体：full（美+英）、us（仅美音）")
    parser.add_argument("--data-version", type=int, default=6)
    parser.add_argument("--min-app-version", default="0.1.0")
    parser.add_argument("--latest-app-version", default="0.2.0")
    parser.add_argument(
        "--words-file",
        default=None,
        help="词表文件（默认自动读取 <out>/words/wordlists.json；不存在则 pack 内 words 为空）",
    )
    parser.add_argument("--require-words", action="store_true", help="必须存在词表文件并把词表门禁作为必过项")
    parser.add_argument("--keep-staging", action="store_true", help="保留 .staging 目录（默认打包后删除）")
    parser.add_argument(
        "--covers-dir",
        default=str(SCRIPT_DIR / "assets" / "covers"),
        help="随包封面目录（NCE{bookId}.jpg；存在则封装进资源包 coverFile=cover.jpg）",
    )
    parser.add_argument(
        "--alignment-dir",
        default=str(ROOT / "tools" / "alignment" / "out"),
        help="M5 对齐产物目录（NCE*.json；存在则合入 pack.json）",
    )
    parser.add_argument("--require-alignment", action="store_true", help="必须存在对齐产物并作为必过校验项")
    args = parser.parse_args()

    source = Path(args.source).resolve()
    out = Path(args.out).resolve()
    variants = [v.strip() for v in args.variants.split(",") if v.strip()]
    unknown = [v for v in variants if v not in ("full", "us")]
    if unknown:
        _p(f"未知 variants: {unknown}（可选 full,us）")
        return 2
    out.mkdir(parents=True, exist_ok=True)

    # 词表（M3）：默认自动读取 run_word_pipeline.py 的产物
    words_file = Path(args.words_file).resolve() if args.words_file else (out / "words" / "wordlists.json")
    words_bundle = None
    if words_file.exists():
        try:
            words_bundle = word_generate.load_wordlists(words_file)
        except Exception as exc:  # noqa: BLE001
            _p(f"错误：词表文件解析失败：{words_file}（{exc}）")
            return 2
    elif args.require_words:
        _p(f"错误：--require-words 但未找到词表文件 {words_file}")
        _p("       先运行：python tools/data_pipeline/run_word_pipeline.py --provider auto")
        return 2

    # M5 对齐产物（tools/alignment/run_alignment.py）：每册一个 NCE{b}.json
    alignment_dir = Path(args.alignment_dir).resolve()
    alignments: dict[int, dict] = {}
    if alignment_dir.is_dir():
        for b in range(1, 5):
            ap = alignment_dir / f"NCE{b}.json"
            if ap.is_file():
                try:
                    alignments[b] = json.loads(ap.read_text(encoding="utf-8"))
                except Exception as exc:  # noqa: BLE001
                    _p(f"警告：对齐产物解析失败 {ap}（{exc}）")
    if args.require_alignment and (merge_alignment is None or len(alignments) < 4):
        _p("错误：--require-alignment 但缺少完整对齐产物（先运行 python tools/alignment/run_alignment.py）")
        return 2

    t0 = time.time()
    checks: list[dict] = []
    fixes: dict = {}
    alignment_summary: dict[str, dict] = {}

    # 1. 读取 v2
    _p("[1/6] 读取 v2 数据 ...")
    books = normalize.load_v2(source)
    before_lessons = sum(len(b["book_lessons"]) for b in books)
    before_sentences = sum(len(l["sentences"]) for b in books for l in b["book_lessons"])
    _p(f"      {len(books)} 册 / {before_lessons} 课 / {before_sentences} 句（补录与断句合并前）")

    # 2. 补录缺失课（D6）
    _p("[2/6] 补录缺失课次（D6）...")
    backfill_reports = normalize.backfill_missing_lessons(books, source)
    for r in backfill_reports:
        _p(f"      + NCE{r['bookId']} 第 {r['lessonId']} 课《{r['title']}》{r['sentences']} 句 ← {r['lrcFile']}")
    total_lessons = sum(len(b["book_lessons"]) for b in books)
    _p(f"      补录后共 {total_lessons} 课")
    fixes["backfill"] = backfill_reports
    validate.add_check(checks, f"总课次数={EXPECTED_TOTAL_LESSONS}", total_lessons == EXPECTED_TOTAL_LESSONS, total_lessons)
    validate.add_check(
        checks,
        "NCE2 第 4 课已补录",
        any(b["book_id"] == 2 and any(l["id"] == 4 for l in b["book_lessons"]) for b in books),
        backfill_reports or "已存在",
    )

    # 清理旧的 pack 产物，避免残留旧版本 zip
    packs_dir = out / "packs"
    if packs_dir.exists():
        for old in packs_dir.glob("*.zip"):
            old.unlink()

    stats_books: list[dict] = []
    all_merges: list[dict] = []
    remap_summary: dict[str, dict] = {}
    manifest_entries: list[dict] = []
    packages_meta: dict[str, dict] = {}
    title_sentences = 0
    d3_filled = 0
    sentence_total = 0
    uk_shorter = 0
    uk_overflow = 0
    words_summary: dict[str, dict] = {}

    # 3~5. 逐册：重映射 → 清洗 → 生成 → 暂存 → 打包 → 校验
    for book in books:
        book_id = book["book_id"]
        key = f"NCE{book_id}"
        _p(f"[3/6] {key}: 重映射音频 / 断句合并 / 生成 pack ...")

        audio = normalize.remap_audio(book, source)
        remap_summary[key] = {
            "lessons": len(book["book_lessons"]),
            "usFiles": audio["usCount"],
            "ukFiles": audio["ukCount"],
            "matched": len(audio["files"]),
            "errors": audio["errors"],
            "unclaimed": audio["unclaimed"],
        }
        validate.add_check(
            checks,
            f"{key}:音频文件全部匹配(美/英)",
            not audio["errors"] and len(audio["files"]) == len(book["book_lessons"]),
            audio["errors"][:5] or {"matched": len(audio["files"])},
        )
        validate.add_check(
            checks,
            f"{key}:磁盘 mp3 无遗漏(美/英)",
            not audio["unclaimed"]["us"] and not audio["unclaimed"]["uk"],
            audio["unclaimed"] or {"us": audio["usCount"], "uk": audio["ukCount"]},
        )
        if audio["errors"]:
            # 音频未匹配全时不继续打包该册（仍继续校验其它册，最终 exit 1）
            continue

        cover_src = Path(args.covers_dir) / f"{key}.jpg"
        has_cover = cover_src.is_file()
        built = normalize.build_pack(
            book,
            audio,
            args.data_version,
            cover_file="cover.jpg" if has_cover else None,
        )
        pack = built["pack"]
        audio_facts = built["audioFacts"]
        for rec in built["mergeRecords"]:
            rec["bookId"] = book_id
        # M3：词表注入（在 stage/zip 之前，pack.json 与 zip 都会带上 words）
        if words_bundle is not None:
            words_summary[key] = word_generate.apply_words_to_pack(pack, words_bundle)

        # M5：强制对齐注入（美/英双口音独立对齐，在 stage/zip 之前）
        if merge_alignment is not None and alignments.get(book_id):
            astat = merge_alignment.apply_alignment_to_pack(pack, alignments[book_id])
            alignment_summary[key] = astat
            if args.require_alignment or not astat["missing"]:
                merge_alignment.validate_pack_alignment(pack, checks, validate.add_check)
            else:
                validate.add_check(
                    checks,
                    f"{key}:强制对齐覆盖完整",
                    False,
                    {"missing": astat["missing"][:10]},
                )
        elif args.require_alignment:
            validate.add_check(checks, f"{key}:强制对齐覆盖完整", False, "缺少对齐产物")

        # 预先做一次纯内存校验（staging 文件存在性在暂存后再验）
        staging = package.stage_pack(
            out,
            pack,
            audio["files"],
            cover_src=cover_src if has_cover else None,
        )
        book_stats = validate.validate_pack(
            pack,
            audio_facts,
            normalize.EXPECTED_LESSONS[book_id],
            staging,
            checks,
        )
        if words_bundle is not None:
            validate.validate_words(pack, checks)
        stats_books.append(book_stats)

        # NCE2 第 4 课专项校验
        if book_id == 2:
            l4 = next((l for l in pack["lessons"] if l["id"] == 4), None)
            ok_l4 = (
                l4 is not None
                and l4["title"] == "An Exciting Trip"
                and len(l4["sentences"]) == 10
                and l4["sentences"][0]["en"].startswith("Why is Tim finding this trip exciting?")
                and l4["sentences"][-1]["en"].endswith("very exciting.")
            )
            validate.add_check(
                checks,
                "NCE2 L4 内容校验（An Exciting Trip / 10 句 / 首尾句）",
                ok_l4,
                {
                    "title": l4["title"] if l4 else None,
                    "sentences": len(l4["sentences"]) if l4 else 0,
                }
                if l4
                else None,
            )

        _p(f"[4/6] {key}: 打包 zip（variants={','.join(variants)}）...")
        metas = package.zip_pack(out, pack, staging, variants)
        for variant, meta in metas.items():
            validate.validate_zip(out, meta, pack, checks)
            _p(
                f"      {meta['fileName']}: {meta['sizeBytes'] / 1048576:.1f} MB, "
                f"sha256={meta['sha256'][:12]}…, entries={meta['entries']}"
            )

        manifest_entries.append(package.build_manifest_entry(pack, metas, args.data_version))
        packages_meta[key] = metas

        all_merges.extend(built["mergeRecords"])
        title_sentences += book_stats["titleSentences"]
        sentence_total += book_stats["sentences"]
        uk_shorter += book_stats["ukShorterThanUs"]
        uk_overflow += book_stats["ukLrcOverflow"]
        d3_filled += sum(
            1 for l in pack["lessons"] for s in l["sentences"] if s.get("lrcEndMs") is None
        )

        if not args.keep_staging:
            shutil.rmtree(staging, ignore_errors=True)

    # 6. manifest + 报告
    _p("[5/6] 写入 manifest.json ...")
    manifest = package.write_manifest(
        out,
        manifest_entries,
        args.data_version,
        args.min_app_version,
        args.latest_app_version,
    )
    validate.validate_manifest(out, checks)

    fixes["remap"] = remap_summary
    fixes["d10SentenceMerge"] = {
        "mergedTotal": len(all_merges),
        "byBook": {
            f"NCE{b['book_id']}": sum(1 for r in all_merges if r["bookId"] == b["book_id"])
            for b in books
        },
        "afterSentenceTotal": sentence_total,
        "samples": all_merges[:15],
    }
    fixes["d3LastSentenceEndFilled"] = d3_filled
    fixes["d8TitleSentences"] = title_sentences
    if words_bundle is not None:
        fixes["words"] = {
            "provider": words_bundle.provider,
            "model": words_bundle.model,
            "generatedAt": words_bundle.generated_at,
            "sourceFile": str(words_file),
            "totalWords": sum(int(s["totalWords"]) for s in words_summary.values()),
            "byBook": words_summary,
        }
    else:
        fixes["words"] = {"enabled": False, "reason": f"未找到词表文件 {words_file}（仅 M1/M2 数据）"}
    if alignment_summary:
        fixes["alignment"] = {
            "source": "tools/alignment/out",
            "books": alignment_summary,
            "totalUs": sum(v["us"] for v in alignment_summary.values()),
            "totalUk": sum(v["uk"] for v in alignment_summary.values()),
            "note": "美音/英音分别独立强制对齐；pack.sentences[].startMs/endMs=美音、ukStartMs/ukEndMs=英音；lesson.alignment 含词级时间戳与静音区间",
        }
    else:
        fixes["alignment"] = {"enabled": False}
    fixes["ukAudioNotes"] = {
        "ukShorterThanUsLessons": uk_shorter,
        "ukLrcOverflowLessons": uk_overflow,
        "note": "LRC 时间轴只对应美音；英音为独立录音（时长/节奏不同），M5 需对英音单独强制对齐",
    }

    passed = all(c["pass"] for c in checks)
    report = {
        "schemaVersion": 1,
        "generatedAt": package.iso_now(),
        "pass": passed,
        "checks": checks,
        "stats": {
            "books": stats_books,
            "totalLessons": sum(s["lessons"] for s in stats_books),
            "totalSentences": sentence_total,
            "totalTitleSentences": title_sentences,
            "totalWords": sum(s["words"] for s in stats_books),
            "wordsProvider": words_bundle.provider if words_bundle is not None else None,
            "dist": {
                key: {v: {k: m[k] for k in ("fileName", "sizeBytes", "sha256", "entries", "voices")} for v, m in metas.items()}
                for key, metas in packages_meta.items()
            },
            "manifest": {
                "schemaVersion": manifest.get("schemaVersion"),
                "dataVersion": manifest.get("dataVersion"),
                "books": len(manifest.get("books", [])),
            },
        },
        "fixes": fixes,
        "elapsedSeconds": round(time.time() - t0, 1),
    }
    reports_dir = out / "reports"
    reports_dir.mkdir(parents=True, exist_ok=True)
    (reports_dir / "validation-report.json").write_text(
        json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    (reports_dir / "merge-report.json").write_text(
        json.dumps(
            {
                "generatedAt": report["generatedAt"],
                "totalMerged": len(all_merges),
                "byBook": fixes["d10SentenceMerge"]["byBook"],
                "samples": all_merges[:40],
                "records": all_merges,
            },
            ensure_ascii=False,
            indent=2,
        ),
        encoding="utf-8",
    )

    staging_root = out / ".staging"
    if staging_root.exists() and not args.keep_staging:
        shutil.rmtree(staging_root, ignore_errors=True)

    _p("[6/6] 校验结果")
    failed = [c for c in checks if not c["pass"]]
    _p(f"      检查项 {len(checks)}，通过 {len(checks) - len(failed)}，失败 {len(failed)}")
    if failed:
        for c in failed[:20]:
            _p(f"      ✗ {c['name']} → {c['detail']}")
    total_words = sum(s["words"] for s in stats_books)
    _p(
        f"      课 {report['stats']['totalLessons']} / 句 {sentence_total} / 编号标题行 {title_sentences} / "
        f"D10 合并 {len(all_merges)} 处 / 末句 endMs 兜底 {d3_filled} 条 / "
        f"词表 {total_words} 词"
        + (f"（{words_bundle.provider}）" if words_bundle is not None else "（未注入词表）")
    )
    _p(
        f"      英音提示：{uk_shorter} 课英音短于美音，{uk_overflow} 课 LRC 末句超出英音时长（M5 英音单独对齐）"
    )
    _p(f"      产物目录：{out}")
    _p(f"      报告：{reports_dir / 'validation-report.json'}、merge-report.json")
    _p(f"      耗时 {report['elapsedSeconds']}s")
    _p("结果：" + ("PASS ✓" if passed else "FAIL ✗"))
    return 0 if passed else 1


if __name__ == "__main__":
    raise SystemExit(main())

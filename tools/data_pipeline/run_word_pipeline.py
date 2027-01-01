#!/usr/bin/env python
"""M3 词表清洗管线：生成 276 课词表 → `dist/words/wordlists.json` + 质量/成本报告。

用法（在仓库任意位置执行均可）：
    python tools/data_pipeline/run_word_pipeline.py --provider auto
    python tools/data_pipeline/run_word_pipeline.py --provider offline
    python tools/data_pipeline/run_word_pipeline.py --provider deepseek --refresh
    python tools/data_pipeline/run_word_pipeline.py --books 1 --provider deepseek   # P1 试点

provider：
- offline ：ECDICT 规则选词（无需任何 Key，可离线跑全量；词典义/启发式 CEFR/共用音标）；
- deepseek：DeepSeek（OpenAI 兼容）结合语境挑选 + 语境释义，失败自动回退 offline；
- auto    ：检测到 DEEPSEEK_API_KEY（环境变量或 `.env`）则用 deepseek，否则 offline。

配置（`tools/.env` 或仓库根目录 `.env`，环境变量优先）：
    DEEPSEEK_API_KEY=sk-...
    DEEPSEEK_BASE_URL=https://api.deepseek.com
    DEEPSEEK_MODEL=deepseek-v4.1-flash
"""

from __future__ import annotations

import argparse
import sys
import time
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent
ROOT = SCRIPT_DIR.parents[1]
sys.path.insert(0, str(SCRIPT_DIR))

from pipeline import ecdict, llm_client, normalize, word_generate, word_llm  # noqa: E402

DEFAULT_SOURCE = ROOT / "learn_data" / "v2"
DEFAULT_OUT = ROOT / "tools" / "dist"
DEFAULT_ECDICT = ROOT / "tools" / ".cache" / "ecdict.csv"


def _p(msg: str) -> None:
    print(msg, flush=True)


def _build_packs(source: Path, data_version: int, only_books: list[int] | None) -> dict[int, dict]:
    """复用 M1 规范化管线得到含最终句子的 pack（不写盘、不复制音频）。"""
    books = normalize.load_v2(source)
    normalize.backfill_missing_lessons(books, source)
    packs: dict[int, dict] = {}
    for book in books:
        book_id = int(book["book_id"])
        if only_books and book_id not in only_books:
            continue
        audio = normalize.remap_audio(book, source)
        if audio["errors"]:
            raise RuntimeError(f"NCE{book_id} 音频重映射失败：{audio['errors'][:3]}")
        packs[book_id] = normalize.build_pack(book, audio, data_version)["pack"]
    return packs


def main() -> int:
    parser = argparse.ArgumentParser(description="M3 词表清洗：候选抽取 → 选词 → 校验 → 报告")
    parser.add_argument("--provider", choices=("auto", "offline", "deepseek"), default="auto")
    parser.add_argument("--source", default=str(DEFAULT_SOURCE), help="v2 资源目录")
    parser.add_argument("--out", default=str(DEFAULT_OUT), help="输出目录（dist）")
    parser.add_argument("--ecdict", default=str(DEFAULT_ECDICT), help="ECDICT CSV 路径")
    parser.add_argument("--books", default="", help="只跑指定册（逗号分隔，试点用；默认全量）")
    parser.add_argument("--data-version", type=int, default=4)
    parser.add_argument("--refresh", action="store_true", help="忽略 LLM 缓存重新请求")
    parser.add_argument("--concurrency", type=int, default=4, help="LLM 并发请求上限（默认 4，对齐计划）")
    parser.add_argument("--download-ecdict", action="store_true", help="ECDICT 缺失时自动下载")
    args = parser.parse_args()

    source = Path(args.source).resolve()
    out = Path(args.out).resolve()
    ecdict_path = Path(args.ecdict).resolve()
    only_books = [int(x) for x in args.books.split(",") if x.strip()] or None

    t0 = time.time()

    # 1. provider 选择
    provider = args.provider
    if provider == "auto":
        provider = "deepseek" if llm_client.is_llm_configured() else "offline"
        if provider == "offline":
            _p("提示：未检测到 DEEPSEEK_API_KEY（环境变量 / tools/.env / .env），本次使用 offline（ECDICT 规则）模式")
    llm_provider = None
    if provider == "deepseek":
        try:
            config = llm_client.LlmConfig.from_env()
        except llm_client.LlmConfigError as exc:
            _p(f"错误：{exc}")
            return 2
        client = llm_client.LlmClient(config)
        llm_provider = word_llm.LlmWordProvider(
            client,
            cache_dir=out / "words" / "cache",
            refresh=args.refresh,
        )
        _p(f"LLM：provider=deepseek model={config.model} baseUrl={config.base_url}（Key 已配置，不打印）")
    else:
        _p("词表生成：provider=offline（ECDICT 规则选词，无 LLM 调用）")

    # 2. ECDICT
    if not ecdict_path.exists():
        if args.download_ecdict:
            _p(f"ECDICT 不存在，尝试下载 → {ecdict_path} ...")
            try:
                ecdict.download_ecdict(ecdict_path)
            except Exception as exc:  # noqa: BLE001
                _p(f"下载失败：{exc}")
                return 2
        else:
            _p(f"错误：ECDICT 不存在：{ecdict_path}")
            _p("       先运行：python tools/data_pipeline/fetch_ecdict.py（或加 --download-ecdict）")
            return 2

    # 3. 构建 pack（取最终句子）
    _p("[1/4] 读取 v2 并构建 pack（仅用于取规范化句子，不打包）...")
    packs = _build_packs(source, args.data_version, only_books)
    all_sentences = [
        s for pack in packs.values() for lesson in pack["lessons"] for s in lesson["sentences"]
    ]
    _p(f"      {len(packs)} 册 / {sum(len(p['lessons']) for p in packs.values())} 课 / {len(all_sentences)} 句")

    # 4. 加载精简词典
    _p("[2/4] 加载 ECDICT（仅本节课文涉及的词）...")
    needed = ecdict.collect_tokens(all_sentences)
    ed = ecdict.Ecdict.load(ecdict_path, needed)
    ecdict_sha = ecdict.file_sha256(ecdict_path)
    _p(f"      token {len(needed)} 个 → 命中词典条目 {len(ed)} 条")

    # 5. 生成
    _p(f"[3/4] 生成词表（provider={provider}）...")
    state = {"count": 0, "total": sum(len(p["lessons"]) for p in packs.values())}

    def on_lesson(r: word_generate.LessonWordResult) -> None:
        state["count"] += 1
        if state["count"] % 10 == 0 or state["count"] == state["total"]:
            print(
                f"      进度 {state['count']}/{state['total']}：NCE{r.book_id} L{r.lesson_id:02d} "
                f"{len(r.words)} 词（{r.source}）",
                flush=True,
            )

    result = word_generate.generate_wordlists(
        packs,
        ed,
        provider=provider,
        llm_provider=llm_provider,
        only_books=only_books,
        ecdict_sha256=ecdict_sha,
        progress=on_lesson,
        max_workers=args.concurrency if provider == "deepseek" else 1,
    )

    # 6. 输出与报告（试点只写 wordlists.pilot.json，避免覆盖全量 wordlists.json）
    _p("[4/4] 写入 wordlists.json 与质量/成本报告 ...")
    wordlists_name = "wordlists.pilot.json" if only_books else "wordlists.json"
    paths = word_generate.write_word_outputs(out, result, packs, wordlists_name=wordlists_name)
    quality = word_generate.build_quality_report(result, packs)
    cost = word_generate.build_cost_report(result, time.time() - t0)
    totals = quality["totals"]

    _p(
        f"      课次 {totals['lessons']} / 有词课次 {totals['lessonsWithWords']} / 总词数 {totals['totalWords']} "
        f"/ 均 {totals['avgWordsPerLesson']} 词/课 / 最少 {min((len(x.words) for x in result.lessons), default=0)}"
    )
    _p(
        f"      低置信词数<5 课次 {totals['lowConfidenceLessons']} / 空词课次 {totals['emptyLessons']} "
        f"/ 门禁错误 {totals['validationErrors']} / 音标覆盖 {totals['phoneticCoverage'] * 100:.1f}%"
    )
    _p(
        f"      LLM 调用 {cost['calls']} 次（重试 {cost['retries']}，缓存命中 {cost['cacheHits']}，"
        f"回退 {cost['fallbackLessons']}）/ tokens {cost['totalTokens']}"
    )
    for label, key in (("wordlists", "wordlists"), ("质量报告", "quality"), ("成本报告", "cost"), ("人工清单", "manual")):
        _p(f"      {label}：{paths[key]}")
    _p(f"      耗时 {time.time() - t0:.1f}s")

    failed = totals["validationErrors"] > 0 or totals["emptyLessons"] > 0
    _p("结果：" + ("FAIL ✗" if failed else "PASS ✓"))
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())

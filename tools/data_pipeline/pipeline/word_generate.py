"""词表生成编排、质量报告、成本报告与 wordlists.json 读写。"""

from __future__ import annotations

import json
import os
import random
import time
from concurrent.futures import ThreadPoolExecutor, as_completed
from dataclasses import dataclass, field
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

from .ecdict import Ecdict, file_sha256
from .word_candidates import Candidate, extract_candidates
from .word_llm import LlmWordProvider
from .word_offline import add_recurring_tags, select_offline_words
from .word_validate import (
    LOW_CONFIDENCE_WORDS,
    MIN_WORDS,
    validate_lesson_words,
)

WORDLISTS_SCHEMA_VERSION = 1


def _iso_now() -> str:
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


@dataclass
class LessonWordResult:
    book_id: int
    lesson_id: int
    title: str
    words: list[dict]
    source: str
    errors: list[str] = field(default_factory=list)
    calls: int = 0
    retries: int = 0
    prompt_tokens: int = 0
    completion_tokens: int = 0
    total_tokens: int = 0
    cache_hit: bool = False
    candidate_count: int = 0
    eligible_count: int = 0


@dataclass
class WordGenResult:
    provider: str
    model: str | None
    lessons: list[LessonWordResult]
    ecdict_entries: int
    ecdict_sha256: str
    elapsed_seconds: float


def _eligible_count(candidates: list[Candidate]) -> int:
    from .word_offline import _is_eligible

    return sum(1 for c in candidates if _is_eligible(c))


def generate_wordlists(
    packs: dict[int, dict],
    ecdict: Ecdict,
    *,
    provider: str = "offline",
    llm_provider: LlmWordProvider | None = None,
    only_books: list[int] | None = None,
    ecdict_sha256: str = "",
    progress: Any = None,
    max_workers: int = 1,
) -> WordGenResult:
    """对每册每课生成词表。provider: 'offline'（ECDICT 规则）或 'deepseek'（LLM）。

    deepseek 模式按 `max_workers` 并发请求（默认 1；CLI 传 4，对应计划并发上限 4），
    离线模式始终按课次顺序处理（后课依赖前课 used_lemmas 去重）。
    """
    if provider not in ("offline", "deepseek"):
        raise ValueError(f"unknown provider: {provider}")
    if provider == "deepseek" and llm_provider is None:
        raise ValueError("deepseek provider 需要 llm_provider")

    started = time.time()
    results: list[LessonWordResult] = []
    book_ids = [b for b in sorted(packs) if not only_books or b in only_books]
    for book_id in book_ids:
        pack = packs[book_id]
        book_results: list[LessonWordResult] = []
        if provider == "deepseek":
            assert llm_provider is not None
            lessons = list(pack["lessons"])
            workers = max(1, min(int(max_workers or 1), len(lessons)))

            def _run(lesson: dict) -> LessonWordResult:
                lid = int(lesson["id"])
                sentences = lesson.get("sentences") or []
                candidates = extract_candidates(sentences, ecdict)
                words, meta = llm_provider.generate_lesson(
                    book_id=book_id,
                    lesson_id=lid,
                    title=str(lesson.get("title") or ""),
                    sentences=sentences,
                    candidates=candidates,
                )
                return LessonWordResult(
                    book_id=book_id,
                    lesson_id=lid,
                    title=str(lesson.get("title") or ""),
                    words=words,
                    source=meta.source,
                    errors=list(meta.errors or []),
                    calls=meta.calls,
                    retries=meta.retries,
                    prompt_tokens=meta.prompt_tokens,
                    completion_tokens=meta.completion_tokens,
                    total_tokens=meta.total_tokens,
                    cache_hit=meta.cache_hit,
                    candidate_count=len(candidates),
                    eligible_count=_eligible_count(candidates),
                )

            if workers == 1:
                for lesson in lessons:
                    r = _run(lesson)
                    book_results.append(r)
                    if progress:
                        progress(r)
            else:
                with ThreadPoolExecutor(max_workers=workers, thread_name_prefix="word-llm") as pool:
                    futures = {pool.submit(_run, lesson): int(lesson["id"]) for lesson in lessons}
                    for future in as_completed(futures):
                        r = future.result()
                        book_results.append(r)
                        if progress:
                            progress(r)
                book_results.sort(key=lambda x: x.lesson_id)
        else:
            used_lemmas: set[str] = set()
            for lesson in pack["lessons"]:
                lid = int(lesson["id"])
                sentences = lesson.get("sentences") or []
                candidates = extract_candidates(sentences, ecdict)
                words = select_offline_words(candidates, book_id, used_lemmas=used_lemmas)
                r = LessonWordResult(
                    book_id=book_id,
                    lesson_id=lid,
                    title=str(lesson.get("title") or ""),
                    words=words,
                    source="offline-ecdict",
                    candidate_count=len(candidates),
                    eligible_count=_eligible_count(candidates),
                )
                used_lemmas.update(str(w.get("lemma") or "") for w in r.words)
                book_results.append(r)
                if progress:
                    progress(r)
        # 本册全部课选完后统一给跨课重复词打 recurring 标记
        add_recurring_tags({r.lesson_id: r.words for r in book_results})
        results.extend(book_results)

    return WordGenResult(
        provider=provider,
        model=llm_provider.model if llm_provider is not None else None,
        lessons=results,
        ecdict_entries=len(ecdict),
        ecdict_sha256=ecdict_sha256,
        elapsed_seconds=round(time.time() - started, 2),
    )


def build_quality_report(result: WordGenResult, packs: dict[int, dict]) -> dict:
    """质量报告：覆盖率/词数分布/门禁复核/抽样对照/标签与 CEFR 分布。"""
    sentences_by_lesson: dict[tuple[int, int], list[dict]] = {}
    for book_id, pack in packs.items():
        for lesson in pack.get("lessons") or []:
            sentences_by_lesson[(int(book_id), int(lesson["id"]))] = lesson.get("sentences") or []

    per_book: dict[str, dict] = {}
    all_words: list[dict] = []
    tag_counts: dict[str, int] = {}
    cefr_dist: dict[str, int] = {}
    pos_dist: dict[str, int] = {}
    source_counts: dict[str, int] = {}
    validation_errors: list[dict] = []
    low_confidence: list[dict] = []
    empty_lessons: list[dict] = []
    meaning_lengths: list[int] = []
    phonetic_ok = 0
    errors_detail: list[dict] = []

    for item in result.lessons:
        key = f"NCE{item.book_id}"
        bucket = per_book.setdefault(
            key,
            {
                "bookId": item.book_id,
                "lessons": 0,
                "lessonsWithWords": 0,
                "lowConfidenceLessons": 0,
                "emptyLessons": 0,
                "totalWords": 0,
                "avgWords": 0.0,
                "minWords": None,
                "maxWords": None,
                "candidateAvg": 0.0,
                "eligibleAvg": 0.0,
                "validationErrors": 0,
                "sourceCounts": {},
                "calls": 0,
                "retries": 0,
                "promptTokens": 0,
                "completionTokens": 0,
                "totalTokens": 0,
                "cacheHits": 0,
            },
        )
        bucket["lessons"] += 1
        count = len(item.words)
        bucket["totalWords"] += count
        bucket["minWords"] = count if bucket["minWords"] is None else min(bucket["minWords"], count)
        bucket["maxWords"] = count if bucket["maxWords"] is None else max(bucket["maxWords"], count)
        bucket["sourceCounts"][item.source] = bucket["sourceCounts"].get(item.source, 0) + 1
        bucket["calls"] += item.calls
        bucket["retries"] += item.retries
        bucket["promptTokens"] += item.prompt_tokens
        bucket["completionTokens"] += item.completion_tokens
        bucket["totalTokens"] += item.total_tokens
        if item.cache_hit:
            bucket["cacheHits"] += 1
        source_counts[item.source] = source_counts.get(item.source, 0) + 1
        if count >= MIN_WORDS:
            bucket["lessonsWithWords"] += 1
        else:
            bucket["emptyLessons"] += 1
            empty_lessons.append({"bookKey": key, "lessonId": item.lesson_id, "words": count})
        if count < LOW_CONFIDENCE_WORDS:
            bucket["lowConfidenceLessons"] += 1
            low_confidence.append(
                {"bookKey": key, "lessonId": item.lesson_id, "title": item.title, "words": count}
            )
        sentences = sentences_by_lesson.get((item.book_id, item.lesson_id), [])
        errs = validate_lesson_words(item.words, sentences)
        if errs:
            bucket["validationErrors"] += len(errs)
            validation_errors.append({"bookKey": key, "lessonId": item.lesson_id, "errors": errs[:6]})
        if item.errors:
            errors_detail.append(
                {
                    "bookKey": key,
                    "lessonId": item.lesson_id,
                    "source": item.source,
                    "errors": item.errors[:6],
                }
            )
        for w in item.words:
            all_words.append({"bookId": item.book_id, "lessonId": item.lesson_id, **w})
            meaning_lengths.append(len(str(w.get("meaningCn") or "")))
            if w.get("phoneticUk") or w.get("phoneticUs"):
                phonetic_ok += 1
            for tag in w.get("tags") or []:
                tag_counts[str(tag)] = tag_counts.get(str(tag), 0) + 1
            cefr = str(w.get("cefr") or "")
            cefr_dist[cefr] = cefr_dist.get(cefr, 0) + 1
            pos = str(w.get("pos") or "")
            pos_dist[pos] = pos_dist.get(pos, 0) + 1

    # 逐课候选均值
    for key, bucket in per_book.items():
        book_id = bucket["bookId"]
        items = [x for x in result.lessons if x.book_id == book_id]
        if items:
            bucket["avgWords"] = round(bucket["totalWords"] / len(items), 2)
            bucket["candidateAvg"] = round(sum(x.candidate_count for x in items) / len(items), 2)
            bucket["eligibleAvg"] = round(sum(x.eligible_count for x in items) / len(items), 2)

    lesson_count = len(result.lessons)
    word_count = len(all_words)
    # 固定种子抽样，便于人工抽检对照（每册约 3 课 × 2 词）
    rng = random.Random(20261229)
    samples: list[dict] = []
    if all_words:
        for book_id in sorted({x["bookId"] for x in all_words}):
            book_words = [w for w in all_words if w["bookId"] == book_id]
            lesson_ids = sorted({w["lessonId"] for w in book_words})
            picks = rng.sample(lesson_ids, k=min(3, len(lesson_ids)))
            for lid in picks:
                pool = [w for w in book_words if w["lessonId"] == lid]
                chosen = rng.sample(pool, k=min(2, len(pool)))
                for w in chosen:
                    samples.append(
                        {
                            "bookId": book_id,
                            "lessonId": lid,
                            "lessonTitle": next(
                                (x.title for x in result.lessons if x.book_id == book_id and x.lesson_id == lid),
                                "",
                            ),
                            "word": w["word"],
                            "pos": w["pos"],
                            "meaningCn": w["meaningCn"],
                            "cefr": w["cefr"],
                            "phoneticUs": w.get("phoneticUs"),
                            "exampleEn": w.get("exampleEn"),
                            "exampleRefSeq": w.get("exampleRefSeq"),
                            "tags": w.get("tags"),
                        }
                    )

    return {
        "schemaVersion": 1,
        "generatedAt": _iso_now(),
        "provider": result.provider,
        "model": result.model,
        "ecdict": {"entriesLoaded": result.ecdict_entries, "sha256": result.ecdict_sha256},
        "totals": {
            "books": len(per_book),
            "lessons": lesson_count,
            "lessonsWithWords": lesson_count - len(empty_lessons),
            "totalWords": word_count,
            "avgWordsPerLesson": round(word_count / lesson_count, 2) if lesson_count else 0,
            "lowConfidenceLessons": len(low_confidence),
            "emptyLessons": len(empty_lessons),
            "validationErrors": sum(len(v["errors"]) for v in validation_errors),
            "phoneticCoverage": round(phonetic_ok / word_count, 4) if word_count else 0,
            "meaningLengthMin": min(meaning_lengths) if meaning_lengths else 0,
            "meaningLengthMax": max(meaning_lengths) if meaning_lengths else 0,
            "recurringWords": tag_counts.get("recurring", 0),
        },
        "sourceCounts": source_counts,
        "perBook": per_book,
        "distributions": {"tags": tag_counts, "cefr": cefr_dist, "pos": pos_dist},
        "lowConfidenceList": low_confidence,
        "emptyLessons": empty_lessons,
        "validationErrors": validation_errors,
        "fallbackErrors": errors_detail,
        "samples": samples,
    }


def _price_from_env() -> tuple[float, float] | None:
    in_price = os.environ.get("DEEPSEEK_PRICE_INPUT_PER_M")
    out_price = os.environ.get("DEEPSEEK_PRICE_OUTPUT_PER_M")
    if not in_price or not out_price:
        return None
    try:
        return float(in_price), float(out_price)
    except ValueError:
        return None


def build_cost_report(result: WordGenResult, elapsed_seconds: float | None = None) -> dict:
    calls = sum(x.calls for x in result.lessons)
    retries = sum(x.retries for x in result.lessons)
    prompt_tokens = sum(x.prompt_tokens for x in result.lessons)
    completion_tokens = sum(x.completion_tokens for x in result.lessons)
    total_tokens = sum(x.total_tokens for x in result.lessons)
    cache_hits = sum(1 for x in result.lessons if x.cache_hit)
    fallback = [x for x in result.lessons if x.source == "fallback-offline"]
    price = _price_from_env()
    estimated_cost = None
    if price is not None:
        estimated_cost = round(
            prompt_tokens / 1_000_000 * price[0] + completion_tokens / 1_000_000 * price[1],
            6,
        )
    return {
        "schemaVersion": 1,
        "generatedAt": _iso_now(),
        "provider": result.provider,
        "model": result.model,
        "lessons": len(result.lessons),
        "calls": calls,
        "retries": retries,
        "cacheHits": cache_hits,
        "fallbackLessons": len(fallback),
        "promptTokens": prompt_tokens,
        "completionTokens": completion_tokens,
        "totalTokens": total_tokens,
        "estimatedCostUsd": estimated_cost,
        "pricing": {
            "note": "设置 DEEPSEEK_PRICE_INPUT_PER_M / DEEPSEEK_PRICE_OUTPUT_PER_M 后自动估算；否则仅统计 token",
            "inputPerMillion": price[0] if price else None,
            "outputPerMillion": price[1] if price else None,
        },
        "elapsedSeconds": round(elapsed_seconds if elapsed_seconds is not None else result.elapsed_seconds, 2),
        "fallbackList": [
            {
                "bookId": x.book_id,
                "lessonId": x.lesson_id,
                "errors": x.errors[:4],
            }
            for x in fallback
        ],
    }


def wordlists_payload(result: WordGenResult) -> dict:
    return {
        "schemaVersion": WORDLISTS_SCHEMA_VERSION,
        "generatedAt": _iso_now(),
        "provider": result.provider,
        "model": result.model,
        "ecdictSha256": result.ecdict_sha256,
        "stats": {
            "lessons": len(result.lessons),
            "words": sum(len(x.words) for x in result.lessons),
        },
        "lessons": [
            {
                "bookId": x.book_id,
                "lessonId": x.lesson_id,
                "title": x.title,
                "words": x.words,
            }
            for x in result.lessons
        ],
    }


def write_word_outputs(
    out_dir: str | Path,
    result: WordGenResult,
    packs: dict[int, dict],
    *,
    wordlists_name: str = "wordlists.json",
) -> dict[str, Path]:
    out = Path(out_dir)
    words_dir = out / "words"
    reports_dir = out / "reports"
    words_dir.mkdir(parents=True, exist_ok=True)
    reports_dir.mkdir(parents=True, exist_ok=True)

    wordlists_path = words_dir / wordlists_name
    wordlists_path.write_text(
        json.dumps(wordlists_payload(result), ensure_ascii=False, indent=2),
        encoding="utf-8",
    )

    quality = build_quality_report(result, packs)
    quality_path = reports_dir / "word-quality-report.json"
    quality_path.write_text(json.dumps(quality, ensure_ascii=False, indent=2), encoding="utf-8")

    cost = build_cost_report(result)
    cost_path = reports_dir / "cost-report.json"
    cost_path.write_text(json.dumps(cost, ensure_ascii=False, indent=2), encoding="utf-8")

    manual = {
        "generatedAt": _iso_now(),
        "note": "人工抽检清单：低置信课次（词数<5）+ LLM 回退课次；请按 samples 抽检",
        "lowConfidenceList": quality["lowConfidenceList"],
        "fallbackErrors": quality["fallbackErrors"],
        "emptyLessons": quality["emptyLessons"],
        "samples": quality["samples"],
    }
    manual_path = reports_dir / "word-manual-review.json"
    manual_path.write_text(json.dumps(manual, ensure_ascii=False, indent=2), encoding="utf-8")
    return {
        "wordlists": wordlists_path,
        "quality": quality_path,
        "cost": cost_path,
        "manual": manual_path,
    }


# ---------------------------------------------------------------------------
# 资源包集成（run_pipeline.py 使用）
# ---------------------------------------------------------------------------


@dataclass
class WordlistBundle:
    words_by_lesson: dict[tuple[int, int], list[dict]]
    provider: str
    model: str | None
    generated_at: str | None
    lessons_with_words: int
    total_words: int


def load_wordlists(path: str | Path) -> WordlistBundle:
    data = json.loads(Path(path).read_text(encoding="utf-8"))
    if not isinstance(data, dict) or not isinstance(data.get("lessons"), list):
        raise ValueError(f"wordlists 文件格式不正确：{path}")
    by_lesson: dict[tuple[int, int], list[dict]] = {}
    for item in data["lessons"]:
        book_id = int(item["bookId"])
        lesson_id = int(item["lessonId"])
        words = item.get("words") or []
        if not isinstance(words, list):
            raise ValueError(f"wordlists 中 NCE{book_id} L{lesson_id} 的 words 不是数组")
        by_lesson[(book_id, lesson_id)] = words
    return WordlistBundle(
        words_by_lesson=by_lesson,
        provider=str(data.get("provider") or "unknown"),
        model=data.get("model"),
        generated_at=data.get("generatedAt"),
        lessons_with_words=len(by_lesson),
        total_words=sum(len(w) for w in by_lesson.values()),
    )


def apply_words_to_pack(pack: dict, bundle: WordlistBundle) -> dict:
    """把词表注入 pack["lessons"][*]["words"]；原地修改并返回统计。"""
    book_id = int(pack["bookId"])
    total = 0
    lessons_with = 0
    missing: list[int] = []
    for lesson in pack.get("lessons") or []:
        lid = int(lesson["id"])
        words = bundle.words_by_lesson.get((book_id, lid))
        if words is None:
            missing.append(lid)
            lesson["words"] = []
            continue
        lesson["words"] = [dict(w) for w in words]
        total += len(words)
        if len(words) >= MIN_WORDS:
            lessons_with += 1
    return {
        "bookId": book_id,
        "provider": bundle.provider,
        "lessonsWithWords": lessons_with,
        "totalWords": total,
        "lessonsMissing": missing,
    }


def ecdict_sha_or_empty(path: str | Path | None) -> str:
    if path and Path(path).exists():
        return file_sha256(path)
    return ""

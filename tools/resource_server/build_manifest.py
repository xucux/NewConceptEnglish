#!/usr/bin/env python
"""扫描 dist/packs/*.zip 重新生成 manifest.json（及空的 models/manifest.json）。

用途：手工替换/新增 zip、迁移 dist 目录后，不必重跑整条数据管线即可重建索引。
    python tools/resource_server/build_manifest.py
    python tools/resource_server/build_manifest.py --dist ../dist
"""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
import zipfile
from datetime import datetime, timezone
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent
DEFAULT_DIST = SCRIPT_DIR.parent / "dist"


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def read_pack_json(zip_path: Path) -> tuple[str, dict]:
    with zipfile.ZipFile(zip_path) as zf:
        names = [n for n in zf.namelist() if n.endswith("/pack.json") and n.count("/") == 1]
        if not names:
            raise ValueError(f"{zip_path.name} 缺少 <packKey>/pack.json")
        pack_key = names[0].split("/", 1)[0]
        return pack_key, json.loads(zf.read(names[0]).decode("utf-8"))


def build_manifest(dist_dir: Path, min_app_version: str = "0.1.0") -> dict:
    packs_dir = dist_dir / "packs"
    zips = sorted(packs_dir.glob("*.zip")) if packs_dir.exists() else []
    by_book: dict[int, dict] = {}

    for zip_path in zips:
        pack_key, pack = read_pack_json(zip_path)
        voices = pack.get("voices") or ["us", "uk"]
        variant = "us" if "uk" not in voices else "full"
        anatomy = {
            "packUrl": f"packs/{zip_path.name}",
            "sizeBytes": zip_path.stat().st_size,
            "sha256": sha256_file(zip_path),
            "voices": voices,
            "entries": None,
        }
        book_id = int(pack["bookId"])
        entry = by_book.setdefault(
            book_id,
            {
                "bookId": book_id,
                "title": pack.get("name"),
                "subtitle": pack.get("subtitle"),
                "coverUrl": pack.get("coverUrl"),
                "lessons": len(pack.get("lessons") or []),
                "sentences": sum(len(l.get("sentences") or []) for l in pack.get("lessons") or []),
                "words": sum(len(l.get("words") or []) for l in pack.get("lessons") or []),
                "dataVersion": pack.get("dataVersion", 3),
                "_variants": {},
            },
        )
        entry["_variants"][variant] = anatomy

    books: list[dict] = []
    for book_id in sorted(by_book):
        entry = by_book[book_id]
        variants = entry.pop("_variants")
        full = variants.get("full") or variants.get("us")
        entry["packUrl"] = full["packUrl"]
        entry["voices"] = full["voices"]
        entry["sizeBytes"] = full["sizeBytes"]
        entry["sha256"] = full["sha256"]
        if "us" in variants and "full" in variants:
            us = variants["us"]
            entry["variants"] = {
                "usOnly": {
                    "packUrl": us["packUrl"],
                    "voices": ["us"],
                    "sizeBytes": us["sizeBytes"],
                    "sha256": us["sha256"],
                }
            }
        books.append(entry)

    data_version = max((b["dataVersion"] for b in books), default=3)
    manifest = {
        "schemaVersion": 3,
        "dataVersion": data_version,
        "minAppVersion": min_app_version,
        "generatedAt": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "books": books,
    }
    (dist_dir / "manifest.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=2), encoding="utf-8")

    models_dir = dist_dir / "models"
    models_manifest = models_dir / "manifest.json"
    if not models_manifest.exists():
        models_dir.mkdir(parents=True, exist_ok=True)
        models_manifest.write_text(
            json.dumps({"schemaVersion": 1, "generatedAt": manifest["generatedAt"], "models": []}, ensure_ascii=False, indent=2),
            encoding="utf-8",
        )
    return manifest


def main() -> int:
    parser = argparse.ArgumentParser(description="扫描 dist/packs/*.zip 重建 manifest.json")
    parser.add_argument("--dist", default=str(DEFAULT_DIST))
    parser.add_argument("--min-app-version", default="0.1.0")
    args = parser.parse_args()
    dist = Path(args.dist).resolve()
    if not (dist / "packs").exists():
        print(f"[error] {dist / 'packs'} 不存在")
        return 1
    manifest = build_manifest(dist, args.min_app_version)
    print(f"manifest.json 已重建：{len(manifest['books'])} 册，dataVersion={manifest['dataVersion']}")
    for b in manifest["books"]:
        extra = " + usOnly" if "variants" in b else ""
        print(f"  #{b['bookId']} {b['title']}  {b['lessons']} 课 / {b['sentences']} 句  {b['sizeBytes'] / 1048576:.1f} MB{extra}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

"""打包：staging → packs/NCE*.zip → manifest.json。"""

from __future__ import annotations

import hashlib
import json
import shutil
import time
import zipfile
from datetime import datetime, timezone
from pathlib import Path

from .normalize import pack_us_only


def iso_now() -> str:
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def sha256_file(path: str | Path, chunk_size: int = 1024 * 1024) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        while True:
            chunk = f.read(chunk_size)
            if not chunk:
                break
            h.update(chunk)
    return h.hexdigest()


def pack_json_bytes(pack: dict) -> bytes:
    return json.dumps(pack, ensure_ascii=False, separators=(",", ":")).encode("utf-8")


def stage_pack(
    dist_dir: Path,
    pack: dict,
    audio_files: dict[int, dict[str, Path]],
    cover_src: Path | None = None,
) -> Path:
    """把音频与封面复制到 dist/.staging/<packKey>/ 并写入 pack.json。"""
    key = pack["packKey"]
    staging = dist_dir / ".staging" / key
    if staging.exists():
        shutil.rmtree(staging)
    (staging / "audio" / "us").mkdir(parents=True, exist_ok=True)
    (staging / "audio" / "uk").mkdir(parents=True, exist_ok=True)

    for lesson in pack["lessons"]:
        lid = lesson["id"]
        files = audio_files[lid]
        shutil.copyfile(files["us"], staging / "audio" / "us" / f"l{lid:03d}.mp3")
        if lesson.get("ukAudio"):
            shutil.copyfile(files["uk"], staging / "audio" / "uk" / f"l{lid:03d}.mp3")
    cover_file = pack.get("coverFile")
    if cover_file:
        if cover_src is None or not cover_src.exists():
            raise FileNotFoundError(f"缺少封面资源：{cover_src}（pack.coverFile={cover_file}）")
        shutil.copyfile(cover_src, staging / cover_file)
    (staging / "pack.json").write_bytes(pack_json_bytes(pack))
    return staging


def zip_pack(dist_dir: Path, pack: dict, staging_dir: Path, variants: list[str]) -> dict[str, dict]:
    """按变体生成 zip。mp3 用 ZIP_STORED（已压缩格式，再压缩无收益），pack.json 用 deflate。"""
    key = pack["packKey"]
    packs_dir = dist_dir / "packs"
    packs_dir.mkdir(parents=True, exist_ok=True)
    metas: dict[str, dict] = {}

    for variant in variants:
        if variant == "full":
            pack_obj = pack
            suffix = ""
        elif variant == "us":
            pack_obj = pack_us_only(pack)
            suffix = "_us"
        else:
            raise ValueError(f"unknown variant: {variant}")

        filename = f"{key}{suffix}.zip"
        zip_path = packs_dir / filename
        if zip_path.exists():
            zip_path.unlink()

        entries = 0
        with zipfile.ZipFile(zip_path, "w", allowZip64=True) as zf:
            info = zipfile.ZipInfo(f"{key}/pack.json", date_time=time.localtime()[:6])
            info.compress_type = zipfile.ZIP_DEFLATED
            info.external_attr = 0o644 << 16
            zf.writestr(info, pack_json_bytes(pack_obj), compresslevel=6)
            entries += 1

            cover_file = pack_obj.get("coverFile")
            if cover_file:
                zf.write(
                    staging_dir / cover_file,
                    f"{key}/{cover_file}",
                    compress_type=zipfile.ZIP_STORED,
                )
                entries += 1

            for lesson in pack_obj["lessons"]:
                rels = [lesson["usAudio"]]
                if lesson.get("ukAudio"):
                    rels.append(lesson["ukAudio"])
                for rel in rels:
                    src = staging_dir / Path(rel)
                    zf.write(src, f"{key}/{rel}", compress_type=zipfile.ZIP_STORED)
                    entries += 1

        metas[variant] = {
            "variant": variant,
            "fileName": filename,
            "relPath": f"packs/{filename}",
            "sizeBytes": zip_path.stat().st_size,
            "sha256": sha256_file(zip_path),
            "entries": entries,
            "voices": pack_obj["voices"],
        }
    return metas


def build_manifest_entry(pack: dict, metas: dict[str, dict], data_version: int) -> dict:
    full = metas.get("full") or metas[next(iter(metas))]
    total_sentences = sum(len(l["sentences"]) for l in pack["lessons"])
    total_words = sum(len(l.get("words") or []) for l in pack["lessons"])
    entry = {
        "bookId": pack["bookId"],
        "title": pack["name"],
        "subtitle": pack["subtitle"],
        "coverUrl": pack.get("coverUrl"),
        "coverFile": pack.get("coverFile"),
        "packUrl": full["relPath"],
        "voices": full["voices"],
        "sizeBytes": full["sizeBytes"],
        "sha256": full["sha256"],
        "lessons": len(pack["lessons"]),
        "sentences": total_sentences,
        "words": total_words,
        "dataVersion": data_version,
    }
    if "us" in metas:
        us = metas["us"]
        entry["variants"] = {
            "usOnly": {
                "packUrl": us["relPath"],
                "voices": ["us"],
                "sizeBytes": us["sizeBytes"],
                "sha256": us["sha256"],
            }
        }
    return entry


def write_manifest(
    dist_dir: Path,
    entries: list[dict],
    data_version: int,
    min_app_version: str = "0.1.0",
    latest_app_version: str = "0.2.0",
) -> dict:
    manifest = {
        "schemaVersion": 3,
        "dataVersion": data_version,
        "minAppVersion": min_app_version,
        "latestAppVersion": latest_app_version,
        "generatedAt": iso_now(),
        "books": entries,
    }
    (dist_dir / "manifest.json").write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    return manifest

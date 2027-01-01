#!/usr/bin/env python
"""生成端侧 ASR 模型分发包（dist/models/*.zip）与 models/manifest.json（M5）。

模型不入主包：App 在「我的 → 模型中心」按角色（role）下载、校验（sha256）、启用、删除。
本脚本从 ``tools/.cache/models/`` 的 sherpa-onnx 模型目录打成 zip，写回 dist/models/：

    python tools/models/build_models.py

模型清单字段（App 侧只按 role 选模型，不硬编码 id/文件名）：
    id, role(realtime_align|shadowing_score|word_tts), name, runtime, version, sizeBytes,
    sha256, url, description, minFreeRamMb, minAppVersion, files
    （word_tts 模型额外带 ``tts`` 配置：family/model/voices/tokens/lexicons/ruleFsts/voiceIds）
"""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
import zipfile
from datetime import datetime, timezone
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
DEFAULT_CACHE = ROOT / "tools" / ".cache" / "models"
DEFAULT_DIST = ROOT / "tools" / "dist"

# 模型规格：id 为稳定标识；role 供 App 按用途匹配
SPECS = [
    {
        "id": "asr-stream-en-zipformer-int8",
        "role": "realtime_align",
        "name": "实时对齐模型（流式英文）",
        "version": "1.0.0",
        "dir": "streaming-zipformer-en",
        "description": "sherpa-onnx 流式 Zipformer 英文 int8，用于播放时实时语音识别纠偏（约 72MB，16k 单声道）",
        "minFreeRamMb": 300,
    },
    {
        "id": "asr-offline-en-zipformer-int8",
        "role": "shadowing_score",
        "name": "跟读评分模型（离线英文）",
        "version": "1.0.0",
        "dir": "zipformer-en",
        "description": "sherpa-onnx 离线 Zipformer 英文 int8，用于跟读录音转写与逐词对齐评分（约 71MB）",
        "minFreeRamMb": 350,
    },
    {
        "id": "tts-kokoro-int8-multi-lang-v1_1",
        "role": "word_tts",
        "name": "单词朗读语音模型（Kokoro 中英双语）",
        "version": "1.0.0",
        "dir": "kokoro-int8-multi-lang-v1_1",
        "description": (
            "Kokoro v1.1-zh int8 离线语音合成（Apache-2.0，103 音色，24kHz），"
            "用于单词与中文释义朗读；首次朗读约需 1–2 秒合成，之后命中本地缓存"
            "（含 Matcha 中文专用模型约 290MB）"
        ),
        "minFreeRamMb": 600,
        # 显式列出随包文件（相对模型目录的 posix 路径）；dict/espeak-ng-data 在 sherpa-onnx 2.0 已不需要
        "files": [
            "model.int8.onnx",
            "voices.bin",
            "tokens.txt",
            "lexicon-us-en.txt",
            "lexicon-gb-en.txt",
            "lexicon-zh.txt",
            "date-zh.fst",
            "number-zh.fst",
            "phone-zh.fst",
            "LICENSE.txt",
        ],
        # App 按此配置构造 sherpa-onnx OfflineTts（与模型文件布局解耦，不硬编码文件名）
        # zh* 字段：中文释义改用 Matcha-TTS 中文专用模型（与英文 Kokoro 共用同一模型目录）
        "tts": {
            "family": "kokoro",
            "model": "model.int8.onnx",
            "voices": "voices.bin",
            "tokens": "tokens.txt",
            "lexicons": ["lexicon-us-en.txt", "lexicon-gb-en.txt", "lexicon-zh.txt"],
            "ruleFsts": ["date-zh.fst", "number-zh.fst", "phone-zh.fst"],
            # Kokoro v1.1-zh voices.bin 顺序（按 HF voices 目录字典序）：
            # 0=af_maple(美音女) 1=af_sol 2=bf_vale(英音女) 3..=zf_001..zm_100(普通话)
            "voiceIds": {"us": 0, "uk": 2, "zh": 3},
            # 中文专用引擎（Matcha-TTS zh-baker）：文件缺失/加载失败时自动回退 Kokoro 中文音色
            "zhFamily": "matcha",
            "zhModel": "zh-matcha/model.onnx",
            "zhVocoder": "zh-matcha/vocos-22khz-univ.onnx",
            "zhTokens": "zh-matcha/tokens.txt",
            "zhLexicons": ["zh-matcha/lexicon.txt"],
            "zhRuleFsts": [
                "zh-matcha/date.fst",
                "zh-matcha/number.fst",
                "zh-matcha/phone.fst",
            ],
            "zhVoiceId": 0,
        },
    },
]

# 中文释义专用 Matcha-TTS 模型（tools/.cache/models/matcha-zh-baker），随 word_tts 模型包一起分发到
# `zh-matcha/` 子目录。缺目录时跳过（App 自动回退 Kokoro 中文音色）。
ZH_MATCHA_DIR = "matcha-zh-baker"
ZH_MATCHA_PREFIX = "zh-matcha"
ZH_MATCHA_FILES = [
    "model.onnx",
    "vocos-22khz-univ.onnx",
    "tokens.txt",
    "lexicon.txt",
    "date.fst",
    "number.fst",
    "phone.fst",
]


def _sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def _iso_now() -> str:
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def build_models(cache: Path, dist: Path, *, model_version_suffix: str = "") -> dict:
    out_dir = dist / "models"
    out_dir.mkdir(parents=True, exist_ok=True)
    models = []
    for spec in SPECS:
        src_dir = cache / spec["dir"]
        if not src_dir.is_dir():
            raise FileNotFoundError(f"缺少模型目录：{src_dir}（见 tools/alignment/README.md 模型下载步骤）")
        if spec.get("files"):
            files = [src_dir / rel for rel in spec["files"]]
            missing = [str(f) for f in files if not f.is_file()]
            if missing:
                raise FileNotFoundError(f"模型目录缺少文件：{missing}")
            rel_files = list(spec["files"])
        else:
            files = sorted(p for p in src_dir.iterdir() if p.is_file() and p.suffix in (".onnx", ".txt"))
            if not files:
                raise FileNotFoundError(f"模型目录为空：{src_dir}")
            rel_files = [p.name for p in files]
        # word_tts 可选附带中文专用 Matcha 模型（放到 zh-matcha/ 子目录）
        if spec.get("tts") and spec["tts"].get("zhFamily") == "matcha":
            zh_dir = cache / ZH_MATCHA_DIR
            zh_files = [zh_dir / name for name in ZH_MATCHA_FILES]
            if all(f.is_file() for f in zh_files):
                files = list(files) + zh_files
                rel_files = list(rel_files) + [f"{ZH_MATCHA_PREFIX}/{n}" for n in ZH_MATCHA_FILES]
            else:
                print(f"警告：缺少中文 Matcha 模型目录/文件（{zh_dir}），跳过 zh-matcha，App 将回退 Kokoro 中文音色", file=sys.stderr)
                for key in list(spec["tts"].keys()):
                    if key.startswith("zh") and key != "zhVoiceId":
                        spec["tts"].pop(key)
                spec["tts"].pop("zhVoiceId", None)
        zip_name = f"{spec['id']}.zip"
        zip_path = out_dir / zip_name
        with zipfile.ZipFile(zip_path, "w", compression=zipfile.ZIP_STORED) as zf:
            for rel, p in zip(rel_files, files):
                zf.write(p, arcname=rel)
        size = zip_path.stat().st_size
        sha = _sha256(zip_path)
        entry = {
            "id": spec["id"],
            "role": spec["role"],
            "name": spec["name"],
            "runtime": "sherpa-onnx",
            "version": spec["version"] + model_version_suffix,
            "sizeBytes": size,
            "sha256": sha,
            "url": f"models/{zip_name}",
            "description": spec["description"],
            "minFreeRamMb": spec["minFreeRamMb"],
            "minAppVersion": "0.1.0",
            "files": rel_files,
        }
        if spec.get("tts"):
            entry["tts"] = spec["tts"]
        models.append(entry)
    manifest = {
        "schemaVersion": 1,
        "generatedAt": _iso_now(),
        "models": models,
    }
    (out_dir / "manifest.json").write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    return manifest


def main() -> int:
    parser = argparse.ArgumentParser(description="生成端侧 ASR 模型包与 models/manifest.json")
    parser.add_argument("--cache", default=str(DEFAULT_CACHE))
    parser.add_argument("--dist", default=str(DEFAULT_DIST))
    args = parser.parse_args()
    manifest = build_models(Path(args.cache), Path(args.dist))
    for m in manifest["models"]:
        print(f"{m['id']}: {m['sizeBytes'] / 1048576:.1f} MB, sha256={m['sha256'][:16]}…, role={m['role']}")
    return 0


if __name__ == "__main__":
    sys.exit(main())

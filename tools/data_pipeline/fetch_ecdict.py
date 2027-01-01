#!/usr/bin/env python
"""下载 ECDICT 开源英汉词典到 tools/.cache/ecdict.csv（约 66MB）。

用法：
    python tools/data_pipeline/fetch_ecdict.py
    python tools/data_pipeline/fetch_ecdict.py --out D:/data/ecdict.csv
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent
ROOT = SCRIPT_DIR.parents[1]
sys.path.insert(0, str(SCRIPT_DIR))

from pipeline import ecdict  # noqa: E402

DEFAULT_DEST = ROOT / "tools" / ".cache" / "ecdict.csv"


def main() -> int:
    parser = argparse.ArgumentParser(description="下载 ECDICT 词典 CSV")
    parser.add_argument("--out", default=str(DEFAULT_DEST), help="保存路径")
    args = parser.parse_args()
    dest = Path(args.out)
    if dest.exists() and dest.stat().st_size > 1_000_000:
        print(f"已存在：{dest}（{dest.stat().st_size / 1048576:.1f} MB），跳过下载")
        return 0
    print(f"下载 ECDICT → {dest} ...")
    try:
        path = ecdict.download_ecdict(dest)
    except Exception as exc:  # noqa: BLE001
        print(f"失败：{exc}")
        return 1
    print(f"完成：{path}（{path.stat().st_size / 1048576:.1f} MB）")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

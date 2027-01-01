#!/usr/bin/env python3
"""把 tools/dist 的静态资源发布为 GitHub Release 附件 + 仓库内「直链清单」。

架构（App 三种资源获取方式之「公开静态资源 json（内部都是直链）」）：
  - 大文件（8 个资源包 zip + 3 个模型 zip，单文件 ≤2GiB）→ GitHub Release 附件，
    tag 形如 `resources-v<dataVersion>`（与应用版本 release 解耦）；
  - 清单（几 KB 的 JSON，内部全部改写为 Release 直链）→ 提交到仓库
    `resource-manifest/manifest.json` 与 `resource-manifest/models/manifest.json`；
  - App「离线资源管理」资源地址填：
      https://raw.githubusercontent.com/<owner>/<repo>/<branch>/resource-manifest/manifest.json
    （raw 支持子路径，App 推导的 `.../models/manifest.json` 也成立；
     github.com / *.githubusercontent.com 域名可走 App 内置 GitHub 镜像加速。）

为什么不能全塞 Release 附件：GitHub Release 附件名不允许包含 `/`，
而 App 固定按 `<manifest 同目录>/models/manifest.json` 推导模型清单地址，
所以清单必须放在支持子路径的地方（仓库 raw / GitHub Pages 均可，本脚本用仓库 raw）。

用法（需 gh CLI 已 `gh auth login`，且仓库已推送到 GitHub；公开仓库才能匿名下载）：
  python tools/publish_resources.py                       # 自动推断 repo/tag，发布 + 写清单
  python tools/publish_resources.py --repo owner/repo --branch main
  python tools/publish_resources.py --dry-run             # 只重写清单并打印，不调用 gh、不落盘
可选：--dist 路径（默认 tools/dist）、--out 路径（默认 resource-manifest/）、--tag。

发布后把 resource-manifest/ 下两个 JSON commit & push 即可（App 不需要重新发版）。
"""
from __future__ import annotations

import argparse
import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def gh(*args: str, check: bool = True) -> str:
    result = subprocess.run(
        ["gh", *args], capture_output=True, text=True, encoding="utf-8"
    )
    if check and result.returncode != 0:
        raise SystemExit(
            f"gh 命令失败：gh {' '.join(args)}\n{result.stderr.strip() or result.stdout.strip()}"
        )
    return (result.stdout or "").strip()


def detect_repo(explicit: str | None) -> str:
    if explicit:
        return explicit.strip("/")
    out = gh("repo", "view", "--json", "nameWithOwner", "-q", ".nameWithOwner")
    if not out:
        raise SystemExit("无法推断 GitHub 仓库（gh repo view 为空），请用 --repo owner/repo 指定")
    return out


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--dist", default=str(ROOT / "tools" / "dist"), help="资源产物目录（默认 tools/dist）")
    parser.add_argument("--out", default=str(ROOT / "resource-manifest"), help="直链清单输出目录（默认 resource-manifest/）")
    parser.add_argument("--repo", help="GitHub 仓库 owner/repo（默认 gh repo view 推断）")
    parser.add_argument("--branch", default="main", help="清单所在分支（默认 main）")
    parser.add_argument("--tag", help="资源 Release 的 tag（默认 resources-v<dataVersion>）")
    parser.add_argument("--dry-run", action="store_true", help="只重写清单并打印计划，不调用 gh、不写文件")
    args = parser.parse_args()

    dist = Path(args.dist).resolve()
    manifest_path = dist / "manifest.json"
    models_manifest_path = dist / "models" / "manifest.json"
    if not manifest_path.is_file() or not models_manifest_path.is_file():
        raise SystemExit(f"缺少 {manifest_path} 或 {models_manifest_path}，请先跑数据管线生成 tools/dist")

    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    models_manifest = json.loads(models_manifest_path.read_text(encoding="utf-8"))
    data_version = manifest.get("dataVersion")
    if not data_version:
        raise SystemExit("manifest.json 缺少 dataVersion")

    repo = detect_repo(args.repo)
    tag = args.tag or f"resources-v{data_version}"
    base = f"https://github.com/{repo}/releases/download/{tag}"

    # 1) 重写资源清单：packUrl（含 variants.usOnly 等变体）→ Release 附件直链（附件用扁平文件名）
    upload_files: list[Path] = []

    def rewrite_pack(entry: dict, key: str = "packUrl") -> None:
        pack_url = entry.get(key) or ""
        name = Path(pack_url.replace("\\", "/")).name
        if not name.endswith(".zip"):
            raise SystemExit(f"packUrl 不是 zip：{pack_url}")
        entry[key] = f"{base}/{name}"
        local = dist / pack_url
        if not local.is_file():
            raise SystemExit(f"缺少资源包文件：{local}")
        upload_files.append(local)

    for book in manifest.get("books", []):
        rewrite_pack(book)
        for variant in (book.get("variants") or {}).values():
            if isinstance(variant, dict) and variant.get("packUrl"):
                rewrite_pack(variant)

    # 2) 重写模型清单：url → Release 附件直链
    for model in models_manifest.get("models", []):
        url = model.get("url") or ""
        name = Path(url.replace("\\", "/")).name
        if not name.endswith(".zip"):
            raise SystemExit(f"模型 url 不是 zip：{url}")
        model["url"] = f"{base}/{name}"
        local = dist / url
        if not local.is_file():
            raise SystemExit(f"缺少模型文件：{local}")
        upload_files.append(local)

    manifest_text = json.dumps(manifest, ensure_ascii=False, indent=2) + "\n"
    models_text = json.dumps(models_manifest, ensure_ascii=False, indent=2) + "\n"

    out_dir = Path(args.out).resolve()
    total_mb = sum(f.stat().st_size for f in upload_files) / 1024 / 1024
    print(f"仓库：{repo}  tag：{tag}  dataVersion：{data_version}")
    print(f"待上传附件：{len(upload_files)} 个，共 {total_mb:.1f} MB")
    for f in upload_files:
        size_mb = f.stat().st_size / 1024 / 1024
        if size_mb > 2048:
            raise SystemExit(f"附件 {f.name} 为 {size_mb:.0f}MB，超过 GitHub Release 单文件 2GiB 上限")
        print(f"  - {f.name}  {size_mb:.1f} MB")
    print(f"清单 packUrl 示例：{manifest['books'][0]['packUrl']}")
    print(f"模型 url 示例：{models_manifest['models'][0]['url']}")

    if args.dry_run:
        print("[dry-run] 不调用 gh、不写文件")
        return

    # 3) 写仓库内直链清单（App 的模型清单地址按 <manifest 目录>/models/manifest.json 推导）
    (out_dir / "models").mkdir(parents=True, exist_ok=True)
    (out_dir / "manifest.json").write_text(manifest_text, encoding="utf-8")
    (out_dir / "models" / "manifest.json").write_text(models_text, encoding="utf-8")
    print(f"已写入直链清单：{out_dir / 'manifest.json'}、{out_dir / 'models' / 'manifest.json'}")

    # 4) 创建/复用资源 Release 并上传附件
    notes = (
        f"静态资源包 dataVersion={data_version}（自动发布 by tools/publish_resources.py）。\n"
        f"清单直链见仓库 resource-manifest/ 目录；App 资源地址：\n"
        f"https://raw.githubusercontent.com/{repo}/{args.branch}/resource-manifest/manifest.json"
    )
    view = gh("release", "view", tag, "-R", repo, check=False)
    if not view:
        gh(
            "release", "create", tag,
            "-R", repo,
            "--title", f"静态资源包 dataVersion {data_version}",
            "--notes", notes,
            "--latest=false",
        )
        print(f"已创建 Release：{tag}")
    else:
        print(f"复用已有 Release：{tag}")
    gh("release", "upload", tag, *[str(f) for f in upload_files], "-R", repo, "--clobber")
    print("附件上传完成。")

    print("\n后续两步：")
    print(f"  1) git add {Path(args.out).name} && git commit && git push")
    print(f"  2) App 资源地址填：https://raw.githubusercontent.com/{repo}/{args.branch}/resource-manifest/manifest.json")


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        sys.exit(130)

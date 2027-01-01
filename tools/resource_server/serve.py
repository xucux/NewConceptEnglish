#!/usr/bin/env python
"""本地资源服务（M1：局域网分发 manifest / 资源包 / 模型清单）。

只用 Python 标准库（http.server + ThreadingHTTPServer），无需 pip 安装：
    python tools/resource_server/serve.py --port 8000
    # 默认分发 ../dist（由 tools/data_pipeline 构建）

接口：
    GET /health                      健康检查
    GET /manifest.json               资源索引（books[].packUrl / variants.usOnly.packUrl）
    GET /packs/<name>.zip            资源包（支持 Range 断点续传）
    GET /models/manifest.json        模型清单（M5 前返回空列表）
    GET /models/<name>               模型文件（若存在）
"""

from __future__ import annotations

import argparse
import json
import mimetypes
import re
import socket
import sys
from datetime import datetime, timezone
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import unquote, urlsplit

SCRIPT_DIR = Path(__file__).resolve().parent
DEFAULT_DIST = SCRIPT_DIR.parent / "dist"

CHUNK_SIZE = 256 * 1024
_RANGE_RE = re.compile(r"^bytes=(\d*)-(\d*)$")
_SAFE_NAME = re.compile(r"^[A-Za-z0-9_.\-]+$")


def _utc_now() -> str:
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def parse_range(header: str, total: int) -> tuple[int, int] | None | str:
    """解析单段 Range 头。

    返回 (start, end) 闭区间；无 Range 返回 None；非法/越界返回 'invalid'。
    """
    m = _RANGE_RE.match(header.strip())
    if not m:
        return "invalid"
    start_s, end_s = m.group(1), m.group(2)
    if not start_s and not end_s:
        return "invalid"
    if not start_s:
        # suffix: bytes=-N
        length = int(end_s)
        if length <= 0:
            return "invalid"
        start = max(total - length, 0)
        end = total - 1
    else:
        start = int(start_s)
        end = int(end_s) if end_s else total - 1
        if end >= total:
            end = total - 1
    if start > end or start >= total:
        return "invalid"
    return start, end


class ResourceServer(ThreadingHTTPServer):
    daemon_threads = True
    allow_reuse_address = True

    def __init__(self, addr: tuple[str, int], dist_dir: Path):
        self.dist_dir = dist_dir
        super().__init__(addr, ResourceHandler)


class ResourceHandler(BaseHTTPRequestHandler):
    server: ResourceServer
    protocol_version = "HTTP/1.1"

    # ---- 工具方法 ----
    def _send_json(self, status: int, payload: dict) -> None:
        body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(body)

    def _resolve_file(self, url_path: str) -> Path | None:
        dist = self.server.dist_dir
        if url_path in ("/manifest.json",):
            p = dist / "manifest.json"
        elif url_path.startswith("/packs/"):
            name = url_path[len("/packs/"):]
            if not _SAFE_NAME.match(name) or not name.endswith(".zip"):
                return None
            p = dist / "packs" / name
        elif url_path.startswith("/models/"):
            name = url_path[len("/models/"):]
            if not _SAFE_NAME.match(name):
                return None
            p = dist / "models" / name
        else:
            return None
        try:
            resolved = p.resolve()
            if not str(resolved).startswith(str(dist.resolve())):
                return None
        except OSError:
            return None
        return p if p.is_file() else None

    def _serve_file(self, path: Path) -> None:
        total = path.stat().st_size
        ctype = mimetypes.guess_type(path.name)[0] or "application/octet-stream"
        if path.suffix == ".json":
            ctype = "application/json; charset=utf-8"
        elif path.suffix == ".zip":
            ctype = "application/zip"

        start, end = 0, total - 1
        status = 200
        range_header = self.headers.get("Range")
        if range_header:
            parsed = parse_range(range_header, total)
            if parsed == "invalid":
                self.send_response(416)
                self.send_header("Content-Range", f"bytes */{total}")
                self.send_header("Content-Length", "0")
                self.end_headers()
                return
            if parsed is not None:
                start, end = parsed  # type: ignore[misc]
                status = 206

        length = end - start + 1 if total > 0 else 0
        self.send_response(status)
        self.send_header("Content-Type", ctype)
        self.send_header("Accept-Ranges", "bytes")
        self.send_header("Content-Length", str(length))
        if status == 206:
            self.send_header("Content-Range", f"bytes {start}-{end}/{total}")
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        if self.command == "HEAD" or length == 0:
            return

        remaining = length
        try:
            with open(path, "rb") as f:
                f.seek(start)
                while remaining > 0:
                    chunk = f.read(min(CHUNK_SIZE, remaining))
                    if not chunk:
                        break
                    self.wfile.write(chunk)
                    remaining -= len(chunk)
        except (ConnectionResetError, ConnectionAbortedError, BrokenPipeError):
            # 客户端取消/断点续传中途断开属正常情况
            pass

    # ---- HTTP 方法 ----
    def do_HEAD(self) -> None:  # noqa: N802
        self._handle_get()

    def do_GET(self) -> None:  # noqa: N802
        self._handle_get()

    def _handle_get(self) -> None:
        path = unquote(urlsplit(self.path).path)
        if path == "/health":
            dist = self.server.dist_dir
            packs = sorted(p.name for p in (dist / "packs").glob("*.zip")) if (dist / "packs").exists() else []
            self._send_json(
                200,
                {
                    "status": "ok",
                    "service": "nce-resource-server",
                    "time": _utc_now(),
                    "dist": str(dist),
                    "manifestReady": (dist / "manifest.json").exists(),
                    "packs": packs,
                },
            )
            return

        if path in ("/", "/index.html"):
            manifest = self._load_manifest()
            if manifest is None:
                self._send_json(404, {"error": "manifest.json 不存在，请先运行 tools/data_pipeline/run_pipeline.py"})
                return
            self._send_json(
                200,
                {
                    "service": "新概念英语学习 · 本地资源服务",
                    "manifest": "/manifest.json",
                    "models": "/models/manifest.json",
                    "books": [
                        {
                            "bookId": b.get("bookId"),
                            "title": b.get("title"),
                            "packUrl": "/" + str(b.get("packUrl", "")),
                            "sizeMB": round(b.get("sizeBytes", 0) / 1048576, 1),
                        }
                        for b in manifest.get("books", [])
                    ],
                },
            )
            return

        if path == "/models/manifest.json":
            models_manifest = self.server.dist_dir / "models" / "manifest.json"
            if models_manifest.is_file():
                self._serve_file(models_manifest)
            else:
                self._send_json(200, {"schemaVersion": 1, "models": []})
            return

        file_path = self._resolve_file(path)
        if file_path is None:
            self._send_json(404, {"error": f"not found: {path}"})
            return
        self._serve_file(file_path)

    def _load_manifest(self) -> dict | None:
        p = self.server.dist_dir / "manifest.json"
        if not p.is_file():
            return None
        try:
            return json.loads(p.read_text(encoding="utf-8"))
        except (OSError, ValueError):
            return None

    def log_message(self, fmt: str, *args: object) -> None:  # noqa: A003
        sys.stdout.write("[%s] %s\n" % (datetime.now().strftime("%H:%M:%S"), fmt % args))
        sys.stdout.flush()


# ---------------------------------------------------------------------------
# 启动辅助：局域网地址、可选二维码
# ---------------------------------------------------------------------------


def local_ipv4_addresses() -> list[str]:
    ips: list[str] = []
    # 通过 UDP 连接探测默认出口网卡地址（不会真的发包）
    for probe in ("10.255.255.255", "8.8.8.8"):
        try:
            s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
            s.settimeout(0.2)
            s.connect((probe, 1))
            ip = s.getsockname()[0]
            s.close()
            if ip and not ip.startswith("127.") and ip not in ips:
                ips.append(ip)
        except OSError:
            pass
    try:
        for info in socket.getaddrinfo(socket.gethostname(), None, socket.AF_INET):
            ip = info[4][0]
            if ip and not ip.startswith("127.") and ip not in ips:
                ips.append(ip)
    except OSError:
        pass
    return ips


def print_qr(text: str) -> bool:
    try:
        import qrcode  # type: ignore
    except Exception:
        return False
    try:
        qr = qrcode.QRCode(border=1)
        qr.add_data(text)
        qr.make(fit=True)
        qr.print_ascii(invert=True)
        return True
    except Exception:
        return False


def main() -> int:
    parser = argparse.ArgumentParser(description="新概念英语学习 · 本地资源服务")
    parser.add_argument("--host", default="0.0.0.0")
    parser.add_argument("--port", type=int, default=8000)
    parser.add_argument("--dist", default=str(DEFAULT_DIST))
    parser.add_argument("--no-qr", action="store_true")
    args = parser.parse_args()

    dist = Path(args.dist).resolve()
    if not dist.exists():
        print(f"[warn] dist 目录不存在：{dist}（先运行 tools/data_pipeline/run_pipeline.py）")
    server = ResourceServer((args.host, args.port), dist)
    port = server.server_address[1]

    print("=" * 64)
    print(" 新概念英语学习 · 本地资源服务")
    print(f" 根目录 : {dist}")
    print(f" 监听   : {args.host}:{port}")
    print("-" * 64)
    urls: list[str] = [f"http://127.0.0.1:{port}/manifest.json"]
    for ip in local_ipv4_addresses():
        urls.append(f"http://{ip}:{port}/manifest.json")
    print(" App「离线资源管理」填写的资源地址：")
    for u in urls:
        print(f"   {u}")
    print(" 手机与电脑需在同一 Wi-Fi；Android 模拟器可用 http://10.0.2.2:%d/manifest.json" % port)
    primary_lan = next((u for u in urls if "127.0.0.1" not in u), urls[0])
    if not args.no_qr:
        if print_qr(primary_lan):
            print(f" ↑ 扫码查看清单地址：{primary_lan}")
        else:
            print(" （未安装可选依赖 qrcode，跳过二维码；pip install qrcode 后可显示）")
    print("=" * 64)
    sys.stdout.flush()
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\n已停止")
    finally:
        server.server_close()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

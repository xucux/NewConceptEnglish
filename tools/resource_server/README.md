# resource_server — 开发期本地资源小工具（M1 遗留）

> ⚠️ **真正的后端已迁移到 [`../../server_go/`](../../server_go/README.md)**（Go + 内嵌数据库）：提供同协议的 `manifest.json` / `packs` Range / `models` 资源分发，并新增用户注册登录、学习数据同步与 Docker 部署。
> 本脚本仅用于**开发/内测期**在本机快速起一个只读资源服务（无账号、无同步、无鉴权）；不要再把它当作生产/正式后端使用。

纯 Python 标准库（`http.server.ThreadingHTTPServer`），无需 pip 安装；分发 `tools/dist/` 下的资源包与清单。

```bash
python tools/resource_server/serve.py                  # 默认 0.0.0.0:8000，dist=../dist
python tools/resource_server/serve.py --port 8000 --dist ../dist --no-qr
python tools/resource_server/build_manifest.py         # 扫描 packs/*.zip 重建 manifest.json
```

启动后会打印所有可用地址，例如：

```
App「离线资源管理」填写的资源地址：
   http://127.0.0.1:8000/manifest.json
   http://192.168.x.x:8000/manifest.json
 手机与电脑需在同一 Wi-Fi；Android 模拟器可用 http://10.0.2.2:8000/manifest.json
```

装了可选依赖 `qrcode`（`pip install qrcode`）时还会打印终端二维码；没装则跳过，不影响使用。

## 接口

| 方法与路径 | 说明 |
| --- | --- |
| `GET /health` | 健康检查：dist 路径、manifest 是否就绪、zip 列表 |
| `GET /` | 服务信息与各册 packUrl / 大小 |
| `GET /manifest.json` | 资源清单（App「获取资源列表」拉取） |
| `GET /packs/<name>.zip` | 资源包，**支持 Range 断点续传**（`206 Partial Content` + `Content-Range`；非法 Range 返回 416） |
| `GET /models/manifest.json` | 模型清单（不存在时返回空 `models: []`，供 M5 模型中心使用） |
| `GET /models/<name>` | 模型文件（若存在） |

- 仅允许访问 `dist/` 下的白名单文件：packs 下 `*.zip`、models 下文件名匹配 `[A-Za-z0-9_.-]+`，并做目录归属校验（`..` / 编码穿越返回 404）。
- 响应带 `Accept-Ranges: bytes`、`Content-Length`、`Cache-Control: no-store`；GET/HEAD 均支持。
- 仅用于开发/内测局域网分发，不做鉴权、不暴露公网；分享给他人优先「直接发 zip + 对方 App 导入」。需要账号登录、学习数据同步或 Docker 部署时请使用 `server_go/`。

## build_manifest.py

扫描 `dist/packs/*.zip`，读取 zip 内 `<packKey>/pack.json`，重新计算每包的 `sizeBytes / sha256`，重建 `manifest.json`（书籍条目、`variants.usOnly`）并在缺失时生成空的 `models/manifest.json`。用于手工替换/新增 zip 后快速刷新索引，无需重跑整条数据管线。

```bash
python tools/resource_server/build_manifest.py --dist ../dist
```

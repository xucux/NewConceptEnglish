# resource-manifest/ — GitHub 直链资源清单（由脚本生成，勿手改）

本目录下的两个文件由 `python tools/publish_resources.py` 生成：

- `manifest.json` — 资源清单，`books[].packUrl`（含 `variants.usOnly.packUrl`）已改写为
  GitHub Release 附件的**绝对直链**；
- `models/manifest.json` — 模型清单，`models[].url` 同样是 Release 直链。

对应的大文件（8 个资源包 zip + 3 个模型 zip）在 GitHub Release
`resources-v<dataVersion>` 里（由脚本用 `gh release upload` 上传）。

## App 侧使用

「离线资源管理 → 资源地址」填：

```
https://raw.githubusercontent.com/<owner>/<repo>/<branch>/resource-manifest/manifest.json
```

App 会按 `<manifest 同目录>/models/manifest.json` 自动找到模型清单；
`github.com` / `*.githubusercontent.com` 域名可走 App 内置的 GitHub 镜像加速。

## 更新流程（dataVersion 变更时）

```bash
python tools/data_pipeline/run_pipeline.py --require-words --require-alignment   # 重建 tools/dist
python tools/publish_resources.py                                                # 上传 Release 附件 + 重写本目录
git add resource-manifest && git commit && git push                              # 客户端即刻生效，无需发版
```

注意：仓库需为公开（匿名下载 Release 附件与 raw 文件）；Release 附件单文件上限 2GiB。

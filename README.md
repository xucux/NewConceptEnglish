# 新概念英语学习 App（NewConceptEnglishApp）

面向《新概念英语》1–4 册的自托管学习应用：Flutter 客户端（Android 优先）+ Go 自托管后端（资源分发 / 注册登录 / 学习数据同步）+ Python 数据清洗与打包工具链。

## 目录结构

| 目录 | 定位 | 说明 |
| --- | --- | --- |
| `待处理资源/` | 原始素材 | 未清洗的音频 / LRC / 旧版 JSON（约 2.8GB，不入 git）；管线输入源 |
| `server_go/` | **Golang 后端（真正的服务端）** | 单二进制 + bbolt 内嵌数据库：资源分发（兼容现有 manifest 协议，Range 断点续传）、用户注册登录、学习数据同步、Docker 部署。详见 [`server_go/README.md`](server_go/README.md) |
| `tools/` | Python 工具：清洗与数据处理 | 数据管线 `data_pipeline/`（规范化 / 补录 / 断句合并 / LLM 词表清洗 / 打包校验）、对齐 `alignment/`、模型打包 `models/`；产物在 `tools/dist/`（不入 git）。`tools/resource_server/` 仅为**开发期本地小工具**，正式后端请看 `server_go/` |
| `flutter_nce_app/` | Flutter 客户端 | 离线优先学习 App：课程 / 练习 / 我的 3 Tab，课文播放、单词本、练习中心、跟读评分、模型中心、本地备份、可选的账号与云端同步。详见 [`flutter_nce_app/README.md`](flutter_nce_app/README.md) |
| `doc/` | 设计与素材文档 | 需求描述、原型 HTML、参考截图 |
| `plan/` | 迭代计划 | [`plan/flutter-refactor-plan.md`](plan/flutter-refactor-plan.md)（当前 v1.2，含决策记录与里程碑进度） |

> 历史说明：旧版 `uniapp-nce-app/` 与 `java_parse_project/` 已与 2027-01-01 物理删除（不再维护）；相关功能与数据已由 Flutter 客户端和 Python 管线承接。

## 快速开始

### 1. 启动后端（资源 + 账号 + 同步）

```bash
cd server_go
go test ./...                                    # 全部后端测试
go run ./cmd/nce-server -addr :8080 -data ./data -dist ../tools/dist
# 或 Docker：
docker compose up -d --build                     # 资源卷默认挂载 ../tools/dist
curl http://127.0.0.1:8080/health
```

> 制品发布（`.github/workflows/release.yml`）：推送到 GitHub 后，打 `v*` tag 会自动构建
> `ghcr.io/<owner>/nce-server` 双架构镜像（amd64/arm64）、linux amd64/arm64 静态二进制，以及
> **Android APK（universal / arm64-v8a / armeabi-v7a）**，全部挂到同一个 GitHub Release（含 `checksums.txt`）。
> APK 签名：在仓库 secrets 配 `ANDROID_KEYSTORE_BASE64` / `ANDROID_KEYSTORE_PASSWORD` /
> `ANDROID_KEY_ALIAS` / `ANDROID_KEY_PASSWORD` 即用正式 keystore 签名；不配置则回退 debug 签名。
> 服务器可 `docker run ghcr.io/<owner>/nce-server:latest` 或下载二进制直接运行，无需现场构建。

App 内：
- 离线资源 → 资源地址填 `http://<服务器IP>:8080/manifest.json`
- 设置 → 账号与同步 → 服务端地址填 `http://<服务器IP>:8080` → 注册 / 登录 → 开启「开启用户信息服务端托管」

### 2. 数据管线（Python，构建资源包）

```bash
python tools/data_pipeline/run_pipeline.py --require-words --require-alignment
python tools/models/build_models.py
```

### 3. 客户端（Flutter）

```bash
cd flutter_nce_app
flutter pub get && flutter analyze && flutter test
flutter run
```

## 客户端获取资源的三种方式

1. **私有/自建服务器部署**：`server_go` 提供 `manifest.json` + `packs/*.zip` + `models/*`（协议与 App 完全兼容，支持 Range 断点续传与 sha256 校验）；
2. **公开静态资源 JSON（内部直链）**：把 `manifest.json` 与资源包放到任意静态托管/CDN，App 资源地址填该 `manifest.json`（`packUrl` 可为相对路径或绝对直链）；
3. **本地文件导入**：把分册 zip 传到手机，App「离线资源管理 → 导入 zip」直接安装。

其中方式 2 的「静态资源 json + 直链」可以直接落在 GitHub 上（无需自有 CDN）：
大文件（资源包 / 模型 zip）作为 **GitHub Release 附件**，几 KB 的清单 JSON 提交到仓库
`resource-manifest/`，内部全部改写为 Release 直链。详见 `resource-manifest/README.md` 与
`tools/publish_resources.py`（一条命令完成上传与清单改写）：

```bash
python tools/publish_resources.py        # 需 gh CLI 已登录、仓库公开
# App 资源地址填：
# https://raw.githubusercontent.com/<owner>/<repo>/main/resource-manifest/manifest.json
```

限制说明：Release 附件单文件上限 2GiB（当前最大单包 356MB，总量约 2.1GB 均可）；
LFS 免费额度（1GiB/月带宽）与 raw 单文件 100MB 上限都不适合放资源包，不要用；
不建议把资源打进 GHCR 镜像（镜像会膨胀 2GB+，更新资源需重推镜像）。

## 可选：账号与云端同步

- 默认完全离线：所有学习数据仅保存在本机 SQLite，不会上传。
- 在「设置 → 账号与同步」填写自建服务端地址并注册/登录、开启托管后，8 类学习数据（学习进度、学习会话、单词复习、练习作答、错题本、练习会话、跟读评分、单词本）按 revision 增量同步；冲突按更新时间 LWW；删除以墓碑同步。
- 不同步：外观/播放偏好、资源包、模型文件、跟读录音、下载记录。
- 退出登录 / 关闭托管 / 注销云端账号后可回到纯本地；注销会删除服务器上的账号与数据、保留本机数据。
- 协议与隐私说明已同步更新（应用内「用户协议与隐私说明」第四节）。

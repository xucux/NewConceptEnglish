<h1 align="center">NewConceptEnglishApp</h1>

<p align="center">
  <strong>面向《新概念英语》1–4 册的离线优先、可自托管学习应用</strong>
</p>

<p align="center">
  <a href="https://github.com/xucux/NewConceptEnglish/actions/workflows/flutter-ci.yml"><img src="https://github.com/xucux/NewConceptEnglish/actions/workflows/flutter-ci.yml/badge.svg" alt="CI"></a>
  <a href="https://github.com/xucux/NewConceptEnglish/releases"><img src="https://img.shields.io/github/v/release/xucux/NewConceptEnglish?display_name=tag" alt="Release"></a>
  <a href="https://github.com/xucux/NewConceptEnglish/stargazers"><img src="https://img.shields.io/github/stars/xucux/NewConceptEnglish" alt="Stars"></a>
  <a href="https://github.com/xucux/NewConceptEnglish/issues"><img src="https://img.shields.io/github/issues/xucux/NewConceptEnglish" alt="Issues"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-Apache%202.0-blue.svg" alt="License: Apache-2.0"></a>
  <img src="https://img.shields.io/badge/Flutter-3.44.2-02569B?logo=flutter" alt="Flutter">
  <img src="https://img.shields.io/badge/Go-1.26-00ADD8?logo=go" alt="Go">
  <img src="https://img.shields.io/badge/Python-3.11%2B-3776AB?logo=python" alt="Python">
</p>

一个围绕《新概念英语》1–4 册（276 课）构建的完整学习与数据工具链：**Flutter 客户端**（Android 优先，离线优先）+ **Go 单二进制自托管后端**（资源分发 / 账号 / 学习数据同步）+ **Python 数据清洗、强制对齐与模型打包管线**。默认完全离线运行；需要多设备同步时，可接入自己的服务器。

> 仓库地址：<https://github.com/xucux/NewConceptEnglish>

## 实机截图


<p align="center">
  <img src="doc/screenshots/01-courses.png" width="200" alt="课程列表">
  <img src="doc/screenshots/02-lessons.png" width="200" alt="分册课次">
  <img src="doc/screenshots/03-listening.png" width="200" alt="课文精听与点读">
  <img src="doc/screenshots/04-words.png" width="200" alt="本课单词">
</p>
<p align="center">
  <img src="doc/screenshots/05-practice.png" width="200" alt="本课练习">
  <img src="doc/screenshots/06-quiz.png" width="200" alt="词义选择作答">
  <img src="doc/screenshots/07-stats.png" width="200" alt="学习统计">
  <img src="doc/screenshots/08-me.png" width="200" alt="我的">
</p>

## 特性

- **课文精听与点读**：美音 / 英音独立时间轴、逐句高亮、点读 / 连读 / 听读 / 单句循环、倍速、中英显示切换、句内搜索；运行时静音区间校准。
- **词表与单词本**：276 课语境词表（音标、词性、CEFR、释义、例句）与系统 TTS / 可选离线 Kokoro 朗读；单词本独立保存，资源包更新不丢失。
- **练习中心**：7 类题型（词义、拼写、填空、听音选句、排序、听写、互译）、每日目标、错题本、SM-2 间隔复习与学习统计。
- **端侧跟读评分**：离线 sherpa-onnx Zipformer 转写，按文本准确度 / 完整度 / 流利度打分，逐词高亮与录音对比；可选流式实时纠偏。
- **离线资源包**：完整包 / 仅美音包，含词表、词级强制对齐、随包封面；支持 Range 断点续传、SHA-256 校验、zip-slip 防护与本地 zip 手动导入；内置 GitHub 镜像加速预设。
- **外观与备份**：3 套主题 × 明暗模式 × 6 款开源字体；本地 JSON 备份与恢复。
- **可选账号与云端同步**：8 类学习数据按 revision 增量同步、LWW 冲突处理、删除墓碑；默认关闭，偏好/资源包/模型/录音不上传。
- **一键发布**：推送 `v*` tag 自动构建 Android APK（universal / arm64-v8a / armeabi-v7a）、GHCR 双架构镜像与 Linux 静态二进制，并附带 `checksums.txt`。

## 架构

```mermaid
flowchart LR
    subgraph pipeline["构建期 · Python 工具链"]
        raw["原始音频 / LRC / 词典"] --> prep["tools/data_pipeline<br/>清洗 · 词表 · 打包"]
        prep --> align["tools/alignment<br/>美 / 英音强制对齐"]
        prep --> models["tools/models<br/>ASR / TTS 模型包"]
        align --> dist["tools/dist<br/>manifest + packs + models"]
        models --> dist
        dist --> pub["tools/publish_resources.py"]
        pub --> ghrel["GitHub Release<br/>resources-v6"]
        pub --> rawman["resource-manifest/<br/>raw 直链清单"]
    end

    subgraph client["客户端 · Flutter (Android 优先)"]
        app["离线学习 App<br/>SQLite · 音频引擎 · 端侧 ASR/TTS"]
    end

    subgraph server["可选自托管 · Go 单二进制"]
        srv["server_go (bbolt)<br/>资源分发 · 账号 · 同步"]
    end

    ghrel -->|"默认资源地址"| app
    rawman -->|"manifest.json"| app
    srv -->|"manifest / packs / models"| app
    app -->|"8 类学习数据增量同步"| srv
    dist -->|"可选自建分发"| srv
```

## 快速开始

### 1. 安装客户端

需要 Flutter 3.44.2（Dart SDK ^3.12.2）与 Android SDK：

```bash
git clone https://github.com/xucux/NewConceptEnglish.git
cd NewConceptEnglish/flutter_nce_app
flutter pub get
dart run build_runner build        # 生成 drift / freezed / json_serializable 代码
flutter run                        # 或 flutter build apk --release --split-per-abi
```

推送 `v*` tag 后，[Release workflow](.github/workflows/release.yml) 会自动把 release APK 挂到 [GitHub Releases](https://github.com/xucux/NewConceptEnglish/releases)；也可配置签名 secrets 使用正式 keystore（未配置则回退 debug 签名）。

### 2. 下载课程资源

App 默认资源地址已指向本仓库的 raw 清单，无需自建服务器：

```text
https://raw.githubusercontent.com/xucux/NewConceptEnglish/main/resource-manifest/manifest.json
```

打开 App →「我的 → 离线资源管理」→「资源地址」Tab 确认来源（默认 GitHub 直链，或跟随已设置的同步服务端）→「分册下载」Tab 拉取清单并按册选择 **完整包（美音 + 英音）** 或 **仅美音包** 下载；下载支持断点续传与 SHA-256 校验。访问 GitHub 较慢时，可在「资源地址」Tab 开启内置的 GitHub 镜像加速预设或填写自定义前缀；本地 zip 导入与已安装资源管理在「本地管理」Tab。

资源包与模型文件托管在 [`resources-v6` Release](https://github.com/xucux/NewConceptEnglish/releases/tag/resources-v6)（当前 dataVersion=6，4 册完整包约 1.2GB，另有 3 个可选端侧模型包）。也可以把分册 zip 传到手机，通过「导入 zip」直接安装。

### 3. 可选：自建后端与云端同步

如果不需多设备同步，可跳过本节——**默认所有学习数据仅保存在本机 SQLite**。

使用 GHCR 镜像（amd64 / arm64）：

```bash
docker run -d --name nce-server --restart unless-stopped \
  -p 8080:8080 \
  -v /srv/nce/data:/data \
  -v /srv/nce/dist:/dist:ro \
  ghcr.io/xucux/nce-server:latest
```

或下载 Linux 静态二进制 / 从源码运行：

```bash
cd server_go
go test ./...
go run ./cmd/nce-server -addr :8080 -data ./data -dist ../tools/dist
curl http://127.0.0.1:8080/health
```

> `-data` 持久化 `nce.db`（bbolt 单文件）；`-dist` 为资源目录，缺省或留空时资源接口返回 404，账号与同步功能仍可正常使用。公网部署请在前面加 Nginx / Caddy 提供 TLS，不要把明文 8080 直接暴露公网。

App 侧配置（只需填一次服务端地址）：

- 「我的 → 账号与同步」→ 服务端地址填 `http://<服务器IP>:8080` →「保存并检测」自动校验连通性与资源目录 → 填写昵称（选填）+ 用户名 + 密码 →「注册并登录」→ 按需开启「开启用户信息服务端托管」
- 头像与昵称属于云端账号资料：注册可带昵称，登录后可在「我的」或「账号与同步」编辑昵称、选择本地图片作头像（端侧居中裁切压缩为 192×192 PNG 后上传），同一账号跨设备自动同步；未登录时使用本机头像与昵称
- 「离线资源管理 → 资源地址」默认「跟随同步服务端」，自动拉取 `http://<服务器IP>:8080/manifest.json`（模型清单同源）；也可以切到「自定义地址」单独指定清单地址
- 更换服务端地址前会二次确认：退出当前云端账号并清空同步游标，但保留本机学习数据

同步覆盖学习进度、学习会话、单词复习、练习作答、错题本、练习会话、跟读评分、单词本共 8 类数据；退出登录、关闭托管或注销云端账号均可回到纯本地模式（注销只删除服务端数据，保留本机数据）。详见 [`server_go/README.md`](server_go/README.md)。

## 技术栈

| 层 | 技术 | 说明 |
| --- | --- | --- |
| 客户端 | Flutter 3.44.2 / Riverpod 3 / go_router / Drift (SQLite) / freezed | Material 3，离线优先，Android `minSdk 24` |
| 音频与端侧推理 | just_audio / record / flutter_tts / sherpa-onnx | 句子级播放、录音转写、离线 Kokoro TTS（可选模型） |
| 后端 | Go 1.26（标准库 `net/http` + bbolt + Argon2id） | 单二进制、无外部服务、Range 断点续传、令牌只存 SHA-256 摘要 |
| 数据管线 | Python 3.11+ / ffmpeg / Silero VAD / sherpa-onnx Zipformer | 资源清洗、LLM 词表、美/英音强制对齐、模型打包与校验 |
| CI/CD | GitHub Actions | `flutter analyze/test` + `go vet/test`；tag 触发多平台制品发布 |

## 目录结构

| 目录 | 说明 |
| --- | --- |
| [`flutter_nce_app/`](flutter_nce_app/) | Flutter 客户端：课程 / 练习 / 我的 3 Tab，离线资源、模型中心、跟读、同步等；[详见 README](flutter_nce_app/README.md) |
| [`server_go/`](server_go/) | **正式后端**：资源分发、注册登录、学习数据同步、Docker 部署；[详见 README](server_go/README.md) |
| [`tools/`](tools/) | Python 工具链：`data_pipeline/`（清洗 / 词表 / 打包校验）、`alignment/`（强制对齐）、`models/`（模型打包）、`publish_resources.py`（发布直链清单）；`resource_server/` 仅开发期本地小工具；[详见 README](tools/README.md) |
| [`resource-manifest/`](resource-manifest/) | 由脚本生成的 GitHub Release 直链清单（`manifest.json`、`models/manifest.json`）；[详见 README](resource-manifest/README.md) |
| [`doc/`](doc/) | 原型 HTML、设计素材 |
| [`plan/`](plan/) | 迭代计划与决策记录：[`flutter-refactor-plan.md`](plan/flutter-refactor-plan.md) |
| [`.github/workflows/`](.github/workflows/) | CI 与 Release 工作流 |

> `待处理资源/`、`tools/dist/`、`tools/.cache/` 等体积较大的原始素材与构建产物不纳入 Git。

## 开发指南

### 本地全链路

```bash
# 终端 A：构建资源包与端侧模型，启动开发期本地资源服务（:8000）
python tools/data_pipeline/fetch_ecdict.py
python tools/data_pipeline/run_word_pipeline.py --provider auto
python tools/data_pipeline/run_pipeline.py --require-words --require-alignment
python tools/models/build_models.py
python tools/resource_server/serve.py

# 终端 B：启动 Go 后端（可选，用于账号与同步；:8080）
cd server_go && go run ./cmd/nce-server -addr :8080 -data ./data -dist ../tools/dist

# 终端 C：运行客户端
cd flutter_nce_app && flutter pub get && flutter run
```

在 App「离线资源管理」中把资源地址改为终端 A 打印的局域网 `manifest.json` 地址即可联调；词表清洗可选配置 OpenAI 兼容的 LLM 端点（模板见 [`tools/.env.example`](tools/.env.example)，未配置时回退离线 ECDICT 词典）。

### 测试

```bash
cd flutter_nce_app && flutter analyze && flutter test
cd server_go && go vet ./... && go test ./...
python -m unittest discover -s tools/data_pipeline/tests -v
python -m unittest discover -s tools/alignment/tests -v
```

上述检查同样由 [CI workflow](.github/workflows/flutter-ci.yml) 在 push / PR 时自动执行。

### 发布资源清单

当 `dataVersion` 变化时，重建 `tools/dist` 并运行：

```bash
python tools/publish_resources.py     # 需 gh CLI 已登录、仓库公开
git add resource-manifest && git commit && git push
```

脚本会把资源包与模型上传到 `resources-v<dataVersion>` Release，并改写 `resource-manifest/` 中的直链；客户端无需发版即可生效。

## 已知限制

- 资源包体积较大（单包最大约 356MB），首次学习需下载相应分册；不含原始素材的仓库本身很小。
- 后端使用 bbolt 单文件内嵌数据库，定位为个人 / 小团队自托管，单实例部署；需要水平扩展时应更换 PostgreSQL / MySQL。
- 暂未实现邮箱验证与找回密码；忘记密码需重新注册或由管理员清理数据。
- 跟读评分与实时纠偏为参考分，非专业发音评测；真机录音、TTS 与流式识别体验仍待更多设备验收。
- Android 客户端允许明文 HTTP 以便局域网自托管，公网使用时请配置 HTTPS 反代。

## 许可证与版权

- 本项目源代码与工具脚本采用 [Apache License 2.0](LICENSE) 许可（Copyright 2027 xucux），可自由使用、修改与分发，但须保留版权与许可声明。
- 《新概念英语》课文、音频及封面等学习素材的版权归原出版方所有；本项目提供的是学习工具与自托管分发能力，请自行确保所导入素材的使用符合当地法律法规。
- 项目内置与打包的第三方开源组件各自遵循原许可，例如：霞鹜文楷 / 思源黑体 / 思源宋体 / 得意黑（SIL OFL 1.1）、阿里巴巴普惠体 3.0、Kokoro 语音模型（Apache-2.0）、sherpa-onnx、bbolt、ECDICT 等；许可文本随应用「开源许可」页面与 [`flutter_nce_app/assets/fonts/licenses/`](flutter_nce_app/assets/fonts/licenses/) 提供。

## 贡献

欢迎通过 [Issues](https://github.com/xucux/NewConceptEnglish/issues) 反馈问题、提出建议，或提交 Pull Request：

1. Fork 仓库并创建特性分支；
2. 改动后确保 `flutter analyze`、`flutter test`、`go vet ./...`、`go test ./...` 与相关 Python 单测通过；
3. 提交清晰的变更说明并关联对应 Issue。

大型重构建议先参考 [`plan/`](plan/) 中的迭代计划与决策记录，或在 Issue 中先行讨论方案。

## 致谢

本项目受益于以下开源项目与数据资源：[Flutter](https://flutter.dev/)、[Go](https://go.dev/)、[bbolt](https://github.com/etcd-io/bbolt)、[sherpa-onnx](https://github.com/k2-fsa/sherpa-onnx)、[Kokoro](https://github.com/hexgrad/kokoro)、[ECDICT](https://github.com/skywind3000/ECDICT)、[LXGW WenKai Lite](https://github.com/lxgw/LxgwWenKai) 等开源字体，以及 GitHub Actions 提供的免费构建能力。

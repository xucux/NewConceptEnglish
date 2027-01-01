# tools/ — Python 工具：数据清洗与数据处理（含开发期本地资源小工具与发布产物）

> **真正的后端在 [`../server_go/`](../server_go/README.md)**（Go + 内嵌数据库：资源分发 / 用户注册登录 / 学习数据同步 / Docker 部署）。
> 本目录的 `resource_server/` 仅保留为**开发期本地小工具**（快速起局域网资源服务 / 重建 manifest），不承担账号与同步，公网/长期部署请用 `server_go`。

```
tools/
  data_pipeline/      v2 离线资源 → v3 资源包 + M3 词表清洗（候选抽取 / ECDICT / DeepSeek / 打包 / 校验）
  alignment/          M5 构建期强制对齐（ffmpeg + VAD + sherpa-onnx Zipformer；美/英音独立对齐）+ golden set
  models/             端侧模型打包脚本（ASR：realtime_align / shadowing_score；TTS：word_tts；dist/models/*.zip + models/manifest.json）
  resource_server/    开发期本地资源小工具（stdlib，Range 断点续传）+ manifest 重建（正式后端见 ../server_go）
  dist/               构建产物：manifest.json、packs/*.zip、models/*、words/*、reports/*.json（构建生成，可重跑）
  .cache/             ECDICT 词典 / 对齐与模型缓存（ecdict.csv 约 66MB、alignment/、models/；不入库）
  .env.example        DeepSeek 配置模板（复制为 tools/.env 并填写 Key；.env 不入库）
```

## 快速开始

```bash
# 1) 构建含词表的 v3 资源包（首次需下载 ECDICT；全流程约 15 秒）
python tools/data_pipeline/fetch_ecdict.py                       # 下载 ECDICT → tools/.cache/ecdict.csv
python tools/data_pipeline/run_word_pipeline.py --provider auto  # 生成词表 → dist/words/wordlists.json + 报告
python tools/data_pipeline/run_pipeline.py --require-words       # 打包 zip + manifest（自动注入 words + 44 项校验）

# M5：强制对齐（美/英音各 276 课）+ 合入资源包（dataVersion 5）+ 模型包
python tools/alignment/run_alignment.py --workers 6          # 产物 tools/alignment/out + 报告/golden set
python tools/data_pipeline/run_pipeline.py --require-words --require-alignment --keep-staging  # 64 项校验
python tools/models/build_models.py                          # dist/models/*.zip + manifest（ASR 约 69/70MB + Kokoro TTS 约 174MB）

# 2) 启动本地资源小工具（开发期用；默认 0.0.0.0:8000，打印局域网地址；同时分发 /models/manifest.json 与模型 zip）
#    长期/公网部署请改用：cd server_go && go run ./cmd/nce-server -dist ../tools/dist
python tools/resource_server/serve.py

# 3) App「我的 → 离线资源管理」里填写终端打印的地址，如 http://192.168.x.x:8000/manifest.json
#    点击「获取资源列表」→ 按册下载完整包或仅美音包；或「导入 zip」选手机里的 NCE1.zip
```

> DeepSeek 语境词表（可选）：复制 `tools/.env.example` → `tools/.env` 填 `DEEPSEEK_API_KEY`，再运行
> `python tools/data_pipeline/run_word_pipeline.py --provider deepseek` + `python tools/data_pipeline/run_pipeline.py --require-words`。
> 未配置 Key 时 `auto` 自动使用 offline（ECDICT 规则）模式；`tools/.env` 已配 SenseNova 端点，`--provider deepseek` 走真实 LLM（缓存/重试/回退已单测 + 全量实跑）。
> 细节见 `tools/data_pipeline/README.md`。

## dist 目录

```
tools/dist/
  manifest.json                       资源清单（dataVersion=6；books[].packUrl + coverFile + variants.usOnly + sizeBytes/sha256 + words）
  models/manifest.json                模型清单（realtime_align / shadowing_score / word_tts 三个模型，含 sha256/url/files 与 TTS 的 tts 配置）
  models/asr-stream-en-zipformer-int8.zip    实时对齐模型（流式英文 int8，约 69.3MB）
  models/asr-offline-en-zipformer-int8.zip   跟读评分模型（离线英文 int8，约 70.1MB）
  models/tts-kokoro-int8-multi-lang-v1_1.zip 单词朗读模型（Kokoro v1.1-zh int8 中英双语，约 174.3MB，Apache-2.0）
  packs/NCE1.zip … NCE4.zip           完整包（美音 + 英音；pack.json 含 coverFile=cover.jpg 与每课 words；包内含 cover.jpg）
  packs/NCE1_us.zip … NCE4_us.zip     仅美音精简包（同样含 cover.jpg 与 words）
  words/wordlists.json                M3 全量词表（276 课）
  words/cache/NCE*/L*.json            DeepSeek 按课缓存（promptVersion + model + 课文/候选哈希）
  reports/validation-report.json      校验报告（44 项检查 + 统计 + 修复摘要）
  reports/merge-report.json           D10 断句合并明细（998 处，含前后对照）
  reports/word-quality-report.json    词表质量报告（覆盖率/分布/门禁复核/抽样）
  reports/cost-report.json            词表 LLM 成本报告（调用/重试/缓存/token；offline 为 0）
  reports/word-manual-review.json     人工抽检清单（低置信/回退/抽样）
  reports/alignment-report.json       M5 对齐验收报告（覆盖率/置信度/边界/英音越界/golden set）
```

对齐与模型子目录文档：[`alignment/README.md`](alignment/README.md)、[`models/README.md`](models/README.md)。

资源分发（GitHub Release 直链）：`python publish_resources.py` 把 `dist/` 的资源包与模型 zip 上传为
GitHub Release `resources-v<dataVersion>` 附件，并把 `manifest.json` / `models/manifest.json` 改写为直链后写入
仓库 `resource-manifest/`（App 资源地址填 raw 链接即可）。见 [`publish_resources.py`](publish_resources.py) 与 [`../resource-manifest/README.md`](../resource-manifest/README.md)。

## 测试

```bash
python -m unittest discover -s tools/data_pipeline/tests -v   # 38 条（管线 10 + 词表 28）
python -m unittest discover -s tools/alignment/tests -v       # 15 条（M5 文本归一/切块/强制对齐/静音/合入）
```

## 当前构建结果（2026-12-29，M5 后）

- **最新（2027-01-01，v1.1）**：资源包升级 **dataVersion=6**，新增随包原创封面 `cover.jpg`（`pack.json.coverFile`；`tools/data_pipeline/assets/covers/NCE{1..4}.jpg` 由 `generate_covers.py` 生成），校验 **68/68 通过**（64 + 每册封面 1 项）；模型清单新增 **word_tts** 角色：`tts-kokoro-int8-multi-lang-v1_1.zip`（174.3MB，Kokoro v1.1-zh int8，中英双语 103 音色，含 `tts` 配置与 voiceIds：us=0/uk=2/zh=3，Apache-2.0）。zip 体积：完整包 203.1 / 313.4 / 356.0 / 298.4 MB；仅美音 111.5 / 162.5 / 188.0 / 157.2 MB。Python 单测 **38 条**（管线 10 + 词表 28）全过。
- 资源包升级 **dataVersion=5**：`dataVersion=4`（含词表）+ 每课 `alignment.us/uk`（句边界/词级时间戳/静音区间/置信度）+ `sentences[].ukStartMs/ukEndMs`；`sentences[].startMs/endMs` 已替换为美音强制对齐结果，LRC 原始时间保留在 `lrcStartMs/lrcEndMs`；校验 **64/64 通过**。
- 对齐（`docs = tools/alignment/README.md` 实测）：**552/552**（美 276 + 英 276 独立）；置信度 ≥ 0.85 占 **99.3%**；边界违例/英音末句越界 0；20 课 golden set（608 句声学 onset 参考）句首误差 **P50 24ms / P95 71.3ms**（目标 ≤150/≤300）。
- 模型（`tools/models/`）：`asr-stream-en-zipformer-int8.zip` 69.3MB（realtime_align）、`asr-offline-en-zipformer-int8.zip` 70.1MB（shadowing_score），均不入主包，模型中心按角色下载（Range 续传 + sha256 + 启停删 + 缺损坏检测 + 版本更新）。
- Python 单测 51 条（管线 36 + 对齐 15）全过。

## 上次构建结果（2026-12-29，M3 后）

- 4 册 / **276 课**（NCE2 第 4 课已补录）/ **5043 句** / 编号标题行 180；D10 合并 998 处；末句 endMs 兜底 276 条。
- 词表（SenseNova `sensenova-6.9-flash`，`dataVersion=4`）：**276/276 课有词，共 3206 词**（NCE1 804 / NCE2 1106 / NCE3 720 / NCE4 576；均 11.62 词/课，最少 8 词，门禁 0 错，音标覆盖 100%）；261 课 LLM（190 新生成 + 71 缓存）+ 15 课自动回退 offline；339 次调用 / 1,069,176 tokens / 约 26 分钟。
- 校验 44/44 通过；包体积：完整包 202.8 / 312.9 / 355.2 / 297.8 MB；仅美音 111.2 / 162.0 / 187.3 / 156.6 MB。
- 英音提示：132 课英音短于美音、42 课 LRC 末句起点已晚于英音时长（LRC 只对应美音，M5 需英音单独对齐）。
- 词表来源：`tools/.env` 已配置 OpenAI 兼容端点（SenseNova `https://token.sensenova.cn/v1` / `sensenova-6.9-flash`，变量名沿用 `DEEPSEEK_*`；Key 只在本地不提交）；未配置时自动走 offline（ECDICT）兜底。15 课回退课次（输出截断 JSON/`content` 非字符串/1 字释义/缺音标）仍为合法词表，可用 `--refresh` 增量补跑。

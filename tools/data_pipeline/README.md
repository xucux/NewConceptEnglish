# data_pipeline — v2 离线资源 → v3 资源包 + M3 词表清洗

纯 Python 3.13 标准库，无第三方依赖（不需要 ffmpeg / mutagen / spaCy / requests）。

```bash
# M1/M2：基础资源包（276 课 / 5043 句 / 无词表）
python tools/data_pipeline/run_pipeline.py

# M3：先生成词表，再打包（自动注入 words；--require-words 强制词表门禁）
python tools/data_pipeline/fetch_ecdict.py                 # 首次：下载 ECDICT 到 tools/.cache/ecdict.csv（约 66MB）
python tools/data_pipeline/run_word_pipeline.py --provider auto
python tools/data_pipeline/run_pipeline.py --require-words
```

`run_pipeline.py` 常用参数：`--variants full,us`、`--data-version 6`（默认）、`--covers-dir <dir>`（默认 `tools/data_pipeline/assets/covers`）、`--words-file <path>`、`--require-words`、`--require-alignment`、`--keep-staging`。
`run_word_pipeline.py` 常用参数：`--provider auto|offline|deepseek`、`--books 1`（P1 试点，写 `wordlists.pilot.json` 不覆盖全量）、`--refresh`（忽略 LLM 缓存）、`--concurrency 4`（LLM 并发上限，默认 4）、`--download-ecdict`。

## 输入 → 输出

| 输入 | 说明 |
| --- | --- |
| `learn_data/v2/learn_data_parsed.json` | v2 课/句数据（4 册，275 课，6029 句） |
| `learn_data/v2/NCE*/ *.mp3` + `British/*.MP3` | 美音 / 英音音频（552 个文件） |
| `learn_data/v2/NCE*/*.lrc` | 带时间轴字幕（NCE2 第 4 课的 LRC 用于补录） |
| `tools/.cache/ecdict.csv` | ECDICT 开源英汉词典（约 66MB / 77 万词条；`fetch_ecdict.py` 下载，走 gh-proxy 镜像） |
| `tools/.env` 或项目根 `.env`（可选） | DeepSeek 配置，模板见 `tools/.env.example`（`DEEPSEEK_API_KEY` / `DEEPSEEK_BASE_URL` / `DEEPSEEK_MODEL`） |

| 输出（`tools/dist/`） | 说明 |
| --- | --- |
| `manifest.json` | schemaVersion=3、dataVersion=4、books[]（packUrl / voices / sizeBytes / sha256 / lessons / sentences / **words** / variants.usOnly） |
| `packs/NCE{1..4}.zip` | 完整包：`NCE1/pack.json` + `audio/us/l001.mp3` + `audio/uk/l001.mp3` …（`pack.json` 每课含 `words`） |
| `packs/NCE{1..4}_us.zip` | 仅美音包：去掉 `audio/uk/` 与 `ukAudio` 引用（保留 `words`） |
| `words/wordlists.json` | M3 全量词表（`{schemaVersion, provider, model, ecdictSha256, stats, lessons:[{bookId, lessonId, title, words:[…]}]}`） |
| `words/cache/NCE*/L*.json` | DeepSeek 单课缓存（`promptVersion + model + messages` 哈希；换模型/改提示词/课文变化自动失效） |
| `reports/validation-report.json` | 数据+词表校验（44 项）、逐册统计、修复摘要 |
| `reports/merge-report.json` | D10 断句合并全量记录与新句 |
| `reports/word-quality-report.json` | 词表质量报告：覆盖率/词数分布/门禁复核/来源统计/标签与 CEFR 分布/抽样对照 |
| `reports/cost-report.json` | LLM 调用次数/重试/缓存命中/回退/token 用量/可选成本估算（offline 模式为 0） |
| `reports/word-manual-review.json` | 人工抽检清单：低置信课次（<5 词）、LLM 回退课次与错误、空词课次、抽样样本 |

## 处理步骤与对应的数据问题

| 步骤 | 解决的问题 | 做法 |
| --- | --- | --- |
| 补录缺失课（D6） | NCE2 JSON 缺第 4 课 | 扫描磁盘 `NCE2/*.lrc` 中未在 JSON 里的课号，解析 LRC（`[mm:ss.xx]en\|cn`，中文为空的折行并入上一句）生成 Lesson(id=4, 《An Exciting Trip》, 10 句) |
| 音频重映射（D1） | JSON 的 `audioPath` 全部对不上磁盘（全角 `－`、`\`、大小写） | 用「课号 key」索引真实文件：`001&002` → `1&2`，`04` → `4`；按课把美/英音文件复制为 `audio/us/l{id:03d}.mp3`、`audio/uk/l{id:03d}.mp3`；并检查磁盘无未认领 mp3 |
| 断句合并（D10） | LRC 折行导致半句碎片（1001 句小写开头，997 句前句无句末标点） | 规则：当前句首字母小写 **且** 前句不以 `.?!…` 结尾 → 合并为一句（en 空格拼接；cn 去重后拼接；时间取前句 start 到后句 end）。合并 998 处，写入 merge-report 供抽检 |
| 句子规范化（D7/D8） | 字段分叉、编号行混杂 | 统一 `title / indexText / displayNo`；`en` 匹配 `^Lesson\s+\d+` 的句子 `kind=title`（共 180 条） |
| 时间归一化（D3/D4） | 每课末句 `timeEnd=null`、时间字符串 | 时间转毫秒整型；中间句 `endMs` 取下一句 `startMs`；末句用「按词数估算朗读时长」并夹到美音时长内（`endMs ≤ durationMs - 80`），保留 `lrcStartMs/lrcEndMs` 备查 |
| 时长解析（`mp3.py`） | 无 ffprobe/mutagen | 跳过 ID3v2（支持 200KB+ 封面），解析首帧 MPEG1/2 Layer III 头；有 Xing/Info 用帧数，否则按码率 CBR 估算 |
| 候选词抽取（`word_candidates.py`） | 原版 `keyWords` 全空（D2） | 非标题句 tokenize → 停用词/句中大写专名/人名地名/连字符名片段过滤 → ECDICT `exchange 0:lemma` 优先 + 规则/不规则表还原原形（went→go、found→find、handbags→handbag；`number` 这类成熟词头不被误还原） |
| 离线选词（`word_offline.py`） | 无 Key 时也要 276 课有词 | 仅取 n./v./adj./adv. 且有中文释义+合法音标的候选；按册词频中心（NCE1 1400 → NCE4 7000）打分；优先本册未出现词（新词<5 才复用）；取 5–15 词（NCE1/2 目标 10，NCE3/4 目标 12）；例句取本课首现原句；跨课重复词追加 `recurring` |
| DeepSeek 选词（`word_llm.py` + `llm_client.py`） | 语境义/词频选择/上下文标签 | 单课一请求（约 5–12 词），`temperature=0.2`、`response_format=json_object`；提示词含本课全部句子与候选词；输出闭集校验（lemma 必须在候选集）+ 结构/释义/音标门禁；未通过带错误反馈重试 ≤2；仍失败回退 offline 且不写缓存；ECDICT 回填音标/词形，`exampleSeq` 非法/不含该词时自动修正到候选首现句；429/5xx/网络退避重试 ≤3 |
| 词表门禁（`word_validate.py`） | 防幻觉/脏数据 | 每课 3–25 词（目标 5–15，<5 记 lowConfidence）；lemma/word 小写英文且 lemma 唯一；`pos ∈ {n.,v.,adj.,adv.}`、`cefr ∈ A1..C2`；`meaningCn` 2–30 字、含中文、不含英文整句、课内不重复；`phoneticUk/Us` 至少一个合法 IPA `/.../`；`exampleRefSeq` 指向本课句子且 `exampleEn` 是该句原文子串并包含该词/词形；词须在本课文本出现；跨课重复词 `recurring` |
| 打包与清单 | 校验与分发 | mp3 用 `ZIP_STORED`，`pack.json` 用 deflate；词表注入 `pack.json` 的 `lessons[].words` 后再打包（zip 与 pack.json 带词表）；计算 `sizeBytes/sha256`；写 `manifest.json`（含 `words` 计数） |
| 校验（`validate.py`） | 数据契约 | 原有 36 项 + 词表 8 项（每册 2 项）：课次数/ID 连续、音频齐全且 ≥10KB、时间合法不重叠、D10 无残留、NCE2 L4 专项、zip 大小/sha/条目/zip-slip、manifest 回读、词表门禁、词表覆盖全部课次 |

## 包内结构与词条字段

```jsonc
// packs/NCE1/pack.json
{
  "schemaVersion": 3, "dataVersion": 4, "packKey": "NCE1", "bookId": 1,
  "name": "新概念英语第1册", "subtitle": "英语初阶", "totalLessons": 72,
  "coverUrl": "https://…", "voices": ["us", "uk"],
  "lessons": [{
    "id": 1, "title": "Excuse Me!", "indexText": "1&2", "displayNo": "1-2",
    "usAudio": "audio/us/l001.mp3", "ukAudio": "audio/uk/l001.mp3",
    "durationMs": 37009, "ukDurationMs": 41072,
    "sentences": [{ "seq": 1, "kind": "title", "en": "Lesson 1", "cn": "第1课",
                    "startMs": 610, "endMs": 2710, "lrcStartMs": 610, "lrcEndMs": 2710 }],
    "words": [{
      "word": "handbag", "lemma": "handbag", "pos": "n.",
      "phoneticUk": "/ˈhændbæg/", "phoneticUs": "/ˈhændbæg/",
      "meaningCn": "手提包", "cefr": "A2",
      "tags": ["核心词", "名词", "中考", "高考"],
      "forms": ["handbags"],
      "exampleEn": "Is this your handbag?", "exampleCn": "这是你的手提包吗？",
      "exampleRefSeq": 3              // 指向本课 sentences[].seq
    }]
  }]
}
```

- `schemaVersion` 仍为 3（结构向后兼容：旧 App 忽略 `words` 不影响播放）；`dataVersion` 由 3 升到 **4**（内容新增词表）。
- App 端 `PackInstaller` 导入时写入 `words` / `lesson_words` / `word_forms` 三张表，课文页单词 Tab 读 `lesson_words ⋈ words`。

## M3 词表清洗（provider / 配置 / 现状）

| provider | 说明 |
| --- | --- |
| `auto`（默认） | 检测到 `DEEPSEEK_API_KEY`（环境变量或 `.env`）→ `deepseek`；否则 `offline` 并打印提示 |
| `offline` | 仅用 ECDICT + 候选集规则选词：词典义（非语境义）、启发式 CEFR、UK/US 共用同一音标；确定性、无网络、全量约 3.5s |
| `deepseek` | OpenAI 兼容 `/chat/completions`：语境释义 + 模型选词 + 模型 CEFR/tags；失败自动回退 offline 并记录在 `word-quality-report.json#fallbackErrors` / `cost-report.json#fallbackList` |

配置：复制 `tools/.env.example` 为 `tools/.env` 并填入 `DEEPSEEK_API_KEY`（可改 `DEEPSEEK_BASE_URL` / `DEEPSEEK_MODEL`，模型名参与缓存 key；环境变量优先于 `.env`；Key 只存在构建机，不进 App / 不进仓库）。变量名沿用 `DEEPSEEK_*`，但可指向任意 OpenAI 兼容端点；当前 `tools/.env` 即指向 SenseNova：`DEEPSEEK_BASE_URL=https://token.sensenova.cn/v1`、`DEEPSEEK_MODEL=sensenova-6.9-flash`。
升级为 DeepSeek/LLM 语境词表：

```bash
# 可选：先 NCE1 试点（产物 words/wordlists.pilot.json，不覆盖全量）
python tools/data_pipeline/run_word_pipeline.py --provider deepseek --books 1
# 全量（带缓存；已跑过的课命中缓存不重复计费）
python tools/data_pipeline/run_word_pipeline.py --provider deepseek
python tools/data_pipeline/run_pipeline.py --require-words
```

**当前构建结果（2026-12-29，LLM：SenseNova `sensenova-6.9-flash`）**：

- 4 册 / **276 课** / 5043 句 / 词表 **3206 词**（NCE1 804、NCE2 1106、NCE3 720、NCE4 576），均 11.62 词/课，最少 8 词，低置信（<5）0 课，门禁错误 0，音标覆盖 100%。
- 来源：261 课 LLM（190 课新生成 + 71 课 NCE1 缓存复用，`--concurrency 4`）+ 15 课自动回退 offline；339 次调用、重试 134、1,069,176 tokens（prompt 647,501 + completion 421,675）、耗时约 26 分钟。
- 15 课回退原因：输出截断/JSON 解析失败 6 课、响应 `content` 非字符串 4 课、1 字释义（“蛇”）2 课、缺音标 2 课、其它 1 课；回退结果仍是合法词表，可用 `--refresh` 或提高 `--max_tokens` 后增量补跑。
- 校验 44/44 通过；zip 体积同 M1（完整包 202.8/312.9/355.2/297.8MB，仅美音 111.2/162.0/187.3/156.6MB）。
- offline 模式仍保留作无 Key/失败兜底（词典首义、启发式 CEFR、共用音标；全量约 3.5s）。

## 重要数据事实：英音是独立录音

- LRC 时间轴对应的是**美音**（校验：美音 0 课越界）。
- 英音是另一套录音：**132 / 276 课英音短于美音**，**42 课 LRC 末句起点已晚于英音时长**（例如 NCE1 L34 英音 74.2s，LRC 末句 79.0s）。
- 因此 M1 只存 `ukDurationMs`（不和美音强行共用校验），时间轴仍以美音为准；**M5 强制对齐需要对美音、英音分别跑**，否则英音播放到后半段会错位。
- 校验报告中 `fixes.ukAudioNotes` 会持续提示该差异。

## 测试

```bash
python -m unittest discover -s tools/data_pipeline/tests -v
```

- 共 36 条：`test_pipeline.py`（LRC 折行 / 断句合并 / 末句兜底 / MP3 时长）+ `test_words.py`（音标归一与词条解析、候选抽取与 lemma 还原、离线选词与 `recurring`、门禁拒绝项、LLM 客户端重试/400 降级/401 不重试/JSON 提取/.env 优先级、DeepSeek provider 闭集重试/缓存/失败回退/例句修正、质量/成本报告与词表注入校验）。

## 目录

```
run_pipeline.py            M1/M2 打包 CLI（自动注入 words + 词表门禁）
run_word_pipeline.py       M3 词表清洗 CLI（候选抽取 → offline/deepseek → 报告）
fetch_ecdict.py            下载 ECDICT 到 tools/.cache/ecdict.csv
pipeline/
  lrc.py                   LRC 解析与折行合并
  mp3.py                   MP3 时长估算（ID3v2 / Xing / CBR）
  normalize.py             补录、音频重映射、D10 断句合并、末句兜底、build_pack
  package.py               staging / zip / manifest
  validate.py              数据层 + 词表门禁 + zip + manifest 校验
  ecdict.py                ECDICT 精简加载 / 音标归一 / 词条解析 / 下载
  word_candidates.py       tokenize + 停用词/专名过滤 + lemma 还原（纯标准库）
  word_offline.py          离线选词与 PackWord 构造 / recurring 标记
  word_validate.py         词表质量门禁（单条/单课/整册）
  llm_client.py            OpenAI 兼容客户端（.env / 重试 / response_format 降级 / JSON 提取）
  word_llm.py              DeepSeek 词表 provider（闭集约束 / 重试反馈 / 缓存 / 回退）
  word_generate.py         编排 / 质量报告 / 成本报告 / wordlists 读写与注入
tests/test_pipeline.py     M1 管线单测（8 条）
tests/test_words.py        M3 词表管线单测（28 条）
```


---

## M5 补充：强制对齐合入与 dataVersion=5（2026-12-29）

- `run_pipeline.py` 新增 `--alignment-dir`（默认 `tools/alignment/out`）与 `--require-alignment`：存在 `NCE*.json` 时自动把对齐产物合入 `pack.json`（每课 `alignment.us/uk`；`sentences[].startMs/endMs` 改为美音对齐边界，`ukStartMs/ukEndMs` 为英音独立边界，原始 LRC 保留在 `lrcStartMs/lrcEndMs`）；默认 `--data-version` 升为 **5**。
- 新增每册 5 项对齐校验（`merge_alignment.validate_pack_alignment`：双语齐全 / 边界单调不重叠 / 英音末句不越过 `ukDurationMs` / 词级时间戳在所属句内 / 英音非复用美音），总校验项 **64 项**（现有 44 + 20）。
- 注意：**对齐输入依赖 `tools/dist/packs/NCE*.zip` 的 pack.json 与音频**；`run_pipeline.py` 启动时会先清空 `packs/*.zip`，因此对齐工具已支持从 `tools/.cache/alignment/src/NCE*/pack.json + audio/` 缓存回退（首次跑过 `run_alignment.py` 后即可在 zip 被清空时继续）。
- 重打包命令：`python tools/data_pipeline/run_pipeline.py --require-words --require-alignment --keep-staging`（本机 `.staging` 删除仍沿用 `mv` 到 `/d/Temp` 再删的 workaround）。
- 词表生成流程不变（M3 的 276 课 / 3206 词语料直接复用；`dataVersion=5` 新包需重新下载/导入才含对齐与英音独立时间轴）。

## v1.1 补充：随包封面（dataVersion=6，2027-01-01）

- 4 册原创封面 `assets/covers/NCE{1..4}.jpg`（600×800，约 48–53KB/张，由可选脚本 `generate_covers.py` 用 Pillow + 内置普惠体/思源黑体生成）随资源包分发：
  `stage_pack` 把 `NCE{n}.jpg` 复制为 `NCE{n}/cover.jpg`，`pack.json` 写入 `coverFile: "cover.jpg"`（`coverUrl` 仍保留作旧客户端/旧包回退），zip 与 `pack_us_only` 均携带封面；
  `manifest.json` 条目新增 `coverFile`，`dataVersion` 由 5 升到 **6**。
- 校验新增每册 1 项「随包封面已暂存」+ zip 内 `cover.jpg` / `pack.json.coverFile` 一致性检查 → 总校验项 **68 项**（原 64 + 4）。
- 仍兼容无 `coverFile` 的旧包（v3–v5）：App 回退 `coverUrl` 或主题渐变占位。
- 重建：`python tools/data_pipeline/run_pipeline.py --data-version 6 --require-words --require-alignment --keep-staging`（约 23 秒；staging 目录需按仓库约定移出后再删除）。

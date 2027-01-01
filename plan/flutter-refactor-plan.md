# 新概念英语学习 App · Flutter 重构计划

| 项目 | 内容 |
| --- | --- |
| 文档状态 | **v1.2**（M0、M1、M2、M3、M4、M5 已实施完成；含外观/字体、离线模型下载、单词本、我的/设置重构、本地备份恢复、GitHub 资源镜像、v1.1 开源字体/主题化课文页头部/离线 Kokoro 单词朗读/随包封面、**v1.2 Go 自托管后端 + 可选账号与云端同步 + 目录重整**；真机验收统一待设备） |
| 编写日期 | 2026-12-28（v1.2 修订：2027-01-01） |
| 范围 | 用 Flutter 重新实现现有 uniapp 版全部功能；新增 ①AI 单词数据清洗 ②智能音频对齐（句子-音频同步 / 跟读 / 端侧 ASR 模型管理） ③完整练习中心 ④本地资源服务 + 手动 zip 导入 |
| 新工程位置（建议） | `flutter_nce_app/`（Flutter 独立工程，保留原名以兼容 CI/文档路径） |
| 数据/对齐/服务工具位置（建议） | `tools/data_pipeline/`、`tools/alignment/`（Python 工具：清洗与数据处理）、`tools/resource_server/`（仅开发期本地小工具） |
| 后端位置（v1.2） | `server_go/`（Go + bbolt 内嵌数据库：资源分发 / 用户注册登录 / 学习数据同步 / Docker 部署） |

### 变更记录

| 版本 | 变更 |
| --- | --- |
| v0.1 | 初稿：现状盘点、Flutter 架构、AI 词表清洗、智能对齐、练习中心、里程碑 |
| v0.2 | 确认：①LLM 用 **DeepSeek V4.1 Flash** ②接受端侧 ASR 并做**模型下载管理** ③底部 3 Tab 可扩展 ④**补齐 NCE2 第 4 课** ⑤资源包暂用 **Python 本地服务 + 手机手动导入 zip**，后期 CDN。新增 D10（断句碎片 1001 句）、本地服务与 zip 导入设计、模型中心设计、NCE2 L4 实测细节 |
| v0.3 | 追加确认：**Android 优先（iOS 暂缓）**、**旧版 uniapp 保留作参考**、**单词发音用系统 TTS**、**模型 ID 待 M5 实测后回填（不硬编码）**、**本地服务端口 8000 + 分享主路径 = 直接发 zip + 对方手动导入**；补充 zip 体积实测与微信单文件限制对策 |
| v0.4 | M0/M1 落地回写：新增 **D11（英音为独立录音，LRC 只对应美音：132 课英音更短、42 课 LRC 末句起点晚于英音结束→M5 英音须单独对齐）**；资源包内音频规范为 `audio/us|uk/l{id:03d}.mp3`；pack 增加 `durationMs/ukDurationMs`、manifest 增加 `variants.usOnly`；M1 实测 276 课 / 5043 句 / D10 合并 998 处 / 校验 36 项全过 |
| v0.5 | M2 落地回写：播放内核 `LessonPlayerController`（位置驱动状态机 + `AudioEngine` 抽象 + just_audio/audio_session 实现）；英音 M2 兜底采用 `ukDurationMs/durationMs` 近似缩放（M5 替换）；明确听读=遮盖英文连播、点读=每句末尾停住、单句循环优先级最高；字号统一存逻辑 px 12–24（默认 16，对应原版 24–48rpx）；偏好入 SharedPreferences，进度入 `study_progress`；M2 实测 276 课时间轴均连续（无空隙/重叠，单课最多 40 句）、`flutter test` 85 条全过 |
| v0.6 | M3 落地回写：词表管线 `run_word_pipeline.py`（候选抽取纯标准库 + ECDICT 开源词典离线选词 provider + DeepSeek OpenAI 兼容 provider + 闭集/结构/例句/音标门禁 + 单课重试≤2 + 失败回退 offline + 按课缓存 + 质量/成本/人工抽检报告）；`run_pipeline.py` 自动读取 `dist/words/wordlists.json` 注入每课 `words` 并新增 8 项词表校验，内容 `dataVersion=4`（schemaVersion 仍 3）；**全量词表由 OpenAI 兼容 LLM 生成（实际执行：SenseNova `sensenova-6.9-flash`，`DEEPSEEK_BASE_URL=https://token.sensenova.cn/v1`，配置仅在本地 `tools/.env`、不进 App/仓库；变量名沿用 `DEEPSEEK_*`）**：276/276 课、**3206 词**（均 11.62，最少 8）/ 音标覆盖 100% / 门禁 0 错；261 课 LLM（190 新生成 + 71 NCE1 缓存复用）+ 15 课自动回退 offline；LLM 4 并发、339 次调用、1,069,176 tokens、约 26 分钟；App 单词 Tab 完整词卡 + `flutter_tts` 系统朗读（英音 en-GB/美音 en-US + 中文释义，失败回退例句 mp3） |
| v0.7 | M4 落地回写：新增练习中心（`features/practice/` 领域/数据/应用/表现四层）：**7 类题型**（词义选择/单词拼写/句子填空/听音选句/句子排序/句子听写/中英互译匹配）+ 默认本课混合 10 题（词义 4 + 填空 3 + 听音 2 + 排序 1，无词表时退化为听音/排序）；答题页即时判分/反馈/下一题（`/practice/session/:id`）、结果页正确率/错题回顾/再练/返回来源（`/practice/result/:id`）；错题本（答错自动收录、同题累计、按册筛选、标记已掌握、重练答对自动消除 `/practice/wrong`）；简化版 SM-2 间隔复习（`word_review`：ease/interval/reps/lapses/dueAt，到期词每个 1 题词义/拼写交替，`/practice/review`）；每日目标（新学词/复习词/完成课，可调，进度来自 `practice_attempts` + `study_progress`）；学习统计 `/stats`（累计答题/正确率/已学词/待复习/错题/7 天柱状/分册进度/最近练习）；课文页练习 Tab 接「混合练习 + 7 类专项」；每次作答写 `practice_attempts`、会话写 `practice_sessions`、活跃会话与结果单存 `app_settings`（中途退出可「继续上次练习」恢复）；路由 `/practice/review|wrong|session/:id|result/:id`、`/stats`；**新增 58 测，全量 144 测全过**、analyze 0 issues、debug APK 通过 |
| v0.8 | M5 落地回写：对齐工具 `tools/alignment/`（ffmpeg + Silero VAD + sherpa-onnx Zipformer 词级时间戳 + 编辑距离 DP 强制对齐）对 276 课美/英音各跑一遍（552/552），产出句边界/词级时间戳/静音区间并合入资源包 `dataVersion=5`（`alignment.us/uk` + `sentences[].ukStartMs/ukEndMs`，校验 64/64）；golden set 20 课 608 句声学 onset 参考：P50 24ms / P95 71.3ms；运行时轻量静音区间校准 `SilenceCalibrator`（默认开，3 句内收敛，>600ms 提示异常）；模型中心 `/models`（`asr_models` + 模型清单下载/续传/sha256/启停删/损坏检测/版本更新，模型不入主包）；跟读闭环 `/shadowing/:bookId/:lessonId/:seq`（录音 → 离线 Zipformer 转写 → 文本 60 + 完整度 20 + 流利度 20 → `practice_attempts`/`shadowing_records`/错句入错题本，逐词高亮 + 原音/录音回放对比 + 实时流式纠偏 tracker）；Me 页补齐模型中心/意见反馈/用户协议与隐私/检查更新；DB schema v2（英音独立时间轴 + 对齐表按 voice 区分）；Flutter 测试 185 条、APK 构建通过 |
| v0.9 | 外观与字体 + 离线模型下载增强：Me 页新增「外观与字体」卡片——主题风格（默认蓝白 / 薄荷 / 书卷·暖纸陶土类似 Claude）、明暗模式（跟随系统/浅色/深色）、界面字体（系统默认 / 霞鹜文楷）；`AppearanceController` 持久化 `appearance.*`，`AppTheme.build` 驱动全局 `MaterialApp`；内置 **LXGW WenKai Lite** v1.530（13.3MB，SIL OFL 1.1，`OFL.txt` 入 LicenseRegistry）；`/downloads` 页新增「端侧离线模型」区（复用 `ModelsList`，支持下载/续传/启停/校验/删除，资源地址变更自动刷新模型清单）；修复 M5 收尾问题（跟读 WAV/流式录音、口音切换、模型停用、反馈联系方式、断点续传展示、manifest `latestAppVersion`）；Flutter 测试 191 条、analyze 0 issues、release 通用包 155.2MB / arm64 分包 59.9MB |
| v1.0 | 单词本 + 我的/设置重构 + 本地备份 + 资源镜像：DB schema v3 新增 `wordbook` 表（快照式保存，资源包重导不丢）；课文单词 Tab 点击单词标题/书签按钮收录或移出，`/words` 支持搜索/TTS 朗读/移出/清空；修复单词朗读在 TTS 不可用时误播课文句子音频（改为仅提示）；我的页改为 SVG 本地账户头像 + 昵称 + 一级菜单（单词本/学习统计/数据备份与恢复/设置）；新增设置一级页 `/settings`（顶部金刚区：外观字体/播放设置/离线资源/模型中心；分组二级菜单）与 `/settings/appearance`；新增 `/backup` 本地 JSON 备份导出/导入（学习进度、练习、错题、复习、跟读、单词本、`app_settings` 与 `appearance./profile./feedback./playback./resource./alignment.calib.` 偏好，事务回滚，不含资源包/模型/下载记录）；离线资源页支持仅保存地址与 GitHub 镜像预设（不使用/gh-proxy.com/ghfast.top/自定义前缀，支持 `{url}` 占位，仅重写 GitHub 域名，manifest/资源包/模型下载统一生效）；Flutter 测试 210 条全过、analyze 0 issues |
| v1.1 | 视觉与朗读增强（2027-01-01）：①界面字体扩展为系统默认 + 5 套随包开源字体（霞鹜文楷 / **阿里巴巴普惠体 3.0** / 思源黑体 / 思源宋体 / 得意黑），字体许可入 LicenseRegistry；②课文页顶部蓝紫渐变改为 `NcePalette` 主题扩展（默认蓝 / 薄荷绿 / 书卷陶土 × 明暗），`LessonHeader` 跟随主题并加光斑装饰；③单词朗读改为**离线优先**：新增 `word_tts` 模型角色与 Kokoro v1.1-zh int8 模型（`tts-kokoro-int8-multi-lang-v1_1.zip` 174.3MB，Apache-2.0，us=0/uk=2/zh=3 音色），后台 Isolate 加载 sherpa-onnx `OfflineTts`，合成「单词 + 释义」WAV 并缓存，未安装/失败回退系统 TTS，失败提示可「去下载」；④课程封面随资源包封装：`dataVersion=6`、`coverFile=cover.jpg`、DB schema v4（`books.cover_path`），`BookCover` 本地文件优先，`ZipLimits` 允许图片；资源包重建 68/68 校验通过；Flutter 测试 226 条（225 通过 + 1 手动跳过）、Python 管线 38 条全过、release 通用包 175.7MB（arm64 分包 78.9MB） |
| v1.2 | 自托管后端与可选云端同步（2027-01-01）：删除旧项目 `uniapp-nce-app/`、`java_parse_project/` 并初始化 git 基线；目录梳理为 `待处理资源/`（原始素材）、`server_go/`（**真正后端**：Go 1.26 + bbolt + Argon2id + 不透明会话令牌；资源分发 `/manifest.json` `/packs/{name}`(Range/206/416/HEAD) `/models/manifest.json` `/models/{name}` 与旧协议完全兼容；账号 `/api/v1/auth/{register,login,logout}`、`/api/v1/me`(GET/DELETE 带密码)；同步 `/api/v1/sync/push`（≤500 条/批，LWW 按 `updatedAtMs`，被拒回传服务端当前版本）、`/api/v1/sync/pull?since&limit`（增量、分页、`nextRev/serverRev/hasMore`），8 张表白名单、用户隔离、墓碑；Dockerfile 多阶段静态编译 + compose（`data` 卷 + 只读 `dist` 卷）；`go test ./...` 全过并用真实 2.1G 资源包冒烟）、`tools/`（Python 清洗与数据处理；`resource_server` 保留但文档注明仅开发小工具）、`flutter_nce_app/`、`doc/`、`plan/`；Flutter 侧 DB schema v5 新增 `sync_shadow`，`features/sync/`（SyncService 影子表 diff + 自然键 + 墓碑 + LWW 冲突回退 + 分页/服务端重置归零；SyncController/SyncPage `/sync` 地址保存/测试连接/注册登录/托管开关/立即同步/退出/注销账号；应用回前台自动同步节流 60s；设置与我的入口、协议新增「四、可选的云端托管与同步」）；同步范围 8 张学习表，不含设备偏好/资源包/模型/录音；Flutter 测试 235 通过（+2 手动跳过）、analyze 0 issues，并对真实 Go 后端端到端联调通过（注册→推送→第二设备登录拉取→注销） |

---

## 0. 已确认决策（v0.2–v0.3）

| # | 决策项 | 结论 | 对计划的影响 |
| --- | --- | --- | --- |
| 1 | 词表清洗 LLM | **DeepSeek V4.1 Flash**（OpenAI 兼容接口；Key / BaseURL / 模型 ID 走环境变量，可替换模型不影响管线代码） | §4.3 统一 `llm_client`；成本低 → 可放宽批量重试；Key 只存在于构建机 `.env`，**不进 App** |
| 2 | 端侧 ASR | **接受**，并配备**模型下载管理**（模型中心：下载 / 校验 / 启用 / 删除） | 新增 `models/manifest.json`、`asr_models` 表、`/models` 页；实时对齐与跟读评分按角色下载，主包体不膨胀 |
| 3 | 底部 Tab | **3 Tab：课程 / 练习 / 我的**，路由与页面按需可扩展 | §3.3 路由表按 3 Tab 组织 |
| 4 | NCE2 缺课 | **补齐**：缺的是**第 4 课 `04_An Exciting Trip`**（美音 mp3 / 英音 mp3 / lrc 磁盘全在，仅 JSON 缺录，id 空缺正好是 4） | M1 补录为 id=4；总课数 275 → **276 课** |
| 5 | 资源分发 | 开发期用 **Python 本地资源小工具**（`tools/resource_server/`，仅开发/内测）；**v1.2 起正式后端为 `server_go/`**（同协议 + 账号 + 同步 + Docker）；App 支持**手动选择手机里的 zip 导入**；公开静态 JSON / CDN 亦可（`packUrl` 直链或相对路径） | `/downloads` 增加「导入本地资源包」；`server_go` 完全兼容现有 manifest 协议，App 资源地址直接指向 Go 服务即可 |
| 6 | 目标平台 | **Android 优先**（`minSdk 24`），iOS 目录与平台抽象预留，待有 Mac 环境再开 | M0–M5 验收只要求 Android 真机；平台相关代码收敛在 `core/` |
| 7 | 旧版去留 | ~~保留 `uniapp-nce-app/` 作参考~~ → **v1.2（2027-01-01）已物理删除 `uniapp-nce-app/` 与 `java_parse_project/`**（数据核对无丢失：`nce_data.json` 与 `待处理资源/` 副本字节一致，原型 HTML 在 `doc/`，解析 JSON 在 `待处理资源/learn_data/`） | 历史仅保留在 git 记录与文档中 |
| 8 | 单词发音 | **系统 TTS（`flutter_tts`）**，不打包离线发音库；句子/词句片段仍播资源包 mp3 | 单词喇叭：TTS 读词 + 释义；句子喇叭：mp3 片段（词级时间戳可用时） |
| 9 | 模型 ID | **待定**：M5 实测 sherpa-onnx 候选模型后回填 `models/manifest.json`；App 只按 `role` 选模型，不硬编码模型 ID/文件名 | 换模型零代码改动，只需更新 manifest |
| 10 | 分享主路径 | **直接把分册 zip 发给对方 → 对方在 App 内手动导入**；本地服务（默认端口 **8000**）用于开发/内测拉取与扫码配地址 | 细化见 §3.5.2 / §3.5.3；体积与微信限制对策见 §9 |

---

## 1. 背景与目标

### 1.1 目标

1. **功能对齐**：原版 `uniapp-nce-app` 已实现的课程浏览、课文播放、阅读模式、倍速、英美音、搜索、字号、离线资源下载管理等能力，Flutter 版逐项对齐且体验不降级。
2. **补齐原版空壳**：单词 Tab（当前无数据可显示）、练习 Tab（当前为“开发中”占位）、学习进度/历史持久化（原版仅 key-value 存储，未落地 SQLite）。
3. **AI 单词数据清洗**：为 276 课、约 5,000 个完整句生成结构化、可校验的「课-词」学习数据（音标、词性、语境释义、例句、难度、标签）。
4. **智能音频对齐**：解决 LRC 时间轴与音频“早了/晚了/对不上”的问题；提供可开关的智能对齐、端侧 ASR 实时纠偏与跟读评分，并配套模型下载管理。
5. **可工程化**：数据管线可重复构建、可增量更新；客户端离线优先、弱网可用；数据问题在构建期暴露而不是在用户手机上暴露；资源分发从“本地服务”平滑过渡到 CDN。

### 1.2 非目标（本期不做）

- ~~不做账号体系 / 云端同步~~ → **v1.2 调整**：改为**可选的用户信息服务端托管**（默认关闭、纯本地；用户在「账号与同步」自行填写服务端地址并注册登录后才上传；服务端为自托管 `server_go/`）。
- 不做在线课程商城、社区、UGC。
- 不替换教材内容本身（不修改课文文本，只做清洗与标注；译文沿用现有数据，仅做格式归一）。
- 不做公网部署的正式 CDN / 外网穿透（本地服务仅开发与内测阶段使用）。

---

## 2. 现状盘点

### 2.1 现有工程

| 目录 | 说明 |
| --- | --- |
| `uniapp-nce-app/` | 现网 uniapp（Vue3 + TS）工程，4 个页面，共约 3000 行；`pages/lesson/index.vue` 单文件 1789 行，逻辑与视图强耦合 |
| `learn_data/v2/` | 现行离线资源：`NCE1~NCE4/` 各含 mp3 + lrc + `British/` 英音 mp3；根目录 `learn_data_parsed.json`（1.5MB） |
| `learn_data/config.json` | `{"version": 2, "path": "v2"}` |
| `nce_data.json` | 资源索引（原版「我的」页拉取）：`{name, version:3, zipSize:4, zipUrlList, bookList}`，`bookList` 即完整解析数据 |
| `v1/` | 旧版数据（`no1~no4`，lrc 与 json 均为旧 schema），仅作历史参考 |
| `java_parse_project/` | Java 解析器（mp3+lrc → json，含腾讯翻译调用），产出 `learn_data_parsed.json` |
| `english_learn_app_prototype.html` | 原始原型（课程 / 课文 / 单词 / 练习 / 设置 / 我的 等界面） |

### 2.2 原版功能清单（Flutter 版必须全部覆盖）

| 模块 | 功能点 | 原版实现位置 | Flutter 版落点 |
| --- | --- | --- | --- |
| 课程 Tab | 4 册列表（封面、册名、副标题、总课数）；空态引导去“我的”下载 | `pages/course` | `/books` |
| 册详情 | 册头 + 课次列表（第 x 课 / 标题 / 句子数） | `pages/book` | `/books/:bookId` |
| 课文页 · 顶部 | 返回、标题 `Lesson {indexName}（英/美）`、文本显示模式 `EN / CN / EN+CN` 循环切换、字号滑杆(24–48)、本课搜索（中英文子串）、设置面板 | `pages/lesson` | `/lesson/:bookId/:lessonId` |
| 课文页 · 句子 Tab | 句子列表；当前句高亮；点句跳播；左侧喇叭按钮；听读模式遮罩 + 单句“显示”按钮 | 同上 | 同上（`SentenceTab`） |
| 课文页 · 单词 Tab | 单词列表（词、音标、释义、例句、喇叭） | 同上（读 `keyWords`，**当前数据为空**） | 同上（`WordTab`，数据来自清洗产物） |
| 课文页 · 练习 Tab | 占位页 | 同上 | 全新实现（见 §6） |
| 播放控制条 | 阅读模式循环（连读/点读/听读）、上一课、上一句、播放/暂停、下一句、下一课、倍速弹层（0.5/0.75/1.0/1.25/1.5/2.0） | 同上 | `PlayerBar` |
| 设置面板 | 发音（英/美）、阅读模式（连读/点读/听读）、播完后（单句循环/整篇循环/自动续集/结束播放）、自动跟随（跟随/不跟随） | 同上 | `SettingsSheet` + 持久化；新增「智能对齐 / 跟读」分区 |
| 导航 | 上一课/下一课（含自动续集）、播放中切换课文时重置状态 | 同上 | 路由 + 播放器控制器 |
| 我的 Tab | 应用名/版本、离线资源版本、资源配置地址（可编辑 + 重置默认）、获取资源列表、选择分册下载（全选/反选）、下载进度、状态提示（异常回显）、日志面板 | `pages/mine` + `common/offline.ts` + `log-panel` | `/me`、`/downloads`、`/models` |
| 原型已有、uniapp 未做 | 意见反馈、用户协议、应用版本检查 | 原型 | 我的页静态入口 |
| 其它 | 状态持久化（播放偏好、字号、显示模式等） | `uni.setStorageSync` | SharedPreferences / Drift |

> 说明：原版无 SQLite（`sqlite` 只出现在需求描述中，代码用 `uni.setStorageSync` 存整包 books JSON），无学习历史/进度落库，无后台播放与音频焦点处理（切后台/来电中断未处理）。Flutter 版一并补齐。

### 2.3 离线资源与数据结构

```
learn_data/v2/
  learn_data_parsed.json        # List<Book>，4 册
  NCE1|NCE2|NCE3|NCE4/
    xxx.mp3  xxx.lrc            # 美音，各 145/193/121/97 个文件
    British/xxx.MP3             # 英音（仅 mp3）
```

```jsonc
// Book
{ "book_id": 1, "book_name": "新概念英语第1册", "book_subtitle": "英语初阶",
  "book_total_lessons": 72, "book_cover": "https://images.unsplash.com/...",
  "book_lessons": [ /* Lesson */ ] }

// Lesson
{ "id": 1, "title": "Excuse Me!", "indexName": "1&2",
  "audioPath": "..\\learn_data\\v2\\NCE1\\001&002－Excuse Me.MP3",
  "britishAudioPath": "..\\learn_data\\v2\\NCE1\\British\\001&002－Excuse Me.MP3",
  "sentences": [ { "id": 1, "en": "Lesson 1", "cn": "第1课",
                   "timeStart": "00:00.61", "timeEnd": "00:02.71" } ],
  "keyWords": [] }             // 全量 275 课均为空数组

// LRC 行格式
[00:02.71]Excuse me!|打扰一下！
```

### 2.4 实测数据质量问题（重构时必须随管线一起解决）

以下为对 `learn_data/v2/learn_data_parsed.json` 与磁盘文件逐条比对的结果：

| # | 问题 | 实测结果 | 影响 | 处理方式 |
| --- | --- | --- | --- | --- |
| D1 | **音频路径全部对不上磁盘文件** | 275/275 课的美音、英音路径均不存在：JSON 为 `001&002－Excuse Me.MP3`（全角连字符），磁盘为 `001&002_Excuse Me.mp3`；JSON 用 `\` 分隔且大小写不一 | 按原路径取音频必然失败（原版靠 Android 侧容错/或实际未播到） | 数据包 v3 由构建脚本按清单重写相对路径，并在打包时做存在性断言 |
| D2 | **单词数据全空** | `keyWords` 总数 = 0，275 课全为 `[]` | 单词 Tab 永远空；练习无法出题 | §4 AI 清洗 + 可选开源词典回填 |
| D3 | **每课末句缺 `timeEnd`** | 275 条（每课最后一句）`timeEnd = null`；`00:00.61` 起首，时间格式 `MM:SS.ss` 不统一 | 末句无法按时间截断、无法做句尾高亮 | §5 对齐管线重算所有句子的 `[startMs, endMs]` |
| D4 | **句尾由“下一句起点”充当** | 现有 `timeEnd` = 下一行 LRC 起点，句间停顿/呼吸被算进上一句 | 句间无停顿，点读/跟读体验差；用户体感“句子早/晚” | 同上：句终点用 ASR 词级时间戳 + 静音检测确定 |
| D5 | **LRC 源与音频可能整体错位** | 现有 LRC 与 mp3 为第三方同步字幕（`[al:新概念英语（一）]` `[by:...VeryCD...]`），无任何偏移校准信息 | 同一套里部分课整体早/晚几十~几百 ms | §5.3 构建期对齐 + §5.4 运行时校准 |
| D6 | **NCE2 缺第 4 课（已确认补齐）** | JSON 95 课，id 1–96 **缺 id=4**；磁盘 `NCE2/04_An Exciting Trip.mp3`、`.lrc`、`British/04_An Exciting Trip.MP3` 均在，LRC 有 12 个时间行（含 2 处折行）。其余 3 册 mp3/lrc/英音数量与课数一致（72/60/48） | 第 4 课在 App 中“消失”，册内课号 4→5 断档 | M1 补录 id=4、title `An Exciting Trip`、indexName `4`，时间轴走统一重算；总课数 275 → **276** |
| D7 | **标题/编号字段分叉** | v1 有 `titleCn`、`title` 含 “Lesson 001-002”；v2 改为 `title` 纯标题 + `indexName` | 兼容逻辑复杂 | v3 统一 schema：`title`、`indexText`（如 `1&2`）、`displayNo` |
| D8 | **译文为机翻、质量参差** | 如 `Yes it is.` → 机翻、`Lesson 1` 行混在句子时间轴中 | 练习/释义质量受影响 | v3 保留译文，但标注 `cnSource`；句子级清洗（编号行单独标记 `kind: "title"`） |
| D9 | **无数据版本校验/完整性信息** | `nce_data.json` 只有 `version/zipSize/zipUrlList`，无 sha256、每册大小 | 下载损坏不可发现 | manifest v3 增加 `sizeBytes / sha256 / schemaVersion` |
| D10 | **句子被 LRC 折行切碎** | 6029 句中有 **1001 句以小写开头**，其中 **997 句的前一句不以句末标点结尾**（例：`This is Nicola Grey` + `and this is Claire Taylor.`；`There are some clouds in the sky,` + `but the sun is shining.`）；补录的 NCE2 L4 另有 2 处（`…already visited` + `a great number…`） | 句子碎片化：跟读/听写/填空按半句出题；时间轴把句间停顿切在句子内部；阅读体验差 | **M1 已处理**：构建期断句合并（规则 `首字母小写 且 前句无 .?! 结尾`），实测合并 **998 处**，最终 276 课 / **5043 句**；构建期断言「D10 无残留碎片」通过，明细见 `tools/dist/reports/merge-report.json` |
| D11 | **英音是独立录音，LRC 时间轴只对应美音** | 实测 276 课：**132 课英音时长短于美音**（最大差约 42s），**42 课 LRC 末句起点已晚于英音结束**（如 NCE1 L34 英音 74.2s、LRC 末句 79.0s）；美音 0 课越界 | 选英音时整课时间轴错位（越往后越偏，末句甚至永远播不到）——原版“句子早/晚”的主因之一 | 数据模型加 `durationMs`（美音）/`ukDurationMs`（英音）；LRC 时间轴只按美音校验与兜底；**M5 强制对齐对美音、英音各跑一遍**，各自产出 `[startMs, endMs]`；M5 前英音仅作“无对齐回退”（**M2 已按 `ukDurationMs/durationMs` 近似缩放启用兜底**，M5 英音独立对齐后替换） |

### 2.5 原版实现里要在 Flutter 版规避的缺陷

| 缺陷 | 原版做法 | Flutter 版做法 |
| --- | --- | --- |
| 句尾靠定时器 | `setTimeout(句长/倍速)` 切句；`seek` 前还套了 100ms `setTimeout` 制造竞态 | 用播放器 `positionStream`（50ms）驱动，句尾判断 `pos >= endMs`，倍速/拖动/暂停天然一致 |
| 反复换 `src` | 点句时重设 `audioCtx.src` 再 seek | 一课只加载一个 `AudioPlayer` 源，句间只 `seek`；仅切课/切英美容时换源 |
| 无缓存/无状态机 | 散落的 `isPlaying`、`sentenceTimer`、`seekTimer` | 显式播放状态机 + 单一 `LessonPlayerController` |
| 路径拼接靠字符串替换 | `getLessonAudioPath` 里 `replace(..\\..)` 猜路径 | 数据包内为规范化 posix 相对路径，导入时校验 |
| 全量整包下载 | 分册 zip 下载后整本 JSON 存 key-value | 分册资源包 + 导入 SQLite（事务级）+ 本地文件存放音频 |

---

## 3. 总体方案

### 3.1 技术选型

| 领域 | 选型 | 理由 |
| --- | --- | --- |
| 框架 | Flutter 3.24+ / Dart 3.5+，Material 3 | **Android 优先**（iOS 暂缓、目录与抽象预留），音频与本地数据库生态成熟 |
| 状态管理 | `flutter_riverpod`（v2）+ `riverpod_generator` | 编译期安全、易测试；播放器控制器可脱离 UI 单测 |
| 路由 | `go_router`（StatefulShellRoute 实现底部 3 Tab） | 深链、Tab 保活 |
| 本地数据库 | `drift`（SQLite）+ `drift_flutter` | 类型安全、可迁移、事务导入 |
| 键值 | `shared_preferences`（轻量偏好） | 播放偏好/字号等 |
| 音频播放 | `just_audio` + `audio_session`（+ 可选 `just_audio_background`） | 精确 seek、倍速、`positionStream`、音频焦点/后台播放 |
| 网络/下载 | `dio` + `cancel_token`（断点续传 Range） | 资源包与 ASR 模型的下载进度、取消、续传、校验 |
| 解压 | `archive`（纯 Dart zip） | 无需平台插件，便于单测；**必须做 zip-slip / 解压体积上限校验** |
| 文件选择 | `file_picker`（Android SAF content URI / iOS DocumentPicker） | 手动选择手机里的资源包 zip 导入 |
| 序列化 | `freezed` + `json_serializable` | 数据模型不可变、JSON 容错 |
| 录音（跟读） | `record` | 轻量、支持 16k wav/pcm |
| 图表（统计） | `fl_chart` | 学习统计页 |
| 权限 | `permission_handler` | 存储/麦克风 |
| 其它 | `path_provider`、`path`、`crypto`、`connectivity_plus`、`intl`、`flutter_tts` | — |
| 端侧 ASR | `sherpa_onnx`（zipformer 流式英文 + Whisper tiny.en/base.en 离线模型） | **模型不随包**，通过模型中心按角色下载（见 §5.5） |
| 数据管线 | Python 3.11：`faster-whisper` / `whisperx`、`ffmpeg`、`librosa`、`spacy`、`pydantic`、`httpx` | 构建期离线批处理，不占 App 运行时 |
| LLM | **DeepSeek V4.1 Flash**，OpenAI 兼容 `/chat/completions`（构建期使用） | 词表清洗；Key 只放构建机 `.env` |
| 本地资源服务 | Python：`FastAPI` + `uvicorn`（或 `aiohttp`），`qrcode` 终端二维码 | 局域网分发 manifest / zip / 模型，后续可平移到 CDN |

### 3.2 工程分层与目录结构

采用 **feature-first + 三层**（presentation / domain / data），`core` 放基础设施。避免为“纯”而过度抽象：小模块允许 data 直接给 UI 用。

```
flutter_nce_app/
  lib/
    main.dart
    app/                       # 路由、主题、全局 Provider、启动引导
    core/
      audio/                   # AudioEngine 抽象、JustAudioEngine 实现、PositionTicker
      db/                      # drift database、migrations、DAOs
      storage/                 # 资源包/模型：下载、校验、解压、本地导入、文件路径管理、zip 安全校验
      network/                 # dio 配置、manifest 拉取
      theme/  utils/  constants/
    features/
      books/                   # 课程列表、册详情
      lesson/                  # 课文页：句子 Tab、单词 Tab、播放条、设置面板、搜索
        application/           # LessonPlayerController（状态机）
        domain/                # Sentence, Word, PlaybackMode...
        data/  presentation/
      practice/                # 练习中心：题型引擎、答题页、错题本、复习调度
      words/                   # 生词本、词库
      me/                      # 我的：版本、协议、反馈、日志
      downloads/               # 离线资源管理：远程下载 + 手动 zip 导入 + 删除
      models/                  # 模型中心：ASR 模型下载/校验/启用/删除
      alignment/               # 对齐模型、校准逻辑、实时 ASR 纠偏、跟读评分
      stats/                   # 学习统计
    l10n/                      # 目前 zh-CN 单语，预留
  test/                        # 单测 + widget test
  integration_test/            # 真机播放/导入集成测试
```

**后端目录（仓库根，Go；v1.2 新增，真正的服务端）**

```
server_go/
  cmd/nce-server/              # 入口（flag/env、优雅退出）
  internal/api/                # 资源分发（manifest/packs Range/models）+ 账号 + 同步 + CORS + 限流
  internal/store/              # bbolt 内嵌库：users / sessions / state / changes（8 表白名单、LWW、墓碑）
  internal/secure/             # Argon2id 密码哈希、随机令牌/ID、令牌摘要
  Dockerfile / docker-compose.yml
```

**工具目录（仓库根，Python：清洗与数据处理；`resource_server` 仅开发小工具）**

```
tools/
  data_pipeline/               # v2 → v3 规范化、补录 NCE2 L4、断句合并、词表 LLM 清洗、打包
    .env.example               # DEEPSEEK_API_KEY / DEEPSEEK_BASE_URL / DEEPSEEK_MODEL
  alignment/                   # 构建期强制对齐（ffmpeg + VAD + WhisperX）→ alignment.json
  resource_server/             # 本地资源服务：serve.py / build_manifest.py / dist/
  dist/                        # 发布目录产出（manifest.json + packs/*.zip + models/）
```

### 3.3 页面与路由（已确认：3 Tab，可扩展）

底部 Tab：**课程 / 练习 / 我的**。新增页面只加路由，不动已有层级；`StatefulShellRoute.indexedStack` 保留各 Tab 栈与滚动位置。

| 路由 | 页面 | 来源 |
| --- | --- | --- |
| `/books` | 课程列表（4 册） | 原版课程 Tab |
| `/books/:bookId` | 册详情（课次列表） | 原版课程详情 |
| `/lesson/:bookId/:lessonId?tab=sentences\|words\|practice` | 课文页（全屏，自定义顶栏） | 原版课文页 |
| `/lesson/:bookId/:lessonId/search` | 本课句子搜索（可改为页内全屏浮层） | 原版搜索浮层 |
| `/practice` | 练习中心：今日任务、按册/按课练习入口、错题本、复习计划 | 新增 |
| `/practice/session/:sessionId` | 答题页（按题型动态渲染） | 新增 |
| `/practice/review` | 间隔复习队列 | 新增 |
| `/practice/shadowing/:lessonId` | 跟读练习（单句/整课） | 新增 |
| `/words` | 生词本 / 已学词库 | 新增 |
| `/stats` | 学习统计 | 新增 |
| `/sync` | 账号与同步（可选开启云端托管） | **v1.2 新增** |
| `/me` | 我的：版本、资源包入口、模型中心入口、协议、反馈、日志 | 原版我的 Tab |
| `/downloads` | 离线资源管理：**资源地址配置、拉取 manifest、分册下载、进度、校验、导入本地 zip、已装包删除、日志** | 原版我的页下载区 + 新增 zip 导入 |
| `/models` | 模型中心：ASR 模型列表、下载进度、校验、启用/关闭、删除 | 新增 |
| `/settings/playback` | 默认播放设置（与课文内设置面板共用存储） | 新增聚合入口 |

### 3.4 本地数据模型（SQLite，表清单）

分为「资源数据」（随包导入，只读）与「用户数据」（可写）。

```text
-- 资源数据（资源包 v3 导入）
books(book_id PK, name, subtitle, total_lessons, cover_url, pack_version, voices_json /* ["us","uk"] 或 ["us"] */)
lessons(id PK, book_id, title, index_text, display_no, us_audio, uk_audio, sentence_count, word_count, align_source, align_confidence, duration_ms, uk_duration_ms)
sentences(id PK, lesson_id, seq, kind /* sentence|title */, en, cn, start_ms, end_ms, align_conf, lrc_start_ms, lrc_end_ms)
words(id PK, lemma UNIQUE, display, phonetic_uk, phonetic_us, pos, meaning_cn, cefr, tags_json)
lesson_words(lesson_id, word_id, seq, meaning_in_lesson, example_en, example_cn, example_ref_sentence_id, PRIMARY KEY(lesson_id, word_id))
word_forms(word_id, surface)                       -- 屈折/变体，供文本匹配
alignment_silences(lesson_id, start_ms, end_ms)    -- 静音区间，运行时校准用
alignment_words(sentence_id, seq, word, start_ms, end_ms)  -- 词级时间戳（Karaoke/跟读用，可裁剪）

-- 用户数据
study_progress(lesson_id PK, last_sentence_seq, last_position_ms, last_studied_at, completed)
study_sessions(id PK, lesson_id, started_at, ended_at, mode, sentences_played)
word_review(word_id PK, ease, interval_days, due_at, reps, lapses, last_grade)
practice_attempts(id PK, kind, ref_id /* lesson/sentence/word */, is_correct, score, user_answer, created_at, duration_ms)
wrong_questions(id PK, kind, ref_id, payload_json, wrong_count, last_wrong_at, resolved_at)
practice_sessions(id PK, type, started_at, finished_at, total, correct, score)
dictation_records / shadowing_records(...)        -- 跟读/听写记录（可并入 attempts）
app_settings(key PK, value)                        -- 偏好（资源服务地址、模型地址、校准值等）
download_records(pack_key PK, data_version, source /* remote|local_zip|legacy */, status, local_path, sha256, imported_at)
asr_models(id PK, role /* realtime_align|shadowing_score */, version, local_path, sha256, size_bytes,
           status /* not_downloaded|downloaded|enabled|corrupt */, enabled, downloaded_at)
ai_cache(key PK, payload_json, updated_at)         -- 可选 AI 增强结果缓存
```

### 3.5 离线资源包 v3 与分发

#### 3.5.1 包格式

```
manifest.json                         # 小文件，启动/手动检查更新时拉取
packs/NCE1.zip                        # 完整包（美+英）；另有 packs/NCE1_us.zip 仅美音精简包
  NCE1/
    pack.json                         # 课、句、词、对齐（单册完整内容，导入 SQLite）
    audio/us/l001.mp3                 # 按课号重命名的规范文件名（避开全角/空格/& 等脏字符）
    audio/uk/l001.mp3
    # M1 阶段无独立对齐文件：时间轴在 pack.json 的 sentences[].startMs/endMs（M5 再合入 alignment）
models/manifest.json                  # ASR 模型清单（见 §5.5）
models/asr-stream-en-zipformer-int8.zip
models/whisper-tiny-en.zip
```

```jsonc
// manifest.json
{
  "schemaVersion": 3,
  "dataVersion": 3,
  "minAppVersion": "1.0.0",
  "generatedAt": "2026-12-28T00:00:00Z",
  "books": [
    { "bookId": 1, "title": "新概念英语第1册", "packUrl": "packs/NCE1.zip",
      "voices": ["us", "uk"], "sizeBytes": 212565392, "sha256": "…",
      "lessons": 72, "sentences": 1500, "words": 0, "dataVersion": 3,
      "variants": { "usOnly": { "packUrl": "packs/NCE1_us.zip", "voices": ["us"],
                               "sizeBytes": 116521919, "sha256": "…" } } }
  ]
}
```

- 数量：4 册共 **276 课**（72 / **96** / 60 / 48）、**5043 句**（M1 实测，D10 合并后）；完整包 202.7 / 312.9 / 355.2 / 297.7 MB，仅美音包 111.1 / 162.0 / 187.3 / 156.6 MB；`pack.json` 每课附 `durationMs`（美音）与 `ukDurationMs`（英音，D11）。
- 资源根地址可配置（`/downloads` 或 `/me` 修改，默认指向本地资源服务）；`manifest.json` 与 `packUrl` 支持相对/绝对地址。
- 下载：`dio` 断点续传（Range）→ 临时目录 → sha256 校验 → 解压到应用私有目录 → `pack.json` 事务导入 drift → 写 `download_records`；任何一步失败回滚且不影响已导入旧版本。
- 构建期强制校验：每课 `us/uk` 音频文件必须存在；`sentences` 起止时间单调递增且 `0 <= start < end`；词必须属于 `lesson_words` 引用的语句；`pack.json` 内路径全部为 posix 相对路径；输出 `validation-report.json`。
- 兼容：保留 v2 读取适配器（从旧配置 `offline_config` / `nce_data.json` 迁移），仅在升级后首次启动做一次性迁移，随后弃用（v1 的 `nce_data.json` 路径重写本身不可信，迁移失败则引导重新下载）。

#### 3.5.2 本地 Python 资源服务（`tools/resource_server/`，本期采用）

```
tools/resource_server/
  serve.py             # FastAPI + uvicorn：静态文件 + manifest + 局域网地址/二维码打印
  build_manifest.py    # 扫描 dist/，计算 size/sha256，生成 manifest.json 与 models/manifest.json
  dist/                # 发布目录：manifest.json + packs/*.zip + models/
```

- 路由：`GET /manifest.json`、`GET /packs/NCE*.zip`（**Range** 断点续传）、`GET /models/manifest.json`、`GET /models/*`、`GET /health`。FastAPI `FileResponse`/StaticFiles 需确认支持 Range（不支持则在 `serve.py` 自行实现 Range 头，约 30 行）。
- 启动：`python serve.py --host 0.0.0.0 --port 8000 --dist ../dist`；启动时打印所有局域网地址（`http://192.168.x.x:8000/manifest.json`）和终端二维码，手机扫码或手填地址到 `/downloads` 即可。
- 分享方式（v0.3 确认主路径）：**①（主）把分册 zip 直接发给对方，对方在 App 内手动导入**（§3.5.3），不依赖网络地址；②（辅）同一 Wi-Fi 下在 `/downloads` 填服务地址拉取，用于开发/内测与扫码配地址；③（后期）把 `dist/` 原样放上 CDN/对象存储，把地址换成 `https://.../manifest.json` 即可，App 侧零改动。
- 包体积（用于分享评估，v2 磁盘实测，含英音）：NCE1 204MB、NCE2 314MB、NCE3 356MB、NCE4 299MB；仅美音约 110–190MB/册。打包时提供「完整包（美+英）」与「精简包（仅美音）」两种 zip，命名区分（如 `NCE1.zip` / `NCE1_us.zip`），manifest 与 `pack.json` 内记录 `voices: ["us","uk"] | ["us"]`，App 在英美音切换时若该册无英音则平滑降级为美音并提示。
- 说明：本地服务仅开发/内测用；不暴露公网，不做鉴权；HTTPS 仅在后期 CDN 时通过正式域名提供（Android cleartext 仅对 `192.168.*` / `10.*` / `localhost` 放行，通过 `network_security_config.xml` 白名单控制，不全局 `usesCleartextTraffic`）。

#### 3.5.3 手动导入本地 zip（手机端）

- 入口：`/downloads` 顶部「导入本地资源包」；也支持从系统文件管理器“用其他应用打开”共享 `application/zip` 到本 App（Android 声明 `ACTION_VIEW` + `application/zip` 的 intent-filter，点击后跳转 `/downloads` 的导入确认页）。微信/QQ 等聊天工具收到的 zip：需先「保存到手机」或「用其他应用打开 → 本 App」；选择文件时走 SAF（`file_picker`），可从 `Download` 目录直接选取 content URI，不必先手动复制。
- 流程：
  1. `file_picker` 选择 `.zip`（Android 走 SAF，拿到 content URI）→ 复制到应用 cache；
  2. **安全校验**：拒绝绝对路径、`..` 路径穿越（zip-slip）、单条解压 > 上限（如 500MB）、总解压体积 > 上限（如 2GB）、条目数上限；只允许白名单后缀（`json/mp3/MP3/lrc/png` 等）；
  3. 读取根目录 `pack.json`，校验 `schemaVersion === 3`、`bookId ∈ {1..4}`；若同册已安装：`dataVersion` 更高则覆盖，相同则提示“已是最新”，更低则默认拒绝（可手动确认降级）；
  4. 若 zip 内带 `manifest.json`/sha256 则校验，不带则按内容自校验（音频存在 + 时间轴合法 + 词例句为课文子串）；
  5. 解压到私有目录 → 事务导入 SQLite → 写 `download_records(source=local_zip, original_name)`；
  6. 失败不动现有数据；成功后提示来源与版本，支持在 `/downloads` 中删除该册释放空间。
- 与远程下载共用同一套导入器（`PackImporter`），只是来源不同。

### 3.6 播放内核设计（对齐的地基）

`LessonPlayerController`（Riverpod Notifier）维护显式状态：

```
idle → loading → ready → playing ⇄ paused → completed
                 ↘ error（文件缺失/解码失败/被音频焦点中断）
```

投递规则：

1. **单一数据源**：高亮句 = `f(position)`，`position` 来自 `player.positionStream`（自定义 `createPositionStream(minPeriod: 50ms)`），不再用任何 `setTimeout` 判句尾。
2. **句子区间二分**：对 `sentences[]` 预先建 `endMs` 有序数组，50ms 一次二分定位当前句；`pos >= current.endMs` 时按模式推进：
   - `afterPlaybackMode == sentenceLoop` **优先级最高**：无论何种阅读模式，播完重播本句（含最后一句）；
   - `readingMode == point`：只读当前句，播完即 `paused` 停在句尾（最后一句同样停住，不触发整篇循环/自动续集）；再次播放从本句开头重来；
   - 连读 / 听读：推进到下一句。**听读 = 遮盖英文 + 与连读相同的自动连播**（原版 uniapp 听读在句尾误入 handleAudioEnded，Flutter 版修正为连续播放整篇）。时间轴连续（v3 数据句首尾相接）时**不 seek**，仅切换高亮；存在句间空隙或开启句首预卷（100ms）时才 `seek(next.startMs - preRollMs)`；
   - 最后一句播完按 `afterPlaybackMode`：整篇循环→回第一句继续播放；自动续集→`completed` + `autoContinueTick++`（页面监听后切下一课并自动播放，已是最后一课则提示）；结束播放→`completed` 停住。
3. **切换策略**：同课内切句只 `seek(startMs - preRollMs)`（默认 0，设置里可开 100ms 预卷），不重设音源；切课/切换英美音才 `load`（切换英音时按当前句起点在新时间轴重新定位，播放中则续播，暂停则保持 paused）。仅美音包或 uk 文件缺失时平滑回退美音并提示「该资源包不含英音，已使用美音」。
4. **完成判定**：`processingState == completed` 对应 `endMs` 之后；若句区间已覆盖到音频尾部则用 `duration` 兜底。
5. **中断**：`audio_session` 处理来电/其他 App 抢占 → 暂停并保持位置；耳机拔出自动暂停。
6. **自动跟随**：只在高亮句变化时触发滚动，避免 50ms 流引发频繁滚动。
7. **持久化**：退出/切课把 `last_sentence_seq + last_position_ms` 写入 `study_progress`，重进恢复。

---

## 4. AI 单词数据清洗

### 4.1 为什么不能直接在 App 里调 AI

- App 离线优先，276 课全量清洗是**一次性、可缓存、可校验**的批处理，放构建期最合适：成本低、结果可控、可版本化、可回滚。
- App 运行时只消费产物；「AI 扩展释义/自由提问」作为可选联网功能，另行开关（见 §4.6）。
- **DeepSeek API Key 只存在构建机 `.env`**，不打包进 App、不进仓库。

### 4.2 目标产物

每课 `word_list`（8–20 个，视课型），每个词：

```jsonc
{
  "word": "handbag",            // 课文中的原形/展示形式
  "lemma": "handbag",
  "pos": "n.",
  "phoneticUk": "/ˈhændbæɡ/",
  "phoneticUs": "/ˈhændbæɡ/",
  "meaningCn": "（女用）手提包",   // 结合本课语境的释义
  "cefr": "A1",
  "tags": ["核心词", "名词"],
  "forms": ["handbags"],
  "exampleEn": "Is this your handbag?",
  "exampleCn": "这是你的手提包吗？",
  "exampleRef": { "sentenceId": 8, "source": "lesson" }  // 或 source: "generated"
}
```

另产出全局词库 `words`（跨课去重合并，保留同词多义合并策略：以第一课语境义为主义，副义记入 `otherMeanings`）。

### 4.3 数据清洗流水线（`tools/data_pipeline/`）

```
① 解包与规范化     v2 parsed json + lrc + mp3 → 统一实体（book/lesson/sentence），
                   规范化路径/时间格式（MM:SS.ss → ms），给“Lesson 1”这类编号行打 kind=title
①' 数据修复（一次性，构建期）：
   a) 补录 NCE2 第 4 课：解析 04_An Exciting Trip.lrc（12 行，含 2 处折行合并）→ 生成 Lesson(id=4)
   b) 音频重映射：按「课号 + 标题」模糊匹配磁盘文件，生成 us/uk 相对路径，全部命中并断言
   c) 断句合并（D10）：首字母小写 且 前句无 .?! 结尾 → 与前句合并，cn 去重合并，时间沿用前句 start 至后句 end
② 候选词抽取       每课句子 → spaCy tokenize + lemmatize + 去停用词/纯数字/专名 →
                   候选集 C(lesson)；保留每个候选在句中的出现位置与句子 id
③ LLM 挑选与生成   DeepSeek V4.1 Flash，以「本课全部句子 + 候选集 C + 册别/课号」为输入：
                   a) 只能从 C 里挑选本课应掌握的词（输出只能是 C 的子集）；
                   b) 逐个给出词性、语境义、CEFR、标签、例句（优先直接引用课文原句）；
                   每批 10–15 课调用一次，要求 JSON 输出（response_format=json_object；
                   不支持则由 prompt 强约束 + 提取首个 JSON 块解析）
④ 校验与修复       见 §4.4；未通过 → 带错误信息重试（≤2 次）→ 仍失败进人工清单
⑤ 词典回填         ECDICT（开源英汉词典）补齐缺失音标/基础释义，并与 LLM 结果交叉核对
⑥ 合并去重         全局 words 表 + lesson_words 关联；跨课高频词打 `recurring` 标记
⑦ 打包与报告      写入各册 pack.json；产出 quality-report（覆盖率、失败课、抽样对照、token 用量）
```

**LLM 客户端约定（`tools/data_pipeline/llm_client.py`）**

| 项 | 约定 |
| --- | --- |
| 协议 | OpenAI 兼容 `POST {DEEPSEEK_BASE_URL}/chat/completions` |
| 配置 | `.env`：`DEEPSEEK_API_KEY`（必填）、`DEEPSEEK_BASE_URL`（默认按 DeepSeek 官方文档填）、`DEEPSEEK_MODEL=deepseek-v4.1-flash`（以控制台实际 ID 为准，可改） |
| 参数 | `temperature` 0–0.3；`max_tokens` 按批量算；`response_format={"type":"json_object"}`（服务端不支持时自动降级为纯文本 + JSON 提取） |
| 稳健性 | 超时 60s，指数退避重试 ≤3（429/5xx/网络错误），并发上限 4；单批失败拆分重试 |
| 成本 | 记录每课 prompt/completion tokens 到 `cost_report.json`；模型名参与缓存 key，换模型自动失效 |

### 4.4 防幻觉与质量门禁

| 门禁 | 规则 |
| --- | --- |
| 结构 | 严格 JSON Schema（字段、类型、枚举），解析失败即重试 |
| 闭集约束 | `word` 必须是候选集 C 的子集（代码层校验，不靠 prompt）；`exampleEn` 若 `source=lesson` 必须是本课某句原文的子串 |
| 音标 | 仅允许 IPA 字符集与 `/.../` 格式；UK/US 至少一个非空且与 ECDICT 差异过大时人工抽检 |
| 释义 | `meaningCn` 非空、长度 2–30 字、不含英文整句；不能与其它词完全重复 |
| 数量 | 每课 5–25 个，少于 3 个标 `lowConfidence` 进人工清单 |
| 一致性 | 同词在不同课的词性/主释义冲突时，以首次出现为准并记入 `otherMeanings` |
| 抽检 | 每册随机抽 20 课人工核对，错误率 >5% 则该册整批回炉（调整 prompt/模型） |
| 成本 | 缓存 key = `sha256(lesson sentences + candidate set + promptVersion + model)`，只重跑变化课 |

### 4.5 分阶段落地

| 阶段 | 范围 | 说明 |
| --- | --- | --- |
| P1 | NCE1（72 课）试点 | 跑通管线 + 人工抽检 20 课，校准 prompt 与校验器 |
| P2 | NCE2–4 全量（含补录的 NCE2 L4） | 复用缓存，产出打包；NCE2 缺课在 M1 已补齐，无需跳过 |
| P3 | 增量 | 课文/译文变更时自动重跑受影响课 |

### 4.6 App 端消费

- 单词 Tab 直接读 `lesson_words ⋈ words`；点喇叭：优先播放课文原句该词所在片段（用词级时间戳，可选项），否则 `flutter_tts` 读单词/释义（**v0.3 确认：采用系统 TTS，不打包离线发音库**；TTS 不可用的机型降级为仅播放词所在句的 mp3 片段）。
- 练习中心所有「词义选择、拼写、听音选词」题都从 `lesson_words` 生成。
- 可选增强（默认关闭，需联网与用户自定义 API Key）：「AI 扩展例句/记忆法」，结果缓存进 `ai_cache` 表，不阻塞主流程。

---

## 5. 智能音频对齐（句子 ↔ 音频）与端侧 ASR

### 5.1 不同步的根因（先分类，再下药）

| 类型 | 现象 | 根因 | 对策 |
| --- | --- | --- | --- |
| A 系统性偏移 | 整课所有句子都“早/晚”固定量 | LRC 与音频不同步（片头/编码延迟/不同来源拼接） | 整课 offset 校准（构建期算出 + 运行时微调） |
| B 局部漂移 | 前几句准，后面越来越偏；或某几句错位 | LRC 行与语音段落错配、漏句/多句、句长估算误差 | 构建期强制对齐，逐句重算边界 |
| C 句尾不准 | 句间没停顿、下一句开头被念两遍/截断 | `timeEnd` 用下一句 `timeStart`（且末句为 null） | 词级时间戳 + 静音检测定句尾 |
| D 数据错误 | 某课点进去完全不对 | 音频文件配错/路径错（D1） | 打包校验 + 逐课对齐置信度告警 |
| E 播放器竞态 | 连读时偶尔跳句、暂停后位置错乱 | 原版 `setTimeout` 切句 + 延迟 seek | §3.6 位置驱动状态机（非对齐算法问题） |
| F 句子切碎 | 高亮在一句中间跳变、跟读只读半句 | LRC 折行被拆成两句（D10，1001 句） | 构建期断句合并后再对齐 |

### 5.2 方案总览（两层：构建期对齐 + 运行时校准；ASR 模型按需下载）

```
构建期（一次性，随资源包发布）                运行时（App 内，可开关「智能对齐」）
─────────────────────────────────            ─────────────────────────────────────
mp3 + 课文文本 + 原 LRC（已断句合并）           使用对齐后的 startMs/endMs 驱动高亮
   │ ffmpeg 解码 16k mono                        │
   │ VAD 切语音段                               ├─ 轻量校准（默认开，无需模型）
   │ 强制对齐（WhisperX / faster-whisper）       │   利用随包静音区间修正残余 offset，逐课保存
   │ 句子-词映射（编辑距离对齐）                  ├─ 实时 ASR 纠偏（需下载 realtime_align 模型）
   │ 静音检测                                   │   sherpa-onnx 流式识别 ↔ 当前/下一句文本匹配，
   ▼                                            │   命中即推进/校正高亮
alignment.json（每句 startMs/endMs/conf）        └─ 跟读评分（需下载 shadowing_score 模型）
silences[]（静音区间）                             录音 → 转写 → WER/完整度/流利度打分
```

### 5.3 构建期强制对齐（`tools/alignment/`）

输入：断句合并后的 `lesson.mp3` + `sentences[].en`。**美音、英音必须各跑一遍**（D11：英音为独立录音，132 课更短、42 课 LRC 末句已超出英音时长，不能复用美音时间轴）；产物需按 `voice` 区分（`alignment.us` / `alignment.uk`）。

1. **解码**：`ffmpeg -i x.mp3 -ac 1 -ar 16000 x.wav`。
2. **语音活动检测**：silero-vad 得到语音段，裁掉首尾静音，记录 `leadSilenceMs / tailSilenceMs`。
3. **词级强制对齐**：WhisperX（Whisper 转写 + wav2vec2 音素对齐）输出词级 `start/end`；参数 `language=en`，`initial_prompt` 用课标题 + 前几个词提升数字/专名识别。备选：faster-whisper `word_timestamps=True`（更快，精度略低）。
4. **文本-识别序列对齐**：把 ASR 词序列与教材句子拼接后的词序列做编辑距离对齐（归一化：小写、去标点、数字展开 `1 → one`、连读缩写统一）。处理三种情况：
   - 完全匹配 → 该句 `start = 首词 start`，`end = 末词 end`；
   - ASR 漏词/错词 → 按邻词插值，置信度降级；
   - ASR 多出词（口误/杂音）→ 丢弃不影响主对齐。
5. **句尾与静音**：句尾默认延伸到“下一语音起点/静音段起点”，再补偿固定尾垫（如 +120ms，可配置，≤ 下一句起点）；句间静音区间写入 `silences[]`。
6. **与 LRC 交叉校验**：逐句计算 `lrcStart - alignStart` 的差值分布：若中位数绝对偏移 > 300ms 或 P95 偏差 > 400ms，标 `lrcUnreliable=true`（仅用对齐结果）；否则记录 `lrcOffsetMs` 作为参考。逐课输出 `alignConfidence`（匹配词占比 × 时间单调性）。
7. **人工复核**：低置信度课（`< 0.8` 或时长异常）导出到 `review/`，附带每句时间+文本，抽检 20 课作为回归基准（golden set）。
8. **产物**：合并进 `pack.json`（或 `alignment/NCE*.json`）。字段：`sentences[{id, startMs, endMs, conf}]`、`silences[]`、`words[]`（可选，词级时间戳）、`meta{source:"asr-v1", model, generatedAt, lrcOffsetMs}`。

### 5.4 运行时校准与实时纠偏

- **使用顺序**：`alignment.startMs/endMs` 优先；缺失或 `conf < 阈值` 时回退到 `timeStart/timeEnd`（并用 `duration` 补末句）。
- **轻量校准（默认开，纯计算不需模型）**：播放跨过某句边界时，比较“播放位置”与“预计算静音区间/下一句起点”；若连续 2 次偏差同向且 < 600ms，则对本课应用 `calibrationOffsetMs`（累加、夹逼 ±800ms，逐课存 `app_settings`）；偏差 > 600ms 则提示“本课音频对齐异常，建议在设置中重新对齐/反馈”。
- **实时 ASR 对齐（模型中心下载 `realtime_align` 模型后可用，可在设置中开启/关闭）**：
  - 端侧模型：`sherpa-onnx` 流式 zipformer 英文 int8 模型（以实测包体为准，约 30–80MB，**不入主包**，首次启用时从资源服务/模型地址下载）。
  - 逻辑：播放时把 PCM 重采样 16k 喂给识别器；每 300–500ms 取稳定 partial 文本，与“当前句剩余词 / 下一句开头词”做模糊匹配（token 命中率 ≥ 0.6 且连续 2 次）→ 判定实际进度，若与高亮句不一致则 `seek` 校正或直接推进高亮。
  - 资源约束：开启前检查可用内存（模型 manifest 的 `minFreeRamMb`）；不足则禁用并提示；仅播放时运行，暂停/退出即释放。
- **跟读（用户朗读）对齐**：录音 → 端侧 ASR（`shadowing_score` 模型）转写 → 与目标句词序列对齐 → 逐词命中着色（跟读模式下的实时高亮），这是 §5.6 的输入。

### 5.5 端侧模型中心与下载管理（已确认）

**模型清单** `models/manifest.json`（与资源 manifest 同一个 base URL）：

```jsonc
{
  "schemaVersion": 1,
  "generatedAt": "2026-12-28T00:00:00Z",
  "models": [
    { "id": "asr-stream-en-zipformer-int8", "role": "realtime_align",
      "name": "实时对齐模型（流式英文）", "runtime": "sherpa-onnx",
      "version": "1.0.0", "sizeBytes": 0, "sha256": "...", "url": "models/asr-stream-en-zipformer-int8.zip",
      "minFreeRamMb": 300, "minAppVersion": "1.0.0" },
    { "id": "whisper-tiny-en-int8", "role": "shadowing_score",
      "name": "跟读评分模型（离线英文）", "runtime": "sherpa-onnx",
      "version": "1.0.0", "sizeBytes": 0, "sha256": "...", "url": "models/whisper-tiny-en-int8.zip",
      "minFreeRamMb": 350, "minAppVersion": "1.0.0" }
  ]
}
```

> **模型 ID 与包体后续再定（v0.3）**：M5 实测 sherpa-onnx 候选模型后，把实际 `id`/`version`/`sizeBytes`/`sha256` 回填到 `models/manifest.json`；App 仅按 `role` 匹配模型，不硬编码模型 ID 与文件名，换模型零代码改动。

**模型中心 `/models` 功能**

| 能力 | 说明 |
| --- | --- |
| 列表 | 按用途分组：实时对齐 / 跟读评分；显示名称、版本、大小、状态（未下载 / 下载中 / 已下载 / 已启用 / 校验失败） |
| 下载 | `dio` 支持 Range 续传；仅 Wi-Fi 开关（默认开）；进度、取消、失败重试；完成后解压 + sha256 校验 → 落 `<appSupportDir>/models/<id>/` |
| 管理 | 启用/关闭（`enabled`）、删除（释放空间）、重新校验（sha256）；删除后对应功能自动降级（实时对齐不可用→回退静默时间轴；跟读不可评分→入口提示先下载模型） |
| 入口引导 | 首次点「开启实时对齐」或进入跟读练习且无模型时，弹引导卡片 → 跳 `/models` 下载；显示剩余空间与预计大小 |
| 表结构 | `asr_models`（§3.4）；`status` 与磁盘目录、manifest 版本一致性在启动时校验一次（缺失/损坏标 `corrupt`） |
| 更新 | 模型清单随资源 manifest 地址一起拉取；版本变化在 `/models` 显示“有更新”，不强制 |

### 5.6 跟读闭环（新功能）

1. 课文页设置新增「跟读模式」（或练习中心 `跟读` 题型）：每句播放 → 自动暂停并录音（可设跟读时长上限 = 句长 × 1.5）→ 结束自动评分。
2. 评分（离线，需 `shadowing_score` 模型）：
   - 文本准确度：转写与目标句的 WER/词命中率（0–60 分）；
   - 完整度：句长与朗读时长比例（0–20 分）；
   - 流利度/音量：静音占比、停顿次数、录音电平（0–20 分）。
   - 结果落 `practice_attempts`，错词进入错题本。**诚实标注**：这是「文本层面」评分，不等同于专业发音评测（不做音素级 GOP 打分为 v1 范围外，v2 可接 wav2vec2 音素模型或云评测）。
3. 交互：句子高亮逐词推进（词级时间戳）、可单句循环、可回放原音与自己录音对比。

### 5.7 验收指标（对齐）

| 指标 | 目标 | 测量 |
| --- | --- | --- |
| 句首定位误差 | P50 ≤ 150ms，P95 ≤ 300ms | golden set（4 册各 5 课人工标注，共 20 课） |
| 句尾不越界 | 100% 句子 `endMs > startMs` 且 `endMs <= next.startMs + 50ms` | 构建期自动断言 |
| 连读无间隙/不双念 | 自动化遍历 20 课连读，日志无回跳、无跳句 | 集成测试 |
| 整课系统偏移 | |median offset| ≤ 100ms（不开启运行时校准） | 构建报告 |
| 运行时校准收敛 | 开启后 3 句内收敛，残余偏差 ≤ 150ms | 模拟注入偏移测试 |
| 对齐覆盖 | **276/276** 课产出 `alignConfidence`；≥ 90% 课 ≥ 0.85 | 构建报告 |
| 英音独立对齐 | 276/276 课英音有独立 `startMs/endMs`（不以美音时间轴代替），英音末句起点 ≤ `ukDurationMs` | 构建报告（D11 的 42 课为首批回归样本） |
| 断句合并 | 不存在「前句无句末标点 且 后句小写开头」的相邻句 | 构建期断言 + 抽检 20 课人工复核 |

---

## 6. 练习功能完善

### 6.1 题型（全部基于清洗后的词/句数据，离线可出）

| 题型 | 数据来源 | 交互 | 难度/册别适配 |
| --- | --- | --- | --- |
| 词义选择 | `lesson_words.meaningCn` + 干扰项（同课/同册词） | 4 选 1 | NCE1 优先 |
| 听音选词 / 听音选句 | 音频片段（句 `startMs–endMs` 或词所在片段） | 单选 | 全册 |
| 句子填空（完形） | 课文句 + 挖空本课重点词（可多空） | 输入/选词 | NCE1–4 |
| 单词拼写 | `word` + 释义/音标提示，首字母提示可开关 | 键盘输入 | 全册 |
| 句子听写 | 整句音频 + 逐词输入，按词判分 | 输入 | NCE2+ 为主 |
| 句子排序 | 打乱课文句顺序 / 打乱长句单词顺序 | 拖拽 | 全册 |
| 中英互译匹配 | 句 `en` ↔ `cn` 配对 | 连线/配对 | 全册 |
| 跟读评分 | 句音频 + 录音 + §5.6 评分（需 `shadowing_score` 模型） | 录音 | 全册（需麦克风权限） |
| 错题重练 | `wrong_questions` | 混合 | — |

出题规则：干扰项从同册同词性/同词频带随机取，保证不重复正确答案；每课默认 10 题（可调）；同课多次练习按 `word_review.due_at` 优先取未掌握词。

### 6.2 复习调度与错题本

- 词级调度：简化版 SM-2（`ease/interval_due`），评分来自答题结果（对/错/犹豫）；到期词进入「今日复习」。
- 句级错题：听写/跟读/填空出错的句子进错题本，可按册筛选、重练后标记 `resolved`。
- 每日目标：新学 X 词 / 复习 Y 词 / 完成 Z 课，首页（`/practice`）展示进度环。

### 6.3 数据表与写入时机

- 每次作答写 `practice_attempts`（含耗时）；会话结束写 `practice_sessions` 汇总。
- 课文页「练习」Tab：直接进入本课练习会话（默认 10 题混合：词义 4 + 填空 3 + 听音 2 + 排序 1），结果页展示正确率与错词，一键加入复习。

---

## 7. 分期实施计划

| 里程碑 | 周期（估） | 内容 | 交付物 / 验收 |
| --- | --- | --- | --- |
| **M0 脚手架** ✅ | 3–4 天 | Flutter 工程初始化（Android 优先，iOS 目录预留），目录分层、Riverpod、go_router 3 Tab 壳、drift 建库、主题、CI（analyze/test）、数据模型 freezed | `flutter analyze` 0 error；`flutter test` 通过；能跑通假数据列表页 |
| **M1 数据管线 + 资源包 v3 + 本地服务** ✅ | 1.5–2 周 | ① Python 构建脚本：v2 → v3 规范化（修 D1 路径、D3/D4 时间、D7 字段、D8 编号行、**D10 断句合并**）、**补录 NCE2 第 4 课**、manifest 生成、sha256、校验报告；② `tools/resource_server/`（FastAPI 本地服务 + Range + 二维码 + `build_manifest.py`）；③ App 侧：远程下载/续传/解压/校验/导入 drift、**手动 zip 导入（file_picker + zip-slip 校验）**、v2 兼容迁移 | **276 课**全部通过校验；NCE2 第 4 课 `An Exciting Trip` 可播放；断句合并断言通过（报告有前后对照）；手机连局域网服务能拉 manifest 并分册下载；从手机文件选 `NCE1.zip` 导入成功且重启后数据仍在；断网可读 |
| **M2 课程 + 播放核心（对齐原版）** ✅ | 1.5–2 周 | 课程/册详情/课文页骨架；`LessonPlayerController` 状态机；句子 Tab、播放条、设置面板、搜索、字号、显示模式、英美音、上一课/下一课、自动跟随、3 阅读模式 × 4 结束行为、进度恢复 | 原版功能清单（§2.2）逐项打勾；连读 20 课无跳句/双念；切后台与来电中断正常。**M2 实测**：状态机 29 测 / 课文页 widget 15 测 / 时间轴+偏好+数据 14 测全过（共 85 条）；会话中断（来电/拔耳机）暂停保留位置；`/settings/playback` 共用偏好 |
| **M3 AI 单词清洗落地** ✅ | 1–1.5 周 | DeepSeek V4.1 Flash 管线 P1（NCE1 试点）→ P2 全量（含补录的 NCE2 L4）；单词 Tab 接入；TTS 发音；质量报告与抽检 | NCE1 抽检 20 课错误率 ≤5%；**276 课**单词 Tab 均有词；点喇叭可发声；`cost_report.json` 可查。**M3 实测**：词表管线（候选抽取 + ECDICT + OpenAI 兼容 LLM + 闭集/例句/音标门禁 + 重试≤2 + 缓存 + 失败回退 offline + 质量/成本/抽检报告）→ 以 **SenseNova `sensenova-6.9-flash`**（`tools/.env` 本地配置）全量执行：**276/276 课、3206 词（均 11.62，最少 8，门禁 0 错，音标覆盖 100%）**，其中 261 课为 LLM（190 新生成 + 71 缓存） / 15 课因输出截断或校验未过自动回退 offline；`run_pipeline --require-words` 44 项校验全过、`dataVersion=4`、4 册 zip 已含 `words`；LLM 统计：339 次调用、重试 134、1,069,176 tokens、约 26 分钟；Python 36 测 + Flutter 86 测全过；单词 Tab 词卡/口音音标/`flutter_tts`（失败回退例句 mp3）。**待办**：NCE1 人工抽检 20 课错误率 ≤5%、真机 TTS 发音验收（15 课 offline 回退课次可用 `--refresh` 或重跑增量补全） |
| **M4 练习中心** ✅ | 2 周 | 题型引擎（词义/拼写/填空/听音/排序/听写/翻译配对）、答题页、结果页、错题本、SM-2 复习、每日目标、`/practice` 与课文页练习 Tab、统计页 | 每题型至少 1 条 widget 测试；离线完整走通一套练习；数据落库可恢复。**M4 实测**：7 类题型各 ≥1 条 widget 测试（共 15 条页面/题型 widget 测，含混合 10 题全流程、答错→错题本→重练消除、中途退出恢复、复习队列、统计页、课文练习 Tab）+ 43 条领域/出题/仓库/服务/音频片段单测，全量 **144 测全过**；`flutter analyze` 0 issues；离线全流程与落库/恢复均通过；真机验收待最后统一进行 |
| **M5 对齐 + ASR 模型中心 + 跟读 + 打磨** ✅ | 2–2.5 周 | 5.3 构建期对齐全量跑 + golden set 验收；5.4 运行时校准；**模型中心 `/models`（下载管理 + sha256 + 启停删）**；sherpa-onnx 接入实时纠偏与跟读评分；跟读录音与评分；性能/包体/无障碍/协议/反馈页；发布回归 | §5.7 指标达标；20 课 golden set 报告；模型下载→启用→实时对齐/跟读可用→删除后正确降级；跟读评分可用；Android 构建通过（iOS 暂缓，v0.3 确认）。**M5 实测**：强制对齐 552/552（英音 276/276 独立），置信度≥0.85 占 99.3%，边界违例 0、英音末句越界 0；golden set 20 课 608 句 P50 24ms/P95 71.3ms；资源包 dataVersion=5 校验 64/64；模型中心（实时对齐 69.3MB / 跟读评分 70.1MB，不入包）下载→sha256→启用→损坏检测→版本更新→删除降级全链路；跟读评分（文本 0–60 + 完整度 0–20 + 流利度 0–20）落 `practice_attempts`/`shadowing_records`/错题本，逐词高亮 + 回放对比；运行时静音校准 3 句内收敛、异常偏移提示；Me 页意见反馈/用户协议/检查更新/模型中心接入；`flutter analyze` 0 issues、Flutter 测试 185 条全过、Python 测试 51 条全过、debug/release APK 构建通过（arm64 分包见 README 包体说明） |
| （可选）M6 | — | 资源包迁 CDN / 公网分享链接、AI 扩展例句（BYOK）、云同步、跟读音素级评测 | 视反馈决定 |

> 顺序原则：先让“数据对、声音对”（M1–M2），再做“内容厚、练得爽”（M3–M4），最后做“更聪明”（M5）。M5 的对齐算法依赖 M1 的数据规范，但**不阻塞** M2：M2 先用 LRC 时间轴跑通，M5 只替换时间来源。

> **实施进度（2026-12-28）**：M0、M1 已完成。M1 实际产出：`tools/data_pipeline/`（Python 标准库，11s 跑完）、`tools/dist/`（manifest + 8 个 zip + 校验/合并报告）、`tools/resource_server/`（8000 端口，Range 续传）；App 侧完成 Drift 仓库替换 Mock、远端下载（断点续传 + sha256）、手动 zip 导入（file_picker + zip-slip 校验）、`/downloads` 页面；验证据 `flutter_nce_app/README.md`。
>
> **实施进度（2026-12-29）**：M2 已完成。新增依赖 `just_audio 0.10.6` + `audio_session 0.2.4`；`core/audio/`（`AudioEngine` 抽象 + `JustAudioEngine`：50ms 位置流、`AudioSessionConfiguration.music()`、来电/焦点抢占/耳机拔出暂停保留位置）；`features/lesson/`（`PlaybackTimeline` 二分 + 英音时长缩放、`PlaybackPreferences` + SharedPrefs/Memory store、`LessonDetail`/`DriftLessonRepository`（含词表 join 预留）、`DriftStudyProgressStore`、`LessonPlayerController` 状态机、`LessonPage` 三 Tab + 播放条 + 倍速/字号/搜索/设置弹层 + 听读遮罩 + 自动跟随、`/settings/playback` 页）；路由支持 `?tab=` 与 `?autoplay=1`；`main()` 预加载 SharedPreferences。测试 85 条全过（新增 29 状态机 + 15 课文页 widget + 14 时间轴/偏好/数据），`flutter analyze` 0 issues，`flutter build apk --debug` 通过。未做真机连调（无连接设备）：真机音频播放/中断、连读 20 课实测留待真机验收；单词 Tab 空态待 M3。
>
> **实施进度（2026-12-29，M3）**：M3 已完成（全量词表由 SenseNova `sensenova-6.9-flash` 生成）。Python 侧：`pipeline/ecdict.py`（ECDICT 精简加载/音标归一 IPA/释义清理/词形与屈折→原形，`tools/.cache/ecdict.csv` 由 `fetch_ecdict.py` 下载）、`word_candidates.py`（纯标准库 tokenize+lemma+停用词/专名过滤）、`word_offline.py`（按册词频中心选 5–15 词，优先本册未出现词，**优先本课原句**做例句，跨课重复打 `recurring`）、`word_validate.py`（9 类门禁：数量 3–25、lemma 唯一、释义 2–30 字/含中文/禁英文整句/不重复、音标 IPA、例句为所引课文句原文子串且含该词/词形、词须在本课文本出现）、`llm_client.py`（OpenAI 兼容 `/chat/completions`、`response_format` 400 自动降级、JSON 提取兜底、429/5xx/网络退避重试≤3、usage）、`word_llm.py`（单课一请求：候选闭集约束+提示词含本课句子/候选、结构/释义校验失败带错误反馈重试≤2、失败回退 offline 且不写缓存、按 promptVersion+model+messages 哈希缓存、exampleSeq 无效自动修正为候选首现句）、`word_generate.py`（编排/质量报告/成本报告/人工清单/`wordlists.json` 读写与注入）。工具：`run_word_pipeline.py`（auto/offline/deepseek、`--books` 试点写 `wordlists.pilot.json`、`--refresh`、`--download-ecdict`）；`run_pipeline.py` 自动读取 `dist/words/wordlists.json` 并新增每册 2 项词表校验（共 44 项全过），默认 `dataVersion=4`。全量产物：4 册 276 课 / 2870 词（NCE1 614 均 8.6、NCE2 960 均 10、NCE3 720 均 12、NCE4 576 均 12），最低 5 词、门禁 0 错、音标覆盖 100%，8 个 zip 与 manifest 已重建（`manifest.books[].words` 有值）。App 侧：`flutter_tts 4.2.5` + `core/tts/word_tts.dart`（`WordTts` 抽象/`FlutterWordTts`：en-US/en-GB 或英音缺失退回 en-US、中文 zh-CN 释义、不可用返回 false）、单词 Tab 完整词卡（词/口音音标/词性/CEFR/标签（recurring→跨课复现）/释义/例句/喇叭）、`_speakWord`（先暂停课文音频→TTS→失败回退例句 mp3→无例句提示）、`LessonWord.exampleRefSentenceSeq`、开始播放课文时停止 TTS。测试：Python 36 条（新增 28：音标/词条解析、候选与 lemma、离线选词、门禁拒绝、LLM 客户端重试/降级/JSON 提取/环境变量、LLM provider 缓存/闭集重试/失败回退、报告与注入）+ Flutter 86 条（新增单词 Tab TTS/口音/回退 widget 测试）全过；`flutter analyze` 0 issues。**真实 LLM 执行（2026-12-29 下午）**：按用户指示将模型切到 `https://token.sensenova.cn/v1` / `sensenova-6.9-flash`（Key 写入本地 `tools/.env`，代码仍用 `DEEPSEEK_*` 变量以保持 OpenAI 兼容端点可替换）：`run_word_pipeline.py --provider deepseek --concurrency 4` 全量完成（新增并发 4 线程池；NCE1 试点 72 课先验通过后全量）→ **276 课 / 3206 词（均 11.62，最少 8），门禁 0 错，NCE1 804 / NCE2 1106 / NCE3 720 / NCE4 576 词**；来源 261 LLM（190 llm + 71 cache）+ 15 fallback-offline（原因：输出截断 JSON 6 课、`content` 非字符串 4 课、1 字释义“蛇” 2 课、缺音标 2 课、其它 1）；339 calls / 134 retries / 1,069,176 tokens（prompt 647,501 + completion 421,675）/ 1559s；随后 `run_pipeline.py --require-words --keep-staging` 重打包 44/44 校验通过，manifest `words` = 804/1106/720/576。**待办**：NCE1 人工抽检 20 课与真机 TTS 发音待真机验收；15 课 offline 回退可用 `--refresh` 或后续增量重跑补全。
>
> **实施进度（2026-12-29，M4）**：M4 已完成。领域层 `features/practice/domain/`：`practice_question.dart`（7 类 `QuestionType` + `PracticeQuestion` 全字段 JSON 序列化；选择题 options/correctIndex、拼写 spelling、填空 cloze（保留词形 went/go）、听音选择带 `PracticeAudio` 音频片段、排序 tokenPool/answerTokens、听写、互译 pairs）；`practice_source.dart`；`practice_session.dart`（`PracticeSessionState` 活跃会话 JSON、`PracticeSessionResult` 成绩单、`PracticeWrongItem`）；`sm2.dart`（SM-2：correct → interval 1/6/round(×ease)，quality<3 → reps=0/interval=1/lapses+1，ease 更新夹逼 [1.3,2.8]；qualityFromResult 错=1/提示=3/对=4）；`practice_grader.dart`（拼写/填空归一比对、听写 LCS/max(目标,输入) 词数 ≥0.85 判对、排序后缀标点忽略比对、互译按错误配对扣分）；`practice_generator.dart`（混合默认 4/3/2/1；`generateByType` 7 类专项；`generateReview` 每个到期词 1 题（词义/拼写交替）；干扰项去重且不含正确答案；无词表/无音频自动降级；注入 Random 确定性）；`practice_stats.dart`（DailyGoals/DailyProgress/WrongQuestionItem/DueReviewWord/DayStat/BookProgress/PracticeStats）。数据层 `practice_repository.dart`：`DriftPracticeRepository`（课源=DriftLessonRepository+forms+本册词池；到期词按 dueAt 升序；word_review upsert；attempts 写入；错题同 kind+refType+refKey 未解决则累加；app_settings 读写；每日进度按 refType word/review 去重 + study_progress 今日完成课数；loadStats 聚合 7 天/分册/最近会话）；`PracticeAttemptRecord`。应用层 `practice_service.dart`（startLessonSession/startReviewSession/startWrongSession、submitAnswer→attempts+SM-2+错题本/消除+会话 JSON、finishSession→practice_sessions 结算+结果单+清理活跃、abandonSession、loadGoals/saveGoals、会话/结果读取）；`practice_audio_player.dart`（`PracticeAudioPlayer` 抽象 + `EnginePracticeAudioPlayer`：load 整课 mp3 到 startMs，位置到 endMs 自动 pause）；`practice_providers.dart`（repository/generator/service/audioPlayer + dashboard/due/wrong/stats providers + invalidatePracticeData）。表现层：`practice_page.dart`（每日目标进度卡+调整目标弹窗、继续上次练习、今日复习/错题本任务卡、按册 chips+课次列表开始混合练习、统计入口）；`practice_session_page.dart`（进度/题型 chip/题干视图/反馈卡「回答正确/错误+你的答案+正确答案+解析+部分得分」/下一题/查看结果/退出确认保留进度）；`widgets/question_views.dart`（7 个交互视图：词义选项、拼写（首字母提示开关）、填空、听音播放、排序点选/撤回、听写多行、互译配对（错配提示+扣分））；`practice_result_page.dart`（正确率环、用时、错题回顾、再练/返回来源）；`practice_review_page.dart`；`practice_wrong_page.dart`（册筛选/标记已掌握/错题重练）；`practice_stats_page.dart`；`lesson_practice_tab.dart` 重写（混合 10 题主按钮 + 7 类专项 chips，开始前暂停课文音频，缺词表提示）；路由新增 `/practice/review`、`/practice/wrong`、`/practice/session/:sessionId`、`/practice/result/:sessionId`、`/stats`；AppShell 切到练习 Tab 时 invalidate 练习数据；Me 页「学习统计」入口接 `/stats`。测试：新增 58 条（`practice_domain_test` 12、`practice_generator_test` 14、`practice_repository_service_test` 15（内存 SQLite 真实落库）、`practice_widget_test` 15（7 题型交互 + 练习中心/目标调整/混合全流程/错题闭环/恢复/复习/统计/课文练习 Tab，真实 Drift+临时音频目录+Fake 音频播放器）、`practice_audio_player_test` 2），全量 **144 测全过**，`flutter analyze` 0 issues。**待办**：真机验收（音频片段播放/横竖屏/长列表滚动）；M5（构建期对齐/运行时校准/模型中心/跟读）；`/words` 生词本页暂未单独建页（今日复习与错题本已覆盖复习闭环）；意见反馈/用户协议仍为占位。

> **实施进度（2026-12-29，M5）**：M5 已完成（除真机验收）。数据侧：`tools/alignment/`（`ffmpeg_util.py`／`textnorm.py`／`asr.py`（Silero VAD + sherpa-onnx Zipformer 离线识别 + token→词时间戳）／`forced_align.py`（目标词↔ASR 词编辑距离 DP + 漏词插值 + VAD 吸附 ≤520ms + 120ms 尾垫 + 非重叠/单调保证）／`run_alignment.py`（并行识别缓存、报告与 golden set）／`merge_alignment.py`）；全量 552 个音频（276 课 × 美/英独立）对齐完成，`tools/dist/reports/alignment-report.json` 8 项全 PASS（置信度 ≥0.85 占 99.3%，黄金集 20 课 608 句 P50 24ms / P95 71.3ms，边界违例 0，英音末句越界 0，英音无复用美音）；`run_pipeline.py --require-words --require-alignment` 打包 `dataVersion=5`（`sentences[].startMs/endMs`=美音对齐、`ukStartMs/ukEndMs`=英音对齐、`lrcStartMs/End` 保留；每课 `alignment.us/uk` 含句边界/词级/静音/置信度），校验 64/64；`tools/models/build_models.py` 生成 `asr-stream-en-zipformer-int8.zip`（69.3MB，realtime_align）与 `asr-offline-en-zipformer-int8.zip`（70.1MB，shadowing_score）及 models manifest。App 侧：DB schema v2（`sentences` 加 `uk_start_ms/uk_end_ms`，`alignment_words/alignment_silences` 加 `voice` 并重建主键；`onUpgrade` 迁移）；`PackInstaller` 写对齐词/静音表；`PlaybackTimeline` 英音优先用 `ukStartMs/ukEndMs`（旧包回退缩放）；运行时校准 `SilenceCalibrator`（静音区间采样、连续 2 次同向且 <600ms 累计 offset 夹逼 ±800ms、>600ms 异常提示、逐课持久化 `alignment.calib.<book>.<lesson>.<voice>`，设置面板开关默认开）；模型中心 `/models`（`ModelsController`：manifest 拉取、Range 续传进度/取消、sha256 校验、安全解压、`asr_models` 落库、启停/删除/重新校验/版本更新、缺失损坏检测；`ModelInstaller` 前后目录备份替换）；跟读 `/shadowing/:bookId/:lessonId/:seq`（`record` 16k PCM16 录音、可选流式实时纠偏（`RealtimeAlignTracker`：partial 命中率 ≥0.6 连续 2 次）、`sherpa_onnx` 离线 Zipformer 转写、`ShadowingScorer`（WER 文本 0–60 + 时长比例完整度 0–20 + 静音/停顿/电平流利度 0–20）、`ShadowingService` 落 `practice_attempts`/`shadowing_records` 并把错句/错词收录 `wrong_questions`（通过则消除）、逐词高亮/原音与录音回放对比、麦克风权限申请与无模型降级提示）；课文练习 Tab 新增「跟读练习」入口；Me 页补齐「模型中心 `/models`」「意见反馈 `/feedback`（离线本地保存+复制）」「用户协议与隐私说明 `/agreement`」「检查更新」（对比 manifest `minAppVersion/latestAppVersion`），版本升至 0.2.0。测试与构建：Flutter 新增 `silence_calibrator_test`(7)、`model_center_test`(6)、`shadowing_test`(15)、`polish_test`(7) 与 `pack_installer_test` v5 对齐导入用例，全量 **185 条全过**，`flutter analyze` 0 issues；Python 51 条全过（管线 36 + 对齐 15）；`flutter build apk --debug` 通过（含 sherpa_onnx/record，~1m49s）；`flutter build apk --release` 通过（通用包 147MB，含 arm64/armeabi-v7a/x86_64 三 ABI 的 onnxruntime+Flutter 引擎；模型不入包）。M5 收尾修订：跟读文件录音改用 AudioEncoder.wav（修复裸 PCM 无法被 sherpa 读取），实时纠偏流式录音累积 PCM 后封装 WAV；修复 record start/startStream 互斥导致文件丢失；修复跟读页切换口音被偏好覆盖、评分模型停用仍可用、反馈复制文本丢联系方式；模型快速校验改同步并显示断点续传；manifest 增加 latestAppVersion。注意/待办：无连接真机，真机录音/模型下载/实时纠偏/连读 20 课实测待设备；APK 基础包 30MB 目标因引入 sherpa-onnx/onnxruntime 原生库未达成（arm64 单 ABI 约 50MB，见 README 包体说明）；golden set 参考为能量 onset 自动标注（可人工修正后 `--report-only` 重算）；`/words` 生词本独立页仍未建。


### 7.1 工作量与依赖

- 约 8–10 周单人全职（v0.2 相比 v0.1 增加：本地资源服务、zip 导入、NCE2 L4 补录、断句合并、模型中心，约 +1 周）；M3 的 DeepSeek 调用成本量级很低（276 课 × 1 次/批 ÷ 10 课/批），主要成本为构建机跑 WhisperX 的时间。
- 关键路径：M1 → M2 → M4；M3 可与 M2 并行；M5 可与 M4 并行。

---

## 8. 测试与验收

| 层级 | 内容 |
| --- | --- |
| 单元测试 | 时间轴映射（`f(position)` 二分）、状态机迁移表、SM-2 计算、题型生成器（干扰项不重复）、对齐文本编辑距离、校准收敛算法、zip 安全校验（zip-slip/超限）、断句合并规则 |
| 数据契约测试 | 资源包 `schemaVersion`、路径存在性、时间单调性、词属于候选集/例句是课文子串、相邻句不得为“前句无标点+后句小写”（D10）、sha256（作为构建 CI 的 `pytest`） |
| Widget 测试 | 课文页三 Tab、设置面板、答题页各题型渲染与提交、空态/错误态、模型中心各状态 |
| 集成测试（真机） | 本地服务下载/续传→导入→播放→连读 20 课日志断言（无跳句/回跳）；手动选 zip 导入与损坏 zip 拒绝；切后台/来电中断；切换英美音；字体/显示模式；重启恢复进度；模型下载→启用→删除→降级 |
| 对齐 golden set | 20 课人工标定句边界，M5 每次模型/prompt 变更回归 |
| 性能 | 冷启动 < 2s（有资源包）、课文页首帧 < 300ms、内存峰值 < 250MB（不含已下载 ASR 模型；启用实时对齐时另计 ≤ 150MB 增量）、APK 基础包 < 30MB（模型不入包） |

---

## 9. 风险与对策

| 风险 | 影响 | 对策 |
| --- | --- | --- |
| 教材/音频/译文版权 | 分发受限 | 仅沿用现有资源与内部分享；协议页明确来源；分享链接不做公开传播 |
| 本地 Python 服务仅局域网可达 | 外网用户拉不到 | 本期仅开发/内测；对外分发走 zip 文件手动导入；后期将 `dist/` 原样迁 CDN 并切地址 |
| 分册 zip 体积大（含英音 200–350MB/册，仅美音 110–190MB/册），微信等聊天工具可能限单文件大小 | 分享失败 | 提供「仅美音」精简包 + 按册分开发送；接收端支持“保存到手机后用其他应用打开”与 SAF 选取；保留局域网服务/网盘作为备选 |
| Android 明文 HTTP 限制 | 连不上局域网服务 | 仅对私有网段（`192.168.*`、`10.*`、`localhost`）放行 cleartext，不全局开启；UI 提示服务地址需 `http://` |
| 手动导入 zip 的安全/健壮性 | 路径穿越、超大文件、坏包 | zip-slip 校验、体积/条目上限、后缀白名单、`pack.json` 契约校验、事务导入失败回滚 |
| ASR 对齐在口音/背景音下误差大 | 个别课偏差 | 置信度分级 + 回退 LRC + 人工复核清单；golden set 回归 |
| 端侧模型占用存储/低端机性能 | 卡顿、空间不足 | 模型按需下载（不入主包）、启用前查可用内存与磁盘、可删除、删除后自动降级；实时对齐仅在播放时运行 |
| 跟读评分不等于专业发音评测 | 用户预期偏差 | UI 明示“文本/流利度参考分”；不宣传为发音证书 |
| DeepSeek 输出格式不稳/模型名变更 | 词表生成失败 | 统一 `llm_client`（模型 ID 可配）、JSON 提取兜底、带错误重试 ≤2 次、人工清单、缓存可回滚 |
| NCE2 L4 补录数据质量 | 该课时间轴/译文偏差 | 走同一套断句合并 + 强制对齐 + 人工抽检；`cn` 直接用 LRC 自带译文 |
| Flutter 音频插件在国产 ROM 兼容性 | 后台播放/文件路径 | M2 起真机矩阵（小米/华为/OPPO/vivo + 原生 Android）验收；只用 `just_audio` 官方 Android 实现，路径用 `path_provider` 标准目录 |
| 旧数据迁移失败 | 升级用户白屏 | v2 适配器 + 启动引导兜底（引导重新下载）；迁移失败不删除旧数据 |

---

## 10. 决策结果与执行默认值（v0.3，无阻塞项）

**已全部确认**（详见 §0 表）：Android 优先、iOS 暂缓；旧版 uniapp 保留作参考；单词发音用系统 TTS；模型 ID 后续再定（App 不硬编码）；本地服务默认端口 8000，分享主路径 = 直接发 zip + 对方手动导入。

| 项 | 默认值 |
| --- | --- |
| 应用名 / 包名 | 新概念英语学习 / `com.nce.english_learn`（可改） |
| Android | `minSdk 24`，target 取当前稳定 SDK；仅对 `192.168.*`、`10.*`、`localhost` 放行 cleartext（`network_security_config.xml`） |
| iOS | 工程目录与平台抽象保留，不排期、不验收 |
| 资源服务 | `python serve.py --host 0.0.0.0 --port 8000 --dist ../dist`；地址 `http://<局域网IP>:8000/manifest.json`；模型清单同源 `/models/manifest.json` |
| 模型清单 | 模型 ID 与包体 M5 实测后回填；此前 manifest 中模型条目可留空数组，App 模型中心显示“暂无可用模型” |
| 分享方式 | 主路径：发 zip 文件（默认可出「每册完整包」与「仅美音精简包」），对方在 `/downloads` 导入；辅助：同一 Wi-Fi 填服务地址拉取（扫码/手填） |
| LLM | `.env` 配 `DEEPSEEK_API_KEY`、`DEEPSEEK_BASE_URL`、`DEEPSEEK_MODEL`（模型 ID 后续再定，代码可配） |
| 资源包内容 | 4 册均可单独安装；`pack.json` 记录 `voices`；manifest 的 `lessons/sentences/words` 计数由构建脚本回填 |

**后续再定（不阻塞开工）**：ASR 具体模型与包体（M5）；iOS 排期；是否上 CDN / 公网分享页（M6）。

---

### 附：本计划依据的关键实测数据（可复现）

- `learn_data/v2/learn_data_parsed.json`：4 册，课数 72 / **95** / 60 / 48 = **275 课**；句子 1514 / 1415 / 1724 / 1376 = **6029 句**；`keyWords` 合计 **0** 条。
- 275/275 课的 `audioPath`、`britishAudioPath` 指向的文件在磁盘上均不存在（全角 `－` vs 下划线 `_`、`\` 分隔、大小写差异）。
- 275 条句子（每课末句）`timeEnd == null`。
- **NCE2 缺 id=4**：JSON 95 课，id 1–96 缺 4；磁盘存在 `04_An Exciting Trip.mp3`、`04_An Exciting Trip.lrc`（12 个时间行，含 2 处折行）、`British/04_An Exciting Trip.MP3`；四册 mp3 / lrc / 英音数量分别为 72/72/72、96/96/96、60/60/60、48/48/48。
- **断句碎片**：6029 句里 1001 句以小写开头，其中 997 句前句不以 `.?!` 结尾；补录的 NCE2 L4 另有 2 处。合并后预计约 5,040 句（以构建报告为准）。
- 现有 `nce_data.json`：`version = 3`，`zipSize = 4`，`bookList` 4 册。
- `uniapp-nce-app/pages/lesson/index.vue` 1789 行；句尾用 `setTimeout(duration/speed)`，seek 外包 100ms 定时器；练习 Tab 为静态占位。
- 分册体积（v2 磁盘实测，含 lrc 与英音）：NCE1 204MB、NCE2 314MB、NCE3 356MB、NCE4 299MB；仅美音约 112 / 162 / 187 / 157MB（≈ 目录总量 − `British/`）。

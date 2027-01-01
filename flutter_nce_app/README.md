# 新概念英语学习 App（Flutter）

用 Flutter 重构的新概念英语学习 App。计划文档见 [`../plan/flutter-refactor-plan.md`](../plan/flutter-refactor-plan.md)（v1.0）。

## 当前状态：M0 + M1 + M2 + M3 + M4 + M5 完成（含外观/字体、离线模型、单词本、我的重构、本地备份、资源镜像、v1.1 字体/封面/离线单词朗读、v1.2 账号与云端同步托管、v1.3 私有云账号资料与地址流程优化）

- **v1.3 私有云账号资料与地址流程优化**：服务端 `server_go` 新增账号资料权威存储（`nickname` 1–32 字符、`avatarVersion` + bbolt `avatars` bucket，头像 ≤512KB，JPEG/PNG/WebP/GIF 文件头校验），注册可带昵称，新增 `PATCH /api/v1/me` 与 `GET /api/v1/me/avatar?v=<version>`（Bearer 鉴权）。客户端 `SyncUser` 增加昵称/头像版本与 `avatarUrl()`，`SyncApi` 增加 `me()`/`updateProfile()`，注册支持昵称；`SyncController` 缓存完整用户 JSON、自动清理令牌失效态，保存地址改成「保存并检测」（自动 `/health` 校验并展示服务版本与推导的资源清单地址，更换地址前二次确认），进入同步页静默 `refreshProfile()` 对齐其他设备的资料修改。`AvatarImage` + `profile_edit_dialog.dart` + `avatar_picker.dart` 统一本地/云端头像与昵称编辑：未登录使用本地资料（`profile.avatar`/`profile.nickname`），登录后以云端资料为准，选图端侧居中裁切压缩为 192×192 PNG data URL 上传。测试新增 `sync_profile_test.dart`（4 条：注册带昵称/资料与头像更新与跨设备刷新/换地址清态/401 清登录态与我的页云端头像展示），`local_profile_test.dart` 补本地头像持久化，`sync_e2e_manual_test.dart` 补真实 HTTP 昵称/头像上传与二进制校验。

- **v1.2 账号与云端同步（可选托管）**：设置/我的新增「账号与同步」`/sync` 页面；填写自建后端地址（`server_go`，如 `http://192.168.1.10:8080`）→ 注册 / 登录 → 开启「开启用户信息服务端托管」后同步学习数据（默认关闭、纯本地不上传）。同步服务 `features/sync/`：`SyncService` 用本机 `sync_shadow` 影子表（表名+自然键+内容哈希）对比本机 8 张学习表（`study_progress` / `study_sessions` / `word_review` / `practice_attempts` / `wrong_questions` / `practice_sessions` / `shadowing_records` / `wordbook`）识别新增/修改/删除（墓碑），按 revision 增量 push/pull，LWW 冲突（被服务端拒绝时直接应用回传的服务端版本覆盖本地），自增 `id` 不参与同步、按稳定自然键合并且由本机重新分配，避免多设备 id 冲突；不同步设备偏好（`app_settings`）、资源包、模型、录音与下载记录。`SyncController` 管理地址校验/托管开关/注册登录退出/注销云端账号（二次确认+密码）/立即同步/自动同步（登录后、进入页面、应用回到前台且节流 60s）；令牌失效自动清除本地登录态；退出登录、切换账号、更换服务端地址自动清空影子与游标（保留本机学习数据）。协议/隐私文案更新（新增「四、可选的云端托管与同步」），设置/我的页脚注同步改写。测试新增 `sync_service_test.dart`（6 条：8 表推送与幂等、修改/删除墓碑、双设备自增 id 不冲突与删除互通、冲突回退服务端版本、分页与服务器重置归零、未知表/多余列/清空重推）、`sync_page_test.dart`（4 条页面流程）、`sync_e2e_manual_test.dart`（真实 Go 后端端到端，默认跳过，`NCE_E2E_URL` 开启）；`flutter analyze` 0 issues；Flutter 测试 **235 通过 + 1 跳过（Kokoro 手动）+ 1 跳过（端到端手动）**；已对真实 `server_go` 联调通过（注册→推送→第二设备登录拉取→注销）。
- **M0 脚手架**：Android 优先（`minSdk 24`，包名 `com.nce.english_learn`）、3 Tab（课程 / 练习 / 我的）、Riverpod 3 + go_router 18、drift SQLite（schema v5，21 张表：v2 新增对齐字段与表、v3 新增 `wordbook` 单词本表、v4 `books.cover_path`、v5 新增 `sync_shadow` 同步影子表）、freezed 模型、Material 3 主题、CI。
- **M1 数据与离线资源**：
  - 数据管线 `tools/data_pipeline/`：v2 → v3 资源包（补录 NCE2 L4、音频重映射、D10 断句合并 998 处、末句 endMs 兜底、manifest + 双变体 zip、36 项校验）→ 详见 `tools/README.md`。
  - 本地资源服务 `tools/resource_server/`：8000 端口，manifest / packs（Range 断点续传）/ models；实测 206/416/目录穿越 404。
  - App 离线资源管理 `/downloads`（我的 → 离线资源管理）：分「资源地址 / 分册下载 / 本地管理」3 个子 Tab；
    - 资源地址可跟随「账号与同步」的服务端地址（`sync.serverUrl` → `<服务端>/manifest.json`，进入页面自动拉取）或自定义/重置（默认 GitHub 直链）；
    - 拉取 manifest → 按册显示 完整包（美+英）/ 仅美音 两个变体的体积与安装状态；
    - 下载：`dio` 流式 + `Range` 续传（`.part` 保留可续）+ 进度 + 取消 + 完成后 `sha256` 校验 + 解压导入；
    - 手动导入：`file_picker` 选 zip（SAF content URI 也支持，自动落临时文件）→ 同一安装器；
    - 已安装列表：版本 / 来源（远程下载 / 本地 zip 导入）/ 时间，可删除（清库 + 删音频目录）。
  - 安装器 `PackInstaller`：zip 安全校验（zip-slip、体积/条目上限、后缀白名单、单根目录、唯一 pack.json）→ 暂存解压 → 旧目录备份后切换 → SQLite 事务导入（失败回滚目录与数据）。
  - 课程列表 / 册详情改为 `DriftBooksRepository` 读 SQLite（空库显示引导按钮去导入资源）。
  - 数据库 `lessons` 新增 `duration_ms`（美音）/`uk_duration_ms`（英音）。
  - 网络权限：`INTERNET` + `usesCleartextTraffic`（本地 HTTP 服务；上 HTTPS CDN 后可收回）。
- **M2 播放内核 + 课文页**：
  - 音频引擎 `core/audio/`：`AudioEngine` 抽象（位置流/状态流/错误流 + load/play/pause/seek/setSpeed/dispose）与 `JustAudioEngine`（`just_audio 0.10.6` + `audio_session 0.2.4`）：50ms 位置流；`AudioSessionConfiguration.music()`；来电/音频焦点被抢占/耳机拔出时暂停并保留位置。
  - 播放状态机 `LessonPlayerController`（Riverpod autoDispose family，位置驱动）：`idle → loading → ready → playing ⇄ paused → completed / error`；`pos >= current.endMs` 按模式推进（单句循环 > 点读停住 > 连读/听读推进 > 整篇循环/自动续集/结束播放）；同课切句只 `seek(start - preRoll)`，切课/切音源才 `load`；支持 100ms 句首预卷开关。
  - 课文页 `/lesson/:bookId/:lessonId`：
    - 渐变顶部栏：返回、`Lesson {index}（英/美）` + 标题、文本显示 `EN / CN / EN+CN`、字号（12–24px 滑杆 + 预览）、搜索、设置；
    - 句子 Tab：当前句高亮、点击/喇叭播放、听读模式英文遮盖 + 单句「显示」、自动跟随滚动（仅当前句切换时滚动，不随 50ms 位置流）；
    - 单词 Tab（空态，M3 接词表）、练习 Tab（占位，M4）；
    - 底部播放条：阅读模式循环（连读/点读/听读）、上一课/上一句、播放/暂停、下一句/下一课、倍速（0.5–2.0x）+ 进度条；
    - 搜索弹层：本课中英文子串搜索，选中后跳播并滚动定位；
    - 设置弹层（与 `/settings/playback` 页共用）：发音（英/美，仅美音包或 uk 文件缺失自动回退美音并提示）、阅读模式、播完后、自动跟随、句首预卷；
    - 上一课/下一课（`pushReplacement`）；自动续集到最后一课提示；`?tab=` 与 `?autoplay=1` 路由参数。
  - 英音兜底（M2→M5）：按 `ukDurationMs/durationMs` 对美音 LRC 时间轴近似缩放（M5 英音独立强制对齐后替换）；仅美音资源包平滑回退美音。
  - 偏好持久化：`shared_preferences`（`main()` 预加载，`SharedPrefsPlaybackStore`，含脏数据回退）；学习进度写入 `study_progress`（句 seq + 毫秒位置 + completed），重进恢复句内位置并提示；离开页面自动保存。
- **M3 单词数据与单词 Tab**：
  - 资源包 `dataVersion=4`：每课含 `words`（词/lemma/词性/UK·US 音标/语境释义/CEFR/标签/词形/例句+`exampleRefSeq`）；`PackInstaller` 沿用既有导入逻辑写入 `words` / `lesson_words` / `word_forms`，`DriftLessonRepository` 读出 `LessonWord`（含 `exampleRefSentenceSeq`）。
  - 当前词表（OpenAI 兼容 LLM：SenseNova `sensenova-6.9-flash`，`tools/.env` 本地配置；未配置/失败时自动回退 offline ECDICT）：276/276 课、3206 词、均 11.62 词/课、最少 8 词、门禁 0 错、音标覆盖 100%（261 课 LLM + 15 课 offline 回退）；**已有旧资源包的设备需重新下载/导入新版 zip（dataVersion 4）才有词表**。
  - 单词 Tab（`LessonWordsTab`）：词卡展示单词、随发音口音切换的 UK/US 音标、词性、CEFR、标签（`recurring` 显示为「跨课复现」）、释义、例句；喇叭按钮（tooltip「朗读单词」）。
  - 系统 TTS 朗读（`flutter_tts 4.2.5`，`core/tts/word_tts.dart` 的 `WordTts` 抽象 + `FlutterWordTts`）：先暂停正在播放的课文音频 → 读单词（英音 `en-GB` / 美音 `en-US`，英音语音包缺失退回 `en-US`）+ 中文释义（`zh-CN`）；设备 TTS 不可用/朗读失败时仅给出提示，**不再回退播放课文句子音频**（修复点击单词却播放课堂句子的问题）；开始播放课文时自动停止 TTS。点击单词标题或书签按钮可收录/移出单词本。
  - 词表清洗管线（`tools/data_pipeline/run_word_pipeline.py`，详见 `tools/data_pipeline/README.md`）：ECDICT 离线选词与 DeepSeek（OpenAI 兼容）provider、闭集/结构/释义/音标/例句门禁、重试≤2、失败回退 offline、按课缓存、质量/成本/人工抽检报告；`tools/.env` 已配置 SenseNova 端点（`DEEPSEEK_BASE_URL=https://token.sensenova.cn/v1` / `DEEPSEEK_MODEL=sensenova-6.9-flash`，变量名沿用 `DEEPSEEK_*`，Key 只在本机不提交），`--provider deepseek --concurrency 4` 已全量跑通；换模型/换 Key 不影响 App。
- **M4 练习中心**：
  - **7 类题型引擎**（`practice/domain/practice_generator.dart`，离线确定性、可注入 Random）：词义选择（4 选 1，干扰项来自词池且去重）、单词拼写（释义+音标，首字母提示可开关并影响 SM-2 质量分）、句子填空（课文原句挖空，保留 `went/go` 这类词形）、听音选句（整课 mp3 片段 `startMs–endMs` + 4 句选项）、句子排序（点选词块/可撤回，无需拖拽）、句子听写（按词 LCS 命中率判分，≥0.85 判对）、中英互译配对（4 对句子，错配提示并扣分）。默认本课混合 10 题 = 词义 4 + 填空 3 + 听音 2 + 排序 1；无词表/无音频自动降级；专项练习可单独出任一题型（每类最多 5 题，互译 1 题含 4 对）。
  - **答题页** `/practice/session/:sessionId`：进度/题型/计时，作答后即时反馈（对错、你的答案、正确答案、解析/例句、听写与配对部分得分），下一题/查看结果；关闭时确认并保留进度；开始播放课文音频会暂停。听力音频由 `EnginePracticeAudioPlayer` 播放整课 mp3 片段，到句尾自动暂停。
  - **结果页** `/practice/result/:sessionId`：正确率环、答对题数、用时、错题回顾（题干/你的答案/正确答案）、再练一组（课/专项/复习/错题各自语义）、返回来源（练习中心 / 课文 / 复习队列 / 错题本）。
  - **错题本** `/practice/wrong`：答错自动收录（同 `kind+refType+refKey` 未掌握则累计错误次数）、按册筛选、标记已掌握、错题重练（重练答对自动消除，坏 payload 跳过但可手动清理）。
  - **SM-2 间隔复习**（`word_review`）：答错 quality=1（lapses+1、reps=0、interval=1 天），有提示/部分正确=3，一次答对=4；正确间隔 1 → 6 → round(前次 × ease)，ease 按标准公式更新并夹逼 [1.3, 2.8]；`/practice/review` 到期词队列（每个到期词 1 题，词义/拼写交替），答对后到期时间后移、队列清空。
  - **每日目标** `/practice` 首页：新学词 / 复习词 / 完成课三条进度（默认 10/20/2，可调并持久化）；新学词=今日 `practice_attempts` 中 `refType='word'` 的去重词数，复习词=`refType='review'`，完成课=今日 `study_progress.completed` 课数。
  - **学习统计** `/stats`（练习中心右上角与「我的 → 学习统计」可达）：累计答题/正确率/已学词/复习跟踪/待复习/未掌握错题、近 7 天柱状图、分册完成进度、最近练习记录。
  - **持久化与恢复**：每次作答写 `practice_attempts`；会话创建写 `practice_sessions`，完成时回填 `finished_at/total/correct/score`；活跃会话状态（`practice.session.<id>`）、结果单（`practice.result.<id>`）、每日目标（`practice.goals`）存 `app_settings`；中途退出后练习中心显示「继续上次练习」，恢复后从下一题继续。
  - 课文页「练习」Tab：开始混合练习 + 7 类专项 chips；开始前暂停课文播放；缺词表时提示重新导入。
  - 新路由：`/practice/review`、`/practice/wrong`、`/practice/session/:sessionId`、`/practice/result/:sessionId`、`/stats`；Me 页「学习统计」已接入。
- 未做（后续里程碑）：真机音频/TTS/连读 20 课/练习页面实测待有设备后验收；NCE1 词表人工抽检 20 课待执行；资源正式托管 GitHub Release 后的镜像加速实测待资源上线后验收。

- **M5 强制对齐 + 运行时校准 + 模型中心 + 跟读 + 打磨**：
  - **构建期强制对齐**（`tools/alignment/`，见其 README）：ffmpeg 解码 → Silero VAD → sherpa-onnx Zipformer 离线识别 token 时间戳 → 目标词↔ASR 词编辑距离 DP 强制对齐（漏词按字符权重插值、VAD 吸附 ≤520ms、120ms 尾垫、句间不重叠）；276 课美/英音 **552/552 独立对齐**（英音不再用 `ukDurationMs/durationMs` 缩放）；20 课 golden set 句首误差 **P50 24ms / P95 71.3ms**；置信度 ≥0.85 占 99.3%；构建报告 `tools/dist/reports/alignment-report.json`。资源包升级 **`dataVersion=5`**（pack.json 每课 `alignment.us/uk`：句边界 + 词级时间戳 + 静音区间；`sentences[].ukStartMs/ukEndMs`；LRC 原始时间保留），`run_pipeline --require-words --require-alignment` 校验 **64/64**。
  - **DB schema v2**：`sentences` 增 `uk_start_ms/uk_end_ms`；`alignment_words`/`alignment_silences` 增 `voice` 并重建主键；`onUpgrade` 迁移（对齐表为可重导派生数据）。`PackInstaller` 写入对齐词/静音；旧 dataVersion 4 包仍兼容（无对齐则回退 LRC / 英音缩放）。
  - **英音独立时间轴**：`PlaybackTimeline.build` 英音优先使用 `ukStartMs/ukEndMs`（`scaled=false`），缺失时才回退缩放。
  - **运行时静音区间校准**（默认开，无模型）：`SilenceCalibrator`（`features/lesson/domain/`）在期望播放位置经过预计算静音区间时采样，与引擎上报位置比较得残差；连续 2 次同向且 <600ms 累计 `offsetMs`（夹逼 ±800ms），高亮/边界判定使用 `raw - offsetMs`，3 句内收敛；单次偏差 >600ms 判为异常并提示「本课音频对齐异常」；逐课存 SharedPreferences `alignment.calib.<book>.<lesson>.<voice>`；播放设置新增「智能对齐校准」开关。
  - **模型中心 `/models`**（`features/models/`）：模型清单与资源清单同源（`资源地址/models/manifest.json`，只按 role `realtime_align` / `shadowing_score` 选模型）；下载 Range 续传 + 进度/取消 + 失败保留断点；进入页面会读取 `.tmp/<id>.zip.part` 显示断点续传进度与「继续下载」；完成后 `sha256` 校验 → 安全解压（zip-slip 防护、仅 .onnx/.txt、清单 files 必须齐全）→ 写 `.verified.json`（逐文件 size+sha256）→ 落 `asr_models` 表并自动启用；启停 / 删除（清理 `.old_*` 备份目录）/ 重新校验（逐文件 sha256）/ 版本更新提示（`installedVersion != manifest.version`）；进入页面做同步快速校验（`verifyQuickSync`），缺失/大小不符/校验失败标 `corrupt` 并自动关闭启用；离线时已安装模型仍可展示与管理；Me 页「模型中心」已接入。模型不入主包，`tools/models/build_models.py` 生成 `asr-stream-en-zipformer-int8.zip`（69.3MB）、`asr-offline-en-zipformer-int8.zip`（70.1MB）与 manifest。
  - **跟读闭环 `/shadowing/:bookId/:lessonId/:seq`**（`features/shadowing/`）：听原音（片段 `startMs–endMs`，词级卡拉 OK 高亮）→ 录音（`record` 16k 单声道：普通录音用 `AudioEncoder.wav` 直接产出带 WAV 头的文件，启用实时纠偏时用 `AudioEncoder.pcm16bits` 流式采集并由页面累积封装 WAV；麦克风权限申请；无权限/无模型/模型停用明确提示）→ `sherpa_onnx` 离线 Zipformer 转写 → `ShadowingScorer` 评分：**文本准确度 0–60**（WER 折算）+ **完整度 0–20**（时长比例 0.65–1.6 满分）+ **流利度 0–20**（静音占比/停顿次数/电平，来自 `analyzePcm16Wav`）→ 落 `practice_attempts(kind=shadowing, refType=sentence)` 与 `shadowing_records`，错词/未通过句入 `wrong_questions`（通过且无错词自动消除）→ 逐词高亮（绿对/红错/灰漏）+ 「听原音 / 听我的录音」回放对比；界面明示「文本/流利度参考分，非专业发音评测」；支持页内切换美/英音（使用各自独立时间轴与对齐词，修复切换被偏好覆盖的问题）。
  - **实时纠偏**：`RealtimeAlignTracker`（partial 文本末 6 词对候选句命中率 ≥0.6 且连续 2 次 → 输出推进/校正/词进度信号）；录音中启用 `realtime_align` 模型时用 `SherpaStreamingAsrEngine`（sherpa-onnx 流式 Zipformer）流式识别并逐词高亮，模型缺失/失败静默降级为仅录音（流式 PCM 仍会封装 WAV 用于评分）。
  - **打磨**：Me 页补齐「意见反馈 `/feedback`」（类型/内容/联系方式，本地保存最近 50 条、可复制反馈文本，不联网上传；修复提交后联系方式被清空导致复制文本丢失的问题）、「用户协议与隐私说明 `/agreement`」（资源版权、隐私、模型、评分说明、开源许可页）、「检查更新」（对比资源 manifest `minAppVersion/latestAppVersion`，构建管线与 `tools/dist/manifest.json` 均已写入 `latestAppVersion=0.2.0`，版本 `0.2.0`）；Android 增加 `RECORD_AUDIO` 权限；模型中心/跟读逐词/开关补充 Semantics 与 tooltip；课本练习 Tab 新增「跟读练习」入口。
  - **外观与字体（我的页）**：新增「外观与字体」卡片，支持 **主题风格**（`默认` 经典蓝白 / `薄荷` 清新薄荷绿 / `书卷` 暖纸 + 陶土色，类似 Claude 阅读氛围）、**明暗模式**（跟随系统 / 浅色 / 深色）、**界面字体**（系统默认 / `霞鹜文楷`）；实时生效并持久化到 SharedPreferences（`appearance.themeStyle` / `appearance.themeMode` / `appearance.fontChoice`），由 `AppearanceController` + `AppTheme.build` 驱动全局 `MaterialApp`（`NceApp`），重启保持。随包内置开源字体 **LXGW WenKai Lite**（`assets/fonts/LXGWWenKaiLite-Regular.ttf`，v1.530，13.3MB，SIL OFL 1.1；`OFL.txt` 注册到 Flutter `LicenseRegistry`，可在系统「开源许可」页查看）。
  - **离线资源管理模型下载**：`/downloads` 页底部新增「端侧离线模型」区，复用模型中心列表组件（`ModelsList`/`ModelCard`）：显示实时对齐 / 跟读评分模型、大小与状态，支持下载/断点续传、取消、进度、启用开关、重新校验、删除；资源地址保存/重置后自动刷新模型清单；模型清单加载失败或暂无模型时给出明确提示。模型中心 `/models` 与 `/downloads` 共用同一套 `ModelsController` 与 `asr_models` 状态。
  - **本轮增强（v1.0）**：
    - **单词本 `/words`**：DB schema v3 新增 `wordbook` 表（保存单词快照，资源包删除/重导后仍保留）；课文「单词」Tab 点击单词标题或书签按钮即可收录/移出，顶部高亮状态实时更新；单词本页支持搜索（单词/释义）、口音音标、TTS 朗读、单条移出与清空。
    - **我的页重构**：顶部 SVG 本地账户头像 + 可编辑昵称（本地账户、数据仅存本机）；一级菜单为 单词本 / 学习统计 / 数据备份与恢复 / 设置。
    - **设置 `/settings`**：顶部「金刚区」常用入口（外观字体 / 播放设置 / 离线资源 / 模型中心）；下方按「学习与资源 / 偏好 / 支持与关于」分组二级菜单（单词本、学习统计、离线资源管理、模型中心、备份恢复、外观与字体、播放设置、意见反馈、用户协议与隐私说明、检查更新、开源许可、关于应用）；外观与字体设置独立为 `/settings/appearance`。
    - **本地备份与恢复 `/backup`**：导出 JSON 文件/复制到剪贴板、选择备份文件覆盖导入；范围含学习进度/会话、练习记录/错题/复习/跟读、单词本、`app_settings` 与外观/播放/本地账户/反馈/资源地址与镜像/校准偏好；不含资源包、模型文件与下载记录；写入事务内失败整体回滚。
    - **资源地址与 GitHub 镜像**：离线资源管理页可「仅保存地址」或「重置默认」；新增 GitHub 镜像加速预设（不使用 / `gh-proxy.com` / `ghfast.top` / 自定义前缀，支持 `{url}` 模板），仅重写 GitHub 域名下载链接，局域网资源地址不受影响；资源 manifest、资源包下载与端侧模型下载/清单统一走镜像配置并持久化。
  - 测试：新增 `wordbook_test`、`backup_test`、`resource_url_config_test`、`local_profile_test`，`lesson_page_test` 增单词本收录与 TTS 失败不回退用例，`downloads_page_test` 增 GitHub 镜像设置用例；全量 **210 条全过**，`flutter analyze` 0 issues。此前 `silence_calibrator_test` 7、`model_center_test` 7、`shadowing_test` 19、`polish_test` 7、`appearance_test` 5，`downloads_page_test` 含离线模型区，`pack_installer_test` 增 v5 对齐导入用例（共 8）。
  - 构建：`flutter build apk --debug` / `--release` 通过（含 `sherpa_onnx`/`record` 插件）。**包体说明**：release 通用包 155.2MB（arm64 + armeabi-v7a + x86_64），主因是 onnxruntime/sherpa-onnx 原生库（每 ABI 约 21–33MB）、Flutter 引擎与内置 13.3MB 霞鹜文楷字体；`--split-per-abi` 实测 armeabi-v7a 48.7MB / arm64-v8a 59.9MB / x86_64 65.1MB；原计划「APK 基础包 <30MB」在引入端侧 ASR 与内置字体后未达成，模型本身仍不入包，正式分发建议使用 `--split-per-abi`。
  - 未做/待真机验收：真机录音与权限弹窗、模型下载→启用→跟读可用→删除后降级、实时纠偏流式识别、连读 20 课无跳句、`/words` 生词本独立页；golden set 参考为能量 onset 自动标注（`tools/alignment/golden/golden_set.json` 可人工修正后 `run_alignment.py --report-only` 重算）。
  - **M5 收尾修订**：修复 `record` 文件录音输出裸 PCM 导致 sherpa 无法读取的问题（文件录音改 `AudioEncoder.wav`，流式录音累积 PCM 后 `encodePcm16Wav` 封装）；修复启用实时纠偏时 `startRecording` 与 `startPcmStream` 互斥导致文件丢失的问题；跟读页切换英/美音不再被播放偏好覆盖；评分模型停用后正确提示并禁止录音；录音计时改为开始时刻；模型快速校验改为同步（`verifyQuickSync`）降低首帧延迟；模型中心显示断点续传进度并清理 `.old_*` 备份；意见反馈复制文本保留联系方式；资源 manifest 增加 `latestAppVersion`。发布回归：`flutter analyze` 0 issues、Flutter 测试 191 条全过、Python 测试 51 条全过（管线 36 + 对齐 15）、`flutter build apk --release` 与 `--split-per-abi` 通过（通用包 155.2MB，arm64 分包 59.9MB）。


- **v1.1 视觉与朗读增强（2027-01-01）**：
  - **界面开源字体扩展**：`AppFontChoice` 由 2 个增至 6 个——系统默认、霞鹜文楷、**阿里巴巴普惠体 3.0**、**思源黑体（Noto Sans SC）**、**思源宋体（Noto Serif SC）**、**得意黑（Smiley Sans）**；`pubspec.yaml` 注册 400（WenKai 仅 400）/700 字重；`/settings/appearance` 字体 chips 即时切换并持久化（`appearance.fontChoice`，新增 key：`puhuiti / noto_sans / noto_serif / smiley`）。字体资源与许可：`assets/fonts/` + `assets/fonts/licenses/`（普惠体原文件未修改 2 字重 16.1MB；思源黑体/宋体/得意黑按 7401 个常用汉字 + 应用内文案做子集，合计约 12MB，缺失生僻字由系统字体自动兜底）；`main.dart` 通过 `LicenseRegistry` 注册 5 份字体许可（可在系统「开源许可」查看）；关于/协议/开源许可副标题同步更新。
  - **课文页顶部配色主题化**：移除写死的蓝紫渐变 `#3B82F6→#7C3AED`；`app_theme.dart` 新增 `ThemeExtension<NcePalette>`（`headerGradient` / `onHeader` / `headerAccent`），按「主题风格 × 明暗」生成：默认=深海蓝→品牌蓝→天蓝；薄荷=深青→薄荷绿→嫩绿；书卷=深陶土→陶土→暖橙；`LessonHeader` 读取扩展并加柔和光斑装饰与半透明文本模式胶囊，文字/图标/指示条统一用 `onHeader`。
  - **单词朗读改用开源离线 TTS（Kokoro v1.1-zh / sherpa-onnx）**：新增模型角色 `ModelRole.wordTts`（`word_tts`），模型清单 `tts-kokoro-int8-multi-lang-v1_1`（174.3MB，Apache-2.0，中英双语 103 音色，24kHz；`tools/models/build_models.py` 生成，`tts` 配置含 voiceIds：us=0/uk=2/zh=3，App 不硬编码模型文件名）。`ModelInstaller` 白名单扩展支持 `.onnx/.bin/.txt/.fst/.json/.utf8` 与安全子目录（≤4 层），`ModelsController` 安装时把 `tts` 配置写入 `app_settings['model.ttsSpec.<id>']`。新增 `core/tts/`：`kokoro_synth.dart` 在常驻后台 Isolate 加载 `OfflineTts`（模型只加载一次、2 线程，请求串行、TransferableTypedData 回传）；`word_tts_engine.dart` 合成「英文单词（按口音选 us/uk 音色，语速 0.92）+ 180ms 静音 + 中文释义（zh 音色，语速 0.98）」→ 16-bit PCM WAV → `<appDocs>/nce_app/tts_cache/<sha1>.wav`（LRU 上限 120），`JustAudioTtsPlayer` 用 `just_audio` 播放；新朗读自动停上一条。`OfflineFirstWordTts` **离线模型优先，未安装/加载失败/合成失败自动回退系统 TTS（flutter_tts）**；两者都不可用时 SnackBar 提示并提供「去下载」按钮直达 `/models`（不再显示旧的 TTS 报错），单词 Tab 喇叭在合成/播放期间显示进度圈（`speakingLemma`）。真机未连，桌面端已用真实模型跑通 `test/tts_kokoro_manual_test.dart`（美/英/中三路输出非空，生成样音 ASR 校验通过），真机朗读/下载耗时待验收。
  - **课程封面随资源包封装（dataVersion 6）**：新增 4 册原创封面 `tools/data_pipeline/assets/covers/NCE{1..4}.jpg`（600×800，约 48–53KB，可选脚本 `generate_covers.py` 用 Pillow 生成）；管线 `pack.json` 写入 `coverFile: "cover.jpg"`、zip 收录 `NCE{n}/cover.jpg`、manifest 条目加 `coverFile`，校验 68/68 通过；App `PackData.coverFile`、DB schema **v4**（`books.cover_path`，`from<4` 自动加列）、`PackInstaller` 安装时把包内封面绝对路径写入 `coverPath`，`Book`/`DriftBooksRepository` 映射，`BookCover` 优先 `Image.file`（离线可用）→ `Image.network`（旧包 / manifest URL）→ 主题渐变占位；`ZipLimits` 白名单允许 `.jpg/.jpeg/.png/.webp`。旧 dataVersion ≤5 资源包仍可用（无本地封面，回退远端/渐变），重新导入 dataVersion 6 包即可获得随包封面。
  - 回归：`flutter analyze` 0 issues；Flutter 测试 **226 条（225 通过 + 1 条手动 Kokoro 烟测默认跳过）**；Python 数据管线测试 **38 条**全过；资源包重建 68/68 校验通过；`flutter build apk --release` 与 `--split-per-abi` 通过（通用包 175.7MB，较 v1.0 +20.5MB，主因新增字体资源；arm64-v8a 78.9MB / armeabi-v7a 67.9MB / x86_64 84.2MB）；新增 `test/word_tts_engine_test.dart`、`test/tts_kokoro_manual_test.dart`，扩展 `appearance_test`、`model_center_test`、`pack_installer_test`、`lesson_page_test` 与 `tools/data_pipeline/tests/test_pipeline.py`。

## 本地跑通流程

```bash
# 终端 A：构建含词表的资源包并启动本地资源服务（默认 8000）
python ../tools/data_pipeline/fetch_ecdict.py                       # 首次：下载 ECDICT 词典
python ../tools/data_pipeline/run_word_pipeline.py --provider auto  # 生成 276 课词表
python ../tools/data_pipeline/run_pipeline.py --require-words       # 打包 zip + manifest（44 项校验）
python ../tools/resource_server/serve.py   # 开发期本地小工具；正式后端用 ../../server_go

# 终端 B：安装 App
flutter pub get
flutter run
```

手机与电脑同一 Wi-Fi：打开 App → 我的 → 设置 → 离线资源管理（或设置金刚区「离线资源」）→ 在「资源地址」Tab 选「自定义地址」并填终端打印的 `http://<电脑IP>:8000/manifest.json` → 获取资源列表 → 到「分册下载」Tab 下载任一册；或到「本地管理」Tab 点「导入 zip」。若已在「账号与同步」填写同一台服务器地址，可直接选「跟随同步服务端」自动拉取。需要走 GitHub Release 资源时可在「资源地址」Tab 配置 GitHub 镜像加速预设/自定义前缀。安装完成后回「课程」即可看到 4 册书目与课次（共 276 课），课文页「单词」Tab 可看词表、点喇叭朗读、点击单词收录到单词本。

> 需要 `python` 3.11+（本机 3.13），不依赖第三方包；`flutter` 命令在本机建议加 `--no-version-check`。旧版已安装的资源包（dataVersion < 6，无随包封面/词表/对齐）需重新下载/导入新版 zip。单词朗读想要离线 Kokoro 音色需在「模型中心」额外下载「单词朗读语音模型」（174.3MB，可选）；不下载则继续使用系统 TTS。

## 目录结构

```
lib/
  main.dart
  app/                       # app.dart（含回到前台自动同步）/ router.dart / app_shell.dart（3 Tab；/downloads、/lesson/:bookId/:lessonId、/settings、/settings/appearance、/settings/playback、/words、/backup、/sync）
  core/
    constants.dart           # 应用名、默认 manifest 地址、prefs key（版本 0.2.0）
    network/                 # resource_source.dart（跟随同步服务端/自定义清单来源）、resource_url_config.dart（GitHub 镜像预设/自定义前缀）
    audio/                   # audio_engine.dart（抽象 + 状态枚举）、just_audio_engine.dart
    tts/                     # word_tts.dart（WordTts / FlutterWordTts / OfflineFirstWordTts + wordTtsProvider）、word_tts_engine.dart（合成编排/缓存/WAV）、kokoro_synth.dart（后台 Isolate + sherpa-onnx OfflineTts）、just_audio_tts_player.dart
    db/                      # drift：tables.dart（21 表，schema v5：wordbook + books.cover_path + sync_shadow）、database.dart、db_provider.dart
    storage/                 # pack_models / zip_safety / resource_storage / pack_installer / hash_util / pack_exceptions / storage_providers
    theme/                   # app_theme.dart（默认/薄荷/书卷 + 明暗 + 字体）、app_appearance.dart（外观偏好与持久化）
  assets/
    avatar/                  # local_avatar.svg（本地账户 SVG 头像）
    fonts/                   # 内置字体：LXGWWenKaiLite-Regular / AlibabaPuHuiTi-{Regular,Bold} / NotoSansSC-{Regular,Bold} / NotoSerifSC-{Regular,Bold} / SmileySans-Oblique；licenses/ 下 5 份许可文本
  features/
    books/                   # domain / data（Mock + DriftBooksRepository）/ application / presentation
    downloads/               # data/resource_api.dart、application（controller + state）、presentation/downloads_page.dart
    lesson/
      domain/                # playback_options / playback_preferences / playback_timeline / player_state / lesson_detail / lesson_tab / sentence / word
      data/                  # lesson_repository / study_progress_store / playback_prefs_store
      application/           # lesson_providers / player_controller（位置驱动状态机）
      presentation/          # lesson_page / playback_settings_page / widgets（header、sentence_list、player_bar、sheets、toast、words/practice tab）
    models/                  # 模型中心：domain（模型清单/状态/TtsModelSpec；role: realtime_align / shadowing_score / word_tts）、data（ModelsApi、ModelInstaller）、application（ModelsController）、presentation（/models + models_widgets 复用列表）
    shadowing/               # M5 跟读：domain（ShadowingScorer、analyzePcm16Wav、RealtimeAlignTracker）、application（speech_engines：sherpa offline/online + record + just_audio 回放；ShadowingService）、presentation（ShadowingPage）
    me/                      # 我的（头像/昵称：登录后云端资料、未登录本地资料；application/avatar_picker.dart 端侧裁切压缩、local_profile.dart；presentation/avatar_image.dart、profile_edit_dialog.dart）；设置（金刚区 + 二级菜单、/settings/appearance、/settings/playback、检查更新、开源许可、关于）
    words/                   # 单词本：domain（WordbookEntry）/ data（WordbookRepository）/ application / presentation（/words 搜索/朗读/移出）
    backup/                  # 本地备份与恢复：data（BackupService JSON 导入导出）/ presentation（/backup）
    sync/                    # 账号与云端同步：domain（SyncUser 含昵称/头像版本、SyncChange/PushResult/PullResponse/8 表自然键定义）、data（SyncApi/HttpSyncApi 含 me/updateProfile、SyncService）、application（SyncController + providers）、presentation（/sync）
    practice/
      domain/                # practice_question（7 题型 + JSON） / practice_source / practice_session / sm2 / practice_grader / practice_generator / practice_stats
      data/                  # practice_repository（DriftPracticeRepository：课源/词池/到期词/attempts/word_review/错题/会话/app_settings/统计）
      application/           # practice_service（会话编排/作答/结算/目标） / practice_audio_player（片段播放） / practice_providers
      presentation/          # practice_page（中心） / practice_session_page（答题） / practice_result_page / practice_review_page / practice_wrong_page / practice_stats_page / widgets/question_views（7 题型视图）
test/
  support/test_fakes.dart        # FakeAudioEngine / FakeLessonRepository / 临时资源目录与 PlayerHarness
  app_flow_test.dart             # 课程列表→册详情→课文页→返回；3 Tab 切换
  models_test.dart               # 领域模型 JSON 兼容
  db_smoke_test.dart             # 内存 SQLite 建库读写
  zip_safety_test.dart           # zip-slip / 扩展名 / 上限 / pack.json 唯一
  pack_installer_test.dart       # 安装/覆盖/卸载/恶意 zip/旧 schema/缺音频回滚
  resource_api_test.dart         # 真实本地 HttpServer：manifest 解析、Range 206 续传、200 覆盖、已完整跳过
  downloads_controller_test.dart # 假 API + 真实安装器：下载→sha256→导入→读库→删除；sha 不匹配；非法地址
  resource_source_test.dart      # 资源来源解析：跟随 sync.serverUrl、自定义地址、规范化与缺省
  downloads_page_test.dart       # 离线资源管理页 3 子 Tab、服务端自动拉取、镜像设置、端侧离线模型区
  appearance_test.dart           # 外观与字体：三套主题/明暗/字体构建、持久化、外观设置页切换
  wordbook_test.dart             # 单词本：领域模型、SQLite 仓库、页面搜索/空态
  backup_test.dart               # 备份导出/导入往返（单词本+设置）、非法文件拒绝、备份页渲染
  support/fake_sync_api.dart     # 测试用内存假服务端（注册带昵称/登录/资料与头像/注销/LWW 推送/拉取）
  sync_service_test.dart         # 同步服务 6 条：推送幂等/修改与墓碑/双设备 id 不冲突/冲突回退/分页与重置/未知表与清空重推
  sync_page_test.dart            # 账号与同步页 4 条：初始状态与地址校验/注册自动同步与退出/登录失败与注销账号/服务端不可达
  sync_profile_test.dart         # 云端资料与地址流程：注册带昵称/资料头像更新与刷新/换地址清态/401 与我的页云端头像
  sync_e2e_manual_test.dart      # 真实 Go 后端端到端烟测（含昵称与头像二进制；默认跳过，NCE_E2E_URL 开启）
  resource_url_config_test.dart  # GitHub 镜像重写、预设/自定义前缀、持久化与无偏好存储降级
  local_profile_test.dart        # 本地账户昵称/头像读写与我的页编辑
  playback_timeline_test.dart    # 二分定位边界 / 英音缩放 / 异常数据兜底
  playback_preferences_test.dart # 默认值 / SharedPrefs 往返与脏数据 / Notifier 持久化与循环切换
  lesson_data_test.dart          # DriftLessonRepository（句子/单词/发音）+ DriftStudyProgressStore
  player_controller_test.dart    # 状态机 29 条：推进/点读/听读/单句循环/整篇循环/自动续集/切句/预卷/倍速/英美音切换与回退/中断/恢复/销毁
  lesson_page_test.dart          # 课文页 widget：渲染/Tab/显示模式/播放/字号/设置/搜索/倍速/听读遮罩/上下课/自动续集/自动跟随/错误态/播放设置页/单词 Tab TTS 与失败提示/单词本收录与移出
  support/practice_fixtures.dart # M4 内存 SQLite 种子（2 册 3 课 + 14 词 + 词形 + 句子）
  practice_domain_test.dart      # SM-2 / 判分工具（拼写/填空/听写/排序/配对）/ 7 题型与会话/成绩单 JSON / 每日目标（12 条）
  practice_generator_test.dart   # 混合配比 4/3/2/1、7 题型专项、干扰项去重、cloze 词形、确定性、无词表/无音频降级、复习题（14 条）
  practice_repository_service_test.dart # Drift 落库 + 服务编排：会话/作答/错题/复习/目标/每日进度/统计（15 条）
  practice_audio_player_test.dart       # 音频片段 load/句尾自动暂停/stop/dispose 与缺文件降级（2 条）
  practice_widget_test.dart      # 7 题型交互各 ≥1 条 + 练习中心/目标调整/混合 10 题全流程/错题闭环/继续练习/今日复习/学习统计/课文练习 Tab（15 条）
```

## 本地命令

```bash
flutter pub get
dart run build_runner build      # 生成 drift / freezed / json_serializable 代码
flutter analyze                  # 0 issues
flutter test                     # 247 条（另 2 条手动/端到端默认跳过）
flutter build apk --debug        # 产出 build/app/outputs/flutter-apk/app-debug.apk
flutter build apk --release      # 发布回归（通用包）
flutter build apk --release --split-per-abi  # 按 ABI 分包，降低单包体积（arm64 约 60MB，含字体）
```

## 本机构建环境说明（已写入工程配置）

- **Gradle wrapper**：模板默认 `gradle-9.1.0-all`（services.gradle.org），本机该域名不可达。已改为 `https://mirrors.huaweicloud.com/gradle/gradle-9.6.0-bin.zip`（命中本机 `D:\Android\.gradle` 缓存；Gradle 9.6.0 + AGP 9.0.1 实测构建通过）。网络正常的环境可改回官方地址。
- **sqlite3 原生库（hooks）**：默认从 GitHub Releases 下载，本机 arm/arm64 下载失败。`pubspec.yaml` 的 `hooks.user_defines.sqlite3.url_pattern` 已指向 `gh-proxy.com` 镜像；以后有内部资源服务/可直连 GitHub 时替换或删除。
- **Kotlin 编译**：pub cache（C:）与工程（D:）跨盘会让 Kotlin 增量缓存报 `different roots`，`android/gradle.properties` 已设 `kotlin.incremental=false` 与 `kotlin.compiler.execution.strategy=in-process`。
- **Flutter CLI**：本机 `--version` 会联网拉 tags 卡约 90s，建议命令都加 `--no-version-check`。
- 已知数据事实：LRC 时间轴只对应**美音**；**英音是独立录音**（132 课更短、42 课 LRC 末句起点晚于英音结束），M5 对齐时需单独跑英音（详见计划 §2.4 D11）。M2 英音暂按 `ukDurationMs/durationMs` 近似缩放时间轴兜底（`PlaybackTimeline.scaled` 标记），M5 独立对齐后替换。
- M2 行为约定：听读 = 遮盖英文 + 自动连播整篇；点读 = 每句播完停住（最后一句同样停住）；单句循环优先级最高（每句播完重播本句）；整篇播完才触发整篇循环/自动续集/结束播放。
- M4 说明：练习中心默认混合 10 题（词义 4 + 填空 3 + 听音 2 + 排序 1），专项练习可出 7 类题型；作答落库 `practice_attempts`/`word_review`/`wrong_questions`/`practice_sessions`，活跃会话与结果单存 `app_settings`（`practice.session.<id>` / `practice.result.<id>` / `practice.goals`）。每日「完成课」来自 `study_progress.completed` 的今日记录。
- M3 词表说明：当前 `tools/dist` 词表由 SenseNova `sensenova-6.9-flash`（OpenAI 兼容接口，`tools/.env` 本地配置）生成：261 课 LLM 语境释义 + 15 课自动回退 offline 词典；重跑命令 `python ../tools/data_pipeline/run_word_pipeline.py --provider deepseek --concurrency 4` + `python ../tools/data_pipeline/run_pipeline.py --require-words`（缓存按课命中，只重跑未缓存课）。单词朗读依赖系统 TTS（Android 需安装 TTS 引擎/语音包）；TTS 不可用时仅提示，不再回退播放课文句子音频。

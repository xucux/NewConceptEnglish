# tools/models — 端侧模型分发包（ASR + 单词朗读 TTS）

App「我的 → 设置 → 模型中心」按**角色（role）**下载模型，模型不入主包。
角色：`realtime_align`（实时对齐 ASR）、`shadowing_score`（跟读评分 ASR）、`word_tts`（单词朗读 TTS）。

## 生成

```bash
# 依赖模型源目录（缓存于 tools/.cache/models/，不入库）：
#   streaming-zipformer-en/  → realtime_align（流式实时纠偏）
#   zipformer-en/            → shadowing_score（离线跟读评分）
#   kokoro-int8-multi-lang-v1_1/ → word_tts（Kokoro v1.1-zh int8 中英双语 TTS）
python tools/models/build_models.py
python tools/resource_server/serve.py    # /models/manifest.json 与 /models/<id>.zip
```

产物（`tools/dist/models/`）：
- `asr-stream-en-zipformer-int8.zip`（约 69.3 MB，role=realtime_align）
- `asr-offline-en-zipformer-int8.zip`（约 70.1 MB，role=shadowing_score）
- `tts-kokoro-int8-multi-lang-v1_1.zip`（约 299.3 MB（含 zh-matcha/ 中文专用 Matcha 模型），role=word_tts；`LICENSE.txt` 随包，Apache-2.0）
- `manifest.json`：`id / role / name / runtime / version / sizeBytes / sha256 / url / description / minFreeRamMb / files`；
  `word_tts` 条目额外带 `tts` 配置：`{family:"kokoro", model, voices, tokens, lexicons[], ruleFsts[], voiceIds:{us:0, uk:2, zh:3}, zhFamily/zhModel/zhVocoder/zhTokens/zhLexicons/zhRuleFsts/zhVoiceId}`

模型来源：
- 流式：`https://hf-mirror.com/csukuangfj/sherpa-onnx-streaming-zipformer-en-2023-06-26`（`chunk-16-left-128` int8 三件套 + tokens.txt）
- 离线：`https://hf-mirror.com/csukuangfj/sherpa-onnx-whisper-base.en` 同系列的 Zipformer：
  `https://hf-mirror.com/csukuangfj/sherpa-onnx-zipformer-en-2023-06-26`（encoder/decoder/joiner + tokens.txt）
- 单词朗读 TTS：`https://hf-mirror.com/csukuangfj/kokoro-int8-multi-lang-v1_1`
  （`model.int8.onnx` / `voices.bin` / `tokens.txt` / `lexicon-us-en.txt` / `lexicon-gb-en.txt` / `lexicon-zh.txt` /
  `date-zh.fst` / `number-zh.fst` / `phone-zh.fst` / `LICENSE`→`LICENSE.txt`；`dict/` 与 `espeak-ng-data/` 在 sherpa-onnx 2.0 已不需要，不入包）。
  说明：该模型为 Kokoro v1.1-zh（Apache-2.0，添加 100 位普通话说话人 + 3 个英文音色），24kHz 输出；
  `voices.bin` 顺序与上游 HF `voices/` 目录字典序一致：sid 0=`af_maple`（美音女）、2=`bf_vale`（英音女）、3=`zf_001`（普通话女）。
  `tools/.cache/models/kokoro-int8-multi-lang-v1_1/` 放置上述文件即可重建。

## 模型中心的 App 行为（lib/features/models/）

- `models/manifest.json` 与资源清单同源（`资源地址/manifest.json` → `资源地址/models/manifest.json`）；
- 下载：`dio` 流式 + `Range` 续传（`.zip.part` 保留可继续）→ 完成后校验 `sha256` → 解压到 `<appDocs>/nce_app/models/<id>/` → 写 `asr_models` 表并自动启用；
- 校验：解压后写 `.verified.json`（每个文件 size + sha256）；进入页面做快速校验（文件齐全 + size），「重新校验」做逐文件 sha256；缺失/size 不符/深度校验失败 → 状态 `corrupt` 并自动关闭启用；
- 管理：启用/停用、删除（释放空间）、版本更新（`installedVersion != manifest.version` 显示「有更新」+ 不强制升级）；
- 降级：无启用的 `shadowing_score` 模型 → 跟读页提示去模型中心、不开始录音；无 `realtime_align` 模型 → 跟读录制时静默降级为无实时高亮（评分不受影响）；无启用的 `word_tts` 模型（或离线合成失败）→ 单词朗读自动回退系统 TTS（`flutter_tts`），系统 TTS 也不可用时提示「去下载」跳转模型中心。
- `word_tts` 运行时（App）：`KokoroSynth` 在常驻后台 Isolate 中加载 `OfflineTts`（模型只加载一次，2 线程），朗读时先查 `tts_cache/<sha1>.wav` 缓存（单词 en 音色 + 180ms 静音 + 中文释义 zh 音色合并为 16-bit WAV），命中即播；`OfflineWordTtsEngine` 负责缓存与单条播放（新朗读自动停掉上一条），`JustAudioTtsPlayer` 用 `just_audio` 播放。安装模型时 `ModelsController` 把 manifest 的 `tts` 配置写入 `app_settings['model.ttsSpec.<id>']`，供朗读时构造引擎。


中文专用 Matcha 模型（可选，放到 `tools/.cache/models/matcha-zh-baker/`，文件：model.onnx / vocos-22khz-univ.onnx / tokens.txt / lexicon.txt / date.fst / number.fst / phone.fst）：
- 声学模型：https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/matcha-icefall-zh-baker.tar.bz2（解压后 model-steps-3.onnx 重命名为 model.onnx）
- vocoder：https://github.com/k2-fsa/sherpa-onnx/releases/download/vocoder-models/vocos-22khz-univ.onnx
- 数据集 BZNSYP 仅限非商业用途，商用前请确认授权

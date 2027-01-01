# tools/alignment — M5 构建期强制对齐（美音 / 英音独立）

对 276 课 **美音、英音分别独立强制对齐**，产出真实 `[startMs, endMs]`、词级时间戳、句间静音区间，替换 M2 时期英音按 `ukDurationMs/durationMs` 的近似缩放；对齐产物合入资源包 `pack.json`（`dataVersion=5`）。

## 目录

```
tools/alignment/
  ffmpeg_util.py         # ffmpeg 定位 + 解码 16k/mono/s16 wav（FFMPEG_BIN 可覆盖）
  textnorm.py            # 英文口播归一化（数字展开、缩写展开、去标点）
  asr.py                 # sherpa-onnx Zipformer 离线识别 + Silero VAD + token→词时间戳
  forced_align.py        # 核心：目标词 ↔ ASR 词编辑距离 DP + VAD 吸附 + 句边界/尾垫/非重叠保证
  run_alignment.py       # CLI：解码→VAD→识别（带缓存/并行）→对齐→报告/golden set/复核清单
  merge_alignment.py     # 合入 pack.json（apply_alignment_to_pack）+ 构建期校验（validate_pack_alignment）
  golden/golden_set.json # 20 课 golden set：声学 onset 参考 + 对齐句首 + 误差（可人工修正）
  review/low_confidence.json # 置信度 < 0.8 的低置信课复核清单
  tests/test_alignment.py    # 15 条纯 Python 单测（不依赖 sherpa/ffmpeg）
```

## 模型准备（不入库，缓存于 `tools/.cache/models/`）

```bash
# 1) Python 依赖（本机已装）
pip install sherpa-onnx numpy

# 2) 对齐用英文 Zipformer（约 71MB，hf-mirror 可下载）
#    https://hf-mirror.com/csukuangfj/sherpa-onnx-zipformer-en-2023-06-26
#    文件：encoder-epoch-99-avg-1.int8.onnx / decoder-epoch-99-avg-1.onnx /
#          joiner-epoch-99-avg-1.int8.onnx / tokens.txt
#    放到 tools/.cache/models/zipformer-en/
# 3) Silero VAD（约 0.6MB）
#    tools/.cache/models/silero_vad.onnx
```

> 为什么不用 Whisper 做构建期对齐：sherpa-onnx 2.0.4 的 Whisper decoder（int8 与 full）均报
> `enable_token_timestamps=true but the decoder model does not have cross-attention outputs`，
> 拿不到 token 时间戳；Zipformer transducer 原生输出 token 时间戳，且速度极快（20s 音频约 0.25s/8 线程）。
> 对齐只依赖「已知文本 + 词级时间戳」，识别错词由编辑距离 DP 吸收，因此对小模型足够鲁棒。

## 运行

```bash
# 全量（276 课 × 美/英 = 552 个音频，6 进程约 15 分钟；ASR 原始结果缓存，二次跑仅十余秒）
python tools/alignment/run_alignment.py --workers 6 --threads 2

# 试跑 / 重跑部分
python tools/alignment/run_alignment.py --books 1 --limit 3 --force
python tools/alignment/run_alignment.py --voices uk          # 只重跑英音

# 只重算 golden set 与报告（改过 golden_set.json 的 referenceStartMs 后）
python tools/alignment/run_alignment.py --report-only
```

产物：
- `tools/alignment/out/NCE{1..4}.json`：每课每口音 `{sentences, words, silences, confidence, stats, warnings}`；
- `tools/dist/reports/alignment-report.json`：验收指标 + 逐项 PASS/FAIL；
- `tools/alignment/golden/golden_set.json`：4 册各 5 课共 20 课，句首参考由音频 10ms 帧能量 onset 自动标注（独立于 ASR 对齐），可人工修正后 `--report-only` 重算；
- `tools/alignment/review/low_confidence.json`。

## 合入资源包

```bash
python tools/data_pipeline/run_pipeline.py --require-words --require-alignment --keep-staging
```

- `pack.json` 每课新增 `alignment.us / alignment.uk`（`sentences[] / words[] / silences[] / confidence`），
  并把美音对齐写入 `sentences[].startMs/endMs/alignConf`、英音独立写入 `sentences[].ukStartMs/ukEndMs`，
  原 LRC 时间保留在 `lrcStartMs/lrcEndMs`；`dataVersion` 升级为 5。
- 校验新增每册 5 项（双语齐全 / 边界单调不重叠 / 英音末句不越界 / 词在句内 / 英音非复用美音），共 64 项全过。

## 当前实测（2026-12-29）

- 对齐覆盖率 **552/552（美 276/276 + 英 276/276 独立对齐）**，无英音复用美音；
- 置信度 ≥ 0.85 的课 **99.3%**（548/552；均值 0.965）；低置信课见 review 清单；
- 句尾越界/重叠违例 **0**；英音末句起点超过 `ukDurationMs` **0**；
- golden set（20 课、608 个有清晰声学起点的句子）：句首误差 **P50 24ms / P95 71.3ms**（美 P50 24/P95 78.1，英 P50 22/P95 52.0）；
- 与旧 LRC 对比：LRC 中位偏移的绝对值中位数 52ms；2 课因偏移/离散度大标 `lrcUnreliable`（第 3 课等）。

## 算法要点

1. **解码**：`ffmpeg -ac 1 -ar 16000 -acodec pcm_s16le`；
2. **VAD**：Silero VAD（阈值 0.5，最小静音 0.2s，`window_size=512`）→ 语音段；
3. **识别**：按语音段每 ≤28s 分块（前后 0.25s pad）喂 Zipformer，token 时间戳合并成词；
4. **DP 对齐**：目标词（数字/缩写归一）↔ ASR 词全局编辑距离（匹配 0 / 替换 1 / 删除 1 / 插入 1），
   回溯得到锚点；连续漏词区间按字符权重在相邻锚点间线性插值；
5. **VAD 吸附**：句首/句尾与语音段边界相差 ≤520ms 时吸附到真实发声边界（解决 ASR token 时间戳在停顿后提前 ~300–400ms 的系统问题）；
6. **句边界**：句尾默认末词后 +120ms 尾垫（不超过下一句起点）；强制 `end[i] <= start[i+1]`（不重叠）并最终单调化；零词句保持 1–200ms 合法区间；
7. **置信度**：`0.7 × (匹配词 + 0.5×替换词)/目标词数 + 0.3 × 单调性合规率`。

"""sherpa-onnx 离线识别封装（英文对齐用 transducer；Silero VAD 分段）。

为什么用 Zipformer transducer 而不是 Whisper 做对齐：
- transducer 原生输出 token 级时间戳（不需要 decoder 的 cross-attention），
  sherpa-onnx 2.0.4 上 Whisper int8/full decoder 均报 “does not have cross-attention outputs”；
- 速度极快（20s 音频 ≈ 0.25s / 8 线程），276 课 × 美英双口音可全量跑完。

- 识别：按 VAD 语音段分组切块（≤ 28s），每块识别后取 token 时间戳并合并成词级
  ``{word, startMs, endMs}``（已做文本归一化）。
- VAD：返回语音段 ``[{startMs, endMs}]``（sherpa-onnx SileroVad）。
- 产物只用于「已知文本的强制对齐」，识别文本错词由编辑距离 DP 吸收。

依赖：``pip install sherpa-onnx numpy``；模型缓存于 ``tools/.cache/models/``（见 README）。
"""

from __future__ import annotations

import array
import sys
import wave
from pathlib import Path

from textnorm import normalize_words

CHUNK_TARGET_SEC = 24.0
MAX_CHUNK_SEC = 28.0
CHUNK_PAD_SEC = 0.25
SAMPLE_RATE = 16000
WINDOW_SIZE = 512


def _read_wav_samples(wav_path: str | Path) -> tuple[list[float], int]:
    """读取 16k 单声道 16-bit wav，返回 (float 样本列表, 采样点数)。"""
    with wave.open(str(wav_path), "rb") as wf:
        if wf.getnchannels() != 1 or wf.getsampwidth() != 2 or wf.getframerate() != SAMPLE_RATE:
            raise ValueError(f"wav 需为 16k/mono/s16：{wav_path}")
        n = wf.getnframes()
        raw = wf.readframes(n)
    arr = array.array("h")
    arr.frombytes(raw)
    if sys.byteorder == "big":
        arr.byteswap()
    scale = 1.0 / 32768.0
    return [x * scale for x in arr], n


def run_vad(vad_model_path: str | Path, samples: list[float], *, sample_rate: int = SAMPLE_RATE) -> list[dict]:
    """Silero VAD → 语音段 [{startMs, endMs}]。"""
    import sherpa_onnx

    config = sherpa_onnx.VadModelConfig()
    config.silero_vad.model = str(vad_model_path)
    config.silero_vad.threshold = 0.5
    config.silero_vad.min_silence_duration = 0.20
    config.silero_vad.min_speech_duration = 0.12
    config.silero_vad.max_speech_duration = 20.0
    config.silero_vad.window_size = WINDOW_SIZE
    config.sample_rate = sample_rate
    config.num_threads = 1
    config.debug = False
    vad = sherpa_onnx.VoiceActivityDetector(config, buffer_size_in_seconds=120)
    segments: list[dict] = []

    def drain() -> None:
        while not vad.empty():
            seg = vad.front
            start = float(seg.start) / sample_rate
            length = len(seg.samples) / sample_rate
            vad.pop()
            if length > 0:
                segments.append(
                    {
                        "startMs": int(round(start * 1000)),
                        "endMs": int(round((start + length) * 1000)),
                    }
                )

    window = max(1, int(config.silero_vad.window_size))
    i = 0
    n = len(samples)
    while i < n:
        chunk = samples[i : i + window]
        if len(chunk) < window:
            chunk = chunk + [0.0] * (window - len(chunk))
        vad.accept_waveform(chunk)
        drain()
        i += window
    vad.flush()
    drain()
    segments.sort(key=lambda s: s["startMs"])
    return segments


def group_speech_chunks(speech: list[dict], duration_ms: int) -> list[dict]:
    """把相邻语音段按目标时长分组成识别块（带前后 pad）。"""
    if not speech:
        return [{"startMs": 0, "endMs": duration_ms}]
    chunks: list[dict] = []
    cur: list[int] | None = None
    pad_ms = int(CHUNK_PAD_SEC * 1000)
    for seg in speech:
        st = max(0, seg["startMs"] - pad_ms)
        en = min(duration_ms, seg["endMs"] + pad_ms)
        if cur is None:
            cur = [st, en]
        elif en - cur[0] > int(MAX_CHUNK_SEC * 1000):
            chunks.append({"startMs": cur[0], "endMs": cur[1]})
            cur = [st, en]
        else:
            cur[1] = max(cur[1], en)
        if cur is not None and cur[1] - cur[0] >= int(CHUNK_TARGET_SEC * 1000):
            chunks.append({"startMs": cur[0], "endMs": cur[1]})
            cur = None
    if cur is not None:
        chunks.append({"startMs": cur[0], "endMs": cur[1]})
    return [c for c in chunks if c["endMs"] > c["startMs"]]


def tokens_to_words(
    tokens: list[str],
    timestamps: list[float] | None,
    *,
    offset_ms: int = 0,
    chunk_ms: int = 0,
) -> list[dict]:
    """把 token 序列 + 时间戳（秒，相对块起点）合并为归一化词序列 [{word, startMs, endMs}]。"""
    if not tokens:
        return []
    raw_words: list[dict] = []
    cur_text = ""
    cur_start: float | None = None
    last_ts: float | None = None

    def flush() -> None:
        nonlocal cur_text, cur_start, last_ts
        if cur_text.strip():
            ws = normalize_words(cur_text)
            if ws:
                raw_words.append({"word": " ".join(ws), "start": cur_start, "last_ts": last_ts})
        cur_text = ""
        cur_start = None
        last_ts = None

    for i, tok in enumerate(tokens):
        if not tok:
            continue
        ts = None
        if timestamps is not None and i < len(timestamps):
            ts = float(timestamps[i])
        starts_new = tok.startswith(" ") or tok.startswith("▁") or not cur_text
        if starts_new:
            flush()
            cur_start = ts
        elif cur_start is None:
            cur_start = ts
        cur_text += tok
        if ts is not None:
            last_ts = ts
    flush()

    out: list[dict] = []
    for i, w in enumerate(raw_words):
        st = w["start"] if w["start"] is not None else 0.0
        nxt = raw_words[i + 1]["start"] if i + 1 < len(raw_words) else None
        if nxt is not None and nxt > st:
            en = nxt
        else:
            last = w["last_ts"] if w["last_ts"] is not None else st
            est = max(0.20, min(0.6, 0.12 + 0.08 * len(w["word"])))
            en = max(last, st) + est
            if chunk_ms > 0:
                en = min(en, chunk_ms / 1000.0)
            if en <= st:
                en = st + 0.15
        out.append(
            {
                "word": w["word"],
                "startMs": int(round(offset_ms + st * 1000)),
                "endMs": int(round(offset_ms + en * 1000)),
            }
        )
    return out


class ZipformerAsr:
    """sherpa-onnx Zipformer transducer 离线识别（英文），带 token 时间戳。"""

    def __init__(
        self,
        model_dir: str | Path,
        *,
        num_threads: int = 4,
        vad_model_path: str | Path | None = None,
    ):
        import sherpa_onnx

        self.model_dir = Path(model_dir)
        self.vad_model_path = Path(vad_model_path) if vad_model_path else None
        enc, dec, joiner, tokens = self._find_files()
        self.recognizer = sherpa_onnx.OfflineRecognizer.from_transducer(
            encoder=str(enc),
            decoder=str(dec),
            joiner=str(joiner),
            tokens=str(tokens),
            num_threads=max(1, num_threads),
            sample_rate=SAMPLE_RATE,
            feature_dim=80,
            decoding_method="greedy_search",
            max_active_paths=4,
            debug=False,
        )
        self.model_name = self.model_dir.name

    def _find_files(self) -> tuple[Path, Path, Path, Path]:
        d = self.model_dir

        def pick(pattern: str) -> Path | None:
            files = sorted(d.glob(pattern))
            return files[0] if files else None

        enc = pick("*encoder*.int8.onnx") or pick("*encoder*.onnx")
        dec = pick("*decoder*.int8.onnx") or pick("*decoder*.onnx")
        joiner = pick("*joiner*.int8.onnx") or pick("*joiner*.onnx")
        tokens = pick("*tokens.txt")
        if not (enc and dec and joiner and tokens):
            raise FileNotFoundError(f"模型目录缺少 Zipformer 文件（encoder/decoder/joiner/tokens）：{d}")
        return enc, dec, joiner, tokens

    def recognize_samples(
        self,
        samples: list[float],
        *,
        offset_ms: int = 0,
        chunk_ms: int = 0,
    ) -> dict:
        stream = self.recognizer.create_stream()
        stream.accept_waveform(SAMPLE_RATE, samples)
        self.recognizer.decode_stream(stream)
        r = stream.result
        tokens = list(getattr(r, "tokens", []) or [])
        timestamps = getattr(r, "timestamps", None)
        ts_list = [float(x) for x in timestamps] if timestamps is not None else None
        words = tokens_to_words(tokens, ts_list, offset_ms=offset_ms, chunk_ms=chunk_ms)
        return {"text": str(getattr(r, "text", "") or ""), "words": words}

    def transcribe_wav(self, wav_path: str | Path) -> dict:
        """识别整课 wav：VAD 分段 → 分块识别 → 拼接词序列。返回 {words, text, speech, durationMs}。"""
        samples, n = _read_wav_samples(wav_path)
        duration_ms = int(round(n * 1000.0 / SAMPLE_RATE))
        speech: list[dict] = []
        if self.vad_model_path and self.vad_model_path.is_file():
            speech = run_vad(self.vad_model_path, samples)
        chunks = group_speech_chunks(speech, duration_ms)
        all_words: list[dict] = []
        texts: list[str] = []
        for c in chunks:
            s0 = int(c["startMs"] * SAMPLE_RATE / 1000)
            s1 = int(c["endMs"] * SAMPLE_RATE / 1000)
            chunk_samples = samples[s0:s1]
            if len(chunk_samples) < 1600:  # < 100ms 跳过
                continue
            res = self.recognize_samples(
                chunk_samples,
                offset_ms=c["startMs"],
                chunk_ms=c["endMs"] - c["startMs"],
            )
            all_words.extend(res["words"])
            if res["text"].strip():
                texts.append(res["text"].strip())
        all_words.sort(key=lambda w: (w["startMs"], w["endMs"]))
        fixed: list[dict] = []
        last_start = -1
        for w in all_words:
            st = max(w["startMs"], last_start)
            en = max(w["endMs"], st + 1)
            fixed.append({"word": w["word"], "startMs": st, "endMs": en})
            last_start = st
        return {
            "words": fixed,
            "text": " ".join(texts),
            "speech": speech,
            "durationMs": duration_ms,
        }


# 向后兼容别名（旧脚本可能引用 WhisperAsr）
WhisperAsr = ZipformerAsr

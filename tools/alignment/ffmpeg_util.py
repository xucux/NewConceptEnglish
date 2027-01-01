"""ffmpeg 定位与 16k 单声道 PCM 解码（M5 构建期对齐）。

优先顺序：环境变量 ``FFMPEG_BIN`` → PATH 中的 ``ffmpeg`` → 常见安装位置。
"""

from __future__ import annotations

import os
import shutil
import subprocess
import wave
from pathlib import Path

SAMPLE_RATE = 16000

_CANDIDATES = (
    r"D:\ProjectPython\gif_cicun\ffmpeg.exe",
    r"D:\ProjectPython\gif_cicun\dist\ffmpeg.exe",
    r"C:\ffmpeg\bin\ffmpeg.exe",
    "/usr/bin/ffmpeg",
    "/usr/local/bin/ffmpeg",
)


class FfmpegNotFound(RuntimeError):
    pass


def find_ffmpeg() -> str:
    env = os.environ.get("FFMPEG_BIN")
    if env and Path(env).is_file():
        return env
    which = shutil.which("ffmpeg")
    if which:
        return which
    for cand in _CANDIDATES:
        if Path(cand).is_file():
            return cand
    raise FfmpegNotFound(
        "未找到 ffmpeg：请安装 ffmpeg 并加入 PATH，或设置环境变量 FFMPEG_BIN 指向 ffmpeg 可执行文件"
    )


def decode_to_wav(mp3_path: str | Path, wav_path: str | Path, *, timeout: int = 180) -> Path:
    """把 mp3 解码为 16kHz / 单声道 / 16-bit PCM 的 wav。"""
    mp3_path = Path(mp3_path)
    wav_path = Path(wav_path)
    wav_path.parent.mkdir(parents=True, exist_ok=True)
    ffmpeg = find_ffmpeg()
    cmd = [
        ffmpeg,
        "-hide_banner",
        "-loglevel",
        "error",
        "-y",
        "-i",
        str(mp3_path),
        "-vn",
        "-ac",
        "1",
        "-ar",
        str(SAMPLE_RATE),
        "-acodec",
        "pcm_s16le",
        str(wav_path),
    ]
    proc = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)
    if proc.returncode != 0 or not wav_path.is_file() or wav_path.stat().st_size <= 44:
        raise RuntimeError(f"ffmpeg 解码失败：{mp3_path}（{proc.stderr.strip()[:400]}）")
    return wav_path


def read_wav_mono(wav_path: str | Path) -> tuple[list[float], float]:
    """读取 16k 单声道 16-bit wav → ([-1, 1] 的 float 样本, 时长秒)。不依赖 numpy。"""
    import array

    with wave.open(str(wav_path), "rb") as wf:
        if wf.getnchannels() != 1 or wf.getsampwidth() != 2 or wf.getframerate() != SAMPLE_RATE:
            raise ValueError(f"wav 格式不符合 16k/mono/s16：{wav_path}")
        n = wf.getnframes()
        raw = wf.readframes(n)
    samples = array.array("h")
    samples.frombytes(raw)
    if os.sys.byteorder == "big":
        samples.byteswap()
    scale = 1.0 / 32768.0
    return [s * scale for s in samples], n / float(SAMPLE_RATE)


def wav_duration_ms(wav_path: str | Path) -> int:
    with wave.open(str(wav_path), "rb") as wf:
        return int(round(wf.getnframes() * 1000.0 / wf.getframerate()))

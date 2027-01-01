"""纯标准库 MP3 时长估算（不依赖 ffprobe / mutagen）。

- 有 Xing/Info 头时用帧数计算（VBR 也准）；
- 否则按首帧码率 × 音频字节数做 CBR 估算。

用途（流水线侧）：
1. 校验每课末句 endMs 不超过音频时长；
2. 为末句生成一个不超过音频时长、后续可被 M5 强制对齐覆盖的 endMs。
"""

from __future__ import annotations

import os

_BITRATE_V1_L3 = (0, 32, 40, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320)
_BITRATE_V2_L3 = (0, 8, 16, 24, 32, 40, 48, 56, 64, 80, 96, 112, 128, 144, 160)
_SAMPLERATE = {
    3: (44100, 48000, 32000),  # MPEG1
    2: (22050, 24000, 16000),  # MPEG2
    0: (11025, 12000, 8000),  # MPEG2.5
}


def _id3v2_size(head: bytes) -> int:
    if len(head) < 10 or head[:3] != b"ID3":
        return 0
    size = (
        ((head[6] & 0x7F) << 21)
        | ((head[7] & 0x7F) << 14)
        | ((head[8] & 0x7F) << 7)
        | (head[9] & 0x7F)
    )
    return 10 + size + (10 if head[5] & 0x10 else 0)


def _find_frame(data: bytes) -> int:
    pos = 0
    limit = len(data) - 4
    while pos <= limit:
        if data[pos] == 0xFF and (data[pos + 1] & 0xE0) == 0xE0:
            version_bits = (data[pos + 1] >> 3) & 0x3
            layer_bits = (data[pos + 1] >> 1) & 0x3
            bitrate_idx = (data[pos + 2] >> 4) & 0xF
            samplerate_idx = (data[pos + 2] >> 2) & 0x3
            if (
                version_bits in (0, 2, 3)
                and layer_bits == 1  # Layer III
                and 0 < bitrate_idx < 15
                and samplerate_idx < 3
            ):
                return pos
        pos += 1
    return -1


def mp3_duration_ms(path: str | os.PathLike) -> int:
    size = os.path.getsize(path)
    if size < 4:
        return 0
    with open(path, "rb") as f:
        head = f.read(10)
        offset = min(_id3v2_size(head), max(size - 4, 0))
        f.seek(offset)
        data = f.read(min(size - offset, 16 * 1024))

    pos = _find_frame(data)
    if pos < 0:
        return 0

    version_bits = (data[pos + 1] >> 3) & 0x3
    bitrate_idx = (data[pos + 2] >> 4) & 0xF
    samplerate_idx = (data[pos + 2] >> 2) & 0x3
    channel_mode = (data[pos + 3] >> 6) & 0x3

    kbps = (_BITRATE_V1_L3 if version_bits == 3 else _BITRATE_V2_L3)[bitrate_idx]
    bitrate = kbps * 1000
    samplerate = _SAMPLERATE[version_bits][samplerate_idx]
    samples_per_frame = 1152 if version_bits == 3 else 576

    # Xing/Info 位于首帧 side information 之后
    if version_bits == 3:
        side_info = 17 if channel_mode == 3 else 32
    else:
        side_info = 9 if channel_mode == 3 else 17
    tag_pos = pos + 4 + side_info
    tag = data[tag_pos : tag_pos + 4]
    if tag in (b"Xing", b"Info") and tag_pos + 12 <= len(data):
        flags = int.from_bytes(data[tag_pos + 4 : tag_pos + 8], "big")
        if flags & 0x1:
            frames = int.from_bytes(data[tag_pos + 8 : tag_pos + 12], "big")
            if frames > 0:
                return int(round(frames * samples_per_frame * 1000 / samplerate))

    audio_bytes = max(size - offset - pos, 0)
    return int(round(audio_bytes * 8 * 1000 / bitrate))

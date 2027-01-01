#!/usr/bin/env python
"""生成 4 册随包封面（tools/data_pipeline/assets/covers/NCE{1..4}.jpg）。

这是可选的维护脚本（产物已随仓库提交）：仅在需要调整封面样式时运行。
依赖 Pillow（`pip install pillow`）；字体复用 App 内置的阿里巴巴普惠体 / 思源黑体。

    python tools/data_pipeline/generate_covers.py
"""

from __future__ import annotations

import argparse
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
FONT_DIR = ROOT / "flutter_nce_app" / "assets" / "fonts"

BOOKS = [
    (1, "英语初阶", "First Things First", (30, 64, 175), (37, 99, 235), (14, 165, 233)),
    (2, "实践与进步", "Practice and Progress", (6, 95, 70), (13, 148, 136), (52, 211, 153)),
    (3, "培养技能", "Developing Skills", (146, 64, 14), (217, 119, 6), (251, 191, 36)),
    (4, "流利英语", "Fluency in English", (136, 19, 55), (190, 24, 93), (251, 113, 133)),
]
W, H = 600, 800


def _lerp(a: tuple[int, int, int], b: tuple[int, int, int], t: float) -> tuple[int, int, int]:
    return tuple(int(round(a[i] + (b[i] - a[i]) * t)) for i in range(3))


def _gradient(w: int, h: int, c0, c1, c2) -> Image.Image:
    img = Image.new("RGB", (w, h))
    px = img.load()
    for y in range(h):
        for x in range(w):
            t = (x / w) * 0.4 + (y / h) * 0.6
            if t < 0.55:
                c = _lerp(c0, c1, t / 0.55)
            else:
                c = _lerp(c1, c2, (t - 0.55) / 0.45)
            px[x, y] = c
    return img


def draw_cover(out_dir: Path, num: int, cn_sub: str, en_sub: str, c0, c1, c2) -> Path:
    f_bold = str(FONT_DIR / "AlibabaPuHuiTi-Bold.ttf")
    f_reg = str(FONT_DIR / "AlibabaPuHuiTi-Regular.ttf")
    f_en = str(FONT_DIR / "NotoSansSC-Bold.ttf")

    base = _gradient(W, H, c0, c1, c2).convert("RGBA")
    fg = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(fg)

    # 装饰：柔和圆 + 圆环
    d.ellipse((320, -170, 860, 370), fill=(255, 255, 255, 26))
    d.ellipse((-220, 560, 320, 1100), fill=(255, 255, 255, 20))
    d.ellipse((430, 470, 740, 780), outline=(255, 255, 255, 48), width=3)
    # 书脊
    d.rectangle((0, 0, 22, H), fill=(0, 0, 0, 50))
    d.rectangle((22, 0, 26, H), fill=(255, 255, 255, 70))

    # 大号册数水印
    d.text((322, 300), str(num), font=ImageFont.truetype(f_bold, 470), fill=(255, 255, 255, 34))

    # 顶部英文标识
    d.text(
        (64, 64),
        "NEW CONCEPT ENGLISH",
        font=ImageFont.truetype(f_en, 25),
        fill=(255, 255, 255, 232),
    )
    d.rounded_rectangle((64, 104, 164, 110), radius=3, fill=(255, 255, 255, 235))

    # 主标题 + 册次圆章
    f_title = ImageFont.truetype(f_bold, 92)
    d.text((60, 160), "新概念", font=f_title, fill=(255, 255, 255, 255))
    d.text((60, 266), "英语", font=f_title, fill=(255, 255, 255, 255))
    f_badge = ImageFont.truetype(f_en, 34)
    label = f"第{num}册"
    tw = d.textlength(label, font=f_badge)
    bx0, bx1 = 268, 268 + tw + 44
    d.rounded_rectangle(
        (bx0, 292, bx1, 362),
        radius=24,
        fill=(255, 255, 255, 38),
        outline=(255, 255, 255, 210),
        width=3,
    )
    d.text((bx0 + 22, 302), label, font=f_badge, fill=(255, 255, 255, 255))

    # 副标题
    d.text((64, 470), cn_sub, font=ImageFont.truetype(f_bold, 46), fill=(255, 255, 255, 245))
    d.text((66, 536), en_sub, font=ImageFont.truetype(f_en, 26), fill=(255, 255, 255, 214))

    # 底部信息 + 音频波纹
    d.line((64, 682, 536, 682), fill=(255, 255, 255, 105), width=2)
    d.text((64, 704), f"NCE {num}  ·  离线学习版", font=ImageFont.truetype(f_reg, 25), fill=(255, 255, 255, 220))
    for i, hgt in enumerate([14, 26, 40, 28, 18, 32, 22]):
        x = 452 + i * 13
        d.rounded_rectangle(
            (x, 726 - hgt // 2, x + 7, 726 + hgt // 2),
            radius=3,
            fill=(255, 255, 255, 200),
        )

    img = Image.alpha_composite(base, fg).convert("RGB")
    out_dir.mkdir(parents=True, exist_ok=True)
    out = out_dir / f"NCE{num}.jpg"
    img.save(out, "JPEG", quality=88, optimize=True)
    return out


def main() -> int:
    parser = argparse.ArgumentParser(description="生成随包课程封面")
    parser.add_argument("--out", default=str(HERE / "assets" / "covers"))
    args = parser.parse_args()
    for b in BOOKS:
        out = draw_cover(Path(args.out), *b)
        print(f"{out.name}: {out.stat().st_size} bytes")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

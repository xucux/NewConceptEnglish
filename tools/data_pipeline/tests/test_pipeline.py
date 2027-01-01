"""数据管线单测（标准库 unittest，无需安装依赖）。

运行：python -m unittest discover -s tools/data_pipeline/tests -v
"""

from __future__ import annotations

import json
import sys
import tempfile
import unittest
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools" / "data_pipeline"))

from pipeline import lrc, mp3, normalize, package  # noqa: E402


class LrcTest(unittest.TestCase):
    SAMPLE = """[ti:An Exciting Trip]
[ar:MP3]
[00:09.85]Why is Tim finding this trip exciting?|\u4e3a\u4ec0\u4e48\u8fd9\u6b21\u65c5\u884c\u5982\u6b64\u4ee4\u4eba\u5174\u594b\u5462\uff1f
[00:15.95]I have just received a letter.|1
[00:28.72]He is working for a big firm and he has already visited|2
[00:33.45]a great number of different places in Australia.|
[00:37.61]The end.|\u7ed3\u675f\u3002
"""

    def test_parse_and_fold_wrap_lines(self):
        doc = lrc.parse_lrc(self.SAMPLE)
        self.assertEqual(doc.title, "An Exciting Trip")
        self.assertEqual(len(doc.lines), 5)

        raw = lrc.lines_to_raw_sentences(doc.lines)
        self.assertEqual(len(raw), 4)
        self.assertEqual(
            raw[2]["en"],
            "He is working for a big firm and he has already visited "
            "a great number of different places in Australia.",
        )
        self.assertEqual(raw[2]["cn"], "2")
        self.assertEqual(raw[2]["startMs"], 28720)
        self.assertEqual(raw[2]["endMs"], 37610)
        self.assertIsNone(raw[-1]["endMs"])


class NormalizeTest(unittest.TestCase):
    def test_keys(self):
        self.assertEqual(normalize.normalize_key("001&002"), "1&2")
        self.assertEqual(normalize.normalize_key("01"), "1")
        self.assertEqual(normalize.leading_key("001&002_Excuse Me.mp3"), "1&2")
        self.assertEqual(normalize.leading_key("04_An Exciting Trip.mp3"), "4")
        self.assertEqual(normalize.leading_key("01\uFF0dA Private Conversation.MP3"), "1")

    def test_clean_sentences_merges_fragment(self):
        raw = [
            {"en": "This is Nicola Grey", "cn": "\u8fd9\u4f4d\u662f\u7ea6\u7ff0\u3002", "startMs": 1000, "endMs": 2000},
            {"en": "and this is Claire Taylor.", "cn": "\u8fd9\u4f4d\u662f\u514b\u83b1\u5c14\u3002", "startMs": 2000, "endMs": 3000},
            {"en": "Yes?", "cn": "\u4ec0\u4e48\u4e8b\uff1f", "startMs": 3000, "endMs": 4000},
            # \u524d\u53e5\u5df2\u4ee5\u95ee\u53f7\u7ed3\u675f\uff1a\u4e0d\u5e94\u5408\u5e76
            {"en": "and it is fine.", "cn": "\u800c\u4e14\u5f88\u597d\u3002", "startMs": 4000, "endMs": 5000},
        ]
        out, merges = normalize.clean_sentences(raw)
        self.assertEqual(len(out), 3)
        self.assertEqual(len(merges), 1)
        self.assertEqual(out[0]["en"], "This is Nicola Grey and this is Claire Taylor.")
        self.assertEqual(out[0]["cn"], "\u8fd9\u4f4d\u662f\u7ea6\u7ff0\u3002\u8fd9\u4f4d\u662f\u514b\u83b1\u5c14\u3002")
        self.assertEqual(out[0]["startMs"], 1000)
        self.assertEqual(out[0]["endMs"], 3000)
        self.assertEqual(out[2]["en"], "and it is fine.")

    def test_clean_sentences_dedupes_cn(self):
        raw = [
            {"en": "There are some clouds", "cn": "\u5929\u7a7a\u4e2d\u6709\u4e9b\u4e91\uff0c", "startMs": 100, "endMs": 200},
            {"en": "but the sun is shining.", "cn": "\u5929\u7a7a\u4e2d\u6709\u4e9b\u4e91\uff0c", "startMs": 200, "endMs": 300},
        ]
        out, _ = normalize.clean_sentences(raw)
        self.assertEqual(len(out), 1)
        self.assertEqual(out[0]["cn"], "\u5929\u7a7a\u4e2d\u6709\u4e9b\u4e91\uff0c")

    def test_finalize_lesson_timing_and_kind(self):
        cleaned = [
            {"en": "Lesson 1", "cn": "\u7b2c1\u8bfe", "startMs": 610, "endMs": 2710, "lrcStartMs": 610, "lrcEndMs": 2710},
            {"en": "Excuse me!", "cn": "\u6253\u6270\u4e00\u4e0b\uff01", "startMs": 2710, "endMs": None, "lrcStartMs": 2710, "lrcEndMs": None},
        ]
        lesson = normalize.finalize_lesson(
            lesson_id=1,
            title="Excuse Me!",
            index_text="1&2",
            cleaned=cleaned,
            duration_ms=5000,
            uk_duration_ms=4500,
            us_rel="audio/us/l001.mp3",
            uk_rel="audio/uk/l001.mp3",
        )
        self.assertEqual(lesson["displayNo"], "1-2")
        self.assertEqual(lesson["sentences"][0]["kind"], "title")
        self.assertEqual(lesson["sentences"][1]["kind"], "sentence")
        last = lesson["sentences"][-1]
        self.assertIsNotNone(last["endMs"])
        self.assertGreater(last["endMs"], last["startMs"])
        self.assertLessEqual(last["endMs"], 5000)
        self.assertIsNone(last["lrcEndMs"])
        self.assertEqual(lesson["durationMs"], 5000)
        self.assertEqual(lesson["ukDurationMs"], 4500)

    def test_finalize_lesson_clamps_to_duration(self):
        cleaned = [
            {"en": "A very very very long sentence that goes on and on and on.", "cn": "x", "startMs": 9000, "endMs": None, "lrcStartMs": 9000, "lrcEndMs": None},
        ]
        lesson = normalize.finalize_lesson(
            lesson_id=2, title="T", index_text="2", cleaned=cleaned,
            duration_ms=9500, uk_duration_ms=9000,
            us_rel="audio/us/l002.mp3", uk_rel="audio/uk/l002.mp3",
        )
        end = lesson["sentences"][0]["endMs"]
        self.assertGreater(end, 9000)
        self.assertLessEqual(end, 9500)


class Mp3Test(unittest.TestCase):
    def test_duration_cbr_estimate(self):
        # MPEG1 Layer III, 128kbps, 44.1kHz, mono；无 ID3 → 4170 字节 ≈ 260ms
        frame = bytes([0xFF, 0xFB, 0x90, 0xC0]) + b"\x00" * (4170 - 4)
        with tempfile.TemporaryDirectory() as d:
            p = Path(d) / "sample.mp3"
            p.write_bytes(frame)
            dur = mp3.mp3_duration_ms(p)
        self.assertAlmostEqual(dur, 260, delta=3)

    def test_skips_large_id3v2(self):
        id3_size = 200_000
        syncsafe = bytes([
            (id3_size >> 21) & 0x7F,
            (id3_size >> 14) & 0x7F,
            (id3_size >> 7) & 0x7F,
            id3_size & 0x7F,
        ])
        tag = b"ID3\x03\x00\x00" + syncsafe + b"\x00" * id3_size
        frame = bytes([0xFF, 0xFB, 0x90, 0xC0]) + b"\x00" * (4170 - 4)
        with tempfile.TemporaryDirectory() as d:
            p = Path(d) / "tagged.mp3"
            p.write_bytes(tag + frame)
            dur = mp3.mp3_duration_ms(p)
        self.assertAlmostEqual(dur, 260, delta=3)


if __name__ == "__main__":
    unittest.main()

class PackageCoverTest(unittest.TestCase):
    def test_stage_and_zip_bundle_cover_file(self):
        with tempfile.TemporaryDirectory() as td:
            root = Path(td)
            dist = root / "dist"
            us = root / "us.mp3"
            us.write_bytes(b"x" * 100)
            cover = root / "NCE1.jpg"
            cover.write_bytes(b"\xff\xd8" + b"0" * 2000)
            pack = {
                "schemaVersion": 3,
                "dataVersion": 6,
                "packKey": "NCE1",
                "bookId": 1,
                "name": "新概念英语第1册",
                "subtitle": "英语初阶",
                "totalLessons": 1,
                "coverFile": "cover.jpg",
                "voices": ["us"],
                "lessons": [
                    {"id": 1, "usAudio": "audio/us/l001.mp3", "ukAudio": None}
                ],
            }
            staging = package.stage_pack(
                dist, pack, {1: {"us": us}}, cover_src=cover
            )
            self.assertTrue((staging / "cover.jpg").is_file())
            metas = package.zip_pack(dist, pack, staging, ["full"])
            self.assertEqual(metas["full"]["entries"], 3)  # pack.json + cover + 1 音频
            with zipfile.ZipFile(dist / "packs" / "NCE1.zip") as zf:
                names = zf.namelist()
                self.assertIn("NCE1/cover.jpg", names)
                inner = json.loads(zf.read("NCE1/pack.json").decode("utf-8"))
                self.assertEqual(inner.get("coverFile"), "cover.jpg")

            # 缺少封面资源时必须失败，避免产出无封面包
            with self.assertRaises(FileNotFoundError):
                package.stage_pack(dist, pack, {1: {"us": us}}, cover_src=None)

    def test_pack_without_cover_file_still_supported(self):
        with tempfile.TemporaryDirectory() as td:
            root = Path(td)
            dist = root / "dist"
            us = root / "us.mp3"
            us.write_bytes(b"x" * 100)
            pack = {
                "packKey": "NCE1",
                "bookId": 1,
                "voices": ["us"],
                "lessons": [
                    {"id": 1, "usAudio": "audio/us/l001.mp3", "ukAudio": None}
                ],
            }
            staging = package.stage_pack(dist, pack, {1: {"us": us}})
            self.assertFalse((staging / "cover.jpg").exists())
            metas = package.zip_pack(dist, pack, staging, ["full"])
            self.assertEqual(metas["full"]["entries"], 2)

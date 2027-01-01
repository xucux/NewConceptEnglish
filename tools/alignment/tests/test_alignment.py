"""构建期强制对齐单元测试（纯标准库，不依赖 sherpa/ffmpeg）。"""

from __future__ import annotations

import sys
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
ALIGN_DIR = HERE.parent
sys.path.insert(0, str(ALIGN_DIR))

from asr import group_speech_chunks, tokens_to_words  # noqa: E402
from forced_align import (  # noqa: E402
    align_lesson,
    derive_silences,
)
from merge_alignment import apply_alignment_to_pack, compact_alignment  # noqa: E402
from textnorm import normalize_text, normalize_words, number_to_words  # noqa: E402


class TextNormTest(unittest.TestCase):
    def test_numbers_expand(self):
        self.assertEqual(number_to_words("Lesson 1"), "Lesson one")
        self.assertEqual(normalize_text("Lesson 12"), "lesson twelve")
        self.assertEqual(normalize_text("It costs $21.5"), "it costs twenty one point five")

    def test_contractions_and_punctuation(self):
        self.assertEqual(normalize_text("Don't worry, it's OK!"), "do not worry it is ok")
        self.assertEqual(normalize_text("He's my brother's friend."), "he is my brothers friend")

    def test_empty(self):
        self.assertEqual(normalize_words("  ...  "), [])


class AsrHelperTest(unittest.TestCase):
    def test_group_chunks_splits_and_keeps_order(self):
        speech = [
            {"startMs": 500, "endMs": 2000},
            {"startMs": 3000, "endMs": 20000},
            {"startMs": 21000, "endMs": 40000},
            {"startMs": 41000, "endMs": 42000},
        ]
        chunks = group_speech_chunks(speech, 45000)
        self.assertGreaterEqual(len(chunks), 2)
        # 每个语音段都应被某个 chunk 覆盖（pad 容差内）
        for seg in speech:
            self.assertTrue(
                any(c["startMs"] <= seg["startMs"] and c["endMs"] >= seg["endMs"] for c in chunks),
                seg,
            )
        # chunk 长度不超过上限 + pad
        for c in chunks:
            self.assertLessEqual(c["endMs"] - c["startMs"], 29000)

    def test_group_chunks_single_long(self):
        chunks = group_speech_chunks([{"startMs": 0, "endMs": 1000}], 2000)
        self.assertEqual(len(chunks), 1)
        self.assertEqual(chunks[0], {"startMs": 0, "endMs": 1250})

    def test_tokens_to_words_with_timestamps(self):
        tokens = [" LESS", "ON", " ONE", " EX", "C", "U", "SE", " ME"]
        ts = [0.04, 0.2, 0.88, 1.36, 1.5, 1.6, 1.7, 1.8]
        words = tokens_to_words(tokens, ts, offset_ms=100)
        self.assertEqual([w["word"] for w in words], ["lesson", "one", "excuse", "me"])
        self.assertEqual(words[0]["startMs"], 140)
        self.assertEqual(words[1]["startMs"], 980)
        self.assertEqual(words[2]["startMs"], 1460)
        self.assertGreater(words[-1]["endMs"], words[-1]["startMs"])

    def test_tokens_to_words_no_timestamps(self):
        words = tokens_to_words([" HELLO", " WORLD"], None, offset_ms=0, chunk_ms=2000)
        self.assertEqual([w["word"] for w in words], ["hello", "world"])
        self.assertTrue(all(w["endMs"] > w["startMs"] for w in words))


class ForcedAlignTest(unittest.TestCase):
    def _sentences(self):
        return [
            {"seq": 1, "kind": "title", "en": "Lesson 1"},
            {"seq": 2, "kind": "sentence", "en": "Excuse me!"},
            {"seq": 3, "kind": "sentence", "en": "Is this your handbag?"},
        ]

    def test_exact_alignment_and_snapping(self):
        asr_words = [
            {"word": "lesson", "startMs": 420, "endMs": 1100},
            {"word": "one", "startMs": 1100, "endMs": 1700},
            {"word": "excuse", "startMs": 2700, "endMs": 3300},
            {"word": "me", "startMs": 3300, "endMs": 3900},
            {"word": "is", "startMs": 5900, "endMs": 6100},
            {"word": "this", "startMs": 6100, "endMs": 6500},
            {"word": "your", "startMs": 6500, "endMs": 7000},
            {"word": "handbag", "startMs": 7000, "endMs": 7800},
        ]
        speech = [
            {"startMs": 400, "endMs": 1800},
            {"startMs": 2750, "endMs": 4000},
            {"startMs": 6000, "endMs": 8000},
        ]
        res = align_lesson(self._sentences(), asr_words, speech, 9000)
        self.assertEqual(len(res.sentences), 3)
        self.assertEqual(res.sentences[0]["startMs"], 400)
        self.assertEqual(res.sentences[1]["startMs"], 2750)
        self.assertEqual(res.sentences[2]["startMs"], 6000)
        self.assertEqual(res.confidence, 1.0)
        self.assertEqual(res.warnings, [])
        self.assertEqual(len(res.words), 2 + 2 + 4)
        # 单调不重叠
        for i in range(len(res.sentences) - 1):
            self.assertLessEqual(res.sentences[i]["endMs"], res.sentences[i + 1]["startMs"])
        # 词级时间戳在句内单调
        first_word = res.words[0]
        self.assertEqual(first_word["sentenceSeq"], 1)
        self.assertGreaterEqual(first_word["startMs"], res.sentences[0]["startMs"])
        self.assertLessEqual(first_word["endMs"], res.sentences[0]["endMs"])
        # 静音区间
        starts = [s["startMs"] for s in res.silences]
        self.assertIn(1800, starts)

    def test_missing_asr_words_interpolated(self):
        # 第二句 ASR 漏掉 "your"，应插值且句尾仍合法
        asr_words = [
            {"word": "lesson", "startMs": 400, "endMs": 1000},
            {"word": "one", "startMs": 1000, "endMs": 1600},
            {"word": "excuse", "startMs": 2000, "endMs": 2500},
            {"word": "me", "startMs": 2500, "endMs": 3000},
            {"word": "is", "startMs": 3500, "endMs": 3700},
            {"word": "this", "startMs": 3700, "endMs": 4000},
            {"word": "handbag", "startMs": 4300, "endMs": 5000},
        ]
        res = align_lesson(self._sentences(), asr_words, [], 6000)
        self.assertLess(res.confidence, 1.0)
        self.assertEqual(len(res.words), 8)
        for w in res.words:
            self.assertLess(w["startMs"], w["endMs"])
        self.assertLessEqual(res.sentences[-1]["endMs"], 6000)

    def test_asr_extra_words_ignored(self):
        asr_words = [
            {"word": "lesson", "startMs": 400, "endMs": 1000},
            {"word": "one", "startMs": 1000, "endMs": 1600},
            {"word": "um", "startMs": 1600, "endMs": 1700},
            {"word": "excuse", "startMs": 2000, "endMs": 2500},
            {"word": "me", "startMs": 2500, "endMs": 3000},
            {"word": "is", "startMs": 3500, "endMs": 3700},
            {"word": "this", "startMs": 3700, "endMs": 4000},
            {"word": "your", "startMs": 4000, "endMs": 4200},
            {"word": "handbag", "startMs": 4200, "endMs": 5000},
        ]
        res = align_lesson(self._sentences(), asr_words, [], 6000)
        self.assertEqual([s["seq"] for s in res.sentences], [1, 2, 3])
        self.assertGreaterEqual(res.confidence, 0.8)
        self.assertEqual(res.stats["substWords"] + res.stats["interpWords"], 0)

    def test_empty_sentence_does_not_overlap(self):
        sentences = [
            {"seq": 1, "en": "Hello there."},
            {"seq": 2, "en": "..."},  # 无词句
            {"seq": 3, "en": "How are you?"},
        ]
        asr_words = [
            {"word": "hello", "startMs": 300, "endMs": 700},
            {"word": "there", "startMs": 700, "endMs": 1100},
            {"word": "how", "startMs": 2000, "endMs": 2300},
            {"word": "are", "startMs": 2300, "endMs": 2500},
            {"word": "you", "startMs": 2500, "endMs": 3000},
        ]
        res = align_lesson(sentences, asr_words, [], 4000)
        for i in range(len(res.sentences) - 1):
            self.assertLessEqual(res.sentences[i]["endMs"], res.sentences[i + 1]["startMs"])
            self.assertGreater(res.sentences[i]["endMs"], res.sentences[i]["startMs"])
        self.assertGreater(res.sentences[2]["endMs"], res.sentences[2]["startMs"])

    def test_no_asr_words(self):
        res = align_lesson(self._sentences(), [], [], 5000)
        self.assertEqual(len(res.sentences), 3)
        self.assertLess(res.confidence, 0.5)
        for s in res.sentences:
            self.assertGreater(s["endMs"], s["startMs"])

    def test_derive_silences(self):
        speech = [{"startMs": 500, "endMs": 2000}, {"startMs": 2400, "endMs": 5000}]
        sil = derive_silences(speech, 6000)
        self.assertEqual(sil[0], {"startMs": 0, "endMs": 500})
        self.assertEqual(sil[-1], {"startMs": 5000, "endMs": 6000})
        self.assertEqual(len(sil), 3)


class MergeAlignmentTest(unittest.TestCase):
    def _lesson(self):
        return {
            "id": 1,
            "durationMs": 5000,
            "ukDurationMs": 4800,
            "sentences": [
                {"seq": 1, "en": "Lesson 1", "startMs": 100, "endMs": 900, "lrcStartMs": 100, "lrcEndMs": 900},
                {"seq": 2, "en": "Excuse me!", "startMs": 1000, "endMs": 2000, "lrcStartMs": 1000, "lrcEndMs": 2000},
            ],
        }

    def _align(self, start=400):
        return {
            "source": "asr-v1",
            "model": "m",
            "confidence": 0.9,
            "sentences": [
                {"seq": 1, "startMs": start, "endMs": start + 800, "conf": 0.9},
                {"seq": 2, "startMs": start + 1000, "endMs": start + 2000, "conf": 0.95},
            ],
            "words": [
                {"sentenceSeq": 1, "seq": 1, "word": "lesson", "startMs": start, "endMs": start + 400},
                {"sentenceSeq": 2, "seq": 1, "word": "excuse", "startMs": start + 1000, "endMs": start + 1400},
            ],
            "silences": [{"startMs": 0, "endMs": start}],
            "stats": {"ignored": True},
        }

    def test_apply_alignment_overrides_bounds_and_keeps_lrc(self):
        pack = {"bookId": 1, "lessons": [self._lesson()]}
        book_al = {"lessons": {"1": {"us": self._align(400), "uk": self._align(300)}}}
        stats = apply_alignment_to_pack(pack, book_al)
        self.assertEqual(stats["us"], 1)
        self.assertEqual(stats["uk"], 1)
        lesson = pack["lessons"][0]
        sents = lesson["sentences"]
        self.assertEqual(sents[0]["startMs"], 400)
        self.assertEqual(sents[0]["ukStartMs"], 300)
        self.assertEqual(sents[1]["startMs"], 1400)
        self.assertEqual(sents[1]["lrcStartMs"], 1000)
        self.assertEqual(lesson["alignment"]["us"]["words"][0]["word"], "lesson")
        self.assertNotIn("stats", compact_alignment(self._align(400)))
        self.assertEqual(lesson["alignSource"], "asr-v1")

    def test_apply_alignment_missing(self):
        pack = {"bookId": 1, "lessons": [self._lesson()]}
        stats = apply_alignment_to_pack(pack, {"lessons": {}})
        self.assertEqual(stats["missing"], ["1"])
        self.assertNotIn("alignment", pack["lessons"][0])


if __name__ == "__main__":
    unittest.main()

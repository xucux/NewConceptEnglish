"""M3 词表清洗管线单测（标准库 unittest）。

运行：python -m unittest discover -s tools/data_pipeline/tests -v
"""

from __future__ import annotations

import io
import json
import sys
import tempfile
import unittest
import urllib.error
from pathlib import Path
from types import SimpleNamespace

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools" / "data_pipeline"))

from pipeline import (  # noqa: E402
    ecdict,
    llm_client,
    validate,
    word_candidates,
    word_generate,
    word_llm,
    word_offline,
    word_validate,
)


def _row(
    word: str,
    phonetic: str = "",
    translation: str = "",
    *,
    pos: str = "",
    collins: str = "",
    oxford: str = "",
    tag: str = "",
    bnc: str = "",
    frq: str = "",
    exchange: str = "",
) -> dict[str, str]:
    return {
        "word": word,
        "phonetic": phonetic,
        "definition": "",
        "translation": translation,
        "pos": pos,
        "collins": collins,
        "oxford": oxford,
        "tag": tag,
        "bnc": bnc,
        "frq": frq,
        "exchange": exchange,
        "detail": "",
        "audio": "",
    }


def _rows() -> list[dict[str, str]]:
    return [
        _row("handbag", "'hændbæg", "n. 手提包", tag="zk gk", collins="1", bnc="7266", frq="11790", exchange="s:handbags"),
        _row("excuse", "ik'skju:z", "vt. 原谅, 申辩\\nn. 致歉, 理由", tag="zk gk", collins="3", oxford="1", exchange="s:excuses/p:excused"),
        _row("umbrella", "ʌm'brelə", "n. 伞, 雨伞", tag="zk gk", collins="2", exchange="s:umbrellas"),
        _row("coat", "kəut", "n. 外套, 上衣", tag="zk gk", collins="2", exchange="s:coats"),
        _row("ticket", "'tikit", "n. 票, 券", tag="zk gk", collins="2", exchange="s:tickets"),
        _row("go", "gəu", "vi. 去, 走", tag="zk gk", collins="5", oxford="1", exchange="p:went/d:gone/i:going/3:goes"),
        _row("went", "went", "go的过去式", exchange="0:go/1:p"),
        _row("found", "faund", "vt. 建立, 创立\\nfind的过去式和过去分词", tag="gk cet4", collins="4", oxford="1", exchange="0:find/1:dp/d:founded/p:founded"),
        _row("find", "faind", "vt. 找到, 发现", tag="zk gk", collins="5", oxford="1", exchange="p:found/d:found/i:finding/3:finds"),
        _row("number", "'nʌmbə", "n. 数, 数字, 号码", tag="zk gk", collins="5", oxford="1", bnc="143", exchange="0:numb/1:r/s:numbers"),
        _row("numb", "nʌm", "a. 麻木的, 失去知觉的", tag="gk", collins="2", exchange="r:number/t:numbest"),
        _row("book", "buk", "n. 书, 书籍\\nvt. 预订", tag="zk gk", collins="5", oxford="1", exchange="s:books"),
        _row("listen", "'lisn", "vi. 听, 倾听", tag="zk gk", collins="3", oxford="1", exchange="i:listening"),
        _row("teacher", "'ti:tʃə", "n. 教师, 老师", tag="zk gk", collins="2", exchange="s:teachers"),
        _row("student", "'stju:dənt", "n. 学生", tag="zk gk", collins="2", exchange="s:students"),
        _row("study", "'stʌdi", "n. 学习, 研究\\nv. 学习, 研究", tag="zk gk", collins="4", exchange="p:studied/i:studying/3:studies"),
        _row("nice", "nais", "a. 美好的, 和蔼的", tag="zk gk", collins="4", oxford="1", exchange="r:nicer/t:nicest"),
        _row("sorry", "'sɔri", "a. 难过的, 抱歉的", tag="zk gk", collins="2", exchange="r:sorrier"),
        _row("pardon", "'pɑ:dn", "n. 原谅, 赦免\\nvt. 原谅", tag="gk", collins="2"),
        _row("question", "'kwestʃən", "n. 问题, 疑问", tag="zk gk", collins="4", exchange="s:questions"),
        _row("answer", "'ɑ:nsə", "n. 答案, 回答\\nvt. 回答", tag="zk gk", collins="4", exchange="s:answers"),
        _row("thank", "θæŋk", "n. 谢意, 感谢\\nvt. 感谢", tag="zk gk", collins="3", exchange="s:thanks"),
        _row("tape", "teip", "n. 带子, 录音带", tag="gk", collins="3", exchange="s:tapes"),
        _row("tim", "tim", "n. 蒂姆（男子名）", exchange="s:tims"),
        _row("sophie", "'səufi", "n. 索菲（女子名）"),
        _row("woo", "wu:", "vt. 追求, 向...求爱", tag="gk", collins="2"),
    ]


def _dict() -> ecdict.Ecdict:
    return ecdict.Ecdict.from_rows(_rows())


def _sentences() -> list[dict]:
    return [
        {"seq": 1, "kind": "title", "en": "Lesson 1", "cn": "第1课"},
        {"seq": 2, "kind": "sentence", "en": "Excuse me!", "cn": "打扰一下！"},
        {"seq": 3, "kind": "sentence", "en": "Is this your handbag?", "cn": "这是你的手提包吗？"},
        {"seq": 4, "kind": "sentence", "en": "Thank you very much.", "cn": "非常感谢。"},
        {"seq": 5, "kind": "sentence", "en": "My coat and my umbrella, please.", "cn": "请拿我的外套和雨伞。"},
    ]


class EcdictTest(unittest.TestCase):
    def test_normalize_phonetic(self):
        self.assertEqual(ecdict.normalize_phonetic("'hændbæg"), "/ˈhændbæg/")
        self.assertEqual(ecdict.normalize_phonetic("ik'skju:z"), "/ikˈskjuːz/")
        self.assertEqual(ecdict.normalize_phonetic("ә,bærɔ^'nәusis"), "/əˌbærɔˈnəusis/")
        # 多音标变体只取第一个
        self.assertEqual(ecdict.normalize_phonetic("gə'rɑ:ʒ 'gærɑ:ʒ"), "/gəˈrɑːʒ/")
        # 去掉可选音括号与垃圾字符
        self.assertEqual(ecdict.normalize_phonetic("'bæb(ə)l"), "/ˈbæbl/")
        self.assertEqual(ecdict.normalize_phonetic(""), "")
        self.assertEqual(ecdict.normalize_phonetic("中文音标"), "")
        self.assertEqual(ecdict.normalize_phonetic("x" * 50), "")

    def test_is_valid_phonetic(self):
        self.assertTrue(ecdict.is_valid_phonetic("/ˈhændbæg/"))
        self.assertFalse(ecdict.is_valid_phonetic("hændbæg"))
        self.assertFalse(ecdict.is_valid_phonetic("/hænd bæg/"))
        self.assertFalse(ecdict.is_valid_phonetic("//"))
        self.assertFalse(ecdict.is_valid_phonetic(None))

    def test_parse_entry_fields(self):
        ecdict_map = _dict()
        handbag = ecdict_map.get("handbag")
        self.assertIsNotNone(handbag)
        assert handbag is not None
        self.assertEqual(handbag.pos, "n.")
        self.assertEqual(handbag.meaning_cn, "手提包")
        self.assertEqual(handbag.phonetic, "/ˈhændbæg/")
        self.assertEqual(handbag.cefr, "A2")
        self.assertEqual(handbag.forms, ("handbags",))
        self.assertIsNone(handbag.lemma_hint)

        excuse = ecdict_map.get("excuse")
        assert excuse is not None
        # 多行释义（字面量 \n）正确拆分 + vt. 归一为 v.
        self.assertEqual(excuse.pos, "v.")
        self.assertEqual(excuse.meaning_cn, "原谅，申辩")
        self.assertNotIn("\\n", excuse.meaning_cn)
        self.assertEqual(excuse.forms, ("excused", "excuses"))

        went = ecdict_map.get("went")
        assert went is not None
        self.assertEqual(went.lemma_hint, "go")
        self.assertEqual(went.forms, ())
        self.assertEqual(ecdict.estimate_cefr((), 0, False, 0, 0), "B1")
        self.assertEqual(ecdict.estimate_cefr(("cet6",), 0, False, 0, 0), "B2")
        self.assertEqual(ecdict.estimate_cefr(("ky",), 5, True, 100, 100), "C1")

    def test_meaning_limits_and_domains(self):
        row = _row("x", "x", "n. 这是一个非常非常非常非常非常非常非常非常长的中文释义超过三十个字应当被截断到三十字以内")
        entry = ecdict.parse_entry(row)
        assert entry is not None
        self.assertLessEqual(len(entry.meaning_cn), 30)
        row2 = _row("y", "y", "[网络] 胡德；兜帽\nn. 罩，风帽")
        entry2 = ecdict.parse_entry(row2)
        assert entry2 is not None
        self.assertEqual(entry2.pos, "n.")
        self.assertEqual(entry2.meaning_cn, "罩，风帽")
        row3 = _row("z", "z", "this is a full English sentence without chinese")
        self.assertEqual(ecdict.parse_entry(row3).meaning_cn, "")

    def test_ecdict_load_needed_words(self):
        with tempfile.TemporaryDirectory() as d:
            csv_path = Path(d) / "mini.csv"
            cols = ["word", "phonetic", "definition", "translation", "pos", "collins", "oxford", "tag", "bnc", "frq", "exchange", "detail", "audio"]
            lines = [",".join(cols)]
            for r in _rows():
                vals = []
                for c in cols:
                    v = r[c]
                    if any(ch in v for ch in ',"\n'):
                        v = '"' + v.replace('"', '""') + '"'
                    vals.append(v)
                lines.append(",".join(vals))
            csv_path.write_text("\n".join(lines), encoding="utf-8")
            ed = ecdict.Ecdict.load(csv_path, ["went", "handbag"])
            self.assertIn("handbag", ed)
            self.assertIn("go", ed)  # went 的 exchange 0:go 自动带入原形
            self.assertNotIn("umbrella", ed)
            self.assertIsNotNone(ed.get("GO"))


class CandidateTest(unittest.TestCase):
    def test_extract_filters_titles_stopwords_proper_names(self):
        ed = _dict()
        sentences = _sentences() + [
            {"seq": 6, "kind": "sentence", "en": "Tim is a nice teacher.", "cn": "蒂姆是个好老师。"},
            {"seq": 7, "kind": "sentence", "en": "This is Chang-woo. He is a student.", "cn": "这是张宇，他是学生。"},
        ]
        cands = word_candidates.extract_candidates(sentences, ed)
        lemmas = {c.lemma for c in cands}
        # 停用词/编号行/专名/人名/连字符名片段都被过滤
        for banned in ("lesson", "is", "this", "your", "very", "tim", "wood", "woo", "chang", "sophie"):
            self.assertNotIn(banned, lemmas)
        for expected in ("excuse", "handbag", "thank", "coat", "umbrella", "nice", "teacher", "student"):
            self.assertIn(expected, lemmas)
        excuse = next(c for c in cands if c.lemma == "excuse")
        self.assertEqual(excuse.count, 1)
        self.assertEqual(excuse.occurrences[0].sentence_seq, 2)
        self.assertEqual(excuse.occurrences[0].sentence_en, "Excuse me!")

    def test_lemma_resolution(self):
        ed = _dict()
        # 屈折形→原形
        self.assertEqual(word_candidates.resolve_lemma("went", ed.get("went"), ed), "go")
        self.assertEqual(word_candidates.resolve_lemma("found", ed.get("found"), ed), "find")
        self.assertEqual(word_candidates.resolve_lemma("teachers", None, ed), "teacher")
        self.assertEqual(word_candidates.resolve_lemma("handbags", None, ed), "handbag")
        self.assertEqual(word_candidates.resolve_lemma("studying", None, ed), "study")
        # 成熟词头不被屈折标记误伤（number 的 exchange 0:numb 不应还原成 numb）
        self.assertEqual(word_candidates.resolve_lemma("number", ed.get("number"), ed), "number")
        self.assertEqual(word_candidates.resolve_lemma("numb", ed.get("numb"), ed), "numb")
        # 无词典条目 → None
        self.assertIsNone(word_candidates.resolve_lemma("zzzz", None, ed))


class OfflineSelectTest(unittest.TestCase):
    def test_select_and_validate(self):
        ed = _dict()
        cands = word_candidates.extract_candidates(_sentences(), ed)
        words = word_offline.select_offline_words(cands, book_id=1)
        self.assertGreaterEqual(len(words), 5)
        self.assertLessEqual(len(words), 15)
        self.assertEqual(len({w["lemma"] for w in words}), len(words))
        for w in words:
            self.assertEqual(w["word"], w["lemma"])
            self.assertEqual(
                word_validate.validate_word_entry(
                    w,
                    {s["seq"]: s for s in _sentences()},
                    {t for s in _sentences() for t in word_candidates.tokenize_sentence(s["en"])},
                ),
                [],
                msg=f"{w['lemma']} 校验失败",
            )
        self.assertEqual(word_validate.validate_lesson_words(words, _sentences()), [])
        handbag = next(w for w in words if w["word"] == "handbag")
        self.assertEqual(handbag["exampleRefSeq"], 3)
        self.assertEqual(handbag["exampleEn"], "Is this your handbag?")
        self.assertEqual(handbag["exampleCn"], "这是你的手提包吗？")
        self.assertIn("核心词", handbag["tags"])
        self.assertIn("名词", handbag["tags"])

    def test_deterministic_and_prefers_fresh_words(self):
        ed = _dict()
        cands = word_candidates.extract_candidates(_sentences(), ed)
        a = word_offline.select_offline_words(cands, 1)
        b = word_offline.select_offline_words(cands, 1)
        self.assertEqual([w["lemma"] for w in a], [w["lemma"] for w in b])

        used = {"excuse", "handbag", "thank", "coat", "umbrella"}
        sentences2 = _sentences() + [
            {"seq": 6, "kind": "sentence", "en": "Listen to the tape and answer this question.", "cn": "听录音并回答这个问题。"},
            {"seq": 7, "kind": "sentence", "en": "This is a nice teacher and a sorry student.", "cn": "这是位好老师和难过的学生。"},
        ]
        cands2 = word_candidates.extract_candidates(sentences2, ed)
        fresh = word_offline.select_offline_words(cands2, 1, used_lemmas=used)
        # 本课新词 >=5 → 不再选已出现过的词
        self.assertFalse(used & {w["lemma"] for w in fresh})
        self.assertGreaterEqual(len(fresh), 5)
        # 新词不足 5 个（原始 5 句去掉 5 词后为 0）→ 用已出现词补足，保证每课>=5词
        fallback = word_offline.select_offline_words(cands, 1, used_lemmas=used)
        self.assertGreaterEqual(len(fallback), 5)

    def test_recurring_tag_added_across_lessons(self):
        lessons = {
            1: [{"word": "handbag", "lemma": "handbag", "tags": ["核心词"]}],
            2: [{"word": "handbag", "lemma": "handbag", "tags": ["核心词"]}, {"word": "coat", "lemma": "coat", "tags": ["核心词"]}],
        }
        word_offline.add_recurring_tags(lessons)
        self.assertIn("recurring", lessons[1][0]["tags"])
        self.assertIn("recurring", lessons[2][0]["tags"])
        self.assertNotIn("recurring", lessons[2][1]["tags"])


class WordValidateTest(unittest.TestCase):
    def _valid(self) -> list[dict]:
        ed = _dict()
        cands = word_candidates.extract_candidates(_sentences(), ed)
        return word_offline.select_offline_words(cands, 1)

    def test_valid_passes(self):
        self.assertEqual(word_validate.validate_lesson_words(self._valid(), _sentences()), [])

    def test_gate_rejections(self):
        words = self._valid()
        sentences = _sentences()
        # 数量不足
        self.assertTrue(any("少于下限" in e for e in word_validate.validate_lesson_words(words[:2], sentences)))
        # 英文整句释义
        bad = [dict(w) for w in words]
        bad[0]["meaningCn"] = "this is a long English sentence"
        self.assertTrue(any("英文整句" in e for e in word_validate.validate_lesson_words(bad, sentences)))
        # 音标非法 / 缺失
        bad = [dict(w) for w in words]
        bad[0]["phoneticUk"] = "handbag"
        self.assertTrue(any("phoneticUk" in e for e in word_validate.validate_lesson_words(bad, sentences)))
        bad = [dict(w) for w in words]
        bad[0]["phoneticUk"] = None
        bad[0]["phoneticUs"] = ""
        self.assertTrue(any("缺少音标" in e for e in word_validate.validate_lesson_words(bad, sentences)))
        # 例句不是原文子串 / 引用不存在句子
        bad = [dict(w) for w in words]
        bad[0]["exampleEn"] = "A made-up sentence."
        self.assertTrue(any("原文子串" in e for e in word_validate.validate_lesson_words(bad, sentences)))
        bad = [dict(w) for w in words]
        bad[0]["exampleRefSeq"] = 99
        self.assertTrue(any("exampleRefSeq" in e for e in word_validate.validate_lesson_words(bad, sentences)))
        # 幻觉词（不在本课文本中）
        bad = [dict(w) for w in words]
        bad[0]["word"] = bad[0]["lemma"] = "banana"
        bad[0]["forms"] = []
        bad[0]["exampleEn"] = "Excuse me!"
        bad[0]["exampleRefSeq"] = 2
        self.assertTrue(any("未在本课课文中出现" in e for e in word_validate.validate_lesson_words(bad, sentences)))
        # lemma 重复 / 释义完全重复
        bad = [dict(w) for w in words]
        bad[1] = dict(bad[0])
        errs = word_validate.validate_lesson_words(bad, sentences)
        self.assertTrue(any("lemma 重复" in e for e in errs))
        # 非法 pos / cefr
        bad = [dict(w) for w in words]
        bad[0]["pos"] = "prep."
        bad[0]["cefr"] = "D1"
        errs = word_validate.validate_lesson_words(bad, sentences)
        self.assertTrue(any("pos 非法" in e for e in errs))
        self.assertTrue(any("cefr 非法" in e for e in errs))


class LlmClientTest(unittest.TestCase):
    class _FakeOpener:
        def __init__(self, outcomes):
            self.outcomes = list(outcomes)
            self.requests = []

        def __call__(self, request, timeout=0):
            self.requests.append(
                {
                    "url": request.full_url,
                    "headers": dict(request.header_items()),
                    "payload": json.loads(request.data.decode("utf-8")),
                    "timeout": timeout,
                }
            )
            outcome = self.outcomes.pop(0)
            if isinstance(outcome, BaseException):
                raise outcome
            return outcome

    @staticmethod
    def _ok(content: str, usage: dict | None = None) -> dict:
        return {
            "model": "fake-model",
            "choices": [{"message": {"role": "assistant", "content": content}, "finish_reason": "stop"}],
            "usage": usage or {"prompt_tokens": 10, "completion_tokens": 5, "total_tokens": 15},
        }

    @staticmethod
    def _resp(payload: dict):
        class _R:
            def read(self):
                return json.dumps(payload).encode("utf-8")

            def __enter__(self):
                return self

            def __exit__(self, *args):
                return False

        return _R()

    @staticmethod
    def _http_error(code: int, body: str) -> urllib.error.HTTPError:
        return urllib.error.HTTPError(
            "https://api.deepseek.com/chat/completions", code, "error", {}, io.BytesIO(body.encode("utf-8"))
        )

    def _config(self, **kw) -> llm_client.LlmConfig:
        return llm_client.LlmConfig(api_key="sk-test", base_url="https://api.deepseek.com", model="fake-model", **kw)

    def test_chat_success_and_url(self):
        opener = self._FakeOpener([self._resp(self._ok('{"ok": true}'))])
        client = llm_client.LlmClient(self._config(), opener=opener, sleep=lambda s: None)
        data, resp = client.chat_json([{"role": "user", "content": "hi"}])
        self.assertEqual(data, {"ok": True})
        self.assertEqual(resp.usage["total_tokens"], 15)
        self.assertEqual(resp.attempts, 1)
        req = opener.requests[0]
        self.assertEqual(req["url"], "https://api.deepseek.com/chat/completions")
        self.assertEqual(req["headers"]["Authorization"], "Bearer sk-test")
        self.assertEqual(req["payload"]["model"], "fake-model")
        self.assertEqual(req["payload"]["response_format"], {"type": "json_object"})
        self.assertEqual(req["timeout"], 60.0)

    def test_retry_on_5xx_and_network_error(self):
        sleeps: list[float] = []
        opener = self._FakeOpener(
            [
                self._http_error(500, "server boom"),
                urllib.error.URLError("temporary"),
                self._resp(self._ok('{"words": []}')),
            ]
        )
        client = llm_client.LlmClient(self._config(max_retries=2), opener=opener, sleep=sleeps.append)
        resp = client.chat([{"role": "user", "content": "hi"}])
        self.assertEqual(resp.attempts, 3)
        self.assertEqual(len(sleeps), 2)
        self.assertAlmostEqual(sleeps[0], 1.5)
        self.assertAlmostEqual(sleeps[1], 3.0)

    def test_no_retry_on_401(self):
        sleeps: list[float] = []
        opener = self._FakeOpener([self._http_error(401, "invalid key")])
        client = llm_client.LlmClient(self._config(), opener=opener, sleep=sleeps.append)
        with self.assertRaises(llm_client.LlmHttpError) as ctx:
            client.chat([{"role": "user", "content": "hi"}])
        self.assertEqual(ctx.exception.status, 401)
        self.assertEqual(sleeps, [])

    def test_response_format_downgrade_on_400(self):
        opener = self._FakeOpener(
            [
                self._http_error(400, "response_format is not supported by this model"),
                self._resp(self._ok('{"ok": 1}')),
            ]
        )
        client = llm_client.LlmClient(self._config(), opener=opener, sleep=lambda s: None)
        data, resp = client.chat_json([{"role": "user", "content": "hi"}])
        self.assertEqual(data, {"ok": 1})
        self.assertFalse(resp.used_json_mode)
        self.assertIn("response_format", opener.requests[0]["payload"])
        self.assertNotIn("response_format", opener.requests[1]["payload"])

    def test_extract_json_variants(self):
        self.assertEqual(llm_client.extract_json('{"a": 1}'), {"a": 1})
        self.assertEqual(llm_client.extract_json('```json\n{"a": 2}\n```'), {"a": 2})
        self.assertEqual(
            llm_client.extract_json('好的，结果如下：\n{"words": [1, 2]}\n以上。'),
            {"words": [1, 2]},
        )
        with self.assertRaises(llm_client.LlmError):
            llm_client.extract_json("not json at all")
        with self.assertRaises(llm_client.LlmError):
            llm_client.extract_json("")

    def test_env_files_and_precedence(self):
        with tempfile.TemporaryDirectory() as d:
            env_file = Path(d) / ".env"
            env_file.write_text(
                "# comment\nDEEPSEEK_API_KEY='sk-file'\nDEEPSEEK_MODEL=file-model\nDEEPSEEK_BASE_URL=https://example.test/v1\n",
                encoding="utf-8",
            )
            cfg = llm_client.LlmConfig.from_env(env_files=[env_file], environ={})
            self.assertEqual(cfg.api_key, "sk-file")
            self.assertEqual(cfg.model, "file-model")
            self.assertEqual(cfg.chat_url, "https://example.test/v1/chat/completions")
            self.assertTrue(llm_client.is_llm_configured([env_file], {}))
            # 环境变量优先于 .env
            cfg2 = llm_client.LlmConfig.from_env(
                env_files=[env_file], environ={"DEEPSEEK_MODEL": "env-model", "DEEPSEEK_API_KEY": "sk-env"}
            )
            self.assertEqual(cfg2.model, "env-model")
            self.assertEqual(cfg2.api_key, "sk-env")
            # 缺少 Key
            empty = Path(d) / "empty.env"
            empty.write_text("FOO=bar\n", encoding="utf-8")
            with self.assertRaises(llm_client.LlmConfigError):
                llm_client.LlmConfig.from_env(env_files=[empty], environ={})
            self.assertFalse(llm_client.is_llm_configured([empty], {}))


class FakeLlmClient:
    def __init__(self, responses):
        self.responses = list(responses)
        self.calls: list[list[dict]] = []
        self.config = SimpleNamespace(model="fake-model")

    def chat(self, messages, *, max_tokens=4096, temperature=None):
        self.calls.append(list(messages))
        item = self.responses.pop(0) if len(self.responses) > 1 else self.responses[0]
        if isinstance(item, BaseException):
            raise item
        if isinstance(item, llm_client.LlmResponse):
            return item
        return llm_client.LlmResponse(
            content=item,
            model="fake-model",
            usage={"prompt_tokens": 100, "completion_tokens": 50, "total_tokens": 150},
        )


def _llm_words() -> list[dict]:
    return [
        {"lemma": "excuse", "pos": "v.", "meaningCn": "原谅；打扰", "cefr": "A1", "tags": ["核心词"], "exampleSeq": 2},
        {"lemma": "handbag", "pos": "n.", "meaningCn": "手提包", "cefr": "A1", "tags": ["核心词"], "exampleSeq": 3},
        {"lemma": "thank", "pos": "v.", "meaningCn": "感谢", "cefr": "A1", "tags": ["核心词"], "exampleSeq": 4},
        {"lemma": "coat", "pos": "n.", "meaningCn": "外套", "cefr": "A1", "tags": ["核心词"], "exampleSeq": 5},
        {"lemma": "umbrella", "pos": "n.", "meaningCn": "雨伞", "cefr": "A1", "tags": ["核心词"], "exampleSeq": 5},
    ]


class WordLlmTest(unittest.TestCase):
    def _setup(self):
        ed = _dict()
        candidates = word_candidates.extract_candidates(_sentences(), ed)
        return candidates, {c.lemma: c for c in candidates}

    def _gen(self, client, cache_dir=None, refresh=False, max_retries=2):
        provider = word_llm.LlmWordProvider(
            client, cache_dir=cache_dir, refresh=refresh, max_retries=max_retries, sleep=lambda s: None
        )
        return provider.generate_lesson(
            book_id=1,
            lesson_id=1,
            title="Excuse Me!",
            sentences=_sentences(),
            candidates=self._setup()[0],
        )

    def test_valid_response_merges_dict_fields(self):
        client = FakeLlmClient([json.dumps({"words": _llm_words()}, ensure_ascii=False)])
        words, meta = self._gen(client)
        self.assertEqual(meta.source, "llm")
        self.assertEqual(meta.calls, 1)
        self.assertEqual(meta.prompt_tokens, 100)
        self.assertEqual(meta.completion_tokens, 50)
        self.assertEqual(len(words), 5)
        self.assertEqual(word_validate.validate_lesson_words(words, _sentences()), [])
        excuse = next(w for w in words if w["lemma"] == "excuse")
        self.assertEqual(excuse["meaningCn"], "原谅；打扰")  # LLM 语境释义
        self.assertEqual(excuse["pos"], "v.")
        self.assertEqual(excuse["phoneticUs"], "/ikˈskjuːz/")  # ECDICT 回填音标
        self.assertEqual(excuse["exampleEn"], "Excuse me!")  # 例句取课文原句
        self.assertEqual(excuse["exampleRefSeq"], 2)
        self.assertEqual(excuse["exampleCn"], "打扰一下！")
        self.assertIn("核心词", excuse["tags"])
        self.assertIn("excus", "".join(excuse["forms"]))  # 词形来自 ECDICT + 观察到形式
        # 提示词包含候选与句子
        first_call = client.calls[0]
        self.assertIn("handbag|n.|手提包", first_call[1]["content"])
        self.assertIn("2|Excuse me!|打扰一下！", first_call[1]["content"])

    def test_cache_roundtrip_and_refresh(self):
        with tempfile.TemporaryDirectory() as d:
            cache_dir = Path(d)
            client1 = FakeLlmClient([json.dumps({"words": _llm_words()}, ensure_ascii=False)])
            words1, meta1 = self._gen(client1, cache_dir=cache_dir)
            self.assertEqual(meta1.source, "llm")
            cache_file = cache_dir / "NCE1" / "L001.json"
            self.assertTrue(cache_file.exists())
            self.assertEqual(len(client1.calls), 1)

            client2 = FakeLlmClient([RuntimeError("should not be called")])
            words2, meta2 = self._gen(client2, cache_dir=cache_dir)
            self.assertEqual(meta2.source, "llm-cache")
            self.assertTrue(meta2.cache_hit)
            self.assertEqual(client2.calls, [])
            self.assertEqual(words2, words1)

            client3 = FakeLlmClient([json.dumps({"words": _llm_words()}, ensure_ascii=False)])
            _, meta3 = self._gen(client3, cache_dir=cache_dir, refresh=True)
            self.assertEqual(meta3.source, "llm")
            self.assertEqual(len(client3.calls), 1)

    def test_closed_set_violation_retries_with_feedback_then_succeeds(self):
        bad = _llm_words()[:4] + [
            {"lemma": "banana", "pos": "n.", "meaningCn": "香蕉", "cefr": "A1", "tags": ["核心词"], "exampleSeq": 2}
        ]
        good = _llm_words()
        client = FakeLlmClient(
            [
                json.dumps({"words": bad}, ensure_ascii=False),
                json.dumps({"words": good}, ensure_ascii=False),
            ]
        )
        words, meta = self._gen(client)
        self.assertEqual(meta.source, "llm")
        self.assertEqual(meta.calls, 2)
        self.assertEqual(meta.retries, 1)
        self.assertEqual(len(words), 5)
        self.assertEqual(len(client.calls), 2)
        # 第二次调用带上了上次输出与错误反馈
        second = client.calls[1]
        self.assertEqual(second[1]["role"], "user")
        self.assertEqual(second[2]["role"], "assistant")
        self.assertIn("banana", second[2]["content"])
        self.assertIn("不在候选集", second[3]["content"])

    def test_invalid_meaning_retried_then_fallback_offline_without_cache(self):
        bad = _llm_words()
        bad[0]["meaningCn"] = "This is an English sentence for sure"
        client = FakeLlmClient([json.dumps({"words": bad}, ensure_ascii=False)])
        with tempfile.TemporaryDirectory() as d:
            cache_dir = Path(d)
            words, meta = self._gen(client, cache_dir=cache_dir, max_retries=2)
            self.assertEqual(meta.source, "fallback-offline")
            self.assertEqual(meta.calls, 3)
            self.assertEqual(meta.retries, 2)
            self.assertTrue(meta.errors)
            self.assertTrue(any("英文整句" in e for e in meta.errors or []))
            self.assertFalse((cache_dir / "NCE1" / "L001.json").exists())
            self.assertEqual(word_validate.validate_lesson_words(words, _sentences()), [])
        # 回退结果仍是合法离线词表
        self.assertGreaterEqual(len(words), 5)

    def test_parse_failure_and_network_error_fallback(self):
        client = FakeLlmClient(
            [
                llm_client.LlmNetworkError("timeout"),
                "not json at all",
                json.dumps({"words": "oops"}),
            ]
        )
        words, meta = self._gen(client, max_retries=2)
        self.assertEqual(meta.source, "fallback-offline")
        self.assertEqual(meta.calls, 3)
        self.assertEqual(word_validate.validate_lesson_words(words, _sentences()), [])

    def test_example_seq_repaired_when_invalid_or_not_containing_word(self):
        payload = _llm_words()
        payload[1]["exampleSeq"] = 2  # handbag 不在 "Excuse me!" 中 → 自动修正到首现句
        payload[0]["exampleSeq"] = 999
        client = FakeLlmClient([json.dumps({"words": payload}, ensure_ascii=False)])
        words, meta = self._gen(client)
        self.assertEqual(meta.source, "llm")
        handbag = next(w for w in words if w["lemma"] == "handbag")
        self.assertEqual(handbag["exampleRefSeq"], 3)
        excuse = next(w for w in words if w["lemma"] == "excuse")
        self.assertEqual(excuse["exampleRefSeq"], 2)


class WordGenerateTest(unittest.TestCase):
    def _pack(self) -> dict:
        return {
            "packKey": "NCE1",
            "bookId": 1,
            "lessons": [
                {"id": 1, "title": "Excuse Me!", "sentences": _sentences()},
                {"id": 2, "title": "Sorry, Sir.", "sentences": _sentences()},
            ],
        }

    def test_generate_offline_and_outputs(self):
        ed = _dict()
        packs = {1: self._pack()}
        result = word_generate.generate_wordlists(packs, ed, provider="offline")
        self.assertEqual(len(result.lessons), 2)
        self.assertEqual({r.source for r in result.lessons}, {"offline-ecdict"})
        # 第二课沿用同候选，跨课重复词应打上 recurring
        self.assertTrue(any("recurring" in w["tags"] for w in result.lessons[0].words))

        quality = word_generate.build_quality_report(result, packs)
        self.assertEqual(quality["totals"]["lessons"], 2)
        self.assertEqual(quality["totals"]["lessonsWithWords"], 2)
        self.assertEqual(quality["totals"]["validationErrors"], 0)
        self.assertEqual(quality["provider"], "offline")
        self.assertGreater(quality["totals"]["totalWords"], 0)
        self.assertTrue(quality["samples"])

        cost = word_generate.build_cost_report(result)
        self.assertEqual(cost["calls"], 0)
        self.assertEqual(cost["totalTokens"], 0)
        self.assertIsNone(cost["estimatedCostUsd"])

        with tempfile.TemporaryDirectory() as d:
            paths = word_generate.write_word_outputs(d, result, packs)
            for key in ("wordlists", "quality", "cost", "manual"):
                self.assertTrue(paths[key].exists(), key)
            bundle = word_generate.load_wordlists(paths["wordlists"])
            self.assertEqual(bundle.provider, "offline")
            self.assertEqual(bundle.lessons_with_words, 2)
            self.assertEqual(bundle.total_words, quality["totals"]["totalWords"])

            pack = self._pack()
            summary = word_generate.apply_words_to_pack(pack, bundle)
            self.assertEqual(summary["lessonsWithWords"], 2)
            self.assertEqual(summary["lessonsMissing"], [])
            self.assertEqual(len(pack["lessons"][0]["words"]), len(result.lessons[0].words))

            # 注入后通过 validate_words 两项检查
            checks: list[dict] = []
            validate.validate_words(pack, checks)
            self.assertEqual(len(checks), 2)
            self.assertTrue(all(c["pass"] for c in checks), checks)

    def test_validate_words_detects_missing_and_bad_words(self):
        pack = self._pack()
        checks: list[dict] = []
        validate.validate_words(pack, checks)
        self.assertFalse(checks[0]["pass"])  # 词表门禁：无词
        self.assertFalse(checks[1]["pass"])  # 词表覆盖
        bad = [{"word": "handbag", "lemma": "handbag"}]
        pack["lessons"][0]["words"] = bad
        pack["lessons"][1]["words"] = bad
        checks = []
        validate.validate_words(pack, checks)
        self.assertFalse(checks[0]["pass"])
        self.assertFalse(checks[1]["pass"])

    def test_deepseek_generate_with_fake_client_and_cost_report(self):
        ed = _dict()
        packs = {1: self._pack()}
        payload = json.dumps({"words": _llm_words()}, ensure_ascii=False)
        client = FakeLlmClient([payload])
        provider = word_llm.LlmWordProvider(client, max_retries=2, sleep=lambda s: None)
        result = word_generate.generate_wordlists(packs, ed, provider="deepseek", llm_provider=provider)
        self.assertEqual([r.source for r in result.lessons], ["llm", "llm"])
        self.assertEqual(result.model, "fake-model")
        cost = word_generate.build_cost_report(result)
        self.assertEqual(cost["calls"], 2)
        self.assertEqual(cost["promptTokens"], 200)
        self.assertEqual(cost["completionTokens"], 100)
        self.assertEqual(cost["totalTokens"], 300)
        self.assertEqual(cost["fallbackLessons"], 0)

    def test_apply_words_missing_lessons_reported(self):
        bundle = word_generate.WordlistBundle(
            words_by_lesson={(1, 1): [{"word": "x", "lemma": "x"}] * 3},
            provider="offline",
            model=None,
            generated_at=None,
            lessons_with_words=1,
            total_words=3,
        )
        pack = self._pack()
        summary = word_generate.apply_words_to_pack(pack, bundle)
        self.assertEqual(summary["lessonsMissing"], [2])
        self.assertEqual(pack["lessons"][1]["words"], [])


if __name__ == "__main__":
    unittest.main()

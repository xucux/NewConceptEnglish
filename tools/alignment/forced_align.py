"""文本强制对齐核心（纯 Python，无第三方依赖，可单测）。

输入：
- 课文句子列表（已断句合并）：``[{"seq", "kind", "en", ...}]``；
- ASR 词序列：``[{"word", "startMs", "endMs"}]``（Whisper token 时间戳合并出的词）；
- VAD 语音段：``[{"startMs", "endMs"}]``；
- 音频时长 ``durationMs``。

输出（与 App / pack.json 契约一致）：
- ``sentences``：每句独立 ``startMs/endMs/conf``（重算后，不再依赖 LRC）；
- ``words``：每句逐词时间戳（``sentenceSeq/seq/word/startMs/endMs``），供跟读高亮；
- ``silences``：句间静音区间（VAD 非语音段，≥ minSilenceMs），供运行时校准；
- ``confidence``：本课置信度（匹配词占比 × 单调性约束）；
- ``meta``：匹配率/未匹配词数/锚点数等，便于报告。

对齐策略：
1. 目标词 = 所有句子英文归一化词（见 ``textnorm``），加句子归属索引；
2. 目标词序列 ↔ ASR 词序列做全局编辑距离 DP（匹配 0 / 替换 1 / 删 1 / 插 1），回溯得到锚点；
3. 连续未匹配（ASR 漏词）按相邻锚点区间 + 字符长度权重线性插值；
4. 句首/句尾用 VAD 语音段边界精修（±300ms 内吸附到真实发声起点/终点），
   句尾再补 120ms 尾垫（不超过下一句起点），并强制单调、不越界；
5. 单调性/越界违例的句子降级置信度，并记入 ``warnings``。
"""

from __future__ import annotations

from dataclasses import dataclass, field

from textnorm import sentence_words

TAIL_PAD_MS = 120
VAD_SNAP_MS = 520
MIN_SILENCE_MS = 120


@dataclass
class AlignResult:
    sentences: list[dict] = field(default_factory=list)
    words: list[dict] = field(default_factory=list)
    silences: list[dict] = field(default_factory=list)
    confidence: float = 0.0
    warnings: list[str] = field(default_factory=list)
    stats: dict = field(default_factory=dict)


def _dp_align(target: list[str], asr_words: list[dict]) -> list[int | None]:
    """全局编辑距离对齐：返回每个目标词对应的 ASR 词下标（None=漏词）。"""
    m, n = len(target), len(asr_words)
    if m == 0:
        return []
    if n == 0:
        return [None] * m
    asr_norm = [str(w.get("word", "")).lower().strip() for w in asr_words]

    # 滚动数组求代价 + 方向矩阵（0=对角, 1=上(删目标词), 2=左(插 ASR 词)）
    INF = 10**9
    prev = list(range(n + 1))
    back = [[1] * (n + 1) for _ in range(m + 1)]
    for j in range(n + 1):
        back[0][j] = 2
    for i in range(1, m + 1):
        cur = [INF] * (n + 1)
        cur[0] = i
        ti = target[i - 1]
        for j in range(1, n + 1):
            subst = prev[j - 1] + (0 if ti == asr_norm[j - 1] else 1)
            dele = prev[j] + 1
            ins = cur[j - 1] + 1
            # 平局优先对角（匹配/替换），其次删目标词（漏词），最后插入
            best = subst
            d = 0
            if dele < best:
                best = dele
                d = 1
            if ins < best:
                best = ins
                d = 2
            cur[j] = best
            back[i][j] = d
        prev = cur

    mapping: list[int | None] = [None] * m
    i, j = m, n
    while i > 0 or j > 0:
        if i > 0 and j > 0 and back[i][j] == 0:
            mapping[i - 1] = j - 1
            i -= 1
            j -= 1
        elif i > 0 and (j == 0 or back[i][j] == 1):
            mapping[i - 1] = None
            i -= 1
        else:
            j -= 1
    return mapping


def _interpolate_missing(
    words: list[str],
    mapping: list[int | None],
    asr_times: list[tuple[int, int]],
    duration_ms: int,
) -> list[tuple[int, int, str]]:
    """把漏词按前后锚点插值。返回 [(startMs, endMs, kind)]，kind ∈ match/subst/interp。"""
    m = len(words)
    out: list[tuple[int, int, str]] = [(0, 0, "interp")] * m
    weights = [max(1, len(w)) for w in words]

    i = 0
    while i < m:
        if mapping[i] is not None:
            idx = mapping[i]  # type: ignore[index]
            s, e = asr_times[idx]
            # 用后一个目标的起点约束本词终点，防止 ASR 词区间过长
            next_idx = mapping[i + 1] if i + 1 < m else None
            if next_idx is not None and asr_times[next_idx][0] > s:
                e = min(e, asr_times[next_idx][0])
            if e <= s:
                e = s + 20
            out[i] = (s, e, "match")
            i += 1
            continue
        # 连续漏词段
        j = i
        while j < m and mapping[j] is None:
            j += 1
        run = list(range(i, j))
        if run:
            # 左锚点
            left_idx = None
            for k in range(i - 1, -1, -1):
                if mapping[k] is not None:
                    left_idx = k
                    break
            right_idx = None
            for k in range(j, m):
                if mapping[k] is not None:
                    right_idx = k
                    break
            if left_idx is not None and right_idx is not None:
                a = out[left_idx][1]
                b = asr_times[mapping[right_idx]][0]  # type: ignore[index]
            elif left_idx is not None:
                a = out[left_idx][1]
                b = max(a + 200 * len(run), duration_ms)
            elif right_idx is not None:
                b = asr_times[mapping[right_idx]][0]  # type: ignore[index]
                a = 0
            else:
                a, b = 0, max(duration_ms, 200 * len(run))
            if b <= a:
                b = a + 40 * len(run)
            total_w = sum(weights[k] for k in run) or len(run)
            cursor = a
            span = b - a
            for k in run:
                seg = span * weights[k] / total_w
                s = int(round(cursor))
                e = int(round(cursor + seg))
                if e <= s:
                    e = s + 10
                out[k] = (s, e, "interp")
                cursor += seg
        i = j
    return out


def _normalize_asr_words(asr_words: list[dict]) -> list[tuple[str, int, int]]:
    out: list[tuple[str, int, int]] = []
    for w in asr_words:
        word = str(w.get("word", "")).lower().strip()
        if not word:
            continue
        s = max(0, int(round(float(w.get("startMs", 0)))))
        e = max(s + 1, int(round(float(w.get("endMs", s + 1)))))
        out.append((word, s, e))
    return out


def _snap_to_vad(
    start_ms: int,
    end_ms: int,
    speech: list[dict],
    *,
    snap_ms: int = VAD_SNAP_MS,
) -> tuple[int, int, bool, bool]:
    """将句首/句尾吸附到相邻 VAD 语音段边界。返回 (start, end, snappedStart, snappedEnd)。"""
    snapped_start = False
    snapped_end = False
    best_s = None
    best_sd = snap_ms + 1
    best_e = None
    best_ed = snap_ms + 1
    for seg in speech:
        ss, se = int(seg["startMs"]), int(seg["endMs"])
        if abs(ss - start_ms) <= snap_ms and abs(ss - start_ms) < best_sd and se > start_ms - snap_ms:
            best_sd = abs(ss - start_ms)
            best_s = ss
        if abs(se - end_ms) <= snap_ms:
            best_ed = abs(se - end_ms)
            best_e = se
    if best_s is not None and best_s <= start_ms + snap_ms:
        start_ms = best_s
        snapped_start = True
    if best_e is not None and best_e >= end_ms - snap_ms:
        end_ms = best_e
        snapped_end = True
    return start_ms, end_ms, snapped_start, snapped_end


def derive_silences(speech: list[dict], duration_ms: int, *, min_gap_ms: int = MIN_SILENCE_MS) -> list[dict]:
    """由 VAD 语音段推导静音区间（含首尾静音）。"""
    segs = sorted(
        (
            (max(0, int(s["startMs"])), min(duration_ms, int(s["endMs"])))
            for s in speech
            if int(s["endMs"]) > int(s["startMs"])
        ),
        key=lambda x: x[0],
    )
    silences: list[dict] = []
    cursor = 0
    for ss, se in segs:
        if ss - cursor >= min_gap_ms:
            silences.append({"startMs": cursor, "endMs": ss})
        cursor = max(cursor, se)
    if duration_ms - cursor >= min_gap_ms:
        silences.append({"startMs": cursor, "endMs": duration_ms})
    return silences


def align_lesson(
    sentences: list[dict],
    asr_words: list[dict],
    speech: list[dict],
    duration_ms: int,
    *,
    tail_pad_ms: int = TAIL_PAD_MS,
    vad_snap_ms: int = VAD_SNAP_MS,
    min_silence_ms: int = MIN_SILENCE_MS,
) -> AlignResult:
    """对齐单课（单一口音）：返回句子边界、词级时间戳、静音区间与置信度。"""
    norm_asr = _normalize_asr_words(asr_words)
    asr_text = [w[0] for w in norm_asr]
    asr_times = [(w[1], w[2]) for w in norm_asr]

    target: list[str] = []
    owner: list[int] = []
    sentence_word_counts: list[int] = []
    for si, s in enumerate(sentences):
        ws = sentence_words(s)
        sentence_word_counts.append(len(ws))
        target.extend(ws)
        owner.extend([si] * len(ws))

    mapping = _dp_align(target, [{"word": w} for w in asr_text])
    spans = _interpolate_missing(target, mapping, asr_times, duration_ms)

    # 精确/替换（非插值）判定
    kinds: list[str] = []
    exact_count = 0
    subst_count = 0
    interp_count = 0
    for i in range(len(target)):
        idx = mapping[i]
        if idx is None:
            kinds.append("interp")
            interp_count += 1
        elif asr_text[idx] == target[i]:
            kinds.append("match")
            exact_count += 1
        else:
            kinds.append("subst")
            subst_count += 1

    result = AlignResult()
    result.silences = derive_silences(speech, duration_ms, min_gap_ms=min_silence_ms)

    # 逐句聚合词区间 → 句边界
    raw_bounds: list[tuple[int, int]] = []
    cursor = 0
    for si, s in enumerate(sentences):
        n = sentence_word_counts[si]
        if n == 0:
            # 无英文词（纯中文/符号行）：用估计位置，置信度 0
            raw_bounds.append((-1, -1))
            cursor += n
            continue
        first = cursor
        last = cursor + n - 1
        raw_bounds.append((spans[first][0], spans[last][1]))
        cursor += n

    # 处理无词句的占位（用相邻句边界插值）并保证单调
    bounds: list[list[int]] = []
    for si in range(len(sentences)):
        st, en = raw_bounds[si]
        if st < 0:
            prev_end = bounds[-1][1] if bounds else 0
            st = prev_end
            en = st + 200
        bounds.append([max(0, min(duration_ms, st)), max(0, min(duration_ms, en))])

    snapped_starts = 0
    snapped_ends = 0
    for si in range(len(sentences)):
        st, en = bounds[si]
        n_st, n_en, ss, se = _snap_to_vad(st, en, speech, snap_ms=vad_snap_ms)
        if ss:
            snapped_starts += 1
        if se:
            snapped_ends += 1
        st, en = n_st, n_en
        bounds[si][0] = max(0, min(duration_ms, st))
        bounds[si][1] = max(0, min(duration_ms, en))

    # 句尾尾垫 + 不越界（<= 下一句起点；尾垫不超过下一句起点）
    warnings: list[str] = []
    out_sentences: list[dict] = []
    for si in range(len(sentences)):
        st, en = bounds[si]
        if si + 1 < len(sentences):
            next_st = bounds[si + 1][0]
            en = min(max(en, st + 40), next_st + 50)
            # 尾垫：只补到不超过下一句起点（允许与下句起点无缝衔接）
            if en < next_st:
                en = min(next_st, en + tail_pad_ms)
        else:
            en = min(duration_ms, max(en, st + 40) + tail_pad_ms)
        if en <= st:
            en = min(duration_ms, st + 1)
        if en <= st:
            st = max(0, en - 1)
        bounds[si] = [st, en]

    # 强行单调/不越界修正（endMs <= next.startMs + 50ms）并记录降级
    for si in range(len(sentences)):
        st, en = bounds[si]
        if si + 1 < len(sentences):
            next_st = bounds[si + 1][0]
            if en > next_st:
                # 构建期硬约束（validate_pack）：相邻句不得重叠，句尾收敛到下一句起点
                if en > next_st + 50:
                    warnings.append(f"seq {sentences[si].get('seq')}: 句尾越界已收敛")
                en = next_st
            if next_st < st:
                warnings.append(f"seq {sentences[si].get('seq')}: 下一句起点早于本句")
        if en <= st:
            en = st + 1
            warnings.append(f"seq {sentences[si].get('seq')}: 句尾<=句首已修正")
        bounds[si][0] = st
        bounds[si][1] = en

        # 单句匹配率（用于逐句 conf）
        n0 = sum(sentence_word_counts[:si])
        n1 = n0 + sentence_word_counts[si]
        if n1 > n0:
            good = sum(1.0 for k in kinds[n0:n1] if k == "match") + 0.5 * sum(
                1.0 for k in kinds[n0:n1] if k == "subst"
            )
            sent_match = good / (n1 - n0)
        else:
            sent_match = 0.5
        conf = round(max(0.0, min(1.0, 0.35 + 0.65 * sent_match)), 3)
        out_sentences.append(
            {
                "seq": sentences[si].get("seq"),
                "startMs": int(bounds[si][0]),
                "endMs": int(bounds[si][1]),
                "conf": conf,
            }
        )

    # 最终单调化：保证 start[i] >= end[i-1]（零词句/吸附到同一边界时的 1ms 重叠修正）
    for si in range(1, len(bounds)):
        if bounds[si][0] < bounds[si - 1][1]:
            bounds[si][0] = bounds[si - 1][1]
            if bounds[si][1] <= bounds[si][0]:
                limit = bounds[si + 1][0] if si + 1 < len(bounds) else duration_ms
                bounds[si][1] = min(limit, bounds[si][0] + 200)
        if bounds[si][1] <= bounds[si][0]:
            bounds[si][1] = min(duration_ms, bounds[si][0] + 1)
    # 同步 out_sentences 的最终边界（out_sentences 与 bounds 顺序一致）
    for si, item in enumerate(out_sentences):
        if si < len(bounds):
            item["startMs"] = int(bounds[si][0])
            item["endMs"] = int(bounds[si][1])

    # 最终单调化：保证 start[i] >= end[i-1]（零词句/吸附到同一边界时的 1ms 重叠修正）
    for si in range(1, len(bounds)):
        if bounds[si][0] < bounds[si - 1][1]:
            bounds[si][0] = bounds[si - 1][1]
            if bounds[si][1] <= bounds[si][0]:
                limit = bounds[si + 1][0] if si + 1 < len(bounds) else duration_ms
                bounds[si][1] = min(limit, bounds[si][0] + 200)
        if bounds[si][1] <= bounds[si][0]:
            bounds[si][1] = min(duration_ms, bounds[si][0] + 1)
    # 同步 out_sentences 的最终边界（out_sentences 与 bounds 顺序一致）
    for si, item in enumerate(out_sentences):
        if si < len(bounds):
            item["startMs"] = int(bounds[si][0])
            item["endMs"] = int(bounds[si][1])

    # 词级时间戳（限定在句边界内，保证词区间单调）
    out_words: list[dict] = []
    cursor = 0
    for si, s in enumerate(sentences):
        n = sentence_word_counts[si]
        seq = s.get("seq")
        st, en = bounds[si]
        cursor += n
        prev_end = st
        for k in range(n):
            idx = cursor - n + k
            ws, we, _kind = spans[idx]
            ws = max(st, min(en - 1, ws))
            we = max(ws + 1, min(en, we))
            if ws < prev_end:
                ws = prev_end
            if we <= ws:
                we = min(en, ws + 1)
            if we <= ws:
                ws = max(st, we - 1)
            if we <= ws:
                continue
            prev_end = we
            out_words.append(
                {
                    "sentenceSeq": seq,
                    "seq": k + 1,
                    "word": target[idx],
                    "startMs": int(ws),
                    "endMs": int(we),
                }
            )

    total = len(target)
    match_rate = round((exact_count + 0.5 * subst_count) / total, 3) if total else 0.0
    # 单调性：全部句子 start < end 且 end <= next.start+50
    mono_ok = 1.0
    for si in range(len(bounds)):
        if bounds[si][1] <= bounds[si][0]:
            mono_ok -= 1.0 / max(1, len(bounds))
        if si + 1 < len(bounds) and bounds[si][1] > bounds[si + 1][0] + 50:
            mono_ok -= 1.0 / max(1, len(bounds))
    mono_ok = max(0.0, mono_ok)
    confidence = round(max(0.0, min(1.0, 0.7 * match_rate + 0.3 * mono_ok)), 3)

    result.sentences = out_sentences
    result.words = out_words
    result.confidence = confidence
    result.warnings = warnings
    result.stats = {
        "sentences": len(sentences),
        "targetWords": total,
        "asrWords": len(norm_asr),
        "exactWords": exact_count,
        "substWords": subst_count,
        "interpWords": interp_count,
        "matchRate": match_rate,
        "snappedStarts": snapped_starts,
        "snappedEnds": snapped_ends,
        "durationMs": duration_ms,
        "anchored": monotonic_ok(bounds),
    }
    return result


def monotonic_ok(bounds: list[list[int]]) -> bool:
    for i, (st, en) in enumerate(bounds):
        if st < 0 or en <= st:
            return False
        if i + 1 < len(bounds) and en > bounds[i + 1][0] + 50:
            return False
    return True

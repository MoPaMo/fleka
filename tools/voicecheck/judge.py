"""Checks what a voice says against what it should say: the words (two recognisers) and the stressed syllable of every word.

Usage: judge.py <voice> <folder with a clip per line, or batch-*.wav to cut>  -> out/<voice>.json and short mp3s
Stress: classla/Wav2Vec2BertPrimaryStressAudioFrameClassifier, trained on Croatian (Ljubešić et al., Interspeech 2025).
"""
import glob, json, os, re, subprocess, sys, time, traceback
import numpy as np

SR = 16000
HERE = os.path.dirname(os.path.abspath(__file__))
VOWELS = set("aeiou")
# Syllables that may carry the stress, where that isn't just the first. Two numbers: both are heard in standard speech.
STRESS = {"salata": [2], "televiziju": [3], "ponedjeljak": [2], "večeras": [2], "razumijem": [2], "restoran": [2], "ameriku": [2],
          "četvrtak": [2], "pomagao": [2], "lijepa": [1, 2], "velika": [1, 2], "rođendan": [1, 2], "idemo": [1, 2], "izgledaš": [1, 2],
          "odlično": [1, 2], "autobus": [1, 3], "autobusnom": [1, 3], "nedostaje": [2, 3], "planinu": [1, 2], "obitelj": [1, 2],
          "profesorica": [2, 3], "telefonu": [2, 3], "adresu": [1, 2], "ivana": [1, 2], "događa": [1, 2], "kolodvoru": [1, 3]}


def load(path, rate=SR):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-ac", "1", "-ar", str(rate), "-f", "s16le", "-"],
                         capture_output=True, check=True).stdout
    return np.frombuffer(raw, dtype=np.int16).astype(np.float32) / 32768


def words_of(text):
    return re.findall(r"[^\W\d_]+", text.lower())


def nuclei(word):
    out = []
    for i, c in enumerate(word):
        if c in VOWELS:
            out.append(i)
        elif c == "r" and len(word) > 2 and (i == 0 or word[i - 1] not in VOWELS) and (i == len(word) - 1 or word[i + 1] not in VOWELS):
            out.append(i)
    return out


def ctc_align(logp, targets, blank):
    """Viterbi: for each target its first and last frame. logp is [frames, tokens]."""
    T, N = logp.shape[0], len(targets)
    S = 2 * N + 1
    states = np.full(S, blank); states[1::2] = targets
    score = np.full(S, -np.inf); score[0] = logp[0, blank]
    if S > 1: score[1] = logp[0, states[1]]
    back = np.zeros((T, S), dtype=np.int8)
    skip_ok = np.zeros(S, bool)
    for s in range(3, S, 2): skip_ok[s] = states[s] != states[s - 2]
    for t in range(1, T):
        stay, one, two = score, np.r_[-np.inf, score[:-1]], np.r_[-np.inf, -np.inf, score[:-2]]
        two = np.where(skip_ok, two, -np.inf)
        stack = np.stack([stay, one, two]); best = stack.argmax(0)
        score = stack[best, np.arange(S)] + logp[t, states]; back[t] = best
    s = S - 1 if score[S - 1] >= score[S - 2] else S - 2
    spans = [[None, None] for _ in range(N)]
    for t in range(T - 1, -1, -1):
        if s % 2:
            k = s // 2
            spans[k][0] = t
            if spans[k][1] is None: spans[k][1] = t
        s -= int(back[t, s])
    return spans


def distance(a, b):
    d = list(range(len(b) + 1))
    for i, x in enumerate(a, 1):
        last, d[0] = d[0], i
        for j, y in enumerate(b, 1):
            last, d[j] = d[j], min(d[j] + 1, d[j - 1] + 1, last + (x != y))
    return d[-1]


def cer(said, heard):
    said, heard = " ".join(words_of(said)), " ".join(words_of(re.sub(r"\b7\b", "sedam", heard)))
    return round(distance(said, heard) / max(1, len(said)), 3)


def main():
    import torch
    from transformers import AutoFeatureExtractor, Wav2Vec2BertForAudioFrameClassification, Wav2Vec2ForCTC, Wav2Vec2Processor
    torch.set_num_threads(os.cpu_count() or 4)
    voice, folder = sys.argv[1], sys.argv[2]
    os.makedirs("out", exist_ok=True)
    lines = {r["id"]: r for r in json.load(open(os.path.join(HERE, "lines.json"), encoding="utf-8"))}

    for name in ("classla/wav2vec2-xls-r-parlaspeech-hr", "classla/wav2vec2-large-slavic-parlaspeech-hr"):
        try:
            processor, ctc = Wav2Vec2Processor.from_pretrained(name), Wav2Vec2ForCTC.from_pretrained(name).eval()
            print("recogniser", name); break
        except Exception as e:
            print(name, repr(e)[:200])
    vocab = processor.tokenizer.get_vocab(); blank = processor.tokenizer.pad_token_id
    bar = vocab.get("|", vocab.get(" "))

    def emission(x):
        with torch.inference_mode():
            inputs = processor(x, sampling_rate=SR, return_tensors="pt").input_values
            return torch.log_softmax(ctc(inputs).logits[0], -1).numpy()

    def align(x, text):
        """Every word with its start and end in seconds and the middle of each letter."""
        logp = emission(x); step = len(x) / SR / logp.shape[0]
        words, targets, owner = words_of(text), [], []
        for w, word in enumerate(words):
            if w: targets.append(bar); owner.append(None)
            for i, c in enumerate(word):
                targets.append(vocab.get(c, vocab.get("[UNK]", blank))); owner.append((w, i))
        spans = ctc_align(logp, np.array(targets), blank)
        out = [{"word": word, "at": [0.0] * len(word)} for word in words]
        for span, who in zip(spans, owner):
            if who: out[who[0]]["at"][who[1]] = (span[0] + span[1] + 1) / 2 * step
        for o in out: o["start"], o["end"] = o["at"][0], o["at"][-1]
        greedy = processor.batch_decode(torch.tensor(logp.argmax(-1))[None])[0]
        return out, greedy

    # A long recording: find each line in it and cut there.
    for batch in sorted(glob.glob(os.path.join(folder, "batch-*.wav"))):
        ids = json.load(open(batch[:-4] + ".json")); x, hi = load(batch), load(batch, 24000)
        found, _ = align(x, " ".join(lines[i]["text"] for i in ids)); k, cuts = 0, []
        for i in ids:
            n = len(words_of(lines[i]["text"])); cuts.append((found[k]["start"], found[k + n - 1]["end"])); k += n
        for j, i in enumerate(ids):
            a = (cuts[j - 1][1] + cuts[j][0]) / 2 if j else max(0, cuts[j][0] - 0.4)
            b = (cuts[j][1] + cuts[j + 1][0]) / 2 if j + 1 < len(ids) else min(len(x) / SR, cuts[j][1] + 0.6)
            subprocess.run(["ffmpeg", "-v", "error", "-y", "-ss", f"{a:.3f}", "-t", f"{b - a:.3f}", "-i", batch, os.path.join(folder, i + ".wav")], check=True)
        os.rename(batch, batch + ".done")

    clips = {i: next(iter(glob.glob(os.path.join(folder, i + ".*"))), None) for i in lines}
    clips = {i: c for i, c in clips.items() if c}
    rows = {i: {"id": i, "voice": voice, "sex": lines[i]["sex"], "text": lines[i]["text"]} for i in clips}
    audio = {i: load(c) for i, c in clips.items()}
    def save():
        json.dump(list(rows.values()), open(f"out/{voice}.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1)

    name = "classla/Wav2Vec2BertPrimaryStressAudioFrameClassifier"
    features, stress = AutoFeatureExtractor.from_pretrained(name), Wav2Vec2BertForAudioFrameClassification.from_pretrained(name).eval()
    for i, x in audio.items():
        try:
            words, greedy = align(x, rows[i]["text"])
            loud = np.nonzero(np.abs(x) > 0.02 * max(1e-6, np.abs(x).max()))[0]
            rows[i].update(seconds=round((loud[-1] - loud[0]) / SR, 2), heard_ctc=greedy, cer_ctc=cer(rows[i]["text"], greedy), stress=[])
            for k, w in enumerate(words):
                kernels = nuclei(w["word"])
                if len(kernels) < 2: continue
                a = max(w["start"] - 0.08, (words[k - 1]["end"] + w["start"]) / 2 if k else 0)
                b = min(w["end"] + 0.14, (words[k + 1]["start"] + w["end"]) / 2 if k + 1 < len(words) else len(x) / SR)
                piece = x[int(a * SR):int(b * SR)]
                with torch.inference_mode():
                    logits = stress(**features([piece], sampling_rate=SR, return_tensors="pt")).logits[0].numpy()
                on = logits.argmax(-1); best, run = None, 0
                for f in range(len(on) + 1):  # the longest stretch marked as stressed
                    if f < len(on) and on[f]: run += 1
                    else:
                        if run and (best is None or run > best[1] - best[0]): best = (f - run, f)
                        run = 0
                if best is None:
                    m = (logits[:, 1] - logits[:, 0]).argmax(); best = (m, m + 1)
                middle = a + (best[0] + best[1]) / 2 / len(on) * (b - a)
                got = 1 + min(range(len(kernels)), key=lambda n: abs(w["at"][kernels[n]] - middle))
                rows[i]["stress"].append({"word": w["word"], "got": got, "ok": got in STRESS.get(w["word"], [1]), "of": len(kernels)})
        except Exception as e:
            rows[i]["error"] = traceback.format_exc()[-600:]; print(i, repr(e))
    save(); print("stress done", time.process_time())

    try:  # A rough guess at how natural it sounds, trained on listeners' marks for other languages.
        mos = torch.hub.load("tarepan/SpeechMOS:v1.2.0", "utmos22_strong", trust_repo=True)
        for i, x in audio.items(): rows[i]["mos"] = round(float(mos(torch.tensor(x)[None], SR)), 2)
    except Exception as e: print("mos", repr(e)[:300])
    save()

    from faster_whisper import WhisperModel
    whisper = WhisperModel("large-v3", device="cpu", compute_type="int8", cpu_threads=os.cpu_count() or 4)
    for n, (i, x) in enumerate(audio.items()):
        parts, _ = whisper.transcribe(x, language="hr", beam_size=5, condition_on_previous_text=False)
        rows[i]["heard"] = "".join(p.text for p in parts).strip(); rows[i]["cer"] = cer(rows[i]["text"], rows[i]["heard"])
        if n % 4 == 0:  # Does it sound Croatian, or like a neighbour? Every fourth line, since it doubles the work.
            rows[i]["language"] = {k: round(v, 2) for k, v in whisper.detect_language(x)[2][:4]}
        save()
    os.makedirs(f"out/{voice}", exist_ok=True)
    for i, c in clips.items():
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", c, "-af", "silenceremove=start_periods=1:start_threshold=-45dB,loudnorm=I=-18:TP=-2:LRA=7",
                        "-ac", "1", "-ar", "24000", "-b:a", "48k", f"out/{voice}/{i}.mp3"], check=True)
    report(voice, list(rows.values()))


def report(voice, rows):
    words = [s for r in rows for s in r.get("stress", [])]
    mean = lambda key: round(float(np.mean([r[key] for r in rows if key in r] or [np.nan])), 3)
    print(f"## {voice}: {len(rows)} lines, words right {1 - mean('cer'):.1%} (Whisper), {1 - mean('cer_ctc'):.1%} (letters only), "
          f"stress right {sum(s['ok'] for s in words)}/{len(words)}, mos {mean('mos')}, letters a second "
          f"{np.mean([len(r['text']) / r['seconds'] for r in rows if r.get('seconds')]):.1f}")
    print("stress off:", ", ".join(f"{s['word']} {s['got']}/{s['of']}" for s in words if not s["ok"]))
    print("heard wrong:", "; ".join(f"{r['text']} -> {r['heard']}" for r in rows if r.get("cer")))
    print("language:", [r["language"] for r in rows if "language" in r][:12])


if __name__ == "__main__":
    main()

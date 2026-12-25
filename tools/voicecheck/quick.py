"""Does each voice say every word once, and how old does it sound? Letters only, by the Croatian recogniser."""
import difflib, glob, json, os, re, subprocess, sys
import numpy as np, torch
from torch import nn
from transformers import AutoProcessor, AutoModelForCTC, Wav2Vec2Model
from transformers.models.wav2vec2.modeling_wav2vec2 import Wav2Vec2PreTrainedModel

def load(path):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-ac", "1", "-ar", "16000", "-f", "s16le", "-"], capture_output=True, check=True).stdout
    return np.frombuffer(raw, dtype=np.int16).astype(np.float32) / 32768

class Head(nn.Module):
    def __init__(self, config, labels):
        super().__init__()
        self.dense, self.dropout, self.out_proj = nn.Linear(config.hidden_size, config.hidden_size), nn.Dropout(config.final_dropout), nn.Linear(config.hidden_size, labels)
    def forward(self, x): return self.out_proj(self.dropout(torch.tanh(self.dense(self.dropout(x)))))

class AgeGender(Wav2Vec2PreTrainedModel):
    """audeering's model for how old someone sounds, and whether like a woman, a man or a child. Only for this test."""
    def __init__(self, config):
        super().__init__(config)
        self.wav2vec2, self.age, self.gender = Wav2Vec2Model(config), Head(config, 1), Head(config, 3)
        self.init_weights()
    def forward(self, x):
        h = self.wav2vec2(x)[0].mean(1)
        return self.age(h), torch.softmax(self.gender(h), 1)

person = AgeGender.from_pretrained("audeering/wav2vec2-large-robust-6-ft-age-gender").eval()

name = "classla/wav2vec2-xls-r-parlaspeech-hr"
processor, ctc = AutoProcessor.from_pretrained(name), AutoModelForCTC.from_pretrained(name).eval()
clean = lambda t: " ".join(re.findall(r"[^\W\d_]+", t.lower()))
lines = {l["id"]: l["text"] for l in json.load(open(sys.argv[2]))}; page = {c["file"]: c["text"] for c in json.load(open(sys.argv[3]))}
for folder in sorted(glob.glob(sys.argv[1] + "/*")):
    texts, right, odd, ages, kinds, pace = page if folder.endswith("page") else lines, [], [], [], [], []
    for clip in sorted(glob.glob(folder + "/*.wav")):
        x = load(clip); want = clean(texts[os.path.basename(clip)[:-4]])
        with torch.inference_mode():
            ids = ctc(processor(x, sampling_rate=16000, return_tensors="pt").input_values).logits[0].argmax(-1)
            age, kind = person(torch.tensor((x - x.mean()) / (x.std() + 1e-7))[None])
        got = clean(processor.batch_decode(ids[None])[0]); ages.append(float(age) * 100); kinds.append(kind[0].numpy())
        loud = np.nonzero(np.abs(x) > 0.02 * np.abs(x).max())[0]; pace.append(len(want) / ((loud[-1] - loud[0]) / 16000))
        a, b = want.replace(" ", ""), got.replace(" ", ""); m = sum(t.size for t in difflib.SequenceMatcher(None, a, b, False).get_matching_blocks())
        right.append(m / max(len(a), len(b)))
        if len(b) > len(a) + 1 or len(b) < len(a) - 2: odd.append(f"{want} -> {got}")
    k = np.mean(kinds, 0)
    print(f"## {os.path.basename(folder)}: letters {np.mean(right):.1%}, {np.mean(pace):.1f} letters a second, sounds {np.mean(ages):.0f} years, woman {k[0]:.2f} man {k[1]:.2f} child {k[2]:.2f}", flush=True)
    for o in odd: print("ODD", os.path.basename(folder), o, flush=True)

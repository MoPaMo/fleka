"""How high each voice is, and how alike two voices sound to a model that tells speakers apart. Usage: alike.py <folder of voices>"""
import glob, itertools, os, subprocess, sys
import numpy as np, parselmouth, torch
from torch import nn
from transformers import AutoFeatureExtractor, WavLMForXVector, Wav2Vec2Model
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
name = "microsoft/wavlm-base-plus-sv"
features, model = AutoFeatureExtractor.from_pretrained(name), WavLMForXVector.from_pretrained(name).eval()
prints = {}
for folder in sorted(glob.glob(os.path.join(sys.argv[1], "*"))):
    voice, clips = os.path.basename(folder), [load(c) for c in sorted(glob.glob(folder + "/*.wav"))]
    f0 = np.concatenate([parselmouth.Sound(c.astype(np.float64), 16000).to_pitch(pitch_floor=60, pitch_ceiling=600).selected_array["frequency"] for c in clips])
    f0 = f0[f0 > 0]; both = []
    with torch.inference_mode():
        seen = [person(torch.tensor((c - c.mean()) / (c.std() + 1e-7))[None]) for c in clips]
    age, kind = np.mean([float(a) for a, _ in seen]) * 100, np.mean([k[0].numpy() for _, k in seen], 0)
    for part in range(4):  # four pieces
        x = np.concatenate(clips[part::4])[:16000 * 20]
        with torch.inference_mode(): both.append(model(**features(x, sampling_rate=16000, return_tensors="pt")).embeddings[0])
    prints[voice] = torch.nn.functional.normalize(torch.stack(both), dim=-1)
    inner = (prints[voice] @ prints[voice].T)[np.triu_indices(4, 1)].mean()
    print(f"PITCH {voice} {np.median(f0):.0f} Hz, moves {np.percentile(f0, 90) / np.percentile(f0, 10):.2f}, same voice {inner:.3f}, sounds {age:.0f} years, woman {kind[0]:.2f} man {kind[1]:.2f} child {kind[2]:.2f}", flush=True)
for a, b in itertools.combinations(prints, 2): print(f"ALIKE {a} {b} {(prints[a] @ prints[b].T).mean():.3f}")

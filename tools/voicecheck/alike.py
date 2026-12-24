"""How high each voice is, and how alike two voices sound to a model that tells speakers apart. Usage: alike.py <folder of voices>"""
import glob, itertools, os, subprocess, sys
import numpy as np, parselmouth, torch
from transformers import AutoFeatureExtractor, WavLMForXVector

def load(path):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-ac", "1", "-ar", "16000", "-f", "s16le", "-"], capture_output=True, check=True).stdout
    return np.frombuffer(raw, dtype=np.int16).astype(np.float32) / 32768

name = "microsoft/wavlm-base-plus-sv"
features, model = AutoFeatureExtractor.from_pretrained(name), WavLMForXVector.from_pretrained(name).eval()
prints = {}
for folder in sorted(glob.glob(os.path.join(sys.argv[1], "*"))):
    voice, clips = os.path.basename(folder), [load(c) for c in sorted(glob.glob(folder + "/*.wav"))]
    f0 = np.concatenate([parselmouth.Sound(c.astype(np.float64), 16000).to_pitch(pitch_floor=60, pitch_ceiling=600).selected_array["frequency"] for c in clips])
    f0 = f0[f0 > 0]; both = []
    for part in range(4):  # four pieces of about 15 seconds
        x = np.concatenate(clips[part::4])[:16000 * 20]
        with torch.inference_mode(): both.append(model(**features(x, sampling_rate=16000, return_tensors="pt")).embeddings[0])
    prints[voice] = torch.nn.functional.normalize(torch.stack(both), dim=-1)
    inner = (prints[voice] @ prints[voice].T)[np.triu_indices(4, 1)].mean()
    print(f"PITCH {voice} {np.median(f0):.0f} Hz, moves {np.percentile(f0, 90) / np.percentile(f0, 10):.2f}, same voice {inner:.3f}", flush=True)
for a, b in itertools.combinations(prints, 2): print(f"ALIKE {a} {b} {(prints[a] @ prints[b].T).mean():.3f}")

import json, os, time
import soundfile as sf
from supertonic import TTS
here = os.path.dirname(os.path.abspath(__file__))
os.makedirs("clips/supertonic", exist_ok=True)
tts = TTS()
print("voices", tts.voice_style_names, tts.sample_rate)
styles = {"f": tts.get_voice_style("F1"), "m": tts.get_voice_style("M1")}
t0 = time.time()
for r in json.load(open(os.path.join(here, "lines.json"), encoding="utf-8")):
    wav, seconds = tts.synthesize(r["text"], voice_style=styles[r["sex"]], lang="hr", speed=1.0, total_steps=12)
    sf.write(f"clips/supertonic/{r['id']}.wav", wav.squeeze(), tts.sample_rate)
print("took", round(time.time() - t0, 1), "s")
total = sum(os.path.getsize(os.path.join(d, f)) for d, _, fs in os.walk(tts.model_dir) for f in fs)
print("model on disk", round(total / 1e6), "MB")

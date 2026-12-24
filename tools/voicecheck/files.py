"""Fetches the Core ML version of Supertonic at the version the app uses. Prints the size and fingerprint of every voice."""
import hashlib, os, sys, urllib.request
BASE = "https://huggingface.co/FluidInference/supertonic-3-coreml/resolve/2b5b939dfa1bca362c5212dcafeb8aadde90b1bc/"
MODELS = ["DurationPredictor_v2", "TextEncoder_v2", "VectorEstimatorVariants/VectorEstimator_v2_L128_int8", "Vocoder"]
files = [f"{m}.mlmodelc/{f}" for m in MODELS for f in ("analytics/coremldata.bin", "coremldata.bin", "model.mil", "weights/weight.bin")]
files += ["tts.json", "unicode_indexer.json"] + [f"voice_styles/{s}{n}.json" for s in "FM" for n in range(1, 6)]
for f in files:
    data = urllib.request.urlopen(BASE + f, timeout=180).read(); path = os.path.join(sys.argv[1], f)
    os.makedirs(os.path.dirname(path), exist_ok=True); open(path, "wb").write(data)
    if f.startswith("voice"): print("FILE", f, len(data), hashlib.sha256(data).hexdigest())

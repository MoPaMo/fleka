"""Reads the test lines with the Croatian voice that ships with Apple's systems (macOS runner)."""
import json, os, subprocess
here = os.path.dirname(os.path.abspath(__file__))
os.makedirs("clips/apple", exist_ok=True)
for r in json.load(open(os.path.join(here, "lines.json"), encoding="utf-8")):
    subprocess.run(["say", "-v", "Lana", "-o", "x.aiff", r["text"]], check=True)
    subprocess.run(["afconvert", "-f", "WAVE", "-d", "LEI16@22050", "-c", "1", "x.aiff", f"clips/apple/{r['id']}.wav"], check=True)

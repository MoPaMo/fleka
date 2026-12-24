"""Two requests to Gemini's speech model, one per voice, with a line per paragraph. judge.py cuts them."""
import base64, io, json, os, sys, time, urllib.error, urllib.request, wave
KEY, MODEL = os.environ["GEMINI_API_KEY"], "gemini-3.8-flash-tts"
here = os.path.dirname(os.path.abspath(__file__))
os.makedirs("clips/gemini", exist_ok=True)
rows = json.load(open(os.path.join(here, "lines.json"), encoding="utf-8"))
STYLE = "clear, friendly and unhurried, like a teacher from Zagreb reading standard Croatian to learners"

def post(url, body):
    req = urllib.request.Request(url, data=json.dumps(body).encode(), method="POST",
                                 headers={"Content-Type": "application/json", "x-goog-api-key": KEY})
    try:
        with urllib.request.urlopen(req, timeout=300) as r:
            return json.loads(r.read().decode()), None
    except urllib.error.HTTPError as e:
        return None, f"HTTP {e.code}: {e.read().decode(errors='replace')[:600]}"

def find_audio(o):
    """The longest base64 string next to an audio type, wherever this API version puts it."""
    best = None
    if isinstance(o, dict):
        data = o.get("data")
        if isinstance(data, str) and len(data) > 1000: best = data
        for v in o.values():
            x = find_audio(v)
            if x and (not best or len(x) > len(best)): best = x
    elif isinstance(o, list):
        for v in o:
            x = find_audio(v)
            if x and (not best or len(x) > len(best)): best = x
    return best

def speak(text, voice):
    a = {"model": MODEL, "input": [{"type": "user_input", "content": [{"type": "text", "text": text,
          "annotations": [{"type": "speech_metadata", "style": STYLE}]}]}],
         "response_format": {"type": "audio"}, "generation_config": {"speech_config": [{"voice": voice}]}}
    got, err = post("https://generativelanguage.googleapis.com/v1beta/interactions", a)
    if err:
        print("interactions:", err)
        b = {"contents": [{"parts": [{"text": text}]}], "generationConfig": {"responseModalities": ["AUDIO"],
             "speechConfig": {"voiceConfig": {"prebuiltVoiceConfig": {"voiceName": voice}}}}}
        got, err = post(f"https://generativelanguage.googleapis.com/v1beta/models/{MODEL}:generateContent", b)
    if err: sys.exit("generateContent: " + err)
    raw = base64.b64decode(find_audio(got))
    print(voice, len(raw), "bytes", {k: v for k, v in got.items() if "sage" in k})
    if raw[:4] != b"RIFF":
        box = io.BytesIO()
        with wave.open(box, "wb") as w:
            w.setnchannels(1); w.setsampwidth(2); w.setframerate(24000); w.writeframes(raw)
        raw = box.getvalue()
    return raw

for sex, voice in (("f", "Erinome"), ("m", "Iapetus")):
    mine = [r for r in rows if r["sex"] == sex]
    open(f"clips/gemini/batch-{sex}.wav", "wb").write(speak("\n\n".join(r["text"] for r in mine), voice))
    json.dump([r["id"] for r in mine], open(f"clips/gemini/batch-{sex}.json", "w"))
    time.sleep(8)

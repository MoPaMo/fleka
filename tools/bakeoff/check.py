#!/usr/bin/env python3
"""Sends the app's own requests to Gemini, then checks whether it hears a learner's mistakes, and whether Live speaks Croatian."""
import asyncio, base64, io, json, os, re, sys, time, wave
from concurrent.futures import ThreadPoolExecutor
import urllib.error, urllib.request

KEY = os.environ["GEMINI_API_KEY"]
BASE = "https://generativelanguage.googleapis.com/v1beta/"
OUT = sys.argv[1]
os.makedirs(OUT, exist_ok=True)


def post(path, body, tries=4):
    data, delay = json.dumps(body).encode(), 6.0
    for attempt in range(tries):
        req = urllib.request.Request(BASE + path, data=data, method="POST",
                                     headers={"Content-Type": "application/json", "x-goog-api-key": KEY})
        t0 = time.time()
        try:
            with urllib.request.urlopen(req, timeout=120) as r:
                return json.loads(r.read().decode()), time.time() - t0, None
        except urllib.error.HTTPError as e:
            detail = e.read().decode(errors="replace")
            if e.code == 429 and re.search(r"per ?day", detail, re.I):
                return None, 0, "DAILY " + (re.search(r"limit: (\d+)", detail) or [0, "?"])[1]
            if e.code in (429, 500, 503) and attempt < tries - 1:
                m = re.search(r"retry in ([\d.]+)s", detail)
                time.sleep(min(float(m.group(1)) + 1, 70) if m else delay); delay *= 2
                continue
            return None, 0, f"HTTP {e.code}: {detail[:300]}"
        except Exception as e:
            if attempt == tries - 1:
                return None, 0, f"{type(e).__name__}: {e}"
            time.sleep(delay); delay *= 2
    return None, 0, "gave up"


def text(payload):
    parts = payload["candidates"][0]["content"]["parts"]
    return "".join(p.get("text", "") for p in parts if not p.get("thought"))


def save(name, value):
    with open(os.path.join(OUT, name + ".json"), "w", encoding="utf-8") as f:
        json.dump(value, f, ensure_ascii=False, indent=1)


def run(model, rows):
    out = []
    for row in rows:
        payload, seconds, err = post(f"models/{model}:generateContent", row["body"])
        item = {"id": row["id"], "note": row["note"], "seconds": round(seconds, 1), "error": err}
        if payload:
            try:
                item["answer"] = json.loads(text(payload))
            except Exception as e:
                item["error"] = f"unreadable: {e}"
            item["usage"] = payload.get("usageMetadata", {})
        out.append(item)
        save("text-" + model, out)
        print(model, row["id"], err or "ok", flush=True)
        if err and err.startswith("DAILY"):
            break
        time.sleep(4.2)


WRONG = ["Pijem kava.", "Ana gleda pas.", "Idem u Zagrebu.", "Živim u Berlin.", "Ana je spavao.", "Želim čašu vino.", "Imam crni psa.",
         "Ivan čeka baka.", "Pivo je hladna.", "Dva kave, molim.", "Ne pomažem Gorana.", "Vidim ljudi na trgu.", "Danas brijem se.",
         "Boli mi glava."]
RIGHT = ["Pijem kavu.", "Živim u Berlinu.", "Ana je spavala.", "Dvije kave, molim.", "Boli me glava.", "Vidim ljude na trgu."]


def speak(sentence):
    """(wav, who) spoken by Gemini, or by a Croatian Microsoft voice if that isn't available."""
    body = {"contents": [{"parts": [{"text": sentence}]}],
            "generationConfig": {"responseModalities": ["AUDIO"],
                                 "speechConfig": {"voiceConfig": {"prebuiltVoiceConfig": {"voiceName": "Kore"}}}}}
    payload, seconds, err = post("models/gemini-3.8-flash-lite-tts:generateContent", body, tries=2)
    if payload:
        try:
            part = payload["candidates"][0]["content"]["parts"][0]["inlineData"]
            raw = base64.b64decode(part["data"])
            if raw[:4] != b"RIFF":
                box = io.BytesIO()
                with wave.open(box, "wb") as w:
                    w.setnchannels(1); w.setsampwidth(2); w.setframerate(24000); w.writeframes(raw)
                raw = box.getvalue()
            return raw, "audio/wav", "gemini-3.8-flash-lite-tts", round(seconds, 1), None
        except Exception as e:
            err = f"{type(e).__name__}: {e}"
    import edge_tts
    box = io.BytesIO()
    async def go():
        async for chunk in edge_tts.Communicate(sentence, "hr-HR-GabrijelaNeural", rate="-15%").stream():
            if chunk["type"] == "audio":
                box.write(chunk["data"])
    asyncio.run(go())
    return box.getvalue(), "audio/mp3", "edge hr-HR-GabrijelaNeural", 0, err


def hearing():
    clips, stop = [], None
    for sentence in WRONG + RIGHT:
        raw, mime, who, seconds, err = speak(sentence)
        clips.append((sentence, raw, mime, who, seconds, err))
        time.sleep(1)
    save("tts", [{"sentence": s, "by": w, "bytes": len(r), "seconds": sec, "error": e} for s, r, m, w, sec, e in clips])
    ask = ("A learner of Croatian says one sentence. Write down exactly what you hear, word for word, in Croatian spelling. Learners get "
           "endings, genders and word order wrong. Keep every mistake as it was spoken: never correct anything. Return only the sentence.")
    def listen(model):
        out = []
        for sentence, raw, mime, who, _, _ in clips:
            body = {"contents": [{"role": "user", "parts": [{"text": ask}, {"inlineData": {"mimeType": mime, "data": base64.b64encode(raw).decode()}}]}],
                    "generationConfig": {"temperature": 0.0}}
            payload, seconds, err = post(f"models/{model}:generateContent", body)
            out.append({"said": sentence, "voice": who, "heard": text(payload).strip() if payload else None, "seconds": round(seconds, 1), "error": err})
            save("hearing-" + model, out)
            print(model, "heard", sentence, "as", out[-1]["heard"], err or "", flush=True)
            time.sleep(4.2)
    with ThreadPoolExecutor(2) as pool:
        list(pool.map(listen, ["gemini-3.1-flash-lite", "gemini-3.5-flash-lite"]))


LIVE = ["Bok, bako! Danas sam umoran jer puno učim.", "Učim hrvatski. Moja cura je iz Hrvatske.", "Jučer sam bila u kinu i film je bio dobar."]


async def live(model):
    import websockets
    url = "wss://generativelanguage.googleapis.com/ws/google.ai.generativelanguage.v1beta.GenerativeService.BidiGenerateContent?key=" + KEY
    system = ("You are Baka Mara, a warm Croatian grandma talking with a learner who has finished 24 chapters of the course Easy Croatian. Speak only "
              "Croatian (standard, ijekavian), slowly, in short sentences with very common words. React to what they said and ask one short question.")
    out = {"model": model, "turns": []}
    async with websockets.connect(url, max_size=None, open_timeout=30) as ws:
        await ws.send(json.dumps({"setup": {"model": "models/" + model, "generationConfig": {"responseModalities": ["AUDIO"]},
                                            "systemInstruction": {"parts": [{"text": system}]}, "outputAudioTranscription": {}}}))
        out["setup"] = str(json.loads(await asyncio.wait_for(ws.recv(), 30)))[:300]
        for said in LIVE:
            t0, first, heard, size = time.time(), None, "", 0
            await ws.send(json.dumps({"clientContent": {"turns": [{"role": "user", "parts": [{"text": said}]}], "turnComplete": True}}))
            while True:
                message = json.loads(await asyncio.wait_for(ws.recv(), 40))
                content = message.get("serverContent", {})
                heard += content.get("outputTranscription", {}).get("text", "")
                for part in content.get("modelTurn", {}).get("parts", []):
                    if "inlineData" in part:
                        first = first or time.time() - t0
                        size += len(part["inlineData"]["data"]) * 3 // 4
                if content.get("turnComplete"):
                    break
            out["turns"].append({"you": said, "grandma": heard, "first_sound_s": round(first or 0, 2), "audio_s": round(size / 48000, 1)})
            save("live-" + model, out)
    return out


def main():
    rows = [json.loads(line) for line in open(os.path.join(os.path.dirname(__file__), "requests.jsonl"), encoding="utf-8")]
    few = [r for r in rows if r["id"] in ("W2 W7 W14 W15 W17 W18 W29 W30 W32 W36 R1 R3 R4 R6 R7 R8 G7 G8".split())]
    with ThreadPoolExecutor(4) as pool:
        jobs = [pool.submit(run, "gemini-3.1-flash-lite", rows), pool.submit(run, "gemini-3.5-flash-lite", rows), pool.submit(run, "gemini-3.8-flash", few)]
        for job in jobs:
            try:
                job.result()
            except Exception as e:
                print("failed:", repr(e), flush=True)
    for step in (hearing,):
        try:
            step()
        except Exception as e:
            save("hearing-failed", repr(e)); print("failed:", repr(e), flush=True)
    for model in ("gemini-3.8-live",):
        try:
            print(asyncio.run(live(model)), flush=True)
        except Exception as e:
            save("live-failed", repr(e)); print("live failed:", repr(e), flush=True)


main()

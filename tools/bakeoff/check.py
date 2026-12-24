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


def speak(sentence, voice="hr-HR-GabrijelaNeural"):
    """Read out word for word by a Croatian Microsoft voice: Gemini's own voice might correct a mistake while speaking."""
    import edge_tts
    box = io.BytesIO()
    async def go():
        async for chunk in edge_tts.Communicate(sentence, voice, rate="-15%").stream():
            if chunk["type"] == "audio":
                box.write(chunk["data"])
    asyncio.run(go())
    return box.getvalue(), "audio/mp3", voice, 0, None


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


TALK = ["Bok, bako! Danas sam umoran.", "Jučer sam pio kava u gradu.", "Moja cura živi u Zagreb.", "Moja mama je radio jučer.",
        "Vidio sam Ana u kinu.", "Imam brata, ali nemam sestra.", "Kako si ti, bako?"]


def pcm(mp3):
    import subprocess
    return subprocess.run(["ffmpeg", "-loglevel", "error", "-i", "pipe:0", "-f", "s16le", "-ar", "16000", "-ac", "1", "pipe:1"],
                          input=mp3, stdout=subprocess.PIPE, check=True).stdout


async def live(model, clips):
    import websockets
    url = "wss://generativelanguage.googleapis.com/ws/google.ai.generativelanguage.v1beta.GenerativeService.BidiGenerateContent?key=" + KEY
    system = ("You are Baka Mara, a warm Croatian grandma talking with a learner who has finished 24 chapters of the course Easy Croatian. Speak only "
              "standard Croatian (ijekavian), slowly, at most two short sentences with very common words. The learner gets endings wrong. When they do, "
              "first say their sentence back correctly, as part of your reaction, without explaining it. Then react and ask one short question.")
    out = {"model": model, "turns": []}
    async with websockets.connect(url, max_size=None, open_timeout=30) as ws:
        await ws.send(json.dumps({"setup": {"model": "models/" + model, "generationConfig": {"responseModalities": ["AUDIO"]},
                                            "systemInstruction": {"parts": [{"text": system}]}, "outputAudioTranscription": {},
                                            "inputAudioTranscription": {}}}))
        out["setup"] = str(json.loads(await asyncio.wait_for(ws.recv(), 30)))[:300]
        for said, raw in clips:
            async def talk():
                sound = raw + b"\0" * 32000 * 3  # three seconds of silence, so it notices the end
                for i in range(0, len(sound), 3200):
                    piece = base64.b64encode(sound[i:i + 3200]).decode()
                    await ws.send(json.dumps({"realtimeInput": {"audio": {"data": piece, "mimeType": "audio/pcm;rate=16000"}}}))
                    await asyncio.sleep(0.1)
            t0, first, heard, reply, size = time.time(), None, "", "", 0
            speaking = asyncio.create_task(talk())
            try:
                while True:
                    message = json.loads(await asyncio.wait_for(ws.recv(), 40))
                    content = message.get("serverContent", {})
                    heard += content.get("inputTranscription", {}).get("text", "")
                    reply += content.get("outputTranscription", {}).get("text", "")
                    for part in content.get("modelTurn", {}).get("parts", []):
                        if "inlineData" in part:
                            first = first or time.time() - t0
                            size += len(part["inlineData"]["data"]) * 3 // 4
                    if content.get("turnComplete"):
                        break
            except asyncio.TimeoutError:
                reply += " [no end]"
            await speaking
            out["turns"].append({"said": said, "transcript": heard, "grandma": reply, "after_speech_s": round((first or 0) - len(raw) / 32000, 2),
                                 "audio_s": round(size / 48000, 1)})
            save("talk-" + model, out)
            print(out["turns"][-1], flush=True)
            await asyncio.sleep(max(0, size / 48000 - 1))  # let her finish
    return out


def main():
    rows = [json.loads(line) for line in open(os.path.join(os.path.dirname(__file__), "requests.jsonl"), encoding="utf-8")]
    with ThreadPoolExecutor(2) as pool:
        jobs = [pool.submit(run, model, rows) for model in ("gemini-3.1-flash-lite", "gemini-3.5-flash-lite")]
        try:
            clips = [(said, pcm(speak(said, "hr-HR-SreckoNeural")[0])) for said in TALK]
            asyncio.run(live("gemini-3.8-live", clips))
        except Exception as e:
            save("live-failed", repr(e)); print("live failed:", repr(e), flush=True)
        for job in jobs:
            try:
                job.result()
            except Exception as e:
                print("failed:", repr(e), flush=True)
    try:
        hearing()
    except Exception as e:
        save("hearing-failed", repr(e)); print("failed:", repr(e), flush=True)


main()

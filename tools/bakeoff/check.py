#!/usr/bin/env python3
"""Temporary: one sheet of 123 learner sentences for every free model behind the Gemini key."""
import json, os, re, sys, time, urllib.error, urllib.request

KEY, OUT = os.environ["GEMINI_API_KEY"], sys.argv[1]
BASE = "https://generativelanguage.googleapis.com/v1beta/"
os.makedirs(OUT, exist_ok=True)


def call(path, body=None, tries=3, limit=240):
    req = urllib.request.Request(BASE + path, data=json.dumps(body).encode() if body else None,
                                 headers={"Content-Type": "application/json", "x-goog-api-key": KEY})
    for attempt in range(tries):
        t0 = time.time()
        try:
            with urllib.request.urlopen(req, timeout=limit) as r:
                return json.loads(r.read().decode()), round(time.time() - t0, 1), None
        except urllib.error.HTTPError as e:
            detail = e.read().decode(errors="replace")
            if e.code in (429, 500, 503) and attempt < tries - 1 and not re.search(r"per ?day", detail, re.I):
                time.sleep(30 * (attempt + 1)); continue
            return None, 0, f"HTTP {e.code}: {detail[:500]}"
        except Exception as e:
            if attempt == tries - 1: return None, 0, repr(e)
            time.sleep(20)
    return None, 0, "gave up"


from concurrent.futures import ThreadPoolExecutor

rows = [json.loads(l) for l in open(os.path.join(os.path.dirname(__file__), "requests.jsonl"), encoding="utf-8")]


def run(model):
    out = []
    for row in [r for r in rows if r["model"] == model]:
        data, seconds, err = call(f"models/{model}:generateContent", row["body"], limit=90)
        item = {"id": row["id"], "note": row["note"], "seconds": seconds, "error": err}
        if data:
            try:
                parts = data["candidates"][0]["content"]["parts"]
                item["answer"] = json.loads("".join(p.get("text", "") for p in parts if not p.get("thought")))
            except Exception as e:
                item["error"] = repr(e)
        out.append(item)
        json.dump(out, open(f"{OUT}/single-{model}.json", "w"), ensure_ascii=False, indent=1)
        print(model, row["id"], seconds, (err or "ok")[:300], flush=True)
        if err and "429" in err: break
        time.sleep(4.2)


with ThreadPoolExecutor(2) as pool:
    list(pool.map(run, ["gemini-3.1-flash-lite", "gemini-4-hydrogen"]))

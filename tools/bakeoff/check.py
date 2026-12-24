#!/usr/bin/env python3
"""Temporary: one sheet of 123 learner sentences for every free model behind the Gemini key."""
import json, os, re, sys, time, urllib.error, urllib.request

KEY, OUT = os.environ["GEMINI_API_KEY"], sys.argv[1]
BASE = "https://generativelanguage.googleapis.com/v1beta/"
os.makedirs(OUT, exist_ok=True)


def call(path, body=None):
    req = urllib.request.Request(BASE + path, data=json.dumps(body).encode() if body else None,
                                 headers={"Content-Type": "application/json", "x-goog-api-key": KEY})
    for attempt in range(5):
        t0 = time.time()
        try:
            with urllib.request.urlopen(req, timeout=600) as r:
                return json.loads(r.read().decode()), round(time.time() - t0, 1), None
        except urllib.error.HTTPError as e:
            detail = e.read().decode(errors="replace")
            if e.code in (429, 500, 503) and attempt < 4 and not re.search(r"per ?day", detail, re.I):
                time.sleep(30 * (attempt + 1)); continue
            return None, 0, f"HTTP {e.code}: {detail[:500]}"
        except Exception as e:
            if attempt == 4: return None, 0, repr(e)
            time.sleep(20)
    return None, 0, "gave up"


names, token = [], ""
while True:
    page, _, err = call("models?pageSize=200" + (f"&pageToken={token}" if token else ""))
    if not page: names.append("error " + str(err)); break
    names += [m["name"][7:] + " | " + ",".join(m.get("supportedGenerationMethods", [])) for m in page.get("models", [])]
    token = page.get("nextPageToken", "")
    if not token: break
open(OUT + "/models.txt", "w").write("\n".join(names))

sheet = open(os.path.join(os.path.dirname(__file__), "sentences.txt"), encoding="utf-8").read()
wanted = [n.split(" | ")[0] for n in names if re.match(r"gemma-[4-9].*it \|", n)] + ["gemini-3.1-flash-lite", "gemini-3.5-flash-lite", "gemini-3.8-flash"]
for model in wanted:
    generation = {"temperature": 0.1, "maxOutputTokens": 30000}
    if model.startswith("gemini"): generation["thinkingConfig"] = {"thinkingLevel": "low"}
    data, seconds, err = call(f"models/{model}:generateContent", {"contents": [{"role": "user", "parts": [{"text": sheet}]}], "generationConfig": generation})
    text = ""
    if data:
        parts = data.get("candidates", [{}])[0].get("content", {}).get("parts", [])
        text = "".join(p.get("text", "") for p in parts if not p.get("thought"))
    json.dump({"model": model, "seconds": seconds, "error": err, "usage": (data or {}).get("usageMetadata"), "text": text},
              open(f"{OUT}/sheet-{model}.json", "w"), ensure_ascii=False, indent=1)
    print(model, seconds, err or "ok", len(text), flush=True)
    time.sleep(5)

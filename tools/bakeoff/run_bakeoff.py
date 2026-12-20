#!/usr/bin/env python3
"""Grading bake-off: run Croatian learner sentences through Gemini models and score them.

Usage:
  GEMINI_API_KEY=... python3 -I tools/bakeoff/run_bakeoff.py \
      --models gemini-3.5-flash,gemini-3.1-flash-lite --out results/bakeoff
  python3 -I tools/bakeoff/run_bakeoff.py --mock mock.json --models m1 --out /tmp/x   # offline test

Standard library only. Writes <out>/<date>.json (raw) and <out>/<date>.md (report).
"""
import argparse
import datetime as dt
import json
import os
import re
import sys
import threading
import time
from concurrent.futures import ThreadPoolExecutor
import urllib.error
import urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
API = "https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent"

CATEGORIES = ["case", "agreement", "verb_form", "aspect", "clitic_order", "preposition",
              "negation", "spelling", "word_choice", "other"]
# Categories that count as the same diagnosis when scoring.
EQUIVALENT = [{"case", "preposition"}, {"negation", "verb_form"}, {"clitic_order", "word_order"},
              {"spelling"}, {"agreement"}, {"aspect"}, {"word_choice"}, {"other"}]

SCHEMA = {
    "type": "OBJECT",
    "properties": {
        "is_correct": {"type": "BOOLEAN"},
        "corrected": {"type": "STRING"},
        "errors": {
            "type": "ARRAY",
            "items": {
                "type": "OBJECT",
                "properties": {
                    "wrong": {"type": "STRING"},
                    "right": {"type": "STRING"},
                    "category": {"type": "STRING", "enum": CATEGORIES},
                    "explanation": {"type": "STRING"},
                    "ec_chapter": {"type": "INTEGER", "nullable": True},
                },
                "required": ["wrong", "right", "category", "explanation"],
            },
        },
    },
    "required": ["is_correct", "corrected", "errors"],
}


def norm(s):
    s = (s or "").strip().lower()
    s = re.sub(r"[.!?,;:\"“”„']", "", s)
    return re.sub(r"\s+", " ", s).strip()


def contains_phrase(haystack, phrase):
    """True if the words of phrase appear consecutively in haystack (whole words only)."""
    h, p = norm(haystack).split(), norm(phrase).split()
    return bool(p) and any(h[i:i + len(p)] == p for i in range(len(h) - len(p) + 1))


def same_category(a, b):
    return any(a in g and b in g for g in EQUIVALENT)


def thinking_config(model):
    if model.startswith("gemini-3"):
        return {"thinkingLevel": "low"}
    if model.startswith("gemini-2.5-flash"):
        return {"thinkingBudget": 0}
    return None


class DailyQuota(Exception):
    """The model's free-tier daily request limit is used up."""


def call_gemini(model, system, user, key, use_thinking=True, tries=6):
    gen = {"temperature": 0.1, "responseMimeType": "application/json", "responseSchema": SCHEMA}
    tc = thinking_config(model) if use_thinking else None
    if tc:
        gen["thinkingConfig"] = tc
    body = {
        "systemInstruction": {"parts": [{"text": system}]},
        "contents": [{"role": "user", "parts": [{"text": user}]}],
        "generationConfig": gen,
    }
    data = json.dumps(body).encode()
    delay = 5.0
    for attempt in range(tries):
        req = urllib.request.Request(API.format(model=model), data=data, method="POST",
                                     headers={"Content-Type": "application/json", "x-goog-api-key": key})
        t0 = time.time()
        try:
            with urllib.request.urlopen(req, timeout=120) as r:
                payload = json.loads(r.read().decode())
            return payload, time.time() - t0, None
        except urllib.error.HTTPError as e:
            detail = e.read().decode(errors="replace")[:4000]
            if e.code == 400 and tc and "thinking" in detail.lower():
                return call_gemini(model, system, user, key, use_thinking=False, tries=tries)
            if e.code == 429 and re.search(r"per ?day", detail, re.I):
                m = re.search(r"limit: (\d+)", detail)
                raise DailyQuota(m.group(1) if m else "?")
            if e.code in (429, 500, 503) and attempt < tries - 1:
                m = re.search(r"retry in ([\d.]+)s", detail) or re.search(r'"retryDelay":\s*"(\d+)', detail)
                time.sleep(min(float(m.group(1)) + 1, 90) if m else delay)
                delay = min(delay * 2, 60)
                continue
            return None, time.time() - t0, f"HTTP {e.code}: {detail[:300]}"
        except Exception as e:  # network errors
            if attempt < tries - 1:
                time.sleep(delay)
                delay = min(delay * 2, 60)
                continue
            return None, time.time() - t0, f"{type(e).__name__}: {e}"
    return None, 0.0, "gave up"


def extract(payload):
    try:
        parts = payload["candidates"][0]["content"]["parts"]
        text = "".join(p.get("text", "") for p in parts if not p.get("thought"))
        return json.loads(text), None
    except Exception as e:
        return None, f"unparseable: {type(e).__name__}"


def score_item(item, parsed):
    gold_errors = item["errors"]
    is_error_item = bool(gold_errors)
    if parsed is None:
        return {"valid": False, "is_error_item": is_error_item}
    model_errors = parsed.get("errors") or []
    flagged = (not parsed.get("is_correct", True)) or bool(model_errors)
    corrected = parsed.get("corrected", "")
    out = {"valid": True, "is_error_item": is_error_item, "flagged": flagged,
           "corrected": corrected, "model_errors": model_errors}
    if is_error_item:
        out["exact"] = norm(corrected) in {norm(g) for g in item["gold"]}
        fixed = [e for e in gold_errors
                 if contains_phrase(corrected, e["right"])
                 and (contains_phrase(e["right"], e["wrong"]) or not contains_phrase(corrected, e["wrong"]))]
        out["edit_recall"] = len(fixed) / len(gold_errors)
        hits = sum(1 for g in gold_errors if any(same_category(g["category"], m.get("category", "")) for m in model_errors))
        out["category_recall"] = hits / len(gold_errors)
    else:
        out["false_alarm"] = flagged
        out["overedit"] = norm(corrected) != norm(item["text"])
    return out


def summarize(rows):
    rows = [r for r in rows if not r.get("skipped")]
    errs = [r for r in rows if r["score"]["is_error_item"]]
    oks = [r for r in rows if not r["score"]["is_error_item"]]
    valid = [r for r in rows if r["score"]["valid"]]

    def mean(xs):
        return sum(xs) / len(xs) if xs else 0.0

    return {
        "n": len(rows),
        "valid_json": len(valid) / len(rows) if rows else 0.0,
        "detected": mean([1.0 if r["score"].get("flagged") else 0.0 for r in errs]),
        "exact_fix": mean([1.0 if r["score"].get("exact") else 0.0 for r in errs]),
        "edit_recall": mean([r["score"].get("edit_recall", 0.0) for r in errs]),
        "category_recall": mean([r["score"].get("category_recall", 0.0) for r in errs]),
        "false_alarms": mean([1.0 if r["score"].get("false_alarm") else 0.0 for r in oks]),
        "latency_s": mean([r["latency"] for r in rows]),
        "output_tokens": sum(r.get("usage", {}).get("candidatesTokenCount", 0)
                             + r.get("usage", {}).get("thoughtsTokenCount", 0) for r in rows),
    }


def pct(x):
    return f"{100 * x:.0f}%"


def write_report(path, results):
    lines = ["# Grading bake-off", "", f"Run {results['run_at']}, {results['n_items']} sentences.", "",
             "| Model | Graded | Valid JSON | Errors detected | Exact fix | Edits fixed | Right category | False alarms on correct | Avg latency | Free-tier daily limit |",
             "| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |"]
    for model, res in results["models"].items():
        s = res["summary"]
        quota = res.get("daily_limit") or "not hit"
        lines.append(f"| {model} | {s['n']} | {pct(s['valid_json'])} | {pct(s['detected'])} | {pct(s['exact_fix'])} | "
                     f"{pct(s['edit_recall'])} | {pct(s['category_recall'])} | {pct(s['false_alarms'])} | {s['latency_s']:.1f} s | {quota} |")
    lines += ["", "Detected and exact fix: higher is better. False alarms: lower is better.", ""]
    for model, res in results["models"].items():
        lines += [f"## {model}", "", "| Item | Learner | Model's correction | Explanations |", "| --- | --- | --- | --- |"]
        for r in res["rows"]:
            if r.get("skipped"):
                continue
            sc = r["score"]
            if not sc["valid"]:
                lines.append(f"| {r['id']} | {r['text']} | ERROR: {r.get('error', 'invalid')} | |")
                continue
            mark = ""
            if sc["is_error_item"]:
                mark = " ✓" if sc.get("exact") else " ✗"
            elif sc.get("false_alarm"):
                mark = " ⚠ false alarm"
            expl = "; ".join(f"{e.get('wrong')}→{e.get('right')} ({e.get('category')}): {e.get('explanation')}"
                             for e in sc.get("model_errors", []))
            lines.append(f"| {r['id']} | {r['text']} | {sc.get('corrected', '')}{mark} | {expl.replace('|', '/')} |")
        lines.append("")
    with open(path, "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")


def run_model(model, items, template, key, mock, sleep_s, results, lock, save):
    rows = []
    with lock:
        results["models"][model] = {"summary": summarize(rows), "rows": rows}
    for item in items:
        system = template.replace("{max_chapter}", str(item["max_chapter"]))
        user = json.dumps({"learner_sentence": item["text"], "intended_meaning": item["intent"],
                           "chapters_done": item["max_chapter"]}, ensure_ascii=False)
        row = {"id": item["id"], "text": item["text"]}
        err, usage, latency, parsed = None, {}, 0.0, None
        if mock is not None:
            parsed = mock.get(f"{model}::{item['id']}")
        else:
            try:
                payload, latency, err = call_gemini(model, system, user, key)
            except DailyQuota as q:
                with lock:
                    results["models"][model]["daily_limit"] = f"{q.args[0]} requests"
                print(f"{model}: free-tier daily limit ({q.args[0]}) reached after {len(rows)} items", flush=True)
                save()
                return
            if payload is not None:
                parsed, err = extract(payload)
                usage = payload.get("usageMetadata", {})
            time.sleep(sleep_s)
        row.update({"latency": latency, "usage": usage, "raw": parsed, "score": score_item(item, parsed)})
        if err:
            row["error"] = err
        with lock:
            rows.append(row)
            results["models"][model]["summary"] = summarize(rows)
        save()
        print(f"{time.strftime('%H:%M:%S')} {model} {item['id']}: {'ok' if parsed else err}", flush=True)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--models", required=True)
    ap.add_argument("--testset", default=os.path.join(HERE, "testset.jsonl"))
    ap.add_argument("--prompt", default=os.path.join(HERE, "grader_prompt.md"))
    ap.add_argument("--out", required=True)
    ap.add_argument("--sleep", type=float, default=4.0, help="pause between calls (free-tier rate limits)")
    ap.add_argument("--mock", help="JSON file {\"model::id\": response_object} for offline tests")
    args = ap.parse_args()

    items = [json.loads(line) for line in open(args.testset, encoding="utf-8") if line.strip()]
    template = open(args.prompt, encoding="utf-8").read()
    mock = json.load(open(args.mock, encoding="utf-8")) if args.mock else None
    key = os.environ.get("GEMINI_API_KEY", "")
    if mock is None and not key:
        sys.exit("GEMINI_API_KEY is not set")

    os.makedirs(args.out, exist_ok=True)
    stamp = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%d-%H%M")
    results = {"run_at": dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds"),
               "n_items": len(items), "models": {}}
    lock = threading.Lock()

    def save():
        with lock:
            with open(os.path.join(args.out, f"{stamp}.json"), "w", encoding="utf-8") as f:
                json.dump(results, f, ensure_ascii=False, indent=1)
            write_report(os.path.join(args.out, f"{stamp}.md"), results)

    models = [m.strip() for m in args.models.split(",") if m.strip()]
    # Rate limits are per model, so models run side by side.
    with ThreadPoolExecutor(max_workers=len(models)) as pool:
        futures = {pool.submit(run_model, model, items, template, key, mock, args.sleep, results, lock, save): model
                   for model in models}
    for future, model in futures.items():
        if future.exception():
            print(f"{model} crashed: {future.exception()!r}", flush=True)
    save()
    print(json.dumps({m: r["summary"] for m, r in results["models"].items()}, indent=1))


if __name__ == "__main__":
    main()

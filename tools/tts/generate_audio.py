#!/usr/bin/env python3
"""Generate sentence audio with ElevenLabs, within a credit budget.

Usage:
  ELEVENLABS_API_KEY=... python3 -I tools/tts/generate_audio.py --content content
  python3 -I tools/tts/generate_audio.py --content content --dry-run      # plan only, no API calls

Reads   content/audio/config.json and every content/chapters/*.json
Writes  content/audio/<hash>.mp3 and content/audio/manifest.json

Sentences are voiced in priority order (1 = tip cards and dialogues, 2 = listening items,
3 = everything else), lowest chapter first. Identical text with the same voice and model is
voiced once. The run stops before it would dip into the reserve you keep for your own use.
Standard library only.
"""
import argparse
import glob
import hashlib
import json
import os
import sys
import time
import urllib.error
import urllib.request

API = "https://api.elevenlabs.io/v1"
CHEAP_MODELS = ("eleven_flash", "eleven_turbo")


def credits_for(text, model):
    return len(text) * (0.5 if model.startswith(CHEAP_MODELS) else 1.0)


def load_sentences(content_dir):
    out = []
    for path in sorted(glob.glob(os.path.join(content_dir, "chapters", "*.json"))):
        with open(path, encoding="utf-8") as f:
            chapter = json.load(f)
        for s in chapter.get("sentences", []):
            audio = s.get("audio") or {}
            if audio.get("skip"):
                continue
            out.append({
                "id": s["id"],
                "text": s["hr"],
                "priority": audio.get("priority", 3),
                "voice": audio.get("voice", "A"),
                "chapter": chapter.get("number", 999),
            })
    out.sort(key=lambda s: (s["priority"], s["chapter"], s["id"]))
    return out


def api_get(path, key):
    req = urllib.request.Request(API + path, headers={"xi-api-key": key})
    try:
        with urllib.request.urlopen(req, timeout=60) as r:
            return json.loads(r.read().decode())
    except urllib.error.HTTPError as e:
        detail = e.read().decode(errors="replace")[:400]
        raise RuntimeError(f"HTTP {e.code}: {detail}") from None


def tts(text, voice_id, model, fmt, key):
    body = {"text": text, "model_id": model}
    if model.startswith(CHEAP_MODELS):
        body["language_code"] = "hr"
    req = urllib.request.Request(
        f"{API}/text-to-speech/{voice_id}?output_format={fmt}",
        data=json.dumps(body).encode(), method="POST",
        headers={"xi-api-key": key, "Content-Type": "application/json", "Accept": "audio/mpeg"})
    delay = 5
    for attempt in range(5):
        try:
            with urllib.request.urlopen(req, timeout=120) as r:
                return r.read()
        except urllib.error.HTTPError as e:
            detail = e.read().decode(errors="replace")[:400]
            if e.code in (429, 500, 503) and attempt < 4:
                time.sleep(delay)
                delay *= 2
                continue
            raise RuntimeError(f"HTTP {e.code}: {detail}") from None
    raise RuntimeError("gave up")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--content", default="content")
    ap.add_argument("--dry-run", action="store_true")
    args = ap.parse_args()

    audio_dir = os.path.join(args.content, "audio")
    with open(os.path.join(audio_dir, "config.json"), encoding="utf-8") as f:
        cfg = json.load(f)
    manifest_path = os.path.join(audio_dir, "manifest.json")
    manifest = {}
    if os.path.exists(manifest_path):
        with open(manifest_path, encoding="utf-8") as f:
            manifest = json.load(f)

    key = os.environ.get("ELEVENLABS_API_KEY", "")
    if not cfg.get("enabled", True) and not args.dry_run:
        # Generation is off, but confirm the key and the route from here to ElevenLabs work.
        if not key:
            sys.exit("ELEVENLABS_API_KEY is not set")
        try:
            sub = api_get("/user/subscription", key)
            left = sub["character_limit"] - sub["character_count"]
            print(f"ElevenLabs key works: {left} of {sub['character_limit']} credits left this period")
        except RuntimeError as e:
            print(f"Subscription not readable ({e}); the credit reserve can't be enforced")
        try:
            probe = tts("Da.", cfg["voices"]["A"], "eleven_flash_v2_5", cfg.get("outputFormat", "mp3_44100_64"), key)
            print(f"Text-to-speech works from this machine ({len(probe)} bytes for a 3-character probe)")
        except RuntimeError as e:
            sys.exit(f"Text-to-speech probe failed: {e}")
        print("audio generation is disabled in content/audio/config.json")
        return
    model, fmt = cfg["model"], cfg.get("outputFormat", "mp3_44100_64")
    if not args.dry_run and not key:
        sys.exit("ELEVENLABS_API_KEY is not set")

    budget = float(cfg.get("maxCreditsPerRun", 6000))
    if not args.dry_run:
        try:
            sub = api_get("/user/subscription", key)
            left = sub["character_limit"] - sub["character_count"]
            budget = min(budget, left - float(cfg.get("reserveCredits", 2000)))
            print(f"credits left this period: {left}; spending at most {budget:.0f}")
        except Exception as e:  # key without user_read permission: rely on maxCreditsPerRun
            print(f"could not read subscription ({e}); spending at most {budget:.0f}")

    todo, spent, made = [], 0.0, 0
    for s in load_sentences(args.content):
        voice_id = cfg["voices"][s["voice"]]
        digest = hashlib.sha1(f"{model}|{voice_id}|{s['text']}".encode()).hexdigest()[:16]
        file = f"{digest}.mp3"
        entry = {"file": file, "voice": s["voice"], "model": model}
        if os.path.exists(os.path.join(audio_dir, file)):
            manifest[s["id"]] = entry          # already voiced (maybe shared text)
            continue
        todo.append((s, voice_id, file, entry))

    print(f"{len(todo)} sentences without audio")
    for s, voice_id, file, entry in todo:
        cost = credits_for(s["text"], model)
        if spent + cost > budget:
            print(f"budget reached after {made} files ({spent:.0f} credits)")
            break
        if args.dry_run:
            print(f"would voice {s['id']} [{s['voice']}, p{s['priority']}] {cost:.0f} cr: {s['text']}")
        else:
            audio = tts(s["text"], voice_id, model, fmt, key)
            with open(os.path.join(audio_dir, file), "wb") as f:
                f.write(audio)
            manifest[s["id"]] = entry
            time.sleep(0.5)
        spent += cost
        made += 1

    if not args.dry_run:
        with open(manifest_path, "w", encoding="utf-8") as f:
            json.dump(manifest, f, ensure_ascii=False, indent=1, sort_keys=True)
            f.write("\n")
    print(f"done: {made} files, {spent:.0f} credits")


if __name__ == "__main__":
    main()

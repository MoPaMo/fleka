#!/usr/bin/env python3
"""Add a build to the AltStore source feed (altstore/source.json).

Usage:
  python3 -I tools/altstore/make_source.py --source altstore/source.json --version 0.1.3 \
      --build 3 --ipa Fleka.ipa --url https://github.com/OWNER/REPO/releases/download/build-3/Fleka.ipa \
      --repo OWNER/REPO --notes "What changed"

Keeps the newest 10 versions. Standard library only.
"""
import argparse
import datetime as dt
import json
import os

BUNDLE_ID = "com.mopamo.fleka"


def base_source(repo):
    raw = f"https://raw.githubusercontent.com/{repo}/main"
    return {
        "name": "Fleka",
        "identifier": f"{BUNDLE_ID}.source",
        "subtitle": "Croatian, the Easy Croatian way",
        "sourceURL": f"{raw}/altstore/source.json",
        "iconURL": f"{raw}/App/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png",
        "tintColor": "#1B6FA8",
        "apps": [{
            "name": "Fleka",
            "bundleIdentifier": BUNDLE_ID,
            "developerName": "Moritz",
            "subtitle": "Learn Croatian grammar by building sentences",
            "localizedDescription": "A personal Duolingo-style course that follows Easy Croatian chapter by chapter.",
            "iconURL": f"{raw}/App/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png",
            "tintColor": "#1B6FA8",
            "category": "education",
            "appPermissions": {
                "entitlements": ["com.apple.security.application-groups"],
                "privacy": {
                    "NSMicrophoneUsageDescription": "Fleka listens when you practise speaking Croatian.",
                    "NSSpeechRecognitionUsageDescription": "Fleka turns your spoken Croatian into text to check your answer.",
                },
            },
            "versions": [],
        }],
        "news": [],
    }


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--source", required=True)
    ap.add_argument("--version", required=True)
    ap.add_argument("--build", required=True)
    ap.add_argument("--ipa", required=True)
    ap.add_argument("--url", required=True)
    ap.add_argument("--repo", required=True)
    ap.add_argument("--notes", default="")
    ap.add_argument("--min-os", default="17.0")
    args = ap.parse_args()

    if os.path.exists(args.source):
        with open(args.source, encoding="utf-8") as f:
            src = json.load(f)
    else:
        src = base_source(args.repo)

    app = src["apps"][0]
    entry = {
        "version": args.version,
        "buildVersion": str(args.build),
        "date": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "localizedDescription": args.notes or f"Build {args.build}",
        "downloadURL": args.url,
        "size": os.path.getsize(args.ipa),
        "minOSVersion": args.min_os,
    }
    versions = [v for v in app.get("versions", []) if v.get("buildVersion") != entry["buildVersion"]]
    app["versions"] = ([entry] + versions)[:10]
    # Older AltStore releases read these top-level fields.
    app.update({"version": entry["version"], "versionDate": entry["date"],
                "downloadURL": entry["downloadURL"], "size": entry["size"]})

    os.makedirs(os.path.dirname(args.source) or ".", exist_ok=True)
    with open(args.source, "w", encoding="utf-8") as f:
        json.dump(src, f, ensure_ascii=False, indent=2)
        f.write("\n")
    print(f"source now lists {len(app['versions'])} versions; newest {entry['version']} ({entry['buildVersion']})")


if __name__ == "__main__":
    main()

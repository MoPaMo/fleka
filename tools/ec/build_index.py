#!/usr/bin/env python3
"""Build content/ec-index.json from a scraped Easy Croatian dump (hz.json).

Usage: python3 -I tools/ec/build_index.py <path/to/hz.json> <out/ec-index.json>

Only titles, numbers and URLs are kept. Lesson text stays at easy-croatian.com
(Easy Croatian (c) Daniel N.; the author allows reuse with acknowledgement).
"""
import json
import re
import sys

UNIT_RANGES = [
    (1, 9, 1, "Basics"),
    (10, 19, 2, "Gender and description"),
    (20, 29, 3, "Plurals, possession, past"),
    (30, 39, 4, "More forms"),
    (40, 49, 5, "Quantity and time"),
    (50, 999, 6, "Sentences and situations"),
]


def unit_for(n):
    for lo, hi, unit, name in UNIT_RANGES:
        if lo <= n <= hi:
            return unit, name
    return None, None


def classify(raw_title, url):
    title = raw_title.removeprefix("EC:").strip()
    slug = url.rstrip("/").rsplit("/", 1)[-1].removesuffix(".html")
    m = re.match(r"^(\d{2})\s+(.*)$", title)
    if m and slug.isdigit():
        n = int(m.group(1))
        unit, unit_name = unit_for(n)
        return {
            "id": f"ec{n:02d}",
            "kind": "chapter",
            "number": n,
            "title": m.group(2).strip(),
            "unit": unit,
            "unitName": unit_name,
            "url": url,
        }
    kind = {
        "a": "appendix",
        "l": "list",
        "i": "variation",
        "s": "reading",
    }.get(slug[:1], "other")
    return {"id": f"ec-{slug}", "kind": kind, "title": title, "url": url}


def main():
    src, out = sys.argv[1], sys.argv[2]
    with open(src, encoding="utf-8") as f:
        lessons = json.load(f)["lessons"]
    entries = [classify(x["title"], x["url"]) for x in lessons]
    chapters = sorted((e for e in entries if e["kind"] == "chapter"), key=lambda e: e["number"])
    extras = [e for e in entries if e["kind"] != "chapter"]
    doc = {
        "source": "https://www.easy-croatian.com/",
        "credit": "Easy Croatian (c) Daniel N. Reused with acknowledgement, as the author permits.",
        "chapters": chapters,
        "extras": extras,
    }
    with open(out, "w", encoding="utf-8") as f:
        json.dump(doc, f, ensure_ascii=False, indent=2)
        f.write("\n")
    nums = [c["number"] for c in chapters]
    missing = [n for n in range(1, max(nums) + 1) if n not in nums]
    print(f"{len(chapters)} chapters (1-{max(nums)}), {len(extras)} extras; missing: {missing}")


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Finds sentences that use a form before the lesson that teaches it, from EC 10 on.

A beginner should be able to read every sentence with what the course has shown so far. Vocabulary may be new in a lesson,
grammar may not: "Ana i Ivan pjevaju" can't turn up before the they-form is explained.

Run: python3 tools/check/order.py
"""
import collections
import glob
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
WORD = re.compile(r"[^\W\d_]+")
# The grammar point a form needs, by its tag (the first that fits). Tags not listed are fine from the start.
TAGS = [("DL sg", "ec15.where-i"), ("G sg", "ec20.of"), ("pres-2", "ec12.ti-vi"), ("pres-3pl", "ec25.they"), ("fem DL", "ec17.oj"),
        ("masc or neut DL", "ec17.om"), ("fem A", "ec14.fem-u"), ("A, male person or animal", "ec14.alive"), ("masc before", "ec10.before"),
        ("past, men", "ec24.i-did"), ("past, women", "ec24.i-did"), ("past", "ec24.she-he"), ("N/A pl", "ec25.pl"),
        ("fem G", "ec13.agree"), ("plural (only", "ec13.agree"), ("inf", "ec32.love-doing"), ("I sg", "ec35.tools"), ("masc or neut I", "ec35.adj-i"),
        ("fem I", "ec35.adj-i"), ("long A", "ec34.mene"), ("long G", "ec34.za-mene"), ("long DL", "ec34.meni"), ("long I", "ec35.with-me")]
FORMS = {"sam": "ec13.biti", "smo": "ec13.biti", "si": "ec12.kako", "ste": "ec12.kako", "su": "ec24.i-did", "nisu": "ec24.not",
         "nisam": "ec13.nisam", "nisi": "ec13.nisam", "nismo": "ec13.nisam", "niste": "ec13.nisam", "mu": "ec22.to-him", "joj": "ec22.to-him",
         "im": "ec22.to-him", "ih": "ec22.to-him", "nam": "ec22.to-me", "vam": "ec22.to-me", "hlače": "ec25.only-pl", "naočale": "ec25.only-pl",
         "vrata": "ec25.only-pl", "novine": "ec25.only-pl", "sebe": "ec34.sebe", "sebi": "ec34.sebe", "bez": "ec35.without", "sama": "ec35.without",
         "sami": "ec35.without", "kim": "ec35.with", "čime": "ec35.tools"}
LEMMAS = {"tvoj": "ec19.your-our", "vaš": "ec19.your-our", "naš": "ec19.your-our", "njegov": "ec19.his-her", "njezin": "ec19.his-her",
          "njihov": "ec19.his-her", "svoj": "ec19.svoj", "moj": "ec14.moj", "ovaj": "ec18.ovaj", "onaj": "ec18.ovaj"}
# Explained where they stand: the card says why it's jednu.
FINE = {("Jednu kavu, molim Vas.", "jednu"), ("Dobar dan! Jednu kavu, molim Vas.", "jednu")}


def story_tasks(c):
    """The Croatian you write or pick in a story after its lines: gap sentences with their bank, and the events."""
    story, out = c.get("story", {}), []
    if "gaps" in story:
        for i, s in enumerate(story["gaps"]["sentences"]):
            out.append({"id": f"{c['id']}.gap{i + 1}", "hr": f"{s['before']} {s['answer']}{s['after']}"})
        out.append({"id": f"{c['id']}.bank", "hr": ", ".join(story["gaps"]["bank"])})
    for i, event in enumerate(story.get("order", {}).get("events", [])):
        out.append({"id": f"{c['id']}.order{i + 1}", "hr": event})
    for line in story.get("lines", []):
        if "build" in line:
            out.append({"id": line["id"] + ".tiles", "hr": ", ".join(line["build"]["tiles"])})
    return out


def unmet(chapters):
    """Story task words that no sentence or story line has shown by that chapter."""
    met, problems = set(), []
    for c in chapters:
        for s in c["sentences"] + c.get("story", {}).get("lines", []):
            met.update(t.lower() for t in WORD.findall(s["hr"]))
        for s in story_tasks(c):
            problems += [f"{s['id']}: '{t}' hasn't turned up yet" for t in WORD.findall(s["hr"]) if t.lower() not in met]
    return problems


def main():
    chapters = []
    for path in sorted(glob.glob(os.path.join(ROOT, "content", "chapters", "ec*.json"))):
        with open(path, encoding="utf-8") as f:
            chapters.append(json.load(f))
    order = {p["id"]: i for i, p in enumerate(p for c in chapters for p in c["grammarPoints"])}
    phrases = {tuple(w["form"].split()) for c in chapters for w in c["words"] if " " in w["form"]}
    forms, problems = collections.defaultdict(set), []

    def need(form, lemma, tag):
        point = next((p for t, p in TAGS if tag.startswith(t)), None)
        if tag == "DL sg" and form.endswith("u"):
            point = "ec15.where-u"
        return max(order[point] if point else 0, order[LEMMAS[lemma]] if lemma in LEMMAS else 0)

    for c in chapters:
        for lemma, fs in c["forms"].items():
            for form, tag in fs:
                forms[form.lower()].add((lemma, tag))
        if c["number"] < 10:
            continue
        have = {}
        for e in c["exercises"]:
            have[e["sentence"]] = max(order[p] for p in e["points"])
        last = max(order[p["id"]] for p in c["grammarPoints"])
        for s in c["sentences"] + c.get("story", {}).get("lines", []) + story_tasks(c):
            tokens, i = [t.lower() for t in WORD.findall(s["hr"])], 0
            while i < len(tokens):
                size = next((n for n in range(4, 1, -1) if tuple(tokens[i:i + n]) in phrases), 0)
                token = tokens[i]
                i += size or 1
                if size or (s["hr"], token) in FINE:
                    continue
                needed = order[FORMS[token]] if token in FORMS else min((need(token, *x) for x in forms.get(token, ())), default=0)
                if needed > have.get(s["id"], last):
                    point = next(p for p, k in order.items() if k == needed)
                    problems.append(f"{s['id']} {s['hr']}: '{token}' is taught in {point}")
    problems += unmet(chapters)
    for p in problems:
        print("::error::" + p if os.environ.get("CI") else p)
    print(f"{len(problems)} forms used before their lesson")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())

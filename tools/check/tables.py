#!/usr/bin/env python3
"""Checks the grammar book (tools/content/grammar.py): every Croatian word is in the Hunspell dictionary, every declined
noun matches Apertium's or UniMorph's paradigm, and every grammar point it links to exists.

Run: python3 tools/check/tables.py    (needs: pip install spylls, and git; dictionaries are cached)
"""
import collections
import glob
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(os.path.dirname(HERE), "content")]
import dictionary as d  # noqa: E402
import grammar as g  # noqa: E402

# The spelling dictionary lacks some forms of htjeti; checked by hand.
REVIEWED = {"ću", "će", "hoćemo", "nećemo", "hoćete", "nećete"}
UNIMORPH = {"nom": "NOM", "acc": "ACC", "gen": "GEN", "dat|loc": "DAT|ESS|LOC", "ins": "INS", "voc": "VOC"}


def main():
    from spylls.hunspell import Dictionary
    problems = []
    spell = Dictionary.from_files(os.path.join(d.fetch("hunspell-hr"), "hr_HR"))
    topics = [t for group in g.BOOK["groups"] for t in group["topics"]]

    words = collections.OrderedDict()
    for t in topics:
        # Croatian stands in tables (bold or not) and in examples; labels and explanations are English.
        texts = [e["hr"] for r in t["rules"] for e in r["examples"]]
        for table in t["tables"]:
            if table["drill"]:
                texts += [c["t"] for row in table["rows"] for c in row[1:] if not c["t"].replace("*", "").startswith(("-", "=", "–"))]
            elif table["head"][-1] == "Example":
                texts += [row[-1]["t"] for row in table["rows"]]
        for text in texts:
            for word in d.WORD.findall(text.replace("**", "")):
                words.setdefault(word, t["id"])
    for word, where in words.items():
        if word not in REVIEWED and not (spell.lookup(word) or spell.lookup(word.lower()) or spell.lookup(word.capitalize())):
            problems.append(f"spelling: {word} ({where})")

    known = collections.defaultdict(set)
    for path in glob.glob(os.path.join(d.fetch("hbs"), "hbs*")):
        if os.path.isfile(path):
            for line in open(path, encoding="utf-8"):
                parts = line.rstrip("\n").split("\t")
                if len(parts) == 3:
                    known[d.plain(parts[0])].add((d.plain(parts[1]), parts[2]))
    apertium = d.Apertium(os.path.join(d.fetch("apertium-hbs"), "apertium-hbs.hbs.metadix"))
    source = collections.Counter()
    for lemma, form, tags in g.CHECKS:
        case, number = tags[-1], tags[1].upper()
        if any(s == form and all(set(n.split("|")) & t for n in tags) for s, t in apertium.forms(lemma)):
            source["Apertium"] += 1
        elif any(f == form and number in x.split(";") and set(UNIMORPH[case].split("|")) & set(x.split(";")) for f, x in known[lemma]):
            source["UniMorph"] += 1
        else:
            have = sorted({s for s, t in apertium.forms(lemma) if all(set(n.split("|")) & t for n in tags)})
            problems.append(f"form: {lemma} {tags[1]} {case}: {form}, the dictionary has {have}")

    points = {m for f in glob.glob(os.path.join(d.ROOT, "tools/content/ch[0-9][0-9].py"))
              for n in [os.path.basename(f)[2:4]] for m in (f"ec{n}.{p}" for p in re.findall(r'^\s*P\("([^"]+)"', open(f, encoding="utf-8").read(), re.M))}
    problems += [f"no such point: {p} ({t['id']})" for t in topics for p in t["points"] if p not in points]
    ids = [t["id"] for t in topics]
    problems += [f"twice: {i}" for i in set(ids) if ids.count(i) > 1]

    print(f"{len(topics)} topics, {sum(len(t['tables']) for t in topics)} tables, {sum(len(t['rules']) for t in topics)} rules; "
          f"{len(words)} words spell-checked, {len(g.CHECKS)} noun forms: {dict(source)}")
    for p in problems:
        print(p)
    sys.exit(1 if problems else 0)


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Checks the course's Croatian against two open dictionaries.

1. Spelling: every word in sentences, stories, accepted answers, taught forms and writing examples must be in the
   Croatian Hunspell dictionary (krunose/hunspell-hr). So must every word with č, ć, š, ž or đ on a teaching card.
2. Forms: every taught form ("kavu" = A sg of kava) must match a paradigm in UniMorph, which comes from
   Wiktionary (unimorph/hbs), or in Apertium (apertium/apertium-hbs). What neither knows is listed in
   reviewed.json, with why it is right.

3. Wrong options: none of them may turn the sentence into one that is accepted as a translation.
4. Dictionary entries (tools/content/entries.py): every form must be in UniMorph or Apertium, or the entry be listed as
   read by hand.

Run: python3 tools/check/dictionary.py    (needs: pip install spylls, and git; dictionaries are cached)
Fails on anything new, so a new chapter can't ship a misspelled word or a wrong case form unnoticed.
"""
import collections
import glob
import json
import os
import re
import subprocess
import sys
import unicodedata
from xml.etree import ElementTree

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
CACHE = os.environ.get("FLEKA_DICT_CACHE", os.path.expanduser("~/.cache/fleka-dictionaries"))
SOURCES = {
    "hunspell-hr": ("https://github.com/krunose/hunspell-hr", "ab081e89b83c666c489fc7dd49450b8ca48190cb"),
    "hbs": ("https://github.com/unimorph/hbs", "f41348090bf8ec35e41fee61d7c52d12ae1feff1"),
    "apertium-hbs": ("https://github.com/apertium/apertium-hbs", "5cdea19d229f3a4f6bc9e2a7596e93d71c008c29"),
}
WORD = re.compile(r"[^\W\d_]+")

# Our tag -> the UniMorph features that prove it. Every group needs one match.
NOUN = {"N sg": [["N;NOM;SG"]], "A sg": [["N;ACC;SG"]], "G sg": [["N;GEN;SG"]],
        "DL sg": [["N;DAT;SG", "N;ESS;SG", "N;LOC;SG"]],
        "N/A sg": [["N;NOM;SG"], ["N;ACC;SG"]], "A/G sg": [["N;ACC;SG", "N;GEN;SG"]]}
VERB = {"inf": None, "pres-1": [["V;PRS;1;SG"]], "pres-2": [["V;PRS;2;SG"]], "pres-3": [["V;PRS;3;SG"]],
        "pres-1pl": [["V;PRS;1;PL"]], "pres-2pl": [["V;PRS;2;PL"]]}
ADJ = {"masc": r"ADJ;.*MASC.*NOM.*SG|ADJ;.*NOM.*MASC.*SG", "fem": r"ADJ;.*FEM.*NOM.*SG|ADJ;.*NOM.*FEM.*SG",
       "neut": r"ADJ;.*NEUT.*NOM.*SG|ADJ;.*NOM.*NEUT.*SG",
       "neut, or plural (only women)": r"ADJ;.*NEUT.*NOM.*SG|ADJ;.*NOM.*NEUT.*SG",
       "masc before a noun, or plural (men or mixed)": r"ADJ;.*MASC.*NOM|ADJ;.*NOM.*MASC",
       "fem A": r"ADJ;.*FEM.*ACC.*SG|ADJ;.*ACC.*FEM.*SG",
       "A, male person or animal": r"ADJ;.*MASC.*(ACC|GEN).*SG|ADJ;.*(ACC|GEN).*MASC.*SG",
       "plural (only women)": r"ADJ;.*FEM.*NOM.*PL|ADJ;.*NOM.*FEM.*PL",
       "fem G": r"ADJ;.*FEM.*GEN.*SG|ADJ;.*GEN.*FEM.*SG",
       "fem DL": r"ADJ;.*FEM.*(DAT|LOC|ESS).*SG|ADJ;.*(DAT|LOC|ESS).*FEM.*SG",
       "masc or neut DL": r"ADJ;.*(MASC|NEUT).*(DAT|LOC|ESS).*SG|ADJ;.*(DAT|LOC|ESS).*(MASC|NEUT).*SG"}
# From EC 20 on, three endings are also the genitive; the dictionaries list the same form either way.
SAME = {"fem G, or plural (only women)": "plural (only women)", "neut, fem G, or plural (only women)": "neut, or plural (only women)",
        "A, male person or animal, or G": "A, male person or animal", "neut, or fem G": "neut"}


def fetch(name):
    url, commit = SOURCES[name]
    folder = os.path.join(CACHE, name)
    if not os.path.isdir(folder):
        os.makedirs(folder)
        run = lambda *a: subprocess.run(["git", "-C", folder, *a], check=True, stdout=subprocess.DEVNULL)
        run("init", "-q")
        run("fetch", "-q", "--depth", "1", url, commit)
        run("checkout", "-q", "FETCH_HEAD")
    return folder


def plain(text):
    """Without the accent marks UniMorph's verbs carry (pȉjēm -> pijem); č ć š ž đ stay."""
    out = []
    for ch in unicodedata.normalize("NFC", text):
        if ch.lower() in "čćšžđ":
            out.append(ch)
        else:
            base = unicodedata.normalize("NFD", ch)
            kept = unicodedata.normalize("NFC", "".join(c for c in base if c in "\u030c" or not unicodedata.combining(c)))
            out.append(kept)
    return "".join(out).lower()


# Apertium's tags for the same forms, as sets that must all be present.
APERTIUM = {"N sg": ["n|np", "sg", "nom"], "A sg": ["n|np", "sg", "acc"], "G sg": ["n|np", "sg", "gen"],
            "DL sg": ["n|np", "sg", "dat|loc"], "A/G sg": ["n|np", "sg", "acc|gen"],
            "pres-1": ["pres", "p1", "sg"], "pres-2": ["pres", "p2", "sg"], "pres-3": ["pres", "p3", "sg"],
            "pres-1pl": ["pres", "p1", "pl"], "pres-2pl": ["pres", "p2", "pl"], "inf": ["inf"],
            "masc": ["adj|det|prn|num", "m|ma|mi", "sg", "nom"], "fem": ["adj|det|prn|num", "f", "sg", "nom"],
            "neut": ["adj|det|prn|num", "nt", "sg", "nom"], "neut, or plural (only women)": ["adj|det|prn|num", "nt", "sg", "nom"],
            "masc before a noun, or plural (men or mixed)": ["adj|det|prn|num", "m|ma|mi", "nom"],
            "fem A": ["adj|det|prn|num", "f", "sg", "acc"], "A, male person or animal": ["adj|det|prn|num", "m|ma", "sg", "acc|gen"],
            "plural (only women)": ["adj|det|prn|num", "f", "pl", "nom"], "N": ["prn", "nom"], "A": ["prn", "acc"],
            "fem G": ["adj|det|prn|num", "f", "sg", "gen"],
            "fem DL": ["adj|det|prn|num", "f", "sg", "dat|loc"], "masc or neut DL": ["adj|det|prn|num", "m|ma|mi|nt", "sg", "dat|loc"]}


class Apertium:
    """Just enough of a monodix reader to list the forms of a word with their tags."""

    def __init__(self, path):
        root = ElementTree.parse(path).getroot()
        self.pars = {p.get("n"): p for p in root.iter("pardef")}
        self.entries = collections.defaultdict(list)
        for section in root.iter("section"):
            for e in section:
                if e.tag == "e" and e.get("lm") and e.get("r") != "RL":
                    self.entries[e.get("lm")].append(e)
        self.cache = {}

    def expand(self, e):
        """(surface, tags) for one entry."""
        out = [("", frozenset())]
        for part in e:
            if part.tag == "i":
                out = [(s + "".join(part.itertext()), t) for s, t in out]
            elif part.tag == "p":
                left, right = part.find("l"), part.find("r")
                text = "".join(left.itertext()) if left is not None else ""
                tags = frozenset(x.get("n") for x in (right.iter("s") if right is not None else ()))
                out = [(s + text, t | tags) for s, t in out]
            elif part.tag == "par":
                tails = self.paradigm(part.get("n"))
                out = [(s + a, t | b) for s, t in out for a, b in tails]
        return out

    def paradigm(self, name):
        if name not in self.cache:
            self.cache[name] = []  # guards against loops
            if name in self.pars:
                self.cache[name] = [x for e in self.pars[name] if e.tag == "e" and e.get("r") != "RL" for x in self.expand(e)]
        return self.cache[name]

    def forms(self, lemma):
        return [(s.lower(), t) for e in self.entries.get(lemma, []) for s, t in self.expand(e)]


def in_apertium(forms, form, tag):
    needs = [["n|np", "sg", "nom"], ["n|np", "sg", "acc"]] if tag == "N/A sg" else [APERTIUM[tag]]
    return all(any(s == form.lower() and all(set(n.split("|")) & t for n in need) for s, t in forms) for need in needs)


def load_chapters():
    return [json.load(open(f, encoding="utf-8")) for f in sorted(glob.glob(os.path.join(ROOT, "content/chapters/*.json")))]


def croatian_words(chapters):
    """word -> where it is used. Wrong options are left out: some are misspelled on purpose."""
    used = collections.OrderedDict()

    def add(text, where):
        for word in WORD.findall(text):
            used.setdefault(word, where)
    for ch in chapters:
        for s in ch["sentences"]:
            add(s["hr"], s["id"])
        for line in ch.get("story", {}).get("lines", []):
            add(line["hr"], line["id"])
        for e in ch["exercises"]:
            if e["kind"] in ("translate", "build"):
                for a in e["answers"]:
                    add(a, e["id"])
            elif e["kind"] == "ask" and e["en"].startswith("Choose"):
                add(e["answer"], e["id"])
        for lemma, forms in ch["forms"].items():
            for form, tag in forms:
                add(form, f"{ch['id']} {lemma} ({tag})")
        for w in ch["writing"]:
            add(w["example"], w["id"])
        for p in ch["grammarPoints"]:
            for card in p["teach"]:
                question = card.get("question", {})
                for text in [p["rule"], *card["text"], *(c for row in card.get("table", []) for c in row),
                             question.get("prompt", ""), question.get("answer", "")]:
                    for word in WORD.findall(text.replace("**", "")):
                        if re.search("[čćšžđ]", word.lower()):
                            used.setdefault(word, f"{p['id']} card")
    return used


def entry_problems(chapters, apertium, reviewed):
    """Forms in the dictionary entries that neither UniMorph nor Apertium knows, except in entries read by hand."""
    sys.path.insert(0, os.path.join(ROOT, "tools", "content"))
    import entries
    unimorph = collections.defaultdict(lambda: collections.defaultdict(set))
    for name in ("hbs", "hbs.4"):
        with open(os.path.join(fetch("hbs"), name), encoding="utf-8") as f:
            for line in f:
                parts = line.rstrip("\n").split("\t")
                if len(parts) >= 3:
                    unimorph[plain(parts[0])][parts[2]].add(plain(parts[1]))
    cases = {"N": ("NOM", "nom"), "A": ("ACC", "acc"), "G": ("GEN", "gen"), "DL": ("DAT|ESS|LOC", "dat|loc"), "I": ("INS", "ins"),
             "DLI": ("DAT|ESS|LOC", "dat|loc")}
    genders = {"masculine": ("MASC", "m|ma|mi"), "feminine": ("FEM", "f"), "neuter": ("NEUT", "nt")}

    def known(lemma, uni, ape):
        """Every form with these features, in either dictionary."""
        out = set()
        for features, found in unimorph.get(lemma.lower(), {}).items():
            parts = set(features.replace(".", ";").split(";"))
            if all(any(x in parts for x in want.split("|")) for want in uni):
                out |= set(found)
        for form, tags in apertium.forms(lemma):
            if all(any(x in tags for x in want.split("|")) for want in ape):
                out.add(form)
        return out

    for lemma, x in entries.build(chapters).items():
        if lemma in reviewed:
            continue
        kind = x["kind"]
        looks = []
        for t in x.get("tables", []):
            if kind.startswith("noun") and "columns" in t:
                for row in t["rows"]:
                    for column, cell in zip(t["columns"], row[1:]):
                        number = "PL" if column == "plural" else "SG"
                        looks.append((f"{row[0]} {column}", cell, ["N|PROPN", cases[row[0]][0], number], ["n|np", cases[row[0]][1], number.lower()]))
            elif kind.startswith("verb") and lemma != "nisam":
                if t["title"] == "Present":
                    looks.append(("they", t["rows"][2][3], ["V", "PRS", "3", "PL"], ["pres", "p3", "pl"]))
                else:
                    for row, uni, ape in zip(t["rows"], ("MASC", "FEM"), ("m|ma|mi", "f")):
                        looks.append((f"past {row[0]}", row[1].split()[0] if lemma != "nemati" else row[1].split()[1],
                                      ["PTCP", "ACT", "SG", uni], ["lp", "sg", ape]))
            elif "columns" in t and t["columns"][0] == "masculine":
                number = "PL" if t["title"] == "Plural" else "SG"
                for row in t["rows"]:
                    for column, cell in zip(t["columns"], row[1:]):
                        uni, ape = genders[column]
                        looks.append((f"{row[0]} {column} {number}", cell, ["ADJ|PRO|DET", cases[row[0]][0], number, uni],
                                      ["adj|det|prn|num", cases[row[0]][1], number.lower(), ape]))
        for note in x.get("notes", []):
            if note.startswith("comparative: "):
                looks.append(("comparative", note.split(": ")[1], ["ADJ", "CMPR", "NOM", "SG", "MASC"], ["adj", "comp", "nom", "sg", "m|ma|mi"]))
            if note.startswith("perfective: "):
                partner = note.split(": ")[1]
                tags = set().union(*[t for _, t in apertium.forms(partner)] or [set()])
                if not tags & {"perf", "dual"}:
                    yield f"entry: {lemma}: {partner} isn't known as a perfective verb"
        for what, cell, uni, ape in looks:
            say = {y.lower() for y in known(lemma, uni, ape)}
            for form in cell.lower().split(", "):
                # They list some long forms only: slijepoga, slijepome, slijepima.
                if not say & {form, form + "a", form + "e", form + "u"}:
                    yield f"entry: {lemma}, {what}: {form} (they say {sorted(say)[:4] or 'nothing'})"


def main():
    from spylls.hunspell import Dictionary
    chapters = load_chapters()
    with open(os.path.join(HERE, "reviewed.json"), encoding="utf-8") as f:
        reviewed = json.load(f)
    problems = []

    spell = Dictionary.from_files(os.path.join(fetch("hunspell-hr"), "hr_HR"))
    words = croatian_words(chapters)
    for word, where in words.items():
        if not (spell.lookup(word) or spell.lookup(word.lower())) and word.lower() not in reviewed["spelling"]:
            problems.append(f"spelling: {word} ({where})")

    forms = {}
    for ch in chapters:
        for lemma, fs in ch["forms"].items():
            for form, tag in fs:
                forms.setdefault(lemma, collections.OrderedDict())[(form, tag)] = ch["id"]
    paradigms = collections.defaultdict(lambda: collections.defaultdict(set))
    with open(os.path.join(fetch("hbs"), "hbs"), encoding="utf-8") as f:
        for line in f:
            parts = line.rstrip("\n").split("\t")
            if len(parts) == 3 and parts[0] in forms and " " not in parts[1]:
                paradigms[parts[0]][plain(parts[1])].add(parts[2])
    apertium = Apertium(os.path.join(fetch("apertium-hbs"), "apertium-hbs.hbs.metadix"))
    checked = 0
    for lemma, fs in forms.items():
        second = apertium.forms(lemma)
        for (form, tag), where in fs.items():
            tag = SAME.get(tag, tag)
            if f"{lemma} {form}" in reviewed["forms"] or lemma in reviewed["lemmas"]:
                continue
            features = paradigms[lemma].get(plain(form), set()) if lemma in paradigms else set()
            if lemma in paradigms and tag == "A, male person or animal":
                features = features | paradigms[lemma].get(plain(form) + "a", set())  # it lists velikoga for velikog
            if lemma in paradigms and tag == "masc or neut DL":
                features = features | paradigms[lemma].get(plain(form) + "u", set()) | paradigms[lemma].get(plain(form) + "e", set())
            if tag in NOUN:
                ok = all(any(x in features for x in group) for group in NOUN[tag])
            elif tag in VERB:
                ok = VERB[tag] is None or all(any(x in features for x in group) for group in VERB[tag])
            elif tag in ADJ:
                ok = any(re.search(ADJ[tag], x) for x in features)
            else:
                ok = False
            ok = ok or in_apertium(second, form, tag)
            checked += 1
            if not ok:
                known = "not that form" if lemma in paradigms or second else "no paradigm"
                problems.append(f"form: {lemma} {form} = {tag} ({known}, {where}; found: {sorted(features)[:4] or [sorted(t) for s, t in second if s == form.lower()][:3]})")
    problems += entry_problems(chapters, apertium, reviewed["entries"])
    options = 0
    for ch in chapters:
        accepted = {e["sentence"]: {a.lower() for a in e["answers"]} for e in ch["exercises"] if e["kind"] == "translate"}
        for e in ch["exercises"]:
            if e["kind"] in ("pickForm", "chips"):
                wrongs = [e["prompt"].replace("___", o) for o in e["options"] if o != e["answer"]]
            elif e["kind"] == "spot":
                wrongs = [e["prompt"]]
            else:
                continue
            options += len(wrongs)
            problems += [f"option: {e['id']}: '{w}' is offered as wrong but accepted elsewhere"
                         for w in wrongs if w.lower() in accepted[e["sentence"]]]
    print(f"{options} wrong options compared with the accepted answers")
    print(f"{len(words)} words spell-checked, {checked} forms checked against paradigms, "
          f"{len(reviewed['lemmas'])} words and {len(reviewed['forms'])} forms reviewed by hand")
    for p in problems:
        print("::error::" + p if os.environ.get("CI") else p)
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())

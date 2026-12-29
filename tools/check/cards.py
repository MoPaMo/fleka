"""Reads every teaching card the way a learner does and lists Croatian words that nobody has explained yet.

A word on a card is fine if an earlier chapter or an earlier step used it, if the card itself gives its English
meaning, or if it is another form of a word that's fine. CI runs this: python3 tools/check/cards.py
"""
import glob
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
WORD = re.compile(r"[\wčćđšžČĆĐŠŽ]+")
# Tokens that are English on the cards, or forms so short that they are quoted as endings.
ENGLISH = set("""a i on to me more do pet most put sat sam za se je po ja mi ti vi si u na o san tek dance brave dug
grad fast spot pas sir mom tata mama baka one red male""".split()) - {"tata", "mama", "baka", "pas"}


NUMBERS = {"1": "one", "2": "two", "3": "three", "4": "four", "5": "five", "6": "six", "7": "seven", "8": "eight", "9": "nine",
           "10": "ten", "11": "eleven", "12": "twelve", "13": "thirteen", "14": "fourteen", "15": "fifteen", "16": "sixteen", "17": "seventeen", "18": "eighteen", "19": "nineteen",
           "20": "twenty", "30": "thirty", "40": "forty", "50": "fifty", "60": "sixty", "70": "seventy", "80": "eighty", "90": "ninety"}


def matches(word, found):
    if word == "not":
        return found in ("not", "don", "doesn", "isn")
    return found == word or found == word + "ing" or (len(word) > 2 and found.startswith(word[:max(3, len(word) - 1)]))


def explained(meaning, english):
    """Whether one of the meanings stands on the card, in any form: to study is there if studying is."""
    for gloss in re.split(r"[,;()]", meaning):
        need = set(words_of(gloss)) - {"to", "a", "the", "of", "as"}
        if need and all(any(matches(n, e) for e in english) for n in need):
            return True
    return False


def words_of(text):
    return [w.lower() for w in WORD.findall(text.replace("**", "").replace("*", ""))]


# Letters and pieces of words that only look like a later word.
PIECES = {*((f"ec{n:02d}", "s") for n in range(1, 21)), ("ec01", "li"), ("ec18", "da"), ("ec24", "li"), ("ec25", "li"), ("ec06", "od"), ("ec06", "do"), ("ec13", "ni"), ("ec33", "ni"),
          ("ec04", "da"), ("ec08", "tu"), ("ec09", "gotovo"), ("ec13", "ono")}


def main():
    chapters = []
    for path in sorted(glob.glob(os.path.join(ROOT, "content", "chapters", "ec*.json"))):
        with open(path, encoding="utf-8") as f:
            chapters.append(json.load(f))
    lemma, meaning, phrases = {}, {}, {}
    for ch in chapters:
        for w in ch["words"]:
            if " " in w["form"]:
                phrases[w["form"]] = w["en"]
            lemma.setdefault(w["form"], w["lemma"])
            meaning.setdefault(w["lemma"], w["en"])
        for lem, forms in ch["forms"].items():
            for form, _ in forms:
                lemma.setdefault(form.lower(), lem)
    known, problems = set(), []
    for ch in chapters:
        order = {p["id"]: i for i, p in enumerate(ch["grammarPoints"])}
        text_of = {s["id"]: s for s in ch["sentences"]}
        first = {}
        for ex in ch["exercises"]:
            if not ex.get("extra"):
                first.setdefault(ex["sentence"], max(order[p] for p in ex["points"]))
        for i, point in enumerate(ch["grammarPoints"]):
            for n, card in enumerate(point["teach"], 1):
                rows = [" ".join(r) for r in card.get("table", [])]
                question = card.get("question", {})
                parts = [*card["text"], *rows, card.get("compare", ""), question.get("prompt", ""), question.get("en") or "",
                         question.get("explain", ""), *question.get("options", [])]
                for more in card.get("more", []):
                    parts += [more["title"], *more.get("text", []), *(" ".join(r) for r in more.get("table", []))]
                for sid in card.get("examples", []):
                    parts += [text_of[sid]["hr"], text_of[sid]["en"]]
                text = " ".join(parts)
                english = set(words_of(text))
                english |= {NUMBERS[t] for t in english if t in NUMBERS}
                # A fixed phrase is explained as a whole: laku noć is good night, not light + night.
                units = {t for p, en in phrases.items() if set(p.split()) <= set(words_of(text)) and explained(en, english)
                         for t in p.split()}
                for token in dict.fromkeys(words_of(text)):
                    lem = lemma.get(token)
                    if token in units and lem:
                        known.add(lem)
                    if (ch["id"], token) in PIECES:
                        continue
                    if not lem or token in ENGLISH or lem in known or meaning.get(lem) == "a name":
                        continue
                    if lem in meaning and not explained(meaning[lem], english):
                        problems.append(f"{point['id']} card {n}: '{token}' ({meaning[lem]})")
                    known.add(lem)
            # What this step's sentences bring along is known from the next step on.
            for sid, last in first.items():
                if last <= i:
                    known |= {lemma[t] for t in words_of(text_of[sid]["hr"]) if t in lemma}
        for s in ch["sentences"]:
            known |= {lemma[t] for t in words_of(s["hr"]) if t in lemma}
        known |= {w["lemma"] for w in ch["words"]}
    for p in problems:
        print(p)
    print(f"{len(problems)} words on cards that nobody has explained yet" if problems else "Every word on the cards is explained.")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())

"""Library for authoring Fleka chapters.

A chapter is authored once as grammar points (with teaching cards) and sentences.
Every exercise is derived from the sentences: understand (meaning), pick the form,
ending chips, sentence builder, tap what you hear, translate, dictation, speaking.
"""
import json
import os
import random
import re
import zlib

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "content", "chapters")
WORD = r"[\wčćđšžČĆĐŠŽ]+"

with open(os.path.join(ROOT, "content", "ec-index.json"), encoding="utf-8") as f:
    _index = json.load(f)
EC_INDEX = {c["number"]: c for c in (_index["chapters"] if isinstance(_index, dict) and "chapters" in _index else _index)
            if isinstance(c, dict) and c.get("kind") == "chapter"}

# ------------------------------------------------------------------ word forms
# LEX: lemma -> [[form, tags]], used by the app to say "you wrote X (tags); this needs Y (tags)".
LEX = {}


def noun_a(lemma, a, g, dl):
    LEX[lemma] = [[lemma, "N sg"], [a, "A sg"], [g, "G sg"], [dl, "DL sg"]]


def noun_thing(lemma, g, dl):
    LEX[lemma] = [[lemma, "N/A sg"], [g, "G sg"], [dl, "DL sg"]]


def noun_alive(lemma, ag, dl):
    LEX[lemma] = [[lemma, "N sg"], [ag, "A/G sg"], [dl, "DL sg"]]


def verb(inf, p3, p1, p1pl=None, p2=None):
    forms = [[inf, "inf"], [p3, "pres-3"], [p1, "pres-1"]]
    if p1pl:
        forms.append([p1pl, "pres-1pl"])
    if p2:
        forms.append([p2, "pres-2"])
    LEX[inf] = forms


# MEANING: lemma -> English. FORM_LEMMA: inflected form (lowercase) -> lemma.
MEANING = {}
FORM_LEMMA = {}


def mean(**pairs):
    MEANING.update(pairs)


def means(table):
    """Add meanings from 'lemma: meaning' lines."""
    for line in table.strip().splitlines():
        lemma, meaning = line.split(":", 1)
        MEANING[lemma.strip()] = meaning.strip()


def forms(table):
    """Add inflected forms from 'form form ...: lemma' lines."""
    for line in table.strip().splitlines():
        left, lemma = line.split(":", 1)
        for form in left.split():
            FORM_LEMMA[form.lower()] = lemma.strip()


def names(*items):
    for name in items:
        MEANING[name] = "a name"


def lemma_of(token):
    t = token.lower()
    if t in FORM_LEMMA:
        return FORM_LEMMA[t]
    for lemma, fs in LEX.items():
        if any(form.lower() == t for form, _ in fs):
            return lemma
    for lemma in MEANING:
        if lemma.lower() == t:
            return lemma
    return None


def lex_entry(token):
    """(lemma, tag, forms) for a token listed in LEX, else None."""
    t = token.lower()
    for lemma, fs in LEX.items():
        for form, tag in fs:
            if form.lower() == t:
                return lemma, tag, fs
    return None


def match_case(form, like):
    return form[0].upper() + form[1:] if like[0].isupper() and form[0].islower() else form


def auto_wrong(s, toks):
    """A distractor tile that tests the grammar: the other ending, the dictionary form, or the other person."""
    low = {t.lower() for t in toks}
    if s["chip"]:
        stem, ending, options = s["chip"]
        word = next(t for t in toks if t.startswith(stem + ending))
        tail = word[len(stem + ending):]
        alts = [stem + o + tail for o in options if o != ending and (stem + o + tail).lower() not in low]
        lemma = lemma_of(word)
        return [lemma] if lemma in alts else alts[:1]
    for t in reversed(toks):
        hit = lex_entry(t)
        if hit and hit[1] in ("A sg", "A/G sg") and hit[0].lower() not in low:
            return [match_case(hit[0], t)]
    for t in toks:
        hit = lex_entry(t)
        if hit and hit[1] in ("pres-1", "pres-3"):
            other = "pres-3" if hit[1] == "pres-1" else "pres-1"
            for form, tag in hit[2]:
                if tag == other and form.lower() not in low:
                    return [match_case(form, t)]
    return []


def word_entry(token):
    lemma = lemma_of(token)
    assert lemma in MEANING, f"no English meaning for '{token}'"
    return {"form": token.lower(), "lemma": lemma, "en": MEANING[lemma]}


def is_pres1(token):
    t = token.lower()
    return any(form == t and tag.endswith("pres-1") for fs in LEX.values() for form, tag in fs)


# ------------------------------------------------------------------ authoring helpers
def S(hr, en, points, pick=None, chip=None, wrong=(), alt=(), why=None, speak=None, mean=None, listen=None):
    """A sentence. pick=(word, options); chip=(stem, ending, endings); wrong = extra tiles;
    alt = other accepted translations; mean = wrong English meanings for the comprehension item."""
    return dict(hr=hr, en=en, points=points, pick=pick, chip=chip, wrong=list(wrong), alt=list(alt),
                why=why, speak=speak, mean=list(mean or []), listen=listen)


def Q(prompt, options, answer, explain, en=None):
    assert answer in options, (prompt, answer)
    return {"prompt": prompt, "en": en, "options": list(options), "answer": answer, "explain": explain}


def T(*text, table=None, examples=(), q=None, title=None):
    """One teaching card. examples are sentence numbers of the same chapter."""
    return {"title": title, "text": list(text), "table": table, "examples": list(examples), "question": q}


def P(pid, title, rule, *cards):
    return {"id": pid, "title": title, "rule": rule, "teach": list(cards)}


# ------------------------------------------------------------------ building
GLOSSED = set()


def words(text):
    return re.findall(WORD, text)


def rng(key):
    return random.Random(zlib.crc32(key.encode("utf-8")))


def shuffled(items, key):
    items = list(items)
    rng(key).shuffle(items)
    return items


def blank(hr, word):
    m = re.search(r"(?<![\wčćđšžČĆĐŠŽ])" + re.escape(word) + r"(?![\wčćđšžČĆĐŠŽ])", hr)
    assert m, (hr, word)
    return hr[:m.start()] + "___" + hr[m.end():]


def dedupe(items):
    seen, out = set(), []
    for x in items:
        if x not in seen:
            seen.add(x)
            out.append(x)
    return out


# He and she share one verb form in Croatian, so they are never swapped for each other.
PERSON_SWAPS = [("I'm ", ["She's ", "We're "]), ("She's ", ["I'm ", "We're "]), ("He's ", ["I'm ", "We're "]),
                ("We're ", ["I'm ", "She's "]), ("I ", ["She "])]


def auto_meanings(s, others):
    """Wrong meanings: a person swap if the English allows it, then the closest other sentences."""
    out = []
    for prefix, swaps in PERSON_SWAPS:
        if s["en"].startswith(prefix) and prefix != "I ":
            out += [swap + s["en"][len(prefix):] for swap in swaps]
            break
    mine = set(re.findall(r"[a-z']+", s["en"].lower()))

    def closeness(other):
        theirs = set(re.findall(r"[a-z']+", other.lower()))
        return len(mine & theirs) / max(1, len(mine | theirs))

    def shape(text):
        return (" " in text.strip(), text.strip().endswith("?"))

    alike = [o for o in others if shape(o) == shape(s["en"]) and o != s["en"]]
    pool = alike if len(alike) >= 2 else [o for o in others if o != s["en"]]
    for other in sorted(pool, key=lambda o: (-closeness(o), o)):
        out.append(other)
    return out


def chapter(num, points, tip, sentences):
    meta = EC_INDEX[num]
    cid = f"ec{num:02d}"
    rules = {f"{cid}.{p['id']}": p["rule"] for p in points}
    words_out = []
    for s in sentences:
        for t in words(s["hr"]):
            entry = word_entry(t)
            if entry["form"] not in GLOSSED:
                GLOSSED.add(entry["form"])
                words_out.append(entry)
    english = [s["en"] for s in sentences]
    out_sentences, exercises = [], []
    for i, s in enumerate(sentences, 1):
        sid = f"{cid}.s{i}"
        out_sentences.append({"id": sid, "hr": s["hr"], "en": s["en"]})
        pts = [f"{cid}.{p}" for p in s["points"]]
        for p in pts:
            assert p in rules, f"{sid}: unknown point {p}"
        why = s["why"] or rules[pts[0]]
        base = {"points": pts, "sentence": sid}
        toks = words(s["hr"])

        wrong_meanings = dedupe([m for m in s["mean"] + auto_meanings(s, english) if m != s["en"]])[:2]
        if wrong_meanings:
            exercises.append({**base, "id": f"{sid}.meaning", "kind": "meaning", "prompt": s["hr"],
                              "options": shuffled([s["en"]] + wrong_meanings, sid + "m"), "answer": s["en"],
                              "explain": why})
        if s["pick"]:
            word, options = s["pick"]
            assert word in options and len(set(options)) == len(options), s
            exercises.append({**base, "id": f"{sid}.pick", "kind": "pickForm", "prompt": blank(s["hr"], word),
                              "en": s["en"], "options": shuffled(options, sid + "p"), "answer": word, "explain": why})
        if s["chip"]:
            stem, ending, options = s["chip"]
            assert ending in options, s
            word = next(t for t in toks if t.startswith(stem + ending))
            exercises.append({**base, "id": f"{sid}.chip", "kind": "chips",
                              "prompt": blank(s["hr"], word).replace("___", stem + "___" + word[len(stem + ending):], 1),
                              "en": s["en"], "options": shuffled(options, sid + "c"), "answer": ending, "explain": why})
        answers = dedupe([s["hr"]] + s["alt"])
        if len(toks) >= 2:
            wrong = s["wrong"] or ([o for o in s["pick"][1] if o != s["pick"][0] and " " not in o][:1] if s["pick"] else [])
            wrong = wrong or auto_wrong(s, toks)
            exercises.append({**base, "id": f"{sid}.build", "kind": "build", "en": s["en"],
                              "tiles": shuffled(toks + wrong, sid + "b"), "answers": answers, "explain": why})
            if len(toks) <= 7:
                exercises.append({**base, "id": f"{sid}.hear", "kind": "hear",
                                  "tiles": shuffled(toks + wrong, sid + "h"), "answers": [s["hr"]], "explain": why})
        translations = list(answers)
        if is_pres1(toks[0]) and not s["hr"].startswith("Ja "):
            translations.append("Ja " + s["hr"][0].lower() + s["hr"][1:])
        exercises.append({**base, "id": f"{sid}.translate", "kind": "translate", "en": s["en"],
                          "answers": dedupe(translations), "explain": why})
        listen = s["listen"] if s["listen"] is not None else len(toks) <= 5
        if listen:
            exercises.append({**base, "id": f"{sid}.listen", "kind": "listen", "answers": [s["hr"]], "explain": why})
        speak = s["speak"] if s["speak"] is not None else len(toks) <= 5
        if speak:
            exercises.append({**base, "id": f"{sid}.speak", "kind": "speak", "answers": [" ".join(toks)], "explain": why})

    used = {w.lower() for s in sentences for w in words(s["hr"])}
    used |= {o.lower() for s in sentences if s["pick"] for o in s["pick"][1] for o in words(o)}
    lexicon = {lemma: fs for lemma, fs in LEX.items() if any(form.lower() in used for form, _ in fs)}

    def card(c):
        out = {"text": c["text"]}
        if c["title"]:
            out["title"] = c["title"]
        if c["table"]:
            out["table"] = c["table"]
        if c["examples"]:
            for n in c["examples"]:
                assert 1 <= n <= len(sentences), f"{cid}: example {n} out of range"
            out["examples"] = [f"{cid}.s{n}" for n in c["examples"]]
        if c["question"]:
            out["question"] = {k: v for k, v in c["question"].items() if v is not None}
        return out

    grammar = []
    for p in points:
        assert any(q["question"] for q in p["teach"]), f"{cid}.{p['id']}: needs a check question"
        grammar.append({"id": f"{cid}.{p['id']}", "title": p["title"], "rule": p["rule"],
                        "teach": [card(c) for c in p["teach"]]})
    tip = dict(tip)
    tip["examples"] = [f"{cid}.s{n}" for n in tip.pop("example_numbers")]
    return {
        "id": cid, "number": num, "title": meta["title"], "unit": meta["unit"], "unitName": meta["unitName"],
        "ecUrl": meta["url"], "grammarPoints": grammar, "tip": tip, "sentences": out_sentences,
        "exercises": exercises, "forms": lexicon, "words": words_out,
    }


def write(chapters):
    os.makedirs(OUT, exist_ok=True)
    for ch in chapters:
        path = os.path.join(OUT, ch["id"] + ".json")
        with open(path, "w", encoding="utf-8") as f:
            json.dump(ch, f, ensure_ascii=False, indent=1)
            f.write("\n")
        kinds = {}
        for e in ch["exercises"]:
            kinds[e["kind"]] = kinds.get(e["kind"], 0) + 1
        print(f"{ch['id']}: {len(ch['grammarPoints'])} points, {len(ch['sentences'])} sentences, "
              f"{len(ch['exercises'])} exercises {kinds}")

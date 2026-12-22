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

import alternatives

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
# GENDER: noun lemma -> "f", "m" or "n", for the word list and the gender game.
GENDER = {}
MASCULINE_A = {"tata", "vođa"}
MASCULINE_O = {"auto", "posao"}
FEMININE_CONSONANT = {"noć", "krv", "obitelj", "večer", "riječ", "ljubav", "sol", "kost", "bol", "jesen", "ponoć"}
GENDER.update({w: "m" for w in "autobus brod dan džep galeb jež kruh put ručak sat sjever jug sok tjedan vjetar vlak".split()})
GENDER.update({w: "f" for w in "krv noć ponoć pjesma svinja šalica televizija večera".split()})
GENDER.update({w: "n" for w in "more pismo podne voće vrijeme".split()})


def noun_a(lemma, a, g, dl):
    LEX[lemma] = [[lemma, "N sg"], [a, "A sg"], [g, "G sg"], [dl, "DL sg"]]
    GENDER[lemma] = "m" if lemma in MASCULINE_A else "f"


def noun_thing(lemma, g, dl):
    LEX[lemma] = [[lemma, "N/A sg"], [g, "G sg"], [dl, "DL sg"]]
    if lemma in FEMININE_CONSONANT:
        GENDER[lemma] = "f"
    elif lemma.endswith(("o", "e")) and lemma not in MASCULINE_O:
        GENDER[lemma] = "n"
    else:
        GENDER[lemma] = "m"


def noun_alive(lemma, ag, dl):
    LEX[lemma] = [[lemma, "N sg"], [ag, "A/G sg"], [dl, "DL sg"]]
    GENDER[lemma] = "m"


def verb(inf, p3, p1, p1pl=None, p2=None, p2pl=None):
    forms = [[inf, "inf"], [p3, "pres-3"], [p1, "pres-1"]]
    if p1pl:
        forms.append([p1pl, "pres-1pl"])
    if p2:
        forms.append([p2, "pres-2"])
    if p2pl:
        forms.append([p2pl, "pres-2pl"])
    LEX[inf] = forms


# Adjective tags, shown to the learner in "You wrote X (tag); this needs Y (tag)".
MASC, FEM, NEUT = "masc", "fem", "neut"
LONG = "masc before a noun, or plural (men or mixed)"
FEM_A = "fem A"
ALIVE_A = "A, male person or animal"
PLURAL_F = "plural (only women)"
NEUT_SOFT = "neut, or plural (only women)"
SOFT = ("č", "ć", "š", "ž", "đ", "j")


def adj(m, stem=None, skip=()):
    """An adjective by its dictionary (masculine) form. stem is needed when the a drops (dobar: dobr).
    skip leaves out forms that double as other words (jako, malo, puno)."""
    st = stem or (m[:-1] if m.endswith("i") else m)
    soft = st.endswith(SOFT)
    fs = [[m, MASC], [st + "a", FEM], [st + ("e" if soft else "o"), NEUT_SOFT if soft else NEUT]]
    if not m.endswith("i"):
        fs.append([st + "i", LONG])
    fs += [[st + "u", FEM_A], [st + ("eg" if soft else "og"), ALIVE_A]]
    if not soft:
        fs.append([st + "e", PLURAL_F])
    LEX[m] = [f for f in fs if f[0] not in skip]


ADJ_SWAP = {FEM: MASC, NEUT: MASC, NEUT_SOFT: MASC, MASC: FEM, FEM_A: FEM, ALIVE_A: LONG, LONG: MASC, PLURAL_F: LONG}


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
    for t in reversed(toks):
        hit = lex_entry(t)
        if hit and hit[1] in ADJ_SWAP:
            for form, tag in hit[2]:
                if tag == ADJ_SWAP[hit[1]] and form.lower() not in low:
                    return [match_case(form, t)]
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
    entry = {"form": token.lower(), "lemma": lemma, "en": MEANING[lemma]}
    # Only common nouns get a gender: names and places stay out of the gender game.
    if lemma in GENDER and lemma[0].islower() and MEANING[lemma] != "a name":
        entry["g"] = GENDER[lemma]
    return entry


# Words that must stay second in the sentence (as in the app's answer checker).
CLITICS = {"se", "me", "te", "ga", "ju", "je", "nas", "vas", "sam", "si", "smo", "ste", "su", "li", "mi", "ti",
           "mu", "joj", "nam", "vam", "im", "bi"}
PRONOUN = {"pres-1": "Ja", "pres-2": "Ti", "pres-1pl": "Mi", "pres-2pl": "Vi"}


def with_pronoun(hr, toks):
    """The sentence with its subject pronoun added (Brijem se. -> Ja se brijem.), or None."""
    first = lex_entry(toks[0])
    if not first or first[1] not in PRONOUN or toks[0].lower() in ("ja", "ti", "mi", "vi"):
        return None
    pronoun = PRONOUN[first[1]]
    verb_word = toks[0][0].lower() + toks[0][1:]
    rest = hr[len(toks[0]):]
    if len(toks) > 1 and toks[1].lower() in CLITICS:
        clitic = toks[1]
        after = rest.lstrip()[len(clitic):]
        return f"{pronoun} {clitic} {verb_word}{after}"
    return f"{pronoun} {verb_word}{rest}"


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


# Minimal pairs for comprehension items: one word swapped for its opposite.
OPPOSITES = {
    "big": "small", "small": "big", "little": "big", "new": "old", "old": "new", "young": "old",
    "cold": "warm", "warm": "cold", "hot": "cold", "expensive": "cheap", "cheap": "expensive",
    "slow": "fast", "fast": "slow", "slowly": "fast", "long": "short", "short": "long", "full": "empty",
    "empty": "full", "healthy": "sick", "tall": "short", "deep": "shallow", "strong": "weak", "weak": "strong",
    "happy": "sad", "sad": "happy", "hungry": "thirsty", "thirsty": "hungry", "good": "bad", "bad": "good",
    "well": "badly", "badly": "well", "heavy": "light", "light": "dark", "dark": "light", "sweet": "salty",
    "salty": "sweet", "black": "white", "white": "black", "red": "green", "green": "red", "blue": "green",
    "yellow": "red", "brown": "black", "grey": "white", "open": "closed", "closed": "open",
    "me": "us", "us": "me", "him": "her", "her": "him", "morning": "evening", "evening": "morning",
    "tomorrow": "today", "today": "tomorrow", "early": "late", "late": "early", "north": "south", "south": "north",
}
STOP = {"the", "a", "an", "is", "are", "i'm", "she's", "he's", "we're", "you're", "it's", "to", "of", "and", "i",
        "you", "my", "at", "in", "on", "for", "isn't", "a", "very"}


SECONDARY = {"me", "us", "him", "her", "morning", "evening", "tomorrow", "today", "north", "south"}
PHRASES = [("a little", "a lot"), ("a lot", "a little")]
GREETING = {"morning", "evening", "day", "night", "trip", "luck"}


def opposite(en):
    """The sentence with one word flipped to its opposite (describing words first), or None."""
    for a, b in PHRASES:
        m = re.search(r"(?<![\w'-])" + a + r"(?=[.,!?)]|$)", en)
        if m:
            return en[:m.start()] + b + en[m.end():]
    words = list(re.finditer(r"(?<![\w'-])[A-Za-z]+(?![\w'-])", en))
    for secondary in (False, True):
        for i, m in enumerate(words):
            word = m.group(0)
            low = word.lower()
            if low not in OPPOSITES or (low in SECONDARY) != secondary:
                continue
            after = words[i + 1].group(0).lower() if i + 1 < len(words) else None
            before = words[i - 1].group(0).lower() if i > 0 else None
            if low in ("good", "bad") and after in GREETING:
                continue
            if before == "as" and low in ("early", "late"):
                continue
            if low in ("him", "her") and re.match(r"\s*\w", en[m.end():]):
                continue  # her name, her book: possessive, not object
            swap = OPPOSITES[low]
            swap = swap.capitalize() if word[0].isupper() else swap
            out = en[:m.start()] + swap + en[m.end():]
            if before in ("a", "an"):
                article = "an" if swap[0].lower() in "aeiou" else "a"
                b = words[i - 1]
                out = out[:b.start()] + (article.capitalize() if b.group(0)[0].isupper() else article) + out[b.end():]
            return out
    return None


# He and she share one verb form in Croatian, so they are never swapped for each other.
PERSON_SWAPS = [("I'm ", ["She's ", "We're "]), ("She's ", ["I'm ", "We're "]), ("He's ", ["I'm ", "We're "]),
                ("We're ", ["I'm ", "She's "]), ("I ", ["She "])]


def auto_meanings(s, others):
    """Wrong meanings: a person swap if the English allows it, a minimal pair with one word flipped,
    then other sentences that share content words."""
    out = []
    hinted = "(" in s["en"]
    for prefix, swaps in PERSON_SWAPS:
        if s["en"].startswith(prefix) and prefix != "I " and not hinted:
            rest = s["en"][len(prefix):]
            singular = rest.startswith(("a ", "an "))
            out += [swap + rest for swap in swaps if not (singular and swap == "We're ")]
            break
    flipped = opposite(s["en"])
    if flipped:
        out.insert(min(1, len(out)), flipped)

    def content(text):
        return set(re.findall(r"[a-z']+", text.lower())) - STOP

    mine = content(s["en"])

    def closeness(other):
        theirs = content(other)
        return len(mine & theirs) / max(1, len(mine | theirs))

    def shape(text):
        return (" " in text.strip(), text.strip().endswith("?"))

    alike = [o for o in others if shape(o) == shape(s["en"]) and o != s["en"]]
    pool = alike if len(alike) >= 2 else [o for o in others if o != s["en"]]
    for other in sorted(pool, key=lambda o: (-closeness(o), zlib.crc32((s["en"] + o).encode("utf-8")))):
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
        if s["pick"] and len(toks) >= 2:
            word, options = s["pick"]
            lowered = {t.lower() for t in toks}
            wrongs = [o for o in options if o != word and " " not in o and o.lower() not in lowered]
            if wrongs and toks.count(word) == 1:
                shown = blank(s["hr"], word).replace("___", wrongs[0], 1)
                exercises.append({**base, "id": f"{sid}.spot", "kind": "spot", "prompt": shown, "en": s["en"],
                                  "tiles": words(shown), "answer": wrongs[0], "answers": [s["hr"]], "explain": why})
        if s["chip"]:
            stem, ending, options = s["chip"]
            assert ending in options, s
            word = next(t for t in toks if t.startswith(stem + ending))
            exercises.append({**base, "id": f"{sid}.chip", "kind": "chips",
                              "prompt": blank(s["hr"], word).replace("___", stem + "___" + word[len(stem + ending):], 1),
                              "en": s["en"], "options": shuffled(options, sid + "c"), "answer": ending, "explain": why})
        answers = dedupe([s["hr"]] + s["alt"] + alternatives.ALSO.get(s["hr"], []))
        if len(toks) >= 2:
            wrong = s["wrong"] or ([o for o in s["pick"][1] if o != s["pick"][0] and " " not in o][:1] if s["pick"] else [])
            wrong = wrong or auto_wrong(s, toks)
            exercises.append({**base, "id": f"{sid}.build", "kind": "build", "en": s["en"],
                              "tiles": shuffled(toks + wrong, sid + "b"), "answers": answers, "explain": why})
            if len(toks) <= 7:
                exercises.append({**base, "id": f"{sid}.hear", "kind": "hear",
                                  "tiles": shuffled(toks + wrong, sid + "h"), "answers": [s["hr"]], "explain": why})
        translations = list(answers)
        variant = with_pronoun(s["hr"], toks)
        if variant:
            translations.append(variant)
        translations = alternatives.extra(s["hr"], translations, lambda w: (lex_entry(w) or (None, None, None))[1])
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
    from writing import TASKS
    writing = []
    for i, task in enumerate(TASKS.get(num, []), 1):
        for p in task["points"]:
            assert f"{cid}.{p}" in rules, f"{cid} writing task {i}: unknown point {p}"
        writing.append({"id": f"{cid}.w{i}", "task": task["task"], "hint": task["hint"], "example": task["example"],
                        "points": [f"{cid}.{p}" for p in task["points"]]})
    tip = dict(tip)
    tip["examples"] = [f"{cid}.s{n}" for n in tip.pop("example_numbers")]
    return {
        "id": cid, "number": num, "title": meta["title"], "unit": meta["unit"], "unitName": meta["unitName"],
        "ecUrl": meta["url"], "grammarPoints": grammar, "tip": tip, "sentences": out_sentences,
        "exercises": exercises, "forms": lexicon, "words": words_out, "writing": writing,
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

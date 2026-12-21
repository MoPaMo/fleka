"""Builds content/chapters/ec01.json ... ec05.json for EC chapters 1-5.

Each sentence is authored once; the exercises (pick the form, ending chips,
sentence builder, translation, listening, speaking) are derived from it.
Run: python3 -I tools/content/build_ec01_05.py
"""
import json
import os
import random
import re
import zlib

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "content", "chapters")
EC = "https://www.easy-croatian.com/2014/11/{}.html"

# Word forms, so the app can say "you wrote X (tags); this needs Y (tags)".
NOUN_A = {  # nouns in -a: N, A, G, DL singular
    "kava": "kava kavu kave kavi", "knjiga": "knjiga knjigu knjige knjizi",
    "voda": "voda vodu vode vodi", "juha": "juha juhu juhe juhi",
    "večera": "večera večeru večere večeri", "baka": "baka baku bake baki",
    "televizija": "televizija televiziju televizije televiziji",
    "pjesma": "pjesma pjesmu pjesme pjesmi", "pizza": "pizza pizzu pizze pizzi",
    "jabuka": "jabuka jabuku jabuke jabuci", "riba": "riba ribu ribe ribi",
    "mama": "mama mamu mame mami", "tata": "tata tatu tate tati",
    "teta": "teta tetu tete teti", "sestra": "sestra sestru sestre sestri",
    "čaša": "čaša čašu čaše čaši", "šalica": "šalica šalicu šalice šalici",
    "Ana": "Ana Anu Ane Ani", "Luka": "Luka Luku Luke Luki",
}
NOUN_THING = {  # A = N: N/A, G, DL singular
    "pivo": "pivo piva pivu", "more": "more mora moru", "vino": "vino vina vinu",
    "mlijeko": "mlijeko mlijeka mlijeku", "auto": "auto auta autu",
    "pismo": "pismo pisma pismu", "voće": "voće voća voću", "film": "film filma filmu",
    "kruh": "kruh kruha kruhu", "sok": "sok soka soku", "ručak": "ručak ručka ručku",
    "vlak": "vlak vlaka vlaku",
}
NOUN_ALIVE = {  # people and animals: N, A/G, DL singular
    "brat": "brat brata bratu", "konj": "konj konja konju", "galeb": "galeb galeba galebu",
    "Goran": "Goran Gorana Goranu", "pas": "pas psa psu", "magarac": "magarac magarca magarcu",
    "Marko": "Marko Marka Marku", "Dario": "Dario Darija Dariju", "Hrvoje": "Hrvoje Hrvoja Hrvoju",
}
VERBS = {  # inf: pres-3, pres-1 (pres-2 where EC uses it)
    "čitati": "čita čitam", "kuhati": "kuha kuham", "spavati": "spava spavam",
    "učiti": "uči učim", "pjevati": "pjeva pjevam", "plivati": "pliva plivam",
    "voziti": "vozi vozim", "trčati": "trči trčim", "jesti": "jede jedem",
    "pisati": "piše pišem", "plesati": "pleše plešem", "plakati": "plače plačem",
    "piti": "pije pijem", "sjediti": "sjedi sjedim", "zijevati": "zijeva zijevam",
    "gledati": "gleda gledam", "čekati": "čeka čekam", "slušati": "sluša slušam",
    "tražiti": "traži tražim", "trebati": "treba trebam", "imati": "ima imam",
    "vidjeti": "vidi vidim", "voljeti": "voli volim", "poznavati": "poznaje poznajem",
    "rezati": "reže režem", "znati": "zna znam",
}


def lexicon():
    forms = {}
    for lemma, s in NOUN_A.items():
        n, a, g, dl = s.split()
        forms[lemma] = [[n, "N sg"], [a, "A sg"], [g, "G sg"], [dl, "DL sg"]]
    for lemma, s in NOUN_THING.items():
        na, g, dl = s.split()
        forms[lemma] = [[na, "N/A sg"], [g, "G sg"], [dl, "DL sg"]]
    for lemma, s in NOUN_ALIVE.items():
        n, ag, dl = s.split()
        forms[lemma] = [[n, "N sg"], [ag, "A/G sg"], [dl, "DL sg"]]
    for inf, s in VERBS.items():
        p3, p1 = s.split()
        forms[inf] = [[inf, "inf"], [p3, "pres-3"], [p1, "pres-1"]]
    forms["imati"] += [["nema", "neg pres-3"], ["nemam", "neg pres-1"]]
    forms["raditi"] = [["raditi", "inf"], ["radi", "pres-3"], ["radim", "pres-1"], ["radiš", "pres-2"]]
    return forms


LEX = lexicon()


# English meanings: lemma -> meaning, and inflected forms -> lemma.
NAMES = "Ana Goran Ivana Marko Ivan Ines Luka Josip Ante Dario Hrvoje Kruno Brad Pitt".split()
MEANING = {
    "dan": "day", "dobar": "good", "džep": "pocket", "jež": "hedgehog", "krv": "blood", "lijepo": "beautifully",
    "ljudi": "people", "noć": "night", "prije": "before", "svinja": "pig", "vođa": "leader", "zec": "rabbit",
    "čaša": "glass", "šalica": "cup, mug", "jesti": "eat", "još": "still", "kuhati": "cook", "on": "he",
    "ona": "she", "piti": "drink", "pisati": "write", "pjevati": "sing", "plakati": "cry", "plesati": "dance",
    "plivati": "swim", "sjediti": "sit", "spavati": "sleep", "trčati": "run", "uvijek": "always (još uvijek: still)",
    "učiti": "study, learn", "već": "already", "voziti": "drive", "zijevati": "yawn", "čitati": "read",
    "baka": "grandma", "gledati": "watch", "imati": "have", "jabuka": "apple", "juha": "soup", "kava": "coffee",
    "knjiga": "book", "mama": "Mom", "pizza": "pizza", "pjesma": "song", "raditi": "do, work", "riba": "fish",
    "sestra": "sister", "slušati": "listen to", "tata": "Dad", "televizija": "TV", "teta": "aunt",
    "tražiti": "look for", "trebati": "need", "večera": "supper", "voda": "water", "čekati": "wait for",
    "što": "what", "možda": "maybe", "ne": "not", "nemati": "not have (ne + imati)", "nikad": "never",
    "obično": "usually", "opet": "again", "ponekad": "sometimes", "prvi": "first", "put": "time (prvi put: the first time)",
    "rijetko": "rarely", "sigurno": "surely", "skoro": "almost", "stalno": "all the time", "svaki": "every",
    "uopće": "at all (uopće ne: not at all)", "više": "more (više ne: not anymore)", "vjerojatno": "probably",
    "često": "often", "auto": "car", "brat": "brother", "film": "movie", "galeb": "seagull",
    "koga": "who (as the object)", "konj": "horse", "kruh": "bread", "magarac": "donkey", "mlijeko": "milk",
    "more": "sea", "pismo": "letter", "pivo": "beer", "poznavati": "know (a person)", "pas": "dog",
    "rezati": "cut", "ručak": "lunch", "sok": "juice", "vidjeti": "see", "vino": "wine", "vlak": "train",
    "voljeti": "love, like", "voće": "fruit", "znati": "know",
}
MEANING.update({n: "a name" for n in NAMES})
FORM_LEMMA = {
    "nema": "nemati", "nemam": "nemati", "anu": "Ana", "ivanu": "Ivana", "luku": "Luka", "antu": "Ante",
    "darija": "Dario", "gorana": "Goran", "hrvoja": "Hrvoje", "krunu": "Kruno", "marka": "Marko",
    "brada": "Brad", "pitta": "Pitt", "psa": "pas", "brata": "brat", "konja": "konj", "magarca": "magarac",
    "galeba": "galeb", "čašu": "čaša", "šalicu": "šalica", "radiš": "raditi", "radi": "raditi",
}
for lemma, forms in LEX.items():
    for form, _ in forms:
        FORM_LEMMA.setdefault(form.lower(), lemma)
LOWER_LEMMA = {k.lower(): k for k in MEANING}


def word_entry(token):
    t = token.lower()
    lemma = FORM_LEMMA.get(t) or LOWER_LEMMA.get(t)
    assert lemma in MEANING, f"no English meaning for '{token}'"
    return {"form": t, "lemma": lemma, "en": MEANING[lemma]}


GLOSSED = set()


# Short intro per grammar point, shown in the lesson right before its first exercise:
# (lines, mini table, example sentence number).
INTROS = {
    "ec01.cc": (["č sounds like ch in child.", "ć is a softer ch. Many Croatians say both alike, but spelling keeps them apart."],
                [["č", "čaša (glass)"], ["ć", "noć (night)"]], 1),
    "ec01.hooks": (["š = sh, ž = s in pleasure, đ = j in joke.", "dž, lj and nj each count as one letter."],
                   [["š", "šalica"], ["ž", "jež"], ["đ", "vođa"], ["lj", "ljudi"], ["nj", "svinja"]], 3),
    "ec02.pres3": (["To say what someone is doing, drop -ti from the infinitive.", "One word means both is reading and reads."],
                   [["čitati", "čita"], ["spavati", "spava"], ["učiti", "uči"]], 1),
    "ec02.pres1": (["For I, add -m. Croatian usually leaves out ja (I)."],
                   [["čita", "čitam"], ["spava", "spavam"], ["uči", "učim"]], 11),
    "ec02.irregular": (["A few verbs change more than -ti. Learn their he/she form; for I, still add -m."],
                       [["jesti", "jede", "jedem"], ["pisati", "piše", "pišem"], ["piti", "pije", "pijem"], ["trčati", "trči", "trčim"]], 5),
    "ec02.jos-vec": (["još = still, već = already.", "Both go right before the verb."],
                     [["još plače", "still crying"], ["već spava", "already asleep"]], 19),
    "ec03.a-u": (["What you eat, read or need is the object. Objects take the A case.", "Nouns in -a swap -a for -u."],
                 [["kava", "kavu"], ["knjiga", "knjigu"], ["voda", "vodu"]], 1),
    "ec03.no-prep": (["After čekati (wait for), slušati (listen to) and tražiti (look for) comes no extra word, just A."],
                     [["wait for Grandma", "čekam baku"], ["listen to a song", "slušam pjesmu"]], 8),
    "ec03.names": (["Names in -a change too.", "Names not in -a, like Ines, never change."],
                   [["Ana", "Anu"], ["Luka", "Luku"], ["Ines", "Ines"]], 13),
    "ec03.sto": (["A question starts with its question word, here Što (what).", "radiš asks one person you know."],
                 [["Što Ana radi?", "What is Ana doing?"], ["Što radiš?", "What are you doing?"]], 19),
    "ec04.ne": (["Put ne right before the verb. Nothing else changes."],
                [["gleda", "ne gleda"], ["trebam", "ne trebam"]], 1),
    "ec04.nemam": (["imati fuses with ne into one word."],
                   [["imam", "nemam"], ["ima", "nema"]], 3),
    "ec04.nikad": (["nikad (never) keeps the ne, unlike English."],
                   [["never drink", "nikad ne pijem"], ["never dances", "nikad ne pleše"]], 6),
    "ec04.jos-vise": (["Three more partners of ne."],
                      [["još ne", "not yet"], ["više ne", "not anymore"], ["uopće ne", "not at all"]], 9),
    "ec04.adverbs": (["Words for how often or how sure usually go before the verb.", "svaki dan (every day) often goes last."],
                     [["često", "often"], ["ponekad", "sometimes"], ["možda", "maybe"], ["opet", "again"]], 14),
    "ec05.no-change": (["Nouns in -o or -e don't change in A.", "Neither do things that end in a consonant."],
                       [["pivo", "pivo"], ["more", "more"], ["film", "film"]], 1),
    "ec05.add-a": (["People and animals that end in a consonant add -a in A."],
                   [["brat", "brata"], ["konj", "konja"], ["Goran", "Gorana"]], 16),
    "ec05.case-base": (["Some nouns shorten before the -a.", "Ante, Ivo and Kruno change like nouns in -a."],
                       [["pas", "psa"], ["magarac", "magarca"], ["Marko", "Marka"], ["Ante", "Antu"]], 21),
    "ec05.koga-sto": (["Ask with koga (who) or što (what). The answer stays in A."],
                      [["Koga Goran čeka?", "Anu."], ["Što Ana gleda?", "Film."]], 29),
}


def S(hr, en, points, pick=None, chip=None, wrong=(), alt=(), why=None, speak=None):
    return dict(hr=hr, en=en, points=points, pick=pick, chip=chip, wrong=list(wrong),
                alt=list(alt), why=why, speak=speak)


def words(text):
    return re.findall(r"[\wčćđšžČĆĐŠŽ]+", text)


def rng(key):
    return random.Random(zlib.crc32(key.encode("utf-8")))


def shuffled(items, key):
    items = list(items)
    rng(key).shuffle(items)
    return items


def blank(hr, word):
    """hr with the first whole-word occurrence of word replaced by ___."""
    m = re.search(r"(?<![\wčćđšžČĆĐŠŽ])" + re.escape(word) + r"(?![\wčćđšžČĆĐŠŽ])", hr)
    assert m, (hr, word)
    return hr[:m.start()] + "___" + hr[m.end():]


def chapter(num, title, points, tip, sentences):
    cid = f"ec{num:02d}"
    rules = {f"{cid}.{p['id']}": p.pop("rule") for p in points}
    words_out = []
    for s in sentences:
        for t in words(s["hr"]):
            entry = word_entry(t)
            if entry["form"] not in GLOSSED:
                GLOSSED.add(entry["form"])
                words_out.append(entry)
    out_sentences, exercises = [], []
    used = set()
    for i, s in enumerate(sentences, 1):
        sid = f"{cid}.s{i}"
        out_sentences.append({"id": sid, "hr": s["hr"], "en": s["en"]})
        pts = [f"{cid}.{p}" for p in s["points"]]
        why = s["why"] or rules[pts[0]]
        base = {"points": pts, "sentence": sid}
        toks = words(s["hr"])
        if s["pick"]:
            word, options = s["pick"]
            assert word in options, s
            exercises.append({**base, "id": f"{sid}.pick", "kind": "pickForm", "prompt": blank(s["hr"], word),
                              "en": s["en"], "options": shuffled(options, sid + "p"), "answer": word, "explain": why})
        if s["chip"]:
            stem, ending, options = s["chip"]
            assert ending in options, s
            word = next(t for t in toks if t.startswith(stem + ending))
            exercises.append({**base, "id": f"{sid}.chip", "kind": "chips",
                              "prompt": blank(s["hr"], word).replace("___", stem + "___" + word[len(stem + ending):], 1),
                              "en": s["en"], "options": shuffled(options, sid + "c"), "answer": ending, "explain": why})
        if len(toks) >= 2:
            wrong = s["wrong"] or ([o for o in s["pick"][1] if o != s["pick"][0] and " " not in o][:1] if s["pick"] else [])
            tiles = shuffled(toks + wrong, sid + "b")
            exercises.append({**base, "id": f"{sid}.build", "kind": "build", "en": s["en"], "tiles": tiles,
                              "answers": [s["hr"]] + s["alt"], "explain": why})
        answers = [s["hr"]] + s["alt"]
        first = toks[0]
        if LEX_pres1(first) and not s["hr"].startswith("Ja "):
            answers.append("Ja " + s["hr"][0].lower() + s["hr"][1:])
        exercises.append({**base, "id": f"{sid}.translate", "kind": "translate", "en": s["en"],
                          "answers": dedupe(answers), "explain": why})
        exercises.append({**base, "id": f"{sid}.listen", "kind": "listen", "answers": [s["hr"]], "explain": why})
        speak = s["speak"] if s["speak"] is not None else len(toks) <= 4
        if speak:
            exercises.append({**base, "id": f"{sid}.speak", "kind": "speak",
                              "answers": [" ".join(toks)], "explain": why})
        used.update(w.lower() for w in toks)
        if s["pick"]:
            used.update(o.lower() for o in s["pick"][1])
    forms = {lemma: f for lemma, f in LEX.items() if any(form.lower() in used for form, _ in f)}
    tip = dict(tip)
    tip["examples"] = [f"{cid}.s{n}" for n in tip.pop("example_numbers")]
    return {
        "id": cid, "number": num, "title": title, "unit": 1, "ecUrl": EC.format(num),
        "grammarPoints": [{"id": f"{cid}.{p['id']}", "title": p["title"], "terms": p.get("terms", []),
                           "intro": INTROS[f"{cid}.{p['id']}"][0], "table": INTROS[f"{cid}.{p['id']}"][1],
                           "example": f"{cid}.s{INTROS[f'{cid}.{p[chr(105) + chr(100)]}'][2]}"} for p in points],
        "words": words_out,
        "tip": tip, "sentences": out_sentences, "exercises": exercises, "forms": forms,
    }


def LEX_pres1(word):
    w = word.lower()
    return any(form == w and tag.endswith("pres-1") for f in LEX.values() for form, tag in f)


def dedupe(items):
    seen, out = set(), []
    for x in items:
        if x not in seen:
            seen.add(x)
            out.append(x)
    return out


# ---------------------------------------------------------------- chapter 1
CH1 = chapter(1, "Alphabet and Pronunciation", [
    {"id": "cc", "title": "č and ć", "rule": "č is a hard ch (child), ć a softer one; many speakers say them alike, but spelling keeps them apart"},
    {"id": "hooks", "title": "š, ž, đ and the pairs dž, lj, nj", "rule": "š = sh, ž = s in pleasure, đ = j in joke; dž, lj and nj each count as one letter"},
], {
    "title": "Letters with hooks",
    "paragraphs": [
        "Croatian is spelled as it sounds. Most letters sound roughly as in English; g is always hard, as in go.",
        "The letters with hooks are the ones to learn. Typing them matters: čaša and časa are not the same word to a Croatian reader.",
    ],
    "table": {"head": ["Letter", "Sounds like"], "rows": [
        ["c", "tz in tzar"], ["č", "ch in child"], ["ć", "a softer č"], ["đ", "j in joke"],
        ["dž", "a harder đ"], ["j", "y in you"], ["lj", "lli in million"], ["nj", "ni in onion"],
        ["š", "sh in ship"], ["ž", "s in pleasure"]]},
    "example_numbers": [1, 2, 5, 3],
}, [
    S("čaša", "glass", ["cc"], pick=("čaša", ["čaša", "ćaša", "casa"]), chip=("ča", "š", ["š", "s", "ž"])),
    S("džep", "pocket", ["hooks"], pick=("džep", ["džep", "đep", "dzep"])),
    S("jež", "hedgehog", ["hooks"], pick=("jež", ["jež", "ješ", "jez"])),
    S("ljudi", "people", ["hooks"], pick=("ljudi", ["ljudi", "ludi", "jludi"])),
    S("noć", "night", ["cc"], pick=("noć", ["noć", "noč", "noc"])),
    S("svinja", "pig", ["hooks"], pick=("svinja", ["svinja", "svina", "svinia"])),
    S("vođa", "leader", ["hooks"], pick=("vođa", ["vođa", "voda", "vodža"])),
    S("zec", "rabbit", ["cc"], pick=("zec", ["zec", "zeč", "zets"])),
    S("krv", "blood", ["hooks"], pick=("krv", ["krv", "kerv", "kriv"])),
    S("lijepo", "beautifully", ["hooks"], pick=("lijepo", ["lijepo", "ljepo", "lepo"])),
    S("prije", "before", ["hooks"], pick=("prije", ["prije", "prie", "prje"])),
    S("šalica", "cup", ["hooks"], pick=("šalica", ["šalica", "salica", "žalica"])),
    S("Dobar dan!", "Good day!", ["hooks"], speak=True),
])

# ---------------------------------------------------------------- chapter 2
CH2 = chapter(2, "Simplest Sentences", [
    {"id": "pres3", "title": "pres-3: drop -ti (čitati → čita)", "rule": "pres-3 = infinitive without -ti: čitati → čita"},
    {"id": "pres1", "title": "pres-1: add -m (čita → čitam)", "rule": "pres-1 = pres-3 + m: čita → čitam; no pronoun needed"},
    {"id": "irregular", "title": "Irregular pres-3: jede, piše, pleše, plače, pije, trči", "rule": "Learn these pres-3 forms: jesti → jede, pisati → piše, piti → pije, trčati → trči"},
    {"id": "jos-vec", "title": "još (still) and već (already) before the verb", "rule": "još = still, već = already; both go before the verb"},
], {
    "title": "One word, one sentence",
    "paragraphs": [
        "Croatian present tense is one word: čita means is reading and reads.",
        "For most verbs, drop -ti from the infinitive to get pres-3 (he, she, Ana). Add -m for pres-1 (I). Croatian usually leaves out ja (I), on (he) and ona (she).",
        "Some verbs have an irregular pres-3. Learn it with the infinitive; pres-1 still just adds -m.",
    ],
    "table": {"head": ["inf", "pres-3", "pres-1"], "rows": [
        ["čitati", "čita", "čitam"], ["učiti", "uči", "učim"], ["trčati", "trči", "trčim"],
        ["jesti", "jede", "jedem"], ["pisati", "piše", "pišem"], ["piti", "pije", "pijem"]]},
    "example_numbers": [1, 11, 6, 19],
}, [
    S("Ana čita.", "Ana is reading.", ["pres3"], pick=("čita", ["čita", "čitam", "čitati"])),
    S("Marko kuha.", "Marko is cooking.", ["pres3"], chip=("kuh", "a", ["a", "am", "ati"])),
    S("Ivana spava.", "Ivana is sleeping.", ["pres3"], pick=("spava", ["spava", "spavam", "spavati"])),
    S("Goran uči.", "Goran is studying.", ["pres3"], pick=("uči", ["uči", "učim", "učiti"])),
    S("Ana jede.", "Ana is eating.", ["irregular"], pick=("jede", ["jede", "jesti", "jedem"])),
    S("Marko piše.", "Marko is writing.", ["irregular"], pick=("piše", ["piše", "pisa", "pisati"])),
    S("Ivana pleše.", "Ivana is dancing.", ["irregular"], pick=("pleše", ["pleše", "plesa", "plesati"])),
    S("Goran plače.", "Goran is crying.", ["irregular"], pick=("plače", ["plače", "plaka", "plakati"])),
    S("Ona jede.", "She's eating.", ["irregular"], alt=["Jede."]),
    S("On plače.", "He's crying.", ["irregular"], alt=["Plače."]),
    S("Čitam.", "I'm reading.", ["pres1"], pick=("Čitam", ["Čitam", "Čita", "Čitati"])),
    S("Kuham.", "I'm cooking.", ["pres1"], chip=("Kuha", "m", ["m", "š", "ti"])),
    S("Učim.", "I'm studying.", ["pres1"], pick=("Učim", ["Učim", "Uči", "Učam"])),
    S("Jedem.", "I'm eating.", ["pres1", "irregular"], pick=("Jedem", ["Jedem", "Jede", "Jesti"])),
    S("Pišem.", "I'm writing.", ["pres1", "irregular"], pick=("Pišem", ["Pišem", "Pisam", "Piše"])),
    S("Plešem.", "I'm dancing.", ["pres1", "irregular"], chip=("Pleš", "em", ["em", "am", "e"])),
    S("Pijem.", "I'm drinking.", ["pres1", "irregular"], pick=("Pijem", ["Pijem", "Pije", "Pim"])),
    S("Trčim.", "I'm running.", ["pres1", "irregular"], pick=("Trčim", ["Trčim", "Trčam", "Trči"])),
    S("Ana već spava.", "Ana is already sleeping.", ["jos-vec"], pick=("već", ["već", "još"])),
    S("Goran još plače.", "Goran is still crying.", ["jos-vec"], pick=("još", ["još", "već"])),
    S("Još spavam.", "I'm still sleeping.", ["jos-vec", "pres1"], wrong=["već"], alt=["Ja još spavam."]),
    S("Ona već trči.", "She's already running.", ["jos-vec"], wrong=["još"], alt=["Već trči."]),
    S("Goran zijeva.", "Goran is yawning.", ["pres3"], pick=("zijeva", ["zijeva", "zijevam", "zijevati"])),
    S("Ana već sjedi.", "Ana is already sitting.", ["jos-vec"], wrong=["još"]),
    S("Marko pjeva.", "Marko is singing.", ["pres3"], chip=("pjev", "a", ["a", "am", "ati"])),
    S("Pjevam.", "I'm singing.", ["pres1"]),
    S("Ivana pliva.", "Ivana is swimming.", ["pres3"]),
    S("Goran vozi.", "Goran is driving.", ["pres3"], pick=("vozi", ["vozi", "vozim", "voziti"])),
    S("Ana još uvijek pleše.", "Ana is still dancing.", ["jos-vec"], alt=["Ana još pleše."], wrong=["već"]),
])

# ---------------------------------------------------------------- chapter 3
CH3 = chapter(3, "Objects", [
    {"id": "a-u", "title": "Nouns in -a: -a → -u as objects (A)", "terms": ["N", "A"], "rule": "The object takes A: nouns in -a change -a → -u (knjiga → knjigu)"},
    {"id": "no-prep", "title": "No preposition: čekati, slušati, tražiti take A", "terms": ["A"], "rule": "wait for, listen to, look for: just the verb + A, no extra word"},
    {"id": "names", "title": "Names in -a change too: Ana → Anu, Luka → Luku", "terms": ["A"], "rule": "Names in -a change like nouns: Ana → Anu, Luka → Luku; Ines never changes"},
    {"id": "sto", "title": "Što radiš? Što Ana radi?", "rule": "Questions start with the question word: Što (what) + verb; radiš asks one person you know"},
], {
    "title": "Objects take the A case",
    "paragraphs": [
        "What you read, cook or wait for is the object. Objects take the accusative case, A for short. The dictionary form is N.",
        "Nouns in -a change -a to -u in A. That includes names: Ivan čeka Anu.",
        "Croatian has no a or the, and no preposition after čekati (wait for), slušati (listen to) or tražiti (look for).",
    ],
    "table": {"head": ["N", "A"], "rows": [
        ["kava", "kavu"], ["knjiga", "knjigu"], ["voda", "vodu"], ["Ana", "Anu"], ["Luka", "Luku"], ["Ines", "Ines"]]},
    "example_numbers": [1, 8, 13, 19],
}, [
    S("Ana čita knjigu.", "Ana is reading a book.", ["a-u"], pick=("knjigu", ["knjiga", "knjigu", "knjige"])),
    S("Kuham juhu.", "I'm cooking soup.", ["a-u"], chip=("juh", "u", ["a", "u", "e"])),
    S("Ivan pije kavu.", "Ivan is drinking coffee.", ["a-u"], pick=("kavu", ["kava", "kavu", "kave"])),
    S("Jedem večeru.", "I'm eating supper.", ["a-u"], chip=("večer", "u", ["a", "u", "i"])),
    S("Pijem vodu.", "I'm drinking water.", ["a-u"], pick=("vodu", ["voda", "vodu", "vodi"])),
    S("Ana gleda televiziju.", "Ana is watching TV.", ["a-u"], chip=("televizij", "u", ["a", "u", "e"])),
    S("Trebam kavu.", "I need coffee.", ["a-u"], pick=("kavu", ["kava", "kavu"])),
    S("Ivan čeka baku.", "Ivan is waiting for his grandmother.", ["no-prep", "a-u"], pick=("baku", ["baka", "baku"]), wrong=["za"]),
    S("Slušam pjesmu.", "I'm listening to a song.", ["no-prep", "a-u"], wrong=["na", "pjesma"]),
    S("Goran traži knjigu.", "Goran is looking for the book.", ["no-prep", "a-u"], wrong=["za", "knjiga"]),
    S("Ivan ima knjigu.", "Ivan has a book.", ["a-u"], chip=("knjig", "u", ["a", "u", "e"])),
    S("Goran jede pizzu.", "Goran is eating a pizza.", ["a-u"], chip=("pizz", "u", ["a", "u"])),
    S("Ivan čeka Anu.", "Ivan is waiting for Ana.", ["names", "no-prep"], pick=("Anu", ["Ana", "Anu"]), wrong=["za"]),
    S("Goran sluša Ivanu.", "Goran is listening to Ivana.", ["names", "no-prep"], wrong=["Ivana"]),
    S("Ana traži Luku.", "Ana is looking for Luka.", ["names", "no-prep"], pick=("Luku", ["Luka", "Luku"])),
    S("Ivan čeka Ines.", "Ivan is waiting for Ines.", ["names"], pick=("Ines", ["Ines", "Inesu"])),
    S("Što Ana radi?", "What is Ana doing?", ["sto"], pick=("radi", ["radi", "radiš", "radim"]), alt=["Što radi Ana?"]),
    S("Gleda televiziju.", "She's watching TV.", ["a-u"], alt=["Ona gleda televiziju."], wrong=["televizija"]),
    S("Što radiš?", "What are you doing?", ["sto"], pick=("radiš", ["radiš", "radi", "radim"])),
    S("Čitam knjigu.", "I'm reading a book.", ["a-u"], wrong=["knjiga"]),
    S("Mama kuha večeru.", "Mom is cooking supper.", ["a-u"], pick=("večeru", ["večera", "večeru"])),
    S("Tata čita knjigu.", "Dad is reading a book.", ["a-u"], wrong=["knjiga"]),
    S("Sestra jede jabuku.", "My sister is eating an apple.", ["a-u"], pick=("jabuku", ["jabuka", "jabuku", "jabuke"]),
      alt=["Moja sestra jede jabuku."]),
    S("Ana sluša mamu.", "Ana is listening to Mom.", ["names", "no-prep"], pick=("mamu", ["mama", "mamu"])),
    S("Teta kuha ribu.", "My aunt is cooking fish.", ["a-u"], chip=("rib", "u", ["a", "u", "e"]), alt=["Moja teta kuha ribu."]),
    S("Goran čeka tatu.", "Goran is waiting for his dad.", ["no-prep", "a-u"], wrong=["za", "tata"]),
    S("Ivana traži vodu.", "Ivana is looking for water.", ["no-prep", "a-u"], pick=("vodu", ["voda", "vodu"])),
])

# ---------------------------------------------------------------- chapter 4
CH4 = chapter(4, "No, Often, Probably and Again", [
    {"id": "ne", "title": "ne goes right before the verb", "rule": "Negate with ne right before the verb: ne gleda, ne trebam"},
    {"id": "nemam", "title": "imati + ne fuses: nemam, nema", "rule": "ne + imati fuses into one word: nemam, nema"},
    {"id": "nikad", "title": "nikad still needs ne", "rule": "nikad (never) keeps the ne: nikad ne pijem"},
    {"id": "jos-vise", "title": "još ne, više ne, uopće ne", "rule": "još ne = not yet, više ne = not anymore, uopće ne = not at all"},
    {"id": "adverbs", "title": "How often, how sure, again", "rule": "Words like često, možda, opet usually sit before the verb; svaki dan often goes last"},
], {
    "title": "Saying no",
    "paragraphs": [
        "Put ne right before the verb. Nothing else changes: Ana ne gleda televiziju.",
        "imati is special: ne + imam fuses into nemam, ne + ima into nema.",
        "Unlike English, nikad (never) keeps the ne: Nikad ne pijem kavu. The same goes for još ne (not yet), više ne (not anymore) and uopće ne (not at all).",
    ],
    "table": {"head": ["English", "Croatian"], "rows": [
        ["isn't watching", "ne gleda"], ["I don't have", "nemam"], ["never", "nikad ne"],
        ["not yet", "još ne"], ["not anymore", "više ne"], ["not at all", "uopće ne"]]},
    "example_numbers": [1, 3, 6, 9],
}, [
    S("Ana ne gleda televiziju.", "Ana isn't watching TV.", ["ne"], pick=("ne", ["ne", "nije", "nema"]), wrong=["nije"]),
    S("Ne trebam kavu.", "I don't need coffee.", ["ne"], wrong=["nije"], alt=["Ja ne trebam kavu."]),
    S("Nemam čašu.", "I don't have a glass.", ["nemam"], pick=("Nemam", ["Nemam", "Ne imam", "Nije"]), alt=["Ja nemam čašu."]),
    S("Ivan nema šalicu.", "Ivan doesn't have a mug.", ["nemam"], pick=("nema", ["nema", "ne ima", "nije"])),
    S("Ana nikad ne gleda televiziju.", "Ana never watches TV.", ["nikad", "ne"], wrong=["uvijek"]),
    S("Nikad ne pijem kavu.", "I never drink coffee.", ["nikad", "ne"], wrong=["nije"], alt=["Ja nikad ne pijem kavu."]),
    S("Goran uopće ne spava.", "Goran isn't sleeping at all.", ["jos-vise"], pick=("uopće", ["uopće", "više", "još"])),
    S("Goran još ne spava.", "Goran isn't sleeping yet.", ["jos-vise"], pick=("još", ["još", "više", "već"])),
    S("Više ne pijem kavu.", "I don't drink coffee anymore.", ["jos-vise"], pick=("Više", ["Više", "Još", "Već"]), alt=["Ja više ne pijem kavu."]),
    S("Ana rijetko gleda televiziju.", "Ana rarely watches TV.", ["adverbs"], pick=("rijetko", ["rijetko", "često", "uvijek"])),
    S("Ponekad pijem kavu.", "I sometimes drink coffee.", ["adverbs"], alt=["Ja ponekad pijem kavu."]),
    S("Ivan pije kavu svaki dan.", "Ivan drinks coffee every day.", ["adverbs"], alt=["Ivan svaki dan pije kavu."]),
    S("Skoro nikad ne pijem kavu.", "I almost never drink coffee.", ["nikad", "adverbs"], wrong=["nije"]),
    S("Goran možda spava.", "Goran might be sleeping.", ["adverbs"], pick=("možda", ["možda", "sigurno", "nikad"])),
    S("Ivan sigurno pije kavu.", "Ivan is surely drinking coffee.", ["adverbs"], pick=("sigurno", ["sigurno", "možda", "rijetko"])),
    S("Ana opet spava.", "Ana is sleeping again.", ["adverbs"], alt=["Ana ponovo spava.", "Ana ponovno spava."]),
    S("Goran prvi put čita knjigu.", "Goran is reading a book for the first time.", ["adverbs"]),
    S("Ana često kuha juhu.", "Ana often cooks soup.", ["adverbs"], pick=("često", ["često", "rijetko", "nikad"])),
    S("Obično čitam knjigu.", "I usually read a book.", ["adverbs"], alt=["Ja obično čitam knjigu."]),
    S("Ivana uvijek sluša mamu.", "Ivana always listens to Mom.", ["adverbs"], pick=("uvijek", ["uvijek", "ponekad", "nikad"])),
    S("Ivan stalno jede.", "Ivan is eating all the time.", ["adverbs"]),
    S("Ana vjerojatno spava.", "Ana is probably sleeping.", ["adverbs"], pick=("vjerojatno", ["vjerojatno", "sigurno", "opet"])),
    S("Ne spavam.", "I'm not sleeping.", ["ne"], alt=["Ja ne spavam."]),
    S("Goran ne pije vodu.", "Goran isn't drinking water.", ["ne"], wrong=["nije"]),
    S("Nemam knjigu.", "I don't have a book.", ["nemam"], pick=("Nemam", ["Nemam", "Ne imam"]), alt=["Ja nemam knjigu."]),
    S("Marko nikad ne pleše.", "Marko never dances.", ["nikad", "ne"], wrong=["uvijek"]),
])

# ---------------------------------------------------------------- chapter 5
CH5 = chapter(5, "Accusative Case", [
    {"id": "no-change", "title": "-o, -e and things in a consonant: no change in A", "terms": ["A"], "rule": "Nouns in -o or -e, and things ending in a consonant, look the same in A"},
    {"id": "add-a", "title": "People and animals in a consonant add -a", "terms": ["A"], "rule": "People and animals ending in a consonant add -a in A: brat → brata"},
    {"id": "case-base", "title": "Case-base: pas → psa, Marko → Marka, Ante → Antu", "terms": ["A"], "rule": "Some nouns shorten first (pas → psa, magarac → magarca); Marko → Marka, Dario → Darija, Ante → Antu"},
    {"id": "koga-sto", "title": "Koga? Što? Answers stay in A", "terms": ["A"], "rule": "Koga = who as the object, što = what; the answer is still in A"},
], {
    "title": "A for almost every noun",
    "paragraphs": [
        "Nouns in -a change -a → -u. Nouns in -o or -e, and things ending in a consonant, don't change at all.",
        "People and animals ending in a consonant add -a: Ana čeka Gorana. Some add it to a shorter 'case-base': pas → psa.",
        "Ask about objects with koga (who) and što (what). The answer stays in A: Koga čekaš? — Anu.",
    ],
    "table": {"head": ["N", "A", "Why"], "rows": [
        ["kava", "kavu", "-a → -u"], ["pivo", "pivo", "-o: no change"], ["film", "film", "thing: no change"],
        ["brat", "brata", "person: add -a"], ["pas", "psa", "case-base ps-"], ["Marko", "Marka", "case-base Mark-"]]},
    "example_numbers": [1, 10, 16, 21],
}, [
    S("Pijem pivo.", "I'm drinking beer.", ["no-change"], pick=("pivo", ["pivo", "pivu", "piva"])),
    S("Ana gleda more.", "Ana is watching the sea.", ["no-change"], pick=("more", ["more", "moru", "mora"])),
    S("Goran pije vino.", "Goran is drinking wine.", ["no-change"], wrong=["vinu"]),
    S("Jedem voće.", "I'm eating fruit.", ["no-change"], wrong=["voću"]),
    S("Ivan pije mlijeko.", "Ivan is drinking milk.", ["no-change"], pick=("mlijeko", ["mlijeko", "mlijeku", "mlijeka"])),
    S("Pišem pismo.", "I'm writing a letter.", ["no-change"], wrong=["pismu"]),
    S("Ivana vozi auto.", "Ivana is driving a car.", ["no-change"], pick=("auto", ["auto", "autu", "auta"])),
    S("Vidim more.", "I can see the sea.", ["no-change"], wrong=["moru"]),
    S("Ana voli pivo.", "Ana likes beer.", ["no-change"], pick=("pivo", ["pivo", "pivu"])),
    S("Ana gleda film.", "Ana is watching a movie.", ["no-change"], pick=("film", ["film", "filma", "filmu"])),
    S("Režem kruh.", "I'm cutting bread.", ["no-change"], pick=("kruh", ["kruh", "kruha", "kruhu"])),
    S("Goran pije sok.", "Goran is drinking juice.", ["no-change"], pick=("sok", ["sok", "soka"])),
    S("Ivana kuha ručak.", "Ivana is cooking lunch.", ["no-change"], pick=("ručak", ["ručak", "ručka"])),
    S("Čekam vlak.", "I'm waiting for a train.", ["no-change"], pick=("vlak", ["vlak", "vlaka"])),
    S("Ana gleda konja.", "Ana is watching a horse.", ["add-a"], pick=("konja", ["konj", "konja", "konju"])),
    S("Ivan čeka brata.", "Ivan is waiting for his brother.", ["add-a"], chip=("brat", "a", ["a", "u", "e"])),
    S("Goran vidi galeba.", "Goran sees a seagull.", ["add-a"], wrong=["galeb"]),
    S("Ana čeka Gorana.", "Ana is waiting for Goran.", ["add-a"], pick=("Gorana", ["Goran", "Gorana", "Goranu"])),
    S("Josip poznaje Ivana.", "Josip knows Ivan.", ["add-a"], pick=("Ivana", ["Ivan", "Ivana"])),
    S("Čekam Ivanu.", "I'm waiting for Ivana.", ["add-a"], pick=("Ivanu", ["Ivana", "Ivanu"]),
      why="Ivana (a woman) → Ivanu; Ivan (a man) → Ivana"),
    S("Ana gleda psa.", "Ana is watching a dog.", ["case-base"], pick=("psa", ["pas", "pasa", "psa"])),
    S("Ana vidi magarca.", "Ana sees a donkey.", ["case-base"], pick=("magarca", ["magarac", "magaraca", "magarca"])),
    S("Ana čeka Marka.", "Ana is waiting for Marko.", ["case-base"], pick=("Marka", ["Marko", "Marka", "Marku"])),
    S("Josip ne poznaje Hrvoja.", "Josip doesn't know Hrvoje.", ["case-base"], pick=("Hrvoja", ["Hrvoje", "Hrvoja"])),
    S("Ne poznajem Darija.", "I don't know Dario.", ["case-base"], pick=("Darija", ["Dario", "Darija", "Daria"])),
    S("Čekam Antu.", "I'm waiting for Ante.", ["case-base"], pick=("Antu", ["Ante", "Antu", "Antea"]),
      why="Ante, Ivo and Kruno change like nouns in -a: Antu, Ivu, Krunu"),
    S("Ne poznajem Krunu.", "I don't know Kruno.", ["case-base"], pick=("Krunu", ["Kruno", "Krunu", "Kruna"]),
      why="Ante, Ivo and Kruno change like nouns in -a: Antu, Ivu, Krunu"),
    S("Što Ana gleda?", "What is Ana watching?", ["koga-sto"], pick=("Što", ["Što", "Koga"])),
    S("Koga Goran čeka?", "Who is Goran waiting for?", ["koga-sto"], pick=("Koga", ["Koga", "Što", "Tko"])),
    S("Ne znam.", "I don't know.", ["koga-sto"], speak=True, why="znati: ne znam (I don't know)"),
    S("Što Ivan pije?", "What is Ivan drinking?", ["koga-sto"], wrong=["Koga"]),
    S("Gledam Brada Pitta.", "I'm watching Brad Pitt.", ["add-a"], why="Every word of a man's name adds -a: Brad Pitt → Brada Pitta"),
])


def main():
    os.makedirs(OUT, exist_ok=True)
    for ch in (CH1, CH2, CH3, CH4, CH5):
        path = os.path.join(OUT, ch["id"] + ".json")
        with open(path, "w", encoding="utf-8") as f:
            json.dump(ch, f, ensure_ascii=False, indent=1)
            f.write("\n")
        print(f"{ch['id']}: {len(ch['sentences'])} sentences, {len(ch['exercises'])} exercises, "
              f"{len(ch['grammarPoints'])} grammar points")


if __name__ == "__main__":
    main()

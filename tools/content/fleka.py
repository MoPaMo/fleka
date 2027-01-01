"""Library for authoring Fleka chapters.

A chapter is authored once as grammar points (with teaching cards) and sentences.
Every exercise is derived from the sentences: understand (meaning), pick the form, type the form,
ending chips, find the mistake, sentence builder, tap what you hear, translate, dictation, speaking.

How a chapter should teach (checked here and in Core's CurriculumTests):
- A grammar point is taught in bites: a card or two, then practice on just that. BITE starts the next one.
- Every bite asks a question before or right after the rule, so you work something out instead of only reading.
- A lesson brings about six new words at most; the first sentences of a new rule use words from before.
- A card gives the rule in a few lines. Everything else Easy Croatian says about it, and more, goes into its "In detail" (more).
- Fixed phrases (laku noć) are one unit with one meaning; they aren't glossed word by word.
- Rules and meanings use plain words. Easy Croatian's codes (pres-3, A, DL) appear once, as a pointer.
"""
import hashlib
import json
import os
import random
from difflib import SequenceMatcher
import re
from collections import Counter
import zlib

import alternatives
import pictures
import stress
import taps
from meanings import MEANINGS, USED
from phrases import GET_BY
from story_tasks import STORY_TASKS

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "content", "chapters")
PICTURES = os.path.join(ROOT, "content", "pictures")
IDS = os.path.join(ROOT, "content", "ids.json")
WORD = r"[\wčćđšžČĆĐŠŽ]+"

with open(os.path.join(ROOT, "content", "ec-index.json"), encoding="utf-8") as f:
    _index = json.load(f)
with open(IDS, encoding="utf-8") as f:
    # Chapter -> sentence -> number. A sentence keeps its number for good, so saved mistakes and flags still fit
    # after sentences are added, moved or dropped.
    SENTENCE_IDS = json.load(f)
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


def verbs(table):
    """Whole present tenses from 'infinitive' or 'infinitive he/she-form' lines (pisati piše)."""
    for line in table.strip().splitlines():
        parts = line.split()
        inf, p3 = parts[0], parts[1] if len(parts) > 1 else parts[0][:-2]
        verb(inf, p3, p3 + "m", p1pl=p3 + "mo", p2=p3 + "š", p2pl=p3 + "te")


# Adjective tags, shown to the learner in "You wrote X (tag); this needs Y (tag)".
MASC, FEM, NEUT = "masc", "fem", "neut"
LONG = "masc before a noun, or plural (men or mixed)"
FEM_A = "fem A"
ALIVE_A = "A, male person or animal"
PLURAL_F = "plural (only women)"
NEUT_SOFT = "neut, or plural (only women)"
FEM_DL = "fem DL"
MASC_DL = "masc or neut DL"
SOFT = ("č", "ć", "š", "ž", "đ", "j")
# What later chapters add to every adjective: EC 17 the -oj and -om forms, EC 20 the genitive, whose endings
# are the -e and -og that already mean something else.
ADJ_LATER = set()
WITH_G = {PLURAL_F: "fem G, or plural (only women)", NEUT_SOFT: "neut, fem G, or plural (only women)",
          ALIVE_A: "A, male person or animal, or G"}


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
    if "DL" in ADJ_LATER:
        _dl(LEX[m])
    if "G" in ADJ_LATER:
        LEX[m] = [[form, WITH_G.get(tag, tag)] for form, tag in LEX[m]]


def _dl(fs):
    """Adds -oj and -om (or -em) to an adjective's forms."""
    fem = next((form for form, tag in fs if tag == FEM), None)
    if fem and not any(tag == FEM_DL for _, tag in fs):
        st = fem[:-1]
        fs += [[st + "oj", FEM_DL], [st + ("em" if st.endswith(SOFT) else "om"), MASC_DL]]


def adjectives_get_dl():
    """From here on every adjective has its forms for where and to whom (EC 17)."""
    ADJ_LATER.add("DL")
    for lemma, fs in LEX.items():
        LEX[lemma] = fs = [list(f) for f in fs]
        _dl(fs)


def adjectives_get_g():
    """From here on the -e and -og forms also mean *of* (EC 20)."""
    ADJ_LATER.add("G")
    for lemma, fs in LEX.items():
        LEX[lemma] = [[form, WITH_G.get(tag, tag)] for form, tag in fs]
        # Words like ovaj or njegov had no -e form so far; naše was only neuter.
        fem = next((form for form, tag in fs if tag == FEM), None)
        if fem:
            e = fem[:-1] + "e"
            if not any(form == e for form, _ in fs):
                LEX[lemma].append([e, "fem G"])
            LEX[lemma] = [[form, "neut, or fem G" if form == e and tag == NEUT else tag] for form, tag in LEX[lemma]]


ADJ_SWAP = {FEM: MASC, NEUT: MASC, NEUT_SOFT: MASC, MASC: FEM, FEM_A: FEM, ALIVE_A: LONG, LONG: MASC, PLURAL_F: LONG,
            FEM_DL: FEM_A, MASC_DL: LONG}
ADJ_SWAP.update({WITH_G[tag]: ADJ_SWAP[tag] for tag in WITH_G})
ADJ_SWAP.update({"fem G": FEM_A, "neut, or fem G": MASC})

# Past forms that aren't the infinitive without -ti plus -o and -la.
PAST = {"jesti": ("jeo", "jela"), "ići": ("išao", "išla"), "peći": ("pekao", "pekla"), "rasti": ("rastao", "rasla"),
        "vidjeti": ("vidio", "vidjela"), "svidjeti": ("svidio", "svidjela"), "željeti": ("želio", "željela"), "voljeti": ("volio", "voljela"),
        "živjeti": ("živio", "živjela"), "boljeti": ("bolio", "boljela"), "razumjeti": ("razumio", "razumjela")}
HE, SHE, IT, MEN, WOMEN = "past, he", "past, she", "past, it", "past, men or mixed", "past, women"
ADJ_SWAP.update({HE: SHE, SHE: HE, IT: SHE, MEN: HE, WOMEN: MEN, "pres-3pl": "pres-3"})


def add_past(lemma):
    he, she = PAST.get(lemma, (lemma[:-2] + "o", lemma[:-2] + "la"))
    st = she[:-1]
    LEX[lemma] = LEX[lemma] + [[he, HE], [she, SHE], [st + "o", IT], [st + "i", MEN], [st + "e", WOMEN]]


def verbs_get_past():
    """Every verb so far gets its past forms (EC 24)."""
    for lemma, fs in list(LEX.items()):
        if fs[0][1] == "inf" and lemma != "nemati":
            add_past(lemma)


def new_verbs(table):
    """Verbs from EC 26 on: with their past and the they-form from the start."""
    verbs(table)
    for line in table.strip().splitlines():
        lemma = line.split()[0]
        add_past(lemma)
        add_they(lemma)


def add_they(lemma):
    he = next(form for form, tag in LEX[lemma] if tag == "pres-3")
    they = THEY.get(lemma) or he[:-1] + {"a": "aju", "i": "e", "e": "u"}[he[-1]]
    LEX[lemma] = LEX[lemma] + [[they, "pres-3pl"]]


THEY = {"peći": "peku"}


def verbs_get_they():
    """And its they-form (EC 25): -a becomes -aju, -i becomes -e, -e becomes -u."""
    for lemma, fs in list(LEX.items()):
        if fs[0][1] == "inf" and lemma != "biti" and any(tag == "pres-3" for _, tag in fs):
            add_they(lemma)


ONE_ONLY = {"dijete", "mlijeko", "meso", "voće", "sunce", "nebo", "podne", "ponoć", "ljubav", "trava", "košarka", "drvo"}


# The words here are what the learner reads after a mistake, so apps that don't know the tag yet show it as it is.
SEVERAL, SEVERAL_A = "the form for several", "the form for several, as the object"


def masculine_plurals(table):
    """'film: filmovi filmove' lines (EC 29)."""
    for line in table.strip().splitlines():
        lemma, both = line.split(":")
        who, whom = both.split()
        LEX.setdefault(lemma, [[lemma, "N/A sg"]])
        LEX[lemma] = LEX[lemma] + [[who, SEVERAL], [whom, SEVERAL_A]]


def nouns_get_plural(only=None):
    """Feminine and neuter nouns get their plural (EC 25), later ones as they come. Masculine ones follow in EC 29."""
    for lemma, fs in list(LEX.items()):
        if only and lemma not in only:
            continue
        if "sg" not in fs[0][1] or lemma[0].isupper() or GENDER.get(lemma) == "m":
            continue
        of = next((form for form, tag in fs if tag == "G sg"), None)
        if of and GENDER.get(lemma) in ("f", "n") and lemma not in ONE_ONLY:
            LEX[lemma] = fs + [[of, "N/A pl"]]  # the same form as of: jabuke, sela, noći


def adjectives_get_plural():
    """The -e form now also stands for several feminine things, the -a form for several neuter ones (EC 25)."""
    new = {WITH_G[PLURAL_F]: "fem G, or fem plural", WITH_G[NEUT_SOFT]: "neut, fem G, or fem plural",
           "neut, or fem G": "neut, fem G, or fem plural", "fem G": "fem G, or fem plural", FEM: "fem, or neut plural"}
    ADJ_SWAP.update({"fem G, or fem plural": FEM_A, "neut, fem G, or fem plural": MASC, "fem, or neut plural": MASC})
    for lemma, fs in LEX.items():
        LEX[lemma] = [[form, new.get(tag, tag)] for form, tag in fs]


# What later chapters add to nouns and adjectives: EC 35 the forms for with what and with whom. An adjective's -om is the
# one it already has for where.
OM, SOFT_OM, IM = "masc or neut DL, or fem I", "fem I", "masc or neut I"
ADJ_SWAP.update({OM: IM, SOFT_OM: FEM_DL, IM: OM})
WITH_OM = {"zec", "mjesec", "jež"}  # -om after a soft letter or c, because there's an e before it
WITH_FORM = {"put": "putem", "dijete": "djetetom"}


def nouns_get_with(only=None):
    """-a becomes -om. All others add -om to what they have before the of-ending, or -em after a soft letter, c or an -e."""
    for lemma, fs in LEX.items():
        if fs[0][1] not in ("N sg", "N/A sg") or (only and lemma not in only) or lemma in FEMININE_CONSONANT:
            continue
        of = next((form for form, tag in fs if tag in ("G sg", "A/G sg")), "")
        if lemma in WITH_FORM:
            form = WITH_FORM[lemma]
        elif lemma.endswith("a"):
            form = lemma[:-1] + "om"
        elif of.endswith("a"):
            st = of[:-1]
            soft = st.endswith(SOFT + ("c",)) and lemma not in WITH_OM or lemma.endswith("e")
            form = st + ("em" if soft else "om")
        else:
            continue
        LEX[lemma] = fs + [[form, "I sg"]]


def adjectives_get_with():
    """-om for feminine nouns, -im for all others."""
    for lemma, fs in LEX.items():
        fem = next((form for form, tag in fs if tag in (FEM, "fem, or neut plural")), None)
        if not fem or not any(tag == FEM_DL for _, tag in fs):
            continue
        st = fem[:-1]
        fs = [[form, OM if form == st + "om" and tag == MASC_DL else tag] for form, tag in fs]
        if not any(tag == OM for _, tag in fs):
            fs.append([st + "om", SOFT_OM])
        LEX[lemma] = fs + [[st + "im", IM]]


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


# FORM_MEANING: forms of biti that are learned one by one, each with its own meaning: "si" is "you are".
FORM_MEANING = {}


def form_means(table):
    """Meanings for single forms, from 'form: meaning' lines; the word card then shows the form itself."""
    for line in table.strip().splitlines():
        form, meaning = line.split(":", 1)
        FORM_MEANING[form.strip()] = meaning.strip()


# SENSES: a word that means something else in some sentences: mi² is "to me", not "we".
SENSES = {}


def senses(table):
    """Second meanings from 'mi²: to me' lines; 'sam³ > past³: ...' files several forms under one word."""
    for line in table.strip().splitlines():
        left, meaning = line.split(":", 1)
        key, _, lemma = (x.strip() for x in left.partition(">"))
        SENSES[key] = (lemma or key, meaning.strip())


def senses_in(num, hr, given=None):
    """Which words of a sentence have their second meaning there: {word: key}."""
    toks = [t.lower() for t in words(hr)]
    out = dict(given or {})
    if num >= 22:  # To me, to you: never the first word, unlike we and you.
        out.update({t: t + "²" for t in ("mi", "ti") if t in toks[1:]})
    if num >= 24 and any(tag.startswith("past") for t in toks for fs in LEX.values() for form, tag in fs if form == t):
        out.update({t: t + "³" for t in toks if SENSES.get(t + "³", "")[:1] in (("past³",), ("notpast³",))})
    return {t: key for t, key in out.items() if key and t in toks}


def names(*items):
    for name in items:
        MEANING[name] = "a name"


# PHRASES: words that are learned as one unit, (word, word ...) -> (phrase, English).
PHRASES = {}
# SHOW: what a word card prints instead of the bare dictionary form, e.g. "pas (psa)".
SHOW = {}


def phrases(table):
    """Add fixed phrases from 'phrase: meaning' lines. They count as one word from here on.

    'više nije > više ne' is another form of a phrase or word you know: same meaning, no new word."""
    for line in table.strip().splitlines():
        text, meaning = line.split(":", 1) if ":" in line else (line, None)
        text, _, base = (part.strip() for part in text.partition(">"))
        if base:
            key = tuple(w.lower() for w in words(base))
            meaning = PHRASES[key][1] if key in PHRASES else MEANING[base]
        PHRASES[tuple(w.lower() for w in words(text))] = (base or text, meaning.strip())


def show(table):
    """Dictionary entries as the word card prints them, from 'lemma: entry' lines."""
    for line in table.strip().splitlines():
        lemma, entry = line.split(":", 1)
        SHOW[lemma.strip()] = entry.strip()


def shown(lemma):
    """'pisati (piše)' for a verb whose he/she form isn't just the infinitive without -ti."""
    if lemma in SHOW:
        return SHOW[lemma]
    fs = LEX.get(lemma, [])
    if len(fs) > 1 and fs[0][1] == "inf" and fs[1][0] != lemma[:-2]:
        return f"{lemma} ({fs[1][0]})"
    return None


def units(text):
    """The sentence as units to learn: phrases first, then single words."""
    toks = words(text)
    out, i = [], 0
    longest = max((len(k) for k in PHRASES), default=0)
    while i < len(toks):
        for n in range(min(longest, len(toks) - i), 1, -1):
            key = tuple(t.lower() for t in toks[i:i + n])
            if key in PHRASES:
                out.append((toks[i:i + n], PHRASES[key]))
                i += n
                break
        else:
            out.append(([toks[i]], None))
            i += 1
    return out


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


# Words that make a fair second decoy tile: the opposite, or a close neighbour.
DECOYS = {}


def decoys(table):
    """Words that are easy to mix up: 'a: b' works in both directions, 'a > b' only for sentences with a."""
    for line in table.strip().splitlines():
        one_way = ">" in line
        a, b = (x.strip() for x in line.split(">" if one_way else ":"))
        DECOYS[a] = b
        if not one_way:
            DECOYS[b] = a


def form_decoys(s, toks):
    """Tiles that test the grammar: the other ending, the dictionary form, or the other person."""
    out = []
    if s["pick"]:
        out += [o for o in s["pick"][1] if o != s["pick"][0] and " " not in o]
    if s["chip"]:
        stem, ending, options = s["chip"]
        word = next(t for t in toks if t.startswith(stem + ending))
        tail = word[len(stem + ending):]
        alts = [stem + o + tail for o in options if o != ending]
        lemma = lemma_of(word)
        out += sorted(alts, key=lambda a: a != lemma)
    for t in reversed(toks):
        hit = lex_entry(t)
        if hit and hit[1] in ("A sg", "A/G sg", "DL sg", "G sg"):
            out.append(match_case(hit[0], t))
    for t in reversed(toks):
        hit = lex_entry(t)
        if hit and hit[1] in ADJ_SWAP:
            out += [match_case(form, t) for form, tag in hit[2] if tag == ADJ_SWAP[hit[1]]]
    for t in toks:
        hit = lex_entry(t)
        if hit and hit[1] in ("pres-1", "pres-2", "pres-3", "pres-1pl", "pres-2pl"):
            other = "pres-1" if hit[1] == "pres-3" else "pres-3"
            out += [match_case(form, t) for form, tag in hit[2] if tag == other]
    return out


def word_decoy(toks, low):
    """A tile with another word: the opposite of one in the sentence, if there is one."""
    for t in reversed(toks):
        other = DECOYS.get(t.lower())
        if other and other.lower() not in low:
            return match_case(other, t)
    return None


def tiles_for(s, toks):
    """Tiles that don't belong: enough of them that a short sentence can't be built by elimination."""
    out, taken = [], {t.lower() for t in toks}
    want = 2 if len(toks) <= 3 else 1
    word = word_decoy(toks, taken)
    forms_ = form_decoys(s, toks)
    # One wrong form first, then another word, then more wrong forms.
    for new in s["wrong"] + forms_[:1] + ([word] if word else []) + forms_[1:]:
        if new.lower() not in taken and (len(out) < want or new in s["wrong"]):
            out.append(new)
            taken.add(new.lower())
    return out


# Decoy tiles that would make a wrong sentence too good or too silly: ways to say the same thing, you to one or to several people,
# and nouns that only fit as a tile (Ana čita vodu).
NOT_WRONG = {frozenset(x.split()) for x in """doma kući|to ovo|taj ovaj|ta ova|tu ovu|tvoj vaš|tvoja vaša|tvoje vaše|svoju njegovu
svog njegovog|svoj njezin|u na|putuje ide|putujem idem|radiš radite|čitaš radiš|piješ pijete|čekaš čekate|ideš idete|zoveš zovete
izgledaš izgledate|voliš volite|strašno dosta|li je|evo ovo|prije kasno|knjigu vodu|jabuku juhu|televiziju knjigu|film vlak|ručak kruh
more film|voće kruh|meso ručak|psa zubara|konja brata|pada puše|vjetar kiša|kartu kavu|juhu kavu|kava kave|poslu kinu|poruci kavi
pomoći ručku|teška nova|spor nov|duga nova|zdrava visoka|zdrav visok|visok star|glumac student|zbog kod|od kod|dolazi ide|dokad kada|živi ide
radi ide|sjedi spava|hlače majice|naočale cipele|vrata vrat|umorno odlično|dobro dobar|kiša snijeg|sviđa voli|njoj njemu""".replace("\n", "|").split("|")}
# (words before, words after) -> what else the course puts between them, with its English: Ana ide u ___.
BETWEEN = {}


def remember(hr, en):
    toks = words(hr)
    for i, t in enumerate(toks):
        BETWEEN.setdefault((tuple(x.lower() for x in toks[:i]), tuple(x.lower() for x in toks[i + 1:]), hr[-1]), []).append((t, en))


def with_word(hr, i, new):
    """The sentence with its i-th word replaced."""
    m = list(re.finditer(WORD, hr))[i]
    return hr[:m.start()] + match_case(new, m.group(0)) + hr[m.end():]


def wrong_forms(s, toks):
    """(place, form) for every wrong form: the ones the sentence is about first, then other endings."""
    out = []
    low = [t.lower() for t in toks]
    if s["pick"] and " " not in s["pick"][0] and low.count(s["pick"][0].lower()) == 1:
        word, options = s["pick"]
        out += [(low.index(word.lower()), o) for o in options if o != word and " " not in o]
    if s["chip"]:
        stem, ending, options = s["chip"]
        i = next(i for i, t in enumerate(toks) if t.startswith(stem + ending))
        out += [(i, stem + o + toks[i][len(stem + ending):]) for o in options if o != ending]
    own = {i for i, _ in out}
    for i, t in enumerate(toks):
        hit = lex_entry(t)
        if i in own or not hit:
            continue
        if hit[1] in ("A sg", "A/G sg", "DL sg", "G sg"):
            out.append((i, hit[0]))
        swap = "pres-1" if hit[1] == "pres-3" else "pres-3" if hit[1] in ("pres-1", "pres-2", "pres-1pl", "pres-2pl") else ADJ_SWAP.get(hit[1])
        out += [(i, form) for form, tag in hit[2] if tag == swap][:1]
    return [(i, o) for i, o in out if o.lower() != low[i]]


def alike(a, b):
    """Two words of a kind: both nouns in the same form, say. She is no wrong word for Ana."""
    if (a.lower() in PRONOUNS) != (b.lower() in PRONOUNS):
        return False
    a, b = lex_entry(a), lex_entry(b)
    return (a and a[1]) == (b and b[1])


def wrong_words(s, toks):
    """(place, word) for words that fit there but mean something else: first those the course has used there, then opposites."""
    out, low = [], tuple(t.lower() for t in toks)
    for i, t in enumerate(toks):
        there = [o for o, en in BETWEEN.get((low[:i], low[i + 1:], s["hr"][-1]), []) if en != s["en"] and o.lower() != low[i]
                 and alike(t, o) and frozenset((low[i], o.lower())) not in NOT_WRONG]
        out += [(i, o) for o in shuffled(dedupe(there), s["hr"])[:2]]
    for i, t in enumerate(toks):
        other = DECOYS.get(low[i])
        # Yes for no, but not Da volim čekati for Ne volim čekati.
        if other and frozenset((low[i], other.lower())) not in NOT_WRONG and (low[i] != "ne" or re.match("Ne,", s["hr"])):
            out.append((i, other))
    return dedupe(out)


def wrong_sentences(s, toks, right):
    """Wrong Croatian for "Which one says it?": the sentence with a wrong form, with another word, and with both, so that you
    have to look at each word and no answer stands out. [] if there's too little to change. `right` are all the right ways."""
    fine = {tuple(words(t.lower())) for t in right}

    def options(*changes):
        out = []
        for change in changes:
            text = s["hr"]
            for i, new in change:
                text = with_word(text, i, new)
            out.append(text)
        ok = len(set(out)) == len(out) and s["hr"] not in out and not any(tuple(words(o.lower())) in fine for o in out)
        return out if ok else None

    if len(toks) < 2:
        return []
    forms_, others = wrong_forms(s, toks), wrong_words(s, toks)
    pairs = [(f, w) for f in forms_ for w in others] + [(f, g) for f in forms_ for g in forms_]
    for f, w in pairs + [(v, w) for v in others for w in others]:
        if f[0] != w[0]:
            found = options([f], [w], [f, w])
            if found:
                return found
    # One place to change: two more words for it.
    for f in forms_ + others:
        same = [g for g in forms_ + others if g[0] == f[0] and g[1].lower() != f[1].lower()]
        found = next((o for g in same for o in [options([f], [g])] if o), None)
        if found:
            return found
    return []



# Little words to type without a hint: the English says which one is missing.
LITTLE = set("""na u za od do iz s sa kod prije se ga ju me te nas vas mi ti mu joj nam vam im ih je su sam si smo ste nije nisam nisi
nismo niste nisu jesam jesi jesmo jeste jesu li da ali ili jer tko što koga kome čega gdje kamo odakle dokad kada koliko kakvo njegov svoj
bez sebe sebi kim čime i ni""".split())
PRONOUNS = {"ja", "ti", "on", "ona", "mi", "vi", "oni"}


def lemmas_with(form):
    return [lemma for lemma, fs in LEX.items() if any(f.lower() == form.lower() for f, _ in fs)]


def typed_gap(s, toks, sense):
    """The word to type in "Type the missing word", and the dictionary form to start from (None for little words).

    Only where the options differ in form: whether Ana already or still sleeps is vocabulary, and that lives in Anki."""
    if s["pick"]:
        word, options = s["pick"]
        others = [o for o in options if o != word]
    elif s["chip"]:
        stem, ending, options = s["chip"]
        word = next(t for t in toks if t.startswith(stem + ending))
        others = [stem + o + word[len(stem + ending):] for o in options if o != ending]
    else:
        return None
    low = word.lower()
    if len(toks) < 2 or " " in word or [t.lower() for t in toks].count(low) != 1:
        return None
    if low in sense and len(low) <= 3:
        return word, None  # Što to radiš? isn't about a form of taj
    # Ivana is Ivana, or a form of Ivan: the English tells. And next to mala, malo is a form of mali.
    homes = lemmas_with(word) or [x for x in lemmas_with(others[0]) if x[:3].lower() == low[:3]]
    named = [x for x in homes if re.search(rf"(?<!\w){re.escape(x)}(?!\w)", s["en"])]
    lemma = (named or homes or [None])[0]
    if lemma and any(o.lower() in {f.lower() for f, _ in LEX[lemma]} or lemma_of(o) is None for o in others):
        tag = next((t for f, t in LEX[lemma] if f.lower() == low), "")
        if lemma in PRONOUNS or lemma == "nisam" or (lemma == "biti" and not tag.startswith("past")):
            return word, None
        assert lemma in MEANING, f"{s['hr']}: no meaning for {lemma}"
        if MEANING[lemma].endswith("'s") or (MEANING[lemma] == "a name" and LEX[lemma][0][1] == MASC):
            return word, None  # Anin: the English says Ana's, and how to make it is the exercise
        entry = shown(lemma) or lemma
        return word, lemma if lemma == "biti" or low in [w.lower() for w in words(entry)] else entry
    return (word, None) if low in LITTLE else None


def word_entry(toks, phrase):
    if phrase:
        return {"form": " ".join(t.lower() for t in toks), "lemma": phrase[0], "en": phrase[1]}
    token = toks[0]
    lemma = lemma_of(token)
    assert lemma in MEANING, f"no English meaning for '{token}'"
    entry = {"form": token.lower(), "lemma": lemma, "en": MEANING[lemma]}
    if token.lower() in FORM_MEANING:
        entry.update(en=FORM_MEANING[token.lower()], show=token.lower())
    elif shown(lemma):
        entry["show"] = shown(lemma)
    if lemma.lower() in stress.STRESSED and entry.get("show", lemma).startswith(lemma):
        entry["stress"] = stress.STRESSED[lemma.lower()]
    # Only common nouns get a gender: names and places stay out of the gender game.
    if lemma in GENDER and lemma[0].islower() and MEANING[lemma] != "a name":
        entry["g"] = GENDER[lemma]
    if lemma in pictures.PICTURE:
        entry["pic"] = pictures.PICTURE[lemma]
        if lemma in pictures.GROUP_OF:
            entry["group"] = pictures.GROUP_OF[lemma]
    return entry


# Words that must stay second in the sentence (as in the app's answer checker).
CLITICS = {"se", "me", "te", "ga", "ju", "je", "nas", "vas", "sam", "si", "smo", "ste", "su", "li", "mi", "ti",
           "mu", "joj", "nam", "vam", "im", "ih", "bi"}
PRONOUN = {"pres-1": "Ja", "pres-2": "Ti", "pres-1pl": "Mi", "pres-2pl": "Vi"}


SHORT = {"jesam": "sam", "jesi": "si", "je": "je", "jesmo": "smo", "jeste": "ste", "jesu": "su"}


def without_li(hr, toks):
    """What people say for a question with li: Voliš li kavu? -> Voliš kavu? and Da li voliš kavu?"""
    if len(toks) < 2 or toks[1] != "li":
        return []
    first, rest = toks[0].lower(), hr.split(" li", 1)[1].lstrip()
    # What follows may change places: Je li se Fleka bojao? Je li se bojao Fleka?
    at = next((i for i in range(2, len(toks)) if toks[i].lower() not in CLITICS), len(toks))
    pair = toks[at:]
    apart = len(pair) == 2 and describes(pair[0]) and not str(tag_of(pair[1])).startswith("past")  # ovaj vlak, but dugo čekali
    turned = [] if len(pair) != 2 or apart or pair[0].lower() in PREPOSITIONS or pair[0] in ("ne", "još", "tako") or str(tag_of(pair[1])).startswith("G") else [
        " ".join([*toks[:at], *reversed(pair)]) + hr[-1]]
    out = [] if first == "je" else [f"{toks[0]} {rest}".replace(" ?", "?")]
    little = []
    while rest and rest.split()[0].lower() in CLITICS:
        little.append(rest.split()[0])
        rest = rest[len(little[-1]):].lstrip()
    if first == "je":
        front = little + ([] if "se" in little else ["je"])
    elif first in SHORT:
        front = [SHORT[first], *little]
    else:
        front = [*little, first]
    return turned + out + [" ".join(["Da li", *front, rest]).replace(" ?", "?")]


def with_pronoun(hr, toks):
    """The sentence with its subject pronoun added (Brijem se. -> Ja se brijem.), or None."""
    if "li" in toks:
        return None
    first = lex_entry(toks[0])
    if not first or first[1] not in PRONOUN or toks[0].lower() in ("ja", "ti", "mi", "vi"):
        return None
    # Two little words stay together: other_orders knows Ja ti ju dajem.
    if len(toks) > 2 and {t.lower() for t in toks[1:3]} <= CLITICS:
        return None
    pronoun = PRONOUN[first[1]]
    verb_word = toks[0][0].lower() + toks[0][1:]
    rest = hr[len(toks[0]):]
    if len(toks) > 1 and toks[1].lower() in CLITICS:
        clitic = toks[1]
        after = rest.lstrip()[len(clitic):]
        return f"{pronoun} {clitic} {verb_word}{after}"
    return f"{pronoun} {verb_word}{rest}"


AUX = {"sam": "Ja", "si": "Ti", "smo": "Mi", "ste": "Vi"}


def with_past_pronoun(toks, hr):
    """Spavala sam. -> Ja sam spavala. And Spavala je. -> Ona je spavala. Or None."""
    first = lex_entry(toks[0])
    # With another little word, as in Čekao sam te, other_orders knows where that goes.
    if not first or not first[1].startswith("past") or len(toks) < 2 or toks[2:] and toks[2] in CLITICS:
        return None
    who = AUX.get(toks[1]) or ({SHE: "Ona", HE: "On"}.get(first[1]) if toks[1] == "je" else None)
    if not who:
        return None
    rest = hr[len(toks[0]):].lstrip()[len(toks[1]):]
    return f"{who} {toks[1]} {toks[0][0].lower() + toks[0][1:]}{rest}"


PREPOSITIONS = {"u", "na", "kod", "zbog", "iz", "s", "sa", "od", "do", "prije", "poslije", "za", "bez"}
# When and where: these can stand at either end of a sentence.
WHEN_WHERE = {"danas", "sutra", "jučer", "sinoć", "jutros", "večeras", "uskoro", "često", "ponekad", "ovdje", "tamo", "vani", "unutra"}
WHEN_PHRASES = [("svaki", "dan"), ("cijeli", "dan")]


def is_name(token):
    """Ana, Zagreb: written with a capital anywhere, unlike the first word of a sentence."""
    return (lemma_of(token) or "")[:1].isupper()


def describes(token):
    """Moj, ovaj, nova, Anin, dva: a word that belongs to the noun after it, though a little word may come between them."""
    hit = lex_entry(token)
    return token.lower() in ("dva", "dvije", "tri", "četiri") or bool(hit) and hit[2][0][1] == MASC


def other_orders(hr, en, toks, sense):
    """Other right orders of a sentence with little words: (with the same words, with the subject said).

    Danas se ne brijem. -> [Ne brijem se danas.], [Ja se danas ne brijem., Ja se ne brijem danas.]"""
    low = [t.lower() for t in toks]
    if re.search("[,?]", hr) or set(low) & {"ja", "vi", "on", "ona", "oni", "one", "to"} or low[0] in ("mi", "ti"):
        return [], []
    little = CLITICS - {t for t, key in sense.items() if key == "te²"}
    def stressed(i):
        """nas and vas are also the long forms: kod nas, i nas, samo vas."""
        return low[i] in ("nas", "vas") and (low[i - 1] in PREPOSITIONS | {"i", "ni", "samo"} or low[i + 1:i + 2] == ["i"])

    start = next((i for i, t in enumerate(low) if i and t in little and not stressed(i)), len(low))
    end = next((i for i in range(start, len(low)) if low[i] not in little), len(low))
    front, cluster, rest = toks[:start], toks[start:end], toks[end:]
    if not is_name(front[0]):
        front = [front[0].lower(), *front[1:]]

    def text(*parts):
        out = " ".join(parts)
        return out[0].upper() + out[1:] + hr[-1]

    tags = {hit[1] for hit in map(lex_entry, front + rest) if hit}
    if en.startswith("They") and ("pres-3pl" in tags or "su" in cluster):
        who = ["One"] if WOMEN in tags else ["Oni"] if MEN in tags else ["Oni", "One"]
    elif cluster and "pres-3" not in tags:
        who = {AUX.get(t) for t in cluster} | {PRONOUN.get(tag) for tag in tags} | {alternatives.FUSED.get(t) for t in low}
        who = sorted(who - {None})
    else:
        who = []
    said = [text(w, *cluster, *front, *rest) for w in who if len(who) == 1 or w in ("Oni", "One")]
    # "Second" can also mean after the first word of a group: Moja je sestra mala, dva su psa spavala.
    # Star vlak je spor has no such twin: Star je vlak spor would say that it's old.
    split = [text(front[0], *cluster, *front[1:], *rest)] if cluster and len(front) == 2 and describes(front[0]) and front[0] != "star" else []
    if not rest or not (front[0] in PREPOSITIONS or front[0] in WHEN_WHERE and len(front) == 1):
        # A when or where from the middle may go first: Ana je jučer radila. -> Jučer je Ana radila.
        when = next(([t] for t in rest if t in WHEN_WHERE), None)
        when = when or next((list(p) for p in WHEN_PHRASES if any(tuple(rest[i:i + 2]) == p for i in range(len(rest)))), None)
        # The verb may go first, if that's all there is: Ana me čeka. -> Čeka me Ana.
        verb = rest[1:] if rest[:1] == ["ne"] else rest
        someone = is_name(front[-1]) or not str(tag_of(front[-1])).startswith(("None", "pres", "past"))
        if cluster and len(verb) == 1 and someone and str(tag_of(verb[0])).startswith(("pres", "past")):
            split.append(text(*rest, *cluster, *front))
        if not cluster or not when:
            return split, said
        return [text(*when, *cluster, *front, *(t for t in rest if t not in when)), *split], said
    said += [text(w, *cluster, *rest, *front) for w in who if len(who) == 1 or w in ("Oni", "One")]
    # Another word takes the first place, with whatever it can't leave: ne brijem, kod Ivana, tri dana.
    size = len(rest) if rest[0] in PREPOSITIONS else 2 if rest[0] in ("ne", "dva", "dvije", "tri", "četiri") else 1
    return dedupe([text(*rest[:size], *cluster, *rest[size:], *front), text(*rest[:size], *cluster, *front, *rest[size:])] + split), said


def is_pres1(token):
    t = token.lower()
    return any(form == t and tag.endswith("pres-1") for fs in LEX.values() for form, tag in fs)


# ------------------------------------------------------------------ authoring helpers
BITE = object()


def S(hr, en, points, pick=None, chip=None, wrong=(), alt=(), why=None, speak=None, mean=None, listen=None,
      bite=1, extra=False, note=None, ask=(), sense=None, plain=None, form=None):
    """A sentence.

    pick=(word, options); chip=(stem, ending, endings); wrong = extra tiles; alt = other accepted translations;
    mean = wrong English meanings for the comprehension item (a tuple: these two exactly); ask = [(question, options, answer, explain)].
    bite = the bite of the first point it needs; extra = only for practice and reviews, not for the first lesson;
    note = one line about the sentence, shown the first time you answer it and under wrong answers;
    why = what a wrong answer is told, instead of the point's rule; form = the same for the items on one form (pick, type, correct);
    plain = the everyday order of a sentence that's turned around on purpose: that's the answer shown for its English."""
    ALTS.setdefault(hr, []).extend(alt)
    return dict(hr=hr, en=en, points=points.split() if isinstance(points, str) else list(points), pick=pick, chip=chip,
                wrong=list(wrong), alt=list(alt), why=why, speak=speak, mean=mean if isinstance(mean, tuple) else list(mean or []), listen=listen,
                bite=bite, extra=extra, note=note, ask=list(ask), sense=sense, plain=plain, form=form, parts=None)


def X(*args, **kw):
    """A sentence for practice and reviews only: known words in a new combination."""
    return S(*args, extra=True, **kw)


# The alternatives given with each sentence, for longer ones made of it.
ALTS = {}
JOIN_WHY = {"ali": "**ali** is *but*, with a comma in front.",
            "a": "**a** compares two people or things, with a comma in front. Little words never follow it at once.",
            "jer": "**jer** is *because*. Little words follow it at once: jer **sam** umoran.",
            "ili": "**ili** is *or*."}
# What does the job as well: for but, ali and a; for because, jer and zato što.
JOIN_TWINS = {"ali": ("ali", "a"), "a": ("a", "ali"), "jer": ("jer", "zato što"), "ili": ("ili",)}


def J(hr, en, points, *parts, why=None, speak=None, extra=True, **kw):
    """Two sentences in one, joined by ali, a, jer or ili, for practice and reviews, or for a lesson if extra is off. parts are
    the two on their own: every way to say them counts here too. Items on one form explain that form, not the joining word: with
    the point's rule, or with form= where the rule is about something else."""
    word = next(w for w in words(hr.lower()) if w in JOIN_WHY)
    s = S(hr, en, points, why=why or JOIN_WHY[word], speak=len(words(hr)) <= 8 if speak is None else speak, extra=extra, **kw)
    s["parts"] = (word, *parts)
    return s


def after_joiner(word, sentence):
    """A sentence as it goes on after another. Little words follow jer at once, jer sam umoran, and may follow ali. After a,
    nothing moves."""
    toks = words(sentence)
    if not (lemma_of(toks[0]) or "")[:1].isupper():  # unless it's a name
        toks[0] = toks[0].lower()
    start = next((i for i, t in enumerate(toks) if i and t in CLITICS), None)
    if start is None or word == "a":
        return [" ".join(toks)]
    end = next((i for i in range(start, len(toks)) if toks[i] not in CLITICS), len(toks))
    moved = " ".join(toks[start:end] + toks[:start] + toks[end:])
    return [moved] if word in ("jer", "zato što") else [moved, " ".join(toks)]


def joined(num, s):
    """Every accepted way to say a joined sentence: each version of the first part with each of the second."""
    word, *parts = s["parts"]
    if not parts:
        return alternatives.wider(alternatives.swaps(dedupe([s["hr"]] + s["alt"] + alternatives.ALSO.get(s["hr"], [])), tag_of), s["en"])
    first, second = ([v for v in accepted(num, hr, en, ALTS.get(hr, []))[1] if "," not in v]
                     for hr, en in zip(parts, re.split(r"\b(?:but|because|or)\b", s["en"], maxsplit=1)))
    out = [f"{a[:-1]}{',' if w in ('ali', 'a') else ''} {w} {b}{s['hr'][-1]}"
           for w in JOIN_TWINS[word] for a in first for v in second for b in after_joiner(w, v)]
    assert s["hr"] in out, f"{s['hr']}: the parts give {out[:4]}"
    return alternatives.wider(alternatives.swaps(dedupe([s["hr"]] + out + s["alt"] + alternatives.ALSO.get(s["hr"], [])), tag_of), s["en"])


def Q(prompt, options, answer, explain, en=None):
    assert answer in options, (prompt, answer)
    return {"prompt": prompt, "en": en, "options": list(options), "answer": answer, "explain": explain}


def M(title, *text, table=None, head=False):
    """A part of "In detail", below a card's question: a heading, a few lines, a table under them.

    head = the table's first row names its columns; it does anyway if its first cell is empty."""
    assert "*" not in title and (text or table), title
    assert not table or len({len(row) for row in table}) == 1, (title, "rows of different lengths")
    return {"title": title, "text": list(text), "table": table, "head": head or bool(table) and table[0][0] == ""}


def T(*text, table=None, examples=(), q=None, title=None, de=None, more=()):
    """One teaching card. examples are sentences of the same chapter, by number or by their Croatian text;
    de = how German does it; more = what's worth knowing beyond the rule: reasons, exceptions, how people really say it."""
    return {"title": title, "text": list(text), "table": table, "examples": list(examples), "question": q, "de": de, "more": list(more)}


def P(pid, title, rule, *cards, goal=None):
    """A grammar point: its rule in one plain line, and cards. BITE between cards starts the next bite."""
    teach, bite = [], 1
    for card in cards:
        if card is BITE:
            bite += 1
        else:
            teach.append({**card, "bite": bite})
    return {"id": pid, "title": title, "rule": rule, "teach": teach, "goal": goal}


def L(who, hr, en, ask=None, sense=None):
    """A line of a story. who = ana, ivan, baka, fleka, goran, ivana, luka, marko, petra, djed, maja, mama, tata,
    josip, nika or none (the narrator); ask = a question that follows it."""
    return {"who": who, "hr": hr, "en": en, "ask": ask, "sense": sense}


def Story(title, en, *lines):
    return {"title": title, "en": en, "lines": list(lines)}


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
EN_PHRASES = [("a little", "a lot"), ("a lot", "a little")]
GREETING = {"morning", "evening", "day", "night", "trip", "luck"}


def opposite(en):
    """The sentence with one word flipped to its opposite (describing words first), or None."""
    for a, b in EN_PHRASES:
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

# Words of one kind: a wrong meaning swaps one for a neighbour, so you have to know the word to rule it out.
KINDS = [
    ["coffee", "water", "beer", "wine", "milk", "juice", "tea"],
    ["a pizza", "an apple", "a cake", "a salad"], ["soup", "pizza", "fish", "bread", "meat", "salad", "fruit"],
    ["lunch", "supper"], ["a book", "a letter"], ["the book", "the letter"], ["a cup", "a glass"], ["a mug", "a glass"],
    ["Mom", "Dad", "Grandma"], ["My sister", "My brother", "My aunt"], ["my sister", "my brother", "my aunt"],
    ["a dog", "a cat", "a horse", "a rabbit", "a donkey"], ["The dog", "The cat"],
    ["the cinema", "the hospital", "the park"], ["school", "the cinema", "the hospital"],
    ["the beach", "the square"], ["Zagreb", "Split", "Rijeka", "Zadar"], ["Krk", "Hvar", "Brač"],
    ["a concert", "a meeting", "a birthday party"], ["a coffee", "a beer"],
    ["Wednesday", "Saturday", "Friday"], ["at three", "at two", "at five", "at seven"],
    ["one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten"],
    ["reading", "writing"], ["eating", "cooking"], ["sleeping", "studying"], ["singing", "dancing"],
    ["running", "swimming"], ["crying", "laughing"], ["driving", "walking"], ["sitting", "standing"], ["yawning", "smiling"],
    ["waiting for", "looking for", "listening to"], ["coming", "leaving"],
    ["kitchen", "room", "drawer"], ["the kitchen", "the room"], ["always", "never"], ["often", "rarely"],
    ["maybe", "probably"], ["yet", "anymore"], ["already", "still"],
]


def kinds(table):
    """More words of one kind, from this chapter on: 'by train | by bus' lines."""
    KINDS.extend([x.strip() for x in line.split("|")] for line in table.strip().splitlines())


def kind_swaps(en, kinds=KINDS):
    """The sentence with one word replaced by a neighbour of its kind, the last such word first."""
    out = []
    for kind in kinds:
        for item in sorted(kind, key=len, reverse=True):
            m = re.search(r"(?<![\w'])" + re.escape(item) + r"(?![\w'])", en)
            # "a pizza" and "pizza" are different kinds: "a soup" would be wrong.
            if not m or (re.search(r"\b(a|an) $", en[:m.start()]) and item in ("pizza", "salad", "cake")):
                continue
            if item == "coming" and re.match(" (back|from)", en[m.end():]):  # nobody is leaving back from work
                continue
            if (item == "leaving" and en[m.end():].startswith(" for")) or (item == "laughing" and en[m.end():].startswith(" at")):
                continue  # nobody is coming for Rijeka, or crying at Ivan
            if re.match(" (chocolate|soup|beach|bag|yard|bus|restaurant)", en[m.end():]) and item not in ("coffee", "wine", "beer") and not item.endswith("ing"):
                continue  # nobody swims at a rabbit beach
            others = [o for o in kind if o != item and not re.search(r"(?<![\w'])" + re.escape(o) + r"(?![\w'])", en)]
            if re.match(r" ([a-z]+ )?[a-z]+s\b", en[m.end():]):
                others = [o for o in others if o != "one"]  # not "one birds"
            for other in shuffled(others, en + item)[:2]:
                before = en[:m.start()]
                if re.search(r"\b([Tt]he|[Aa]n?) $", before) and re.match(r"(the|an?) ", other):
                    continue  # not "the the cinema"
                after = re.sub(r"\b(a|an) $", lambda x: ("an " if other[0].lower() in "aeiou" else "a "), before)
                out.append((m.start(), after + other + en[m.end():]))
            break
    return [text for _, text in sorted(out, key=lambda x: -x[0])]


def variants(en):
    """Sentences one change away: another person, one word flipped, one swapped for a neighbour. Most telling first."""
    persons = []
    if "(" not in en and not re.search(r"sel(f|ves)\b", en):
        for prefix, swaps in PERSON_SWAPS:
            if en.startswith(prefix) and prefix != "I ":
                rest = en[len(prefix):]
                singular = rest.startswith(("a ", "an "))
                persons = [swap + rest for swap in swaps if not (singular and swap == "We're ")]
                break
    flipped = opposite(en)
    swapped = kind_swaps(en)
    out = dedupe(persons[:1] + ([flipped] if flipped else []) + swapped[:1] + persons[1:] + swapped[1:])
    return [o for o in out if not re.search(r"n't\b.*\bbadly", o)]  # "doesn't see badly" says nothing


def edits(a, b):
    """What turns a into b: (start, end, new words), counted in the words of a."""
    x, y = a.split(), b.split()
    ops = SequenceMatcher(None, x, y, autojunk=False).get_opcodes()
    return [(i, j, y[k:m]) for tag, i, j, k, m in ops if tag != "equal"]


def apart(en, a, b):
    """Whether a and b change different words of en, so that both changes fit into one sentence."""
    return all((j <= k or m <= i) and i != k for i, j, _ in edits(en, a) for k, m, _ in edits(en, b))


def both(en, a, b):
    out = en.split()
    for i, j, new in sorted(edits(en, a) + edits(en, b), reverse=True):
        out[i:j] = new
    return " ".join(out)


def close(en, other):
    """A sentence of the chapter that differs in one place, by a word or two."""
    ops = edits(en, other)
    return len(ops) == 1 and max(ops[0][1] - ops[0][0], len(ops[0][2])) <= 2 and 2 * (ops[0][1] - ops[0][0]) < len(en.split())


def readable(hr, en):
    """Words of the English you can read off the Croatian: names, and ones like pizza, park or koncert."""
    def plain(text):
        return re.findall(r"[a-zčćđšž]+", text.lower().replace("c", "k"))

    out = []
    for word in re.findall(r"[^\W\d_]+", en):
        name = word[0].isupper() and word not in ("Mom", "Dad", "Grandma")
        if len(word) < (3 if name else 4):
            continue
        stem = plain(word)[0][:min(4, len(word) - 1) if name else 4]
        if any(t.startswith(stem) for t in plain(hr)):
            out.append(word)
    return out


def wrong_meanings(s, others, sid):
    """Wrong meanings you can only rule out by reading the Croatian. Where two things can change, there are three:
    one, the other and both, so you need both words. Otherwise two that change the same place. No answer is closer
    to the others than the rest, and no sentence about something else is ever offered. [] if there's nothing close."""
    en = s["en"]
    if " " not in en:  # a single word: two other words of the chapter
        words = [o for o in others if o != en and " " not in o]
        return sorted(dedupe(words), key=lambda o: zlib.crc32((en + o).encode("utf-8")))[:2]
    seen = readable(s["hr"], en)
    key = int(sid[2:4]), s["hr"]
    written = MEANINGS.get(key)
    USED.add(key)
    if isinstance(s["mean"], tuple) and not written:  # set in the chapter: these two exactly
        return list(s["mean"])

    def fair(o):
        """She's healthy isn't a wrong reading of Ana is healthy. Nor is anything that drops a word you can read off."""
        if not all(re.search(r"\b" + w.removesuffix("s") + r"s?\b", o, re.I) for w in seen):
            return False
        rest = re.sub(r"^(She's|He's) ", "", o)
        # Nor does my aunt sleep because he's tired.
        mixed = re.search(r"\b(aunt|sister|mom|grandma|Ana|Ivana)\b.* (because|but) he\b|\b(uncle|brother|dad|Ivan|Goran)\b.* (because|but) she\b", o)
        return o != en and not mixed and (rest == o or not re.fullmatch(r"[A-Z]\w+ is " + re.escape(rest), en))

    def grid(a, b):
        ab = both(en, a, b) if apart(en, a, b) else None
        broken = ab and re.search(r"\b([Aa]n?|[Tt]he) (an?|the|my|his|her)\b|\ba [aeio]|\ban [^aeiou]", ab)
        return [a, b, ab] if ab and not broken and fair(ab) and ab not in (a, b) else None

    own = dedupe([m for m in written or s["mean"] if fair(m)])
    assert not written or len(own) == 2, f"meanings.py, {s['hr']}: both must be wrong and keep {seen}"
    firsts = dedupe(own + [m for m in variants(en) if fair(m)] + [o for o in others if fair(o) and close(en, o)])
    # Two written by hand stay, whatever they change.
    if len(own) >= 2:
        return grid(*own[:2]) or own[:2]
    head = own or firsts
    four = next((g for a in head for b in firsts if a != b for g in [grid(a, b)] if g), None)
    if four:
        return four
    # One place to change: two that change it, so the three look alike.
    spot = lambda o: [(i, j) for i, j, _ in edits(en, o)]
    pair = next(([a, b] for a in head for b in firsts if a != b and spot(a) == spot(b)), None)
    return pair or (head[:1] + [o for o in firsts if o not in head[:1]])[:2]


# Words that keep their capital on a tile.
PROPER = {"Ana", "Ivan", "Fleka", "Fleku", "Fleki", "Goran", "Gorana", "Marko", "Luka", "Luku", "Split"}


def tiles(hr):
    """The words of a line, without punctuation or the capital that would show which one starts a sentence."""
    return [t if t in PROPER else t[0].lower() + t[1:] for t in words(hr)]


def mixed(items, key):
    """Shuffled, and never left in the order they came in."""
    out = shuffled(items, key)
    return out[1:] + out[:1] if out == list(items) else out


def add_story_tasks(story, task, cid):
    """What you do in a story (story_tasks.py): on some lines, and two things after the last one."""
    lines = story["lines"]
    used = [n for n, line in enumerate(lines, 1) if "ask" in line]
    assert task["listen"] in used, f"{cid} story: listen needs a line with a question"
    lines[task["listen"] - 1]["listen"] = True

    def free(number, kind):
        assert number not in used, f"{cid} story: line {number} has a task already ({kind})"
        used.append(number)
        return lines[number - 1]

    number, en, word = task["tap"]
    line = free(number, "tap")
    assert words(line["hr"]).count(word) == 1, f"{cid} story tap: {word} in {line['hr']}"
    line["tap"] = {"en": en, "answer": word}

    number, extra, also = task["build"]
    line = free(number, "build")
    accept = [tiles(line["hr"])] + [tiles(other) for other in also]
    assert all({t.lower() for t in a} <= {t.lower() for t in accept[0]} for a in accept), f"{cid} story build"
    line["build"] = {"tiles": mixed(accept[0] + extra, f"{cid}.build"), "accept": [" ".join(a) for a in accept]}

    number, ending, wrong = task["end"]
    line = free(number, "end")
    assert line["hr"].endswith(" " + ending) and ending not in wrong, f"{cid} story end: {line['hr']}"
    line["ending"] = {"start": line["hr"][:-len(ending)].strip(), "answer": ending,
                      "options": shuffled([ending, *wrong], f"{cid}.end")}

    text, extra = task["gap"]
    sentences = []
    for sentence in re.split(r"(?<=[.?!]) +", text):
        before, answer, after = re.fullmatch(r"([^\[]*)\[([^\]]+)\]([^\[]*)", sentence).groups()
        sentences.append({"before": before.strip(), "answer": answer, "after": after.rstrip()})
    answers = [s["answer"] for s in sentences]
    assert len(set(answers + extra)) == len(answers + extra), f"{cid} story gap: a word twice in the bank"
    story["gaps"] = {"sentences": sentences, "bank": mixed(answers + extra, f"{cid}.gap")}

    story["order"] = {"events": task["order"], "shown": mixed(task["order"], f"{cid}.order")}


def number_of(cid, hr):
    """The sentence's lasting number within its chapter."""
    known = SENTENCE_IDS.setdefault(cid, {})
    if hr not in known:
        known[hr] = max(known.values(), default=0) + 1
    return known[hr]


def tag_of(word):
    return (lex_entry(word) or (None, None, None))[1]


def accepted(num, hr, en, alt=(), plain=None, sense=None):
    """(with the same words, all): the right answers to a sentence."""
    toks, sense = words(hr), senses_in(num, hr, sense)
    same_words, with_subject = other_orders(hr, en, toks, sense)
    others = [*alt, *alternatives.ALSO.get(hr, [])]
    answers = dedupe([plain or hr, hr, *others, *same_words])
    more = [v for v in (with_pronoun(hr, toks), with_past_pronoun(toks, hr)) if v] + with_subject
    # The other ways to say it have other orders, too.
    more += [v for other in others if "-" not in other for orders in other_orders(other, en, words(other), {}) for v in orders]
    translations = alternatives.wider(alternatives.extra(hr, answers + more, tag_of), en)
    return answers, dedupe(translations + without_li(hr, toks))


def phrase_step(num, cid):
    """The chapter's step of set phrases (phrases.py): its cards, its sentences and its exercises, kept apart from the
    chapter's own, so that nothing else draws on them. Each bite: understand all four, put two together. Then type two and
    say two."""
    title, goal, bites = GET_BY[num]
    point = f"{cid}.phrases"
    sentences, teach, exercises, last = [], [], [], []
    for bite, (text, four) in enumerate(bites, 1):
        assert len(four) == 4, f"{cid}: four phrases a card"
        first = len(sentences)
        for hr, en, _ in four:
            sentences.append({"id": f"{cid}.p{len(sentences) + 1}", "hr": hr, "en": en})
        mine = sentences[first:]
        lines = [text] if bite > 1 else [text, "Learn each one whole, as it is. The grammar inside comes later."]
        teach.append({"title": title, "text": lines, "examples": [s["id"] for s in mine], **({"bite": bite} if bite > 1 else {})})

        def item(k, kind, **more):
            out = {"points": [point], "sentence": mine[k]["id"], "id": f"{mine[k]['id']}.{kind}", "kind": kind, **more,
                   "explain": "A set phrase: learn it as it is."}
            if bite > 1:
                out["bite"] = bite
            return out

        def options(k, field, count):
            others = shuffled([s[field] for i, s in enumerate(mine) if i != k], mine[k]["id"] + field)[:count - 1]
            return shuffled([mine[k][field]] + others, mine[k]["id"] + field + "o")

        def tiles(k):
            own = words(mine[k]["hr"])
            have = {w.lower() for w in own}
            spare = dedupe([w for i, s in enumerate(mine) if i != k for w in words(s["hr"]) if w.lower() not in have])
            return shuffled(own + shuffled(spare, mine[k]["id"] + "t")[:2], mine[k]["id"] + "b")

        def right(k):
            return [four[k][0], *four[k][2]]

        for k in range(4):
            if k % 2 == 0:
                exercises.append(item(k, "meaning", prompt=mine[k]["hr"], options=options(k, "en", 4), answer=mine[k]["en"]))
            else:
                exercises.append(item(k, "pickSentence", en=mine[k]["en"], options=options(k, "hr", 3), answer=mine[k]["hr"]))
        exercises.append(item(0, "build", en=mine[0]["en"], tiles=tiles(0), answers=[four[0][0]]))
        exercises.append(item(2, "hear", tiles=tiles(2), answers=[four[2][0]]))
        last.append((item(1, "translate", en=mine[1]["en"], answers=right(1)), item(3, "say", en=mine[3]["en"], answers=right(3))))
    exercises += [typed for typed, _ in last] + [said for _, said in last]
    rule = "A set phrase is learned whole."
    return {"point": {"id": point, "title": title, "goal": goal, "rule": rule, "teach": teach},
            "sentences": sentences, "exercises": exercises}


def chapter(num, points, tip, sentences, story=None):
    meta = EC_INDEX[num]
    cid = f"ec{num:02d}"
    rules = {f"{cid}.{p['id']}": p["rule"] for p in points}
    bites = {p["id"]: max(c["bite"] for c in p["teach"]) for p in points}
    order = {p["id"]: i for i, p in enumerate(points)}
    doubles = {s["hr"] for s in sentences if sum(x["hr"] == s["hr"] for x in sentences) > 1}
    assert not doubles, f"{cid}: written twice: {doubles}"
    words_out = []

    def gloss(text, sense):
        for toks, phrase in units(text):
            key = sense.get(toks[0].lower()) if len(toks) == 1 else None
            if key:
                lemma, meaning = SENSES[key]
                entry = {"form": key, "lemma": lemma, "en": meaning, "show": toks[0].lower()}
            else:
                entry = word_entry(toks, phrase)
            if entry["form"] not in GLOSSED:
                GLOSSED.add(entry["form"])
                words_out.append(entry)

    # In the order you meet them: the first lesson's sentences first, extra sentences last.
    for s in sorted(sentences, key=lambda s: (s["extra"], max(order[p] for p in s["points"]), s["bite"])):
        gloss(s["hr"], senses_in(num, s["hr"], s["sense"]))
    english = [s["en"] for s in sentences]
    for s in sentences:
        remember(s["hr"], s["en"])
    out_sentences, exercises = [], []
    ids = {}
    for s in sentences:
        sid = f"{cid}.s{number_of(cid, s['hr'])}"
        ids[s["hr"]] = sid
        out_sentences.append({"id": sid, "hr": s["hr"], "en": s["en"]})
        sense = senses_in(num, s["hr"], s["sense"])
        if sense:
            out_sentences[-1]["senses"] = sense
        pts = [f"{cid}.{p}" for p in s["points"]]
        for p in pts:
            assert p in rules, f"{sid}: unknown point {p}"
        assert max(s["points"], key=order.get) == s["points"][0], f"{sid} {s['hr']}: list the newest point first"
        assert 1 <= s["bite"] <= bites[s["points"][0]], f"{sid} {s['hr']}: {s['points'][0]} has no bite {s['bite']}"
        why = s["why"] or rules[pts[0]]
        joins = s["parts"] and s["pick"] and s["pick"][0] in JOIN_WHY
        why_form = s["form"] or (rules[pts[0]] if s["parts"] and not joins else why)
        base = {"points": pts, "sentence": sid}
        if s["bite"] > 1:
            base["bite"] = s["bite"]
        if s["extra"]:
            base["extra"] = True
        if s["note"]:
            base["note"] = s["note"]
        toks = words(s["hr"])

        wrong = wrong_meanings(s, english, sid)
        if wrong:
            exercises.append({**base, "id": f"{sid}.meaning", "kind": "meaning", "prompt": s["hr"],
                              "options": shuffled([s["en"]] + wrong, sid + "m"), "answer": s["en"],
                              "explain": why})
        for k, (question, options, answer, explain) in enumerate(s["ask"], 1):
            assert answer in options and len(set(options)) == len(options), (sid, question)
            exercises.append({**base, "id": f"{sid}.ask{k}", "kind": "ask", "prompt": s["hr"], "en": question,
                              "options": shuffled(options, sid + f"q{k}"), "answer": answer, "explain": explain})
        if s["pick"]:
            word, options = s["pick"]
            assert word in options and len(set(options)) == len(options), s
            exercises.append({**base, "id": f"{sid}.pick", "kind": "pickForm", "prompt": blank(s["hr"], word),
                              "en": s["en"], "options": shuffled(options, sid + "p"), "answer": word, "explain": why_form})
        assert not s["plain"] or sorted(words(s["plain"].lower())) == sorted(words(s["hr"].lower())), f"{sid}: plain has other words"
        if s["parts"]:
            translations = joined(num, s)
            answers = [t for t in translations if sorted(words(t.lower())) == sorted(words(s["hr"].lower()))]
        else:
            answers, translations = accepted(num, s["hr"], s["en"], s["alt"], s["plain"], s["sense"])

        wrong = wrong_sentences(s, toks, translations + answers)
        if wrong:
            exercises.append({**base, "id": f"{sid}.which", "kind": "pickSentence", "en": s["en"],
                              "options": shuffled([s["hr"]] + wrong, sid + "w"), "answer": s["hr"], "explain": why_form})

        def with_other(word):
            """The sentence, and the accepted ones that differ only in this word: mog brata, mojeg brata. Not crn auto for crni
            auto: that's right, but less common, and the -i is what you practise here. As a translation it counts."""
            before, after = blank(s["hr"], word).split("___")
            twins = [t[len(before):len(t) - len(after)] for t in translations if t.startswith(before) and t.endswith(after)]
            entry = lex_entry(word)
            short = entry[2][0][0] if entry and entry[1] == LONG else None
            return dedupe([s["hr"]] + [before + t + after for t in twins if re.fullmatch(WORD, t) and t.lower() != short])

        gap = typed_gap(s, toks, sense)
        if gap:
            word, hint = gap
            exercises.append({**base, "id": f"{sid}.fill", "kind": "fill", "prompt": blank(s["hr"], word), "en": s["en"],
                              **({"hint": hint} if hint else {}), "answer": word, "answers": with_other(word), "explain": why_form})
        if s["pick"] and len(toks) >= 2:
            word, options = s["pick"]
            lowered = {t.lower() for t in toks}
            wrongs = [o for o in options if o != word and " " not in o and o.lower() not in lowered]
            if wrongs and toks.count(word) == 1:
                shown_ = blank(s["hr"], word).replace("___", wrongs[0], 1)
                exercises.append({**base, "id": f"{sid}.spot", "kind": "spot", "prompt": shown_, "en": s["en"],
                                  "tiles": words(shown_), "answer": wrongs[0], "answers": with_other(word), "explain": why_form})
        if s["chip"]:
            stem, ending, options = s["chip"]
            assert ending in options, s
            word = next(t for t in toks if t.startswith(stem + ending))
            exercises.append({**base, "id": f"{sid}.chip", "kind": "chips",
                              "prompt": blank(s["hr"], word).replace("___", stem + "___" + word[len(stem + ending):], 1),
                              "en": s["en"], "options": shuffled(options, sid + "c"), "answer": ending, "explain": why_form})
        if len(toks) >= 2:
            wrong = tiles_for(s, toks)
            assert len(toks) + len(wrong) >= (4 if len(toks) == 2 else len(toks) + 1), \
                f"{sid} {s['hr']}: too few tiles ({wrong}); add wrong=[...] or a decoy"
            exercises.append({**base, "id": f"{sid}.build", "kind": "build", "en": s["en"],
                              "tiles": shuffled(toks + wrong, sid + "b"), "answers": answers, "explain": why})
            if len(toks) <= 7:
                exercises.append({**base, "id": f"{sid}.hear", "kind": "hear",
                                  "tiles": shuffled(toks + wrong, sid + "h"), "answers": [s["hr"]], "explain": why})
        exercises.append({**base, "id": f"{sid}.translate", "kind": "translate", "en": s["en"], "answers": translations, "explain": why})
        listen = s["listen"] if s["listen"] is not None else len(toks) <= 5
        if listen:
            exercises.append({**base, "id": f"{sid}.listen", "kind": "listen", "answers": [s["hr"]], "explain": why})
        speak = s["speak"] if s["speak"] is not None else len(toks) <= 5
        if speak:
            exercises.append({**base, "id": f"{sid}.speak", "kind": "speak", "answers": [" ".join(toks)], "explain": why})

    used = {w.lower() for s in sentences for w in words(s["hr"])}
    used |= {o.lower() for s in sentences if s["pick"] for o in s["pick"][1] for o in words(o)}
    lexicon = {lemma: list(fs) for lemma, fs in LEX.items() if any(form.lower() in used for form, _ in fs)}

    def example(x):
        if isinstance(x, int):
            x = sentences[x - 1]["hr"]
        assert x in ids, f"{cid}: no sentence '{x}' for a card"
        return ids[x]

    # Quick checks are written with the right answer first. Here it moves, to each place about as often.
    places = iter(shuffled(range(sum(bool(c["question"]) for p in points for c in p["teach"])), f"{cid} checks"))

    def card(c):
        out = {"text": c["text"]}
        if c["title"]:
            out["title"] = c["title"]
        if c["table"]:
            out["table"] = c["table"]
        if c["examples"]:
            out["examples"] = [example(x) for x in c["examples"]]
        if c["question"]:
            out["question"] = q = {k: v for k, v in c["question"].items() if v is not None}
            q["options"] = [o for o in q["options"] if o != q["answer"]]
            q["options"].insert(next(places) % (len(q["options"]) + 1), q["answer"])
        if c["de"]:
            out["compare"] = c["de"]
        if c["bite"] > 1:
            out["bite"] = c["bite"]
        if c["more"]:
            out["more"] = [{k: v for k, v in part.items() if v} for part in c["more"]]
        return out

    grammar = []
    for p in points:
        for bite in range(1, bites[p["id"]] + 1):
            assert any(c["question"] for c in p["teach"] if c["bite"] == bite), f"{cid}.{p['id']} bite {bite}: ask something"
        entry = {"id": f"{cid}.{p['id']}", "title": p["title"], "rule": p["rule"], "teach": [card(c) for c in p["teach"]]}
        if p["goal"]:
            entry["goal"] = p["goal"]
        grammar.append(entry)
    from writing import TASKS
    writing = []
    for i, task in enumerate(TASKS.get(num, []), 1):
        for p in task["points"]:
            assert f"{cid}.{p}" in rules, f"{cid} writing task {i}: unknown point {p}"
        writing.append({"id": f"{cid}.w{i}", "task": task["task"], "hint": task["hint"], "example": task["example"],
                        "points": [f"{cid}.{p}" for p in task["points"]]})
    tip = dict(tip)
    tip["examples"] = [example(x) for x in tip.pop("example_numbers", tip.pop("examples", []))]
    out = {
        "id": cid, "number": num, "title": meta["title"], "unit": meta["unit"], "unitName": meta["unitName"],
        "ecUrl": meta["url"], "grammarPoints": grammar, "tip": tip, "sentences": out_sentences,
        "exercises": exercises, "forms": lexicon, "words": words_out, "writing": writing,
    }
    if story:
        lines = []
        for k, line in enumerate(story["lines"], 1):
            sense = senses_in(num, line["hr"], line["sense"])
            gloss(line["hr"], sense)
            entry = {"id": f"{cid}.story{k}", "hr": line["hr"], "en": line["en"]}
            if sense:
                entry["senses"] = sense
            if line["who"]:
                entry["who"] = line["who"]
            if line["ask"]:
                question, options, answer = line["ask"][:3]
                assert answer in options and len(set(options)) == len(options), (cid, question)
                entry["ask"] = {"prompt": question, "options": shuffled(options, f"{cid}.story{k}"), "answer": answer,
                                "explain": line["ask"][3] if len(line["ask"]) > 3 else ""}
            lines.append(entry)
        out["story"] = {"title": story["title"], "en": story["en"], "lines": lines}
        for part in ("scene", "ending"):  # drawn by tools/art/draw_scenes.py
            if os.path.exists(os.path.join(PICTURES, f"{cid}-{part}.png")):
                out["story"][part] = f"{cid}-{part}"
        add_story_tasks(out["story"], STORY_TASKS[num], cid)
    if num in GET_BY:
        out["phrases"] = phrase_step(num, cid)
    return out


UNLINKED = {}  # Croatian words no English one stands for, by chapter, to look through


def add_taps(chapters):
    """Notes behind each English word the Croatian forms it stands for: "mama||kuha|juhu" for "Mom is cooking soup."."""
    entries, longest = {}, 1
    for ch in chapters:
        for w in ch["words"]:
            entries.setdefault(w["form"], w)
            longest = max(longest, len(w["form"].split()))
    for ch in chapters:
        for s in ch["sentences"]:
            tokens = [s.get("senses", {}).get(t.lower(), t.lower()) for t in words(s["hr"])]
            found, i = [], 0
            while i < len(tokens):
                size = next((n for n in range(min(longest, len(tokens) - i), 0, -1) if " ".join(tokens[i:i + n]) in entries), None)
                if size:
                    w = entries[" ".join(tokens[i:i + size])]
                    if w["en"] != "a name":
                        found.append((w["form"], w["lemma"], w["en"]))
                i += size or 1
            behind, left = taps.link_joined(s["en"], found)
            UNLINKED.setdefault(ch["id"], []).extend((s["hr"], s["en"], w[0]) for w in left)
            if any(behind):
                s["taps"] = "|".join("+".join(forms) for forms in behind)


PACK_FORMAT = 3  # as in ContentPack.swift: raise both when old apps can't read the new content


def write_pack():
    """content/pack.json: what the app downloads. The version goes up whenever a file changes."""
    files = {}
    for folder, end in (("chapters", ".json"), ("grammar", ".json"), ("pictures", ".png")):
        for name in sorted(os.listdir(os.path.join(ROOT, "content", folder))):
            if name.endswith(end):
                with open(os.path.join(ROOT, "content", folder, name), "rb") as f:
                    data = f.read()
                files[f"{folder}/{name}"] = {"sha256": hashlib.sha256(data).hexdigest(), "size": len(data)}
    path = os.path.join(ROOT, "content", "pack.json")
    old = {"version": 0, "files": None}
    if os.path.exists(path):
        with open(path, encoding="utf-8") as f:
            old = json.load(f)
    if old["files"] != files or old.get("format") != PACK_FORMAT:
        pack = {"format": PACK_FORMAT, "version": old["version"] + 1, "files": files}
        with open(path, "w", encoding="utf-8") as f:
            json.dump(pack, f, indent=1)
            f.write("\n")


def write(chapters):
    os.makedirs(OUT, exist_ok=True)
    add_taps(chapters)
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
    with open(IDS, "w", encoding="utf-8") as f:
        json.dump(SENTENCE_IDS, f, ensure_ascii=False, indent=1)
        f.write("\n")
    write_pack()

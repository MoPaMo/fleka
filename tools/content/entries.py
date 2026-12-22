"""Dictionary entries for every word of the course: what kind of word it is, all its forms, and what belongs with it.

The course's own forms (singular, present) come from the chapters. This file adds the rest by rule, with the exceptions
listed. `tools/check/dictionary.py` compares the forms with Wiktionary (UniMorph) and Apertium.
"""

# ---------------------------------------------------------------- nouns
# lemma: instrumental | nominative plural | genitive plural, where the rules below don't give them. "-" = no plural.
NOUNS = {}
for line in """
zec: | zečevi |
ručak: | ručkovi |
brat: | braća |
pas: | psi | pasa
magarac: | | magaraca
auto: | auti | auta
posao: | poslovi |
koncert: | | koncerata
sastanak: | sastanci | sastanaka
rođendan: | rođendani |
snijeg: | snjegovi |
vjetar: | vjetrovi |
petak: | petci | petaka
ponedjeljak: | ponedjeljci | ponedjeljaka
četvrtak: | četvrtci | četvrtaka
student: | | studenata
glumac: | | glumaca
dečko: | dečki | dečki
put: putom, putem | putovi |
trg: | trgovi |
vrh: | vrhovi |
otok: | otoci | otoka
centar: | | centara
novac: | - |
sjever: | - |
jug: | - |
nogomet: | - |
šah: | - |
zrak: | - |
sestra: | | sestara
pjesma: | | pjesama
mačka: | | mačaka
karta: | | karata
torba: | | torbi, torba
torta: | | torta, torti
jakna: | | jakni, jakna
košarka: | - |
krv: krvi, krvlju | - |
ponoć: | - |
pomoć: | - |
noć: noći, noću | |
riječ: riječi, riječju | |
ljubav: ljubavi, ljubavlju | |
mlijeko: | - |
voće: | - |
meso: | - |
podne: | - |
sunce: | - |
nebo: | - |
pismo: | | pisama
dijete: | djeca |
""".strip().splitlines():
    lemma, rest = line.split(":")
    NOUNS[lemma] = [x.strip() for x in rest.split("|")] + [""] * (3 - rest.count("|") - 1)

# Words the chapters give no full set of forms for: gender | N | A | G | DL | I
MORE_NOUNS = {}
for line in """
novac: m | novac | novac | novca | novcu | novcem
vođa: m | vođa | vođu | vođe | vođi | vođom
svinja: f | svinja | svinju | svinje | svinji | svinjom
krv: f | krv | krv | krvi | krvi | krvi, krvlju
ponoć: f | ponoć | ponoć | ponoći | ponoći | ponoći
pomoć: f | pomoć | pomoć | pomoći | pomoći | pomoći
jež: m | jež | ježa | ježa | ježu | ježem
sjever: m | sjever | sjever | sjevera | sjeveru | sjeverom
jug: m | jug | jug | juga | jugu | jugom
vjetar: m | vjetar | vjetar | vjetra | vjetru | vjetrom
podne: n | podne | podne | podneva | podnevu | podnevom
Hvar: m | Hvar | Hvar | Hvara | Hvaru | Hvarom
Lošinj: m | Lošinj | Lošinj | Lošinja | Lošinju | Lošinjem
Brač: m | Brač | Brač | Brača | Braču | Bračem
Zadar: m | Zadar | Zadar | Zadra | Zadru | Zadrom
Osijek: m | Osijek | Osijek | Osijeka | Osijeku | Osijekom
""".strip().splitlines():
    lemma, rest = line.split(":")
    MORE_NOUNS[lemma] = [x.strip() for x in rest.split("|")]

GENDER = {"ljubav": "f", "Zagreb": "m", "Split": "m", "Krk": "m", "dijete": "n", "Hrvatska": "f", "Amerika": "f", "Korčula": "f",
          "Rijeka": "f", "Italija": "f", "Njemačka": "f", "Francuska": "f", "Austrija": "f"}
LANGUAGES = {"hrvatski", "njemački", "engleski"}
LIVING_PLURAL = {"brat": ("braća", "braću", "braće", "braći", "braćom"), "dijete": ("djeca", "djecu", "djece", "djeci", "djecom")}
PLURAL_ONLY = {"ljudi": ("m", ["ljudi", "ljude", "ljudi", "ljudima", "ljudima"], "plural of čovjek, person"),
               "kokice": ("f", ["kokice", "kokice", "kokica", "kokicama", "kokicama"], "")}
SOFT = tuple("cčćžšđj") + ("lj", "nj")

# ---------------------------------------------------------------- verbs
# lemma: perfective partner | past, where it isn't -o / -la | what goes with it
VERBS = {}
for line in """
čitati: pročitati | |
kuhati: skuhati | |
spavati: | |
učiti: naučiti | |
pjevati: otpjevati | |
plivati: | |
piti: popiti | |
pisati: napisati | | thing in A, person in DL
jesti: pojesti | jeo, jela |
plesati: otplesati | |
plakati: | |
trčati: | |
sjediti: | |
voziti: | |
zijevati: zijevnuti | |
imati: | |
nemati: | nisam imao, nisam imala |
trebati: | |
gledati: pogledati | | + A
čekati: pričekati | | + A, with no word for “for”
slušati: poslušati | | + A, with no word for “to”
tražiti: potražiti | | + A, with no word for “for”
raditi: napraviti | | The partner only fits “to do, to make”, not “to work”.
vidjeti: = | vidio, vidjela |
voljeti: | volio, voljela |
poznavati: | | for people and places; for facts, use znati
rezati: odrezati | |
znati: | | for facts and skills; for people, use poznavati
ići: | išao, išla | u or na + A for places, DL for people
putovati: otputovati | | u or na + A for places
dolaziti: doći | | u or na + A for places
odlaziti: otići | | u or na + A for places
prati: oprati | | prati se: to wash (yourself)
brijati: obrijati | | brijati se: to shave (yourself)
oblačiti: obući | | oblačiti se: to get dressed
buditi: probuditi | | buditi: to wake somebody up; buditi se: to wake up
vraćati: vratiti | | vraćati: to give back; vraćati se: to come back
zvati: pozvati | | zvati se: to be called
zabavljati: zabaviti | | zabavljati: to entertain; zabavljati se: to have fun
otvarati: otvoriti | | otvarati se: to open by itself
peći: ispeći | pekao, pekla |
hladiti: ohladiti | | hladiti se: to cool down
igrati: odigrati | | igrati se: to play like children do
padati: pasti | |
puhati: puhnuti | |
rasti: narasti | rastao, rasla |
izgledati: | |
biti: | |
živjeti: | živio, živjela |
davati: dati | | thing in A, person in DL
slati: poslati | | thing in A, person in DL
pomagati: pomoći | | + DL
pripadati: | | + DL
smijati: nasmijati | | always with se; + DL for “at”
govoriti: | |
kazati: = | | thing in A, person in DL
željeti: poželjeti | želio, željela |
bojati: | | always with se; + G for “of”
""".strip().splitlines():
    lemma, rest = line.split(":", 1)
    VERBS[lemma] = [x.strip() for x in rest.split("|", 2)]
THEY = {"peći": "peku", "biti": "su"}

# ---------------------------------------------------------------- adjectives
COMPARE = {}
for pair in """velik veći, mali manji, nov noviji, poznat poznatiji, zdrav zdraviji, visok viši, svjež svježiji, slan slaniji,
dubok dublji, star stariji, skup skuplji, jeftin jeftiniji, dalek dalji, spor sporiji, dug duži, lijep ljepši, jak jači, pun puniji,
hladan hladniji, topao topliji, crn crnji, bijel bjelji, loš lošiji, brz brži, dobar bolji, sladak slađi, težak teži, prazan prazniji,
umoran umorniji, gladan gladniji, žedan žedniji, sretan sretniji, tužan tužniji, kratak kraći, sličan sličniji""".split(","):
    lemma, more = pair.split()
    COMPARE[lemma] = more
DETERMINERS = {"moj", "tvoj", "svoj", "naš", "vaš", "njegov", "njezin", "njihov", "čiji", "bakin", "mamin", "bratov", "ovaj", "taj", "onaj", "neki"}
FEMININE = {"onaj": "ona"}
SHORT = {"moj": "mo", "tvoj": "tvo", "svoj": "svo", "ovaj": "ov", "taj": "t", "onaj": "on"}

# ---------------------------------------------------------------- everything else
PRONOUNS = {
    "ja": ["ja", "mene, me", "mene, me", "meni, mi", "mnom"], "ti": ["ti", "tebe, te", "tebe, te", "tebi, ti", "tobom"],
    "on": ["on", "njega, ga", "njega, ga", "njemu, mu", "njim"], "ona": ["ona", "nju, ju", "nje, je", "njoj, joj", "njom"],
    "mi": ["mi", "nas", "nas", "nama, nam", "nama"], "vi": ["vi", "vas", "vas", "vama, vam", "vama"],
    "tko": ["tko", "koga", "koga", "kome", "kim"], "što": ["što", "što", "čega", "čemu", "čim"],
    "se": ["", "sebe, se", "sebe, se", "sebi, si", "sobom"]}
FORM_OF = {"me": "ja", "te": "ti", "ga": "on", "ju": "ona", "nas": "mi", "vas": "vi", "koga": "tko", "kome": "tko"}
KINDS = {}
for line in """
adverb: lijepo još već nikad skoro često uvijek rijetko ponekad možda sigurno vjerojatno opet obično stalno uskoro kamo sutra danas
adverb: van ovamo kako kada hladno toplo kasno rano sunčano oblačno vruće mračno jako malo stvarno užasno dosadno prevruće vani unutra
adverb: ovdje tamo prilično točno tek otvoreno zatvoreno strašno dosta puno gdje doma večeras jutros
conjunction: i a kao
number: dva tri četiri pet šest sedam osam devet deset jedanaest dvanaest trinaest četrnaest petnaest šesnaest devetnaest dvadeset
number: trideset četrdeset pedeset šezdeset
little word: ne nije
greeting: bok hvala molim izvoliti
""".strip().splitlines():
    kind, rest = line.split(":")
    KINDS.update({lemma: kind for lemma in rest.split()})
PREPOSITIONS = {"u": "+ A: to, into (u školu); + DL: in, at (u školi)", "na": "+ A: to, onto (na more); + DL: on, at (na moru)",
                "za": "+ A: for", "prije": "+ G: before", "oko": "+ G: around", "kod": "+ G: at somebody’s place", "zbog": "+ G: because of"}


# What the word itself means, where the chapters explain single forms (je = is).
MEANINGS = {"biti": "to be", "nisam": "to not be", "žena": "woman, wife", "nemati": "to not have"}


def join(*parts):
    """Forms that exist side by side, each once."""
    out = []
    for part in parts:
        for form in part.split(", "):
            if form and form not in out:
                out.append(form)
    return ", ".join(out)


def noun(lemma, forms, g):
    if lemma in PLURAL_ONLY:
        g, column, note = PLURAL_ONLY[lemma]
        return entry(kind_of(g) + ", only plural", [note], [table(["plural"], CASES, [[x] for x in column])])
    if lemma in LANGUAGES:
        stem = lemma[:-1]
        column = [lemma, lemma, stem + "og", stem + "om", stem + "im"]
        return entry("noun, masculine", ["declined like an adjective"], [table(["singular"], CASES, [[x] for x in column])])
    ins, plural, plural_g = NOUNS.get(lemma, ["", "", ""])
    if lemma in MORE_NOUNS:
        g, n, a, gen, dl, i = MORE_NOUNS[lemma]
    else:
        n = lemma
        a = forms.get("A sg") or forms.get("A/G sg") or forms.get("N/A sg") or lemma
        gen = forms.get("G sg") or forms.get("A/G sg")
        dl = forms.get("DL sg")
        i = ins or instrumental(lemma, gen, g)
    singular = [n, a, gen, dl, i]
    living = g == "m" and a == gen and a != n
    kind = kind_of(g) + (", living" if living else "")
    if plural == "-" or lemma[0].isupper():
        return entry(kind, [], [table(["singular"], CASES, [[x] for x in singular])])
    if lemma in LIVING_PLURAL:
        many = list(LIVING_PLURAL[lemma])
    elif g == "f" or lemma.endswith("a"):
        stem = gen[:-1]
        if lemma.endswith("a"):
            many = [stem + "e", stem + "e", plural_g or stem + "a", stem + "ama", stem + "ama"]
        else:
            many = [stem + "i", stem + "i", stem + "i", stem + "ima", stem + "ima"]
    elif g == "n":
        stem = gen[:-1]
        many = [stem + "a", stem + "a", plural_g or stem + "a", stem + "ima", stem + "ima"]
    else:
        stem = gen[:-1]
        if not plural:
            short = sum(ch in "aeiou" for ch in lemma) == 1 and lemma != "konj"
            plural = stem + ("evi" if stem.endswith(SOFT) else "ovi") if short else stem + "i"
        long = plural.endswith(("ovi", "evi"))
        stem = plural[:-1] if long else stem
        many = [plural, stem + "e", plural_g or stem + "a", plural + "ma", plural + "ma"]
    return entry(kind, [], [table(["singular", "plural"], CASES, [list(x) for x in zip(singular, many)])])


def kind_of(g):
    return "noun, " + {"m": "masculine", "f": "feminine", "n": "neuter"}[g]


def instrumental(lemma, gen, g):
    stem = gen[:-1]
    if lemma.endswith("a"):
        return stem + "om"
    if g == "f":
        return stem + "i"
    return stem + ("em" if stem.endswith(SOFT) and lemma != "zec" or lemma.endswith("e") and lemma != "dijete" else "om")


def verb(lemma, forms):
    first = forms.get("pres-1")
    partner, past, note = VERBS.get(lemma, ["", "", ""])
    they = THEY.get(lemma) or (first[:-1] + "ju" if first.endswith("am") else first[:-2] + ("e" if first.endswith("im") else "u"))
    rows = [["ja", first, "mi", forms.get("pres-1pl")], ["ti", forms.get("pres-2"), "vi", forms.get("pres-2pl")],
            ["on, ona", forms.get("pres-3"), "oni", they]]
    aspect = "both aspects" if partner == "=" else "imperfective"
    notes = [f"perfective: {partner}"] if partner and partner != "=" else []
    past = past or join(lemma[:-2] + "o", lemma[:-2] + "la")
    tables = [{"title": "Present", "rows": rows}]
    he, she = past.split(", ")
    tables.append({"title": "Past", "rows": [["man", he if " " in he else he + " sam"], ["woman", she if " " in she else she + " sam"]]})
    return entry("verb, " + aspect, notes + ([note] if note else []), tables)


def adjective(lemma, forms):
    f = FEMININE.get(lemma) or next(x for t, x in forms.items() if t.split(",")[0] == "fem")
    n = next((x for t, x in forms.items() if t.split(",")[0] == "neut"), None)
    stem = f[:-1]
    n = n or stem + "o"
    e = "e" if n.endswith("e") else "o"
    short = SHORT.get(lemma, stem)
    g, dl = (short + e + "g", short + e + "m") if lemma not in ("moj", "tvoj", "svoj") else (short + "g", short + "m")
    one = [[lemma, f, n], [f"{lemma}, {g}", stem + "u", n], [g, stem + "e", g], [dl, stem + "oj", dl], [stem + "im", stem + "om", stem + "im"]]
    many = [[stem + "i", stem + "e", stem + "a"], [stem + "e", stem + "e", stem + "a"], [stem + "ih"] * 3, [stem + "im"] * 3]
    kind = "number" if lemma == "jedan" else "pronoun, like an adjective" if lemma in DETERMINERS else "adjective"
    genders = ["masculine", "feminine", "neuter"]
    notes = [f"comparative: {COMPARE[lemma]}"] if lemma in COMPARE else []
    return entry(kind, notes, [table(genders, CASES, one, "Singular"), table(genders, ["N", "A", "G", "DLI"], many, "Plural")])


CASES = ["N", "A", "G", "DL", "I"]


def table(columns, labels, rows, title=None):
    out = {"columns": columns, "rows": [[label] + row for label, row in zip(labels, rows) if any(row)]}
    return {"title": title, **out} if title else out


def entry(kind, notes, tables):
    out = {"kind": kind}
    if any(notes):
        out["notes"] = [x for x in notes if x]
    if tables:
        out["tables"] = tables
    return out


def build(chapters):
    """An entry for every word of the course, by lemma."""
    words, forms = {}, {}
    for ch in chapters:
        for w in ch["words"]:
            words.setdefault(w["lemma"], w)
        for lemma, found in ch["forms"].items():
            for form, tag in found:
                forms.setdefault(lemma, {}).setdefault(tag, form)
    out = {}
    for lemma, w in words.items():
        if w["en"] == "a name":
            continue
        have = forms.get(lemma, {})
        tags = " ".join(have)
        if lemma in PRONOUNS or lemma in FORM_OF:
            base = FORM_OF.get(lemma, lemma)
            out[lemma] = entry("pronoun", [f"form of {base}"] if base != lemma else [],
                               [table(["form"], CASES, [[x] for x in PRONOUNS[base]])])
        elif lemma in PREPOSITIONS:
            out[lemma] = entry("preposition", PREPOSITIONS[lemma].split("; "), [])
        elif lemma == "nisam":
            out[lemma] = entry("verb", ["negative of biti: ne + sam"],
                               [{"title": "Present", "rows": [["ja", "nisam", "mi", "nismo"], ["ti", "nisi", "vi", "niste"],
                                                              ["on, ona", "nije", "oni", "nisu"]]}])
        elif " " in lemma:
            out[lemma] = entry("phrase", [], [])
        elif lemma in KINDS:
            out[lemma] = entry(KINDS[lemma], ["ne + je"] if lemma == "nije" else [], [])
        elif lemma in PLURAL_ONLY or lemma in MORE_NOUNS or w.get("g") or "sg" in tags:
            out[lemma] = noun(lemma, have, w.get("g") or GENDER.get(lemma))
        elif "pres" in tags:
            out[lemma] = verb(lemma, have)
        elif "fem" in tags:
            out[lemma] = adjective(lemma, have)
        else:
            raise SystemExit(f"entries.py: what kind of word is {lemma}?")
        if lemma in MEANINGS:
            out[lemma]["en"] = MEANINGS[lemma]
    return out

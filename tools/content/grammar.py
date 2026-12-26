"""The grammar book: full tables and rules, for looking things up. Structure after the FSI Serbo-Croatian Basic Course
(units 16, 17, 20, 41 and 43, public domain), forms and chapter numbers after Easy Croatian.

A cell ending in @35 comes in EC 35, @later somewhere after that. The app shows it in grey until you get there.
The case order is N, A, G, DL, I, V: masculine A always looks like one of its two neighbours.
"""
import json
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
LATER = 100  # as in GrammarBook.swift
CASES = ["N", "A", "G", "DL", "I", "V"]
CHECKS = []  # (lemma, form, Apertium tags), read by tools/check/tables.py
TAG = {"N": ["nom"], "A": ["acc"], "G": ["gen"], "DL": ["dat|loc"], "I": ["ins"], "V": ["voc"]}


def cell(text):
    m = re.fullmatch(r"(.*?)@(\d+|later)", text)
    if not m:
        return {"t": text}
    return {"t": m[1], "ec": LATER if m[2] == "later" else int(m[2])}


def table(head, rows, title=None, note=None, drill=False):
    out = {"head": head, "rows": [[cell(c) for c in r] for r in rows], "drill": drill}
    if title:
        out["title"] = title
    if note:
        out["note"] = note
    assert all(len(r) == len(head) for r in rows), (title, rows)
    return out


def noun(lemma, what, sg, pl, stem=None, pl_ec=25, ec=0, note=None):
    """A noun's declension. `stem` is what stays; the rest is printed bold. V is optional."""
    since = {"A": 3, "G": 20, "DL": 15, "I": 35, "V": 72}
    since_pl = {"N": pl_ec, "A": pl_ec, "G": 44, "DL": 36, "I": 36, "V": 72}
    sg, pl = sg.split(), pl.split()
    rows = []
    for i, case in enumerate(CASES[:len(sg)]):
        row = [case]
        for forms, chapters, number in ((sg, since, "sg"), (pl, since_pl, "pl")):
            form = forms[i]
            CHECKS.append((lemma, form, ["n|np", number, *TAG[case]]))
            keep = stem if stem and form.startswith(stem) else os.path.commonprefix([lemma, form])
            bold = f"{keep}**{form[len(keep):]}**" if form != keep and keep else form
            row.append(f"{bold}@{max(chapters.get(case, 0), ec)}" if max(chapters.get(case, 0), ec) else bold)
        rows.append(row)
    return table(["", "one", "several"], rows, title=f"{lemma}, {what}", note=note, drill=True)


def rule(text, *examples, ec=None):
    out = {"text": text, "examples": [{"hr": h, "en": e} for h, e in examples]}
    if ec:
        out["ec"] = LATER if ec == "later" else ec
    return out


def topic(id, title, subtitle, *parts, intro=(), latin=None, points=""):
    chapter, ids = None, []
    for word in points.split():  # "14: moj same 17: mom" is ec14.moj, ec14.same, ec17.mom
        if word.endswith(":"):
            chapter = f"ec{int(word[:-1]):02d}"
        else:
            ids.append(f"{chapter}.{word}")
    out = {"id": id, "title": title, "subtitle": subtitle, "intro": list(intro),
           "tables": [p for p in parts if "head" in p], "rules": [p for p in parts if "head" not in p], "points": ids}
    if latin:
        out["latin"] = latin
    return out


GROUPS = [
    ("The big picture", [
        topic("cases", "The six cases", "What each one is for",
              table(["", "Its jobs", "Example"], [
                  ["N", "who does it; what someone is", "**Ana** spava."],
                  ["A", "the object; where you're going", "Vidim **Anu**. Idem u **grad**."],
                  ["G", "of; from; after kod, zbog, nema@20", "čaša **vode**, iz **grada**@20"],
                  ["DL", "who gets it; where something is@15", "Pišem **bratu**. U **gradu** sam.@15"],
                  ["I", "with; by means of@35", "s **Anom**, putujem **vlakom**@35"],
                  ["V", "calling someone@72", "**Ivane!**@72"]]),
              rule("With masculine nouns, **A** has no ending of its own. Things borrow it from **N**, men and animals from **G**. That's why A stands between the two in every table here.",
                   ("Vidim grad.", "I can see the city. (= N)"), ("Vidim brata.", "I can see my brother. (= G)")),
              rule("**u** and **na** take A for going somewhere and DL for being there.",
                   ("Idem u grad.", "I'm going to the city."), ("U gradu sam.", "I'm in the city.")),
              rule("Everything in front of a noun copies its gender, its number and its case.",
                   ("Vidim tvoju malu sestru.", "I can see your little sister. (three times A)")),
              rule("**I** on its own says what you use or how you travel. For company, it takes **s**.",
                   ("Pišem olovkom.", "I'm writing with a pencil."), ("Putujem vlakom.", "I'm travelling by train."), ("Putujem s Anom.", "I'm travelling with Ana."), ec=35),
              intro=["Croatian has seven cases. Dative and locative look the same, so Easy Croatian treats them as one, **DL**. That leaves six."],
              latin="You know five of them from school. What's missing is the ablative, and its jobs are shared out: *from* the city is G (ex urbe – iz grada), *in* the city is DL (in urbe – u gradu), and *with* or *by* is I (gladio – mačem).",
              points="3: a-u 5: no-change add-a 15: go-or-be 20: adj-g 35: tools by with"),
        topic("endings", "All noun endings", "Four patterns on one page",
              table(["", "masc.", "neuter", "fem. -a", "fem. –"], [
                  ["N", "–", "-o, -e", "-a", "–"], ["A", "= N, G", "= N", "**-u**", "= N"], ["G", "**-a**@20", "**-a**@20", "**-e**@20", "**-i**@20"],
                  ["DL", "**-u**@15", "**-u**@15", "**-i**@15", "**-i**@15"], ["I", "**-om**@35", "**-om**@35", "**-om**@35", "**-i**@35"],
                  ["V", "**-e**, **-u**@72", "= N@72", "**-o**@72", "**-i**@72"]], title="One thing", drill=True),
              table(["", "masc.", "neuter", "fem. -a", "fem. –"], [
                  ["N", "**-i**@29", "**-a**@25", "**-e**@25", "**-i**@25"], ["A", "**-e**@29", "**-a**@25", "**-e**@25", "**-i**@25"],
                  ["G", "**-a**@44", "**-a**@44", "**-a**, **-i**@44", "**-i**@44"], ["DL", "**-ima**@36", "**-ima**@36", "**-ama**@36", "**-ima**@36"],
                  ["I", "**-ima**@36", "**-ima**@36", "**-ama**@36", "**-ima**@36"]], title="Several things", drill=True),
              rule("Masculine and neuter nouns share **G, DL** and **I**. Only N and A are different.",
                   ("iz grada, iz sela", "from the city, from the village"), ("u gradu, u selu", "in the city, in the village")),
              rule("Neuter nouns look the same in **N** and **A**, always. For several things, both end in **-a**.",
                   ("Vidim jezero.", "I can see a lake."), ("Vidim jezera.", "I can see lakes.")),
              rule("After **č, ć, š, ž, đ, j, lj, nj** and **c**, -om becomes **-em**.",
                   ("s prijateljem", "with a friend"), ("nožem", "with a knife"), ec=35),
              rule("For several things, **DL** and **I** are one and the same form.", ("s prijateljima", "with friends"), ec=36),
              intro=["Every noun follows one of four patterns. The dictionary form tells you which one: a consonant, **-o** or **-e**, **-a**, or a consonant although it's feminine, like *noć*."],
              latin="These are declensions, just fewer of them. Masculine and neuter nouns go together like *lupus* and *templum*, and the ones in -a are like *aqua*. Neuter N and A are always the same, and end in -a in the plural: templa – sela.",
              points="5: add-a 15: where-i where-u 20: of 25: pl 29: i-e 35: tools"),
        topic("gender", "Which gender?", "Look at the last letter",
              table(["Ends in", "Gender", "But"], [["**-a**", "feminine", "tata, Luka"], ["**-o, -e**", "neuter", "auto, posao, Marko"],
                                                   ["a consonant", "masculine", "noć, večer, obitelj, ljubav, riječ, sol"]]),
              rule("With people, the person counts and not the ending: **tata** and **Luka** are masculine. They still get the endings of nouns in -a.",
                   ("Moj tata je visok.", "My dad is tall."), ("Čekam svog tatu.", "I'm waiting for my dad.")),
              rule("**auto** and **posao** are masculine. Their -o isn't a neuter ending.", ("novi auto", "a new car"), ("dobar posao", "a good job")),
              rule("Nouns in **-ost** that name a quality, like English *-ness*, are feminine. *most* (bridge) and *gost* (guest) are masculine.",
                   ("mladost", "youth"), ec="later"),
              latin="It's the same with *nauta* and *agricola*: they end in -a, but they're men, so it's *nauta bonus*.",
              points="10: fem neut masc i-nouns"),
    ]),
    ("Nouns", [
        topic("masculine", "Masculine nouns", "prozor, brat, grad",
              noun("prozor", "a thing", "prozor prozor prozora prozoru prozorom", "prozori prozore prozora prozorima prozorima", pl_ec=29),
              noun("student", "someone alive", "student studenta studenta studentu studentom studente", "studenti studente studenata studentima studentima studenti", pl_ec=29),
              noun("grad", "just one syllable", "grad grad grada gradu gradom", "gradovi gradove gradova gradovima gradovima", pl_ec=29),
              noun("prijatelj", "ends in a soft letter", "prijatelj prijatelja prijatelja prijatelju prijateljem prijatelju",
                   "prijatelji prijatelje prijatelja prijateljima prijateljima prijatelji", pl_ec=29),
              noun("pas", "loses its a", "pas psa psa psu psom", "psi pse pasa psima psima", stem="ps", pl_ec=29),
              noun("čovjek", "with a different plural", "čovjek čovjeka čovjeka čovjeku čovjekom čovječe", "ljudi ljude ljudi ljudima ljudima ljudi", pl_ec=29),
              rule("Only the **A** depends on whether it's alive, and only for one. Several always take **-e**.",
                   ("Vidim prozor. Vidim brata.", "I can see a window. I can see my brother."), ("Vidim prozore. Vidim studente.", "I can see windows. I can see students.")),
              rule("One syllable usually means **-ov-** in the plural, or **-ev-** after a soft letter. Common ones without it: psi, dani, zubi, konji, gosti.",
                   ("vlak – vlakovi", "train – trains"), ("ključ – ključevi", "key – keys"), ec=29),
              rule("Before **-i**, k becomes c. Before **-e**, it stays.", ("otok – otoci – otoke", "island – islands – islands (A)"), ec=29),
              rule("**V** is -e, and -u after soft letters.", ("Ivane!", "Ivan!"), ("prijatelju!", "my friend!"), ec=72),
              latin="Even the V is the same: lupus – lup**e**, student – student**e**. New is that A looks at whether something is alive. Latin has one A for *lupum* and *murum*.",
              points="5: no-change add-a case-base 15: where-u 16: whom 20: of 29: i-e ovi change people 35: tools"),
        topic("feminine", "Feminine nouns in -a", "žena, knjiga",
              noun("žena", "woman", "žena ženu žene ženi ženom ženo", "žene žene žena ženama ženama žene"),
              noun("knjiga", "with g or k", "knjiga knjigu knjige knjizi knjigom", "knjige knjige knjiga knjigama knjigama", stem="knji"),
              rule("One form, two jobs: **žene** is *of a woman* and also *women*.", ("kuća moje žene", "my wife's house"), ("Žene plešu.", "The women are dancing."), ec=25),
              rule("Before the **-i** of DL, k becomes c and g becomes z. Names and words for family keep theirs.",
                   ("u Rijeci, u knjizi", "in Rijeka, in the book"), ("Pišem baki.", "I'm writing to Grandma.")),
              rule("In the G for several, two consonants often get an **a** between them. Some nouns take **-i** instead.",
                   ("sestra – puno sestara", "sister – a lot of sisters"), ("torba – puno torbi", "bag – a lot of bags"), ec=44),
              latin="In Latin, *aquae* is both *of the water* and *the waters*. Croatian has the same pair: **vode**. Even the A is similar: aqua**m** – vod**u**.",
              points="3: a-u names 15: where-i 16: whom 20: of 25: pl 35: tools"),
        topic("noc", "Feminine nouns without -a", "noć, riječ, ljubav",
              noun("noć", "night", "noć noć noći noći noći noći", "noći noći noći noćima noćima noći"),
              rule("Learn one ending: **-i**. It's in every form except N and A for one.", ("kraj noći", "the end of the night"), ("u obitelji", "in the family")),
              rule("The noun doesn't show that it's feminine, but the words in front do.", ("duga noć", "a long night"), ("moju obitelj", "my family (A)")),
              rule("For **I**, there's also an older form in -ju. You'll hear it in fixed phrases.", ("s ljubavlju", "with love"), ec=35),
              latin="**noć** and *nox, noctis* are the same old word, and both follow the i-pattern: noct**i** – noć**i**.",
              points="10: i-nouns 14: fem-u 15: where-i 20: of 25: pl"),
        topic("neuter", "Neuter nouns", "selo, more, vrijeme",
              noun("selo", "in -o", "selo selo sela selu selom", "sela sela sela selima selima"),
              noun("more", "in -e", "more more mora moru morem", "mora mora mora morima morima"),
              noun("vrijeme", "with a longer stem", "vrijeme vrijeme vremena vremenu vremenom", "vremena vremena vremena vremenima vremenima", stem="vrem", ec=100),
              rule("**sela** can be *of the village*, *villages*, or *of the villages*. The verb and the words in front show which one it is.",
                   ("centar sela", "the centre of the village"), ("Sela su mala.", "The villages are small."), ec=25),
              rule("In the G for several, two consonants often get an **a** between them.", ("pismo – puno pisama", "letter – a lot of letters"), ec=44),
              latin="Some neuter nouns hide a longer stem, as in Latin: *tempus, temporis* – vrijeme, vremena. And *nomen, nominis* – ime, imena.",
              points="5: no-change 15: where-u 20: of 25: pl adj-pl 35: tools"),
    ]),
    ("Adjectives and pronouns", [
        topic("adjectives", "Adjectives", "nov, nova, novo",
              table(["", "masc.", "neuter", "feminine"], [
                  ["N", "nov, nov**i**", "nov**o**", "nov**a**"], ["A", "nov**i** / nov**og**@14", "nov**o**@14", "nov**u**@14"], ["G", "nov**og**@20", "nov**og**@20", "nov**e**@20"],
                  ["DL", "nov**om**@17", "nov**om**@17", "nov**oj**@17"], ["I", "nov**im**@35", "nov**im**@35", "nov**om**@35"]], title="One thing", drill=True),
              table(["", "masc.", "neuter", "feminine"], [
                  ["N", "nov**i**@29", "nov**a**@25", "nov**e**@25"], ["A", "nov**e**@29", "nov**a**@25", "nov**e**@25"], ["G", "nov**ih**@44", "nov**ih**@44", "nov**ih**@44"],
                  ["DL", "nov**im**@36", "nov**im**@36", "nov**im**@36"], ["I", "nov**im**@36", "nov**im**@36", "nov**im**@36"]], title="Several things", drill=True),
              rule("Masculine N has two forms: **nov** after *je*, and usually **novi** before the noun.", ("Auto je nov.", "The car is new."), ("To je novi auto.", "That's a new car.")),
              rule("Masculine A is **novi** for things and **novog** for men and animals.", ("Imam novi auto.", "I have a new car."), ("Imam novog psa.", "I have a new dog.")),
              rule("After **č, ć, š, ž, đ** and **j**, every -o- in the ending becomes **-e-**. Only the feminine **-oj** and **-om** stay.",
                   ("loše vino, lošeg vina", "bad wine, of bad wine"), ("u lošem hotelu, u lošoj sobi", "in a bad hotel, in a bad room")),
              rule("A noun in front of another noun becomes an adjective, with **-ski**, **-ni** or **-ji**.",
                   ("školski autobus", "school bus"), ("noćni vlak", "night train"), ("riblja juha", "fish soup"), ec=33),
              rule("In books and in the news, you'll see longer forms: **novoga**, **novome**. They mean the same."),
              latin="They agree like *bonus, bona, bonum*. But they don't use the noun's endings. In G it's nov**og** grad**a**, not twice the same as in *novi muri*.",
              points="10: fem neut masc before 14: fem-u alive same 17: oj om 20: adj-g 25: adj-pl 29: adj-m 31: ordinals 33: ski ni ji 35: adj-i"),
        topic("pronouns", "I, me, to me", "Short forms, long forms",
              table(["", "ja", "ti", "on, ono", "ona"], [
                  ["A", "me@13", "te@13", "ga@13", "ju, je@13"], ["G", "me@22", "te@22", "ga@22", "je@22"], ["DL", "mi@22", "ti@22", "mu@22", "joj@22"]], title="Short forms, for one", drill=True),
              table(["", "mi", "vi", "oni, one"], [
                  ["A", "nas@13", "vas@13", "ih@22"], ["G", "nas@22", "vas@22", "ih@22"], ["DL", "nam@22", "vam@22", "im@22"]], title="Short forms, for several", drill=True),
              table(["", "ja", "ti", "on, ono", "ona"], [
                  ["A", "mene@34", "tebe@34", "njega@34", "nju@34"], ["G", "mene@34", "tebe@34", "njega@34", "nje@34"],
                  ["DL", "meni@34", "tebi@34", "njemu@34", "njoj@34"], ["I", "mnom@35", "tobom@35", "njim@35", "njom@35"]], title="Long forms, for one", drill=True),
              table(["", "mi", "vi", "oni, one"], [
                  ["A", "nas@34", "vas@34", "njih@34"], ["G", "nas@34", "vas@34", "njih@34"], ["DL", "nama@34", "vama@34", "njima@34"], ["I", "nama@35", "vama@35", "njima@35"]],
                    title="Long forms, for several", drill=True),
              rule("The short forms are the normal ones. They always go **second**.", ("Ana me čeka.", "Ana is waiting for me."), ("Ana mi piše.", "Ana is writing to me.")),
              rule("The long forms stand after words like *za*, *kod* and *od*, or where you'd stress the word.", ("Ovo je za tebe.", "This is for you."), ("Čekam tebe, ne njega.", "I'm waiting for you, not for him."), ec=34),
              rule("**se** has long forms too: sebe (A, G), sebi (DL), sobom (I). They're the same for everyone.", ("Kuham za sebe.", "I'm cooking for myself."), ec=34),
              latin="*me, te, se* are the same words in both languages. And *mihi, tibi, sibi* are close to **mi, ti, sebi**.",
              points="13: me-te ga-ju 22: to-me to-him two evo 34: mene za-mene meni i-meni sebe 35: with-me"),
        topic("my-this", "My and this", "moj, naš, ovaj",
              table(["", "masc.", "neuter", "feminine"], [
                  ["N", "moj@14", "moje@14", "moja@14"], ["A", "moj / mog@14", "moje@14", "moju@14"], ["G", "mog@20", "mog@20", "moje@20"],
                  ["DL", "mom@17", "mom@17", "mojoj@17"], ["I", "mojim@35", "mojim@35", "mojom@35"]], title="moj, for one thing", drill=True),
              table(["", "masc.", "neuter", "feminine"], [
                  ["N", "moji@29", "moja@25", "moje@25"], ["A", "moje@29", "moja@25", "moje@25"], ["G", "mojih@44", "mojih@44", "mojih@44"],
                  ["DL", "mojim@36", "mojim@36", "mojim@36"], ["I", "mojim@36", "mojim@36", "mojim@36"]], title="moj, for several things", drill=True),
              table(["", "masc.", "neuter", "feminine"], [
                  ["N", "ovaj@18", "ovo@18", "ova@18"], ["A", "ovaj / ovog@18", "ovo@18", "ovu@18"], ["G", "ovog@20", "ovog@20", "ove@20"],
                  ["DL", "ovom@18", "ovom@18", "ovoj@18"], ["I", "ovim@35", "ovim@35", "ovom@35"]], title="ovaj, for one thing", drill=True),
              rule("**tvoj** and **svoj** change like moj. The full forms mojeg and mojem are right too.", ("Čekam tvog brata.", "I'm waiting for your brother.")),
              rule("**naš** and **vaš** take -eg and -em.", ("u našem gradu", "in our city"), ("Čekam našeg susjeda.", "I'm waiting for our neighbour.")),
              rule("**njegov, njezin, njihov, Anin** and **Ivanov** change like nov.", ("u njegovom autu", "in his car"), ("Aninog brata", "Ana's brother (A)")),
              rule("**taj** and **onaj** change like ovaj.", ("Vidim tog psa.", "I can see that dog."), ("u onoj kući", "in that house over there")),
              latin="*ovaj, taj, onaj* are *hic, iste, ille*: here with me, there with you, over there.",
              points="14: moj 17: mom 18: ovaj ovu 19: your-our his-her svoj anin change 25: adj-pl 29: adj-m 35: adj-i"),
        topic("who-what", "Who and what", "tko, koga, kome",
              table(["", "who", "what"], [["N", "tko@18", "što"], ["A", "koga@5", "što"], ["G", "koga@28", "čega@28"], ["DL", "kome@28", "čemu@28"], ["I", "kim@35", "čim@35"]], drill=True),
              rule("The question stands in the case of its answer.", ("Kome pišeš? – Ani.", "Who are you writing to? – To Ana."), ("Čega se bojiš? – Psa.", "What are you afraid of? – The dog.")),
              rule("**tko** takes the verb for a man, **što** the neuter one.", ("Tko je pjevao?", "Who was singing?"), ("Što je bilo?", "What was it?"), ec=28),
              rule("*Nobody* and *nothing* are built on them: nitko, nikoga, nikome – ništa, ničega. The verb keeps its ne.", ("Nitko ne spava.", "Nobody is sleeping."), ec=41),
              latin="You can test for a case as in Latin class. *Wer oder was?* is tko or što, *wen oder was?* is koga or što, *wessen?* is koga or čega, and *wem?* is kome or čemu.",
              points="5: koga-sto 18: to-je 28: whom of-what who-did"),
    ]),
    ("Verbs", [
        topic("present", "The present", "čitam, radim, pišem",
              table(["", "čitati", "raditi", "pisati"], [
                  ["ja", "čita**m**", "radi**m**", "piše**m**"], ["ti", "čita**š**", "radi**š**", "piše**š**"], ["on, ona", "čita", "radi", "piše"],
                  ["mi", "čita**mo**@6", "radi**mo**@6", "piše**mo**@6"], ["vi", "čita**te**@12", "radi**te**@12", "piše**te**@12"], ["oni", "čita**ju**@25", "rad**e**@25", "piš**u**@25"]], drill=True),
              rule("Learn the he/she form. It ends in **-a**, **-i** or **-e**, and that vowel runs through all the forms. Only *they* goes its own way."),
              rule("*They* is the only form where the three groups go apart: **-aju**, **-e**, **-u**.", ("Čitaju, rade i piju kavu.", "They're reading, working and drinking coffee."), ec=25),
              rule("Two verbs end in **-u** for *I*: mogu (I can) and hoću (I want).", ("Ne mogu spavati.", "I can't sleep."), ec="later"),
              intro=["Every verb belongs to one of three groups. All endings but the last one are the same."],
              latin="You can see the family: -s, -mus, -tis became **-š, -mo, -te**. laudamus – čitamo, laudatis – čitate.",
              points="2: pres3 pres1 irregular 6: we 12: ti-vi 25: they"),
        topic("verb-groups", "From dictionary to present", "Nine kinds of verbs",
              table(["Dictionary", "he, she", "past"], [
                  ["čit**ati**", "čit**a**", "čitao, čitala@24"], ["rad**iti**", "rad**i**", "radio, radila@24"], ["vid**jeti**", "vid**i**", "vidio, vidjela@24"],
                  ["put**ovati**", "put**uje**", "putovao, putovala@24"], ["d**avati**", "d**aje**", "davao, davala@24"], ["pi**sati**", "pi**še**", "pisao, pisala@24"],
                  ["p**iti**", "p**ije**", "pio, pila@24"], ["je**sti**", "je**de**", "jeo, jela@24"], ["pe**ći**", "pe**če**", "pekao, pekla@24"]], drill=True),
              rule("The first three kinds are the big ones. **-ati** gives -a, **-iti** and **-jeti** give -i.", ("spavati – spava", "to sleep"), ("učiti – uči", "to learn"), ("živjeti – živi", "to live")),
              rule("**-ovati** always turns into **-uje**.", ("putovati – putuje", "to travel")),
              rule("Some verbs in -ati take **-e**, and the letter before it changes: s → š, z → ž, k → č.", ("plesati – pleše", "to dance"), ("rezati – reže", "to cut"), ("plakati – plače", "to cry")),
              rule("A few verbs in -avati take **-aje**, but not all of them.", ("davati – daje", "to give"), ("poznavati – poznaje", "to know someone"), ("spavati – spava", "to sleep")),
              rule("Short verbs often get a **-j-**.", ("piti – pije", "to drink"), ("čuti – čuje", "to hear")),
              rule("Some verbs go their own way, so learn both forms.", ("trčati – trči", "to run"), ("zvati – zove", "to call"), ("prati – pere", "to wash")),
              rule("Verbs in **-ći** hide a k, a g or a d. You can hear it in the other forms.", ("peći – peče – pekla", "to bake"), ("ići – ide – išla", "to go")),
              rule("The past comes from the **dictionary form**, not from the present: putovati – putovala, pisati – pisala. Only verbs in -ći and jesti are different.", ec=24),
              intro=["The he/she form decides everything in the present. These nine kinds cover most of the verbs in the course."],
              latin="It's like learning the principal parts: *scribo, scripsi, scriptum*. In Croatian, three are enough: pisati, piše, pisao.",
              points="2: irregular 6: go-verbs 24: she-he irregular"),
        topic("biti", "To be, and will", "sam, jesam, nisam",
              table(["", "short", "long", "not"], [
                  ["ja", "sam@13", "jesam@26", "nisam@13"], ["ti", "si@12", "jesi@26", "nisi@13"], ["on, ona", "je", "je", "nije"],
                  ["mi", "smo@13", "jesmo@26", "nismo@13"], ["vi", "ste@12", "jeste@26", "niste@13"], ["oni", "su@24", "jesu@26", "nisu@24"]], title="biti, to be", drill=True),
              table(["", "short", "long", "not"], [
                  ["ja", "ću@40", "hoću@40", "neću@40"], ["ti", "ćeš@40", "hoćeš@40", "nećeš@40"], ["on, ona", "će@40", "hoće@40", "neće@40"],
                  ["mi", "ćemo@40", "hoćemo@40", "nećemo@40"], ["vi", "ćete@40", "hoćete@40", "nećete@40"], ["oni", "će@40", "hoće@40", "neće@40"]], title="htjeti, to want, for the future", drill=True),
              rule("The short forms go **second** and can't start a sentence.", ("Gladan sam.", "I'm hungry.")),
              rule("The long ones stand first in questions, or alone as an answer.", ("Jesi li gladan? – Jesam.", "Are you hungry? – I am."), ec=26),
              rule("The *not* forms are one word and may stand anywhere.", ("Nisam gladan.", "I'm not hungry.")),
              rule("The future is the short form of *htjeti* plus the dictionary form.", ("Sutra ću raditi.", "I'll work tomorrow."), ec=40),
              latin="sum, es, est, sumus, estis, sunt – **sam, si, je, smo, ste, su**. It's the same verb, and you can still see it.",
              points="13: biti nisam 24: i-did not 26: jesi-li"),
        topic("past", "The past", "čitao sam, čitala sam",
              table(["", "čitati", "vidjeti", "ići"], [
                  ["a man", "čita**o**@24", "vid**io**@24", "iš**ao**@24"], ["a woman", "čita**la**@24", "vidje**la**@24", "iš**la**@24"], ["it", "čita**lo**@24", "vidje**lo**@24", "iš**lo**@24"],
                  ["men, mixed", "čita**li**@24", "vidje**li**@24", "iš**li**@24"], ["women", "čita**le**@24", "vidje**le**@24", "iš**le**@24"], ["neuter things", "čita**la**@25", "vidje**la**@25", "iš**la**@25"]],
                    title="The second part", note="The first part is sam, si, je, smo, ste or su.", drill=True),
              rule("The past is **sam, si, je, smo, ste, su** plus a form that copies the subject like an adjective.", ("Ana je čitala.", "Ana was reading."), ("Ivan i Ana su čitali.", "Ivan and Ana were reading.")),
              rule("**je** drops out after **se**.", ("Ana se smijala.", "Ana was laughing.")),
              rule("Without a subject, it's **-lo**.", ("Bilo je hladno.", "It was cold.")),
              rule("For *not*, only the first part changes.", ("Nisam spavao.", "I didn't sleep. (a man)")),
              latin="It's built like *laudatus sum*: a form that copies the subject, plus *to be*. But it's active: **čitala sam** means *legi*, not *lecta sum*.",
              points="24: she-he i-did irregular not order it-was 25: past-pl 27: hurt-past 28: who-did 30: they-num"),
        topic("verb-cases", "Which case does the verb want?", "čekati, pomagati, bojati se",
              table(["Case", "Verbs", "Example"], [
                  ["A", "čekati, tražiti, slušati, gledati, razumjeti", "Čekam **Anu**."], ["DL", "davati, pisati, pomagati, pripadati, smijati se@16", "Pomažem **Ani**.@16"],
                  ["G", "bojati se@20", "Bojim se **psa**.@20"], ["I", "baviti se@later", "Bavim se **sportom**.@later"]]),
              rule("In English you wait *for* and listen *to*. In Croatian, these verbs take a plain **A**.", ("Slušam pjesmu.", "I'm listening to a song.")),
              rule("With feelings, the person stands in **DL** and nobody is the subject.", ("Ani je hladno.", "Ana is cold."), ("Dosadno mi je.", "I'm bored."), ec=23),
              rule("With pain, the body part is the subject and the person stands in **A**.", ("Boli me glava.", "I have a headache."), ec=27),
              rule("With *treba mi* and *nedostaje mi*, the thing you need or miss is the subject. You stand in **DL**.", ("Treba mi odmor.", "I need a rest."), ("Nedostaješ mi.", "I miss you."), ec=23),
              rule("With *sviđa mi se*, what you like is the subject and you stand in **DL**. With *zanima me*, you stand in **A**.",
                   ("Sviđa mi se film.", "I like the movie."), ("Zanima me nogomet.", "I'm interested in football."), ec=32),
              rule("After *voljeti*, *mrziti* and *znati*, what you do stays in the dictionary form.", ("Volim plivati.", "I love swimming."), ("Ana zna plivati.", "Ana can swim."), ec=32),
              latin="Don't trust Latin here: *iuvare* takes A, but **pomagati** takes DL, like German *helfen*. *Me miseret* and *mihi placet* will help you with the feelings, though.",
              points="3: no-prep have-need 16: whom verbs-to body 20: because 22: understand 23: cold need miss 27: hurt 32: like-it like-many like-love love-doing can interest"),
    ]),
    ("Rules", [
        topic("prepositions", "Prepositions and their cases", "iz, na, kod, za",
              table(["", "Meaning", "Example"], [
                  ["iz", "from, out of@21", "iz škole@21"], ["s, sa", "from, off@21", "s posla@21"], ["od", "from, made of@21", "od bake@21"], ["do", "until, as far as@21", "do mosta@21"],
                  ["kod", "at someone's@20", "kod Ane@20"], ["zbog", "because of@20", "zbog kiše@20"], ["prije", "before@21", "prije ručka@21"], ["poslije", "after@21", "poslije škole@21"],
                  ["bez", "without@35", "bez šećera@35"], ["oko", "around@55", "oko stola@55"], ["blizu", "near@55", "blizu mora@55"], ["između", "between@later", "između kuća@later"]], title="With G"),
              table(["", "Meaning", "Example"], [["za", "for, to", "vlak za Split"], ["kroz", "through@later", "kroz grad@later"]], title="With A"),
              table(["", "Meaning", "Example"], [["o", "about@55", "o filmu@55"], ["prema", "towards@55", "prema moru@55"], ["po", "around, across@55", "po gradu@55"]], title="With DL"),
              table(["", "Meaning", "Example"], [["s, sa", "with@35", "s Anom@35"]], title="With I"),
              table(["", "going there: A", "being there"], [
                  ["u", "u školu", "DL: u školi@15"], ["na", "na more", "DL: na moru@15"], ["pod", "pod stol@later", "I: pod stolom@later"], ["pred", "pred kuću@later", "I: pred kućom@later"],
                  ["nad", "nad grad@later", "I: nad gradom@later"]], title="With two cases"),
              rule("They come in threes: **u – u – iz**, **na – na – s**, and for people **DL – kod – od**.",
                   ("Idem u školu. U školi sam. Dolazim iz škole.", "I'm going to school. I'm at school. I'm coming from school."),
                   ("Idem baki. Kod bake sam. Dolazim od bake.", "I'm going to Grandma's. I'm at Grandma's. I'm coming from Grandma's."), ec=21),
              rule("**za** with A also says what something is for, and **na** with A how it works or is built.",
                   ("čaša za vino", "a wine glass"), ("auto na struju", "an electric car"), ec=33),
              rule("**s** has two meanings. With G it's *from*, with I it's *with*.", ("s posla", "from work"), ("s Anom", "with Ana"), ec=35),
              latin="*in* and *sub* do just this: *in urbem* – u grad, *in urbe* – u gradu, *sub mensa* – pod stolom. A for the way, another case for the place.",
              points="6: u-dest na-place na-event 9: za at days 15: where-u where-i na-where go-or-be 16: to-people 20: kod because 21: iz s od od-do before-after 31: floor month 33: za-use na-type 34: za-mene 35: with without"),
        topic("order", "The second place", "li, sam, mi, ga, se, je",
              table(["", "Words", "What they are"], [
                  ["1", "li@26", "question@26"], ["2", "sam, si, smo, ste, su@13", "helpers, without je@13"], ["3", "mi, ti, mu, joj, nam, vam, im@22", "to whom: DL@22"],
                  ["4", "me, te, ga, ju, nas, vas, ih@13", "whom, what: A or G@13"], ["5", "se", "oneself"], ["6", "je", "is, has"]], title="Always in this order"),
              rule("The little words stand together, right after the first word or the first group of words.", ("Moja sestra me čeka.", "My sister is waiting for me."), ("U školi sam.", "I'm at school.")),
              rule("If several meet, they line up as in the table. **je** always comes last.",
                   ("Šaljem ti ga.", "I'm sending it to you. (3, 4)"), ("Čekao sam te.", "I was waiting for you. (2, 4)"), ("Ana mi se smijala.", "Ana was laughing at me. (3, 5)"), ("Ana me je čekala.", "Ana was waiting for me. (4, 6)"), ec=24),
              rule("**ne** and its verb count as one word. So do **nisam, nije** and the like, and they don't belong to the little words.", ("Ne vidim te.", "I can't see you.")),
              rule("**je** drops out after se. Before je, *her* is always **ju**.", ("Ana se vratila.", "Ana came back."), ("Ivan ju je čekao.", "Ivan was waiting for her."), ec=24),
              rule("**i** and **a** don't count as the first word, but **jer** does.", ("Ivan spava, a ja ga čekam.", "Ivan is sleeping, and I'm waiting for him."), ("Jedem jer sam gladan.", "I'm eating because I'm hungry.")),
              rule("**ću, ćeš, će** and the other short future forms stand in place 2.", ("Sutra ću te čekati.", "I'll wait for you tomorrow."), ec=40),
              latin="Latin has a few words like that: *enim*, *autem* and *-que* can't stand first either. Croatian just has many more.",
              points="7: second 8: je 13: me-te biti agree 15: go-or-be 22: to-me two 23: cold 24: order 26: li past-li 27: hurt-past"),
        topic("sounds", "When letters change", "pas – psa, knjiga – u knjizi",
              rule("**An a comes and goes.** It stands before the last consonant while nothing follows, and drops out before an ending.",
                   ("pas – psa", "dog"), ("dobar – dobra", "good"), ("sastanak – na sastanku", "meeting")),
              rule("**k, g, h before -i** become **c, z, s**, in DL and in the masculine plural. In feminine nouns, h stays: u juhi.",
                   ("Rijeka – u Rijeci", "Rijeka"), ("knjiga – u knjizi", "book"), ("otok – otoci", "island"), ("trbuh – trbusi", "stomach")),
              rule("**k, g, h before -e** become **č, ž, š**, in verbs and when you call someone.", ("plakati – plače", "to cry"), ("peći – pekla – peče", "to bake"), ("čovjek – čovječe!", "man")),
              rule("**s, z before -e in verbs** become **š, ž**.", ("pisati – piše", "to write"), ("rezati – reže", "to cut")),
              rule("**o becomes e** after the soft letters č, ć, š, ž, đ, j, lj, nj, and in nouns after c too.",
                   ("svježe, našeg, lošem", "fresh, our, bad"), ("ključ – ključevi", "key")),
              rule("**l becomes o** at the end of a word. Add an ending, and the l comes back.", ("bio – bila", "was"), ("topao – topla", "warm"), ("posao – posla", "work, job")),
              rule("**d, z, ž, b, g** lose their voice before letters like k, t and s, and become **t, s, š, p, k**.", ("sladak – slatka", "sweet"), ("težak – teška", "heavy, hard")),
              rule("**ije becomes je** when a word gets longer.", ("snijeg – snjegovi", "snow"), ("dijete – djeca", "child – children"), ec="later"),
              intro=["Croatian writes what you hear. So if a sound changes, the spelling changes too. These changes come back everywhere, in nouns, adjectives and verbs."],
              latin="Think of *scribo – scripsi* (b becomes p before s) or *ager – agri* (the vowel drops out). It's the same idea, only written down more often.",
              points="5: case-base 10: neut 11: fleeting 13: agree 14: alive 15: where-i 16: whom 17: om 24: irregular 29: ovi change"),
        topic("numbers", "Numbers and their case", "jedna kava, dvije kave, pet kava",
              table(["", "The noun", "Example"], [
                  ["1, 21, 31", "one thing, any case", "jedna kava, jedan vlak"], ["2, 3, 4, 22", "G, one thing@30", "dvije kave, tri vlaka@30"], ["5 to 20, 25", "G, several things@46", "pet kava, pet vlakova@46"]]),
              table(["", "masc.", "neuter", "feminine"], [["1", "jedan@12", "jedno@12", "jedna@12"], ["2", "dva@30", "dva@30", "dvije@30"], ["3", "tri", "tri", "tri"], ["4", "četiri", "četiri", "četiri"]], title="Which numbers change", drill=True),
              rule("**jedan** is an adjective and copies its noun in every case.", ("Jednu kavu, molim.", "One coffee, please.")),
              rule("After 2, 3 and 4, the adjective rhymes with the noun: **-e** with feminine nouns, **-a** with the others.", ("dvije velike kave", "two big coffees"), ("dva mala piva", "two small beers"), ec=30),
              rule("The verb goes with *they* after 2, 3 and 4. After 5, it's for one, and neuter in the past.", ("Dva psa spavaju.", "Two dogs are sleeping."), ("Pet pasa spava.", "Five dogs are sleeping."), ec=46),
              rule("Only the last word counts: 21 is like 1, and 22 is like 2. But 11 to 14 are like 5.", ("dvadeset i jedna kava", "twenty-one coffees"), ("dvanaest kava", "twelve coffees"), ec=46),
              rule("**prvi, drugi, treći** and so on are adjectives, and so is **zadnji** (last). From five on, most numbers just add **-i**.",
                   ("prvi vlak, druga kava", "the first train, the second coffee"), ("pet – peti", "five – fifth"), ec=31),
              rule("On a date, both parts stand in **G**, without a word for *on*.", ("prvog svibnja", "on the first of May"), ec=31),
              latin="Latin declines *unus, duo* and *tres*, and then stops. In Croatian, it's the noun that changes.",
              points="9: numbers teens tens 18: another 30: two-f two-m adj-num they-num more 31: ordinals date last"),
    ]),
]

BOOK = {"groups": [{"title": title, "topics": topics} for title, topics in GROUPS]}


def write_grammar():
    path = os.path.join(ROOT, "content", "grammar", "book.json")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        json.dump(BOOK, f, ensure_ascii=False, indent=1)
        f.write("\n")

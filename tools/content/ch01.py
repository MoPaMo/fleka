"""EC 1: the letters. Words are picked so that most of them come back in the next chapters."""
from fleka import (BITE, P, Q, S, T, X, chapter, means, noun_a, noun_alive, noun_thing, phrases)

for lemma, a, g, dl in [
    ("čaša", "čašu", "čaše", "čaši"), ("šalica", "šalicu", "šalice", "šalici"), ("škola", "školu", "škole", "školi"),
    ("žena", "ženu", "žene", "ženi"), ("voda", "vodu", "vode", "vodi"), ("knjiga", "knjigu", "knjige", "knjizi"),
    ("juha", "juhu", "juhe", "juhi"), ("kuća", "kuću", "kuće", "kući"), ("cura", "curu", "cure", "curi"),
]:
    noun_a(lemma, a, g, dl)
for lemma, g, dl in [("ručak", "ručka", "ručku"), ("mlijeko", "mlijeka", "mlijeku"), ("trg", "trga", "trgu")]:
    noun_thing(lemma, g, dl)
for lemma, ag, dl in [("zec", "zeca", "zecu"), ("konj", "konja", "konju")]:
    noun_alive(lemma, ag, dl)

means("""
zec: rabbit
cura: girl
novac: money
čaša: glass
noć: night
ručak: lunch
kuća: house, home
škola: school
šalica: cup, mug
žena: woman
jež: hedgehog
vođa: leader
voda: water
knjiga: book
konj: horse
svinja: pig
ljudi: people
ljubav: love
džep: pocket
krv: blood
trg: square (in a town)
mlijeko: milk
lijepo: nice, beautifully
juha: soup
prije: before
""")
phrases("dobar dan: good day, hello")

CH = chapter(1, [
    P("cc", "c, č and ć", "c is always ts. č and ć are both ch.",
      T("Croatian is spelled the way it sounds: **one letter, one sound**. Learn a few letters and you can read every word aloud.",
        "Start with **c**. Tap the word and listen:",
        examples=["zec"], de="It's the German z: **Z**eit.",
        q=Q("How do you say the c in *zec*?", ["ts, as in cats", "k, as in cat"], "ts, as in cats", "c is always ts, never k.")),
      BITE,
      T("With a mark on top, c turns into *ch*:",
        table=[["**č**", "ch in church"], ["**ć**", "a softer ch"]], examples=["čaša", "noć"],
        de="č is tsch in deu**tsch**. ć is close to dch in Mä**dch**en.",
        q=Q("Which word has a *ch* sound in it?", ["čaša", "zec"], "čaša", "č and ć are both *ch*. The c in zec is *ts*.")),
      T("Many Croatians say č and ć the same way, so you can't always hear which one it is. But each word is spelled with one of them: **noć**, never *noč*.",
        q=Q("How do you spell *night*?", ["noć", "noč"], "noć",
            "If you mix the two up, Fleka points it out, but your answer still counts.")),
      goal="Read c, č and ć"),
    P("hooks", "š, ž and đ", "š is sh, ž is the s in pleasure, đ is the j in joke.",
      T("A little hook changes the sound of s and z:",
        table=[["s → **š**", "sh in ship"], ["z → **ž**", "s in pleasure"]], examples=["škola", "žena"],
        de="š is **sch** in Schule. ž is the **J** in Journalist.",
        q=Q("How do you write the *sh* sound?", ["š", "s", "ž"], "š", "s with a hook is sh: škola.")),
      BITE,
      T("**đ** has a stroke instead of a hook, and sounds like the j in *joke*:", examples=["vođa", "voda"],
        q=Q("Which one is a leader?", ["vođa", "voda"], "vođa", "d and đ are different letters: voda is water, vođa is a leader.")),
      goal="Read š, ž and đ"),
    P("pairs", "nj, lj and dž: two letters, one sound", "nj is ny in canyon, lj is lli in million, dž is the j in jungle.",
      T("Some sounds are written with two letters, but you say them as one:",
        table=[["**nj**", "ny in canyon"], ["**lj**", "lli in million"]], examples=["knjiga", "ljudi"],
        de="nj is the gn in Champa**gn**er.",
        q=Q("*konj* is a horse. How many sounds does its **nj** make?", ["one", "two"], "one", "nj is one sound, like the ny in canyon.")),
      BITE,
      T("**dž** is one sound too: the j in *jungle*. And **j** on its own is always the y in *yes*.", examples=["džep"],
        de="dž is the **Dsch** in Dschungel. j is simply the German j.",
        q=Q("*jež* is a hedgehog. How does it begin?", ["like yes", "like joke"], "like yes", "j is always the y in yes.")),
      goal="Read nj, lj and dž"),
    P("r-ije", "r, h and ije", "r can stand without a vowel (krv), h is always heard (juha), ije is one long sound (mlijeko).",
      T("**r** can stand between consonants, with no vowel next to it. Roll it a little:", examples=["krv", "trg"],
        q=Q("Which word has no vowel at all?", ["krv", "zec"], "krv", "Here the r does the vowel's job: krv.")),
      BITE,
      T("Two more things you'll see all the time:",
        table=[["**ije**", "one long sound: m*lyeh*-ko", "mlijeko"], ["**h**", "always heard", "juha"]],
        examples=["mlijeko", "juha"], de="h is a soft version of the ch in a**ch**.",
        q=Q("Is the h in *juha* silent?", ["No, you hear it.", "Yes, it's silent."], "No, you hear it.",
            "Croatian has no silent letters.")),
      T("Now say them aloud. The stress is mostly on the **first** syllable. Where it comes later, the word card underlines the vowel.",
        q=Q("Which part of *šalica* is the loudest?", ["ša", "li", "ca"], "ša", "Nothing is underlined, so it's the first one: **ša**lica.")),
      goal="Read r, h and ije"),
], {
    "title": "The letters",
    "paragraphs": [
        "Croatian is spelled as it sounds. Most letters sound roughly as in English; g is always hard, as in go.",
        "The letters with marks are the ones to learn. Typing them matters: voda is water, but vođa is a leader.",
        "Stress the first syllable, unless the word card underlines another vowel.",
    ],
    "table": {"head": ["Letter", "Sounds like"], "rows": [
        ["c", "ts in cats"], ["č", "ch in church"], ["ć", "a softer ch"], ["đ", "j in joke"], ["dž", "j in jungle"],
        ["j", "y in yes"], ["lj", "lli in million"], ["nj", "ny in canyon"], ["š", "sh in ship"], ["ž", "s in pleasure"]]},
    "examples": ["čaša", "džep", "noć", "jež"],
}, [
    S("zec", "rabbit", "cc", pick=("zec", ["zec", "zek", "ček"]),
      ask=[("How do you say the c?", ["ts", "k", "ch"], "ts", "c is always ts.")]),
    S("cura", "girl", "cc", pick=("cura", ["cura", "kura", "čura"])),
    S("novac", "money", "cc", pick=("novac", ["novac", "novak", "novas"])),
    S("čaša", "glass", "cc", pick=("čaša", ["čaša", "caša", "šaša"]), chip=("ča", "š", ["š", "s", "ž"]), bite=2),
    S("noć", "night", "cc", pick=("noć", ["noć", "noc", "nož"]), bite=2),
    S("ručak", "lunch", "cc", pick=("ručak", ["ručak", "rucak", "rušak"]), bite=2),
    S("kuća", "house", "cc", pick=("kuća", ["kuća", "kuca", "kuha"]), bite=2),
    S("škola", "school", "hooks", pick=("škola", ["škola", "skola", "čkola"])),
    S("šalica", "cup", "hooks", pick=("šalica", ["šalica", "salica", "žalica"])),
    S("žena", "woman", "hooks", pick=("žena", ["žena", "zena", "šena"])),
    S("jež", "hedgehog", "hooks", pick=("jež", ["jež", "ješ", "jez"])),
    S("vođa", "leader", "hooks", pick=("vođa", ["vođa", "voda", "voća"]), bite=2, mean=["water"]),
    S("voda", "water", "hooks", pick=("voda", ["voda", "vođa", "vota"]), bite=2, mean=["leader"]),
    S("knjiga", "book", "pairs", pick=("knjiga", ["knjiga", "kniga", "kljiga"])),
    S("konj", "horse", "pairs", pick=("konj", ["konj", "kon", "kolj"])),
    S("ljudi", "people", "pairs", pick=("ljudi", ["ljudi", "ludi", "njudi"])),
    S("svinja", "pig", "pairs", pick=("svinja", ["svinja", "svina", "svilja"])),
    S("džep", "pocket", "pairs", pick=("džep", ["džep", "žep", "dep"]), bite=2),
    X("ljubav", "love", "pairs", pick=("ljubav", ["ljubav", "lubav", "njubav"])),
    S("krv", "blood", "r-ije", pick=("krv", ["krv", "kerv", "kriv"])),
    S("trg", "square", "r-ije", pick=("trg", ["trg", "terg", "trog"])),
    S("mlijeko", "milk", "r-ije", pick=("mlijeko", ["mlijeko", "mljeko", "mleko"]), bite=2),
    S("juha", "soup", "r-ije", pick=("juha", ["juha", "jua", "juka"]), bite=2),
    S("lijepo", "nice", "r-ije", pick=("lijepo", ["lijepo", "ljepo", "lepo"]), bite=2),
    X("prije", "before", "r-ije", pick=("prije", ["prije", "prje", "pre"])),
    X("Dobar dan!", "Good day!", "r-ije", speak=True, wrong=["ručak", "noć"], mean=["Good night!", "Good lunch!"]),
])

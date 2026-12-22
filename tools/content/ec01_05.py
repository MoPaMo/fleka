"""EC chapters 1-5: alphabet, simple sentences, objects, negation, the accusative case."""
from fleka import (P, Q, S, T, chapter, forms, means, names, noun_a, noun_alive, noun_thing, verb)

# ------------------------------------------------------------------ word forms
for lemma, a, g, dl in [
    ("kava", "kavu", "kave", "kavi"), ("knjiga", "knjigu", "knjige", "knjizi"), ("voda", "vodu", "vode", "vodi"),
    ("juha", "juhu", "juhe", "juhi"), ("večera", "večeru", "večere", "večeri"), ("baka", "baku", "bake", "baki"),
    ("televizija", "televiziju", "televizije", "televiziji"), ("pjesma", "pjesmu", "pjesme", "pjesmi"),
    ("pizza", "pizzu", "pizze", "pizzi"), ("jabuka", "jabuku", "jabuke", "jabuci"), ("riba", "ribu", "ribe", "ribi"),
    ("mama", "mamu", "mame", "mami"), ("tata", "tatu", "tate", "tati"), ("teta", "tetu", "tete", "teti"),
    ("sestra", "sestru", "sestre", "sestri"), ("čaša", "čašu", "čaše", "čaši"),
    ("šalica", "šalicu", "šalice", "šalici"), ("Ana", "Anu", "Ane", "Ani"), ("Luka", "Luku", "Luke", "Luki"),
]:
    noun_a(lemma, a, g, dl)
for lemma, g, dl in [
    ("pivo", "piva", "pivu"), ("more", "mora", "moru"), ("vino", "vina", "vinu"), ("mlijeko", "mlijeka", "mlijeku"),
    ("auto", "auta", "autu"), ("pismo", "pisma", "pismu"), ("voće", "voća", "voću"), ("film", "filma", "filmu"),
    ("kruh", "kruha", "kruhu"), ("sok", "soka", "soku"), ("ručak", "ručka", "ručku"), ("vlak", "vlaka", "vlaku"),
]:
    noun_thing(lemma, g, dl)
for lemma, ag, dl in [
    ("brat", "brata", "bratu"), ("konj", "konja", "konju"), ("galeb", "galeba", "galebu"),
    ("Goran", "Gorana", "Goranu"), ("pas", "psa", "psu"), ("magarac", "magarca", "magarcu"),
    ("Marko", "Marka", "Marku"), ("Dario", "Darija", "Dariju"), ("Hrvoje", "Hrvoja", "Hrvoju"),
]:
    noun_alive(lemma, ag, dl)
for inf, p3, p1 in [
    ("čitati", "čita", "čitam"), ("kuhati", "kuha", "kuham"), ("spavati", "spava", "spavam"),
    ("učiti", "uči", "učim"), ("pjevati", "pjeva", "pjevam"), ("plivati", "pliva", "plivam"),
    ("voziti", "vozi", "vozim"), ("trčati", "trči", "trčim"), ("jesti", "jede", "jedem"),
    ("pisati", "piše", "pišem"), ("plesati", "pleše", "plešem"), ("plakati", "plače", "plačem"),
    ("piti", "pije", "pijem"), ("sjediti", "sjedi", "sjedim"), ("zijevati", "zijeva", "zijevam"),
    ("gledati", "gleda", "gledam"), ("čekati", "čeka", "čekam"), ("slušati", "sluša", "slušam"),
    ("tražiti", "traži", "tražim"), ("trebati", "treba", "trebam"), ("vidjeti", "vidi", "vidim"),
    ("voljeti", "voli", "volim"), ("poznavati", "poznaje", "poznajem"), ("rezati", "reže", "režem"),
    ("znati", "zna", "znam"),
]:
    verb(inf, p3, p1)
verb("imati", "ima", "imam")
verb("raditi", "radi", "radim", p2="radiš")
verb("nemati", "nema", "nemam")

means("""
dan: day
dobar: good
džep: pocket
jež: hedgehog
krv: blood
lijepo: nice, beautifully
ljudi: people
noć: night
prije: before
svinja: pig
vođa: leader
zec: rabbit
čaša: glass
šalica: cup, mug
jesti: eat
još: still (još ne: not yet)
kuhati: cook
on: he
ona: she
piti: drink
pisati: write
pjevati: sing
plakati: cry
plesati: dance
plivati: swim
sjediti: sit
spavati: sleep
trčati: run
uvijek: always (još uvijek: still)
učiti: study, learn
već: already
voziti: drive
zijevati: yawn
čitati: read
baka: grandma
gledati: watch
imati: have
jabuka: apple
juha: soup
kava: coffee
knjiga: book
mama: Mom
pizza: pizza
pjesma: song
raditi: do, work
riba: fish
sestra: sister
slušati: listen to
tata: Dad
televizija: TV
teta: aunt
tražiti: look for
trebati: need
večera: supper
voda: water
čekati: wait for
što: what
možda: maybe
ne: not
nemati: not have (ne + imati)
nikad: never
obično: usually
opet: again
ponekad: sometimes
prvi: first
put: time (prvi put: the first time); trip (sretan put: have a good trip)
rijetko: rarely
sigurno: surely
skoro: almost
stalno: all the time
svaki: every
uopće: at all (uopće ne: not at all)
više: more (više ne: not anymore)
vjerojatno: probably
često: often
auto: car
brat: brother
film: movie
galeb: seagull
koga: who (as the object)
konj: horse
kruh: bread
magarac: donkey
mlijeko: milk
more: sea (na more: to the seaside)
pismo: letter
pivo: beer
poznavati: know (a person)
pas: dog
rezati: cut
ručak: lunch
sok: juice
vidjeti: see
vino: wine
vlak: train
voljeti: love, like
voće: fruit
znati: know
""")
names("Ana", "Goran", "Ivana", "Marko", "Ivan", "Ines", "Luka", "Josip", "Ante", "Dario", "Hrvoje", "Kruno",
      "Brad", "Pitt")
forms("""
anu: Ana
ivanu: Ivana
luku: Luka
antu: Ante
krunu: Kruno
brada: Brad
pitta: Pitt
""")

# ------------------------------------------------------------------ chapter 1
CH1 = chapter(1, [
    P("cc", "Croatian is spelled as it sounds", "One letter, one sound. c = ts, č = hard ch, ć = soft ch.",
      T("Croatian spelling is wonderfully honest: **one letter, one sound**, always. Once you know the letters, you can read any word aloud.",
        "Three letters look alike but differ:",
        table=[["c", "ts, as in cats", "zec (rabbit)"], ["č", "ch, as in church", "čaša (glass)"],
               ["ć", "a softer ch", "noć (night)"]], examples=[8, 1, 5]),
      T("Many Croatians pronounce č and ć almost the same, so don't stress about the sound. But the spelling is fixed, like English *their* and *there*: learn which one a word uses.",
        q=Q("Which letter sounds like ts?", ["c", "č", "ć"], "c", "c is always ts: zec. č and ć are the two ch sounds."))),
    P("hooks", "Hooks and letter pairs", "š = sh, ž = s in pleasure, đ = j in joke; dž, lj, nj count as single letters.",
      T("A little hook changes the sound of a letter:",
        table=[["s → **š**", "sh, as in ship", "šalica (cup)"], ["z → **ž**", "s in pleasure", "jež (hedgehog)"],
               ["d → **đ**", "j in joke", "vođa (leader)"]], examples=[12, 3, 7]),
      T("Three sounds are written with two letters but count as one: **dž** (a harder đ), **lj** (like lli in million) and **nj** (like ni in onion). And **j** is always the y in *yes*.",
        table=[["dž", "džep (pocket)"], ["lj", "ljudi (people)"], ["nj", "svinja (pig)"]], examples=[2, 4],
        q=Q("How do you spell the sh sound?", ["š", "s", "ž"], "š", "s with a hook is sh: šalica."))),
], {
    "title": "Letters with hooks",
    "paragraphs": [
        "Croatian is spelled as it sounds. Most letters sound roughly as in English; g is always hard, as in go.",
        "The letters with hooks are the ones to learn. Typing them matters: čaša and časa are not the same word to a Croatian reader.",
    ],
    "table": {"head": ["Letter", "Sounds like"], "rows": [
        ["c", "ts in cats"], ["č", "ch in church"], ["ć", "a softer č"], ["đ", "j in joke"], ["dž", "a harder đ"],
        ["j", "y in yes"], ["lj", "lli in million"], ["nj", "ni in onion"], ["š", "sh in ship"], ["ž", "s in pleasure"]]},
    "example_numbers": [1, 2, 5, 3],
}, [
    S("čaša", "glass", ["cc"], pick=("čaša", ["čaša", "ćaša", "casa"]), chip=("ča", "š", ["š", "s", "ž"])),
    S("džep", "pocket", ["hooks"], pick=("džep", ["džep", "đep", "dzep"])),
    S("jež", "hedgehog", ["hooks"], pick=("jež", ["jež", "ješ", "jez"])),
    S("ljudi", "people", ["hooks"], pick=("ljudi", ["ljudi", "ludi", "jludi"])),
    S("noć", "night", ["cc"], pick=("noć", ["noć", "noč", "noc"])),
    S("svinja", "pig", ["hooks"], pick=("svinja", ["svinja", "svina", "svinia"])),
    S("vođa", "leader", ["hooks"], pick=("vođa", ["vođa", "vodža", "voda"])),
    S("zec", "rabbit", ["cc"], pick=("zec", ["zec", "zeč", "zets"])),
    S("krv", "blood", ["hooks"], pick=("krv", ["krv", "kerv", "kriv"])),
    S("lijepo", "nice", ["hooks"], pick=("lijepo", ["lijepo", "ljepo", "lepo"])),
    S("prije", "before", ["hooks"], pick=("prije", ["prije", "prie", "prje"])),
    S("šalica", "cup", ["hooks"], pick=("šalica", ["šalica", "salica", "žalica"])),
    S("Dobar dan!", "Good day!", ["hooks"], speak=True),
])

# ------------------------------------------------------------------ chapter 2
CH2 = chapter(2, [
    P("pres3", "He or she does it: drop -ti", "pres-3 = the dictionary form without -ti: čitati → čita.",
      T("Croatian verbs change their **ending** to show who does something. In the dictionary, verbs end in **-ti**: that's the *infinitive*.",
        table=[["čita**ti**", "to read"], ["spava**ti**", "to sleep"], ["uči**ti**", "to study"]]),
      T("For he, she, or a name like Ana, drop the **-ti**. Easy Croatian calls this form **pres-3**.",
        "There's no word for *is*: **čita** means both *is reading* and *reads*. He is **on**, she is **ona**, but you only need them for emphasis.",
        table=[["čitati", "→", "**čita**"], ["spavati", "→", "**spava**"], ["učiti", "→", "**uči**"]], examples=[1, 3],
        q=Q("Marko ___.", ["kuha", "kuhati", "kuham"], "kuha", "kuhati without -ti is kuha.", en="Marko is cooking."))),
    P("pres1", "I do it: add -m", "pres-1 = pres-3 + m: čita → čitam. No ja needed.",
      T("To talk about yourself, add **-m** to the he/she form. Easy Croatian calls this **pres-1**.",
        table=[["čita", "čita**m**", "I'm reading"], ["spava", "spava**m**", "I'm sleeping"], ["uči", "uči**m**", "I'm studying"]],
        examples=[11, 13]),
      T("The **-m** already says *I*, so Croatian usually leaves out **ja** (I). *Ja čitam* is fine, but sounds like *I* am the one reading.",
        q=Q("Which one means *I'm reading*?", ["Čitam.", "Čita.", "Čitati."], "Čitam.", "-m means I. Čita is he or she; čitati is the dictionary form."))),
    P("irregular", "A few verbs change more", "Learn these he/she forms: jesti → jede, pisati → piše, piti → pije, trčati → trči. For I, still add -m.",
      T("Some everyday verbs don't just drop -ti: their he/she form must be learned, like English *go → went*. The good news: for *I* you still just add **-m**.",
        table=[["jesti", "**jede**", "jedem"], ["pisati", "**piše**", "pišem"], ["piti", "**pije**", "pijem"], ["trčati", "**trči**", "trčim"]],
        examples=[5, 6]),
      T("Easy Croatian writes the he/she form in brackets: **pisati (piše)**. When you see brackets, use that form.",
        q=Q("Marko ___.", ["piše", "pisa", "pisati"], "piše", "pisati is irregular: piše.", en="Marko is writing."))),
    P("jos-vec", "Still and already: još, već", "još = still, već = already; both go right before the verb.",
      T("Two small words change the timing. Both go right **before the verb**.",
        table=[["Goran **još** plače.", "Goran is still crying."], ["Ana **već** spava.", "Ana is already asleep."]],
        examples=[20, 19]),
      T("**još uvijek** means the same as još (still), just a bit stronger.",
        q=Q("Ana ___ spava.", ["već", "još"], "već", "already is već.", en="Ana is already sleeping."))),
], {
    "title": "One word, one sentence",
    "paragraphs": [
        "Croatian present tense is one word: čita means is reading and reads.",
        "Drop -ti from the infinitive for he, she or a name (pres-3). Add -m for I (pres-1). Croatian usually leaves out ja, on and ona.",
        "Some verbs have an irregular pres-3. Learn it with the infinitive; pres-1 still just adds -m.",
    ],
    "table": {"head": ["inf", "pres-3", "pres-1"], "rows": [
        ["čitati", "čita", "čitam"], ["učiti", "uči", "učim"], ["trčati", "trči", "trčim"],
        ["jesti", "jede", "jedem"], ["pisati", "piše", "pišem"], ["piti", "pije", "pijem"]]},
    "example_numbers": [1, 11, 6, 19],
}, [
    S("Ana čita.", "Ana is reading.", ["pres3"], pick=("čita", ["čita", "čitam", "čitati"]), mean=["I'm reading."]),
    S("Marko kuha.", "Marko is cooking.", ["pres3"], chip=("kuh", "a", ["a", "am", "ati"]), mean=["I'm cooking."]),
    S("Ivana spava.", "Ivana is sleeping.", ["pres3"], pick=("spava", ["spava", "spavam", "spavati"])),
    S("Goran uči.", "Goran is studying.", ["pres3"], pick=("uči", ["uči", "učim", "učiti"])),
    S("Ana jede.", "Ana is eating.", ["irregular"], pick=("jede", ["jede", "jesti", "jedem"])),
    S("Marko piše.", "Marko is writing.", ["irregular"], pick=("piše", ["piše", "pisa", "pisati"])),
    S("Ivana pleše.", "Ivana is dancing.", ["irregular"], pick=("pleše", ["pleše", "plesa", "plesati"])),
    S("Goran plače.", "Goran is crying.", ["irregular"], pick=("plače", ["plače", "plaka", "plakati"])),
    S("Ona jede.", "She's eating.", ["irregular"], alt=["Jede."]),
    S("On plače.", "He's crying.", ["irregular"], alt=["Plače."]),
    S("Čitam.", "I'm reading.", ["pres1"], pick=("Čitam", ["Čitam", "Čita", "Čitati"])),
    S("Kuham.", "I'm cooking.", ["pres1"], chip=("Kuha", "m", ["m", "ti"])),
    S("Učim.", "I'm studying.", ["pres1"], pick=("Učim", ["Učim", "Uči", "Učam"])),
    S("Jedem.", "I'm eating.", ["pres1", "irregular"], pick=("Jedem", ["Jedem", "Jede", "Jesti"])),
    S("Pišem.", "I'm writing.", ["pres1", "irregular"], pick=("Pišem", ["Pišem", "Pisam", "Piše"])),
    S("Plešem.", "I'm dancing.", ["pres1", "irregular"], chip=("Pleš", "em", ["em", "am", "e"])),
    S("Pijem.", "I'm drinking.", ["pres1", "irregular"], pick=("Pijem", ["Pijem", "Pije", "Pim"])),
    S("Trčim.", "I'm running.", ["pres1", "irregular"], pick=("Trčim", ["Trčim", "Trčam", "Trči"])),
    S("Ana već spava.", "Ana is already sleeping.", ["jos-vec"], pick=("već", ["već", "još"]), mean=["Ana is still sleeping."]),
    S("Goran još plače.", "Goran is still crying.", ["jos-vec"], pick=("još", ["još", "već"]), mean=["Goran is already crying."]),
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

# ------------------------------------------------------------------ chapter 3
CH3 = chapter(3, [
    P("a-u", "Objects: -a becomes -u", "The object takes the A case: nouns in -a change -a → -u (knjiga → knjigu).",
      T("In *Ana is reading a book*, the book is the **object**: the thing the action happens to.",
        "Croatian marks the object by changing the end of the noun. Easy Croatian calls this form **A** (the accusative). The dictionary form is **N** (the nominative)."),
      T("Nouns ending in **-a** swap it for **-u** when they're the object:",
        table=[["N", "A (object)"], ["kava", "kav**u**"], ["knjiga", "knjig**u**"], ["voda", "vod**u**"]], examples=[1, 3]),
      T("The ending does the work, so Croatian needs no *a* or *the*: **Pijem vodu** = I'm drinking (the) water.",
        q=Q("Ana čita ___.", ["knjigu", "knjiga"], "knjigu", "The book is the object: knjiga becomes knjigu.", en="Ana is reading a book."))),
    P("no-prep", "Wait for, listen to, look for", "čekati, slušati and tražiti take A directly: čekam baku (I'm waiting for Grandma).",
      T("English needs an extra word: wait **for**, listen **to**, look **for**. Croatian doesn't: the object follows the verb directly.",
        table=[["čekati", "wait for", "čekam bak**u**"], ["slušati", "listen to", "slušam pjesm**u**"], ["tražiti", "look for", "tražim knjig**u**"]],
        examples=[8, 9]),
      T("The classic mistake is translating *for*: ~~čekam za baku~~.",
        q=Q("Ivan čeka ___.", ["baku", "za baku", "baka"], "baku", "Just the object in A: čeka baku.", en="Ivan is waiting for his grandma."))),
    P("names", "Names change too", "Names in -a change like nouns: Ana → Anu, Luka → Luku. Names like Ines stay the same.",
      T("Names follow the same rule. A name ending in **-a** becomes **-u** as the object, whether it's a woman's or a man's name. Names that don't end in -a, like **Ines**, stay as they are.",
        table=[["Ana", "An**u**"], ["Ivana", "Ivan**u**"], ["Luka", "Luk**u**"], ["Ines", "Ines"]], examples=[13, 15]),
      T("Because the ending marks the object, words can move around. In **Anu čeka Ivan**, *Anu* comes first, but Ivan is still the one waiting.",
        examples=[28],
        q=Q("Anu čeka Ivan. Who is waiting?", ["Ivan", "Ana"], "Ivan", "Anu is the object form, so Ana is being waited for. Ivan waits."))),
    P("sto", "Asking what: Što?", "Questions start with the question word: Što Ana radi? (What is Ana doing?)",
      T("To ask a question, put the question word **first** and keep the rest as it is. **Što** means *what*.",
        table=[["Ana radi.", "Ana is doing (something)."], ["**Što** Ana radi?", "What is Ana doing?"]], examples=[17]),
      T("**raditi** means *do* or *work*. To ask one person you know, use the *you* form **radiš**.",
        q=Q("What are you doing?", ["Što radiš?", "Što radi?", "Radiš što?"], "Što radiš?", "Što comes first; radiš is the you form."))),
], {
    "title": "Objects take the A case",
    "paragraphs": [
        "What you read, cook or wait for is the object. Objects take the accusative case, A for short. The dictionary form is N.",
        "Nouns in -a change -a to -u in A. That includes names: Ivan čeka Anu.",
        "Croatian has no a or the, and no preposition after čekati (wait for), slušati (listen to) or tražiti (look for).",
    ],
    "table": {"head": ["N", "A"], "rows": [["kava", "kavu"], ["knjiga", "knjigu"], ["voda", "vodu"], ["Ana", "Anu"],
                                           ["Luka", "Luku"], ["Ines", "Ines"]]},
    "example_numbers": [1, 8, 13, 19],
}, [
    S("Ana čita knjigu.", "Ana is reading a book.", ["a-u"], pick=("knjigu", ["knjiga", "knjigu", "knjige"])),
    S("Kuham juhu.", "I'm cooking soup.", ["a-u"], chip=("juh", "u", ["a", "u", "e"])),
    S("Ivan pije kavu.", "Ivan is drinking coffee.", ["a-u"], pick=("kavu", ["kava", "kavu", "kave"])),
    S("Jedem večeru.", "I'm eating supper.", ["a-u"], chip=("večer", "u", ["a", "u", "i"])),
    S("Pijem vodu.", "I'm drinking water.", ["a-u"], pick=("vodu", ["voda", "vodu", "vodi"])),
    S("Ana gleda televiziju.", "Ana is watching TV.", ["a-u"], chip=("televizij", "u", ["a", "u", "e"])),
    S("Trebam kavu.", "I need coffee.", ["a-u"], pick=("kavu", ["kava", "kavu"])),
    S("Ivan čeka baku.", "Ivan is waiting for his grandma.", ["no-prep", "a-u"], pick=("baku", ["baka", "baku"]), wrong=["za"]),
    S("Slušam pjesmu.", "I'm listening to a song.", ["no-prep", "a-u"], wrong=["na", "pjesma"]),
    S("Goran traži knjigu.", "Goran is looking for the book.", ["no-prep", "a-u"], wrong=["za", "knjiga"]),
    S("Ivan ima knjigu.", "Ivan has a book.", ["a-u"], chip=("knjig", "u", ["a", "u", "e"])),
    S("Goran jede pizzu.", "Goran is eating a pizza.", ["a-u"], chip=("pizz", "u", ["a", "u"])),
    S("Ivan čeka Anu.", "Ivan is waiting for Ana.", ["names", "no-prep"], pick=("Anu", ["Ana", "Anu"]), wrong=["za"],
      mean=["Ana is waiting for Ivan."]),
    S("Goran sluša Ivanu.", "Goran is listening to Ivana.", ["names", "no-prep"], wrong=["Ivana"],
      mean=["Ivana is listening to Goran."]),
    S("Ana traži Luku.", "Ana is looking for Luka.", ["names", "no-prep"], pick=("Luku", ["Luka", "Luku"]),
      mean=["Luka is looking for Ana."]),
    S("Ivan čeka Ines.", "Ivan is waiting for Ines.", ["names"], pick=("Ines", ["Ines", "Inesu"])),
    S("Što Ana radi?", "What is Ana doing?", ["sto"], pick=("radi", ["radi", "radiš", "radim"]), alt=["Što radi Ana?"]),
    S("Gleda televiziju.", "She's watching TV.", ["a-u"], alt=["Ona gleda televiziju."], wrong=["televizija"]),
    S("Što radiš?", "What are you doing?", ["sto"], pick=("radiš", ["radiš", "radi", "radim"]), mean=["What is she doing?"]),
    S("Čitam knjigu.", "I'm reading a book.", ["a-u"], wrong=["knjiga"]),
    S("Mama kuha večeru.", "Mom is cooking supper.", ["a-u"], pick=("večeru", ["večera", "večeru"])),
    S("Tata čita knjigu.", "Dad is reading a book.", ["a-u"], wrong=["knjiga"]),
    S("Sestra jede jabuku.", "My sister is eating an apple.", ["a-u"], pick=("jabuku", ["jabuka", "jabuku", "jabuke"]),
      alt=["Moja sestra jede jabuku."]),
    S("Ana sluša mamu.", "Ana is listening to Mom.", ["names", "no-prep"], pick=("mamu", ["mama", "mamu"]),
      mean=["Mom is listening to Ana."]),
    S("Teta kuha ribu.", "My aunt is cooking fish.", ["a-u"], chip=("rib", "u", ["a", "u", "e"]), alt=["Moja teta kuha ribu."]),
    S("Goran čeka tatu.", "Goran is waiting for his dad.", ["no-prep", "a-u"], wrong=["za", "tata"]),
    S("Ivana traži vodu.", "Ivana is looking for water.", ["no-prep", "a-u"], pick=("vodu", ["voda", "vodu"])),
    S("Anu čeka Ivan.", "Ivan is waiting for Ana.", ["names"], mean=["Ana is waiting for Ivan."], speak=False,
      why="Anu is the object (A), so Ivan is the one waiting, even though Anu comes first."),
    S("Mamu sluša Ana.", "Ana is listening to Mom.", ["names"], mean=["Mom is listening to Ana."], speak=False,
      why="Mamu is the object (A): Ana listens to Mom."),
])

# ------------------------------------------------------------------ chapter 4
CH4 = chapter(4, [
    P("ne", "Not: ne before the verb", "Put ne right before the verb: Ana ne gleda televiziju.",
      T("To say *not*, put **ne** right before the verb. Nothing else changes: Croatian has no *do* or *does*.",
        table=[["Ana gleda televiziju.", "Ana is watching TV."], ["Ana **ne** gleda televiziju.", "Ana isn't watching TV."]],
        examples=[1, 2]),
      T("**ne** sticks to its verb and never moves elsewhere. Don't use *nije* here: that word is for later.",
        q=Q("Ana ___ gleda televiziju.", ["ne", "nije"], "ne", "With an ordinary verb, not is ne, right before it.", en="Ana isn't watching TV."))),
    P("nemam", "Don't have: nemam", "ne + imati fuses into one word: nemam (I don't have), nema (doesn't have).",
      T("One verb breaks the rule: **imati** (have). With ne, it fuses into one word.",
        table=[["imam", "**nemam**", "I don't have"], ["ima", "**nema**", "doesn't have"]], examples=[3, 4]),
      T("So never ~~ne imam~~: always **nemam**.",
        q=Q("Ivan ___ šalicu.", ["nema", "ne ima"], "nema", "ne + ima fuses into nema.", en="Ivan doesn't have a mug."))),
    P("nikad", "Never still needs ne", "nikad (never) keeps ne: Nikad ne pijem kavu.",
      T("English uses one negative in *I never drink coffee*. Croatian uses two: **nikad** (never) **and ne**.",
        table=[["Nikad **ne** pijem kavu.", "I never drink coffee."], ["Marko nikad **ne** pleše.", "Marko never dances."]],
        examples=[6, 26]),
      T("Dropping the ne is the classic mistake.",
        q=Q("I never drink coffee.", ["Nikad ne pijem kavu.", "Nikad pijem kavu."], "Nikad ne pijem kavu.", "nikad always comes with ne."))),
    P("jos-vise", "Not yet, not anymore, not at all", "još ne = not yet, više ne = not anymore, uopće ne = not at all.",
      T("Three words team up with ne:",
        table=[["**još** ne", "not yet"], ["**više** ne", "not anymore"], ["**uopće** ne", "not at all"]], examples=[8, 9, 7]),
      T("Remember: još on its own means *still*. With ne it turns into *not yet*.",
        q=Q("___ ne pijem kavu.", ["Više", "Još", "Već"], "Više", "not anymore is više ne.", en="I don't drink coffee anymore."))),
    P("adverbs", "How often, how sure", "Words like često, možda, opet usually go right before the verb; svaki dan often goes last.",
      T("These words say **how often**. They usually sit right before the verb.",
        table=[["uvijek", "always"], ["često", "often"], ["obično", "usually"], ["ponekad", "sometimes"], ["rijetko", "rarely"]],
        examples=[18, 10]),
      T("Same place for **how sure** you are, and for **again**:",
        table=[["možda", "maybe"], ["vjerojatno", "probably"], ["sigurno", "surely"], ["opet", "again"]], examples=[14, 16]),
      T("**svaki dan** (every day) often goes at the end of the sentence, but before the verb is fine too.",
        q=Q("Ana ___ kuha juhu.", ["često", "rijetko", "nikad"], "često", "often is često.", en="Ana often cooks soup."))),
], {
    "title": "Saying no",
    "paragraphs": [
        "Put ne right before the verb. Nothing else changes: Ana ne gleda televiziju.",
        "imati is special: ne + imam fuses into nemam, ne + ima into nema.",
        "Unlike English, nikad (never) keeps the ne: Nikad ne pijem kavu. The same goes for još ne (not yet), više ne (not anymore) and uopće ne (not at all).",
    ],
    "table": {"head": ["English", "Croatian"], "rows": [
        ["isn't watching", "ne gleda"], ["I don't have", "nemam"], ["never", "nikad ne"], ["not yet", "još ne"],
        ["not anymore", "više ne"], ["not at all", "uopće ne"]]},
    "example_numbers": [1, 3, 6, 9],
}, [
    S("Ana ne gleda televiziju.", "Ana isn't watching TV.", ["ne"], pick=("ne", ["ne", "nije", "nema"]), wrong=["nije"],
      mean=["Ana is watching TV."]),
    S("Ne trebam kavu.", "I don't need coffee.", ["ne"], wrong=["nije"], alt=["Ja ne trebam kavu."], mean=["I need coffee."]),
    S("Nemam čašu.", "I don't have a glass.", ["nemam"], pick=("Nemam", ["Nemam", "Ne imam", "Nije"]), alt=["Ja nemam čašu."],
      mean=["I have a glass."]),
    S("Ivan nema šalicu.", "Ivan doesn't have a mug.", ["nemam"], pick=("nema", ["nema", "ne ima", "nije"])),
    S("Ana nikad ne gleda televiziju.", "Ana never watches TV.", ["nikad", "ne"], wrong=["uvijek"], mean=["Ana always watches TV."]),
    S("Nikad ne pijem kavu.", "I never drink coffee.", ["nikad", "ne"], wrong=["nije"], alt=["Ja nikad ne pijem kavu."]),
    S("Goran uopće ne spava.", "Goran isn't sleeping at all.", ["jos-vise"], pick=("uopće", ["uopće", "više", "još"])),
    S("Goran još ne spava.", "Goran isn't sleeping yet.", ["jos-vise"], pick=("još", ["još", "više", "već"]),
      mean=["Goran isn't sleeping anymore."]),
    S("Više ne pijem kavu.", "I don't drink coffee anymore.", ["jos-vise"], pick=("Više", ["Više", "Još", "Već"]),
      alt=["Ja više ne pijem kavu."], mean=["I don't drink coffee yet."]),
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

# ------------------------------------------------------------------ chapter 5
CH5 = chapter(5, [
    P("no-change", "Most nouns don't change", "Nouns in -o or -e, and things ending in a consonant, look the same in A.",
      T("Good news: the object form (A) only changes some nouns. These stay exactly the same:",
        "• nouns ending in **-o** or **-e**", "• *things* that end in a consonant",
        table=[["pivo", "pivo"], ["more", "more"], ["film", "film"], ["kruh", "kruh"]], examples=[1, 10]),
      T("So it's *Pijem pivo* (no change) but *Pijem kavu* (-a → -u).",
        q=Q("Ana gleda ___.", ["film", "filmu", "filma"], "film", "A thing ending in a consonant doesn't change.", en="Ana is watching a movie."))),
    P("add-a", "People and animals add -a", "People and animals ending in a consonant add -a in A: brat → brata.",
      T("Nouns for **people and animals** that end in a consonant are different: they add **-a** as the object.",
        table=[["brat", "brat**a**", "brother"], ["konj", "konj**a**", "horse"], ["Goran", "Goran**a**", "a name"]],
        examples=[16, 18]),
      T("Compare: *Ana gleda film* (a thing: no change) but *Ana gleda konja* (an animal: -a).",
        "Watch the pair **Ivan** (a man) and **Ivana** (a woman): Ivan → **Ivana**, but Ivana → **Ivanu**.", examples=[19, 20],
        q=Q("Josip poznaje Ivana. Who does Josip know?", ["Ivan, a man", "Ivana, a woman"], "Ivan, a man",
            "Ivana here is the object form of Ivan (+a). The woman Ivana would be Ivanu."))),
    P("case-base", "Some nouns shorten first", "Some nouns shorten before the ending: pas → psa, magarac → magarca, Marko → Marka; Ante → Antu.",
      T("Some nouns lose a little before adding -a. Easy Croatian shows the short stem in brackets, the **case-base**: pas (ps-).",
        table=[["pas (ps-)", "**psa**", "dog"], ["magarac (magarc-)", "**magarca**", "donkey"], ["Marko (Mark-)", "**Marka**", "a name"],
               ["Dario (Darij-)", "**Darija**", "a name"]], examples=[21, 23]),
      T("Men's names **Ante, Ivo, Kruno** change like nouns in -a: Ante → **Antu**, Kruno → **Krunu** (in some regions Kruna).",
        q=Q("Ana gleda ___.", ["psa", "pasa", "pas"], "psa", "pas has the case-base ps-, so: psa.", en="Ana is watching a dog."))),
    P("koga-sto", "Who? What? as objects", "Koga (who, as the object) and što (what) start the question; the answer stays in A.",
      T("To ask about the object, start with **koga** (who) for people and animals, or **što** (what) for things.",
        table=[["**Koga** Goran čeka?", "Who is Goran waiting for?"], ["**Što** Ana gleda?", "What is Ana watching?"]],
        examples=[29, 28]),
      T("A short answer keeps the object form: *Koga čekaš?* **Anu.** (not Ana). And **Ne znam** means *I don't know*.",
        q=Q("___ Goran čeka? Anu.", ["Koga", "Što"], "Koga", "The answer is a person, so the question is koga."))),
], {
    "title": "A for almost every noun",
    "paragraphs": [
        "Nouns in -a change -a → -u. Nouns in -o or -e, and things ending in a consonant, don't change at all.",
        "People and animals ending in a consonant add -a: Ana čeka Gorana. Some add it to a shorter 'case-base': pas → psa.",
        "Ask about objects with koga (who) and što (what). The answer stays in A: Koga čekaš? Anu.",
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
    S("Ana čeka Gorana.", "Ana is waiting for Goran.", ["add-a"], pick=("Gorana", ["Goran", "Gorana", "Goranu"]),
      mean=["Goran is waiting for Ana."]),
    S("Josip poznaje Ivana.", "Josip knows Ivan.", ["add-a"], pick=("Ivana", ["Ivan", "Ivana"]), mean=["Josip knows Ivana."]),
    S("Čekam Ivanu.", "I'm waiting for Ivana.", ["add-a"], pick=("Ivanu", ["Ivana", "Ivanu"]), mean=["I'm waiting for Ivan."],
      why="Ivana (a woman) → Ivanu; Ivan (a man) → Ivana"),
    S("Ana gleda psa.", "Ana is watching a dog.", ["case-base"], pick=("psa", ["pas", "pasa", "psa"])),
    S("Ana vidi magarca.", "Ana sees a donkey.", ["case-base"], pick=("magarca", ["magarac", "magaraca", "magarca"])),
    S("Ana čeka Marka.", "Ana is waiting for Marko.", ["case-base"], pick=("Marka", ["Marko", "Marka", "Marku"]),
      mean=["Marko is waiting for Ana."]),
    S("Josip ne poznaje Hrvoja.", "Josip doesn't know Hrvoje.", ["case-base"], pick=("Hrvoja", ["Hrvoje", "Hrvoja"])),
    S("Ne poznajem Darija.", "I don't know Dario.", ["case-base"], pick=("Darija", ["Dario", "Darija", "Daria"])),
    S("Čekam Antu.", "I'm waiting for Ante.", ["case-base"], pick=("Antu", ["Ante", "Antu", "Antea"]),
      why="Ante, Ivo and Kruno change like nouns in -a: Antu, Ivu, Krunu"),
    S("Ne poznajem Krunu.", "I don't know Kruno.", ["case-base"], pick=("Krunu", ["Kruno", "Krunu"]),
      why="Ante, Ivo and Kruno change like nouns in -a: Antu, Ivu, Krunu"),
    S("Što Ana gleda?", "What is Ana watching?", ["koga-sto"], pick=("Što", ["Što", "Koga"])),
    S("Koga Goran čeka?", "Who is Goran waiting for?", ["koga-sto"], pick=("Koga", ["Koga", "Što"]),
      mean=["Who is waiting for Goran?"]),
    S("Ne znam.", "I don't know.", ["koga-sto"], speak=True, why="znati (know): ne znam (I don't know)"),
    S("Što Ivan pije?", "What is Ivan drinking?", ["koga-sto"], wrong=["Koga"]),
    S("Gledam Brada Pitta.", "I'm watching Brad Pitt.", ["add-a"], why="Every word of a man's name adds -a: Brad Pitt → Brada Pitta"),
    S("Gorana čeka Ana.", "Ana is waiting for Goran.", ["add-a"], mean=["Goran is waiting for Ana."], speak=False,
      why="Gorana is the object form (A): Ana waits for Goran."),
])

CHAPTERS = [CH1, CH2, CH3, CH4, CH5]

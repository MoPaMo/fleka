"""EC chapters 6-9: destinations, verbs with se, weather, numbers and time."""
from fleka import (P, Q, S, T, chapter, forms, means, names, noun_a, noun_thing, verb)

# ------------------------------------------------------------------ word forms
for lemma, a, g, dl in [
    ("bolnica", "bolnicu", "bolnice", "bolnici"), ("škola", "školu", "škole", "školi"),
    ("Amerika", "Ameriku", "Amerike", "Americi"), ("Hrvatska", "Hrvatsku", "Hrvatske", "Hrvatskoj"),
    ("plaža", "plažu", "plaže", "plaži"), ("planina", "planinu", "planine", "planini"),
    ("Korčula", "Korčulu", "Korčule", "Korčuli"), ("majica", "majicu", "majice", "majici"),
    ("košarka", "košarku", "košarke", "košarci"), ("kiša", "kišu", "kiše", "kiši"),
    ("srijeda", "srijedu", "srijede", "srijedi"), ("subota", "subotu", "subote", "suboti"),
    ("Rijeka", "Rijeku", "Rijeke", "Rijeci"),
]:
    noun_a(lemma, a, g, dl)
for lemma, g, dl in [
    ("Zagreb", "Zagreba", "Zagrebu"), ("Split", "Splita", "Splitu"), ("kino", "kina", "kinu"),
    ("restoran", "restorana", "restoranu"), ("park", "parka", "parku"), ("trg", "trga", "trgu"),
    ("posao", "posla", "poslu"), ("koncert", "koncerta", "koncertu"), ("rođendan", "rođendana", "rođendanu"),
    ("nogomet", "nogometa", "nogometu"), ("sastanak", "sastanka", "sastanku"), ("prozor", "prozora", "prozoru"),
    ("meso", "mesa", "mesu"), ("šah", "šaha", "šahu"), ("snijeg", "snijega", "snijegu"),
    ("vikend", "vikenda", "vikendu"), ("petak", "petka", "petku"),
]:
    noun_thing(lemma, g, dl)
verb("ići", "ide", "idem", p1pl="idemo")
verb("putovati", "putuje", "putujem", p1pl="putujemo")
verb("dolaziti", "dolazi", "dolazim", p1pl="dolazimo")
verb("odlaziti", "odlazi", "odlazim", p1pl="odlazimo")
verb("prati", "pere", "perem")
verb("brijati", "brije", "brijem")
verb("oblačiti", "oblači", "oblačim")
verb("buditi", "budi", "budim")
verb("vraćati", "vraća", "vraćam", p1pl="vraćamo")
verb("zvati", "zove", "zovem")
verb("zabavljati", "zabavlja", "zabavljam")
verb("otvarati", "otvara", "otvaram")
verb("peći", "peče", "pečem")
verb("hladiti", "hladi", "hladim")
verb("igrati", "igra", "igram")
verb("padati", "pada", "padam")
verb("puhati", "puše", "pušem")

means("""
ići: go
putovati: travel
dolaziti: come, arrive
odlaziti: leave
u: to, into; at (a time)
na: to, onto
Zagreb: Zagreb (the capital)
Split: Split (a city)
Amerika: America
Hrvatska: Croatia
bolnica: hospital
škola: school
kino: cinema
restoran: restaurant
park: park
Krk: Krk (an island)
Korčula: Korčula (an island)
Hvar: Hvar (an island)
Lošinj: Lošinj (an island)
Brač: Brač (an island)
plaža: beach
trg: square
sjever: north
jug: south
planina: mountain
posao: work, job
koncert: concert
rođendan: birthday, birthday party
nogomet: football
sastanak: meeting
kamo: where to
sutra: tomorrow
danas: today
uskoro: soon
ovamo: here (to this place)
van: out
sljedeći: next
tjedan: week
se: oneself (se goes second)
prati: wash
brijati: shave
oblačiti: dress, put on
buditi: wake
vraćati: return (vraćati se: come back)
zvati: call (zvati se: be called)
zabavljati: entertain (zabavljati se: have fun)
otvarati: open
peći: roast, bake
hladiti: cool
igrati: play (igrati se: play on your own)
majica: T-shirt
prozor: window
meso: meat
šah: chess
košarka: basketball
biti: be (sam: I am, si: you are, je: is, smo: we are, ste: you are)
nije: isn't (ne + je)
hladno: cold
toplo: warm
kasno: late
rano: early
sunčano: sunny
oblačno: cloudy
vruće: hot
dosadno: boring
mračno: dark
jako: very (also: strong, for neuter words)
malo: a bit (also: small, for neuter words)
prilično: quite
stvarno: really
užasno: terribly
prevruće: too hot
padati: fall
kiša: rain
snijeg: snow
puhati: blow
vjetar: wind
ovdje: here
vani: outside
tamo: there
unutra: inside
kakvo: what kind of (Kakvo je vrijeme?)
vrijeme: weather; time
kako: how
nula: zero
jedan: one
dva: two
tri: three
četiri: four
pet: five
šest: six
sedam: seven
osam: eight
devet: nine
deset: ten
jedanaest: eleven
dvanaest: twelve
četrnaest: fourteen
petnaest: fifteen
dvadeset: twenty
trideset: thirty
četrdeset: forty
pedeset: fifty
šezdeset: sixty
i: and
brod: ship
pol: half (tri i pol: half past three)
oko: around (oko dva: around two)
točno: exactly
tek: only, not until (dobar tek: enjoy your meal)
koliko: how many, how much
sat: hour (Koliko je sati? What time is it?)
ponoć: midnight
podne: noon
srijeda: Wednesday
subota: Saturday
petak: Friday
vikend: weekend
za: for (vlak za Split: the train to Split)
kada: when
autobus: bus
Rijeka: Rijeka (a city)
Zadar: Zadar (a city)
Osijek: Osijek (a city)
""")
forms("""
je: biti
sati: sat
""")

# ------------------------------------------------------------------ chapter 6
CH6 = chapter(6, [
    P("u-dest", "Going places: u + A", "To go to a place, use u + A: idem u Zagreb, ide u bolnicu.",
      T("To say **where to**, use **u** (to, into) plus the object form **A** you already know. Nouns in -a change, things in a consonant don't.",
        table=[["Zagreb", "**u** Zagreb", "to Zagreb"], ["bolnica", "**u** bolnic**u**", "to the hospital"],
               ["škola", "**u** škol**u**", "to school"], ["Hrvatska", "**u** Hrvatsk**u**", "to Croatia"]], examples=[1, 2]),
      T("The verbs for going are a bit irregular. **ići** (go) has the forms **ide**, **idem**. Verbs in **-ovati** swap it for **-uje**: putovati → **putuje**.",
        table=[["ići", "ide", "idem", "go"], ["putovati", "putuje", "putujem", "travel"],
               ["dolaziti", "dolazi", "dolazim", "come"], ["odlaziti", "odlazi", "odlazim", "leave"]], examples=[4]),
      T("*Leave for* takes the same **u**: *Ana odlazi u Ameriku* means Ana is leaving for America.",
        q=Q("Goran ide u ___.", ["bolnicu", "bolnica"], "bolnicu", "u + A: bolnica becomes bolnicu.", en="Goran is going to the hospital."))),
    P("na-place", "Islands, beaches, mountains: na + A", "Islands, mountains, beach, square and the compass take na + A: na Krk, na plažu, na jug.",
      T("Some places take **na** instead of u: **islands**, **mountains**, and places you go *onto*, like a beach or a square.",
        table=[["Krk", "**na** Krk", "to Krk (an island)"], ["plaža", "**na** plaž**u**", "to the beach"],
               ["planina", "**na** planin**u**", "to the mountain"], ["trg", "**na** trg", "to the square"]], examples=[11, 13]),
      T("Compass directions take na too: **na sjever** (north), **na jug** (south).",
        q=Q("Ana putuje ___ Krk.", ["na", "u"], "na", "Krk is an island, so na.", en="Ana is traveling to the island of Krk."))),
    P("na-event", "Going to do something: na + A", "Activities and events take na: na kavu, na posao, na koncert, na ručak.",
      T("When you're heading to an **activity** rather than a building, use **na**: a coffee, work, a concert, a meal, a party.",
        table=[["na kav**u**", "for a coffee"], ["na posao", "to work"], ["na koncert", "to a concert"],
               ["na ručak", "to lunch"], ["na rođendan", "to a birthday party"]], examples=[18, 19]),
      T("Quick test: is it a real place? A restaurant, a cinema, a hospital: **u**. Lunch, a meeting, a football match: **na**.",
        "These are all **destinations**: where you're *going*. Where you *are* comes in a later chapter.",
        q=Q("Idem ___ kavu.", ["na", "u"], "na", "Having a coffee is an activity: na kavu.", en="I'm going for a coffee."))),
    P("we", "We: add -o", "For we, add -o to the I form: idem → idemo, putujem → putujemo.",
      T("To say **we**, take the *I* form (it ends in -m) and add **-o**. Easy Croatian calls this **pres-1pl**.",
        table=[["idem", "idem**o**", "we're going"], ["putujem", "putujem**o**", "we're traveling"], ["odlazim", "odlazim**o**", "we're leaving"]],
        examples=[26, 28]),
      T("As with *I*, you don't need the word for *we* (mi): the ending says it.",
        q=Q("___ na more.", ["Idemo", "Idem", "Ide"], "Idemo", "we: idem + o.", en="We're going to the seaside."))),
    P("kamo", "Where to? When?", "Kamo asks where to; time words like sutra, danas, uskoro often start the sentence.",
      T("**Kamo** asks *where to*. Put it first; nothing else changes. A short answer is normal: *Na posao.*",
        table=[["**Kamo** Ana ide?", "Where is Ana going?"], ["Na posao.", "To work."]], examples=[32]),
      T("Time words often start the sentence:",
        table=[["danas", "today"], ["sutra", "tomorrow"], ["uskoro", "soon"], ["sljedeći tjedan", "next week"]], examples=[33, 34]),
      T("Directions without a noun: **ovamo** (here, to this place), **van** (out).",
        q=Q("___ Ana ide? Na posao.", ["Kamo", "Što", "Koga"], "Kamo", "where to is kamo."))),
], {
    "title": "Destinations: u or na + A",
    "paragraphs": [
        "Where you're going takes u + A: u Zagreb, u bolnicu, u školu.",
        "Islands, mountains, the beach, squares and compass directions take na + A: na Krk, na plažu, na jug.",
        "Activities and events take na too: na kavu, na posao, na koncert, na ručak.",
        "For we, add -o to the I form: idem → idemo.",
    ],
    "table": {"head": ["Where to", "Croatian"], "rows": [
        ["to Zagreb", "u Zagreb"], ["to school", "u školu"], ["to Krk", "na Krk"], ["to the beach", "na plažu"],
        ["for a coffee", "na kavu"], ["to work", "na posao"]]},
    "example_numbers": [1, 11, 18, 26],
}, [
    S("Idem u Zagreb.", "I'm going to Zagreb.", ["u-dest"], pick=("Zagreb", ["Zagreb", "Zagreba"])),
    S("Goran ide u bolnicu.", "Goran is going to the hospital.", ["u-dest"], chip=("bolnic", "u", ["a", "u", "e"])),
    S("Ana odlazi u Ameriku.", "Ana is leaving for America.", ["u-dest"], pick=("Ameriku", ["Amerika", "Ameriku"])),
    S("Ivan putuje u Hrvatsku.", "Ivan is traveling to Croatia.", ["u-dest"], pick=("putuje", ["putuje", "putova", "putovati"])),
    S("Goran ide u školu.", "Goran goes to school.", ["u-dest"], pick=("školu", ["škola", "školu"])),
    S("Idem u kino.", "I'm going to the cinema.", ["u-dest"], pick=("u", ["u", "na"])),
    S("Ana dolazi u Zagreb.", "Ana is coming to Zagreb.", ["u-dest"], mean=["Ana is leaving Zagreb."]),
    S("Putujem u Split.", "I'm traveling to Split.", ["u-dest"], pick=("Putujem", ["Putujem", "Putovam", "Putuje"])),
    S("Ivana ide u restoran.", "Ivana is going to a restaurant.", ["u-dest"], pick=("u", ["u", "na"])),
    S("Idem u park.", "I'm going to the park.", ["u-dest"], wrong=["na"]),
    S("Ana putuje na Krk.", "Ana is traveling to the island of Krk.", ["na-place"], pick=("na", ["na", "u"])),
    S("Odlazim na Korčulu.", "I'm leaving for the island of Korčula.", ["na-place"], chip=("Korčul", "u", ["a", "u"])),
    S("Ivan ide na plažu.", "Ivan is going to the beach.", ["na-place"], pick=("plažu", ["plaža", "plažu"])),
    S("Goran ide na trg.", "Goran is going to the square.", ["na-place"], pick=("na", ["na", "u"])),
    S("Ana vozi na sjever.", "Ana is driving north.", ["na-place"], pick=("na", ["na", "u"]), mean=["Ana is driving south."]),
    S("Idem na planinu.", "I'm going to the mountain.", ["na-place"], wrong=["u"]),
    S("Ivana putuje na Hvar.", "Ivana is traveling to the island of Hvar.", ["na-place"], wrong=["u"]),
    S("Idem na kavu.", "I'm going for a coffee.", ["na-event"], pick=("na", ["na", "u"]), mean=["I'm drinking coffee."]),
    S("Ana ide na posao.", "Ana is going to work.", ["na-event"], pick=("posao", ["posao", "posla"])),
    S("Goran ide na koncert.", "Goran is going to a concert.", ["na-event"], wrong=["u"]),
    S("Idem na ručak.", "I'm going to lunch.", ["na-event"], pick=("na", ["na", "u"])),
    S("Ivan odlazi na pivo.", "Ivan is leaving for a beer.", ["na-event"], mean=["Ivan is drinking beer."]),
    S("Ana ide na rođendan.", "Ana is going to a birthday party.", ["na-event"], wrong=["u"]),
    S("Goran ide na nogomet.", "Goran is going to a football game.", ["na-event"], wrong=["u"]),
    S("Idem na sastanak.", "I'm going to a meeting.", ["na-event"], pick=("na", ["na", "u"])),
    S("Idemo na more.", "We're going to the seaside.", ["we", "na-event"], pick=("Idemo", ["Idemo", "Idem", "Ide"])),
    S("Putujemo na Lošinj.", "We're traveling to the island of Lošinj.", ["we", "na-place"], chip=("Putujem", "o", ["o", "a", "u"])),
    S("Odlazimo u Ameriku.", "We're leaving for America.", ["we", "u-dest"], pick=("Odlazimo", ["Odlazimo", "Odlazim", "Odlazi"])),
    S("Idemo na plažu.", "We're going to the beach.", ["we", "na-place"], wrong=["Idem"]),
    S("Putujemo na jug.", "We're traveling south.", ["we", "na-place"], mean=["I'm traveling south."]),
    S("Idemo u kino.", "We're going to the cinema.", ["we", "u-dest"], wrong=["na"]),
    S("Kamo Ana ide?", "Where is Ana going?", ["kamo"], pick=("Kamo", ["Kamo", "Što", "Koga"])),
    S("Sutra idem na sastanak.", "I'm going to a meeting tomorrow.", ["kamo", "na-event"]),
    S("Danas idemo u kino.", "We're going to the cinema today.", ["kamo", "we", "u-dest"], mean=["We're going to the cinema tomorrow."]),
    S("Ana uskoro dolazi ovamo.", "Ana is coming here soon.", ["kamo"], mean=["Ana is leaving soon."]),
    S("Goran ide van.", "Goran is going out.", ["kamo"]),
    S("Sljedeći tjedan putujemo na Brač.", "We're traveling to the island of Brač next week.", ["kamo", "we", "na-place"]),
])

# ------------------------------------------------------------------ chapter 7
CH7 = chapter(7, [
    P("se-self", "Doing it to yourself: se", "Verbs like wash, shave, wake, dress need an object; for yourself it's se: Brijem se.",
      T("Some verbs always need an object in Croatian: you wash **something**, you wake **someone** up.",
        table=[["prati (pere)", "wash"], ["brijati (brije)", "shave"], ["buditi", "wake"], ["oblačiti", "dress, put on"]],
        examples=[1, 8]),
      T("If you do it to **yourself**, the object is **se**. English just leaves it out; Croatian can't.",
        table=[["Ana pere majicu.", "Ana is washing a T-shirt."], ["Ana **se** pere.", "Ana is washing (herself)."],
               ["Brijem **se**.", "I'm shaving."]], examples=[2, 3]),
      T("**se** is the same for everyone: myself, herself, ourselves.",
        q=Q("I'm shaving.", ["Brijem se.", "Brijem."], "Brijem se.", "Shaving yourself needs se."))),
    P("second", "se goes second", "se sits in second place: Ana se pere. Ne brijem se. Danas se brijem.",
      T("**se** is picky: it wants to be the **second** thing in the sentence, whatever comes first.",
        table=[["Ana **se** pere.", "after Ana"], ["Brijem **se**.", "after the verb"], ["Danas **se** brijem.", "after danas"]],
        examples=[14, 15]),
      T("**ne** and its verb count as one block, so se follows both: *Ne brijem se.* But with something else first, ne comes after se: *Goran se ne brije.*",
        examples=[12, 13],
        q=Q("Which is right?", ["Ana se budi.", "Ana budi se.", "Se Ana budi."], "Ana se budi.", "se goes second, right after Ana."))),
    P("shift", "se changes the meaning", "With se some verbs shift: zvati se + N = be called, zabavljati se = have fun, vraćati se = come back.",
      T("With some verbs, **se** shifts the meaning:",
        table=[["zvati (zove)", "call", "**zvati se**", "be called"], ["zabavljati", "entertain", "**zabavljati se**", "have fun"],
               ["vraćati", "return", "**vraćati se**", "come back"]], examples=[21, 24]),
      T("That's how you say your name: **Zovem se Goran.** Literally *I call myself Goran*. The name stays in N.",
        examples=[18],
        q=Q("My name is Ivana.", ["Zovem se Ivana.", "Zovem Ivanu."], "Zovem se Ivana.",
            "zvati se + N. Zovem Ivanu means I'm calling Ivana."))),
    P("itself", "Things that happen by themselves", "If something happens on its own, add se: Juha se kuha. Prozor se otvara.",
      T("English uses the same verb for *Goran opens the window* and *the window opens*. Croatian adds **se** when the thing does it **by itself**.",
        table=[["Goran otvara prozor.", "Goran opens the window."], ["Prozor **se** otvara.", "The window opens."],
               ["Ana kuha juhu.", "Ana is cooking soup."], ["Juha **se** kuha.", "The soup is cooking."]], examples=[28, 27]),
      T("Rule of thumb: if the English verb has no object and the meaning shifts, Croatian needs se.",
        q=Q("The soup is cooking.", ["Juha se kuha.", "Juha kuha."], "Juha se kuha.", "The soup isn't cooking anything: se."))),
    P("igrati", "Play: igrati + game, igrati se", "igrati + A = play a game or sport; igrati se = play on your own (with toys).",
      T("**igrati** needs either a game or se:",
        table=[["Ana igra šah.", "Ana plays chess."], ["Ivan igra košark**u**.", "Ivan plays basketball."],
               ["Goran **se** igra.", "Goran is playing."]], examples=[32, 34]),
      T("Music instruments use another verb, *svirati*. That comes later.",
        q=Q("Ivan igra ___.", ["košarku", "košarka"], "košarku", "The game is the object: košarka becomes košarku.", en="Ivan plays basketball."))),
], {
    "title": "Verbs that need an object, and se",
    "paragraphs": [
        "Some verbs need an object: wash, shave, wake, dress, return. If you do it to yourself, the object is se.",
        "se goes second in the sentence: Ana se pere. Ne brijem se.",
        "With se some verbs change meaning: zvati se (be called), zabavljati se (have fun), vraćati se (come back).",
        "Things that happen by themselves take se too: Juha se kuha.",
    ],
    "table": {"head": ["Without se", "With se"], "rows": [
        ["Ana pere majicu.", "Ana se pere."], ["Ana budi Gorana.", "Ana se budi."], ["Zovem Ivana.", "Zovem se Goran."],
        ["Ana kuha juhu.", "Juha se kuha."], ["Ana igra šah.", "Goran se igra."]]},
    "example_numbers": [2, 12, 18, 27],
}, [
    S("Ana pere majicu.", "Ana is washing a T-shirt.", ["se-self"], pick=("majicu", ["majica", "majicu"]), mean=["Ana is washing herself."]),
    S("Ana se pere.", "Ana is washing herself.", ["se-self"], mean=["Ana is washing a T-shirt."]),
    S("Brijem se.", "I'm shaving.", ["se-self"], pick=("Brijem", ["Brijem", "Brije", "Brijam"])),
    S("Goran se brije.", "Goran is shaving.", ["se-self"], mean=["I'm shaving."]),
    S("Ana oblači majicu.", "Ana is putting on a T-shirt.", ["se-self"], mean=["Ana is getting dressed."]),
    S("Ana se oblači.", "Ana is getting dressed.", ["se-self"], mean=["Ana is dressing Goran."]),
    S("Ana oblači Gorana.", "Ana is dressing Goran.", ["se-self"], mean=["Goran is dressing Ana.", "Ana is getting dressed."]),
    S("Ana budi Gorana.", "Ana is waking Goran up.", ["se-self"], mean=["Goran is waking Ana up.", "Ana is waking up."]),
    S("Ana se budi.", "Ana is waking up.", ["se-self"], mean=["Ana is waking Goran up."]),
    S("Budim se.", "I'm waking up.", ["se-self"], pick=("Budim", ["Budim", "Budi", "Buditi"])),
    S("Ivan pere auto.", "Ivan is washing the car.", ["se-self"], mean=["Ivan is washing himself."]),
    S("Ne brijem se.", "I'm not shaving.", ["second", "se-self"]),
    S("Goran se ne brije.", "Goran isn't shaving.", ["second", "se-self"]),
    S("Danas se brijem.", "I'm shaving today.", ["second", "se-self"]),
    S("Ana se često pere.", "Ana washes often.", ["second", "se-self"]),
    S("Skoro nikad se ne brijem.", "I almost never shave.", ["second", "se-self"]),
    S("Ivan se ne budi.", "Ivan isn't waking up.", ["second", "se-self"], mean=["Ivan isn't waking Ana up."]),
    S("Zovem se Goran.", "My name is Goran.", ["shift"], mean=["I'm calling Goran."]),
    S("Zovem Ivana.", "I'm calling Ivan.", ["shift"], mean=["My name is Ivan."]),
    S("Ona se zove Ivana.", "Her name is Ivana.", ["shift", "second"], mean=["She's calling Ivana."]),
    S("Ana se zabavlja.", "Ana is having fun.", ["shift"], mean=["Ana is entertaining Goran."]),
    S("Ana zabavlja Gorana.", "Ana is entertaining Goran.", ["shift"], mean=["Ana is having fun."]),
    S("Ne zabavljam se.", "I'm not having fun.", ["shift", "second"]),
    S("Ana se vraća.", "Ana is coming back.", ["shift"], mean=["Ana is returning a book."]),
    S("Ana vraća knjigu.", "Ana is returning a book.", ["shift"], mean=["Ana is coming back."]),
    S("Sutra se vraćam.", "I'm coming back tomorrow.", ["shift", "second"]),
    S("Juha se kuha.", "The soup is cooking.", ["itself"], mean=["Ana is cooking soup."]),
    S("Prozor se otvara.", "The window is opening.", ["itself"], mean=["Goran is opening the window."]),
    S("Goran otvara prozor.", "Goran is opening the window.", ["itself"], mean=["The window is opening."]),
    S("Meso se peče.", "The meat is roasting.", ["itself"]),
    S("Juha se hladi.", "The soup is cooling.", ["itself"]),
    S("Ana igra šah.", "Ana plays chess.", ["igrati"], pick=("šah", ["šah", "šaha"])),
    S("Ivan igra košarku.", "Ivan plays basketball.", ["igrati"], chip=("košark", "u", ["a", "u"])),
    S("Goran se igra.", "Goran is playing.", ["igrati"], mean=["Goran plays chess."]),
    S("Igram nogomet.", "I play football.", ["igrati"], wrong=["se"]),
    S("Igram se.", "I'm playing.", ["igrati"], mean=["I play football."]),
])

# ------------------------------------------------------------------ chapter 8
CH8 = chapter(8, [
    P("je", "It's cold: hladno je", "General statements: a word like hladno + je (is), no 'it': Hladno je. Danas je hladno.",
      T("For *it's cold*, Croatian has no *it*. You only need **je** (is) and a word like **hladno** (cold).",
        table=[["hladno", "cold", "Hladno **je**."], ["toplo", "warm", "Toplo **je**."], ["kasno", "late", "Kasno **je**."]],
        examples=[1, 3]),
      T("**je** behaves like se: it goes **second**. Everything else can move around it.",
        table=[["Danas **je** hladno.", "It's cold today."], ["Hladno **je** danas.", "(the same)"]], examples=[2]),
      T("Weather words:",
        table=[["sunčano", "sunny"], ["oblačno", "cloudy"], ["vruće", "hot"], ["mračno", "dark"]], examples=[5, 6],
        q=Q("It's warm.", ["Toplo je.", "Je toplo."], "Toplo je.", "je never comes first: it goes second."))),
    P("very", "Very, a bit, too", "Intensity words go right before the word they strengthen: jako hladno, malo hladno; pre- = too: prevruće.",
      T("Put these right **before** the word they strengthen:",
        table=[["malo", "a bit"], ["jako", "very"], ["prilično", "quite"], ["stvarno", "really"], ["užasno", "terribly"]],
        examples=[12, 13]),
      T("**pre-** (too) is glued onto the word: **pre**vruće = too hot. And je still goes second: *Danas je jako hladno.*",
        examples=[14],
        q=Q("It's very cold today.", ["Danas je jako hladno.", "Danas je hladno jako."], "Danas je jako hladno.",
            "jako goes right before hladno."))),
    P("nije", "It isn't: nije", "The negative of je is nije, and it can go first: Nije hladno. Danas nije hladno.",
      T("For *isn't*, use **nije** (ne + je). Unlike je, nije can come first, and usually sits before the word it negates.",
        table=[["Hladno je.", "It's cold."], ["**Nije** hladno.", "It isn't cold."], ["Danas **nije** hladno.", "It isn't cold today."]],
        examples=[18, 19]),
      T("So ordinary verbs take **ne** (ne gleda), but je becomes **nije**.",
        q=Q("It isn't cold.", ["Nije hladno.", "Ne je hladno."], "Nije hladno.", "ne + je becomes nije."))),
    P("rain", "Rain falls, wind blows", "It's raining = Pada kiša (rain falls); Pada snijeg; Puše vjetar.",
      T("In Croatian the rain **falls**: padati (fall) + kiša (rain). The verb usually comes first.",
        table=[["Pada kiša.", "It's raining."], ["Pada snijeg.", "It's snowing."], ["Puše vjetar.", "The wind is blowing."]],
        examples=[23, 25]),
      T("puhati (**puše**) is irregular. When it's clear what's falling, the verb alone will do: *Jako pada.* It's pouring.",
        q=Q("It's snowing.", ["Pada snijeg.", "Pada kiša.", "Puše vjetar."], "Pada snijeg.", "Snow falls: Pada snijeg."))),
    P("where", "Here, outside; what's it like?", "Place words like ovdje, vani, tamo often start the sentence: Vani je oblačno. Ask: Kakvo je vrijeme?",
      T("Say where with **ovdje** (here), **vani** (outside), **tamo** (there), **unutra** (inside). They often come first, with je right after.",
        table=[["**Ovdje** je toplo.", "It's warm here."], ["**Vani** je oblačno.", "It's cloudy outside."]], examples=[30, 31]),
      T("Ask about the weather with **Kakvo je vrijeme?** A one-word answer is perfectly normal: *Hladno.* And **Kako je?** asks how things are in general.",
        examples=[33],
        q=Q("It's cloudy outside.", ["Vani je oblačno.", "Vani oblačno je."], "Vani je oblačno.", "je goes second, right after vani."))),
], {
    "title": "It's cold: general statements",
    "paragraphs": [
        "No 'it' in Croatian: Hladno je (it's cold). je goes second: Danas je hladno.",
        "Intensity words go before: jako hladno, malo toplo; pre- means too: prevruće.",
        "The negative is nije, and it can come first: Nije hladno.",
        "Rain falls and wind blows: Pada kiša. Puše vjetar.",
    ],
    "table": {"head": ["English", "Croatian"], "rows": [
        ["It's cold.", "Hladno je."], ["It's very cold today.", "Danas je jako hladno."], ["It isn't cold.", "Nije hladno."],
        ["It's raining.", "Pada kiša."], ["What's the weather like?", "Kakvo je vrijeme?"]]},
    "example_numbers": [1, 12, 18, 23],
}, [
    S("Hladno je.", "It's cold.", ["je"], mean=["It's warm.", "It isn't cold."]),
    S("Danas je hladno.", "It's cold today.", ["je"], alt=["Hladno je danas."]),
    S("Toplo je.", "It's warm.", ["je"], pick=("Toplo", ["Toplo", "Hladno"])),
    S("Kasno je.", "It's late.", ["je"], mean=["It's early."]),
    S("Sunčano je.", "It's sunny.", ["je"], mean=["It's cloudy."]),
    S("Danas je oblačno.", "It's cloudy today.", ["je"], alt=["Oblačno je danas."], mean=["It's sunny today."]),
    S("Vruće je.", "It's hot.", ["je"]),
    S("Rano je.", "It's early.", ["je"], mean=["It's late."]),
    S("Dosadno je.", "It's boring.", ["je"]),
    S("Mračno je.", "It's dark.", ["je"]),
    S("Lijepo je.", "It's nice.", ["je"]),
    S("Danas je jako hladno.", "It's very cold today.", ["very", "je"], pick=("jako", ["jako", "malo"]),
      alt=["Jako je hladno danas."], mean=["It's a bit cold today."]),
    S("Malo je hladno.", "It's a bit cold.", ["very", "je"], mean=["It's very cold."]),
    S("Prevruće je.", "It's too hot.", ["very", "je"], pick=("Prevruće", ["Prevruće", "Vruće"])),
    S("Užasno je dosadno.", "It's terribly boring.", ["very", "je"]),
    S("Stvarno je kasno.", "It's really late.", ["very", "je"]),
    S("Prilično je toplo.", "It's quite warm.", ["very", "je"]),
    S("Nije hladno.", "It isn't cold.", ["nije"], pick=("Nije", ["Nije", "Ne je"]), mean=["It's cold."]),
    S("Danas nije hladno.", "It isn't cold today.", ["nije"], mean=["It's cold today."]),
    S("Uopće nije hladno.", "It isn't cold at all.", ["nije"]),
    S("Nije kasno.", "It isn't late.", ["nije"]),
    S("Danas nije toplo.", "It isn't warm today.", ["nije"]),
    S("Pada kiša.", "It's raining.", ["rain"], mean=["It's snowing.", "The wind is blowing."]),
    S("Pada snijeg.", "It's snowing.", ["rain"], mean=["It's raining."]),
    S("Puše vjetar.", "The wind is blowing.", ["rain"], mean=["It's raining."]),
    S("Jako pada.", "It's pouring.", ["rain", "very"]),
    S("Često puše vjetar.", "The wind often blows.", ["rain"]),
    S("Malo pada.", "It's drizzling.", ["rain", "very"]),
    S("Ovdje pada kiša.", "It's raining here.", ["where", "rain"]),
    S("Ovdje je toplo.", "It's warm here.", ["where", "je"], mean=["It's cold here."]),
    S("Vani je oblačno.", "It's cloudy outside.", ["where", "je"], mean=["It's sunny outside."]),
    S("Tamo je dosadno.", "It's boring there.", ["where", "je"]),
    S("Kakvo je vrijeme?", "What's the weather like?", ["where"], pick=("Kakvo", ["Kakvo", "Kako"])),
    S("Kako je?", "How is it?", ["where"]),
    S("Unutra je toplo.", "It's warm inside.", ["where", "je"], mean=["It's warm outside."]),
])

# ------------------------------------------------------------------ chapter 9
CH9 = chapter(9, [
    P("numbers", "Numbers 0 to 19", "0-10: nula, jedan, dva, tri, četiri, pet, šest, sedam, osam, devet, deset; 11-19 end in -naest.",
      T("Numbers 0 to 10:",
        table=[["0", "nula"], ["1", "jedan"], ["2", "dva"], ["3", "tri"], ["4", "četiri"], ["5", "pet"],
               ["6", "šest"], ["7", "sedam"], ["8", "osam"], ["9", "devet"], ["10", "deset"]], examples=[1, 5]),
      T("11 to 19 are the units plus **-naest** (in speech often just -nest). A few get squeezed: jedan + naest → jedanaest, četiri → **četr**naest, šest → **šes**naest.",
        table=[["11", "jeda**naest**"], ["12", "dva**naest**"], ["14", "četr**naest**"], ["15", "pet**naest**"], ["16", "šes**naest**"]], examples=[11, 12],
        q=Q("Which is 15?", ["petnaest", "pedeset", "pet"], "petnaest", "pet + naest. pedeset is 50."))),
    P("tens", "Tens, and 35", "Tens end in -deset: dvadeset, trideset, četrdeset, pedeset; 35 = trideset i pet.",
      T("Tens end in **-deset**:",
        table=[["20", "dva**deset**"], ["30", "tri**deset**"], ["40", "četr**deset**"], ["50", "pe**deset**"], ["60", "šez**deset**"]],
        examples=[14, 16]),
      T("In between, join with **i** (and): 35 is **trideset i pet**. In speech it's often run together: tridesetpet.",
        examples=[15],
        q=Q("Which is 25?", ["dvadeset i pet", "pet i dvadeset"], "dvadeset i pet", "tens first, then i, then the units."))),
    P("at", "At what time: u + the hour", "At a time = u + number: u tri, u tri i dvadeset, u tri i pol; oko = around, točno = exactly.",
      T("To say **at** a time, use **u** plus the hour. Add minutes with **i**.",
        table=[["**u** tri", "at three"], ["**u** tri i dvadeset", "at 3:20"], ["**u** tri i pol", "at half past three"]],
        examples=[19, 21]),
      T("Fine-tune it:",
        table=[["**oko** dva", "around two"], ["**točno** u tri", "at exactly three"], ["**već** u dva", "as early as two"],
               ["**tek** u osam", "not until eight"]], examples=[22, 24],
        q=Q("The train arrives around two.", ["Vlak dolazi oko dva.", "Vlak dolazi u oko dva."], "Vlak dolazi oko dva.",
            "oko takes the place of u."))),
    P("time", "What time is it?", "Koliko je sati? Short answers are normal: Tri. Skoro pet. Noon is podne, midnight ponoć.",
      T("Ask **Koliko je sati?** (literally *how many hours is it?*). Answer with just the time: *Tri.* *Skoro pet.*",
        table=[["Koliko je sati?", "What time is it?"], ["Skoro pet.", "Almost five."]], examples=[27, 28]),
      T("Noon is **podne**, midnight **ponoć**. je still goes second: **Skoro je ponoć.** **Već je podne.**",
        examples=[29, 30],
        q=Q("It's almost midnight.", ["Skoro je ponoć.", "Skoro ponoć je."], "Skoro je ponoć.", "je goes second."))),
    P("days", "Days of the week", "On a day = u + A: u srijedu, u subotu, u petak; at the weekend = za vikend. Kada = when.",
      T("Days of the week are ordinary nouns, written in lowercase:",
        table=[["ponedjeljak", "Monday"], ["utorak", "Tuesday"], ["srijeda", "Wednesday"], ["četvrtak", "Thursday"],
               ["petak", "Friday"], ["subota", "Saturday"], ["nedjelja", "Sunday"]], examples=[33]),
      T("**On** a day is **u + A**: days in -a change to -u, the others don't. The weekend is **za vikend**. Ask *when* with **kada**.",
        table=[["u srijed**u**", "on Wednesday"], ["u subot**u**", "on Saturday"], ["u petak", "on Friday"], ["za vikend", "at the weekend"]],
        examples=[34, 36],
        q=Q("Ana odlazi u ___.", ["subotu", "subota"], "subotu", "u + A: subota becomes subotu.", en="Ana is leaving on Saturday."))),
    P("za", "The train to Split: za + A", "A train or bus to a place = vlak/autobus za + A: vlak za Rijeku.",
      T("For a train or bus **to** somewhere, put **za** plus A right after the vehicle.",
        table=[["vlak **za** Rijek**u**", "the train to Rijeka"], ["autobus **za** Split", "the bus to Split"]], examples=[39, 40]),
      T("Put it together: *Vlak za Rijeku odlazi u pet.* The train to Rijeka leaves at five.",
        q=Q("The bus to Split leaves at seven.", ["Autobus za Split odlazi u sedam.", "Autobus u Split odlazi u sedam."],
            "Autobus za Split odlazi u sedam.", "vehicle + za + A."))),
], {
    "title": "Numbers and time",
    "paragraphs": [
        "0-10: nula, jedan, dva, tri, četiri, pet, šest, sedam, osam, devet, deset. 11-19 add -naest; tens end in -deset.",
        "At a time: u + number (u tri, u tri i dvadeset). Around: oko dva. Exactly: točno u tri.",
        "Koliko je sati? Short answers are normal: Tri.",
        "On a day: u srijedu, u petak. The train to Split: vlak za Split.",
    ],
    "table": {"head": ["English", "Croatian"], "rows": [
        ["at three", "u tri"], ["at 3:20", "u tri i dvadeset"], ["around two", "oko dva"], ["What time is it?", "Koliko je sati?"],
        ["on Saturday", "u subotu"], ["the train to Rijeka", "vlak za Rijeku"]]},
    "example_numbers": [19, 27, 34, 39],
}, [
    S("jedan", "one", ["numbers"], pick=("jedan", ["jedan", "jedna", "jedno"])),
    S("dva", "two", ["numbers"]),
    S("tri", "three", ["numbers"]),
    S("četiri", "four", ["numbers"], pick=("četiri", ["četiri", "četire", "četir"])),
    S("pet", "five", ["numbers"], mean=["fifteen", "fifty"]),
    S("šest", "six", ["numbers"]),
    S("sedam", "seven", ["numbers"]),
    S("osam", "eight", ["numbers"]),
    S("devet", "nine", ["numbers"]),
    S("deset", "ten", ["numbers"]),
    S("dvanaest", "twelve", ["numbers"], mean=["twenty", "two"]),
    S("petnaest", "fifteen", ["numbers"], mean=["fifty", "five"]),
    S("četrnaest", "fourteen", ["numbers"], pick=("četrnaest", ["četrnaest", "četirinaest", "četrinaest"])),
    S("dvadeset", "twenty", ["tens"], mean=["twelve", "two"]),
    S("trideset i pet", "thirty-five", ["tens"], mean=["fifty-three"]),
    S("pedeset", "fifty", ["tens"], mean=["fifteen", "five"]),
    S("četrdeset i dva", "forty-two", ["tens"]),
    S("šezdeset", "sixty", ["tens"]),
    S("Vlak dolazi u tri.", "The train arrives at three.", ["at"], pick=("u", ["u", "na"])),
    S("Vlak dolazi u tri i dvadeset.", "The train arrives at 3:20.", ["at", "tens"]),
    S("Brod dolazi u tri i pol.", "The ship arrives at half past three.", ["at"], mean=["The ship arrives at three."]),
    S("Vlak dolazi oko dva.", "The train arrives around two.", ["at"], mean=["The train arrives at exactly two."]),
    S("Vlak dolazi točno u tri.", "The train arrives at exactly three.", ["at"], mean=["The train arrives around three."]),
    S("Vlak dolazi tek u osam.", "The train doesn't arrive until eight.", ["at"], mean=["The train arrives as early as eight."]),
    S("Vlak dolazi već u dva.", "The train arrives as early as two.", ["at"], mean=["The train doesn't arrive until two."]),
    S("Ana se vraća u četiri.", "Ana is coming back at four.", ["at"]),
    S("Koliko je sati?", "What time is it?", ["time"], pick=("Koliko", ["Koliko", "Kako"])),
    S("Skoro pet.", "Almost five.", ["time"]),
    S("Skoro je ponoć.", "It's almost midnight.", ["time"], mean=["It's already midnight."]),
    S("Već je podne.", "It's already noon.", ["time"], mean=["It's only noon.", "It's almost noon."]),
    S("Tek je podne.", "It's only noon.", ["time"], mean=["It's already noon."]),
    S("Točno je podne.", "It's exactly noon.", ["time"]),
    S("Danas je srijeda.", "Today is Wednesday.", ["days"], mean=["Today is Saturday."]),
    S("Ana odlazi u subotu.", "Ana is leaving on Saturday.", ["days"], pick=("subotu", ["subota", "subotu"])),
    S("U srijedu se vraćamo u Zagreb.", "We're going back to Zagreb on Wednesday.", ["days"]),
    S("Idemo na Brač za vikend.", "We're going to Brač at the weekend.", ["days"]),
    S("Kada Ana odlazi u Split?", "When is Ana leaving for Split?", ["days"], pick=("Kada", ["Kada", "Kamo"])),
    S("U petak idem na koncert.", "I'm going to a concert on Friday.", ["days"]),
    S("Vlak za Rijeku odlazi u pet.", "The train to Rijeka leaves at five.", ["za", "at"], pick=("za", ["za", "u", "na"])),
    S("Autobus za Split odlazi u sedam.", "The bus to Split leaves at seven.", ["za", "at"]),
    S("Autobus za Zadar odlazi u jedan.", "The bus to Zadar leaves at one.", ["za", "at"]),
    S("Kada dolazi vlak za Osijek?", "When does the train to Osijek arrive?", ["za", "days"]),
])

CHAPTERS = [CH6, CH7, CH8, CH9]

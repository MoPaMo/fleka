"""EC chapters 10-14 (unit 2, first half): gender, colours and adjectives, simple conversations,
pronouns and biti, my and adjectives in A.

Sentences are written first so teaching cards can point at them by their Croatian text.
"""
from fleka import LEX, P, Q, S, T, adj, chapter, forms, means, names, noun_a, noun_alive, noun_thing, verb


def numbered(sentences):
    """Sentence numbers by Croatian text, for teaching-card examples."""
    index = {s["hr"]: i for i, s in enumerate(sentences, 1)}

    def n(*texts):
        return [index[t] for t in texts]
    return n


# ------------------------------------------------------------------ word forms
for lemma, a, g, dl in [
    ("kuća", "kuću", "kuće", "kući"), ("soba", "sobu", "sobe", "sobi"), ("salata", "salatu", "salate", "salati"),
    ("trava", "travu", "trave", "travi"), ("mačka", "mačku", "mačke", "mački"), ("kosa", "kosu", "kose", "kosi"),
    ("torta", "tortu", "torte", "torti"), ("karta", "kartu", "karte", "karti"),
    ("studentica", "studenticu", "studentice", "studentici"),
    ("profesorica", "profesoricu", "profesorice", "profesorici"), ("žena", "ženu", "žene", "ženi"),
    ("cura", "curu", "cure", "curi"), ("majica", "majicu", "majice", "majici"),
]:
    noun_a(lemma, a, g, dl)
for lemma, g, dl in [
    ("stol", "stola", "stolu"), ("most", "mosta", "mostu"), ("hotel", "hotela", "hotelu"), ("hrast", "hrasta", "hrastu"),
    ("stan", "stana", "stanu"), ("jezero", "jezera", "jezeru"), ("selo", "sela", "selu"), ("sunce", "sunca", "suncu"),
    ("nebo", "neba", "nebu"), ("jutro", "jutra", "jutru"), ("mlijeko", "mlijeka", "mlijeku"),
    ("obitelj", "obitelji", "obitelji"), ("večer", "večeri", "večeri"), ("riječ", "riječi", "riječi"),
    ("ljubav", "ljubavi", "ljubavi"), ("film", "filma", "filmu"), ("vino", "vina", "vinu"), ("pivo", "piva", "pivu"),
]:
    noun_thing(lemma, g, dl)
for lemma, ag, dl in [
    ("student", "studenta", "studentu"), ("glumac", "glumca", "glumcu"), ("prijatelj", "prijatelja", "prijatelju"),
    ("dečko", "dečka", "dečku"), ("Damir", "Damira", "Damiru"), ("zec", "zeca", "zecu"),
]:
    noun_alive(lemma, ag, dl)

for word in ["velik", "nov", "poznat", "zdrav", "visok", "svjež", "slan", "dubok", "star", "skup", "jeftin", "dalek",
             "spor", "dug", "gotov", "slijep", "preskup", "crven", "plav", "zelen", "žut", "smeđ", "bijel", "siv",
             "narančast", "loš", "crn", "tamnoplav", "svjetlozelen", "brz", "lijep"]:
    adj(word)
adj("mali", skip=("malo",))
adj("jak", skip=("jako",))
adj("pun", skip=("puno",))
for word, stem in [("dobar", "dobr"), ("hladan", "hladn"), ("topao", "topl"), ("sladak", "slatk"), ("težak", "tešk"),
                   ("prazan", "prazn"), ("umoran", "umorn"), ("gladan", "gladn"), ("žedan", "žedn"),
                   ("sretan", "sretn"), ("tužan", "tužn"), ("kratak", "kratk"), ("odličan", "odličn")]:
    adj(word, stem)
LEX["moj"] = [["moj", "masc"], ["moja", "fem"], ["moje", "neut"], ["moju", "fem A"],
              ["mog", "A, male person or animal"], ["mojeg", "A, male person or animal"]]
LEX["jedan"] = [["jedan", "masc"], ["jedna", "fem"], ["jedno", "neut"], ["jednu", "fem A"]]
LEX["ja"] = [["ja", "N"], ["me", "A"]]
LEX["ti"] = [["ti", "N"], ["te", "A"]]
LEX["mi"] = [["mi", "N"], ["nas", "A"]]
LEX["vi"] = [["vi", "N"], ["vas", "A"]]
LEX["on"] = [["on", "N"], ["ga", "A"]]
LEX["ona"] = [["ona", "N"], ["ju", "A"]]
LEX["biti"] = [["biti", "inf"], ["sam", "pres-1"], ["si", "pres-2"], ["je", "pres-3"], ["smo", "pres-1pl"],
               ["ste", "pres-2pl"]]
LEX["nisam"] = [["nisam", "pres-1"], ["nisi", "pres-2"], ["nije", "pres-3"], ["nismo", "pres-1pl"],
                ["niste", "pres-2pl"]]

verb("rasti", "raste", "rastem")
verb("čekati", "čeka", "čekam", p1pl="čekamo", p2="čekaš", p2pl="čekate")
verb("ići", "ide", "idem", p1pl="idemo", p2="ideš", p2pl="idete")
verb("piti", "pije", "pijem", p1pl="pijemo", p2="piješ", p2pl="pijete")
verb("raditi", "radi", "radim", p1pl="radimo", p2="radiš", p2pl="radite")
verb("izgledati", "izgleda", "izgledam", p2="izgledaš", p2pl="izgledate")
verb("zvati", "zove", "zovem", p1pl="zovemo", p2="zoveš", p2pl="zovete")
verb("vidjeti", "vidi", "vidim", p1pl="vidimo", p2="vidiš", p2pl="vidite")
verb("poznavati", "poznaje", "poznajem", p1pl="poznajemo", p2="poznaješ", p2pl="poznajete")
verb("voljeti", "voli", "volim", p1pl="volimo", p2="voliš", p2pl="volite")
verb("moliti", "moli", "molim")
names("Damir")

means("""
kuća: house
soba: room
velik: big
nov: new
mali: small, little
poznat: well-known
zdrav: healthy
visok: tall, high
jak: strong
salata: salad, lettuce
svjež: fresh
slan: salty
hladan: cold
dubok: deep
jezero: lake
selo: village
star: old
topao: warm
skup: expensive
jeftin: cheap
dalek: far
stol: table
spor: slow
most: bridge
dug: long
hotel: hotel
pun: full
gotov: ready, done
hrast: oak
obitelj: family
večer: evening
riječ: word
ljubav: love
slijep: blind
rasti: grow
dosta: quite, enough
strašno: terribly
preskup: too expensive
otvoreno: open (on a sign)
zatvoreno: closed (on a sign)
crven: red
plav: blue; blond (hair)
zelen: green
trava: grass
žut: yellow
smeđ: brown
bijel: white
siv: grey
nebo: sky
sunce: sun
narančast: orange
loš: bad
mačka: cat
crn: black (crno vino: red wine)
tamnoplav: dark blue
svjetlozelen: light green
kosa: hair
torta: cake
sladak: sweet
težak: heavy, hard
prazan: empty
umoran: tired
gladan: hungry
žedan: thirsty
sretan: happy (sretan put: have a good trip)
tužan: sad
kratak: short
brz: fast
odličan: excellent (odlično: great, excellently)
lijep: nice, beautiful
puno: a lot (also: full, for neuter words)
kao: like, as
dobar: good (dobro: well, fine)
jutro: morning
laku: (laku noć: good night)
bok: hi, bye
do: until (do viđenja: goodbye)
viđenja: (do viđenja: goodbye)
izgledati: look, seem
hvala: thanks
a: and (to switch topic)
ja: I
ti: you (one friend)
vi: you (polite, or several people)
moliti: ask (molim: please)
karta: ticket; map
izvoliti: here you are (izvoli: to a friend, izvolite: polite)
drago: glad (drago mi je: nice to meet you)
mi: we (drago mi je: nice to meet you)
došli: come (dobro došli: welcome)
te: you (object form of ti; molim te: please)
vas: you (object form of vi; molim Vas: please)
me: me (object form of ja)
nas: us (object form of mi)
ga: him; it (for masculine and neuter words)
ju: her; it (for feminine words); also je
student: student
studentica: student (a woman)
profesorica: teacher (a woman)
glumac: actor
nisam: am not (ni + sam); also nisi, nije, nismo, niste
moj: my, mine
žena: woman; wife
cura: girl; girlfriend (casual)
dečko: boy; boyfriend (casual)
stan: apartment
prijatelj: friend
""")
forms("""
sam si smo ste: biti
izvoli izvolite: izvoliti
me: me
te: te
nas: nas
vas: vas
ga: ga
ju: ju
mi: mi
nisi nismo niste: nisam
""")

# ------------------------------------------------------------------ chapter 10: gender
S10 = [
    S("Riba je velika.", "The fish is big.", ["fem"], pick=("velika", ["velika", "velik", "veliko"])),
    S("Kuća je nova.", "The house is new.", ["fem"], pick=("nova", ["nova", "nov", "novo"])),
    S("Soba je mala.", "The room is small.", ["fem"], pick=("mala", ["mala", "mali", "malo"])),
    S("Knjiga je poznata.", "The book is well-known.", ["fem"], chip=("poznat", "a", ["a", "o", "u"])),
    S("Plaža je jako lijepa.", "The beach is very nice.", ["fem", "very"]),
    S("Ana je zdrava.", "Ana is healthy.", ["fem"], pick=("zdrava", ["zdrava", "zdrav", "zdravo"]), mean=["Dad is healthy."]),
    S("Zdrava je.", "She's healthy.", ["fem"], mean=["He's healthy."]),
    S("Visoka je.", "She's tall.", ["fem"], mean=["He's tall."]),
    S("Kava je jaka.", "The coffee is strong.", ["fem"], pick=("jaka", ["jaka", "jak"])),
    S("Salata je svježa.", "The salad is fresh.", ["fem"], pick=("svježa", ["svježa", "svjež", "svježe"])),
    S("Pizza je slana.", "The pizza is salty.", ["fem"]),
    S("Pivo je hladno.", "The beer is cold.", ["neut"], pick=("hladno", ["hladno", "hladan", "hladna"])),
    S("Jezero je duboko.", "The lake is deep.", ["neut"], pick=("duboko", ["duboko", "dubok", "duboka"])),
    S("Selo je staro.", "The village is old.", ["neut"], pick=("staro", ["staro", "star", "stara"])),
    S("More je toplo.", "The sea is warm.", ["neut"], mean=["The sea is cold."]),
    S("Mlijeko je svježe.", "The milk is fresh.", ["neut"], pick=("svježe", ["svježe", "svježo", "svjež"])),
    S("Vino je skupo.", "The wine is expensive.", ["neut"], chip=("skup", "o", ["o", "a", "u"]), mean=["The wine is cheap."]),
    S("Pivo je jeftino.", "The beer is cheap.", ["neut"], mean=["The beer is expensive."]),
    S("Selo je daleko.", "The village is far away.", ["neut"]),
    S("Otvoreno.", "Open (on a sign).", ["neut"], mean=["Closed (on a sign)."]),
    S("Zatvoreno.", "Closed (on a sign).", ["neut"], mean=["Open (on a sign)."]),
    S("Stol je velik.", "The table is big.", ["masc"], pick=("velik", ["velik", "velika", "veliko"])),
    S("Vlak je spor.", "The train is slow.", ["masc"], pick=("spor", ["spor", "spora", "sporo"])),
    S("Most je dug.", "The bridge is long.", ["masc"], pick=("dug", ["dug", "duga", "dugo"])),
    S("Hotel je pun.", "The hotel is full.", ["masc"], pick=("pun", ["pun", "puna", "puno"])),
    S("Restoran nije skup.", "The restaurant isn't expensive.", ["masc"], pick=("skup", ["skup", "skupa", "skupo"])),
    S("Ručak je gotov.", "Lunch is ready.", ["masc"], pick=("gotov", ["gotov", "gotova", "gotovo"])),
    S("Visok je.", "He's tall.", ["masc"], mean=["She's tall."]),
    S("Tata je zdrav.", "Dad is healthy.", ["masc"], pick=("zdrav", ["zdrav", "zdrava"])),
    S("Auto je nov.", "The car is new.", ["masc"], pick=("nov", ["nov", "nova", "novo"])),
    S("Hrast je star.", "The oak is old.", ["masc"]),
    S("Noć je duga.", "The night is long.", ["i-nouns"], pick=("duga", ["duga", "dug", "dugo"])),
    S("Obitelj je velika.", "The family is big.", ["i-nouns"], pick=("velika", ["velika", "velik", "veliko"])),
    S("Večer je topla.", "The evening is warm.", ["i-nouns"], pick=("topla", ["topla", "topao", "toplo"])),
    S("Riječ je duga.", "The word is long.", ["i-nouns"]),
    S("Ljubav je slijepa.", "Love is blind.", ["i-nouns"], pick=("slijepa", ["slijepa", "slijep", "slijepo"])),
    S("Velika riba jede kruh.", "The big fish is eating bread.", ["before"], pick=("Velika", ["Velika", "Veliki", "Veliko"])),
    S("Stari hrast još raste.", "The old oak is still growing.", ["before"], pick=("Stari", ["Stari", "Stara", "Staro"]),
      alt=["Star hrast još raste."]),
    S("Vozim novi auto.", "I'm driving a new car.", ["before"], pick=("novi", ["novi", "nova", "novo"]), alt=["Vozim nov auto."]),
    S("Pijem hladno pivo.", "I'm drinking a cold beer.", ["before"], pick=("hladno", ["hladno", "hladni", "hladna"])),
    S("Mali brat spava.", "The little brother is sleeping.", ["before"], pick=("Mali", ["Mali", "Mala", "Malo"])),
    S("Nova kuća je velika.", "The new house is big.", ["before"]),
    S("Riba je jako velika.", "The fish is very big.", ["very"]),
    S("Jezero je dosta duboko.", "The lake is quite deep.", ["very"], mean=["The lake is very deep."]),
    S("Vlak je strašno spor.", "The train is terribly slow.", ["very"], mean=["The train is very fast."]),
    S("Restoran nije preskup.", "The restaurant isn't too expensive.", ["very"], mean=["The restaurant is too expensive."]),
    S("Kava je stvarno jaka.", "The coffee is really strong.", ["very"]),
    S("Vino je preskupo.", "The wine is too expensive.", ["very"], pick=("preskupo", ["preskupo", "preskup", "preskupa"])),
]
n = numbered(S10)
CH10 = chapter(10, [
    P("fem", "Feminine: -a nouns, -a adjectives", "Nouns in -a are feminine, and so is the adjective after je: Riba je velika. Kuća je nova.",
      T("Every Croatian noun has a **gender**: feminine, masculine or neuter. Usually the ending gives it away.",
        "Nouns ending in **-a** are **feminine**:",
        table=[["riba", "fish"], ["kuća", "house"], ["soba", "room"], ["knjiga", "book"]]),
      T("Describing words (**adjectives**) copy the gender of their noun. With a feminine noun the adjective ends in **-a** too.",
        table=[["velik", "big"], ["Riba je velik**a**.", "The fish is big."], ["nov", "new"], ["Kuća je nov**a**.", "The house is new."]],
        examples=n("Riba je velika.", "Kuća je nova.")),
      T("You can drop *she*: the ending already says it. **Zdrava je.** = She's healthy.",
        examples=n("Zdrava je.", "Visoka je."),
        q=Q("Soba je ___.", ["velika", "velik", "veliko"], "velika", "soba ends in -a, so it's feminine: velika.",
            en="The room is big."))),
    P("neut", "Neuter: -o nouns, -o adjectives", "Nouns in -o and -e are neuter, and the adjective ends in -o: Pivo je hladno. After č, ć, š, ž, đ, j it's -e: svježe.",
      T("Nouns ending in **-o** or **-e** are **neuter** (neither he nor she):",
        table=[["pivo", "beer"], ["jezero", "lake"], ["selo", "village"], ["more", "sea"]]),
      T("A neuter adjective ends in **-o**. After **č, ć, š, ž, đ** or **j** it ends in **-e** instead.",
        table=[["Pivo je hladn**o**.", "The beer is cold."], ["Jezero je dubok**o**.", "The lake is deep."],
               ["Mlijeko je svjež**e**.", "The milk is fresh."]],
        examples=n("Pivo je hladno.", "Mlijeko je svježe.")),
      T("You'll see lone neuter adjectives on signs: **Otvoreno** (open), **Zatvoreno** (closed).",
        q=Q("Jezero je ___.", ["duboko", "dubok", "duboka"], "duboko", "jezero ends in -o: neuter, so duboko.",
            en="The lake is deep."))),
    P("masc", "Masculine: no ending", "Nouns ending in a consonant are masculine; after je the adjective has no ending: Stol je velik. tata and auto are masculine too.",
      T("Nouns ending in a **consonant** are **masculine**. After je, the adjective stays in its bare dictionary form, with **no ending**.",
        table=[["Stol je velik.", "The table is big."], ["Vlak je spor.", "The train is slow."], ["Most je dug.", "The bridge is long."]],
        examples=n("Stol je velik.", "Vlak je spor.")),
      T("Drop *he* the same way: **Visok je.** = He's tall. **Visoka je.** = She's tall. Only the ending tells you who.",
        examples=n("Visok je.")),
      T("A few nouns break the pattern. **tata** (Dad) and **Luka** end in -a but are men, so they're masculine. **auto** (car) is masculine too.",
        examples=n("Tata je zdrav.", "Auto je nov."),
        q=Q("Tata je ___.", ["zdrav", "zdrava"], "zdrav", "tata is a man, so masculine: zdrav.", en="Dad is healthy."))),
    P("i-nouns", "Feminine nouns without -a", "A few feminine nouns end in a consonant: noć, ljubav, obitelj, večer, riječ, sol. Their adjective still ends in -a: Noć je duga.",
      T("A small group of **feminine** nouns ends in a consonant. There aren't many, so learn them as you meet them:",
        table=[["noć", "night"], ["ljubav", "love"], ["obitelj", "family"], ["večer", "evening"], ["riječ", "word"], ["sol", "salt"]]),
      T("They behave like any feminine noun: the adjective ends in **-a**.",
        table=[["Noć je dug**a**.", "The night is long."], ["Obitelj je velik**a**.", "The family is big."]],
        examples=n("Noć je duga.", "Ljubav je slijepa."),
        q=Q("Noć je ___.", ["duga", "dug", "dugo"], "duga", "noć is one of the feminine nouns without -a: duga.",
            en="The night is long."))),
    P("before", "Before the noun: masculine adds -i", "An adjective before its noun agrees too, and masculine adds -i: veliki stol, nova kuća, hladno pivo.",
      T("An adjective can also go **before** its noun, as in English. It still copies the gender:",
        table=[["velik**a** riba", "a big fish"], ["hladn**o** pivo", "a cold beer"], ["nov**i** auto", "a new car"]],
        examples=n("Velika riba jede kruh.", "Pijem hladno pivo.")),
      T("Masculine adds **-i** before a noun: the oak *is* old is **Hrast je star**, but *the old oak* is **stari hrast**. Some adjectives always have the -i, like **mali**.",
        examples=n("Stari hrast još raste.", "Mali brat spava."),
        q=Q("___ hrast još raste.", ["Stari", "Star", "Stara"], "Stari", "Before a masculine noun: -i.",
            en="The old oak is still growing."))),
    P("very", "Very, quite, too", "jako, dosta, stvarno, strašno go right before the adjective and never change; pre- glued on means too: preskup.",
      T("**jako** (very), **dosta** (quite), **stvarno** (really) and **strašno** (terribly) go right **before** the adjective and **never change**.",
        table=[["Riba je **jako** velika.", "The fish is very big."], ["Jezero je **dosta** duboko.", "The lake is quite deep."],
               ["Vlak je **strašno** spor.", "The train is terribly slow."]],
        examples=n("Riba je jako velika.", "Vlak je strašno spor.")),
      T("*Too* is glued onto the adjective as **pre-**: skup → **pre**skup (too expensive).",
        examples=n("Restoran nije preskup."),
        q=Q("The wine is too expensive.", ["Vino je preskupo.", "Vino je jako skupo."], "Vino je preskupo.",
            "too = pre- glued onto the adjective."))),
], {
    "title": "Gender: every noun is masculine, feminine or neuter",
    "paragraphs": [
        "Nouns in -a are feminine, nouns in -o or -e neuter, nouns ending in a consonant masculine.",
        "Exceptions: tata, Luka and auto are masculine; noć, ljubav, obitelj, večer, riječ and sol are feminine.",
        "Adjectives copy the gender: Riba je velika. Pivo je hladno. Stol je velik. Before a noun, masculine adds -i: veliki stol.",
        "jako, dosta, stvarno and strašno go before the adjective; pre- means too: preskup.",
    ],
    "table": {"head": ["", "feminine", "neuter", "masculine"], "rows": [
        ["noun", "riba", "pivo", "stol"], ["X is big", "velika", "veliko", "velik"],
        ["big X", "velika riba", "veliko pivo", "veliki stol"]]},
    "example_numbers": n("Riba je velika.", "Pivo je hladno.", "Stol je velik.", "Velika riba jede kruh."),
}, S10)

# ------------------------------------------------------------------ chapter 11: colours, more adjectives, adverbs
S11 = [
    S("Jabuka je crvena.", "The apple is red.", ["colors"], pick=("crvena", ["crvena", "crven", "crveno"])),
    S("More je plavo.", "The sea is blue.", ["colors"], pick=("plavo", ["plavo", "plava", "plav"])),
    S("Trava je zelena.", "The grass is green.", ["colors"], mean=["The grass is yellow."]),
    S("Sunce je žuto.", "The sun is yellow.", ["colors"], pick=("žuto", ["žuto", "žut", "žuta"])),
    S("Pas je smeđ.", "The dog is brown.", ["colors"], pick=("smeđ", ["smeđ", "smeđa", "smeđe"])),
    S("Mlijeko je bijelo.", "The milk is white.", ["colors"], pick=("bijelo", ["bijelo", "bijel", "bijela"])),
    S("Nebo je sivo.", "The sky is grey.", ["colors"], mean=["The sky is blue."]),
    S("Majica je narančasta.", "The T-shirt is orange.", ["colors"], chip=("narančast", "a", ["a", "o", "u"])),
    S("Pivo je loše.", "The beer is bad.", ["colors"], pick=("loše", ["loše", "lošo", "loš"])),
    S("Mačka je crna.", "The cat is black.", ["colors"], pick=("crna", ["crna", "crn", "crno"])),
    S("Majica je tamnoplava.", "The T-shirt is dark blue.", ["shades"], mean=["The T-shirt is light blue."]),
    S("Soba je svjetlozelena.", "The room is light green.", ["shades"], mean=["The room is dark green."]),
    S("Kosa je plava.", "The hair is blond.", ["shades"], mean=["The hair is blue."]),
    S("Pijem crno vino.", "I'm drinking red wine.", ["shades"], mean=["I'm drinking white wine.", "I'm drinking black coffee."]),
    S("Ivan pije bijelo vino.", "Ivan is drinking white wine.", ["shades"], mean=["Ivan is drinking red wine.", "I'm drinking white wine."]),
    S("Kava je dobra.", "The coffee is good.", ["fleeting"], pick=("dobra", ["dobra", "dobar", "dobara"])),
    S("Juha je topla.", "The soup is warm.", ["fleeting"], pick=("topla", ["topla", "topao", "topala"])),
    S("Torta je slatka.", "The cake is sweet.", ["fleeting"], pick=("slatka", ["slatka", "sladka", "sladak"])),
    S("Knjiga je teška.", "The book is heavy.", ["fleeting"], pick=("teška", ["teška", "težka", "težak"])),
    S("Čaša je prazna.", "The glass is empty.", ["fleeting"], pick=("prazna", ["prazna", "prazana", "prazan"]),
      mean=["The glass is full."]),
    S("Ana je umorna.", "Ana is tired.", ["fleeting"], pick=("umorna", ["umorna", "umoran", "umorana"])),
    S("Pas je gladan.", "The dog is hungry.", ["fleeting"], pick=("gladan", ["gladan", "gladna", "gladno"]),
      mean=["The dog is thirsty."]),
    S("Mačka je žedna.", "The cat is thirsty.", ["fleeting"], mean=["The cat is hungry."]),
    S("Goran je sretan.", "Goran is happy.", ["fleeting"], mean=["Goran is sad."]),
    S("Ivana je tužna.", "Ivana is sad.", ["fleeting"], mean=["Ivana is happy."]),
    S("Film je kratak.", "The film is short.", ["fleeting"], pick=("kratak", ["kratak", "kratka", "kratko"])),
    S("Ivan vozi sporo.", "Ivan drives slowly.", ["how"], pick=("sporo", ["sporo", "spor", "spora"])),
    S("Ana trči brzo.", "Ana runs fast.", ["how"], pick=("brzo", ["brzo", "brz", "brza"]), mean=["Ana runs slowly.", "Ana swims fast."]),
    S("Goran kuha odlično.", "Goran cooks really well.", ["how"], mean=["Goran cooks badly."]),
    S("Ana pjeva lijepo.", "Ana sings beautifully.", ["how"]),
    S("Ivan puno radi.", "Ivan works a lot.", ["how"], mean=["Ivan works a little."]),
    S("Malo spavam.", "I sleep a little.", ["how"], mean=["I sleep a lot."]),
    S("Pas loše vidi.", "The dog doesn't see well.", ["how"], mean=["The dog sees well.", "The dog doesn't eat well."]),
    S("Ana pliva kao riba.", "Ana swims like a fish.", ["kao"], pick=("kao", ["kao", "kako"])),
    S("Goran jede kao svinja.", "Goran eats like a pig.", ["kao"]),
    S("Jabuka je crvena kao krv.", "The apple is as red as blood.", ["kao", "colors"]),
    S("Ivan je jak kao konj.", "Ivan is as strong as a horse.", ["kao"], pick=("jak", ["jak", "jaka", "jako"])),
]
n = numbered(S11)
CH11 = chapter(11, [
    P("colors", "Colours are adjectives", "Colours agree like any adjective: crven, crvena, crveno. After č, ć, š, ž, đ, j the neuter ends in -e: smeđe, loše.",
      T("Colours are adjectives, so they copy the gender of their noun:",
        table=[["crven", "red"], ["plav", "blue"], ["zelen", "green"], ["žut", "yellow"],
               ["bijel", "white"], ["crn", "black"], ["siv", "grey"], ["smeđ", "brown"]]),
      T("Same endings as before: Jabuka je crven**a**. More je plav**o**. Pas je smeđ.",
        examples=n("Jabuka je crvena.", "More je plavo.", "Pas je smeđ.")),
      T("Remember the soft letters: after **č, ć, š, ž, đ, j** the neuter ends in **-e**: smeđ → smeđ**e**, loš (bad) → loš**e**.",
        examples=n("Pivo je loše."),
        q=Q("Nebo je ___.", ["plavo", "plava", "plav"], "plavo", "nebo is neuter (-o): plavo.", en="The sky is blue."))),
    P("shades", "Dark, light, and two odd ones", "tamno- and svjetlo- glue onto a colour: tamnoplav, svjetlozelen. plava kosa is blond hair; crno vino is red wine.",
      T("**Dark** and **light** glue onto the colour as one word: **tamno**plav (dark blue), **svjetlo**zelen (light green).",
        "Two colours together: the first stays in -o, with a hyphen: crveno-bijela majica (a red and white T-shirt).",
        examples=n("Majica je tamnoplava.", "Soba je svjetlozelena.")),
      T("Two fixed phrases trip English speakers up: **plava kosa** is *blond* hair, and **crno vino** (black wine) is *red* wine.",
        examples=n("Kosa je plava.", "Pijem crno vino."),
        q=Q("I'm drinking red wine.", ["Pijem crno vino.", "Pijem crveno vino."], "Pijem crno vino.",
            "Red wine is crno vino in Croatian."))),
    P("fleeting", "dobar → dobra: the a that disappears", "Many adjectives lose their last a when an ending comes: dobar → dobra, umoran → umorna. A few change more: topao → topla, sladak → slatka.",
      T("Many adjectives end in **-ar**, **-an** or **-ak**. That **a** drops out as soon as an ending is added:",
        table=[["dobar", "dobr**a**", "dobr**o**", "good"], ["umoran", "umorn**a**", "umorn**o**", "tired"],
               ["gladan", "gladn**a**", "gladn**o**", "hungry"], ["kratak", "kratk**a**", "kratk**o**", "short"]],
        examples=n("Kava je dobra.", "Ana je umorna.")),
      T("A few change a little more, because the letters next to each other change too:",
        table=[["topao", "topl**a**", "warm"], ["sladak", "slatk**a**", "sweet"], ["težak", "tešk**a**", "heavy, hard"]],
        examples=n("Juha je topla.", "Torta je slatka.")),
      T("The dictionary form is the masculine one, so a man (or a dog) is **gladan**, a woman **gladna**.",
        examples=n("Pas je gladan."),
        q=Q("Kava je ___.", ["dobra", "dobara", "dobar"], "dobra", "dobar loses its a: dobra.", en="The coffee is good."))),
    P("how", "How: the -o form", "The neuter form also says how something is done: sporo, brzo, dobro, loše. jako = very, malo = a little, puno = a lot.",
      T("To say **how** someone does something, use the **neuter** form of the adjective. It never changes:",
        table=[["spor", "**sporo**", "slowly"], ["brz", "**brzo**", "fast"], ["dobar", "**dobro**", "well"],
               ["loš", "**loše**", "badly"], ["odličan", "**odlično**", "really well"]],
        examples=n("Ivan vozi sporo.", "Ana trči brzo.")),
      T("Three change their meaning: **jak** (strong) → **jako** (very), **mali** (small) → **malo** (a little), **pun** (full) → **puno** (a lot).",
        examples=n("Ivan puno radi.", "Malo spavam."),
        q=Q("Ivan vozi ___.", ["sporo", "spor", "spora"], "sporo", "How he drives: the -o form, sporo.",
            en="Ivan drives slowly."))),
    P("kao", "Like a fish: kao", "kao means like or as: Ana pliva kao riba. Crvena kao krv.",
      T("**kao** compares: Ana pliva **kao** riba (Ana swims like a fish). In speech it's often just **ko**.",
        "Careful: **kako** means *how*. One letter apart, different words.",
        examples=n("Ana pliva kao riba.", "Jabuka je crvena kao krv."),
        q=Q("Ana pliva ___ riba.", ["kao", "kako"], "kao", "like = kao; kako means how.", en="Ana swims like a fish."))),
], {
    "title": "Colours, more adjectives, and how",
    "paragraphs": [
        "Colours are adjectives: crven, crvena, crveno. After č, ć, š, ž, đ, j the neuter ends in -e: smeđe, loše.",
        "tamno- and svjetlo- glue on: tamnoplav. plava kosa is blond hair, crno vino is red wine.",
        "Many adjectives drop an a: dobar → dobra, umoran → umorna. topao → topla, sladak → slatka, težak → teška.",
        "The neuter form says how: sporo, brzo, dobro, loše. jako = very, malo = a little, puno = a lot. kao = like.",
    ],
    "table": {"head": ["Dictionary form", "Feminine", "Neuter / how"], "rows": [
        ["crven", "crvena", "crveno"], ["smeđ", "smeđa", "smeđe"], ["dobar", "dobra", "dobro"],
        ["umoran", "umorna", "umorno"], ["topao", "topla", "toplo"], ["spor", "spora", "sporo"]]},
    "example_numbers": n("Jabuka je crvena.", "Pijem crno vino.", "Kava je dobra.", "Ivan vozi sporo."),
}, S11)

# ------------------------------------------------------------------ chapter 12: simple conversations
S12 = [
    S("Dobro jutro!", "Good morning!", ["greet"], pick=("Dobro", ["Dobro", "Dobar", "Dobra"]), mean=["Good evening!", "Good night!"]),
    S("Dobar dan!", "Hello! (during the day)", ["greet"], pick=("Dobar", ["Dobar", "Dobra", "Dobro"]), mean=["Good evening!", "Goodbye!"]),
    S("Dobra večer!", "Good evening!", ["greet"], pick=("Dobra", ["Dobra", "Dobar", "Dobro"]), mean=["Good morning!", "Good night!"]),
    S("Laku noć!", "Good night!", ["greet"], mean=["Good evening!", "Good morning!"]),
    S("Bok, Ana!", "Hi, Ana!", ["greet"], mean=["Thanks, Ana!", "Good night, Ana!"]),
    S("Do viđenja!", "Goodbye!", ["greet"], mean=["See you tomorrow!", "Good night!"]),
    S("Vidimo se sutra!", "See you tomorrow!", ["greet"], mean=["See you today!", "Goodbye!"]),
    S("Dobar tek!", "Enjoy your meal!", ["greet"], mean=["Good day!", "Have a good trip!"]),
    S("Sretan put!", "Have a good trip!", ["greet"], mean=["Enjoy your meal!", "Good night!"]),
    S("Čekaš vlak.", "You're waiting for the train. (to a friend)", ["ti-vi"], pick=("Čekaš", ["Čekaš", "Čekate", "Čeka"])),
    S("Čekate vlak.", "You're waiting for the train. (polite)", ["ti-vi"], pick=("Čekate", ["Čekate", "Čekaš", "Čekamo"])),
    S("Kamo ideš?", "Where are you going? (to a friend)", ["ti-vi"], pick=("ideš", ["ideš", "idete", "ide"])),
    S("Kamo idete?", "Where are you going? (to several people)", ["ti-vi"], mean=["Where are you going? (to a friend)", "Where are we going?"]),
    S("Što radiš?", "What are you doing? (to a friend)", ["ti-vi"], mean=["What are you doing? (polite)", "What is he doing?"]),
    S("Što pijete?", "What are you drinking? (polite)", ["ti-vi"], chip=("pije", "te", ["te", "š", "mo"]),
      mean=["What are you drinking? (to a friend)", "What are you eating? (polite)"]),
    S("Voliš kavu.", "You like coffee. (to a friend)", ["ti-vi"], mean=["I like coffee.", "You like coffee. (polite)"]),
    S("Izgledaš odlično.", "You look great. (to a friend)", ["ti-vi"], pick=("Izgledaš", ["Izgledaš", "Izgledate", "Izgleda"]),
      mean=["You look tired. (to a friend)", "You look great. (polite)"]),
    S("Izgledate umorno.", "You look tired. (polite)", ["ti-vi"], mean=["You look great. (polite)", "You look tired. (to a friend)"]),
    S("Kako si?", "How are you? (to a friend)", ["kako"], pick=("si", ["si", "ste", "je"]),
      mean=["How are you? (polite)", "Where are you going? (to a friend)"]),
    S("Kako ste?", "How are you? (polite)", ["kako"], pick=("ste", ["ste", "si", "je"])),
    S("Dobro, hvala.", "Fine, thanks.", ["kako"], mean=["Goodbye, thanks.", "Good evening."]),
    S("A kako si ti?", "And how are you? (to a friend)", ["kako"], mean=["And how are you? (polite)", "And where are you going?"]),
    S("Kako je Ana?", "How is Ana?", ["kako"], mean=["Where is Ana?", "How are you, Ana?"]),
    S("Dobro je.", "She's fine.", ["kako"], mean=["I'm fine.", "She's tired."]),
    S("Kako se zoveš?", "What's your name? (to a friend)", ["kako"], pick=("zoveš", ["zoveš", "zovete", "zove"])),
    S("Kako se zovete?", "What's your name? (polite)", ["kako"], pick=("zovete", ["zovete", "zoveš", "zovem"])),
    S("Zovem se Ivana.", "My name is Ivana.", ["kako"], mean=["I'm calling Ivana."]),
    S("Ne znam.", "I don't know.", ["kako"], mean=["I know.", "I don't want to."]),
    S("Jednu kavu, molim Vas.", "A coffee, please. (polite)", ["please"], pick=("Jednu", ["Jednu", "Jedna", "Jedan"])),
    S("Čašu vode, molim te.", "A glass of water, please. (to a friend)", ["please"], pick=("Čašu", ["Čašu", "Čaša"]),
      mean=["A glass of milk, please. (to a friend)", "A glass of water, please. (polite)"]),
    S("Kartu za Split, molim Vas.", "A ticket to Split, please. (polite)", ["please"], chip=("Kart", "u", ["u", "a"])),
    S("Izvolite.", "Here you are. (polite)", ["please"], mean=["Thank you. (polite)", "Here you are. (to a friend)"]),
    S("Izvoli.", "Here you are. (to a friend)", ["please"], mean=["Thanks!", "Here you are. (polite)"]),
    S("Hvala lijepo!", "Thank you very much!", ["please"], mean=["Very nice!", "Here you are!"]),
    S("Drago mi je.", "Nice to meet you.", ["please"], mean=["Enjoy your meal.", "See you."]),
    S("Dobro došli u Hrvatsku!", "Welcome to Croatia!", ["please"], pick=("Hrvatsku", ["Hrvatsku", "Hrvatska"]),
      mean=["Goodbye, Croatia!", "Welcome to Zagreb!"]),
]
n = numbered(S12)
CH12 = chapter(12, [
    P("greet", "Hello and goodbye", "dobro jutro, dobar dan, dobra večer, laku noć; bok among friends; do viđenja to leave politely; vidimo se = see you.",
      T("Greetings change through the day:",
        table=[["Dobro jutro!", "Good morning!"], ["Dobar dan!", "Hello! (during the day)"], ["Dobra večer!", "Good evening!"],
               ["Laku noć!", "Good night!"]],
        examples=n("Dobro jutro!", "Dobar dan!", "Dobra večer!")),
      T("Look at the adjective: **dobro** jutro, **dobar** dan, **dobra** večer. It's dobar agreeing with jutro (neuter), dan (masculine) and večer (feminine, one of the nouns without -a).",
        examples=n("Dobra večer!")),
      T("Among friends: **Bok!** (hi, bye). Leaving politely: **Do viđenja!** (also written doviđenja). **Vidimo se!** = See you! Before eating: **Dobar tek!** To a traveller: **Sretan put!**",
        examples=n("Bok, Ana!", "Do viđenja!", "Dobar tek!"),
        q=Q("___ večer!", ["Dobra", "Dobar", "Dobro"], "Dobra", "večer is feminine: dobra večer."))),
    P("ti-vi", "You: ti and vi", "To one friend, ti: the verb ends in -š (čekaš). To several people, or politely, vi: -te (čekate). biti: si, ste.",
      T("Croatian has two words for *you*: **ti** for one friend or family member, **vi** for several people, and politely for anyone you don't know well.",
        "Polite **Vi** is often written with a capital V."),
      T("The verb shows which one: swap the **-m** of the *I* form for **-š** (ti) or **-te** (vi).",
        table=[["čekam", "I wait"], ["čeka**š**", "you wait (a friend)"], ["čeka**te**", "you wait (polite, several)"],
               ["idem → ide**š**, ide**te**", "you go"]],
        examples=n("Čekaš vlak.", "Čekate vlak.")),
      T("The pronouns ti and vi are usually dropped, as with ja: the ending already says it.",
        examples=n("Kamo ideš?", "Izgledaš odlično."),
        q=Q("You're waiting for the train. (polite)", ["Čekate vlak.", "Čekaš vlak."], "Čekate vlak.",
            "Polite you is vi: čeka + te."))),
    P("kako", "How are you? What's your name?", "Kako si? (a friend) / Kako ste? (polite). About someone else: Kako je Ana? Names: Kako se zoveš? / Kako se zovete?",
      T("With biti, *you are* is **si** (ti) or **ste** (vi):",
        table=[["Kako **si**?", "How are you? (a friend)"], ["Kako **ste**?", "How are you? (polite)"],
               ["Dobro, hvala.", "Fine, thanks."], ["A kako si **ti**?", "And how are you?"]],
        examples=n("Kako si?", "Kako ste?")),
      T("When you turn the question back, you need the pronoun: **A kako si ti?** About someone else: **Kako je Ana?** (the name stays as it is). Answer: **Dobro je.**",
        examples=n("A kako si ti?", "Kako je Ana?")),
      T("Names use zvati se from chapter 7: **Kako se zoveš?** (a friend), **Kako se zovete?** (polite). Answer: **Zovem se** Ivana.",
        examples=n("Kako se zoveš?", "Zovem se Ivana."),
        q=Q("How are you? (polite)", ["Kako ste?", "Kako si?"], "Kako ste?", "Polite you: ste."))),
    P("please", "Please, thanks, welcome", "molim te / molim Vas = please, with what you want in A; izvoli / izvolite = here you are; hvala lijepo; drago mi je; dobro došli.",
      T("**Molim te** (a friend) and **molim Vas** (polite) mean *please*. What you ask for is the object, so it's in A: **jednu kavu**, **kartu**.",
        table=[["Jedn**u** kav**u**, molim Vas.", "A coffee, please."], ["Kart**u** za Split, molim Vas.", "A ticket to Split, please."]],
        examples=n("Jednu kavu, molim Vas.", "Kartu za Split, molim Vas.")),
      T("Handing something over: **Izvoli** (a friend), **Izvolite** (polite). In a shop, Izvolite also means *how can I help?*",
        "Thanks: **Hvala!** **Hvala lijepo!** or **Hvala lijepa!** (thank you very much).",
        examples=n("Izvolite.", "Hvala lijepo!")),
      T("Meeting someone: **Drago mi je.** (nice to meet you). Welcoming: **Dobro došli u Hrvatsku!** It's u + A, like any destination.",
        examples=n("Drago mi je.", "Dobro došli u Hrvatsku!"),
        q=Q("___ kavu, molim Vas.", ["Jednu", "Jedna", "Jedan"], "Jednu", "It's what you ask for, so A: jednu kavu.",
            en="A coffee, please."))),
], {
    "title": "Simple conversations",
    "paragraphs": [
        "Dobro jutro, dobar dan, dobra večer, laku noć. Bok among friends, do viđenja to leave politely.",
        "ti for one friend (verb -š, biti si); vi for several people or politely (verb -te, biti ste).",
        "Kako si? / Kako ste? Dobro, hvala. A kako si ti? Kako se zoveš? Zovem se Ivana.",
        "Molim te / molim Vas = please, with A: jednu kavu. Izvoli / izvolite = here you are. Drago mi je.",
    ],
    "table": {"head": ["", "to a friend (ti)", "polite or several (vi)"], "rows": [
        ["you wait", "čekaš", "čekate"], ["you go", "ideš", "idete"], ["you are", "si", "ste"],
        ["please", "molim te", "molim Vas"], ["here you are", "izvoli", "izvolite"]]},
    "example_numbers": n("Dobra večer!", "Čekaš vlak.", "Kako ste?", "Jednu kavu, molim Vas."),
}, S12)

# ------------------------------------------------------------------ chapter 13: pronouns, biti
S13 = [
    S("Ana me čeka.", "Ana is waiting for me.", ["me-te"], mean=["I'm waiting for Ana.", "Ana is waiting for us."]),
    S("Volim te.", "I love you. (to a friend)", ["me-te"], pick=("te", ["te", "me", "vas"])),
    S("Ivan nas čeka.", "Ivan is waiting for us.", ["me-te"], pick=("nas", ["nas", "vas", "me"]),
      mean=["We're waiting for Ivan.", "Ivan is waiting for you."]),
    S("Ana vas čeka.", "Ana is waiting for you. (several people)", ["me-te"], mean=["Ana is waiting for us.", "You're waiting for Ana."]),
    S("Goran me ne poznaje.", "Goran doesn't know me.", ["me-te"], mean=["I don't know Goran.", "Goran knows me."]),
    S("Tata nas vozi na posao.", "Dad drives us to work.", ["me-te"], mean=["We drive Dad to work."]),
    S("Mama te traži.", "Mom is looking for you. (to a friend)", ["me-te"], mean=["You're looking for Mom.", "Mom is looking for me."]),
    S("Ne vidim te.", "I can't see you. (to a friend)", ["me-te"], mean=["You can't see me.", "I can see you."]),
    S("Volim ga.", "I love him.", ["ga-ju"], mean=["I love her.", "He loves me."]),
    S("Volim ju.", "I love her.", ["ga-ju"], alt=["Volim je."], mean=["I love him.", "She loves me."]),
    S("Čitam ju.", "I'm reading it. (the book)", ["ga-ju"], pick=("ju", ["ju", "ga"]), alt=["Čitam je."]),
    S("Vozim ga.", "I'm driving it. (the car)", ["ga-ju"], pick=("ga", ["ga", "ju"])),
    S("Pijem ga.", "I'm drinking it. (the beer)", ["ga-ju"], pick=("ga", ["ga", "ju"])),
    S("Ona ga ne poznaje.", "She doesn't know him.", ["ga-ju"], mean=["He doesn't know her.", "She knows him."]),
    S("Ivan ju čeka.", "Ivan is waiting for her.", ["ga-ju"], alt=["Ivan je čeka."], mean=["She's waiting for Ivan."]),
    S("Jedem ju.", "I'm eating it. (the pizza)", ["ga-ju"], pick=("ju", ["ju", "ga"]), alt=["Jedem je."]),
    S("Gledam ga.", "I'm watching it. (the film)", ["ga-ju"], pick=("ga", ["ga", "ju"])),
    S("Ja sam student.", "I'm a student.", ["biti"], pick=("sam", ["sam", "si", "je"]), alt=["Student sam."]),
    S("Ti si student.", "You're a student. (to a friend)", ["biti"], pick=("si", ["si", "sam", "ste"]), alt=["Student si."]),
    S("Ivan je student.", "Ivan is a student.", ["biti"], pick=("student", ["student", "studenta"])),
    S("Mi smo Ana i Ivan.", "We're Ana and Ivan.", ["biti"], pick=("smo", ["smo", "ste", "sam"]),
      mean=["You're Ana and Ivan. (several people)", "We're Ana and Goran."]),
    S("Nisam student.", "I'm not a student.", ["biti"], mean=["I'm a student.", "She isn't a student."]),
    S("Ivana je studentica.", "Ivana is a student.", ["biti"], pick=("studentica", ["studentica", "studenticu"])),
    S("Ana je profesorica.", "Ana is a teacher.", ["biti"], mean=["Ana is a student.", "Goran is a teacher."]),
    S("Goran je glumac.", "Goran is an actor.", ["biti"], pick=("glumac", ["glumac", "glumca"])),
    S("Gladan sam.", "I'm hungry. (a man speaking)", ["agree"], pick=("Gladan", ["Gladan", "Gladna", "Gladni"]),
      alt=["Ja sam gladan."], mean=["I'm hungry. (a woman speaking)", "He's hungry."]),
    S("Gladna sam.", "I'm hungry. (a woman speaking)", ["agree"], pick=("Gladna", ["Gladna", "Gladan"]),
      alt=["Ja sam gladna."], mean=["I'm hungry. (a man speaking)", "She's hungry."]),
    S("Umorna si.", "You're tired. (to a woman)", ["agree"], pick=("Umorna", ["Umorna", "Umoran"]),
      mean=["You're tired. (to a man)", "I'm tired. (a woman speaking)"]),
    S("Nisam gladan.", "I'm not hungry. (a man speaking)", ["agree", "biti"], mean=["I'm hungry. (a man speaking)", "He isn't hungry."]),
    S("Uopće nisam umorna.", "I'm not tired at all. (a woman speaking)", ["agree", "biti"],
      mean=["I'm very tired. (a woman speaking)", "She isn't tired at all."]),
    S("Umorni smo.", "We're tired. (men, or a mixed group)", ["agree"], pick=("Umorni", ["Umorni", "Umorne", "Umoran"]),
      mean=["We're tired. (only women)", "You're tired. (polite)"]),
    S("Umorne smo.", "We're tired. (only women)", ["agree"], pick=("Umorne", ["Umorne", "Umorni"]),
      mean=["We're tired. (men, or a mixed group)", "I'm tired. (a woman speaking)"]),
    S("Gladni ste.", "You're hungry. (polite)", ["agree"], pick=("Gladni", ["Gladni", "Gladan", "Gladna"]),
      mean=["We're hungry.", "You're thirsty. (polite)"]),
    S("Goran je jako gladan.", "Goran is very hungry.", ["agree"], mean=["Goran isn't hungry.", "Goran is very thirsty."]),
    S("Dobro sam.", "I'm fine.", ["agree"], mean=["She's fine.", "I'm tired."]),
]
n = numbered(S13)
CH13 = chapter(13, [
    P("me-te", "Me, you, us: me, te, nas, vas", "me, te, nas, vas are the object forms of ja, ti, mi, vi. Like se, they go second: Ana me čeka. Volim te.",
      T("When *I, you, we* are the **object**, Croatian uses short object forms:",
        table=[["ja", "**me**", "me"], ["ti", "**te**", "you (a friend)"], ["mi", "**nas**", "us"], ["vi", "**vas**", "you (polite, several)"]],
        examples=n("Ana me čeka.", "Volim te.")),
      T("Like **se**, these little words go **second** in the sentence: Ana **me** čeka. Ivan **nas** čeka. With ne first, they follow ne and its verb: Ne vidim **te**.",
        examples=n("Ivan nas čeka.", "Goran me ne poznaje.", "Ne vidim te."),
        q=Q("Ana is waiting for me.", ["Ana me čeka.", "Ana čeka me."], "Ana me čeka.", "me goes second, right after Ana."))),
    P("ga-ju", "Him, her, it: ga and ju", "ga is him or it (masculine and neuter words); ju (or je) is her or it (feminine words). The noun's gender decides.",
      T("For *him* and *her*:",
        table=[["on", "**ga**", "him"], ["ona", "**ju** or **je**", "her"]],
        examples=n("Volim ga.", "Volim ju.")),
      T("*It* follows the gender of the noun it stands for, not whether it's a person: the book (knjiga, feminine) is **ju**; the car (auto) and the beer (pivo) are **ga**.",
        table=[["Čitam knjigu.", "Čitam **ju**."], ["Vozim auto.", "Vozim **ga**."], ["Pijem pivo.", "Pijem **ga**."]],
        examples=n("Čitam ju.", "Vozim ga.", "Pijem ga.")),
      T("**je** and **ju** both mean *her*, and you'll hear both. Use **ju** when an *is* (je) is nearby, so the two don't clash.",
        q=Q("Pijem pivo. Pijem ___.", ["ga", "ju"], "ga", "pivo is neuter, so it: ga."))),
    P("biti", "biti: sam, si, je, smo, ste", "biti (be): sam, si, je, smo, ste. Not: nisam, nisi, nije, nismo, niste. After biti, both sides stay in N: Ivan je student.",
      T("The full set of *be* so far. These are second-position words too:",
        table=[["ja", "**sam**", "I am"], ["ti", "**si**", "you are"], ["on, ona", "**je**", "he, she is"],
               ["mi", "**smo**", "we are"], ["vi", "**ste**", "you are"]],
        examples=n("Ja sam student.", "Mi smo Ana i Ivan.")),
      T("*Not* is **ni-** glued on: **nisam, nisi, nije, nismo, niste**. Unlike sam, these can start the sentence: **Nisam** student.",
        examples=n("Nisam student.")),
      T("After biti, the noun stays in its dictionary form (N), never A: **Ivan je student.** Women's job words usually end in **-ica**: studentica, profesorica.",
        examples=n("Ivan je student.", "Ivana je studentica."),
        q=Q("I'm a student.", ["Ja sam student.", "Ja sam studenta."], "Ja sam student.", "After biti the noun stays in N."))),
    P("agree", "Gladan or gladna: who's speaking", "After sam, si, ste the adjective agrees with the person: Gladan sam (a man), Gladna sam (a woman). Plural: -i for men or mixed, -e for only women.",
      T("The adjective agrees with **the person**, so a man says **Gladan sam** and a woman **Gladna sam**. Same for *you*: Umoran si / Umorna si.",
        table=[["Gladan sam.", "I'm hungry. (a man)"], ["Gladn**a** sam.", "I'm hungry. (a woman)"],
               ["Umorn**a** si.", "You're tired. (to a woman)"]],
        examples=n("Gladan sam.", "Gladna sam.", "Umorna si.")),
      T("For *we* and plural *you*: **-i** for men or a mixed group, **-e** for only women. Polite **ste** to one person still takes **-i**.",
        table=[["Umorn**i** smo.", "We're tired. (men or mixed)"], ["Umorn**e** smo.", "We're tired. (only women)"],
               ["Gladn**i** ste.", "You're hungry. (polite)"]],
        examples=n("Umorni smo.", "Umorne smo.", "Gladni ste.")),
      T("Words for *how* never change: **Dobro sam.** (I'm fine) works for anyone.",
        examples=n("Dobro sam."),
        q=Q("I'm tired. (a woman speaking)", ["Umorna sam.", "Umoran sam."], "Umorna sam.",
            "A woman speaking: the feminine form, umorna."))),
], {
    "title": "Pronouns and biti",
    "paragraphs": [
        "Object forms: me, te, nas, vas (me, you, us, you). Him or it: ga. Her or it: ju or je. They go second: Ana me čeka.",
        "It follows the noun's gender: knjiga → ju, auto → ga, pivo → ga.",
        "biti: sam, si, je, smo, ste; not: nisam, nisi, nije, nismo, niste. After biti, N: Ivan je student.",
        "Adjectives agree with the person: Gladan sam (man), Gladna sam (woman), Umorni smo, Umorne smo.",
    ],
    "table": {"head": ["Subject", "Object", "be", "not"], "rows": [
        ["ja", "me", "sam", "nisam"], ["ti", "te", "si", "nisi"], ["on / ona", "ga / ju", "je", "nije"],
        ["mi", "nas", "smo", "nismo"], ["vi", "vas", "ste", "niste"]]},
    "example_numbers": n("Ana me čeka.", "Čitam ju.", "Ivan je student.", "Gladna sam."),
}, S13)

# ------------------------------------------------------------------ chapter 14: my, adjectives in A
S14 = [
    S("Jedem crvenu jabuku.", "I'm eating a red apple.", ["fem-u"], pick=("crvenu", ["crvenu", "crvena", "crveni"])),
    S("Imam crnu mačku.", "I have a black cat.", ["fem-u"], pick=("crnu", ["crnu", "crna", "crni"])),
    S("Vidim veliku ribu.", "I see a big fish.", ["fem-u"], chip=("velik", "u", ["u", "a", "i"])),
    S("Imam veliku obitelj.", "I have a big family.", ["fem-u"], pick=("veliku", ["veliku", "velika"])),
    S("Ivan pije hladnu vodu.", "Ivan is drinking cold water.", ["fem-u"], pick=("hladnu", ["hladnu", "hladna", "hladno"])),
    S("Ana čita novu knjigu.", "Ana is reading a new book.", ["fem-u"], mean=["Ana is reading an old book."]),
    S("Sutra idemo na veliku plažu.", "Tomorrow we're going to a big beach.", ["fem-u"]),
    S("Jedem hladnu pizzu.", "I'm eating a cold pizza.", ["fem-u"], chip=("hladn", "u", ["u", "a", "o"])),
    S("Imam crnog psa.", "I have a black dog.", ["alive"], pick=("crnog", ["crnog", "crni", "crnu"])),
    S("Vidim velikog konja.", "I see a big horse.", ["alive"], pick=("velikog", ["velikog", "veliki", "veliku"])),
    S("Damir ima malog brata.", "Damir has a little brother.", ["alive"], pick=("malog", ["malog", "mali", "malu"])),
    S("Vidim smeđeg konja.", "I see a brown horse.", ["alive"], pick=("smeđeg", ["smeđeg", "smeđog", "smeđi"])),
    S("Ana čeka starog prijatelja.", "Ana is waiting for an old friend.", ["alive"], pick=("starog", ["starog", "stari", "staru"])),
    S("Ivan ima bijelog zeca.", "Ivan has a white rabbit.", ["alive"]),
    S("Vidim žuto sunce.", "I see the yellow sun.", ["same"], pick=("žuto", ["žuto", "žutog", "žutu"])),
    S("Vozim crni auto.", "I'm driving a black car.", ["same"], pick=("crni", ["crni", "crnog", "crnu"]), alt=["Vozim crn auto."]),
    S("Ivan pije hladno mlijeko.", "Ivan is drinking cold milk.", ["same"]),
    S("Vidim veliko jezero.", "I see a big lake.", ["same"], pick=("veliko", ["veliko", "velikog", "veliku"])),
    S("Imam novi stol.", "I have a new table.", ["same"], pick=("novi", ["novi", "novog", "novu"]), alt=["Imam nov stol."]),
    S("Ana gleda dobar film.", "Ana is watching a good film.", ["same"], alt=["Ana gleda dobri film."]),
    S("Gledam plavo more.", "I'm looking at the blue sea.", ["same"]),
    S("Moj brat spava.", "My brother is sleeping.", ["moj"], pick=("Moj", ["Moj", "Moja", "Moje"])),
    S("Moja sestra kuha.", "My sister is cooking.", ["moj"], pick=("Moja", ["Moja", "Moj", "Moje"])),
    S("Moje pivo je hladno.", "My beer is cold.", ["moj"], pick=("Moje", ["Moje", "Moja", "Moj"])),
    S("Čekamo moju sestru.", "We're waiting for my sister.", ["moj"], pick=("moju", ["moju", "moja", "mog"])),
    S("Ana vozi mog brata na posao.", "Ana is driving my brother to work.", ["moj"], pick=("mog", ["mog", "moj", "moju"]),
      alt=["Ana vozi mojeg brata na posao."]),
    S("Ana vozi moj auto.", "Ana is driving my car.", ["moj"], pick=("moj", ["moj", "mog", "moju"])),
    S("Poznaješ moju ženu.", "You know my wife. (to a friend)", ["moj"], mean=["You know my sister. (to a friend)", "I know your wife."]),
    S("Ana je moja cura.", "Ana is my girlfriend.", ["moj"], mean=["Ana is my sister."]),
    S("Marko je moj dečko.", "Marko is my boyfriend.", ["moj"], mean=["Marko is my brother."]),
    S("Jabuka je moja.", "The apple is mine.", ["moj"], pick=("moja", ["moja", "moj", "moju"]),
      mean=["The apple is red.", "The cat is mine."]),
    S("Idemo u moj stan.", "We're going to my apartment.", ["moj"]),
]
n = numbered(S14)
CH14 = chapter(14, [
    P("fem-u", "Feminine objects: -u on the adjective too", "Before a feminine noun in A, the adjective ends in -u: Jedem crvenu jabuku. Imam veliku obitelj.",
      T("You know feminine nouns turn **-a** into **-u** as objects. Their adjectives do exactly the same:",
        table=[["Jabuka je crvena.", "The apple is red."], ["Jedem crven**u** jabuk**u**.", "I'm eating a red apple."]],
        examples=n("Jedem crvenu jabuku.", "Imam crnu mačku.")),
      T("The adjective takes **-u** even when the noun doesn't, as with feminine nouns without -a: Imam velik**u** obitelj.",
        examples=n("Imam veliku obitelj."),
        q=Q("Jedem ___ jabuku.", ["crvenu", "crvena", "crveni"], "crvenu", "A feminine object: -u on the adjective too.",
            en="I'm eating a red apple."))),
    P("alive", "Male people and animals: -og", "Before a masculine person or animal in A, the adjective ends in -og (-eg after č, ć, š, ž, đ, j): Imam crnog psa. Vidim smeđeg konja.",
      T("Masculine **people and animals** add -a as objects (psa, brata, konja). Their adjective takes **-og**:",
        table=[["crni pas", "Imam crn**og** ps**a**.", "I have a black dog."], ["mali brat", "Damir ima mal**og** brat**a**.", "Damir has a little brother."]],
        examples=n("Imam crnog psa.", "Damir ima malog brata.")),
      T("After **č, ć, š, ž, đ** or **j** it's **-eg**: smeđ → smeđ**eg** konja. In writing you'll also see long forms like **velikoga**; same meaning.",
        examples=n("Vidim smeđeg konja."),
        q=Q("Imam ___ psa.", ["crnog", "crni", "crnu"], "crnog", "A masculine animal as the object: -og.", en="I have a black dog."))),
    P("same", "Things and neuters don't change", "Neuter words and masculine things look the same in A as in N, and so do their adjectives: Vidim žuto sunce. Vozim crni auto.",
      T("Neuter words and masculine **things** don't change as objects, and neither do their adjectives:",
        table=[["žuto sunce", "Vidim žuto sunce."], ["crni auto", "Vozim crni auto."], ["veliko jezero", "Vidim veliko jezero."]],
        examples=n("Vidim žuto sunce.", "Vozim crni auto.")),
      T("So only two kinds change in A:",
        table=[["feminine", "**-u**", "crvenu jabuku"], ["male person or animal", "**-og** + -a", "crnog psa"],
               ["masculine thing", "no change", "crni auto"], ["neuter", "no change", "žuto sunce"]],
        q=Q("Vozim ___ auto.", ["crni", "crnog", "crnu"], "crni", "auto is a thing, not alive: no change.",
            en="I'm driving a black car."))),
    P("moj", "My: moj, moja, moje", "moj (my) agrees like an adjective: moj brat, moja sestra, moje pivo. In A: moju (fem), mog (male person or animal); things don't change.",
      T("**moj** (my) copies the gender of the noun. It never takes -i:",
        table=[["moj brat", "my brother"], ["moj**a** sestra", "my sister"], ["moj**e** pivo", "my beer"]],
        examples=n("Moj brat spava.", "Moja sestra kuha.", "Moje pivo je hladno.")),
      T("As an object it changes like an adjective: **moju** (feminine), **mog** (male person or animal; also **mojeg**), and no change for things.",
        table=[["Čekamo **moju** sestru.", "We're waiting for my sister."], ["Ana vozi **mog** brata na posao.", "Ana is driving my brother to work."],
               ["Ana vozi **moj** auto.", "Ana is driving my car."]],
        examples=n("Čekamo moju sestru.", "Ana vozi mog brata na posao.")),
      T("**Jabuka je moja.** = The apple is mine. **žena** is both *woman* and *wife*, so **moja žena** is my wife. Casual: **moja cura** (my girlfriend), **moj dečko** (my boyfriend).",
        examples=n("Jabuka je moja.", "Ana je moja cura."),
        q=Q("Čekamo ___ sestru.", ["moju", "moja", "mog"], "moju", "A feminine object: moju.", en="We're waiting for my sister."))),
], {
    "title": "My, and adjectives as objects",
    "paragraphs": [
        "Feminine objects: -u on the adjective and the noun: crvenu jabuku, veliku obitelj.",
        "Male people and animals: adjective -og (-eg after soft letters), noun -a: crnog psa, smeđeg konja.",
        "Masculine things and neuters don't change: crni auto, žuto sunce.",
        "moj, moja, moje; as objects moju, mog (mojeg), and no change for things.",
    ],
    "table": {"head": ["As object (A)", "Adjective", "Example"], "rows": [
        ["feminine", "-u", "crvenu jabuku"], ["male person or animal", "-og / -eg", "crnog psa"],
        ["masculine thing", "no change", "crni auto"], ["neuter", "no change", "žuto sunce"], ["my", "moju / mog / moj", "moju sestru"]]},
    "example_numbers": n("Jedem crvenu jabuku.", "Imam crnog psa.", "Vozim crni auto.", "Čekamo moju sestru."),
}, S14)

CHAPTERS = [CH10, CH11, CH12, CH13, CH14]

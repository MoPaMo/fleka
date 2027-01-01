"""EC 11: colours, adjectives that lose a vowel, how something is done, and kao."""
from fleka import (J, BITE, L, M, P, Q, S, Story, T, X, adj, chapter, decoys, means, noun_a, noun_thing)

for lemma, a, g, dl in [
    ("trava", "travu", "trave", "travi"), ("mačka", "mačku", "mačke", "mački"), ("kosa", "kosu", "kose", "kosi"),
    ("torta", "tortu", "torte", "torti"),
]:
    noun_a(lemma, a, g, dl)
for lemma, g, dl in [("sunce", "sunca", "suncu"), ("nebo", "neba", "nebu")]:
    noun_thing(lemma, g, dl)
for word in ["crven", "plav", "zelen", "žut", "smeđ", "bijel", "siv", "narančast", "loš", "crn", "tamnoplav", "svjetlozelen", "brz"]:
    adj(word)
for word, stem in [("dobar", "dobr"), ("sladak", "slatk"), ("težak", "tešk"), ("prazan", "prazn"), ("umoran", "umorn"),
                   ("gladan", "gladn"), ("žedan", "žedn"), ("sretan", "sretn"), ("tužan", "tužn"), ("kratak", "kratk"),
                   ("odličan", "odličn")]:
    adj(word, stem)
means("""
crven: red
plav: blue
zelen: green
žut: yellow
bijel: white
crn: black
siv: grey
smeđ: brown
narančast: orange
trava: grass
nebo: sky
sunce: sun
mačka: cat
loš: bad
tamnoplav: dark blue
svjetlozelen: light green
kosa: hair
torta: cake
dobar: good
umoran: tired
gladan: hungry
žedan: thirsty
sretan: happy, lucky
tužan: sad
prazan: empty
kratak: short
sladak: sweet
težak: heavy, hard
brz: fast
odličan: excellent
puno: a lot
kao: like, as
""")
decoys("""
crvena: zelena
crveno > plavo
plavo: žuto
plava > crvena
crna: bijela
crn: bijel
sivo > plavo
bijelo > crno
dobra > nova
gladan: žedan
gladna: žedna
umorna > gladna
sretan: tužan
tužna > sretna
topla > hladna
prazna > puna
kratak > dug
sporo: brzo
odlično > loše
loše > dobro
puno > malo
kao > kako
slatka > slana
teška > nova
""")

CH = chapter(11, [
    P("colors", "Colours", "Colours are adjectives and copy the gender: crvena jabuka, plavo more, smeđi pas.",
      T("Colours are adjectives, so they copy the noun just like *velik* and *nov*. That's **-a** for feminine, **-o** for neuter, and no ending for masculine:",
        table=[["Jabuka je crven**a**.", "The apple is red."], ["Trava je zelen**a**.", "The grass is green."],
               ["More je plav**o**.", "The sea is blue."], ["Sunce je žut**o**.", "The sun is yellow."]],
        q=Q("*nebo* is the sky. Nebo je ___.", ["plavo", "plava"], "plavo",
            "Colours are adjectives like any other. nebo is neuter, so: plavo.", en="The sky is blue."),
        more=[
            M("All the colours", table=[["crven", "red", "ljubičast", "purple"], ["plav", "blue", "narančast", "orange"], ["žut", "yellow", "šaren", "colourful"], ["zelen", "green", "", ""]]),
            M("šaren", "German has a word for it and English doesn't really: **šaren** is *bunt*. A T-shirt with bright stripes is *šarena*."),
            M("Two colours that never change", "In everyday speech, you'll hear **roza** (pink) and **lila** (lilac). They're borrowed and take no endings at all: *roza majica, roza auto*. German *rosa* and *lila* behave the same way."),
            M("Completely white", "**potpuno** goes with colours: *Soba je potpuno bijela.* The room is completely white."),
        ]),
      BITE,
      T("Four more colours. This is the dictionary form, the masculine one without an ending:",
        table=[["**crn**", "black", "**bijel**", "white"], ["**siv**", "grey", "**smeđ**", "brown"]], examples=["Mačka je crna.", "Pas je smeđ."],
        q=Q("*The milk is white.*", ["Mlijeko je bijelo.", "Mlijeko je bijela."], "Mlijeko je bijelo.", "mlijeko is neuter: bijelo."),
        more=[
            M("smeđ and the soft letters", "đ is one of the soft letters, so the neuter is **smeđe**: *Oko je smeđe.* The eye is brown. The same goes for two adjectives you'll use a lot, *loš* (bad) and *vruć* (hot): **loše**, **vruće**."),
            M("A quick way to spot them", "Any adjective that ends in a letter English doesn't have, or reads differently, takes -e. That's exactly the group with č, ć, š, ž, đ and j."),
            M("How bijel is said", "The ije is one syllable: *bjel*. That's why Croatians themselves often stumble over the spelling."),
            M("In Serbia", "White is *beo* there, orange *narandžast*. For brown, people mostly say *braon*, which never changes."),
        ]),
      goal="Name the colours"),
    P("shades", "Dark blue, and red wine", "tamno- and svjetlo- are glued on: tamnoplav, svjetlozelen. Red wine is crno vino, blond hair is plava kosa.",
      T("Dark is **tamno-**, light is **svjetlo-**. You write them in one word with the colour. Only the end of that word copies the noun:",
        table=[["tamnoplav", "dark blue"], ["svjetlozelen", "light green"]], examples=["Majica je tamnoplava."],
        de="dunkelblau, hellgrün: built the same way.",
        q=Q("The room is light green: Soba je ___.", ["svjetlozelena", "tamnozelena"], "svjetlozelena", "svjetlo- is light, tamno- is dark."),
        more=[
            M("Two colours together", "The first one stays in the neuter form, and only the second copies the noun. A hyphen goes between them:",
              table=[["crno-bijel**a** majica", "a black-and-white T-shirt"], ["crno-bijel**i** pas", "a black-and-white dog"]]),
            M("Two words for dark", "**taman** (tamna) is a dark colour: dark hair, a dark jacket. **mračan** (mračna) is a place without light: *Soba je mračna.* The room is dark."),
            M("Hyphen or not?", "With a hyphen, it's two colours side by side. Glued together, the first part only describes the second: *tamnoplav* is one colour."),
        ]),
      BITE,
      T("Two things have another colour in Croatian. Red wine is *black*, and blond hair is *blue*:",
        table=[["**crno** vino", "red wine"], ["**plava** kosa", "blond hair"]],
        q=Q("You order *crno vino*. What do you get?", ["red wine", "white wine"], "red wine", "Croatians call red wine *black*. White wine is bijelo vino."),
        more=[
            M("How can hair be blue?", "A thousand years ago, **plav** meant *pale*. The word moved on to blue skies and eyes, but hair kept the old meaning. And red wine really is almost black in the glass."),
            M("In real life", "A menu says *crno vino* and *bijelo vino*. If you ask for *crveno vino*, everyone will understand, and know that you're a foreigner."),
        ]),
      goal="Order red wine"),
    P("fleeting", "dobar, dobra: the a that disappears", "Many adjectives lose their last a when an ending comes: dobar → dobra, umoran → umorna, gladan → gladna.",
      T("Many adjectives have an **a** before their last letter that's only there while nothing follows. With an ending, it drops out, just as in pas → psa:",
        table=[["dob**a**r", "dobr**a**", "good"], ["umor**a**n", "umorn**a**", "tired"], ["glad**a**n", "gladn**a**", "hungry"]],
        de="teu**e**r → ein teures Auto: German drops a vowel in just the same way.",
        q=Q("*žedan* is thirsty. *Ana is thirsty*: Ana je ___.", ["žedna", "žedana"], "žedna", "The last a disappears as soon as an ending comes."),
        more=[
            M("The ones you'll use most", table=[["gladan – gladna", "hungry"], ["žedan – žedna", "thirsty"], ["umoran – umorna", "tired"], ["sretan – sretna", "happy"], ["tužan – tužna", "sad"], ["hladan – hladna", "cold"], ["prazan – prazna", "empty"], ["ružan – ružna", "ugly"], ["važan – važna", "important"], ["opasan – opasna", "dangerous"]]),
            M("Not every a drops out", "There's no safe rule. Three adjectives that look alike:",
              table=[["mrt**a**v", "mrtva", "dead"], ["mrš**a**v", "mršava", "thin"], ["prlj**a**v", "prljava", "dirty"]]),
            M("So learn pairs", "Learn an adjective together with its feminine form, as you learn *pisati, piše*. Dictionaries give both for the same reason."),
            M("dobar before a noun", "Most masculine adjectives add -i before their noun: *stari prijatelj*, an old friend. **dobar** nearly always goes without: *dobar prijatelj*, a good friend. *dobri* exists, but it sounds like *the good one*."),
        ]),
      BITE,
      T("In a few words, a letter next to that a changes too. Learn both forms together:",
        table=[["topao", "topl**a**", "warm"], ["sladak", "slatk**a**", "sweet"], ["težak", "tešk**a**", "heavy, hard"]],
        q=Q("*The cake is sweet.*", ["Torta je slatka.", "Torta je sladka."], "Torta je slatka.", "sladak → slatka: the d turns into t, just as you'd say it."),
        more=[
            M("More with a second change", table=[["bole**stan** – bole**sna**", "ill: the t drops"], ["ni**zak** – ni**ska**", "low: z turns into s"], ["krat**ak** – krat**ka**", "short: nothing else changes"], ["debe**o** – debe**la**", "thick: o was once an l"]]),
            M("Where the o comes from", "Long ago, Croatian turned an l at the end of a word into **o**. As soon as an ending follows, the old l is back: *topa**o** – top**l**a, debe**o** – debe**l**a*. You'll meet this again in the past tense."),
            M("Heavy means hard", "**težak** is *heavy* and also *difficult*, just like German *schwer*: a stone can be težak, and so can a book. The opposite, **lagan**, is both *light* and *easy*."),
            M("Low people, thick people", "Someone short is **nizak** (*low*), and someone fat is **debeo** (*thick*). *kratak* is only for things such as films and roads, as with German *kurz* and *klein*."),
        ]),
      goal="Say you're hungry"),
    P("how", "How: slowly, well, badly", "To say how, use the neuter form: sporo, brzo, dobro, loše. It never changes.",
      T("To say **how** someone does something, use the adjective's neuter form, in **-o** or **-e**. It belongs to the verb, not to a noun, so it never changes:",
        table=[["Vlak je **spor**.", "The train is slow."], ["Ivan vozi **sporo**.", "Ivan drives slowly."]],
        de="Er fährt **langsam**: German uses the adjective without an ending. Croatian uses the -o form.",
        q=Q("*Ana sings well.* Ana pjeva ___.", ["dobro", "dobra"], "dobro", "*How* someone does it is always the -o form, even for Ana."),
        more=[
            M("What it does in other sentences", "The same form is an adjective next to a neuter noun and an adverb next to a verb:",
              table=[["Jezero je **lijepo**.", "The lake is beautiful: it's about the lake."], ["Ana **lijepo** pjeva.", "Ana sings beautifully: it's about the singing."]]),
            M("Three that change their meaning", table=[["jak – **jako**", "strong – very"], ["mali – **malo**", "small – a little"], ["pun – **puno**", "full – a lot"]]),
            M("super", "Young people use **super** for everything, and it never changes: *super majica* (a great T-shirt), *Ana super pjeva* (Ana sings really well)."),
        ]),
      BITE,
      T("**puno** is *a lot*, **malo** is *a little*. They say how much you do something, and stand before the verb:", examples=["Ivan puno radi.", "Malo spavam."],
        q=Q("*I work a lot.*", ["Puno radim.", "Malo radim."], "Puno radim.", "puno is a lot, malo a little."),
        more=[
            M("jako and puno", "Both can strengthen a verb. **jako** is about how strongly, **puno** about how much: *Jako volim more* is a strong feeling, *Puno radim* is a lot of hours."),
            M("Free in two ways", "While we're at adjectives that German splits and English doesn't: **besplatan** is *kostenlos*, free of charge. **slobodan** is *frei*, as in a free seat or free time."),
            M("In Serbia", "You'll read and hear *mnogo* there where Croatians say puno."),
        ]),
      goal="Say how you do it"),
    P("kao", "Like a fish: kao", "kao is like or as: Ana pliva kao riba.",
      T("**kao** is *like*. The word after it stays in its dictionary form:",
        table=[["Ana pliva **kao** riba.", "Ana swims like a fish."], ["Jak je **kao** konj.", "He's as strong as a horse."]],
        de="kao is **wie**: Sie schwimmt wie ein Fisch.",
        q=Q("*Goran eats like a pig.*", ["Goran jede kao svinja.", "Goran jede kako svinja."], "Goran jede kao svinja.", "kao is like. kako is the question word how."),
        more=[
            M("Whatever case fits", "kao has no case of its own, unlike *kod* or *za* later on. If you compare Ana with a fish, both are the subject, so both are nominative."),
            M("In fast speech", "**kao** shrinks to **ko**, sometimes written *k'o* in texts and songs. Young Croatians also throw it in as a filler, much like English *like*."),
            M("Some you can use", table=[["hladno kao led", "cold as ice"], ["jak kao konj", "strong as a horse"], ["crn kao noć", "black as night"]]),
        ]),
      goal="Compare people to animals"),
], {
    "title": "Colours",
    "paragraphs": [
        "Colours are adjectives: crven, crvena, crveno. After č, ć, š, ž, đ, j the neuter ends in -e: smeđe, loše.",
        "tamno- and svjetlo- are glued on: tamnoplav. plava kosa is blond hair, crno vino is red wine.",
        "Many adjectives drop an a: dobar → dobra, umoran → umorna. topao → topla, sladak → slatka, težak → teška.",
        "The neuter form says how: sporo, brzo, dobro, loše. jako = very, malo = a little, puno = a lot. kao = like.",
    ],
    "table": {"head": ["Dictionary form", "Feminine", "Neuter / how"], "rows": [
        ["crven", "crvena", "crveno"], ["smeđ", "smeđa", "smeđe"], ["dobar", "dobra", "dobro"],
        ["umoran", "umorna", "umorno"], ["topao", "topla", "toplo"], ["spor", "spora", "sporo"]]},
    "examples": ["Jabuka je crvena.", "Pijem crno vino.", "Kava je dobra.", "Ivan vozi sporo."],
}, [
    # Colours
    S("Jabuka je crvena.", "The apple is red.", "colors", pick=("crvena", ["crvena", "crven", "crveno"])),
    S("More je plavo.", "The sea is blue.", "colors", pick=("plavo", ["plavo", "plava", "plav"])),
    S("Sunce je žuto.", "The sun is yellow.", "colors", pick=("žuto", ["žuto", "žut", "žuta"]), mean=["The sun is red.", "The sky is yellow."]),
    S("Majica je zelena.", "The T-shirt is green.", "colors", chip=("zelen", "a", ["a", "o", "i"]), mean=["The T-shirt is red."]),
    S("Auto je plav.", "The car is blue.", "colors", pick=("plav", ["plav", "plava", "plavo"]), mean=["The car is red."]),
    S("Mačka je crna.", "The cat is black.", "colors", bite=2, pick=("crna", ["crna", "crn", "crno"])),
    S("Mlijeko je bijelo.", "The milk is white.", "colors", bite=2, pick=("bijelo", ["bijelo", "bijel", "bijela"])),
    S("Pas je smeđ.", "The dog is brown.", "colors", bite=2, pick=("smeđ", ["smeđ", "smeđa", "smeđe"])),
    S("Danas je nebo sivo.", "The sky is grey today.", "colors", bite=2, mean=["The sky is blue today."], wrong=["siva"], alt=["Nebo je danas sivo."]),
    # Shades
    S("Majica je tamnoplava.", "The T-shirt is dark blue.", "shades", mean=["The T-shirt is light blue."], wrong=["tamnoplav", "crna"]),
    S("Soba je svjetlozelena.", "The room is light green.", "shades", mean=["The room is dark green."], wrong=["svjetlozelen", "zelena"]),
    S("Auto je tamnoplav.", "The car is dark blue.", "shades", pick=("tamnoplav", ["tamnoplav", "tamnoplava", "tamnoplavo"]), mean=["The car is light blue."]),
    S("Kosa je plava.", "The hair is blond.", "shades", bite=2, mean=["The hair is blue."], wrong=["plav", "žuta"]),
    S("Pijem crno vino.", "I'm drinking red wine.", "shades", bite=2, pick=("crno", ["crno", "crveno"]), mean=["I'm drinking white wine."],
      why="Croatians call red wine crno vino, black wine."),
    S("Ivan pije bijelo vino.", "Ivan is drinking white wine.", "shades", bite=2, mean=["Ivan is drinking red wine."]),
    # The a that disappears
    S("Kava je dobra.", "The coffee is good.", "fleeting", pick=("dobra", ["dobra", "dobar", "dobara"])),
    S("Ana je umorna.", "Ana is tired.", "fleeting", pick=("umorna", ["umorna", "umoran", "umorana"])),
    S("Pas je gladan.", "The dog is hungry.", "fleeting", pick=("gladan", ["gladan", "gladna", "gladno"]), mean=["The dog is thirsty."]),
    S("Ivana je gladna.", "Ivana is hungry.", "fleeting", pick=("gladna", ["gladna", "gladan", "gladana"]), mean=["Ivana is thirsty."]),
    S("Film je dobar.", "The movie is good.", "fleeting", pick=("dobar", ["dobar", "dobra", "dobro"]), mean=["The movie is bad."]),
    S("Mačka je žedna.", "The cat is thirsty.", "fleeting", mean=["The cat is hungry."], pick=("žedna", ["žedna", "žedan"])),
    S("Juha je topla.", "The soup is warm.", "fleeting", bite=2, pick=("topla", ["topla", "topao", "topala"])),
    S("Torta je slatka.", "The cake is sweet.", "fleeting", bite=2, pick=("slatka", ["slatka", "sladka", "sladak"]), mean=["The cake is good.", "The soup is sweet."]),
    S("Knjiga je teška.", "The book is heavy.", "fleeting", bite=2, pick=("teška", ["teška", "težka", "težak"])),
    S("Stol je težak.", "The table is heavy.", "fleeting", bite=2, pick=("težak", ["težak", "teška", "teško"]), mean=["The table is light."]),
    # How
    S("Ivan vozi sporo.", "Ivan drives slowly.", "how", pick=("sporo", ["sporo", "spor", "spora"])),
    S("Ana trči brzo.", "Ana runs fast.", "how", pick=("brzo", ["brzo", "brz", "brza"]), mean=["Ana runs slowly.", "Ana runs a lot."]),
    S("Goran dobro kuha.", "Goran cooks well.", "how", pick=("dobro", ["dobro", "dobar", "dobra"]), alt=["Goran kuha dobro."], mean=["Goran cooks badly."]),
    S("Pas loše vidi.", "The dog doesn't see well.", "how", pick=("loše", ["loše", "loš", "loša"]), mean=["The dog sees well.", "The dog can't see the cat."]),
    S("Ana pjeva lijepo.", "Ana sings beautifully.", "how", pick=("lijepo", ["lijepo", "lijepa"]), mean=["Ana sings badly."]),
    S("Ivan puno radi.", "Ivan works a lot.", "how", bite=2, mean=["Ivan works a little."]),
    S("Malo spavam.", "I sleep a little.", "how", bite=2, mean=["I sleep a lot.", "I sleep well."], wrong=["Puno", "spava"], alt=["Ja malo spavam."]),
    S("Danas puno čitam.", "I'm reading a lot today.", "how", bite=2, wrong=["malo"], mean=["I'm reading a little today."], alt=["Danas čitam puno."]),
    # Like a fish
    S("Ana pliva kao riba.", "Ana swims like a fish.", "kao", pick=("kao", ["kao", "kako"])),
    S("Goran jede kao svinja.", "Goran eats like a pig.", "kao", mean=["Goran eats like a horse."], wrong=["kako"]),
    S("Ivan je jak kao konj.", "Ivan is as strong as a horse.", "kao", pick=("jak", ["jak", "jaka", "jako"])),
    S("Kava je crna kao noć.", "The coffee is as black as night.", "kao", pick=("crna", ["crna", "crn", "crno"]), wrong=["kako"]),
    S("Pas pjeva kao vlak.", "The dog sings like a train.", "kao", wrong=["kako"], mean=["The train sings like a dog."]),
    # Practice
    X("Trava je zelena.", "The grass is green.", "colors", mean=["The grass is yellow."], wrong=["zelen", "žuta"]),
    X("Nebo je sivo.", "The sky is grey.", "colors", bite=2, mean=["The sky is blue."]),
    X("Majica je narančasta.", "The T-shirt is orange.", "colors", chip=("narančast", "a", ["a", "o", "i"])),
    X("Pivo je loše.", "The beer is bad.", "colors", pick=("loše", ["loše", "lošo", "loš"]),
      why="pivo is neuter. After č, ć, š, ž, đ or j, the neuter ending is **-e**, not -o: loš → **loše**, like svjež → svježe."),
    X("Čaša je prazna.", "The glass is empty.", "fleeting", pick=("prazna", ["prazna", "prazana", "prazan"]), mean=["The glass is full.", "The glass is new."]),
    X("Goran je sretan.", "Goran is happy.", "fleeting", mean=["Goran is sad."], wrong=["sretna", "tužan"]),
    X("Ivana je tužna.", "Ivana is sad.", "fleeting", mean=["Ivana is happy."], wrong=["tužan", "sretna"]),
    X("Film je kratak.", "The movie is short.", "fleeting", pick=("kratak", ["kratak", "kratka", "kratko"]), mean=["The movie is long."]),
    X("Goran kuha odlično.", "Goran cooks really well.", "how", mean=["Goran cooks badly."]),
    X("Jabuka je crvena kao krv.", "The apple is as red as blood.", "kao colors", wrong=["kako"], mean=["The apple is as green as grass."]),
    X("Baka jako dobro kuha.", "Grandma cooks very well.", "how", wrong=["dobra"], mean=["Grandma cooks quite well."], alt=["Baka kuha jako dobro."]),
    X("Tata je umoran i gladan.", "Dad is tired and hungry.", "fleeting", wrong=["umorna"], mean=["Dad is tired and thirsty."]),
    X("Ivana brzo piše.", "Ivana writes fast.", "how", wrong=["brza", "sporo"], mean=["Ivana writes slowly.", "Ivana writes a lot."], alt=["Ivana piše brzo."]),
    X("Kosa je crna, majica je bijela.", "The hair is black, the T-shirt is white.", "colors", bite=2, wrong=["bijel"],
      mean=["The hair is white, the T-shirt is black."], alt=["Kosa je crna, a majica je bijela."]),
    # Two sentences in one
    J("Juha je topla, ali pivo je hladno.", "The soup is warm, but the beer is cold.", "fleeting", "Juha je topla.", "Pivo je hladno.", pick=("topla", ["topla", "topala", "topao"]), mean=["The soup is cold, but the beer is warm."]),
    J("Goran dobro kuha, ali loše vozi.", "Goran cooks well but drives badly.", "how", "Goran dobro kuha.", "Loše vozi.", pick=("dobro", ["dobro", "dobar", "dobra"]), mean=["Goran cooks badly but drives well."]),
    J("Pas je mali, ali jako gladan.", "The dog is small but very hungry.", "fleeting", pick=("gladan", ["gladan", "gladna", "gladn"]), alt=["Pas je mali, ali je jako gladan."], mean=["The dog is big but not hungry."],
      form="pas is masculine, so there's no ending, and the a stays: **gladan**. It only drops out before an ending: gladna."),
    J("Ana je umorna, ali puno radi.", "Ana is tired, but she's working a lot.", "how", "Ana je umorna.", "Puno radi.", pick=("puno", ["puno", "puna", "pun"]), alt=["Ana je umorna, ali radi puno."], mean=["Ana is tired, but she isn't sleeping."],
      form="**puno** says how much she works. It goes with the verb, not with Ana, so it never changes."),
], Story("Crna torta", "The black cake",
    L("baka", "Torta je gotova!", "The cake is ready!"),
    L("ana", "Torta je crna kao noć.", "The cake is as black as night.",
      ask=("What happened to the cake?", ["It was in the oven too long.", "It isn't warm yet.", "It's too sweet."], "It was in the oven too long.",
           "crna kao noć: as black as night.")),
    L("baka", "Crna? Večer je, loše vidim.", "Black? It's evening, I can't see well."),
    L("ivan", "Ana je gladna. Goran je gladan. Torta nije dobra.", "Ana is hungry. Goran is hungry. The cake isn't good."),
    L(None, "Fleka brzo jede. Torta je teška i slatka.", "Fleka is eating fast. The cake is heavy and sweet."),
    L("ana", "Fleka je sretan kao galeb!", "Fleka is as happy as a seagull!",
      ask=("Who likes the cake?", ["Fleka", "Ivan", "nobody"], "Fleka", "Fleka brzo jede: he's gobbling it up.")),
))

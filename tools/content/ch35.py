"""EC 35: with what, how, with whom and without: olovkom, vlakom, s Anom, sa mnom, bez šećera, s mojim bratom."""
from fleka import (BITE, LEX, L, M, P, Q, S, Story, T, X, adjectives_get_with, chapter, decoys, forms, kinds, means, new_verbs, noun_a, noun_thing,
                   nouns_get_with, senses, show)

for lemma, a, g, dl in [("olovka", "olovku", "olovke", "olovci"), ("žlica", "žlicu", "žlice", "žlici")]:
    noun_a(lemma, a, g, dl)
for lemma, g, dl in [("nož", "noža", "nožu"), ("bicikl", "bicikla", "biciklu"), ("avion", "aviona", "avionu")]:
    noun_thing(lemma, g, dl)
new_verbs("razgovarati")
nouns_get_with()
adjectives_get_with()
LONG_I = "long I"
for lemma, form in [("ja", "mnom"), ("ti", "tobom"), ("on", "njim"), ("ona", "njom")]:
    LEX[lemma] += [[form, LONG_I]]
LEX["sam"] = [["sama", "fem, or neut plural"], ["sami", "masc before a noun, or plural (men or mixed)"]]
means("""
olovka: pencil
žlica: spoon
nož: knife
bicikl: bike
avion: plane
čime: with what
kim: whom (after s)
pješke: on foot
razgovarati: to talk
mnom: me (after sa)
tobom: you (after s)
njim: him (after s)
njom: her (after s)
bez: without
sam: alone
""")
forms("""
mnom: mnom
tobom: tobom
njim: njim
njom: njom
""")
senses("""
s²: with
sa²: with
sam² > sam: alone
""")
show("""
sam: sam (sama)
""")
decoys("""
olovkom: nožem
žlicom > nožem
autom: vlakom
brodom: avionom
biciklom > autom
autobusom > vlakom
tobom: njim
njim: njom
bez > sa
s > bez
sa > bez
mlijekom > šećerom
šećerom > mlijekom
sama: sami
""")
WITH = {"s": "s²", "sa": "sa²"}
ALONE = {"sam": "sam²"}

kinds("""
by train | by bus | by car | by bike | by plane | by ship
with a pencil | with a knife | with a spoon | with a key
with me | with him | with her | with them
""")

CH = chapter(35, [
    P("tools", "With a pencil: olovkom", "What you do something with stands in the instrumental, without a small word: -a becomes -om (olovkom), the others add -om or -em (nožem).",
      T("You write *with a pencil*. Croatian has no word for that *with*. A new case does the job, the **instrumental** (I). **-a** becomes **-om**:",
        table=[["olovk**a**", "Pišem olovk**om**.", "I'm writing with a pencil."], ["žlic**a**", "Jedem žlic**om**.", "I'm eating with a spoon."]],
        de="**mit dem Bleistift** is a single word: olovk**om**.",
        q=Q("Peremo auto ___.", ["vodom", "vodu"], "vodom", "voda is what you use to wash it: vod**om**.", en="We're washing the car with water."),
        more=[
            M("The last big case", "Its name says what it's for: the *instrument* you use. Latin put this job on the ablative: *stilo scribo*, I write with a pen. Russian and Polish have an instrumental as well."),
            M("Where it stands", "Usually after the object: *Pišem pismo olovkom.* Put it first, and the tool becomes the point: *Olovkom pišem pismo*, with a pencil, not a pen."),
            M("Verbs that always want it", table=[["**baviti se** sportom", "to do sports"], ["**upravljati** avionom", "to fly, to control a plane"], ["**plakati za** psom", "to cry for a dog that's gone"]]),
        ]),
      BITE,
      T("In the instrumental, masculine and neuter nouns add **-om** as well. After č, ć, š, ž, đ, j and c, it's **-em**:",
        table=[["telefon", "telefon**om**", "with a phone"], ["nož", "nož**em**", "with a knife"], ["ključ", "ključ**em**", "with a key"]],
        q=Q("Režem kruh ___.", ["nožem", "nožom"], "nožem", "After ž, it's -em. It's the same swap as in ključ**e**vi.", en="I'm cutting bread with a knife."),
        more=[
            M("Why e again?", "It's the old rule: after a soft letter, o turns into e. **c** belongs to the soft ones here: *otac – ocem*, *stric – stricem* (uncle). Unlike in *stričevi*, it stays a c."),
            M("If there's an e already", "*jež* (hedgehog) and *zec* (rabbit) have an e, and two in a row would sound dull. So standard Croatian says *jež**om*** and *zec**om***. In speech, *ježem* is common as well."),
            M("One word that breaks the rule", "*put* ends in a hard t, but it's **putem**."),
        ]),
      T("To ask, start with **čime**: **Čime** pišeš? What are you writing with?",
        q=Q("*Čime režeš kruh?*", ["Nožem.", "Nož."], "Nožem.", "The answer has the form of the question. čime is *what with*, so nož**em**."),
        more=[
            M("The question words", table=[["čime?", "with what tool?", "Nožem."], ["s kim?", "with whom?", "S Anom."], ["kako?", "how?", "Works for both, and for transport."]]),
        ]),
      T("That's all of the instrumental for a single thing. Only words in **-e** and feminine ones without -a are new:",
        table=[["ends in -a", "**-om**", "olovka → olovk**om**"], ["ends in a consonant or -o", "**-om**, after č, ć, š, ž, đ, j, c **-em**", "vlak → vlak**om**, nož → nož**em**"], ["ends in -e", "add **-m**", "more → more**m**"], ["feminine without -a", "add **-i**", "noć → noć**i**"]],
        title="All the instrumental endings",
        q=Q("*more* ends in -e. *by sea*: ___", ["morem", "morom"], "morem", "After -e, you only add **-m**: more**m**."),
        more=[
            M("Feminine nouns have a choice", "*noć, riječ* and *sol* can also take **-ju**: *solju*, *riječju*. Both are standard. In speech, -i is more common. Letters often end with *s ljubavlju*, *with love*."),
            M("Six cases, done", "With this one, you know every form a single noun can take, apart from the vocative for calling people. All that's left are the plurals."),
        ]),
      goal="Eat with a spoon"),
    P("by", "By train, by car: vlakom", "How you travel stands in the instrumental too, without a small word: Putujemo vlakom. Idem na posao autom. On foot is pješke.",
      T("*By train* is no different: the train is your tool for getting there. So again it's the instrumental, with just the ending:",
        table=[["vlak", "vlak**om**", "by train"], ["auto", "aut**om**", "by car"], ["avion", "avion**om**", "by plane"], ["bicikl", "bicikl**om**", "by bike"]],
        q=Q("Idemo na Krk ___.", ["brodom", "brod"], "brodom", "brod is a ship: brod**om**, by ship.", en="We're going to Krk by ship."),
        more=[
            M("By or in?", table=[["Putujem **vlakom**.", "by train: how"], ["Ja sam **u vlaku**.", "in the train: where"], ["Idem **na vlak**.", "to the train: where to"]]),
            M("Through the forest", "The instrumental can also be the way you take: *Trčimo šum**om***, we're running through the forest. *Idemo ulic**om***, we're going along the street. No small word there either."),
            M("taxi and tram", "*taksi* gets a j before the ending: *taksi**jem***. The rest is easy: *tramvaj**em*** (soft j), *autobus**om***."),
        ]),
      T("If you walk, you go **pješke**, on foot: Ana ide na posao **pješke**.",
        q=Q("*Ideš li pješke?*", ["Are you walking?", "Are you taking the bus?"], "Are you walking?", "pješke needs no ending: it never changes."),
        more=[
            M("Two forms", "**pješke** and **pješice** both mean *on foot*. *nogom* exists, but it's for kicking a ball."),
            M("Instrumentals with a life of their own", table=[["putem", "on the way"], ["srećom", "luckily"], ["jednom", "once"]]),
        ]),
      goal="Get to work"),
    P("with", "With Ana, with milk: s", "Together with is s plus the instrumental: s Anom, s bratom, kava s mlijekom. Before s, z, š and ž, it's sa: sa sestrom.",
      T("For company, there is a word: **s**. You know it as *from*, with the genitive. With the instrumental, it's *with*:",
        table=[["s plaž**e**", "from the beach"], ["s An**om**", "with Ana"], ["s brat**om**", "with my brother"], ["**sa** sestr**om**", "with my sister"]],
        q=Q("Idem u kino s ___.", ["Goranom", "Gorana"], "Goranom", "Company takes the instrumental: s Goran**om**.", en="I'm going to the cinema with Goran."),
        more=[
            M("One s, two meanings", "The case tells them apart: *s mor**a*** is from the sea, *s mor**em*** with the sea. German *von* and *mit* are two words, Croatian has two endings."),
            M("Doing things together", "**zajedno** makes it clearer: *Gledamo film zajedno s Anom*. Verbs that go well with s: *razgovarati* (to talk), *igrati se* (to play), *živjeti*, *plesati*."),
        ]),
      T("So a tool gets no s, and company does: Pišem **olovkom**. Pišem **s Anom**. Ana isn't your pencil.",
        q=Q("*I'm cutting bread with a knife.*", ["Režem kruh nožem.", "Režem kruh s nožem."], "Režem kruh nožem.", "The knife is a tool, not a friend. You'll hear *s nožem*, but it isn't good Croatian."),
        more=[
            M("What you'll hear", "In everyday speech, many people say *pišem **s** olovkom*. Teachers wince, and in writing it's a mistake. A good test: could you take it out for a coffee? Then it's company, and s is right."),
            M("Another way to name a tool", "**pomoću** plus the genitive is *with the help of*: *pomoću nož**a***. It's for unusual tools and for instructions."),
        ]),
      BITE,
      T("Things go together too: **kava s mlijekom**, **čaj sa šećerom**. And *with whom* is **s kim**:",
        table=[["**S kim** živiš?", "Who do you live with?"], ["S brat**om**.", "With my brother."]],
        q=Q("Jednu kavu s ___, molim.", ["mlijekom", "mlijeka"], "mlijekom", "With milk: mlijek**om**.", en="A coffee with milk, please."),
        more=[
            M("Asking politely", "On a menu, look for s and *bez* (without): *palačinke s čokoladom* (pancakes with chocolate), *pizza sa šunkom* (pizza with ham). s before a hard-to-say start becomes **sa**, as with *from*."),
        ]),
      goal="Go out with friends"),
    P("with-me", "With me, with you: sa mnom", "With me is sa mnom. Then s tobom, s njim, s njom. For several people you know the forms: s nama, s vama, s njima.",
      T("The pronouns have their own instrumental after **s**. *With me* is hard to say, so it gets the longer **sa**:",
        table=[["**sa mnom**", "with me"], ["s **tobom**", "with you"], ["s **njim**", "with him"], ["s **njom**", "with her"]],
        q=Q("Ana pleše s ___.", ["njim", "njega"], "njim", "njega goes with kod and za. After s, it's the instrumental, nj**im**.", en="Ana is dancing with him."),
        more=[
            M("Said as one word", "*sa mnom* is pronounced *samnom*, with the stress on **sa**. In messages, people even write it like that. It's always sa here, even for those who otherwise stick to s."),
            M("Compare Latin", "*mecum, tecum* have the *with* stuck to the end. Croatian *sa mnom, s tobom* puts it in front."),
            M("Without company", "These forms work without s, too, if a verb wants the instrumental: *Goran se bavi **njom***, he's looking after her."),
        ]),
      BITE,
      T("For several people, there's nothing new. They look like the long DL forms: s **nama**, s **vama**, s **njima**.",
        table=[["Idem s **vama**.", "I'm going with you."], ["Ideš li s **nama**?", "Are you coming with us?"]],
        q=Q("*I live with them.* Živim s ___.", ["njima", "njih"], "njima", "s njim is with him, s njim**a** with them. One letter makes the difference."),
        more=[
            M("All of the long forms", table=[["", "A and G", "DL", "I"], ["ja", "mene", "meni", "mnom"], ["ti", "tebe", "tebi", "tobom"], ["on", "njega", "njemu", "njim"], ["ona", "nju, nje", "njoj", "njom"], ["mi", "nas", "nama", "nama"], ["vi", "vas", "vama", "vama"], ["oni", "njih", "njima", "njima"]]),
            M("One more for oneself", "**sobom** goes with sebe: *Nosim ključ **sa sobom***, I carry the key with me."),
        ]),
      goal="Invite someone along"),
    P("without", "Without sugar: bez šećera", "Without is bez and the genitive: bez šećera, bez mene. If nobody is with you, you're alone: sam or sama.",
      T("The opposite of *s* is **bez**, without. It takes the genitive, like *od* and *kod*:",
        table=[["s mlijek**om**", "with milk"], ["**bez** mlijek**a**", "without milk"], ["**bez** šećer**a**", "without sugar"], ["**bez mene**", "without me"]],
        q=Q("Čaj bez ___, molim.", ["šećera", "šećerom"], "šećera", "After bez, the genitive: šećer**a**.", en="A tea without sugar, please."),
        more=[
            M("The genitive for what's missing", "It fits the pattern: *nema kruha*, *nije bilo kruha*, *bez kruha*. What isn't there stands in the genitive."),
            M("Say you can't do without", "*Ne mogu bez kave* is *I can't do without coffee*. *Bez brige!* means *Don't worry!*, and *bez veze* is *nonsense* or *so-so*."),
        ]),
      BITE,
      T("Someone with nobody around is **alone**: a man is **sam**, a woman **sama**, and several people are **sami**.",
        table=[["Ivan živi **sam**.", "Ivan lives alone."], ["Ana živi **sama**.", "Ana lives alone."]],
        q=Q("*Sam sam.* What does a man say here?", ["I'm alone.", "I am, I am."], "I'm alone.", "The first sam is *alone*, the second one is *I am*."),
        more=[
            M("An adjective on its own", "**sam** belongs to a person but stands wherever it likes: *Sama živim*, *Živim sama*. It changes with the person: *Baka je sam**a***, *Djeca se igraju sam**a***."),
            M("By yourself", "It can also mean without help, like German *selbst*: *Ivan to radi sam*, Ivan does it himself."),
        ]),
      goal="Order it without sugar"),
    P("adj-i", "With my sister, with a big dog", "In the instrumental, adjectives take -om with feminine nouns and -im with all others: s mojom sestrom, s mojim bratom, velikim nožem.",
      T("In the instrumental, adjectives rhyme with feminine nouns, **-om** and **-om**. With the others, they take **-im**:",
        table=[["s moj**om** sestr**om**", "with my sister"], ["topl**om** vod**om**", "with warm water"], ["s moj**im** brat**om**", "with my brother"], ["velik**im** nož**em**", "with a big knife"]],
        q=Q("Goran pleše s ___ sestrom.", ["mojom", "mojim"], "mojom", "sestra is feminine: moj**om** sestr**om**.", en="Goran is dancing with my sister."),
        more=[
            M("The complete adjective, for one thing", table=[["", "feminine", "masculine, neuter"], ["N", "nov**a**", "nov**i**, nov**o**"], ["A", "nov**u**", "= N, or nov**og**"], ["G", "nov**e**", "nov**og**"], ["DL", "nov**oj**", "nov**om**"], ["I", "nov**om**", "nov**im**"]]),
            M("Where -im comes from", "*nj**im*** and *velik**im***, *nj**om*** and *velik**om***: the pronoun is inside the adjective, as you saw in chapter 22."),
        ]),
      T("Careful: *u starom autu* is DL, and there -om is masculine. The instrumental is star**im** aut**om**.",
        q=Q("*Goran travels on a small ship.* Goran putuje ___ brodom.", ["malim", "malom"], "malim", "How does he travel? mal**im** brod**om**. *na malom brodu* would say where he is."),
        more=[
            M("Three endings that look alike", table=[["-om", "u star**om** autu", "DL, masculine"], ["-om", "star**om** cestom", "I, feminine"], ["-im", "star**im** autom", "I, masculine"]]),
            M("Let the noun decide", "If you hear *-om* on the adjective, wait for the noun: *-om* again means instrumental, *-u* means DL."),
        ]),
      goal="Show who you're with"),
], {
    "title": "With, by and without",
    "paragraphs": [
        "The instrumental (I). Tools and transport: only the ending. Pišem olovkom. Putujem vlakom.",
        "Company, and things that go together: s and the ending. s Anom, kava s mlijekom. sa before s, z, š, ž and in sa mnom.",
        "Endings: -a becomes -om. All others add -om, or -em after č, ć, š, ž, đ, j and c: autom, nožem. Nouns in -e just add -m: morem.",
        "Nouns like noć take -i: noći. Some words went their own way: putem means on the way.",
        "bez is without, and takes the genitive: bez mlijeka.",
        "Adjectives: -om with feminine nouns, -im with the others.",
    ],
    "table": {"head": ["who, what", "instrumental", "bez + genitive"], "rows": [
        ["moja sestra", "s mojom sestrom", "bez moje sestre"], ["moj brat", "s mojim bratom", "bez mog brata"], ["mlijeko", "s mlijekom", "bez mlijeka"],
        ["nož", "nožem", "bez noža"], ["ja", "sa mnom", "bez mene"], ["ti", "s tobom", "bez tebe"], ["on", "s njim", "bez njega"], ["ona", "s njom", "bez nje"]]},
    "examples": ["Pišem olovkom.", "Idem na posao autom.", "Živim s bratom.", "Pijem čaj bez šećera."],
}, [
    S("Pišem olovkom.", "I'm writing with a pencil.", "tools", pick=("olovkom", ["olovkom", "olovku", "olovka"]), mean=["I'm writing about a pencil."], wrong=["olovku", "Piše"]),
    S("Ana jede juhu žlicom.", "Ana is eating soup with a spoon.", "tools", pick=("žlicom", ["žlicom", "žlicu", "žlica"]), mean=("Ana is looking for a soup spoon.", "Ana is looking for a soup bowl.")),
    S("Peremo auto vodom.", "We're washing the car with water.", "tools", pick=("vodom", ["vodom", "vodu", "vode"]), mean=["There's water in the car.", "We're driving the car into the water."]),
    S("Baka otvara vrata nogom.", "Grandma is opening the door with her foot.", "tools", pick=("nogom", ["nogom", "nogu", "noga"]), mean=["Grandma has her foot in the door."]),
    S("Luka jede tortu rukom.", "Luka is eating cake with his hand.", "tools", pick=("rukom", ["rukom", "ruku", "ruci"]), alt=["Luka jede kolač rukom."], mean=["Luka has cake in his hand."]),
    S("Režem kruh nožem.", "I'm cutting bread with a knife.", "tools", bite=2, pick=("nožem", ["nožem", "nož", "nožom"]), mean=["The knife is in the bread."],
      why="A knife is what you cut with, so it stands in the instrumental. After č, ć, š, ž, đ, j and c, it's **-em**, not -om: nož → **nožem**."),
    S("Baka reže tortu nožem.", "Grandma is cutting the cake with a knife.", "tools", bite=2, pick=("tortu", ["tortu", "tortom", "torta"]), alt=["Baka reže kolač nožem."], mean=["Grandma is eating the cake with a spoon."]),
    S("Otvaram vrata ključem.", "I'm opening the door with a key.", "tools", bite=2, pick=("ključem", ["ključem", "ključ", "ključom"]), mean=["The key is in the door.", "I'm closing the door with a key."],
      why="A key is what you open the door with, so it stands in the instrumental. After č, ć, š, ž, đ, j and c, it's **-em**, not -om: ključ → **ključem**."),
    S("Čime pišeš?", "What are you writing with? (to a friend)", "tools", bite=2, pick=("Čime", ["Čime", "Što", "Čega"]), mean=["What are you writing? (to a friend)"], wrong=["Što", "piše"]),
    S("Goran otvara pivo nožem.", "Goran is opening a beer with a knife.", "tools", bite=2, pick=("pivo", ["pivo", "pivom", "piva"]), mean=["Goran is opening the door with a key."]),
    # By
    S("Putujemo vlakom.", "We're travelling by train.", "by", pick=("vlakom", ["vlakom", "vlak", "vlaka"]), alt=["Mi putujemo vlakom."], mean=["We're waiting for the train."], wrong=["vlak", "Putuje"]),
    S("Idem na posao autom.", "I go to work by car.", "by", pick=("autom", ["autom", "auto", "autu"]), alt=["Vozim se na posao autom.", "Na posao se vozim autom."], mean=["I'm working in the car."]),
    S("Ana ide na posao biciklom.", "Ana goes to work by bike.", "by", pick=("biciklom", ["biciklom", "bicikl", "biciklu"]), mean=["Ana needs a bike for work."]),
    S("Idemo na Hvar brodom.", "We're going to the island of Hvar by ship.", "by", pick=("brodom", ["brodom", "brod", "brodu"]), mean=["The ship is coming from the island of Hvar."]),
    S("Luka ide u školu autobusom.", "Luka goes to school by bus.", "by", pick=("autobusom", ["autobusom", "autobus", "autobusa"]), mean=["Luka is waiting for the school bus."]),
    S("Putujete li avionom?", "Are you travelling by plane? (polite)", "by", pick=("avionom", ["avionom", "avion", "avionu"]), mean=["Are you waiting for the plane? (polite)", "Are you travelling by ship? (polite)"]),
    S("Baka ide pješke.", "Grandma is going on foot.", "by", pick=("ide", ["ide", "idu", "idem"]), alt=["Baka ide pješice."], mean=["Grandma is going by bus."], wrong=["idu", "autobusom"]),
    # With
    S("Idem u kino s Anom.", "I'm going to the cinema with Ana.", "with", pick=("Anom", ["Anom", "Ane", "Anu"]), mean=["I'm at the cinema with Ana."], sense=WITH),
    S("Živim s bratom.", "I live with my brother.", "with", pick=("bratom", ["bratom", "brata", "bratu"]), alt=["Živim s mojim bratom.", "Živim sa svojim bratom."], mean=["I live near my brother."], sense=WITH, wrong=["brata", "Živi"]),
    S("Ivan pleše sa sestrom.", "Ivan is dancing with his sister.", "with", pick=("sestrom", ["sestrom", "sestre", "sestru"]), alt=["Ivan pleše sa svojom sestrom."], mean=["Ivan is dancing for his sister."], sense=WITH),
    S("Razgovaram s mamom.", "I'm talking to Mom.", "with", pick=("mamom", ["mamom", "mame", "mami"]), alt=["Pričam s mamom.", "Razgovaram s mojom mamom."], mean=["Mom is waiting for me."], sense=WITH, wrong=["mami", "Razgovara"]),
    S("Goran putuje s prijateljem.", "Goran is travelling with a friend.", "with", pick=("prijateljem", ["prijateljem", "prijatelja", "prijatelju"]), mean=["Goran is travelling to a friend's place."], sense=WITH),
    S("Kavu s mlijekom, molim.", "A coffee with milk, please.", "with", bite=2, pick=("mlijekom", ["mlijekom", "mlijeka", "mlijeko"]), alt=["Jednu kavu s mlijekom, molim.", "Molim kavu s mlijekom.", "Molim jednu kavu s mlijekom.", "Kavu s mlijekom, molim Vas.", "Jednu kavu s mlijekom, molim Vas."], mean=["A coffee and a milk, please.", "A tea with milk, please."], sense=WITH),
    S("Želim čaj sa šećerom.", "I want tea with sugar.", "with", bite=2, pick=("šećerom", ["šećerom", "šećera", "šećer"]), mean=["I want tea and cake."], sense=WITH),
    S("S kim živiš?", "Who do you live with? (to a friend)", "with", bite=2, pick=("kim", ["kim", "koga", "tko"]), mean=["Where do you live? (to a friend)"], sense=WITH),
    S("S kim ideš na koncert?", "Who are you going to the concert with? (to a friend)", "with", bite=2, pick=("kim", ["kim", "koga", "kome"]), mean=["Who's going to the concert?"], sense=WITH),
    # With me
    S("Ideš li sa mnom?", "Are you coming with me? (to a friend)", "with-me", pick=("mnom", ["mnom", "mene", "meni"]), alt=["Dolaziš li sa mnom?"], mean=["Am I coming with you? (to a friend)"], sense=WITH),
    S("Volim plesati s tobom.", "I love dancing with you. (to a friend)", "with-me", pick=("tobom", ["tobom", "tebe", "tebi"]), mean=["You love dancing with me. (to a friend)"], sense=WITH),
    S("Ana živi s njim.", "Ana lives with him.", "with-me", pick=("njim", ["njim", "njega", "njom"]), mean=["Ana lives at our place."], sense=WITH),
    S("Razgovaram s njom.", "I'm talking to her.", "with-me", pick=("njom", ["njom", "nje", "njoj"]), alt=["Pričam s njom."], mean=["I'm talking to him."], sense=WITH, wrong=["njoj", "Razgovara"]),
    S("Fleka se igra sa mnom.", "Fleka is playing with me.", "with-me", pick=("sa", ["sa", "s", "za"]), alt=["Fleka se sa mnom igra."], mean=("I'm playing with Fleka's ball.", "I'm playing with Fleka's toy."), sense=WITH),
    S("Baka putuje s nama.", "Grandma is travelling with us.", "with-me", bite=2, pick=("nama", ["nama", "nas", "nam"]), mean=["We're travelling to Grandma's."], sense=WITH),
    S("Idemo s vama.", "We're going with you. (polite)", "with-me", bite=2, pick=("vama", ["vama", "vas", "vam"]), mean=("You're going with us. (polite)", "You're coming with me. (polite)"), sense=WITH, wrong=["vas", "Ide"]),
    S("Ne razgovaram s njima.", "I'm not talking to them.", "with-me", bite=2, pick=("njima", ["njima", "njih", "im"]), alt=["Ne pričam s njima."], mean=["I'm not talking to him."], sense=WITH),
    S("Tko ide s nama?", "Who's coming with us?", "with-me", bite=2, pick=("nama", ["nama", "nas", "nam"]), alt=["Tko dolazi s nama?"], mean=["Who are we going with?"], sense=WITH),
    # Without
    S("Pijem čaj bez šećera.", "I drink tea without sugar.", "without", pick=("šećera", ["šećera", "šećer", "šećerom"]), mean=["I drink tea with sugar."]),
    S("Kavu bez mlijeka, molim.", "A coffee without milk, please.", "without", pick=("mlijeka", ["mlijeka", "mlijeko", "mlijekom"]), alt=["Jednu kavu bez mlijeka, molim.", "Molim kavu bez mlijeka.", "Molim jednu kavu bez mlijeka.", "Kavu bez mlijeka, molim Vas.", "Jednu kavu bez mlijeka, molim Vas."], mean=["A coffee with milk, please."]),
    S("Ne idem bez tebe.", "I'm not going without you. (to a friend)", "without", pick=("tebe", ["tebe", "te", "tobom"]), mean=("You're not going without me. (to a friend)", "You're not going without us. (to a friend)")),
    S("Ana putuje bez Ivana.", "Ana is travelling without Ivan.", "without", pick=("Ivana", ["Ivana", "Ivanom", "Ivanu"]), mean=["Ana is travelling with Ivan."]),
    S("Goran je vani bez jakne.", "Goran is outside without a jacket.", "without", pick=("jakne", ["jakne", "jaknom", "jaknu"]), alt=["Goran je bez jakne vani."], mean=["Goran's jacket is outside."]),
    S("Ana živi sama.", "Ana lives alone.", "without", bite=2, pick=("sama", ["sama", "sami", "samo"]), mean=["Ana lives only here."]),
    S("Ivan živi sam.", "Ivan lives alone.", "without", bite=2, pick=("sam", ["sam", "sama", "samo"]), alt=["Ivan sam živi."], mean=["I live with Ivan."], sense=ALONE),
    S("Baka putuje sama.", "Grandma is travelling alone.", "without", bite=2, pick=("sama", ["sama", "sami", "samo"]), mean=["Only Grandma is travelling."]),
    S("Jeste li sami?", "Are you alone? (polite)", "without", bite=2, pick=("sami", ["sami", "sam", "samo"]), mean=["Am I alone?", "Are you tired? (polite)"]),
    # Adjectives
    S("Ana putuje s mojim bratom.", "Ana is travelling with my brother.", "adj-i", pick=("mojim", ["mojim", "mojom", "mog"]), mean=["My brother is travelling to Ana's."], sense=WITH),
    S("Goran pleše s mojom sestrom.", "Goran is dancing with my sister.", "adj-i", pick=("mojom", ["mojom", "mojim", "moje"]), mean=["My sister is dancing with my brother."], sense=WITH),
    S("Pišem crvenom olovkom.", "I'm writing with a red pencil.", "adj-i", pick=("crvenom", ["crvenom", "crvenim", "crvenu"]), mean=["I have a red pencil.", "I'm writing with a black pencil."]),
    S("Baka reže kruh velikim nožem.", "Grandma is cutting bread with a big knife.", "adj-i", pick=("velikim", ["velikim", "velikom", "veliki"]), mean=["Grandma is cutting a big loaf of bread."]),
    S("Perem ruke toplom vodom.", "I'm washing my hands with warm water.", "adj-i", pick=("toplom", ["toplom", "toplim", "toplu"]), mean=["The water is warm.", "I'm washing my hands with cold water."]),
    S("Putujemo malim brodom.", "We're travelling on a small ship.", "adj-i", pick=("malim", ["malim", "malom", "mali"]), alt=["Putujemo na malom brodu."], mean=["We have a small ship."]),
    S("Volim kavu s toplim mlijekom.", "I like coffee with warm milk.", "adj-i", pick=("toplim", ["toplim", "toplom", "toplo"]), mean=["I like warm coffee with milk."], sense=WITH),
    # Practice
    X("Fleka putuje vlakom bez karte.", "Fleka is travelling by train without a ticket.", "without by", pick=("karte", ["karte", "kartu"]), alt=["Fleka bez karte putuje vlakom."], mean=["Fleka is buying a train ticket."]),
    X("Idemo u Split noćnim vlakom.", "We're taking the night train to Split.", "adj-i by", pick=("noćnim", ["noćnim", "noćni"]), alt=["Putujemo u Split noćnim vlakom."], mean=["The night train is coming from Split."]),
    X("S kim si bila u kinu?", "Who were you at the cinema with? (to a woman)", "with", bite=2, pick=("kim", ["kim", "koga"]), mean=["Who was at the cinema?"], sense=WITH),
    X("Jučer sam razgovarala s njim.", "I talked to him yesterday. (a woman speaking)", "with-me", pick=("njim", ["njim", "njega"]), alt=["Jučer sam s njim razgovarala.", "Razgovarala sam s njim jučer.", "S njim sam razgovarala jučer.", "Razgovarala sam jučer s njim."], mean=["I saw him yesterday. (a woman speaking)", "I talked to her yesterday. (a woman speaking)"], sense=WITH),
    X("Čaj sa šećerom, bez mlijeka.", "Tea with sugar, without milk.", "without with", pick=("mlijeka", ["mlijeka", "mlijekom"]), alt=["Čaj sa šećerom, ali bez mlijeka.", "Čaj sa šećerom i bez mlijeka.", "Čaj bez mlijeka, sa šećerom."], mean=["Tea with milk, without sugar."], sense=WITH),
    X("Volim putovati sama.", "I love travelling alone. (a woman speaking)", "without", bite=2, pick=("putovati", ["putovati", "putujem"]), mean=["I'm travelling alone. (a woman speaking)", "I love working alone. (a woman speaking)"]),
    X("Tvoj brat igra šah s mojim tatom.", "Your brother is playing chess with my dad. (to a friend)", "adj-i", pick=("mojim", ["mojim", "mojom"]), alt=["Tvoj brat s mojim tatom igra šah."], mean=["My dad is playing chess with your friend. (to a friend)", "Your brother is playing chess with my sister. (to a friend)"], sense=WITH),
    X("Goran jede sladoled velikom žlicom.", "Goran is eating ice cream with a big spoon.", "adj-i", pick=("velikom", ["velikom", "velikim"]), mean=["Goran is eating a big ice cream."]),
], Story("S kim putuje Fleka?", "Who is Fleka travelling with?",
    L("ana", "Sutra idemo na more! Idemo vlakom.", "We're going to the seaside tomorrow! We're going by train."),
    L("ivan", "S kim ideš?", "Who are you going with?", sense=WITH),
    L("ana", "S Flekom i s bakom.", "With Fleka and with Grandma.", sense=WITH,
      ask=("How many are going, with Ana?", ["three", "two"], "three", "Ana, **s Flekom** and **s bakom**.")),
    L("ivan", "A ja? Ideš na more bez mene?", "And me? You're going to the seaside without me?"),
    L("ana", "Ti voliš biti sam.", "You love being alone.", sense=ALONE),
    L("ivan", "Ne! Ja volim plivati s vama!", "No! I love swimming with you!", sense=WITH),
    L("baka", "Gdje je Fleka? Vlak odlazi!", "Where's Fleka? The train is leaving!",
      ask=("Who's missing?", ["Fleka", "Ivan"], "Fleka", "**Gdje je Fleka?** Grandma can't see him.")),
    L(None, "Fleka putuje sam, avionom.", "Fleka is travelling alone, by plane.", sense=ALONE),
))

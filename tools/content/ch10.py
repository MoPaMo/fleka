"""EC 10: gender. Adjectives after je and before the noun, feminine nouns without -a, very and too."""
from fleka import (J, BITE, L, P, Q, S, Story, T, X, adj, chapter, decoys, means, noun_a, noun_alive, noun_thing, senses, verbs)

for lemma, a, g, dl in [("soba", "sobu", "sobe", "sobi"), ("salata", "salatu", "salate", "salati")]:
    noun_a(lemma, a, g, dl)
for lemma, g, dl in [
    ("stol", "stola", "stolu"), ("most", "mosta", "mostu"), ("hotel", "hotela", "hotelu"), ("hrast", "hrasta", "hrastu"),
    ("jezero", "jezera", "jezeru"), ("selo", "sela", "selu"), ("obitelj", "obitelji", "obitelji"),
    ("večer", "večeri", "večeri"), ("riječ", "riječi", "riječi"), ("ljubav", "ljubavi", "ljubavi"), ("noć", "noći", "noći"),
]:
    noun_thing(lemma, g, dl)
for word in ["velik", "nov", "poznat", "zdrav", "visok", "svjež", "slan", "dubok", "star", "skup", "jeftin", "dalek",
             "spor", "dug", "gotov", "slijep", "preskup", "lijep"]:
    adj(word)
adj("mali", skip=("malo",))
adj("jak", skip=("jako",))
adj("pun", skip=("puno",))
adj("hladan", "hladn")
adj("topao", "topl")
verbs("rasti raste")
means("""
ali: but
soba: room
velik: big
nov: new
mali: small, little
star: old
zdrav: healthy
visok: tall, high
poznat: well-known
jak: strong
slan: salty
lijep: nice, beautiful
salata: salad, lettuce
svjež: fresh
hladan: cold
topao: warm
dubok: deep
jezero: lake
selo: village
skup: expensive
jeftin: cheap
dalek: far
otvoreno: open (on a sign)
zatvoreno: closed (on a sign)
stol: table
spor: slow
gotov: ready, done
most: bridge
dug: long
hotel: hotel
pun: full
hrast: oak
obitelj: family
večer: evening
riječ: word
slijep: blind
rasti: to grow
dosta: quite
strašno: terribly
preskup: too expensive
""")
senses("""
malo² > mali: small, little
""")
decoys("""
velika > nova
velik > nov
veliko > novo
nova: stara
nov: star
novo: staro
mala > velika
zdrava > visoka
zdrav > visok
visok > star
visoka > stara
hladno > toplo
dosta > malo
strašno > dosta
jako > malo
skupo: jeftino
duga > nova
spor > nov
otvoreno: zatvoreno
""")

CH = chapter(10, [
    P("fem", "Feminine: the adjective gets -a", "A noun in -a is feminine, and its adjective ends in -a too: Kuća je nova.",
      T("Every noun has a **gender**: feminine, neuter or masculine. Its last letter usually tells you which. Nouns in **-a** are feminine.",
        "An adjective copies the gender. With a feminine noun, it ends in **-a** too. *velik* is big, *nov* is new:",
        table=[["kuć**a**", "Kuća je nov**a**.", "The house is new."], ["sob**a**", "Soba je velik**a**.", "The room is big."],
               ["majic**a**", "Majica je nov**a**.", "The T-shirt is new."]],
        de="Das Haus ist **groß**: after *ist*, German adjectives never change. Croatian ones always do.",
        q=Q("*knjiga* is a book. Knjiga je ___.", ["nova", "nov"], "nova",
            "Nouns in -a are feminine, and the adjective copies them: -a, -a.", en="The book is new.")),
      BITE,
      T("It works for people too. The ending already shows that it's a woman, so you leave out *she*:",
        table=[["Zdrav**a** je.", "She's healthy."], ["Visok**a** je.", "She's tall."]],
        q=Q("*Visoka je.* Who is tall?", ["a woman", "a man"], "a woman", "-a means feminine, so there's no need to say ona.")),
      goal="Describe a house"),
    P("neut", "Neuter: the adjective gets -o", "A noun in -o or -e is neuter, and its adjective ends in -o: Selo je staro. After č, ć, š, ž, đ, j it ends in -e: svježe.",
      T("Nouns in **-o** and **-e** are **neuter**. The adjective ends in **-o** with both of them:",
        table=[["piv**o**", "Pivo je hladn**o**.", "The beer is cold."], ["mor**e**", "More je topl**o**.", "The sea is warm."]],
        de="das Bier, das Meer: *das* is a good guess for most of them.",
        q=Q("*selo* is a village. Selo je ___.", ["staro", "stara"], "staro",
            "Nouns in -o and -e are neuter, and the adjective ends in -o. That's also the form in Hladno je.", en="The village is old.")),
      BITE,
      T("If an adjective ends in **č, ć, š, ž, đ** or **j**, its neuter form takes **-e** instead of -o. **svjež**, fresh, is one of them:",
        examples=["Mlijeko je svježe."],
        q=Q("*voće* is fruit. Voće je ___.", ["svježe", "svježo"], "svježe", "ž is one of those letters: svjež**e**.", en="The fruit is fresh.")),
      T("Signs often have just one word, a neuter adjective. The *this is* before it is left out:", examples=["Otvoreno.", "Zatvoreno."],
        q=Q("The bakery sign says *Zatvoreno*. Can you buy bread?", ["no", "yes"], "no", "zatvoreno is closed.")),
      goal="Describe the sea"),
    P("masc", "Masculine: no ending", "A noun in a consonant is masculine, and after je its adjective has no ending: Stol je velik.",
      T("Nouns that end in a **consonant** are **masculine**. After *je*, their adjective has **no ending**, so it looks just like in the dictionary:",
        table=[["stol", "Stol je velik.", "The table is big."], ["vlak", "Vlak je spor.", "The train is slow."]],
        q=Q("*most* is a bridge. Most je ___.", ["nov", "nova"], "nov",
            "Nouns in a consonant are masculine, so the adjective has no ending: nov.", en="The bridge is new.")),
      BITE,
      T("It's the same with men: **Visok je.** He's tall. **tata** ends in -a, but he's a man, so his adjective has no ending either: Tata je zdrav.",
        examples=["Visok je.", "Tata je zdrav."],
        q=Q("*He's healthy.*", ["Zdrav je.", "Zdrava je."], "Zdrav je.", "No ending: masculine.")),
      T("**auto** is an exception. It ends in -o, but it's masculine, so its adjective has no ending: Auto je **nov**.", examples=["Auto je nov."],
        de="German says das Auto, Croatian *der* Auto.",
        q=Q("Auto je ___.", ["star", "staro"], "star", "auto counts as masculine.", en="The car is old.")),
      goal="Describe a table"),
    P("i-nouns", "Feminine without -a", "A few feminine nouns end in a consonant: noć, večer, obitelj, ljubav, riječ. Their adjective still ends in -a: Noć je duga.",
      T("A few nouns end in a consonant but are **feminine**. The noun doesn't show it, only the adjective does, with its **-a**. The most common are noć, obitelj, večer (evening), ljubav (love) and riječ (word):",
        table=[["noć", "Noć je dug**a**.", "The night is long."], ["obitelj", "Obitelj je velik**a**.", "The family is big."]],
        de="**die** Nacht, **die** Liebe, **die** Familie: for these, German is often a good guide. Not for večer and riječ: **der** Abend, **das** Wort.",
        q=Q("*The word is new.* Riječ je ___.", ["nova", "nov"], "nova",
            "riječ is one of the feminine nouns without -a, so the adjective gets its -a.")),
      goal="Talk about family"),
    P("before", "A new car: before the noun", "Before the noun, a masculine adjective usually adds -i: novi auto. Feminine and neuter stay: nova kuća, hladno pivo.",
      T("An adjective can also stand **before** its noun, as in *a new car*. Feminine and neuter keep the endings you know. Only the masculine changes: it usually adds **-i**:",
        table=[["Kuća je nova.", "nov**a** kuća"], ["Pivo je hladno.", "hladn**o** pivo"], ["Auto je nov.", "nov**i** auto"]],
        de="ein neu**es** Haus, ein neu**er** Wagen: here German adds endings as well.",
        q=Q("*a big table*", ["veliki stol", "velika stol"], "veliki stol",
            "Only the masculine changes: before its noun it usually gets -i.")),
      T("You'll also hear it without the -i, as in *nov auto*. That isn't wrong, just less common. **mali** (small) is special, because it always has its -i: Stol je mali.",
        q=Q("*my little brother*", ["mali brat", "malo brat"], "mali brat", "brat is masculine: mali brat.")),
      goal="Show off your car"),
    P("very", "Very, quite, too", "jako, dosta, stvarno and strašno go right before the adjective and never change. pre- means too: preskup.",
      T("Words for *how much* stand right before the adjective and **never change**. Only the adjective copies the noun. You know **jako**, very. **dosta** is *quite*, **strašno** is *terribly*:",
        table=[["Jezero je **dosta** duboko.", "The lake is quite deep."],
               ["Vlak je **strašno** spor.", "The train is terribly slow."]],
        q=Q("*The house is very big.*", ["Kuća je jako velika.", "Kuća je jaka velika."], "Kuća je jako velika.", "Only the adjective agrees. jako never changes. (jaka is *strong*.)")),
      BITE,
      T("*Too* is **pre-** again, as in prevruće. It's glued to the front, and the ending still copies the noun:", table=[["skup", "expensive"], ["**pre**skup", "too expensive"]],
        q=Q("*The wine is too expensive.*", ["Vino je preskupo.", "Vino je preskup."], "Vino je preskupo.", "pre- goes in front, and the ending still agrees: vino, preskupo.")),
      goal="Say it's too expensive"),
], {
    "title": "Gender",
    "paragraphs": [
        "Nouns in -a are feminine, nouns in -o or -e neuter, nouns ending in a consonant masculine.",
        "Exceptions: tata, Luka and auto are masculine; noć, ljubav, obitelj, večer, riječ and sol are feminine.",
        "Adjectives copy the gender: Riba je velika. Pivo je hladno. Stol je velik. Before a noun, masculine usually adds -i: veliki stol.",
        "jako, dosta, stvarno and strašno go before the adjective; pre- means too: preskup.",
    ],
    "table": {"head": ["", "feminine", "neuter", "masculine"], "rows": [
        ["noun", "riba", "pivo", "stol"], ["X is big", "velika", "veliko", "velik"],
        ["big X", "velika riba", "veliko pivo", "veliki stol"]]},
    "examples": ["Riba je velika.", "Pivo je hladno.", "Stol je velik.", "Velika riba jede kruh."],
}, [
    # Feminine
    S("Kuća je nova.", "The house is new.", "fem", pick=("nova", ["nova", "nov", "novo"])),
    S("Soba je velika.", "The room is big.", "fem", pick=("velika", ["velika", "velik", "veliko"])),
    S("Soba je mala.", "The room is small.", "fem", pick=("mala", ["mala", "mali", "malo"])),
    S("Kuća je stara.", "The house is old.", "fem", chip=("star", "a", ["a", "o", "i"])),
    S("Riba je velika.", "The fish is big.", "fem", pick=("velika", ["velika", "velik", "veliko"])),
    S("Knjiga je stara.", "The book is old.", "fem", pick=("stara", ["stara", "star", "staro"])),
    S("Zdrava je.", "She's healthy.", "fem", bite=2, mean=["He's healthy."], wrong=["Zdrav", "Visoka"],
      ask=[("Who is it?", ["a woman", "a man"], "a woman", "-a means feminine.")]),
    S("Visoka je.", "She's tall.", "fem", bite=2, mean=["He's tall."], wrong=["Visok", "Mala"]),
    S("Ana je zdrava.", "Ana is healthy.", "fem", bite=2, pick=("zdrava", ["zdrava", "zdrav", "zdravo"]), mean=["Ana is sick."]),
    S("Mama je visoka.", "Mom is tall.", "fem", bite=2, pick=("visoka", ["visoka", "visok", "visoko"])),
    # Neuter
    S("Pivo je hladno.", "The beer is cold.", "neut", pick=("hladno", ["hladno", "hladan", "hladna"])),
    S("More je toplo.", "The sea is warm.", "neut", mean=["The sea is cold."], pick=("toplo", ["toplo", "topla", "topao"])),
    S("Selo je staro.", "The village is old.", "neut", pick=("staro", ["staro", "star", "stara"])),
    S("Jezero je veliko.", "The lake is big.", "neut", pick=("veliko", ["veliko", "velika", "velik"])),
    S("Selo je malo.", "The village is small.", "neut", mean=["The village is big."], pick=("malo", ["malo", "mala", "mali"]), sense={"malo": "malo²"}),
    S("Mlijeko je svježe.", "The milk is fresh.", "neut", bite=2, pick=("svježe", ["svježe", "svježo", "svjež"])),
    S("Voće je svježe.", "The fruit is fresh.", "neut", bite=2, chip=("svjež", "e", ["e", "o", "a"])),
    S("Otvoreno.", "Open (on a sign).", "neut", bite=2, mean=["Closed (on a sign).", "Sold out (on a sign)."]),
    S("Zatvoreno.", "Closed (on a sign).", "neut", bite=2, mean=["Open (on a sign).", "Sold out (on a sign)."]),
    # Masculine
    S("Stol je velik.", "The table is big.", "masc", pick=("velik", ["velik", "velika", "veliko"])),
    S("Vlak je spor.", "The train is slow.", "masc", pick=("spor", ["spor", "spora", "sporo"])),
    S("Stol je nov.", "The table is new.", "masc", pick=("nov", ["nov", "nova", "novo"])),
    S("Ručak je gotov.", "Lunch is ready.", "masc", pick=("gotov", ["gotov", "gotova", "gotovo"]), mean=["Lunch isn't ready yet.", "Supper is ready."]),
    S("Pas je velik.", "The dog is big.", "masc", pick=("velik", ["velik", "velika", "veliko"])),
    S("Visok je.", "He's tall.", "masc", bite=2, mean=["She's tall."], wrong=["Visoka", "Star"],
      ask=[("Who is it?", ["a man", "a woman"], "a man", "No ending means masculine.")]),
    S("Tata je zdrav.", "Dad is healthy.", "masc", bite=2, pick=("zdrav", ["zdrav", "zdrava"]),
      why="tata ends in -a, but he's a man: zdrav."),
    S("Auto je nov.", "The car is new.", "masc", bite=2, pick=("nov", ["nov", "nova", "novo"]), why="auto ends in -o but is masculine: nov."),
    S("Goran je visok.", "Goran is tall.", "masc", bite=2, pick=("visok", ["visok", "visoka"])),
    # Feminine without -a
    S("Noć je duga.", "The night is long.", "i-nouns", pick=("duga", ["duga", "dug", "dugo"])),
    S("Obitelj je velika.", "The family is big.", "i-nouns", pick=("velika", ["velika", "velik", "veliko"])),
    S("Večer je topla.", "The evening is warm.", "i-nouns", pick=("topla", ["topla", "topao", "toplo"])),
    S("Riječ je duga.", "The word is long.", "i-nouns", wrong=["dug"]),
    S("Ljubav je slijepa.", "Love is blind.", "i-nouns", pick=("slijepa", ["slijepa", "slijep", "slijepo"]), mean=["Love is deep.", "The dog is blind."]),
    S("Noć je topla.", "The night is warm.", "i-nouns", chip=("topl", "a", ["a", "o", "i"])),
    # Before the noun
    S("Vozim novi auto.", "I'm driving a new car.", "before", pick=("novi", ["novi", "nova", "novo"]), alt=["Vozim nov auto."]),
    S("Pijem hladno pivo.", "I'm drinking a cold beer.", "before", pick=("hladno", ["hladno", "hladni", "hladna"])),
    S("Nova kuća je velika.", "The new house is big.", "before", wrong=["Novi"]),
    S("Mali brat spava.", "My little brother is sleeping.", "before", pick=("Mali", ["Mali", "Mala", "Malo"]), alt=["Moj mali brat spava."]),
    S("Velika riba jede kruh.", "The big fish is eating bread.", "before", pick=("Velika", ["Velika", "Veliki", "Veliko"])),
    S("Trebam novi stol.", "I need a new table.", "before", pick=("novi", ["novi", "nova", "novu"]), alt=["Trebam nov stol."]),
    S("Stari vlak je spor.", "The old train is slow.", "before", pick=("Stari", ["Stari", "Stara", "Staro"]), alt=["Star vlak je spor."]),
    # Very, quite, too
    S("Riba je jako velika.", "The fish is very big.", "very", mean=["The fish is quite big."], wrong=["velik"]),
    S("Vlak je strašno spor.", "The train is terribly slow.", "very", mean=["The train is very fast."], wrong=["spora"]),
    S("Jezero je dosta duboko.", "The lake is quite deep.", "very", mean=["The lake is very deep."], wrong=["dubok"]),
    S("Kuća je stvarno stara.", "The house is really old.", "very", wrong=["star"], mean=["The house is really new."]),
    S("Vino je preskupo.", "The wine is too expensive.", "very", bite=2, pick=("preskupo", ["preskupo", "preskup", "preskupa"]), mean=["The wine is too cheap."]),
    S("Auto je preskup.", "The car is too expensive.", "very", bite=2, pick=("preskup", ["preskup", "preskupa", "preskupo"]), mean=["The car is very expensive."]),
    S("Restoran nije preskup.", "The restaurant isn't too expensive.", "very", bite=2, mean=["The restaurant is too expensive."]),
    # Practice
    X("Knjiga je poznata.", "The book is well-known.", "fem", chip=("poznat", "a", ["a", "o", "i"]), mean=["The book is new.", "The movie is well-known."]),
    X("Plaža je jako lijepa.", "The beach is very nice.", "very fem", wrong=["lijep"], mean=["The beach is quite nice."]),
    X("Kava je jaka.", "The coffee is strong.", "fem", pick=("jaka", ["jaka", "jak"]), mean=["The coffee is weak."]),
    X("Salata je svježa.", "The salad is fresh.", "fem", pick=("svježa", ["svježa", "svjež", "svježe"])),
    X("Pizza je slana.", "The pizza is salty.", "fem", wrong=["slan", "hladna"], mean=["The pizza is cold."]),
    X("Jezero je duboko.", "The lake is deep.", "neut", pick=("duboko", ["duboko", "dubok", "duboka"])),
    X("Vino je skupo.", "The wine is expensive.", "neut", chip=("skup", "o", ["o", "a", "i"]), mean=["The wine is cheap."]),
    X("Pivo je jeftino.", "The beer is cheap.", "neut", mean=["The beer is expensive."]),
    X("Selo je daleko.", "The village is far away.", "neut", wrong=["dalek", "veliko"], mean=["The village is very old."]),
    X("Most je dug.", "The bridge is long.", "masc", pick=("dug", ["dug", "duga", "dugo"])),
    X("Hotel je pun.", "The hotel is full.", "masc", pick=("pun", ["pun", "puna", "puno"]), mean=["The hotel is empty.", "The hotel is new."]),
    X("Restoran nije skup.", "The restaurant isn't expensive.", "masc", pick=("skup", ["skup", "skupa", "skupo"])),
    X("Hrast je star.", "The oak is old.", "masc", wrong=["stara", "nov"]),
    X("Stari hrast još raste.", "The old oak is still growing.", "before", pick=("Stari", ["Stari", "Stara", "Staro"]), alt=["Star hrast još raste."]),
    X("Kava je stvarno jaka.", "The coffee is really strong.", "very", wrong=["jako"], mean=["The coffee is really weak."]),
    X("Večer je lijepa i topla.", "The evening is nice and warm.", "i-nouns", wrong=["topao"], mean=["The evening is nice and cold."]),
    X("Imamo veliki stol.", "We have a big table.", "before", pick=("veliki", ["veliki", "velika", "veliko"]), alt=["Imamo velik stol."]),
    X("Mlijeko nije svježe.", "The milk isn't fresh.", "neut", pick=("svježe", ["svježe", "svježo", "svježa"]), mean=["The milk is fresh."]),
    X("Goran je visok, Ana je mala.", "Goran is tall, Ana is small.", "masc fem", wrong=["visoka"], mean=["Goran is small, Ana is tall."],
      alt=["Goran je visok, a Ana je mala."]),
    # Two sentences in one
    J("Kuća je stara, ali jako lijepa.", "The house is old but very beautiful.", "very fem", pick=("lijepa", ["lijepa", "lijep", "lijepo"]), alt=["Kuća je stara, ali je jako lijepa."], mean=["The house is new but very small."],
      form="kuća is feminine, so both adjectives end in **-a**: stara, lijepa. jako never changes.",
      note="**ali** is *but*, always with a comma in front."),
    J("Auto je nov, ali strašno spor.", "The car is new but awfully slow.", "very masc", pick=("spor", ["spor", "spora", "sporo"]), alt=["Auto je nov, ali je strašno spor."], mean=["The car is old but awfully fast."],
      form="auto is masculine, even though it ends in -o. So its adjectives have no ending here: nov, **spor**."),
    J("Pivo je hladno, ali kava je topla.", "The beer is cold, but the coffee is warm.", "neut fem", "Pivo je hladno.", "Kava je topla.", pick=("hladno", ["hladno", "hladna", "hladan"]), mean=["The beer is warm, but the coffee is cold."]),
], Story("Stara kuća", "The old house",
    L("ivan", "Kuća je velika i stara.", "The house is big and old."),
    L("ana", "Stol je nov. Soba je jako lijepa!", "The table is new. The room is really nice!",
      ask=("What does Ana like?", ["the room", "the price", "the village"], "the room", "Soba je jako lijepa.")),
    L("baka", "Kuća je jako jeftina.", "The house is very cheap."),
    L("ana", "Stvarno? Velika kuća nije skupa?", "Really? A big house, and it isn't expensive?",
      ask=("What is Ana thinking?", ["Something must be wrong with it.", "It's far too expensive.", "It's too small."], "Something must be wrong with it.",
           "Big, nice and very cheap: that's suspicious.")),
    L("baka", "Vlak dolazi svaki dan. Točno u ponoć.", "A train comes every day. At exactly midnight."),
    L(None, "Fleka pjeva. Fleka voli vlak i voli kuću.", "Fleka sings. Fleka loves the train, and he loves the house.",
      ask=("Who won't mind the noise?", ["Fleka", "Ana", "Grandma"], "Fleka", "He sings along with the train.")),
))

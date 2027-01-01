"""EC 20: the genitive: a glass of wine, kod, zbog, bojati se, and my sister's car."""
from fleka import (J, LEX, BITE, L, M, P, Q, S, Story, T, X, adjectives_get_g, chapter, decoys, means, noun_a, noun_thing, show, verbs)

adjectives_get_g()
LEX["moj"] = [["moj", "masc"], ["moja", "fem"], ["moje", "neut, or fem G"], ["moju", "fem A"], ["mog", "A, male person or animal, or G"],
              ["mojeg", "A, male person or animal, or G"], ["mojoj", "fem DL"], ["mom", "masc or neut DL"], ["mojem", "masc or neut DL"]]
for lemma, g, dl in [("kraj", "kraja", "kraju"), ("broj", "broja", "broju"), ("vrh", "vrha", "vrhu"), ("centar", "centra", "centru")]:
    noun_thing(lemma, g, dl)
for lemma, a, g, dl in [("ulica", "ulicu", "ulice", "ulici")]:
    noun_a(lemma, a, g, dl)
verbs("bojati boji")
means("""
kraj: end, edge
broj: number
vrh: top
centar: centre
ulica: street
kod: at someone's place, with
zbog: because of
bojati: to be afraid
""")
show("""
bojati: bojati se (boji se)
centar: centar (centra)
""")
decoys("""
kave: kava
vina > vode
vode > vina
bake > baka
kiše: snijega
sestre > brata
brata > sestre
zbog > kod
kod > zbog
bojim > smijem
boji > smije
kraj > vrh
psa > zubara
""")

CH = chapter(20, [
    P("of", "A glass of wine: of is an ending", "of is an ending, the genitive. Nouns in -a take -e, other masculine and neuter ones -a, feminine ones without -a add -i: šalica kave, čaša vina, kraj filma, kraj noći.",
      T("The **genitive** (G) is a new case. Its first job is *of*, as in a glass *of* water. Croatian has no word for it, the ending does the job. Nouns in **-a** change to **-e**:",
        table=[["voda", "čaša vod**e**", "a glass of water"], ["kava", "šalica kav**e**", "a cup of coffee"],
               ["ulica", "kraj ulic**e**", "the end of the street"]],
        de="das Ende **des** Films, die Farbe **der** Tür: German puts the *of* into the article, Croatian into the noun.",
        q=Q("*kraj* is the end. Kraj ___ je tužan. (knjiga)", ["knjige", "knjigu"], "knjige", "The end *of* the book: knjiga → knjig**e**.",
            en="The end of the book is sad."),
        more=[
            M("What the genitive is for", "In German, it's mostly about who owns something. In Croatian, that's only one of many jobs. It also comes after most prepositions, after amounts and after some verbs. If a small word stands before a noun and you're not sure about the case, the genitive is the best guess."),
            M("Two nouns in a row", "English puts one noun in front of another: *phone number*, *mountain top*, *car key*. Croatian turns them around and puts the second in the genitive:",
              table=[["broj telefona", "phone number"], ["vrh planine", "mountain top"], ["ključ auta", "car key"], ["vlasnik psa", "dog owner"]]),
            M("The second noun never moves", "Whatever happens to the first noun, the one in the genitive stays as it is: *vrh planin**e***, *na vrhu planin**e***, on top of the mountain."),
        ]),
      BITE,
      T("Masculine and neuter nouns take **-a** in the genitive. You know that form from *Imam psa*. But here it's not only for people and animals, things take it too:",
        table=[["vino", "čaša vin**a**", "a glass of wine"], ["film", "kraj film**a**", "the end of the movie"], ["telefon", "broj telefon**a**", "a phone number"]],
        q=Q("*centar* is the centre, *grad* a city. *The city centre*: centar ___.", ["grada", "grad"], "grada", "The centre *of* the city: grad**a**."),
        more=[
            M("Why it looks like Imam psa", "For men and animals, Croatian borrowed the genitive as the accusative long ago. So *psa* is both. Things kept their old accusative without an ending, and for them **-a** always means genitive: *film* as an object, *filma* for *of*."),
            M("Neuter and masculine again", "Both end in **-a**, as both ended in -u in DL. And the short forms are back: *pas – ps**a***, *ručak – ručk**a***, *posao – posl**a***."),
        ]),
      T("That's the whole genitive for a single thing. Only feminine nouns without -a are different. They add **-i**, as they do in DL:",
        table=[["ends in -a", "**-e**", "kava → kav**e**"], ["other masculine", "add **-a**", "film → film**a**"],
               ["neuter", "**-a**", "vino → vin**a**"], ["feminine without -a", "add **-i**", "noć → noć**i**"]],
        title="All the genitive endings",
        q=Q("*the end of love*: kraj ___. (ljubav)", ["ljubavi", "ljubava"], "ljubavi", "ljubav is feminine without -a, so it adds an -i."),
        more=[
            M("Careful with noć", "Its genitive and its DL are the same: *noći*. For nouns like *noć, ljubav, obitelj*, every ending so far has been **-i** or nothing."),
            M("The order in Croatian schools", "Croatians learned their cases as N, G, D, A and so on, and could recite them in their sleep. When schoolbooks changed the order some years ago, many parents were not amused. Fleka uses N, A, G, DL, because the accusative borrows from the forms on either side of it."),
        ]),
      goal="Order a glass of wine"),
    P("kod", "At Grandma's: kod", "kod means at someone's place, or with someone. It takes the genitive: kod bake, kod brata. At home is also kod kuće.",
      T("**kod** means *at someone's place*, so at their home, shop or practice. The noun after it always stands in the **genitive**, even though there's no *of* in English. In everyday speech people also say kod for **going** there: *Idem kod zubara.* The textbook way is *Idem zubaru.*",
        table=[["baka", "Ana je **kod** bak**e**.", "Ana is at Grandma's."],
               ["brat", "Spavam **kod** brat**a**.", "I'm sleeping at my brother's."],
               ["Ivan", "Fleka je **kod** Ivan**a**.", "Fleka is at Ivan's."]],
        de="**bei** der Oma, **beim** Zahnarzt: kod is bei.",
        q=Q("Ivan je kod ___. (zubar)", ["zubara", "zubaru"], "zubara", "At the dentist's is kod and the genitive: zubar**a**.", en="Ivan is at the dentist's."),
        more=[
            M("More than a home", "kod also gives a spot *by* something: *Čekam te kod mosta*, I'm waiting for you by the bridge. French *chez* covers the first meaning, German *bei* both. But careful: *bei* takes the dative, **kod** the genitive."),
            M("Where in the house?", "You don't say whether someone's place is a flat, a house or an office. *Ana je kod Ivana* leaves it open."),
        ]),
      BITE,
      T("**kod kuće** is *at home*. And if a thing is **kod** someone, that person has it right now. It doesn't mean that they own it:",
        table=[["**Kod kuće** sam.", "I'm at home."], ["Ključ je **kod** An**e**.", "Ana has the key."]],
        q=Q("*Telefon je kod mame.* Where is your phone?", ["Mom has it.", "It belongs to Mom."], "Mom has it.", "kod says who has it on them, not who owns it."),
        more=[
            M("Three ways to be at home", table=[["Kod kuće sam.", "right everywhere"], ["Doma sam.", "very common in Croatia"], ["Kući sam.", "in speech, and in Bosnia and Serbia"]]),
            M("Whose, and with whom?", "Ownership and having something on you can be mixed in one sentence: *Tvoj auto je kod Ane.* It's your car, and Ana has it at the moment. For a brother or a house, only *imati* works: *Ana ima brata.*"),
        ]),
      goal="Say whose place"),
    P("because", "Because of the rain, afraid of dogs", "zbog (because of) and bojati se (be afraid of) take the genitive too: zbog kiše. Bojim se psa.",
      T("**zbog** is *because of*. The reason that follows stands in the genitive:",
        table=[["kiša", "**zbog** kiš**e**", "because of the rain"], ["snijeg", "**zbog** snijeg**a**", "because of the snow"]],
        de="**wegen** des Regens: wegen takes the genitive too, at least in good German.",
        q=Q("Ne spavam zbog ___. (kava)", ["kave", "kavu"], "kave", "zbog takes the genitive: kav**e**.", en="I'm not sleeping because of the coffee."),
        more=[
            M("zbog or jer?", "**zbog** goes with a noun, **jer** with a whole sentence. English has the same split between *because of* and *because*:",
              table=[["Ne idem van **zbog kiše**.", "because of the rain"], ["Ne idem van **jer pada kiša**.", "because it's raining"]]),
        ]),
      BITE,
      T("**bojati se (boji se)** is to be afraid, always with se. What you're afraid *of* stands in the genitive:",
        table=[["Bojim se ps**a**.", "I'm afraid of the dog."], ["Ana se boji vod**e**.", "Ana is afraid of water."]],
        q=Q("*Goran is afraid of the dentist.*", ["Goran se boji zubara.", "Goran se boji zubaru."], "Goran se boji zubara.", "What he's afraid *of* stands in the genitive: zubar**a**. And se goes second."),
        more=[
            M("Another verb with the genitive", "**sjećati se**, to remember, works like bojati se: *Sjećam se An**e**.* I remember Ana. German does it as well, in elegant style: *Ich erinnere mich **ihrer***."),
            M("Fear and DL", "Don't mix it up with the verbs from chapter 16. *Smijem se **psu*** (at the dog) is DL, *Bojim se **psa*** (of the dog) is genitive. English *of* and *at* give you a fair hint."),
        ]),
      goal="Give a reason"),
    P("whose", "My sister's car", "Anin and Ivanov need a single word. With more, the owner follows in the genitive: auto moje sestre, kuća mog brata.",
      T("Words like Anin only work if the owner is a single word. *My sister* is two. So the owner comes **after** the thing, in the genitive, and both feminine words end in **-e**:",
        table=[["Ana", "Anin auto"], ["moja sestra", "auto moj**e** sestr**e**"]],
        de="das Auto mein**er** Schwester: the same order as in German.",
        q=Q("*my mom's bag*", ["torba moje mame", "torba moja mama"], "torba moje mame", "moja mama becomes moj**e** mam**e**: -e, -e."),
        more=[
            M("The owner stays put", "Only the thing changes with its job. The owner is locked in the genitive:",
              table=[["Ovo je **stan** tvoje sestre.", "This is your sister's flat."], ["Ivan je u **stanu** tvoje sestre.", "Ivan is in your sister's flat."], ["Pišem **sestri** moje žene.", "I'm writing to my wife's sister."]]),
            M("Two names for one street", "On signs, the same street can be *Branimirova ulica* or *Ulica kneza Branimira*, *Street of Prince Branimir*. The title makes it more than one word, so the genitive takes over."),
        ]),
      BITE,
      T("If the owner is a man, *my* is **mog**, and the noun ends in **-a**. You know both from *Čekam mog brata*:",
        table=[["moj brat", "kuća mo**g** brat**a**", "my brother's house"], ["moj susjed", "pas mo**g** susjed**a**", "my neighbour's dog"]],
        q=Q("Telefon ___ brata je ovdje.", ["mog", "moj"], "mog", "*of* my brother: mog brata.", en="My brother's phone is here."),
        more=[
            M("The car is my sister's", "After *is*, the genitive can't stand alone. The proper way is with *pripadati*: *Auto pripada mojoj sestri.* In everyday talk, people use **od**: *Auto je od moje sestre.*"),
            M("od in place of Anin", "In casual speech, you'll also hear *brat od Ane* for *Anin brat*. It's common, but don't write it."),
        ]),
      goal="Say whose it is"),
    P("adj-g", "A glass of cold water", "In the genitive, adjectives end in -e for feminine nouns and in -og for the others: čaša hladne vode, kraj dobrog filma.",
      T("In the genitive, adjectives have two endings again. It's **-e** with feminine nouns and **-og** with all the others:",
        table=[["hladna voda", "čaša hladn**e** vod**e**"], ["dobar film", "kraj dobr**og** film**a**"]],
        q=Q("Bojim se ___ psa.", ["velikog", "veliki"], "velikog", "Masculine: -og, just as in *Vidim velikog psa*.", en="I'm afraid of the big dog."),
        more=[
            M("-e and -e, by chance again", "In the feminine, noun and adjective look alike in the genitive, as they did in the accusative. In DL they didn't: *hladn**oj** vod**i***."),
        ]),
      T("After č, ć, š, ž, đ and j, -og becomes **-eg**, as always. **ovaj** and **ova** take the same endings: kraj **ovog** filma, kraj **ove** ulice.",
        q=Q("*vrh* is the top. Vrh ___ planine je bijel.", ["ove", "ovu"], "ove", "planina is feminine: -e, -e.", en="The top of this mountain is white."),
        more=[
            M("Short forms here too", "*mog, tvog, svog* serve for the genitive as well: *kod mog brata*. In books, you'll find *mojega* and *moga*."),
            M("Learning materials", "Languages stand alone in the genitive: *gramatika hrvatskog*, a grammar of Croatian. That's what your next book might be called."),
        ]),
      T("Now you know all four cases for a single thing. A noun has one form for each case, and each case has its jobs:",
        table=[["**kava**", "**film**", "N: who does it"], ["kav**u**", "film", "A: the object, going there"],
               ["kav**e**", "film**a**", "G: of, kod, zbog"], ["kav**i**", "film**u**", "DL: being there, who gets it"]],
        title="All four forms", q=Q("Three forms of *baka*, one place. Ana je kod ___.", ["bake", "baki", "baku"], "bake",
                                    "kod takes the genitive, bak**e**. bak**u** is the accusative, and bak**i** is DL.", en="Ana is at Grandma's."),
        more=[
            M("The same table for adjectives", table=[["", "feminine", "masculine, thing"], ["N", "dobr**a** kava", "dobr**i** film"], ["A", "dobr**u** kavu", "dobr**i** film"], ["G", "dobr**e** kave", "dobr**og** filma"], ["DL", "dobr**oj** kavi", "dobr**om** filmu"]]),
            M("Two are still missing", "The instrumental comes in chapter 35, for *with* and *by*. The vocative, for calling someone, comes much later. Most of the work is behind you."),
        ]),
      goal="Order some water"),
], {
    "title": "Of and at",
    "paragraphs": [
        "of is an ending, the genitive (G). Nouns in -a take -e (šalica kave), masculine and neuter nouns -a (kraj filma, čaša vina). Feminine nouns without -a add -i: kraj noći.",
        "kod (at someone's place, with), zbog (because of) and bojati se (be afraid of) take the genitive: kod bake, zbog kiše, Bojim se psa.",
        "kod kuće is at home, like Doma sam. Ključ je kod Ane: Ana has the key.",
        "When the owner is more than one word, it follows the thing in the genitive: auto moje sestre, kuća mog brata.",
        "The table shows all four cases side by side. Come back to it whenever you aren't sure which ending you need.",
        "Adjectives: -e for feminine nouns, -og (or -eg) for the others: čaša hladne vode, kraj dobrog filma.",
    ],
    "table": {"head": ["N: who?", "A: whom, what?", "G: of what?", "DL: where, to whom?"], "rows": [
        ["kava", "kavu", "kave", "kavi"], ["noć", "noć", "noći", "noći"], ["film", "film", "filma", "filmu"],
        ["brat", "brata", "brata", "bratu"], ["vino", "vino", "vina", "vinu"]]},
    "examples": ["Želim čašu vina.", "Ana je kod bake.", "Zbog kiše smo doma.", "Auto moje sestre je crven."],
}, [
    # of: -e
    S("Želim šalicu kave.", "I want a cup of coffee.", "of", pick=("kave", ["kave", "kavu", "kava"]), mean=["I want a glass of water."]),
    S("Trebam čašu vode.", "I need a glass of water.", "of", pick=("čašu", ["čašu", "čaša", "čaše"]), mean=["I need a cup of coffee."], alt=["Treba mi čaša vode."]),
    S("Kraj knjige je tužan.", "The end of the book is sad.", "of", pick=("knjige", ["knjige", "knjigu", "knjiga"]), mean=["The end of the book is good."]),
    S("Vrh planine je bijel.", "The top of the mountain is white.", "of", pick=("planine", ["planine", "planinu", "planini"]), mean=["The big mountain is white."]),
    S("Kuća je na kraju ulice.", "The house is at the end of the street.", "of", pick=("ulice", ["ulice", "ulicu", "ulica"]), mean=["The house is in the street."]),
    # of: -a
    S("Želim čašu vina.", "I want a glass of wine.", "of", bite=2, pick=("vina", ["vina", "vino", "vinu"]), mean=["I want a glass of water."]),
    S("Kraj filma je dobar.", "The end of the movie is good.", "of", bite=2, pick=("filma", ["filma", "film", "filmu"]), mean=["The end of the book is good."]),
    S("Trebam broj telefona.", "I need the phone number.", "of", bite=2, pick=("telefona", ["telefona", "telefon", "telefonu"]), mean=["I need the phone."],
      alt=["Treba mi broj telefona.", "Trebam telefonski broj."]),
    S("Hotel je u centru grada.", "The hotel is in the city centre.", "of", bite=2, pick=("grada", ["grada", "gradu", "grad"]), mean=["The hotel is in a big city."]),
    S("Baka pije čašu mlijeka.", "Grandma is drinking a glass of milk.", "of", bite=2, pick=("mlijeka", ["mlijeka", "mlijeko", "mlijeku"]),
      mean=["Grandma is drinking a glass of wine."]),
    # kod: people
    S("Ana je kod bake.", "Ana is at Grandma's.", "kod", pick=("bake", ["bake", "baki", "baku"]), mean=["Ana is going to Grandma's."]),
    S("Ivan je kod zubara.", "Ivan is at the dentist's.", "kod", pick=("zubara", ["zubara", "zubaru", "zubar"]), mean=["Ivan is going to the dentist.", "Ivan is a dentist."]),
    S("Spavam kod brata.", "I'm sleeping at my brother's.", "kod", pick=("brata", ["brata", "bratu", "brat"]), mean=["My brother is sleeping at my place."],
      alt=["Spavam kod svog brata."]),
    S("Goran je kod sestre.", "Goran is at his sister's.", "kod", pick=("sestre", ["sestre", "sestri", "sestru"]), mean=["Goran is waiting for his sister."],
      alt=["Goran je kod svoje sestre."]),
    S("Večeras smo kod Ivana.", "We're at Ivan's tonight.", "kod", pick=("Ivana", ["Ivana", "Ivanu", "Ivan"]), mean=["We're going to Ivan's tonight."]),
    # kod kuće, kod Ane
    S("Kod kuće sam.", "I'm at home.", "kod", bite=2, pick=("kuće", ["kuće", "kući", "kuću"]), mean=["I'm going home."], wrong=["kući", "Idem"], alt=["Doma sam.", "Ja sam kod kuće."]),
    S("Baka je kod kuće.", "Grandma is at home.", "kod", bite=2, pick=("kuće", ["kuće", "kući"]), mean=["Grandma is going home."], alt=["Baka je doma."]),
    S("Ključ je kod Ane.", "Ana has the key.", "kod", bite=2, pick=("Ane", ["Ane", "Ani", "Anu"]), mean=["The key belongs to Ana."]),
    S("Telefon je kod mame.", "Mom has the phone.", "kod", bite=2, pick=("mame", ["mame", "mami", "mamu"]), mean=["Mom is on the phone."]),
    S("Torba je kod Gorana.", "Goran has the bag.", "kod", bite=2, pick=("Gorana", ["Gorana", "Goranu", "Goran"]), mean=["The bag belongs to Goran."]),
    # zbog
    S("Zbog kiše smo doma.", "We're at home because of the rain.", "because", pick=("kiše", ["kiše", "kiša", "kišu"]), alt=["Doma smo zbog kiše.", "Zbog kiše smo kod kuće."],
      mean=["We're at home because of the snow."]),
    S("Vlak ne vozi zbog snijega.", "The train isn't running because of the snow.", "because", pick=("snijega", ["snijega", "snijeg", "snijegu"]),
      alt=["Zbog snijega vlak ne vozi."], mean=["The train isn't running because of the rain."]),
    S("Ne spavam zbog kave.", "I'm not sleeping because of the coffee.", "because", pick=("kave", ["kave", "kavu", "kavi"]), alt=["Zbog kave ne spavam."],
      mean=["I'm not sleeping because of the dog."]),
    S("Ana plače zbog filma.", "Ana is crying because of the movie.", "because", pick=("filma", ["filma", "film", "filmu"]), mean=["Ana is crying because of the book."],
      alt=["Zbog filma Ana plače."]),
    S("Goran ne spava zbog psa.", "Goran isn't sleeping because of the dog.", "because", pick=("psa", ["psa", "psu", "pas"]), mean=["The dog isn't sleeping because of Goran."],
      alt=["Zbog psa Goran ne spava."]),
    # bojati se
    S("Bojim se psa.", "I'm afraid of the dog.", "because", bite=2, pick=("psa", ["psa", "psu", "pas"]), mean=["The dog is afraid of me."], wrong=["psu", "zubara"]),
    S("Goran se boji zubara.", "Goran is afraid of the dentist.", "because", bite=2, pick=("zubara", ["zubara", "zubaru"]), mean=["The dentist is afraid of Goran."]),
    S("Fleka se boji vode.", "Fleka is afraid of water.", "because", bite=2, pick=("vode", ["vode", "vodu", "vodi"]), mean=["Fleka loves water."]),
    S("Ne bojim se vode.", "I'm not afraid of water.", "because", bite=2, pick=("vode", ["vode", "vodu"]), mean=["I'm not afraid of the dog."], alt=["Ja se ne bojim vode."]),
    S("Baka se ne boji psa.", "Grandma isn't afraid of the dog.", "because", bite=2, pick=("psa", ["psa", "psu"]), mean=["The dog isn't afraid of Grandma."]),
    # My sister's
    S("Auto moje sestre je crven.", "My sister's car is red.", "whose", pick=("moje", ["moje", "moja", "moju"]), mean=["My sister has a red car."]),
    S("Kuća moje bake je stara.", "My grandma's house is old.", "whose", pick=("bake", ["bake", "baka", "baku"]), mean=["My grandma is old."]),
    S("To je torba moje mame.", "That's my mom's bag.", "whose", pick=("moje", ["moje", "moja", "mojoj"]), mean=["That's my bag."]),
    S("Pas moje sestre voli ribu.", "My sister's dog loves fish.", "whose", pick=("sestre", ["sestre", "sestra", "sestri"]), mean=["My sister loves fish."]),
    # My brother's
    S("Kuća mog brata je nova.", "My brother's house is new.", "whose", bite=2, pick=("mog", ["mog", "moj", "mom"]), mean=["My brother is in the new house."],
      alt=["Bratova kuća je nova."]),
    S("Telefon mog brata je ovdje.", "My brother's phone is here.", "whose", bite=2, pick=("brata", ["brata", "brat", "bratu"]), mean=["My brother is here."],
      alt=["Bratov telefon je ovdje."]),
    S("Pas mog susjeda uvijek pjeva.", "My neighbour's dog is always singing.", "whose", bite=2, pick=("mog", ["mog", "moj", "mom"]), mean=["My neighbour is always singing to the dog."]),
    S("To je auto mog prijatelja.", "That's my friend's car.", "whose", bite=2, pick=("mog", ["mog", "moj", "mom"]), mean=["That's my car."]),
    # Adjectives
    S("Želim čašu hladne vode.", "I want a glass of cold water.", "adj-g", pick=("hladne", ["hladne", "hladnu", "hladna"]), mean=["I want a glass of cold milk."]),
    S("Bojim se velikog psa.", "I'm afraid of the big dog.", "adj-g", pick=("velikog", ["velikog", "veliki", "velikom"]), mean=["I'm afraid of the big horse."]),
    S("Kraj ovog filma je tužan.", "The end of this movie is sad.", "adj-g", pick=("ovog", ["ovog", "ovaj", "ovom"]), mean=["The end of this book is sad."]),
    S("Vrh ove planine je bijel.", "The top of this mountain is white.", "adj-g", pick=("ove", ["ove", "ovu", "ova"]), mean=["This mountain is big and white."]),
    S("Goran se boji moje bake.", "Goran is afraid of my grandma.", "adj-g", pick=("moje", ["moje", "moja", "mojoj"]), mean=["My grandma is afraid of Goran."]),
    S("Hotel je u centru velikog grada.", "The hotel is in the centre of a big city.", "adj-g", pick=("velikog", ["velikog", "velikom", "veliki"]),
      mean=["The hotel is at the end of a long street."]),
    # Practice
    X("Želim čašu crnog vina.", "I want a glass of red wine.", "adj-g", pick=("crnog", ["crnog", "crno", "crnom"]), mean=["I want a glass of white wine."]),
    X("Zbog jake kiše ne idemo na plažu.", "Because of the heavy rain, we're not going to the beach.", "adj-g because", pick=("jake", ["jake", "jaku", "jaka"]),
      alt=["Ne idemo na plažu zbog jake kiše."], mean=["Because of the strong wind, we're not going to the beach."]),
    X("Ana je kod svoje bake.", "Ana is at her grandma's. (her own)", "adj-g kod", pick=("svoje", ["svoje", "svoja", "svojoj"]), alt=["Ana je kod bake."],
      mean=["Ana is at her grandma's. (another woman's)"]),
    X("Goran živi na kraju grada.", "Goran lives at the edge of town.", "of", bite=2, pick=("grada", ["grada", "gradu"]), mean=["Goran lives in the city centre."]),
    X("Bojim se noći.", "I'm afraid of the night.", "because", bite=2, mean=["I'm afraid of the dentist."], wrong=["noću", "psa"],
      why="noć is feminine without -a. It adds -i: noći."),
    X("Idem kod zubara, bojim se.", "I'm going to the dentist, I'm afraid.", "because kod", bite=2, pick=("zubara", ["zubara", "zubaru"]), mean=["I'm at the dentist's, I'm not afraid."],
      alt=["Idem zubaru, bojim se."]),
    X("Auto je kod mog brata.", "My brother has the car.", "whose kod", bite=2, pick=("mog", ["mog", "mom", "moj"]), mean=["The car belongs to my brother."]),
    X("Šalicu čaja, molim Vas.", "A cup of tea, please. (polite)", "of", bite=2, pick=("čaja", ["čaja", "čaj", "čaju"]), mean=["A cup of coffee, please. (polite)"],
      alt=["Molim Vas šalicu čaja.", "Šalicu čaja, molim."]),
    # Two sentences in one
    J("Ne idem zubaru jer se jako bojim.", "I'm not going to the dentist because I'm very scared.", "because", "Ne idem zubaru.", "Jako se bojim.", pick=("se", ["se", "sam", "ga"]), alt=["Ne idem kod zubara jer se jako bojim."], mean=["I'm going to the dentist, but I'm very scared."],
      form="To be afraid is bojati **se**, always with se. Little words follow jer at once: jer **se** jako bojim."),
    J("Naš pas je velik, ali se boji vode.", "Our dog is big, but he's afraid of water.", "because", "Naš pas je velik.", "Boji se vode.", pick=("vode", ["vode", "vodu", "voda"]), mean=["Our dog is small, but he's not afraid of water."]),
    J("Kod kuće smo jer jako pada snijeg.", "We're at home because it's snowing hard.", "kod", "Kod kuće smo.", "Jako pada snijeg.", pick=("kuće", ["kuće", "kuću", "kuća"]), alt=["Doma smo jer jako pada snijeg."], mean=["We're not at home because it's snowing hard."]),
], Story("Fleka kod zubara", "Fleka at the dentist's",
    L("ana", "Fleka danas ide kod zubara.", "Fleka is going to the dentist today."),
    L("ivan", "Fleka se boji zubara!", "Fleka is afraid of the dentist!",
      ask=("Who is afraid?", ["Fleka", "the dentist", "Ivan"], "Fleka", "Fleka se boji zubar**a**: afraid *of* the dentist.")),
    L(None, "Fleka traži pomoć kod bake.", "Fleka is looking for help at Grandma's."),
    L("baka", "Fleka, zbog kolača ideš kod zubara!", "Fleka, you're going to the dentist because of the cake!",
      ask=("Why does he have to go?", ["because of the cake", "because of the rain", "because of Ivan"], "because of the cake", "zbog kolača: because of the cake.")),
    L(None, "Fleka je kod zubara. Zubar se boji Fleke.", "Fleka is at the dentist's. The dentist is afraid of Fleka."),
    L("ana", "Fleka je dobar pas!", "Fleka is a good dog!"),
    L(None, "Večeras je Fleka opet kod kuće i traži kolač.", "Tonight Fleka is back home, looking for cake.",
      ask=("Has he learned anything?", ["No.", "Yes, he only drinks water now."], "No.", "traži kolač: he's looking for cake again.")),
))

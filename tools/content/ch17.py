"""EC 17: adjectives with where and to whom (-oj, -om), my, countries in -ska, and languages."""
from fleka import (J, LEX, BITE, L, M, P, Q, S, Story, T, X, adjectives_get_dl, chapter, decoys, means, noun_a, noun_thing, phrases, show, verbs)

adjectives_get_dl()
LEX["moj"] = [["moj", "masc"], ["moja", "fem"], ["moje", "neut"], ["moju", "fem A"], ["mog", "A, male person or animal"],
              ["mojeg", "A, male person or animal"], ["mojoj", "fem DL"], ["mom", "masc or neut DL"], ["mojem", "masc or neut DL"]]
for lemma, a, g, dl in [
    ("Njemačka", "Njemačku", "Njemačke", "Njemačkoj"), ("Francuska", "Francusku", "Francuske", "Francuskoj"),
    ("Austrija", "Austriju", "Austrije", "Austriji"),
]:
    noun_a(lemma, a, g, dl)
for lemma, g, dl in [("grad", "grada", "gradu"), ("zrak", "zraka", "zraku")]:
    noun_thing(lemma, g, dl)
for language in ["hrvatski", "engleski", "njemački"]:
    LEX[language] = [[language, "N/A sg"], [language[:-1] + "og", "G sg"], [language[:-1] + "om", "DL sg"]]
verbs("""
govoriti govori
kazati kaže
""")
means("""
grad: city, town
zrak: air
Njemačka: Germany
Francuska: France
Austrija: Austria
hrvatski: Croatian (the language)
engleski: English (the language)
njemački: German (the language)
govoriti: to speak
kazati: to say
""")
phrases("""
kako se to kaže: how do you say that
u Crnoj Gori: in Montenegro
na autobusnom kolodvoru: at the bus station
""")
show("""
govoriti: govoriti (govori)
""")
decoys("""
hrvatski: engleski
hrvatskom: engleskom
njemački > hrvatski
njemačkom > hrvatskom
govori > uči
govorim > čitam
autu > gradu
gradu > hotelu
sobi > kući
kući > sobi
torbi > sobi
Njemačkoj > Hrvatskoj
Hrvatskoj > Njemačkoj
""")

CH = chapter(17, [
    P("oj", "In a big house: -oj", "In DL, an adjective with a feminine noun ends in -oj: u velikoj kući, mojoj sestri.",
      T("In DL, adjectives have just two endings, one for feminine nouns and one for all the others. The feminine one is **-oj**. The noun has its -i:",
        table=[["velika kuća", "u velik**oj** kuć**i**", "in a big house"], ["stara škola", "u star**oj** škol**i**", "in an old school"],
               ["dobra sestra", "dobr**oj** sestr**i**", "to a good sister"]],
        de="in **der** groß**en** Stadt, in **die** groß**e** Stadt: German changes its adjective here too.",
        q=Q("*mala soba* is a small room. Pas spava u ___ sobi.", ["maloj", "malu"], "maloj", "soba is feminine and the dog is *in* it, so it's DL: mal**oj** sob**i**.",
            en="The dog is sleeping in the small room."),
        more=[
            M("An ending you can trust", "**-oj** belongs to the feminine DL and to nothing else. If you see it on an adjective, you know the case at once, even if the noun is one you've never seen."),
            M("Feminine nouns without -a", "The adjective doesn't care how the noun ends: *u velik**oj** obitelji*, in a big family. *u duboki…* would be wrong, though *obitelj* itself looks masculine."),
            M("In Croatian towns", "Names of two words change both of them: *Velika Gorica* is a town near Zagreb, and there you are *u Velik**oj** Goric**i***."),
            M("Both words are at work", "The noun and the adjective each show the case, so you get the information twice. If you miss one ending, the other one helps. *velik**oj** kuć**i***: even in a noisy café, one of them gets through."),
            M("Several adjectives", "They all take -oj: *u mal**oj** star**oj** kuć**i***, in a small old house."),
        ]),
      goal="Describe where you live"),
    P("om", "In an old hotel: -om", "In DL, an adjective with a masculine or neuter noun ends in -om: u starom hotelu. After č, ć, š, ž, đ, j it's -em: na svježem zraku.",
      T("With all the other nouns, masculine and neuter, the adjective ends in **-om**. The noun has its -u:",
        table=[["star hotel", "u star**om** hotel**u**"], ["toplo more", "u topl**om** mor**u**"]],
        de="in ein**em** alt**en** Hotel. The -m is a family feature: de**m**, eine**m**, star**om**.",
        q=Q("*grad* is a city. Živim u ___ gradu.", ["velikom", "velikoj"], "velikom", "grad is masculine: velik**om** grad**u**. -oj is for feminine nouns.",
            en="I live in a big city."),
        more=[
            M("Alive or not? Nobody asks", "In DL, *a big brother* and *a big stone* take the same ending: *velikom*. The difference was only for the accusative."),
            M("Longer versions", "In writing, you'll see **-ome** and **-omu** as well: *u starome hotelu*. It means the same. They're a matter of style, and good to recognise."),
            M("Seas and lakes", "Many are an adjective with a noun: *Jadransko more* is the Adriatic, and in it is *u Jadransk**om** mor**u***."),
            M("Don't mix up -om and -u", "The two never swap places. The noun has **-u**, everything before it has **-om**:",
              table=[["u star**om** hotel**u**", "in the old hotel"], ["na velik**om** trg**u**", "in the big square"], ["dobr**om** prijatelj**u**", "to a good friend"]]),
        ]),
      BITE,
      T("If the adjective ends in č, ć, š, ž, đ or j, -om becomes **-em**. It's the same change as in *svježe* and *smeđeg*:",
        table=[["smeđ auto", "u smeđ**em** autu", "in the brown car"], ["svjež zrak", "na svjež**em** zraku", "in the fresh air"]],
        q=Q("*loš* is bad. Ana je u ___ hotelu.", ["lošem", "lošom"], "lošem", "š is one of those letters: lošem, like loše and lošeg.", en="Ana is at a bad hotel."),
        more=[
            M("The same letters as always", "č, ć, š, ž, đ, j, lj, nj: after them it's e, never o. That gives you *svjež**e***, *svjež**eg***, *svjež**em***. If you know one, you know all three."),
        ]),
      goal="Stay at a hotel"),
    P("mom", "In my room, in my car", "moj follows along: u mojoj sobi, u mom autu.",
      T("**moj** takes the same endings. With feminine nouns, that makes **mojoj**, both for where something is and for who gets something:",
        table=[["moja soba", "u moj**oj** sob**i**"], ["moja sestra", "Ana pomaže moj**oj** sestr**i**."]],
        q=Q("Ključ je u ___ torbi.", ["mojoj", "moju"], "mojoj", "torba is feminine and the key is *in* it: mojoj.", en="The key is in my bag."),
        more=[
            M("Compare the four", table=[["", "sestra", "brat"], ["who?", "moja", "moj"], ["whom?", "moju", "mog"], ["to whom? where?", "mojoj", "mom"]]),
        ]),
      BITE,
      T("With masculine and neuter nouns, it's *mojem*, but most people shorten that to **mom**, just like mojeg to mog:",
        table=[["moj auto", "u **mom** aut**u**"], ["moj brat", "Ana piše **mom** brat**u**."]],
        de="in mein**em** Auto, mein**em** Bruder: again the -m.",
        q=Q("Mačka spava na ___ stolu.", ["mom", "mojoj"], "mom", "stol is masculine: mom, or mojem.", en="The cat is sleeping on my table."),
        more=[
            M("mom, mojem, mome", "All three exist. **mom** is what you'll hear, **mojem** is right and a bit slower, **mome** is for books. And *moj* never has an -i, not even before its noun."),
            M("At the station", "You'll need this pattern for travelling: *na glavn**om** kolodvor**u*** is at the main station, *na autobusn**om** kolodvoru* at the bus station. A stop is a *stanica*: *na tramvajsk**oj** stanici*."),
        ]),
      goal="Look in your room"),
    P("countries", "In Germany: countries in -ska", "Hrvatska, Njemačka and Francuska are really adjectives: u Hrvatskoj. Others are normal nouns: u Italiji.",
      T("**Hrvatska** and **Njemačka** are really adjectives. Hrvatska is short for *the Croatian land*. So in DL, countries like these end in **-oj**, like velika. All other countries in -a are normal nouns, with **-i**:",
        table=[["Croatia", "Hrvatska", "u Hrvatsk**oj**"], ["Germany", "Njemačka", "u Njemačk**oj**"], ["Italy", "Italija", "u Italij**i**"]],
        de="German has one like that: **die Schweiz**, in **der** Schweiz.",
        q=Q("*Francuska* is France. Moj brat radi u ___.", ["Francuskoj", "Francuski"], "Francuskoj", "-ska, -čka and -ška are adjective endings, so: -oj.",
            en="My brother works in France."),
        more=[
            M("How to tell them apart", "Countries in **-ska**, **-čka** and **-ška** are adjectives. All others in -a are nouns:",
              table=[["Engleska, Francuska, Španjolska", "u Engleskoj …"], ["Njemačka, Grčka", "u Njemačkoj …"], ["Češka, Norveška", "u Češkoj …"], ["Italija, Srbija, Bosna, Kina", "u Italiji …"]]),
            M("Towns too", "The seaside town **Makarska** is an adjective as well: *u Makarsk**oj***. Most other towns are nouns, like *Rijeka*."),
            M("Countries without -a", "They're masculine, whatever their ending: *Brazil, Iran, Čile*. So it's *u Brazilu*."),
            M("Two words, two endings", "**Crna Gora** is Montenegro, literally *black mountain*, and both parts change: *u Crn**oj** Gor**i***. A country with another adjective works too: *u hladnoj Norveškoj*, in cold Norway."),
            M("Next door", "In Serbia and Bosnia, Spain is *Španija* and the Netherlands *Holandija*, both normal nouns."),
            M("Your own corner", table=[["Njemačka", "u Njemačkoj", "Germany"], ["Austrija", "u Austriji", "Austria"], ["Švicarska", "u Švicarskoj", "Switzerland"]]),
            M("Going there", "In the accusative, you don't see any difference between the two kinds: *Idem u Hrvatsk**u***, *Idem u Italij**u***. Both end in -u. Only DL shows which is which."),
        ]),
      goal="Name your country"),
    P("languages", "In Croatian: na hrvatskom", "Languages end in -ski and are written small: Učim hrvatski. In a language is na: na hrvatskom.",
      T("Languages are adjectives too, short for *the Croatian language*. *Language* is masculine, so they end in **-ski** or **-ki** and don't change as objects. You write them with a small letter:",
        table=[["Njemačka", "Govorim njemač**ki**.", "I speak German."], ["Hrvatska", "Učim hrvat**ski**.", "I'm learning Croatian."]],
        de="Deutsch, Kroatisch. Croatian writes languages with a small letter, countries with a capital.",
        q=Q("*I speak Croatian.*", ["Govorim hrvatski.", "Govorim Hrvatsku."], "Govorim hrvatski.",
            "Hrvatska is the country. The language is hrvatski."),
        more=[
            M("From the country to the language", "Take the country, and swap -a for -i:",
              table=[["Hrvatsk**a**", "hrvatsk**i**", "Croatian"], ["Njemačk**a**", "njemačk**i**", "German"], ["Francusk**a**", "francusk**i**", "French"], ["Italija", "talijanski", "Italian, built differently"]]),
            M("To speak is to know", "Croatians often say **Znam engleski**, *I know English*, where you'd say that you speak it."),
            M("Not for people", "*hrvatski* is the language, or an adjective: *hrvatski film*. A Croat is a noun, written with a capital: **Hrvat** for a man, **Hrvatica** for a woman. *Ja sam njemački* would mean *I'm the German language*."),
            M("Adjective for everything from there", "The same word describes things: *njemač**ki** auto*, *francusk**a** kava*, *hrvatsk**o** more*. It copies the noun and is still written small, unlike in English."),
        ]),
      BITE,
      T("*In* a language is **na** and DL, so the language ends in **-om**. This is the question you'll need most:", examples=["Kako se to kaže na hrvatskom?"],
        de="**auf** Kroatisch: na is auf again.",
        q=Q("Film je na ___.", ["engleskom", "engleski"], "engleskom", "na with -om: na engleskom, na hrvatskom, na njemačkom.", en="The movie is in English."),
        more=[
            M("The question for every day", "**Kako se kaže … na hrvatskom?** How do you say … in Croatian? With se, nobody in particular is speaking, as with *man* in German."),
            M("Off to your lesson", "Languages also stand for the lesson, and then you see both cases again: *Idem na hrvatski* (I'm going to my Croatian class), *Na hrvatskom sam* (I'm in it)."),
        ]),
      goal="Say what you speak"),
], {
    "title": "Where and whose",
    "paragraphs": [
        "Feminine nouns in DL: -oj on the adjective, -i on the noun: u velikoj kući. Masculine and neuter: -om and -u: u starom hotelu, u toplom moru.",
        "After č, ć, š, ž, đ, j it's -em: na svježem zraku.",
        "moj: u mojoj sobi, u mom autu (or mojem).",
        "Countries in -ska, -čka and -ška change like adjectives: u Hrvatskoj, u Njemačkoj. Italija and Austrija are normal nouns: u Italiji.",
        "Languages are written small: hrvatski, njemački. In a language is na: na hrvatskom.",
    ],
    "table": {"head": ["", "Going there", "Being there"], "rows": [
        ["velika kuća", "u veliku kuću", "u velikoj kući"], ["stari hotel", "u stari hotel", "u starom hotelu"],
        ["toplo more", "u toplo more", "u toplom moru"], ["moja soba", "u moju sobu", "u mojoj sobi"], ["Hrvatska", "u Hrvatsku", "u Hrvatskoj"]]},
    "examples": ["Ana živi u velikoj kući.", "Ivan je u starom hotelu.", "Živim u Njemačkoj.", "Kako se to kaže na hrvatskom?"],
}, [
    # -oj
    S("Ana živi u velikoj kući.", "Ana lives in a big house.", "oj", pick=("velikoj", ["velikoj", "veliku", "velika"])),
    S("Pas spava u maloj sobi.", "The dog is sleeping in the small room.", "oj", pick=("maloj", ["maloj", "malu", "mala"])),
    S("Baka je u toploj kuhinji.", "Grandma is in the warm kitchen.", "oj", pick=("toploj", ["toploj", "toplu", "topla"])),
    S("Novac je u crnoj torbi.", "The money is in the black bag.", "oj", pick=("crnoj", ["crnoj", "crnu", "crna"])),
    S("Goran spava na praznoj plaži.", "Goran is sleeping on an empty beach.", "oj", pick=("praznoj", ["praznoj", "praznu", "prazna"]),
      mean=["Goran is sleeping on a long beach."]),
    S("Ivan radi u staroj školi.", "Ivan works in an old school.", "oj", chip=("star", "oj", ["oj", "u", "om"])),
    # -om
    S("Ivan je u starom hotelu.", "Ivan is at an old hotel.", "om", pick=("starom", ["starom", "stari", "starog"])),
    S("Živim u velikom gradu.", "I live in a big city.", "om", pick=("velikom", ["velikom", "veliki", "velikoj"]), mean=["I live in a big house."]),
    S("Baka sjedi na velikom trgu.", "Grandma is sitting in the big square.", "om", chip=("velik", "om", ["om", "oj", "i"])),
    S("Goran pliva u toplom moru.", "Goran is swimming in the warm sea.", "om", pick=("toplom", ["toplom", "toplo", "toploj"])),
    S("Živimo u malom stanu.", "We live in a small apartment.", "om", pick=("malom", ["malom", "mali", "maloj"])),
    # -em
    S("Fleka spava u smeđem autu.", "Fleka is sleeping in the brown car.", "om", bite=2, pick=("smeđem", ["smeđem", "smeđom", "smeđi"])),
    S("Baka sjedi na svježem zraku.", "Grandma is sitting in the fresh air.", "om", bite=2, pick=("svježem", ["svježem", "svježom", "svježi"]),
      mean=["Grandma is sitting in the warm sun."]),
    S("Ana je u lošem hotelu.", "Ana is at a bad hotel.", "om", bite=2, pick=("lošem", ["lošem", "lošom", "loši"])),
    S("Kuhamo na svježem zraku.", "We're cooking in the fresh air.", "om", bite=2, pick=("svježem", ["svježem", "svježom", "svježi"]),
      mean=["We're cooking in the kitchen."]),
    # mojoj, mom
    S("Pas spava u mojoj sobi.", "The dog is sleeping in my room.", "mom", pick=("mojoj", ["mojoj", "moju", "moja"]), mean=["The dog is sleeping in my car."]),
    S("Ključ je u mojoj torbi.", "The key is in my bag.", "mom", pick=("mojoj", ["mojoj", "moju", "moja"]), mean=["The key is in my pocket."]),
    S("Ana pomaže mojoj sestri.", "Ana is helping my sister.", "mom", pick=("mojoj", ["mojoj", "moju", "moja"]), mean=["My sister is helping Ana."]),
    S("Goran piše mojoj mami.", "Goran is writing to my mom.", "mom", pick=("mojoj", ["mojoj", "moju"]), mean=["My mom is writing to Goran."]),
    S("Telefon je u mom autu.", "The phone is in my car.", "mom", bite=2, pick=("mom", ["mom", "moj", "mog"]), mean=["The phone is in my room."]),
    S("Ana piše mom bratu.", "Ana is writing to my brother.", "mom", bite=2, pick=("mom", ["mom", "mog", "moj"]), mean=["My brother is writing to Ana."]),
    S("Mačka spava na mom stolu.", "The cat is sleeping on my table.", "mom", bite=2, pick=("mom", ["mom", "moj", "mog"]), mean=["The cat is sleeping in my room."]),
    S("Ivan pomaže mom prijatelju.", "Ivan is helping my friend.", "mom", bite=2, pick=("mom", ["mom", "mog", "moj"]), mean=["My friend is helping Ivan."]),
    S("U mom stanu je toplo.", "It's warm in my apartment.", "mom", bite=2, pick=("mom", ["mom", "moj"]), mean=["It's cold in my apartment."],
      alt=["Toplo je u mom stanu."]),
    # Countries
    S("Živim u Njemačkoj.", "I live in Germany.", "countries", pick=("Njemačkoj", ["Njemačkoj", "Njemački", "Njemačku"]), mean=["I'm travelling to Germany."]),
    S("Ana živi u Hrvatskoj.", "Ana lives in Croatia.", "countries", pick=("Hrvatskoj", ["Hrvatskoj", "Hrvatski", "Hrvatsku"]), mean=["Ana is travelling to Croatia."]),
    S("Moj brat radi u Francuskoj.", "My brother works in France.", "countries", pick=("Francuskoj", ["Francuskoj", "Francuski", "Francusku"])),
    S("Baka je u Austriji.", "Grandma is in Austria.", "countries", pick=("Austriji", ["Austriji", "Austrijoj", "Austriju"]), mean=["Grandma is going to Austria."]),
    S("U Hrvatskoj je vruće.", "It's hot in Croatia.", "countries", pick=("Hrvatskoj", ["Hrvatskoj", "Hrvatsku"]), alt=["Vruće je u Hrvatskoj."],
      mean=["It's cold in Croatia."]),
    S("Vlak ide u Njemačku.", "The train is going to Germany.", "countries", pick=("Njemačku", ["Njemačku", "Njemačkoj"]), mean=["The train is in Germany."]),
    # Languages
    S("Učim hrvatski.", "I'm learning Croatian.", "languages", pick=("hrvatski", ["hrvatski", "Hrvatsku", "hrvatskom"]), mean=["I speak Croatian."], wrong=["Hrvatsku", "Govorim"]),
    S("Govorim njemački.", "I speak German.", "languages", pick=("njemački", ["njemački", "Njemačku", "njemačkom"]), mean=["I'm learning German."], wrong=["Njemačku", "Učim"]),
    S("Ana govori engleski.", "Ana speaks English.", "languages", pick=("govori", ["govori", "govorim"]), mean=["Ana is learning English."]),
    S("Goran dobro govori njemački.", "Goran speaks German well.", "languages", pick=("dobro", ["dobro", "dobar"]), alt=["Goran govori njemački dobro.", "Goran govori dobro njemački."],
      mean=["Goran speaks English well."]),
    S("Kako se to kaže na hrvatskom?", "How do you say that in Croatian?", "languages", bite=2, pick=("hrvatskom", ["hrvatskom", "hrvatski"]),
      mean=["How do you say that in English?"], alt=["Kako se to kaže hrvatski?", "Kako to kažeš na hrvatskom?"]),
    S("Čitam knjigu na hrvatskom.", "I'm reading a book in Croatian.", "languages", bite=2, pick=("hrvatskom", ["hrvatskom", "hrvatski"]),
      mean=["I'm reading a book in Croatia."]),
    S("Film je na engleskom.", "The movie is in English.", "languages", bite=2, pick=("engleskom", ["engleskom", "engleski"]), mean=["The movie is in Croatian."]),
    S("Pišem poruku na njemačkom.", "I'm writing a message in German.", "languages", bite=2, pick=("njemačkom", ["njemačkom", "njemački"]),
      mean=["I'm writing a message in English."]),
    S("Pjesma je na hrvatskom.", "The song is in Croatian.", "languages", bite=2, pick=("hrvatskom", ["hrvatskom", "hrvatski"]), mean=["The song is in German."]),
    # Practice
    X("Idem u staru školu, moj brat je u novoj školi.", "I go to the old school, my brother is at the new school.", "oj", pick=("novoj", ["novoj", "novu"]),
      alt=["Idem u staru školu, a moj brat je u novoj školi."], mean=["I go to the new school, my brother is at the old school."]),
    X("Kuća je na velikoj planini.", "The house is on a big mountain.", "oj", pick=("velikoj", ["velikoj", "veliku"]), mean=["The house is in a big city."]),
    X("Baka živi na malom otoku.", "Grandma lives on a small island.", "om", pick=("malom", ["malom", "mali"])),
    X("Goran daje crnom psu ribu.", "Goran is giving the black dog a fish.", "om", pick=("crnom", ["crnom", "crnog"]), mean=["Goran is giving the white dog a fish."]),
    X("Goran radi na autobusnom kolodvoru.", "Goran works at the bus station.", "om", mean=["Goran is waiting at the bus station."], wrong=["kolodvor"]),
    X("U Crnoj Gori je lijepo.", "It's beautiful in Montenegro.", "countries", alt=["Lijepo je u Crnoj Gori."], mean=["It's cold in Montenegro.", "It's beautiful in Croatia."],
      note="**Crna Gora** means *black mountain*, and both words change.", wrong=["Crnu"]),
    X("Ivan uči njemački u školi.", "Ivan is learning German at school.", "languages", pick=("njemački", ["njemački", "njemačkom"]), mean=["Ivan speaks German at school."]),
    X("Ne govorim dobro hrvatski.", "I don't speak Croatian well.", "languages", alt=["Ne govorim hrvatski dobro."], mean=["I speak Croatian well."], wrong=["dobar"]),
    X("Moja teta živi u Njemačkoj.", "My aunt lives in Germany.", "countries", pick=("Njemačkoj", ["Njemačkoj", "Njemačku"]), mean=["My aunt is going to Germany."]),
    X("U mojoj kuhinji nije toplo.", "It isn't warm in my kitchen.", "mom", pick=("mojoj", ["mojoj", "moju"]), alt=["Nije toplo u mojoj kuhinji."],
      mean=["It isn't cold in my kitchen."]),
    # Two sentences in one
    J("Govorim njemački, ali ne govorim dobro hrvatski.", "I speak German, but I don't speak Croatian well.", "languages", "Govorim njemački.", "Ne govorim dobro hrvatski.", pick=("ali", ["ali", "jer"]), mean=["I speak Croatian, but I don't speak German well."]),
    J("Učim hrvatski jer moja baka živi u Hrvatskoj.", "I'm learning Croatian because my grandma lives in Croatia.", "languages countries", "Učim hrvatski.", "Moja baka živi u Hrvatskoj.", pick=("Hrvatskoj", ["Hrvatskoj", "Hrvatsku", "Hrvatska"]), mean=["I'm learning Croatian because I'm going to Croatia."],
      form="Living there is being there, so DL. Hrvatska changes like an adjective: u **Hrvatskoj**."),
    J("Živim u velikom gradu, ali radim u malom selu.", "I live in a big city, but I work in a small village.", "om", "Živim u velikom gradu.", "Radim u malom selu.", pick=("malom", ["malom", "maloj", "malo"]), speak=False, mean=["I work in a big city, but I live in a small village."]),
], Story("Baka u Njemačkoj", "Grandma in Germany",
    L("ana", "Baka je u Njemačkoj, u velikom gradu.", "Grandma is in Germany, in a big city."),
    L("ivan", "Baka ne govori njemački!", "Grandma doesn't speak German!",
      ask=("What is Ivan worried about?", ["the language", "the weather", "the train"], "the language", "Ne govori njemački: she doesn't speak German.")),
    L("baka", "Dobro sam! Sjedim u malom restoranu.", "I'm fine! I'm sitting in a small restaurant."),
    L("ana", "Kako se kaže „riba” na njemačkom?", "How do you say “fish” in German?"),
    L("baka", "Ne znam. Imam sliku!", "I don't know. I have a picture!"),
    L(None, "Na slici je velika riba. Uskoro je riba na stolu.", "There's a big fish in the picture. Soon the fish is on the table.",
      ask=("How did Grandma order?", ["with a picture", "in German", "in English"], "with a picture", "Na slici je velika riba: she showed them a picture of a fish.")),
    L("baka", "Šaljem Fleki sliku.", "I'm sending Fleka a picture."),
    L(None, "Fleka gleda sliku i plače.", "Fleka is looking at the picture and crying.",
      ask=("Why is he crying?", ["He can't eat a picture.", "He misses Germany.", "He doesn't like fish."], "He can't eat a picture.", "Grandma got the fish, Fleka only the photo.")),
))

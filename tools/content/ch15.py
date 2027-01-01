"""EC 15: where something is (u and na with -u or -i), gdje, and being there instead of going there."""
from fleka import (J, BITE, L, M, P, Q, S, Story, T, X, chapter, decoys, means, names, noun_a, noun_thing, verbs)

for lemma, g, dl in [
    ("džep", "džepa", "džepu"), ("ključ", "ključa", "ključu"), ("telefon", "telefona", "telefonu"), ("odmor", "odmora", "odmoru"),
    ("put", "puta", "putu"), ("otok", "otoka", "otoku"), ("Krk", "Krka", "Krku"), ("Berlin", "Berlina", "Berlinu"),
]:
    noun_thing(lemma, g, dl)
for lemma, a, g, dl in [
    ("kuhinja", "kuhinju", "kuhinje", "kuhinji"), ("torba", "torbu", "torbe", "torbi"), ("slika", "sliku", "slike", "slici"),
    ("Italija", "Italiju", "Italije", "Italiji"), ("Fleka", "Fleku", "Fleke", "Fleki"),
]:
    noun_a(lemma, a, g, dl)
verbs("živjeti živi")
names("Berlin")
means("""
ključ: key
telefon: phone
torba: bag
kuhinja: kitchen
slika: picture
otok: island
odmor: holiday, rest
put: trip, way
gdje: where
živjeti: to live
Italija: Italy
""")
decoys("""
gdje: kamo
radi > ide
sjedi > spava
poslu > kinu
na > u
živi > ide
kinu > školi
""")

CH = chapter(15, [
    P("where-u", "In Zagreb, at the cinema: -u", "Where something is takes u plus the dative/locative (DL). Nouns in a consonant, in -o or in -e end in -u there: u Zagrebu, u kinu.",
      T("*Going* to a place takes u and the accusative. **Being** there takes u and a new case, the **dative/locative**, DL for short.",
        "In DL, nouns that end in a consonant add **-u**:",
        table=[["Idem u Zagreb.", "I'm going **to** Zagreb."], ["Ana je u Zagreb**u**.", "Ana is **in** Zagreb."]],
        de="Ich gehe **ins** Kino, ich bin **im** Kino: German switches from accusative to dative, and so does Croatian.",
        q=Q("Baka sjedi u ___. (park)", ["parku", "park"], "parku", "She isn't on her way, she's there already. So it's DL: park**u**.",
            en="Grandma is sitting in the park."),
        more=[
            M("Two names, one case", "Croatian grammars list a dative and a locative, in two separate rows. The forms are the same for every noun you'll meet, so Easy Croatian treats them as one case and writes **DL**. Older grammars did that too: one from 1604 lists only one."),
            M("Everyone gets an ending", "In the accusative, things stayed as they were. In DL, nothing does. And it doesn't matter anymore whether something is alive: *u park**u***, *na konj**u*** (on the horse)."),
            M("The stress may move", "In standard Croatian, the stress of some longer nouns shifts one syllable to the right as soon as there's an ending: *te*-**LE**-*fon* but *na te-le*-**FO**-*nu*, **KO**-*lač* but *ko*-**LA**-*ču*. In Zagreb, it was on that syllable all along."),
        ]),
      BITE,
      T("Nouns in **-o** and **-e** drop that letter and take the same **-u**:",
        table=[["kino", "u kin**u**", "at the cinema"], ["more", "u mor**u**", "in the sea"], ["auto", "u aut**u**", "in the car"]],
        q=Q("*jezero* is a lake. Riba je u ___.", ["jezeru", "jezero"], "jezeru", "jezero loses its -o and takes -u.", en="The fish is in the lake."),
        more=[
            M("Same ending as Zagreb", "So masculine and neuter go together again: one ending for both, **-u**. You'll see this pairing in every case from now on."),
            M("in and at", "English chooses between *in*, *at* and *on*. Croatian has only **u** and **na**, and no word for *at*. *At the hotel* is simply *u hotelu*, and *at a meeting* and *in a meeting* are the same thing."),
        ]),
      goal="Say who's in town"),
    P("where-i", "At school, in the kitchen: -i", "In DL, nouns in -a end in -i: u školi. Before that i, k turns into c and g into z: u Rijeci, u knjizi.",
      T("In DL, nouns in **-a** change it to **-i**. So the last letter tells you if Ana is still on her way (-u) or there already (-i):",
        table=[["Idem u škol**u**.", "I'm going to school."], ["Ana je u škol**i**.", "Ana is at school."]],
        de="in **die** Schule, in **der** Schule.",
        q=Q("*kuhinja* is a kitchen. Mama kuha u ___.", ["kuhinji", "kuhinju"], "kuhinji", "She's there, not on her way. So it's DL: kuhinj**i**.", en="Mom is cooking in the kitchen."),
        more=[
            M("Which case do you hear?", "Everything now hangs on one letter, so listen closely to the end of the word. With nouns in -a, there are two answers to one u: *u školu* (off to school), *u školi* (in class)."),
            M("More rooms and places", table=[["soba", "u sobi", "in the room"], ["kuća", "u kući", "in the house"], ["bolnica", "u bolnici", "in the hospital"], ["ulica", "na ulici", "in the street"]]),
        ]),
      BITE,
      T("Two letters change before this -i. **k** becomes **c**, and **g** becomes **z**:",
        table=[["Rijeka", "u Rije**ci**"], ["Amerika", "u Ameri**ci**"], ["knjiga", "u knji**zi**"]],
        q=Q("*slika* is a picture. In the picture: na ___.", ["slici", "sliki"], "slici", "-ka becomes -ci, and -ga becomes -zi."),
        more=[
            M("Why k turns into c", "It's an old sound change that happened before certain i's, long before Croatian was written. Italian has the same kind of thing: *amico* with a k, *amici* with a soft c. The third partner of the group is **h**, which turns into **s**. You'll rarely meet that one."),
            M("Who doesn't change", "Names and words for family keep their k: *baka* becomes *bak**i***, *Luka* becomes *Luk**i***. That comes up in the next chapter. A few other words refuse as well, such as *mačka*: *mački*."),
            M("Only in DL", "The change belongs to this one ending. In the accusative, everything stays: *Rijeku*, *knjigu*, *sliku*."),
        ]),
      T("That's all of DL for a single thing. Nouns in **-a** and all other feminine nouns take **-i**. The rest take **-u**:",
        table=[["ends in -a", "**-i**", "škola → škol**i**"], ["feminine without -a", "add **-i**", "ljubav → ljubav**i**"], ["ends in a consonant", "add **-u**", "Zagreb → Zagreb**u**"], ["ends in -o or -e", "**-u**", "kino → kin**u**"]],
        title="All the DL endings",
        q=Q("*obitelj* is feminine without -a. *In the family*: u ___.", ["obitelji", "obitelju"], "obitelji", "All feminine nouns end in -i in DL, with or without an -a."),
        more=[
            M("How to use it", "Ask only one thing: is the noun feminine? Then it's **-i**. Everything else is **-u**. That covers men in -a too, though: *tata* and *Luka* change like any noun in -a, so it's *tati* and *Luki*."),
        ]),
      goal="Find someone at school"),
    P("na-where", "At the seaside, at work, on the table: na", "Whatever takes na for going there takes na for being there: na moru, na poslu. And na is also on: na stolu.",
      T("A place that takes **na** for going there keeps its na for being there. Only the case changes, from accusative to DL:",
        table=[["Idem na more.", "Ana je na mor**u**."], ["Idem na plažu.", "Goran je na plaž**i**."]],
        q=Q("Ivan is standing in the square. Ivan je ___ trgu.", ["na", "u"], "na", "Going there was na trg, so being there is na trgu."),
        more=[
            M("u and na with the same noun", "Some nouns take both, and the meaning shifts from literal to figurative:",
              table=[["**u** moru", "in the water, swimming"], ["**na** moru", "at the seaside, on holiday"], ["**u** selu", "in the village"], ["**na** selu", "in the countryside"]]),
            M("Islands and squares", "As with going there: *na Braču*, *na Krku*, *na trgu*. If you've learned a place with na once, you know it for both directions."),
        ]),
      BITE,
      T("It's the same with everything you go to do: you go *na posao*, and then you're *na poslu*. Two of these words also change before the ending:",
        "**sastanak** drops its last **a**, as in pas → psa. **posao** drops its **a** too, and its **o** turns into **l**: posl- → na poslu.",
        table=[["na posao", "na posl**u**", "at work"], ["na sastanak", "na sastank**u**", "in a meeting"], ["na koncert", "na koncert**u**", "at a concert"]],
        de="**auf** der Arbeit, **auf** einem Konzert: na is a good match for auf.",
        q=Q("Ana je na ___. (ručak)", ["ručku", "ručaku"], "ručku", "ručak loses its last a first, as in pas → psu: na ručku.", en="Ana is at lunch."),
        more=[
            M("More things you can be at", table=[["na večeri", "at supper"], ["na odmoru", "on holiday"], ["na putu", "on a trip"], ["na fakultetu", "at university"]]),
            M("Why posao looks so odd", "Its o is the l from chapter 11, the one that turned into o at the end of a word: *posal* became *posao*. With an ending, the old l comes back and the a drops out: **posl**-*u*. It's the same trick as in *topao – topla*."),
        ]),
      BITE,
      T("**na** with DL also means *on*, as in on the table, on TV or on the phone. Only pictures are different from English. In Croatian, you're **on** a picture:",
        table=[["na stol**u**", "on the table"], ["na televizij**i**", "on TV"], ["na slic**i**", "in the picture"]],
        de="**auf** dem Tisch, **auf** dem Bild.",
        q=Q("*The cat is on the table.*", ["Mačka je na stolu.", "Mačka je na stol."], "Mačka je na stolu.", "It's lying there, so: na stolu."),
        more=[
            M("Out in the weather", "For sun, rain and wind, Croatian says **na** where English says *in*. You're exposed to it:",
              table=[["na kiši", "in the rain"], ["na suncu", "in the sun"], ["na snijegu", "in the snow"], ["na zraku", "in the fresh air"], ["na hladnoći", "in the cold"]]),
            M("Media too", table=[["na televiziji", "on TV"], ["na radiju", "on the radio"], ["na telefonu", "on the phone"], ["na filmu", "in a film"], ["na nebu", "in the sky"]]),
        ]),
      goal="Say who's at work"),
    P("gdje", "Where? gdje", "gdje asks where something is, kamo where it's going. živjeti (živi) is to live: Živim u Berlinu.",
      T("Croatian has two words for *where*. **kamo** asks where someone is *going*, and the answer stands in the accusative. **gdje** asks where someone *is*, and the answer stands in DL:",
        table=[["**Kamo** ideš?", "Where are you going?"], ["**Gdje** si?", "Where are you?"]],
        de="kamo is **wohin**, gdje is **wo**.",
        q=Q("*Gdje je Ivan?*", ["Na plaži.", "Na plažu."], "Na plaži.", "gdje asks where he is, so the answer ends in -i: na plaži."),
        more=[
            M("In real life", "Many Croatians use **gdje** for both and say *Gdje ideš?* In Zagreb, Split and Rijeka, it's often just *di*: *Di si?* In writing, keep gdje and kamo apart."),
            M("How to answer", "As usual, the place alone is enough: *Gdje je Ivan? Na poslu.* If you add the verb, it goes second: *Na poslu je.*"),
            M("How to say it", "The gdj at the start looks worse than it is. In normal speech, the g almost vanishes: *dye*. In Montenegro, they even write it that way, *đe*."),
        ]),
      BITE,
      T("**živjeti (živi)** is to live. Now you can say where you live:",
        table=[["Gdje živi**š**?", "Where do you live?"], ["Živi**m** u Berlinu.", "I live in Berlin."]],
        q=Q("*We live in Split.* ___ u Splitu.", ["Živimo", "Živim"], "Živimo", "-mo is we, as always."),
        more=[
            M("Verbs in -jeti again", "**živjeti** follows the rule for *vidjeti* and *voljeti*: -jeti becomes -i. So the brackets hold nothing new."),
            M("Live and be alive", "živjeti is both, like German *leben* and *wohnen* in one: *Živim u Berlinu* and *Riba živi u moru*."),
        ]),
      goal="Say where you live"),
    P("go-or-be", "Going there, or there already?", "Going there takes the accusative, being there DL: Idem u školu. U školi sam. u stays u, and na stays na: Idem na posao. Na poslu sam.",
      T("**sam** goes second. But u never leaves its noun, so *u školi* counts as **one** piece, and sam comes after it:",
        table=[["**U školi** sam.", "I'm at school."], ["**Na poslu** smo.", "We're at work."]],
        q=Q("*I'm in Zagreb.*", ["U Zagrebu sam.", "U sam Zagrebu."], "U Zagrebu sam.", "u never leaves its noun. Then comes sam. Ja sam u Zagrebu is fine too."),
        more=[
            M("Two orders", "*U školi sam* and *Ja sam u školi* are both right. The first answers *Where are you?* The second needs ja only because something has to stand before sam."),
        ]),
      BITE,
      T("u and na go with both cases, and the meaning decides which. On the move, it's the **accusative**. There already, it's **DL**:",
        table=[["on the move", "Idem u škol**u**."], ["there already", "U škol**i** sam."]],
        de="**Wohin?** In die Schule. **Wo?** In der Schule. The same question decides it.",
        q=Q("Ana putuje na ___.", ["more", "moru"], "more", "She's on her way, so it's the accusative: na more.", en="Ana is travelling to the seaside."),
        more=[
            M("Verbs that fool you", "Ask whether the place changes. *Ana pliva u moru* has a lot of movement, but she stays in the sea the whole time, so it's DL. *Ana trči u školu*: at the end, she's somewhere else, so it's the accusative."),
            M("Latin does it with in", "*in urbem* is into the city, *in urbe* in the city. Germans have it easiest, because *Wohin?* and *Wo?* sort every sentence."),
        ]),
      goal="Go there, be there"),
], {
    "title": "Places",
    "paragraphs": [
        "Going somewhere takes u or na and the accusative. Being somewhere takes u or na and the dative/locative, DL for short.",
        "Nouns in a consonant, -o or -e end in -u: u Zagrebu, u kinu. Nouns in -a end in -i: u školi. Feminine nouns without -a add -i: u ljubavi.",
        "Before that -i, k becomes c and g becomes z: Rijeka → u Rijeci, knjiga → u knjizi.",
        "Places and events that take na keep it: na moru, na plaži, na poslu. na is also on: na stolu.",
        "Some words change before the ending: sastanak → na sastanku (the a drops), posao → na poslu (the a drops, o turns into l).",
        "gdje is where, kamo is where to. In everyday speech, many people say gdje for both.",
    ],
    "table": {"head": ["", "Going there", "Being there"], "rows": [
        ["Zagreb", "u Zagreb", "u Zagrebu"], ["kino", "u kino", "u kinu"], ["škola", "u školu", "u školi"],
        ["Rijeka", "u Rijeku", "u Rijeci"], ["more", "na more", "na moru"], ["posao", "na posao", "na poslu"]]},
    "examples": ["Ana je u Zagrebu.", "Mama kuha u kuhinji.", "Tata je na poslu.", "Gdje živiš?"],
}, [
    # u + -u
    S("Ana je u Zagrebu.", "Ana is in Zagreb.", "where-u", pick=("Zagrebu", ["Zagrebu", "Zagreb", "Zagreba"]), mean=["Ana is going to Zagreb."]),
    S("Ivan je u hotelu.", "Ivan is at the hotel.", "where-u", chip=("hotel", "u", ["u", "a", "i"]), mean=["Ivan is going to the hotel."]),
    S("Baka sjedi u parku.", "Grandma is sitting in the park.", "where-u", pick=("parku", ["parku", "park", "parka"])),
    S("Goran radi u restoranu.", "Goran works in a restaurant.", "where-u", pick=("restoranu", ["restoranu", "restoran", "restorana"]),
      mean=["Goran is going to a restaurant."]),
    S("Ključ je u džepu.", "The key is in my pocket.", "where-u", pick=("džepu", ["džepu", "džep", "džepa"]), alt=["Ključ je u mom džepu."],
      mean=["The phone is in my pocket."]),
    S("Ivan je u kinu.", "Ivan is at the cinema.", "where-u", bite=2, pick=("kinu", ["kinu", "kino", "kina"]), mean=["Ivan is going to the cinema."]),
    S("Ana pliva u moru.", "Ana is swimming in the sea.", "where-u", bite=2, pick=("moru", ["moru", "more", "mora"]), mean=["Ana is swimming in the lake."]),
    S("Riba je u jezeru.", "The fish is in the lake.", "where-u", bite=2, pick=("jezeru", ["jezeru", "jezero", "jezera"]), mean=["The dog is in the lake."]),
    S("Fleka spava u autu.", "Fleka is sleeping in the car.", "where-u", bite=2, pick=("autu", ["autu", "auto", "auta"]), mean=["Fleka is driving the car."]),
    # u + -i
    S("Ana je u školi.", "Ana is at school.", "where-i", pick=("školi", ["školi", "školu", "škola"]), mean=["Ana is going to school."]),
    S("Mama kuha u kuhinji.", "Mom is cooking in the kitchen.", "where-i", pick=("kuhinji", ["kuhinji", "kuhinju", "kuhinja"])),
    S("Ivan spava u sobi.", "Ivan is sleeping in his room.", "where-i", pick=("sobi", ["sobi", "sobu"]), alt=["Ivan spava u svojoj sobi."],
      mean=["Ivan is sleeping in the kitchen."]),
    S("Baka je u bolnici.", "Grandma is in the hospital.", "where-i", pick=("bolnici", ["bolnici", "bolnicu"]), mean=["Grandma is going to the hospital."]),
    S("Knjiga je u torbi.", "The book is in the bag.", "where-i", chip=("torb", "i", ["i", "u", "a"]), mean=["The key is in the bag."]),
    S("Ana je u Americi.", "Ana is in America.", "where-i", bite=2, pick=("Americi", ["Americi", "Ameriki", "Ameriku"]), mean=["Ana is going to America."]),
    S("Vlak je u Rijeci.", "The train is in Rijeka.", "where-i", bite=2, pick=("Rijeci", ["Rijeci", "Rijeki", "Rijeku"]), mean=["The train is going to Rijeka."]),
    S("Novac je u knjizi.", "The money is in the book.", "where-i", bite=2, pick=("knjizi", ["knjizi", "knjigi", "knjigu"]), mean=["The money is in the bag."]),
    S("Goran radi u Rijeci.", "Goran works in Rijeka.", "where-i", bite=2, pick=("Rijeci", ["Rijeci", "Rijeki", "Rijeku"]), mean=["Goran is leaving for Rijeka."]),
    # na: places
    S("Ana je na moru.", "Ana is at the seaside.", "na-where", pick=("na", ["na", "u"]), mean=["Ana is swimming in the sea."],
      why="Going there is na more, so being there is na moru. In the water would be u moru."),
    S("Goran spava na plaži.", "Goran is sleeping on the beach.", "na-where", pick=("plaži", ["plaži", "plažu", "plaža"])),
    S("Baka sjedi na trgu.", "Grandma is sitting in the square.", "na-where", pick=("na", ["na", "u"]), mean=["Grandma is sitting in the park."]),
    S("Mi smo na Krku.", "We're on the island of Krk.", "na-where", pick=("Krku", ["Krku", "Krk"]), alt=["Na Krku smo.", "Mi smo na otoku Krku."],
      mean=["We're going to the island of Krk."]),
    # na: things you do
    S("Tata je na poslu.", "Dad is at work.", "na-where", bite=2, pick=("poslu", ["poslu", "posao", "posalu"]), mean=["Dad is going to work."],
      note="**posao** changes before an ending: the a drops and the o turns into l, so na **poslu**."),
    S("Mama je na sastanku.", "Mom is in a meeting.", "na-where", bite=2, pick=("sastanku", ["sastanku", "sastanak", "sastanaku"]),
      mean=["Mom is at a concert."], note="**sastanak** drops its last a before the ending: na **sastanku**."),
    S("Ana je na koncertu.", "Ana is at a concert.", "na-where", bite=2, chip=("koncert", "u", ["u", "a", "i"]), mean=["Ana is in a meeting."]),
    S("Baka je na odmoru.", "Grandma is on holiday.", "na-where", bite=2, pick=("odmoru", ["odmoru", "odmor"]), mean=["Grandma is at work."]),
    S("Goran je na putu.", "Goran is on a trip.", "na-where", bite=2, pick=("na", ["na", "u"]), mean=["Goran is on holiday."],
      note="**na putu** can also mean *on the way*."),
    # na: on
    S("Juha je na stolu.", "The soup is on the table.", "na-where", bite=3, pick=("stolu", ["stolu", "stol", "stola"])),
    S("Mačka spava na stolu.", "The cat is sleeping on the table.", "na-where", bite=3, pick=("na", ["na", "u"]), mean=["The cat is sleeping in the car."]),
    S("Pas je na slici.", "The dog is in the picture.", "na-where", bite=3, pick=("slici", ["slici", "sliki", "sliku"]), mean=["The dog is in the kitchen."]),
    S("Nogomet je na televiziji.", "Football is on TV.", "na-where", bite=3, pick=("televiziji", ["televiziji", "televiziju"]), alt=["Na televiziji je nogomet."],
      mean=["The movie is on TV.", "Football is on the beach."]),
    S("Mama je na telefonu.", "Mom is on the phone.", "na-where", bite=3, pick=("telefonu", ["telefonu", "telefon"]), mean=["Mom is on TV."]),
    # gdje
    S("Gdje je Ivan?", "Where is Ivan?", "gdje", pick=("Gdje", ["Gdje", "Kamo"]), mean=["Where is Ivan going?"],
      ask=[("Choose the answer.", ["U školi.", "U školu."], "U školi.", "gdje asks where he is: -i.")]),
    S("Gdje je moj telefon?", "Where is my phone?", "gdje", pick=("Gdje", ["Gdje", "Kamo"]), mean=["Where is my bag?"],
      ask=[("Choose the answer.", ["U torbi.", "U torbu."], "U torbi.", "It's in there already: -i.")]),
    S("Gdje si?", "Where are you? (to a friend)", "gdje", pick=("Gdje", ["Gdje", "Kamo"]), mean=["Where are you going? (to a friend)"], wrong=["Kamo", "ste"],
      ask=[("Choose the answer.", ["Na poslu.", "Na posao."], "Na poslu.", "The question is where you *are*.")]),
    S("Gdje radiš?", "Where do you work? (to a friend)", "gdje", mean=["Where are you going? (to a friend)"], wrong=["Kamo", "ideš"],
      ask=[("Choose the answer.", ["U restoranu.", "U restoran."], "U restoranu.", "You work *in* it: -u.")]),
    S("Gdje je kava?", "Where is the coffee?", "gdje", mean=["Who has the coffee?"], wrong=["Kamo"],
      ask=[("Choose the answer.", ["Na stolu.", "Na stol."], "Na stolu.", "It's standing there: -u.")]),
    S("Gdje živiš?", "Where do you live? (to a friend)", "gdje", bite=2, pick=("živiš", ["živiš", "živi", "živim"]), mean=["Where do you work? (to a friend)"],
      wrong=["Kamo"], ask=[("Choose the answer.", ["Živim u Berlinu.", "Idem u Berlin."], "Živim u Berlinu.", "The question is where you live.")]),
    S("Živim u Berlinu.", "I live in Berlin.", "gdje", bite=2, pick=("Berlinu", ["Berlinu", "Berlin", "Berlina"]), mean=["I'm going to Berlin."]),
    S("Ana živi u Zagrebu.", "Ana lives in Zagreb.", "gdje", bite=2, pick=("Zagrebu", ["Zagrebu", "Zagreb"]), mean=["Ana works in Zagreb."]),
    S("Baka živi na otoku.", "Grandma lives on an island.", "gdje", bite=2, pick=("na", ["na", "u"]), mean=["Grandma is travelling to an island."]),
    S("Živimo u Splitu.", "We live in Split.", "gdje", bite=2, pick=("Živimo", ["Živimo", "Živim", "Žive"]), mean=["I live in Split."]),
    # Going or being
    S("U školi sam.", "I'm at school.", "go-or-be", pick=("školi", ["školi", "školu"]), alt=["Ja sam u školi."], mean=["I'm going to school."], wrong=["školu", "smo"]),
    S("Na poslu sam.", "I'm at work.", "go-or-be", pick=("poslu", ["poslu", "posao"]), alt=["Ja sam na poslu."], mean=["I'm going to work."], wrong=["posao"]),
    S("Na moru smo.", "We're at the seaside.", "go-or-be", pick=("moru", ["moru", "more"]), alt=["Mi smo na moru."], mean=["We're going to the seaside."], wrong=["more", "sam"]),
    S("U kinu smo.", "We're at the cinema.", "go-or-be", pick=("kinu", ["kinu", "kino"]), alt=["Mi smo u kinu."], mean=["We're going to the cinema."], wrong=["kino", "sam"]),
    S("Već sam na plaži.", "I'm already at the beach.", "go-or-be", pick=("plaži", ["plaži", "plažu"]), alt=["Ja sam već na plaži."], mean=["I'm still at the beach."]),
    S("Sutra idemo u Rijeku.", "We're going to Rijeka tomorrow.", "go-or-be", bite=2, pick=("Rijeku", ["Rijeku", "Rijeci"]), alt=["Idemo sutra u Rijeku."],
      mean=["We're in Rijeka tomorrow."]),
    S("Danas sam u Splitu.", "I'm in Split today.", "go-or-be", bite=2, pick=("Splitu", ["Splitu", "Split"]), alt=["Ja sam danas u Splitu."],
      mean=["I'm going to Split today."]),
    S("Ivan ide u bolnicu.", "Ivan is going to the hospital.", "go-or-be", bite=2, pick=("bolnicu", ["bolnicu", "bolnici"]), mean=["Ivan is in the hospital."]),
    S("Goran više nije na poslu.", "Goran isn't at work anymore.", "go-or-be", bite=2, pick=("poslu", ["poslu", "posao"]), mean=["Goran doesn't go to work anymore."]),
    S("Tata vozi auto, mama je u autu.", "Dad is driving the car, Mom is in the car.", "go-or-be", bite=2, pick=("autu", ["autu", "auto"]),
      alt=["Tata vozi auto, a mama je u autu."], mean=["Mom is driving the car, Dad is in the car."]),
    # Practice
    X("Pas je u jezeru.", "The dog is in the lake.", "where-u", bite=2, pick=("jezeru", ["jezeru", "jezero"]), mean=["The dog is at the seaside."]),
    X("Moj ključ je u autu.", "My key is in the car.", "where-u", bite=2, pick=("autu", ["autu", "auto"]), mean=["My key is in the bag."]),
    X("Goran nije sretan u ljubavi.", "Goran isn't lucky in love.", "where-i", pick=("ljubavi", ["ljubavi", "ljubavu"]),
      why="ljubav is feminine without -a. Here it adds -i: u ljubavi.", mean=["Goran is lucky in love."]),
    X("Moj brat je u Americi.", "My brother is in America.", "where-i", bite=2, pick=("Americi", ["Americi", "Ameriku"]), mean=["My brother is going to America."]),
    X("Moj pas nije u kući.", "My dog isn't in the house.", "where-i", pick=("kući", ["kući", "kuću"]), mean=["My dog isn't in the car."]),
    X("Goran sjedi na suncu.", "Goran is sitting in the sun.", "na-where", bite=3, pick=("na", ["na", "u"]), mean=["Goran is sitting on the table."],
      why="Croatians sit *on* the sun: na suncu. In the same way: na kiši, in the rain."),
    X("Koncert je na trgu.", "The concert is in the square.", "na-where", pick=("trgu", ["trgu", "trg"]), mean=["The concert is at the beach."]),
    X("Kakvo je vrijeme na moru?", "What's the weather like at the seaside?", "na-where", pick=("moru", ["moru", "more"]), mean=["What's the sea like?", "What's the weather like in the mountains?"]),
    X("Gdje živi Ana?", "Where does Ana live?", "gdje", bite=2, mean=["Where is Ana going?"], wrong=["Kamo"], alt=["Gdje Ana živi?"],
      ask=[("Choose the answer.", ["U Zagrebu.", "U Zagreb."], "U Zagrebu.", "She lives there: -u.")]),
    X("Moja sestra živi u Italiji.", "My sister lives in Italy.", "gdje where-i", bite=2, pick=("Italiji", ["Italiji", "Italiju"]), mean=["My sister is travelling to Italy."],
      alt=["Sestra živi u Italiji."]),
    X("Još smo na putu.", "We're still on the way.", "go-or-be na-where", pick=("putu", ["putu", "put"]), alt=["Mi smo još na putu."], mean=["We're already on the way."]),
    X("Idem u kuhinju, gladan sam.", "I'm going to the kitchen, I'm hungry. (a man speaking)", "go-or-be", bite=2, pick=("kuhinju", ["kuhinju", "kuhinji"]),
      wrong=["gladna"], mean=["I'm in the kitchen, I'm hungry. (a man speaking)"]),
    # Two sentences in one
    J("Ana živi u Zagrebu, ali radi u Rijeci.", "Ana lives in Zagreb, but she works in Rijeka.", "gdje where-i where-u", "Ana živi u Zagrebu.", "Radi u Rijeci.", pick=("Rijeci", ["Rijeci", "Rijeku", "Rijeka"]), mean=["Ana works in Zagreb, but she lives in Rijeka."],
      form="Working there is being there, so DL: Rijeka → u **Rijeci**. Before the -i, k turns into c."),
    J("Ne idem na koncert jer sam na poslu.", "I'm not going to the concert because I'm at work.", "go-or-be na-where", "Ne idem na koncert.", "Na poslu sam.", pick=("koncert", ["koncert", "koncertu"]), mean=["I'm not at work because I'm going to the concert."]),
    J("Mama je u kuhinji jer smo gladni.", "Mom is in the kitchen because we're hungry.", "where-i", "Mama je u kuhinji.", "Gladni smo.", pick=("kuhinji", ["kuhinji", "kuhinju", "kuhinja"]), mean=["Mom is in the kitchen because she's hungry."]),
], Story("Gdje je Fleka?", "Where is Fleka?",
    L("ana", "Gdje je Fleka? Nije u kući.", "Where is Fleka? He isn't in the house."),
    L("ivan", "Možda je u autu. Voli auto.", "Maybe he's in the car. He loves the car."),
    L("ana", "Ne, auto je prazan.", "No, the car is empty."),
    L("baka", "Gdje je moja torba? Ručak je u torbi!", "Where's my bag? Lunch is in the bag!",
      ask=("What else is missing?", ["the bag with the lunch", "the car", "Ivan's phone"], "the bag with the lunch", "Ručak je u torbi: lunch is in the bag.")),
    L("ivan", "Vidim Fleku! Na plaži je!", "I can see Fleka! He's at the beach!"),
    L(None, "Fleka sjedi na suncu. Torba više nije puna.", "Fleka is sitting in the sun. The bag isn't full anymore.",
      ask=("Where is the lunch now?", ["in Fleka", "in the car", "on the table"], "in Fleka", "više nije puna: not full anymore.")),
    L("baka", "Idem na plažu!", "I'm going to the beach!",
      ask=("Is Grandma at the beach yet?", ["No, she's on her way.", "Yes, she's there."], "No, she's on her way.", "na plaž**u**: going there. At the beach would be na plaž**i**.")),
))

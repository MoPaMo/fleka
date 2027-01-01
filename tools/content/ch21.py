"""EC 21: from: iz, s and od; from ... to; before and after."""
from fleka import (J, BITE, L, M, P, Q, S, Story, T, X, chapter, decoys, means, noun_thing, senses, show)

for lemma, g, dl in [("drvo", "drva", "drvu"), ("kamen", "kamena", "kamenu"), ("jutro", "jutra", "jutru"), ("podne", "podneva", "podnevu"),
                     ("ponoć", "ponoći", "ponoći")]:
    noun_thing(lemma, g, dl)
means("""
iz: from, out of
s: from, off
sa: from, off
od: from, made of
do: to, until
odakle: where from
dokad: until when
poslije: after, later
drvo: wood, tree
kamen: stone
jutro: morning
""")
senses("""
večeri² > večer: evening
""")
decoys("""
iz > u
s > na
sa > na
od > kod
do > od
prije: poslije
odakle: kamo
dokad > kada
""")

EVENING = {"večeri": "večeri²"}  # not večera, supper

CH = chapter(21, [
    P("iz", "Back from school: iz", "iz is from, wherever you went with u: u školu, iz škole. It takes the genitive: iz Splita, iz bolnice.",
      T("Going, being and coming back each take their own case. You know the first two, u with the accusative and u with DL. *From* is **iz**, and it takes the **genitive**:",
        table=[["going there", "**u** škol**u**"], ["being there", "**u** škol**i**"], ["coming back", "**iz** škol**e**"]],
        de="**aus** der Schule: iz is aus.",
        q=Q("Ivan is on his way home from hospital: Ivan se vraća iz ___.", ["bolnice", "bolnici"], "bolnice",
            "iz takes the genitive: bolnic**e**.", en="Ivan is coming back from hospital."),
        more=[
            M("Three questions, three cases", "Every place in Croatian has a set of three, and once you know the first, you know them all. German uses two cases for it, Latin has *in* with two cases and *ex*."),
            M("From where, not off", "English *off* has no match. *I'm off work* is simply *Nisam na poslu*, I'm not at work."),
        ]),
      T("Masculine and neuter nouns take **-a** after iz, as always in the genitive:",
        table=[["kino", "iz kin**a**", "from the cinema"], ["Zagreb", "iz Zagreb**a**", "from Zagreb"]],
        q=Q("*from the park*", ["iz parka", "iz parku"], "iz parka", "u parku is where you are. Out of it: iz park**a**."),
        more=[
            M("Where the stress falls", "**iz** leans on the next word and is said together with it: *iz-kina*. Before s, z, š and ž, the two sounds often melt: *iz škole* is close to *ishkole*."),
        ]),
      BITE,
      T("**odakle** is *where from*. You answer with **iz** and the genitive, also when you say where you were born:",
        table=[["Odakle si?", "Where are you from?"], ["Iz Berlin**a** sam.", "I'm from Berlin."]],
        q=Q("You ask your new teacher:", ["Odakle ste?", "Kamo idete?"], "Odakle ste?", "odakle is where *from*. kamo is where *to*. And ste, because you're being polite."),
        more=[
            M("Born there or coming from there?", "*Iz Rijeke sam* means that Rijeka is your home town. *Dolazim iz Rijeke* can also mean that you've just come from there."),
            M("odakle and otkud", "Both ask where from. **Otkud ti?** alone is what you say when you run into someone unexpectedly: *What are you doing here?*"),
            M("From here", "*from here* is one word: **odavde**. You can't say *od ovdje*."),
        ]),
      goal="Say where you're from"),
    P("s", "Back from the seaside: s", "s is from, wherever you went with na: na more, s mora. Before s, z, š and ž it's sa: sa sastanka.",
      T("iz only works for places that take **u**. Everything that takes **na** has another word for *from*. It's **s**, and it takes the genitive too:",
        table=[["**u** kino", "**iz** kina"], ["**na** plažu", "**s** plaže"], ["**na** posao", "**s** posla"]],
        q=Q("Going there was *na koncert*. Ana dolazi ___ koncerta.", ["s", "iz"], "s", "na there, s back. u there, iz back.", en="Ana is coming from the concert."),
        more=[
            M("Say it with the next word", "An s alone is no syllable. *s posla* is said *sposla*, *s mora* like *smora*. It's always written as a separate word."),
            M("One mistake Croatians make as well", "Many say *iz* where *s* would be right, or the other way round. The rule is simple enough, though: **u – iz, na – s**. You never have to learn a place twice."),
        ]),
      BITE,
      T("**s** is hard to say before another s. So before a word with **s, z, š** or **ž**, it becomes **sa**:",
        table=[["s posla", "from work"], ["**sa** sastanka", "from the meeting"], ["**sa** stola", "off the table"]],
        q=Q("The cat jumps down. It's coming ___ stola.", ["sa", "s"], "sa", "stol starts with s: **sa** stola. It also means *off*, since the cat was *na* stolu."),
        more=[
            M("sa in everyday life", "Plenty of people say sa before any word, *sa mora* for instance. Nobody will mind. In careful writing, keep it for s, z, š and ž."),
        ]),
      T("Islands take na. So people who come from an island aren't iz, but **s** Krka or **s** Hvara.",
        q=Q("Marko was born on Korčula. Marko je ___ Korčule.", ["s", "iz"], "s", "na Korčuli, s Korčule.", en="Marko is from Korčula."),
        more=[
            M("Compass and mountains too", "Everything from chapter 6 that took na comes back with s: *s planine* (from the mountain), *s trga* (from the square), *sa sjevera* (from the north)."),
        ]),
      goal="Get back from a trip"),
    P("od", "From Grandma's, made of wood: od", "od is from a person: kod bake, od bake. It also says what something is made of: od drva.",
      T("People have a third *from*. If you were **kod** someone, you come back **od** them. Both take the genitive, so the noun stays the same:",
        table=[["kod bake", "**od** bak**e**", "from Grandma's"], ["kod zubara", "**od** zubar**a**", "from the dentist's"]],
        de="**vom** Zahnarzt, **von** Oma: od is von with people.",
        q=Q("Ivan dolazi ___ zubara.", ["od", "iz"], "od", "iz zubara would be *out of the inside of the dentist*.", en="Ivan is coming from the dentist's."),
        more=[
            M("The whole system", head=True, table=[["going there", "being there", "coming back"], ["**u** sobu", "**u** sobi", "**iz** sobe"], ["**na** plažu", "**na** plaži", "**s** plaže"], ["zubaru", "**kod** zubara", "**od** zubara"], ["kamo?", "gdje?", "odakle?"]]),
            M("Going kod someone", "For people, the first column is DL alone: *Idem zubaru.* In speech, many say *Idem **kod** zubara*, and in Serbia and Bosnia, that's the normal way."),
        ]),
      T("Presents and messages come from people, so they take **od** as well: **poruka od Ane**, a message from Ana.",
        q=Q("*a present from my brother*", ["poklon od mog brata", "poklon iz mog brata"], "poklon od mog brata", "From a person: od. And you know mog brata."),
        more=[
            M("Whoever gives it", "od names the sender, DL the receiver. Both fit in one sentence: *poruka od Ane mojoj sestri*, a message from Ana to my sister."),
        ]),
      BITE,
      T("**od** also says what something is made of. *Apple juice* is *juice of apple* in Croatian. **drvo** is wood, **kamen** is stone:",
        table=[["sok **od** jabuke", "apple juice"], ["kuća **od** drva", "a wooden house"], ["most **od** kamena", "a stone bridge"]],
        q=Q("*sok od jabuke*. What's in it?", ["apples", "a letter from an apple"], "apples", "Juice made of apple: sok od jabuke."),
        more=[
            M("Juice and houses", "English puts the material in front: *apple juice*, *stone house*. Croatian says what it's *of*. There are adjectives too, like *drvena kuća*, a wooden house. Chapter 33 is about those."),
        ]),
      goal="Talk about presents"),
    P("od-do", "From eight till four: od, do", "od ... do ... is from ... to ..., for places and times: od Zagreba do Splita, od osam do četiri. On its own, do is until.",
      T("**od** is where something starts, and **do** is where it stops. That works for places and for times. Nouns stand in the genitive, and numbers don't change:",
        table=[["**od** Zagreb**a** **do** Split**a**", "from Zagreb to Split"], ["**od** osam **do** četiri", "from eight till four"], ["**do** jutr**a**", "until morning"]],
        q=Q("Radim od osam do ___.", ["četiri", "četira"], "četiri", "Numbers stay as they are. How convenient!", en="I work from eight till four."),
        more=[
            M("Since when", "With **od**, the present tells you that something is still going on: *Radim ovdje od petka.* I've been working here since Friday. English needs *have been*, but Croatian and German don't: *Ich arbeite seit Freitag hier.*"),
        ]),
      T("On its own, **do** is *as far as* with a place, and *until* with a time: Idemo **do mosta**. We're going as far as the bridge.",
        q=Q("*podne* is noon and hides a -v-: podneva. *Ana spava do podneva.* When does she get up?", ["at noon", "in the afternoon, at one"], "at noon", "do podneva: until noon. You'll often hear do podne, too."),
        more=[
            M("A family of time words", table=[["**odsad**", "from now on"], ["**dosad**", "until now"], ["**odavno**", "for a long time"], ["**odnedavno**", "since recently"]]),
            M("For a long time", "*Odavno ne jedem meso* is *I haven't eaten meat for a long time*. Again it's a present, because it's still true."),
        ]),
      BITE,
      T("**dokad** asks *until when*. You answer with **do**:",
        table=[["Dokad radiš?", "Until when are you working?"], ["Do pet.", "Until five."]],
        q=Q("*Dokad ste ovdje?*", ["Do nedjelje.", "U nedjelju."], "Do nedjelje.", "Until when? Until Sunday: do nedjelj**e**. U nedjelju is *on Sunday*."),
        more=[
            M("otkad and dokad", "The twin of dokad is **otkad**, *since when*: *Otkad si ovdje? Od petka.* English would ask *How long have you been here?* Croatian asks for the starting point."),
            M("In one word", "*otkad*, *dokad*, *dosad* are written as one word. You'll often see *od kada* or *do sada*, but Croatian spelling wants them together."),
        ]),
      goal="Say from when to when"),
    P("before-after", "Before work, after lunch", "prije (before) and poslije (after) take the genitive: prije posla, poslije ručka. On its own, poslije is later.",
      T("**prije** is *before*, and **poslije** is *after*. The noun that follows stands in the genitive:",
        table=[["**prije** posl**a**", "before work"], ["**poslije** ručk**a**", "after lunch"]],
        q=Q("*After school we're going to the beach.* Poslije ___ idemo na plažu.", ["škole", "školu"], "škole", "poslije takes the genitive: škol**e**."),
        more=[
            M("After, twice", "**poslije** and **nakon** both mean *after*. Only poslije can stand alone. nakon always needs a noun: *nakon ručka*."),
            M("How poslije is said", "It breaks the rule from chapter 1. Although ije stands at the very end, many people say *pos-lye*, with two syllables."),
        ]),
      BITE,
      T("Without a noun, **poslije** is simply *later*:",
        table=[["Poslije idemo u kino.", "Later we're going to the cinema."], ["Dolazim poslije.", "I'm coming later."]],
        q=Q("*Idemo poslije.* When are you going?", ["later", "after somebody"], "later", "No noun follows, so it's just later."),
        more=[
            M("prije alone", "**prije** without a noun is *earlier* or *before that*. So the pair is *prije* and *poslije*, earlier and later."),
        ]),
      goal="Plan your day"),
], {
    "title": "From",
    "paragraphs": [
        "Each way of going somewhere has its own way back. u – iz, na – s, kod – od.",
        "All of them take the genitive (G): iz škole, s mora, od bake. So do the words **do** (until), **prije** (before) and **poslije** (after).",
        "s becomes sa before s, z, š and ž: sa sastanka. Many people say sa more often than that, and it's fine.",
        "od also tells you what something is made of (od drva), and starts a stretch of time or road: od osam do četiri.",
        "nakon is another word for after. It always needs a noun: nakon ručka.",
    ],
    "table": {"head": ["", "Going", "Being", "Coming back"], "rows": [
        ["škola", "u školu", "u školi", "iz škole"], ["Zagreb", "u Zagreb", "u Zagrebu", "iz Zagreba"], ["more", "na more", "na moru", "s mora"],
        ["posao", "na posao", "na poslu", "s posla"], ["baka", "baki", "kod bake", "od bake"]]},
    "examples": ["Iz Berlina sam.", "Ivan dolazi s posla.", "Vraćam se od bake.", "Radim od osam do četiri."],
}, [
    S("Ana dolazi iz škole.", "Ana is coming from school.", "iz", pick=("škole", ["škole", "školi", "školu"]), mean=["Ana is going to school."]),
    S("Ivan se vraća iz Zagreba.", "Ivan is coming back from Zagreb.", "iz", pick=("Zagreba", ["Zagreba", "Zagrebu", "Zagreb"]), mean=["Ivan is going to Zagreb."]),
    S("Baka se vraća iz bolnice.", "Grandma is coming back from hospital.", "iz", pick=("bolnice", ["bolnice", "bolnicu", "bolnici"]), mean=["Grandma is in hospital."]),
    S("Vraćam se iz kina.", "I'm coming back from the cinema.", "iz", pick=("iz", ["iz", "u", "na"]), mean=["I'm going to the cinema."]),
    S("Mačka dolazi iz kuhinje.", "The cat is coming from the kitchen.", "iz", pick=("kuhinje", ["kuhinje", "kuhinji", "kuhinju"]), mean=["The cat is in the kitchen."]),
    S("Vlak dolazi iz Rijeke.", "The train is coming from Rijeka.", "iz", pick=("Rijeke", ["Rijeke", "Rijeku", "Rijeci"]), mean=["The train is going to Rijeka."]),
    S("Odakle si?", "Where are you from? (to a friend)", "iz", bite=2, pick=("Odakle", ["Odakle", "Kamo", "Gdje"]), mean=["Where are you? (to a friend)"], wrong=["Kamo", "ste"],
      ask=[("Choose the answer.", ["Iz Splita.", "U Splitu."], "Iz Splita.", "Where *from*: iz.")]),
    S("Odakle ste?", "Where are you from? (polite)", "iz", bite=2, pick=("Odakle", ["Odakle", "Kamo", "Gdje"]), mean=["Where are you going? (polite)"], wrong=["Gdje", "si"]),
    S("Iz Berlina sam.", "I'm from Berlin.", "iz", bite=2, pick=("Iz", ["Iz", "U", "Na"]), alt=["Ja sam iz Berlina."], mean=["I'm in Berlin."]),
    S("Ana je iz Splita.", "Ana is from Split.", "iz", bite=2, pick=("Splita", ["Splita", "Splitu", "Split"]), mean=["Ana is in Split."]),
    S("Moj prijatelj je iz Njemačke.", "My friend is from Germany.", "iz", bite=2, pick=("Njemačke", ["Njemačke", "Njemačku", "Njemačkoj"]), alt=["Moj je prijatelj iz Njemačke."],
      mean=["My friend is in Germany."]),
    S("Nisam iz Zagreba.", "I'm not from Zagreb.", "iz", bite=2, pick=("iz", ["iz", "u", "na"]), mean=["I'm not in Zagreb."]),
    # s
    S("Ivan dolazi s posla.", "Ivan is coming from work.", "s", pick=("s", ["s", "iz", "na"]), mean=["Ivan is at work."]),
    S("Vraćam se s plaže.", "I'm coming back from the beach.", "s", pick=("plaže", ["plaže", "plažu", "plaži"]), mean=["I'm going to the beach."]),
    S("Goran se vraća s mora.", "Goran is coming back from the seaside.", "s", pick=("mora", ["mora", "moru", "more"]), mean=["Goran is at the seaside."]),
    S("Ana dolazi s koncerta.", "Ana is coming from the concert.", "s", pick=("s", ["s", "iz", "na"]), mean=["Ana is going to the concert."]),
    S("Dolazimo s trga.", "We're coming from the square.", "s", pick=("trga", ["trga", "trgu", "trg"]), mean=["We're in the square."]),
    S("Vraćam se sa sastanka.", "I'm coming back from the meeting.", "s", bite=2, pick=("sa", ["sa", "iz", "na"]), mean=["I'm at a meeting."]),
    S("Mačka pada sa stola.", "The cat is falling off the table.", "s", bite=2, pick=("sa", ["sa", "na", "iz"]), mean=["The cat is sitting on the table."]),
    S("Marko je s Krka.", "Marko is from Krk.", "s", bite=2, pick=("s", ["s", "iz", "na"]), alt=["Marko je sa Krka."], mean=["Marko is on Krk."]),
    S("Luka je s Korčule.", "Luka is from Korčula.", "s", bite=2, pick=("Korčule", ["Korčule", "Korčuli", "Korčulu"]), alt=["Luka je sa Korčule."], mean=["Luka is on Korčula."]),
    S("Baka se vraća s rođendana.", "Grandma is coming back from a birthday party.", "s", bite=2, pick=("rođendana", ["rođendana", "rođendanu", "rođendan"]),
      mean=["Grandma is going to a birthday party."]),
    # od
    S("Ivan dolazi od zubara.", "Ivan is coming from the dentist's.", "od", pick=("od", ["od", "iz", "kod"]), mean=["Ivan is at the dentist's."]),
    S("Vraćam se od bake.", "I'm coming back from Grandma's.", "od", pick=("bake", ["bake", "baki", "baku"]), mean=["I'm going to Grandma's."]),
    S("Imam poruku od Ane.", "I have a message from Ana.", "od", pick=("Ane", ["Ane", "Ani", "Anu"]), mean=["I have a message for Ana."], wrong=["Ani"]),
    S("To je poklon od mog brata.", "That's a present from my brother.", "od", pick=("mog", ["mog", "mom", "moj"]), mean=["That's a present for my brother."]),
    S("Pijem sok od jabuke.", "I'm drinking apple juice.", "od", bite=2, pick=("jabuke", ["jabuke", "jabuku", "jabuka"]), mean=["I'm eating an apple."]),
    S("Naša kuća je od drva.", "Our house is made of wood.", "od", bite=2, pick=("drva", ["drva", "drvo", "drvu"]), alt=["Naša je kuća od drva."], mean=["Our house is made of stone."]),
    S("Most je od kamena.", "The bridge is made of stone.", "od", bite=2, pick=("od", ["od", "iz", "s"]), mean=["The bridge is made of wood."]),
    S("Ovaj stol je od drva.", "This table is made of wood.", "od", bite=2, pick=("od", ["od", "iz", "kod"]), alt=["Ovaj je stol od drva."], mean=["This table is made of stone."]),
    # od ... do
    S("Vlak vozi od Zagreba do Splita.", "The train goes from Zagreb to Split.", "od-do", pick=("do", ["do", "od", "iz"]), mean=["The train goes from Split to Zagreb."],
      alt=["Vlak ide od Zagreba do Splita."]),
    S("Radim od osam do četiri.", "I work from eight till four.", "od-do", pick=("od", ["od", "do", "iz"]), mean=["I work from four till eight."], alt=["Radim od osam do četiri sata."]),
    S("Ana spava do podneva.", "Ana sleeps until noon.", "od-do", pick=("podneva", ["podneva", "podnevu"]), mean=["Ana sleeps at noon."]),
    S("Goran radi od ponedjeljka do petka.", "Goran works from Monday to Friday.", "od-do", pick=("petka", ["petka", "petak", "petku"]), mean=["Goran works on Monday and Friday."]),
    S("Idemo do mosta.", "We're going as far as the bridge.", "od-do", pick=("mosta", ["mosta", "most", "mostu"]), mean=["We're on the bridge."]),
    S("Dokad danas radiš?", "Until when are you working today? (to a friend)", "od-do", bite=2, pick=("Dokad", ["Dokad", "Kada", "Odakle"]), alt=["Dokad radiš danas?"],
      mean=["When are you working today? (to a friend)"], ask=[("Choose the answer.", ["Do šest.", "Od šest."], "Do šest.", "Until when? **Do** šest.")]),
    S("Danas radim do pet.", "Today I'm working until five.", "od-do", bite=2, pick=("do", ["do", "od", "u"]), alt=["Radim danas do pet."], mean=["Today I'm working at five."]),
    S("Dokad ste ovdje?", "Until when are you here? (polite)", "od-do", bite=2, pick=("Dokad", ["Dokad", "Kada", "Odakle"]), mean=["Where are you from? (polite)"]),
    S("Ovdje smo do nedjelje.", "We're here until Sunday.", "od-do", bite=2, pick=("nedjelje", ["nedjelje", "nedjelju", "nedjelji"]), alt=["Do nedjelje smo ovdje."], mean=["We're here on Sunday."]),
    # prije, poslije
    S("Pijem kavu prije posla.", "I drink coffee before work.", "before-after", pick=("posla", ["posla", "posao", "poslu"]), alt=["Prije posla pijem kavu."], mean=["I drink coffee after work."]),
    S("Poslije ručka spavam.", "After lunch I sleep.", "before-after", pick=("ručka", ["ručka", "ručak", "ručku"]), alt=["Spavam poslije ručka.", "Nakon ručka spavam."], mean=["Before lunch I sleep."]),
    S("Poslije škole idemo na plažu.", "After school we're going to the beach.", "before-after", pick=("škole", ["škole", "školu", "školi"]),
      alt=["Idemo na plažu poslije škole.", "Nakon škole idemo na plažu."], mean=["Before school we're going to the beach."]),
    S("Perem se prije večere.", "I wash before supper.", "before-after", pick=("prije", ["prije", "do", "od"]), alt=["Prije večere se perem."], mean=["I wash after supper."]),
    S("Poslije idemo u kino.", "Later we're going to the cinema.", "before-after", bite=2, pick=("Poslije", ["Poslije", "Prije", "Do"]), alt=["Idemo poslije u kino."], mean=["Tomorrow we're going to the cinema."]),
    S("Dolazim poslije.", "I'm coming later.", "before-after", bite=2, pick=("poslije", ["poslije", "prije", "od"]), mean=["I'm coming now."], wrong=["prije", "dolazi"], alt=["Poslije dolazim."]),
    S("Što radimo poslije?", "What are we doing later?", "before-after", bite=2, pick=("poslije", ["poslije", "prije", "do"]), alt=["Što poslije radimo?"], mean=["What are we doing today?"]),
    # Practice
    X("Odakle dolazi taj vlak?", "Where is that train coming from?", "iz", bite=2, pick=("Odakle", ["Odakle", "Kamo"]), mean=["Where is that train going?"]),
    X("Vraćamo se iz Francuske.", "We're coming back from France.", "iz", pick=("Francuske", ["Francuske", "Francusku"]), mean=["We're going to France."]),
    X("Vraćam se s planine.", "I'm coming back from the mountain.", "s", pick=("planine", ["planine", "planinu"]), mean=["I'm on the mountain."]),
    X("Ana ima pismo od svoje sestre.", "Ana has a letter from her sister. (her own)", "od", pick=("svoje", ["svoje", "svoju"]), mean=["Ana has a letter for her sister. (her own)"]),
    X("Trebam kavu prije puta.", "I need a coffee before the trip.", "before-after", pick=("puta", ["puta", "put"]), alt=["Treba mi kava prije puta."], mean=["I need a coffee after the trip."]),
    X("Zbog snijega vlak vozi do Rijeke.", "Because of the snow, the train goes as far as Rijeka.", "od-do", pick=("do", ["do", "od"]), mean=["Because of the snow, the train is coming from Rijeka."]),
    X("Baka čita od jutra do večeri.", "Grandma reads from morning till evening.", "od-do", pick=("jutra", ["jutra", "jutro"]), mean=["Grandma reads in the evening.", "Grandma reads until morning."], sense=EVENING),
    X("Goran je kod zubara do tri.", "Goran is at the dentist's until three.", "od-do", pick=("do", ["do", "od"]), mean=["Goran is at the dentist's at three."]),
    # Two sentences in one
    J("Ja sam iz Berlina, a mama je iz Zagreba.", "I'm from Berlin, but my mom is from Zagreb.", "iz", "Ja sam iz Berlina.", "Mama je iz Zagreba.", pick=("Zagreba", ["Zagreba", "Zagreb", "Zagrebu"]), alt=["Iz Berlina sam, a mama je iz Zagreba.", "Iz Berlina sam, a moja mama je iz Zagreba.", "Iz Berlina sam, ali mama je iz Zagreba.", "Ja sam iz Berlina, a moja mama je iz Zagreba.", "Ja sam iz Berlina, a moja je mama iz Zagreba.", "Ja sam iz Berlina, ali moja mama je iz Zagreba.", "Ja sam iz Berlina, ali moja je mama iz Zagreba."], speak=False, mean=["I'm from Zagreb, but my mom is from Berlin."]),
    J("Danas radim do pet, ali sutra ne radim.", "I'm working until five today, but I'm not working tomorrow.", "od-do", "Danas radim do pet.", "Sutra ne radim.", pick=("ali", ["ali", "jer", "ili"]), mean=["I'm not working today, but tomorrow I'm working until five."]),
    J("Poslije posla idem kući ili na plažu.", "After work I go home or to the beach.", "before-after", pick=("posla", ["posla", "posao", "poslu"]), alt=["Poslije posla idem na plažu ili kući.", "Poslije posla idem doma ili na plažu.", "Nakon posla idem kući ili na plažu."], mean=["Before work I go home or to the beach."]),
], Story("Odakle dolazi Fleka?", "Where is Fleka coming from?",
    L("ana", "Fleka! Odakle dolaziš?", "Fleka! Where are you coming from?"),
    L("luka", "Dolazi s plaže.", "He's coming from the beach.",
      ask=("Where does Luka think he was?", ["at the beach", "in the kitchen", "at Grandma's"], "at the beach", "**s** plaž**e**: back from the beach.")),
    L("baka", "Ne! Dolazi iz moje kuhinje!", "No! He's coming from my kitchen!"),
    L("baka", "Gdje je moj kolač od jabuke?", "Where's my apple cake?",
      ask=("What's missing?", ["an apple cake", "an apple", "a glass of juice"], "an apple cake", "kolač **od** jabuke: a cake made of apple.")),
    L("ivan", "Fleka uvijek jede prije ručka.", "Fleka always eats before lunch."),
    L("ana", "I poslije ručka.", "And after lunch."),
    L(None, "Fleka jede od jutra do večeri.", "Fleka eats from morning till evening.", sense=EVENING,
      ask=("When does Fleka eat?", ["all day", "only in the evening"], "all day", "**od** jutra **do** večeri: from morning till evening.")),
))

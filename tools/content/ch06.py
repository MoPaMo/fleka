"""EC 6: where to. u and na with the accusative, going, coming and travelling, we, and kamo."""
from fleka import (BITE, L, M, P, Q, S, Story, T, X, chapter, decoys, means, noun_a, noun_thing, phrases, verbs)

for lemma, a, g, dl in [
    ("bolnica", "bolnicu", "bolnice", "bolnici"), ("Amerika", "Ameriku", "Amerike", "Americi"),
    ("Hrvatska", "Hrvatsku", "Hrvatske", "Hrvatskoj"), ("plaža", "plažu", "plaže", "plaži"),
    ("planina", "planinu", "planine", "planini"), ("Korčula", "Korčulu", "Korčule", "Korčuli"),
]:
    noun_a(lemma, a, g, dl)
for lemma, g, dl in [
    ("Zagreb", "Zagreba", "Zagrebu"), ("Split", "Splita", "Splitu"), ("kino", "kina", "kinu"),
    ("restoran", "restorana", "restoranu"), ("park", "parka", "parku"), ("posao", "posla", "poslu"),
    ("koncert", "koncerta", "koncertu"), ("rođendan", "rođendana", "rođendanu"), ("nogomet", "nogometa", "nogometu"),
    ("sastanak", "sastanka", "sastanku"),
]:
    noun_thing(lemma, g, dl)
verbs("""
ići ide
putovati putuje
dolaziti
odlaziti
""")
means("""
ići: to go
u: to, into; in, at
kino: cinema
bolnica: hospital
Zagreb: Zagreb (the capital)
Split: Split (a city)
Amerika: America
Hrvatska: Croatia
dolaziti: to come, to arrive
odlaziti: to leave
putovati: to travel
restoran: restaurant
park: park
na: to, onto; on, at
Krk: Krk (an island)
Korčula: Korčula (an island)
Hvar: Hvar (an island)
Lošinj: Lošinj (an island)
Brač: Brač (an island)
plaža: beach
planina: mountain
sjever: north
jug: south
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
kokice: popcorn
""")
phrases("sljedeći tjedan: next week")
decoys("""
u: na
idem > čekam
ide > čeka
idemo > idem
dolazi: odlazi
dolazim: odlazim
putuje > ide
putujem > idem
putujemo > putujem
odlazimo > odlazim
danas: sutra
kamo > što
""")

CH = chapter(6, [
    P("u-dest", "Going somewhere: u", "To go somewhere, use u and the accusative: Idem u kino. Idem u školu.",
      T("**Idem** is *I'm going*. The place you're going to follows with **u**, and it stands in the **accusative**, like an object. So -a becomes -u, and the others stay the same:",
        table=[["kino", "Idem **u** kino.", "to the cinema"], ["škola", "Idem **u** škol**u**.", "to school"]],
        de="Ich gehe **in die** Schule: German uses in + Akkusativ for going somewhere. Croatian does exactly that.",
        q=Q("*bolnica* is the hospital. Idem u ___.", ["bolnicu", "bolnica"], "bolnicu",
            "Where you're going stands in the accusative: bolnica → bolnic**u**.", en="I'm going to the hospital."),
        more=[
            M("Going there, not being there", "This chapter is only about where you're **heading**. English marks it with *to*: running **to** the gym is a destination, running **in** the gym is a place. In Croatian, *u* stands in both, so the ending has to tell. For being somewhere, you'll learn another case in chapter 15."),
            M("Latin has the same rule", "*in urb**em*** with the accusative is *into the city*, *in urb**e*** is *in the city*. Croatian and German have kept that system."),
            M("Going to school", "*Goran ide u školu* can mean that he's on his way right now, or that he's a pupil. English does the same with *goes to school*."),
        ]),
      T("**ići** is *to go*, and its he/she form is one you have to learn: **ide**. From there it's regular: idem. **u** works for towns and countries too: Idem **u** Zagreb.",
        de="German needs two words: **in die** Schule, but **nach** Zagreb. In Croatian it's **u** for both.",
        q=Q("*Goran is going to Zagreb.*", ["Goran ide u Zagreb.", "Goran idem u Zagreb."], "Goran ide u Zagreb.", "ide for he and she, idem for I."),
        more=[
            M("All of ići so far", table=[["idem", "I'm going"], ["ideš", "you're going (a friend)"], ["ide", "he or she is going"]]),
            M("On foot or by train?", "**ići** covers every way of getting somewhere, unlike German with *gehen* and *fahren*: *Idem u Split* can be a trip by car, bus or train."),
            M("How to say it", "**u** has no stress of its own. It leans on the next word: *u-Zagreb*. In parts of Dalmatia, Slavonia and Bosnia, the stress can even jump onto it."),
        ]),
      goal="Say where you're going"),
    P("go-verbs", "Come, leave, travel", "dolaziti, odlaziti and putovati (putuje) take u and the accusative too.",
      T("**do**laziti is to come, **od**laziti is to leave. The place follows as with ići, with **u** and the accusative:",
        examples=["Ana dolazi u Zagreb.", "Goran odlazi u Split."],
        de="do is *hin, an*, od is *weg*: **an**kommen, **weg**gehen.",
        q=Q("*Ana odlazi.* Is she coming or going?", ["going", "coming"], "going", "odlaziti is to leave, dolaziti to come."),
        more=[
            M("Small words in front of verbs", "**do-** is *up to* and **od-** is *away from*. You'll see them on many verbs, and they mostly keep that meaning. Croatian builds verbs like German does: one root, many beginnings."),
            M("Leaving for a place", "English changes the word: you go **to** Split but leave **for** Split. Croatian doesn't: *Idem u Split. Odlazim u Split.*"),
        ]),
      BITE,
      T("**putovati** is to travel. Verbs in **-ovati** turn it into **-uje**: Ana put**uje**, put**ujem**.",
        q=Q("*I'm travelling to Split.*", ["Putujem u Split.", "Putovam u Split."], "Putujem u Split.", "-ovati → -uje: putuje, putujem."),
        more=[
            M("A pattern worth learning", "Verbs in **-ovati** are very common, and new ones join them all the time. They all work like this:",
              table=[["put**ovati**", "put**uje**", "to travel"], ["kup**ovati**", "kup**uje**", "to buy, to shop"]]),
            M("One that looks alike", "*poznavati* (to know someone) has *-avati*, not -ovati. It turns into *pozn**aje***."),
        ]),
      goal="Come and go"),
    P("na-place", "Islands, beaches, mountains: na", "Islands, the sea, beaches, mountains and squares take na instead of u: Idem na more.",
      T("Islands, beaches and the sea take **na** instead of u. You step *onto* an island, not into it. The place still stands in the accusative:",
        table=[["Krk (an island)", "**na** Krk"], ["the beach", "**na** plaž**u**"], ["the sea", "**na** more"]],
        de="German switches its little word here too: **auf** die Insel, **ans** Meer.",
        q=Q("Ivana putuje ___ Hvar. (another island)", ["na", "u"], "na", "Islands take na: you step *onto* them. The ending is the same as after u.",
            en="Ivana is travelling to Hvar."),
        more=[
            M("The islands", "All of them take na: **Brač, Cres, Hvar, Korčula, Krk, Lošinj, Pag, Rab, Vis**. So does the word itself: *na otok* is *to the island*."),
            M("The idea behind it", "**na** is *onto*: a roof, a table, a wall, anything open or flat. **u** is *into*: something with an inside. Most places follow from that. For the rest, learn the noun together with its little word."),
            M("na more or u more?", "Some nouns take both, with different meanings. **na more** is a trip to the seaside. **u more** is literal: into the water, for a swim."),
        ]),
      BITE,
      T("Squares, mountains and the points of the compass take **na** as well:",
        table=[["trg", "**na** trg", "to the square"], ["planina", "**na** planin**u**", "to the mountain"], ["sjever", "**na** sjever", "north"]],
        q=Q("Ana ide ___ trg.", ["na", "u"], "na", "A square is open ground: na trg.", en="Ana is going to the square."),
        more=[
            M("The compass", table=[["na sjever", "north"], ["na jug", "south"], ["na istok", "east"], ["na zapad", "west"]]),
            M("Village and countryside", "*selo* is a village. **u selo** is into the village, **na selo** is out to the countryside, like German *aufs Land*."),
        ]),
      goal="Go to the beach"),
    P("na-event", "Going to do something: na", "Whatever you go to do or see takes na: na kavu, na posao, na koncert.",
      T("**na** is also for what you go to *do* or *see*, like a coffee, your work or a concert. These aren't places, but things that go on:",
        table=[["na kav**u**", "for a coffee"], ["na posao", "to work"], ["na koncert", "to a concert"]],
        q=Q("*lunch* is ručak. Idem ___ ručak.", ["na", "u"], "na", "Lunch is something you go to do, not a place. So it takes **na**.", en="I'm going to lunch."),
        more=[
            M("More of them", table=[["na piv**o**", "for a beer"], ["na večer**u**", "to supper"], ["na odmor", "on holiday"], ["na rođendan", "to a birthday party"], ["na ples", "to a dance"], ["na nogomet", "to a football match, to watch or to play"]]),
            M("For a coffee", "*Idem na kavu* means that you go somewhere and have a coffee there. If you're already sitting with your cup, it's *Pijem kavu*. In Croatia, *kava* is more an occasion than a drink. It can take two hours."),
            M("Sun and air", "**na sunce** is *into the sun* and **na zrak** is *out into the fresh air*. No spaceship needed: it's about being exposed to something, so it's na."),
        ]),
      BITE,
      T("So ask yourself what it is. Something going on takes **na**, and a building usually takes **u**. A few buildings still want na, like *na kolodvor* (to the station):",
        table=[["u restoran", "a building"], ["na ručak", "a meal"], ["u kino", "a building"], ["na sastanak", "a meeting"]],
        q=Q("Ivana ide ___ restoran.", ["u", "na"], "u", "A restaurant is a building you walk into.", en="Ivana is going to a restaurant."),
        more=[
            M("The same evening, seen twice", "Ask whether you could lock the door. You can lock a restaurant, but you can't lock a dinner:",
              table=[["na koncert", "the concert", "u dvoranu", "the hall"], ["na ručak", "lunch", "u restoran", "the restaurant"], ["na sastanak", "the meeting", "u sobu", "the room"]]),
            M("A few to learn by heart", "*na fakultet* (to university), *na posao* (to work) and *na put* (on a trip) sound odd to a German ear. The faculty and the job count as something you do, not as a building."),
        ]),
      goal="Go out for coffee"),
    P("we", "We: -mo", "For we, add -mo to the he/she form: ide → idemo.",
      T("For *we*, add **-mo** to the he/she form, just as you add -m for *I*:",
        table=[["ide**m**", "I'm going"], ["ide**mo**", "we're going"], ["putuje**mo**", "we're travelling"]],
        q=Q("*we're coming*", ["dolazimo", "dolazim"], "dolazimo", "-mo means we. And like ja, the word for *we* (mi) stays out."),
        more=[
            M("Three endings, one stem", table=[["ide**m**", "I"], ["ide**š**", "you (a friend)"], ["ide**mo**", "we"]]),
            M("Looks familiar?", "Latin has **-mus**, Italian and Spanish have **-mo**: *sede**mus*** is *we sit*, and Croatian says *sjedi**mo***. It's the same old ending."),
            M("Let's go!", "**Idemo!** is also what Croatians shout when they mean *Let's go!* With *na*, it makes a good invitation: *Idemo na kavu!*"),
        ]),
      goal="Make plans together"),
    P("kamo", "Where to, and when?", "kamo asks where to. Words like danas and sutra often start the sentence.",
      T("**Kamo** asks *where to*. It comes first, and the rest stays as it is:", examples=["Kamo Ana ide?"],
        de="kamo is **wohin**.",
        q=Q("*Kamo ideš?* You answer: ___.", ["Na posao.", "Posao."], "Na posao.", "The answer keeps its u or na.", en="Where are you going? To work."),
        more=[
            M("What you'll hear instead", "In everyday speech, many people ask *Gdje ideš?* or *Kuda ideš?* Everyone understands *kamo*, and it's the standard word. In Bosnia and Serbia, people hardly use it."),
            M("Short or long answer", "**Na posao.** is the normal answer. **Idem na posao.** is longer and puts more weight on the going."),
            M("Directions without a noun", "These need no u or na:",
              table=[["**ovamo**", "here, to me"], ["**tamo**", "there"], ["**natrag**", "back"], ["**van**", "outside"], ["**unutra**", "inside"], ["**dalje**", "further"]]),
        ]),
      BITE,
      T("Words for *when* often come first. Nothing else moves:",
        table=[["**danas**", "today"], ["**sutra**", "tomorrow"], ["**uskoro**", "soon"]],
        de="Morgen **gehe ich** ins Kino: German turns the verb around. Croatian doesn't: Sutra idem u kino.",
        q=Q("*We're going to the cinema today.*", ["Danas idemo u kino.", "Sutra idemo u kino."], "Danas idemo u kino.", "danas is today, sutra tomorrow."),
        more=[
            M("The present for the future", "*Sutra idem* is a present, though it's about tomorrow. English and German do it as well: *I'm going tomorrow*, *Morgen gehe ich*. If the time is clear, you don't need a future."),
            M("More words for when", table=[["**sad**, sada", "now"], ["**prekosutra**", "the day after tomorrow"], ["**sljedeći tjedan**", "next week"], ["**sljedeće godine**", "next year"]]),
            M("Different words in Serbia", table=[["kino (cinema)", "bioskop"], ["otok (island)", "ostrvo"], ["nogomet (football)", "fudbal"], ["tjedan (week)", "nedelja"]]),
        ]),
      goal="Ask where and when"),
], {
    "title": "Going places",
    "paragraphs": [
        "Where you're going takes u and the accusative: u Zagreb, u bolnicu, u školu.",
        "Islands, the sea, the beach, mountains, squares and the compass take na: na Krk, na plažu, na jug.",
        "What you go to do or see takes na too: na kavu, na posao, na koncert.",
        "For we, add -mo to the he/she form: ide → idemo. Easy Croatian calls it pres-1pl.",
    ],
    "table": {"head": ["Where to", "Croatian"], "rows": [
        ["to Zagreb", "u Zagreb"], ["to school", "u školu"], ["to Krk", "na Krk"], ["to the beach", "na plažu"],
        ["for a coffee", "na kavu"], ["to work", "na posao"]]},
    "examples": ["Idem u Zagreb.", "Ivan ide na plažu.", "Idem na kavu.", "Idemo na more."],
}, [
    # Going somewhere
    S("Idem u kino.", "I'm going to the cinema.", "u-dest", pick=("u", ["u", "na"])),
    S("Goran ide u školu.", "Goran is going to school.", "u-dest", pick=("školu", ["škola", "školu"])),
    S("Goran ide u bolnicu.", "Goran is going to the hospital.", "u-dest", chip=("bolnic", "u", ["a", "u"])),
    S("Idem u Zagreb.", "I'm going to Zagreb.", "u-dest", pick=("Zagreb", ["Zagreb", "Zagreba"]), wrong=["Zagreba"]),
    S("Ana ide u Zagreb.", "Ana is going to Zagreb.", "u-dest", pick=("ide", ["ide", "idem", "ići"])),
    S("Mama ide u bolnicu.", "Mom is going to the hospital.", "u-dest", pick=("bolnicu", ["bolnica", "bolnicu"])),
    S("Idem u školu.", "I'm going to school.", "u-dest", chip=("škol", "u", ["a", "u"])),
    # Come, leave, travel
    S("Ana dolazi u Zagreb.", "Ana is coming to Zagreb.", "go-verbs u-dest", pick=("dolazi", ["dolazi", "odlazi"]), mean=["Ana is leaving for Zagreb."]),
    S("Goran odlazi u Split.", "Goran is leaving for Split.", "go-verbs u-dest", pick=("odlazi", ["odlazi", "dolazi"]), mean=["Goran is coming to Split."]),
    S("Ivan dolazi.", "Ivan is coming.", "go-verbs", pick=("dolazi", ["dolazi", "dolazim"]), mean=["Ivan is leaving."], wrong=["odlazi", "dolazim"]),
    S("Uskoro odlazim.", "I'm leaving soon.", "go-verbs", wrong=["dolazim", "odlazi"], mean=["I'm coming soon."], alt=["Ja uskoro odlazim."]),
    S("Putujem u Split.", "I'm travelling to Split.", "go-verbs u-dest", bite=2, pick=("Putujem", ["Putujem", "Putovam", "Putuje"])),
    S("Ivan putuje u Hrvatsku.", "Ivan is travelling to Croatia.", "go-verbs u-dest", bite=2, pick=("putuje", ["putuje", "putova", "putovati"])),
    S("Ana putuje u Hrvatsku.", "Ana is travelling to Croatia.", "go-verbs u-dest", bite=2, chip=("Hrvatsk", "u", ["a", "u"])),
    # Islands, beaches, mountains
    S("Ana putuje na Krk.", "Ana is travelling to the island of Krk.", "na-place", pick=("na", ["na", "u"])),
    S("Ivan ide na plažu.", "Ivan is going to the beach.", "na-place", pick=("plažu", ["plaža", "plažu"])),
    S("Idem na plažu.", "I'm going to the beach.", "na-place", pick=("na", ["na", "u"])),
    S("Idem na more.", "I'm going to the seaside.", "na-place", pick=("na", ["na", "u"]), note="**na more** is a trip to the coast."),
    S("Goran ide na trg.", "Goran is going to the square.", "na-place", bite=2, pick=("na", ["na", "u"])),
    S("Idem na planinu.", "I'm going to the mountain.", "na-place", bite=2, pick=("planinu", ["planina", "planinu"]), wrong=["u"]),
    S("Ana vozi na sjever.", "Ana is driving north.", "na-place", bite=2, pick=("na", ["na", "u"]), mean=["Ana is driving south."]),
    # Going to do something
    S("Idem na kavu.", "I'm going for a coffee.", "na-event", pick=("na", ["na", "u"]), mean=["I'm drinking coffee."]),
    S("Ana ide na posao.", "Ana is going to work.", "na-event", pick=("posao", ["posao", "posla"])),
    S("Goran ide na koncert.", "Goran is going to a concert.", "na-event", wrong=["u"]),
    S("Idem na ručak.", "I'm going to lunch.", "na-event", pick=("na", ["na", "u"])),
    S("Ivana ide u restoran.", "Ivana is going to a restaurant.", "na-event u-dest", bite=2, pick=("u", ["u", "na"]),
      why="A restaurant is a building you walk into: u."),
    S("Idem na sastanak.", "I'm going to a meeting.", "na-event", bite=2, pick=("na", ["na", "u"])),
    S("Goran ide na nogomet.", "Goran is going to a football game.", "na-event", bite=2, wrong=["u"]),
    # We
    S("Idemo na plažu.", "We're going to the beach.", "we na-place", pick=("Idemo", ["Idemo", "Idem", "Ide"])),
    S("Idemo u kino.", "We're going to the cinema.", "we u-dest", pick=("Idemo", ["Idemo", "Idem"]), wrong=["na"]),
    S("Putujemo u Zagreb.", "We're travelling to Zagreb.", "we u-dest", chip=("Putuje", "mo", ["mo", "m", "š"])),
    S("Čekamo vlak.", "We're waiting for the train.", "we", pick=("Čekamo", ["Čekamo", "Čekam", "Čeka"]), wrong=["Čekam", "auto"]),
    S("Uskoro dolazimo.", "We're coming soon.", "we", pick=("dolazimo", ["dolazimo", "dolazim"]), wrong=["odlazimo", "dolazim"], mean=["We're leaving soon."]),
    S("Kuhamo ručak.", "We're cooking lunch.", "we", pick=("Kuhamo", ["Kuhamo", "Kuham", "Kuha"]), wrong=["Kuham", "juhu"]),
    # Where to, and when
    S("Kamo Ana ide?", "Where is Ana going?", "kamo", pick=("Kamo", ["Kamo", "Što", "Koga"]), alt=["Kamo ide Ana?"],
      ask=[("Choose the answer.", ["Na posao.", "Posao.", "Anu."], "Na posao.", "The answer keeps its na: na posao.")]),
    S("Kamo ideš?", "Where are you going?", "kamo", pick=("ideš", ["ideš", "ide", "idem"]), wrong=["Što", "ide"], mean=["What are you doing?"],
      ask=[("Choose the answer.", ["U Split.", "Ide u Split."], "U Split.", "Short and normal. With the verb it would be *Idem* u Split.")]),
    S("Sutra idem na sastanak.", "I'm going to a meeting tomorrow.", "kamo na-event", bite=2, pick=("Sutra", ["Sutra", "Danas"])),
    S("Danas idemo u kino.", "We're going to the cinema today.", "kamo we u-dest", bite=2, pick=("Danas", ["Danas", "Sutra"]),
      mean=["We're going to the cinema tomorrow."]),
    S("Sutra putujem u Split.", "I'm travelling to Split tomorrow.", "kamo go-verbs", bite=2, mean=["I'm travelling to Split today."]),
    # Practice
    X("Idem u park.", "I'm going to the park.", "u-dest", wrong=["na", "parka"]),
    X("Ana odlazi u Ameriku.", "Ana is leaving for America.", "go-verbs u-dest", pick=("Ameriku", ["Amerika", "Ameriku"])),
    X("Odlazim na Korčulu.", "I'm leaving for the island of Korčula.", "na-place go-verbs", chip=("Korčul", "u", ["a", "u"])),
    X("Ivana putuje na Hvar.", "Ivana is travelling to the island of Hvar.", "na-place", wrong=["u"]),
    X("Ivan odlazi na pivo.", "Ivan is leaving for a beer.", "na-event go-verbs", mean=["Ivan is drinking beer."]),
    X("Ana ide na rođendan.", "Ana is going to a birthday party.", "na-event", wrong=["u"]),
    X("Idemo na more.", "We're going to the seaside.", "we na-place", pick=("Idemo", ["Idemo", "Idem", "Ide"]), wrong=["u"]),
    X("Putujemo na Lošinj.", "We're travelling to the island of Lošinj.", "we na-place", chip=("Putuje", "mo", ["mo", "m", "š"])),
    X("Odlazimo u Ameriku.", "We're leaving for America.", "we u-dest", pick=("Odlazimo", ["Odlazimo", "Odlazim", "Odlazi"])),
    X("Putujemo na jug.", "We're travelling south.", "we na-place", mean=["I'm travelling south."], wrong=["u"]),
    X("Ana uskoro dolazi ovamo.", "Ana is coming here soon.", "kamo go-verbs", bite=2, mean=["Ana is leaving soon."]),
    X("Goran ide van.", "Goran is going out.", "kamo", wrong=["na", "idem"]),
    X("Sljedeći tjedan putujemo na Brač.", "We're travelling to the island of Brač next week.", "kamo we na-place", bite=2),
    X("Sestra danas ide na koncert.", "My sister is going to a concert today.", "kamo na-event", bite=2, alt=["Moja sestra danas ide na koncert.", "Danas sestra ide na koncert."],
      mean=["My sister is going to a concert tomorrow."]),
    X("Kamo putuješ?", "Where are you travelling?", "kamo go-verbs", pick=("putuješ", ["putuješ", "putuje", "putovaš"]), wrong=["Što", "putuje"],
      mean=["What are you waiting for?"]),
    X("Gledamo film.", "We're watching a movie.", "we", pick=("Gledamo", ["Gledamo", "Gledam", "Gleda"]), wrong=["Gledam", "filma"]),
    X("Ne idemo na plažu.", "We're not going to the beach.", "we na-place", wrong=["u"], mean=["We're going to the beach."]),
], Story("Idemo na more", "Off to the seaside",
    L("ana", "Kamo ideš?", "Where are you going?"),
    L("ivan", "Na more. Vlak uskoro odlazi!", "To the seaside. The train is leaving soon!",
      ask=("Is Ivan in a hurry?", ["Yes, the train is about to leave.", "No, he's going tomorrow."], "Yes, the train is about to leave.",
           "uskoro is soon, odlazi is leaving.")),
    L("ana", "Ja danas idem na posao.", "I'm going to work today."),
    L("ivan", "Fleka i ja idemo na plažu.", "Fleka and I are going to the beach.",
      ask=("Who is going to the beach?", ["Ivan and Fleka", "Ivan and Ana", "everyone"], "Ivan and Fleka", "Fleka i ja idemo: Fleka and I, so *we*.")),
    L("ana", "Fleka ide u kino.", "Fleka is going to the cinema."),
    L("ivan", "U kino? Fleka, čekamo vlak!", "To the cinema? Fleka, we're waiting for the train!"),
    L(None, "Fleka ne čeka vlak. Fleka voli kokice.", "Fleka isn't waiting for the train. Fleka loves popcorn.",
      ask=("Why the cinema?", ["For the popcorn.", "For the film.", "For the train."], "For the popcorn.", "Fleka voli kokice: he loves popcorn.")),
))

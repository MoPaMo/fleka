"""EC 9: numbers, telling the time, days of the week, trains and buses."""
from fleka import (BITE, L, P, Q, S, Story, T, X, chapter, decoys, means, noun_a, noun_thing, phrases)

for lemma, a, g, dl in [
    ("srijeda", "srijedu", "srijede", "srijedi"), ("subota", "subotu", "subote", "suboti"),
    ("nedjelja", "nedjelju", "nedjelje", "nedjelji"), ("Rijeka", "Rijeku", "Rijeke", "Rijeci"),
]:
    noun_a(lemma, a, g, dl)
for lemma, g, dl in [
    ("vikend", "vikenda", "vikendu"), ("petak", "petka", "petku"), ("četvrtak", "četvrtka", "četvrtku"),
    ("utorak", "utorka", "utorku"), ("ponedjeljak", "ponedjeljka", "ponedjeljku"), ("autobus", "autobusa", "autobusu"),
    ("brod", "broda", "brodu"),
]:
    noun_thing(lemma, g, dl)
means("""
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
trinaest: thirteen
četrnaest: fourteen
petnaest: fifteen
šesnaest: sixteen
devetnaest: nineteen
dvadeset: twenty
trideset: thirty
četrdeset: forty
pedeset: fifty
šezdeset: sixty
brod: ship
oko: around
točno: exactly
tek: only, not until
podne: noon
ponoć: midnight
ponedjeljak: Monday
utorak: Tuesday
srijeda: Wednesday
četvrtak: Thursday
petak: Friday
subota: Saturday
nedjelja: Sunday
za: for, to
autobus: bus
Rijeka: Rijeka (a city)
Zadar: Zadar (a city)
Osijek: Osijek (a city)
""")
phrases("""
koliko je sati: what time is it
i pol: half past
za vikend: at the weekend
""")
decoys("""
dolazi: odlazi
tri > dva
dva > tri
pet > šest
osam > sedam
četiri > pet
sedam > pet
jedan > dva
podne: ponoć
srijedu: subotu
petak > subotu
subotu: srijedu
točno > oko
oko > točno
vlak: autobus
""")

CH = chapter(9, [
    P("numbers", "One to ten", "jedan, dva, tri, četiri, pet, šest, sedam, osam, devet, deset.",
      T("Tap and listen. The first five:",
        examples=["jedan", "dva", "tri", "četiri", "pet"],
        q=Q("dva + dva =", ["četiri", "tri"], "četiri", "Two and two make četiri.")),
      BITE,
      T("And up to ten:",
        examples=["šest", "sedam", "osam", "devet", "deset"],
        q=Q("pet + tri =", ["osam", "sedam"], "osam", "Five and three make osam.")),
      goal="Count to ten"),
    P("teens", "Eleven to nineteen: -naest", "11 to 19 are the number plus -naest: petnaest. Three get squeezed: jedanaest, četrnaest, šesnaest.",
      T("For 11 to 19, take the number and add **-naest**:",
        table=[["dva", "12", "dva**naest**"], ["pet", "15", "pet**naest**"]],
        de="-naest is **-zehn**: fünfzehn, petnaest.",
        q=Q("*tri* is 3. What is 13?", ["trinaest", "trideset"], "trinaest", "Add -naest to the number: tri → trinaest.")),
      T("In three of them, the number gets a bit shorter:",
        table=[["jedan", "11", "jeda**naest**"], ["četiri", "14", "**četr**naest"], ["šest", "16", "**šes**naest"]],
        q=Q("What is 14?", ["četrnaest", "četirinaest"], "četrnaest", "četiri loses its two i's: četrnaest.")),
      goal="Count to nineteen"),
    P("tens", "Twenty, thirty, thirty-five", "The tens end in -deset: dvadeset, trideset. In between, join with i: trideset i pet.",
      T("**deset** is ten, and the tens are built with it. *dva-deset* is two tens, so twenty:",
        table=[["20", "dva**deset**"], ["30", "tri**deset**"], ["50", "pe**deset**"]],
        q=Q("*četrdeset* is …", ["40", "14"], "40", "-deset is ten: četr-deset, four tens. 14 is četr**naest**.")),
      BITE,
      T("In between, join the two with **i** (and):", examples=["trideset i pet"],
        de="The other way round from German: *fünf-und-dreißig*, but **trideset i pet**, thirty and five.",
        q=Q("How do you say 42?", ["četrdeset i dva", "dva i četrdeset"], "četrdeset i dva", "Tens first, then i, then the rest.")),
      goal="Count to sixty"),
    P("at", "At three o'clock: u tri", "At a time is u plus the number: u tri, u tri i dvadeset. Half past is i pol: u tri i pol.",
      T("With the time of day, **u** means *at*. Just add the number. There's no word for *o'clock*:", examples=["Vlak dolazi u tri."],
        de="um drei Uhr: u is **um**.",
        q=Q("*The bus comes at seven.*", ["Autobus dolazi u sedam.", "Autobus dolazi na sedam."], "Autobus dolazi u sedam.", "At a time is u plus the number, with no word for *o'clock*.")),
      BITE,
      T("Minutes follow with **i**, and half past is **i pol**:",
        table=[["3:20", "u tri i dvadeset"], ["3:30", "u tri i pol"]],
        de="You'll also hear **pola četiri** for 3:30. It works exactly like German **halb vier**.",
        q=Q("*pola osam* is …", ["7:30", "8:30"], "7:30", "Half *eight* is half an hour before eight, as in German halb acht.")),
      goal="Catch a train"),
    P("about", "Around, exactly, not until", "oko is around, točno is exactly, već is as early as, tek is not until.",
      T("**oko** is *around* and takes the place of u. **točno** is *exactly* and stands before the u:",
        table=[["**oko** dva", "around two"], ["**točno** u dva", "at exactly two"]],
        de="oko is **gegen**: gegen zwei. Like gegen, it replaces the u.",
        q=Q("*The train arrives around five.*", ["Vlak dolazi oko pet.", "Vlak dolazi oko u pet."], "Vlak dolazi oko pet.", "oko takes the place of u.")),
      BITE,
      T("**već** says that it's early, *as early as*. **tek** says that it's late, *not until*:",
        table=[["**već** u dva", "as early as two"], ["**tek** u osam", "not until eight"]],
        de="**schon** um zwei, **erst** um acht.",
        q=Q("The train is late: Vlak dolazi ___ u osam.", ["tek", "već"], "tek", "not until is tek, German erst.")),
      goal="Say the train's late"),
    P("time", "What time is it?", "Ask Koliko je sati? and answer with the time: Tri. Skoro pet. Noon is podne, midnight ponoć.",
      T("Learn the question as a whole: **Koliko je sati?**", examples=["Koliko je sati?", "Skoro pet."],
        q=Q("*Koliko je sati?*", ["Tri.", "U tri."], "Tri.", "What time is it? Just say the number. With u, it would be *at* three.")),
      T("Noon is **podne**, midnight is **ponoć**. And je goes second, as always:", examples=["Skoro je ponoć.", "Već je podne."],
        q=Q("*It's almost noon.*", ["Skoro je podne.", "Skoro podne je."], "Skoro je podne.", "je comes right after the first word.")),
      goal="Tell the time"),
    P("days", "Days of the week", "On a day is u plus the accusative: u srijedu, u petak.",
      T("Three days to start with:", table=[["srijeda", "Wednesday"], ["petak", "Friday"], ["subota", "Saturday"]],
        de="petak has *pet* in it: the fifth day. srijeda is the *middle* of the week, like **Mitt**woch.",
        q=Q("*Danas je petak.* What is tomorrow?", ["subota", "srijeda"], "subota", "After petak comes subota. Days are written in lowercase.")),
      BITE,
      T("*On* a day is **u** and the accusative. So days in -a change to **-u**, and the others stay the same:",
        table=[["petak", "**u** petak", "on Friday"], ["srijeda", "**u** srijed**u**", "on Wednesday"]],
        q=Q("Ana odlazi u ___.", ["subotu", "subota"], "subotu", "The accusative once more: subota → u subot**u**.", en="Ana is leaving on Saturday.")),
      T("The rest of the week: **ponedjeljak** (Monday), **utorak** (Tuesday), **četvrtak** (Thursday), **nedjelja** (Sunday). At the weekend is **za vikend**.",
        q=Q("*on Sunday*", ["u nedjelju", "u nedjelja"], "u nedjelju", "nedjelja ends in -a, so: u nedjelju.")),
      goal="Pick a day"),
    P("za", "The train to Split: za", "A train or bus to a place takes za: vlak za Rijeku.",
      T("A train or bus *to* a place takes **za** and the accusative. You yourself still go **u** Zagreb:",
        table=[["vlak **za** Rijek**u**", "the train to Rijeka"], ["autobus **za** Split", "the bus to Split"]],
        de="der Zug **nach** Rijeka.",
        q=Q("Where does it go? *vlak za Zagreb*", ["to Zagreb", "from Zagreb"], "to Zagreb", "za names the place a train or bus is going to.")),
      goal="Find your train"),
], {
    "title": "Numbers and time",
    "paragraphs": [
        "0 is nula. 11 to 19 end in -naest, the tens in -deset. In between, join with i: trideset i pet.",
        "At a time is u plus the number: u tri, u tri i dvadeset. Around two is oko dva, exactly at three točno u tri.",
        "Koliko je sati? Short answers are normal: Tri.",
        "On a day is u plus the accusative: u srijedu, u petak. The train to Split is vlak za Split.",
    ],
    "table": {"head": ["English", "Croatian"], "rows": [
        ["at three", "u tri"], ["at 3:20", "u tri i dvadeset"], ["around two", "oko dva"], ["What time is it?", "Koliko je sati?"],
        ["on Saturday", "u subotu"], ["the train to Rijeka", "vlak za Rijeku"]]},
    "examples": ["Vlak dolazi u tri.", "Koliko je sati?", "Ana odlazi u subotu.", "Vlak za Rijeku odlazi u pet."],
}, [
    # One to ten
    S("jedan", "one", "numbers", mean=["ten", "eleven"], pick=("jedan", ["jedan", "dan", "jedam"])),
    S("dva", "two", "numbers"),
    S("tri", "three", "numbers"),
    S("četiri", "four", "numbers", pick=("četiri", ["četiri", "četire", "četri"])),
    S("pet", "five", "numbers", mean=["fifteen"]),
    S("šest", "six", "numbers", bite=2, mean=["seven"]),
    S("sedam", "seven", "numbers", bite=2, mean=["eight"]),
    S("osam", "eight", "numbers", bite=2, mean=["seven"]),
    S("devet", "nine", "numbers", bite=2, mean=["ten"]),
    S("deset", "ten", "numbers", bite=2, mean=["nine"]),
    # Eleven to nineteen
    S("dvanaest", "twelve", "teens", mean=["twenty", "two"]),
    S("petnaest", "fifteen", "teens", mean=["fifty", "five"]),
    S("trinaest", "thirteen", "teens", mean=["thirty", "three"]),
    S("jedanaest", "eleven", "teens", pick=("jedanaest", ["jedanaest", "jedannaest", "jednaest"]), mean=["one", "nineteen"]),
    S("četrnaest", "fourteen", "teens", pick=("četrnaest", ["četrnaest", "četirinaest", "četrdeset"]), mean=["forty", "four"]),
    S("šesnaest", "sixteen", "teens", pick=("šesnaest", ["šesnaest", "šestnaest", "šezdeset"]), mean=["sixty", "six"]),
    X("devetnaest", "nineteen", "teens", mean=["nine", "ninety"]),
    # Tens
    S("dvadeset", "twenty", "tens", mean=["twelve", "two"]),
    S("trideset", "thirty", "tens", mean=["thirteen", "three"]),
    S("četrdeset", "forty", "tens", mean=["fourteen", "four"]),
    S("pedeset", "fifty", "tens", pick=("pedeset", ["pedeset", "petdeset", "petnaest"]), mean=["fifteen", "five"]),
    S("trideset i pet", "thirty-five", "tens", bite=2, mean=["fifty-three"], wrong=["petnaest"]),
    S("četrdeset i dva", "forty-two", "tens", bite=2, mean=["twenty-four"], wrong=["četrnaest"]),
    S("dvadeset i osam", "twenty-eight", "tens", bite=2, mean=["eighty-two"], wrong=["dvanaest"]),
    X("šezdeset", "sixty", "tens", mean=["sixteen", "six"]),
    # At a time
    S("Vlak dolazi u tri.", "The train arrives at three.", "at", pick=("u", ["u", "na"])),
    S("Autobus dolazi u sedam.", "The bus arrives at seven.", "at", pick=("u", ["u", "na"]), mean=["The bus leaves at seven."]),
    S("Ana se vraća u četiri.", "Ana is coming back at four.", "at", mean=["Ana is coming back at five."]),
    S("Film je u osam.", "The movie is at eight.", "at", mean=["The movie is at seven."], wrong=["na"]),
    S("Vlak dolazi u tri i dvadeset.", "The train arrives at 3:20.", "at tens", bite=2, mean=["The train arrives at 3:12."], wrong=["dvanaest"]),
    S("Autobus dolazi u tri i pol.", "The bus arrives at half past three.", "at", bite=2, mean=["The bus arrives at three."],
      alt=["Autobus dolazi u pola četiri.", "Autobus dolazi u tri i trideset."], wrong=["na"]),
    S("Vlak odlazi u šest i deset.", "The train leaves at 6:10.", "at", bite=2, mean=["The train arrives at 6:10."], wrong=["dolazi"]),
    # Around, exactly, not until
    S("Vlak dolazi oko dva.", "The train arrives around two.", "about at", mean=["The train arrives at exactly two."], wrong=["u"]),
    S("Vlak dolazi točno u tri.", "The train arrives at exactly three.", "about at", mean=["The train arrives around three."], wrong=["oko"]),
    S("Autobus odlazi točno u pet.", "The bus leaves at exactly five.", "about at", mean=["The bus leaves around five."], wrong=["oko"]),
    S("Vlak dolazi tek u osam.", "The train doesn't arrive until eight.", "about at", bite=2, pick=("tek", ["tek", "već"]),
      mean=["The train arrives as early as eight."]),
    S("Vlak dolazi već u dva.", "The train arrives as early as two.", "about at", bite=2, pick=("već", ["već", "tek"]),
      mean=["The train doesn't arrive until two."]),
    S("Ana dolazi tek u subotu.", "Ana isn't coming until Saturday.", "days about", bite=2, pick=("tek", ["tek", "već"]), mean=["Ana is coming on Saturday already."],
      alt=["Ana tek u subotu dolazi."]),
    # What time is it?
    S("Koliko je sati?", "What time is it?", "time", wrong=["Kako"], pick=("Koliko", ["Koliko", "Kako"]), mean=["How is it?"],
      ask=[("It's 5 o'clock.", ["Pet.", "U pet."], "Pet.", "Just the number. *U pet* is *at* five.")]),
    S("Skoro pet.", "Almost five.", "time", wrong=["Već", "šest"], mean=["Already five."]),
    S("Skoro je ponoć.", "It's almost midnight.", "time", mean=["It's already midnight."], wrong=["Već", "podne"]),
    S("Već je podne.", "It's already noon.", "time", mean=["It's almost noon."], wrong=["Skoro", "ponoć"]),
    S("Točno je podne.", "It's exactly noon.", "time", wrong=["Skoro", "ponoć"], mean=["It's almost noon."]),
    # Days
    S("Danas je srijeda.", "Today is Wednesday.", "days", mean=["Today is Saturday."], wrong=["srijedu", "Sutra"], pick=("srijeda", ["srijeda", "srijedu"])),
    S("Sutra je petak.", "Tomorrow is Friday.", "days", mean=["Today is Friday."], wrong=["Danas", "subota"]),
    S("Danas je subota.", "Today is Saturday.", "days", mean=["Today is Friday."], wrong=["subotu", "petak"]),
    S("Ana odlazi u subotu.", "Ana is leaving on Saturday.", "days", bite=2, pick=("subotu", ["subota", "subotu"])),
    S("U petak idem na koncert.", "I'm going to a concert on Friday.", "days", bite=2, mean=["I'm going to a concert on Saturday."], wrong=["petka"]),
    S("U srijedu se vraćamo u Zagreb.", "We're going back to Zagreb on Wednesday.", "days", bite=2, wrong=["srijeda"],
      mean=["We're going back to Zagreb on Saturday."]),
    # The train to Split
    S("Vlak za Rijeku odlazi u pet.", "The train to Rijeka leaves at five.", "za at", pick=("za", ["za", "u", "na"])),
    S("Autobus za Split odlazi u sedam.", "The bus to Split leaves at seven.", "za at", wrong=["na"], pick=("za", ["za", "u"])),
    S("Čekam autobus za Zagreb.", "I'm waiting for the bus to Zagreb.", "za", pick=("za", ["za", "u"]), mean=["I'm waiting for the train to Zagreb."]),
    S("Vlak za Split dolazi.", "The train to Split is coming.", "za", wrong=["u"], mean=["The train to Split is leaving."], alt=["Dolazi vlak za Split."]),
    S("Tražim vlak za Rijeku.", "I'm looking for the train to Rijeka.", "za", pick=("Rijeku", ["Rijeku", "Rijeka"]), mean=["I'm waiting for the train to Rijeka."]),
    # Practice
    X("Brod dolazi u tri i pol.", "The ship arrives at half past three.", "at", bite=2, mean=["The ship arrives at three."]),
    X("Tek je podne.", "It's only noon.", "time", mean=["It's already noon."], wrong=["Već", "ponoć"]),
    X("Kada Ana odlazi u Split?", "When is Ana leaving for Split?", "days", bite=2, pick=("Kada", ["Kada", "Kamo"]), alt=["Kada Ana ide u Split?"],
      ask=[("Choose the answer.", ["U subotu.", "Subota.", "U Split."], "U subotu.", "kada asks when: on Saturday.")]),
    X("Idemo na Brač za vikend.", "We're going to Brač at the weekend.", "days", bite=2, wrong=["u"], alt=["Za vikend idemo na Brač."]),
    X("Autobus za Zadar odlazi u jedan.", "The bus to Zadar leaves at one.", "za at", wrong=["na"]),
    X("Kada dolazi vlak za Osijek?", "When does the train to Osijek arrive?", "za at", wrong=["Kamo"],
      ask=[("Choose the answer.", ["U dva.", "Dva.", "U Osijek."], "U dva.", "kada asks when: *at* two needs u.")]),
    X("U nedjelju se ne brijem.", "I don't shave on Sunday.", "days", bite=2, pick=("nedjelju", ["nedjelju", "nedjelja"]), wrong=["nedjelja"],
      mean=["I shave on Sunday.", "I don't shave on Monday."]),
    X("Sutra je ponedjeljak.", "Tomorrow is Monday.", "days", wrong=["Danas", "utorak"], mean=["Tomorrow is Tuesday."]),
    X("U četvrtak putujemo na Krk.", "We're travelling to the island of Krk on Thursday.", "days", bite=2, wrong=["u"],
      mean=["We're travelling to the island of Krk on Tuesday."]),
    X("Tata odlazi na posao u sedam.", "Dad leaves for work at seven.", "at", wrong=["za"], mean=["Dad leaves for work at eight."]),
    X("Sutra idem u kino u osam.", "I'm going to the cinema at eight tomorrow.", "at", wrong=["na"], mean=["I'm going to the cinema at seven tomorrow."]),
], Story("Vlak za Split", "The train to Split",
    L("ana", "Koliko je sati?", "What time is it?"),
    L("ivan", "Skoro sedam. Vlak za Split dolazi u sedam.", "Almost seven. The train to Split arrives at seven.",
      ask=("Are they late?", ["No, they still have a moment.", "Yes, the train is gone."], "No, they still have a moment.",
           "It's almost seven, and the train comes at seven.")),
    L("ana", "Kamo ide Fleka?", "Where is Fleka going?"),
    L("ivan", "Fleka traži kruh. Fleka, vlak dolazi točno u sedam!", "Fleka is looking for bread. Fleka, the train comes at exactly seven!"),
    L(None, "Vlak dolazi. Vlak odlazi.", "The train arrives. The train leaves."),
    L("ana", "Fleka je tamo! Fleka putuje u Split!", "Fleka is over there! Fleka is travelling to Split!",
      ask=("Who caught the train?", ["Fleka", "Ana and Ivan", "nobody"], "Fleka", "Fleka putuje u Split. Ana and Ivan are still on the platform.")),
    L("ivan", "Kada dolazi vlak za Split?", "When does the train to Split come?"),
    L("ana", "Tek u subotu.", "Not until Saturday.",
      ask=("How long do they have to wait?", ["until Saturday", "until seven", "two hours"], "until Saturday", "tek u subotu: not until Saturday.")),
))

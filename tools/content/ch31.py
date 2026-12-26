"""EC 31: first, second, third: prvi, drugi; floors, months and dates; the last train and the front row."""
from fleka import BITE, L, M, P, Q, S, Story, T, X, adj, adjectives_get_plural, chapter, decoys, kinds, means, noun_thing, senses, show

for word in ("prvi", "treći", "četvrti", "peti", "šesti", "sedmi", "osmi", "deseti", "zadnji"):
    adj(word)
adj("rođen")
adjectives_get_plural()
for lemma, g, dl in [("kat", "kata", "katu"), ("podrum", "podruma", "podrumu"), ("prizemlje", "prizemlja", "prizemlju"),
                     ("mjesec", "mjeseca", "mjesecu"), ("red", "reda", "redu"), ("siječanj", "siječnja", "siječnju"),
                     ("svibanj", "svibnja", "svibnju"), ("kolovoz", "kolovoza", "kolovozu"), ("prosinac", "prosinca", "prosincu")]:
    noun_thing(lemma, g, dl)
means("""
prvi: first
treći: third
četvrti: fourth
peti: fifth
šesti: sixth
sedmi: seventh
osmi: eighth
deseti: tenth
zadnji: last
rođen: born
kat: floor
podrum: basement
prizemlje: ground floor
mjesec: month
red: row
siječanj: January
svibanj: May
kolovoz: August
prosinac: December
""")
senses("""
drugi²: second
kraju² > na kraju: in the end
""")
show("""
prvi: prvi (prva, prvo)
treći: treći (treća, treće)
zadnji: zadnji (zadnja, zadnje)
siječanj: siječanj (siječnja)
svibanj: svibanj (svibnja)
prosinac: prosinac (prosinca)
""")
decoys("""
prvi: zadnji
prva: zadnja
prvom: zadnjem
podrumu: prizemlju
podrum > kat
siječnju: kolovozu
svibnja: siječnja
rođen: rođena
""")
END = {"kraju": "kraju²"}
kinds("""
first | second | third | fourth | fifth | sixth | seventh | eighth | tenth | last
January | March | May | July | August | December
""")
SECOND = {word: "drugi²" for word in ("drugi", "druga", "drugom")}

CH = chapter(31, [
    P("ordinals", "First, second: prvi, drugi", "First, second, third are adjectives: prvi vlak, druga kava, treće pivo. From five on, most numbers just add -i: pet – peti.",
      T("The first four are words of their own. They copy the noun like any adjective:",
        table=[["**prvi** auto", "the first car"], ["**druga** kava", "the second coffee"], ["**treće** pivo", "the third beer"], ["**četvrti** film", "the fourth movie"]],
        q=Q("*This is my first beer.* Ovo je moje ___ pivo.", ["prvo", "jedno"], "prvo", "jedno only counts: one beer. *First* is prv**o**, because pivo is neuter."),
        more=[
            M("Endings as always", "They change for case like *nov*: *Vidim drug**i** vlak*, *u treć**oj** kući*, *kod prv**og** psa*. After ć in *treći*, it's e instead of o: *treć**e** pivo*, *treć**eg** dana*."),
            M("Always with -i", "Like *mali*, they have no short masculine form. There's no *prv*, not even after je: *Ivan je prvi.*"),
        ]),
      T("You know **drugi** as *other*. It's also *second*, the other one of two: **druga** kava is another coffee, or the second one.",
        q=Q("*my second cake* moj ___ kolač", ["drugi", "dva"], "drugi", "dva is two. The second one is drug**i**."),
        more=[
            M("Listing people", "English lists *the first, the second, the third*. For two sons or three sisters, Croatians usually begin with **jedan** or **jedna**: *Imam tri sestre. Jedna radi, druga studira, treća je u školi.* **prvi** is only for someone who really comes first."),
        ]),
      BITE,
      T("From five on, take the number and add **-i**. Only seven and eight lose their a:",
        table=[["pet", "pet**i**", "fifth"], ["šest", "šest**i**", "sixth"], ["sedam", "sed**mi**", "seventh"], ["osam", "os**mi**", "eighth"], ["deset", "deset**i**", "tenth"]],
        de="Croatian also writes them with a dot: **5.** is *peti*, as in German.",
        q=Q("devet is nine. *the ninth movie*", ["deveti film", "devet film"], "deveti film", "Number plus -i: devet**i**."),
        more=[
            M("Up to a hundred", "It goes on like that: *jedanaest**i***, *dvadeset**i***, *pedeset**i***. In a number of several words, only the last one changes: *trideset i prv**i***."),
            M("Decades", "The sixties are **šezdesete**, a feminine plural, because *godine* (years) is meant: *Šezdesete su bile dobre.* They're often written *60-e*."),
        ]),
      goal="Count your coffees"),
    P("floor", "On the second floor: na drugom katu", "kat is a floor. Being there is na prvom katu. The ground floor and the basement take u: u prizemlju, u podrumu.",
      T("**kat** is a floor of a house. On the floor is *na*, with the ending you know from *u starom hotelu*:",
        table=[["prv**i** kat", "the first floor"], ["na prv**om** kat**u**", "on the first floor"], ["na treć**em** kat**u**", "on the third floor"]],
        de="Floors count as at home: **prvi kat** is *der erste Stock*, one up from the ground.",
        q=Q("Ana živi na ___ katu.", ["drugom", "drugi"], "drugom", "Where? na drug**om** katu.", en="Ana lives on the second floor."),
        more=[
            M("Floor and floor", "**kat** is a level of the house. What you walk on is the **pod**. English uses one word for both. In Serbia, a level is *sprat*."),
            M("Without a number", "*Kupaonica je **na katu*** means upstairs, on the first floor. *Na zadnjem katu* is on the last floor, at the very top."),
        ]),
      BITE,
      T("Further down, it's **u**: **u prizemlju**, on the ground floor, and **u podrumu**, in the basement. If you're on your way, it's the accusative: Idem **na treći kat**.",
        q=Q("*The wine is in the basement.* Vino je ___ podrumu.", ["u", "na"], "u", "You go down into it: **u** podrumu."),
        more=[
            M("From bottom to top", table=[["na tavanu", "in the attic"], ["na drugom katu", "on the second floor"], ["na prvom katu", "on the first floor"], ["u prizemlju", "on the ground floor"], ["u podrumu", "in the basement"]]),
            M("Two floors, one noun", "*the first and second floors* stays singular in Croatian, but the verb is plural: *Prvi i drugi **kat su** prazni.*"),
        ]),
      goal="Find the right floor"),
    P("month", "In May: u petom mjesecu", "Months are often just numbered: u petom mjesecu is in May. On paper they have names: u svibnju.",
      T("**mjesec** is a month. In everyday speech, Croatians simply count them, and May is the fifth:",
        table=[["u prv**om** mjesec**u**", "in January"], ["u pet**om** mjesec**u**", "in May"], ["u osm**om** mjesec**u**", "in August"]],
        q=Q("*u drugom mjesecu*", ["in February", "in two months"], "in February", "The second month is February."),
        more=[
            M("Why numbers?", "The Croatian names of the months are old and hard to remember, even for Croatians. Ask someone on the street when *rujan* is, and you'll see them counting on their fingers. So numbers have won in everyday life."),
            M("In whole years", "**u** with DL is for months, **u** with the accusative for days of the week: *u petom mjesecu*, but *u petak*."),
        ]),
      T("Everyone knows what you mean, so **mjesecu** can go: Dolazim **u sedmom.** I'm coming in July.",
        q=Q("*Idemo na more u osmom.* When?", ["in August", "at eight"], "in August", "At eight is u os**am**. u os**mom** is in the eighth month."),
        more=[
            M("Careful with the clock", table=[["u **osam**", "at eight o'clock"], ["u **osmom**", "in August"], ["u **osmi**", "into the eighth one"]]),
        ]),
      BITE,
      T("In writing and on the news, months have names. They're written small, and many lose their a:",
        table=[["siječanj", "u siječ**nju**", "in January"], ["svibanj", "u svib**nju**", "in May"], ["kolovoz", "u kolovoz**u**", "in August"], ["prosinac", "u prosin**cu**", "in December"]],
        q=Q("*lipanj* is June. *in June*", ["u lipnju", "u lipanju"], "u lipnju", "The a drops out, as in svib**a**nj – u svib**nj**u."),
        more=[
            M("What the names say", "Unlike the Latin months, they describe the year in the country:",
              table=[["siječanj", "sjeći", "to cut: firewood"], ["ožujak", "laž", "a lie: March weather"], ["travanj", "trava", "grass"], ["lipanj", "lipa", "lime trees in bloom"], ["srpanj", "srp", "the sickle, harvest"], ["kolovoz", "kola, voziti", "carts driving the crops home"], ["listopad", "list, padati", "falling leaves"], ["studeni", "studen", "cold"]]),
            M("The other set", "In Serbia, Bosnia and Montenegro, people say *januar, februar, mart* and so on. Croatians understand them without any trouble."),
        ]),
      goal="Plan your holidays"),
    P("date", "On the first of May: prvog svibnja", "On a date, both parts stand in the genitive, without a word for on: prvog svibnja. In speech the month is a number: prvog petog.",
      T("*On the first of May* needs no word for *on*. Day and month both take the **genitive**:",
        table=[["Danas je prv**i** svibnj**a**.", "Today is the first of May."], ["Dolazim prv**og** svibnj**a**.", "I'm coming on the first of May."], ["Dolazim treć**eg** kolovoz**a**.", "I'm coming on the third of August."]],
        q=Q("Koncert je ___ svibnja.", ["petog", "peti"], "petog", "*On* the fifth: pet**og**, the genitive.", en="The concert is on the fifth of May."),
        more=[
            M("Whose first?", "Think of *the first **day of** May*. The day word (*dan*) is left out, but it explains why it's masculine. The month is in the genitive because of the *of*. If the date is the subject, only the day is in the nominative: *Prvi svibnja je praznik*, the first of May is a holiday."),
            M("Four ways to say when", table=[["u podne, u petak", "u + accusative", "time, day of the week"], ["u svibnju", "u + DL", "month"], ["prvog svibnja", "genitive", "date"]]),
        ]),
      T("**rođen** is *born*, and it's an adjective. A man says **Rođen sam**, a woman **Rođena sam**.",
        q=Q("*Rođena sam prvog prosinca.* Who's speaking?", ["a woman", "a man"], "a woman", "rođen**a**, with the feminine ending."),
        more=[
            M("Your birthday", "*Rođen sam petog kolovoza.* I was born on the fifth of August. On a form, look for **datum rođenja**, date of birth."),
        ]),
      BITE,
      T("In speech, the month is a number too: **petog osmog** is on the fifth of August. Written, it's 5. 8., day first.",
        q=Q("*Dolazim trećeg petog.*", ["on 3 May", "on 5 March"], "on 3 May", "The day comes first: the third of the fifth."),
        more=[
            M("On paper", "Croatians put a dot after every number, because each one is an ordinal: *5. 8. 2026.* The dot stands for the ending, so when you read aloud, you have to add it yourself: *petog osmog*."),
        ]),
      T("In longer numbers, only the last word changes: **dvadeset i peti**, on the twenty-fifth **dvadeset i petog**.",
        q=Q("*on the twenty-first*", ["dvadeset i prvog", "dvadesetog i prvog"], "dvadeset i prvog", "dvadeset stays as it is."),
        more=[
            M("Years", "A year is an ordinal too, and feminine because of *godina*. Again only the last word changes: *dvije tisuće dvadeset i šest**a*** is the year 2026, and *in* 2026 is the genitive: *dvije tisuće dvadeset i šest**e***."),
        ]),
      goal="Say when you were born"),
    P("last", "The last train, the front row", "zadnji is last: zadnji vlak. The front row is prvi red. First of all is prvo, and in the end na kraju.",
      T("The opposite of *prvi* is **zadnji**. Its neuter ends in -e: zadnj**e** pivo. **red** is a row, and the front row is simply the first one:",
        table=[["**zadnji** vlak", "the last train"], ["**prvi** red", "the front row"], ["u **zadnjem** redu", "in the last row"]],
        q=Q("*This is my last coffee.* Ovo je moja ___ kava.", ["zadnja", "zadnji"], "zadnja", "kava is feminine: zadnj**a**."),
        more=[
            M("zadnji or posljednji", "Both mean *last*. **posljednji** sounds a bit more formal and is popular in newspapers. In speech, it's nearly always **zadnji**."),
            M("First where English says front", "*prvi red* is the front row, *prva crta* the front line. *zadnji red* is the back row."),
        ]),
      BITE,
      T("To tell things in order, start with **prvo** and finish with **na kraju**:",
        table=[["**Prvo** jedemo.", "First, we eat."], ["**Na kraju** pijemo kavu.", "In the end, we drink coffee."]],
        q=Q("___ čitam, a poslije spavam.", ["Prvo", "Prvi"], "Prvo", "When something happens takes the -o form, like brzo and dobro.", en="First I read, and then I sleep."),
        more=[
            M("Two kinds of finally", "**na kraju** is the last step in a row of things. After a long wait, you say **konačno!**: *Konačno pada snijeg!* It's snowing at last!"),
            M("Why prvo ends in -o", "It says *when* you do it, so it's the adverb form from chapter 11. *Prv**i** jedem* would be *I'm the first one to eat*."),
        ]),
      goal="Catch the last train"),
], {
    "title": "First, second, third",
    "paragraphs": [
        "prvi, drugi, treći, četvrti, then number plus -i: peti, šesti, sedmi, osmi, deveti, deseti. They change like adjectives.",
        "With longer numbers, only the last word changes: dvadeset i peti.",
        "Floors: u podrumu, u prizemlju, na prvom katu.",
        "Months: u petom (mjesecu), or u svibnju. Dates: prvog svibnja, or prvog petog.",
        "All twelve: siječanj, veljača, ožujak, travanj, svibanj, lipanj, srpanj, kolovoz, rujan, listopad, studeni, prosinac. veljača is feminine (u veljači), studeni is an adjective (u studenom).",
        "In Serbia, months have the names you know: januar, februar, mart.",
    ],
    "table": {"head": ["", "in ...", "on the first of ..."], "rows": [
        ["siječanj", "u siječnju", "prvog siječnja"], ["svibanj", "u svibnju", "prvog svibnja"], ["kolovoz", "u kolovozu", "prvog kolovoza"],
        ["prosinac", "u prosincu", "prvog prosinca"]]},
    "examples": ["Ovo je moja druga kava.", "Ana živi na trećem katu.", "Idemo na more u osmom mjesecu.", "Dolazim prvog svibnja."],
}, [
    S("Ovo je moj prvi auto.", "This is my first car.", "ordinals", pick=("prvi", ["prvi", "prva", "jedan"]), mean=["This is my new car.", "This is my first apartment."]),
    S("Ovo je moj drugi kolač.", "This is my second cake.", "ordinals", pick=("drugi", ["drugi", "druga", "dva"]), alt=["Ovo je moja druga torta."], mean=["These are my two cakes."], sense=SECOND),
    S("Ovo je moja druga kava.", "This is my second coffee.", "ordinals", pick=("druga", ["druga", "drugi", "dvije"]), mean=["This is my first coffee."], sense=SECOND),
    S("Treći film je dug.", "The third movie is long.", "ordinals", pick=("Treći", ["Treći", "Treća", "Tri"]), alt=["Treći je film dug."], mean=["The three movies are long."]),
    S("Goran pije treće pivo.", "Goran is drinking his third beer.", "ordinals", pick=("treće", ["treće", "treći", "tri"]), alt=["Goran pije svoje treće pivo."], mean=["Goran is drinking three beers.", "Goran is drinking his third coffee."]),
    S("Ana je prva.", "Ana is first.", "ordinals", pick=("prva", ["prva", "prvi", "jedna"]), alt=["Prva je Ana."], mean=["Ana is third.", "Ana is one."]),
    S("Danas je moj peti dan u Splitu.", "Today is my fifth day in Split.", "ordinals", bite=2, pick=("peti", ["peti", "pet", "peta"]), alt=["Danas mi je peti dan u Splitu."], mean=["I'm in Split for five days."]),
    S("To je tvoj šesti kolač!", "That's your sixth cake! (to a friend)", "ordinals", bite=2, pick=("šesti", ["šesti", "šest", "šesta"]), alt=["To je tvoja šesta torta!"], mean=("You have six cakes! (to a friend)", "You have seven cakes! (to a friend)")),
    S("Sedmi film je dosadan.", "The seventh movie is boring.", "ordinals", bite=2, pick=("Sedmi", ["Sedmi", "Sedam", "Sedma"]), alt=["Sedmi je film dosadan."], mean=["The sixth movie is boring.", "The seventh movie is long."]),
    S("Osma pjesma je kratka.", "The eighth song is short.", "ordinals", bite=2, pick=("Osma", ["Osma", "Osmi", "Osam"]), alt=["Osma je pjesma kratka."], mean=["The seventh song is short.", "The eighth song is long."]),
    # Floors
    S("Ana živi na trećem katu.", "Ana lives on the third floor.", "floor", pick=("trećem", ["trećem", "treći", "tri"]), mean=["Ana lives on the fourth floor."]),
    S("Naša soba je na prvom katu.", "Our room is on the first floor.", "floor", pick=("prvom", ["prvom", "prvi", "prva"]), alt=["Naša je soba na prvom katu."], mean=["Our first room is on this floor."]),
    S("Živim na drugom katu.", "I live on the second floor.", "floor", pick=("drugom", ["drugom", "drugi", "druga"]), mean=["I live on the third floor.", "I live in the second house."], sense=SECOND),
    S("Restoran je na petom katu.", "The restaurant is on the fifth floor.", "floor", pick=("katu", ["katu", "kat", "kata"]), alt=["Na petom katu je restoran."], mean=["There are five restaurants on this floor.", "The hotel is on the fifth floor."]),
    S("Zubar je na četvrtom katu.", "The dentist is on the fourth floor.", "floor", pick=("četvrtom", ["četvrtom", "četvrti", "četiri"]), alt=["Na četvrtom katu je zubar."], mean=("There are four dentists on this floor.", "There are three dentists on this floor.")),
    S("Vino je u podrumu.", "The wine is in the basement.", "floor", bite=2, pick=("podrumu", ["podrumu", "podrum", "podruma"]), mean=["The wine is in the kitchen."]),
    S("Kuhinja je u prizemlju.", "The kitchen is on the ground floor.", "floor", bite=2, pick=("u", ["u", "na", "iz"]), alt=["U prizemlju je kuhinja."], mean=["The kitchen is on the first floor."]),
    S("Baka živi u prizemlju.", "Grandma lives on the ground floor.", "floor", bite=2, pick=("prizemlju", ["prizemlju", "prizemlje", "prizemlja"]), mean=["Grandma lives in the basement."]),
    S("Idem u podrum.", "I'm going to the basement.", "floor", bite=2, pick=("podrum", ["podrum", "podrumu", "podruma"]), mean=["I'm in the basement."], wrong=["podrumu", "Ide"]),
    S("Idemo na treći kat.", "We're going to the third floor.", "floor", bite=2, pick=("treći", ["treći", "trećem", "tri"]), mean=["We're on the third floor."]),
    # Months
    S("Ana dolazi u petom mjesecu.", "Ana is coming in May.", "month", pick=("petom", ["petom", "peti", "pet"]), alt=["Ana dolazi u petom.", "Ana dolazi u svibnju.", "U petom mjesecu dolazi Ana."], mean=["Ana is coming at five."]),
    S("Idemo na more u osmom mjesecu.", "We're going to the seaside in August.", "month", pick=("mjesecu", ["mjesecu", "mjesec", "mjeseca"]), alt=["U osmom mjesecu idemo na more.", "Idemo na more u osmom.", "Idemo na more u kolovozu.", "U kolovozu idemo na more.", "Idemo u osmom mjesecu na more."], mean=["We're going to the seaside at eight."]),
    S("U prvom mjesecu je hladno.", "It's cold in January.", "month", pick=("prvom", ["prvom", "prvi", "jedan"]), alt=["Hladno je u prvom mjesecu.", "U prvom je mjesecu hladno.", "U siječnju je hladno.", "Hladno je u siječnju."], mean=["The first month was cold."]),
    S("Rođendan mi je u trećem mjesecu.", "My birthday is in March.", "month", pick=("trećem", ["trećem", "treći", "tri"]), alt=["Moj rođendan je u trećem mjesecu.", "Moj je rođendan u trećem mjesecu.", "U trećem mjesecu mi je rođendan.", "Rođendan mi je u ožujku.", "Moj rođendan je u ožujku."], mean=["My birthday is at three.", "My birthday is in May."]),
    S("Vraćamo se u sedmom.", "We're coming back in July.", "month", pick=("sedmom", ["sedmom", "sedam", "sedmi"]), alt=["Vraćamo se u sedmom mjesecu.", "Vraćamo se u srpnju."], mean=["We're coming back at seven."]),
    S("U siječnju pada snijeg.", "It snows in January.", "month", bite=2, pick=("siječnju", ["siječnju", "siječanj", "siječnja"]), alt=["Snijeg pada u siječnju.", "Pada snijeg u siječnju.", "U prvom mjesecu pada snijeg."], mean=["It rains in January.", "It snows in December."]),
    S("U kolovozu je vruće.", "It's hot in August.", "month", bite=2, pick=("kolovozu", ["kolovozu", "kolovoz", "kolovoza"]), alt=["Vruće je u kolovozu.", "U osmom mjesecu je vruće.", "Vruće je u osmom mjesecu."], mean=["It's hot in January."]),
    S("Ivan radi do svibnja.", "Ivan is working until May.", "month", bite=2, pick=("svibnja", ["svibnja", "svibnju", "svibanj"]), alt=["Ivan radi do petog mjeseca."], mean=["Ivan has been working since May.", "Ivan is working until August."]),
    S("U prosincu putujemo u Njemačku.", "We're travelling to Germany in December.", "month", bite=2, pick=("prosincu", ["prosincu", "prosinac", "prosinca"]), alt=["Putujemo u Njemačku u prosincu.", "U dvanaestom mjesecu putujemo u Njemačku.", "Putujemo u prosincu u Njemačku."], mean=["We were in Germany in December.", "We're travelling to Germany in August."]),
    # Dates
    S("Dolazim prvog svibnja.", "I'm coming on the first of May.", "date", pick=("prvog", ["prvog", "prvi", "prvom"]), alt=["Prvog svibnja dolazim.", "Dolazim prvog petog."], mean=["I'm coming in May."]),
    S("Koncert je desetog svibnja.", "The concert is on the tenth of May.", "date", pick=("desetog", ["desetog", "deseti", "deset"]), alt=["Koncert je desetog petog."], mean=["There are ten concerts in May.", "The concert is on the first of May."]),
    S("Danas je prvi prosinca.", "Today is the first of December.", "date", pick=("prosinca", ["prosinca", "prosinac", "prosincu"]), alt=["Danas je prvi dvanaesti."], mean=["Today is the last day of December.", "Today is the first of January."]),
    S("Rođen sam petog kolovoza.", "I was born on the fifth of August. (a man speaking)", "date", pick=("Rođen", ["Rođen", "Rođena", "Rođeni"]), alt=["Rođen sam petog osmog.", "Petog kolovoza sam rođen."], mean=["I was born in August. (a man speaking)", "I was born on the fifth of May. (a man speaking)"]),
    S("Rođena sam trećeg siječnja.", "I was born on the third of January. (a woman speaking)", "date", pick=("trećeg", ["trećeg", "treći", "trećem"]), alt=["Rođena sam trećeg prvog.", "Trećeg siječnja sam rođena."], mean=["I have three birthdays in January. (a woman speaking)", "I was born on the third of March. (a woman speaking)"]),
    S("Dolazimo petog osmog.", "We're coming on the fifth of August.", "date", bite=2, pick=("petog", ["petog", "peti", "pet"]), alt=["Dolazimo petog kolovoza."], mean=["We're coming at five or eight.", "We're coming on the eighth of May."]),
    S("Sastanak je trećeg petog.", "The meeting is on the third of May.", "date", bite=2, pick=("trećeg", ["trećeg", "treći", "tri"]), alt=["Sastanak je trećeg svibnja."], mean=["The meeting is from three to five.", "The meeting is on the fifth of March."]),
    S("Vraćam se dvadeset i petog.", "I'm coming back on the twenty-fifth.", "date", bite=2, pick=("petog", ["petog", "pet", "peti"]), alt=["Vraćam se dvadeset petog."], mean=["I'm coming back in twenty-five days."]),
    S("Ana je rođena dvadeset i prvog svibnja.", "Ana was born on the twenty-first of May.", "date", bite=2, pick=("prvog", ["prvog", "prvi", "jedan"]), alt=["Ana je rođena dvadeset prvog svibnja.", "Ana je rođena dvadeset i prvog petog."], mean=["Ana is twenty-one in May.", "Ana was born on the twenty-first of March."]),
    # First and last
    S("Čekamo zadnji vlak.", "We're waiting for the last train.", "last", pick=("zadnji", ["zadnji", "zadnja", "zadnje"]), mean=["We're waiting for the first train."]),
    S("Ovo je moj zadnji kolač.", "This is my last cake.", "last", pick=("zadnji", ["zadnji", "zadnja", "zadnje"]), alt=["Ovo je moja zadnja torta."], mean=["This is my first cake."]),
    S("Kada dolazi zadnji autobus?", "When is the last bus coming?", "last", pick=("zadnji", ["zadnji", "zadnju", "zadnje"]), alt=["Kada zadnji autobus dolazi?"], mean=["When is the next bus coming?"]),
    S("Sjedimo u prvom redu.", "We're sitting in the front row.", "last", pick=("prvom", ["prvom", "prvi", "prvu"]), alt=["U prvom redu sjedimo."], mean=["We're sitting in the last row."]),
    S("Ana sjedi u zadnjem redu.", "Ana is sitting in the last row.", "last", pick=("zadnjem", ["zadnjem", "zadnji", "zadnja"]), alt=["U zadnjem redu sjedi Ana."], mean=["Ana is sitting in the front row."]),
    S("Prvo pijem kavu.", "First, I drink coffee.", "last", bite=2, pick=("Prvo", ["Prvo", "Prvi", "Prva"]), mean=["This is my first coffee."]),
    S("Prvo radim, a poslije spavam.", "First I work, and then I sleep.", "last", bite=2, pick=("Prvo", ["Prvo", "Prvi", "Jedno"]), alt=["Prvo radim, a zatim spavam.", "Prvo radim, pa spavam.", "Prvo radim, poslije spavam.", "Prvo radim, a onda spavam.", "Prvo radim, onda spavam.", "Prvo radim i onda spavam."], mean=("First I sleep, and then I work.", "First I eat, and then I work.")),
    S("Na kraju idemo doma.", "In the end, we go home.", "last", bite=2, pick=("idemo", ["idemo", "ide", "idete"]), alt=["Na kraju idemo kući."], mean=["First, we go home.", "In the end, we go out."], sense=END),
    S("Na kraju je Ana plesala.", "In the end, Ana danced.", "last", bite=2, pick=("je", ["je", "su", "sam"]), alt=["Ana je na kraju plesala."], mean=["Ana was the first to dance."], sense=END),
    # Practice
    X("Treća soba je moja.", "The third room is mine.", "ordinals", pick=("Treća", ["Treća", "Tri"]), alt=["Treća je soba moja."], mean=["I have three rooms.", "The first room is mine."]),
    X("Tko je bio prvi?", "Who was first?", "ordinals", pick=("prvi", ["prvi", "prva"]), mean=["Who is first?", "Who was second?"]),
    X("Ivanov stan je na zadnjem katu.", "Ivan's apartment is on the top floor.", "last floor", pick=("zadnjem", ["zadnjem", "zadnji"]), alt=["Ivanov je stan na zadnjem katu."], mean=["Ivan's apartment is on the first floor.", "Ivan's new house has one floor."],
      note="The top floor is simply the last one: **zadnji** kat."),
    X("Idete li na drugi kat?", "Are you going to the second floor? (polite)", "floor", bite=2, pick=("drugi", ["drugi", "drugom"]), mean=["Are you on the second floor? (polite)", "Are you going to the third floor? (polite)"], sense=SECOND),
    X("Fleka spava u podrumu.", "Fleka is sleeping in the basement.", "floor", bite=2, pick=("podrumu", ["podrumu", "podrum"]), alt=["U podrumu spava Fleka."], mean=["Fleka is sleeping on the first floor."]),
    X("Rođendan joj je u osmom mjesecu.", "Her birthday is in August.", "month", pick=("osmom", ["osmom", "osam"]), alt=["Njezin rođendan je u osmom mjesecu.", "Rođendan joj je u kolovozu.", "Njezin rođendan je u kolovozu."], mean=["Her birthday is at eight.", "His birthday is in August."]),
    X("Moj brat je rođen prvog siječnja.", "My brother was born on the first of January.", "date", pick=("siječnja", ["siječnja", "siječnju"]), alt=["Moj je brat rođen prvog siječnja.", "Moj brat je rođen prvog prvog."], mean=["My first brother was born in January.", "My brother was born on the first of July."]),
    X("Na kraju je film bio dobar.", "In the end, the movie was good.", "last", bite=2, pick=("bio", ["bio", "bilo"]), alt=["Film je na kraju bio dobar."], mean=["At first, the movie was good."], sense=END),
], Story("Torta u prizemlju", "The cake on the ground floor",
    L("ivan", "Danas je prvi svibnja. Ani je rođendan!", "Today is the first of May. It's Ana's birthday!"),
    L("luka", "Gdje Ana živi?", "Where does Ana live?"),
    L("ivan", "Na trećem katu.", "On the third floor.",
      ask=("Where is Ana's apartment?", ["on the third floor", "on the ground floor"], "on the third floor", "na **trećem** katu: treći is third.")),
    L("luka", "Dobro. A gdje je torta?", "Good. And where's the cake?"),
    L("ivan", "Torta je u prizemlju, u kuhinji.", "The cake is on the ground floor, in the kitchen."),
    L("luka", "A tko sjedi u prizemlju?", "And who's sitting on the ground floor?"),
    L("ivan", "Fleka! To je prva torta. Kod bake je druga.", "Fleka! That's the first cake. The second one is at Grandma's.", sense=SECOND,
      ask=("How many cakes are there?", ["two", "one"], "two", "**prva** torta and **druga**: the first and the second.")),
    L(None, "Prvo pjevaju, a na kraju Fleka jede drugu tortu.", "First they sing, and in the end Fleka eats the second cake.", sense={"drugu": "drugi²", **END}),
))

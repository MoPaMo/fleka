"""EC 29: several masculine things: prozori, gradovi, ključevi, otoci, psi; their adjectives; people."""
from fleka import J, BITE, LEX, LONG, L, P, Q, S, Story, T, X, chapter, decoys, forms, masculine_plurals, means, noun_alive, noun_thing, senses, show

noun_thing("dan", "dana", "danu")
noun_alive("gost", "gosta", "gostu")
noun_alive("čovjek", "čovjeka", "čovjeku")
masculine_plurals("""
prozor: prozori prozore
student: studenti studente
prijatelj: prijatelji prijatelje
telefon: telefoni telefone
restoran: restorani restorane
koncert: koncerti koncerte
kolač: kolači kolače
poklon: pokloni poklone
hotel: hoteli hotele
susjed: susjedi susjede
problem: problemi probleme
autobus: autobusi autobuse
zubar: zubari zubare
profesor: profesori profesore
auto: auti aute
gost: gosti goste
dan: dani dane
zub: zubi zube
konj: konji konje
pas: psi pse
grad: gradovi gradove
vlak: vlakovi vlakove
stol: stolovi stolove
film: filmovi filmove
brod: brodovi brodove
most: mostovi mostove
park: parkovi parkove
sok: sokovi sokove
stan: stanovi stanove
nos: nosovi nosove
džep: džepovi džepove
galeb: galebovi galebove
ključ: ključevi ključeve
zec: zečevi zečeve
broj: brojevi brojeve
otok: otoci otoke
sastanak: sastanci sastanke
glumac: glumci glumce
magarac: magarci magarce
""")
LEX["ljudi"] = [["ljudi", "the form for several"], ["ljude", "the form for several, as the object"]]
for lemma, form in [("moj", "moji"), ("tvoj", "tvoji"), ("svoj", "svoji"), ("naš", "naši"), ("vaš", "vaši"), ("njegov", "njegovi"),
                    ("njezin", "njezini"), ("njihov", "njihovi"), ("ovaj", "ovi")]:
    LEX[lemma] += [[form, LONG]]
LEX["onaj"] += [["one", "fem G, or fem plural"]]
means("""
dan: day
gost: guest
čovjek: man, person
""")
show("""
čovjek: čovjek (more: ljudi)
""")
senses("""
ti³: those
""")
decoys("""
prozori: prozore
prijatelje > prijatelja
ljudi: ljude
""")

CH = chapter(29, [
    P("i-e", "Windows and friends: -i, -e", "Several masculine things take -i in the nominative, and -e in the accusative: prozori su otvoreni, čekam prijatelje.",
      T("In the plural, masculine nouns take **-i**, and so do their adjectives. That's the nominative, for whoever does something:",
        table=[["prozor", "prozor**i**", "windows"], ["student", "student**i**", "students"], ["kolač", "kolač**i**", "cakes"]],
        q=Q("*The students are tired.* ___ su umorni.", ["Studenti", "Studente"], "Studenti", "They're the ones who are tired: student**i** su umorn**i**.")),
      BITE,
      T("In the accusative, they take **-e** instead. In the plural, it doesn't matter if they're alive or not:",
        table=[["Prijatelj**i** čekaju.", "Friends are waiting."], ["Čekam prijatelj**e**.", "I'm waiting for friends."]],
        q=Q("Volim ___.", ["koncerte", "koncerti"], "koncerte", "What you like is the object, so it's the accusative: koncert**e**.", en="I like concerts.")),
      goal="Talk about friends"),
    P("ovi", "Cities and keys: -ovi, -evi", "Short words get longer: grad – gradovi, vlak – vlakovi. After č, ž, š, j it's -evi: ključ – ključevi.",
      T("Most masculine nouns with just **one syllable** get longer in the plural. They put **-ov-** before the ending:",
        table=[["grad", "grad**ovi**", "cities"], ["vlak", "vlak**ovi**", "trains"], ["film", "film**ovi**", "movies"]],
        q=Q("*brod* is a ship. Several ships:", ["brodovi", "brodi"], "brodovi", "One syllable, so brod**ovi**.")),
      BITE,
      T("After č, ž, š and j, -ov- becomes **-ev-**: ključ, ključ**evi**. The last letter works as before, **-i** in the nominative and **-e** in the accusative:",
        table=[["Gdje su ključ**evi**?", "Where are the keys?"], ["Tražim ključ**eve**.", "I'm looking for the keys."]],
        q=Q("*I like big cities.* Volim velike ___.", ["gradove", "gradovi"], "gradove", "Object: gradov**e**.")),
      goal="Look for your keys"),
    P("change", "Islands, meetings and dogs", "Before -i, k turns into c: otok – otoci. A few short words skip -ov-: psi, dani, zubi, konji, gosti.",
      T("If the noun ends in **k**, that becomes **c** before the -i. You know the change from *Rijeka – u Rijeci*. Before **-e**, it stays a k:",
        table=[["otok", "oto**ci**", "oto**ke**"], ["sastanak", "sastan**ci**", "sastan**ke**"]],
        q=Q("*The islands are beautiful.* ___ su lijepi.", ["Otoci", "Otoki"], "Otoci", "k before -i becomes c: oto**c**i. But: Volim otoke.")),
      BITE,
      T("A few short nouns take no -ov-, just **-i**. There's no rule for it, so learn them as a set:",
        table=[["pas", "**psi**", "dogs"], ["dan", "**dani**", "days"], ["zub", "**zubi**", "teeth"], ["konj", "**konji**", "horses"], ["gost", "**gosti**", "guests"]],
        q=Q("*My teeth hurt.* Bole me ___.", ["zubi", "zubovi"], "zubi", "zub is one of the short ones: zub**i**.")),
      goal="Go island hopping"),
    P("adj-m", "My friends, good movies", "Adjectives copy the ending: moji dobri prijatelji (who does it), moje dobre prijatelje (the object).",
      T("The words in front copy the noun. If the noun ends in **-i**, then **moj, ovaj** and all adjectives end in **-i** too:",
        table=[["moj prijatelj", "moj**i** prijatelj**i**", "my friends"], ["ovaj film", "ov**i** filmov**i**", "these movies"]],
        q=Q("*Whose are these keys?* Čiji su ___ ključevi?", ["ovi", "ove"], "ovi", "ključevi ends in -i, so ov**i**, and čij**i** too.")),
      BITE,
      T("In the accusative, both end in **-e**. Feminine nouns have the same ending, so here the two sound alike:",
        table=[["Volim star**e** filmov**e**.", "I like old movies."], ["Volim star**e** knjig**e**.", "I like old books."]],
        q=Q("Imam ___ prijatelje.", ["dobre", "dobri"], "dobre", "The friends are the object here: dobr**e** prijatelj**e**.", en="I have good friends.")),
      goal="Describe your friends"),
    P("people", "People: ljudi", "čovjek is a person or a man, and several are ljudi. The object is ljude: Vidim ljude na trgu.",
      T("One person, or one man, is **čovjek**. For several, Croatian has a different word, **ljudi**. It ends in -i in the nominative and in **-e** in the accusative:",
        table=[["Taj **čovjek** čeka.", "That man is waiting."], ["Ti **ljudi** čekaju.", "Those people are waiting."], ["Vidim **ljude**.", "I can see people."]],
        de="**Leute** has no singular either.",
        q=Q("*I don't know those people.* Ne poznajem te ___.", ["ljude", "ljudi"], "ljude", "Object: ljud**e**, like prijatelj**e**.")),
      goal="Talk about people"),
], {
    "title": "More plurals",
    "paragraphs": [
        "Masculine nouns take -i when they do something and -e as the object: prijatelji čekaju, čekam prijatelje.",
        "One syllable? Then -ovi, or -evi after č, ž, š, j: gradovi, ključevi. c turns into č: zec – zečevi.",
        "Without -ov-: psi, dani, zubi, konji, gosti.",
        "k, g, h become c, z, s before -i: otok – otoci. Not before -e: otoke.",
        "Words that lose an a keep losing it: pas – psi, glumac – glumci, sastanak – sastanci.",
        "brat (brother) is special: several are braća. You'll meet them later.",
    ],
    "table": {"head": ["one", "several do it", "I see several"], "rows": [
        ["prozor", "prozori", "prozore"], ["grad", "gradovi", "gradove"], ["ključ", "ključevi", "ključeve"], ["otok", "otoci", "otoke"],
        ["pas", "psi", "pse"], ["mačka", "mačke", "mačke"], ["selo", "sela", "sela"]]},
    "examples": ["Prozori su otvoreni.", "Volim gradove.", "Otoci su lijepi.", "Imam dobre prijatelje."],
}, [
    S("Prozori su otvoreni.", "The windows are open.", "i-e", pick=("Prozori", ["Prozori", "Prozore", "Prozor"]), mean=["The window is open."]),
    S("Studenti su umorni.", "The students are tired.", "i-e", pick=("umorni", ["umorni", "umorne", "umoran"]), mean=["The student is tired."]),
    S("Kolači su slatki.", "The cakes are sweet.", "i-e", pick=("Kolači", ["Kolači", "Kolače", "Kolač"]), mean=["The cake is sweet."]),
    S("Telefoni su skupi.", "Phones are expensive.", "i-e", pick=("skupi", ["skupi", "skupe", "skup"]), mean=["The phone is expensive."]),
    S("Restorani su puni.", "The restaurants are full.", "i-e", pick=("su", ["su", "je", "smo"]), mean=["The restaurant is full."]),
    S("Čekam prijatelje.", "I'm waiting for friends.", "i-e", bite=2, pick=("prijatelje", ["prijatelje", "prijatelji", "prijatelja"]), mean=["I'm waiting for a friend."], wrong=["prijatelji", "Čekaju"]),
    S("Volim koncerte.", "I like concerts.", "i-e", bite=2, pick=("koncerte", ["koncerte", "koncerti", "koncert"]), mean=["I'm at a concert."], wrong=["koncerti", "Voli"]),
    S("Baka peče kolače.", "Grandma is baking cakes.", "i-e", bite=2, pick=("kolače", ["kolače", "kolači", "kolač"]), mean=["Grandma is baking a cake."]),
    S("Ana otvara prozore.", "Ana is opening the windows.", "i-e", bite=2, pick=("prozore", ["prozore", "prozori", "prozor"]), mean=["Ana is opening the window."]),
    S("Goran šalje poklone.", "Goran is sending presents.", "i-e", bite=2, pick=("poklone", ["poklone", "pokloni", "poklon"]), mean=["Goran is sending a present."]),
    # -ovi
    S("Gradovi su veliki.", "The cities are big.", "ovi", pick=("Gradovi", ["Gradovi", "Gradove", "Grad"]), mean=["The city is big."]),
    S("Vlakovi su spori.", "The trains are slow.", "ovi", pick=("spori", ["spori", "spore", "spor"]), mean=["The train is slow."]),
    S("Stolovi su prljavi.", "The tables are dirty.", "ovi", pick=("Stolovi", ["Stolovi", "Stolove", "Stol"]), mean=["The table is dirty."]),
    S("Filmovi su dugi.", "The movies are long.", "ovi", pick=("dugi", ["dugi", "duge", "dug"]), mean=["The movie is long."]),
    S("Brodovi su na moru.", "The ships are at sea.", "ovi", pick=("su", ["su", "je", "smo"]), mean=["The ship is at sea."]),
    S("Gdje su ključevi?", "Where are the keys?", "ovi", bite=2, pick=("ključevi", ["ključevi", "ključeve", "ključ"]), mean=["Where is the key?"]),
    S("Tražim ključeve.", "I'm looking for the keys.", "ovi", bite=2, pick=("ključeve", ["ključeve", "ključevi", "ključ"]), mean=["I'm looking for the key."], wrong=["ključevi", "Traže"]),
    S("Volim gradove.", "I like cities.", "ovi", bite=2, pick=("gradove", ["gradove", "gradovi", "grad"]), mean=["I like this city."], wrong=["gradovi", "Vole"]),
    S("Često gledamo filmove.", "We often watch movies.", "ovi", bite=2, pick=("filmove", ["filmove", "filmovi", "film"]), alt=["Gledamo često filmove."], mean=["We're watching a movie."]),
    S("Vidim brodove.", "I can see ships.", "ovi", bite=2, pick=("brodove", ["brodove", "brodovi", "brod"]), mean=["I can see a ship."], wrong=["brodovi", "Vide"]),
    # change
    S("Otoci su lijepi.", "The islands are beautiful.", "change", pick=("Otoci", ["Otoci", "Otoke", "Otok"]), mean=["The island is beautiful."]),
    S("Volim otoke.", "I like islands.", "change", pick=("otoke", ["otoke", "otoci", "otok"]), mean=["I live on an island."], wrong=["otoci", "Vole"]),
    S("Sastanci su dugi.", "The meetings are long.", "change", pick=("Sastanci", ["Sastanci", "Sastanke", "Sastanak"]), mean=["The meeting is long."]),
    S("Ne volim sastanke.", "I don't like meetings.", "change", pick=("sastanke", ["sastanke", "sastanci", "sastanak"]), mean=["I don't have a meeting."]),
    S("Glumci su umorni.", "The actors are tired.", "change", pick=("Glumci", ["Glumci", "Glumce", "Glumac"]), mean=["The actor is tired."]),
    S("Psi su gladni.", "The dogs are hungry.", "change", bite=2, pick=("Psi", ["Psi", "Pse", "Pas"]), mean=["The dog is hungry."], wrong=["Pse", "gladan"]),
    S("Ana voli pse.", "Ana loves dogs.", "change", bite=2, pick=("pse", ["pse", "psi", "psa"]), mean=["Ana loves her dog."], wrong=["psi"]),
    S("Dani su kratki.", "The days are short.", "change", bite=2, pick=("Dani", ["Dani", "Dane", "Dan"]), mean=["The day is short."], wrong=["dug", "Dan"]),
    S("Bole me zubi.", "My teeth hurt.", "change", bite=2, pick=("zubi", ["zubi", "zube", "zub"]), mean=["My tooth hurts."], alt=["Zubi me bole."]),
    S("Gosti dolaze.", "The guests are coming.", "change", bite=2, pick=("dolaze", ["dolaze", "dolazi", "dolazim"]), mean=["The guest is coming."], wrong=["Gost", "dolazi"]),
    # adjectives
    S("Moji prijatelji su iz Splita.", "My friends are from Split.", "adj-m", pick=("Moji", ["Moji", "Moje", "Moj"]), alt=["Moji su prijatelji iz Splita."], mean=["My friend is from Split."]),
    S("Ovi kolači su dobri.", "These cakes are good.", "adj-m", pick=("Ovi", ["Ovi", "Ove", "Ovaj"]), alt=["Ovi su kolači dobri."], mean=["This cake is good."]),
    S("Čiji su ovi ključevi?", "Whose are these keys?", "adj-m", pick=("Čiji", ["Čiji", "Čije", "Čija"]), mean=["Where are my keys?"]),
    S("Naši susjedi imaju psa.", "Our neighbors have a dog.", "adj-m", pick=("susjedi", ["susjedi", "susjede", "susjed"]), mean=["Our neighbor has a dog."]),
    S("Imam dobre prijatelje.", "I have good friends.", "adj-m", bite=2, pick=("dobre", ["dobre", "dobri", "dobar"]), mean=["I have a good friend."]),
    S("Volim stare filmove.", "I like old movies.", "adj-m", bite=2, pick=("stare", ["stare", "stari", "star"]), mean=["I like that old movie."]),
    S("Tražim svoje ključeve.", "I'm looking for my keys.", "adj-m", bite=2, pick=("svoje", ["svoje", "svoji", "svoj"]), alt=["Tražim moje ključeve.", "Tražim ključeve."], mean=["I'm looking for my key."]),
    S("Vidiš li one brodove?", "Can you see those ships over there? (to a friend)", "adj-m", bite=2, pick=("one", ["one", "oni", "onaj"]), alt=["Vidiš li te brodove?"], mean=["Can you see that ship over there? (to a friend)"]),
    # people
    S("Ljudi čekaju autobus.", "People are waiting for the bus.", "people", pick=("čekaju", ["čekaju", "čeka", "čekam"]), mean=["The man is waiting for the bus."]),
    S("Taj čovjek je moj susjed.", "That man is my neighbor.", "people", pick=("čovjek", ["čovjek", "čovjeka", "ljudi"]), alt=["Taj je čovjek moj susjed."], mean=["Those people are my neighbors."]),
    S("Vidim ljude na trgu.", "I can see people in the square.", "people", pick=("ljude", ["ljude", "ljudi", "čovjek"]), mean=["I can see a man in the square.", "I can see people on the beach."]),
    S("Ne poznajem te ljude.", "I don't know those people.", "people", pick=("ljude", ["ljude", "ljudi", "čovjek"]), alt=["Te ljude ne poznajem."], mean=["Those people don't know me."], sense={"te": "te²"}),
    S("Ti ljudi su umorni.", "Those people are tired.", "people", pick=("umorni", ["umorni", "umorne", "umoran"]), alt=["Ti su ljudi umorni."], mean=["That man is tired."], sense={"ti": "ti³"}),
    # Practice
    X("Psi su spavali na plaži.", "The dogs were sleeping on the beach.", "change", bite=2, pick=("spavali", ["spavali", "spavale"]), mean=["The dogs are sleeping on the beach.", "The cats were sleeping on the beach."]),
    X("Vaši gosti su gladni.", "Your guests are hungry. (polite)", "adj-m", pick=("Vaši", ["Vaši", "Vaše"]), alt=["Vaši su gosti gladni."], mean=["Your guest is hungry. (polite)"]),
    X("Jesu li autobusi puni?", "Are the buses full?", "i-e", pick=("autobusi", ["autobusi", "autobuse"]), mean=["Is the bus full?"]),
    X("Nemam nove filmove.", "I don't have any new movies.", "adj-m", bite=2, pick=("nove", ["nove", "novi"]), mean=["I don't have the new movie."]),
    X("Galebovi jedu našu ribu!", "The seagulls are eating our fish!", "ovi", pick=("Galebovi", ["Galebovi", "Galebove"]), mean=["The seagull is eating our fish!"]),
    X("Gosti dolaze iz Njemačke.", "The guests are coming from Germany.", "change", bite=2, pick=("Gosti", ["Gosti", "Goste"]), mean=["The guests are going to Germany."]),
    X("Poznaješ li moje susjede?", "Do you know my neighbors? (to a friend)", "adj-m", bite=2, pick=("susjede", ["susjede", "susjedi"]), mean=["Do my neighbors know you? (to a friend)"]),
    X("Ljudi vole mog psa.", "People love my dog.", "people", pick=("Ljudi", ["Ljudi", "Ljude"]), mean=["My dog loves people."]),
    # Two sentences in one
    J("Ljudi čekaju autobus, ali autobus ne dolazi.", "People are waiting for the bus, but the bus isn't coming.", "people", "Ljudi čekaju autobus.", "Autobus ne dolazi.", pick=("čekaju", ["čekaju", "čeka", "čekam"]), alt=["Ljudi čekaju autobus, ali on ne dolazi."], mean=["People are waiting for the bus, and the bus is coming."],
      form="ljudi are several people, so the verb is a they-form: **čekaju**."),
    J("Baka peče kolače jer gosti dolaze.", "Grandma is baking cakes because guests are coming.", "change i-e", "Baka peče kolače.", "Gosti dolaze.", pick=("kolače", ["kolače", "kolači", "kolač"]), mean=["Grandma is baking cakes, but no guests are coming."],
      form="The cakes are the object, so several of them end in **-e**: kolače. *kolači* is the nominative."),
    J("Otoci su lijepi, ali restorani su preskupi.", "The islands are beautiful, but the restaurants are too expensive.", "adj-m change", "Otoci su lijepi.", "Restorani su preskupi.", pick=("preskupi", ["preskupi", "preskup", "preskupe"]), mean=["The islands are beautiful, and the restaurants are cheap."],
      form="restorani are several, and masculine, so the adjective ends in **-i** as well: preskupi."),
], Story("Gosti dolaze", "Guests are coming",
    L("baka", "Danas dolaze gosti! Kolači su već na stolu.", "Guests are coming today! The cakes are already on the table."),
    L("luka", "Tko dolazi, baka?", "Who's coming, Grandma?"),
    L("baka", "Moji susjedi. Imaju velike pse!", "My neighbors. They have big dogs!",
      ask=("Who is coming to visit?", ["the neighbors and their dogs", "one neighbor with a cat"], "the neighbors and their dogs", "**Moji susjedi**, with velik**e** ps**e**.")),
    L("ivan", "Fleka ne voli velike pse.", "Fleka doesn't like big dogs."),
    L("ana", "Gosti su ovdje! A gdje su kolači?", "The guests are here! And where are the cakes?",
      ask=("What has disappeared?", ["the cakes", "the keys"], "the cakes", "Gdje su kolač**i**?")),
    L("ivan", "Fleka i psi su u kuhinji. Jedu kolače!", "Fleka and the dogs are in the kitchen. They're eating the cakes!"),
    L(None, "Fleka sada ima nove prijatelje.", "Fleka now has new friends."),
))

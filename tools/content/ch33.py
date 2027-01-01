"""EC 33: school yard, night train, fish soup: nouns as adjectives; a wine glass and a bunk bed."""
from fleka import (BITE, LEX, L, M, P, Q, S, Story, T, X, adj, adjectives_get_plural, chapter, decoys, kinds, means, noun_a, noun_thing,
                   nouns_get_plural, senses, show)

for word in ("školski", "gradski", "morski", "splitski", "zagrebački", "kišni", "noćni", "voćni", "ljubavni", "glavni", "mliječni", "ručni",
             "dječji", "mačji", "riblji"):
    adj(word)
adjectives_get_plural()
for lemma, g, dl in [("dvorište", "dvorišta", "dvorištu"), ("krevet", "kreveta", "krevetu")]:
    noun_thing(lemma, g, dl)
for lemma, a, g, dl in [("čokolada", "čokoladu", "čokolade", "čokoladi"), ("hrana", "hranu", "hrane", "hrani"), ("četka", "četku", "četke", "četki"),
                        ("četkica", "četkicu", "četkice", "četkici"),                        ("pasta", "pastu", "paste", "pasti"), ("struja", "struju", "struje", "struji"), ("igračka", "igračku", "igračke", "igrački"),
                        ("baterija", "bateriju", "baterije", "bateriji")]:
    noun_a(lemma, a, g, dl)
nouns_get_plural(["četka", "igračka", "baterija", "čokolada", "dvorište"])
means("""
školski: school
gradski: city
morski: sea
splitski: from Split, in Split
zagrebački: from Zagreb, in Zagreb
kišni: rainy
noćni: night
voćni: fruit
ljubavni: love, romantic
glavni: main
mliječni: milk
ručni: hand
dječji: children's
mačji: cat
riblji: fish
dvorište: yard
čokolada: chocolate
hrana: food
četka: brush
četkica: little brush
pasta: paste
krevet: bed
struja: electricity
igračka: toy
baterija: battery
""")
senses("""
nema²: there's no, isn't here
""")
show("""
školski: školski (-ska, -sko)
kišni: kišni (-na, -no)
riblji: riblji (-lja, -lje)
""")
decoys("""
školski: gradski
školsku: gradsku
noćni: kišni
voćnu: mliječnu
riblju: voćnu
mačju: riblju
čašu: šalicu
""")
NEMA = {"nema": "nema²"}

kinds("""
fish soup | fruit salad
a wine glass | a beer glass
the school bus | the night train
""")

CH = chapter(33, [
    P("ski", "School bus: školski autobus", "A noun can't describe another noun until it turns into an adjective, often with -ski: škola – školski autobus.",
      T("*A school bus* is two nouns side by side. Croatian won't have that. The first one becomes an adjective, often with **-ski**:",
        table=[["škola", "škol**ski** autobus", "a school bus"], ["grad", "grad**ski** park", "a city park"], ["more", "mor**ska** riba", "sea fish"]],
        de="German glues them together: **Schulbus**, **Stadtpark**. Think of *städtisch* instead.",
        q=Q("*a school bag*", ["školska torba", "škola torba"], "školska torba", "škola turns into an adjective, and torba is feminine: škol**ska**."),
        more=[
            M("What these adjectives are", "They don't say what something is like, but what it belongs to. That's why you can't compare them: a yard can't be *more school*. In English, you see them in *person – personal* or *atom – atomic*. In Croatian, nearly every noun has one."),
            M("An old relative", "Croatian **-ski**, German **-isch**, English **-ish** and Danish **-sk** are the same ending: *hrvatski, kroatisch, English, dansk*."),
            M("New words", "Fresh words mostly take -ski as well: *laser – laserski*, *internet – internetski*."),
            M("Words you'll see everywhere", table=[["muški", "men's, on doors"], ["ženski", "women's, on doors"], ["ljudski", "human"], ["seoski", "village, rural (selo)"], ["obiteljski", "family (obitelj)"]]),
            M("Work backwards", "When you meet a new adjective, take off **-ski** or **-ni** and look for the noun: *školski* leads to *škola*, *ljubavni* (romantic) to *ljubav*. That way, one word gives you two."),
        ]),
      T("It changes like any adjective. A yard is **dvorište**: školsk**o** dvorište, but u školsk**om** dvorišt**u**.",
        q=Q("*in the city park* u ___ parku", ["gradskom", "gradski"], "gradskom", "Where? As in u star**om** hotelu."),
        more=[
            M("It's always before the noun", "And it always has its **-i** in the masculine: *školsk**i** autobus*, never *školsk*. You also can't put it after je: *Autobus je školski* only works to correct someone."),
            M("In the plural too", "*školsk**e** torbe*, school bags, *gradsk**i** parkovi*, city parks. They follow the same endings as *nov* and *velik*. The only thing you can't do is put *very* in front."),
        ]),
      BITE,
      T("Towns do it too, and then they lose their capital letter:",
        table=[["Split", "**s**plit**ska** plaža", "a beach in Split"], ["Zadar", "**z**adar**ski** restoran", "a restaurant in Zadar"], ["Zagreb", "**z**agreb**ačke** ulice", "the streets of Zagreb"]],
        q=Q("*a hotel in Split*", ["splitski hotel", "Splitski hotel"], "splitski hotel", "Adjectives are written small, wherever they come from. It's the same with *hrvatski*."),
        more=[
            M("Some towns and regions change more", table=[["Zagreb", "zagrebački"], ["Dalmacija", "dalmatinski"], ["Istra", "istarski"], ["Pariz", "pariški"], ["Vis", "viški"], ["Beč (Vienna)", "bečki"]]),
            M("On the menu", "*bečki odrezak* is Wiener schnitzel, and *zagrebački odrezak* has ham and cheese inside. The noun is often dropped: *Jedan zagrebački, molim!*"),
        ]),
      goal="Catch the school bus"),
    P("ni", "Night train: noćni vlak", "Other nouns take -ni: noć – noćni vlak, kiša – kišni dan. k turns into č: mlijeko – mliječna čokolada.",
      T("Many other nouns take **-ni**. No rule tells you which, so learn them in pairs:",
        table=[["noć", "noć**ni** vlak", "a night train"], ["kiša", "kiš**ni** dan", "a rainy day"], ["voće", "voć**na** salata", "a fruit salad"], ["ljubav", "ljubav**ni** film", "a romantic movie"]],
        q=Q("*a love letter* ___ pismo", ["ljubavno", "ljubav"], "ljubavno", "pismo is neuter: ljubav**no**."),
        more=[
            M("The seasons can't agree", "Two take -ski and two take -ni, which shows how little a rule would help:",
              table=[["zima – zim**ski**", "winter"], ["jesen – jesen**ski**", "autumn"], ["ljeto – ljet**ni**", "summer"], ["proljeće – proljet**ni**", "spring"]]),
            M("Times of day", "These are a little irregular but very useful: *jutro – jutarnji*, *večer – večernji*, *dan – dnevni*, *mjesec – mjesečni*, *godina – godišnji*. A daily paper is *dnevne novine*."),
            M("Useful pairs", table=[["rad", "radni dan", "a working day"], ["rad", "radno vrijeme", "opening hours"], ["vrt", "vrtni stol", "a garden table"], ["zid", "zidni sat", "a wall clock"], ["osoba", "osobni auto", "a car, *personal car*"], ["posao", "poslovni put", "a business trip"]]),
        ]),
      BITE,
      T("Before -ni, **k** turns into **č**, so listen for the noun inside:",
        table=[["mlije**k**o", "mlije**č**na čokolada", "milk chocolate"], ["ru**k**a", "ru**č**na torba", "a handbag"]],
        q=Q("*riječna riba* is a kind of fish. Where does it live?", ["in a river", "in the sea"], "in a river", "Rije**k**a, the city, is also the word for river: rije**č**na. From the sea, it's morska riba."),
        more=[
            M("The softening again", table=[["k → **č**", "ruka – ručni", "hand"], ["g → **ž**", "noga – nožni", "foot"], ["h → **š**", "trbuh – trbušni", "belly"], ["c → **č**", "ulica – ulični", "street"]]),
            M("Two different changes", "Before the i of a case ending, k became **c**: *u Rijeci*. Before these adjective endings, it becomes **č**: *riječni*. Two sound changes from different centuries."),
            M("The compass", "North, south, east and west become adjectives in the same way: *sjever**ni***, *ju**ž**ni*, *isto**č**ni*, *zapad**ni***. *Južna Dalmacija* is southern Dalmatia, and *istočna Hrvatska* eastern Croatia. In *južni*, the g of *jug* has turned into ž."),
        ]),
      T("**glava** is a head, and **glavni** is *main*: glavni trg, the main square. And **glavni grad** is the *main city*.",
        q=Q("*Berlin je glavni grad Njemačke.* What is Berlin?", ["the capital", "the oldest city"], "the capital", "The main city of a country is its capital."),
        more=[
            M("Words that stand alone", "Some pairs are so common that the noun disappears. The adjective keeps its gender:",
              table=[["osobna (iskaznica)", "ID card"], ["godišnji (odmor)", "annual leave"], ["glavni (kolodvor)", "the main station"]]),
            M("On your holidays", "So *Ivan je na godišnj**em*** is *Ivan is on leave*, and *Idem na godišnj**i***, I'm going on leave. Ending like an adjective, meaning like a noun."),
        ]),
      goal="Take the night train"),
    P("ji", "Fish soup: riblja juha", "Animals and children take -ji: riba – riblja juha, mačka – mačja hrana, dijete – dječja soba.",
      T("For animals and children it's **-ji**. The end of the noun gets softer before it, so these are best learned whole:",
        table=[["riba", "ribl**ja** juha", "fish soup"], ["mačka", "mač**ja** hrana", "cat food"], ["dijete", "dječ**ja** soba", "a children's room"]],
        q=Q("*Riblji restoran*: what's on the menu?", ["fish", "bread"], "fish", "riblji comes from riba."),
        more=[
            M("This cat's or any cat's", "**mačkin** is what belongs to one certain cat: *mačkin rep*, the cat's tail. **mačji** is about cats in general: *mačja hrana*. The same goes for *majčin* and *majčinski*, mother's and motherly."),
            M("In the restaurant", "Meat gets its adjective from the animal, too: *pileća juha* (chicken soup), *goveđa juha* (beef soup), *janjeće meso* (lamb)."),
            M("More animals", table=[["ptica – ptičji", "bird"], ["zec – zečji", "rabbit"], ["miš – mišji", "mouse"], ["pas – pseći", "dog, an odd one"], ["konj – konjski", "horse, with -ski"]]),
        ]),
      T("They end in a soft sound, so neuter is **-e**, and DL is **-em**: u riblj**em** restoranu.",
        q=Q("*in the child's bed* u ___ krevetu", ["dječjem", "dječjom"], "dječjem", "Soft sound, so -em, as in na svjež**em** zraku."),
        more=[
            M("A useful sign", "**dječje igralište** is a playground. *igralište* alone may be any field for sports. In Serbia and Bosnia, it's spelled *dječiji* or *dečiji*."),
        ]),
      goal="Order fish soup"),
    P("za-use", "A wine glass: čaša za vino", "What something is for takes za and the accusative: čaša za vino is a wine glass, čaša vina a glass of wine.",
      T("Not everything needs an adjective. For what a thing is *for*, say **za** and the accusative:",
        table=[["čaš**a** vin**a**", "a glass of wine"], ["čaša **za vino**", "a wine glass"], ["šalica **za kavu**", "a coffee cup"]],
        q=Q("You're washing up. Gdje su čaše ___?", ["za vino", "vina"], "za vino", "They're empty: glasses *for* wine.", en="Where are the wine glasses?"),
        more=[
            M("Full or empty?", "**čaša vina** has wine in it, **čaša za vino** may be in the cupboard. German separates them just as neatly: *ein Glas Wein* and *ein Weinglas*."),
            M("Things for an activity", "For *reading glasses*, there's no adjective at all: *naočale **za čitanje***."),
        ]),
      BITE,
      T("You'll need it in the bathroom, and at the seaside:",
        table=[["četka **za kosu**", "a hairbrush", "a brush for hair"], ["četkica **za zube**", "a toothbrush", "a little brush for teeth"],
               ["pasta **za zube**", "toothpaste", "paste for teeth"], ["plaža **za pse**", "a dog beach", "a beach for dogs"]],
        q=Q("*We need toothpaste.* Trebamo pastu za ___.", ["zube", "zubi"], "zube", "za takes the accusative, and there are several: zub**e**."),
        more=[
            M("Sometimes there are two ways", "*pasta za zube* and *zubna pasta* are both toothpaste. In speech, the version with za is more common. For a towel, only *ručnik za ruke* works, though *ručni* exists: it's in *ručna kočnica*, the handbrake."),
            M("What about the plane to Split?", "A vehicle *to* a place uses za as well: *avion **za** Split*, as in chapter 9. But a trip takes u or na: *put **u** Japan*, a trip to Japan."),
            M("Around the house", table=[["krema **za ruke**", "hand cream"], ["krema **za sunčanje**", "sunscreen"], ["šampon **za kosu**", "shampoo"], ["stol **za ping-pong**", "a table-tennis table"], ["kutija **za kruh**", "a bread box"]]),
            M("Accusative, always", "za looks at the purpose, so it takes the accusative: *za kos**u***, *za rib**u***. With several things, it's their plural: *za cipel**e***, for shoes."),
        ]),
      goal="Lay the table"),
    P("na-type", "A bunk bed: krevet na kat", "How something works or is built takes na and the accusative: krevet na kat (a bunk bed), auto na struju (an electric car).",
      T("What makes it run, or what's special about how it's built? That takes **na** and the accusative:",
        table=[["auto **na struju**", "an electric car", "struja: electricity"], ["igračka **na baterije**", "a battery toy", "baterija: battery"], ["krevet **na kat**", "a bunk bed", "a bed with an upstairs"]],
        q=Q("*Ovaj vlak ide na struju.* What does it need?", ["electricity", "wood"], "electricity", "na struj**u**: it runs on electricity."),
        more=[
            M("Croatian is more exact", "A *wood stove* could be made of wood in English. In Croatian, you can't go wrong: *peć **na drva*** burns wood, *peć **od drva*** wouldn't last long."),
            M("Fixed phrases with na", table=[["na primjer, npr.", "for example, e.g."], ["na vrijeme", "on time"], ["na sreću", "luckily"], ["na žalost", "unfortunately"]]),
            M("Always the accusative", "It's *na struj**u***, though nothing is moving. This na is about the way something works, not about a place."),
            M("In the shop and at the doctor's", table=[["na rate", "in instalments"], ["na recept", "on prescription"], ["na komade", "by the piece"], ["lampa na baterije", "a battery lamp"]]),
        ]),
      T("Compare the three little words: **od** is what it's made of, **za** what it's for, **na** how it works.",
        q=Q("*a wooden toy* igračka ___", ["od drva", "na drva"], "od drva", "Made of wood: od. *na drva* would mean that you put wood in to make it go."),
        more=[
            M("All the ways to join two nouns", table=[["školsko dvorište", "a kind of yard", "adjective"], ["ključ auta", "belongs to it", "genitive"], ["sok od jabuke", "made of it", "od + genitive"], ["četka za kosu", "meant for it", "za + accusative"], ["auto na struju", "runs on it", "na + accusative"]]),
            M("They stick together", "Each of these counts as one piece, so *su* or *je* comes after the whole thing: *Naočale za čitanje **su** na stolu.*"),
        ]),
      goal="Buy a bunk bed"),
], {
    "title": "Nouns that describe nouns",
    "paragraphs": [
        "Two nouns side by side don't work. The first becomes an adjective: školski autobus, noćni vlak, riblja juha.",
        "-ski: školski, gradski, morski, and towns: splitski, zagrebački. -ni: noćni, kišni, voćni, ljubavni. -ji: animals and children.",
        "Common ones with their own meaning: glavni (main), osobna iskaznica (ID card, often just osobna).",
        "What it's for: čaša za vino. What it's made of: stol od drva. How it works: auto na struju. What's in it: čaša vina.",
        "The holiday you take from work is godišnji odmor, the yearly rest. People just say: Na godišnjem sam.",
    ],
    "table": {"head": ["noun", "adjective", ""], "rows": [
        ["škola", "školsko dvorište", "a school yard"], ["noć", "noćni vlak", "a night train"], ["mlijeko", "mliječna čokolada", "milk chocolate"],
        ["riba", "riblja juha", "fish soup"], ["dijete", "dječja soba", "a children's room"]]},
    "examples": ["Čekam školski autobus.", "Čekamo noćni vlak.", "Volim riblju juhu.", "Trebam čašu za vino."],
}, [
    S("Čekam školski autobus.", "I'm waiting for the school bus.", "ski", pick=("školski", ["školski", "školska", "škola"]), mean=["I'm waiting at school."]),
    S("Ana traži školsku torbu.", "Ana is looking for her school bag.", "ski", pick=("školsku", ["školsku", "školska", "školu"]), alt=["Ana traži svoju školsku torbu."], mean=["Ana is going to school with her bag."]),
    S("Gradski park je velik.", "The city park is big.", "ski", pick=("Gradski", ["Gradski", "Gradska", "Grad"]), alt=["Gradski je park velik."], mean=["The park is in a big city."]),
    S("Volim morsku ribu.", "I like sea fish.", "ski", pick=("morsku", ["morsku", "morska", "more"]), mean=["I like fish and the sea."]),
    S("Luka je u školskom dvorištu.", "Luka is in the school yard.", "ski", pick=("školskom", ["školskom", "školski", "školskoj"]), alt=["U školskom dvorištu je Luka."], mean=["Luka is in school."]),
    S("Sjedimo u gradskom parku.", "We're sitting in the city park.", "ski", pick=("gradskom", ["gradskom", "gradski", "gradskog"]), alt=["U gradskom parku sjedimo."], mean=["We're going to the city park."]),
    S("Volim splitske plaže.", "I love the beaches in Split.", "ski", bite=2, pick=("splitske", ["splitske", "splitska", "splitski"]), alt=["Volim plaže u Splitu."], mean=["I'm on the beach in Split."]),
    S("Zagrebačke ulice su duge.", "The streets of Zagreb are long.", "ski", bite=2, pick=("Zagrebačke", ["Zagrebačke", "Zagrebačka", "Zagrebački"]), alt=["Zagrebačke su ulice duge.", "Ulice u Zagrebu su duge.", "Ulice Zagreba su duge."], mean=["The streets of Split are long."]),
    S("Goran radi u splitskom hotelu.", "Goran works in a hotel in Split.", "ski", bite=2, pick=("splitskom", ["splitskom", "splitski", "splitskog"]), alt=["Goran radi u hotelu u Splitu."], mean=["Goran is looking for a hotel in Split."]),
    S("Volim zagrebačke parkove.", "I love the parks in Zagreb.", "ski", bite=2, pick=("zagrebačke", ["zagrebačke", "zagrebački", "Zagreb"]), alt=["Volim parkove u Zagrebu."], mean=["I'm in a park in Zagreb."]),
    # -ni
    S("Čekamo noćni vlak.", "We're waiting for the night train.", "ni", pick=("noćni", ["noćni", "noćna", "noć"]), mean=["We've been waiting for a train all night."]),
    S("Danas je kišni dan.", "Today is a rainy day.", "ni", pick=("kišni", ["kišni", "kišna", "kiša"]), alt=["Danas je kišovit dan."], mean=["Today is a sunny day."]),
    S("Jedemo voćnu salatu.", "We're eating a fruit salad.", "ni", pick=("voćnu", ["voćnu", "voćna", "voće"]), mean=["We're eating fruit and salad."]),
    S("Volim ljubavne filmove.", "I like romantic movies.", "ni", pick=("ljubavne", ["ljubavne", "ljubavni", "ljubav"]), alt=["Volim romantične filmove."], mean=("I like old movies.", "I like new movies.")),
    S("Ivan piše ljubavno pismo.", "Ivan is writing a love letter.", "ni", pick=("ljubavno", ["ljubavno", "ljubavni", "ljubav"]), mean=["Ivan is reading a love letter.", "Ivan is writing a love song."]),
    S("Zagreb je glavni grad Hrvatske.", "Zagreb is the capital of Croatia.", "ni", bite=2, pick=("glavni", ["glavni", "glavna", "glavno"]), alt=["Glavni grad Hrvatske je Zagreb."], mean=["Zagreb is an old city in Croatia."]),
    S("Čekam te na glavnom trgu.", "I'm waiting for you in the main square. (to a friend)", "ni", bite=2, pick=("glavnom", ["glavnom", "glavni", "glavnoj"]), alt=["Na glavnom trgu te čekam."], mean=["You're waiting for me in the main square. (to a friend)", "I'm waiting for you in the city park. (to a friend)"]),
    S("Volim mliječnu čokoladu.", "I love milk chocolate.", "ni", bite=2, pick=("mliječnu", ["mliječnu", "mliječna", "mlijeko"]), mean=["I love milk and chocolate.", "I love dark chocolate."]),
    S("Anina ručna torba je crna.", "Ana's handbag is black.", "ni", bite=2, pick=("ručna", ["ručna", "ručni", "ruka"]), alt=["Anina je ručna torba crna."], mean=["Ana has a black bag in her hand."]),
    # -ji
    S("Volim riblju juhu.", "I love fish soup.", "ji", pick=("riblju", ["riblju", "riblja", "ribu"]), mean=["I love fish and soup."]),
    S("Riblja juha je odlična.", "The fish soup is excellent.", "ji", pick=("Riblja", ["Riblja", "Riblji", "Riba"]), alt=["Riblja je juha odlična."], mean=["The fish is excellent."]),
    S("Fleka jede mačju hranu.", "Fleka is eating cat food.", "ji", pick=("mačju", ["mačju", "mačja", "mačku"]), mean=["The cat is eating Fleka's food."]),
    S("Dječja soba je mala.", "The children's room is small.", "ji", pick=("Dječja", ["Dječja", "Dječji", "Dijete"]), alt=["Dječja je soba mala."], mean=["The child is small."]),
    S("Luka spava u dječjoj sobi.", "Luka is sleeping in the children's room.", "ji", pick=("dječjoj", ["dječjoj", "dječja", "dječju"]), alt=["U dječjoj sobi spava Luka."], mean=["The child is sleeping in Luka's room."]),
    S("Jedemo u ribljem restoranu.", "We're eating in a fish restaurant.", "ji", pick=("ribljem", ["ribljem", "riblji", "ribljom"]), alt=["U ribljem restoranu jedemo."], mean=["We're eating fish at home."],
      why="Being there is DL. riblji ends in a soft sound, so it's **-em**, not -om: u **ribljem** restoranu."),
    S("Trebam dječje cipele.", "I need children's shoes.", "ji", pick=("dječje", ["dječje", "dječja", "dijete"]), alt=["Trebaju mi dječje cipele."], mean=("The child needs shoes.", "The child needs trousers.")),
    # za
    S("Trebam čašu za vino.", "I need a wine glass.", "za-use", pick=("vino", ["vino", "vina", "vinu"]), alt=["Treba mi čaša za vino."], mean=["I need a glass of wine."]),
    S("Gdje su čaše za pivo?", "Where are the beer glasses?", "za-use", pick=("pivo", ["pivo", "piva", "pivu"]), mean=["Where's my glass of beer?"]),
    S("Ovo je šalica za kavu.", "This is a coffee cup.", "za-use", pick=("kavu", ["kavu", "kave", "kava"]), mean=["This is a cup of coffee."]),
    S("Baka ima staru šalicu za čaj.", "Grandma has an old teacup.", "za-use", pick=("za", ["za", "od", "na"]), mean=["Grandma is drinking a cup of tea."]),
    S("Imate li čaše za vodu?", "Do you have water glasses? (polite)", "za-use", pick=("vodu", ["vodu", "vode", "voda"]), mean=["Do you have a glass of water? (polite)"]),
    S("Gdje je moja četka za kosu?", "Where's my hairbrush?", "za-use", bite=2, pick=("kosu", ["kosu", "kosa", "kose"]), mean=("Where's my toothbrush?", "Is this my toothbrush?")),
    S("Trebamo pastu za zube.", "We need toothpaste.", "za-use", bite=2, pick=("zube", ["zube", "zubi", "zuba"]), alt=["Trebamo zubnu pastu.", "Treba nam zubna pasta.", "Treba nam pasta za zube."], mean=("We need a toothbrush.", "We have a toothbrush.")),
    S("Ovo je četkica za zube.", "This is a toothbrush.", "za-use", bite=2, pick=("za", ["za", "od", "na"]), alt=["Ovo je četka za zube."], mean=("This is a hairbrush.", "This isn't a hairbrush.")),
    S("Ovo je plaža za pse.", "This is a dog beach.", "za-use", bite=2, pick=("pse", ["pse", "psi", "psa"]), mean=["This dog is on the beach.", "This is a beach for children."]),
    # na
    S("Luka ima krevet na kat.", "Luka has a bunk bed.", "na-type", pick=("kat", ["kat", "katu", "kata"]), mean=["Luka's bed is on the first floor.", "Luka wants a bunk bed."]),
    S("Goran vozi auto na struju.", "Goran drives an electric car.", "na-type", pick=("struju", ["struju", "struja", "struji"]), alt=["Goran vozi električni auto."], mean=["Goran is washing his new car.", "Goran wants an electric car."]),
    S("Ova igračka radi na baterije.", "This toy runs on batteries.", "na-type", pick=("na", ["na", "od", "u"]), alt=["Ova igračka radi na bateriju."], mean=("There are batteries on this toy.", "There's a battery in this toy.")),
    S("Autobus ide na struju.", "The bus runs on electricity.", "na-type", pick=("struju", ["struju", "struja", "struji"]), alt=["Autobus radi na struju.", "Autobus vozi na struju."], mean=("The bus is going to the city.", "The train is going to the city.")),
    S("Želim krevet na kat!", "I want a bunk bed!", "na-type", pick=("krevet", ["krevet", "krevetu", "kreveta"]), mean=["I want a bed upstairs!", "I have a bunk bed!"]),
    S("Imate li auto na struju?", "Do you have an electric car? (polite)", "na-type", pick=("struju", ["struju", "struja", "struje"]), alt=["Imate li električni auto?"], mean=("Do you have electricity in the car? (polite)", "Do you have electricity at home? (polite)")),
    # Practice
    X("Sviđa mi se školsko dvorište.", "I like the school yard.", "ski", pick=("školsko", ["školsko", "školski"]), alt=["Školsko dvorište mi se sviđa.", "Školsko mi se dvorište sviđa."], mean=["I like it at school."]),
    X("Jesi li vidio moju školsku torbu?", "Have you seen my school bag? (to a man)", "ski", pick=("školsku", ["školsku", "školska"]), mean=["Have you seen my school? (to a man)", "Do you have my school bag? (to a man)"]),
    X("Riblji restoran je na glavnom trgu.", "The fish restaurant is in the main square.", "ji ni", pick=("glavnom", ["glavnom", "glavni"]), alt=["Riblji je restoran na glavnom trgu.", "Na glavnom trgu je riblji restoran."], mean=("The main restaurant is by the sea.", "The main hotel is by the sea.")),
    X("Noćni autobus je prazan.", "The night bus is empty.", "ni", pick=("Noćni", ["Noćni", "Noćna"]), alt=["Noćni je autobus prazan."], mean=["The bus is empty tonight."]),
    X("Nema paste za zube.", "There's no toothpaste.", "za-use", bite=2, pick=("paste", ["paste", "pasta"]), alt=["Nema zubne paste.", "Nemamo pastu za zube."], mean=["Where's the toothpaste?", "There's no toothbrush."], sense=NEMA),
    X("Ivana ima novu ljubavnu pjesmu.", "Ivana has a new love song.", "ni", pick=("ljubavnu", ["ljubavnu", "ljubavna"]), mean=["Ivana has a new love."]),
    X("Fleka voli moj krevet na kat.", "Fleka loves my bunk bed.", "na-type", pick=("moj", ["moj", "mog"]), mean=("Fleka is sleeping under my bed.", "Fleka is sleeping in my bed.")),
    X("Baka kuha juhu od morske ribe.", "Grandma is making soup from sea fish.", "ski", pick=("morske", ["morske", "morska"]), mean=["Grandma is cooking fish and soup."]),
], Story("Mačja hrana", "Cat food",
    L("baka", "Danas kuham riblju juhu.", "Today I'm making fish soup."),
    L("ivan", "Odlično! Gdje su čaše za vino?", "Excellent! Where are the wine glasses?",
      ask=("What is Ivan looking for?", ["glasses", "wine"], "glasses", "čaše **za vino**: glasses for wine.")),
    L("baka", "Na stolu. A gdje je moja morska riba?", "On the table. And where's my sea fish?"),
    L("ivan", "Možda je u školskom dvorištu.", "Maybe it's in the school yard."),
    L("baka", "Riba? U školskom dvorištu?", "The fish? In the school yard?"),
    L("ivan", "Tamo je Fleka. On jako voli ribu.", "That's where Fleka is. He really likes fish.",
      ask=("Who may have the fish?", ["Fleka", "the cat"], "Fleka", "Tamo je Fleka: Fleka is there, and he loves fish.")),
    L("baka", "Fleka ima svoju hranu! Mačju hranu!", "Fleka has his own food! Cat food!"),
    L("ivan", "Baka, Fleka je pas.", "Grandma, Fleka is a dog."),
    L(None, "Večeras baka i Ivan jedu voćnu salatu.", "Tonight, Grandma and Ivan are eating fruit salad."),
))

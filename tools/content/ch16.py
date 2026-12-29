"""EC 16: to whom (-u and -i without a preposition), verbs that take it, hvala na, going to people and home."""
from fleka import (J, LEX, BITE, L, M, P, Q, S, Story, T, X, adj, chapter, decoys, means, noun_a, noun_alive, noun_thing, show, verbs)

for lemma, g, dl in [("kolač", "kolača", "kolaču"), ("poklon", "poklona", "poklonu")]:
    noun_thing(lemma, g, dl)
LEX["pomoć"] = [["pomoć", "N/A sg"], ["pomoći", "DL sg"]]
LEX["dijete"] = [["dijete", "N/A sg"], ["djeteta", "G sg"], ["djetetu", "DL sg"]]
noun_a("poruka", "poruku", "poruke", "poruci")
noun_alive("zubar", "zubara", "zubaru")
verbs("""
davati daje
slati šalje
pomagati pomaže
pripadati
smijati smije
""")
adj("sličan", "sličn")
means("""
davati: to give
slati: to send
poruka: message
kolač: cake
poklon: present
pomagati: to help
pripadati: to belong to
smijati: to laugh
pomoć: help
zubar: dentist
doma: home, at home
sličan: similar, like
dijete: child
kome: to whom
""")
show("""
smijati: smijati se (smije se)
dijete: dijete (djeteta)
sličan: sličan (slična)
""")
decoys("""
daje: ima
pomaže: čeka
kavi > poruci
poruci > kavi
pomoći > ručku
ručku > pomoći
doma > kući
baki > mami
mami > baki
bratu > sestri
sestri > bratu
pripada > voli
""")

CH = chapter(16, [
    P("whom", "Giving to someone: -u and -i", "Whoever gets something stands in DL, without u or na: Ana daje psu ribu. Names and family words keep their k: baka → baki.",
      T("**davati (daje)** is to give. Whoever **gets** something stands in **DL**, the case from *u Zagrebu*. English says *to* the dog. Croatian has no word for it, the ending **-u** does the job:",
        table=[["Ana daje ps**u** ribu.", "**The dog** gets it."], ["Ana daje Ivan**u** ribu.", "**Ivan** gets it."]],
        de="Sie gibt **dem** Hund einen Fisch: the German dative.",
        q=Q("*brat* is a brother. Ivan piše ___.", ["bratu", "brata"], "bratu", "The letter goes *to* his brother, so he stands in DL: brat**u**.",
            en="Ivan is writing to his brother."),
        more=[
            M("The order can change, the case can't", "Usually, the person comes before the thing. If you turn it around, the endings still say who gets what:",
              table=[["Ana piše Ivanu pismo.", "Ana is writing Ivan a letter."], ["Ana piše pismo Ivanu.", "Ana is writing a letter to Ivan."]]),
            M("Verbs with a receiver", table=[["davati (daje)", "to give"], ["pokazivati (pokazuje)", "to show"], ["slati (šalje)", "to send"], ["prodavati (prodaje)", "to sell"], ["nuditi", "to offer"], ["poklanjati", "to give as a present"]]),
            M("A quick test", "If English can say it without *to*, as in *I'm sending **Ivan** a card*, the first one is DL and the second one accusative. It works in German as well: *wem?* before *was?*"),
            M("Two objects, two jobs", table=[["Tko?", "Ana", "nominative", "who gives"], ["Što?", "ribu", "accusative", "what's given"], ["Kome?", "psu", "DL", "who gets it"]]),
        ]),
      BITE,
      T("Nouns in **-a** take their **-i** here, just like *u školi*. But in names and words for family, the **k** stays a k:",
        table=[["mama", "Pišem mam**i**."], ["Ana", "Pišem An**i**."], ["baka", "Pišem bak**i**."]],
        q=Q("Ivan daje ___ knjigu. (Luka)", ["Luki", "Luci"], "Luki", "In names and family words, k stays k: Luka → Luki, baka → baki.", en="Ivan is giving Luka a book."),
        more=[
            M("DL without u or na", "It's exactly the same form as in *u školi*. Only the job is different: with u or na it's a place, alone it's a receiver. That's why grammars split it into locative and dative."),
            M("A few nouns get longer", "Some neuter nouns for young creatures add a **-t-** before the ending:",
              table=[["dijete", "**djetet**u", "to the child"], ["pile", "**pilet**u", "to the chick"]]),
            M("A typical slip", "English *to* and German *für* make you look for a small word. There is none. **za** exists, but it means *meant for*: *Pismo je za baku* is about whose letter it is, *Pišem baki* about who you're writing to."),
        ]),
      goal="Give someone a present"),
    P("verbs-to", "Help, belong, laugh at", "pomagati, pripadati and smijati se take DL: Pomažem baki. Pas pripada Ani.",
      T("Some verbs always take DL. Think of *giving help to* someone, or of *belonging to* someone:",
        table=[["pomagati (pomaže)", "Pomažem bak**i**.", "I'm helping Grandma."], ["pripadati", "Pas pripada An**i**.", "The dog belongs to Ana."]],
        de="Ich helfe **der** Oma, der Hund gehört **der** Ana: German uses the dative after the same verbs.",
        q=Q("Ana pomaže ___.", ["Goranu", "Gorana"], "Goranu", "helfen takes the dative, and so does pomagati: Goran**u**.", en="Ana is helping Goran."),
        more=[
            M("Learn the case with the verb", "The meaning won't always tell you. German speakers have a head start with *helfen* and *gehören*, but don't rely on it: Croatian and German agree often, not always."),
            M("Similar to", "**sličan** (slična) works the same way, because something is similar *to* something: *Ana je slična mam**i**.* Ana looks like her mom."),
            M("pripadati or a possessive", "*Pas pripada Ani* sounds a bit official. In everyday talk, people simply say that the dog is Ana's. You'll learn how in chapter 19."),
            M("Accusative or DL?", "Sort the verbs you know, and the picture gets clearer:",
              table=[["čekati, voljeti, vidjeti, tražiti", "accusative", "Čekam An**u**."], ["pomagati, pripadati", "DL", "Pomažem An**i**."], ["davati, pisati, slati", "both at once", "Dajem An**i** knjig**u**."]]),
        ]),
      BITE,
      T("**smijati se (smije se)** is to laugh, always with se. English laughs **at** someone. In Croatian, that person stands in DL:",
        table=[["Smijem se.", "I'm laughing."], ["Smijem se ps**u**.", "I'm laughing at the dog."]],
        q=Q("*Ana is laughing at Ivan.*", ["Ana se smije Ivanu.", "Ana se smije Ivana."], "Ana se smije Ivanu.", "At whom? Ivan**u**. And se goes second, as always."),
        more=[
            M("Another one with se", "**diviti se**, to admire, works the same way: *Goran se divi Ivanu.* Goran admires Ivan. In Croatian, you *marvel to* someone."),
            M("Laughing, not smiling", "With DL, smijati se can sound unkind, like *auslachen* in German. If you're laughing together, you just say *Smijemo se*."),
        ]),
      goal="Help a friend"),
    P("thanks", "Thanks for the coffee: hvala na", "What you're thankful for takes na: Hvala na kavi. Hvala na pomoći.",
      T("*Thanks for* is **hvala na**, and what you're thankful for stands in DL:",
        table=[["kava", "Hvala **na** kav**i**.", "Thanks for the coffee."], ["ručak", "Hvala **na** ručk**u**.", "Thanks for lunch."]],
        de="Danke **für** den Kaffee. Croatian thanks you *on* the coffee.",
        q=Q("*poklon* is a present. Hvala na ___.", ["poklonu", "poklon"], "poklonu", "hvala na takes DL, the same form as in na stol**u**.", en="Thanks for the present."),
        more=[
            M("What you'll see on signs", "**Hvala na posjeti!** stands on many a restaurant door: thanks for your visit. *Hvala na pomoći* is *thanks for your help*. *pomoć* is one of the feminine nouns without -a."),
            M("hvala za", "You'll also hear *hvala za*, with the accusative, as in German *danke für*. Careful speakers prefer na."),
        ]),
      goal="Say thank you"),
    P("to-people", "Off to Grandma's, off home", "Going to a person takes DL, without u or na: Idem baki. Going home is Idem kući or Idem doma, being there is Doma sam.",
      T("When you go to a **place**, you need u or na and the accusative. When you go to a **person**, you need neither. The person just stands in DL:",
        table=[["Idem **u** školu.", "a place"], ["Idem bak**i**.", "a person"], ["Idem zubar**u**.", "I'm going to the dentist."]],
        de="**zur** Oma, **zum** Zahnarzt: the dative again. Croatian leaves out the *zu*.",
        q=Q("Ana ide ___. (sestra)", ["sestri", "u sestru"], "sestri", "Her sister is a person, so DL is enough: sestr**i**.", en="Ana is going to her sister's."),
        more=[
            M("Shops and offices", "Croatian often names the person, not the place: *Idem frizeru* is *I'm going to the hairdresser's*. Running works too: *Trčim mami*, I'm running to Mom."),
            M("In Serbia", "People there rarely say it like this. They use *kod* and the genitive, which you'll learn in chapter 20. In Croatia, both are common."),
        ]),
      BITE,
      T("*Home* works like a person: **kući** is DL, without u. It only says where you're going. **doma** says where you're going, and also where you are:",
        table=[["Idem **kući**.", "I'm going home."], ["Idem **doma**.", "I'm going home."], ["**Doma** sam.", "I'm at home."],
               ["U kući sam.", "I'm in the house."]],
        de="**nach Hause**, **zu Hause**, **im Haus**.",
        q=Q("It's late and you're leaving the party.", ["Idem kući.", "Idem u kuću."], "Idem kući.", "Home is kući, or doma, without u. Idem u kuću would be: I'm going into the house."),
        more=[
            M("Three sentences with kuća", table=[["Idem **kući**.", "I'm going home."], ["Idem **u kuću**.", "I'm going into the house."], ["**U kući** sam.", "I'm in the house."]]),
            M("Even in a flat", "*kući* means home, whether you live in a house, a flat or a tent."),
            M("Where people say doma", "It's most at home in the north and west, Zagreb included. *kući* is understood and used everywhere."),
        ]),
      goal="Visit Grandma"),
    P("body", "Washing someone's hair", "For someone's hair or hands, the person stands in DL: Ana pere Goranu kosu.",
      T("When you wash someone's hair, you do something *to them*. So the person stands in DL, and the hair is the object. Word for word, Ana washes *to Goran the hair*:",
        table=[["Ana pere Goran**u** kosu.", "Ana is washing Goran's hair."]],
        de="Ana wäscht **dem** Goran die Haare: just like German.",
        q=Q("Baka pere ___ kosu. (Ivan)", ["Ivanu", "Ivana"], "Ivanu", "She does something *to him*: Ivan**u**.", en="Grandma is washing Ivan's hair."),
        more=[
            M("If it's her own hair", "Then Croatian says nothing at all: *Ana pere kosu.* As with family, everybody takes it to be hers."),
            M("Two objects that don't belong together", "*Goranu* and *kosu* only happen to stand side by side. One is the receiver, the other the thing being washed. Think of it as *She's washing hair, and she's doing it to Goran*."),
            M("Most of Europe does this", "German, French, Spanish and Italian all say *to him the hair*. English, with *his* and *her* everywhere, is the exception."),
        ]),
      goal="Wash your hair"),
], {
    "title": "To whom",
    "paragraphs": [
        "Whoever gets something stands in DL, the case you know from u Zagrebu, but without u or na: -u for nouns in a consonant, -i for nouns in -a. The person usually comes before the thing: Ana daje psu ribu.",
        "Names, family words and mačka keep their k: baki, Luki, mački.",
        "pomagati (help), pripadati (belong) and smijati se (laugh at) take DL too. Thanks for something is hvala na: Hvala na kavi.",
        "Going to a person needs no preposition: Idem zubaru. Going home is Idem kući or Idem doma, being there is Doma sam.",
        "Doing something to someone's hair or hands: Ana pere Goranu kosu.",
    ],
    "table": {"head": ["", "DL", "example"], "rows": [
        ["pas", "psu", "Dajem psu ribu."], ["Ivan", "Ivanu", "Pomažem Ivanu."], ["mama", "mami", "Pišem mami."],
        ["baka", "baki", "Idem baki."], ["pomoć", "pomoći", "Hvala na pomoći."]]},
    "examples": ["Ana daje psu ribu.", "Pišem mami.", "Ivan pomaže baki.", "Idem kući."],
}, [
    # To whom: -u
    S("Ana daje psu ribu.", "Ana is giving the dog a fish.", "whom", pick=("psu", ["psu", "psa", "pas"])),
    S("Baka daje Ivanu kolač.", "Grandma is giving Ivan a cake.", "whom", pick=("Ivanu", ["Ivanu", "Ivana", "Ivan"]), mean=["Ivan is giving Grandma a cake."]),
    S("Ivan piše bratu.", "Ivan is writing to his brother.", "whom", pick=("bratu", ["bratu", "brata", "brat"]), alt=["Ivan piše svom bratu."],
      mean=["His brother is writing to Ivan."]),
    S("Šaljem Goranu poruku.", "I'm sending Goran a message.", "whom", pick=("Goranu", ["Goranu", "Gorana", "Goran"]), mean=["Goran is sending me a message."]),
    S("Ana daje zecu jabuku.", "Ana is giving the rabbit an apple.", "whom", pick=("zecu", ["zecu", "zeca", "zec"]), mean=["Ana is giving the dog an apple."]),
    # To whom: -i
    S("Goran daje Ani knjigu.", "Goran is giving Ana a book.", "whom", bite=2, pick=("Ani", ["Ani", "Anu", "Ana"]), mean=["Ana is giving Goran a book."]),
    S("Pišem mami.", "I'm writing to Mom.", "whom", bite=2, pick=("mami", ["mami", "mamu", "mama"]), mean=["Mom is writing to me."]),
    S("Ana daje mački mlijeko.", "Ana is giving the cat milk.", "whom", bite=2, pick=("mački", ["mački", "mačku", "mačka"]), mean=["Ana is giving the dog milk."]),
    S("Šaljem sestri poruku.", "I'm sending my sister a message.", "whom", bite=2, pick=("sestri", ["sestri", "sestru", "sestra"]), alt=["Šaljem svojoj sestri poruku."],
      mean=["My sister is sending me a message."]),
    S("Ivan daje baki kolač.", "Ivan is giving Grandma a cake.", "whom", bite=2, pick=("baki", ["baki", "baci", "baku"]), mean=["Grandma is giving Ivan a cake."]),
    # Help, belong
    S("Ivan pomaže baki.", "Ivan is helping Grandma.", "verbs-to", pick=("baki", ["baki", "baku", "baka"]), mean=["Grandma is helping Ivan."]),
    S("Pomažem mami.", "I'm helping Mom.", "verbs-to", pick=("mami", ["mami", "mamu"]), mean=["Mom is helping me."]),
    S("Ana pomaže bratu.", "Ana is helping her brother.", "verbs-to", pick=("bratu", ["bratu", "brata"]), alt=["Ana pomaže svom bratu."],
      mean=["Ana is waiting for her brother."]),
    S("Pas pripada Ani.", "The dog belongs to Ana.", "verbs-to", pick=("Ani", ["Ani", "Anu", "Ana"]), mean=["The dog loves Ana."]),
    S("Auto pripada Goranu.", "The car belongs to Goran.", "verbs-to", pick=("Goranu", ["Goranu", "Gorana"]), mean=["Goran is driving the car."]),
    # Laugh
    S("Goran se smije.", "Goran is laughing.", "verbs-to", bite=2, mean=["Goran is crying."], wrong=["plače", "smijem"]),
    S("Goran se smije Ivanu.", "Goran is laughing at Ivan.", "verbs-to", bite=2, pick=("Ivanu", ["Ivanu", "Ivana"]), mean=["Ivan is laughing at Goran."]),
    S("Ana se smije psu.", "Ana is laughing at the dog.", "verbs-to", bite=2, pick=("psu", ["psu", "psa"]), mean=["Ana is helping the dog."]),
    S("Smijem se.", "I'm laughing.", "verbs-to", bite=2, mean=["I'm crying."], wrong=["Plačem", "smije"], alt=["Ja se smijem."]),
    S("Baka se smije Goranu.", "Grandma is laughing at Goran.", "verbs-to", bite=2, pick=("Goranu", ["Goranu", "Gorana"]), mean=["Goran is laughing at Grandma."]),
    # Thanks for
    S("Hvala na kavi.", "Thanks for the coffee.", "thanks", pick=("kavi", ["kavi", "kavu"]), mean=["Thanks for the message."], alt=["Hvala za kavu."]),
    S("Hvala na pomoći.", "Thanks for the help.", "thanks", pick=("pomoći", ["pomoći", "pomoć"]), mean=["Thanks for lunch."], alt=["Hvala za pomoć."]),
    S("Hvala na poklonu.", "Thanks for the present.", "thanks", pick=("poklonu", ["poklonu", "poklon"]), mean=["Thanks for the cake."], alt=["Hvala za poklon."]),
    S("Hvala na poruci.", "Thanks for the message.", "thanks", pick=("poruci", ["poruci", "poruki", "poruku"]), mean=["Thanks for the coffee."], alt=["Hvala za poruku."]),
    S("Hvala na ručku.", "Thanks for lunch.", "thanks", pick=("ručku", ["ručku", "ručak"]), mean=["Thanks for the help."], alt=["Hvala za ručak."]),
    # Going to people
    S("Idem zubaru.", "I'm going to the dentist.", "to-people", pick=("zubaru", ["zubaru", "zubara", "zubar"]), mean=["The dentist is coming to me."],
      wrong=["zubara", "Ide"], alt=["Idem kod zubara."]),
    S("Idemo baki.", "We're going to Grandma's.", "to-people", pick=("baki", ["baki", "baku"]), mean=["Grandma is coming to us."], wrong=["baku", "Idem"],
      alt=["Idemo kod bake."]),
    S("Ana ide sestri.", "Ana is going to her sister's.", "to-people", pick=("sestri", ["sestri", "sestru"]), mean=["Ana's sister is going to school."],
      alt=["Ana ide svojoj sestri.", "Ana ide kod sestre."]),
    S("Goran ide bratu.", "Goran is going to his brother's.", "to-people", pick=("bratu", ["bratu", "brata"]), mean=["Goran is looking for his brother."],
      alt=["Goran ide svom bratu.", "Goran ide kod brata."]),
    S("Fleka trči Ani.", "Fleka is running to Ana.", "to-people", pick=("Ani", ["Ani", "Anu"]), mean=["Ana is running to Fleka."]),
    # Home
    S("Idem kući.", "I'm going home.", "to-people", bite=2, pick=("kući", ["kući", "kuću"]), mean=["I'm at home."], wrong=["u"], alt=["Idem doma."]),
    S("Idemo doma.", "We're going home.", "to-people", bite=2, mean=["We're at home."], wrong=["u", "kuću"], alt=["Idemo kući."],
      note="Idemo kući means the same."),
    S("Doma sam.", "I'm at home.", "to-people", bite=2, mean=["I'm going home."], wrong=["Kući", "idem"], alt=["Ja sam doma.", "Kod kuće sam."]),
    S("Mama je doma.", "Mom is at home.", "to-people", bite=2, pick=("doma", ["doma", "kući"]), mean=["Mom is going home."], alt=["Mama je kod kuće."]),
    S("Tata se vraća kući.", "Dad is coming back home.", "to-people", bite=2, pick=("kući", ["kući", "kuću"]), mean=["Dad is at home."],
      alt=["Tata se vraća doma."]),
    S("Kasno je, idemo kući.", "It's late, we're going home.", "to-people", bite=2, pick=("kući", ["kući", "kuću"]), mean=["It's early, we're at home."],
      alt=["Kasno je, idemo doma."]),
    # Hair
    S("Ana pere Goranu kosu.", "Ana is washing Goran's hair.", "body", pick=("Goranu", ["Goranu", "Gorana", "Goran"])),
    S("Mama pere sestri kosu.", "Mom is washing my sister's hair.", "body", pick=("sestri", ["sestri", "sestru"]), mean=["My sister is washing Mom's hair."],
      alt=["Mama pere mojoj sestri kosu."]),
    S("Baka pere Ivanu kosu.", "Grandma is washing Ivan's hair.", "body", pick=("Ivanu", ["Ivanu", "Ivana"]), mean=["Ivan is washing Grandma's hair."]),
    S("Ivan pere bratu kosu.", "Ivan is washing his brother's hair.", "body", pick=("bratu", ["bratu", "brata"]), mean=["Ivan's brother is washing Ivan's hair."],
      alt=["Ivan pere svom bratu kosu."]),
    S("Teta pere Ani kosu.", "My aunt is washing Ana's hair.", "body", pick=("Ani", ["Ani", "Anu", "Ana"]), alt=["Moja teta pere Ani kosu."],
      mean=["Ana is cutting my aunt's hair."]),
    # Practice
    X("Pišem pismo profesoru.", "I'm writing a letter to my teacher.", "whom", pick=("profesoru", ["profesoru", "profesora"]), alt=["Pišem profesoru pismo."],
      mean=["My teacher is writing me a letter."]),
    X("Kome pišeš?", "Who are you writing to? (to a friend)", "whom", bite=2, mean=["What are you writing? (to a friend)"], wrong=["Što", "piše"],
      ask=[("Choose the answer.", ["Mami.", "Mamu."], "Mami.", "kome asks *to whom*, German wem: -i.")]),
    X("Vraćam Ani knjigu.", "I'm giving the book back to Ana.", "whom", bite=2, pick=("Ani", ["Ani", "Anu"]), mean=["Ana is giving me the book back."]),
    X("Ne pomažem Goranu.", "I'm not helping Goran.", "verbs-to", pick=("Goranu", ["Goranu", "Gorana"]), mean=["Goran isn't helping me."]),
    X("Ivan je sličan bratu.", "Ivan is like his brother.", "verbs-to", pick=("bratu", ["bratu", "brata"]), alt=["Ivan je sličan svom bratu."],
      why="sličan takes DL too, like German dem Bruder ähnlich.", mean=["Ivan is waiting for his brother.", "Ivan is taller than his brother."]),
    X("Mama daje djetetu jabuku.", "Mom is giving the child an apple.", "whom", pick=("djetetu", ["djetetu", "dijete"]), mean=["The child is giving Mom an apple."]),
    X("Dijete trči mami.", "The child is running to its mom.", "to-people", pick=("mami", ["mami", "mamu"]), alt=["Dijete trči svojoj mami."],
      mean=["Mom is running to the child."]),
    X("Sutra idem zubaru.", "I'm going to the dentist tomorrow.", "to-people", pick=("zubaru", ["zubaru", "zubara"]), alt=["Sutra idem kod zubara."],
      mean=["I'm at the dentist's tomorrow."]),
    X("Hvala na večeri, mama!", "Thanks for supper, Mom!", "thanks", pick=("večeri", ["večeri", "večeru"]), mean=["Good evening, Mom!"], alt=["Hvala za večeru, mama!"]),
    X("Više nisam na poslu, doma sam.", "I'm not at work anymore, I'm at home.", "to-people", bite=2, wrong=["kući"], mean=["I'm still at work, I'm not at home."]),
    # Two sentences in one
    J("Idem kući jer sam jako umoran.", "I'm going home because I'm very tired. (a man speaking)", "to-people", "Idem kući.", "Jako sam umoran.", pick=("kući", ["kući", "kuću", "kuća"]), mean=["I'm at home because I'm very tired. (a man speaking)"]),
    J("Kasno je, ali ne idemo kući.", "It's late, but we're not going home.", "to-people", "Kasno je.", "Ne idemo kući.", pick=("ali", ["ali", "jer"]), alt=["Kasno je, ali ne idemo doma."], mean=["It's late, but we're not at home."]),
    J("Pomažem mami jer je jako umorna.", "I'm helping Mom because she's very tired.", "verbs-to", "Pomažem mami.", "Jako je umorna.", pick=("mami", ["mami", "mamu", "mama"]), mean=["Mom is helping me because I'm very tired."]),
], Story("Rođendan", "The birthday",
    L("ana", "Danas idemo baki. Baka ima rođendan!", "We're going to Grandma's today. It's Grandma's birthday!"),
    L("ivan", "Ja dajem baki knjigu.", "I'm giving Grandma a book.",
      ask=("Who gets the book?", ["Grandma", "Ivan", "Ana"], "Grandma", "bak**i**: *to* Grandma.")),
    L("ana", "Ja dajem baki kolač. Kolač je u torbi.", "I'm giving Grandma a cake. The cake is in the bag."),
    L(None, "Fleka čeka. Fleka jako voli kolač.", "Fleka is waiting. Fleka loves cake very much."),
    L("baka", "Hvala na knjizi! A gdje je kolač?", "Thanks for the book! And where's the cake?",
      ask=("What did Grandma get?", ["the book", "the cake", "the book and the cake"], "the book", "Hvala na knjizi: thanks for the book. The cake is missing.")),
    L("ana", "Torba je prazna. Fleka!", "The bag is empty. Fleka!"),
    L("baka", "Fleka, hvala na pomoći!", "Fleka, thanks for your help!",
      ask=("Does she mean it?", ["No, she's joking.", "Yes, he cooked lunch."], "No, she's joking.", "He did help, with the eating.")),
    L(None, "Baka se smije Fleki. Fleka je sretan.", "Grandma is laughing at Fleka. Fleka is happy."),
))

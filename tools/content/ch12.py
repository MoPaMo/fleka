"""EC 12: greetings, ti and vi, how are you, what's your name, ordering and wishes."""
from fleka import (J, LEX, BITE, L, P, Q, S, Story, T, X, chapter, decoys, form_means, forms, means, noun_a, noun_thing, phrases, show, verbs)

noun_a("karta", "kartu", "karte", "karti")
noun_thing("jutro", "jutra", "jutru")
noun_thing("čaj", "čaja", "čaju")
verbs("izgledati")
LEX["jedan"] = [["jedan", "masc"], ["jedna", "fem"], ["jedno", "neut"], ["jednu", "fem A"]]
LEX["biti"] = [["biti", "inf"], ["sam", "pres-1"], ["si", "pres-2"], ["je", "pres-3"], ["smo", "pres-1pl"], ["ste", "pres-2pl"]]
means("""
ili: or
bok: hi, bye
izgledati: to look, to seem
karta: ticket
čaj: tea
hvala: thanks
a: and, but
ti: you (a friend)
""")
phrases("""
dobro jutro: good morning
dobra večer: good evening
laku noć: good night
do viđenja: goodbye
vidimo se: see you
dobar tek: enjoy your meal
sretan put: have a good trip
drago mi je: nice to meet you
molim te: please (to a friend)
molim vas: please (polite)
čašu vode: a glass of water
hvala lijepo: thank you very much
dobro došli: welcome
""")
means("""
izvoliti: here you are
""")
forms("""
si ste: biti
izvoli izvolite: izvoliti
""")
form_means("""
si: you are (to a friend)
ste: you are (polite)
""")
show("""
izvoliti: izvoli, izvolite
""")
decoys("""
dobro > dobar
dobar > dobra
čekaš: čekate
ideš: idete
piješ: pijete
si: ste
zoveš: zovete
radiš: radite
hvala > molim
izgledaš: izgledate
voliš: volite
kartu > kavu
kava > kartu
odlično > umorno
umorno > odlično
""")

CH = chapter(12, [
    P("greet", "Hello and goodbye", "Dobro jutro, dobar dan, dobra večer, laku noć. Among friends bok, politely do viđenja.",
      T("The greeting depends on the time of day. *Good* is **dobar**, and like every adjective, it copies the word after it:",
        table=[["Dobro jutro!", "Good morning!"], ["Dobar dan!", "Hello! (during the day)"], ["Dobra večer!", "Good evening!"]],
        de="Guten Morgen, guten Tag, guten Abend.",
        q=Q("Why is it dob**ra** večer, but dob**ar** dan?", ["večer is feminine", "it's later in the day"], "večer is feminine",
            "dobar copies the gender: jutro is neuter, dan masculine, and večer one of the feminines without -a.")),
      BITE,
      T("When you leave, it depends on who you're talking to. **Bok** is for friends, **Do viđenja** for everyone else:",
        table=[["**Bok!**", "hi and bye, among friends"], ["**Do viđenja!**", "goodbye, politely"], ["**Vidimo se!**", "see you!"], ["**Laku noć!**", "good night!"]],
        de="Tschüss, auf Wiedersehen, wir sehen uns, gute Nacht.",
        q=Q("You leave a shop. What do you say?", ["Do viđenja!", "Bok!"], "Do viđenja!", "To people you don't know, do viđenja. bok is for friends.")),
      goal="Say hello and goodbye"),
    P("ti-vi", "Two words for you", "To a friend, the verb ends in -š: čekaš. To several people, or politely, in -te: čekate.",
      T("Croatian has two words for *you*. **ti** is for one friend, and its verb ends in **-š**. **vi** is for several people, or for one person you're polite to. Its verb ends in **-te**:",
        table=[["ti", "ček**aš**", "to a friend"], ["vi", "ček**ate**", "polite, or several people"]],
        de="ti is **du**. vi is **ihr** and **Sie** in one word.",
        q=Q("You ask a stranger: Što ___?", ["čekate", "čekaš"], "čekate", "Politely, the verb ends in -te.", en="What are you waiting for?")),
      T("Like ja, the words ti and vi mostly stay out, since the ending already shows them: **Kamo ideš?** is enough.",
        "**izgledati** is *to look*. The word after it says *how* someone looks, so it takes the neuter form, as in *vozi sporo*, even if the person is **umoran**:",
        table=[["Izgledaš **odlično**.", "You look great."], ["Izgledate **umorno**.", "You look tired. (polite)"]],
        q=Q("*Kamo idete?* Who could you be asking?", ["your boss, or two friends", "your best friend"], "your boss, or two friends", "-te is polite, or for more than one.")),
      goal="Meet a stranger"),
    P("kako", "How are you?", "Kako si? to a friend, Kako ste? politely. The answer: Dobro, hvala.",
      T("For *How are you?* you need the *you* forms of *to be*. They're **si** for a friend and **ste** to be polite:",
        table=[["Kako **si**?", "How are you? (a friend)"], ["Kako **ste**?", "How are you? (polite)"]],
        de="Wie geht's dir? Wie geht es Ihnen? Croatian asks: *How are you?*",
        q=Q("You meet your professor.", ["Kako ste?", "Kako si?"], "Kako ste?", "ste is the polite one, like -te on other verbs.")),
      T("Answer with **Dobro, hvala.** Then turn it around: **A kako si ti?** Here you do need *ti*, because it's *you* now.",
        examples=["Dobro, hvala.", "A kako si ti?"],
        q=Q("*Kako si?*", ["Dobro, hvala.", "Dobar dan, hvala."], "Dobro, hvala.", "Fine, thanks. dobro is the -o form: *how* you are.")),
      goal="Ask how someone is"),
    P("name", "What's your name?", "Kako se zoveš? to a friend, Kako se zovete? politely. Then: Drago mi je.",
      T("You know the answer, **Zovem se** … The question has the same verb with an ending for *you*, -š or -te. **kako** is *how*, so you ask: *How do you call yourself?*",
        table=[["Kako se zov**eš**?", "to a friend"], ["Kako se zov**ete**?", "polite"]],
        de="Wie heißt du? Wie heißen Sie?",
        q=Q("You ask a child for her name.", ["Kako se zoveš?", "Kako se zovete?"], "Kako se zoveš?", "-š, as for a friend.")),
      T("When you've both said your name: **Drago mi je.** Learn it as one piece. It means *nice to meet you*.",
        examples=["Drago mi je."], de="**Freut mich.**",
        q=Q("*Zovem se Ivan.* You say:", ["Drago mi je.", "Dobar tek."], "Drago mi je.", "Nice to meet you.")),
      goal="Introduce yourself"),
    P("please", "A coffee, please", "What you want is the object: Jednu kavu, molim Vas. Here you are is izvolite, to a friend izvoli.",
      T("In a café, you just name what you want. You leave out *I want*, but it's still the object, so it stands in the accusative:", examples=["Jednu kavu, molim Vas.", "Čašu vode, molim te."],
        de="**Einen** Kaffee, bitte: German uses the accusative here too.",
        q=Q("___ kavu, molim Vas.", ["Jednu", "Jedna"], "Jednu", "You *want* it, so it's an object: jedn**u** kav**u**.", en="A coffee, please.")),
      T("*Please* comes after it. It's **molim te** to a friend and **molim Vas** to everyone else.",
        q=Q("You order from a waiter.", ["Pivo, molim Vas.", "Pivo, molim te."], "Pivo, molim Vas.", "Vas is the polite one.")),
      BITE,
      T("When you hand something over, you say **izvolite**, or **izvoli** to a friend. The other person says **Hvala!** or **Hvala lijepo!**",
        table=[["**Izvolite.**", "Here you are. (polite)"], ["**Izvoli.**", "Here you are. (a friend)"]],
        de="German says *bitte* for both. Croatian: **molim** when you ask, **izvolite** when you give.",
        q=Q("You hand a friend his coffee.", ["Izvoli.", "Molim te."], "Izvoli.", "Giving is izvoli, asking is molim te.")),
      goal="Order a coffee"),
    P("wishes", "Good wishes", "Dobar tek! before a meal, Sretan put! before a trip, Dobro došli! as a welcome.",
      T("Croatian has a set phrase for each of these moments. Learn it as a whole:",
        table=[["**Dobar tek!**", "before eating"], ["**Sretan put!**", "before a trip"], ["**Dobro došli!**", "when guests arrive"]],
        de="Guten Appetit, gute Reise, herzlich willkommen.",
        q=Q("Your friend is off to Split.", ["Sretan put!", "Dobar tek!"], "Sretan put!", "sretan is happy, put is a way or trip.")),
      goal="Wish someone well"),
], {
    "title": "Small talk",
    "paragraphs": [
        "Dobro jutro, dobar dan, dobra večer, laku noć. Bok among friends, do viđenja to leave politely.",
        "ti for one friend (verb -š, biti: si); vi for several people or politely (verb -te, biti: ste).",
        "izgledati is to look. What follows says how, in the neuter form: Izgledaš umorno.",
        "Kako si? / Kako ste? Dobro, hvala. A kako si ti? Kako se zoveš? Zovem se Ivana. Drago mi je.",
        "Molim te / molim Vas is please, with what you want as the object: jednu kavu. Izvoli / izvolite is here you are.",
    ],
    "table": {"head": ["", "to a friend (ti)", "polite or several (vi)"], "rows": [
        ["you wait", "čekaš", "čekate"], ["you go", "ideš", "idete"], ["you are", "si", "ste"],
        ["please", "molim te", "molim Vas"], ["here you are", "izvoli", "izvolite"]]},
    "examples": ["Dobra večer!", "Čekaš vlak.", "Kako ste?", "Jednu kavu, molim Vas."],
}, [
    # Hello and goodbye
    S("Dobro jutro!", "Good morning!", "greet", pick=("Dobro", ["Dobro", "Dobar", "Dobra"]), mean=["Good evening!", "Good night!"], wrong=["Dobar", "noć"]),
    S("Dobar dan!", "Hello! (during the day)", "greet", pick=("Dobar", ["Dobar", "Dobra", "Dobro"]), mean=["Good evening!", "Goodbye!"], wrong=["Dobra", "jutro"]),
    S("Dobra večer!", "Good evening!", "greet", pick=("Dobra", ["Dobra", "Dobar", "Dobro"]), mean=["Good morning!", "Good night!"], wrong=["Dobar", "jutro"]),
    S("Dobar dan, Ana!", "Hello, Ana! (during the day)", "greet", mean=["Good evening, Ana!", "Goodbye, Ana!"], wrong=["Dobro"]),
    S("Bok, Ana!", "Hi, Ana!", "greet", bite=2, mean=["Thanks, Ana!", "Good night, Ana!"], wrong=["Dobar", "noć"]),
    S("Do viđenja!", "Goodbye!", "greet", bite=2, mean=["See you!", "Good night!"], wrong=["Laku", "Dobro"]),
    S("Laku noć!", "Good night!", "greet", bite=2, mean=["Good evening!", "Good morning!"], wrong=["Dobra", "Do"]),
    S("Vidimo se sutra!", "See you tomorrow!", "greet", bite=2, mean=["See you today!", "Goodbye!"], wrong=["danas"]),
    # Two words for you
    S("Čekaš vlak.", "You're waiting for the train. (to a friend)", "ti-vi", pick=("Čekaš", ["Čekaš", "Čekate", "Čeka"]),
      mean=["You're waiting for the train. (polite)"], wrong=["Čekate", "autobus"]),
    S("Čekate vlak.", "You're waiting for the train. (polite)", "ti-vi", pick=("Čekate", ["Čekate", "Čekaš", "Čekamo"]), wrong=["Čekaš", "autobus"]),
    S("Kamo idete?", "Where are you going? (polite)", "ti-vi", mean=["Where are you going? (to a friend)", "Where are we going?"], wrong=["ideš", "Što"],
      pick=("idete", ["idete", "ideš", "ide"])),
    S("Što radite?", "What are you doing? (polite)", "ti-vi", pick=("radite", ["radite", "radiš", "radi"]), mean=["What are you doing? (to a friend)"],
      wrong=["radiš", "Kamo"], ask=[("Choose the answer.", ["Čitam.", "Čitate."], "Čitam.", "You're the one being asked, so: I'm reading.")]),
    S("Što pijete?", "What are you drinking? (polite)", "ti-vi", chip=("pije", "te", ["te", "š", "mo"]),
      mean=["What are you drinking? (to a friend)"], wrong=["piješ", "Kamo"]),
    S("Izgledaš odlično.", "You look great. (to a friend)", "ti-vi", pick=("Izgledaš", ["Izgledaš", "Izgledate", "Izgleda"]),
      mean=["You look tired. (to a friend)"], wrong=["Izgledate", "umorno"]),
    S("Izgledate umorno.", "You look tired. (polite)", "ti-vi", mean=["You look tired. (to a friend)"], wrong=["Izgledaš", "odlično"],
      note="After **izgledati**, say *how* someone looks: **umorno**, not **umoran**."),
    # How are you?
    S("Kako si?", "How are you? (to a friend)", "kako", pick=("si", ["si", "ste", "je"]), mean=["How are you? (polite)"], wrong=["ste", "Što"],
      ask=[("Choose the answer.", ["Dobro, hvala.", "Dobar dan.", "Zovem se Ana."], "Dobro, hvala.", "Fine, thanks.")]),
    S("Kako ste?", "How are you? (polite)", "kako", pick=("ste", ["ste", "si", "je"]), wrong=["si", "Što"], mean=["How are you? (to a friend)"]),
    S("Dobro, hvala.", "Fine, thanks.", "kako", mean=["Good evening.", "Good night."], wrong=["Dobar", "molim"]),
    S("A kako si ti?", "And how are you? (to a friend)", "kako", mean=["And how is she?"], wrong=["ste"]),
    S("Kako je Ana?", "How is Ana?", "kako", mean=["Where is Ana?", "How are you, Ana?"], wrong=["si"],
      ask=[("Choose the answer.", ["Dobro je.", "Dobro si."], "Dobro je.", "She's fine: je for she.")]),
    S("Dobro je.", "She's fine.", "kako", mean=["I'm fine.", "She's tired."], wrong=["Dobar", "si"]),
    # What's your name?
    S("Kako se zoveš?", "What's your name? (to a friend)", "name", pick=("zoveš", ["zoveš", "zovete", "zove"]), mean=["How are you? (to a friend)"],
      wrong=["zove"], ask=[("Choose the answer.", ["Zovem se Ivan.", "Dobro, hvala."], "Zovem se Ivan.", "My name is Ivan.")]),
    S("Kako se zovete?", "What's your name? (polite)", "name", pick=("zovete", ["zovete", "zoveš", "zovem"]), mean=["What's your name? (to a friend)"], wrong=["zovem"]),
    S("Zovem se Ivana.", "My name is Ivana.", "name", mean=["I'm calling Ivana."], wrong=["Zove"], pick=("Ivana", ["Ivana", "Ivanu"])),
    S("Drago mi je.", "Nice to meet you.", "name", mean=["Enjoy your meal.", "See you."], wrong=["Dobro"]),
    # A coffee, please
    S("Jednu kavu, molim Vas.", "A coffee, please. (polite)", "please", pick=("Jednu", ["Jednu", "Jedna", "Jedan"]), mean=["A coffee, please. (to a friend)"]),
    S("Čašu vode, molim te.", "A glass of water, please. (to a friend)", "please", pick=("Čašu", ["Čašu", "Čaša"]),
      mean=["A glass of milk, please. (to a friend)", "A glass of water, please. (polite)"], note="**vode** is *of water*. You'll meet that form in EC 20."),
    S("Kartu za Split, molim Vas.", "A ticket to Split, please. (polite)", "please", chip=("Kart", "u", ["u", "a"]), mean=["The train to Split, please. (polite)"]),
    S("Pivo, molim Vas.", "A beer, please. (polite)", "please", mean=["A beer, please. (to a friend)"], wrong=["te"]),
    S("Izvolite.", "Here you are. (polite)", "please", bite=2, mean=["Thank you. (polite)", "Here you are. (to a friend)"]),
    S("Izvoli.", "Here you are. (to a friend)", "please", bite=2, mean=["Thanks!", "Here you are. (polite)"]),
    S("Hvala lijepo!", "Thank you very much!", "please", bite=2, mean=["Very nice!", "Here you are!"], wrong=["Molim", "Dobro"]),
    # Good wishes
    S("Dobar tek!", "Enjoy your meal!", "wishes", mean=["Good day!", "Have a good trip!"], wrong=["Dobro", "put"]),
    S("Sretan put!", "Have a good trip!", "wishes", mean=["Enjoy your meal!", "Good night!"], wrong=["Dobar", "tek"]),
    S("Dobro došli!", "Welcome!", "wishes", mean=["Good evening!", "Goodbye!"], wrong=["Dobar", "tek"], alt=["Dobrodošli!"]),
    S("Dobro došli u Hrvatsku!", "Welcome to Croatia!", "wishes", pick=("Hrvatsku", ["Hrvatsku", "Hrvatska"]),
      mean=["Goodbye, Croatia!", "Welcome to Zagreb!"]),
    # Practice
    X("Kamo ideš?", "Where are you going? (to a friend)", "ti-vi", pick=("ideš", ["ideš", "idete", "ide"]), wrong=["idete", "Što"]),
    X("Što radiš?", "What are you doing? (to a friend)", "ti-vi", mean=["What are you doing? (polite)", "What is he doing?"], wrong=["radite", "Kamo"]),
    X("Voliš kavu.", "You like coffee. (to a friend)", "ti-vi", mean=["I like coffee.", "You like coffee. (polite)"], wrong=["Volite", "kava"]),
    X("Ne znam.", "I don't know.", "kako", mean=["I know.", "I don't want to."], wrong=["zna", "Nije"]),
    X("Dobro jutro, kako ste?", "Good morning, how are you? (polite)", "kako greet", wrong=["si"], mean=["Good evening, how are you? (polite)"]),
    X("Bok, vidimo se u petak!", "Bye, see you on Friday!", "greet", bite=2, wrong=["petka"], mean=["Bye, see you on Saturday!"]),
    X("Kako se zove pas?", "What's the dog's name?", "name", wrong=["psa"], mean=["How is the dog?"], ask=[("Choose the answer.", ["Fleka.", "Fleku."], "Fleka.", "zvati se keeps the dictionary form.")]),
    X("Čaj i vodu, molim Vas.", "A tea and a water, please. (polite)", "please", wrong=["voda"], mean=["A coffee and a water, please. (polite)"]),
    # Two sentences in one
    J("Što pijete, kavu ili čaj?", "What are you drinking, coffee or tea? (polite)", "ti-vi", pick=("pijete", ["pijete", "piješ", "pije"]), alt=["Što pijete, čaj ili kavu?", "Što Vi pijete, kavu ili čaj?"], mean=["What are you drinking, beer or wine? (polite)"],
      note="**ili** is *or*. *Coffee or tea?* on its own is **Kava ili čaj?**"),
    J("Kamo ideš, u Zagreb ili u Split?", "Where are you going, to Zagreb or to Split? (to a friend)", "ti-vi", pick=("ideš", ["ideš", "idete", "ide"]), alt=["Kamo ideš, u Split ili u Zagreb?", "Kamo ideš, u Zagreb ili Split?"], mean=["Where are you going, to Zadar or to Krk? (to a friend)"]),
    J("Ana je dobro, a Ivan je umoran.", "Ana is fine, but Ivan is tired.", "kako", "Ana je dobro.", "Ivan je umoran.", pick=("dobro", ["dobro", "dobra"]), mean=["Ana is tired, but Ivan is fine."],
      form="**dobro** says *how* Ana is, so it never changes. *Ana je dobra* means that she's a good person.",
      note="**a** compares two people or things. **ali** works as well, but it sounds more like *still*."),
], Story("U kafiću", "In the café",
    L("ana", "Dobar dan! Jednu kavu, molim Vas.", "Hello! A coffee, please."),
    L("baka", "Izvolite. A što pije pas?", "Here you are. And what is the dog drinking?",
      ask=("Who is Grandma today?", ["the waitress", "a guest", "the dog"], "the waitress", "Izvolite: she's serving the coffee.")),
    L("ana", "Čašu vode, molim Vas.", "A glass of water, please."),
    L("ivan", "Bok, Ana! Kako si?", "Hi, Ana! How are you?"),
    L("ana", "Dobro, hvala. A kako si ti?", "Fine, thanks. And how are you?",
      ask=("Are Ana and Ivan friends?", ["Yes, they say ti.", "No, they say vi."], "Yes, they say ti.", "Kako si? is what you ask a friend.")),
    L("ivan", "Izgledaš umorno.", "You look tired."),
    L("ana", "Još trebam kavu.", "I still need my coffee."),
    L(None, "Fleka pije kavu.", "Fleka is drinking the coffee.",
      ask=("What's left for Ana?", ["the water", "the coffee", "a beer"], "the water", "Fleka took her coffee, so only the glass of water is left.")),
))

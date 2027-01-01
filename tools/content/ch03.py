"""EC 3: objects. -a becomes -u, verbs that take their object directly, names, and asking what someone is doing."""
from fleka import (BITE, L, M, P, Q, S, Story, T, X, chapter, decoys, forms, means, names, noun_a, verbs)

for lemma, a, g, dl in [
    ("kava", "kavu", "kave", "kavi"), ("sestra", "sestru", "sestre", "sestri"), ("jabuka", "jabuku", "jabuke", "jabuci"),
    ("mama", "mamu", "mame", "mami"), ("tata", "tatu", "tate", "tati"), ("teta", "tetu", "tete", "teti"),
    ("baka", "baku", "bake", "baki"), ("večera", "večeru", "večere", "večeri"), ("riba", "ribu", "ribe", "ribi"),
    ("televizija", "televiziju", "televizije", "televiziji"), ("pjesma", "pjesmu", "pjesme", "pjesmi"),
    ("pizza", "pizzu", "pizze", "pizzi"), ("Ana", "Anu", "Ane", "Ani"), ("Luka", "Luku", "Luke", "Luki"),
    ("Ivana", "Ivanu", "Ivane", "Ivani"),
]:
    noun_a(lemma, a, g, dl)
verbs("""
imati
trebati
gledati
čekati
slušati
tražiti
raditi
""")
means("""
kava: coffee
sestra: sister
mama: Mom
tata: Dad
teta: aunt
baka: grandma
jabuka: apple
večera: supper
riba: fish
televizija: TV
pjesma: song
pizza: pizza
imati: to have
trebati: to need
gledati: to watch, to look at
čekati: to wait for
slušati: to listen to
tražiti: to look for
raditi: to do, to work
što: what
""")
names("Luka", "Ines")
decoys("""
kavu: vodu
juhu > kavu
knjigu > vodu
jabuku > juhu
večeru > juhu
pizzu > juhu
ribu > juhu
televiziju > knjigu
čeka: traži
čekam: tražim
sluša > čeka
slušam > čekam
ima: treba
imam: trebam
gleda > čita
gledam > čitam
radiš: čitaš
piješ: jedeš
""")

CH = chapter(3, [
    P("a-u", "Objects: -a becomes -u", "What you read, drink or cook is the object, and there a noun in -a ends in -u: knjiga → knjigu.",
      T("What you read, drink or cook is the **object** of the sentence. Croatian gives it an ending of its own: nouns in **-a** change to **-u**.",
        "This form is called the **accusative**, A for short:",
        table=[["kava", "coffee", "Pijem kav**u**."], ["voda", "water", "Pijem vod**u**."], ["knjiga", "book", "Čitam knjig**u**."]],
        q=Q("*juha* is soup. Kuham ___.", ["juhu", "juha"], "juhu",
            "You cook it, so it's the object: juha → juh**u**.",
            en="I'm cooking soup."),
        more=[
            M("What a case is", "A **case** is the form a noun takes for its job in the sentence. You know this from Latin, and the accusative even looks related: *aqua* becomes *aqu**am***, *voda* becomes *vod**u***.",
              "Croatian grammars count seven cases. Two of them always look the same, so there are really six to learn."),
            M("Almost every noun does it", "English has a trace of cases left: you say *I hear her*, not *I hear she*. In Croatian, nearly every noun works like that, even new arrivals: *pizza* becomes *Jedem pizz**u***."),
            M("Say what you really do", "English likes all-purpose verbs: you *make* coffee, *make* dinner, *make* tea. Croatian takes the exact verb. If it's made by cooking, you cook it: *Kuham kavu.*"),
        ]),
      T("The dictionary form (*knjiga*) is the **nominative**, N for short. It's for whoever does something. In *Ana čita knjigu*, Ana does the reading, so she keeps her -a. The book gets read, so it takes the **-u**.",
        de="der Hund → ich sehe **den** Hund. German changes the article. Croatian has no article, so the noun itself changes.",
        q=Q("Mama čita ___.", ["knjigu", "knjiga"], "knjigu", "Mom does the reading; the book is the object.", en="Mom is reading a book."),
        more=[
            M("Subject and object", table=[["Ana", "čita", "knjigu"], ["subject", "verb", "object"], ["nominative", "", "accusative"]]),
            M("An odd name", "*Accusative* has nothing to do with accusing. The Romans mistranslated a Greek term, and the mistake stuck."),
            M("If you compare it with German", "Most verbs with an accusative in German have one in Croatian as well. But not all, so trust the Croatian examples more than your feeling for German."),
        ]),
      BITE,
      T("Croatian has no *a* and no *the*: **Pijem kavu** is *I'm drinking coffee*, *a coffee* or *the coffee*.",
        "It also leaves out *my* and *his* when it's clear whose:",
        table=[["Sestra pije kavu.", "**My** sister is drinking coffee."]],
        q=Q("*Tata čita knjigu.* Whose dad?", ["mine, most likely", "anyone's"], "mine, most likely",
            "With family, no word means the obvious one: *my* dad. You add *my* only when it's needed."),
        more=[
            M("English does this too, a little", "In *I'm at home*, nobody asks whose home it is. Croatian goes further and does the same with family, with parts of the body and with things you carry: *Ivan čeka baku* is *Ivan is waiting for **his** grandmother*."),
            M("And if you need a or the?", "Mostly the situation makes it clear. If it really matters, Croatian uses other words, such as *this* or *one*. They come later."),
        ]),
      goal="Order your dinner"),
    P("have-need", "Have, need, watch", "imati, trebati and gledati take an object too: Imam knjigu. Trebam kavu. Gledam televiziju.",
      T("What you have, need or watch is an object too. So it takes the accusative, with -u instead of -a:",
        table=[["Imam knjig**u**.", "I have a book."], ["Trebam kav**u**.", "I need coffee."], ["Gledam televizij**u**.", "I'm watching TV."]],
        de="Ich brauche **einen** Kaffee: brauchen takes the accusative as well.",
        q=Q("Ana treba ___.", ["vodu", "voda"], "vodu", "What she needs is the object: voda → vodu.", en="Ana needs water."),
        more=[
            M("imati is an easy verb", "English *have* changes to *has*. Croatian **imati** is completely regular: *imam, ima*. It's also only for having something. It never helps to build other tenses, as in *I have eaten*."),
            M("To want and to need", "**trebam** is *I need*, not *I want*. *Trebam kavu* sounds urgent. How to order politely comes later."),
        ]),
      goal="Say what you have"),
    P("no-prep", "Wait for, listen to, look for", "čekati, slušati and tražiti take the object directly, with no word for for or to: Čekam baku.",
      T("In English you wait **for** someone and listen **to** something. Croatian has no extra word here. The object follows the verb directly, in the accusative:",
        table=[["wait **for** Grandma", "čekam bak**u**"], ["look **for** the book", "tražim knjig**u**"], ["listen **to** a song", "slušam pjesm**u**"]],
        de="Ich suche **das Buch**, ich höre **ein Lied**: just like German, except for *warten auf*.",
        q=Q("Čekam ___.", ["sestru", "za sestru"], "sestru",
            "for is already in čekati: the person follows directly, with -u.", en="I'm waiting for my sister."),
        more=[
            M("The verb decides", "Which little word follows a verb is different in every language, so there's nothing to work out. Learn the verb together with an example:",
              table=[["wait **for**", "warten **auf**", "čekati"], ["look **for**", "suchen", "tražiti"], ["listen **to**", "hören", "slušati"]]),
        ]),
      goal="Look for your friend"),
    P("names", "Names change too", "Names in -a change like any noun: Ana → Anu, Luka → Luku. Look for the -u to see who is the object.",
      T("Names are nouns, so they change as well. As an object, every name in **-a** ends in **-u**, men's names too. Women's names without an -a, like Ines, stay as they are:",
        table=[["Ana", "Čekam An**u**."], ["Luka", "Čekam Luk**u**."], ["Ines", "Čekam Ines."]],
        de="In German, names never change: Ich warte auf Ana.",
        q=Q("*Ivana*: Slušam ___.", ["Ivanu", "Ivana"], "Ivanu", "Every name in -a changes, men's names too. Ines has no -a, so it stays.",
            en="I'm listening to Ivana."),
        more=[
            M("Men in -a", "Most names in -a belong to women, but not all of them. **Luka**, **Nikola**, **Saša** and **Jakša** are men. The ending only looks at the last letter, not at the person."),
            M("Find the way back", "If someone says *Čekam Luku*, the man is called Luka, not Luku. When you hear a new name in a sentence, ask yourself what it's called in the nominative. That's the form you'd introduce the person with."),
            M("Women without -a", "**Ines** and **Nives** are the best-known ones. They never change, in any case."),
        ]),
      BITE,
      T("English shows who does what by the order of the words. Croatian shows it by the ending, so the words may swap places. Whoever has the **-u** is the object, wherever it stands:",
        table=[["Ivan čeka An**u**.", "Ivan is waiting for Ana."], ["An**u** čeka Ivan.", "Ivan is waiting for Ana."]],
        de="**Den** Hund sieht Ana: German can do this too, because *den* gives it away.",
        q=Q("*Mamu sluša Ana.* Who is listening?", ["Ana", "Mom"], "Ana", "mam**u** has the -u, so Mom is the one being listened to."),
        more=[
            M("The normal order", "Subject, verb, object, as in English, is the most common order in Croatian too: *Ivan čeka Anu.* Stick to it when you speak."),
            M("Why move things at all?", "What's new or important tends to come last. *Anu čeka Ivan* fits if you're already talking about Ana, and the news is *who* is waiting for her. You could translate it as *It's Ivan who's waiting for Ana.*"),
        ]),
      goal="Say who's waiting"),
    P("sto", "What are you doing?", "Put što first and leave the rest as it is: Što Ana radi? To a friend, the verb ends in -š: Što radiš?",
      T("For a question, put **što** (what) first. Nothing else moves:",
        table=[["Ana čita.", "Ana is reading."], ["**Što** Ana čita?", "What is Ana reading?"], ["**Što** Ana radi?", "What is Ana doing?"]],
        de="Was liest Ana? German turns verb and name around. Croatian keeps them: Što **Ana čita**?",
        q=Q("*What is Ana drinking?*", ["Što Ana pije?", "Ana što pije?"], "Što Ana pije?", "što comes first, the rest stays as it was."),
        more=[
            M("One verb for work and do", "**raditi** is *to work*, and in questions it's also *to do*. *Što Ana radi?* is literally *What does Ana work?*"),
            M("Short answers", "To *Što Ana radi?* you simply say **Kuha.** The verb is enough, because everybody knows who you mean. A full sentence isn't wrong, but it sounds like a textbook."),
            M("Four words for what", "**što** is standard, and always right. In the street you'll hear others:",
              table=[["**šta**", "all over Croatia in speech, standard in Serbia"], ["**kaj**", "in Zagreb and the northwest"], ["**ča**", "on many islands and in Istria"]]),
            M("Dialects with a name", "The three big dialect groups of Croatian are named after these words: *štokavian*, *kajkavian* and *čakavian*. Standard Croatian is built on the first."),
        ]),
      BITE,
      T("To ask a friend directly, the verb ends in **-š**: **Što radiš?** What are you doing?",
        table=[["radi", "he, she does"], ["radi**m**", "I do"], ["radi**š**", "you do (a friend)"]],
        de="-š is the -st in du mach**st**.",
        q=Q("*What are you reading?*", ["Što čitaš?", "Što čita?"], "Što čitaš?", "-š means you, to one friend."),
        more=[
            M("Only for people you know", "The -š form is for one person you'd call *du* in German: a friend, your family, a child, a colleague you know well. For a stranger or your boss there's another form, like German *Sie*. It comes in chapter 12."),
            M("Words that change across the border", table=[["kava (coffee)", "*kafa* in Serbia and most of Bosnia"], ["juha (soup)", "*supa* there, and in parts of Croatia"]]),
        ]),
      goal="Ask what's up"),
], {
    "title": "Objects",
    "paragraphs": [
        "What you read, cook or wait for is the object. Objects take the accusative case, A for short. The dictionary form is the nominative, N.",
        "Nouns in -a change -a to -u in A. That includes names: Ivan čeka Anu.",
        "Croatian has no a or the, and leaves out my and his when it's clear whose. Nothing comes between čekati, slušati or tražiti and their object.",
        "Questions start with the question word, and the rest stays as it is: Što Ana radi?",
    ],
    "table": {"head": ["N", "A"], "rows": [["kava", "kavu"], ["knjiga", "knjigu"], ["voda", "vodu"], ["Ana", "Anu"],
                                           ["Luka", "Luku"], ["Ines", "Ines"]]},
    "examples": ["Ana čita knjigu.", "Ivan čeka baku.", "Ivan čeka Anu.", "Što radiš?"],
}, [
    # Objects
    S("Pijem kavu.", "I'm drinking coffee.", "a-u", pick=("kavu", ["kava", "kavu"])),
    S("Ana čita knjigu.", "Ana is reading a book.", "a-u", pick=("knjigu", ["knjiga", "knjigu"])),
    S("Kuham juhu.", "I'm cooking soup.", "a-u", chip=("juh", "u", ["a", "u"])),
    S("Pijem vodu.", "I'm drinking water.", "a-u", pick=("vodu", ["voda", "vodu"])),
    S("Ivan pije kavu.", "Ivan is drinking coffee.", "a-u", chip=("kav", "u", ["a", "u"])),
    S("Čitam knjigu.", "I'm reading a book.", "a-u", wrong=["knjiga", "vodu"]),
    S("Tata čita knjigu.", "Dad is reading a book.", "a-u", bite=2, wrong=["knjiga", "Tatu"]),
    S("Mama kuha juhu.", "Mom is cooking soup.", "a-u", bite=2, pick=("juhu", ["juha", "juhu"])),
    S("Sestra pije vodu.", "My sister is drinking water.", "a-u", bite=2, pick=("Sestra", ["Sestra", "Sestru"]),
      alt=["Moja sestra pije vodu."], note="No word for *my*: with family it's clear whose sister."),
    S("Sestra jede jabuku.", "My sister is eating an apple.", "have-need a-u", pick=("jabuku", ["jabuka", "jabuku"]),
      alt=["Moja sestra jede jabuku."]),
    # Have, need, watch
    S("Trebam kavu.", "I need coffee.", "have-need a-u", pick=("kavu", ["kava", "kavu"])),
    S("Ivan ima knjigu.", "Ivan has a book.", "have-need a-u", chip=("knjig", "u", ["a", "u"])),
    S("Gledam televiziju.", "I'm watching TV.", "have-need a-u", chip=("televizij", "u", ["a", "u"])),
    S("Imam sestru.", "I have a sister.", "have-need a-u", pick=("sestru", ["sestra", "sestru"])),
    S("Ana gleda televiziju.", "Ana is watching TV.", "have-need a-u", wrong=["televizija"]),
    S("Goran treba vodu.", "Goran needs water.", "have-need a-u", pick=("vodu", ["voda", "vodu"]), alt=["Goranu treba voda."]),
    # Wait for, listen to, look for
    S("Ivan čeka baku.", "Ivan is waiting for his grandma.", "no-prep a-u", pick=("baku", ["baka", "baku"]),
      note="No word for *his*: with family it's clear whose grandma."),
    S("Tražim knjigu.", "I'm looking for the book.", "no-prep a-u", pick=("knjigu", ["knjigu", "knjiga"]), wrong=["na", "knjiga"]),
    S("Slušam pjesmu.", "I'm listening to a song.", "no-prep a-u", chip=("pjesm", "u", ["a", "u"])),
    S("Goran traži knjigu.", "Goran is looking for the book.", "no-prep a-u", wrong=["knjiga"]),
    S("Goran čeka tatu.", "Goran is waiting for his dad.", "no-prep a-u", pick=("tatu", ["tata", "tatu"])),
    S("Čekam sestru.", "I'm waiting for my sister.", "no-prep a-u", chip=("sestr", "u", ["a", "u"]), alt=["Čekam svoju sestru."]),
    # Names
    S("Ivan čeka Anu.", "Ivan is waiting for Ana.", "names no-prep", pick=("Anu", ["Ana", "Anu"]),
      mean=["Ana is waiting for Ivan."], ask=[("Who is waiting?", ["Ivan", "Ana"], "Ivan", "An**u** is the object, so Ivan is the one waiting.")]),
    S("Goran sluša Ivanu.", "Goran is listening to Ivana.", "names no-prep", pick=("Ivanu", ["Ivana", "Ivanu"]),
      mean=["Ivana is listening to Goran."]),
    S("Ana traži Luku.", "Ana is looking for Luka.", "names no-prep", pick=("Luku", ["Luka", "Luku"]),
      mean=["Luka is looking for Ana."]),
    S("Ivan čeka Ines.", "Ivan is waiting for Ines.", "names no-prep", pick=("Ines", ["Ines", "Inesu"]), mean=["Ines is waiting for Ivan."]),
    S("Ana sluša mamu.", "Ana is listening to Mom.", "names no-prep", pick=("mamu", ["mama", "mamu"]),
      mean=["Mom is listening to Ana."]),
    S("Anu čeka Ivan.", "Ivan is waiting for Ana.", "names no-prep", bite=2, mean=["Ana is waiting for Ivan."], speak=False,
      plain="Ivan čeka Anu.",
      why="An**u** is the object, so Ivan is the one waiting, wherever Anu stands.",
      ask=[("Who is waiting?", ["Ivan", "Ana"], "Ivan", "An**u** is the object, so Ivan is the one waiting.")]),
    S("Mamu sluša Ana.", "Ana is listening to Mom.", "names no-prep", bite=2, mean=["Mom is listening to Ana."], speak=False,
      plain="Ana sluša mamu.",
      why="Mam**u** is the object: Ana listens to Mom.",
      ask=[("Who is listening?", ["Ana", "Mom"], "Ana", "Mam**u** has the -u, so Mom is being listened to.")]),
    S("Ivanu traži Goran.", "Goran is looking for Ivana.", "names no-prep", bite=2, mean=["Ivana is looking for Goran."], speak=False,
      plain="Goran traži Ivanu.",
      why="Ivan**u** is the object: Goran is the one looking.",
      ask=[("Who is looking for someone?", ["Goran", "Ivana"], "Goran", "Ivan**u** is the object: Goran does the looking.")]),
    # What are you doing?
    S("Što Ana radi?", "What is Ana doing?", "sto", pick=("radi", ["radi", "radiš", "radim"]), alt=["Što radi Ana?"],
      ask=[("Choose the answer.", ["Čita knjigu.", "Knjigu.", "Čitam."], "Čita knjigu.", "She's reading: he/she form, čita.")]),
    S("Što Ivan pije?", "What is Ivan drinking?", "sto", alt=["Što pije Ivan?"], wrong=["piješ"], mean=["What is Ivan eating?", "Who is Ivan waiting for?"],
      ask=[("Choose the answer.", ["Vodu.", "Voda."], "Vodu.", "The answer is still the object: vod**u**.")]),
    S("Što Goran jede?", "What is Goran eating?", "sto", alt=["Što jede Goran?"], wrong=["jedeš"], mean=["What is Goran drinking?"]),
    S("Što radiš?", "What are you doing?", "sto", bite=2, pick=("radiš", ["radiš", "radi", "radim"]), mean=["What is she doing?"],
      ask=[("Choose the answer.", ["Kuham juhu.", "Kuha juhu."], "Kuham juhu.", "Someone asks *you*, so you answer with -m.")]),
    S("Što čitaš?", "What are you reading?", "sto", bite=2, pick=("čitaš", ["čitaš", "čita", "čitam"]), mean=["What is he reading?"]),
    S("Što piješ?", "What are you drinking?", "sto", bite=2, pick=("piješ", ["piješ", "pije", "pijem"]), mean=["What is she drinking?"]),
    # Practice
    X("Mama kuha večeru.", "Mom is cooking supper.", "a-u", pick=("večeru", ["večera", "večeru"])),
    X("Jedem večeru.", "I'm eating supper.", "a-u", chip=("večer", "u", ["a", "u"])),
    X("Goran jede pizzu.", "Goran is eating a pizza.", "a-u", chip=("pizz", "u", ["a", "u"])),
    X("Teta kuha ribu.", "My aunt is cooking fish.", "a-u", chip=("rib", "u", ["a", "u"]), alt=["Moja teta kuha ribu."]),
    X("Gleda televiziju.", "She's watching TV.", "have-need a-u", alt=["Ona gleda televiziju."], wrong=["televizija", "Gledam"]),
    X("Ivana traži vodu.", "Ivana is looking for water.", "no-prep a-u", pick=("vodu", ["voda", "vodu"])),
    X("Trebam čašu.", "I need a glass.", "have-need a-u", chip=("čaš", "u", ["a", "u"])),
    X("Mama traži šalicu.", "Mom is looking for a cup.", "no-prep a-u", pick=("šalicu", ["šalica", "šalicu"]), mean=["Mom is looking for a glass."]),
    X("Tata gleda televiziju.", "Dad is watching TV.", "have-need a-u", pick=("Tata", ["Tata", "Tatu"])),
    X("Baka sluša pjesmu.", "Grandma is listening to a song.", "no-prep a-u", wrong=["pjesma"], mean=["Grandma is looking for a song."]),
    X("Imam jabuku.", "I have an apple.", "have-need a-u", pick=("jabuku", ["jabuka", "jabuku"]), mean=["I need an apple."]),
    X("Sestra čeka Luku.", "My sister is waiting for Luka.", "names no-prep", pick=("Luku", ["Luka", "Luku"]),
      mean=["Luka is waiting for my sister."], alt=["Moja sestra čeka Luku."]),
    X("Sestru čeka Marko.", "Marko is waiting for my sister.", "names no-prep", bite=2, mean=["My sister is waiting for Marko."], speak=False,
      plain="Marko čeka sestru.",
      why="Sestr**u** is the object: Marko is the one waiting.", alt=["Marko čeka moju sestru."]),
    X("Što Goran gleda?", "What is Goran watching?", "sto have-need", alt=["Što gleda Goran?"], wrong=["gledaš"], mean=["What is Goran reading?"]),
    X("Što trebaš?", "What do you need?", "sto have-need", bite=2, pick=("trebaš", ["trebaš", "treba", "trebam"]), mean=["What do you have?"]),
], Story("Baka traži ribu", "Grandma is looking for the fish",
    L("baka", "Ana, što radiš?", "Ana, what are you doing?"),
    L("ana", "Čitam knjigu. Čekam Luku.", "I'm reading a book. I'm waiting for Luka.",
      ask=("Who is coming over?", ["Luka", "Grandma", "Ana"], "Luka", "Čekam Luk**u**: Ana is waiting for Luka.")),
    L("baka", "Ja kuham večeru. Tražim ribu.", "I'm cooking supper. I'm looking for the fish.",
      ask=("What can't Grandma find?", ["the fish", "supper", "the book"], "the fish", "Tražim rib**u**: I'm looking for the fish.")),
    L("ana", "Što Fleka radi?", "What is Fleka doing?"),
    L(None, "Fleka jede ribu.", "Fleka is eating the fish."),
    L("baka", "Kuham juhu.", "I'm cooking soup.",
      ask=("Why soup all of a sudden?", ["The fish is gone.", "Luka is looking for soup.", "Ana needs water."], "The fish is gone.",
           "Fleka jede ribu. So there's soup for supper.")),
))

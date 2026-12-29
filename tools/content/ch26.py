"""EC 26: yes-or-no questions: li, jesi li, the past, and what people say without li."""
from fleka import J, LEX, BITE, L, M, P, Q, S, Story, T, X, chapter, decoys, form_means, forms, means, senses

LEX["biti"] += [["jesam", "pres-1"], ["jesi", "pres-2"], ["jesmo", "pres-1pl"], ["jeste", "pres-2pl"], ["jesu", "pres-3pl"]]
means("""
li: little question word
da: yes
""")
form_means("""
jesam: I am
jesi: are you
jesmo: we are
jeste: are you (polite)
jesu: are they
""")
senses("""
ima²: there is
jesi³ > past³: part of the past
jeste³ > past³: part of the past
jesu³ > past³: part of the past
jesam³ > past³: part of the past
jesmo³ > past³: part of the past
""")
decoys("""
li > je
jesi: jeste
jesam: jesi
jesmo: jeste
jesu: jesi
da: ne
""")
THERE = {"ima": "ima²"}

CH = chapter(26, [
    P("li", "Do you like coffee? li", "Put the verb first and li right after it: Voliš li kavu? The answer can be just the verb: Volim.",
      T("For a yes-or-no question, put the verb first and the little word **li** right after it. The rest stays as it is, and there's no *do* as in English:",
        table=[["Voliš kavu.", "You like coffee."], ["**Voliš li** kavu?", "Do you like coffee?"]],
        de="Verb first, as in **Trinkst du** Kaffee? Only with li in place of *du*.",
        q=Q("*Is Ana waiting?*", ["Čeka li Ana?", "Ana li čeka?"], "Čeka li Ana?", "Verb, li, then the rest."),
        more=[
            M("Why there's no do", "English needs a helper to ask. Croatian only needs the verb in front. **li** has no meaning of its own. It's a question mark you can hear, like Latin *-ne* in *amasne?*"),
            M("Only for yes or no", "With a question word, there's no li: *Što radiš? Gdje si? Kada dolaziš?* The two never go together."),
        ]),
      T("**li** goes second. If there are other little words, they come after it: Razumijete **li me**? Do you understand me?",
        q=Q("*Do you see him?* Vidiš ___?", ["li ga", "ga li"], "li ga", "li comes before ga, me, se and all the others."),
        more=[
            M("First in the queue", "Of all the little words, li is the lightest and always comes first: *Bojiš **li se** psa?* Are you afraid of the dog? *Daješ **li mi ga**?* Are you giving it to me?"),
        ]),
      BITE,
      T("**Da** is yes, **ne** is no. Most people add the verb, or answer with just the verb:",
        table=[["Imaš li psa?", "**Da, imam.**", "Yes, I do."], ["", "**Ne, nemam.**", "No, I don't."]],
        q=Q("*Voliš li ribu?* You do. You say:", ["Da, volim.", "Da, voliš."], "Da, volim.", "They ask about you, you answer about I: voli**m**."),
        more=[
            M("Answer with the verb", "*Da* and *Ne* are complete answers. The verb alone is friendlier and very common: *Ideš li u školu? **Idem.*** The question is about *you*, so the answer changes to *I*."),
            M("If you don't know", table=[["Možda.", "Maybe."], ["Ne znam.", "I don't know."], ["Naravno!", "Of course!"], ["Nikako!", "No way!"]]),
        ]),
      T("**ima** can also mean *there is*. It's the opposite of nema, and here too the genitive follows: **Ima li kruha?** Is there any bread?",
        q=Q("In a shop: *Ima li mlijeka?*", ["Is there any milk?", "Does she have milk?"], "Is there any milk?", "Nobody is named, so ima means *there is*. And mlijek**a**, as after nema."),
        more=[
            M("Why the genitive?", "You're asking for *some* bread, not for a certain loaf. In French, that's *du pain*. After **nema**, the genitive is a must. After **ima**, it's for amounts you don't count."),
        ]),
      goal="Answer yes or no"),
    P("jesi-li", "Are you hungry? jesi li", "To start a question, sam, si, smo, ste, su grow into jesam, jesi, jesmo, jeste, jesu. Only je stays: Je li Ana doma?",
      T("In a question the verb comes first. But short forms like **si** and **ste** can't stand first, so they grow. They get a **je-** in front:",
        table=[["Gladan **si**.", "**Jesi li** gladan?", "Are you hungry?"], ["Umorni **ste**.", "**Jeste li** umorni?", "Are you tired?"],
               ["Vrata **su** otvorena.", "**Jesu li** vrata otvorena?", "Is the door open?"]],
        q=Q("*Are you at home?* (to a friend) ___ li doma?", ["Jesi", "Si"], "Jesi", "si can't stand first: **je**si."),
        more=[
            M("Both sets side by side", table=[["sam", "**jesam**", "nisam"], ["si", "**jesi**", "nisi"], ["je", "**je**", "nije"], ["smo", "**jesmo**", "nismo"], ["ste", "**jeste**", "niste"], ["su", "**jesu**", "nisu"]]),
            M("Which one, when?", "The short form leans on a word before it. If there's none, because it's first or all alone, you need the long one. The *not* forms are strong enough by themselves."),
        ]),
      BITE,
      T("**je** is the exception. It stays as it is, even in front: **Je li** Ana doma? Is Ana at home?",
        q=Q("*Is it cold outside?*", ["Je li vani hladno?", "Jeje li vani hladno?"], "Je li vani hladno?", "je + li, and the rest doesn't change."),
        more=[
            M("How je li is said", "In quick speech, it melts into *jel*. You'll also see it written like that in messages, or as *je l'*. In a text for school or work, write **je li**."),
            M("At the end of a sentence", "**je li?** or *jel?* also works like *isn't it?* or German *oder?*: *Umorna si, je li?*"),
        ]),
      T("Short answers need the long forms too, because there the verb stands alone: **Da, jesam.** Yes, I am. The *not* forms stay the same: **Ne, nisam.** No, I'm not.",
        q=Q("*Jeste li gladni?* You and Ana are. You say:", ["Da, jesmo.", "Da, smo."], "Da, jesmo.", "Alone, it's always the long form: **je**smo."),
        more=[
            M("jesam to insist", "The long form can also underline something, like *I **am** tired!* in English: ***Jesam** umoran!* The voice falls hard on *je*."),
        ]),
      goal="Check on someone"),
    P("past-li", "Did you sleep? jesi li in the past", "Questions about the past also start with jesi li, je li, jesu li: Jesi li spavao? Other little words follow: Jesi li me čekala?",
      T("In the past, it's the helper that goes to the front, in its long form. The other part of the verb stays where it is:",
        table=[["Spavao **si**.", "You slept."], ["**Jesi li** spavao?", "Did you sleep?"]],
        q=Q("*Did Ana work yesterday?* ___ Ana jučer radila?", ["Je li", "Radi li"], "Je li", "The helper for Ana is je: **Je li** Ana radila."),
        more=[
            M("Who goes where", "Only the helper moves to the front. The past form stays among the other words, often near the end, as in German *Hast du … geschlafen?*"),
            M("Short answers", "They use the helper too: *Jesi li gledala film? **Jesam.*** or ***Nisam.*** English does exactly the same with *I did* and *I didn't*."),
        ]),
      BITE,
      T("Other little words come right after li, in the order you know:",
        table=[["Jesi li **me** čekala?", "Were you waiting for me?"], ["Je li **ti** bilo hladno?", "Were you cold?"]],
        q=Q("*Did you write to her?* (to a man) Jesi li ___ pisao?", ["joj", "ju"], "joj", "Writing goes *to* someone: joj."),
        more=[
            M("Why ti je got split", "In a statement, it's *Hladno **ti je** bilo*, with je last. In a question, je is at the front in its strong role, and the others line up after li: ***Je li ti** bilo hladno?*"),
        ]),
      T("In a sentence with **se**, the je drops out: Fleka **se** bojao. In a question it comes back, because something has to stand before li: **Je li se** Fleka bojao?",
        q=Q("*Was Goran shaving?*", ["Je li se Goran brijao?", "Se li Goran brijao?"], "Je li se Goran brijao?", "A question needs its helper: Je li."),
        more=[
            M("Three steps", table=[["Fleka **se** bojao.", "je is swallowed"], ["**Je li se** Fleka bojao?", "je is back"], ["**Jesi li se** bojao?", "to a friend"]]),
        ]),
      goal="Ask what happened"),
    P("spoken", "What you'll hear in the street", "In everyday speech, li often disappears: Dolaziš sutra? Umorna si? Only the voice goes up.",
      T("Among friends, most people don't bother with li. They say the sentence as it is, and their voice goes up at the end:",
        table=[["Dolaziš li sutra?", "Dolaziš sutra?"], ["Jesi li umorna?", "Umorna si?"]],
        q=Q("*Umorna si?* What's missing compared with *Jesi li umorna?*", ["li, and the je- of jesi", "nothing at all"], "li, and the je- of jesi",
            "si isn't in front anymore, so it can be short again."),
        more=[
            M("What people really type", "On a big Croatian forum, *jesi gledala* turns up three to four times as often as *jesi li gledala*. So the standard way isn't rare, but dropping li is what most people do."),
            M("Four ways to ask one thing", table=[["Spavaš li?", "standard"], ["Da li spavaš?", "often heard, not loved in writing"], ["Jel spavaš?", "casual, very common"], ["Spavaš?", "casual, only the voice"]]),
        ]),
      T("You'll also hear **Da li** in front: *Da li dolaziš sutra?* Many Croatians frown on it in writing, so Fleka accepts it but doesn't teach it.",
        q=Q("*Da li radiš?* What does da mean here?", ["nothing on its own", "yes"], "nothing on its own", "Da li is one block, and it only makes a question."),
        more=[
            M("The quarrel about da li", "Many teachers call it Serbian, and it's indeed the standard way there. But Croatian ministers, banks and bakeries use it too. Nobody will correct a foreigner."),
            M("Asking for advice", "**Da** plus the present is *Should I…?*: *Da gledam taj film?* Should I watch that film? *Da idemo?* Shall we go? It's short, casual and very useful."),
        ]),
      goal="Catch quick questions"),
], {
    "title": "Questions",
    "paragraphs": [
        "The verb goes first, li second: Radiš li danas? All other little words come after li.",
        "The short forms of biti can't stand first. They become jesam, jesi, jesmo, jeste, jesu. je stays je.",
        "Questions about the past start with the same words: Jesi li spavao?",
        "Answer with da or ne, and repeat the verb if you like: Da, volim. Ne, nisam.",
        "Friends drop li: Radiš danas? Da li is common in speech, but not loved in writing.",
    ],
    "table": {"head": ["", "in the middle", "in front"], "rows": [
        ["I", "sam", "jesam li"], ["you", "si", "jesi li"], ["he, she, it", "je", "je li"], ["we", "smo", "jesmo li"], ["you", "ste", "jeste li"], ["they", "su", "jesu li"]]},
    "examples": ["Voliš li kavu?", "Jesi li gladan?", "Je li Ana doma?", "Jesi li spavao?"],
}, [
    S("Pjevaš li?", "Do you sing? (to a friend)", "li", pick=("Pjevaš", ["Pjevaš", "Pjevam", "Pjeva"]), mean=["Are you dancing? (to a friend)"], wrong=["Pjevam", "je"]),
    S("Voliš li kavu?", "Do you like coffee? (to a friend)", "li", pick=("li", ["li", "je", "si"]), mean=["You don't like coffee. (to a friend)"]),
    S("Radiš li danas?", "Are you working today? (to a friend)", "li", pick=("Radiš", ["Radiš", "Radim", "Radi"]), mean=["Did you work yesterday? (to a man)"]),
    S("Idete li na more?", "Are you going to the seaside? (polite)", "li", pick=("li", ["li", "ste", "je"]), mean=["Are you at the seaside? (polite)"]),
    S("Čeka li Ana autobus?", "Is Ana waiting for the bus?", "li", pick=("Čeka", ["Čeka", "Čekaš", "Čekaju"]), mean=["Is Ana on the bus?"]),
    S("Govorite li engleski?", "Do you speak English? (polite)", "li", pick=("Govorite", ["Govorite", "Govoriš", "Govori"]), mean=["Are you learning English? (polite)"]),
    S("Razumijete li me?", "Do you understand me? (polite)", "li", pick=("me", ["me", "mi", "ja"]), mean=["Do I understand you? (polite)"]),
    S("Imaš li psa?", "Do you have a dog? (to a friend)", "li", bite=2, pick=("psa", ["psa", "pas", "psu"]), mean=["Is that your dog? (to a friend)"]),
    S("Da, imam.", "Yes, I have one.", "li", bite=2, pick=("imam", ["imam", "imaš", "ima"]), mean=["No, I don't have one.", "Yes, you have one."], wrong=["Ne", "imaš"], alt=["Imam."]),
    S("Ne, nemam.", "No, I don't have one.", "li", bite=2, pick=("nemam", ["nemam", "nemaš", "nema"]), mean=["Yes, I have one.", "No, you don't have one."], wrong=["Da", "nema"], alt=["Nemam."]),
    S("Da, volim.", "Yes, I like it.", "li", bite=2, pick=("volim", ["volim", "voliš", "voli"]), mean=["No, I don't like it."], wrong=["Ne", "voliš"], alt=["Volim."]),
    S("Ima li kruha?", "Is there any bread?", "li", bite=2, pick=("kruha", ["kruha", "kruh", "kruhu"]), mean=["There's no bread."], sense=THERE),
    S("Ima li mlijeka?", "Is there any milk?", "li", bite=2, pick=("mlijeka", ["mlijeka", "mlijeko", "mlijeku"]), mean=["Is the milk cold?"], sense=THERE),
    # jesi li
    S("Jesi li gladan?", "Are you hungry? (to a man)", "jesi-li", pick=("Jesi", ["Jesi", "Si", "Jeste"]), mean=["I'm hungry. (a man)"]),
    S("Jesi li doma?", "Are you at home? (to a friend)", "jesi-li", pick=("Jesi", ["Jesi", "Si", "Jesu"]), alt=["Jesi li kod kuće?"], mean=["Are you going home? (to a friend)"]),
    S("Jeste li umorni?", "Are you tired? (polite)", "jesi-li", pick=("Jeste", ["Jeste", "Ste", "Jesi"]), mean=["Are you hungry? (polite)"]),
    S("Jesu li vrata otvorena?", "Is the door open?", "jesi-li", pick=("Jesu", ["Jesu", "Su", "Jesi"]), mean=["The door isn't open."]),
    S("Jesmo li u Splitu?", "Are we in Split?", "jesi-li", pick=("Jesmo", ["Jesmo", "Smo", "Jesu"]), mean=["Are we going to Split?"]),
    S("Je li Ana doma?", "Is Ana at home?", "jesi-li", bite=2, pick=("Je", ["Je", "Jesi", "Jesu"]), alt=["Je li Ana kod kuće?"], mean=["Ana isn't at home."]),
    S("Je li voda hladna?", "Is the water cold?", "jesi-li", bite=2, pick=("hladna", ["hladna", "hladno", "hladan"]), mean=["Is it cold in the water?"]),
    S("Je li vani hladno?", "Is it cold outside?", "jesi-li", bite=2, pick=("li", ["li", "je", "ti"]), alt=["Je li hladno vani?"], mean=["It's cold outside."]),
    S("Je li to tvoj pas?", "Is that your dog? (to a friend)", "jesi-li", bite=2, pick=("tvoj", ["tvoj", "tvog", "tvoja"]), mean=["Do you have a dog? (to a friend)"]),
    S("Da, jesam.", "Yes, I am.", "jesi-li", bite=2, pick=("jesam", ["jesam", "sam", "jesi"]), mean=["No, I'm not."], wrong=["Ne", "sam"], alt=["Jesam."]),
    S("Ne, nisam.", "No, I'm not.", "jesi-li", bite=2, pick=("nisam", ["nisam", "nemam", "nije"]), mean=["Yes, I am."], wrong=["Da", "sam"], alt=["Nisam."]),
    # past
    S("Jesi li spavao?", "Did you sleep? (to a man)", "past-li", pick=("spavao", ["spavao", "spavala", "spavaš"]), mean=["Are you sleeping? (to a friend)"]),
    S("Jesi li gledala taj film?", "Did you watch that movie? (to a woman)", "past-li", pick=("gledala", ["gledala", "gledao", "gledaš"]), mean=["Do you want to watch that movie? (to a friend)"]),
    S("Jeste li dugo čekali?", "Did you wait long? (polite)", "past-li", pick=("Jeste", ["Jeste", "Jesi", "Ste"]), mean=["Did you sleep long? (polite)", "Were you waiting for us? (polite)"]),
    S("Je li Ana jučer radila?", "Did Ana work yesterday?", "past-li", pick=("Je", ["Je", "Jesi", "Jesu"]), alt=["Je li Ana radila jučer?"], mean=["Is Ana working tomorrow?"]),
    S("Jesu li Ana i Ivan plesali?", "Did Ana and Ivan dance?", "past-li", pick=("Jesu", ["Jesu", "Je", "Jeste"]), mean=["Are Ana and Ivan dancing?"]),
    S("Jesi li me čekala?", "Were you waiting for me? (to a woman)", "past-li", bite=2, pick=("me", ["me", "mi", "ja"]), mean=["Are you waiting for me? (to a woman)"]),
    S("Jesi li joj pisao?", "Did you write to her? (to a man)", "past-li", bite=2, pick=("joj", ["joj", "ju", "ona"]), mean=["Did she write to you? (to a man)"]),
    S("Je li te Ana vidjela?", "Did Ana see you? (to a friend)", "past-li", bite=2, pick=("te", ["te", "ti", "si"]), mean=["Did you see Ana? (to a friend)"]),
    S("Je li ti bilo hladno?", "Were you cold? (to a friend)", "past-li", bite=2, pick=("ti", ["ti", "te", "si"]), mean=["Are you cold? (to a friend)"]),
    S("Je li se Fleka bojao?", "Was Fleka afraid?", "past-li", bite=2, pick=("bojao", ["bojao", "bojala", "boji"]), mean=["Is Fleka afraid?"]),
    # spoken
    S("Dolaziš sutra?", "Are you coming tomorrow? (to a friend)", "spoken", pick=("Dolaziš", ["Dolaziš", "Dolazim", "Dolazi"]), alt=["Dolaziš li sutra?"], mean=["Are you coming today? (to a friend)"], wrong=["Dolazim", "danas"]),
    S("Umorna si?", "Are you tired? (to a woman)", "spoken", pick=("si", ["si", "ste", "jesi"]), alt=["Jesi li umorna?"], mean=["Is she tired?"], wrong=["jesi", "Umoran"]),
    S("Voliš me?", "Do you love me? (to a friend)", "spoken", pick=("me", ["me", "mi", "ja"]), alt=["Voliš li me?"], mean=["Do I love you?"], wrong=["mi", "Volim"]),
    S("Danas ne radiš?", "You're not working today? (to a friend)", "spoken", pick=("radiš", ["radiš", "radim", "radi"]), alt=["Ne radiš danas?"], mean=["You weren't working yesterday? (to a friend)"]),
    S("Nisi gladan?", "Aren't you hungry? (to a man)", "spoken", pick=("Nisi", ["Nisi", "Nisam", "Ne"]), mean=["Are you hungry? (to a man)"], wrong=["Jesi", "Ne"]),
    # Practice
    X("Želite li šalicu čaja?", "Do you want a cup of tea? (polite)", "li", pick=("šalicu", ["šalicu", "šalica"]), mean=["Do you have a cup of tea? (polite)"]),
    X("Znaš li njegovu adresu?", "Do you know his address? (to a friend)", "li", pick=("njegovu", ["njegovu", "njegova"]), mean=["Do you know her address? (to a friend)"]),
    X("Je li ovaj vlak za Split?", "Is this the train to Split?", "jesi-li", bite=2, pick=("Je", ["Je", "Jesu"]), alt=["Ide li ovaj vlak u Split?"], mean=["Is this train coming from Split?"]),
    X("Pomažeš li mu često?", "Do you often help him? (to a friend)", "li", pick=("mu", ["mu", "ga"]), alt=["Često mu pomažeš?"], mean=["Does he often help you? (to a friend)"]),
    X("Jeste li bili u Zagrebu?", "Have you been to Zagreb? (polite)", "past-li", pick=("bili", ["bili", "bio"]), mean=["Are you in Zagreb? (polite)"]),
    X("Jesi li ga razumjela?", "Did you understand him? (to a woman)", "past-li", bite=2, pick=("ga", ["ga", "mu"]), mean=["Did he understand you? (to a woman)"]),
    X("Jesu li tvoje hlače nove?", "Are your trousers new? (to a friend)", "jesi-li", pick=("Jesu", ["Jesu", "Je"]), mean=["Are those your trousers? (to a friend)"]),
    X("Hladno ti je?", "Are you cold? (to a friend)", "spoken", pick=("ti", ["ti", "te"]), alt=["Je li ti hladno?"], mean=["Is it cold?"], wrong=["te", "si"]),
    # Two sentences in one
    J("Želite li kavu ili čaj?", "Would you like coffee or tea? (polite)", "li", pick=("li", ["li", "ili", "je"]), alt=["Želite li čaj ili kavu?", "Želite kavu ili čaj?", "Da li želite kavu ili čaj?", "Hoćete li kavu ili čaj?", "Biste li željeli kavu ili čaj?", "Biste li kavu ili čaj?"], mean=["Would you like beer or wine? (polite)"]),
    J("Idemo li na plažu ili u kino?", "Are we going to the beach or to the cinema?", "li", pick=("li", ["li", "ili", "da"]), alt=["Idemo li u kino ili na plažu?", "Idemo na plažu ili u kino?", "Da li idemo na plažu ili u kino?"], mean=["Are we going to the beach or are we at the cinema?"]),
    J("Je li Ana doma ili na poslu?", "Is Ana at home or at work?", "jesi-li", pick=("Je", ["Je", "Jesi", "Ima"]), alt=["Je li Ana na poslu ili doma?", "Je li Ana kod kuće ili na poslu?", "Da li je Ana doma ili na poslu?"], mean=["Is Ana going home or to work?"]),
], Story("Jesi li gladan, Fleka?", "Are you hungry, Fleka?",
    L("ana", "Fleka, jesi li gladan?", "Fleka, are you hungry?"),
    L("ivan", "Je li već jeo?", "Has he eaten already?",
      ask=("What does Ivan want to know?", ["if Fleka has eaten", "what Fleka is eating"], "if Fleka has eaten", "**Je li** jeo: did he eat?")),
    L("ana", "Ne znam. Jesi li mu davao ribu?", "I don't know. Were you giving him fish?"),
    L("ivan", "Da, jesam.", "Yes, I was.",
      ask=("Has Fleka had fish?", ["yes", "no"], "yes", "Da, **jesam**: yes, I did.")),
    L("ana", "Je li mu baka davala kolač?", "Was Grandma giving him cake?"),
    L("baka", "Da. Voli ga!", "Yes. He loves it!"),
    L("ana", "Fleka, i ti si još gladan?", "Fleka, and you're still hungry?"),
    L(None, "Fleka je uvijek gladan.", "Fleka is always hungry."),
))

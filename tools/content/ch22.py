"""EC 22: to me, to him, to her; them; evo, nema; two little words in a row."""
from fleka import (J, LEX, BITE, L, M, P, Q, S, Story, T, X, chapter, decoys, forms, means, noun_thing, phrases, senses, show, verbs)

LEX["ja"] += [["mi", "DL"]]
LEX["ti"] += [["ti", "DL"]]
LEX["on"] += [["mu", "DL"]]
LEX["ona"] += [["joj", "DL"]]
LEX["mi"] += [["nam", "DL"]]
LEX["vi"] += [["vam", "DL"]]
LEX["oni"] = [["oni", "N"], ["ih", "A"], ["im", "DL"]]
verbs("razumjeti razumije")
noun_thing("problem", "problema", "problemu")
noun_thing("pitanje", "pitanja", "pitanju")
means("""
mu: to him
joj: to her
nam: to us
vam: to you (polite, several)
ih: them
im: to them
evo: here is, here are
razumjeti: to understand
problem: problem
pitanje: question
oni: they
""")
forms("""
mu: mu
joj: joj
nam: nam
vam: vam
ih: ih
im: im
""")
senses("""
mi²: to me
ti²: to you (a friend)
je²: her; it (feminine)
nema²: there's no, isn't here
""")
phrases("""
hvala ti: thank you (to a friend)
hvala vam: thank you (polite)
""")
decoys("""
mi > me
ti > te
mu: ga
joj: ju
nam: nas
vam: vas
im: ih
evo > ovo
nema > nije
""")
NEMA = {"nema": "nema²"}
HER = {"je": "je²"}

CH = chapter(22, [
    P("to-me", "To me, to you, to us", "To someone is DL: mi, ti, nam, vam. Like me and te, these little words go second: Ana mi piše.",
      T("Croatian has two words for *me*. **me** is the accusative, for the object. **mi** is DL, and it means *to me*. You need it when someone writes, gives or shows you something:",
        table=[["Ana **me** čeka.", "is waiting for **me**"], ["Ana **mi** piše.", "is writing **to me**"]],
        de="Sie wartet auf **mich**, sie schreibt **mir**: me is mich, mi is mir.",
        q=Q("*davati* is to give. Ana ___ daje knjigu.", ["mi", "me"], "mi", "She gives it *to* me, so it's DL: mi. It's the same case as in Pišem mam**i**.", en="Ana is giving me a book."),
        more=[
            M("The third time you meet DL", "Being somewhere, giving to someone, and now the little words. It's always the same case: *Ana piše **Ivanu***, to Ivan, and *Ana **mu** piše*, to him."),
            M("Latin and German", table=[["me", "me", "mich"], ["mi", "mihi", "mir"], ["te", "te", "dich"], ["ti", "tibi", "dir"]]),
        ]),
      T("*To you* is **ti**. So mi and ti have two meanings each, because they're also *we* and *you*. Look at the place: *to me* and *to you* never stand first in a sentence.",
        table=[["me", "**mi**", "to me"], ["te", "**ti**", "to you (a friend)"]],
        q=Q("*Ti mi pišeš.* Who is writing?", ["you", "I", "we"], "you", "ti stands first and the verb ends in -š: *you* are writing, *to me*."),
        more=[
            M("Two clues", "To sort out *mi* and *ti*, look at the **verb** first: -š means that *you* are doing it. Then look at the **place**: the subject may come first, the little word never does."),
        ]),
      BITE,
      T("*To us* is **nam**. *To you* is **vam**, for several people or politely for one. Compare them with nas and vas, only the last letter changes:",
        table=[["na**s**", "na**m**", "to us"], ["va**s**", "va**m**", "to you (polite, several)"]],
        q=Q("Baka ___ peče kolač. (us)", ["nam", "nas"], "nam", "She's baking it *for* us, so to speak *to* us: nam.", en="Grandma is baking us a cake."),
        more=[
            M("A pattern to hold on to", "**-s** for the object, **-m** for the receiver. The m is the same one as in German *ihm* and *dem*, and as in *star**om***."),
        ]),
      T("Thanks go *to* someone, so *thank you* has DL in it: **Hvala ti** to a friend, **Hvala Vam** to everyone else.",
        q=Q("A stranger helps you. You say:", ["Hvala Vam!", "Hvala ti!"], "Hvala Vam!", "Polite: Vam. In letters, the capital V shows respect."),
        more=[
            M("Thanks for something, to someone", "Now you can put it all together: *Hvala ti na kavi.* Thank you for the coffee. ti says who gets the thanks, na what they're for."),
        ]),
      goal="Say who helps you"),
    P("to-him", "To him, to her, to them", "In DL, him is mu, her is joj, them is im. They go second too: Ivan joj piše.",
      T("*To him* is **mu**, and *to her* is **joj**. They go second, like all little words:",
        table=[["ga", "**mu**", "to him"], ["ju", "**joj**", "to her"]],
        de="**ihm** and **ihr**: mu and joj.",
        q=Q("Ivan is in love with Ana. Ivan ___ piše.", ["joj", "mu"], "joj", "He writes *to her*: joj.", en="Ivan is writing to her."),
        more=[
            M("Where the adjective endings come from", "Look closely: **ga** is hiding in *velik**og**a*, **mu** in *velik**omu***, **joj** in *velik**oj***. Long ago, these little words were stuck onto the adjectives. That's why adjectives and nouns have different endings today."),
            M("Masculine and neuter together", "**mu** is *to him* and *to it*. Only the feminine has its own form, once again."),
        ]),
      BITE,
      T("For several people, the accusative is **ih**, *them*, and DL is **im**, *to them*. Both are the same for men, women and cats:",
        table=[["Čekam **ih**.", "I'm waiting for them."], ["Pišem **im**.", "I'm writing to them."]],
        q=Q("*I'm helping them.* Pomažem ___.", ["im", "ih"], "im", "You remember: pomagati is helping *to* someone. So im, like ihnen."),
        more=[
            M("All of them in one place", table=[["", "A and G", "DL"], ["ja", "me", "mi"], ["ti", "te", "ti"], ["on, ono", "ga", "mu"], ["ona", "ju, je", "joj"], ["mi", "nas", "nam"], ["vi", "vas", "vam"], ["oni, one", "ih", "im"]]),
        ]),
      goal="Talk about others"),
    P("two", "I'm sending it to you", "With two little words, the person comes first, then the thing: Šaljem ti ga.",
      T("Two little words in one sentence both go second, and always in the same order. First comes the person who gets something (**DL**), then the thing (**accusative**):",
        table=[["Šaljem **ti** poklon.", "I'm sending you a present."], ["Šaljem **ti ga**.", "I'm sending it to you."]],
        q=Q("*Ana is giving it to me.* (the present) Ana ___ daje.", ["mi ga", "ga mi"], "mi ga", "First the person who gets it, then the thing: mi ga."),
        more=[
            M("Which one may not come first", "Neither. Even two or three little words wait for a real word in front of them: *Danas **ti ga** šaljem*, I'm sending it to you today. They move as a block, always in the same order."),
            M("The other way round in German", "*Ich schicke **es dir***: thing first. In Croatian, it's always the person: *Šaljem **ti ga***."),
        ]),
      T("The word for the thing copies its gender, as always. **poklon** is ga, **knjiga** is ju, and several things are ih.",
        q=Q("*knjiga*: Dajem ti ___.", ["ju", "ga"], "ju", "knjiga is feminine: ju. Some people say je instead.", en="I'm giving it to you."),
        more=[
            M("The full queue", "If more little words meet, they line up like this:",
              table=[["1", "li", "question word, later"], ["2", "sam, si, smo, ste", "am, are"], ["3", "mi, ti, mu, joj …", "to whom"], ["4", "me, te, ga, ju …", "whom"], ["5", "se", ""], ["6", "je", "is"]]),
        ]),
      goal="Hand something over"),
    P("evo", "Here it is! evo", "evo is here is, when something turns up. It takes the genitive: Evo kave! Evo me!",
      T("**evo** is *here is*. You say it when something turns up, or when you hand it over. The noun after it stands in the genitive:",
        table=[["kava", "**Evo** kav**e**!", "Here's the coffee!"], ["ključ", "**Evo** ključ**a**!", "Here's the key!"]],
        q=Q("The bus is coming around the corner. Evo ___!", ["autobusa", "autobus"], "autobusa", "evo takes the genitive: autobus**a**.", en="Here's the bus!"),
        more=[
            M("Three distances again", "**evo** is for things close by, **eto** for things near the other person, **eno** for things over there. It's the family of *ovaj, taj, onaj*. evo is by far the most useful."),
            M("Not to your boss", "When you hand someone their coffee, *Evo kave!* is warm and casual. To a customer or a stranger, say *Izvolite*."),
        ]),
      BITE,
      T("It works for people too. In the genitive, **me, te, ga, nas, vas** and **ih** look the same as in the accusative, so you know them all:",
        table=[["Evo **me**!", "Here I am!"], ["Evo **ga**!", "Here he is!"], ["Evo **ih**!", "Here they are!"]],
        q=Q("You and Ana arrive at last. You call:", ["Evo nas!", "Evo nam!"], "Evo nas!", "Here we are: nas."),
        more=[
            M("On the phone, at the door", "**Evo me!** is what Croatians call when somebody is waiting for them. It means *I'm here* or *I'm on my way, just a second*."),
        ]),
      T("Only *her* is different. In the genitive it's always **je**, never ju. So when Ana turns up, you say **Evo je!** Here she is!",
        q=Q("*Gdje je mačka?* Just then she walks in. You say:", ["Evo je!", "Evo ga!"], "Evo je!",
            "mačka is feminine, so it's *her*: je. This je isn't *is*."),
        more=[
            M("Accusative or genitive?", "For all the others, you can't tell the two apart: *me, te, ga, nas, vas, ih*. Only *her* shows it, with ju or je in the accusative and only **je** in the genitive."),
        ]),
      goal="Say \"here you go\""),
    P("nema", "There's no bread: nema", "nema is there's no, and isn't here. It takes the genitive: Nema kruha. Nema Ane. Nema ga.",
      T("You know nema as *doesn't have*. If nobody is named, it means *there's no*. What's missing stands in the genitive:",
        table=[["kruh", "**Nema** kruh**a**.", "There's no bread."], ["mlijeko", "**Nema** mlijek**a**.", "There's no milk."]],
        q=Q("The shop is out of coffee: Nema ___.", ["kave", "kavu"], "kave", "What's missing stands in the genitive: kav**e**.", en="There's no coffee."),
        more=[
            M("Why the genitive?", "Think of it as *nothing of it*. An amount of zero is still an amount, and amounts take the genitive."),
            M("And there is?", "The positive version is **ima**: *Ima kave* is *there's coffee*. Spanish *hay* and French *il y a* also use a form of *have* for this."),
        ]),
      T("The most useful one: **Nema problema!** No problem!",
        q=Q("*Danas nema škole.* What do the children do?", ["They stay at home.", "They go to school."], "They stay at home.", "There's no school today."),
        more=[
            M("Another one to know", "**Nema veze!** is *It doesn't matter* or *Never mind*. Word for word, it's *there's no connection*. You'll hear it as an answer to an apology."),
        ]),
      BITE,
      T("If you say it about a person, they aren't here. They stand in the genitive as well:",
        table=[["**Nema** Ivan**a**.", "Ivan isn't here."], ["**Nema** ga.", "He isn't here."], ["**Nema** ih.", "They aren't here."]],
        q=Q("*Gdje je Ana?* You look around. ___", ["Nema je.", "Nije je."], "Nema je.", "She isn't here: nema, and *her* is je, as after evo."),
        more=[
            M("One sentence, two meanings", "*Nema ga* can be *He isn't here* or *He doesn't have it*. To be clear, people put the person in front for the first: *Ivana nema*. Usually the situation decides."),
            M("It works for things as well", "*Nema moje knjige* is *My book isn't here*. English has nothing quite like *there's no my book*."),
        ]),
      goal="Say what's missing"),
    P("understand", "I don't understand", "razumjeti (razumije) is to understand: Ne razumijem. Ne razumijem te.",
      T("**razumjeti (razumije)** is to understand. The person you don't understand is a normal object, in the accusative:",
        table=[["**Ne razumijem.**", "I don't understand."], ["Ne razumijem **te**.", "I don't understand you."]],
        q=Q("A polite *you*: Ne razumijem ___.", ["vas", "vam"], "vas", "You understand *someone*, not *to* someone: vas, like te.", en="I don't understand you."),
        more=[
            M("An odd one in -jeti", "Most verbs in -jeti end in -i, but razumjeti has **razumije**, with every letter spoken: *ra-zu-mi-ye*. Only a few verbs do this."),
            M("shvaćati", "There's a second verb, **shvaćati**: to *grasp* an idea. If the line is bad or a word is new to you, use *razumjeti*. If you hear every word but don't get the point, *Ne shvaćam* fits."),
        ]),
      T("It works for questions, films and languages too: **Ne razumijem pitanje.**",
        q=Q("*Do you understand me?* (to a friend)", ["Razumiješ me?", "Razumijem te?"], "Razumiješ me?", "-š is you, me is me."),
        more=[
            M("Phrases for a rainy day", table=[["Ne razumijem.", "I don't understand."], ["Ne znam tu riječ.", "I don't know that word."], ["Kako se to kaže na hrvatskom?", "How do you say that in Croatian?"]]),
        ]),
      goal="Say you don't get it"),
], {
    "title": "Little words",
    "paragraphs": [
        "There are three jobs: the one who does it (ja, N), the one it happens to (me, A), and the one who gets it (mi, DL).",
        "me, te, ga and mi, ti, mu always stand second. With two of them, the getter comes first: Šaljem ti ga.",
        "mi and ti each have two meanings. First in the sentence they're we and you, later on they're to me and to you.",
        "evo (here is) and nema (there's no) take the genitive: Evo kave! Nema kruha. With them, her is je.",
        "After words like kod, od or za, Croatian uses longer forms (kod mene). They come later.",
    ],
    "table": {"head": ["", "N: who", "A: whom", "DL: to whom"], "rows": [
        ["I", "ja", "me", "mi"], ["you", "ti", "te", "ti"], ["he, it", "on", "ga", "mu"], ["she", "ona", "ju", "joj"],
        ["we", "mi", "nas", "nam"], ["you", "vi", "vas", "vam"], ["they", "oni", "ih", "im"]]},
    "examples": ["Ana mi piše.", "Šaljem ti ga.", "Evo me!", "Nema kruha."],
}, [
    S("Ana mi piše.", "Ana is writing to me.", "to-me", pick=("mi", ["mi", "me", "ti"]), mean=["Ana is waiting for me."]),
    S("Pišem ti.", "I'm writing to you. (to a friend)", "to-me", pick=("ti", ["ti", "te", "mi"]), mean=["You're writing to me. (to a friend)"], wrong=["te", "Pišeš"]),
    S("Ivan mi pomaže.", "Ivan is helping me.", "to-me", pick=("mi", ["mi", "me", "ti"]), mean=["I'm helping Ivan."]),
    S("Ana ti daje ključ.", "Ana is giving you the key. (to a friend)", "to-me", pick=("ti", ["ti", "te", "mi"]), mean=["Ana is giving me the key."]),
    S("Ti mi uvijek pomažeš.", "You always help me. (to a friend)", "to-me", pick=("mi", ["mi", "me", "te"]), alt=["Uvijek mi pomažeš."], mean=["I always help you. (to a friend)"]),
    S("Baka nam peče kolač.", "Grandma is baking us a cake.", "to-me", bite=2, pick=("nam", ["nam", "nas", "vam"]), mean=["Grandma is baking me a cake."]),
    S("Pomažem vam.", "I'm helping you. (polite)", "to-me", bite=2, pick=("vam", ["vam", "vas", "nam"]), mean=["You're helping me. (polite)"], wrong=["vas", "Pomaže"]),
    S("Tata nam pjeva pjesmu.", "Dad is singing us a song.", "to-me", bite=2, pick=("nam", ["nam", "nas", "vam"]), mean=["Dad is singing you a song. (polite)"]),
    S("Hvala Vam na pomoći!", "Thank you for your help! (polite)", "to-me", bite=2, pick=("pomoći", ["pomoći", "pomoć"]), wrong=["ti"], mean=["Thank you for your help! (to a friend)"]),
    S("Hvala ti na kavi!", "Thank you for the coffee! (to a friend)", "to-me", bite=2, pick=("kavi", ["kavi", "kavu", "kave"]), wrong=["Vam"], mean=["Thank you for the coffee! (polite)"]),
    # Him, her
    S("Ivan joj piše.", "Ivan is writing to her.", "to-him", pick=("joj", ["joj", "ju", "mu"]), mean=["Ivan is writing to him."]),
    S("Ana mu pomaže.", "Ana is helping him.", "to-him", pick=("mu", ["mu", "ga", "joj"]), mean=["Ana is helping her."]),
    S("Dajem joj knjigu.", "I'm giving her a book.", "to-him", pick=("joj", ["joj", "ju", "mu"]), mean=["She's giving me a book."]),
    S("Pas mu pripada.", "The dog belongs to him.", "to-him", pick=("mu", ["mu", "ga", "joj"]), mean=["The dog belongs to her."]),
    S("Goran joj šalje poruku.", "Goran is sending her a message.", "to-him", pick=("joj", ["joj", "ju", "mu"]), mean=["Goran is sending him a message."]),
    # Them
    S("Vidim ih.", "I can see them.", "to-him", bite=2, pick=("ih", ["ih", "im", "ga"]), mean=["I can see him."], wrong=["im", "Vidi"]),
    S("Ana ih čeka.", "Ana is waiting for them.", "to-him", bite=2, pick=("ih", ["ih", "im", "ju"]), mean=["Ana is waiting for him."]),
    S("Pomažemo im.", "We're helping them.", "to-him", bite=2, pick=("im", ["im", "ih", "joj"]), mean=["We're helping her."], wrong=["ih", "Pomaže"]),
    S("Ne poznajem ih.", "I don't know them.", "to-him", bite=2, pick=("ih", ["ih", "im", "ju"]), mean=["I don't know her."]),
    S("Baka im daje kolač.", "Grandma is giving them some cake.", "to-him", bite=2, pick=("im", ["im", "ih", "mu"]), mean=["Grandma is giving him some cake."]),
    # Two in a row
    S("Šaljem ti ga.", "I'm sending it to you. (the present, to a friend)", "two", pick=("ga", ["ga", "ju", "ih"]), mean=["You're sending it to me. (the present, to a friend)"]),
    S("Ana mi ga daje.", "Ana is giving it to me. (the present)", "two", pick=("mi", ["mi", "me", "ti"]), mean=["I'm giving it to Ana. (the present)"]),
    S("Dajem ti ju.", "I'm giving it to you. (the book, to a friend)", "two", pick=("ju", ["ju", "ga", "ih"]), alt=["Dajem ti je."], mean=["You're giving it to me. (the book, to a friend)"]),
    S("Ivan joj ga čita.", "Ivan is reading it to her. (the letter)", "two", pick=("joj", ["joj", "ju", "mu"]), mean=["Ivan is reading it to him. (the letter)"]),
    S("Baka nam ih daje.", "Grandma is giving them to us.", "two", pick=("nam", ["nam", "nas", "vam"]), mean=["Grandma is giving them to you. (polite)"]),
    # evo
    S("Evo kave!", "Here's the coffee!", "evo", pick=("kave", ["kave", "kavu", "kava"]), mean=["There's no coffee!"], wrong=["kava", "Ovo"]),
    S("Evo ključa!", "Here's the key!", "evo", pick=("ključa", ["ključa", "ključ", "ključu"]), mean=["Where's the key?"], wrong=["ključ", "Ovo"]),
    S("Evo našeg autobusa!", "Here's our bus!", "evo", pick=("našeg", ["našeg", "naš", "našem"]), mean=["That's our bus!"]),
    S("Evo tvoje torbe!", "Here's your bag! (to a friend)", "evo", pick=("tvoje", ["tvoje", "tvoju", "tvoja"]), mean=["That's my bag!"]),
    S("Evo me!", "Here I am!", "evo", bite=2, pick=("me", ["me", "mi", "ja"]), mean=["Here you are! (to a friend)"], wrong=["mi", "te"]),
    S("Evo ga!", "Here he is!", "evo", bite=2, pick=("ga", ["ga", "mu", "ju"]), mean=["Here she is!"], wrong=["mu", "ih"]),
    S("Evo nas!", "Here we are!", "evo", bite=2, pick=("nas", ["nas", "nam", "mi"]), mean=["Here they are!"], wrong=["nam", "ih"]),
    S("Evo je!", "Here she is!", "evo", bite=2, pick=("je", ["je", "ga", "joj"]), mean=["Here he is!"], wrong=["ga", "joj"], sense=HER),
    # nema
    S("Nema kruha.", "There's no bread.", "nema", pick=("kruha", ["kruha", "kruh", "kruhu"]), mean=["The bread isn't fresh."], wrong=["kruh", "Nije"], sense=NEMA),
    S("Nema mlijeka.", "There's no milk.", "nema", pick=("mlijeka", ["mlijeka", "mlijeko", "mlijeku"]), mean=["Here's the milk."], wrong=["mlijeko", "Nije"], sense=NEMA),
    S("Nema problema!", "No problem!", "nema", pick=("problema", ["problema", "problem", "problemu"]), mean=["I have a problem!"], wrong=["problem", "Nije"], sense=NEMA),
    S("Danas nema škole.", "There's no school today.", "nema", pick=("škole", ["škole", "školu", "škola"]), alt=["Nema danas škole."], mean=["The school is new."], sense=NEMA),
    S("U gradu nema snijega.", "There's no snow in the city.", "nema", pick=("snijega", ["snijega", "snijeg", "snijegu"]), alt=["Nema snijega u gradu."], mean=["It's snowing in the city."], sense=NEMA),
    S("Nema Ivana.", "Ivan isn't here.", "nema", bite=2, pick=("Ivana", ["Ivana", "Ivan", "Ivanu"]), mean=["Ivan is here."], wrong=["Ivan", "Nije"], alt=["Ivan nije ovdje."], sense=NEMA),
    S("Nema ga.", "He isn't here.", "nema", bite=2, pick=("ga", ["ga", "mu", "ih"]), mean=["They aren't here."], wrong=["mu", "ih"], alt=["Nije ovdje.", "On nije ovdje."], sense=NEMA),
    S("Nema ih.", "They aren't here.", "nema", bite=2, pick=("ih", ["ih", "im", "ga"]), mean=["She isn't here."], wrong=["im", "Nije"], sense=NEMA),
    S("Danas je nema.", "She isn't here today.", "nema", bite=2, pick=("je", ["je", "ga", "joj"]), mean=["He isn't here today."], alt=["Nema je danas.", "Ona danas nije ovdje."], sense={**NEMA, **HER}),
    # razumjeti
    S("Ne razumijem.", "I don't understand.", "understand", pick=("razumijem", ["razumijem", "razumiješ", "razumije"]), mean=["I don't know."], wrong=["Nije", "razumije"]),
    S("Ne razumijem te.", "I don't understand you. (to a friend)", "understand", pick=("te", ["te", "ti", "me"]), mean=["You don't understand me. (to a friend)"]),
    S("Ne razumijem pitanje.", "I don't understand the question.", "understand", pick=("razumijem", ["razumijem", "razumije"]), mean=["She doesn't understand the question."]),
    S("Razumiješ me?", "Do you understand me? (to a friend)", "understand", pick=("me", ["me", "mi", "te"]), alt=["Razumiješ li me?"], mean=["Do you see me? (to a friend)"], wrong=["mi", "Razumijem"]),
    S("Ana razumije njemački.", "Ana understands German.", "understand", pick=("razumije", ["razumije", "razumijem", "razumiješ"]), mean=["Ana speaks German."]),
    # Practice
    X("Ana mi pere kosu.", "Ana is washing my hair.", "to-me", pick=("mi", ["mi", "me"]), mean=["I'm washing Ana's hair."]),
    X("Mama im kuha ručak.", "Mom is cooking them lunch.", "to-him", bite=2, pick=("im", ["im", "ih"]), mean=["Mom is cooking us lunch."]),
    X("Danas ti ga ne dajem.", "Today I'm not giving it to you. (the key, to a friend)", "two", pick=("ti", ["ti", "te"]), mean=["Today you're not giving it to me. (the key, to a friend)"]),
    X("Evo pisma od moje sestre!", "Here's a letter from my sister!", "evo", pick=("pisma", ["pisma", "pismo"]), mean=["Here's a letter for my sister!"]),
    X("Nema mog brata.", "My brother isn't here.", "nema", bite=2, pick=("mog", ["mog", "moj"]), mean=["I don't have a brother."], alt=["Moj brat nije ovdje."], sense=NEMA),
    X("Nema ga doma.", "He isn't at home.", "nema", bite=2, pick=("ga", ["ga", "mu"]), mean=["She isn't at home."], alt=["Nije doma.", "On nije doma.", "Nema ga kod kuće."], sense=NEMA),
    X("Ne razumijemo ovaj film.", "We don't understand this movie.", "understand", pick=("razumijemo", ["razumijemo", "razumijem"]), mean=["We don't like this movie."]),
    X("Šaljem vam našu novu adresu.", "I'm sending you our new address. (polite)", "to-me", bite=2, pick=("vam", ["vam", "vas"]), mean=["I'm sending you their new address. (polite)"]),
    # Two sentences in one
    J("Razumijem hrvatski, ali ga ne govorim dobro.", "I understand Croatian, but I don't speak it well.", "understand", "Razumijem hrvatski.", "Ne govorim ga dobro.", pick=("ga", ["ga", "mu", "ju"]), alt=["Razumijem hrvatski, ali ne govorim dobro.", "Razumijem hrvatski, ali ga ne govorim baš dobro."], mean=["I speak Croatian, but I don't understand it well."],
      form="hrvatski is masculine, so *it* is **ga**."),
    J("Ne pijem kavu jer nema mlijeka.", "I'm not drinking coffee because there's no milk.", "nema", "Ne pijem kavu.", "Nema mlijeka.", pick=("mlijeka", ["mlijeka", "mlijeko", "mlijeku"]), mean=["I'm not drinking milk because there's no coffee."], sense=NEMA),
    J("Ivan mi piše, ali ga ne razumijem.", "Ivan writes to me, but I don't understand him.", "understand to-me", "Ivan mi piše.", "Ne razumijem ga.", pick=("mi", ["mi", "me", "ja"]), mean=["I write to Ivan, but he doesn't understand me."],
      form="He writes *to* me, so DL: **mi**. *me* is the accusative: Ivan me čeka."),
], Story("Nema kolača", "There's no cake",
    L("ivan", "Baka, imaš kolač?", "Grandma, do you have any cake?"),
    L("baka", "Nema kolača.", "There's no cake.", sense=NEMA,
      ask=("What's the problem?", ["The cake is gone.", "The cake is bad."], "The cake is gone.", "**Nema** kolač**a**: there isn't any.")),
    L("ana", "Ne razumijem. Tvoj kolač je uvijek na stolu!", "I don't understand. Your cake is always on the table!"),
    L("ivan", "A gdje je Fleka? Nema ga!", "And where's Fleka? He isn't here!", sense=NEMA),
    L("ivana", "Evo ga! Spava u kuhinji.", "Here he is! He's sleeping in the kitchen.",
      ask=("Who has turned up?", ["Fleka", "the cake"], "Fleka", "Evo **ga**: here he is.")),
    L("baka", "Fleka, ja ti dajem ribu, a ti mi jedeš kolač!", "Fleka, I give you fish, and you eat my cake!",
      ask=("Who gets fish?", ["Fleka", "Grandma"], "Fleka", "ja **ti** dajem: I give *to you*.")),
    L(None, "Fleka ne razumije pitanje.", "Fleka doesn't understand the question."),
))

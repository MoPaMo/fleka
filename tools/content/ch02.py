"""EC 2: one-word sentences. He or she does it, I do it, verbs that change more, still and already."""
from fleka import (BITE, L, M, P, Q, S, Story, T, X, chapter, decoys, means, names, phrases, verbs)

verbs("""
čitati
kuhati
spavati
učiti
pjevati
plivati
piti pije
pisati piše
jesti jede
plesati pleše
plakati plače
trčati trči
sjediti
voziti
zijevati
""")
means("""
čitati: to read
kuhati: to cook
spavati: to sleep
učiti: to study, to learn
on: he
ona: she
pjevati: to sing
plivati: to swim
ja: I
piti: to drink
pisati: to write
jesti: to eat
plesati: to dance
plakati: to cry
trčati: to run
još: still
već: already
uvijek: always
sjediti: to sit
voziti: to drive
zijevati: to yawn
""")
phrases("još uvijek > još")
names("Ana", "Marko", "Ivana", "Goran", "Ivan", "Fleka")
decoys("""
on: ona
još: već
čita: spava
čitam: spavam
kuha: uči
kuham: učim
pjeva: pliva
pjevam: plivam
pije: jede
pijem: jedem
piše > čita
pišem > čitam
pleše: plače
plešem: plačem
trči > pleše
trčim > plešem
""")

CH = chapter(2, [
    P("pres3", "He or she does it", "For he, she or a name, take -ti off the dictionary form: čitati → čita.",
      T("In a dictionary, verbs end in **-ti**. For he, she or a name, take that -ti off, and you have the form you need:",
        table=[["čitati", "to read"], ["Ana **čita**.", "Ana is reading."], ["spavati", "to sleep"], ["Ana **spava**.", "Ana is sleeping."]],
        q=Q("*kuhati* is to cook. So: Marko ___.", ["kuha", "kuhati"], "kuha",
            "Take off -ti and you have the he/she form: kuhati → kuha. Easy Croatian calls it pres-3.", en="Marko is cooking."),
        more=[
            M("What dictionaries list", "The form in -ti is the **infinitive**, the *to* form, like Latin *legere*. Every Croatian dictionary files the verb under it."),
            M("Don't translate word for word", "English needs extra words where Croatian changes the ending. So a Croatian sentence is usually shorter:",
              table=[["Ana is sleeping.", "Ana spava.", "3 words, 2 words"], ["I am sleeping.", "Spavam.", "3 words, 1 word"]]),
            M("What's left is the verb", "Take off *-ti*, and in most cases you can use the rest just as it is. Words ending in *-ti* fill whole pages in a Croatian dictionary. A handful end in **-ći** instead, like *ići* (to go). Those have odd forms, and you learn them one by one."),
        ]),
      BITE,
      T("**Ana čita** is both *Ana is reading* and *Ana reads*. Croatian has just one present, and no extra word for *is* here.",
        de="Same as **Ana liest**.",
        q=Q("*Marko uči.* What can it mean?", ["Marko is studying, or he studies", "only: Marko is studying"],
            "Marko is studying, or he studies", "One form covers both."),
        more=[
            M("How do you tell them apart?", "The rest of the sentence does it. With a word like *now*, čita is *is reading*. With *every day*, it's *reads*. You'll learn those words soon. Until then, both translations are right.",
              "English is the odd one out here: German, French and Croatian are happy with one form."),
        ]),
      T("*He* is **on**, *she* is **ona**. You only say them when it isn't clear who you mean.", examples=["On spava.", "Ona čita."],
        q=Q("She's sleeping.", ["Ona spava.", "On spava."], "Ona spava.", "ona is she, on is he."),
        more=[
            M("A verb can be a whole sentence", "**Spava.** is complete: *he's sleeping* or *she's sleeping*. Who it is follows from what you were talking about. Most languages work like this. English, German and French, which always want a pronoun, are the exceptions."),
            M("When on and ona do appear", "You say them to compare two people, or to point at someone: *On spava, ona čita.* He's sleeping, she's reading."),
        ]),
      goal="Say what Ana's doing"),
    P("pres1", "I do it", "For I, add -m to the he/she form: čita → čitam.",
      T("When *you* do it, start from the he/she form and add **-m**. That -m means *I*:",
        table=[["Ana čita.", "Ana is reading."], ["Čita**m**.", "I'm reading."], ["Ana spava.", "Ana is sleeping."], ["Spava**m**.", "I'm sleeping."]],
        q=Q("Ana kuha. And you? ___.", ["Kuham", "Kuha"], "Kuham", "The he/she form plus **-m** means I. Easy Croatian calls it pres-1.",
            en="I'm cooking."),
        more=[
            M("An old friend", "This **-m** is thousands of years old. It's the same m as in English *I a**m*** and in Latin *su**m***. Both come from the language that Croatian, English and Latin all descend from."),
            M("It nearly always works", "However odd the he/she form is, *I* is that form plus -m. In the whole language, only two verbs end in **-u** instead: *mogu* (I can) and *hoću* (I want). You'll meet them later."),
            M("Always go through the middle", "Don't jump from the dictionary straight to *I*. Take the he/she form first:",
              head=True, table=[["dictionary", "he, she", "I"], ["čitati", "čita", "čita**m**"], ["trčati (to run)", "trči", "trči**m**"], ["pisati (to write)", "piše", "piše**m**"]]),
            M("A typical slip", "*pisati* tempts you to say *pisam*. But the middle step is *piše*, so it's **pišem**."),
        ]),
      BITE,
      T("**ja** means *I*. But the **-m** already says that, so you leave ja out unless you want to stress it.",
        examples=["Ja čitam, Ana spava."],
        de="German always needs *ich*: **ich** lese. In Croatian, **čitam** is enough.",
        q=Q("What do you normally say for *I'm reading*?", ["Čitam.", "Ja čitam."], "Čitam.",
            "Ja čitam is right too, but it stresses that *you* are the one."),
        more=[
            M("What ja does to a sentence", table=[["Čitam.", "I'm reading. (the normal way)"], ["Ja čitam.", "*I'm* the one who's reading."]]),
            M("Why Croatian can do this", "Every person has an ending of its own, so the pronoun would say the same thing twice. Latin did it the same way: *lego*, without *ego*."),
        ]),
      goal="Say what you do"),
    P("irregular", "Verbs that change more", "Some he/she forms have to be learned: piti → pije, pisati → piše, jesti → jede. For I, add -m as always.",
      T("Some everyday verbs do more than drop -ti. You can't tell from the verb, so learn its he/she form along with it:",
        table=[["piti", "to drink", "Ana **pije**."], ["pisati", "to write", "Ana **piše**."], ["jesti", "to eat", "Ana **jede**."]],
        de="German has them too: essen, but sie **isst**.",
        q=Q("*I'm drinking.*", ["Pijem.", "Pitim."], "Pijem.", "Learn the he/she form, pije, and add -m as always: pijem."),
        more=[
            M("There is a pattern", "Verbs like these nearly always end in **-e** in the he/she form, and the consonant before it often turns soft in the same way:",
              table=[["s → **š**", "pi**s**ati → pi**š**e", "to write"], ["s → **š**", "ple**s**ati → ple**š**e", "to dance"], ["k → **č**", "pla**k**ati → pla**č**e", "to cry"], ["k → **č**", "ska**k**ati → ska**č**e", "to jump"]]),
            M("pije has two syllables", "Say *pi-ye*, and for I *pi-yem*. You hear every letter, because here ije is the end of the word, or has only the ending after it. In *mlijeko* (milk) it was one syllable."),
            M("Why the common ones?", "The words people use most keep their old shapes. English is the same: *go, went* and *eat, ate*, but *type, typed*. So you'll meet most of the odd verbs early, and later chapters bring fewer of them."),
        ]),
      BITE,
      T("Word cards show that form in brackets, as Easy Croatian does: **plesati (pleše)**. That's the one to build on.",
        table=[["plesati (pleše)", "to dance"], ["plakati (plače)", "to cry"], ["trčati (trči)", "to run"]],
        q=Q("*plakati (plače)*. How do you say *I'm crying*?", ["Plačem.", "Plakam."], "Plačem.", "The form in brackets plus -m."),
        more=[
            M("Only the vowel changes", "In a few verbs, the last vowel turns from a to **i**, and that's all. They often have a č, š, ž or j before it:",
              table=[["tr**č**ati", "tr**č**i", "to run"], ["le**ž**ati", "le**ž**i", "to lie, to be lying down"]]),
            M("Learn both forms", "It's tempting to remember only *pleše*. But you'll need the infinitive as well, because the past and the future are built from it. A pair like *plesati, pleše* is worth learning as one piece."),
            M("In Serbia and on the coast", "Some of these verbs look different elsewhere. That's good to know for songs and films:",
              table=[["pjevati (to sing)", "*pevati* in Serbia, *pivati* on the coast"], ["kuhati (to cook)", "*kuvati* in Serbia"], ["plesati (to dance)", "*igrati* in Serbia. In Croatia, that's *to play*"]]),
        ]),
      goal="Say you're eating"),
    P("jos-vec", "Still and already", "još is still, već is already. Both go right before the verb.",
      T("**još** is *still*, **već** is *already*. Both stand right before the verb:",
        table=[["Goran plače.", "Goran is crying."], ["Goran **još** plače.", "Goran is still crying."], ["Ana **već** spava.", "Ana is already sleeping."]],
        de="**noch** and **schon**: Goran weint noch, Ana schläft schon.",
        q=Q("Ana ___ jede.", ["već", "još"], "već", "already is već, still is još.", en="Ana is already eating."),
        more=[
            M("još uvijek", "You'll often hear **još uvijek** instead of još: *Ana još uvijek spava.* It's a bit stronger, *still sleeping, even now*. On its own, *uvijek* means *always*, so the pair is put together just like German **immer noch**."),
            M("Can they stand elsewhere?", "Yes. Croatian word order is fairly free, and later you'll see već at the beginning of a sentence. Right before the verb is the place that always sounds natural."),
            M("Both at work", table=[["Ana spava.", "Ana is sleeping."], ["Ana **već** spava.", "She is already: sooner than you thought."], ["Ana **još** spava.", "She still is: longer than you thought."]]),
        ]),
      goal="Say \"still\" and \"already\""),
], {
    "title": "First sentences",
    "paragraphs": [
        "The present tense is one word: čita is both is reading and reads.",
        "For he, she or a name, take -ti off the dictionary form. For I, add -m to that. Croatian usually leaves out ja, on and ona.",
        "Some verbs have a he/she form you have to learn. Word cards show it in brackets: pisati (piše).",
        "Easy Croatian calls the dictionary form inf, the he/she form pres-3 and the I form pres-1.",
    ],
    "table": {"head": ["to ...", "he, she", "I"], "rows": [
        ["čitati", "čita", "čitam"], ["učiti", "uči", "učim"], ["trčati", "trči", "trčim"],
        ["jesti", "jede", "jedem"], ["pisati", "piše", "pišem"], ["piti", "pije", "pijem"]]},
    "examples": ["Ana čita.", "Čitam.", "Marko piše.", "Ana već spava."],
}, [
    # He or she does it
    S("Ana čita.", "Ana is reading.", "pres3", pick=("čita", ["čita", "čitam", "čitati"]), mean=["I'm reading."]),
    S("Marko kuha.", "Marko is cooking.", "pres3", chip=("kuh", "a", ["a", "am", "ati"]), mean=["I'm cooking."]),
    S("Ivana spava.", "Ivana is sleeping.", "pres3", pick=("spava", ["spava", "spavam", "spavati"])),
    S("Goran uči.", "Goran is studying.", "pres3", pick=("uči", ["uči", "učim", "učiti"])),
    S("Marko spava.", "Marko is sleeping.", "pres3", chip=("spav", "a", ["a", "am", "ati"])),
    S("On spava.", "He's sleeping.", "pres3", bite=2, pick=("On", ["On", "Ona"]), mean=["She's sleeping."]),
    S("Ona čita.", "She's reading.", "pres3", bite=2, pick=("Ona", ["Ona", "On"]), mean=["He's reading."], alt=["Čita."]),
    S("On kuha.", "He's cooking.", "pres3", bite=2, mean=["She's cooking."], alt=["Kuha."]),
    S("Ona uči.", "She's studying.", "pres3", bite=2, mean=["He's studying."], alt=["Uči."]),
    # I do it
    S("Čitam.", "I'm reading.", "pres1", pick=("Čitam", ["Čitam", "Čita", "Čitati"])),
    S("Kuham.", "I'm cooking.", "pres1", chip=("Kuha", "m", ["m", "ti"])),
    S("Učim.", "I'm studying.", "pres1", pick=("Učim", ["Učim", "Uči", "Učam"])),
    S("Spavam.", "I'm sleeping.", "pres1", chip=("Spava", "m", ["m", "ti"])),
    S("Marko pjeva.", "Marko is singing.", "pres1", chip=("pjev", "a", ["a", "am", "ati"]), mean=["I'm singing."]),
    S("Pjevam.", "I'm singing.", "pres1", pick=("Pjevam", ["Pjevam", "Pjeva", "Pjevati"])),
    S("Ivana pliva.", "Ivana is swimming.", "pres1", pick=("pliva", ["pliva", "plivam", "plivati"]), mean=["I'm swimming."]),
    S("Plivam.", "I'm swimming.", "pres1", chip=("Pliva", "m", ["m", "ti"])),
    S("Ja čitam, Ana spava.", "I'm reading, Ana is sleeping.", "pres1", bite=2, mean=["Ana is reading, I'm sleeping."],
      alt=["Ja čitam, a Ana spava."]),
    S("Ja kuham, Marko uči.", "I'm cooking, Marko is studying.", "pres1", bite=2, mean=["Marko is cooking, I'm studying."],
      alt=["Ja kuham, a Marko uči."]),
    X("Ja pjevam, on spava.", "I'm singing, he's sleeping.", "pres1", bite=2, mean=["He's singing, I'm sleeping."],
      alt=["Ja pjevam, a on spava."]),
    # Verbs that change more
    S("Ana jede.", "Ana is eating.", "irregular", pick=("jede", ["jede", "jesti", "jedem"])),
    S("Marko piše.", "Marko is writing.", "irregular", pick=("piše", ["piše", "pisa", "pisati"])),
    S("On pije.", "He's drinking.", "irregular", pick=("pije", ["pije", "piti", "pijem"]), alt=["Pije."], mean=["I'm drinking."]),
    S("Jedem.", "I'm eating.", "irregular pres1", pick=("Jedem", ["Jedem", "Jede", "Jesti"])),
    S("Pišem.", "I'm writing.", "irregular pres1", pick=("Pišem", ["Pišem", "Pisam", "Piše"])),
    S("Pijem.", "I'm drinking.", "irregular pres1", pick=("Pijem", ["Pijem", "Pije", "Pim"])),
    S("Ona jede.", "She's eating.", "irregular", alt=["Jede."], mean=["He's eating."]),
    S("Ivana pleše.", "Ivana is dancing.", "irregular", bite=2, pick=("pleše", ["pleše", "plesa", "plesati"])),
    S("Goran plače.", "Goran is crying.", "irregular", bite=2, pick=("plače", ["plače", "plaka", "plakati"])),
    S("Plešem.", "I'm dancing.", "irregular pres1", bite=2, chip=("Pleš", "em", ["em", "am", "e"])),
    S("Trčim.", "I'm running.", "irregular pres1", bite=2, pick=("Trčim", ["Trčim", "Trčam", "Trči"])),
    S("On plače.", "He's crying.", "irregular", bite=2, alt=["Plače."], mean=["She's crying."]),
    S("Ona trči.", "She's running.", "irregular", bite=2, alt=["Trči."], pick=("trči", ["trči", "trča", "trčati"])),
    # Still and already
    S("Ana već spava.", "Ana is already sleeping.", "jos-vec", pick=("već", ["već", "još"]), mean=["Ana is still sleeping."]),
    S("Goran još plače.", "Goran is still crying.", "jos-vec", pick=("još", ["još", "već"]), mean=["Goran is already crying."]),
    S("Još spavam.", "I'm still sleeping.", "jos-vec pres1", pick=("Još", ["Još", "Već"]), mean=["I'm already sleeping."],
      alt=["Ja još spavam."]),
    S("Ona već trči.", "She's already running.", "jos-vec", wrong=["još"], alt=["Već trči."], mean=["She's still running."]),
    S("Marko još kuha.", "Marko is still cooking.", "jos-vec", pick=("još", ["još", "već"]), mean=["Marko is already cooking."]),
    S("Već jedem.", "I'm already eating.", "jos-vec irregular", wrong=["Još", "jede"], mean=["I'm still eating."], alt=["Ja već jedem."]),
    S("Goran još uči.", "Goran is still studying.", "jos-vec", wrong=["već"], mean=["Goran is already studying."]),
    X("Ana već sjedi.", "Ana is already sitting.", "jos-vec", wrong=["još"], mean=["Ana is still sitting."]),
    X("Ana još uvijek pleše.", "Ana is still dancing.", "jos-vec irregular", alt=["Ana još pleše."], wrong=["već"],
      note="još uvijek is a stronger još: *still*.", mean=["Ana is already dancing."]),
    X("Još pišem.", "I'm still writing.", "jos-vec irregular", wrong=["Već", "piše"], alt=["Ja još pišem."], mean=["I'm already writing."]),
    X("Ivana već pjeva.", "Ivana is already singing.", "jos-vec", wrong=["još"], mean=["Ivana is still singing."]),
    # More verbs
    X("Goran zijeva.", "Goran is yawning.", "pres3", pick=("zijeva", ["zijeva", "zijevam", "zijevati"])),
    X("Goran vozi.", "Goran is driving.", "pres3", pick=("vozi", ["vozi", "vozim", "voziti"])),
    X("Vozim.", "I'm driving.", "pres1", pick=("Vozim", ["Vozim", "Vozi", "Voziti"])),
    X("Ana sjedi.", "Ana is sitting.", "pres3", chip=("sjed", "i", ["i", "im", "iti"])),
    X("On zijeva, ona spava.", "He's yawning, she's sleeping.", "pres3", bite=2, mean=["She's yawning, he's sleeping."],
      alt=["On zijeva, a ona spava."]),
], Story("Fleka", "Fleka the dog",
    L(None, "Ana čita. Ivan kuha.", "Ana is reading. Ivan is cooking."),
    L("ana", "Ivan još kuha. Ja čitam.", "Ivan is still cooking. I'm reading.",
      ask=("What is Ana doing?", ["reading", "cooking", "still sleeping"], "reading", "Ja čitam: I'm reading.")),
    L(None, "Goran već jede.", "Goran is already eating."),
    L(None, "Marko još spava.", "Marko is still sleeping.",
      ask=("Who is asleep?", ["Marko", "Goran", "Ivan"], "Marko", "Marko još spava: Marko is still sleeping.")),
    L(None, "Fleka trči. Fleka jede.", "Fleka is running. Fleka is eating."),
    L(None, "Goran plače.", "Goran is crying.",
      ask=("What probably happened?", ["Fleka is eating Goran's food.", "Goran can't sleep.", "Fleka is crying too."],
           "Fleka is eating Goran's food.", "Goran was eating. Now Fleka jede, and Goran plače.")),
))

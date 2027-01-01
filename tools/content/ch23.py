"""EC 23: I'm cold, I'm bored, how do you feel; I need, I miss you, I've had enough."""
from fleka import (J, LEX, BITE, L, M, P, Q, S, Story, T, X, adj, chapter, decoys, means, noun_thing, senses, show, verbs)

verbs("""
osjećati
nedostajati nedostaje
""")
adj("dosadan", "dosadn", skip=("dosadno",))
adj("bolestan", "bolesn")
noun_thing("šećer", "šećera", "šećeru")
means("""
osjećati: to feel
nedostajati: to be missing
dosadan: boring
bolestan: ill
zabavno: fun
grozno: awful
žao: sorry
šećer: sugar
previše: too much
""")
show("""
osjećati: osjećati se (osjeća se)
dosadan: dosadan (dosadna)
bolestan: bolestan (bolesna)
""")
senses("""
dosta²: enough
loše²: sick, unwell
""")
decoys("""
zabavno: dosadno
žao > drago
grozno: odlično
previše: dosta
""")
ENOUGH = {"dosta": "dosta²"}
SICK = {"loše": "loše²"}

CH = chapter(23, [
    P("cold", "Ana is cold: Ani je hladno", "Who feels cold stands in DL: Ani je hladno. Hladno mi je. je never changes.",
      T("Croatian doesn't say *I'm cold* but *it's cold to me*. Start from **Hladno je** and add the person who feels it, in **DL**. The rest stays the same for everyone:",
        table=[["Hladno je.", "It's cold."], ["**Ani** je hladno.", "**Ana** is cold."], ["**Goranu** je vruće.", "**Goran** is hot."]],
        de="**Mir** ist kalt: Croatian and German agree here, and English is the odd one out.",
        q=Q("The dog is shivering. ___ je hladno.", ["Psu", "Pas"], "Psu", "It's cold *to the dog*: ps**u**. *Pas je hladan* would mean that he's cold to the touch.", en="The dog is cold."),
        more=[
            M("A sentence without a subject", "In *Ani je hladno*, nobody *does* anything, and nothing is in the nominative. That's why the verb is always **je**, even for *us* and *them*. The -o in hladno is the neuter you know from *Hladno je*."),
            M("The cold person", "*Hladna sam* exists, but it means that you're a cold person, or cold to the touch. German has the same trap: *Mir ist kalt* and *Ich bin kalt*."),
        ]),
      BITE,
      T("For *me, you, him* and the others, use the little DL words from the last chapter:",
        table=[["Hladno **mi** je.", "I'm cold."], ["Hladno **joj** je.", "She's cold."], ["Hladno **nam** je.", "We're cold."]],
        q=Q("*He's hot.* Vruće ___ je.", ["mu", "ga"], "mu", "It's hot *to him*: mu."),
        more=[
            M("Make it stronger", "All the words from chapter 8 fit in: *Jako mi je hladno* (I'm very cold), *Prevruće nam je* (we're too hot), *Malo joj je hladno* (she's a bit cold)."),
        ]),
      T("When little words meet, **je** comes last. The others stand before it: Hladno **mi je**. Često **mi je** hladno.",
        q=Q("*Today we're cold.* Danas ___ hladno.", ["nam je", "je nam"], "nam je", "je lets the others go first."),
        more=[
            M("je is an oddball", "All other forms of *to be* stand **before** the pronouns, only je stands after them. You'll need that for the past tense: *vidio **sam ga***, I saw him, but *vidio **ga je***, he saw him."),
        ]),
      goal="Say you're freezing"),
    P("bored", "I'm bored, I'm sorry", "Dosadno mi je is I'm bored. The same way: Zabavno mi je, Loše mi je (I feel sick), Žao mi je (I'm sorry).",
      T("Being bored or having fun works the same way. Something is boring or fun **to you**, so you stand in DL:",
        table=[["Dosadno **mi** je.", "I'm bored."], ["Zabavno **nam** je.", "We're having fun."]],
        q=Q("Careful: *dosadan* is boring. A man says *Dosadan sam.* What has he just said?", ["I'm boring.", "I'm bored."], "I'm boring.",
            "Poor man. *Bored* is Dosadno mi je: it's boring *to me*."),
        more=[
            M("It's your opinion", "In casual speech, any description can be made personal like this:",
              table=[["Knjiga je dosadna.", "The book is boring."], ["Knjiga **mi** je dosadna.", "I find the book boring."], ["Obitelj **mi** je važna.", "Family is important to me."]]),
            M("My favourite", "Croatian says *dearest to me* for this: *Ovo **mi** je najdraža knjiga.* This is my favourite book. You'll also hear *omiljena knjiga*."),
        ]),
      T("Being hungry, thirsty or tired is different. These are adjectives about **you**, with sam, as you learned them before: **Gladan sam. Umorna sam.**",
        q=Q("*I'm thirsty and hot.* (a man)", ["Žedan sam i vruće mi je.", "Žedno mi je i vruć sam."], "Žedan sam i vruće mi je.",
            "The weather can be hot, so vruće mi je. But nobody says *it's thirsty today*: Žedan sam."),
        more=[
            M("The test", "Can you say it about a room or about the weather? *Hladno je*, *dosadno je* and *vruće je* all work, so they go with mi. *Gladno je* doesn't, because only a person can be hungry."),
        ]),
      BITE,
      T("Two more phrases like Hladno mi je that you'll need often:",
        table=[["**Loše** mi je.", "I feel sick."], ["**Žao** mi je.", "I'm sorry to hear it."]],
        q=Q("Your friend's cat has run away. You say:", ["Žao mi je.", "Drago mi je."], "Žao mi je.", "I'm sorry. Drago mi je is *I'm glad*, and what you say when you meet someone."),
        more=[
            M("Sorry for what?", "**Žao mi je** is real regret or sympathy, like *Es tut mir leid*. If you bump into someone, say *Oprostite* (to a friend *Oprosti*), like *Excuse me*. You can add for whom you feel sorry: *Žao mi je Ivan**a***, in the genitive."),
        ]),
      goal="Say you're bored"),
    P("feel", "How do you feel?", "Kako se osjećaš? is how do you feel, Kako ti je na poslu? how are things for you at work. Osjećam se dobro.",
      T("**osjećati se (osjeća se)** is to feel, always with **se**. *How* you feel is a word in -o, like dobro:",
        table=[["Kako **se** osjećaš?", "How do you feel?"], ["Osjećam **se** dobro.", "I feel fine."]],
        de="Wie fühlst du **dich**? German needs its little word too.",
        q=Q("*Ana feels awful.*", ["Ana se osjeća grozno.", "Ana osjeća grozna."], "Ana se osjeća grozno.", "*How* she feels: the -o form, as in Ana pjeva dobro."),
        more=[
            M("Two ways to be tired", table=[["Umor**na** sam.", "says that you're a woman"], ["Osjećam se umorn**o**.", "doesn't"]]),
            M("Only for what's inside", "osjećati se is for how you are in yourself, in body or mind. For noise or heat around you, use the pattern with mi: *Vruće mi je*, not *Osjećam se vruće*."),
            M("Without se", "Alone, **osjećati** takes an object: *Osjećam hladnoću*, I can feel the cold."),
        ]),
      BITE,
      T("**Kako je** asks how things are somewhere. Add a person in DL, and you ask how things are *for them*:",
        table=[["Kako je na poslu?", "How are things at work?"], ["Kako **ti** je na poslu?", "How are things *for you* at work?"], ["Kako **ide**?", "How's it going?"]],
        q=Q("*How is your Croatian going?* (to a friend) Kako ___ ide hrvatski?", ["ti", "te"], "ti", "How does it go *for you*: ti."),
        more=[
            M("With and without the person", "*Kako je na poslu?* asks for news from work. *Kako **ti** je na poslu?* asks how you're coping there. That tiny word makes the question personal."),
            M("Kako ide?", "It's about how a thing is going, such as a job, a course or a plan: *Kako ti ide hrvatski?* A good answer: *Ide!*, *It's coming along!*"),
        ]),
      goal="Ask how someone feels"),
    P("need", "I need a glass: Treba mi", "Treba mi čaša also means I need a glass. The glass is the subject and stays in the nominative.",
      T("You know **Trebam čašu**, with the glass as the object. You'll often hear it the other way round: the glass *is needed to me*. Then the glass is the subject and stands in the nominative, and you stand in DL:",
        table=[["Trebam čaš**u**.", "I need a glass."], ["Treba **mi** čaš**a**.", "I need a glass."]],
        de="It's built like **Mir fehlt** ein Glas.",
        q=Q("Treba mi ___.", ["kava", "kavu"], "kava", "The coffee is the subject here, so it stays in the nominative: kav**a**.", en="I need a coffee."),
        more=[
            M("Which one do people use?", "Both, and *Treba mi* perhaps a little more. In Serbia, it's the usual way. Because the thing is the subject, the verb follows it. With several things, that changes the ending, as you'll see in chapter 25."),
            M("Where the little words go", "*Treba mi čaša. Čaša mi treba. Danas mi treba čaša.* mi stays second whatever you begin with."),
        ]),
      T("Names stand in DL too: **Ani** treba odmor. Ana needs a rest.",
        q=Q("*What do you need?* (to a friend) Što ___ treba?", ["ti", "te"], "ti", "What is needed *to you*?"),
        more=[
            M("trebati is also should", "Followed by another verb, *trebam* is *I should* or *I need to*. That comes with the infinitive in chapter 38."),
        ]),
      goal="Say what you need"),
    P("miss", "I miss you: Nedostaješ mi", "nedostajati is to be missing. The one you miss is the subject: Nedostaješ mi. Ana mi nedostaje.",
      T("In English, you miss somebody. In Croatian, that person *is missing to you*. So the one you miss is the subject and decides the ending of the verb, and you stand in DL:",
        table=[["Nedostaj**eš** mi.", "I miss you."], ["Nedostaje mi **Ana**.", "I miss Ana."]],
        de="Du fehlst mir.",
        q=Q("*Nedostajem ti?* Who might be missing whom?", ["You might miss me.", "I might miss you."], "You might miss me.", "-m is I, so I'm the one who's missing, and *ti* is the one who feels it."),
        more=[
            M("The whole pattern", table=[["Nedostaje**š** mi.", "I miss you."], ["Nedostaje**te** mi.", "I miss you. (several, or polite)"], ["Nedostaje**m** ti.", "You miss me."], ["Nedostaj**e** joj.", "She misses him. Or her."]]),
            M("Things can be missing too", "*Jedan dio nedostaje* is *One part is missing*. French, Italian and German all see it this way: *Tu me manques. Mi manchi. Du fehlst mir.*"),
        ]),
      T("Friends often say **Fališ mi** instead. It means the same.",
        q=Q("*Grandma misses Fleka.*", ["Baki nedostaje Fleka.", "Baka nedostaje Fleki."], "Baki nedostaje Fleka.", "Fleka is the one who's missing, and *to Grandma*: baki."),
        more=[
            M("The word fali", "**faliti** came from German *fehlen* or Italian *fallire*. It sounds casual, but songs are full of it. It works for everyday things too: *Fali soli*, it needs salt."),
        ]),
      goal="Say you miss someone"),
    P("enough", "Enough coffee, too much sugar", "dosta is enough, previše too much. Both take the genitive: dosta kave, previše šećera. Dosta mi je means I've had enough.",
      T("**dosta** is *enough*, **previše** is *too much*. What there's enough *of* stands in the genitive:",
        table=[["**dosta** kav**e**", "enough coffee"], ["**previše** šećer**a**", "too much sugar"]],
        q=Q("U juhi je previše ___.", ["vode", "voda"], "vode", "Too much *of* the water: vod**e**.", en="There's too much water in the soup."),
        more=[
            M("Three amounts", table=[["**premalo** soli", "too little salt"], ["**dosta** soli", "enough salt"], ["**previše** soli", "too much salt"]]),
            M("The verb is je", "Amounts count as neuter and singular, so it's *je* whatever follows: *Previše je vode u juhi.* There's too much water in the soup."),
            M("dosta has two meanings", "Before an adjective, it's *quite*: *dosta velik*. With a noun in the genitive, it's *enough*, or simply *plenty of*."),
        ]),
      T("Add a person in DL, and it turns into a complaint: **Dosta mi je snijega!** I've had enough of the snow!",
        q=Q("*Ani je dosta nogometa.* What does Ana want?", ["something else on TV", "more football"], "something else on TV", "Ana has had enough of football."),
        more=[
            M("Three little words in a row", "*Dosta **mi ga je**.* I've had enough of him. To whom, whom, is: that's the queue from the last chapter."),
            M("What DL can do by now", table=[["Ana daje **Goranu** šalicu.", "he gets something"], ["Ana pere **Goranu** kosu.", "it's done to him"], ["**Goranu** je hladno.", "he feels it"]]),
            M("One idea behind it", "In all three, Goran isn't doing anything. He's the one it affects. That's the heart of the dative in Croatian, German and Latin alike."),
        ]),
      goal="Complain a little"),
], {
    "title": "Feelings",
    "paragraphs": [
        "Feelings that come from outside have no I in Croatian: Hladno mi je. The person stands in DL.",
        "It works with words like hladno, dosadno, loše, drago and žao. Hungry and tired are adjectives about you, so: Gladan sam.",
        "je always comes after the other little words: Danas mi je hladno.",
        "Treba mi and Nedostaje mi work the same way: the thing or person you need or miss is the subject.",
        "dosta (enough) and previše (too much) take the genitive: dosta kave.",
    ],
    "table": {"head": ["", "about it", "about me"], "rows": [
        ["cold", "Hladno je.", "Hladno mi je."], ["boring", "Dosadno je.", "Dosadno mi je."], ["bad", "Loše je.", "Loše mi je."],
        ["tired", "–", "Umoran sam."]]},
    "examples": ["Hladno mi je.", "Dosadno mi je.", "Treba mi čaša.", "Nedostaješ mi."],
}, [
    S("Ani je hladno.", "Ana is cold.", "cold", pick=("Ani", ["Ani", "Ana", "Anu"]), mean=["Ana is hot."]),
    S("Goranu je vruće.", "Goran is hot.", "cold", pick=("Goranu", ["Goranu", "Goran", "Gorana"]), mean=["Goran is cold."]),
    S("Baki je toplo.", "Grandma is warm.", "cold", pick=("Baki", ["Baki", "Baka", "Baku"]), mean=["Grandma is cold."]),
    S("Mom bratu je hladno.", "My brother is cold.", "cold", pick=("Mom", ["Mom", "Moj", "Mog"]), alt=["Mom je bratu hladno."], mean=["My brother is hot."]),
    S("Hladno mi je.", "I'm cold.", "cold", bite=2, pick=("mi", ["mi", "me", "ti"]), mean=["It's cold."], wrong=["me"]),
    S("Vruće nam je.", "We're hot.", "cold", bite=2, pick=("nam", ["nam", "nas", "vam"]), mean=["It's hot."], wrong=["nas"]),
    S("Toplo mu je.", "He's warm.", "cold", bite=2, pick=("mu", ["mu", "ga", "joj"]), mean=["She's warm."], wrong=["ga"]),
    S("Danas joj je hladno.", "She's cold today.", "cold", bite=2, pick=("joj", ["joj", "ju", "mu"]), alt=["Hladno joj je danas."], mean=["He's cold today."]),
    S("Često mi je hladno.", "I'm often cold.", "cold", bite=2, pick=("mi", ["mi", "me", "ti"]), mean=["It's often cold."]),
    # Bored
    S("Dosadno mi je.", "I'm bored.", "bored", pick=("Dosadno", ["Dosadno", "Dosadan", "Dosadna"]), mean=["I'm boring."], wrong=["Dosadan"]),
    S("Zabavno nam je.", "We're having fun.", "bored", pick=("nam", ["nam", "nas", "vam"]), mean=["We're bored."], wrong=["nas"]),
    S("Ovaj film je dosadan.", "This movie is boring.", "bored", pick=("dosadan", ["dosadan", "dosadno", "dosadna"]), alt=["Ovaj je film dosadan."], mean=["I'm bored."]),
    S("Na sastanku mi je dosadno.", "I'm bored in the meeting.", "bored", pick=("mi", ["mi", "me"]), alt=["Dosadno mi je na sastanku."], mean=["The meeting is boring."]),
    S("Psu je dosadno.", "The dog is bored.", "bored", pick=("Psu", ["Psu", "Pas", "Psa"]), mean=["The dog is boring."]),
    S("Loše mi je.", "I feel sick.", "bored", bite=2, pick=("Loše", ["Loše", "Loš", "Loša"]), mean=["I'm bad."], wrong=["Loš"], sense=SICK),
    S("Ani je loše.", "Ana feels sick.", "bored", bite=2, pick=("Ani", ["Ani", "Ana", "Anu"]), mean=["Ana is bad.", "Ana is sorry."], sense=SICK),
    S("Žao mi je.", "I'm sorry. (you've heard sad news)", "bored", bite=2, pick=("Žao", ["Žao", "Drago", "Dosadno"]), mean=["I'm glad."], wrong=["me"]),
    S("Ivanu je žao.", "Ivan is sorry.", "bored", bite=2, pick=("Ivanu", ["Ivanu", "Ivan", "Ivana"]), alt=["Žao je Ivanu."], mean=["Ivan is glad."]),
    # Feel
    S("Kako se osjećaš?", "How do you feel? (to a friend)", "feel", pick=("osjećaš", ["osjećaš", "osjećam", "osjeća"]), mean=["What's your name? (to a friend)"]),
    S("Osjećam se dobro.", "I feel good.", "feel", pick=("dobro", ["dobro", "dobar", "dobra"]), alt=["Dobro se osjećam."], mean=["I'm good at it."]),
    S("Ana se osjeća grozno.", "Ana feels awful.", "feel", pick=("grozno", ["grozno", "odlično", "dosadno"]), alt=["Ana se grozno osjeća."], mean=["Ana feels great.", "Ana looks awful."]),
    S("Baka se osjeća odlično.", "Grandma feels great.", "feel", pick=("se", ["se", "je", "ju"]), alt=["Baka se odlično osjeća."], mean=["Grandma feels awful."]),
    S("Kako je na poslu?", "How are things at work?", "feel", bite=2, pick=("poslu", ["poslu", "posao", "posla"]), mean=["How do you get to work?"]),
    S("Kako ti je u Zagrebu?", "How are things for you in Zagreb? (to a friend)", "feel", bite=2, pick=("ti", ["ti", "te", "si"]), mean=["How do you get to Zagreb? (to a friend)"]),
    S("Kako ide?", "How's it going?", "feel", bite=2, pick=("ide", ["ide", "idem", "ideš"]), mean=["How is he going there?"], wrong=["Kamo", "idem"]),
    S("Kako vam ide hrvatski?", "How is your Croatian going? (polite)", "feel", bite=2, pick=("vam", ["vam", "vas", "ste"]), mean=["Do you speak Croatian? (polite)"]),
    # Need
    S("Treba mi čaša.", "I need a glass.", "need", pick=("čaša", ["čaša", "čašu", "čaše"]), alt=["Trebam čašu."], mean=["I have a glass."]),
    S("Treba mi novi telefon.", "I need a new phone.", "need", pick=("mi", ["mi", "me", "ja"]), alt=["Trebam novi telefon."], mean=["I have a new phone."]),
    S("Ani treba odmor.", "Ana needs a holiday.", "need", pick=("Ani", ["Ani", "Anu", "Ane"]), alt=["Ana treba odmor."], mean=["Ana is on holiday."]),
    S("Treba nam auto.", "We need a car.", "need", pick=("nam", ["nam", "nas", "vam"]), alt=["Trebamo auto."], mean=["We have a car."]),
    S("Što ti treba?", "What do you need? (to a friend)", "need", pick=("ti", ["ti", "te", "si"]), alt=["Što trebaš?"], mean=["What are you doing? (to a friend)"]),
    # Miss
    S("Nedostaješ mi.", "I miss you. (to a friend)", "miss", pick=("Nedostaješ", ["Nedostaješ", "Nedostajem", "Nedostaje"]), alt=["Fališ mi."], mean=["You miss me. (to a friend)"], wrong=["Nedostajem", "me"]),
    S("Nedostaje mi Ana.", "I miss Ana.", "miss", pick=("Ana", ["Ana", "Ani", "Anu"]), alt=["Ana mi nedostaje.", "Fali mi Ana."], mean=["Ana misses me."]),
    S("Nedostaje nam more.", "We miss the sea.", "miss", pick=("nam", ["nam", "nas", "vam"]), alt=["More nam nedostaje.", "Fali nam more."], mean=["We're at the seaside."]),
    S("Baki nedostaje Fleka.", "Grandma misses Fleka.", "miss", pick=("Baki", ["Baki", "Baka", "Baku"]), alt=["Fleka nedostaje baki."], mean=["Fleka misses Grandma."]),
    # Enough
    S("Imamo dosta kave.", "We have enough coffee.", "enough", pick=("kave", ["kave", "kava", "kavu"]), alt=["Kave imamo dosta."], mean=["We have no coffee."], sense=ENOUGH),
    S("Previše je šećera u kavi.", "There's too much sugar in the coffee.", "enough", pick=("šećera", ["šećera", "šećer", "šećeru"]), alt=["U kavi je previše šećera."], mean=["There's enough sugar in the coffee."]),
    S("Dosta mi je snijega!", "I've had enough of the snow!", "enough", pick=("snijega", ["snijega", "snijeg", "snijegu"]), mean=["There's enough snow!"], sense=ENOUGH),
    S("Ani je dosta nogometa.", "Ana has had enough of football.", "enough", pick=("Ani", ["Ani", "Ana", "Anu"]), mean=["Ana often watches football."], sense=ENOUGH),
    S("Imam previše posla.", "I have too much work.", "enough", pick=("posla", ["posla", "posao", "poslu"]), mean=["I have enough work."]),
    # Practice
    X("Prevruće mi je.", "I'm too hot.", "cold", bite=2, pick=("mi", ["mi", "me"]), mean=["It's too hot."], wrong=["me"]),
    X("Na plaži im nikad nije dosadno.", "They're never bored at the beach.", "bored", pick=("im", ["im", "ih"]), mean=["They're often bored at the beach."]),
    X("Mami je žao.", "Mom is sorry.", "bored", bite=2, pick=("Mami", ["Mami", "Mama"]), mean=["Mom is glad."]),
    X("Danas se osjećam loše.", "I feel bad today.", "feel", pick=("se", ["se", "mi"]), alt=["Osjećam se loše danas.", "Loše se danas osjećam."], mean=["Today it's bad."]),
    X("Treba joj tvoja pomoć.", "She needs your help. (to a friend)", "need", pick=("tvoja", ["tvoja", "tvoju"]), alt=["Treba tvoju pomoć."], mean=["You need her help. (to a friend)"]),
    X("Nedostaje mu njegov pas.", "He misses his dog.", "miss", pick=("mu", ["mu", "ga"]), alt=["Nedostaje mu pas.", "Nedostaje mu njegov pas."], mean=["His dog misses him."]),
    X("Baka je bolesna i loše joj je.", "Grandma is ill and feels sick.", "bored", bite=2, pick=("joj", ["joj", "ju"]), mean=["Grandma is old and feels cold."], sense=SICK),
    X("Dosta nam je kiše.", "We've had enough of the rain.", "enough", pick=("kiše", ["kiše", "kiša"]), mean=["There's enough rain."], sense=ENOUGH),
    # Two sentences in one
    J("Hladno mi je jer nemam jaknu.", "I'm cold because I don't have a jacket.", "cold", "Hladno mi je.", "Nemam jaknu.", pick=("mi", ["mi", "me", "sam"]), mean=["I'm not cold because I have a jacket."]),
    J("Ne idem na posao jer mi je loše.", "I'm not going to work because I feel sick.", "bored", "Ne idem na posao.", "Loše mi je.", alt=["Ne idem na posao jer se loše osjećam.", "Ne idem na posao jer se osjećam loše."], pick=("mi", ["mi", "me", "se"]), mean=["I'm going to work, but I feel sick."], sense=SICK,
      note="Both little words follow **jer**: jer **mi je** loše."),
    J("Nedostaješ mi, ali vidimo se sutra.", "I miss you, but see you tomorrow. (to a friend)", "miss", "Nedostaješ mi.", "Vidimo se sutra.", pick=("mi", ["mi", "me", "te"]), mean=["You miss me, but see you tomorrow. (to a friend)"]),
], Story("Kako se osjeća Fleka?", "How does Fleka feel?",
    L("ana", "Fleka ne jede. Loše mu je?", "Fleka isn't eating. Does he feel sick?", sense=SICK),
    L("ivan", "Možda mu je hladno.", "Maybe he's cold.",
      ask=("What does Ivan think?", ["Fleka is cold.", "It's cold outside."], "Fleka is cold.", "hladno **mu** je: cold *to him*.")),
    L("baka", "Ne! Previše je kolača u psu!", "No! There's too much cake in that dog!"),
    L("ana", "Možda mu nedostaje Luka.", "Maybe he misses Luka.",
      ask=("Who might be missing whom?", ["Fleka misses Luka.", "Luka misses Fleka."], "Fleka misses Luka.", "**mu** nedostaje: *to him*, so Fleka is the sad one.")),
    L("luka", "Evo me, Fleka! Kako se osjećaš?", "Here I am, Fleka! How do you feel?"),
    L("baka", "Evo ribe, Fleka!", "Here's some fish, Fleka!"),
    L(None, "Fleka se opet osjeća odlično.", "Fleka feels great again.",
      ask=("What did he need?", ["fish", "a doctor"], "fish", "As always.")),
))

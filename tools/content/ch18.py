"""EC 18: that's ..., this and that, another one, I'd like, and tonight."""
from fleka import (J, LEX, BITE, L, M, P, Q, S, Story, T, X, adj, chapter, decoys, means, noun_a, phrases, show, verbs)

noun_a("jakna", "jaknu", "jakne", "jakni")
for lemma, stem in [("ovaj", "ov"), ("taj", "t"), ("onaj", "on")]:
    LEX[lemma] = [[lemma, "masc"], [stem + "a", "fem"], [stem + "o", "neut"], [stem + "u", "fem A"],
                  [stem + "og", "A, male person or animal"], [stem + "oj", "fem DL"], [stem + "om", "masc or neut DL"]]
# ona is she; as "that one over there" it would clash in the lexicon.
LEX["onaj"] = [f for f in LEX["onaj"] if f[0] != "ona"]
LEX["jedan"] = [["jedan", "masc"], ["jedna", "fem"], ["jedno", "neut"], ["jednu", "fem A"], ["jednog", "A, male person or animal"],
                ["jednoj", "fem DL"], ["jednom", "masc or neut DL"]]
adj("drugi")
LEX["neki"] = [["neki", "masc"], ["neka", "fem"], ["neko", "neut"]]
verbs("željeti želi")
means("""
ovaj: this
taj: that
onaj: that one over there
drugi: other, different
željeti: to want, would like
tko: who
večeras: tonight, this evening
jutros: this morning
noćas: tonight, last night
jakna: jacket
neki: some
molim: please
""")
phrases("""
još jedan: one more
još jednu > još jedan
još jedno > još jedan
još jednog > još jedan
""")
show("""
ovaj: ovaj (ova, ovo)
taj: taj (ta, to)
onaj: onaj (ona, ono)
drugi: drugi (druga, drugo)
""")
decoys("""
ovaj: taj
ova: ta
ovu: tu
ovo: to
to > ovo
večeras: jutros
drugu > ovu
želim > trebam
želi > treba
tko: što
""")

CH = chapter(18, [
    P("to-je", "That's my dog: to je", "To introduce someone or something, say to je, whatever its gender: To je moja sestra. With sam and smo: To sam ja.",
      T("To say what something is, or who someone is, start with **to je**. This *to* never changes, whatever comes after it:",
        table=[["**To** je pas.", "That's a dog."], ["**To** je moja sestra.", "That's my sister."], ["**To** je moje pivo.", "That's my beer."]],
        de="**Das** ist mein Hund, **das** ist meine Schwester.",
        q=Q("*That's my mom.*", ["To je moja mama.", "Ta je moja mama."], "To je moja mama.", "to stays as it is, even for a woman. It's the German das."),
        more=[
            M("Why to doesn't change", "*to* only points. The person or thing after it is the real subject, and it's in the nominative: *To je Ana*, not *Anu*."),
            M("When it talks about something", "With an adjective, *to* itself is the subject, and it's neuter. So the adjective is too: *To je lako* (that's easy), *To je teško* (that's hard), *To je moje* (that's mine). This is also why signs are neuter."),
            M("That's it!", "**To je to!** is a favourite of Croatians when something is finished or just right."),
        ]),
      T("To ask, use **što** (what) for things and **tko** (who) for people:", examples=["Što je to?", "Tko je to?"],
        q=Q("*Tko je to?*", ["To je Ivan.", "To je sok."], "To je Ivan.", "tko asks for a person, što for a thing."),
        more=[
            M("Ask what something is called", "With se and *zvati*, you can find out any word: **Kako se to zove?** What's that called? *Ovo se zove torba.* This is called a bag. Add *na hrvatskom* to be clear."),
            M("It also points back", "*to* can stand for a whole sentence, like *that* in English: *Ana kuha. To je dobro!* Only to can do this, not *ovo*."),
        ]),
      BITE,
      T("The verb goes with the person, not with *to*. English says *it's me*, but Croatian says *that am I*, with **sam**:",
        table=[["To **sam** ja.", "It's me."], ["To **smo** mi.", "It's us."]],
        de="Das **bin** ich, das **sind** wir: the verb goes with the person, exactly as in German.",
        q=Q("You ring Grandma's bell. She asks: *Tko je to?*", ["To sam ja!", "To je ja!"], "To sam ja!", "ja needs sam. English says *it's me*, Croatian *that am I*."),
        more=[
            M("English is alone here", "*It's me* has *is* and an object form. Croatian and German use *am* and the nominative. So *To je me* is doubly wrong."),
            M("Who's the boss of the verb?", table=[["To **sam** ja.", "ja"], ["To **smo** mi.", "mi"], ["To **je** Ana.", "Ana"], ["To **je** lako.", "to itself"]]),
        ]),
      goal="Name things"),
    P("ovaj", "This car, that car", "ovaj is this one here, taj that one, onaj the one over there. They copy the noun: ovaj auto, ova kava, ovo pivo.",
      T("In front of a noun, *this* is an adjective and copies the gender. It's **ovaj** for masculine, **ova** for feminine and **ovo** for neuter:",
        table=[["ov**aj** film", "ov**a** kava", "ov**o** pivo"], ["this movie", "this coffee", "this beer"]],
        de="dies**er**, dies**e**, dies**es**.",
        q=Q("___ juha je hladna.", ["Ova", "Ovo"], "Ova", "juha is feminine: ova juha.", en="This soup is cold."),
        more=[
            M("Never ovaji", "Like *moj*, ovaj has no -i before the noun. Its a is a fleeting one: it drops out in all other forms, and what's left is **ov-**."),
            M("Croatian can stack them", "English can't say *this my book*. Croatian can: *ova moja knjiga*, this book of mine. In the same way, **jedan moj prijatelj** is *a friend of mine*, word for word *one my friend*."),
            M("Instead of a and the", "Sometimes these words do the job of an article. *taj* can mean *the* one we were talking about. *jedan* or *neki* (some) can mean *a* certain one: *Neka žena je ovdje*, a woman is here.",
              "The word order can do it, too. *Vlak dolazi* is about the train you're waiting for. *Dolazi vlak* tells you that some train is coming, as in *Pada kiša*."),
        ]),
      BITE,
      T("English has two words, *this* and *that*. Croatian has three, and they tell you how far away something is:",
        table=[["**ovaj** auto", "here, next to me"], ["**taj** auto", "there, near you"], ["**onaj** auto", "that one over there, far from us both"]],
        de="dieser hier, der da, der da drüben.",
        q=Q("A car at the far end of the street:", ["onaj auto", "ovaj auto"], "onaj auto", "Far from you and me: onaj. For the feminine, it's ona."),
        more=[
            M("The three as a set", table=[["", "masculine", "feminine", "neuter"], ["here", "ovaj", "ova", "ovo"], ["there", "taj", "ta", "to"], ["over there", "onaj", "ona", "ono"]]),
            M("Same family", "The first letter returns in many words: **ov**- is near me, **t**- near you, **on**- far from both. *ovdje* (here) and *tamo* (there) fit in, and so do *ovako* (like this) and *tako* (like that, so). Spanish has three as well: *este, ese, aquel*. So does Latin: *hic, iste, ille*."),
            M("ona means two things", "*ona* is *she*, and also *that one over there* with a feminine noun. *Ona kuća je velika* is about a house."),
            M("taj in the other cases", "It works like ovaj, only shorter:",
              table=[["", "masculine", "feminine"], ["this (N)", "taj", "ta"], ["A", "taj, or **tog** if alive", "**tu**"], ["DL", "**tom**", "**toj**"]]),
            M("In real life", "Croatians aren't strict about near and far. **taj** is the one you'll hear most. If you're unsure, take *ovaj* for what you're holding and *taj* for everything else."),
        ]),
      goal="Point things out"),
    P("ovu", "I'd like this one: ovu, ovog", "In the accusative and DL, they change like adjectives: ovu kavu, ovog psa, u ovoj kući. željeti (želi) is to want: Želim ovu majicu.",
      T("**željeti (želi)** is *would like*. What you'd like is the object, so *this* takes the endings of the accusative: **-u** for feminine, **-og** for a man or an animal, and no change for things:",
        table=[["ov**a** majica", "Želim ov**u** majic**u**."], ["ov**aj** pas", "Vidim ov**og** ps**a**."], ["ov**aj** film", "Gledam ov**aj** film."]],
        q=Q("Želim ___ jaknu. (*jakna* is a jacket.)", ["ovu", "ova"], "ovu", "What you'd like is the object: ov**u** jakn**u**, like crven**u** jabuk**u**.", en="I'd like this jacket."),
        more=[
            M("Is Želim rude?", "To a waiter, *Želim kavu* can sound like an order. *Jednu kavu, molim* is friendlier. In a shop, *Želim ovu* with a smile is fine."),
            M("What željeti sounds like", "It's *to wish*, a bit more polite than plain *want*. The verb for a blunt *I want*, **hoću**, comes later. For now, *Želim* is a safe choice."),
        ]),
      T("English says *this **one***. Croatian just leaves the noun out, and the ending still shows what you mean:",
        table=[["Želim ovu majicu.", "Želim **ovu**."], ["Želim ovo pivo.", "Želim **ovo**."], ["Vidim ovog psa.", "Vidim **ovog**."]],
        title="This one",
        q=Q("You point at a jacket (*jakna*): Želim ___.", ["ovu", "ovo"], "ovu", "The jacket is feminine even if you don't name it: ov**u**."),
        more=[M("Gender at work", "This is where gender earns its keep. *Želim ovu* rules out the beer and the dog without another word."), M("With all describing words", "It works for any of them: *Želim crvenu* (the red one), *Želim malu* (the small one), *Imam jednu* (I have one).")]),
      BITE,
      T("In DL, *this* has the same endings as velikoj and velikom. It's **ovoj** for feminine, and **ovom** for the others:",
        table=[["ova kuća", "u ov**oj** kuć**i**"], ["ovaj grad", "u ov**om** grad**u**"]],
        de="in dies**er** Stadt, in dies**em** Haus.",
        q=Q("Živim u ___ kući.", ["ovoj", "ovom"], "ovoj", "kuća is feminine: ovoj, like velikoj.", en="I live in this house."),
        more=[
            M("Another longer version", "*ovome* and *ovomu* are the bookish forms of *ovom*, as with *starome*."),
            M("The three cases together", table=[["N", "ov**aj** grad", "ov**a** kuća"], ["A", "ov**aj** grad", "ov**u** kuću"], ["A, alive", "ov**og** brata", "–"], ["DL", "ov**om** gradu", "ov**oj** kući"]]),
        ]),
      goal="Choose this one"),
    P("another", "One more, or a different one?", "još jedan is one more, drugi a different one: Još jednu kavu, molim. Želim drugu kavu.",
      T("*Another coffee* can mean two things. If you want one more, say **još jedan**. If you want a different one, say **drugi**. Both copy the noun, and here they're objects:",
        table=[["Želim **još jednu** kavu.", "one more"], ["Želim **drugu** kavu.", "a different one"]],
        de="**noch einen** Kaffee, **einen anderen** Kaffee.",
        q=Q("You liked your beer. ___ pivo, molim!", ["Još jedno", "Drugo"], "Još jedno",
            "One more of the same: još jedno. drugo pivo would be a different beer."),
        more=[
            M("No single word for another", "English *another beer* leaves open which one you mean. Croatian forces you to choose, and so does German."),
            M("Not a single one", "**nijedan** is *not one*. Because it starts with ni-, the verb needs its ne: *Nemam nijednu kunu* would be the old way to say you're broke, and *Ne znam nijednu riječ* is *I don't know a single word*."),
            M("drugi with people", "Without a noun, the ending tells whether it's a person: *Želim drugi* could be a sandwich. *Želim drugog* must be someone alive."),
            M("jedan changes too", "It behaves like an adjective with a fleeting a:",
              table=[["jedan stol", "one table"], ["Imam jedn**og** brata.", "I have one brother."], ["Želim jedn**u** kavu.", "I'd like a coffee."], ["u jedn**om** hotelu", "in a hotel"]]),
        ]),
      goal="Ask for another"),
    P("tonight", "This morning, tonight", "večeras is this evening, jutros this morning, noćas during the night. They need no little word.",
      T("*This morning* and *this evening* are single words. They come from the time of day, end in **-s**, and need no u:",
        table=[["jutro", "**jutros**", "this morning"], ["večer", "**večeras**", "this evening, tonight"], ["noć", "**noćas**", "during the night"]],
        q=Q("*We're going to the cinema tonight.*", ["Večeras idemo u kino.", "Jutros idemo u kino."], "Večeras idemo u kino.", "večer is evening, so večeras is this evening."),
        more=[
            M("Where the -s comes from", "It's a leftover of an old word for *this*, stuck to the end. **danas** has it too: *dan* is a day, so danas is *this day*. Latin did the same with *hodie*, from *hoc die*."),
            M("This time", "For other words, Croatian uses ovaj: **ovaj put** is *this time*, **ovaj tjedan** *this week*."),
            M("Two useful phrases", table=[["**Tako je!**", "That's right!"], ["**Nije tako.**", "That isn't so."], ["**tako** brz auto", "such a fast car"], ["**i tako dalje**, itd.", "and so on, etc."]]),
        ]),
      goal="Talk about tonight"),
], {
    "title": "This and that",
    "paragraphs": [
        "to je introduces anything, without changing: To je pas. To je moja sestra. With people: To sam ja. To smo mi.",
        "ovaj, ova, ovo is this one here; taj, ta, to that one; onaj, ona, ono the one over there.",
        "They change like adjectives: ovu kavu, ovog psa, u ovoj kući, u ovom gradu.",
        "još jedan is one more, drugi a different one. željeti (želi) is to want or would like.",
        "večeras is tonight, jutros this morning, noćas in the night.",
    ],
    "table": {"head": ["", "Masculine", "Feminine", "Neuter"], "rows": [
        ["this", "ovaj", "ova", "ovo"], ["that", "taj", "ta", "to"], ["over there", "onaj", "ona", "ono"],
        ["object", "ovaj / ovog", "ovu", "ovo"], ["where", "u ovom", "u ovoj", "u ovom"]]},
    "examples": ["To je moja sestra.", "Ova kava je hladna.", "Želim ovu majicu.", "Večeras idemo u kino."],
}, [
    # To je
    S("To je moj pas.", "That's my dog.", "to-je", pick=("To", ["To", "Taj"]), mean=["That's my car."], alt=["Ovo je moj pas."]),
    S("To je moja sestra.", "That's my sister.", "to-je", pick=("To", ["To", "Ta"]), mean=["That's my brother."], alt=["Ovo je moja sestra."]),
    S("Što je to?", "What's that?", "to-je", pick=("Što", ["Što", "Tko"]), mean=["Who's that?"], wrong=["Tko", "ta"], alt=["Što je ovo?"],
      ask=[("Choose the answer.", ["To je riba.", "To je Ivan."], "To je riba.", "što asks for a thing.")]),
    S("Tko je to?", "Who's that?", "to-je", pick=("Tko", ["Tko", "Što"]), mean=["What's that?"], wrong=["Što", "taj"], alt=["Tko je ovo?"],
      ask=[("Choose the answer.", ["To je moja mama.", "To je moja torba."], "To je moja mama.", "tko asks for a person.")]),
    S("To je jako skupo.", "That's very expensive.", "to-je", pick=("skupo", ["skupo", "skup", "skupa"]), mean=["That's very cheap."], alt=["To je vrlo skupo.", "Ovo je jako skupo."],
      why="to is neuter, so the adjective ends in -o."),
    S("To sam ja.", "It's me.", "to-je", bite=2, pick=("sam", ["sam", "je"]), mean=["It's us."], wrong=["je", "smo"]),
    S("To smo mi.", "It's us.", "to-je", bite=2, pick=("smo", ["smo", "su", "je"]), mean=["It's me.", "It's Ivan."], wrong=["sam", "je"]),
    S("Mama, to sam ja!", "Mom, it's me!", "to-je", bite=2, pick=("sam", ["sam", "je"]), mean=["Mom, that's Ivan!"]),
    S("To smo Ana i ja.", "It's Ana and me.", "to-je", bite=2, pick=("smo", ["smo", "je", "sam"]), mean=["It's Ana and Ivan."]),
    # ovaj, ova, ovo
    S("Ovaj film je dobar.", "This movie is good.", "ovaj", pick=("Ovaj", ["Ovaj", "Ova", "Ovo"]), alt=["Taj film je dobar.", "Ovaj je film dobar."]),
    S("Ova kava je hladna.", "This coffee is cold.", "ovaj", pick=("Ova", ["Ova", "Ovaj", "Ovo"]), alt=["Ova je kava hladna."]),
    S("Ovo pivo je dobro.", "This beer is good.", "ovaj", pick=("Ovo", ["Ovo", "Ova", "Ovaj"]), alt=["Ovo je pivo dobro."]),
    S("Ova torba je teška.", "This bag is heavy.", "ovaj", pick=("Ova", ["Ova", "Ovo", "Ovaj"]), alt=["Ova je torba teška."], mean=["That bag is empty."]),
    S("Ovaj vlak ide u Split.", "This train goes to Split.", "ovaj", pick=("Ovaj", ["Ovaj", "Ova", "Ovo"]), mean=["That train over there goes to Split."]),
    S("Taj pas je gladan.", "That dog is hungry.", "ovaj", bite=2, pick=("Taj", ["Taj", "Ta", "To"]), alt=["Taj je pas gladan."], mean=["This dog is hungry."]),
    S("Ta soba je mala.", "That room is small.", "ovaj", bite=2, pick=("Ta", ["Ta", "To", "Taj"]), alt=["Ta je soba mala."], mean=["This room is small."]),
    S("Onaj auto je moj.", "That car over there is mine.", "ovaj", bite=2, pick=("Onaj", ["Onaj", "Ono", "Ona"]), alt=["Onaj je auto moj."],
      why="auto counts as masculine: onaj auto.", mean=["This car here is mine."]),
    S("Onaj hotel je preskup.", "That hotel over there is too expensive.", "ovaj", bite=2, pick=("Onaj", ["Onaj", "Ona", "Ono"]), alt=["Onaj je hotel preskup."],
      mean=["This hotel here is too expensive."]),
    # As objects
    S("Želim ovu majicu.", "I'd like this T-shirt.", "ovu", pick=("ovu", ["ovu", "ova", "ovo"]), mean=["I'd like that T-shirt over there."]),
    S("Želim ovu jaknu.", "I'd like this jacket.", "ovu", pick=("ovu", ["ovu", "ova"]), mean=["I need this T-shirt."]),
    S("Poznajem ovog psa.", "I know this dog.", "ovu", pick=("ovog", ["ovog", "ovaj", "ovom"]), mean=["This dog knows me."]),
    S("Ana čita ovu knjigu.", "Ana is reading this book.", "ovu", pick=("ovu", ["ovu", "ova", "ovoj"]), mean=["Ana is reading that book over there."]),
    S("Gledam ovaj film.", "I'm watching this movie.", "ovu", pick=("ovaj", ["ovaj", "ovog"]), mean=["I'm watching that movie."], why="A movie isn't alive, so nothing changes."),
    S("Živim u ovoj kući.", "I live in this house.", "ovu", bite=2, pick=("ovoj", ["ovoj", "ovom", "ovu"]), mean=["I live in that city."]),
    S("Ivan radi u ovom gradu.", "Ivan works in this city.", "ovu", bite=2, pick=("ovom", ["ovom", "ovoj", "ovaj"]), mean=["Ivan works in this hotel."]),
    S("Ključ je u ovoj torbi.", "The key is in this bag.", "ovu", bite=2, pick=("ovoj", ["ovoj", "ovu", "ovom"]), mean=["The key is in this pocket."]),
    S("Baka sjedi u onom restoranu.", "Grandma is sitting in that restaurant over there.", "ovu", bite=2, pick=("onom", ["onom", "onoj", "onaj"]),
      mean=["Grandma is sitting in this restaurant."]),
    # Another
    S("Još jednu kavu, molim.", "One more coffee, please.", "another", pick=("jednu", ["jednu", "jedna", "jedan"]), mean=["A different coffee, please."],
      alt=["Još jednu kavu, molim Vas.", "Molim još jednu kavu."]),
    S("Želim drugu kavu.", "I'd like a different coffee.", "another", pick=("drugu", ["drugu", "druga", "drugi"]), mean=["I'd like one more coffee."]),
    S("Imam još jednog brata.", "I have one more brother.", "another", pick=("jednog", ["jednog", "jedan", "jednu"]), mean=["I have a different brother.", "I have one more sister."]),
    S("Trebam drugi ključ.", "I need a different key.", "another", pick=("drugi", ["drugi", "drugog", "drugu"]), mean=["I need one more key."], alt=["Treba mi drugi ključ."]),
    S("Još jedno pivo, molim.", "One more beer, please.", "another", pick=("jedno", ["jedno", "jedan", "jednu"]), mean=["A different beer, please."],
      alt=["Još jedno pivo, molim Vas.", "Molim još jedno pivo."]),
    # Tonight
    S("Večeras idemo u kino.", "We're going to the cinema tonight.", "tonight", pick=("Večeras", ["Večeras", "Jutros"]), mean=["We're going to the cinema this morning."],
      alt=["Idemo večeras u kino."]),
    S("Jutros pada kiša.", "It's raining this morning.", "tonight", pick=("Jutros", ["Jutros", "Večeras"]), mean=["It's raining this evening."], alt=["Pada kiša jutros."]),
    S("Večeras kuham juhu.", "I'm cooking soup tonight.", "tonight", mean=["I'm cooking soup this morning."], wrong=["Jutros"], alt=["Kuham juhu večeras."]),
    S("Večeras je hladno.", "It's cold tonight.", "tonight", mean=["It's cold this morning."], wrong=["Jutros"], alt=["Hladno je večeras."]),
    S("Jutros je Ana umorna.", "Ana is tired this morning.", "tonight", pick=("Jutros", ["Jutros", "Večeras"]), alt=["Ana je jutros umorna."], mean=["Ana is tired tonight.", "Goran is tired this morning."]),
    # Practice
    X("Ova večer je lijepa.", "This evening is nice.", "ovaj", pick=("Ova", ["Ova", "Ovaj"]), alt=["Ova je večer lijepa."], why="večer is feminine without -a: ova večer.",
      mean=["This morning is nice."]),
    X("Neki pas spava u autu.", "Some dog is sleeping in the car.", "ovaj", mean=["My dog is sleeping in the car."], wrong=["Neka"],
      note="**neki** (neka, neko) is *some*, when you don't know which one."),
    X("Što želiš?", "What would you like? (to a friend)", "ovu", mean=["What do you need? (to a friend)"], wrong=["želi", "Tko"],
      ask=[("Choose the answer.", ["Ovu majicu.", "Ova majica."], "Ovu majicu.", "What you'd like is the object: ovu majicu.")]),
    X("Goran želi onu crvenu jaknu.", "Goran would like that red jacket over there.", "ovu", pick=("onu", ["onu", "onaj", "ono"]), mean=["Goran would like this red jacket."]),
    X("Večeras smo u ovom restoranu.", "We're in this restaurant tonight.", "tonight ovu", pick=("ovom", ["ovom", "ovaj"]), alt=["Mi smo večeras u ovom restoranu."],
      mean=["We're in that restaurant tomorrow."]),
    X("To nije moj ključ, to je drugi ključ.", "That's not my key, that's a different key.", "another to-je", pick=("drugi", ["drugi", "druga"]), mean=["That's my key, that's not a different key."]),
    X("Ta mačka spava na ovom stolu.", "That cat sleeps on this table.", "ovu ovaj", bite=2, pick=("ovom", ["ovom", "ovoj", "ovaj"]),
      mean=["This cat sleeps on that table."]),
    X("Tko je na ovoj slici?", "Who's in this picture?", "ovu", bite=2, pick=("ovoj", ["ovoj", "ovu", "ovom"]), mean=["What's in that picture?"], wrong=["Što"]),
    X("Večeras želim pizzu.", "I'd like a pizza tonight.", "tonight ovu", mean=["I'd like soup tonight."], wrong=["pizza"], alt=["Želim večeras pizzu."]),
    # Two sentences in one
    J("Želim ovu jaknu, ali je preskupa.", "I want this jacket, but it's too expensive.", "ovu", "Želim ovu jaknu.", "Preskupa je.", pick=("ovu", ["ovu", "ova", "ovo"]), mean=["I want this jacket because it's cheap."]),
    J("Večeras ne idemo van jer pada kiša.", "We're not going out tonight because it's raining.", "tonight", "Večeras ne idemo van.", "Pada kiša.", pick=("jer", ["jer", "ali", "ili"]), alt=["Ne idemo van večeras jer pada kiša.", "Večeras ne izlazimo jer pada kiša."], mean=["We're going out tonight, but it's raining."]),
    J("Što želiš, ovu majicu ili onu?", "What do you want, this T-shirt or that one? (to a friend)", "ovu", pick=("onu", ["onu", "ona", "onaj"]), mean=["What do you want, this T-shirt or this jacket? (to a friend)"]),
], Story("Tko je to?", "Who's that?",
    L("baka", "Tko je to?", "Who's that?"),
    L("ana", "To sam ja, Ana! I Ivan.", "It's me, Ana! And Ivan."),
    L("baka", "A tko je ovaj veliki pas?", "And who's this big dog?",
      ask=("What does Grandma think she sees?", ["a big dog", "a new car", "Ana's sister"], "a big dog", "ovaj veliki pas: this big dog.")),
    L("ivan", "To nije pas. To je Goran.", "That's not a dog. That's Goran."),
    L(None, "Goran ima novu smeđu jaknu.", "Goran has a new brown jacket.",
      ask=("Why the mix-up?", ["the brown jacket", "Goran is barking", "Goran has a dog"], "the brown jacket", "Big and brown: from far away, that's a dog.")),
    L("baka", "Večeras loše vidim. A tko spava na mom stolu?", "I can't see well tonight. And who's sleeping on my table?"),
    L("ana", "To je Fleka.", "That's Fleka."),
    L("baka", "Fleka! Želiš još jednu ribu?", "Fleka! Would you like one more fish?"),
    L(None, "Fleka uvijek želi još jednu ribu.", "Fleka always wants one more fish.",
      ask=("Has Fleka already had a fish?", ["Yes, at least one.", "No, not yet."], "Yes, at least one.", "još jednu: *one more*, so he's had one before.")),
))

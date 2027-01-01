"""EC 25: they, and several things: pjevaju, jabuke, jezera; hlače, vrata; each other."""
from fleka import (J, GENDER, LEX, BITE, L, M, P, Q, S, Story, T, X, adj, adjectives_get_plural, chapter, decoys, means, noun_a, nouns_get_plural,
                   senses, verbs_get_they)

noun_a("ptica", "pticu", "ptice", "ptici")
noun_a("cipela", "cipelu", "cipele", "cipeli")
adj("otvoren", "otvoren")
adj("zatvoren", "zatvoren")
verbs_get_they()
nouns_get_plural()
adjectives_get_plural()
for word in ("hlače", "naočale", "vrata", "novine"):
    LEX[word] = [[word, "N/A pl"]]
means("""
ptica: bird
cipela: shoe
hlače: trousers
naočale: glasses (to see with)
vrata: door
novine: newspaper
otvoren: open
zatvoren: closed
""")
senses("""
se²: each other
te²: those
""")
decoys("""
otvorena: zatvorena
zatvorena: otvorena
hlače: majice
naočale: cipele
vrata > vrat
novine: knjige
""")

CH = chapter(25, [
    P("they", "They sing, they work", "For they, -a becomes -aju, -i becomes -e, and -e becomes -u: pjevaju, rade, piju.",
      T("For *they*, the verb gets another ending. Look at the last letter of the he/she form. If it's **-a**, it becomes **-aju**:",
        table=[["Ana pjev**a**.", "Ana is singing."], ["Ana i Ivan pjev**aju**.", "Ana and Ivan are singing."]],
        q=Q("Mama i tata ___ televiziju.", ["gledaju", "gleda"], "gledaju", "Two people, and gleda ends in -a: gled**aju**.", en="Mom and Dad are watching TV."),
        more=[
            M("The complete present", table=[["pjevam", "pjevamo"], ["pjevaš", "pjevate"], ["pjeva", "pjev**aju**"]]),
            M("And joining people", "**i** is *and*: *Ana i Ivan*. The pair counts as one piece for the second place: *Ana i Ivan **su** plesali.*"),
            M("How to build it", "Go through the he/she form once again, as you did for *I* and *we*. Its last letter decides:",
              table=[["gleda", "-a", "gled**aju**"], ["voli", "-i", "vol**e**"], ["pije", "-e", "pij**u**"]]),
        ]),
      T("You can leave out who it is, as always: **Čekaju nas.** They're waiting for us.",
        q=Q("*Imaju novi auto.* Who has a new car?", ["they", "I", "you"], "they", "ima, im**aju**: they have."),
        more=[
            M("They, meaning nobody special", "In *They're building a new road*, nobody asks who. Croatian does the same with the they-form, but then *oni* must stay out: **Grade novu cestu.** If you add oni, you mean certain people."),
        ]),
      BITE,
      T("The other two letters change as well. **-i** becomes **-e**, and **-e** becomes **-u**:",
        table=[["rad**i**", "rad**e**", "they work"], ["pij**e**", "pij**u**", "they drink"], ["id**e**", "id**u**", "they go"]],
        q=Q("govoriti (govori): They don't speak German. Ne ___ njemački.", ["govore", "govoriju"], "govore", "-i becomes **-e**: govor**e**."),
        more=[
            M("Latin again", "*canta**nt**, vide**nt*** had an nt in *they*. Croatian lost it, but the vowel before it survived in **-u** and **-e**."),
            M("One small group", "Verbs like *peći (peče)* get their old k back: *Oni pe**ku** kruh*, they're baking bread. The same goes for *vući*: *vuku*."),
            M("On the coast", "In Dalmatia, you'll hear -u everywhere: *oni radu, oni govoru*. It's local colour, not standard."),
            M("The three patterns complete", table=[["", "-a", "-i", "-e"], ["I", "gledam", "radim", "pijem"], ["you", "gledaš", "radiš", "piješ"], ["he, she", "gleda", "radi", "pije"], ["we", "gledamo", "radimo", "pijemo"], ["you (vi)", "gledate", "radite", "pijete"], ["they", "gled**aju**", "rad**e**", "pij**u**"]]),
            M("Only they is different", "Look down each column: one vowel runs through all of it, until *they* breaks the row. That's the only form with a rule of its own."),
        ]),
      T("Careful with **-e**. In *rade* it's several people, but in *piše* it's only one. What counts is the he/she form: radi → **rade**, piše → **pišu**.",
        q=Q("Ana i Ivan ___ u Njemačkoj. (živjeti, živi)", ["žive", "živi"], "žive", "živi, žive: -i becomes -e.", en="Ana and Ivan live in Germany."),
        more=[
            M("Check with the he/she form", head=True, table=[["he, she", "they"], ["radi", "rade"], ["pije", "piju"], ["pjeva", "pjevaju"], ["voli", "vole"], ["ide", "idu"]]),
            M("Nobody ends in -a", "If a verb ends in **-e** or **-u**, it might be *they*. If it ends in **-a** or **-i**, it's always one person."),
        ]),
      goal="Say what they're doing"),
    P("pl", "Apples and lakes", "In the plural, feminine and neuter nouns look like their genitive: jabuke, noći, sela, pisma.",
      T("For several things, feminine nouns in -a change to **-e**. You know that form already, because it looks just like the genitive in *sok od jabuke*:",
        table=[["jabuk**a**", "jabuk**e**", "apples"], ["mačk**a**", "mačk**e**", "cats"], ["knjig**a**", "knjig**e**", "books"]],
        q=Q("*The women are dancing.* ___ plešu.", ["Žene", "Žena"], "Žene", "One is žena, several are žen**e**. And plešu says *they*, too."),
        more=[
            M("No sheep and no fish", "English has words that stay the same in the plural: *fish, sheep, series*. In Croatian, every one of them changes: *riba, rib**e***."),
            M("And tata?", "Men in -a are no exception: *tate* are dads, though they're still masculine in every other way."),
            M("Three groups for now", table=[["ends in -a", "jabuk**a** – jabuk**e**"], ["ends in -o or -e", "sel**o** – sel**a**"], ["feminine without -a", "noć – noć**i**"]]),
            M("One or several?", "Watch the letter carefully: *jabuk**a*** is one, *jabuk**e*** are several. With neuter nouns, it's the other way round: *sel**o*** is one, *sel**a*** are several. So an -a alone doesn't tell you much. You have to know the word."),
        ]),
      T("The form is the same as subject and as object: **Volim jabuke.** So jabuk**e** can be *apples* or *of an apple*. The rest of the sentence shows which one it is.",
        q=Q("*Čitam knjige.* How many books?", ["several", "one"], "several", "One would be knjig**u**. The rest of the sentence shows which job -e has."),
        more=[
            M("Three jobs for one form", "*jabuke* can be: apples as the subject, apples as the object, or *of an apple*. Try the first two, and take the genitive if a word like *od, kod, zbog* or an amount stands before it."),
            M("Can you hear the difference?", "In careful standard speech, yes: the -e of the genitive is long, the one in the plural short. In Zagreb and many other places, they sound the same, and people get along without it."),
        ]),
      BITE,
      T("Neuter nouns take **-a**, and feminine nouns without -a take **-i**. Both look like the genitive again:",
        table=[["pism**o**", "pism**a**", "letters"], ["jezer**o**", "jezer**a**", "lakes"], ["riječ", "riječ**i**", "words"]],
        q=Q("*Ana is writing letters.* Ana piše ___.", ["pisma", "pisme"], "pisma", "pismo is neuter: pism**a**."),
        more=[
            M("Neuter plurals look feminine", "Latin has it too: *verbum, verb**a***. Only the words around them show the difference: *ova sel**a***, these villages, takes *su*, and *ova žen**a*** takes *je*."),
            M("A stress that moves", "Four common neuter nouns shift their stress in the plural: **JE**-*zero* but *je*-**ZE**-*ra*, and *ime* (name) becomes *i*-**ME**-*na*. Yes, there's an extra -n-: *imena, vremena* (times), *ramena* (shoulders)."),
            M("Children come later", "*dijete* has no ordinary plural. *Children* is *djeca*, a word with rules of its own."),
        ]),
      T("*Those are* is **to su**. Only the verb changes, *to* stays the same: **To su pisma od bake.** Several masculine things have endings of their own. They come in chapter 29.",
        q=Q("*Those are my books.* ___ moje knjige.", ["To su", "To je"], "To su", "Several books: su. *to* itself never changes."),
        more=[
            M("Animals and their default", "For most animals and people, the masculine stands for the whole group. For some, it's the feminine: *mačke* are cats of any kind, *krave* are cows, *patke* are ducks. Males have a word of their own: *mačak* is a tomcat."),
        ]),
      goal="Count more than one"),
    P("adj-pl", "The apples are red", "Adjectives copy the noun: -e for several feminine things (jabuke su crvene), -a for several neuter ones (jezera su duboka).",
      T("The adjective copies the noun in the plural too. With several feminine things it ends in **-e**, even if the noun itself ends in -i:",
        table=[["Jabuk**e** su crven**e**.", "The apples are red."], ["Noći su dug**e**.", "The nights are long."]],
        q=Q("Karte su ___.", ["skupe", "skupa"], "skupe", "karta, karte: skup**e**.", en="The tickets are expensive."),
        more=[
            M("Same endings as the noun, for once", "In the plural, adjectives and nouns mostly look alike: *crven**e** jabuk**e***, *dubok**a** jezer**a***. Only nouns like *noć* stand out: *dug**e** noć**i***."),
            M("A walk through a sentence", "Take *The red shoes are expensive*: *cipel**e*** is feminine plural. So *crven**e***, then *su* because there are several, then *skup**e***: **Crvene cipele su skupe.** Once you have the noun, the rest follows."),
        ]),
      T("**moj, ovaj** and **taj** are adjectives too, so they do the same: **moje** knjige, **ove** cipele.",
        q=Q("*Whose are these shoes?* Čije su ___ cipele?", ["ove", "ova"], "ove", "cipele is feminine: ov**e**, and čij**e** too."),
        more=[
            M("My mom and grandma", "If one word describes two people, Croatian looks only at the first: ***Moja** mama i baka su ovdje.* Logically, you'd expect *moje*, but hardly anybody says that."),
        ]),
      BITE,
      T("With several neuter things, both words end in **-a**. It looks like one feminine thing, but **su** shows that there are several:",
        table=[["Jezer**a** su dubok**a**.", "The lakes are deep."], ["Pism**a** su kratk**a**.", "The letters are short."]],
        q=Q("Sela su ___.", ["mala", "male"], "mala", "sel**o**, sel**a**: mal**a**. It looks like the feminine ending, but the su tells you there are several.", en="The villages are small."),
        more=[
            M("In the accusative", "Nothing changes: *Vidim dubok**a** jezer**a***, *Kupujem crven**e** jabuk**e***. For feminine and neuter, one form does for both cases in the plural."),
        ]),
      goal="Describe your things"),
    P("only-pl", "Trousers, glasses, doors", "hlače, naočale, vrata and novine are always plural: Gdje su moje naočale? Vrata su otvorena.",
      T("Some things are always plural, even if there's just one. In English, that's *trousers* and *glasses*. In Croatian, doors and newspapers are plural too:",
        table=[["**hlače**", "trousers"], ["**naočale**", "glasses"], ["**vrata**", "a door"], ["**novine**", "a newspaper"]],
        q=Q("*Where are my glasses?* Gdje ___ moje naočale?", ["su", "je"], "su", "Always plural, even if it's just one pair: su."),
        more=[
            M("More of them", table=[["**škare**", "scissors"], ["**traperice**", "jeans"], ["**gaće**", "underpants"], ["**leđa**", "a back"], ["**usta**", "a mouth"], ["**pluća**", "lungs"]]),
            M("Be careful with gaće", "In Dalmatia, *gaće* are just trousers. Someone from Zagreb hears *underpants*. It leads to funny misunderstandings."),
            M("In Serbia", "Trousers are *pantalone* there, scissors *makaze* and glasses *naočare*."),
        ]),
      T("So their verb and adjective are plural as well. **vrata** is neuter and takes **-a**. The other three are feminine and take **-e**:",
        table=[["Vrata su otvoren**a**.", "The door is open."], ["Hlače su skup**e**.", "The trousers are expensive."]],
        q=Q("*The door is closed.* Vrata su ___.", ["zatvorena", "zatvoreno"], "zatvorena", "One door, but plural in Croatian: vrata su zatvoren**a**."),
        more=[
            M("One door or two?", "You can't hear it: *Vrata su otvorena* fits both. If the number matters, Croatian has special number words for such nouns, *jedna vrata, dvoja vrata*. They come much later."),
            M("This and that", "*to* stays, the rest is plural: *To **su** moj**e** naočale.* These are my glasses."),
        ]),
      goal="Find your glasses"),
    P("past-pl", "They were, and each other", "In the past, things copy the noun like adjectives do: Ptice su pjevale. Vrata su bila otvorena. With several people, se can be each other.",
      T("In the past, things copy the noun too. All feminine nouns take **-le**, not only women, and neuter nouns take **-la**:",
        table=[["Ptic**e** su pjeva**le**.", "The birds were singing."], ["Jezer**a** su bi**la** hladna.", "The lakes were cold."]],
        q=Q("Cipele su ___ skupe.", ["bile", "bili"], "bile", "cipele are feminine: bi**le** skup**e**.", en="The shoes were expensive."),
        more=[
            M("The three endings", table=[["-li", "men, or a mixed group"], ["-le", "women, and all feminine things"], ["-la", "neuter things"]]),
            M("Two kinds of -la", "*Ana je bila* and *Jezera su bila* have the same ending. The helper tells them apart: **je** is one woman, **su** is several lakes."),
            M("Who's in the group?", table=[["Ana i Ivana su pjeva**le**.", "only women"], ["Ana i Ivan su pjeva**li**.", "one man is enough"], ["Ptice su pjeva**le**.", "ptica is feminine"], ["Sela su bi**la** mala.", "selo is neuter"]]),
        ]),
      BITE,
      T("When several people are involved, **se** can mean *each other*:",
        table=[["Ana i Ivan **se** vole.", "Ana and Ivan love each other."], ["Vid**imo se**!", "See you!", "we'll see each other"]],
        de="**Wir sehen uns**: it's the same idea.",
        q=Q("*Ne poznaju se.*", ["They don't know each other.", "They don't know him."], "They don't know each other.", "se points back at them: each other. *Him* would be ga."),
        more=[
            M("Four meanings of se", table=[["Ana se pere.", "herself"], ["Juha se kuha.", "nobody named"], ["Goran se boji.", "just part of the verb"], ["Ana i Ivan se vole.", "each other"]]),
            M("Where it stands", "*Ana i Ivan* fill the first place together, so se is the fourth word here and still *second*."),
        ]),
      goal="Tell a story"),
], {
    "title": "Plurals",
    "paragraphs": [
        "Feminine and neuter nouns look like their genitive, the form after od or čaša: jabuke, noći, sela. It works as subject and as object.",
        "Adjectives and the past copy the noun: -e and -le for feminine, -a and -la for neuter.",
        "For they, verbs change their last letter: pjeva – pjevaju, radi – rade, piše – pišu.",
        "Masculine nouns have a longer plural (filmovi, gradovi). It comes in chapter 29. Until then, look out for it on signs.",
        "People take -i as soon as there's a man among them: Ana i Ivan su umorni. Two women take -e: Ana i Ivana su umorne.",
    ],
    "table": {"head": ["one", "several", "past"], "rows": [
        ["Mačka je gladna.", "Mačke su gladne.", "Mačke su bile gladne."], ["Jezero je hladno.", "Jezera su hladna.", "Jezera su bila hladna."],
        ["Ana pjeva.", "Ana i Ivan pjevaju.", "Ana i Ivan su pjevali."]]},
    "examples": ["Ana i Ivan pjevaju.", "Volim jabuke.", "Jezera su duboka.", "Ptice su pjevale."],
}, [
    S("Ana i Ivan pjevaju.", "Ana and Ivan are singing.", "they", pick=("pjevaju", ["pjevaju", "pjeva", "pjevamo"]), mean=["Ana is singing for Ivan."]),
    S("Mama i tata gledaju televiziju.", "Mom and Dad are watching TV.", "they", pick=("gledaju", ["gledaju", "gleda", "gledate"]), mean=["Mom is watching TV."]),
    S("Čekaju nas.", "They're waiting for us.", "they", pick=("Čekaju", ["Čekaju", "Čeka", "Čekamo"]), mean=["We're waiting for them."], wrong=["Čeka", "nam"]),
    S("Goran i Luka igraju nogomet.", "Goran and Luka are playing football.", "they", pick=("igraju", ["igraju", "igra", "igramo"]), mean=["Goran and Luka are watching football."]),
    S("Imaju novi auto.", "They have a new car.", "they", pick=("Imaju", ["Imaju", "Ima", "Imamo"]), mean=["He has a new car."], alt=["Oni imaju novi auto."]),
    S("Ne poznaju Anu.", "They don't know Ana.", "they", bite=2, pick=("poznaju", ["poznaju", "poznaje", "poznajem"]), mean=["Ana doesn't know them."]),
    S("Mama i tata rade.", "Mom and Dad are working.", "they", bite=2, pick=("rade", ["rade", "radi", "radimo"]), mean=["Mom and Dad are sleeping."]),
    S("Ana i Ivan uče njemački.", "Ana and Ivan are learning German.", "they", bite=2, pick=("uče", ["uče", "uči", "učimo"]), mean=["Ana and Ivan speak German."]),
    S("Uvijek piju kavu.", "They always drink coffee.", "they", bite=2, pick=("piju", ["piju", "pije", "pijemo"]), mean=["We always drink coffee."]),
    S("Danas idu na plažu.", "They're going to the beach today.", "they", bite=2, pick=("idu", ["idu", "ide", "idemo"]), alt=["Idu danas na plažu."], mean=["We're going to the beach today."]),
    S("Žive u Njemačkoj.", "They live in Germany.", "they", bite=2, pick=("Žive", ["Žive", "Živi", "Živimo"]), mean=["She lives in Germany."], alt=["Oni žive u Njemačkoj."]),
    # Several
    S("Volim jabuke.", "I like apples.", "pl", pick=("jabuke", ["jabuke", "jabuka", "jabuku"]), mean=["I like this apple."], wrong=["jabuka", "Vole"]),
    S("Mačke spavaju.", "The cats are sleeping.", "pl", pick=("Mačke", ["Mačke", "Mačka", "Mačku"]), mean=["The cat is sleeping."], wrong=["Mačka", "spava"]),
    S("Ana čita knjige.", "Ana reads books.", "pl", pick=("knjige", ["knjige", "knjigu", "knjiga"]), mean=["Ana is reading a book."]),
    S("Žene plešu.", "The women are dancing.", "pl", pick=("plešu", ["plešu", "pleše", "plešem"]), mean=["The woman is dancing."], wrong=["Žena", "pleše"]),
    S("Trebam karte za koncert.", "I need tickets for the concert.", "pl", pick=("karte", ["karte", "kartu", "karta"]), alt=["Trebaju mi karte za koncert."], mean=["I need a ticket for the concert."]),
    S("Ana piše pisma.", "Ana writes letters.", "pl", bite=2, pick=("pisma", ["pisma", "pismo", "pismu"]), mean=["Ana is writing a letter."]),
    S("To su pisma od bake.", "Those are letters from Grandma.", "pl", bite=2, pick=("su", ["su", "je", "smo"]), alt=["Ovo su pisma od bake."], mean=["That's a letter from Grandma."]),
    S("Vidim jezera.", "I can see the lakes.", "pl", bite=2, pick=("jezera", ["jezera", "jezero", "jezeru"]), mean=["I can see the lake."], wrong=["jezero", "Vide"]),
    S("Ne razumijem pitanja.", "I don't understand the questions.", "pl", bite=2, pick=("pitanja", ["pitanja", "pitanje", "pitanju"]), mean=["I don't understand the question."], wrong=["pitanje", "razumiju"]),
    S("Ne znam te riječi.", "I don't know those words.", "pl", bite=2, pick=("riječi", ["riječi", "riječ"]), mean=["I don't know that word."], sense={"te": "te²"}),
    # Adjectives
    S("Jabuke su crvene.", "The apples are red.", "adj-pl", pick=("crvene", ["crvene", "crvena", "crveni"]), mean=["The apple is red."]),
    S("Noći su duge.", "The nights are long.", "adj-pl", pick=("duge", ["duge", "duga", "dugi"]), mean=["The night is long."], wrong=["duga", "je"]),
    S("Naše mačke su gladne.", "Our cats are hungry.", "adj-pl", pick=("gladne", ["gladne", "gladna", "gladni"]), alt=["Naše su mačke gladne."], mean=["Our cat is hungry."]),
    S("Učim nove riječi.", "I'm learning new words.", "adj-pl", pick=("nove", ["nove", "novu", "nova"]), mean=["I'm learning a new word."]),
    S("Čije su ove cipele?", "Whose are these shoes?", "adj-pl", pick=("ove", ["ove", "ovu", "ova"]), mean=["Where are my shoes?"]),
    S("Jezera su duboka.", "The lakes are deep.", "adj-pl", bite=2, pick=("duboka", ["duboka", "duboke", "duboko"]), mean=["The lake is deep."]),
    S("Sela su mala.", "The villages are small.", "adj-pl", bite=2, pick=("mala", ["mala", "male", "malo"]), mean=["The village is small."], wrong=["je", "male"]),
    S("Ova pitanja su teška.", "These questions are difficult.", "adj-pl", bite=2, pick=("teška", ["teška", "teške", "teško"]), alt=["Ova su pitanja teška."], mean=["This question is difficult."]),
    S("Tvoja pisma su kratka.", "Your letters are short. (to a friend)", "adj-pl", bite=2, pick=("Tvoja", ["Tvoja", "Tvoje", "Tvoj"]), alt=["Tvoja su pisma kratka."], mean=["Your letter is short. (to a friend)"]),
    # Only plural
    S("Gdje su moje naočale?", "Where are my glasses?", "only-pl", pick=("su", ["su", "je", "sam"]), mean=["Whose glasses are these?"]),
    S("Trebam nove hlače.", "I need new trousers.", "only-pl", pick=("nove", ["nove", "novu", "novi"]), alt=["Trebaju mi nove hlače."], mean=["I need a new T-shirt."]),
    S("Tata čita novine.", "Dad is reading the newspaper.", "only-pl", pick=("novine", ["novine", "knjige", "naočale"]), mean=["Dad is reading a book."]),
    S("Vrata su otvorena.", "The door is open.", "only-pl", pick=("otvorena", ["otvorena", "otvorene", "otvoreno"]), mean=["The door is closed."]),
    S("Ove hlače su preskupe.", "These trousers are too expensive.", "only-pl", pick=("Ove", ["Ove", "Ova", "Ovaj"]), alt=["Ove su hlače preskupe."], mean=["These trousers are too short."]),
    S("Vrata su zatvorena.", "The door is closed.", "only-pl", pick=("su", ["su", "je", "se"]), mean=["The door is open."]),
    # Past, each other
    S("Ptice su pjevale.", "The birds were singing.", "past-pl", pick=("pjevale", ["pjevale", "pjevali", "pjevala"]), mean=["The birds are singing."]),
    S("Mačke su spavale na stolu.", "The cats were sleeping on the table.", "past-pl", pick=("spavale", ["spavale", "spavali", "spavala"]), mean=["The cat was sleeping on the table."]),
    S("Cipele su bile skupe.", "The shoes were expensive.", "past-pl", pick=("bile", ["bile", "bila", "bili"]), mean=["The shoes are expensive."]),
    S("Vrata su bila otvorena.", "The door was open.", "past-pl", pick=("bila", ["bila", "bile", "bilo"]), mean=["The door is open."]),
    S("Jezera su bila hladna.", "The lakes were cold.", "past-pl", pick=("bila", ["bila", "bile", "bili"]), mean=["The lakes are cold."]),
    S("Ana i Ivan se vole.", "Ana and Ivan love each other.", "past-pl", bite=2, pick=("vole", ["vole", "voli", "volimo"]), mean=["Ana loves Ivan's sister."], sense={"se": "se²"}),
    S("Ne poznaju se.", "They don't know each other.", "past-pl", bite=2, pick=("se", ["se", "ga", "im"]), mean=["They don't know him."], wrong=["ga", "poznaje"], sense={"se": "se²"}),
    S("Vidimo se sutra!", "See you tomorrow!", "past-pl", bite=2, pick=("se", ["se", "ga", "nas"]), mean=["See you tonight!"], sense={"se": "se²"}),
    S("Kada se vidimo?", "When will we see each other?", "past-pl", bite=2, pick=("vidimo", ["vidimo", "vidim", "vide"]), alt=["Kad se vidimo?"], mean=["When will they see us?"], sense={"se": "se²"}),
    S("Goran i Luka se dobro poznaju.", "Goran and Luka know each other well.", "past-pl", bite=2, pick=("poznaju", ["poznaju", "poznaje", "poznajemo"]), alt=["Goran i Luka dobro se poznaju."],
      mean=["Goran and Luka are good friends of ours."], sense={"se": "se²"}),
    # Practice
    X("Moje naočale su bile u torbi.", "My glasses were in the bag.", "past-pl", pick=("bile", ["bile", "bila"]), alt=["Moje su naočale bile u torbi."], mean=["My glasses are in the bag."]),
    X("Ne razumiju me.", "They don't understand me.", "they", bite=2, pick=("razumiju", ["razumiju", "razumije"]), mean=["I don't understand them."], wrong=["mi", "razumije"]),
    X("Anine cipele su crvene.", "Ana's shoes are red.", "adj-pl", pick=("Anine", ["Anine", "Anina"]), alt=["Anine su cipele crvene."], mean=["Ana's bag is red."]),
    X("Nedostaju mi Ana i Ivan.", "I miss Ana and Ivan.", "they", pick=("Nedostaju", ["Nedostaju", "Nedostaje"]), alt=["Ana i Ivan mi nedostaju.", "Fale mi Ana i Ivan."], mean=["Ana and Ivan miss me."]),
    X("Ptice pjevaju od jutra do večeri.", "The birds sing from morning till evening.", "pl", pick=("Ptice", ["Ptice", "Ptica"]), mean=["The bird sings in the evening.", "The birds sing until morning."], sense={"večeri": "večeri²"}),
    X("Goran i Luka se vraćaju s posla.", "Goran and Luka are coming back from work.", "they", pick=("vraćaju", ["vraćaju", "vraća"]), mean=["Goran and Luka are going to work."]),
    X("Sinoć su vrata bila zatvorena.", "The door was closed last night.", "past-pl", pick=("bila", ["bila", "bilo"]), alt=["Vrata su sinoć bila zatvorena."], mean=["The door was open last night."]),
    X("Naša jezera su lijepa.", "Our lakes are beautiful.", "adj-pl", bite=2, pick=("lijepa", ["lijepa", "lijepe"]), alt=["Naša su jezera lijepa."], mean=["Our lake is beautiful."]),
    # Two sentences in one
    J("Mama i tata rade, a ja spavam.", "Mom and Dad are working, but I'm asleep.", "they", "Mama i tata rade.", "Ja spavam.", pick=("rade", ["rade", "radi", "radim"]), mean=["Mom and Dad are asleep, but I'm working."]),
    J("Ne čitam jer nemam svoje naočale.", "I'm not reading because I don't have my glasses.", "only-pl", "Ne čitam.", "Nemam svoje naočale.", pick=("svoje", ["svoje", "svoj", "svoju"]), alt=["Ne čitam jer nemam naočale.", "Ne čitam jer nemam moje naočale."], mean=["I'm not reading because I don't have my book."],
      form="naočale is always plural and takes **-e**, like several feminine things: **svoje** naočale."),
    J("Mačke su gladne jer nema ribe.", "The cats are hungry because there's no fish.", "adj-pl", "Mačke su gladne.", "Nema ribe.", pick=("gladne", ["gladne", "gladna", "gladni"]), mean=["The cats aren't hungry because there's fish."], sense={"nema": "nema²"}),
], Story("Fleka i mačke", "Fleka and the cats",
    L("baka", "Gdje su moje naočale?", "Where are my glasses?"),
    L("ivan", "Jučer su bile na stolu.", "They were on the table yesterday."),
    L("ana", "Vrata su otvorena! Fleka nije doma!", "The door is open! Fleka isn't at home!",
      ask=("What has Ana noticed?", ["The door is open.", "The door is closed."], "The door is open.", "Vrata su otvoren**a**: one door, but plural.")),
    L("ivan", "Evo ga! Čije su te mačke?", "Here he is! Whose are those cats?", sense={"te": "te²"},
      ask=("Who is with Fleka?", ["cats", "one cat"], "cats", "mačk**e**: more than one.")),
    L("ivana", "Mačke se ne boje psa?", "The cats aren't afraid of the dog?"),
    L("baka", "Fleka ima moje naočale!", "Fleka has my glasses!",
      ask=("Where are the glasses?", ["Fleka has them.", "on the table"], "Fleka has them.", "Mystery solved.")),
    L(None, "Fleka i mačke se vole.", "Fleka and the cats love each other.", sense={"se": "se²"}),
))

"""EC 5: the accusative for every other noun. Things stay, people and animals add -a, some nouns shorten first."""
from fleka import (BITE, L, M, P, Q, S, Story, T, X, chapter, decoys, forms, means, names, noun_alive, noun_thing, show, verbs)

for lemma, g, dl in [
    ("pivo", "piva", "pivu"), ("more", "mora", "moru"), ("vino", "vina", "vinu"), ("auto", "auta", "autu"),
    ("pismo", "pisma", "pismu"), ("voće", "voća", "voću"), ("film", "filma", "filmu"), ("kruh", "kruha", "kruhu"),
    ("sok", "soka", "soku"), ("vlak", "vlaka", "vlaku"),
]:
    noun_thing(lemma, g, dl)
for lemma, ag, dl in [
    ("brat", "brata", "bratu"), ("galeb", "galeba", "galebu"), ("pas", "psa", "psu"), ("magarac", "magarca", "magarcu"),
    ("Goran", "Gorana", "Goranu"), ("Ivan", "Ivana", "Ivanu"), ("Josip", "Josipa", "Josipu"),
    ("Marko", "Marka", "Marku"), ("Dario", "Darija", "Dariju"), ("Hrvoje", "Hrvoja", "Hrvoju"),
]:
    noun_alive(lemma, ag, dl)
verbs("""
vidjeti vidi
voljeti voli
poznavati poznaje
rezati reže
znati
""")
means("""
film: movie
sok: juice
kruh: bread
vlak: train
pivo: beer
more: sea, seaside
vino: wine
voće: fruit
pismo: letter
auto: car
rezati: to cut
voljeti: to love, to like
vidjeti: to see
poznavati: to know (a person)
brat: brother
galeb: seagull
pas: dog
magarac: donkey
koga: who (as the object)
i: and
znati: to know (a fact)
""")
names("Josip", "Ante", "Dario", "Hrvoje", "Kruno", "Brad", "Pitt")
forms("""
antu: Ante
krunu: Kruno
brada: Brad
pitta: Pitt
""")
show("""
pas: pas (psa)
magarac: magarac (magarca)
""")
decoys("""
kruh: sok
film > vlak
vlak > film
ručak > kruh
pivo: mlijeko
more > film
vino > pivo
voće > kruh
pismo > knjigu
auto > vlak
brata > sestru
konja > brata
psa: magarca
vidi: gleda
vidim: gledam
voli > pije
poznaje > čeka
poznajem > čekam
znam > imam
""")

CH = chapter(5, [
    P("no-change", "Things don't change", "Things that end in a consonant, and nouns in -o or -e, look the same as objects: Gledam film. Pijem pivo.",
      T("In the accusative, -a becomes -u. **Things** that end in a consonant are easier: they don't change at all. As an object, the word looks just like in the dictionary:",
        table=[["kava", "coffee", "Pijem kav**u**."], ["sok", "juice", "Pijem sok."], ["film", "movie", "Gledam film."]],
        q=Q("*kruh* is bread. Jedem ___.", ["kruh", "kruhu"], "kruh", "Things that end in a consonant stay as they are. Less to learn!",
            en="I'm eating bread."),
        more=[
            M("Nominative and accusative look alike", "So *sok* can be either one. You can tell only from its job in the sentence: in *Pijem sok*, you're the one drinking, so the juice is the object."),
            M("How nouns end", "Nearly every Croatian noun ends in **-a**, in **-o** or **-e**, or in a **consonant**. Nouns in -i and -u are rare and mostly foreign, like *taksi*. So three groups are enough to sort almost everything."),
        ]),
      BITE,
      T("Nouns in **-o** and **-e** don't change either:", table=[["pivo", "beer", "Pijem pivo."], ["more", "sea", "Gledam more."]],
        de="Like das Bier, das Meer: with *das*, nominative and accusative look the same in German too.",
        q=Q("Which one changes as an object?", ["voda", "mlijeko"], "voda", "Only -a changes: Pijem vod**u**, but Pijem mlijeko."),
        more=[
            M("Latin again", "Nouns in -o and -e are neuter, and neuter nouns have the same nominative and accusative in Latin too: *vinum* stays *vinum*, and *vino* (wine) stays *vino*. It has been like that for thousands of years."),
            M("Verbs in -jeti", "Two verbs in this chapter look irregular but follow a rule: nearly all verbs in **-jeti** end in **-i**. *vidjeti* is also *can see*:",
              table=[["vidjeti", "vid**i**", "to see"], ["voljeti", "vol**i**", "to love, to like"]]),
        ]),
      goal="Choose something to eat"),
    P("add-a", "Men and animals add -a", "Men and animals that end in a consonant add -a as objects: brat → brata, konj → konja.",
      T("If a noun ends in a consonant, Croatian wants to know if it's a **man or an animal**. They add **-a** in the accusative. Things stay the same, and so do women's names like Ines:",
        table=[["film", "Gledam film.", "a thing"], ["konj", "Gledam konj**a**.", "an animal: a horse"],
               ["brat", "Gledam brat**a**.", "a man: a brother"]],
        de="Ich sehe **den** Film, **den** Bruder: German treats both alike. Croatian asks: is it alive?",
        q=Q("Čekam ___. (Goran)", ["Gorana", "Goran"], "Gorana", "Goran is a man, and his name ends in a consonant. So he adds an -a: Goran**a**.",
            en="I'm waiting for Goran."),
        more=[
            M("What counts as alive?", "People and animals, from the gull to the fish. Plants don't count, and neither do things that move by themselves, like a train: *Čekam vlak.* I'm waiting for the train."),
            M("Names of several words", "Each part of a man's name gets its ending, and foreign names do too:",
              table=[["Ivan Horvat", "Čekam Ivan**a** Horvat**a**."], ["Brad Pitt", "Gledam Brad**a** Pitt**a**."]]),
            M("Only here", "Alive or not matters in just one place: the accusative of nouns that end in a consonant. No other case will ask you. Russian makes the same distinction, and its words for brother and horse even get the same -a."),
            M("čovjek and muž", "**čovjek** is a man in the sense of a human being. **muž** is a husband. In Bosnia and Montenegro, people say *čovjek* for both."),
        ]),
      BITE,
      T("Careful with **Ivan** (a man) and **Ivana** (a woman). Each follows its own rule: Ivan adds -a, Ivana swaps her -a for -u. So *Ivana* is either her name, or Ivan as the object:",
        table=[["Ivan", "Čekam Ivan**a**."], ["Ivana", "Čekam Ivan**u**."]],
        q=Q("*Josip poznaje Ivana.* Who does Josip know?", ["Ivan, a man", "Ivana, a woman"], "Ivan, a man",
            "As an object, Ivan becomes Ivan**a**. The woman would be Ivan**u**."),
        more=[
            M("Why this matters so much", "If you miss the ending, you miss who it is about. Go back to the nominative: what would the name be if the person came in and said it? *Ivana* as an object is Ivan, *Ivanu* is Ivana."),
            M("Two verbs for know", "German has two, and so does Croatian. English is the odd one out:",
              table=[["**poznavati** (poznaje)", "kennen", "to know a person or a city"], ["**znati**", "wissen", "to know a fact"]]),
        ]),
      T("That's the whole accusative for a single thing. Only two kinds of nouns change:",
        table=[["ends in -a", "**-u**", "kava → kav**u**"], ["man or animal, in a consonant", "add **-a**", "brat → brat**a**"],
               ["thing, in a consonant", "–", "film"], ["ends in -o or -e", "–", "pivo"]],
        title="All the accusative endings",
        q=Q("Which two are both objects?", ["vodu, konja", "voda, konj"], "vodu, konja", "vod**a** takes -u. konj is an animal and ends in a consonant, so it adds -a."),
        more=[
            M("What's missing", "One small group: a few feminine nouns end in a consonant, like *noć* (night). They're feminine, so they don't add an -a, and they don't change at all in the accusative. You'll meet them in chapter 10."),
            M("How to use the table", "Ask two questions, in this order: what's the last letter? If it's a consonant: is it a man or an animal?"),
        ]),
      goal="Say who you know"),
    P("case-base", "Some nouns shorten first", "Some nouns lose their last a before the ending: pas → psa. Men's names in -o swap it for -a: Marko → Marka.",
      T("In some nouns, the **a** before the last letter is only there while nothing follows. Add an ending, and that a drops out:",
        table=[["pas", "dog", "Vidim **psa**."], ["magarac", "donkey", "Vidim **magarca**."]],
        de="As in German dunk**e**l → dunkle: the weak vowel drops out.",
        q=Q("Imam ___. (pas)", ["psa", "pasa"], "psa", "pas loses its a, then adds the ending: psa. Word cards show it in brackets: pas (psa).",
            en="I have a dog."),
        more=[
            M("Why there's an a at all", "Nobody wants to say *ps*. So the word gets a helping vowel, and as soon as an ending brings a vowel of its own, the a isn't needed anymore. Grammars call it the *fleeting a*. The short form, ps-, is what all other cases are built on, not just this one."),
            M("Often it's -ac", "Nouns in **-ac** nearly always do it. Sometimes the consonant before it adapts too:",
              table=[["magarac", "magar**ca**", "donkey"], ["vrabac", "vra**pca**", "sparrow"], ["otac", "o**ca**", "father"], ["sudac", "su**ca**", "judge, also spelled *sudca*"]]),
            M("Things have it as well", "*ručak* (lunch) works the same way, but as an object you can't see it: things don't change in the accusative. The short form turns up in later cases."),
            M("Not every a is fleeting", "*brat* keeps its a, because without it there'd be no vowel left to hold on to in *brt*-. For longer words, look at the brackets on the card."),
        ]),
      BITE,
      T("Men's names in **-o** swap it for **-a**. A few short names like **Ante** take **-u**, as if they ended in -a:",
        table=[["Marko", "Čekam Mark**a**."], ["Ante", "Čekam Ant**u**."]],
        q=Q("Ana traži ___. (Marko)", ["Marka", "Marko"], "Marka", "Marko → Marka.", en="Ana is looking for Marko."),
        more=[
            M("Three groups of men's names", "Names in a consonant are the normal case. Those in a vowel split up:",
              table=[["Marko, Darko, Hrvoje", "vowel out, **-a** in", "Mark**a**, Hrvoj**a**"], ["Mario, Dario", "a **j** slips in", "Mari**ja**, Dari**ja**"], ["Ante, Stipe, Ivo", "like nouns in -a", "Ant**u**, Stip**u**, Iv**u**"]]),
            M("Where the last group comes from", "These were once pet names: Ante is short for Antun, Stipe for Stjepan. Many are official names today. You can't tell from the name which group it belongs to, so listen to what people say."),
            M("Marijo", "The j is so clearly there that some people write it even in the nominative: besides Mario, there's also *Marijo*."),
        ]),
      goal="Talk about your dog"),
    P("koga-sto", "Who or what?", "Ask koga for people and animals, što for things. The answer stays in the accusative.",
      T("To ask about the object, start with **koga** for people and animals, and with **što** for things. The rest stays as it is:",
        table=[["**Koga** Goran čeka?", "Who is Goran waiting for?"], ["**Što** Goran gleda?", "What is Goran watching?"]],
        de="koga is **wen**, što is **was**.",
        q=Q("___ Ana traži? Psa.", ["Koga", "Što"], "Koga", "A dog is alive, so the question is koga: *wen*, not *was*."),
        more=[
            M("koga or kog", "Both are right, and *kog* is just shorter. As with *što* and *šta*, you'll hear both every day."),
            M("Animals are a koga", "The question follows the same line as the ending -a: people and animals on one side, things on the other. If you don't know whether it's alive, ask with što."),
        ]),
      BITE,
      T("A one-word answer is still the object, so it stays in the accusative: **Koga čekaš? Anu.** And if you have no idea, say **Ne znam**, *I don't know*.",
        q=Q("*Koga Ivan čeka?* You say: ___.", ["Brata", "Brat"], "Brata", "The answer is still the object: brata.", en="Who is Ivan waiting for? His brother."),
        more=[
            M("Why the case matters even here", "The answer is a shortened sentence: *(Čekam) Anu.* If you say just *Ana*, it sounds as if Ana were the one doing something."),
            M("Ne znam", "With such a short verb, the stress jumps onto ne almost everywhere in Croatia: **NE** *znam*. It sounds like one word, and that's why many Croatians write *neznam*. The correct spelling has two words."),
            M("Different words next door", table=[["kruh (bread)", "*hljeb* in most of Bosnia, *hleb* in Serbia"], ["vlak (train)", "*voz* in both"]]),
        ]),
      goal="Ask who it is"),
], {
    "title": "Accusative",
    "paragraphs": [
        "Nouns in -a change -a to -u. Nouns in -o or -e, and things ending in a consonant, don't change at all.",
        "Male people and animals ending in a consonant add -a: Ana čeka Gorana.",
        "Some nouns lose a vowel before the ending: pas → psa. Easy Croatian calls ps- the case-base and writes pas (ps-).",
        "Ask about objects with koga (who) and što (what). The answer stays in A: Koga čekaš? Anu.",
    ],
    "table": {"head": ["N", "A", "Why"], "rows": [
        ["kava", "kavu", "-a → -u"], ["pivo", "pivo", "-o: no change"], ["film", "film", "a thing: no change"],
        ["brat", "brata", "a person: add -a"], ["pas", "psa", "loses its a first"], ["Marko", "Marka", "-o → -a"]]},
    "examples": ["Pijem pivo.", "Ana gleda film.", "Ivan čeka brata.", "Ana gleda psa."],
}, [
    # Things
    S("Ana gleda film.", "Ana is watching a movie.", "no-change", pick=("film", ["film", "filma", "filmu"]), wrong=["filmu"]),
    S("Goran pije sok.", "Goran is drinking juice.", "no-change", pick=("sok", ["sok", "soka"]), alt=["Goran pije đus."]),
    S("Jedem kruh.", "I'm eating bread.", "no-change", pick=("kruh", ["kruh", "kruhu", "kruha"])),
    S("Čekam vlak.", "I'm waiting for a train.", "no-change", pick=("vlak", ["vlak", "vlaka"])),
    S("Ivana kuha ručak.", "Ivana is cooking lunch.", "no-change", pick=("ručak", ["ručak", "ručka"])),
    S("Pijem pivo.", "I'm drinking beer.", "no-change", bite=2, pick=("pivo", ["pivo", "pivu", "piva"])),
    S("Ana gleda more.", "Ana is watching the sea.", "no-change", bite=2, pick=("more", ["more", "moru", "mora"])),
    S("Ivan pije mlijeko.", "Ivan is drinking milk.", "no-change", bite=2, pick=("mlijeko", ["mlijeko", "mlijeku", "mlijeka"])),
    S("Goran treba pivo.", "Goran needs a beer.", "no-change", bite=2, pick=("pivo", ["pivo", "pivu"])),
    # People and animals
    S("Ivan čeka brata.", "Ivan is waiting for his brother.", "add-a", chip=("brat", "a", ["a", "u"])),
    S("Ana gleda konja.", "Ana is watching a horse.", "add-a", pick=("konja", ["konj", "konja", "konju"])),
    S("Ana čeka Gorana.", "Ana is waiting for Goran.", "add-a", pick=("Gorana", ["Goran", "Gorana", "Goranu"]),
      mean=["Goran is waiting for Ana."]),
    S("Vidim konja.", "I can see a horse.", "add-a", pick=("konja", ["konj", "konja"]), note="*I can see* is simply **vidim**.",
      alt=["Mogu vidjeti konja."]),
    S("Imam brata.", "I have a brother.", "add-a", chip=("brat", "a", ["a", "u"]), mean=["I have a sister."]),
    S("Josip poznaje Ivana.", "Josip knows Ivan.", "add-a", bite=2, pick=("Ivana", ["Ivan", "Ivana"]), mean=["Josip knows Ivana."],
      ask=[("Who does Josip know?", ["Ivan, a man", "Ivana, a woman"], "Ivan, a man", "Ivan + -a. The woman would be Ivan**u**.")]),
    S("Čekam Ivanu.", "I'm waiting for Ivana.", "add-a", bite=2, pick=("Ivanu", ["Ivana", "Ivanu"]), mean=["I'm waiting for Ivan."],
      why="Ivana, a woman, becomes Ivan**u**. Ivan, a man, becomes Ivan**a**."),
    S("Čekam Ivana.", "I'm waiting for Ivan.", "add-a", bite=2, pick=("Ivana", ["Ivana", "Ivanu"]), mean=["I'm waiting for Ivana."],
      why="Ivan, a man, becomes Ivan**a**. Ivana, a woman, becomes Ivan**u**."),
    # Nouns that shorten
    S("Imam psa.", "I have a dog.", "case-base", pick=("psa", ["pas", "pasa", "psa"])),
    S("Ana gleda psa.", "Ana is watching a dog.", "case-base", pick=("psa", ["pas", "pasa", "psa"])),
    S("Ana vidi magarca.", "Ana sees a donkey.", "case-base", pick=("magarca", ["magarac", "magaraca", "magarca"])),
    S("Tražim psa.", "I'm looking for my dog.", "case-base", pick=("psa", ["pas", "psa"]), wrong=["pas", "Čekam"], alt=["Tražim svog psa."]),
    S("Ana čeka Marka.", "Ana is waiting for Marko.", "case-base", bite=2, pick=("Marka", ["Marko", "Marka", "Marku"]),
      mean=["Marko is waiting for Ana."]),
    S("Poznajem Marka.", "I know Marko.", "case-base", bite=2, pick=("Marka", ["Marko", "Marka"])),
    S("Čekam Antu.", "I'm waiting for Ante.", "case-base", bite=2, pick=("Antu", ["Ante", "Antu", "Antea"]),
      why="Ante, Ivo and Kruno change like nouns in -a: Antu, Ivu, Krunu."),
    # Who or what?
    S("Koga Goran čeka?", "Who is Goran waiting for?", "koga-sto", pick=("Koga", ["Koga", "Što"]), mean=["Who is waiting for Goran?"],
      ask=[("Choose the answer.", ["Brata.", "Brat."], "Brata.", "The answer stays in the accusative.")]),
    S("Što Ana gleda?", "What is Ana watching?", "koga-sto", pick=("Što", ["Što", "Koga"]), mean=["Who is Ana watching?"],
      ask=[("Choose the answer.", ["Film.", "Filma."], "Film.", "A thing doesn't change.")]),
    S("Koga Ana traži?", "Who is Ana looking for?", "koga-sto", pick=("Koga", ["Koga", "Što"]), mean=["What is Ana looking for?"],
      ask=[("Choose the answer.", ["Marka.", "Marko."], "Marka.", "The answer stays in the accusative: Marko → Marka.")]),
    S("Koga čekaš?", "Who are you waiting for?", "koga-sto", bite=2, pick=("Koga", ["Koga", "Što"]), wrong=["Što", "čeka"],
      mean=["What are you waiting for?"], ask=[("Choose the answer.", ["Ivanu.", "Ivana."], "Ivanu.", "The answer stays in the accusative.")]),
    S("Ne znam.", "I don't know.", "koga-sto", bite=2, wrong=["zna", "imam"], speak=True, mean=["I know."]),
    S("Što Ivan pije?", "What is Ivan drinking?", "koga-sto", bite=2, wrong=["Koga"],
      ask=[("Choose the answer.", ["Sok.", "Soka."], "Sok.", "A thing doesn't change.")], mean=["What is Ivan eating?", "Who is Ivan waiting for?"]),
    # Practice
    X("Goran pije vino.", "Goran is drinking wine.", "no-change", wrong=["vinu"]),
    X("Trebam kruh i mlijeko.", "I need bread and milk.", "no-change", wrong=["kruha"], mean=["I have bread and milk."]),
    X("Jedem voće.", "I'm eating fruit.", "no-change", wrong=["voću", "voda"]),
    X("Pišem pismo.", "I'm writing a letter.", "no-change", wrong=["pismu", "Čitam"]),
    X("Ivana vozi auto.", "Ivana is driving a car.", "no-change", pick=("auto", ["auto", "autu", "auta"])),
    X("Vidim more.", "I can see the sea.", "no-change", wrong=["moru", "Imam"]),
    X("Ana voli pivo.", "Ana likes beer.", "no-change", pick=("pivo", ["pivo", "pivu"])),
    X("Režem kruh.", "I'm cutting bread.", "no-change", pick=("kruh", ["kruh", "kruha", "kruhu"])),
    X("Goran vidi galeba.", "Goran sees a seagull.", "add-a", wrong=["galeb", "psa"], mean=["Goran sees a dog."]),
    X("Volim Gorana.", "I love Goran.", "add-a", pick=("Gorana", ["Goran", "Gorana"]), mean=["Goran loves me."]),
    X("Sestra voli psa.", "My sister loves the dog.", "case-base", pick=("psa", ["pas", "psa"]), alt=["Moja sestra voli psa."],
      mean=["The dog loves my sister."]),
    X("Tata traži psa.", "Dad is looking for the dog.", "case-base", pick=("psa", ["pas", "psa"]), mean=["The dog is looking for Dad."]),
    X("Josip ne poznaje Hrvoja.", "Josip doesn't know Hrvoje.", "case-base", bite=2, pick=("Hrvoja", ["Hrvoje", "Hrvoja"])),
    X("Ne poznajem Darija.", "I don't know Dario.", "case-base", bite=2, pick=("Darija", ["Dario", "Darija", "Daria"])),
    X("Ne poznajem Krunu.", "I don't know Kruno.", "case-base", bite=2, pick=("Krunu", ["Kruno", "Krunu"]),
      why="Ante, Ivo and Kruno change like nouns in -a: Antu, Ivu, Krunu."),
    X("Gledam Brada Pitta.", "I'm watching Brad Pitt.", "add-a", why="Every part of a man's name adds -a: Brad Pitt → Brada Pitta."),
    X("Gorana čeka Ana.", "Ana is waiting for Goran.", "add-a", mean=["Goran is waiting for Ana."], speak=False,
      plain="Ana čeka Gorana.",
      why="Goran**a** is the accusative: Ana waits for Goran.",
      ask=[("Who is waiting?", ["Ana", "Goran"], "Ana", "Goran**a** is the object, so Ana is the one waiting.")]),
    X("Psa čeka Ivan.", "Ivan is waiting for the dog.", "case-base", mean=["The dog is waiting for Ivan."], speak=False,
      plain="Ivan čeka psa.",
      why="**Psa** is the accusative: Ivan is the one waiting.",
      ask=[("Who is waiting?", ["Ivan", "the dog"], "Ivan", "**psa** is the accusative of pas.")]),
], Story("Koga Fleka čeka?", "Who is Fleka waiting for?",
    L("ana", "Koga Fleka čeka?", "Who is Fleka waiting for?"),
    L("ivan", "Ne znam. Možda Gorana.", "I don't know. Maybe Goran.",
      ask=("Is Ivan sure?", ["No, it's a guess.", "Yes, he knows."], "No, it's a guess.", "Ne znam. Možda ...: I don't know. Maybe ...")),
    L("ana", "Ne, Goran nema psa. Fleka ne voli Gorana.", "No, Goran doesn't have a dog. Fleka doesn't like Goran."),
    L("ivan", "Vidim baku.", "I can see Grandma."),
    L("ana", "Baka ima kruh i ribu.", "Grandma has bread and fish.",
      ask=("So who is Fleka waiting for?", ["Baku.", "Baka.", "Gorana."], "Baku.", "Fleka čeka bak**u**: the answer stays in the accusative.")),
    L("ivan", "Fleka voli baku.", "Fleka loves Grandma.",
      ask=("Why does he, really?", ["She has fish.", "She knows Goran.", "She doesn't like dogs."], "She has fish.", "Baka ima ribu.")),
))

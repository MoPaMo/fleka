"""EC 14: adjectives with an object, and my."""
from fleka import (J, LEX, BITE, L, M, P, Q, S, Story, T, X, chapter, decoys, means, names, noun_a, noun_alive, noun_thing)

noun_thing("stan", "stana", "stanu")
for lemma, ag, dl in [("prijatelj", "prijatelja", "prijatelju"), ("dečko", "dečka", "dečku"), ("Damir", "Damira", "Damiru")]:
    noun_alive(lemma, ag, dl)
LEX["moj"] = [["moj", "masc"], ["moja", "fem"], ["moje", "neut"], ["moju", "fem A"],
              ["mog", "A, male person or animal"], ["mojeg", "A, male person or animal"]]
names("Damir")
means("""
moj: my, mine
prijatelj: friend
dečko: boyfriend; boy
cura: girlfriend; girl
stan: apartment
žena: wife; woman
""")
decoys("""
crvenu > crvena
crnu > bijelu
veliku > malu
hladnu > toplu
novu: staru
crnog > bijelog
velikog > malog
starog > mladog
mladog > starog
novi > novog
moj: moja
moja > moje
moju > moja
mog > moj
moje > moja
""")

CH = chapter(14, [
    P("fem-u", "A red apple: both get -u", "With a feminine object, the adjective ends in -u too: Jedem crvenu jabuku.",
      T("An adjective copies its noun's gender, and its **case** too. When a feminine noun is the object, **both** words end in **-u**:",
        table=[["Jabuka je crvena.", "The apple is red."], ["Jedem crven**u** jabuk**u**.", "I'm eating a red apple."]],
        q=Q("*crna mačka* is a black cat. Imam ___ mačku.", ["crnu", "crna"], "crnu", "The adjective makes the same change as the noun: -a, -a becomes -u, -u.",
            en="I have a black cat."),
        more=[
            M("Same letters by chance", "Here adjective and noun happen to end alike. That's luck, not the rule: each has its own set of endings. The next cards show pairs that don't match."),
            M("Everything that describes", "All adjectives before the noun change, however many there are: *Imam **malu crnu** mačku.* I have a small black cat."),
            M("Three questions", "Until it comes by itself, ask yourself these in order:",
              table=[["1", "What does it do here?", "It's eaten, so: accusative."], ["2", "Which gender is the noun?", "jabuka: feminine."], ["3", "Which ending goes with that?", "-u and -u: crven**u** jabuk**u**."]]),
        ]),
      BITE,
      T("Feminine nouns without -a, like *obitelj*, don't change in the accusative. But their adjective still takes its **-u**:", examples=["Imam veliku obitelj."],
        q=Q("*obitelj* is feminine without -a. Which word shows that it's an object?", ["veliku", "obitelj"], "veliku", "obitelj stays the same, velik**u** carries the -u."),
        more=[
            M("This is what gender is good for", "The noun says nothing here, so the adjective is your only clue. *Imam crven**u** krv*: I have red blood. That's why gender has to be learned for such nouns: it decides the form of every word around them."),
        ]),
      goal="Pick your apple"),
    P("alive", "A black dog: -og and -a", "With a man or an animal as the object, the adjective ends in -og: Imam crnog psa. After č, ć, š, ž, đ, j it's -eg.",
      T("Men and animals that end in a consonant add -a in the accusative. Their adjective takes a different ending, **-og**:",
        table=[["Pas je crn.", "The dog is black."], ["Imam crn**og** ps**a**.", "I have a black dog."]],
        de="ein**en** schwarz**en** Hund: German changes both words as well.",
        q=Q("*mali brat* is a little brother. Imam ___ brata.", ["malog", "mali"], "malog", "The noun adds -a, the adjective -og.", en="I have a little brother."),
        more=[
            M("Who counts as alive?", "Anything with a will of its own: people, animals, even the tiniest worm. Also angels, ghosts and robots. It isn't about biology but about how we see it."),
            M("Funny cases", table=[["rak", "a crab is alive, but the illness of the same name (cancer) isn't"], ["miš", "a mouse is alive, but a computer mouse usually isn't"], ["Hajduk", "the football club from Split is: *Gledam Hajduk**a***"]]),
            M("A longer version", "In books, you'll sometimes find **-oga** instead of -og: *velikoga konja*. It means the same and sounds a little solemn."),
            M("What it's good for", "Croatian words can change places. In *Konj vidi brat*, nobody could tell who sees whom. With an ending on the one who is seen, it's clear: *Konj vidi brat**a***, the horse sees my brother. A table rarely sees anyone, so things don't need this. Spanish marks people as objects for the same reason: *Veo **a** Juan*."),
            M("Dad needs a closer look", "*tata* and *Luka* are men with a noun in -a. The adjective goes by the gender, the noun by its ending: *Čekam mal**og** Luk**u***, I'm waiting for little Luka. Two rules, side by side."),
        ]),
      BITE,
      T("If the adjective ends in č, ć, š, ž, đ or j, -og becomes **-eg**. It's the same change from o to e as in *svježe*:", table=[["velik", "Vidim velik**og** konja.", "I can see a big horse."],
               ["smeđ", "Vidim smeđ**eg** konja.", "I can see a brown horse."]],
        q=Q("*smeđ* is brown. Vidim ___ psa.", ["smeđeg", "smeđog"], "smeđeg", "After č, ć, š, ž, đ and j, o becomes e.", en="I can see a brown dog."),
        more=[
            M("The rule behind it", "You've now seen o turn into e three times after a soft letter: *svjež**e***, *smeđ**e***, *smeđ**eg***. If an ending begins with o, expect an e after č, ć, š, ž, đ, j, lj and nj."),
            M("Old-fashioned forms", "In literature, you may come across *vidim crna konja*, with a noun's ending on the adjective. Nobody talks like that today. You can ignore it."),
            M("Pick the ending", table=[["star – star**og**", "ordinary letter: -og"], ["dobar – dobr**og**", "the a drops out first"], ["loš – loš**eg**", "soft letter: -eg"], ["smeđ – smeđ**eg**", "soft letter: -eg"]]),
        ]),
      goal="Describe your brother"),
    P("same", "A black car: nothing changes", "With things and neuter words, the adjective stays as it is before the noun: Vozim crni auto. Gledam plavo more.",
      T("Things and neuter nouns look the same in the accusative, so their adjective doesn't change either:",
        table=[["crni auto", "Vozim crni auto."], ["plavo more", "Gledam plavo more."]],
        q=Q("*novi stol* is a new table. Trebam ___ stol.", ["novi", "novog"], "novi",
            "A table isn't alive. If the noun doesn't change, neither does the adjective.", en="I need a new table."),
        more=[
            M("With or without -i", "As the subject, a masculine adjective usually has its -i before the noun, and as the object too: *Vozim novi auto.* You can leave it out, but hardly anyone does."),
            M("Subject or object?", "*Novi auto* can be both, so listen to the verb. In *Vozim novi auto*, I'm the one driving. In *Novi auto je skup*, the car is expensive, and it's the subject."),
        ]),
      T("So there are only two endings to remember. Feminine takes **-u**, a man or an animal takes **-og**, and everything else stays as it is:",
        table=[["feminine", "**-u**", "crvenu jabuku"], ["man or animal", "**-og**", "crnog psa"], ["a thing", "–", "crni auto"],
               ["neuter", "–", "plavo more"]],
        q=Q("Which one is right?", ["Vidim velikog psa.", "Vidim velikog auto."], "Vidim velikog psa.", "The dog is an animal. A car is a thing: Vidim veliki auto."),
        more=[
            M("Adjective and noun together", "Say this table aloud a few times, like a poem. It holds the whole accusative:",
              table=[["velika riba", "velik**u** rib**u**", "feminine"], ["veliko jezero", "veliko jezero", "neuter"], ["veliki stol", "veliki stol", "a thing"], ["veliki brat", "velik**og** brat**a**", "alive"]]),
            M("As bad as it gets", "The accusative is the only case in which all four groups differ. From now on, there's one ending for feminine and one for everything else."),
            M("Why nouns and adjectives go together", "If a noun looks the same in two cases, its adjective does too. If the noun changes, so does the adjective. Only the endings themselves are different."),
            M("Why three genders in school?", "Croatian schoolbooks teach three and add a rule for *živo* and *neživo*, alive and not alive. Czech grammars count four. It's the same thing told in two ways. Four is easier to use: one question about the noun, one ending."),
        ]),
      goal="Describe your car"),
    P("moj", "My: moj, moja, moje", "moj copies the noun like an adjective: moj brat, moja sestra, moje pivo. As objects: moju sestru, mog brata, moj auto.",
      T("**moj** is *my*, and it works like an adjective. It copies the thing you have, not you. Because of its j, the neuter form ends in **-e**:",
        table=[["**moj** brat", "my brother"], ["**moja** sestra", "my sister"], ["**moje** pivo", "my beer"]],
        de="mein Bruder, meine Schwester, mein Bier.",
        q=Q("___ mama kuha.", ["Moja", "Moj"], "Moja", "mama is feminine. It doesn't matter whether *you* are a man or a woman.", en="My mom is cooking."),
        more=[
            M("Never moji brat", "Other masculine adjectives add -i before a noun. **moj** never does: *moj stari auto*, my old car, where only *stari* has it."),
            M("Before the noun and after it", "English needs two words, *my* and *mine*. In Croatian, it's the same one: *moja jabuka*, my apple, and *Jabuka je moja*, the apple is mine."),
            M("It doesn't care who you are", "German speakers are used to *mein* and *sein*, but the trap is another one: a man says *moj**a** sestra*, and a woman says *moj brat*. Only the sister and the brother count."),
        ]),
      BITE,
      T("In the accusative, it takes the endings you've just learned: **-u** for feminine, and **-eg** for a man or an animal. But *mojeg* is usually shortened to **mog**:",
        table=[["Čekam moj**u** sestru.", "like crvenu"], ["Čekam mo**g** brata.", "short for moj**eg**"], ["Vozim moj auto.", "no change"]],
        de="Ich warte auf **meine** Schwester, auf **meinen** Bruder.",
        q=Q("Poznaješ ___ brata?", ["mog", "moj"], "mog", "A brother is alive: mog. You'll also hear mojeg.", en="Do you know my brother?"),
        more=[
            M("Long and short", table=[["mog", "what people say"], ["mojeg", "also right, a bit slower"], ["moga, mojega", "in books and songs"]]),
            M("Only here", "Such short versions exist only for masculine and neuter forms. *moju* has no shorter twin."),
            M("moj and an adjective", "Both copy the noun, each with its own ending: *Čekam **mog dobrog** prijatelja*, I'm waiting for my good friend. *Ana traži **moju staru** torbu*, Ana is looking for my old bag."),
        ]),
      T("On its own, it means *mine*, and it still copies the noun: **Jabuka je moja.** With people, it can say more: **moja cura** is my girlfriend, **moj dečko** my boyfriend.",
        q=Q("*The beer is mine.*", ["Pivo je moje.", "Pivo je moj."], "Pivo je moje.", "pivo is neuter: moje."),
        more=[
            M("One word for woman and wife", "**žena** is both, like German *Frau* and French *femme*. With *moja*, it's *my wife*. The formal word *supruga* is for documents and speeches."),
            M("Words for a boyfriend and a girlfriend", table=[["**cura**, **dečko**", "Zagreb and most places"], ["**momak**", "a boy or boyfriend in Dalmatia"], ["**djevojka**, **mladić**", "in writing and formal speech"]]),
            M("With imati", "The same words with *to have* are also about relationships: *Imam curu*, I have a girlfriend. *Nemam dečka*, I don't have a boyfriend. A plain friend is a *prijatelj* or a *prijateljica*, and that's never romantic."),
        ]),
      goal="Talk about your things"),
], {
    "title": "My things",
    "paragraphs": [
        "Feminine objects: -u on the adjective and the noun: crvenu jabuku, veliku obitelj.",
        "Male people and animals: the adjective ends in -og (-eg after č, ć, š, ž, đ, j), the noun in -a: crnog psa, smeđeg konja.",
        "Things and neuter words don't change: crni auto, plavo more.",
        "moj, moja, moje; as objects moju, mog (or mojeg), and no change for things.",
    ],
    "table": {"head": ["As an object", "Adjective", "Example"], "rows": [
        ["feminine", "-u", "crvenu jabuku"], ["male person or animal", "-og / -eg", "crnog psa"],
        ["a thing", "no change", "crni auto"], ["neuter", "no change", "plavo more"], ["my", "moju / mog / moj", "moju sestru"]]},
    "examples": ["Jedem crvenu jabuku.", "Imam crnog psa.", "Vozim crni auto.", "Čekam moju sestru."],
}, [
    # Feminine objects
    S("Jedem crvenu jabuku.", "I'm eating a red apple.", "fem-u", pick=("crvenu", ["crvenu", "crvena", "crveni"])),
    S("Imam crnu mačku.", "I have a black cat.", "fem-u", pick=("crnu", ["crnu", "crna", "crni"])),
    S("Vidim veliku ribu.", "I can see a big fish.", "fem-u", chip=("velik", "u", ["u", "a", "i"]), alt=["Mogu vidjeti veliku ribu."]),
    S("Ana čita novu knjigu.", "Ana is reading a new book.", "fem-u", mean=["Ana is reading an old book."], pick=("novu", ["novu", "nova"])),
    S("Ivan pije hladnu vodu.", "Ivan is drinking cold water.", "fem-u", pick=("hladnu", ["hladnu", "hladna", "hladno"])),
    S("Imam veliku obitelj.", "I have a big family.", "fem-u", bite=2, pick=("veliku", ["veliku", "velika"])),
    S("Učim novu riječ.", "I'm learning a new word.", "fem-u", bite=2, pick=("novu", ["novu", "nova"]), mean=["I'm learning an old word."]),
    S("Volim toplu noć.", "I love a warm night.", "fem-u", bite=2, pick=("toplu", ["toplu", "topla"]), mean=["I love a long night."]),
    # Someone alive
    S("Imam crnog psa.", "I have a black dog.", "alive", pick=("crnog", ["crnog", "crni", "crnu"])),
    S("Vidim velikog konja.", "I can see a big horse.", "alive", pick=("velikog", ["velikog", "veliki", "veliku"])),
    S("Damir ima malog brata.", "Damir has a little brother.", "alive", pick=("malog", ["malog", "mali", "malu"])),
    S("Ana čeka starog prijatelja.", "Ana is waiting for an old friend.", "alive", pick=("starog", ["starog", "stari", "staru"])),
    S("Vidim smeđeg konja.", "I can see a brown horse.", "alive", bite=2, pick=("smeđeg", ["smeđeg", "smeđog", "smeđi"])),
    S("Imamo smeđeg psa.", "We have a brown dog.", "alive", bite=2, pick=("smeđeg", ["smeđeg", "smeđog", "smeđi"]), mean=["We have a black dog."]),
    # Things and neuter words
    S("Vozim crni auto.", "I'm driving a black car.", "same", pick=("crni", ["crni", "crnog", "crnu"]), alt=["Vozim crn auto."],
      why="A car is a thing, so nothing changes: **crni auto**, with the -i it has before a noun. *crn auto* exists too, but it's less common: here you practise the -i."),
    S("Gledam plavo more.", "I'm looking at the blue sea.", "same", pick=("plavo", ["plavo", "plavog", "plavu"])),
    S("Imam novi stol.", "I have a new table.", "same", pick=("novi", ["novi", "novog", "novu"]), alt=["Imam nov stol."],
      why="A table is a thing, so nothing changes: **novi stol**, with the -i it has before a noun. *nov stol* exists too, but it's less common: here you practise the -i."),
    S("Ivan pije hladno mlijeko.", "Ivan is drinking cold milk.", "same", pick=("hladno", ["hladno", "hladnog"])),
    S("Vidim veliko jezero.", "I can see a big lake.", "same", pick=("veliko", ["veliko", "velikog", "veliku"])),
    # My
    S("Moj brat spava.", "My brother is sleeping.", "moj", pick=("Moj", ["Moj", "Moja", "Moje"])),
    S("Moja sestra kuha.", "My sister is cooking.", "moj", pick=("Moja", ["Moja", "Moj", "Moje"])),
    S("Moje pivo je hladno.", "My beer is cold.", "moj", pick=("Moje", ["Moje", "Moja", "Moj"])),
    S("Moj pas voli ribu.", "My dog loves fish.", "moj", pick=("Moj", ["Moj", "Moja", "Mog"])),
    S("Čekam moju sestru.", "I'm waiting for my sister.", "moj", bite=2, pick=("moju", ["moju", "moja", "mog"]), alt=["Čekam svoju sestru.", "Čekam sestru."]),
    S("Ana vozi mog brata na posao.", "Ana is driving my brother to work.", "moj", bite=2, pick=("mog", ["mog", "moj", "moju"]),
      alt=["Ana vozi mojeg brata na posao."]),
    S("Ana vozi moj auto.", "Ana is driving my car.", "moj", bite=2, pick=("moj", ["moj", "mog", "moju"])),
    S("Jabuka je moja.", "The apple is mine.", "moj", bite=2, pick=("moja", ["moja", "moj", "moju"]), mean=["The apple is red."]),
    S("Ana je moja cura.", "Ana is my girlfriend.", "moj", bite=2, mean=["Ana is my sister."], pick=("moja", ["moja", "moju"])),
    # Practice
    X("Sutra idemo na veliku plažu.", "Tomorrow we're going to a big beach.", "fem-u", pick=("veliku", ["veliku", "velika"])),
    X("Jedem hladnu pizzu.", "I'm eating a cold pizza.", "fem-u", chip=("hladn", "u", ["u", "a", "o"])),
    X("Ivan ima bijelog zeca.", "Ivan has a white rabbit.", "alive", pick=("bijelog", ["bijelog", "bijeli"])),
    X("Vidim žuto sunce.", "I can see the yellow sun.", "same", pick=("žuto", ["žuto", "žutog", "žutu"])),
    X("Ana gleda novi film.", "Ana is watching a new movie.", "same", pick=("novi", ["novi", "novog"]), alt=["Ana gleda nov film."],
      why="A movie is a thing, so nothing changes: **novi film**, with the -i it has before a noun. *nov film* exists too, but it's less common: here you practise the -i."),
    X("Ana gleda dobar film.", "Ana is watching a good movie.", "same", alt=["Ana gleda dobri film."], wrong=["dobrog"],
      note="With dobar, you'll mostly hear the short form for *a good movie*: dobar film."),
    X("Čekamo moju sestru.", "We're waiting for my sister.", "moj", bite=2, pick=("moju", ["moju", "moja", "mog"])),
    X("Poznaješ moju ženu.", "You know my wife. (to a friend)", "moj", bite=2, mean=["You know my sister. (to a friend)", "My wife knows you."]),
    X("Marko je moj dečko.", "Marko is my boyfriend.", "moj", bite=2, mean=["Marko is my brother."]),
    X("Idemo u moj stan.", "We're going to my apartment.", "moj", bite=2, wrong=["mog"]),
    X("Moj stari auto je spor.", "My old car is slow.", "moj", pick=("Moj", ["Moj", "Moje", "Moja"]), mean=["My new car is slow."]),
    X("Tražim mog psa.", "I'm looking for my dog.", "moj", bite=2, pick=("mog", ["mog", "moj"]), alt=["Tražim mojeg psa.", "Tražim svog psa.", "Tražim psa."]),
    X("Moja obitelj voli more.", "My family loves the sea.", "moj", pick=("Moja", ["Moja", "Moj", "Moje"])),
    X("Pijem crnu kavu.", "I'm drinking black coffee.", "fem-u", pick=("crnu", ["crnu", "crna"]), mean=["I'm drinking red wine."]),
    X("Imam novog prijatelja.", "I have a new friend.", "alive", pick=("novog", ["novog", "novi"]), mean=["I have an old friend."]),
    # Two sentences in one
    J("Moj brat spava jer je umoran.", "My brother is asleep because he's tired.", "moj", "Moj brat spava.", "Umoran je.", pick=("Moj", ["Moj", "Moja", "Mog"]), mean=["My brother isn't asleep because he's hungry.", "My brother is tired because he isn't asleep."],
      note="**je** follows **jer** at once, just like sam: jer **je** umoran."),
    J("Moj pas je mali, ali puno jede.", "My dog is small, but he eats a lot.", "moj", "Moj pas je mali.", "Puno jede.", pick=("mali", ["mali", "mala", "malog"]), alt=["Moj pas je mali, ali jede puno."], mean=["My dog is big, but he doesn't eat a lot."],
      form="The dog is the subject here, not an object, so there's no -og. pas is masculine, and **mali** always has its -i, after je too."),
    J("Imam novi auto, ali vozim stari.", "I have a new car, but I drive the old one.", "same", "Imam novi auto.", "Vozim stari.", pick=("novi", ["novi", "novog", "novu"]), mean=["I have an old car, but I drive the new one."]),
], Story("Moja riba", "My fish",
    L("ivan", "Imam veliku ribu i hladno pivo!", "I have a big fish and a cold beer!"),
    L("ana", "Moj pas jako voli ribu.", "My dog loves fish very much."),
    L("ivan", "Vidim malog psa.", "I can see a small dog.",
      ask=("Which word tells you that it's alive?", ["malog", "vidim"], "malog", "-og is for male people and animals.")),
    L("ana", "Moj pas!", "My dog!"),
    L("ivan", "Moja riba!", "My fish!",
      ask=("What is going on?", ["The dog has found the fish.", "Ivan has bought a dog.", "Ana is cooking the fish."], "The dog has found the fish.",
           "Ana's dog loves fish, and he isn't waiting for a plate.")),
    L(None, "Fleka jede veliku ribu. Ivan pije hladno pivo.", "Fleka is eating the big fish. Ivan is drinking the cold beer.",
      ask=("What's left for Ivan?", ["the beer", "the fish", "the dog"], "the beer", "Ivan pije hladno pivo.")),
    L("ivan", "Pivo je moje.", "The beer is mine."),
))

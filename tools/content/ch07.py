"""EC 7: verbs that need an object, and se."""
from fleka import (BITE, L, P, Q, S, Story, T, X, chapter, decoys, means, noun_a, noun_thing, verbs)

for lemma, a, g, dl in [("majica", "majicu", "majice", "majici"), ("košarka", "košarku", "košarke", "košarci")]:
    noun_a(lemma, a, g, dl)
for lemma, g, dl in [("prozor", "prozora", "prozoru"), ("meso", "mesa", "mesu"), ("šah", "šaha", "šahu")]:
    noun_thing(lemma, g, dl)
verbs("""
prati pere
brijati brije
oblačiti
buditi
vraćati
zvati zove
zabavljati
otvarati
peći peče
hladiti
igrati
""")
means("""
se: oneself
prati: to wash
brijati: to shave
oblačiti: to dress, to put on
buditi: to wake up
majica: T-shirt
vraćati: to come back, to return
zvati: to call
zabavljati: to entertain
otvarati: to open
peći: to roast, to bake
hladiti: to cool
igrati: to play
prozor: window
meso: meat
šah: chess
košarka: basketball
kako: how
kada: when
""")
decoys("""
pere: brije
perem: brijem
budi > pere
budim > perem
oblači > budi
oblačim > budim
majicu > šalicu
se > me
vraća > dolazi
vraćam > dolazim
zove > vraća
zovem > vraćam
zabavlja > igra
zabavljam > igram
igra > gleda
igram > gledam
otvara > vraća
juha > kava
meso > ručak
šah: nogomet
kuha: peče
""")

CH = chapter(7, [
    P("se-self", "Doing it to yourself: se", "Washing, shaving, waking or dressing yourself needs se: Brijem se.",
      T("In Croatian you always wash or shave **someone**. If that someone is yourself, you say so with the little word **se**. English just leaves it out:",
        table=[["Ana pere majicu.", "Ana is washing a T-shirt."], ["Ana **se** pere.", "Ana is washing (herself)."]],
        de="Ich wasche **mich**, ich rasiere **mich**: German needs the extra word too. Croatian uses **se** for everyone.",
        q=Q("*brijati (brije)* is to shave. *I'm shaving.*", ["Brijem se.", "Brijem."], "Brijem se.",
            "In Croatian you always shave *someone*. If it's yourself, that someone is **se**.")),
      BITE,
      T("Without se, you're doing it to somebody else. That person is the object, in the accusative:",
        table=[["Ana **se** budi.", "Ana is waking up."], ["Ana budi Goran**a**.", "Ana is waking Goran up."]],
        q=Q("*Ana oblači Gorana.* Who's getting dressed?", ["Goran", "Ana"], "Goran", "Goran**a** is the object: she dresses him. *Ana se oblači* would be Ana herself.")),
      goal="Describe your morning"),
    P("second", "se goes second", "se takes the second place: Ana se pere. ne and its verb count as one word: Ne brijem se.",
      T("**se** has a fixed place. It always goes **second**, right after the first word, whatever that is:",
        table=[["Ana **se** pere.", "Ana is washing."], ["Brijem **se**.", "I'm shaving."], ["Danas **se** brijem.", "I'm shaving today."]],
        de="mich and sich can come late: Heute rasiere ich **mich**. se can't.",
        q=Q("*Ivan is waking up.*", ["Ivan se budi.", "Ivan budi se."], "Ivan se budi.", "se always goes second, whatever comes first.")),
      BITE,
      T("**ne** and its verb stick together and count as **one** word. Nothing may come between them:",
        table=[["Ne brijem **se**.", "I'm not shaving."], ["Goran **se** ne brije.", "Goran isn't shaving."]],
        q=Q("*Ana isn't washing.*", ["Ana se ne pere.", "Ana ne se pere."], "Ana se ne pere.", "se goes second, right after Ana. Nothing comes between ne and its verb.")),
      goal="Talk about your routine"),
    P("shift", "My name is ...: zvati se", "With se, some verbs change their meaning: zvati se (be called), vraćati se (come back), zabavljati se (have fun).",
      T("Some verbs get a new meaning with **se**. **zvati (zove)** is *to call*. With se, you call *yourself* something, and that's how you say your name:", examples=["Zovem se Goran."],
        de="Ich **heiße** Goran.",
        q=Q("*Zovem se Ana.* What does it mean?", ["My name is Ana.", "I'm calling Ana."], "My name is Ana.",
            "I call myself Ana. The name stays as it is. *Zovem Anu* is *I'm calling Ana*.")),
      BITE,
      T("Two more verbs like that. If you *return yourself*, you come back. If you *entertain yourself*, you have fun:",
        table=[["vraćati", "to return something"], ["vraćati **se**", "to come back"], ["zabavljati", "to entertain"], ["zabavljati **se**", "to have fun"]],
        de="etwas zurückgeben, but zurückkommen.",
        q=Q("*Ana se vraća.*", ["Ana is coming back.", "Ana is returning a book."], "Ana is coming back.", "With se, she brings back herself.")),
      goal="Say your name"),
    P("itself", "Things that happen by themselves", "If something happens on its own, add se: Juha se kuha. Prozor se otvara.",
      T("When something happens on its own, the verb takes **se**. Ana cooks the soup, so the soup is her object. But the soup itself doesn't cook anything:",
        table=[["Ana kuha juhu.", "Ana is cooking soup."], ["Juha **se** kuha.", "The soup is cooking."]],
        de="Die Tür öffnet **sich**. Croatian does it with soup as well.",
        q=Q("*The window is opening.*", ["Prozor se otvara.", "Prozor otvara."], "Prozor se otvara.",
            "The window isn't opening anything. When it happens on its own, add se.")),
      goal="Say what's cooking"),
    P("igrati", "Play: igrati", "igrati takes a game: Igram šah. Without one, it's igrati se: Goran se igra.",
      T("**igrati** is to play, and it never stands alone. Either you name the game, as an object, or you add **se**:",
        table=[["Ana igra šah.", "Ana plays chess."], ["Goran **se** igra.", "Goran is playing (with toys, for fun)."]],
        q=Q("Ivan igra ___.", ["košarku", "košarka"], "košarku", "The game is the object: košarka → košarku.", en="Ivan plays basketball.")),
      goal="Play a game"),
], {
    "title": "Verbs with se",
    "paragraphs": [
        "Some verbs always need an object: to wash, shave, wake, dress, return. If you do it to yourself, the object is se.",
        "se goes second in the sentence: Ana se pere. ne and its verb count as one word: Ne brijem se.",
        "With se some verbs change their meaning: zvati se (be called), zabavljati se (have fun), vraćati se (come back).",
        "Things that happen by themselves take se too: Juha se kuha.",
    ],
    "table": {"head": ["Without se", "With se"], "rows": [
        ["Ana pere majicu.", "Ana se pere."], ["Ana budi Gorana.", "Ana se budi."], ["Zovem Ivana.", "Zovem se Goran."],
        ["Ana kuha juhu.", "Juha se kuha."], ["Ana igra šah.", "Goran se igra."]]},
    "examples": ["Ana se pere.", "Ne brijem se.", "Zovem se Goran.", "Juha se kuha."],
}, [
    # Doing it to yourself
    S("Ana pere majicu.", "Ana is washing a T-shirt.", "se-self", pick=("majicu", ["majica", "majicu"]), mean=["Ana is washing herself."]),
    S("Ana se pere.", "Ana is washing herself.", "se-self", mean=["Ana is washing a T-shirt."], wrong=["perem", "majicu"]),
    S("Brijem se.", "I'm shaving.", "se-self", pick=("Brijem", ["Brijem", "Brije", "Brijam"]), wrong=["Brije", "Perem"], mean=["I'm washing."]),
    S("Goran se brije.", "Goran is shaving.", "se-self", mean=["I'm shaving."], wrong=["pere", "brijem"]),
    S("Perem se.", "I'm washing.", "se-self", chip=("Pere", "m", ["m", "mo", "š"]), mean=["I'm shaving."], alt=["Kupam se."]),
    S("Ivan pere auto.", "Ivan is washing the car.", "se-self", mean=["Ivan is washing himself."], wrong=["se"]),
    S("Ana se budi.", "Ana is waking up.", "se-self", bite=2, mean=["Ana is waking Goran up."]),
    S("Ana budi Gorana.", "Ana is waking Goran up.", "se-self", bite=2, mean=["Goran is waking Ana up."], pick=("Gorana", ["Gorana", "Goran"])),
    S("Budim se.", "I'm waking up.", "se-self", bite=2, pick=("Budim", ["Budim", "Budi", "Buditi"])),
    S("Ana se oblači.", "Ana is getting dressed.", "se-self", bite=2, mean=["Ana is dressing Goran."]),
    S("Ana oblači Gorana.", "Ana is dressing Goran.", "se-self", bite=2, mean=["Goran is dressing Ana."],
      ask=[("Who's getting dressed?", ["Goran", "Ana"], "Goran", "Goran**a** is the object: she dresses him.")]),
    S("Ana oblači majicu.", "Ana is putting on a T-shirt.", "se-self", bite=2, mean=["Ana is getting dressed."]),
    # se goes second
    S("Danas se brijem.", "I'm shaving today.", "second se-self", pick=("se", ["se", "me"]), wrong=["brije"]),
    S("Ivan se budi.", "Ivan is waking up.", "second se-self", wrong=["budim", "pere"], mean=["Ivan is washing."]),
    S("Ana se često pere.", "Ana often washes.", "second se-self", mean=["Ana rarely washes."]),
    S("Sutra se vraćam.", "I'm coming back tomorrow.", "shift second", bite=2, wrong=["vraća"]),
    S("Ne brijem se.", "I'm not shaving.", "second se-self", bite=2, wrong=["brije", "me"], mean=["I'm shaving."]),
    S("Goran se ne brije.", "Goran isn't shaving.", "second se-self", bite=2, mean=["Goran is shaving."], wrong=["brijem"]),
    S("Ivan se ne budi.", "Ivan isn't waking up.", "second se-self", bite=2, mean=["Ivan isn't waking Ana up."]),
    S("Skoro nikad se ne brijem.", "I almost never shave.", "second se-self", bite=2, wrong=["uvijek"], mean=["I always shave."]),
    # zvati se and others
    S("Zovem se Goran.", "My name is Goran.", "shift", mean=["I'm calling Goran."], wrong=["Zove"]),
    S("Zovem Ivana.", "I'm calling Ivan.", "shift", mean=["My name is Ivan."], pick=("Ivana", ["Ivana", "Ivan"]), wrong=["se", "Ivan"]),
    S("Ona se zove Ivana.", "Her name is Ivana.", "shift second", mean=["She's calling Ivana."], wrong=["Ivanu"]),
    S("Zovem se Ana.", "My name is Ana.", "shift", mean=["I'm calling Ana."], pick=("Ana", ["Ana", "Anu"]), alt=["Moje ime je Ana.", "Moje je ime Ana."]),
    S("Ana se vraća.", "Ana is coming back.", "shift", bite=2, mean=["Ana is returning a book."], wrong=["vraćam", "knjigu"]),
    S("Ana vraća knjigu.", "Ana is returning a book.", "shift", bite=2, mean=["Ana is coming back."], wrong=["se"]),
    S("Ana se zabavlja.", "Ana is having fun.", "shift", bite=2, mean=["Ana is entertaining Goran."]),
    S("Uskoro se vraćam.", "I'm coming back soon.", "shift second", bite=2, wrong=["vraća"], mean=["I'm leaving soon."], alt=["Vraćam se uskoro."]),
    S("Zabavljamo se.", "We're having fun.", "shift", bite=2, pick=("Zabavljamo", ["Zabavljamo", "Zabavljam"]), wrong=["Zabavljam", "Igramo"], mean=["I'm having fun."]),
    # By itself
    S("Juha se kuha.", "The soup is cooking.", "itself", mean=["Ana is cooking soup."], wrong=["juhu", "kuham"]),
    S("Prozor se otvara.", "The window is opening.", "itself", mean=["Goran is opening the window."], wrong=["otvaram", "Goran"]),
    S("Goran otvara prozor.", "Goran is opening the window.", "itself", mean=["The window is opening."], wrong=["se"]),
    S("Kava se kuha.", "The coffee is brewing.", "itself", mean=["I'm making coffee."], wrong=["kavu", "kuham"]),
    S("Meso se peče.", "The meat is roasting.", "itself", mean=["The soup is cooking."], wrong=["pečem", "kruh"]),
    # Play
    S("Ana igra šah.", "Ana plays chess.", "igrati", pick=("šah", ["šah", "šaha"]), mean=["Ana plays football."]),
    S("Ivan igra košarku.", "Ivan plays basketball.", "igrati", chip=("košark", "u", ["a", "u"]), mean=["Ivan plays football."]),
    S("Goran se igra.", "Goran is playing.", "igrati", mean=["Goran plays chess."], wrong=["igram", "šah"]),
    S("Igram nogomet.", "I play football.", "igrati", wrong=["se", "Igra"], mean=["I'm watching football.", "I play basketball."]),
    S("Igramo šah.", "We're playing chess.", "igrati", pick=("Igramo", ["Igramo", "Igram"]), wrong=["Igram", "se"], mean=["I'm playing chess."]),
    # Practice
    X("Ne zabavljam se.", "I'm not having fun.", "shift second", wrong=["Zabavlja", "Ana"], mean=["I'm having fun."]),
    X("Ana zabavlja Gorana.", "Ana is entertaining Goran.", "shift", bite=2, mean=["Ana is having fun."]),
    X("Juha se hladi.", "The soup is cooling.", "itself", mean=["The soup is cooking."], wrong=["kuha", "juhu"]),
    X("Igram se.", "I'm playing.", "igrati", mean=["I play football."]),
    X("Danas se ne brijem.", "I'm not shaving today.", "second se-self", bite=2, wrong=["brije"], mean=["I'm shaving today."]),
    X("Mama budi sestru.", "Mom is waking my sister up.", "se-self", bite=2, pick=("sestru", ["sestru", "sestra"]), mean=["My sister is waking Mom up."],
      alt=["Mama budi moju sestru."]),
    X("Kada se vraćaš?", "When are you coming back?", "shift second", bite=2, wrong=["vraća"], mean=["When are you leaving?"],
      ask=[("Choose the answer.", ["Sutra.", "Na posao.", "Marka."], "Sutra.", "kada asks when: tomorrow.")]),
    X("Kako se zoveš?", "What's your name?", "shift second", wrong=["zove"], mean=["How are you?"],
      ask=[("Choose the answer.", ["Zovem se Ana.", "Zovem Anu."], "Zovem se Ana.", "zvati se is to be called. *Zovem Anu* is *I'm calling Ana*.")]),
    X("Tata pere auto svaki dan.", "Dad washes the car every day.", "se-self", wrong=["se"], mean=["Dad washes every day."]),
    X("Pečemo ribu.", "We're roasting a fish.", "itself", pick=("ribu", ["ribu", "riba"]), wrong=["riba", "se"], mean=["The fish is roasting."]),
    X("Ivan se vraća u Zagreb.", "Ivan is going back to Zagreb.", "shift second", bite=2, wrong=["na"], mean=["Ivan is leaving for Zagreb."]),
], Story("Fleka se pere", "Fleka takes a bath",
    L("baka", "Kako se zove pas?", "What's the dog's name?"),
    L("ana", "Zove se Fleka.", "His name is Fleka."),
    L("baka", "Fleka se ne pere?", "Doesn't Fleka wash?",
      ask=("What does Grandma think of Fleka?", ["He needs a wash.", "He sings well.", "He's looking for her."], "He needs a wash.",
           "Fleka se ne pere? She's asking whether he ever washes.")),
    L("ana", "Skoro nikad. Fleka ne voli vodu.", "Almost never. Fleka doesn't like water."),
    L("baka", "Danas se Fleka pere!", "Today Fleka is having a wash!"),
    L(None, "Prozor se otvara. Fleka odlazi.", "The window opens. Fleka leaves.",
      ask=("Why does he leave?", ["He doesn't want a bath.", "He's going to work.", "He's looking for Ana."], "He doesn't want a bath.",
           "Fleka ne voli vodu.")),
    L("ana", "Vraća se na ručak.", "He's coming back for lunch.",
      ask=("When will Fleka be back?", ["at lunchtime", "never", "next week"], "at lunchtime", "na ručak: for lunch.")),
))

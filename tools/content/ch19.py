"""EC 19: your, our, his, her, their, svoj, and Ana's: Anin, Ivanov."""
from fleka import (J, LEX, BITE, L, M, P, Q, S, Story, T, X, chapter, decoys, means, names, noun_a, noun_alive, show)

noun_a("adresa", "adresu", "adrese", "adresi")
noun_alive("susjed", "susjeda", "susjedu")


def owner(lemma, stem, e=False):
    """A possessive with its forms: tvoj, tvoja, tvoje ... (e = after a soft letter)."""
    o = "e" if e else "o"
    LEX[lemma] = [[lemma, "masc"], [stem + "a", "fem"], [stem + o, "neut"], [stem + "u", "fem A"],
                  [stem + o + "g", "A, male person or animal"], [stem + "oj", "fem DL"], [stem + o + "m", "masc or neut DL"]]


for lemma in ["tvoj", "svoj", "naš", "vaš"]:
    owner(lemma, lemma, e=True)
for lemma in ["njegov", "njezin", "njihov", "Anin", "bakin", "mamin", "Ivanov", "Goranov", "bratov", "Markov"]:
    owner(lemma, lemma)
# svog and tvog are the short forms everyone uses, like mog.
for lemma in ["tvoj", "svoj"]:
    short = lemma[:-2] + "og", lemma[:-2] + "om"
    LEX[lemma] += [[short[0], "A, male person or animal"], [short[1], "masc or neut DL"]]
means("""
adresa: address
susjed: neighbour
tvoj: your (a friend's)
vaš: your (polite, several)
naš: our
njegov: his
njezin: her
njihov: their
svoj: one's own
bakin: Grandma's
mamin: Mom's
bratov: my brother's
""")
names("Anin", "Ivanov", "Goranov", "Markov")
LEX["čiji"] = [["čiji", "masc"], ["čija", "fem"], ["čije", "neut"]]
means("""
čiji: whose
""")
decoys("""
tvoj: vaš
tvoja: vaša
tvoje > vaše
naša > vaša
naš > vaš
naše > vaše
njegov: njezin
njegova: njezina
njegovo > njezino
njihov > njegov
njihova > njegova
svog > njegovog
svoju > njegovu
svoj > njezin
bakin > mamin
bakina > mamina
""")

CH = chapter(19, [
    P("your-our", "Your dog, our house", "tvoj is your to a friend, vaš politely or to several people, naš is our. They change like moj; naš and vaš take -e: naše more.",
      T("*Your* depends on who you're talking to. For someone you call ti, it's **tvoj**. For someone you call vi, it's **vaš**. They work like moj:",
        table=[["ti", "**tvoj** pas", "a friend's dog"], ["vi", "**vaš** pas", "a stranger's dog"]],
        de="**dein** Hund, **Ihr** Hund. vaš is also **euer**.",
        q=Q("You ask your professor: Gdje je ___ auto?", ["vaš", "tvoj"], "vaš", "Whoever you say vi to gets vaš.", en="Where is your car?"),
        more=[
            M("In letters", "To one person, the polite *your* is written **Vaš**, with a capital, just like *Ihr* in German. To a group, it's a small v."),
            M("Three that rhyme", "**moj, tvoj, svoj** change in the same way and have the same short forms. The third, *one's own*, comes later in this chapter."),
        ]),
      BITE,
      T("*Our* is **naš**. It copies the thing you own, just like moj. Because of its š, the neuter form ends in **-e**:",
        table=[["**naš** pas", "our dog"], ["naš**a** kuća", "our house"], ["naš**e** more", "our sea"]],
        q=Q("___ baka kuha juhu.", ["Naša", "Naš"], "Naša", "baka is feminine: naša. After š, the neuter ends in -e: naše.", en="Our grandma is cooking soup."),
        more=[
            M("No short forms", "*naš* and *vaš* have no shortcut like mog or tvog. It's always *našeg, našem*, with e because of the š."),
            M("Speaking naški", "People who don't want to argue about whether their language is Croatian, Bosnian or Serbian sometimes call it **naški**, *our way of speaking*."),
        ]),
      goal="Talk about home"),
    P("his-her", "His, her, their", "njegov is his, njezin her, njihov their. The ending goes with the thing, not the owner: njegova sestra, njezin brat.",
      T("Look at the owner first: **njegov** is *his*, **njezin** is *her*. Then look at the thing, because the ending copies that. With pas there's no ending, with kuća it's **-a**:",
        table=[["Goran", "**njegov** pas", "**njegova** kuća"], ["Ana", "**njezin** pas", "**njezina** kuća"]],
        de="**sein** Hund, **seine** Tür; **ihr** Hund, **ihre** Tür. The word tells you the owner, the ending goes with the thing.",
        q=Q("Ivan has a sister. ___ sestra radi u Splitu.", ["Njegova", "Njezina"], "Njegova", "The owner is a man, so njegov-. sestra is feminine, so -a.",
            en="His sister works in Split."),
        more=[
            M("Two questions, two parts of the word", table=[["whose?", "**njegov**-, **njezin**-", "the beginning"], ["what?", "-, **-a**, **-o**", "the ending"]]),
            M("njezin or njen", "Both are *her*. **njezin** is more formal and mostly Croatian. **njen** is shorter, and it's the only one you'll hear in Serbia and Bosnia."),
        ]),
      BITE,
      T("*Their* is **njihov**, no matter who they are. And for *her*, you'll often hear a shorter word, **njen**:",
        table=[["Ana i Ivan", "**njihov** stan", "their apartment"]],
        de="German says **ihr** for both *her* and *their*. Croatian keeps them apart: njezin, njihov.",
        q=Q("Ana and Ivan have a dog. ___ pas je Fleka.", ["Njihov", "Njezin"], "Njihov", "Two owners: njihov.", en="Their dog is Fleka."),
        more=[
            M("His, its, their", "**njegov** is also *its*, for masculine and neuter things. **njihov** has only one form for *their*, whether the owners are men, women or things."),
        ]),
      goal="Say whose dog it is"),
    P("svoj", "Your own: svoj", "If it belongs to whoever is doing something, use svoj: Ana voli svog psa. Njezinog would be another woman's dog.",
      T("If something belongs to the one who does the action, Croatian uses **svoj**, *one's own*. With njezin, it belongs to some other woman:",
        table=[["Ana voli **svog** psa.", "her own dog"], ["Ana voli **njezinog** psa.", "another woman's dog"]],
        de="Sie liebt **ihren** Hund: German leaves it open. Croatian doesn't: her own is svoj.",
        q=Q("Goran washes his own car. Goran pere ___ auto.", ["svoj", "njegov"], "svoj", "The owner is the one who does the washing. njegov auto would be some other man's car.",
            en="Goran is washing his car."),
        more=[
            M("Latin had it as well", "*suus* and *eius* are the same pair: *suum canem amat*, she loves her own dog. If you remember that, you know when to use svoj."),
            M("It never belongs to the subject itself", "svoj points back to the one who's doing something. So it can't describe that person: *Svoj pas spava* is impossible, because the dog is the subject."),
            M("When two women are around", table=[["Ana vraća Ivani **svoj** ključ.", "Ana's key"], ["Ana vraća Ivani **njezin** ključ.", "Ivana's key"]]),
        ]),
      BITE,
      T("svoj works for everyone. If it's *I* who do something with *my* thing, or *you* with *your* thing, it's **svoj** too:",
        table=[["Čekam **svoju** sestru.", "I'm waiting for my sister."], ["Tražiš **svoj** ključ.", "You're looking for your key."]],
        q=Q("Is *Čekam moju sestru* wrong?", ["No, but svoju is better.", "Yes, completely."], "No, but svoju is better.",
            "You'll hear it all the time, and Fleka accepts it. But when it's your own, svoj is the better choice."),
        more=[
            M("One word for everyone", "*Everyone loves his mother*, or *their* mother? English can't decide. In Croatian, svoj fits any person and any number."),
            M("What people really say", "With *I* and *you*, there's no danger of confusion, so many say *Čekam moju sestru*. With *he* and *she*, svoj really matters."),
        ]),
      goal="Use your own things"),
    P("anin", "Ana's dog, Ivan's car", "Names in -a make -in, all others -ov: Anin pas, Ivanova kuća. It works for family too: bakin, bratov.",
      T("English adds *'s* to the owner. Croatian turns the owner into an adjective. If the word ends in **-a**, that -a is replaced by **-in**. Then comes the ending for the thing:",
        table=[["Ana", "An**in** pas", "Ana's dog"], ["baka", "bak**in** kolač", "Grandma's cake"], ["mama", "mam**ina** torba", "Mom's bag"]],
        de="**Annas** Hund, **Omas** Kuchen. In Croatian, it's an adjective: Anin pas, Anin**a** kuća.",
        q=Q("*Ana's sister*", ["Anina sestra", "Ana sestra"], "Anina sestra", "Ana + in, and -a because sestra is feminine."),
        more=[
            M("A few letters change", table=[["Ani**ca**", "Ani**č**in", "c becomes č"], ["prijateljica", "prijatelji**č**in", "a female friend's"], ["majka", "maj**č**in", "mother's"], ["baka", "bakin", "no change"]]),
            M("Names like Ante and Ines", "*Ante* changes like a noun in -a, so it's **Antin**. Women's names without -a mostly take -in as well: *Ines**in** pas*."),
            M("It can stand alone", "Being an adjective, it can do more than English *'s*: **Auto je Anin.** The car is Ana's."),
        ]),
      BITE,
      T("If the owner doesn't end in -a, add **-ov**. Names in -o, like Marko, drop their -o first:",
        table=[["Ivan", "Ivan**ov** auto", "Ivan's car"], ["Goran", "Goran**ova** kuća", "Goran's house"], ["Marko", "Mark**ov** pas", "Marko's dog"],
               ["brat", "brat**ov** stan", "my brother's apartment"]],
        q=Q("*Goran's bag is heavy.* ___ torba je teška.", ["Goranova", "Goranina"], "Goranova", "Goran doesn't end in -a, so it's -ov, and -a for torba."),
        more=[
            M("After a soft letter: -ev", table=[["prijatelj", "prijatelj**ev**", "a friend's"], ["Hrvoje", "Hrvoj**ev**", "Hrvoje's"], ["otac", "o**čev**", "father's"]]),
            M("You see it on street signs", "Many streets are named like this: *Branimir**ova** ulica* is Branimir Street, and you live *u Branimirovoj*. Foreign names join in: *Shakespeare**ova** drama*."),
            M("Surnames", "Russian *Ivanov* and *Puškin* are exactly this: *Ivan's* and so on. Croatian names add **-ić**, a *little* one: *Ivanović* was once *Ivan's little son*."),
            M("Only for one word", "*my sister's dog* doesn't work like this, because *my sister* is two words. That needs the genitive, and it's the first thing in chapter 20."),
        ]),
      goal="Borrow Ana's things"),
    P("change", "In our house, for Ana's brother", "Possessives change like adjectives: našu kuću, tvog brata, u našoj kući, u Ivanovom autu.",
      T("All these words are adjectives, so you know their endings already. In the accusative it's **-u** or **-og**, in DL it's **-oj** or **-om**:",
        table=[["accusative", "Čekam tvoj**u** sestru.", "Poznajem Anin**og** brata."], ["DL", "u naš**oj** kući", "u Ivanov**om** autu"]],
        q=Q("Fleka spava u ___ kući.", ["našoj", "našu"], "našoj", "He's in there already, so it's DL: naš**oj**, like velik**oj**.", en="Fleka is sleeping in our house."),
        more=[
            M("Build it in two steps", "First turn the owner into an adjective, then give it the ending the thing needs:",
              table=[["Goran", "Goran**ov**", "Goranov**u** kuću"], ["Ana", "An**in**", "Anin**om** bratu"]]),
            M("Hair again", "Compare *Ana pere Goranu kosu* and *Ana pere Goranovu kosu*. The first is about the hair on his head. With the second, it could be a wig. For parts of the body, the first is the normal way."),
        ]),
      T("naš and vaš end in š, so -og and -om become **-eg** and **-em**: **našeg** brata, u **našem** gradu. tvoj has short forms like moj: **tvog**, **tvom**.",
        q=Q("Poznajem ___ susjeda. (*susjed* is a neighbour.)", ["vašeg", "vašog"], "vašeg", "š wants an e: vašeg.", en="I know your neighbour."),
        more=[
            M("Three short forms", table=[["mog, tvog, svog", "whom?"], ["mom, tvom, svom", "to whom? where?"], ["našeg, vašem", "never shortened"]]),
            M("Never with -i", "None of the possessives adds -i before its noun: *naš stari auto*, *Anin novi stan*. Only the ordinary adjective next to it does."),
        ]),
      goal="Visit Ana's brother"),
], {
    "title": "Whose?",
    "paragraphs": [
        "tvoj (to a friend), vaš (polite or several), naš (our), njegov (his), njezin or njen (her), njihov (their). They change like moj.",
        "The ending goes with the thing that's owned: njegova sestra, njezin brat.",
        "svoj is one's own: use it when the owner is the subject. Ana voli svog psa.",
        "For names and family, add -in to words in -a (Anin, bakin) and -ov to the others (Ivanov, bratov). They only work for a single word.",
        "After š and j, o becomes e: naše more, našeg brata, u našem gradu.",
    ],
    "table": {"head": ["", "Masculine", "Feminine", "Neuter"], "rows": [
        ["your", "tvoj, vaš", "tvoja, vaša", "tvoje, vaše"], ["our", "naš", "naša", "naše"], ["his", "njegov", "njegova", "njegovo"],
        ["her", "njezin", "njezina", "njezino"], ["their", "njihov", "njihova", "njihovo"], ["Ana's", "Anin", "Anina", "Anino"], ["Ivan's", "Ivanov", "Ivanova", "Ivanovo"]]},
    "examples": ["Kako se zove tvoj pas?", "Njegova sestra živi u Splitu.", "Ana voli svog psa.", "Ivanov auto je crven."],
}, [
    # Your
    S("Kako se zove tvoj pas?", "What's your dog's name? (to a friend)", "your-our", pick=("tvoj", ["tvoj", "tvoja", "tvog"]), mean=["What's your dog's name? (polite)"]),
    S("Gdje je vaš auto?", "Where is your car? (polite)", "your-our", pick=("vaš", ["vaš", "vaša", "vašeg"]), mean=["Where is your car? (to a friend)"]),
    S("Tvoja kava je na stolu.", "Your coffee is on the table. (to a friend)", "your-our", pick=("Tvoja", ["Tvoja", "Tvoj", "Tvoje"]),
      mean=["My coffee is on the table."], alt=["Tvoja je kava na stolu."]),
    S("Vaše pivo je hladno.", "Your beer is cold. (polite)", "your-our", pick=("Vaše", ["Vaše", "Vaša", "Vaš"]), mean=["Your beer is cold. (to a friend)"],
      alt=["Vaše je pivo hladno."]),
    S("Vaša kuća je lijepa.", "Your house is beautiful. (polite)", "your-our", pick=("Vaša", ["Vaša", "Vaš", "Vaše"]), mean=["Your house is beautiful. (to a friend)"],
      alt=["Vaša je kuća lijepa."]),
    S("Tvoj brat je visok.", "Your brother is tall. (to a friend)", "your-our", pick=("Tvoj", ["Tvoj", "Tvoja", "Tvog"]), mean=["My brother is tall."],
      alt=["Tvoj je brat visok."]),
    # Our
    S("Naša kuća je mala.", "Our house is small.", "your-our", bite=2, pick=("Naša", ["Naša", "Naš", "Naše"]), mean=["Your house is small. (polite)"],
      alt=["Naša je kuća mala."]),
    S("Naš vlak dolazi.", "Our train is coming.", "your-our", bite=2, pick=("Naš", ["Naš", "Naša", "Naše"]), mean=["Your train is coming. (polite)"]),
    S("Naše more je toplo.", "Our sea is warm.", "your-our", bite=2, pick=("Naše", ["Naše", "Našo", "Naša"]), alt=["Naše je more toplo."], mean=["Our house is warm."]),
    S("Naš pas voli ribu.", "Our dog loves fish.", "your-our", bite=2, pick=("Naš", ["Naš", "Naša", "Našeg"]), mean=["Your dog loves fish. (polite)"]),
    S("Naša baka živi na otoku.", "Our grandma lives on an island.", "your-our", bite=2, pick=("Naša", ["Naša", "Naš"]), mean=["My grandma lives on an island."]),
    # His, her
    S("Njegova sestra živi u Splitu.", "His sister lives in Split.", "his-her", pick=("Njegova", ["Njegova", "Njegov", "Njezina"]), mean=["Her sister lives in Split."]),
    S("Njezin brat je glumac.", "Her brother is an actor.", "his-her", pick=("Njezin", ["Njezin", "Njezina", "Njegov"]), alt=["Njezin je brat glumac."],
      mean=["His brother is an actor."]),
    S("Njegov auto je spor.", "His car is slow.", "his-her", pick=("Njegov", ["Njegov", "Njegova", "Njezin"]), alt=["Njegov je auto spor."], mean=["Her car is slow."]),
    S("Njezina torba je prazna.", "Her bag is empty.", "his-her", pick=("Njezina", ["Njezina", "Njezin", "Njegova"]), alt=["Njezina je torba prazna."],
      mean=["His bag is empty."]),
    S("Gdje je njegov telefon?", "Where is his phone?", "his-her", pick=("njegov", ["njegov", "njegova", "njezin"]), mean=["Where is her phone?"]),
    # Their
    S("Njihov stan je velik.", "Their apartment is big.", "his-her", bite=2, pick=("Njihov", ["Njihov", "Njihova", "Njezin"]), alt=["Njihov je stan velik."],
      mean=["Her apartment is big."]),
    S("Njihova kuća je na moru.", "Their house is at the seaside.", "his-her", bite=2, pick=("Njihova", ["Njihova", "Njihov", "Njezina"]),
      alt=["Njihova je kuća na moru."], mean=["Her house is at the seaside."]),
    S("Njihov pas je jako star.", "Their dog is very old.", "his-her", bite=2, pick=("Njihov", ["Njihov", "Njihova", "Njegov"]), alt=["Njihov je pas jako star."],
      mean=["His dog is very old."]),
    S("Njihova mama radi u bolnici.", "Their mom works in a hospital.", "his-her", bite=2, pick=("Njihova", ["Njihova", "Njihov", "Njezina"]),
      mean=["Our mom works in a hospital."]),
    # svoj: he and she
    S("Ana voli svog psa.", "Ana loves her dog. (her own)", "svoj", pick=("svog", ["svog", "njezinog", "svoj"]), mean=["Ana loves her dog. (another woman's)"]),
    S("Goran pere svoj auto.", "Goran is washing his car. (his own)", "svoj", pick=("svoj", ["svoj", "njegov", "svog"]), mean=["Goran is washing his car. (another man's)"]),
    S("Baka traži svoju torbu.", "Grandma is looking for her bag. (her own)", "svoj", pick=("svoju", ["svoju", "njezinu", "svoja"]),
      mean=["Grandma is looking for her bag. (another woman's)"]),
    S("Ivan piše svojoj sestri.", "Ivan is writing to his sister. (his own)", "svoj", pick=("svojoj", ["svojoj", "njegovoj", "svoju"]),
      mean=["Ivan is writing to his sister. (another man's)"]),
    S("Goran vozi njegov auto.", "Goran is driving his car. (another man's)", "svoj", pick=("njegov", ["njegov", "svoj"]), mean=["Goran is driving his car. (his own)"],
      why="The car belongs to someone else, so not svoj: njegov."),
    # svoj: everyone else
    S("Čekam svoju sestru.", "I'm waiting for my sister.", "svoj", bite=2, pick=("svoju", ["svoju", "svoja", "svoj"]), alt=["Čekam moju sestru.", "Čekam sestru."],
      mean=["I'm waiting for your sister. (to a friend)"]),
    S("Volim svoj posao.", "I love my job.", "svoj", bite=2, pick=("svoj", ["svoj", "svog", "svoju"]), alt=["Volim moj posao."], mean=["I love your job. (to a friend)"]),
    S("Tražim svoj telefon.", "I'm looking for my phone.", "svoj", bite=2, pick=("svoj", ["svoj", "svog", "svoju"]), alt=["Tražim moj telefon.", "Tražim telefon."],
      mean=["I'm looking for your phone. (to a friend)"]),
    S("Volimo svoj grad.", "We love our city.", "svoj", bite=2, pick=("svoj", ["svoj", "svog", "svoju"]), alt=["Volimo naš grad."], mean=["We love your city. (polite)"]),
    # Ana's
    S("Anin pas spava.", "Ana's dog is sleeping.", "anin", pick=("Anin", ["Anin", "Anina", "Ana"]), mean=["Ana and the dog are sleeping."]),
    S("Anina sestra živi u Berlinu.", "Ana's sister lives in Berlin.", "anin", pick=("Anina", ["Anina", "Anin", "Anu"]), mean=["Ana lives in Berlin."]),
    S("Bakin kolač je odličan.", "Grandma's cake is excellent.", "anin", pick=("Bakin", ["Bakin", "Bakina", "Baka"]), alt=["Bakin je kolač odličan."],
      mean=["Mom's cake is excellent."]),
    S("Mamina torba je u autu.", "Mom's bag is in the car.", "anin", pick=("Mamina", ["Mamina", "Mamin", "Mama"]), alt=["Mamina je torba u autu."],
      mean=["Grandma's bag is in the car."]),
    S("Čiji je to pas?", "Whose dog is that?", "anin", mean=["Who is that dog?"], wrong=["Tko", "ta"], pick=("Čiji", ["Čiji", "Čija", "Tko"]),
      ask=[("Choose the answer.", ["Anin.", "Ana."], "Anin.", "Whose? Ana's: Anin.")]),
    # Ivan's
    S("Ivanov auto je crven.", "Ivan's car is red.", "anin", bite=2, pick=("Ivanov", ["Ivanov", "Ivanin", "Ivan"]), alt=["Ivanov je auto crven."], mean=["Ana's car is red."]),
    S("Goranova kuća je nova.", "Goran's house is new.", "anin", bite=2, pick=("Goranova", ["Goranova", "Goranov", "Goranina"]), alt=["Goranova je kuća nova."],
      mean=["Our house is new."]),
    S("Markov pas je jako velik.", "Marko's dog is very big.", "anin", bite=2, pick=("Markov", ["Markov", "Markin", "Marko"]), alt=["Markov je pas jako velik."],
      mean=["Goran's dog is very big."]),
    S("Bratov stan je mali.", "My brother's apartment is small.", "anin", bite=2, pick=("Bratov", ["Bratov", "Bratova", "Bratin"]), alt=["Bratov je stan mali.", "Stan mog brata je mali."],
      mean=["My sister's apartment is small."]),
    S("To je Ivanova jakna.", "That's Ivan's jacket.", "anin", bite=2, pick=("Ivanova", ["Ivanova", "Ivanov", "Ivanina"]), mean=["That's Ana's jacket."]),
    # In all their forms
    S("Čekam tvoju sestru.", "I'm waiting for your sister. (to a friend)", "change", pick=("tvoju", ["tvoju", "tvoja", "tvojoj"]), mean=["I'm waiting for my sister."]),
    S("Poznajem vašeg susjeda.", "I know your neighbour. (polite)", "change", pick=("vašeg", ["vašeg", "vaš", "vašog"]), mean=["Your neighbour knows me. (polite)"],
      why="Possessives change like adjectives. With a man as the object that's -og, but after š it's **-eg**: vaš → **vašeg**."),
    S("Fleka spava u našoj kući.", "Fleka is sleeping in our house.", "change", pick=("našoj", ["našoj", "našu", "našem"]), mean=["Fleka is sleeping in your house. (polite)"]),
    S("Novac je u Ivanovom autu.", "The money is in Ivan's car.", "change", pick=("Ivanovom", ["Ivanovom", "Ivanov", "Ivanovoj"]), mean=["The money is in Ana's car."]),
    S("Poznajem Aninog brata.", "I know Ana's brother.", "change", pick=("Aninog", ["Aninog", "Anin", "Aninom"]), mean=["Ana knows my brother."]),
    S("Goran radi u tvojoj školi.", "Goran works at your school. (to a friend)", "change", pick=("tvojoj", ["tvojoj", "tvoju", "tvom"]), mean=["Goran works at our school."]),
    S("U našem gradu je hladno.", "It's cold in our city.", "change", pick=("našem", ["našem", "naš", "našoj"]), alt=["Hladno je u našem gradu."], mean=["It's cold in our house."]),
    # Practice
    X("Naš susjed uvijek pjeva.", "Our neighbour is always singing.", "your-our", bite=2, pick=("Naš", ["Naš", "Naša", "Našeg"]), mean=["Your neighbour is always singing. (polite)"]),
    X("Njezin novi stan je preskup.", "Her new apartment is too expensive.", "his-her", pick=("Njezin", ["Njezin", "Njezina"]), mean=["His new apartment is too expensive."]),
    X("Goran ne voli svoj posao.", "Goran doesn't like his job. (his own)", "svoj", pick=("svoj", ["svoj", "njegov"]), mean=["Goran doesn't like his job. (another man's)"]),
    X("Ana daje svom psu vodu.", "Ana is giving her dog some water. (her own)", "svoj", pick=("svom", ["svom", "svog", "njezinom"]), mean=["Ana is giving her dog some water. (another woman's)"]),
    X("Mamin brat živi u Austriji.", "Mom's brother lives in Austria.", "anin", pick=("Mamin", ["Mamin", "Mamina"]), mean=["Mom lives in Austria."]),
    X("Bakina kuća je u malom selu.", "Grandma's house is in a small village.", "anin", pick=("Bakina", ["Bakina", "Bakin"]), alt=["Bakina je kuća u malom selu."],
      mean=["Grandma's house is in a big city."]),
    X("Idemo u Aninu kuću.", "We're going to Ana's house.", "change", pick=("Aninu", ["Aninu", "Aninoj", "Anina"]), mean=["We're in Ana's house."]),
    X("Pomažem tvom bratu.", "I'm helping your brother. (to a friend)", "change", pick=("tvom", ["tvom", "tvog", "tvoj"]), mean=["Your brother is helping me. (to a friend)"]),
    X("Trebam vašu adresu.", "I need your address. (polite)", "change", pick=("vašu", ["vašu", "vaša", "vašoj"]), alt=["Treba mi vaša adresa."], mean=["I need your address. (to a friend)"]),
    X("Goranov brat je sličan Goranu.", "Goran's brother is like Goran.", "anin", bite=2, pick=("Goranov", ["Goranov", "Goranova"]), mean=["Goran is waiting for his brother."]),
    # Two sentences in one
    J("Njegov auto je spor, ali on brzo vozi.", "His car is slow, but he drives fast.", "his-her", "Njegov auto je spor.", "On brzo vozi.", pick=("Njegov", ["Njegov", "Njezin", "Njegova"]), mean=["Her car is slow, but she drives fast."]),
    J("Naš susjed ne spava jer naš pas pjeva.", "Our neighbour isn't asleep because our dog is singing.", "your-our", "Naš susjed ne spava.", "Naš pas pjeva.", pick=("jer", ["jer", "ali", "ili"]), mean=["Our dog isn't asleep because our neighbour is singing."]),
    J("Tvoj brat je visok, a moj je jak.", "Your brother is tall, but mine is strong. (to a friend)", "your-our", "Tvoj brat je visok.", "Moj je jak.", pick=("Tvoj", ["Tvoj", "Tvoja", "Vaš"]), mean=["Your brother is strong, but mine is tall. (to a friend)"]),
], Story("Čiji je Fleka?", "Whose dog is Fleka?",
    L("baka", "Fleka je u mojoj kuhinji!", "Fleka is in my kitchen!"),
    L("ivan", "To nije moj pas. To je Anin pas.", "That's not my dog. That's Ana's dog.",
      ask=("Whose dog is he, according to Ivan?", ["Ana's", "Ivan's", "Grandma's"], "Ana's", "Anin pas: Ana's dog.")),
    L("ana", "Danas nije moj pas. Danas je tvoj.", "He isn't my dog today. Today he's yours."),
    L("baka", "Vaš pas jede moj kolač!", "Your dog is eating my cake!",
      ask=("Who is she shouting at?", ["Ana and Ivan", "only Ana", "Fleka"], "Ana and Ivan", "vaš: she means both of them.")),
    L("ivan", "Naš pas voli bakin kolač!", "Our dog loves Grandma's cake!"),
    L("baka", "To je i moj pas. Dobar je pas.", "He's my dog too. He's a good dog."),
    L(None, "Fleka voli svoju baku.", "Fleka loves his grandma.",
      ask=("Whose grandma is she?", ["his own", "somebody else's"], "his own", "**svoju**: Fleka has decided that she's his.")),
))

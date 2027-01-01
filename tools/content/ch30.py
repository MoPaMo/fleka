"""EC 30: two, three, four: dvije kave, dva piva, dva mala piva; još, bar, čak."""
from fleka import (J, BITE, LEX, L, M, P, Q, S, Story, T, X, chapter, decoys, forms, masculine_plurals, means, noun_a, noun_thing, nouns_get_plural,
                   senses, show)

noun_thing("sat", "sata", "satu")
noun_thing("tanjur", "tanjura", "tanjuru")
masculine_plurals("""
sat: sati sate
tanjur: tanjuri tanjure
""")
noun_a("boca", "bocu", "boce", "boci")
nouns_get_plural(["boca"])
LEX["dva"] = [["dva", "the form for masculine and neuter nouns"], ["dvije", "the form for feminine nouns"]]
means("""
sat: hour
tanjur: plate
boca: bottle
bar: at least
čak: even, as many as
""")
senses("""
još²: more, another
""")
decoys("""
dvije: dva
dva > dvije
bar: čak
""")
MORE = {"još": "još²"}

CH = chapter(30, [
    P("two-f", "Two coffees: dvije kave", "After 2, 3 and 4, nouns stand in the genitive singular: dvije kave, tri mačke, četiri jabuke. With feminine nouns, two is dvije.",
      T("After *two*, *three* and *four*, Croatian doesn't use the plural. The noun stands in the **genitive** of a single thing, the form from *šalica kave*:",
        table=[["jedna kav**a**", "**dvije** kav**e**"], ["jedna sestr**a**", "**tri** sestr**e**"], ["jedna mačk**a**", "**četiri** mačk**e**"]],
        q=Q("*three apples*", ["tri jabuke", "tri jabuku"], "tri jabuke", "The genitive: jabuk**e**. With feminine nouns, it looks just like the plural."),
        more=[
            M("Why one form for several things?", "Croatian once had three numbers: one, two, and many. Ancient Greek had them too. The form for *two* disappeared, but it left its endings behind after 2, 3 and 4. To us, they look like the genitive."),
            M("Subject or object, it's all the same", "After a number, the noun doesn't change anymore: *Imam dvije sestr**e***, *Dvije sestr**e** čekaju*. One less thing to think about."),
            M("Only with a number", "No number, no special form: *Vidim brod**ove***, ships, but *Vidim dva brod**a***, two ships."),
            M("The road ahead", "Counting has three stages in Croatian. You're now at the second:",
              table=[["1", "jedna kava", "jedan brod"], ["2, 3, 4", "dvije kav**e**", "dva brod**a**"], ["5 and more", "comes in chapter 46", ""]]),
            M("Bigger numbers", "What counts is the last word of the number. So 22, 23 and 24 work like 2, 3 and 4: *dvadeset i dvije kave*, twenty-two coffees."),
        ]),
      T("*Two* has two forms. It's **dvije** with feminine nouns, and **dva** with all the others. *tri* and *četiri* never change.",
        q=Q("You order for two: ___ kave, molim!", ["Dvije", "Dva"], "Dvije", "kava is feminine: **dvije** kave.", en="Two coffees, please!"),
        more=[
            M("Both", "**obje** and **oba** work exactly like *dvije* and *dva*: *obje sestre*, both sisters, and *oba brata*, both brothers."),
            M("Two or three", "Put the numbers side by side: *dvije-tri jabuke*, two or three apples, *tri-četiri dana*, three or four days."),
        ]),
      goal="Order two coffees"),
    P("two-m", "Two beers, two brothers: dva", "Masculine and neuter nouns take dva and end in -a: dva piva, dva brata, tri vlaka.",
      T("With masculine nouns, you can hear that it isn't the plural. Trains are vlakov**i**, but two trains are dva vlak**a**, in the genitive. Neuter nouns take **-a** as well:",
        table=[["jedno piv**o**", "**dva** piv**a**"], ["jedan brat", "**dva** brat**a**"], ["jedan vlak", "**tri** vlak**a**"]],
        q=Q("Imam dva ___.", ["brata", "brat"], "brata", "The genitive, as in *kod brata*: brat**a**.", en="I have two brothers."),
        more=[
            M("It spares you the plural", "*brat*, *dijete* and *čovjek* have odd plurals. With 2, 3 and 4, you don't need them: *dva brat**a***, *tri djetet**a***, *četiri čovjek**a***. Regular as can be."),
            M("Two friends", "*dva prijatelja* are two men, *dvije prijateljice* two women. For one of each, Croatian has a separate set of numbers, *dvoje, troje*. It comes in chapter 49. With animals, nobody is that strict: *dva psa*, whatever they are."),
            M("Neuter nouns", "They take dva and -a as well: *dva pism**a***, two letters, *dva sel**a***, two villages, *dva jezer**a***, two lakes. For once, that's the same form as their plural."),
        ]),
      BITE,
      T("You need this for time, too. **sat** is an hour, **dan** a day: Čekam dva sat**a**. I've been waiting for two hours.",
        q=Q("*We're here for three days.* Ovdje smo tri ___.", ["dana", "dani"], "dana", "After three, it's the genitive: dan**a**. *dani* is the plural, for days without a number."),
        more=[
            M("Hours", table=[["jedan sat", "one hour"], ["dva sat**a**, tri sat**a**", "two, three hours"], ["pet sat**i**", "from five on, another form"]]),
            M("Still waiting", "*Čekam dva sata* is a present, because you're still there. English says *I've been waiting*, German *Ich warte seit zwei Stunden*."),
        ]),
      goal="Order two beers"),
    P("adj-num", "Two small beers", "Adjectives rhyme with the noun: dvije velike kave (-e), dva mala piva (-a).",
      T("The adjective ends in the same letter as the noun. After dvije, that's **-e** on both:",
        table=[["dvije velik**e** kav**e**", "two big coffees"], ["tri crn**e** mačk**e**", "three black cats"]],
        q=Q("Imam dvije ___ sestre.", ["male", "mala"], "male", "sestr**e**, so mal**e**.", en="I have two little sisters."),
        more=[
            M("Everything that belongs to the noun", "My, these and all adjectives rhyme along: *moj**e** dvije mal**e** sestr**e***, my two little sisters."),
            M("Nouns without -a", "With *riječ* or *noć*, the noun has its -i, but the adjective keeps **-e**: *dvije dug**e** noć**i***, two long nights."),
            M("Take it step by step", table=[["1", "kava is feminine", "**dvije**"], ["2", "genitive of the noun", "dvije kav**e**"], ["3", "the adjective rhymes", "dvije velik**e** kave"]]),
        ]),
      BITE,
      T("After dva, it's **-a** on both, with masculine and neuter nouns alike. It looks feminine, but here it only goes with the number:",
        table=[["dva mal**a** piv**a**", "two small beers"], ["tri velik**a** brod**a**", "three big ships"]],
        q=Q("Imam dva ___ prijatelja.", ["dobra", "dobri"], "dobra", "prijatelj**a**, so dobr**a**. It simply rhymes.", en="I have two good friends."),
        more=[
            M("Why -a after dva?", "It's the old form for two again. The number, the adjective and the noun all have the same -a: *dv**a** crven**a** brod**a***. In *moj**a** tri prijatelj**a***, my three friends, it even reaches the word before the number."),
        ]),
      goal="Order just enough"),
    P("they-num", "Two dogs are sleeping", "Two, three and four of something are several, so the verb is a they-form: Dva psa spavaju. Past: Dva psa su spavala.",
      T("Even if the noun looks like just one, two dogs are several. So the verb stands in its *they* form:",
        table=[["Dva prijatelja me ček**aju**.", "Two friends are waiting for me."], ["Dvije mačke spava**ju**.", "Two cats are sleeping."]],
        q=Q("Tri vlaka ___ u Zagreb.", ["idu", "ide"], "idu", "Three trains: id**u**, they go.", en="Three trains are going to Zagreb."),
        more=[
            M("Up to four", "From five on, the verb goes back to *it*, because the number counts as an amount: *pet ljudi čeka*. That's for chapter 46. Up to four, it's always *they*."),
        ]),
      BITE,
      T("In the past, the verb ends in the same letter as the noun. That's **-la** after dva and **-le** after dvije:",
        table=[["Dv**a** ps**a** su spava**la**.", "Two dogs were sleeping."], ["Dvije žen**e** su plesa**le**.", "Two women were dancing."]],
        q=Q("Dva brata su me ___.", ["čekala", "čekali"], "čekala", "After dva it's -a all the way: dv**a** brat**a** su ček**ala**.", en="Two brothers were waiting for me."),
        more=[
            M("Not čekali", "Two men would normally take **-li**: *Prijatelji su čeka**li***. As soon as the number is there, it changes: *Dva prijatelja su čeka**la***. In speech, you'll hear -li here as well, but the rhyme is what's standard."),
        ]),
      goal="Count the dogs"),
    P("more", "Two more, at least three", "još before a number means more: još dvije kave. bar is at least, čak is as many as.",
      T("Before a verb, **još** is *still*. Before a number, it's *more* or *another*:",
        table=[["Želim **još** dvije kave.", "I want two more coffees."], ["**Još** jednu, molim.", "One more, please."]],
        q=Q("*Three more beers, please!*", ["Još tri piva, molim!", "Tri još piva, molim!"], "Još tri piva, molim!", "još goes before the number."),
        more=[
            M("One word, two places", table=[["**Još** želim dvije kave.", "I **still** want two coffees."], ["Želim **još** dvije kave.", "I want two **more** coffees."]]),
            M("Ordering like a local", table=[["Imate li pizzu?", "Do you have pizza?"], ["Molim Vas dva čaja.", "Two teas, please."], ["Jednu čašu vina, molim.", "A glass of wine, please."], ["Još dva piva, molim!", "Two more beers, please!"]]),
            M("You count the glass", "In *dvije čaše vin**a***, the glasses get counted, and what's in them stands in the genitive. For *a portion*, it's *porcija*: *dvije porcije piletine*, two portions of chicken."),
            M("And at the end", "**Račun, molim!** is *The bill, please!* If the waiter asks *Još nešto?*, he means *Anything else?* You can answer *To je sve, hvala*, that's all, thanks."),
        ]),
      BITE,
      T("**bar** is *at least*. **čak** is *as many as*, and says that you find it a lot:",
        table=[["**bar** dva sata", "at least two hours"], ["**čak** četiri auta", "as many as four cars"]],
        q=Q("*I need at least two glasses.* Trebam ___ dvije čaše.", ["bar", "čak"], "bar", "At least: bar. Some people say **barem**."),
        more=[
            M("How they feel", "**bar** is a wish or a minimum: *bar dva sata*, two hours, if not more. **čak** shows surprise: *čak četiri auta*, four cars, imagine! German has *mindestens* and *sogar*."),
        ]),
      goal="Order another round"),
], {
    "title": "Two, three, four",
    "paragraphs": [
        "After dva, tri, četiri, nouns stand in the genitive: dvije kave, dva piva, dva brata.",
        "dvije goes with feminine nouns, dva with all others. tri and četiri don't change.",
        "Adjectives rhyme: dvije velike kave, dva mala piva.",
        "The verb is a they-form: Dva psa spavaju. In the past it rhymes too: Dva psa su spavala.",
        "It only works up to four. From five on, nouns take yet another form, which comes in chapter 46.",
        "For a man and a woman together, Croatian uses other numbers. Until then, say it with names: Ana i Ivan.",
    ],
    "table": {"head": ["one", "two", "three small ones"], "rows": [
        ["jedna kava", "dvije kave", "tri male kave"], ["jedno pivo", "dva piva", "tri mala piva"], ["jedan brat", "dva brata", "tri mala brata"],
        ["jedna noć", "dvije noći", "tri kratke noći"]]},
    "examples": ["Dvije kave, molim.", "Imam dva brata.", "Dva mala piva, molim.", "Dvije mačke spavaju."],
}, [
    S("Dvije kave, molim.", "Two coffees, please.", "two-f", pick=("kave", ["kave", "kavu", "kava"]), mean=["One coffee, please."], alt=["Molim dvije kave.", "Dvije kave, molim Vas."]),
    S("Imam dvije sestre.", "I have two sisters.", "two-f", pick=("dvije", ["dvije", "dva", "jednu"]), mean=["I have one sister."]),
    S("Ana ima tri mačke.", "Ana has three cats.", "two-f", pick=("mačke", ["mačke", "mačku", "mačka"]), mean=["Ana has two cats."]),
    S("Vidim četiri ptice.", "I can see four birds.", "two-f", pick=("ptice", ["ptice", "pticu", "ptica"]), mean=["I can see three birds."]),
    S("Tri karte za Split, molim.", "Three tickets to Split, please.", "two-f", pick=("karte", ["karte", "kartu", "karta"]), mean=["One ticket to Split, please."], alt=["Molim tri karte za Split."]),
    # Masculine, neuter
    S("Dva piva, molim.", "Two beers, please.", "two-m", pick=("Dva", ["Dva", "Dvije", "Jedno"]), mean=["One beer, please."], alt=["Molim dva piva.", "Dva piva, molim Vas."]),
    S("Imam dva brata.", "I have two brothers.", "two-m", pick=("brata", ["brata", "brat", "bratu"]), mean=["I have three brothers."]),
    S("Goran ima tri auta.", "Goran has three cars.", "two-m", pick=("auta", ["auta", "auto", "auti"]), mean=["Goran has two cars."]),
    S("Vidim četiri broda.", "I can see four ships.", "two-m", pick=("broda", ["broda", "brod", "brodovi"]), mean=["I can see three ships."]),
    S("Na stolu su dva tanjura.", "There are two plates on the table.", "two-m", pick=("tanjura", ["tanjura", "tanjur", "tanjuri"]), alt=["Dva tanjura su na stolu."], mean=["There's one plate on the table."]),
    S("Čekam dva sata.", "I've been waiting for two hours.", "two-m", bite=2, pick=("sata", ["sata", "sat", "sati"]), alt=["Čekam već dva sata."], mean=["I'm waiting until two."]),
    S("Ovdje smo tri dana.", "We're here for three days.", "two-m", bite=2, pick=("dana", ["dana", "dan", "dani"]), alt=["Tu smo tri dana."], mean=["We're here until three."]),
    S("Ana spava četiri sata.", "Ana sleeps for four hours.", "two-m", bite=2, pick=("sata", ["sata", "sat", "sati"]), mean=["Ana sleeps until four."]),
    # Adjectives
    S("Dvije velike kave, molim.", "Two big coffees, please.", "adj-num", pick=("velike", ["velike", "velika", "veliku"]), mean=["Two small coffees, please."], alt=["Molim dvije velike kave."]),
    S("Imam dvije male sestre.", "I have two little sisters.", "adj-num", pick=("male", ["male", "mala", "malu"]), alt=["Imam dvije mlađe sestre."], mean=["I have two big sisters."]),
    S("Vidim tri crne mačke.", "I can see three black cats.", "adj-num", pick=("crne", ["crne", "crna", "crnu"]), mean=["I can see a black cat."]),
    S("Dva mala piva, molim.", "Two small beers, please.", "adj-num", bite=2, pick=("mala", ["mala", "male", "malo"]), mean=["Two big beers, please."], alt=["Molim dva mala piva."]),
    S("Imam dva dobra prijatelja.", "I have two good friends.", "adj-num", bite=2, pick=("dobra", ["dobra", "dobri", "dobar"]), mean=["I have good friends."]),
    S("Gledamo dva nova filma.", "We're watching two new movies.", "adj-num", bite=2, pick=("nova", ["nova", "novi", "nove"]), mean=["We're watching a new movie."]),
    S("Baka ima tri mala tanjura.", "Grandma has three small plates.", "adj-num", bite=2, pick=("mala", ["mala", "male", "mali"]), mean=["Grandma has three big plates."]),
    # Verb
    S("Dva prijatelja me čekaju.", "Two friends are waiting for me.", "they-num", pick=("čekaju", ["čekaju", "čeka", "čekam"]), mean=["I'm waiting for two friends."]),
    S("Dvije mačke spavaju.", "Two cats are sleeping.", "they-num", pick=("spavaju", ["spavaju", "spava", "spavam"]), mean=["The cat is sleeping."]),
    S("Tri vlaka idu u Zagreb.", "Three trains are going to Zagreb.", "they-num", pick=("idu", ["idu", "ide", "idem"]), mean=["The train is going to Zagreb at three."]),
    S("Moja dva brata žive u Splitu.", "My two brothers live in Split.", "they-num", pick=("žive", ["žive", "živi", "živim"]), mean=["My brother lives in Split."]),
    S("Dva psa su spavala.", "Two dogs were sleeping.", "they-num", bite=2, pick=("spavala", ["spavala", "spavali", "spavale"]), mean=["Two dogs are sleeping."]),
    S("Dvije žene su plesale.", "Two women were dancing.", "they-num", bite=2, pick=("plesale", ["plesale", "plesala", "plesali"]), mean=["The woman was dancing."]),
    S("Dva brata su me čekala.", "Two brothers were waiting for me.", "they-num", bite=2, pick=("čekala", ["čekala", "čekali", "čekale"]), mean=["I was waiting for two brothers."]),
    S("Tri ptice su pjevale.", "Three birds were singing.", "they-num", bite=2, pick=("su", ["su", "je", "smo"]), mean=["Three birds are singing."]),
    # More
    S("Još dvije kave, molim.", "Two more coffees, please.", "more", pick=("Još", ["Još", "Već", "Bar"]), alt=["Molim još dvije kave."], mean=["Two coffees, please."], sense=MORE),
    S("Još tri piva, molim!", "Three more beers, please!", "more", pick=("piva", ["piva", "pivo", "pivu"]), alt=["Molim još tri piva!"], mean=["Three beers, please!"], sense=MORE),
    S("Želim još dvije jabuke.", "I want two more apples.", "more", pick=("jabuke", ["jabuke", "jabuku", "jabuka"]), mean=["I still want an apple."], sense=MORE),
    S("Trebam bar dvije čaše.", "I need at least two glasses.", "more", bite=2, pick=("bar", ["bar", "čak", "još"]), alt=["Trebam barem dvije čaše.", "Trebaju mi bar dvije čaše."], mean=["I need two more glasses."]),
    S("Goran ima čak četiri auta.", "Goran has as many as four cars.", "more", bite=2, pick=("čak", ["čak", "bar", "još"]), mean=["Goran has at least four cars."]),
    S("Čekamo već bar dva sata.", "We've been waiting for at least two hours.", "more", bite=2, pick=("bar", ["bar", "čak", "još"]), alt=["Već čekamo bar dva sata.", "Čekamo bar dva sata.", "Čekamo već barem dva sata."], mean=["We're waiting until two."]),
    # Practice
    X("Imate li dvije karte za koncert?", "Do you have two tickets for the concert? (polite)", "two-f", pick=("karte", ["karte", "kartu"]), mean=["Do you have a ticket for the concert? (polite)"]),
    X("Dvije boce vode, molim.", "Two bottles of water, please.", "two-f", pick=("vode", ["vode", "voda"]), alt=["Molim dvije boce vode."], mean=["Two glasses of water, please."]),
    X("Želimo dva soka od jabuke.", "We want two apple juices.", "two-m", pick=("soka", ["soka", "sok"]), mean=["We want an apple juice."]),
    X("Radila sam tri dana.", "I worked for three days. (a woman speaking)", "two-m", bite=2, pick=("dana", ["dana", "dani"]), mean=["I'm working for three days. (a woman speaking)"]),
    X("Tvoje dvije knjige su kod Ane.", "Ana has your two books. (to a friend)", "adj-num", pick=("Tvoje", ["Tvoje", "Tvoja"]), alt=["Ana ima tvoje dvije knjige."], mean=["Ana has two books for you. (to a friend)"]),
    X("Dva stara prijatelja se vole.", "Two old friends love each other.", "they-num", pick=("vole", ["vole", "voli"]), mean=["The old man loves his friend."], sense={"se": "se²"}),
    X("Fleka jede tri kolača.", "Fleka is eating three cakes.", "two-m", pick=("kolača", ["kolača", "kolači"]), mean=["Fleka is eating two cakes."]),
    X("Još jednu noć smo ovdje.", "We're here for one more night.", "more", pick=("jednu", ["jednu", "jedna"]), alt=["Ovdje smo još jednu noć."], mean=["We're here for two nights."], sense=MORE),
    # Two sentences in one
    J("Imam dva brata, ali nemam sestru.", "I have two brothers, but I don't have a sister.", "two-m", "Imam dva brata.", "Nemam sestru.", pick=("brata", ["brata", "brat", "braću"]), mean=["I have two sisters, but I don't have a brother."]),
    J("Želite li dvije ili tri kave?", "Would you like two or three coffees? (polite)", "two-f", pick=("kave", ["kave", "kavu", "kava"]), alt=["Želite dvije ili tri kave?", "Da li želite dvije ili tri kave?", "Hoćete li dvije ili tri kave?"], mean=["Would you like two coffees or three beers? (polite)"]),
    J("Naša dva psa spavaju jer su umorna.", "Our two dogs are asleep because they're tired.", "they-num adj-num", "Naša dva psa spavaju.", "Umorna su.", bite=2, pick=("umorna", ["umorna", "umorni", "umorne"]), mean=["Our two dogs aren't asleep because they're hungry."],
      form="After dva, the adjective ends in **-a** like the noun, after su as well: dva psa su **umorna**."),
], Story("Dvije kave i jedna torta", "Two coffees and one cake",
    L("goran", "Dobar dan! Želite li kavu?", "Hello! Do you want coffee?"),
    L("ana", "Dobar dan! Dvije kave, molim.", "Hello! Two coffees, please."),
    L("ivan", "I tri kolača, molim.", "And three cakes, please.",
      ask=("How many cakes does Ivan order?", ["three", "two"], "three", "**tri** kolač**a**.")),
    L("goran", "Tri? A za koga je jedan kolač?", "Three? And who is one cake for?"),
    L("ivan", "Fleka je gladan. On jede bar dva.", "Fleka is hungry. He eats at least two.",
      ask=("How many cakes does Fleka eat?", ["two or more", "one at most"], "two or more", "**bar** dva: at least two.")),
    L("goran", "Gdje je Fleka?", "Where's Fleka?"),
    L("ivan", "Tamo! Dvije žene mu daju tortu.", "There! Two women are giving him cake."),
    L(None, "Fleka danas ima tri nova prijatelja: dvije žene i tortu.", "Today Fleka has three new friends: two women and a cake."),
))

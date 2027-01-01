"""EC 28: who, what and what for: tko je, koga, kome, čega; što to; what should I."""
from fleka import J, LEX, BITE, L, P, Q, S, Story, T, X, chapter, decoys, forms, means, new_verbs, senses, show, verbs

new_verbs("""
događati
pitati
""")
# The finished verbs that da asks with. pomoći² so that the verb and the noun pomoći stay apart.
verbs("""
doći dođe
skuhati skuha
""")
LEX["pomoći²"] = [["pomognem", "pres-1"], ["pomogneš", "pres-2"]]
means("""
doći: to come (once)
skuhati: to cook (until it's ready)
pomoći²: to help (once)
čega: what (genitive)
događati: to happen
pitati: to ask
""")
show("""
događati: događati se (događa se)
""")
senses("""
to²: there, right now
da²: should
""")
decoys("""
čega: što
koga: tko
kome: koga
tko: koga
""")
NOW = {"to": "to²"}
SHOULD = {"da": "da²"}

CH = chapter(28, [
    P("who-did", "Who was here? Tko je bio ovdje?", "In the past, tko takes the masculine form and što the form in -lo: Tko je čekao? Što je bilo na stolu?",
      T("When you ask **tko**, you don't know yet if it was a man or a woman. The verb always takes the ending for a man, **-o**, even if everybody expects a woman:",
        table=[["**Ana** je pjeva**la**.", "Ana was singing."], ["**Tko** je pjeva**o**?", "Who was singing?"]],
        q=Q("You hear that a woman was here. You ask: Tko je ___ ovdje?", ["bio", "bila"], "bio", "tko takes bio, whoever it was.", en="Who was here?")),
      BITE,
      T("**što** is neuter, so with *what* the verb ends in **-lo**:",
        table=[["Što **je**?", "What is it?"], ["Što je **bilo**?", "What was it?"]],
        q=Q("*What hurt?* Što te je ___?", ["boljelo", "bolio"], "boljelo", "što is neuter: boljel**o**.", en="What was hurting? (to a friend)")),
      goal="Ask who did it"),
    P("whom", "Whom, to whom, from whom", "The question word takes the form the answer will have: Koga čekaš? Anu. Kome pišeš? Ani. Kod koga? Kod Ane.",
      T("**tko** changes its case like a noun, and it takes the case of the answer. That's **tko** for the nominative, **koga** for the accusative and **kome** for DL:",
        table=[["**Tko** čeka?", "Ana.", "who"], ["**Koga** čekaš?", "Anu.", "whom"], ["**Kome** pišeš?", "Ani.", "to whom"]],
        de="**wer, wen, wem**: tko, koga, kome.",
        q=Q("The answer will be *Goranu*. What's the question?", ["Kome pomažeš?", "Koga pomažeš?"], "Kome pomažeš?", "You help *to* someone: kome? Goran**u**.")),
      BITE,
      T("**koga** is also the genitive, so you need it after kod, od and zbog. They always stand right before it. English can leave them until the end, as in *Who is it from?* Croatian can't:",
        table=[["**Od koga** je pismo?", "Who is the letter from?"], ["**Za koga** je kava?", "Who is the coffee for?"]],
        q=Q("*Whose place are you sleeping at?* ___ koga spavaš?", ["Kod", "U"], "Kod", "At someone's place: kod. Kod **koga**? Kod Ane.")),
      goal="Ask to whom"),
    P("of-what", "What are you afraid of? čega", "The genitive of što is čega. Čega se bojiš? Od čega je ova juha?",
      T("The genitive of što is **čega**. Use it with everything that takes the genitive, like od, zbog and bojati se. For people, it's koga:",
        table=[["Bojim se ps**a**.", "**Čega** se bojiš?", "What are you afraid of?"], ["Stol je od drv**a**.", "**Od čega** je stol?", "What is the table made of?"]],
        q=Q("Someone is crying. *Because of what?*", ["Zbog čega?", "Zbog što?"], "Zbog čega?", "zbog takes the genitive: zbog **čega**. It's a common way to ask why.")),
      goal="Ask what and why"),
    P("now", "What are you doing there? što to", "A little to after the question word means there, right now: Što to radiš? And Što se događa? is what's going on?",
      T("*Što radiš?* can also mean *What do you do for a living?* If you mean **right now**, add **to** right after the question word:",
        table=[["Što radiš?", "What are you doing?"], ["Što **to** radiš?", "What are you doing there?"]],
        q=Q("You hear a voice through the wall. *Who's singing there?*", ["Tko to pjeva?", "Tko pjeva to?"], "Tko to pjeva?", "to follows the question word at once.")),
      BITE,
      T("**događati se** is *to happen*, always with se. If you have no idea what's going on, ask **Što se događa?**",
        q=Q("*What's happening outside?* Što ___ događa vani?", ["se", "to"], "se", "It never goes without se: događati **se**.")),
      goal="Ask what's going on"),
    P("should", "What should I cook? što da", "da plus the verb asks for advice: Što da kuham? Kamo da idemo? Without a question word, da comes first: Da čekamo?",
      T("To ask for advice, put **da** right after the question word. The verb stays in the present. It's like *should* in English:",
        table=[["Što kuham?", "What am I cooking?"], ["Što **da** kuham?", "What should I cook?"]],
        q=Q("*Where should we go?*", ["Kamo da idemo?", "Kamo idemo?"], "Kamo da idemo?", "Without da, you'd ask where you are going. With it, you ask for advice.")),
      BITE,
      T("For a yes-or-no question, **da** comes first: **Da dođem sutra?** Should I come tomorrow? This da doesn't mean *yes* here, it only asks for advice. For something done once, Croatian takes a finished verb: **dođem** (I come), **skuham** (I cook), **pomognem** (I help).",
        q=Q("*Da skuham kavu?*", ["Should I make coffee?", "Yes, I'm making coffee."], "Should I make coffee?", "No comma after da, and a question mark: should I?")),
      goal="Ask for advice"),
], {
    "title": "Who and what",
    "paragraphs": [
        "The question word has the form of the answer: Koga čekaš? Anu. Kome pišeš? Ani.",
        "In the past, tko takes the masculine form (Tko je pjevao?) and što the neuter one (Što je bilo?).",
        "Prepositions go in front: Od koga je pismo? Od čega je stol?",
        "to after the question word means right now: Što to radiš?",
        "da asks for advice: Što da radim? Da čekamo?",
        "što has a form like kome too, čemu. You'll mostly see it after o, u and na, later in the course.",
    ],
    "table": {"head": ["", "person", "thing"], "rows": [
        ["N: who does it", "tko", "što"], ["A: whom, what", "koga", "što"], ["G: of, from", "koga", "čega"], ["DL: to whom", "kome", "čemu"]]},
    "examples": ["Tko je bio ovdje?", "Od koga je to pismo?", "Čega se bojiš?", "Što da kuham?"],
}, [
    S("Tko je bio ovdje?", "Who was here?", "who-did", pick=("bio", ["bio", "bila", "bilo"]), mean=["Who is here?"]),
    S("Tko je pjevao?", "Who was singing?", "who-did", pick=("Tko", ["Tko", "Koga", "Kome"]), mean=["Who is singing?"]),
    S("Tko je čekao Anu?", "Who was waiting for Ana?", "who-did", pick=("čekao", ["čekao", "čekala", "čekalo"]), mean=["Who was Ana waiting for?"]),
    S("Tko je jeo moj kolač?", "Who's been eating my cake?", "who-did", pick=("jeo", ["jeo", "jela", "jede"]), mean=["Who's going to eat my cake?"]),
    S("Što je to bilo?", "What was that?", "who-did", bite=2, pick=("bilo", ["bilo", "bio", "bila"]), mean=["What is that?"]),
    S("Što je bilo na stolu?", "What was on the table?", "who-did", bite=2, pick=("bilo", ["bilo", "bio", "bila"]), mean=["Who was on the table?"]),
    S("Što te je boljelo?", "What was hurting? (to a friend)", "who-did", bite=2, pick=("boljelo", ["boljelo", "boljela", "bolio"]), mean=["What hurts? (to a friend)"]),
    # whom
    S("Koga si čekala?", "Who were you waiting for? (to a woman)", "whom", pick=("Koga", ["Koga", "Tko", "Kome"]), mean=["Who was waiting for you? (to a woman)"],
      ask=[("Choose the answer.", ["Gorana.", "Goranu."], "Gorana.", "koga asks for the object: Goran**a**.")]),
    S("Koga je Ana vidjela?", "Who did Ana see?", "whom", pick=("Koga", ["Koga", "Tko", "Kome"]), mean=["Who saw Ana?"]),
    S("Tko je vidio Anu?", "Who saw Ana?", "whom who-did", pick=("Tko", ["Tko", "Koga", "Kome"]), mean=["Who did Ana see?"]),
    S("Kome si pisao?", "Who did you write to? (to a man)", "whom", pick=("Kome", ["Kome", "Koga", "Tko"]), mean=["Who wrote to you? (to a man)"]),
    S("Kome pomažeš?", "Who are you helping? (to a friend)", "whom", pick=("Kome", ["Kome", "Koga", "Tko"]), mean=["Who is helping you? (to a friend)"], wrong=["Koga", "ti"]),
    S("Od koga je to pismo?", "Who is that letter from?", "whom", bite=2, pick=("Od", ["Od", "Iz", "Za"]), mean=["Who is that letter for?"]),
    S("Za koga je ovaj poklon?", "Who is this present for?", "whom", bite=2, pick=("koga", ["koga", "tko", "kome"]), mean=["Who is this present from?"]),
    S("Kod koga spavaš?", "Whose place are you sleeping at? (to a friend)", "whom", bite=2, pick=("koga", ["koga", "tko", "kome"]), mean=["Who is sleeping at your place? (to a friend)"]),
    S("Kod koga je moj ključ?", "Who has my key?", "whom", bite=2, pick=("Kod", ["Kod", "Od", "Za"]), alt=["Tko ima moj ključ?"], mean=["Who is my key for?"]),
    # čega
    S("Čega se bojiš?", "What are you afraid of? (to a friend)", "of-what", pick=("Čega", ["Čega", "Što", "Kome"]), mean=["Who is afraid of you? (to a friend)"]),
    S("Od čega je ova juha?", "What is this soup made of?", "of-what", pick=("čega", ["čega", "što", "koga"]), mean=["Who is this soup from?"]),
    S("Od čega je taj stol?", "What is that table made of?", "of-what", pick=("Od", ["Od", "Iz", "Za"]), mean=["Who is that table for?"]),
    S("Zbog čega plačeš?", "What are you crying about? (to a friend)", "of-what", pick=("čega", ["čega", "što", "kome"]), mean=["Who are you crying for? (to a friend)"]),
    # to, događa se
    S("Što to radiš?", "What are you doing there? (to a friend)", "now", pick=("to", ["to", "te", "se"]), alt=["Što radiš tamo?"], mean=["What do you do? (to a friend)"], sense=NOW),
    S("Tko to pjeva?", "Who's singing there?", "now", pick=("Tko", ["Tko", "Koga", "Kome"]), alt=["Tko tamo pjeva?"], mean=["What is he singing there?"], sense=NOW),
    S("Što to čitaš?", "What are you reading there? (to a friend)", "now", pick=("Što", ["Što", "Čega", "Tko"]), alt=["Što čitaš tamo?"], mean=["What did you read there? (to a man)"], sense=NOW),
    S("Što to pas jede?", "What's the dog eating there?", "now", pick=("to", ["to", "te", "se"]), alt=["Što pas to jede?", "Što pas jede tamo?"], mean=["Who is feeding the dog there?"], sense=NOW),
    S("Što se događa?", "What's happening?", "now", bite=2, pick=("se", ["se", "te", "to"]), mean=["What was happening?"]),
    S("Što se ovdje događa?", "What's happening here?", "now", bite=2, pick=("događa", ["događa", "događaš", "događam"]), alt=["Što se događa ovdje?"], mean=["Who's here?"]),
    S("Što se jučer događalo?", "What was happening yesterday?", "now who-did", bite=2, pick=("događalo", ["događalo", "događao", "događala"]), alt=["Što se događalo jučer?"], mean=["What's happening tomorrow?"]),
    # da
    S("Što da kuham?", "What should I cook?", "should", pick=("kuham", ["kuham", "kuhati", "kuha"]), mean=["What am I cooking?"], sense=SHOULD),
    S("Kamo da idemo?", "Where should we go?", "should", pick=("da", ["da", "li", "se"]), mean=["Where are we going?"], sense=SHOULD),
    S("Što da radim?", "What should I do?", "should", pick=("radim", ["radim", "raditi", "radio"]), mean=["What am I doing?"], sense=SHOULD),
    S("Koga da pitam?", "Who should I ask?", "should", pick=("Koga", ["Koga", "Kome", "Tko"]), mean=["Who is asking me?"], sense=SHOULD),
    S("Da dođem sutra?", "Should I come tomorrow?", "should", bite=2, pick=("dođem", ["dođem", "doći", "dođeš"]), mean=["Yes, I'm coming tomorrow."], alt=["Da dolazim sutra?", "Trebam li doći sutra?"], sense=SHOULD),
    S("Da čekamo?", "Should we wait?", "should", bite=2, pick=("čekamo", ["čekamo", "čekati", "čekam"]), mean=["Yes, we're waiting."], wrong=["čekam", "li"], alt=["Trebamo li čekati?"], sense=SHOULD),
    S("Da skuham kavu?", "Should I make coffee?", "should", bite=2, pick=("Da", ["Da", "Li", "Je"]), mean=["Yes, I'm making coffee."], alt=["Da kuham kavu?", "Trebam li kuhati kavu?", "Trebam li skuhati kavu?"], sense=SHOULD),
    # Practice
    X("Tko ti je pomagao?", "Who was helping you? (to a friend)", "who-did", pick=("ti", ["ti", "te"]), mean=["Who were you helping? (to a man)"]),
    X("Tko nije spavao?", "Who didn't sleep?", "who-did", pick=("spavao", ["spavao", "spavala"]), mean=["Who isn't sleeping?"]),
    X("Od koga je ova poruka?", "Who is this message from?", "whom", bite=2, pick=("koga", ["koga", "čega"]), mean=["Who is this message for?"]),
    X("Kome šalješ to pismo?", "Who are you sending that letter to? (to a friend)", "whom", pick=("Kome", ["Kome", "Koga"]), mean=["Who is sending you that letter? (to a friend)"]),
    X("Čega se Fleka boji?", "What is Fleka afraid of?", "of-what", pick=("Čega", ["Čega", "Što"]), mean=["Who is afraid of Fleka?"], alt=["Čega se boji Fleka?"]),
    X("Što se događa vani?", "What's happening outside?", "now", bite=2, pick=("vani", ["vani", "van"]), mean=["Who's outside?"], alt=["Što se vani događa?"]),
    X("Što da ti skuham za ručak?", "What should I cook you for lunch? (to a friend)", "should", pick=("ti", ["ti", "te"]), mean=["What are you cooking me for lunch? (to a friend)"], sense=SHOULD),
    X("Koga da čekamo?", "Who should we wait for?", "should", pick=("Koga", ["Koga", "Tko"]), mean=["Who is waiting for us?"], sense=SHOULD),
    X("Da ti pomognem?", "Should I help you? (to a friend)", "should", bite=2, pick=("ti", ["ti", "te"]), mean=["Yes, I'm helping you. (to a friend)"], alt=["Da ti pomažem?"], wrong=["te", "pomogneš"], sense=SHOULD),
    # Two sentences in one
    J("Što da kuham, juhu ili ribu?", "What should I cook, soup or fish?", "should", pick=("kuham", ["kuham", "kuhati", "kuha"]), alt=["Što da kuham, ribu ili juhu?", "Što da skuham, juhu ili ribu?"], mean=["What am I cooking, soup or fish?"], sense=SHOULD),
    J("Da čekamo ili da idemo doma?", "Should we wait or go home?", "should", bite=2, pick=("idemo", ["idemo", "ići", "idem"]), alt=["Da čekamo ili idemo doma?", "Da čekamo ili da idemo kući?", "Da idemo doma ili da čekamo?"], mean=["Are we waiting, or are we at home?"], sense=SHOULD,
      form="Both halves are about us, so both verbs end in **-mo**: da čekamo, da **idemo**."),
    J("Čega se bojiš, psa ili mačke?", "What are you afraid of, the dog or the cat? (to a friend)", "of-what", pick=("Čega", ["Čega", "Što", "Kome"]), alt=["Čega se bojiš, mačke ili psa?", "Čega se ti bojiš, psa ili mačke?"], mean=["Who is afraid of you, the dog or the cat? (to a friend)"]),
], Story("Tko je jeo ribu?", "Who's been eating the fish?",
    L("baka", "Tko je jeo moju ribu?", "Who's been eating my fish?"),
    L("ivan", "Koga pitaš, baka?", "Who are you asking, Grandma?",
      ask=("What does Ivan ask?", ["whom Grandma means", "who the fish is for"], "whom Grandma means", "**Koga** pitaš: whom are you asking?")),
    L("baka", "Tko je bio u kuhinji?", "Who was in the kitchen?"),
    L("ivana", "Što se to događa vani?", "What's happening outside there?", sense=NOW),
    L("ivan", "Mačka! Čija je ta mačka?", "A cat! Whose cat is that?",
      ask=("Who might have been at the fish?", ["a cat", "Ivan"], "a cat", "There's a cat outside.")),
    L("baka", "Mačka? A čega se Fleka boji?", "A cat? And what is Fleka afraid of?"),
    L("ana", "Da ju pitamo?", "Should we ask her?", sense=SHOULD),
    L(None, "Fleka ne zna što se događa.", "Fleka doesn't know what's happening."),
))

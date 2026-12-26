"""EC 4: saying no, how often and how sure."""
from fleka import (BITE, L, P, Q, S, Story, T, X, chapter, decoys, means, phrases, verbs)

verbs("nemati")
means("""
ne: not
nemati: to not have (ne + imati)
nikad: never
skoro: almost
više: more
uopće: at all
uvijek: always
često: often
ponekad: sometimes
rijetko: rarely
obično: usually
možda: maybe
vjerojatno: probably
sigurno: surely
opet: again
stalno: all the time
""")
phrases("""
još ne: not yet
više ne: not anymore
uopće ne: not at all
svaki dan: every day
prvi put: for the first time
""")
decoys("""
nemam > imam
nema > ima
uvijek: nikad
često: rijetko
ponekad > često
obično > rijetko
možda: sigurno
vjerojatno > sigurno
opet > još
stalno > rijetko
""")

CH = chapter(4, [
    P("ne", "Not: ne", "ne goes right before the verb, and nothing else changes: Ne pijem kavu.",
      T("To say *not*, put **ne** right before the verb. Nothing else changes, and you don't need a *do* as in English:",
        table=[["Pijem kavu.", "I'm drinking coffee."], ["**Ne** pijem kavu.", "I'm not drinking coffee."]],
        de="nicht often comes late: Ana sieht **nicht** fern. **ne** always sits right before the verb.",
        q=Q("Ana ___ televiziju.", ["ne gleda", "gleda ne"], "ne gleda", "ne goes right before the verb, and nothing else changes.",
            en="Ana isn't watching TV.")),
      goal="Say what you don't do"),
    P("nemam", "I don't have: nemam", "ne + imam melts into nemam, ne + ima into nema.",
      T("With **imati**, the ne melts into the verb. Instead of *ne imam* you say **nemam**, and instead of *ne ima* you say **nema**:",
        table=[["Imam čašu.", "I have a glass."], ["**Nemam** čašu.", "I don't have a glass."], ["Ivan **nema** čašu.", "Ivan doesn't have a glass."]],
        de="**kein** has no Croatian twin: Ich habe kein Glas is simply Nemam čašu.",
        q=Q("*Ana doesn't have a book.*", ["Ana nema knjigu.", "Ana ne ima knjigu."], "Ana nema knjigu.",
            "ne + ima becomes one word: nema. *ne imam* doesn't exist.")),
      goal="Say what's missing"),
    P("nikad", "Never needs two negatives", "After nikad (never), the verb still needs ne: Nikad ne pijem kavu.",
      T("**nikad** is *never*. The verb after it still needs its **ne**, so the sentence has two negatives. In Croatian, they don't cancel each other out:", table=[["Nikad **ne** pijem kavu.", "I never drink coffee."], ["Ana nikad **ne** kuha.", "Ana never cooks."]],
        de="German uses one negative: Ich trinke **nie** Kaffee. French does it like Croatian: je **ne** bois **jamais**.",
        q=Q("*Ivan never sleeps.*", ["Ivan nikad ne spava.", "Ivan nikad spava."], "Ivan nikad ne spava.",
            "nikad alone isn't enough. The verb keeps its ne.")),
      goal="Say \"never\""),
    P("jos-vise", "Not yet, not anymore", "još ne is not yet, više ne is not anymore, uopće ne is not at all.",
      T("**još ne** is *not yet*: it may still happen. **više ne** is *not anymore*: it used to happen, and now it's over. Both stand right before the verb:",
        table=[["Goran **još ne** spava.", "Goran isn't sleeping yet."], ["Goran **više ne** spava.", "Goran isn't sleeping anymore."]],
        de="**noch nicht** and **nicht mehr**.",
        q=Q("Ana used to drink coffee. Now: Ana ___ pije kavu.", ["više ne", "još ne"], "više ne", "not anymore is više ne.",
            en="Ana doesn't drink coffee anymore.")),
      BITE,
      T("And if it's *not at all*, it's **uopće ne**:", examples=["Goran uopće ne spava."],
        de="**überhaupt nicht**.",
        q=Q("*I don't drink coffee at all.*", ["Uopće ne pijem kavu.", "Više ne pijem kavu."], "Uopće ne pijem kavu.",
            "at all is uopće. Više ne would mean you used to.")),
      goal="Say \"not yet\""),
    P("adverbs", "How often", "uvijek, često, ponekad, rijetko and obično usually go right before the verb.",
      T("Words for *how often* go right before the verb:",
        table=[["**uvijek**", "always"], ["**često**", "often"]], examples=["Ana često kuha."],
        q=Q("*Mom always reads.*", ["Mama uvijek čita.", "Mama često čita."], "Mama uvijek čita.", "always is uvijek, often is često. Both stand right before the verb.")),
      BITE,
      T("And less often:", table=[["**ponekad**", "sometimes"], ["**rijetko**", "rarely"]],
        q=Q("From often to seldom: which order is right?", ["uvijek, često, ponekad, rijetko", "često, rijetko, uvijek, ponekad"],
            "uvijek, često, ponekad, rijetko", "always, often, sometimes, rarely. And then nikad, with its extra ne.")),
      goal="Say how often"),
    P("maybe", "Maybe, probably, again", "možda, vjerojatno, sigurno and opet go right before the verb too. svaki dan often comes last.",
      T("Words for *how sure* you are take the same place, right before the verb:",
        table=[["**sigurno**", "surely"], ["**vjerojatno**", "probably"], ["**možda**", "maybe"]], examples=["Goran možda spava."],
        q=Q("You don't know if Ana is asleep. Ana ___ spava.", ["možda", "sigurno"], "možda", "maybe is možda: Ana might be sleeping.")),
      BITE,
      T("Two more that say *when*:",
        table=[["Ana **opet** spava.", "Ana is sleeping again."], ["Ana kuha **svaki dan**.", "Ana cooks every day."]],
        q=Q("*Dad is reading again.*", ["Tata opet čita.", "Tata svaki dan čita."], "Tata opet čita.", "again is opet, every day is svaki dan.")),
      goal="Say \"maybe\""),
], {
    "title": "Saying no",
    "paragraphs": [
        "ne goes right before the verb. Nothing else changes: Ana ne gleda televiziju.",
        "imati is special: ne + imam melts into nemam, ne + ima into nema.",
        "nikad (never) keeps the ne: Nikad ne pijem kavu. još ne is not yet, više ne not anymore, uopće ne not at all.",
        "Words for how often and how sure usually go right before the verb: Ana često kuha.",
    ],
    "table": {"head": ["English", "Croatian"], "rows": [
        ["isn't watching", "ne gleda"], ["I don't have", "nemam"], ["never", "nikad ne"], ["not yet", "još ne"],
        ["not anymore", "više ne"], ["not at all", "uopće ne"]]},
    "examples": ["Ana ne gleda televiziju.", "Nemam čašu.", "Nikad ne pijem kavu.", "Više ne pijem kavu."],
}, [
    # Not
    S("Ana ne gleda televiziju.", "Ana isn't watching TV.", "ne", wrong=["nema"], mean=["Ana is watching TV."]),
    S("Ne pijem kavu.", "I'm not drinking coffee.", "ne", wrong=["kava", "pije"], mean=["I'm drinking coffee."], alt=["Ja ne pijem kavu."]),
    S("Ne trebam kavu.", "I don't need coffee.", "ne", wrong=["treba", "vodu"], alt=["Ja ne trebam kavu."], mean=["I need coffee."]),
    S("Goran ne pije vodu.", "Goran isn't drinking water.", "ne", wrong=["voda"], mean=["Goran is drinking water."]),
    S("Ne spavam.", "I'm not sleeping.", "ne", alt=["Ja ne spavam."], mean=["I'm sleeping."], wrong=["spava", "Već"]),
    S("Tata ne kuha.", "Dad isn't cooking.", "ne", wrong=["kuham", "Mama"], mean=["Dad is cooking."]),
    S("Ne čekam Anu.", "I'm not waiting for Ana.", "ne", wrong=["Ana", "traži"], mean=["I'm waiting for Ana."], alt=["Ja ne čekam Anu."]),
    # I don't have
    S("Nemam čašu.", "I don't have a glass.", "nemam", pick=("Nemam", ["Nemam", "Ne imam"]), alt=["Ja nemam čašu."],
      mean=["I have a glass."], wrong=["Imam", "čaša"]),
    S("Ivan nema šalicu.", "Ivan doesn't have a mug.", "nemam", pick=("nema", ["nema", "ne ima"]), wrong=["šalica", "ima"],
      mean=["Ivan has a mug."]),
    S("Nemam knjigu.", "I don't have a book.", "nemam", chip=("Nema", "m", ["m", "š", "ti"]), alt=["Ja nemam knjigu."], mean=["I have a book."],
      wrong=["knjiga", "Nema"]),
    S("Ana nema sestru.", "Ana doesn't have a sister.", "nemam", pick=("nema", ["nema", "nemam"]), mean=["Ana has a sister."], wrong=["ima", "sestra"]),
    # Never
    S("Nikad ne pijem kavu.", "I never drink coffee.", "nikad ne", wrong=["uvijek", "pije"], alt=["Ja nikad ne pijem kavu."],
      mean=["I always drink coffee."]),
    S("Marko nikad ne pleše.", "Marko never dances.", "nikad ne", wrong=["uvijek"], mean=["Marko always dances."],
      ask=[("What does Marko do?", ["He doesn't dance, ever.", "He's not dancing right now."], "He doesn't dance, ever.", "nikad ne is never.")]),
    S("Ana nikad ne gleda televiziju.", "Ana never watches TV.", "nikad ne", wrong=["uvijek"], mean=["Ana always watches TV."]),
    S("Tata nikad ne kuha.", "Dad never cooks.", "nikad ne", wrong=["uvijek"], mean=["Dad always cooks."]),
    S("Skoro nikad ne pijem kavu.", "I almost never drink coffee.", "nikad ne", wrong=["uvijek"], mean=["I sometimes drink coffee."]),
    # Not yet, not anymore
    S("Goran još ne spava.", "Goran isn't sleeping yet.", "jos-vise ne", pick=("još", ["još", "više", "već"]),
      mean=["Goran isn't sleeping anymore."]),
    S("Goran više ne spava.", "Goran isn't sleeping anymore.", "jos-vise ne", pick=("više", ["više", "još", "već"]),
      mean=["Goran isn't sleeping yet."]),
    S("Više ne pijem kavu.", "I don't drink coffee anymore.", "jos-vise ne", pick=("Više", ["Više", "Još"]),
      alt=["Ja više ne pijem kavu."], mean=["I don't drink coffee yet."]),
    S("Još ne jedem.", "I'm not eating yet.", "jos-vise ne", pick=("Još", ["Još", "Više"]), alt=["Ja još ne jedem."], mean=["I'm not eating anymore."],
      wrong=["Više", "jede"]),
    S("Goran uopće ne spava.", "Goran isn't sleeping at all.", "jos-vise ne", bite=2, pick=("uopće", ["uopće", "više", "još"]),
      mean=["Goran isn't sleeping yet."]),
    S("Uopće ne pijem kavu.", "I don't drink coffee at all.", "jos-vise ne", bite=2, pick=("Uopće", ["Uopće", "Više"]),
      mean=["I don't drink coffee anymore."], alt=["Ja uopće ne pijem kavu."]),
    # How often
    S("Ana često kuha juhu.", "Ana often cooks soup.", "adverbs", pick=("često", ["često", "nikad"]), mean=["Ana always cooks soup."]),
    S("Ana često kuha.", "Ana often cooks.", "adverbs", wrong=["uvijek", "kuham"], mean=["Ana always cooks."]),
    S("Ivana uvijek sluša mamu.", "Ivana always listens to Mom.", "adverbs", pick=("uvijek", ["uvijek", "nikad"]), mean=["Ivana often listens to Mom."]),
    S("Uvijek pijem vodu.", "I always drink water.", "adverbs", pick=("Uvijek", ["Uvijek", "Često"]), alt=["Ja uvijek pijem vodu."],
      mean=["I often drink water."]),
    S("Ana rijetko gleda televiziju.", "Ana rarely watches TV.", "adverbs", bite=2, pick=("rijetko", ["rijetko", "često", "uvijek"]),
      mean=["Ana sometimes watches TV."]),
    S("Ponekad pijem kavu.", "I sometimes drink coffee.", "adverbs", bite=2, pick=("Ponekad", ["Ponekad", "Uvijek", "Rijetko"]),
      alt=["Ja ponekad pijem kavu."], mean=["I rarely drink coffee."]),
    S("Tata ponekad kuha.", "Dad sometimes cooks.", "adverbs", bite=2, wrong=["rijetko", "kuham"], mean=["Dad often cooks."]),
    # How sure, and again
    S("Goran možda spava.", "Goran might be sleeping.", "maybe", pick=("možda", ["možda", "sigurno", "nikad"]),
      mean=["Goran is probably sleeping."]),
    S("Ivan sigurno pije kavu.", "Ivan is surely drinking coffee.", "maybe", pick=("sigurno", ["sigurno", "možda"]),
      mean=["Ivan might be drinking coffee."]),
    S("Ana vjerojatno spava.", "Ana is probably sleeping.", "maybe", pick=("vjerojatno", ["vjerojatno", "sigurno", "možda"]),
      mean=["Ana is surely sleeping."]),
    S("Ana opet spava.", "Ana is sleeping again.", "maybe", bite=2, alt=["Ana ponovo spava.", "Ana ponovno spava."],
      pick=("opet", ["opet", "još"]), mean=["Ana is still sleeping."]),
    S("Ivan pije kavu svaki dan.", "Ivan drinks coffee every day.", "maybe", bite=2, alt=["Ivan svaki dan pije kavu."], wrong=["često"],
      mean=["Ivan always drinks coffee."]),
    S("Ana kuha svaki dan.", "Ana cooks every day.", "maybe", bite=2, alt=["Ana svaki dan kuha."], wrong=["uvijek"], mean=["Ana is cooking again."]),
    # Practice
    X("Obično čitam knjigu.", "I usually read a book.", "adverbs", alt=["Ja obično čitam knjigu."], mean=["I rarely read a book."]),
    X("Ivan stalno jede.", "Ivan is eating all the time.", "adverbs", mean=["Ivan rarely eats."]),
    X("Goran prvi put čita knjigu.", "Goran is reading a book for the first time.", "maybe", wrong=["opet"], mean=["Goran is reading a book again."]),
    X("Još ne plivam.", "I'm not swimming yet.", "jos-vise ne", wrong=["Više", "pliva"], mean=["I'm not swimming anymore."], alt=["Ja još ne plivam."]),
    X("Goran više ne plače.", "Goran isn't crying anymore.", "jos-vise ne", pick=("više", ["više", "još"]), mean=["Goran isn't crying yet."]),
    X("Mama nikad ne gleda televiziju.", "Mom never watches TV.", "nikad ne", wrong=["uvijek"], mean=["Mom always watches TV."]),
    X("Baka uvijek kuha.", "Grandma always cooks.", "adverbs", pick=("uvijek", ["uvijek", "nikad", "rijetko"]), mean=["Grandma often cooks."],
      wrong=["rijetko", "kuham"]),
    X("Sestra često pjeva.", "My sister often sings.", "adverbs", pick=("često", ["često", "rijetko"]), mean=["My sister rarely sings."],
      wrong=["rijetko", "pjevam"], alt=["Moja sestra često pjeva."]),
    X("Možda trebam vodu.", "Maybe I need water.", "maybe", pick=("Možda", ["Možda", "Sigurno"]), mean=["I probably need water."]),
    X("Tata opet čeka sestru.", "Dad is waiting for my sister again.", "maybe", bite=2, pick=("opet", ["opet", "još"]),
      mean=["Dad is still waiting for my sister."]),
    X("Nemam šalicu, trebam čašu.", "I don't have a cup, I need a glass.", "nemam", wrong=["imam"], mean=["I have a cup, I need a glass."]),
    X("Ne slušam mamu.", "I'm not listening to Mom.", "ne", wrong=["mama", "sluša"], mean=["I'm listening to Mom."], alt=["Ja ne slušam mamu."]),
], Story("Fleka ne spava", "Fleka isn't sleeping",
    L(None, "Ivan spava. Fleka ne spava.", "Ivan is sleeping. Fleka isn't."),
    L(None, "Fleka nema vodu.", "Fleka doesn't have any water.",
      ask=("What does Fleka need?", ["water", "sleep", "Ivan's book"], "water", "Fleka nema vodu: he has no water.")),
    L(None, "Fleka traži čašu.", "Fleka is looking for the glass."),
    L("ivan", "Ne, Fleka! Još spavam.", "No, Fleka! I'm still sleeping."),
    L(None, "Fleka pjeva.", "Fleka is singing.",
      ask=("Does Ivan go on sleeping?", ["Probably not.", "Surely."], "Probably not.", "A dog is singing next to him.")),
    L("ivan", "Više ne spavam.", "I'm not sleeping anymore."),
    L("ivan", "Fleka pjeva svaki dan.", "Fleka sings every day.",
      ask=("How often does this happen?", ["every day", "rarely", "for the first time"], "every day", "svaki dan: every day.")),
))

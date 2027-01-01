"""EC 24: the past: Ana je spavala, Ivan je spavao; nisam, čekao sam ga, bilo je hladno."""
from fleka import (J, LEX, BITE, L, P, Q, S, Story, T, X, chapter, decoys, form_means, forms, means, phrases, senses, show, verbs_get_past)

verbs_get_past()
LEX["biti"] = [f for f in LEX.get("biti", []) if not f[1].startswith("past")] + [
    ["bio", "past, he"], ["bila", "past, she"], ["bilo", "past, it"], ["bili", "past, men or mixed"], ["bile", "past, women"]]
means("""
jučer: yesterday
sinoć: last night
""")
phrases("""
cijeli dan: all day
""")
forms("""
su bio bila bilo bili bile: biti
nisu: nisam
""")
form_means("""
su: they are
nisu: they're not
bio: was (he)
bila: was (she)
bilo: was (it)
bili: were
bile: were (women)
""")
senses("""
sam³ > past³: part of the past
si³ > past³: part of the past
je³ > past³: part of the past
smo³ > past³: part of the past
ste³ > past³: part of the past
su³ > past³: part of the past
nisam³ > notpast³: not, in the past
nisi³ > notpast³: not, in the past
nije³ > notpast³: not, in the past
nismo³ > notpast³: not, in the past
niste³ > notpast³: not, in the past
nisu³ > notpast³: not, in the past
""")
decoys("""
jučer: sutra
sinoć: večeras
bio: bila
bilo > bila
""")

CH = chapter(24, [
    P("she-he", "Ana slept: the past", "The past has two parts: je, and the verb without -ti plus -la for her or -o for him: Ana je spavala. Ivan je spavao.",
      T("The past has **two parts**. The first is a helper, **je**. The second is the verb without its -ti, plus an ending. For a woman, that's **-la**.",
        "This one past covers *slept*, *was sleeping* and *has slept*. (Some verbs have a twin for *finished*: čitao, was reading; pročitao, read to the end. Easy Croatian comes to that in EC 37.)",
        table=[["Ana spava.", "Ana is sleeping."], ["Ana **je** spava**la**.", "Ana slept."], ["Ana **je** pjeva**la**.", "Ana was singing."]],
        de="It's built like **Ana hat geschlafen**: a small helper, and a special form of the verb.",
        q=Q("What did kuhati turn into? Baka je ___ juhu.", ["kuhala", "kuha"], "kuhala", "Take off -ti, add -la: kuha-ti, kuha**la**. je is the helper.", en="Grandma cooked some soup.")),
      BITE,
      T("The verb copies the person, like an adjective. For a man, the ending is **-o**:",
        table=[["Ana je čita**la**.", "Ana was reading."], ["Ivan je čita**o**.", "Ivan was reading."]],
        q=Q("Luka je ___ vlak.", ["čekao", "čekala"], "čekao", "Luka is a man, even with his -a: čeka**o**.", en="Luka was waiting for the train.")),
      T("The helper **je** goes second, as always. The other part can stand further back: **Jučer je** Ana radila. Ana worked yesterday.",
        q=Q("*Radila je.* Who worked?", ["a woman", "a man"], "a woman", "-la gives her away. You don't need ona.")),
      goal="Talk about yesterday"),
    P("i-did", "I slept, we danced", "The helper is sam, si, smo, ste, su. The verb shows who it was: Spavao sam (a man), Spavala sam (a woman), Plesali smo.",
      T("For *I* and *you*, the helper changes. You know the forms from *to be*: **sam, si, smo, ste**. The verb still copies the person. A man says **-o** about himself, a woman **-la**:",
        table=[["Spava**o** sam.", "I slept.", "a man"], ["Spava**la** sam.", "I slept.", "a woman"]],
        q=Q("You ask Ana: Što si ___ jučer?", ["radila", "radio"], "radila", "You're talking to a woman: radi**la**. To Ivan, you'd say radio.", en="What did you do yesterday?")),
      BITE,
      T("For several people, the verb ends in **-li**. If they're all women, it's **-le**. You know that choice from Gladn**i** smo and Gladn**e** smo:",
        table=[["Plesa**li** smo.", "We danced.", "men, or mixed"], ["Plesa**le** smo.", "We danced.", "only women"]],
        q=Q("To your professor, politely: Što ste ___?", ["radili", "radio"], "radili", "Polite ste always takes -li, even for one person.", en="What did you do?")),
      T("The helper for *they* is **su**: Ana i Ivan **su** plesali. Ana and Ivan danced.",
        q=Q("Goran i Luka ___ čekali.", ["su", "je"], "su", "Two people: su.", en="Goran and Luka were waiting.")),
      goal="Say what you did"),
    P("irregular", "Was, ate, went", "A few verbs surprise you: jesti – jeo, jela; vidjeti – vidio, vidjela; ići – išao, išla. biti is regular: bio, bila.",
      T("Most verbs just swap -ti for the ending, and so does **biti**. Verbs in **-jeti** are different for a man, where they end in **-io**. And **jesti** loses its -s-:",
        table=[["biti", "bio, bila", "was"], ["vidjeti", "vid**io**, vidje**la**", "saw"], ["živjeti", "živ**io**, živje**la**", "lived"], ["jesti", "**jeo, jela**", "ate"]],
        q=Q("A man says he was tired: ___ sam umoran.", ["Bio", "Bila"], "Bio", "bio for a man, and umoran fits too. Ana would say: Bila sam umorna.")),
      BITE,
      T("Verbs in **-ći** have no -ti to take off, so learn their past as a pair. For a man, there's an extra **-a-** before the -o:",
        table=[["ići", "iš**ao**, išla", "went"], ["peći", "pek**ao**, pekla", "baked"]],
        q=Q("*Ana went to the beach.* Ana je ___ na plažu.", ["išla", "ićila"], "išla", "Learn it as a pair: išao, išla.")),
      goal="Tell about your trip"),
    P("not", "I didn't sleep", "For not, the helper turns into nisam, nisi, nije: Nisam spavao. Ana nije radila.",
      T("For *not*, only the helper changes: sam becomes **nisam**, je becomes **nije**. The verb stays as it is:",
        table=[["Spavao **sam**.", "**Nisam** spavao."], ["Ana **je** radila.", "Ana **nije** radila."], ["Čekali **smo**.", "**Nismo** čekali."]],
        q=Q("*Ivan wasn't at home.*", ["Ivan nije bio doma.", "Ivan je ne bio doma."], "Ivan nije bio doma.", "ne never stands alone here: ne + je = nije.")),
      T("**nikad** still needs a *not* after it. In the past, that's the helper: Nikad **nisam** bio u Zagrebu.",
        q=Q("A woman has never been to Split: Nikad nisam ___ u Splitu.", ["bila", "bio"], "bila", "A woman: bila.", en="I've never been to Split.")),
      goal="Say what you didn't do"),
    P("order", "She was waiting for me: word order", "sam, si, smo, ste, su come before other little words, je after them: Čekao sam te. Čekala me je. After se, je disappears.",
      T("The helper goes second, and so do te, im and the other little words. When they meet, **sam, si, smo, ste** and **su** go first:",
        table=[["Čekao **sam te**.", "I was waiting for you."], ["Pisali **smo im**.", "We wrote to them."]],
        q=Q("*I saw them.* (a man) Vidio ___.", ["sam ih", "ih sam"], "sam ih", "Helper first: sam, then ih.")),
      BITE,
      T("**je** does the opposite and goes **last**, after me, te, ga or joj. You've seen that in Hladno **mi je**:",
        table=[["Ana **me je** čekala.", "Ana was waiting for me."], ["Ivan **joj je** pisao.", "Ivan wrote to her."]],
        q=Q("*Ana saw him.* Ana ___ vidjela.", ["ga je", "je ga"], "ga je", "je goes last: ga je.")),
      T("After **se**, the helper je drops out: Goran **se** brijao. Goran was shaving. That only happens to je. With sam it stays: Brijao **sam se**.",
        q=Q("*Ana was afraid of the dog.*", ["Ana se bojala psa.", "Ana je se bojala psa."], "Ana se bojala psa.", "se + je is just se.")),
      goal="Say who waited"),
    P("it-was", "It was cold, there was no coffee", "Without a subject, the verb ends in -o: Bilo je hladno. There was no is nije bilo: Nije bilo kave.",
      T("**Hladno je** has no subject, so there's nobody to copy. The past then takes the neuter ending, **bilo**:",
        table=[["Hladno je.", "**Bilo** je hladno."], ["Hladno mi je.", "**Bilo** mi je hladno."], ["Dosadno nam je.", "**Bilo** nam je dosadno."]],
        q=Q("Ana says that she was cold.", ["Bilo mi je hladno.", "Bila sam hladna."], "Bilo mi je hladno.", "*It* was cold to her. So bilo, even though Ana is a woman.")),
      T("If there's a noun as the subject, the verb copies that noun. *kiša* is feminine: **Kiša je padala.** It was raining.",
        q=Q("*snijeg* is masculine. Snijeg je ___.", ["padao", "padalo"], "padao", "snijeg is a he: pada**o**.", en="It was snowing.")),
      BITE,
      T("The past of **nema** is **nije bilo**. It never changes, and what was missing stands in the genitive, as before:",
        table=[["Nema kave.", "**Nije bilo** kave.", "There was no coffee."], ["Nema ih.", "**Nije ih bilo.**", "They weren't here."]],
        q=Q("*There was no snow.* Nije bilo ___.", ["snijega", "snijeg"], "snijega", "Nothing *of* it: snijeg**a**, as after nema.")),
      goal="Describe how it was"),
], {
    "title": "The past",
    "paragraphs": [
        "Two parts: a helper (sam, si, je, smo, ste, su) and the verb without -ti, plus an ending.",
        "The ending goes with the person: -o for a man, -la for a woman, -lo for it, -li for several, -le for several women.",
        "If you're a man, you always say -o about yourself; if you're a woman, -la.",
        "The helper goes second. Other little words follow it: Čekao sam te. Only je goes last: Čekala me je.",
        "These verbs say what somebody was doing, or did for a while. For what got finished, Croatian has a second set: Ana je čitala, she was reading, but Ana je pročitala knjigu, she read the book to the end. You'll hear them long before you learn them in chapter 37.",
    ],
    "table": {"head": ["", "a man", "a woman", "several"], "rows": [
        ["raditi", "radio", "radila", "radili"], ["biti", "bio", "bila", "bili"], ["ići", "išao", "išla", "išli"], ["jesti", "jeo", "jela", "jeli"],
        ["vidjeti", "vidio", "vidjela", "vidjeli"], ["peći", "pekao", "pekla", "pekli"]]},
    "examples": ["Ana je spavala.", "Jučer sam radio.", "Nisam spavao.", "Bilo je hladno."],
}, [
    S("Ana je spavala.", "Ana was sleeping.", "she-he", pick=("spavala", ["spavala", "spavao", "spava"]), mean=["Ana is sleeping."]),
    S("Baka je kuhala juhu.", "Grandma was cooking soup.", "she-he", pick=("kuhala", ["kuhala", "kuhao", "kuha"]), mean=["Grandma is cooking soup."]),
    S("Ana je jučer radila.", "Ana worked yesterday.", "she-he", pick=("radila", ["radila", "radio", "radi"]), alt=["Ana je radila jučer."], mean=["Ana is working today."]),
    S("Ivana je cijeli dan plesala.", "Ivana danced all day.", "she-he", pick=("plesala", ["plesala", "plesao", "pleše"]), alt=["Ivana je plesala cijeli dan."], mean=["Ivana dances every day."]),
    S("Mama je pjevala.", "Mom was singing.", "she-he", pick=("je", ["je", "se", "ju"]), mean=["Mom is singing."]),
    S("Ivan je spavao.", "Ivan was sleeping.", "she-he", bite=2, pick=("spavao", ["spavao", "spavala", "spava"]), mean=["Ivan is sleeping."]),
    S("Goran je jučer radio.", "Goran worked yesterday.", "she-he", bite=2, pick=("radio", ["radio", "radila", "radi"]), alt=["Goran je radio jučer."], mean=["Goran is working tomorrow."]),
    S("Luka je čekao Anu.", "Luka was waiting for Ana.", "she-he", bite=2, pick=("čekao", ["čekao", "čekala", "čeka"]), mean=["Ana was waiting for Luka."]),
    S("Tata je sinoć kuhao.", "Dad cooked last night.", "she-he", bite=2, pick=("kuhao", ["kuhao", "kuhala", "kuha"]), alt=["Tata je kuhao sinoć."], mean=["Dad is cooking tonight."]),
    S("Fleka je spavao na stolu.", "Fleka was sleeping on the table.", "she-he", bite=2, pick=("spavao", ["spavao", "spavala", "spava"]), mean=["Fleka is sleeping on the table."]),
    # I, you, we, they
    S("Jučer sam radio.", "I worked yesterday. (a man speaking)", "i-did", pick=("radio", ["radio", "radila", "radim"]), alt=["Radio sam jučer.", "Jučer sam ja radio."], mean=["I'm working today. (a man speaking)"]),
    S("Spavala sam cijeli dan.", "I slept all day. (a woman speaking)", "i-did", pick=("Spavala", ["Spavala", "Spavao", "Spavam"]), alt=["Cijeli dan sam spavala."], mean=["I sleep all day. (a woman speaking)"]),
    S("Što si jučer radila?", "What did you do yesterday? (to a woman)", "i-did", pick=("radila", ["radila", "radio", "radiš"]), alt=["Što si radila jučer?"], mean=["What are you doing tomorrow? (to a woman)"]),
    S("Sinoć sam čitao.", "I was reading last night. (a man speaking)", "i-did", pick=("sam", ["sam", "je", "si"]), alt=["Čitao sam sinoć."], mean=["He was reading last night."]),
    S("Gdje si spavao?", "Where did you sleep? (to a man)", "i-did", pick=("spavao", ["spavao", "spavala", "spavaš"]), mean=["Where do you sleep? (to a man)"]),
    S("Plesali smo.", "We danced. (men and women)", "i-did", bite=2, pick=("Plesali", ["Plesali", "Plesale", "Plešemo"]), mean=["We're dancing."], wrong=["Plesale", "su"]),
    S("Plesale smo.", "We danced. (only women)", "i-did", bite=2, pick=("Plesale", ["Plesale", "Plesali", "Plešemo"]), mean=["We're dancing."], wrong=["Plesali", "su"]),
    S("Čekali smo vlak.", "We were waiting for the train. (men and women)", "i-did", bite=2, pick=("smo", ["smo", "sam", "su"]), mean=["They were waiting for the train."]),
    S("Što ste jučer radili?", "What did you do yesterday? (polite)", "i-did", bite=2, pick=("radili", ["radili", "radio", "radila"]), alt=["Što ste radili jučer?"], mean=["What are you doing tomorrow? (polite)"]),
    S("Ana i Ivan su plesali.", "Ana and Ivan were dancing.", "i-did", bite=2, pick=("su", ["su", "je", "smo"]), mean=["Ana and Ivan are dancing."]),
    # Irregular
    S("Ana je bila u Splitu.", "Ana was in Split.", "irregular", pick=("bila", ["bila", "bio", "bilo"]), mean=["Ana is in Split."]),
    S("Bio sam umoran.", "I was tired. (a man speaking)", "irregular", pick=("Bio", ["Bio", "Bila", "Bilo"]), mean=["I'm tired. (a man speaking)"]),
    S("Ivan je jeo juhu.", "Ivan was eating soup.", "irregular", pick=("jeo", ["jeo", "jela", "jede"]), mean=["Ivan is eating soup."]),
    S("Baka je živjela na otoku.", "Grandma lived on an island.", "irregular", pick=("živjela", ["živjela", "živio", "živi"]), mean=["Grandma lives on an island."]),
    S("Jučer sam vidio Anu.", "I saw Ana yesterday. (a man speaking)", "irregular", pick=("vidio", ["vidio", "vidjela", "vidim"]), alt=["Vidio sam jučer Anu.", "Vidio sam Anu jučer."], mean=["Ana saw me yesterday."]),
    S("Ana je išla na plažu.", "Ana went to the beach.", "irregular", bite=2, pick=("išla", ["išla", "išao", "ide"]), alt=["Ana je otišla na plažu."], mean=["Ana is going to the beach."]),
    S("Goran je išao na posao.", "Goran went to work.", "irregular", bite=2, pick=("išao", ["išao", "išla", "ide"]), alt=["Goran je otišao na posao."], mean=["Goran came from work."]),
    S("Sinoć smo išli u kino.", "Last night we went to the cinema. (men and women)", "irregular", bite=2, pick=("išli", ["išli", "išao", "idemo"]), alt=["Išli smo sinoć u kino.", "Išli smo u kino sinoć.", "Sinoć smo otišli u kino."], mean=["Tonight we're going to the cinema."]),
    S("Baka je pekla kolač.", "Grandma was baking a cake.", "irregular", bite=2, pick=("pekla", ["pekla", "pekao", "peče"]), mean=["Grandma is baking a cake."]),
    # Not
    S("Nisam spavao.", "I didn't sleep. (a man speaking)", "not", pick=("Nisam", ["Nisam", "Ne", "Nije"]), mean=["He didn't sleep."], wrong=["Ne", "spavala"]),
    S("Ana jučer nije radila.", "Ana didn't work yesterday.", "not", pick=("nije", ["nije", "ne", "je"]), alt=["Ana nije radila jučer."], mean=["Ana doesn't work."]),
    S("Ivan nije bio doma.", "Ivan wasn't at home.", "not", pick=("nije", ["nije", "je", "nisam"]), alt=["Ivana nije bilo doma."], mean=["Ivan isn't at home."]),
    S("Nismo vas vidjeli.", "We didn't see you. (polite)", "not", pick=("Nismo", ["Nismo", "Nisam", "Ne"]), mean=["You didn't see us. (polite)"]),
    S("Nikad nisam bila u Zagrebu.", "I've never been to Zagreb. (a woman speaking)", "not", pick=("bila", ["bila", "bio", "bilo"]), alt=["Ja nikad nisam bila u Zagrebu.", "Nisam nikad bila u Zagrebu."], mean=["I've often been to Zagreb. (a woman speaking)"]),
    # Order
    S("Čekao sam te.", "I was waiting for you. (a man, to a friend)", "order", pick=("te", ["te", "ti", "me"]), mean=["You were waiting for me. (a man, to a friend)"]),
    S("Vidjela sam ih.", "I saw them. (a woman speaking)", "order", pick=("ih", ["ih", "im", "ga"]), mean=["They saw me."]),
    S("Pisali smo joj.", "We wrote to her. (men and women)", "order", pick=("joj", ["joj", "ju", "mu"]), mean=["She wrote to us."]),
    S("Jučer sam ti pisao.", "I wrote to you yesterday. (a man, to a friend)", "order", pick=("ti", ["ti", "te", "mi"]), alt=["Pisao sam ti jučer."], mean=["You wrote to me yesterday. (a man, to a friend)"]),
    S("Ana me je čekala.", "Ana was waiting for me.", "order", bite=2, pick=("čekala", ["čekala", "čekao", "čeka"]), mean=["I was waiting for Ana."]),
    S("Ivan joj je pisao.", "Ivan wrote to her.", "order", bite=2, pick=("joj", ["joj", "ju", "mu"]), mean=["She wrote to Ivan."]),
    S("Ana se bojala psa.", "Ana was afraid of the dog.", "order", bite=2, pick=("se", ["se", "je", "ju"]), mean=["The dog was afraid of Ana."]),
    S("Goran se brijao.", "Goran was shaving.", "order", bite=2, pick=("brijao", ["brijao", "brijala", "brije"]), mean=["Goran is shaving."]),
    # It was
    S("Bilo je hladno.", "It was cold.", "it-was", pick=("Bilo", ["Bilo", "Bila", "Bio"]), alt=["Hladno je bilo."], mean=["It's cold."]),
    S("Bilo mi je hladno.", "I was cold.", "it-was", pick=("mi", ["mi", "me", "sam"]), alt=["Hladno mi je bilo."], mean=["I'm cold."]),
    S("Jučer je bilo vruće.", "It was hot yesterday.", "it-was", pick=("bilo", ["bilo", "bio", "bila"]), alt=["Bilo je vruće jučer."], mean=["It's hot today."]),
    S("Kiša je padala cijeli dan.", "It rained all day.", "it-was", pick=("padala", ["padala", "padalo", "padao"]), alt=["Cijeli dan je padala kiša.", "Padala je kiša cijeli dan."], mean=["It's raining today."]),
    S("Nije bilo kave.", "There was no coffee.", "it-was", bite=2, pick=("kave", ["kave", "kava", "kavu"]), mean=["The coffee wasn't good."], alt=["Kave nije bilo."]),
    S("Jučer nije bilo snijega.", "There was no snow yesterday.", "it-was", bite=2, pick=("snijega", ["snijega", "snijeg", "snijegu"]), alt=["Nije bilo snijega jučer."], mean=["There's no snow today."]),
    S("Nije ga bilo doma.", "He wasn't at home.", "it-was", bite=2, pick=("ga", ["ga", "mu", "ih"]), alt=["On nije bio doma.", "Nije bio doma."], mean=["She wasn't at home."]),
    # Practice
    X("Fleka je sinoć jeo moju večeru.", "Fleka was eating my supper last night.", "irregular", pick=("jeo", ["jeo", "jela"]), alt=["Fleka je jeo moju večeru sinoć."], mean=["Fleka is eating my supper."]),
    X("Baka nam je pekla kolač.", "Grandma was baking us a cake.", "order", bite=2, pick=("nam", ["nam", "nas"]), mean=["We were baking Grandma a cake."]),
    X("Nismo ga razumjeli.", "We didn't understand him. (men and women)", "not", pick=("ga", ["ga", "mu"]), mean=["He didn't understand us."]),
    X("Na poslu mi je bilo dosadno.", "I was bored at work.", "it-was", pick=("bilo", ["bilo", "bio"]), alt=["Bilo mi je dosadno na poslu."], mean=["I'm bored at work."]),
    X("Ana je radila od osam do pet.", "Ana worked from eight till five.", "she-he", pick=("radila", ["radila", "radio"]), mean=["Ana works from eight till five."]),
    X("Trebala mi je tvoja pomoć.", "I needed your help. (to a friend)", "irregular", pick=("Trebala", ["Trebala", "Trebao"]), alt=["Trebao sam tvoju pomoć.", "Trebala sam tvoju pomoć."], mean=["I need your help. (to a friend)"]),
    X("Jučer sam bio kod zubara.", "I was at the dentist's yesterday. (a man speaking)", "irregular", pick=("bio", ["bio", "bila"]), alt=["Bio sam jučer kod zubara.", "Bio sam kod zubara jučer."], mean=["I'm going to the dentist tomorrow. (a man speaking)"]),
    X("Nedostajala si mi.", "I missed you. (to a woman)", "order", pick=("Nedostajala", ["Nedostajala", "Nedostajao"]), mean=["You missed me. (to a woman)"]),
    # Two sentences in one
    J("Nisam radio jer mi je bilo loše.", "I didn't work because I felt sick. (a man speaking)", "it-was not", "Nisam radio.", "Bilo mi je loše.", alt=["Nisam radio jer sam se loše osjećao.", "Nisam radio jer sam se osjećao loše."], pick=("bilo", ["bilo", "bio", "bila"]), mean=["I worked, but I felt sick. (a man speaking)"], sense={"loše": "loše²"}),
    J("Bili smo na plaži, ali nismo plivali.", "We were at the beach, but we didn't swim. (men and women)", "not i-did irregular", "Bili smo na plaži.", "Nismo plivali.", pick=("nismo", ["nismo", "ne", "nisu"]), mean=["We weren't at the beach, but we swam. (men and women)"]),
    J("Čekala sam te, ali nisi bio doma.", "I was waiting for you, but you weren't at home. (a woman, to a man)", "order not irregular", "Čekala sam te.", "Nisi bio doma.", pick=("te", ["te", "ti", "se"]), mean=["You were waiting for me, but I wasn't at home. (a man, to a woman)"],
      form="čekati takes the accusative: **te**. *ti* is *to you*."),
    J("Ivan je spavao jer je bio umoran.", "Ivan was asleep because he was tired.", "irregular she-he", "Ivan je spavao.", "Bio je umoran.", pick=("bio", ["bio", "bila", "bilo"]), mean=["Ivan wasn't asleep, but he was tired."],
      form="Ivan is a man, so **bio**. For Ana, it would be bila."),
], Story("Gdje je bio Fleka?", "Where was Fleka?",
    L("ana", "Sinoć Fleka nije bio doma.", "Fleka wasn't at home last night."),
    L("ivan", "Čekali smo ga do ponoći!", "We waited for him until midnight!",
      ask=("Who was waiting?", ["Ivan and Ana", "only Ivan"], "Ivan and Ana", "čeka**li smo**: we.")),
    L("baka", "Fleka je spavao u mojoj kuhinji.", "Fleka was sleeping in my kitchen."),
    L("ana", "Što je radio?", "What was he doing?"),
    L("baka", "Prije ponoći je jeo ribu. Poslije je spavao.", "Before midnight he was eating fish. Afterwards he slept.",
      ask=("What did he do first?", ["He ate.", "He slept."], "He ate.", "**Prije** ponoći: before midnight he was eating.")),
    L("ivan", "Bilo nam je hladno, a on je jeo ribu!", "We were cold, and he was eating fish!",
      ask=("Who was cold?", ["Ivan and Ana", "Fleka"], "Ivan and Ana", "Bilo **nam** je hladno: *to us*.")),
    L(None, "Fleka se nije bojao.", "Fleka wasn't afraid."),
))

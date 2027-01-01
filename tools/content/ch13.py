"""EC 13: me, te, nas, vas, ga, ju; the whole of biti; hungry men and hungry women."""
from fleka import (J, LEX, BITE, L, M, P, Q, S, Story, T, X, chapter, decoys, form_means, forms, means, noun_a, noun_alive, phrases, show)

for lemma, a, g, dl in [
    ("studentica", "studenticu", "studentice", "studentici"), ("profesorica", "profesoricu", "profesorice", "profesorici"),
]:
    noun_a(lemma, a, g, dl)
for lemma, ag, dl in [("student", "studenta", "studentu"), ("glumac", "glumca", "glumcu"), ("profesor", "profesora", "profesoru")]:
    noun_alive(lemma, ag, dl)
LEX["ja"] = [["ja", "N"], ["me", "A"]]
LEX["ti"] = [["ti", "N"], ["te", "A"]]
LEX["mi"] = [["mi", "N"], ["nas", "A"]]
LEX["vi"] = [["vi", "N"], ["vas", "A"]]
LEX["on"] = [["on", "N"], ["ga", "A"]]
LEX["ona"] = [["ona", "N"], ["ju", "A"]]
LEX["nisam"] = [["nisam", "pres-1"], ["nisi", "pres-2"], ["nije", "pres-3"], ["nismo", "pres-1pl"], ["niste", "pres-2pl"]]
means("""
jer: because
me: me
te: you (a friend)
nas: us
vas: you (polite, several)
ga: him; it (masculine or neuter)
ju: her; it (feminine)
mi: we
vi: you (polite, several)
nisam: am not (ni + sam)
student: student
studentica: student (a woman)
profesor: teacher
profesorica: teacher (a woman)
glumac: actor
""")
phrases("""
još nisam > još ne
više nisam > više ne
uopće nisam > uopće ne
""")
forms("""
sam si smo ste: biti
me: me
te: te
nas: nas
vas: vas
ga: ga
ju: ju
mi: mi
vi: vi
nisi nismo niste: nisam
""")
form_means("""
sam: I am
smo: we are
nisam: I'm not
nisi: you're not
nismo: we're not
niste: you're not (polite)
""")
show("""
glumac: glumac (glumca)
""")
decoys("""
me: te
nas: vas
ga: ju
sam: si
smo: ste
nisam: nisi
nismo: niste
student: studentica
profesorica: studentica
glumac > student
gladan: umoran
gladna: umorna
gladni: umorni
umorne > gladne
""")

CH = chapter(13, [
    P("me-te", "Me, you, us", "me, te, nas, vas are the accusative of ja, ti, mi, vi. They go second: Ana me čeka. ne and its verb count as one word: Ne vidim te.",
      T("When you're the object, *I* turns into *me*. Croatian does the same: ja becomes **me**, ti becomes **te**. These are little words like se, so they go **second**. Words that belong together count as one, as in *Mala sestra me čeka* (my little sister is waiting for me):",
        table=[["Ana **me** čeka.", "Ana is waiting for me."], ["Ana **te** čeka.", "Ana is waiting for you."]],
        de="me is **mich**, te is **dich**.",
        q=Q("Where do me and te stand?", ["second, like se", "at the end, like in English"], "second, like se",
            "All the little words want the second place: Ana **se** budi, Ana **me** čeka."),
        more=[
            M("You know them already", "Put them next to Latin, and there's hardly anything to learn:",
              table=[["", "me", "you", "us", "you (several)"], ["Croatian", "me", "te", "nas", "vas"], ["Latin", "me", "te", "nos", "vos"]]),
            M("What counts as first", "A group that belongs together fills the first place as a whole: *Moj prijatelj **te** čeka*, my friend is waiting for you. In very formal writing, te may squeeze in after the first word: *Moj **te** prijatelj čeka*."),
            M("There are longer ones too", "When you want to stress *me* and nobody else, Croatian has a second, longer set. That's chapter 34. Until then, the short ones do nearly everything."),
            M("Typical slips", "In English and German, *me* comes after the verb, so *Ana čeka me* feels natural. In Croatian, the second place is taken by *me*: **Ana me čeka.** And it never opens a sentence: not *Me čeka Ana*, but *Čeka me Ana*."),
        ]),
      T("If the verb comes first, me and te follow right after it: **Volim te.** I love you. **ne** and its verb still count as one word, so te comes after both: Ne čekam **te**.",
        q=Q("*I can't see you.*", ["Ne vidim te.", "Ne te vidim."], "Ne vidim te.", "ne vidim counts as one, so te comes right after it."),
        more=[
            M("čeka te or čekate?", "They sound exactly the same. *Čeka te* is *he's waiting for you*, *Čekate* is *you're waiting*. Croatians mix them up in writing. Ask yourself whether te is an ending or a person."),
            M("Two sentences, two second places", "*Ana te čeka, Ivan te traži*: Ana is waiting for you, Ivan is looking for you. After the comma, the count starts again, so each half has its own te in second place."),
        ]),
      BITE,
      T("*Us* is **nas**. *You* is **vas** when you're talking to several people, or politely to one:",
        table=[["Ivan **nas** čeka.", "Ivan is waiting for us."], ["Ivan **vas** čeka.", "… for you (polite, or several)."]],
        de="nas is **uns**, vas is **euch** and **Sie**.",
        q=Q("*Dad drives us to school.*", ["Tata nas vozi u školu.", "Tata vas vozi u školu."], "Tata nas vozi u školu.", "nas is us, vas is you."),
        more=[
            M("Polite in writing", "To one person you're polite to, it's **Vas** with a capital: *Ana Vas čeka.* To a group, it's **vas**. In speech, there's no difference."),
        ]),
      goal="Say who loves you"),
    P("ga-ju", "Him, her, it", "ga is him, ju is her. It follows the noun's gender: knjiga → ju, auto → ga, pivo → ga.",
      T("*Him* is **ga**, *her* is **ju**. They go second as well:",
        table=[["Volim **ga**.", "I love him."], ["Volim **ju**.", "I love her."]],
        de="ga is **ihn**, ju is **sie**.",
        q=Q("Someone asks if you know Goran. You say: *Ne* ___.", ["poznajem ga", "poznajem ju"], "poznajem ga", "ga is him.", en="I don't know him."),
        more=[
            M("Only two forms for three genders", table=[["he, it (masculine)", "on", "**ga**"], ["it (neuter)", "ono", "**ga**"], ["she, it (feminine)", "ona", "**ju**, je"]]),
            M("A pattern for later", "Masculine and neuter nearly always go together in Croatian, against the feminine. You'll see it in every other case."),
        ]),
      BITE,
      T("For *it*, Croatian goes by the gender of the noun you mean. A feminine thing is **ju**, *her*. A masculine or neuter thing is **ga**, *him*:",
        table=[["knjig**a**", "Čitam **ju**."], ["film", "Gledam **ga**."], ["piv**o**", "Pijem **ga**."]],
        de="Just like German: der Film → ich sehe **ihn**. Only *das* words take ga as well: das Bier → ga.",
        q=Q("*kava*: Pijem ___.", ["ju", "ga"], "ju", "kava is feminine, so *it* is ju. Masculine and neuter share ga.", en="I'm drinking it."),
        more=[
            M("Feminine without -a", "The gender counts, not the ending. So for *noć* and *obitelj*, *it* is ju, and for **auto** it's ga."),
            M("Croatian needs the pronoun", "In *Do you know the film? – Yes, I love it*, English says *it*. Croatian needs the word there too: *Volim **ga**.* Just *Volim* sounds unfinished."),
            M("Think in Croatian genders", "Don't take *ihn, sie, es* over from German. The Croatian noun decides:",
              table=[["das Buch", "knjiga", "Čitam **ju**."], ["der Kaffee", "kava", "Pijem **ju**."], ["die Stadt", "grad", "Volim **ga**."], ["die Suppe", "juha", "Kuham **ju**."], ["der Brief", "pismo", "Pišem **ga**."]]),
        ]),
      T("For *her* you'll also hear **je**: Volim **je**. It means the same as ju. Fleka teaches ju, because je is also the word for *is*.",
        q=Q("Does *Volim je* mean the same as *Volim ju*?", ["yes", "no"], "yes", "Both are *I love her*. Fleka accepts both."),
        more=[
            M("Which one do people say?", "Grammars allow ju only next to another je, as in *Ivan ju je…* In real life, ju is everywhere, above all in speech. In Serbia, people stick to the old rule and mostly say je."),
        ]),
      goal="Talk about him and her"),
    P("biti", "To be: sam, si, je", "ja sam, ti si, on je, mi smo, vi ste. They go second, so something must come first: Ja sam student. Gladan sam.",
      T("*To be* is irregular in Croatian too. You know si, je and ste, and **sam** is *am*. They all go **second**, so something has to stand before them:",
        table=[["Ja **sam** student.", "I'm a student."], ["Ti **si** student.", "You're a student."], ["Ivan **je** student.", "Ivan is a student."]],
        q=Q("You usually leave out *ja*. Why is it here?", ["sam can't stand first", "to sound polite"], "sam can't stand first",
            "sam, si and je go second, so something has to come before them: Ja sam student. Student sam works too."),
        more=[
            M("Compare it with Latin", table=[["ja", "sam", "sum"], ["ti", "si", "es"], ["on, ona", "je", "est"], ["mi", "smo", "sumus"], ["vi", "ste", "estis"]]),
            M("With ja or without?", "To say what you **are**, like your job, Croatians usually say ja: *Ja sam student.* To say how you **are** right now, they leave it out: *Gladan sam.* If you know Spanish, it's roughly *ser* and *estar*."),
            M("Men and women in a job", "Most jobs have a second word for a woman, very often with **-ica**. The accusative is regular:",
              table=[["student", "studentica"], ["profesor", "profesorica"], ["učitelj (teacher)", "učiteljica"], ["glumac (actor)", "glumica"]]),
            M("Watch sam move", "It behaves just like se. Whatever comes first, sam follows:",
              table=[["Ja **sam** umoran.", "I'm tired."], ["Umoran **sam**.", "the usual way"], ["Danas **sam** umoran.", "I'm tired today."], ["Jako **sam** umoran.", "I'm very tired."]]),
        ]),
      T("What you *are* isn't an object. Ivan and the student are the same person, so both words stand in the **nominative**, the dictionary form:",
        table=[["Vidim student**a**.", "I can see a student."], ["Ivan je student.", "Ivan is a student."]],
        de="Ich sehe **einen** Studenten, but: Ich bin **ein** Student.",
        q=Q("Goran je ___.", ["glumac", "glumca"], "glumac", "After *is*, the noun stays in its dictionary form.", en="Goran is an actor."),
        more=[
            M("Two words for man", "**čovjek** is a human being and fits women too: *Ana je dobar čovjek*, Ana is a good person. **muškarac** is used only when it matters that he's male."),
            M("If you don't know", "For people and most animals, the masculine is the general form. It can also stand for a mixed group or for someone you know nothing about."),
        ]),
      BITE,
      T("*We are* is **smo**. *You are* is **ste**, to several people or politely to one:",
        table=[["Mi **smo** Ana i Ivan.", "We're Ana and Ivan."], ["Vi **ste** student.", "You're a student. (polite)"]],
        q=Q("Mi ___ u Zagreb. *Careful!*", ["idemo", "smo"], "idemo", "*We're going* is just idemo. smo is only for what you *are*.", en="We're going to Zagreb."),
        more=[
            M("The one exception", "Every other verb makes *we* from the he/she form plus -mo. Only *to be* has a form of its own, **smo**. It still ends in -mo, though."),
        ]),
      goal="Say who you are"),
    P("nisam", "I'm not: nisam", "Put ni- in front: nisam, nisi, nije, nismo, niste. They can start the sentence.",
      T("For *not*, put **ni-** in front. You know **nije**, and the others are built the same way. Unlike sam and si, they may stand first:",
        table=[["sam", "**nisam**"], ["si", "**nisi**"], ["je", "**nije**"], ["smo", "**nismo**"], ["ste", "**niste**"]],
        q=Q("*I'm not a student.*", ["Nisam student.", "Ne sam student."], "Nisam student.", "ni- melts into the verb. And nisam may stand first, so you don't need ja."),
        more=[
            M("Where very goes", "*jako* stands between them: *Nisam jako gladan*, I'm not very hungry. Without *not*, the little word gets in between: *Jako **sam** gladan*. That's because sam must be second and nisam needn't."),
            M("Not at all", "*uopće* goes in front: *Uopće nisam gladna.* I'm not hungry at all."),
            M("In Montenegro", "People there say *nijesam, nijesi*. You'll recognise it."),
            M("One verb, two sets", head=True, table=[["yes", "no"], ["Ja **sam** gladan.", "**Nisam** gladan."], ["Ti **si** gladan.", "**Nisi** gladan."], ["Mi **smo** gladni.", "**Nismo** gladni."]]),
            M("Why the difference?", "*sam* is weak and leans on the word before it. *ni-* gives it a syllable of its own, and now it's strong enough to stand alone. *je* and *nije* showed you the same thing in chapter 8."),
        ]),
      goal="Say who you're not"),
    P("agree", "A hungry man, a hungry woman", "The adjective agrees with the person: Gladan sam (a man), Gladna sam (a woman). For several people, -i; for only women, -e. After jer, sam comes at once: jer sam gladan.",
      T("An adjective about yourself copies **you**. A man uses the form without an ending, a woman the one with **-a**:",
        table=[["Gladan sam.", "Ivan"], ["Gladn**a** sam.", "Ana"]],
        de="Ich bin hungrig works for both in German.",
        q=Q("A woman says she's tired.", ["Umorna sam.", "Umoran sam."], "Umorna sam.", "The adjective copies the speaker: -a for a woman, no ending for a man."),
        more=[
            M("ja has no gender, you do", "The word *ja* is the same for everybody. But as soon as an adjective follows, Croatian shows who's talking. Spanish does it too: *Estoy cansado, estoy cansada.* The same goes for *ti*: to a woman, you say *Umorna si*, you're tired, never *umoran*."),
            M("So you hear more", "*I'm tired* could be anyone. *Umorna sam* tells you that a woman is speaking, even in a text message without a name."),
            M("Is it you, or is it the weather?", "*Hladn**o** je* has an -o, because nobody in particular is cold. *Umorn**a** sam* has the ending of a person. So before you choose an ending, ask yourself: does this word describe **someone**, or just the situation?"),
        ]),
      BITE,
      T("**smo** and **ste** are about several people, so the adjective gets an ending for several. It's **-i** for men or a mixed group, and **-e** if there are only women:",
        table=[["Gladn**i** smo.", "men, or a mixed group"], ["Gladn**e** smo.", "only women"]],
        q=Q("Ana and Ivan are tired. They say:", ["Umorni smo.", "Umorne smo."], "Umorni smo.", "One man is enough for -i."),
        more=[
            M("Where the endings lead", "**-i** and **-e** are the general plural endings for adjectives. You'll use them for things in the plural later, so they're worth knowing now."),
        ]),
      T("Politeness treats one person like several. So with a polite **ste**, the adjective ends in **-i** too: **Umorni ste.** You're tired.",
        q=Q("You tell your professor he looks tired: ___ ste.", ["Umorni", "Umoran"], "Umorni", "Polite ste always takes the plural -i."),
        more=[
            M("Even to a woman", "Politely, it's -i for everyone: *Umorni ste, gospođo*, you're tired, madam. In and around Zagreb, some people say *Umorna ste* to a woman. It's meant kindly but counts as a mistake."),
        ]),
      BITE,
      T("**jer** means *because*. The little words **sam** and **je** want the second place, and jer counts as the first word, so they come right after it:",
        table=[["Žedna sam.", "Pijem vodu **jer sam** žedna."], ["Umoran je.", "Ivan ne radi **jer je** umoran."]],
        de="After *weil*, the verb goes last: weil ich durstig **bin**. After jer, it comes first: jer **sam** žedna.",
        q=Q("*I'm eating because I'm hungry.*", ["Jedem jer sam gladan.", "Jedem jer gladan sam."], "Jedem jer sam gladan.",
            "The little words want the second place, and jer has taken the first: jer **sam** gladan."),
        more=[
            M("jer and zato što", "**zato što** also means *because*, and the little words follow it in the same way: *zato što sam gladan*. It's a bit stronger, like *deshalb weil*."),
            M("Not for every because", "If your answer to *Why?* starts with *because*, careful speakers begin with *Zato što*. jer joins two sentences and belongs in the middle."),
        ]),
      goal="Say how you feel, and why"),
], {
    "title": "Pronouns",
    "paragraphs": [
        "Objects: me, te, nas, vas (me, you, us, you). Him or it is ga, her or it ju or je. They go second: Ana me čeka.",
        "It follows the noun's gender: knjiga → ju, auto → ga, pivo → ga.",
        "To be: sam, si, je, smo, ste. Not: nisam, nisi, nije, nismo, niste. What you are keeps its dictionary form: Ivan je student.",
        "Adjectives agree with the person: Gladan sam (a man), Gladna sam (a woman), Umorni smo, Umorne smo.",
        "jer (because) takes the first place, so little words follow it at once: Pijem vodu jer sam žedna.",
    ],
    "table": {"head": ["Subject", "Object", "be", "not"], "rows": [
        ["ja", "me", "sam", "nisam"], ["ti", "te", "si", "nisi"], ["on / ona", "ga / ju", "je", "nije"],
        ["mi", "nas", "smo", "nismo"], ["vi", "vas", "ste", "niste"]]},
    "examples": ["Ana me čeka.", "Čitam ju.", "Ivan je student.", "Gladna sam."],
}, [
    # Me, you, us
    S("Ana me čeka.", "Ana is waiting for me.", "me-te", mean=["I'm waiting for Ana."], pick=("me", ["me", "te", "se"]), wrong=["čekam"]),
    S("Volim te.", "I love you. (to a friend)", "me-te", pick=("te", ["te", "me", "se"]), wrong=["me", "Voliš"], mean=["You love me. (to a friend)"]),
    S("Mama te traži.", "Mom is looking for you. (to a friend)", "me-te", mean=["You're looking for Mom. (to a friend)"], wrong=["me"]),
    S("Goran me ne poznaje.", "Goran doesn't know me.", "me-te", mean=["I don't know Goran."], wrong=["te"]),
    S("Ne vidim te.", "I can't see you. (to a friend)", "me-te", mean=["You can't see me. (to a friend)"], wrong=["me"], alt=["Ja te ne vidim."]),
    S("Ivan nas čeka.", "Ivan is waiting for us.", "me-te", bite=2, pick=("nas", ["nas", "vas", "me"]), mean=["We're waiting for Ivan."]),
    S("Ana vas čeka.", "Ana is waiting for you. (several people)", "me-te", bite=2, mean=["Ana is waiting for us."], pick=("vas", ["vas", "nas"])),
    S("Tata nas vozi na posao.", "Dad drives us to work.", "me-te", bite=2, mean=["We drive Dad to work."], wrong=["vas"]),
    # Him, her, it
    S("Volim ga.", "I love him.", "ga-ju", mean=["I love her."], pick=("ga", ["ga", "ju"]), wrong=["ju", "Voli"]),
    S("Volim ju.", "I love her.", "ga-ju", mean=["I love him."], wrong=["ga", "Voli"], alt=["Volim je."], pick=("ju", ["ju", "ga"])),
    S("Ivan ju čeka.", "Ivan is waiting for her.", "ga-ju", alt=["Ivan je čeka."], mean=["She's waiting for Ivan."], wrong=["ga"]),
    S("Ona ga ne poznaje.", "She doesn't know him.", "ga-ju", mean=["He doesn't know her."], wrong=["ju"]),
    S("Čitam ju.", "I'm reading it. (the book)", "ga-ju", bite=2, pick=("ju", ["ju", "ga"]), alt=["Čitam je."], wrong=["ga", "Čita"],
      why="knjiga is feminine, so *it* is ju."),
    S("Gledam ga.", "I'm watching it. (the movie)", "ga-ju", bite=2, pick=("ga", ["ga", "ju"]), wrong=["ju", "Gleda"], why="film is masculine, so *it* is ga."),
    S("Pijem ga.", "I'm drinking it. (the beer)", "ga-ju", bite=2, mean=("I'm drinking it. (the water)", "I'm drinking it. (the coffee)"), pick=("ga", ["ga", "ju"]), wrong=["ju", "Pije"], why="pivo is neuter, and neuter shares ga with masculine."),
    S("Jedem ju.", "I'm eating it. (the pizza)", "ga-ju", bite=2, pick=("ju", ["ju", "ga"]), alt=["Jedem je."], wrong=["ga", "Jede"], why="pizza is feminine, so *it* is ju."),
    # To be
    S("Ja sam student.", "I'm a student. (a man)", "biti", pick=("sam", ["sam", "si", "je"]), alt=["Student sam."], wrong=["si"], mean=["You're a student. (to a man)"]),
    S("Ti si student.", "You're a student. (to a man)", "biti", pick=("si", ["si", "sam", "ste"]), alt=["Student si."], wrong=["sam"], mean=["I'm a student. (a man)"]),
    S("Ivan je student.", "Ivan is a student.", "biti", pick=("student", ["student", "studenta"])),
    S("Goran je glumac.", "Goran is an actor.", "biti", pick=("glumac", ["glumac", "glumca"])),
    S("Ivana je studentica.", "Ivana is a student.", "biti", pick=("studentica", ["studentica", "studenticu"]), note="-ica often makes a woman's version: student, studentica.",
      mean=["Ivana is a teacher."]),
    S("Mi smo Ana i Ivan.", "We're Ana and Ivan.", "biti", bite=2, pick=("smo", ["smo", "ste", "sam"]), mean=["You're Ana and Ivan. (several people)"]),
    S("Vi ste profesorica.", "You're a teacher. (polite, to a woman)", "biti", bite=2, pick=("ste", ["ste", "si", "smo"]),
      mean=["We're teachers."], wrong=["si"]),
    S("Dobro smo.", "We're fine.", "biti", bite=2, wrong=["ste", "sam"], mean=["You're fine. (polite)"], alt=["Mi smo dobro."]),
    # Not
    S("Nisam student.", "I'm not a student. (a man)", "nisam", mean=["I'm a student. (a man)"], wrong=["Ne", "sam"], alt=["Ja nisam student."]),
    S("Goran nije glumac.", "Goran isn't an actor.", "nisam", mean=["Goran is an actor."], wrong=["ne"], pick=("nije", ["nije", "nisam", "nisi"])),
    S("Nisi student.", "You're not a student. (to a man)", "nisam", mean=["I'm not a student. (a man)"], wrong=["Nisam", "ne"], alt=["Ti nisi student."],
      pick=("Nisi", ["Nisi", "Nisam", "Nije"])),
    S("Vi niste profesor.", "You're not a teacher. (polite, to a man)", "nisam", mean=["You're a teacher. (polite, to a man)"], wrong=["ste"], alt=["Niste profesor."]),
    S("Ana nije profesorica.", "Ana isn't a teacher.", "nisam", mean=["Ana is a teacher."], wrong=["ne"]),
    # Hungry men and women
    S("Gladan sam.", "I'm hungry. (a man speaking)", "agree", pick=("Gladan", ["Gladan", "Gladna", "Gladni"]), alt=["Ja sam gladan."],
      mean=["I'm hungry. (a woman speaking)"], wrong=["Gladna", "si"]),
    S("Gladna sam.", "I'm hungry. (a woman speaking)", "agree", pick=("Gladna", ["Gladna", "Gladan"]), alt=["Ja sam gladna."],
      mean=["I'm hungry. (a man speaking)"], wrong=["Gladan", "si"]),
    S("Umorna si.", "You're tired. (to a woman)", "agree", pick=("Umorna", ["Umorna", "Umoran"]), mean=["You're tired. (to a man)"], wrong=["Umoran", "sam"]),
    S("Danas sam umoran.", "I'm tired today. (a man speaking)", "agree", mean=["I'm tired today. (a woman speaking)"], wrong=["umorna"], alt=["Umoran sam danas."]),
    S("Nisam gladan.", "I'm not hungry. (a man speaking)", "agree nisam", mean=["I'm hungry. (a man speaking)"], wrong=["sam", "gladna"]),
    S("Umorni smo.", "We're tired. (men, or a mixed group)", "agree", bite=2, pick=("Umorni", ["Umorni", "Umorne", "Umoran"]),
      mean=["We're tired. (only women)"], wrong=["Umorne", "sam"]),
    S("Umorne smo.", "We're tired. (only women)", "agree", bite=2, pick=("Umorne", ["Umorne", "Umorni"]), mean=["We're tired. (men, or a mixed group)"], wrong=["Umorni", "sam"]),
    S("Gladni ste.", "You're hungry. (polite)", "agree", bite=2, pick=("Gladni", ["Gladni", "Gladan", "Gladna"]), mean=["We're hungry."], wrong=["Gladan", "smo"]),
    S("Gladni smo.", "We're hungry. (men, or a mixed group)", "agree", bite=2, pick=("Gladni", ["Gladni", "Gladne", "Gladan"]), mean=["We're hungry. (only women)"],
      wrong=["Gladne", "ste"]),
    J("Jedem jer sam gladan.", "I'm eating because I'm hungry. (a man speaking)", "agree biti", "Jedem.", "Gladan sam.", extra=False, bite=3,
      form="**sam** is *I am*, as in Gladan sam. After jer it comes at once: jer **sam** gladan.",
      pick=("sam", ["sam", "je", "si"]), wrong=["gladna", "ali"], mean=["I'm hungry, but I'm not eating. (a man speaking)"]),
    J("Ivan ne radi jer je umoran.", "Ivan isn't working because he's tired.", "agree biti", "Ivan ne radi.", "Umoran je.", extra=False, bite=3,
      form="**je** is *he is*, as in Umoran je. After jer it comes at once: jer **je** umoran.",
      pick=("je", ["je", "sam", "se"]), wrong=["umorna"], mean=["Ivan is tired because he's working."]),
    # Practice
    X("Vozim ga.", "I'm driving it. (the car)", "ga-ju", bite=2, pick=("ga", ["ga", "ju"]), wrong=["ju", "Vozi"], why="auto is masculine, so *it* is ga."),
    X("Ana je profesorica.", "Ana is a teacher.", "biti", mean=["Ana is a student."], wrong=["profesoricu"]),
    X("Uopće nisam umorna.", "I'm not tired at all. (a woman speaking)", "agree nisam", mean=["I'm very tired. (a woman speaking)"]),
    X("Goran je jako gladan.", "Goran is very hungry.", "agree", mean=["Goran isn't hungry."]),
    X("Dobro sam.", "I'm fine.", "biti", mean=["She's fine."], wrong=["Dobar", "je"], why="Words for *how* never change: Dobro sam works for anyone."),
    X("Baka nas uvijek čeka.", "Grandma is always waiting for us.", "me-te", bite=2, wrong=["vas"], mean=["We're always waiting for Grandma."]),
    X("Vidim te svaki dan.", "I see you every day. (to a friend)", "me-te", wrong=["me"], mean=["You see me every day. (to a friend)"]),
    X("Kuham ju svaki dan.", "I cook it every day. (the soup)", "ga-ju", bite=2, wrong=["ga"], pick=("ju", ["ju", "ga"]), alt=["Kuham je svaki dan."],
      mean=["I eat it every day. (the soup)"], why="juha is feminine, so *it* is ju."),
    X("Danas smo gladni i žedni.", "We're hungry and thirsty today. (men, or a mixed group)", "agree", bite=2, wrong=["gladne"],
      mean=["We're hungry and tired today. (men, or a mixed group)"]),
    X("Ne poznajem ju dobro.", "I don't know her well.", "ga-ju", wrong=["ga"], mean=["She doesn't know me well."], alt=["Ne poznajem je dobro."]),
    X("Nismo umorni.", "We're not tired. (men, or a mixed group)", "agree nisam", bite=2, wrong=["Niste", "umorna"], mean=["We're tired. (men, or a mixed group)"]),
    # Two sentences in one
    J("Danas sam umoran jer puno radim.", "I'm tired today because I'm working a lot. (a man speaking)", "agree biti", "Danas sam umoran.", "Puno radim.", pick=("umoran", ["umoran", "umorna"]), alt=["Danas sam umoran jer radim puno.", "Umoran sam danas jer puno radim."], mean=["I'm tired today because I'm hungry. (a man speaking)"],
      note="**jer** is *because*, without a comma."),
    J("Pijem vodu jer sam jako žedna.", "I'm drinking water because I'm very thirsty. (a woman speaking)", "agree biti", "Pijem vodu.", "Jako sam žedna.", extra=False, bite=3, pick=("žedna", ["žedna", "žedan"]), mean=["I'm drinking water because I'm very tired. (a woman speaking)"],
      note="Little words follow **jer** at once: jer **sam** žedna."),
    J("Jako sam umorna, ali nisam gladna.", "I'm very tired, but I'm not hungry. (a woman speaking)", "agree nisam", "Jako sam umorna.", "Nisam gladna.", pick=("nisam", ["nisam", "nije", "ne"]), mean=["I'm very hungry, but I'm not tired. (a woman speaking)"],
      form="*I'm not* is one word: **nisam**. nije is *he isn't* or *she isn't*. ne goes with other verbs: ne radim."),
    J("Ana me čeka, ali ne vidim ju.", "Ana is waiting for me, but I can't see her.", "ga-ju me-te", "Ana me čeka.", "Ne vidim ju.", pick=("ju", ["ju", "ona", "ga"]), mean=["Ana is waiting for me, but she can't see me."]),
], Story("Gladni smo", "We're hungry",
    L("ana", "Umorna sam i gladna sam.", "I'm tired and I'm hungry."),
    L("ivan", "Ja sam gladan i žedan.", "I'm hungry and thirsty."),
    L("baka", "Ručak je gotov! Čekam vas.", "Lunch is ready! I'm waiting for you.",
      ask=("Who is Grandma waiting for?", ["Ana and Ivan", "only Ana", "Fleka"], "Ana and Ivan", "vas is *you*, for more than one person.")),
    L("ivan", "Fleka nije gladan?", "Isn't Fleka hungry?"),
    L("ana", "Ne znam. Ne vidim ga.", "I don't know. I can't see him."),
    L("baka", "Ja ga vidim. I vidim ribu.", "I can see him. And I can see the fish."),
    L(None, "Fleka ju jede.", "Fleka is eating it.",
      ask=("What is Fleka eating?", ["the fish (riba)", "the bread (kruh)", "the meat (meso)"], "the fish (riba)", "**ju** stands for a feminine word: riba.")),
))

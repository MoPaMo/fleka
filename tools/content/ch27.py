"""EC 27: the body: boli me glava, bole me oči; my hair is wet, Ana has long hair."""
from fleka import (J, LEX, BITE, L, P, Q, S, Story, T, X, adj, adjectives_get_plural, chapter, decoys, means, new_verbs, noun_a, noun_thing,
                   nouns_get_plural, show)

noun_a("glava", "glavu", "glave", "glavi")
noun_a("ruka", "ruku", "ruke", "ruci")
noun_a("noga", "nogu", "noge", "nozi")
noun_thing("zub", "zuba", "zubu")
noun_thing("nos", "nosa", "nosu")
noun_thing("trbuh", "trbuha", "trbuhu")
noun_thing("koljeno", "koljena", "koljenu")
noun_thing("uho", "uha", "uhu")
nouns_get_plural(["glava", "ruka", "noga", "koljeno"])
LEX["uho"] += [["uši", "N/A pl"]]
for word in ("oči", "leđa", "usta"):
    LEX[word] = [[word, "N/A pl"]]
new_verbs("boljeti boli")
adj("mokar", "mokr")
adj("prljav")
adj("čist")
adjectives_get_plural()
means("""
glava: head
ruka: hand, arm
noga: leg, foot
zub: tooth
nos: nose
trbuh: stomach
koljeno: knee
uho: ear
oči: eyes
leđa: back
usta: mouth
boljeti: to hurt
mokar: wet
prljav: dirty
čist: clean
sada: now
""")
show("""
boljeti: boljeti (boli)
uho: uho (more: uši)
""")
decoys("""
boli: bole
bole: boli
prljava: čista
mokra: čista
""")

CH = chapter(27, [
    P("hurt", "My head hurts: Boli me glava", "The body part does the hurting, and the person stands in the accusative: Boli me glava. Anu boli koljeno.",
      T("In Croatian, *the head hurts me*. The body part is the subject, and the person is the object, in the accusative: **me, te, ga, ju**. The verb usually comes first:",
        table=[["Boli **me** glava.", "My head hurts."], ["Boli **ga** zub.", "His tooth hurts."]],
        de="**Mir tut** der Kopf weh, but with *mich* instead of *mir*.",
        q=Q("*Does your knee hurt?* (to a friend) Boli li ___ koljeno?", ["te", "ti"], "te", "It hurts *you*: te, as in Čekam te.")),
      BITE,
      T("A name stands in the accusative too, and it usually comes first: **Anu** boli glava. Ana has a headache.",
        q=Q("*Grandma's leg hurts.* ___ boli noga.", ["Baku", "Baki"], "Baku", "Grandma is the object, so it's the accusative: bak**u**. *Baki* is DL, for feelings, as in Baki je hladno.")),
      T("To an adult, a doctor says **Što Vas boli?** What hurts? (To a friend or a child: *Što te boli?*) You answer with the part: Zub (tooth), koljeno (knee), trbuh (stomach).",
        q=Q("*Gorana boli zub.* Who should see the dentist?", ["Goran", "Gorana, a woman"], "Goran", "Goran**a** is Goran as the object.")),
      goal="See a doctor"),
    P("pairs", "Eyes, ears, and a plural back", "Several parts need bole: Bole me noge. Eyes are oči, ears uši. leđa (back) and usta (mouth) are always plural.",
      T("The verb goes with the body part, not with the person. If several parts hurt, you need its *they* form, **bole**:",
        table=[["Boli me **noga**.", "My leg hurts."], ["Bol**e** me **noge**.", "My legs hurt."]],
        q=Q("Your back is **leđa**, and it's plural like *vrata*. ___ me leđa.", ["Bole", "Boli"], "Bole", "Always several in Croatian: bol**e**.", en="My back hurts.")),
      BITE,
      T("Eyes and ears have special plurals: **oči** are eyes, **uši** are ears (one ear is **uho**). Both are feminine, so the adjective ends in **-e**: velik**e** uši, lijep**e** oči.",
        q=Q("Moje oči su ___.", ["umorne", "umorna"], "umorne", "oči takes -e like jabuke: umorn**e**.", en="My eyes are tired.")),
      T("**leđa** (back) and **usta** (mouth) are always plural, like vrata. They're neuter, so the adjective ends in **-a**: Fleka ima velik**a** usta.",
        q=Q("*His mouth is big.* Njegova usta ___.", ["su velika", "je velika"], "su velika", "One mouth, but always plural: su.")),
      goal="Say your back hurts"),
    P("hurt-past", "My head hurt", "In the past, the verb copies the body part: Boljela me je glava. Bolio me je zub. Boljela su me leđa.",
      T("In the past, the verb copies the subject. That's the body part, not you:",
        table=[["**glava**", "Boljel**a** me je glava."], ["**zub**", "Bol**io** me je zub."], ["**koljeno**", "Boljel**o** me je koljeno."]],
        q=Q("Ivan says that his leg hurt: ___ me je noga.", ["Boljela", "Bolio"], "Boljela", "noga is feminine: boljel**a**. That Ivan is a man doesn't matter.")),
      BITE,
      T("For several parts, the helper is **su**. It goes before me, te and the others, since only je goes last:",
        table=[["Boljel**e su me** noge.", "My legs hurt."], ["Boljel**a su me** leđa.", "My back hurt."]],
        q=Q("*My eyes hurt.* (yesterday) Boljele ___ oči.", ["su me", "me su"], "su me", "Only je lets the others pass. su comes first.")),
      goal="Say what hurt"),
    P("my-hair", "Your hair is wet: Kosa ti je mokra", "For how a part of you is right now, use DL: Kosa ti je mokra. It also works for clothes: Majica mi je prljava.",
      T("For how a part of you is **right now**, Croatians mostly don't say *my* or *your*. They use DL, *to me* or *to you*. **Tvoja kosa je mokra** isn't wrong, but this is what you'll hear:",
        table=[["Kosa **ti** je mokra.", "Your hair is wet."], ["Ruke **su mi** hladne.", "My hands are cold."]],
        q=Q("*My nose is cold.* Nos ___ hladan.", ["mi je", "je mi"], "mi je", "je goes last: mi je.")),
      BITE,
      T("It's the same with clothes you're wearing: **Majica ti je prljava.** Your T-shirt is dirty.",
        q=Q("*My shoes are wet.* Cipele ___ mokre.", ["su mi", "mi su"], "su mi", "Unlike je, su goes first: su mi.")),
      goal="Point out a stain"),
    P("has-hair", "Ana has long hair", "For what someone always looks like, use imati: Ana ima dugu kosu. Fleka ima velike uši.",
      T("For how someone **always** looks, use **imati**, *have*, just like in English. What they have is the object, in the accusative:",
        table=[["Ana **ima** dug**u** kos**u**.", "Ana has long hair."], ["Baka **ima** plav**e** oči.", "Grandma has blue eyes."]],
        q=Q("Ivana ima ___ kosu.", ["kratku", "kratka"], "kratku", "kosa is the object now: kratk**u** kos**u**.", en="Ivana has short hair.")),
      goal="Describe someone"),
], {
    "title": "The body",
    "paragraphs": [
        "Boli me glava: the head is the subject, I'm the object. With several parts it's bole.",
        "In the past, the verb copies the body part: boljela (glava), bolio (zub), boljele (noge).",
        "Eyes are oči and ears uši. leđa and usta are always plural, like vrata.",
        "How a part of you is right now: Kosa ti je mokra. How someone looks in general: Ana ima dugu kosu.",
        "ruka is the hand and the arm, noga the foot and the leg. The context tells which.",
    ],
    "table": {"head": ["", "it hurts", "it hurt"], "rows": [
        ["head", "Boli me glava.", "Boljela me je glava."], ["tooth", "Boli me zub.", "Bolio me je zub."], ["eyes", "Bole me oči.", "Boljele su me oči."],
        ["back", "Bole me leđa.", "Boljela su me leđa."]]},
    "examples": ["Boli me glava.", "Bole me leđa.", "Kosa ti je mokra.", "Ana ima dugu kosu."],
}, [
    S("Boli me glava.", "My head hurts.", "hurt", pick=("me", ["me", "mi", "moja"]), mean=["My head is big."], alt=["Glava me boli."]),
    S("Boli me zub.", "My tooth hurts.", "hurt", pick=("zub", ["zub", "zuba", "zubu"]), mean=["I'm at the dentist's."], alt=["Zub me boli."]),
    S("Boli me trbuh.", "My stomach hurts.", "hurt", pick=("Boli", ["Boli", "Bole", "Bolim"]), mean=["I'm hungry. (a man)"], alt=["Trbuh me boli."]),
    S("Boli ga koljeno.", "His knee hurts.", "hurt", pick=("ga", ["ga", "mu", "njegov"]), mean=["Her knee hurts."], alt=["Koljeno ga boli."]),
    S("Boli ju noga.", "Her leg hurts.", "hurt", pick=("ju", ["ju", "joj", "ga"]), mean=["His leg hurts."], alt=["Boli je noga.", "Noga ju boli."]),
    S("Boli li te glava?", "Does your head hurt? (to a friend)", "hurt", pick=("te", ["te", "ti", "si"]), mean=["Does his head hurt?"]),
    S("Anu boli glava.", "Ana's head hurts.", "hurt", bite=2, pick=("Anu", ["Anu", "Ana", "Ani"]), mean=["Ana has a small head."]),
    S("Baku boli koljeno.", "Grandma's knee hurts.", "hurt", bite=2, pick=("Baku", ["Baku", "Baki", "Baka"]), mean=["Grandma's hand hurts."]),
    S("Gorana boli zub.", "Goran's tooth hurts.", "hurt", bite=2, pick=("Gorana", ["Gorana", "Goran", "Goranu"]), mean=["Goran has a new tooth."]),
    S("Psa boli uho.", "The dog's ear hurts.", "hurt", bite=2, pick=("Psa", ["Psa", "Pas", "Psu"]), mean=["The dog has big ears."]),
    S("Što Vas boli?", "What hurts? (polite)", "hurt", bite=2, pick=("Vas", ["Vas", "Vam", "se"]), alt=["Gdje Vas boli?"], mean=["What do you need? (polite)"],
      ask=[("Choose the answer.", ["Trbuh.", "Trbuha."], "Trbuh.", "The part that hurts is the subject: Boli me trbuh.")]),
    # Pairs
    S("Bole me noge.", "My legs hurt.", "pairs", pick=("Bole", ["Bole", "Boli", "Bolim"]), mean=["My leg hurts."], alt=["Noge me bole."]),
    S("Bole me leđa.", "My back hurts.", "pairs", pick=("Bole", ["Bole", "Boli", "Bolim"]), mean=["My legs hurt."], alt=["Leđa me bole."]),
    S("Bole ju ruke.", "Her hands hurt.", "pairs", pick=("ruke", ["ruke", "ruka", "ruku"]), mean=["Her hand hurts."], alt=["Bole je ruke.", "Ruke ju bole."]),
    S("Baku bole leđa.", "Grandma's back hurts.", "pairs", pick=("Baku", ["Baku", "Baki", "Baka"]), mean=["Grandma's knee hurts."]),
    S("Bole li te oči?", "Do your eyes hurt? (to a friend)", "pairs", bite=2, pick=("Bole", ["Bole", "Boli", "Bolim"]), mean=["Do your ears hurt? (to a friend)"]),
    S("Moje oči su umorne.", "My eyes are tired.", "pairs", bite=2, pick=("umorne", ["umorne", "umorna", "umorni"]), alt=["Moje su oči umorne.", "Oči su mi umorne."], mean=["My eyes are blue."]),
    S("Njegove uši su crvene.", "His ears are red.", "pairs", bite=2, pick=("crvene", ["crvene", "crvena", "crveno"]), alt=["Njegove su uši crvene.", "Uši su mu crvene."], mean=["His ear is red."]),
    S("Fleka ima velika usta.", "Fleka has a big mouth.", "pairs", bite=2, pick=("velika", ["velika", "velike", "veliko"]), mean=["Fleka has a big nose."]),
    # Past
    S("Boljela me je glava.", "My head was hurting.", "hurt-past", pick=("Boljela", ["Boljela", "Bolio", "Boljelo"]), mean=["My head hurts."], alt=["Glava me je boljela."]),
    S("Bolio me je zub.", "My tooth was hurting.", "hurt-past", pick=("Bolio", ["Bolio", "Boljela", "Boljelo"]), mean=["My tooth hurts."], alt=["Zub me je bolio."]),
    S("Jučer ga je boljela noga.", "His leg hurt yesterday.", "hurt-past", pick=("boljela", ["boljela", "bolio", "boli"]), mean=["Her leg hurt yesterday."], alt=["Jučer ga je noga boljela."]),
    S("Anu je boljelo koljeno.", "Ana's knee was hurting.", "hurt-past", pick=("boljelo", ["boljelo", "boljela", "bolio"]), mean=["Ana's knee hurts."]),
    S("Boljele su me noge.", "My legs were hurting.", "hurt-past", bite=2, pick=("Boljele", ["Boljele", "Boljela", "Bole"]), mean=["My leg was hurting."], alt=["Noge su me boljele."]),
    S("Jučer su me boljele oči.", "My eyes hurt yesterday.", "hurt-past", bite=2, pick=("boljele", ["boljele", "boljeli", "boljela"]), mean=["My ears hurt yesterday."]),
    S("Sinoć su ju boljela leđa.", "Her back hurt last night.", "hurt-past", bite=2, pick=("boljela", ["boljela", "boljele", "boljelo"]), mean=["His back hurt last night."], alt=["Sinoć su je boljela leđa."]),
    # Kosa ti je mokra
    S("Kosa ti je mokra.", "Your hair is wet. (to a friend)", "my-hair", pick=("ti", ["ti", "te", "si"]), mean=["Your hair is dirty. (to a friend)"], alt=["Tvoja kosa je mokra.", "Mokra ti je kosa."]),
    S("Ruke su mi hladne.", "My hands are cold.", "my-hair", pick=("mi", ["mi", "me", "sam"]), mean=["My hands are dirty."], alt=["Moje ruke su hladne.", "Hladne su mi ruke."]),
    S("Nos mi je hladan.", "My nose is cold.", "my-hair", pick=("hladan", ["hladan", "hladna", "hladno"]), mean=["My nose is big."], alt=["Moj nos je hladan.", "Hladan mi je nos."]),
    S("Ruke su ti prljave.", "Your hands are dirty. (to a friend)", "my-hair", pick=("prljave", ["prljave", "prljava", "prljavi"]), mean=["Your hands are clean. (to a friend)"], alt=["Tvoje ruke su prljave.", "Prljave su ti ruke."]),
    S("Majica ti je prljava.", "Your T-shirt is dirty. (to a friend)", "my-hair", bite=2, pick=("prljava", ["prljava", "prljav", "prljavo"]), mean=["Your T-shirt is new. (to a friend)"], alt=["Tvoja majica je prljava."]),
    S("Cipele su mi mokre.", "My shoes are wet.", "my-hair", bite=2, pick=("mokre", ["mokre", "mokra", "mokri"]), mean=["My shoes are red."], alt=["Moje cipele su mokre.", "Mokre su mi cipele."]),
    S("Hlače su mu čiste.", "His trousers are clean.", "my-hair", bite=2, pick=("mu", ["mu", "ga", "joj"]), mean=["Her trousers are clean."], alt=["Njegove hlače su čiste."]),
    S("Jakna mi je mokra.", "My jacket is wet.", "my-hair", bite=2, pick=("mi", ["mi", "me", "sam"]), mean=["My jacket is new."], alt=["Moja jakna je mokra."]),
    # Has
    S("Ana ima dugu kosu.", "Ana has long hair.", "has-hair", pick=("dugu", ["dugu", "duga", "duge"]), mean=["Ana has short hair."]),
    S("Baka ima plave oči.", "Grandma has blue eyes.", "has-hair", pick=("plave", ["plave", "plava", "plavi"]), mean=["Grandma has green eyes."]),
    S("Fleka ima velike uši.", "Fleka has big ears.", "has-hair", pick=("velike", ["velike", "velika", "veliku"]), mean=["Fleka has small ears."]),
    S("Moj brat ima duge noge.", "My brother has long legs.", "has-hair", pick=("duge", ["duge", "dugu", "duga"]), mean=["My brother has a long leg."]),
    S("Imaš lijepe oči.", "You have beautiful eyes. (to a friend)", "has-hair", pick=("lijepe", ["lijepe", "lijepa", "lijepi"]), mean=["I have beautiful eyes."], alt=["Imaš lijepe oči!", "Oči su ti lijepe."]),
    # Practice
    X("Boli me ruka i ne pišem.", "My hand hurts and I'm not writing.", "hurt", pick=("ruka", ["ruka", "ruku"]), mean=["My hands are cold and I'm not writing."]),
    X("Tatu opet boli trbuh.", "Dad's stomach hurts again.", "hurt", bite=2, pick=("Tatu", ["Tatu", "Tati"]), mean=["Dad is very hungry."], alt=["Tatu boli trbuh opet."]),
    X("Jesu li ti ruke čiste?", "Are your hands clean? (to a friend)", "my-hair", pick=("ti", ["ti", "te"]), mean=["Are your hands cold? (to a friend)"], alt=["Jesu li tvoje ruke čiste?"]),
    X("Naočale su mi prljave.", "My glasses are dirty.", "my-hair", bite=2, pick=("prljave", ["prljave", "prljavi"]), mean=["Where are my glasses?"], alt=["Moje naočale su prljave."]),
    X("Luka ima velik nos.", "Luka has a big nose.", "has-hair", pick=("velik", ["velik", "velika"]), mean=["Luka has a small nose."], alt=["Luka ima veliki nos."]),
    X("Je li te jučer boljela glava?", "Did your head hurt yesterday? (to a friend)", "hurt-past", pick=("te", ["te", "ti"]), mean=["Does your head hurt today? (to a friend)"], alt=["Je li te boljela glava jučer?"]),
    X("Poslije posla me bole leđa.", "After work my back hurts.", "pairs", pick=("posla", ["posla", "posao"]), mean=["After work I feel good."], alt=["Bole me leđa poslije posla.", "Nakon posla me bole leđa."]),
    X("Psu su noge mokre.", "The dog's legs are wet.", "my-hair", pick=("Psu", ["Psu", "Pas"]), mean=["The dog's legs are long."], alt=["Noge su psu mokre."]),
    # Two sentences in one
    J("Ne idem na posao jer me boli glava.", "I'm not going to work because I have a headache.", "hurt", "Ne idem na posao.", "Boli me glava.", alt=["Ne idem na posao jer imam glavobolju."], pick=("me", ["me", "mi", "moja"]), mean=["I'm going to work, but I have a headache."]),
    J("Boljela me je glava, ali sam radio.", "I had a headache, but I worked. (a man speaking)", "hurt-past", "Boljela me je glava.", "Radio sam.", pick=("Boljela", ["Boljela", "Bolio", "Boljelo"]), mean=["I had a headache, so I didn't work. (a man speaking)"]),
    J("Fleka ima male noge, ali velike uši.", "Fleka has small legs but big ears.", "has-hair", pick=("velike", ["velike", "velika", "veliki"]), alt=["Fleka ima male noge, ali ima velike uši."], mean=["Fleka has big legs but small ears."],
      form="uši is plural and feminine, so its adjective ends in **-e**: velike uši, just like male noge."),
], Story("Što te boli, Fleka?", "What hurts, Fleka?",
    L("baka", "Fleka ne jede! Boli li ga trbuh?", "Fleka isn't eating! Does his stomach hurt?"),
    L("ivan", "Možda ga boli zub.", "Maybe his tooth hurts.",
      ask=("What could be Fleka's problem?", ["a tooth", "a knee"], "a tooth", "Boli **ga** zub: his tooth hurts.")),
    L("ana", "Uši su mu hladne, a nos mu je mokar.", "His ears are cold, and his nose is wet."),
    L("ivan", "To je dobro! Pas uvijek ima mokar nos.", "That's good! A dog always has a wet nose.",
      ask=("Is a wet nose a problem?", ["No, dogs always have one.", "Yes, he's ill."], "No, dogs always have one.", "Pas **uvijek** ima mokar nos.")),
    L("baka", "Noge su mu prljave. Fleka, jesi li bio vani?", "His feet are dirty. Fleka, were you outside?"),
    L("luka", "Usta su mu crvena! To je moja pizza!", "His mouth is red! That's my pizza!",
      ask=("Why isn't Fleka eating?", ["He has already eaten.", "He's in pain."], "He has already eaten.", "Luka's pizza is gone.")),
    L(None, "Sada Fleku stvarno boli trbuh.", "Now Fleka's stomach really hurts."),
))

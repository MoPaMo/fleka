"""EC 8: the weather and other sentences with je, very and too, nije."""
from fleka import (BITE, L, M, P, Q, S, Story, T, X, chapter, decoys, form_means, forms, means, noun_a, noun_thing, phrases, verbs)

noun_a("kiša", "kišu", "kiše", "kiši")
noun_thing("snijeg", "snijega", "snijegu")
verbs("""
padati
puhati puše
""")
means("""
hladno: cold
biti: to be
toplo: warm
kasno: late
rano: early
sunčano: sunny
oblačno: cloudy
vruće: hot
dosadno: boring
mračno: dark
jako: very
malo: a bit
prilično: quite
stvarno: really
užasno: terribly
prevruće: too hot
nije: isn't (ne + je)
padati: to fall
kiša: rain
snijeg: snow
puhati: to blow
vjetar: wind
ovdje: here
vani: outside
tamo: there
unutra: inside
kakvo: what kind of
vrijeme: weather
""")
phrases("""
kakvo je vrijeme: what's the weather like
još nije > još ne
više nije > više ne
uopće nije > uopće ne
""")
forms("""
je: biti
""")
form_means("je: is")
decoys("""
hladno: toplo
kasno: rano
sunčano: oblačno
vruće > hladno
mračno > sunčano
dosadno: lijepo
jako: malo
prilično > jako
stvarno > malo
užasno > malo
prevruće > vruće
kiša: snijeg
vjetar > kiša
pada > puše
puše > pada
ovdje: tamo
vani: unutra
kako > što
je > nije
nije > ne
""")

CH = chapter(8, [
    P("je", "It's cold: Hladno je", "For it's cold, say a word like hladno plus je. je goes second: Danas je hladno.",
      T("For the weather, take a word like **hladno** (cold) and add **je** (is). That's the whole sentence. There's no word for *it*, and je can't stand first:",
        table=[["Hladno **je**.", "It's cold."], ["Toplo **je**.", "It's warm."]],
        de="**Es** ist kalt. Croatian drops the *es*: Hladno je.",
        q=Q("*kasno* is late. *It's late.*", ["Kasno je.", "Je kasno."], "Kasno je.", "je is *is*, and it can't come first. There's no word for *it*."),
        more=[
            M("The verb to be", "**je** is the he/she/it form of **biti**, *to be*. In most languages, this is the most irregular verb of all, and here too: the other persons look nothing like je. You'll learn them in chapter 13."),
            M("More words that work", table=[["**kasno**", "late"], ["**rano**", "early"], ["**lijepo**", "beautiful"], ["**dosadno**", "boring"], ["**zabavno**", "fun"]]),
            M("Why they all end in -o", "It's the ending for *it*, the neuter. You'll see where it comes from in chapter 10."),
        ]),
      BITE,
      T("**je** always goes second, just like se. If you start with *danas* (today), je comes right after it:",
        table=[["Hladno **je**.", "It's cold."], ["Danas **je** hladno.", "It's cold today."]],
        de="Heute **ist** es kalt: the verb is second in German too.",
        q=Q("*It's warm today.*", ["Danas je toplo.", "Danas toplo je."], "Danas je toplo.", "Whatever comes first, je is second."),
        more=[
            M("What can move and what can't", "*danas* and *hladno* may swap places. **je** can't move:",
              table=[["Danas **je** hladno.", "the usual order"], ["Hladno **je** danas.", "the cold is the news"]]),
            M("German is a false friend here", "In German, the *verb* is second. In Croatian, only the light little words are. Other verbs stand where they like: *Danas Ana spava*, with the verb third, is perfectly good Croatian."),
        ]),
      goal="Say that it's cold"),
    P("weather", "Sunny, cloudy, hot", "Weather words work like hladno: Sunčano je. Danas je oblačno.",
      T("These words work just like hladno:",
        table=[["**sunčano**", "sunny"], ["**oblačno**", "cloudy"], ["**vruće**", "hot"], ["**mračno**", "dark"]],
        examples=["Danas je oblačno."],
        q=Q("The sky is grey today: Danas je ___.", ["oblačno", "sunčano"], "oblačno", "cloudy is oblačno, sunny is sunčano."),
        more=[
            M("Clear skies", "**vedro** is *clear*, the opposite of oblačno. *Sunčano* is about the sun, *vedro* about the sky, so a night can be vedro too."),
            M("Three steps of warm", "**toplo** is pleasantly warm, **vruće** is hot. In summer, a Croatian will say *Vruće je!* where you might still say warm."),
        ]),
      goal="Talk about the weather"),
    P("very", "Very, a bit, too", "jako, malo and the like go right before the word they strengthen: jako hladno. Too is pre-: prevruće.",
      T("**malo** is *a bit*, **jako** is *very*. They go right before the word they belong to:",
        table=[["Danas je **malo** hladno.", "It's a bit cold today."], ["Danas je **jako** hladno.", "It's very cold today."]],
        q=Q("*It's very warm today.*", ["Danas je jako toplo.", "Danas je toplo jako."], "Danas je jako toplo.", "jako goes right before the word it strengthens."),
        more=[
            M("The whole scale", table=[["**malo**", "a bit"], ["**dosta**", "quite"], ["**prilično**", "fairly, rather"], ["**jako**", "very"], ["**vrlo**", "very, mostly in writing"]]),
            M("With verbs too", "jako also strengthens a verb. Then it's *a lot* or *really*: *Jako volim kavu.* I really love coffee."),
            M("One exception", "*Very soon* isn't *jako uskoro*. Croatians say **jako brzo**, literally *very fast*."),
        ]),
      BITE,
      T("**stvarno** is *really*, **užasno** is *terribly*. If one of them comes first, **je** still goes second. It ends up between two words that belong together:",
        examples=["Stvarno je kasno.", "Užasno je dosadno."],
        q=Q("*It's terribly hot.*", ["Užasno je vruće.", "Je užasno vruće."], "Užasno je vruće.", "je never starts a sentence. It goes second, even if that splits up *terribly hot*."),
        more=[
            M("Stylish ways to exaggerate", "**strašno** and **užasno** both come from words for horror, like *terribly* and *furchtbar*. And like those, they work for good things too. They're for talking, not for a letter to an office."),
            M("Two orders", "*Jako je hladno* and *Hladno je jako* aren't the same. The first is *It's very cold*. In the second, jako comes as an afterthought. Keep it before its word."),
        ]),
      T("*Too* is just **pre-**, glued on: vruće → **pre**vruće.", examples=["Prevruće je."],
        q=Q("*It's too hot.*", ["Prevruće je.", "Jako je vruće."], "Prevruće je.", "pre- is too. jako is only very."),
        more=[
            M("One word or two?", "pre- is always written together with its word. You'll sometimes see *pre vruće* with a gap, but that's a spelling mistake."),
            M("Not always a complaint", "In relaxed speech, pre- can also just mean *so very*, like *Du bist zu nett* in German. The tone tells you."),
        ]),
      goal="Complain about the heat"),
    P("nije", "It isn't: nije", "je turns into nije, and nije may come first: Nije hladno.",
      T("*Isn't* is one word: **nije**. The ne melts into je, as it does in nemam. And unlike je, nije may stand first:",
        table=[["Hladno je.", "It's cold."], ["**Nije** hladno.", "It isn't cold."], ["Danas **nije** hladno.", "It isn't cold today."]],
        de="nije is **ist nicht** in one word.",
        q=Q("*It isn't late.*", ["Nije kasno.", "Ne je kasno."], "Nije kasno.", "ne + je = nije. Unlike je, it can start the sentence."),
        more=[
            M("nije isn't tied to a place", "Because it has weight of its own, it needs no word to lean on. So all three are fine:",
              table=[["Nije hladno danas.", "It isn't cold today."], ["Danas nije hladno.", "the same"], ["Uopće nije hladno.", "It isn't cold at all."]]),
            M("Short comments", "If someone says *Vruće je!*, you can answer **Nije jako**, *not very*. You only say what's different and don't repeat the rest. That's normal in Croatian, and not rude."),
        ]),
      goal="Say it's not so bad"),
    P("rain", "Rain falls, wind blows", "It's raining is Pada kiša (rain falls). Pada snijeg, Puše vjetar.",
      T("Croatian has no *it's raining*. It says that rain or snow *falls* and that wind *blows*. The verb usually comes first:",
        table=[["Pada kiša.", "It's raining."], ["Pada snijeg.", "It's snowing."], ["Puše vjetar.", "The wind is blowing."]],
        de="As in **Es fällt Schnee**. The verb usually comes first.",
        q=Q("You need an umbrella:", ["Pada kiša.", "Puše vjetar."], "Pada kiša.", "kiša is rain, vjetar is wind, snijeg is snow."),
        more=[
            M("Either order", "*Kiša pada* is right as well. But when you look out of the window, the falling is the news, so the verb leads. The same with *Vjetar puše*."),
            M("There is a verb for it", "*kišiti* means *to rain*, but hardly anyone says it. *Pada kiša* is about twenty times more common."),
            M("Not for tomorrow", "In Croatian, the present works for plans: *Sutra idem.* It doesn't work for weather. *It will rain tomorrow* needs the real future, which comes later."),
            M("Next door", "In Serbia, the wind can also *duva*: *duvati* is *to blow* there."),
        ]),
      BITE,
      T("Everybody can see what's falling, so the verb is enough: **Jako pada.** It's pouring.", examples=["Jako pada."],
        q=Q("*Malo pada.* How wet will you get?", ["a little", "very"], "a little", "malo is a bit: it's drizzling."),
        more=[
            M("jako and malo again", "With the verb alone, **jako** is *heavily* or *strongly*, and **malo** is *a little*:",
              table=[["Jako pada.", "It's raining hard."], ["Malo pada.", "It's drizzling."], ["Jako puše.", "There's a strong wind."]]),
        ]),
      goal="Say it's raining"),
    P("where", "Here, outside, inside", "ovdje, tamo, vani and unutra often come first, with je right after: Vani je hladno.",
      T("To say where it's cold, put the place first. **je** goes second, right after it:",
        table=[["**Vani** je hladno.", "It's cold outside."], ["**Unutra** je toplo.", "It's warm inside."]],
        de="**Draußen** ist es kalt.",
        q=Q("*It's warm here (ovdje).*", ["Ovdje je toplo.", "Ovdje toplo je."], "Ovdje je toplo.", "je is second again."),
        more=[
            M("More places", table=[["**ovdje**, **tu**", "here"], ["**tamo**", "there"], ["**svugdje**", "everywhere"], ["**vani**", "outside"], ["**unutra**", "inside"]]),
            M("Two words for outside", "**vani** is being outside, **van** is going out. It's the difference between *draußen* and *hinaus*. In the same way, **ovdje** is *here* and **ovamo** is *to here*. In Serbia, outside is mostly *napolju*."),
        ]),
      BITE,
      T("Ask with **Kakvo je vrijeme?** One word is a perfectly good answer: *Hladno.*", examples=["Kakvo je vrijeme?"],
        de="**Wie ist das Wetter?**",
        q=Q("*Kakvo je vrijeme?*", ["Sunčano.", "Dobar dan."], "Sunčano.", "What's the weather like? Sunny."),
        more=[
            M("Two different questions", table=[["Kakvo je vrijeme?", "What's the weather like?"], ["Kako je?", "How is it?"]]),
            M("vrijeme has two meanings", "It's *weather* and also *time*, like French *le temps*. Here, the context makes it clear."),
        ]),
      goal="Say where it's cold"),
], {
    "title": "Weather",
    "paragraphs": [
        "Croatian has no it here: Hladno je (it's cold). je goes second: Danas je hladno.",
        "Words like jako go right before the word they strengthen: jako hladno. pre- means too: prevruće.",
        "The negative is nije, and it can come first: Nije hladno.",
        "Rain falls and wind blows: Pada kiša. Puše vjetar.",
    ],
    "table": {"head": ["English", "Croatian"], "rows": [
        ["It's cold.", "Hladno je."], ["It's very cold today.", "Danas je jako hladno."], ["It isn't cold.", "Nije hladno."],
        ["It's raining.", "Pada kiša."], ["What's the weather like?", "Kakvo je vrijeme?"]]},
    "examples": ["Hladno je.", "Danas je jako hladno.", "Nije hladno.", "Pada kiša."],
}, [
    # It's cold
    S("Hladno je.", "It's cold.", "je", mean=["It's warm."], wrong=["Toplo", "se"]),
    S("Toplo je.", "It's warm.", "je", pick=("Toplo", ["Toplo", "Hladno"]), wrong=["Hladno", "se"]),
    S("Kasno je.", "It's late.", "je", mean=["It's early."], wrong=["Rano", "se"]),
    S("Lijepo je.", "It's nice.", "je", wrong=["Hladno", "se"], mean=["It's boring."]),
    S("Danas je hladno.", "It's cold today.", "je", bite=2, alt=["Hladno je danas."], mean=["It's warm today."], wrong=["toplo", "Sutra"]),
    S("Danas je toplo.", "It's warm today.", "je", bite=2, alt=["Toplo je danas."], mean=["It's cold today."], wrong=["hladno", "Sutra"]),
    S("Već je kasno.", "It's already late.", "je", bite=2, wrong=["Još", "rano"], mean=["It's still early."], alt=["Kasno je već."]),
    S("Još je rano.", "It's still early.", "je", bite=2, wrong=["Već", "kasno"], mean=["It's already late."], alt=["Rano je još."]),
    # Weather words
    S("Sunčano je.", "It's sunny.", "weather je", mean=["It's cloudy."], wrong=["Oblačno", "nije"]),
    S("Danas je oblačno.", "It's cloudy today.", "weather je", alt=["Oblačno je danas."], mean=["It's sunny today."], wrong=["sunčano", "se"]),
    S("Vruće je.", "It's hot.", "weather je", wrong=["Hladno", "se"], mean=["It's cold."]),
    S("Mračno je.", "It's dark.", "weather je", wrong=["Sunčano", "se"], mean=["It's light."], alt=["Tamno je."]),
    S("Danas je sunčano.", "It's sunny today.", "weather je", alt=["Sunčano je danas."], wrong=["oblačno", "Sutra"], mean=["It's cloudy today."]),
    S("Vruće je, trebam vodu.", "It's hot, I need water.", "weather je", wrong=["Hladno"], mean=["It's cold, I need water."]),
    # Very, a bit, too
    S("Danas je jako hladno.", "It's very cold today.", "very je", pick=("jako", ["jako", "malo"]),
      alt=["Jako je hladno danas."], mean=["It's a bit cold today."]),
    S("Danas je malo hladno.", "It's a bit cold today.", "very je", pick=("malo", ["malo", "jako"]), alt=["Malo je hladno danas."],
      mean=["It's very cold today."]),
    S("Danas je jako vruće.", "It's very hot today.", "very je", pick=("jako", ["jako", "malo"]), alt=["Jako je vruće danas."],
      mean=["It's a bit hot today."]),
    S("Stvarno je kasno.", "It's really late.", "very je", bite=2, wrong=["Malo", "rano"], mean=["It's a bit late."]),
    S("Užasno je dosadno.", "It's terribly boring.", "very je", bite=2, wrong=["Malo", "lijepo"], mean=["It's a bit boring."]),
    S("Prevruće je.", "It's too hot.", "very je", bite=2, pick=("Prevruće", ["Prevruće", "Vruće"]), wrong=["Vruće", "Hladno"], mean=["It's hot."]),
    S("Malo je hladno.", "It's a bit cold.", "very je", bite=2, wrong=["Jako", "toplo"], mean=["It's very cold."]),
    # It isn't
    S("Nije hladno.", "It isn't cold.", "nije", pick=("Nije", ["Nije", "Ne je"]), mean=["It's cold."], wrong=["Ne", "je"]),
    S("Danas nije hladno.", "It isn't cold today.", "nije", mean=["It's cold today."], wrong=["ne", "je"]),
    S("Nije kasno.", "It isn't late.", "nije", wrong=["Ne", "je"], mean=["It's late."]),
    S("Danas nije toplo.", "It isn't warm today.", "nije", wrong=["ne", "hladno"], mean=["It's warm today."]),
    S("Nije dosadno.", "It isn't boring.", "nije", wrong=["Ne", "je"], mean=["It's boring."]),
    # Rain and wind
    S("Pada kiša.", "It's raining.", "rain", mean=["It's snowing."], wrong=["Puše", "snijeg"]),
    S("Pada snijeg.", "It's snowing.", "rain", mean=["It's raining."], wrong=["Puše", "kiša"]),
    S("Puše vjetar.", "The wind is blowing.", "rain", mean=["It's raining."], wrong=["Pada", "kiša"]),
    S("Opet pada kiša.", "It's raining again.", "rain", wrong=["Još", "vjetar"], mean=["It's still raining."]),
    S("Jako pada.", "It's pouring.", "rain very", bite=2, wrong=["Malo", "je"], mean=["It's drizzling.", "It's snowing."]),
    S("Malo pada.", "It's drizzling.", "rain very", bite=2, wrong=["Jako", "je"], mean=["It's pouring."]),
    S("Jako puše vjetar.", "The wind is blowing hard.", "rain very", bite=2, wrong=["pada", "Malo"], mean=["It's raining hard."], alt=["Vjetar jako puše.", "Jako puše."]),
    # Here, outside, inside
    S("Vani je hladno.", "It's cold outside.", "where je", mean=["It's cold inside."], wrong=["Unutra", "toplo"], alt=["Hladno je vani."]),
    S("Unutra je toplo.", "It's warm inside.", "where je", mean=["It's warm outside."], wrong=["Vani", "hladno"]),
    S("Ovdje je toplo.", "It's warm here.", "where je", mean=["It's cold here."], wrong=["Tamo", "hladno"]),
    S("Vani je oblačno.", "It's cloudy outside.", "where je", mean=["It's sunny outside."], wrong=["Unutra", "sunčano"]),
    S("Tamo je dosadno.", "It's boring there.", "where je", mean=["It's boring here."], wrong=["Ovdje", "lijepo"]),
    S("Kakvo je vrijeme?", "What's the weather like?", "where", bite=2, pick=("Kakvo", ["Kakvo", "Kako"]), wrong=["Kako", "hladno"],
      mean=["What time is it?", "Where is it cold?"], ask=[("Choose the answer.", ["Oblačno je.", "Na posao.", "Dobar dan."], "Oblačno je.", "It's cloudy.")]),
    S("Kako je?", "How is it?", "where", bite=2, wrong=["Kakvo", "se"], mean=["Where is it?"],
      ask=[("Choose the answer.", ["Lijepo je.", "U kino."], "Lijepo je.", "It's nice.")]),
    S("Ovdje pada kiša.", "It's raining here.", "where rain", bite=2, wrong=["Tamo", "snijeg"], mean=["It's snowing here."], alt=["Kiša pada ovdje."]),
    # Practice
    X("Rano je.", "It's early.", "je", mean=["It's late."], wrong=["Kasno", "se"]),
    X("Dosadno je.", "It's boring.", "weather je", wrong=["Lijepo", "se"], mean=["It's nice."]),
    X("Prilično je toplo.", "It's quite warm.", "very je", bite=2, wrong=["Jako", "hladno"], mean=["It's too warm."]),
    X("Uopće nije hladno.", "It isn't cold at all.", "nije", wrong=["ne", "je"], mean=["It isn't cold yet."]),
    X("Često puše vjetar.", "The wind often blows.", "rain", wrong=["pada", "Rijetko"], mean=["The wind rarely blows."]),
    X("Vani puše vjetar.", "The wind is blowing outside.", "where rain", wrong=["Unutra", "pada"], mean=["It's raining outside."]),
    X("Unutra nije hladno.", "It isn't cold inside.", "where nije", wrong=["Vani", "je"], mean=["It isn't cold outside."]),
    X("Danas ne pada kiša.", "It isn't raining today.", "rain", wrong=["nije", "snijeg"], mean=["It's raining today."],
      why="With an ordinary verb, not is ne. nije is only for je."),
    X("Vani je jako vruće.", "It's very hot outside.", "where very je", wrong=["Unutra", "malo"], mean=["It's very cold outside."]),
    X("Još nije kasno.", "It isn't late yet.", "nije", wrong=["je", "ne"], mean=["It's already late."]),
    X("Danas je lijepo, idemo na plažu.", "It's nice today, we're going to the beach.", "je", bite=2, wrong=["u"],
      mean=["It's nice today, I'm going to the beach."]),
], Story("Kakvo je vrijeme?", "What's the weather like?",
    L("ivan", "Kakvo je vrijeme?", "What's the weather like?"),
    L("ana", "Vani je hladno. Pada kiša i puše vjetar.", "It's cold outside. It's raining and the wind is blowing.",
      ask=("Would you go out?", ["Only with a good jacket.", "Yes, to the beach."], "Only with a good jacket.", "Cold, rain and wind.")),
    L("ivan", "Fleka ide van svaki dan.", "Fleka goes out every day."),
    L("ana", "Danas ne. Danas je stvarno hladno.", "Not today. Today it's really cold."),
    L(None, "Fleka otvara prozor.", "Fleka is opening the window."),
    L("ana", "Ne, Fleka! Unutra je toplo!", "No, Fleka! It's warm in here!",
      ask=("Why is Ana upset?", ["The warm air is getting out.", "It's too hot.", "She wants to go out."], "The warm air is getting out.",
           "Unutra je toplo: it's warm inside. Now the window is open.")),
    L(None, "Unutra više nije toplo.", "It isn't warm inside anymore.",
      ask=("What's it like inside now?", ["cold", "hot", "sunny"], "cold", "više nije toplo: not warm anymore.")),
))

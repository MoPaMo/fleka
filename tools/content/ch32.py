"""EC 32: love and like: sviđa mi se, volim plivati, znaš li plivati, zanima me."""
from fleka import LEX, add_past, BITE, L, M, P, Q, S, Story, T, X, chapter, decoys, kinds, means, new_verbs, noun_thing, show

new_verbs("""
sviđati
mrziti
obožavati
zanimati
""")
noun_thing("sladoled", "sladoleda", "sladoledu")
LEX["svidjeti"] = [["svidjeti", "inf"]]
add_past("svidjeti")
means("""
sviđati: to appeal to
svidjeti: to appeal to (once)
mrziti: to hate
obožavati: to adore
zanimati: to interest
sladoled: ice cream
""")
show("""
sviđati: sviđati se (sviđa se)
svidjeti: svidjeti se (svidio se)
""")
decoys("""
sviđa > voli
sviđaju > sviđa
volim: mrzim
voli: mrzi
obožavam: mrzim
zanima > sviđa
zanimaju > zanima
plivati: plesati
čitati: pisati
kuhati: jesti
""")

kinds("""
swimming | dancing | cooking | singing | studying | waiting
swim | dance | cook | write
loves | hates
""")

CH = chapter(32, [
    P("like-it", "I like it: Sviđa mi se", "What you like is the subject, in the nominative, and you stand in DL: Sviđa mi se film. Literally, the movie appeals to me.",
      T("Croatian doesn't say *I like the movie*, but *the movie appeals to me*. So you are **mi**, as in *Nedostaješ mi*, and the movie is the subject, in the nominative:",
        table=[["Sviđa **mi** se film.", "I like the movie."], ["Sviđa **ti** se film.", "You like the movie."], ["Sviđa **joj** se film.", "She likes the movie."]],
        de="**Der Film gefällt mir**: the same idea, plus se.",
        q=Q("*I like this room.* Sviđa mi se ___ soba.", ["ova", "ovu"], "ova", "The room isn't in the accusative here. It's the subject, in the nominative: ov**a** sob**a**."),
        more=[
            M("Half of Europe does it", "Only English makes the person the subject here:",
              table=[["Knjiga **mi** se sviđa.", "Croatian"], ["Das Buch gefällt **mir**.", "German"], ["**Mi** piace il libro.", "Italian"], ["**Me** gusta el libro.", "Spanish"]]),
            M("English did it too", "Until about 1600, you could say *it likes me* in English for *I like it*. In Shakespeare, you find both ways."),
            M("Without naming the thing", "*Sviđa mi se* is a full sentence: I like it, him or her. What *it* is, you both know. And *Sviđaš mi se* is *I like you*, with the ending for you."),
        ]),
      BITE,
      T("With a name, use DL, as in *Ani je hladno*. **se** still goes second: **Ani se** sviđa Ivan.",
        q=Q("*Ani se sviđa Ivan.* Who's in love?", ["Ana", "Ivan"], "Ana", "Ivan appeals *to Ana*. What Ivan thinks, we don't know."),
        more=[
            M("What comes first is what you're talking about", "*Ani se sviđa Ivan* tells us something about Ana. *Ivan se sviđa Ani* tells us something about Ivan. The facts are the same."),
            M("Not just romance", "It fits anyone who makes a good impression on you, a new neighbour or a teacher. With a person, though, it often hints at more."),
        ]),
      T("To ask, start with **Sviđa li**. The other little words follow: **Sviđa li ti se** film?",
        q=Q("*Do you like my jacket?* Sviđa li ti se ___?", ["moja jakna", "moju jaknu"], "moja jakna", "The jacket is the subject, so nothing changes."),
        more=[
            M("The queue once more", "*li – ti – se*: first the question, then the person, then se. The same order holds in the past: *Je **li ti se** sviđao film?*"),
        ]),
      goal="Say you like it"),
    P("like-many", "I like the shoes: sviđaju", "If you like several things, it's sviđaju: Sviđaju mi se cipele. The past copies the thing too: Svidjela mi se knjiga.",
      T("Several things appeal to you, so the verb takes the *they* form:",
        table=[["Sviđ**a** mi se jakn**a**.", "I like the jacket."], ["Sviđ**aju** mi se cipel**e**.", "I like the shoes."]],
        q=Q("___ mi se tvoje naočale.", ["Sviđaju", "Sviđa"], "Sviđaju", "naočale are always several: sviđ**aju**.", en="I like your glasses."),
        more=[
            M("Look at the thing, not at yourself", "The ending on *sviđati* never says who's doing the liking. It only counts the things: one gives *sviđa*, several give *sviđaju*. To change who likes it, change mi: *ti, joj, nam*."),
        ]),
      BITE,
      T("About one time, Croatians use **svidjeti se** (to appeal to, once) in the past. It copies the thing you liked, as in *Boljela me je glava*. (*Sviđao mi se* is a liking that went on.)",
        table=[["Svidi**o** mi se film.", "I liked the movie."], ["Svidje**la** mi se knjiga.", "I liked the book."], ["Svidje**le** su mi se cipele.", "I liked the shoes."]],
        q=Q("Ivan says: ___ mi se pjesma.", ["Svidjela", "Svidio"], "Svidjela", "pjesma is feminine: svidje**la**. That Ivan is a man doesn't matter.", en="I liked the song."),
        more=[
            M("Sviđao mi se", "From the verb you know, ***Sviđao** mi se film* is a liking that went on for a while, or that you felt again and again. For one film on one evening, **svidio** is the one."),
            M("It can sound like it's over", "*Sviđala si mi se*, I liked you, suggests that something has changed since. Be careful who you say it to."),
        ]),
      T("With one thing, **je** disappears next to **se**, as always. With several, **su** stays, and stands in front: Svidjele **su mi se**.",
        q=Q("*I liked the pictures.* Svidjele ___ slike.", ["su mi se", "mi se su"], "su mi se", "su goes before all the other little words."),
        more=[
            M("The whole table", table=[["film", "Svidio mi se."], ["knjiga", "Svidjela mi se."], ["more", "Svidjelo mi se."], ["filmovi", "Svidjeli su mi se."], ["cipele", "Svidjele su mi se."], ["jezera", "Svidjela su mi se."]]),
        ]),
      goal="Praise someone's shoes"),
    P("like-love", "Love it, or like it?", "volim is for what you always love or like. sviđa mi se is for what you've just seen or tried, and for places: Ovdje mi se sviđa.",
      T("Both can be *like* in English. **volim** is about people you love, and things you like time and again. **sviđa mi se** is an impression:",
        table=[["**Volim** kavu.", "I like coffee.", "always"], ["**Sviđa mi se** ova kava.", "I like this coffee.", "first sip"]],
        q=Q("You try on a jacket in a shop: *I like it!*", ["Sviđa mi se!", "Volim ju!"], "Sviđa mi se!", "You've only known it for a minute."),
        more=[
            M("It isn't about how much", "English *love* is stronger than *like*. In Croatian, the two differ in **how long**. A film that blew you away last night is still *sviđao mi se*. Your grandma's soup, year after year, is *volim*.",),
            M("Which one for what?", table=[["voljeti", "family, your partner, close friends"], ["voljeti", "food, places and music you keep coming back to"], ["sviđati se", "people you've just met"], ["sviđati se", "a book you've read, a town you've visited"]]),
            M("Croatian children", "They start out with *volim* for everything. *sviđa mi se* only comes when they're older. So you're in good company if it takes time."),
        ]),
      BITE,
      T("You can like it *somewhere*. Then there's no subject at all, and the past ends in **-lo**, as in *Bilo je hladno*:",
        table=[["Ovdje mi se **sviđa**.", "I like it here."], ["Sviđa**lo** mi se u Splitu.", "I liked it in Split."]],
        q=Q("*I like it at the seaside.* Sviđa mi se ___.", ["na moru", "more"], "na moru", "You like being there: na mor**u**. *Sviđa mi se more* is about the sea itself."),
        more=[
            M("Why there's no it", "In English, you like *it* here. Croatian has no empty *it*, as you know from *Hladno je*. Without a subject, the verb falls back on *he/she/it* and on -lo in the past."),
        ]),
      T("**Lijepo mi je** is close to it: I'm having a nice time. It works like *Dosadno mi je*.",
        q=Q("*Baki je lijepo na moru.*", ["Grandma is having a nice time.", "Grandma is beautiful."], "Grandma is having a nice time.", "It's nice *to her* there. A beautiful grandma is **lijepa**."),
        more=[
            M("In the past", "*Bilo mi je lijepo* is the friendliest thing to say when you leave: I had a lovely time. With a bit more, it's *Bilo mi je jako lijepo kod vas*, at your place."),
        ]),
      goal="Say what you love"),
    P("love-doing", "I love swimming: Volim plivati", "After voljeti, what you do stays in the dictionary form: Volim plivati. It's the same after mrziti (to hate) and obožavati (to adore).",
      T("At last, the dictionary form in **-ti** has a job. It says what you love doing:",
        table=[["Pliva**m**.", "I'm swimming."], ["Volim pliva**ti**.", "I love swimming."], ["Ana voli pliva**ti**.", "Ana loves swimming."]],
        de="There's no **gern**. Croatians say that they love to swim.",
        q=Q("Goran voli ___.", ["kuhati", "kuha"], "kuhati", "voli shows that it's Goran. The second verb stays as it is: kuha**ti**.", en="Goran loves cooking."),
        more=[
            M("With an object of its own", "The second verb can bring along whatever it needs: *Ana voli voziti bicikl.* Ana loves riding her bike. Croatians *drive* a bike. Only horses are *ridden*."),
            M("Doing it or watching it?", "*Volim plivati* means that you swim yourself. For the thing as such, there's a noun: *Volim plivanje*, I like swimming, perhaps on TV. Those nouns come later."),
            M("In Serbia", "You'll hear *Volim **da plivam***, word for word *I love that I swim*. It's correct there, and always understood in Croatia."),
        ]),
      BITE,
      T("**Ne volim** is a clear *I don't like*. Stronger words are **mrzim**, I hate, and at the other end **obožavam**, I adore:",
        table=[["Ne volim čekati.", "I don't like waiting."], ["**Mrzim** čekati.", "I hate waiting."], ["**Obožavam** spavati.", "I adore sleeping."]],
        q=Q("Luka ___ učiti.", ["mrzi", "mrziti"], "mrzi", "The first verb is about Luka: mrzi. Only the second one stays in -ti.", en="Luka hates studying."),
        more=[
            M("A not that bites", "*I don't love it* can be mild in English. **Ne volim** isn't. If something is just all right, say *Dobro je*, or *Nije loše*, not bad."),
            M("obožavati", "It's for everything you could rave about: a singer, a cake, sleeping in. Fans of a singer *obožavaju* her."),
        ]),
      goal="Talk about your hobbies"),
    P("can", "Can you swim? Znaš li plivati?", "Something you've learned to do is znati plus the dictionary form: Ana zna plivati. Ne znam kuhati.",
      T("**znati** is *to know*. Before a verb in **-ti** it's *to know how to*, where English mostly says *can*:",
        table=[["**Znam** njegovu adresu.", "I know his address."], ["**Znam** pliva**ti**.", "I can swim."]],
        q=Q("*Can you dance?* (to a friend) Znaš li ___?", ["plesati", "plešeš"], "plesati", "znaš already says *you*. The second verb stays in -ti."),
        more=[
            M("Two kinds of can", "*I can swim* means that you've learned it: **znam**. *I can come tomorrow* means that it's possible. For that, Croatian has another verb, **moći** (*mogu*), which comes in the next chapters. German makes the same split with *können* and, in older style, *wissen zu*."),
            M("Languages too", "*Znam hrvatski* and *Znam govoriti hrvatski* are both fine. The first is shorter and more common."),
        ]),
      T("It's only about skills: Ne znam plivati. I never learned to swim.",
        q=Q("*Ne znam kuhati.*", ["I can't cook.", "I'm not cooking."], "I can't cook.", "I don't know how to. *I'm not cooking* is Ne kuham."),
        more=[
            M("Something that happens now and then", "In speech, znati also says that something does occur: *Snijeg **zna padati** i u listopadu.* It has been known to snow in October."),
        ]),
      goal="Say what you can do"),
    P("interest", "I'm interested in it: Zanima me", "zanimati is to interest, and the person stands in the accusative: Zanima me nogomet. Anu zanima šah. Several things take zanimaju.",
      T("Football interests *me*. It's built like *Boli me glava*, so this time it's the accusative **me**, not mi:",
        table=[["Zanima **me** nogomet.", "I'm interested in football."], ["**Anu** zanima šah.", "Ana is interested in chess."], ["Zanima**ju me** stari filmovi.", "I'm interested in old movies."]],
        q=Q("Zanima ___ ovaj film.", ["me", "mi"], "me", "It interests *me*: accusative. Only sviđa se needs mi, in DL.", en="I'm interested in this movie."),
        more=[
            M("mi or me?", "This is the trap of the chapter. Think of German: *Es gefällt **mir**, es interessiert **mich***. It's the same pair in Croatian: *Sviđa **mi** se, zanima **me***."),
        ]),
      T("**Što te zanima?** is *What are you interested in?* Be careful with **Ne zanima me**: on its own, it sounds like *I don't care*.",
        q=Q("*Goran is interested in trains.* ___ zanimaju vlakovi.", ["Gorana", "Goranu"], "Gorana", "Accusative: Goran**a**, as in Goran**a** boli zub."),
        more=[
            M("Say it politely", "*Ne zanima me* can shut a door. Softer: *To me baš ne zanima*, that doesn't really interest me."),
            M("In the past", "The thing decides again: *Zanima**la** me je knjiga*, *Zanima**o** me je film*."),
        ]),
      goal="Say what interests you"),
], {
    "title": "Love and like",
    "paragraphs": [
        "volim: people you love, and what you like again and again. Volim kavu. Volim svoju baku.",
        "sviđa mi se: what you've just seen, heard or tried, and people you find attractive. The thing is the subject.",
        "Several things: Sviđaju mi se cipele. Past, about one time: Svidio mi se film. Sviđao mi se film is a liking that went on.",
        "An action stays in its dictionary form: Volim plivati. Znam kuhati.",
        "zanimati takes the accusative: Zanima me nogomet.",
        "In Serbia, people say Volim da plivam instead of Volim plivati.",
    ],
    "table": {"head": ["who?", "sviđati se", "zanimati"], "rows": [
        ["I", "Sviđa mi se.", "Zanima me."], ["you", "Sviđa ti se.", "Zanima te."], ["he", "Sviđa mu se.", "Zanima ga."],
        ["she", "Sviđa joj se.", "Zanima ju."], ["Ana", "Ani se sviđa.", "Anu zanima."]]},
    "examples": ["Sviđa mi se tvoja jakna.", "Volim plivati.", "Ne znam kuhati.", "Zanima me ovaj film."],
}, [
    S("Sviđa mi se tvoja jakna.", "I like your jacket. (to a friend)", "like-it", pick=("mi", ["mi", "me", "ja"]), alt=["Tvoja jakna mi se sviđa.", "Tvoja mi se jakna sviđa."], mean=["You like my jacket. (to a friend)"]),
    S("Sviđa mi se tvoj stan.", "I like your apartment. (to a friend)", "like-it", pick=("Sviđa", ["Sviđa", "Sviđam", "Sviđaš"]), alt=["Tvoj stan mi se sviđa.", "Tvoj mi se stan sviđa."], mean=["You like my apartment. (to a friend)"]),
    S("Sviđa mi se tvoja slika.", "I like your picture. (to a friend)", "like-it", pick=("slika", ["slika", "sliku", "slici"]), alt=["Tvoja slika mi se sviđa.", "Tvoja mi se slika sviđa."], mean=("You like my picture. (to a friend)", "You like my jacket. (to a friend)")),
    S("Film joj se sviđa.", "She likes the movie.", "like-it", pick=("joj", ["joj", "ju", "ona"]), alt=["Sviđa joj se film."], mean=["She's watching the movie.", "I like the movie."]),
    S("Sviđa nam se hotel.", "We like the hotel.", "like-it", pick=("nam", ["nam", "nas", "mi"]), alt=["Hotel nam se sviđa."], mean=("We're at the hotel.", "They're at the hotel.")),
    S("Ne sviđa mi se ova soba.", "I don't like this room.", "like-it", pick=("soba", ["soba", "sobu", "sobi"]), alt=["Ova soba mi se ne sviđa.", "Ova mi se soba ne sviđa."], mean=["This isn't my room."]),
    S("Ani se sviđa Ivan.", "Ana likes Ivan.", "like-it", bite=2, pick=("Ani", ["Ani", "Ana", "Anu"]), alt=["Ivan se sviđa Ani."], mean=["Ivan likes Ana.", "Ana is waiting for Ivan."]),
    S("Goranu se sviđa moja sestra.", "Goran likes my sister.", "like-it", bite=2, pick=("Goranu", ["Goranu", "Goran", "Gorana"]), alt=["Moja sestra se sviđa Goranu.", "Moja se sestra sviđa Goranu."], mean=["My sister likes Goran."]),
    S("Sviđaš mi se.", "I like you. (a friend you fancy)", "like-it", bite=2, pick=("Sviđaš", ["Sviđaš", "Sviđa", "Sviđam"]), mean=("You like me. (a friend you fancy)", "I like your jacket. (a friend you fancy)")),
    S("Sviđa li ti se Zagreb?", "Do you like Zagreb? (to a friend)", "like-it", bite=2, pick=("ti", ["ti", "te", "si"]), mean=["Are you in Zagreb? (to a friend)"]),
    S("Sviđa li vam se soba?", "Do you like the room? (polite)", "like-it", bite=2, pick=("vam", ["vam", "vas", "vi"]), mean=["Do you have a room? (polite)"]),
    # Several, and the past
    S("Sviđaju mi se tvoje cipele.", "I like your shoes. (to a friend)", "like-many", pick=("Sviđaju", ["Sviđaju", "Sviđa", "Sviđam"]), alt=["Tvoje cipele mi se sviđaju.", "Tvoje mi se cipele sviđaju."], mean=["You like my shoes. (to a friend)"]),
    S("Sviđaju mi se tvoje oči.", "I like your eyes. (to a friend)", "like-many", pick=("tvoje", ["tvoje", "tvoja", "tvoji"]), alt=["Tvoje oči mi se sviđaju.", "Tvoje mi se oči sviđaju."], mean=["I like your ears. (to a friend)"]),
    S("Baki se sviđaju pokloni.", "Grandma likes the presents.", "like-many", pick=("Baki", ["Baki", "Baka", "Baku"]), alt=["Pokloni se sviđaju baki."], mean=["Grandma is giving presents."]),
    S("Ani se sviđaju ove hlače.", "Ana likes these trousers.", "like-many", pick=("sviđaju", ["sviđaju", "sviđa", "sviđaš"]), alt=["Ove hlače se sviđaju Ani.", "Ove se hlače sviđaju Ani."], mean=["These are Ana's trousers."]),
    S("Sviđaju li ti se ove slike?", "Do you like these pictures? (to a friend)", "like-many", pick=("slike", ["slike", "slika", "sliku"]), mean=["Are these your pictures? (to a friend)", "Do you like this picture? (to a friend)"]),
    S("Svidio mi se film.", "I liked the movie.", "like-many", bite=2, pick=("Svidio", ["Svidio", "Svidjela", "Svidjelo"]), alt=["Film mi se svidio.", "Sviđao mi se film.", "Film mi se sviđao."], mean=["I like the movie.", "She liked the movie."]),
    S("Svidjela mi se knjiga.", "I liked the book.", "like-many", bite=2, pick=("Svidjela", ["Svidjela", "Svidio", "Svidjele"]), alt=["Knjiga mi se svidjela.", "Sviđala mi se knjiga.", "Knjiga mi se sviđala."], mean=["She liked the book."]),
    S("Svidjele su mi se cipele.", "I liked the shoes.", "like-many", bite=2, pick=("Svidjele", ["Svidjele", "Svidjela", "Svidjeli"]), alt=["Cipele su mi se svidjele.", "Sviđale su mi se cipele.", "Cipele su mi se sviđale."], mean=["They liked the shoes."]),
    S("Nije joj se svidio koncert.", "She didn't like the concert.", "like-many", bite=2, pick=("svidio", ["svidio", "svidjela", "svidjelo"]), alt=["Koncert joj se nije svidio.", "Nije joj se sviđao koncert.", "Koncert joj se nije sviđao."], mean=("She wasn't at the concert.", "She wasn't at the cinema.")),
    S("Je li ti se svidjela torta?", "Did you like the cake? (to a friend)", "like-many", bite=2, pick=("torta", ["torta", "tortu", "torte"]), alt=["Je li ti se sviđala torta?", "Je li ti se svidio kolač?", "Je li ti se sviđao kolač?"], mean=("Did you eat the cake? (to a friend)", "Did you bake the cake? (to a friend)")),
    # Love or like
    S("Goran voli nogomet.", "Goran loves football.", "like-love", pick=("voli", ["voli", "sviđa", "vole"]), mean=["Goran is watching football."]),
    S("Ana voli svoju baku.", "Ana loves her grandma.", "like-love", pick=("svoju", ["svoju", "svoja", "svojoj"]), alt=["Ana voli baku."], mean=["Ana's grandma loves her."]),
    S("Sviđa mi se ova kava.", "I like this coffee. (your first sip)", "like-love", pick=("kava", ["kava", "kavu", "kavi"]), alt=["Ova kava mi se sviđa.", "Ova mi se kava sviđa."], mean=["I drink this coffee every day."]),
    S("Sviđa mi se tvoj novi dečko.", "I like your new boyfriend. (to a friend)", "like-love", pick=("novi", ["novi", "novog", "novom"]), alt=["Tvoj novi dečko mi se sviđa.", "Tvoj mi se novi dečko sviđa."], mean=["I like your old boyfriend. (to a friend)", "Your new boyfriend likes me. (to a friend)"]),
    S("Uvijek sam voljela more.", "I've always loved the sea. (a woman speaking)", "like-love", pick=("voljela", ["voljela", "volio", "sviđala"]), alt=["More sam uvijek voljela."], mean=("I liked it at the seaside. (a woman speaking)", "I like it at the seaside. (a woman speaking)")),
    S("Ovdje mi se sviđa.", "I like it here.", "like-love", bite=2, pick=("sviđa", ["sviđa", "sviđaju", "sviđam"]), alt=["Ovdje mi je lijepo.", "Lijepo mi je ovdje.", "Sviđa mi se ovdje."], mean=["I'm here already."]),
    S("Sviđa mi se na moru.", "I like it at the seaside.", "like-love", bite=2, pick=("moru", ["moru", "more", "mora"]), alt=["Lijepo mi je na moru.", "Na moru mi je lijepo.", "Na moru mi se sviđa."], mean=["I'm going to the seaside."]),
    S("Sviđalo mi se u Splitu.", "I liked it in Split.", "like-love", bite=2, pick=("Sviđalo", ["Sviđalo", "Sviđao", "Sviđala"]), alt=["Bilo mi je lijepo u Splitu.", "U Splitu mi je bilo lijepo.", "U Splitu mi se sviđalo.", "Svidjelo mi se u Splitu.", "U Splitu mi se svidjelo."], mean=["I lived in Split.", "I like it in Split."]),
    S("Baki se ovdje ne sviđa.", "Grandma doesn't like it here.", "like-love", bite=2, pick=("Baki", ["Baki", "Baka", "Baku"]), alt=["Baki se ne sviđa ovdje.", "Ovdje se baki ne sviđa."], mean=["Grandma isn't here."]),
    S("Lijepo mi je na moru.", "I'm having a nice time at the seaside.", "like-love", bite=2, pick=("mi", ["mi", "me", "se"]), alt=["Na moru mi je lijepo.", "Dobro se zabavljam na moru."], mean=["The sea is nice."]),
    # Doing
    S("Volim plivati.", "I love swimming.", "love-doing", pick=("plivati", ["plivati", "plivam", "pliva"]), alt=["Volim plivanje."], mean=["I'm swimming."], wrong=["plivam", "Voli"]),
    S("Ana voli čitati.", "Ana loves reading.", "love-doing", pick=("čitati", ["čitati", "čita", "čitam"]), alt=["Ana voli čitanje."], mean=["Ana is reading."]),
    S("Volimo plesati.", "We love dancing.", "love-doing", pick=("Volimo", ["Volimo", "Voljeti", "Vole"]), mean=["We're dancing."], wrong=["plešemo", "Vole"]),
    S("Goran voli kuhati.", "Goran loves cooking.", "love-doing", pick=("kuhati", ["kuhati", "kuha", "kuhao"]), alt=["Goran voli kuhanje."], mean=["Goran cooked."]),
    S("Voliš li pjevati?", "Do you like singing? (to a friend)", "love-doing", pick=("pjevati", ["pjevati", "pjevaš", "pjeva"]), mean=["Are you singing? (to a friend)"]),
    S("Moj brat voli igrati šah.", "My brother loves playing chess.", "love-doing", pick=("igrati", ["igrati", "igra", "igram"]), alt=["Moj brat voli šah."], mean=["My brother is playing chess."]),
    S("Ne volim čekati.", "I don't like waiting.", "love-doing", bite=2, pick=("čekati", ["čekati", "čekam", "čeka"]), mean=["I'm not waiting.", "I don't like studying."]),
    S("Mrzim učiti.", "I hate studying.", "love-doing", bite=2, pick=("Mrzim", ["Mrzim", "Mrziti", "Mrzi"]), alt=["Mrzim učenje."], mean=["I love studying."], wrong=["Volim", "učim"]),
    S("Ivan mrzi plesati.", "Ivan hates dancing.", "love-doing", bite=2, pick=("plesati", ["plesati", "pleše", "plešem"]), mean=["Ivan loves dancing."]),
    S("Obožavam spavati.", "I adore sleeping.", "love-doing", bite=2, pick=("spavati", ["spavati", "spavam", "spava"]), mean=["I'm sleeping badly.", "I hate sleeping."], wrong=["spavam", "Obožava"]),
    S("Ana obožava sladoled.", "Ana adores ice cream.", "love-doing", bite=2, pick=("obožava", ["obožava", "obožavati", "obožavam"]), mean=["Ana is eating ice cream."]),
    # Can
    S("Ana zna plivati.", "Ana can swim.", "can", pick=("plivati", ["plivati", "pliva", "plivala"]), mean=("Ana is swimming.", "Ana is dancing.")),
    S("Ne znam kuhati.", "I can't cook.", "can", pick=("znam", ["znam", "znati", "zna"]), mean=("I'm not cooking.", "I'm not eating.")),
    S("Znaš li plesati?", "Can you dance? (to a friend)", "can", pick=("plesati", ["plesati", "plešeš", "pleše"]), mean=("Do you like dancing? (to a friend)", "Do you like singing? (to a friend)")),
    S("Zna li Luka čitati?", "Can Luka read?", "can", pick=("čitati", ["čitati", "čita", "čitaš"]), mean=["Is Luka reading?"]),
    S("Moja sestra zna voziti auto.", "My sister can drive a car.", "can", pick=("voziti", ["voziti", "vozi", "vozim"]), alt=["Moja sestra zna voziti."], mean=["My sister is driving a car."]),
    S("Goran zna kuhati juhu.", "Goran can make soup.", "can", pick=("juhu", ["juhu", "juha", "juhi"]), mean=["Goran is making soup.", "Goran likes soup."]),
    S("Fleka ne zna pisati.", "Fleka can't write.", "can", pick=("pisati", ["pisati", "piše", "pisao"]), mean=("Fleka doesn't like writing.", "Fleka doesn't like reading.")),
    # Interest
    S("Zanima me ovaj film.", "I'm interested in this movie.", "interest", pick=("me", ["me", "mi", "ja"]), alt=["Ovaj film me zanima.", "Ovaj me film zanima."], mean=["I like this movie.", "I'm watching this movie."]),
    S("Anu zanima nogomet.", "Ana is interested in football.", "interest", pick=("Anu", ["Anu", "Ani", "Ana"]), alt=["Nogomet zanima Anu."], mean=["Ana is playing football."]),
    S("Zanimaju nas stari vlakovi.", "We're interested in old trains.", "interest", pick=("Zanimaju", ["Zanimaju", "Zanima", "Zanimamo"]), alt=["Stari vlakovi nas zanimaju.", "Stari nas vlakovi zanimaju."], mean=["We're on an old train."]),
    S("Što te zanima?", "What are you interested in? (to a friend)", "interest", pick=("te", ["te", "ti", "se"]), mean=("What do you know? (to a friend)", "What are you reading? (to a friend)"), wrong=["ti", "zanimaš"]),
    S("Zanima li vas šah?", "Are you interested in chess? (polite)", "interest", pick=("vas", ["vas", "vam", "vi"]), mean=["Can you play chess? (polite)", "Are you interested in football? (polite)"]),
    S("Gorana ne zanima televizija.", "Goran isn't interested in TV.", "interest", pick=("Gorana", ["Gorana", "Goranu", "Goran"]), alt=["Televizija ne zanima Gorana."], mean=["Goran isn't watching TV."]),
    # Practice
    X("Kako ti se sviđa Split?", "How do you like Split? (to a friend)", "like-it", bite=2, pick=("ti", ["ti", "te"]), mean=["Where in Split are you? (to a friend)", "How do you like Zagreb? (to a friend)"]),
    X("Fleki se sviđa tvoj ručak.", "Fleka likes your lunch. (to a friend)", "like-it", bite=2, pick=("Fleki", ["Fleki", "Fleka"]), alt=["Tvoj ručak se sviđa Fleki.", "Tvoj se ručak sviđa Fleki."], mean=["You like Fleka's lunch. (to a friend)", "Fleka is eating your lunch. (to a friend)"]),
    X("Ivanu se nije svidjela juha.", "Ivan didn't like the soup.", "like-many", bite=2, pick=("svidjela", ["svidjela", "svidio"]), alt=["Ivanu se nije sviđala juha.", "Juha se Ivanu nije sviđala.", "Juha se nije sviđala Ivanu.", "Juha se Ivanu nije svidjela.", "Juha se nije svidjela Ivanu.", "Ivanu se nije svidjela juha."], mean=["Ivan didn't cook the soup.", "Ivan doesn't like the soup."]),
    X("Baka voli slušati ptice.", "Grandma loves listening to the birds.", "love-doing", pick=("slušati", ["slušati", "sluša"]), mean=["The birds are listening to Grandma."]),
    X("Volite li putovati?", "Do you like travelling? (polite)", "love-doing", pick=("putovati", ["putovati", "putujete"]), mean=["Are you travelling? (polite)", "Do you like waiting? (polite)"]),
    X("Moj tata ne zna plesati.", "My dad can't dance.", "can", pick=("plesati", ["plesati", "pleše"]), alt=["Tata ne zna plesati."], mean=("My dad isn't dancing.", "My dad doesn't like dancing.")),
    X("Zanimaju me tvoje pjesme.", "I'm interested in your songs. (to a friend)", "interest", pick=("Zanimaju", ["Zanimaju", "Zanima"]), alt=["Tvoje pjesme me zanimaju.", "Tvoje me pjesme zanimaju."], mean=("You're interested in my songs. (to a friend)", "You're listening to my songs. (to a friend)")),
    X("Djetetu je lijepo na plaži.", "The child is having a nice time on the beach.", "like-love", bite=2, pick=("Djetetu", ["Djetetu", "Dijete"]), alt=["Na plaži je djetetu lijepo."], mean=["The child is beautiful."]),
], Story("Goranov novi auto", "Goran's new car",
    L("goran", "Ivana, sviđa li ti se moj novi auto?", "Ivana, do you like my new car?"),
    L("ivana", "Dobar je. A tko sjedi u autu?", "It's good. And who's sitting in the car?"),
    L("goran", "To je Fleka. Znaš li ti voziti?", "That's Fleka. Can you drive?"),
    L("ivana", "Znam. A auti me ne zanimaju.", "I can. But I'm not interested in cars."),
    L("goran", "A što voliš raditi?", "And what do you like doing?"),
    L("ivana", "Volim plesati. Obožavam plesati!", "I love dancing. I adore dancing!",
      ask=("What does Ivana love?", ["dancing", "driving"], "dancing", "Volim **plesati**: I love dancing.")),
    L("goran", "Ja ne znam plesati.", "I can't dance."),
    L("ivana", "A Fleka? On mi se sviđa!", "And Fleka? I like him!",
      ask=("Who does Ivana like?", ["Fleka", "Goran"], "Fleka", "**On** is Fleka here, and he appeals to her: On **mi se** sviđa.")),
    L(None, "Večeras Ivana i Fleka plešu, a Goran čeka u autu.", "Tonight, Ivana and Fleka are dancing, and Goran is waiting in the car."),
))

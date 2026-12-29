"""EC 34: the long pronouns: mene, za tebe, kod nje, meni; me too, me neither; sebe."""
from fleka import BITE, LEX, L, M, P, Q, S, Story, T, X, chapter, decoys, forms, means

LONG_A, LONG_G, LONG_DL = "long A", "long G", "long DL"
for lemma, a, dl in [("ja", "mene", "meni"), ("ti", "tebe", "tebi"), ("on", "njega", "njemu"), ("ona", "nju", "njoj"), ("oni", "njih", "njima")]:
    LEX[lemma] += [[a, LONG_A], [dl, LONG_DL]]
LEX["ona"] += [["nje", LONG_G]]
LEX["mi"] += [["nama", LONG_DL]]
LEX["vi"] += [["vama", LONG_DL]]
LEX["sebe"] = [["sebe", LONG_A], ["sebi", LONG_DL]]
means("""
mene: me
tebe: you (a friend)
njega: him
nju: her
nje: her (genitive)
njih: them
meni: to me
tebi: to you (a friend)
njemu: to him
njoj: to her
nama: to us
vama: to you (polite, several)
njima: to them
sebe: oneself
sebi: to oneself
samo: only
ni: neither, not even
""")
forms("""
mene: mene
tebe: tebe
njega: njega
nju: nju
nje: nje
njih: njih
meni: meni
tebi: tebi
njemu: njemu
njoj: njoj
nama: nama
vama: vama
njima: njima
sebe: sebe
sebi: sebi
""")
decoys("""
mene: tebe
tebe > njega
njega: nju
nju > njoj
njih: njega
nje > njoj
meni: tebi
njemu: njoj
nama: vama
njima > nama
sebe: njega
sebi: njemu
ni > ne
""")

CH = chapter(34, [
    P("mene", "I love you, not him: tebe", "When it matters who, the little words grow: mene, tebe, njega, nju, njih. nas and vas stay. These can stand anywhere.",
      T("**me, te, ga, ju, ih** are quiet accusative words. When you point at someone, *you, not him*, they need their long form:",
        table=[["Čekam **te**.", "**tebe**", "you"], ["Čekam **ga**.", "**njega**", "him"], ["Čekam **ju**.", "**nju**", "her"], ["Čekaš **me**.", "**mene**", "me"], ["Čekam **ih**.", "**njih**", "them"]],
        q=Q("Čekam Anu, a ne ___.", ["njega", "ga"], "njega", "You're pointing at him, so it's the long form.", en="I'm waiting for Ana, not him."),
        more=[
            M("A longer word instead of a louder one", "In English and German, you stress *you* with your voice: *I'm waiting for **you***. *te* is too light for that. So Croatian swaps it for a word that can carry weight."),
            M("Free to move", "Long forms aren't tied to the second place. They can even start: ***Tebe** čekam!* It's you I'm waiting for!"),
            M("Latin and Greek", "Greek has the same two sets, *me* and *emé*. In Latin, there was only one, and people added *-met* for weight: *egomet*."),
        ]),
      T("**samo** is *only*, and it always points at someone: Volim **samo tebe**. I love only you. **nas** and **vas** have just one form.",
        q=Q("Goran voli samo ___.", ["nju", "ju"], "nju", "After samo, it's the long form.", en="Goran loves only her."),
        more=[
            M("Which words call for the long form?", "**samo** (only), **i** (and, too), **ni** (neither), **a ne** (and not) and all small words like *za* and *kod*. If one of these stands before the person, the short form is out."),
        ]),
      BITE,
      T("The short ones can't hang on to **i**. For two people, both get their full form: Vidim Anu **i tebe**.",
        q=Q("*Grandma is calling you and me.* Baka zove tebe i ___.", ["mene", "me"], "mene", "After i, only the long form works."),
        more=[
            M("Even for just one of the two", "In *Vidim Anu i **tebe***, you'd think te could stand second somewhere. It can't: two people joined by i have to stay together, and te can't be joined to anything."),
        ]),
      goal="Pick your favourite"),
    P("za-mene", "For me, at her place: za mene, kod nje", "After za, kod, od and zbog, only the long form works. za takes the accusative: za nju. kod, od and zbog take the genitive, where her is nje.",
      T("After a small word like **za**, there's no choice. It's always the long form:",
        table=[["za **mene**", "for me"], ["za **tebe**", "for you"], ["za **njega**", "for him"], ["za **nju**", "for her"], ["za **njih**", "for them"]],
        q=Q("Kolač je za ___.", ["nju", "ju"], "nju", "ju can't stand after za.", en="The cake is for her."),
        more=[
            M("Important to me, important for me", table=[["Posao **mi** je važan.", "I care about my job."], ["Posao je važan **za mene**.", "It matters for me, whether I feel it or not."]]),
            M("The stress can jump", "In standard Croatian, you may hear **ZA** *mene*, with the stress on the small word. Around Zagreb and in Serbia, it's *za* **ME**-*ne*."),
            M("za me and za te", "In songs and on the coast, za can still take the short forms: *za me*, *za te*. It sounds poetic."),
        ]),
      BITE,
      T("**kod**, **od** and **zbog** take the genitive. For almost everyone it looks like the accusative. Only *her* changes, to **nje**:",
        table=[["kod **mene**", "at my place"], ["od **njega**", "from him"], ["kod **nje**", "at her place"], ["zbog **nje**", "because of her"]],
        q=Q("*Ana is having a party. We're at her place.* Kod ___ smo.", ["nje", "nju"], "nje", "kod An**e**, kod nj**e**. za An**u**, za nj**u**. They rhyme."),
        more=[
            M("Where the n comes from", "**nj**ega, **nj**u, **nj**ih: the short forms are ga, ju, ih. The nj- once belonged to a preposition before the word and got stuck there. That's why all long *he/she/they* forms begin with it."),
            M("kod for everything you have around", "*Knjiga je kod mene* may mean that the book is in my flat, my bag or my hands. It works even if you aren't at home yourself."),
        ]),
      T("**kod nas** can also be a whole town or country: **Kod nas** pada kiša. It's raining where we are.",
        q=Q("*Ključ je kod mene.*", ["I have the key.", "The key is for me."], "I have the key.", "It's *with me*, just as in Ključ je kod Ane."),
        more=[
            M("Around here", "**Kod nas** is also how people compare countries: *Kod nas se jede kasno*, where I'm from, people eat late. German *bei uns* is a perfect match, and *kod vas* is *bei euch*."),
        ]),
      goal="Give a present"),
    P("meni", "To me, to her: meni, njoj", "The DL words grow too: meni, tebi, njemu, njoj, nama, vama, njima. They may stand first: Meni je hladno, a njemu nije.",
      T("You point at someone, or compare two people, so the DL words **mi, ti, mu, joj** grow as well:",
        table=[["**mi**", "**meni**", "to me"], ["**ti**", "**tebi**", "to you"], ["**mu**", "**njemu**", "to him"], ["**joj**", "**njoj**", "to her"]],
        de="**Mir** ist kalt, **ihm** nicht: where German raises its voice, Croatian takes a longer word.",
        q=Q("___ je hladno, a njoj nije.", ["Meni", "Mi"], "Meni", "The short mi never stands first. At the start of a sentence, it's *we*.", en="I'm cold, but she isn't."),
        more=[
            M("Pairs to learn", table=[["mene", "meni"], ["tebe", "tebi"], ["njega", "njemu"], ["nju, nje", "njoj"]]),
            M("Same vowel as Ana", "The -i in *meni* and *tebi* is the DL ending of *Ani* and *mami*. And *njemu, njoj* rhyme with *velikomu, velikoj*."),
        ]),
      BITE,
      T("With several people, just add an **a** to *nam* and *vam*. *im* becomes **njima**:",
        table=[["**nam**", "**nama**", "to us"], ["**vam**", "**vama**", "to you (polite, several)"], ["**im**", "**njima**", "to them"]],
        q=Q("*We're having fun, but they aren't.* Nama je zabavno, a ___ nije.", ["njima", "im"], "njima", "You compare them with us, so it's the long form."),
        more=[
            M("After u and na", "DL isn't only for receiving. For *on* and *in* a person, you need the long form too: *na meni* is *on me*, and *na sebi* is *on oneself*. That's how you talk about clothes: *Goran ima samo majicu **na sebi***, Goran is only wearing a T-shirt."),
        ]),
      goal="Compare how you feel"),
    P("i-meni", "Me too, me neither", "Too is i before the person: I ja volim kavu. I meni je hladno. After a not it's ni: Ni ja ne volim ribu. Ni meni nije hladno.",
      T("**i** is *and*. Right before a person, it's *too*. The person keeps the form they need anyway:",
        table=[["**Ja** sam gladan.", "**I ja** sam gladan.", "I'm hungry too."], ["**Meni** je hladno.", "**I meni** je hladno.", "I'm cold too."]],
        q=Q("Ana says *Volim čaj.* You do, too. You say:", ["I ja.", "I meni."], "I ja.", "**Ja** volim čaj, so: I ja. *I meni* answers Hladno mi je."),
        more=[
            M("Why English too is easier", "English has one *me too* for everything. Croatian asks: which form does the person have in the sentence you're answering?",
              table=[["Volim čaj.", "I **ja**.", "ja volim"], ["Hladno mi je.", "I **meni**.", "meni je hladno"], ["Boli me glava.", "I **mene**.", "mene boli"]]),
        ]),
      BITE,
      T("If there's a *not*, **i** becomes **ni**, and the verb keeps its *ne*, as with nikad:",
        table=[["**Ni ja** ne volim ribu.", "I don't like fish either."], ["**Ni meni** nije hladno.", "I'm not cold either."]],
        q=Q("Luka says *Ne znam plivati.* You can't either:", ["Ni ja.", "I ja."], "Ni ja.", "After a not it's **ni**: me neither."),
        more=[
            M("ni is the no-version of i", "It's the same *ni-* as in *nikad* and *ništa*, only written separately. And the rule holds: a negative word needs a negative verb."),
        ]),
      T("And if you don't agree? Hladno mi je. **Meni nije.** I'm not. Nije mi hladno. **Meni je.** I am.",
        q=Q("*Dosadno mi je.* You're having fun. You say:", ["Meni nije.", "Ni meni."], "Meni nije.", "She's bored, you're not: Meni nije."),
        more=[
            M("The four answers", table=[["Film mi je dobar.", "**I meni.**", "me too", "**Meni nije.**", "not to me"], ["Film mi nije dobar.", "**Ni meni.**", "me neither", "**Meni je.**", "it is to me"]]),
            M("The verb you leave out", "*Meni nije* is short for *Meni nije hladno*. With other verbs, the answer uses them: *Volim čaj. Ja ne.* I don't."),
        ]),
      goal="Agree with someone"),
    P("sebe", "Myself, yourself: sebe", "se grows as well: sebe in the accusative and genitive, as after za or kod, and sebi in DL. It's the same for everyone: Kuham za sebe. Ana kuha za sebe.",
      T("**sebe** is the long form of *se*, *oneself*, and **sebi** is its DL, *to oneself*. They point back at whoever is doing it, so they're *myself*, *yourself* and *herself* in one:",
        table=[["Kuham **za sebe**.", "I'm cooking for myself."], ["Ana kuha **za sebe**.", "Ana is cooking for herself."], ["Pišem **sebi**.", "I'm writing to myself."]],
        q=Q("Goran voli samo ___.", ["sebe", "njega"], "sebe", "njega would be another man.", en="Goran loves only himself."),
        more=[
            M("When se can grow", "Only when someone really does something **to themselves**. In *Brijem se*, I shave myself, so *Brijem sebe* is possible. *Vraćam se* or *Bojim se* have no self in them, so there's no *sebe* either.",),
            M("A change of meaning", table=[["Zabavljam **se**.", "I'm having fun."], ["Zabavljam **sebe**.", "I'm entertaining myself."]]),
            M("One word for all persons", "Unlike *mich, dich, sich*, sebe is the same for everyone. Latin *se* and *sibi* were only for the third person, but they're clearly cousins of *sebe* and *sebi*."),
        ]),
      T("What you have *on you* is **kod sebe**: Imaš li telefon **kod sebe**?",
        de="**bei sich** haben is the same idea.",
        q=Q("*Nemam ključ kod sebe.*", ["I don't have the key on me.", "I don't have a key at home."], "I don't have the key on me.", "It isn't *with myself*."),
        more=[
            M("In your head", "**u sebi** is *in oneself*, silently: *Čitam u sebi*, I'm reading to myself. *Brojim u sebi*, I'm counting in my head."),
            M("The short si", "There's a light DL form, **si**: *Kupujem si kavu*, I'm buying myself a coffee. In and around Zagreb, people use it a lot, even for *I'm washing my hands*: *Perem si ruke*. That's just like *Ich wasche **mir** die Hände*."),
        ]),
      goal="Do something for yourself"),
], {
    "title": "Long pronouns",
    "paragraphs": [
        "Short forms are the normal ones: Čekam te. Hladno mi je. They stand second and can't be stressed.",
        "Take the long ones to point at someone (Volim tebe), after i, ni and samo, and after small words like za, kod, od and zbog.",
        "nju is the accusative and goes with za. nje is the genitive, after kod, od and zbog.",
        "Me too: I ja, or I meni. Me neither: Ni ja, or Ni meni. It depends on the form in the sentence you answer.",
        "There's also a short DL form, si: Pišem si poruku. Pišem sebi poruku is the same, with more stress.",
    ],
    "table": {"head": ["", "accusative", "DL"], "rows": [
        ["I", "me, mene", "mi, meni"], ["you", "te, tebe", "ti, tebi"], ["he", "ga, njega", "mu, njemu"], ["she", "ju, nju", "joj, njoj"],
        ["we", "nas", "nam, nama"], ["you", "vas", "vam, vama"], ["they", "ih, njih", "im, njima"], ["oneself", "se, sebe", "si, sebi"]]},
    "examples": ["Volim tebe, a ne njega.", "Kolač je za nju.", "I meni je hladno.", "Goran voli samo sebe."],
}, [
    S("Volim tebe, a ne njega.", "I love you, not him. (to a friend)", "mene", pick=("njega", ["njega", "ga", "njemu"]), alt=["Volim tebe, ne njega."], mean=("He loves you, not me. (to a friend)", "She loves you, not me. (to a friend)")),
    S("Ana čeka mene, a ne tebe.", "Ana is waiting for me, not you. (to a friend)", "mene", pick=("tebe", ["tebe", "te", "tebi"]), alt=["Ana čeka mene, ne tebe."], mean=["Ana is waiting for you, not me. (to a friend)"]),
    S("Goran voli samo nju.", "Goran loves only her.", "mene", pick=("nju", ["nju", "ju", "njoj"]), alt=["Goran samo nju voli.", "Samo nju voli Goran."], mean=["She loves only Goran."]),
    S("Vidim samo njega.", "I can only see him.", "mene", pick=("njega", ["njega", "ga", "njemu"]), alt=["Samo njega vidim."], mean=("Only he can see me.", "Only she can see me.")),
    S("Čekamo samo tebe.", "We're only waiting for you. (to a friend)", "mene", pick=("tebe", ["tebe", "te", "ti"]), alt=["Samo tebe čekamo."], mean=["You're only waiting for us. (to a friend)", "We're only waiting for Ana."]),
    S("Vidim Anu i tebe.", "I can see Ana and you. (to a friend)", "mene", bite=2, pick=("tebe", ["tebe", "te", "tebi"]), alt=["Vidim tebe i Anu."], mean=["Ana and you can see me. (to a friend)"]),
    S("Baka zove tebe i mene.", "Grandma is calling you and me. (to a friend)", "mene", bite=2, pick=("mene", ["mene", "me", "meni"]), alt=["Baka zove mene i tebe."], mean=["You and I are calling Grandma. (to a friend)"]),
    S("Fleka traži Ivana i nju.", "Fleka is looking for Ivan and her.", "mene", bite=2, pick=("nju", ["nju", "ju", "nje"]), alt=["Fleka traži nju i Ivana."], mean=["Ivan and she are looking for Fleka."]),
    S("Ana poznaje nas i njih.", "Ana knows us and them.", "mene", bite=2, pick=("njih", ["njih", "ih", "njima"]), alt=["Ana poznaje njih i nas."], mean=["We know Ana, and they do too."]),
    # za, kod, od
    S("Ovo je za tebe.", "This is for you. (to a friend)", "za-mene", pick=("tebe", ["tebe", "te", "tebi"]), mean=["This is from you. (to a friend)", "This is for him."]),
    S("Kolač je za nju.", "The cake is for her.", "za-mene", pick=("nju", ["nju", "ju", "nje"]), alt=["Torta je za nju."], mean=["The cake is from her."]),
    S("Poklon je za njega.", "The present is for him.", "za-mene", pick=("njega", ["njega", "ga", "njemu"]), mean=["The present is from him."]),
    S("Je li ovo za mene?", "Is this for me?", "za-mene", pick=("mene", ["mene", "me", "meni"]), mean=["Is this for her?", "Is this from me?"]),
    S("Kuham večeru za njih.", "I'm cooking supper for them.", "za-mene", pick=("njih", ["njih", "ih", "njima"]), alt=["Kuham im večeru.", "Kuham za njih večeru."], mean=["They're cooking supper for me."]),
    S("Imam dvije karte za vas.", "I have two tickets for you. (polite)", "za-mene", pick=("vas", ["vas", "vam", "vi"]), alt=["Imam za vas dvije karte."], mean=["You have two tickets for me. (polite)"]),
    S("Večeras smo kod nje.", "We're at her place tonight.", "za-mene", bite=2, pick=("nje", ["nje", "nju", "njoj"]), alt=["Kod nje smo večeras."], mean=["She's at our place tonight.", "We're at his place tonight."]),
    S("Ključ je kod mene.", "I have the key.", "za-mene", bite=2, pick=("mene", ["mene", "me", "meni"]), alt=["Imam ključ.", "Ja imam ključ."], mean=["The key is for me."]),
    S("To je pismo od njega.", "That's a letter from him.", "za-mene", bite=2, pick=("njega", ["njega", "ga", "njemu"]), mean=["That's a letter for him."]),
    S("Plačem zbog nje.", "I'm crying because of her.", "za-mene", bite=2, pick=("nje", ["nje", "nju", "njoj"]), mean=["She's crying because of me."], wrong=["nju", "za"]),
    S("Kod nas pada kiša.", "It's raining where we are.", "za-mene", bite=2, pick=("nas", ["nas", "nam", "nama"]), alt=["Pada kiša kod nas."], mean=("It's raining where they are.", "It's snowing where they are.")),
    # to whom
    S("Meni je hladno, a njemu nije.", "I'm cold, but he isn't.", "meni", pick=("njemu", ["njemu", "mu", "njega"]), alt=["Meni je hladno, ali njemu nije.", "Hladno mi je, ali njemu nije.", "Hladno mi je, a njemu nije."], mean=["He's cold, but I'm not."]),
    S("Meni je dosadno, a tebi nije.", "I'm bored, but you aren't. (to a friend)", "meni", pick=("Meni", ["Meni", "Mi", "Mene"]), alt=["Meni je dosadno, ali tebi nije.", "Dosadno mi je, ali tebi nije.", "Dosadno mi je, a tebi nije."], mean=["You're bored, but I'm not. (to a friend)", "I'm cold, but you aren't. (to a friend)"]),
    S("Dajem knjigu tebi, a ne njoj.", "I'm giving the book to you, not her. (to a friend)", "meni", pick=("njoj", ["njoj", "joj", "nju"]), alt=["Tebi dajem knjigu, a ne njoj.", "Dajem knjigu tebi, ne njoj."], mean=["I'm giving the book to her, not you. (to a friend)"]),
    S("Pišem Ani i njemu.", "I'm writing to Ana and him.", "meni", pick=("njemu", ["njemu", "mu", "njega"]), alt=["Pišem njemu i Ani."], mean=["Ana and he are writing to me."]),
    S("Baka pomaže tebi i meni.", "Grandma is helping you and me. (to a friend)", "meni", pick=("meni", ["meni", "mi", "mene"]), alt=["Baka pomaže meni i tebi."], mean=["You and I are helping Grandma. (to a friend)"]),
    S("Nama je lijepo, a njima nije.", "We're having a nice time, but they aren't.", "meni", bite=2, pick=("njima", ["njima", "im", "njih"]), alt=["Nama je lijepo, ali njima nije.", "Lijepo nam je, ali njima nije.", "Lijepo nam je, a njima nije."], mean=["They're having a nice time, but we aren't.", "We're hungry, but they aren't."]),
    S("Fleka pripada samo nama.", "Fleka belongs only to us.", "meni", bite=2, pick=("nama", ["nama", "nam", "nas"]), alt=["Fleka samo nama pripada."], mean=["Fleka loves only us.", "Fleka belongs only to them."]),
    S("Šaljem sliku samo vama.", "I'm sending the picture only to you. (polite)", "meni", bite=2, pick=("vama", ["vama", "vam", "vas"]), alt=["Samo vama šaljem sliku."], mean=["You're sending the picture only to me. (polite)", "I'm sending the picture only to them."]),
    S("Njima je vruće, a nama nije.", "They're hot, but we aren't.", "meni", bite=2, pick=("Njima", ["Njima", "Im", "Njih"]), alt=["Njima je vruće, ali nama nije.", "Vruće im je, ali nama nije.", "Vruće im je, a nama nije."], mean=["We're hot, but they aren't."]),
    # Me too
    S("I ja volim kavu.", "I like coffee too. (just like you)", "i-meni", pick=("I", ["I", "Ni", "Ne"]), alt=["Volim i ja kavu."], mean=["I don't like coffee either. (just like you)"]),
    S("I meni je hladno.", "I'm cold too.", "i-meni", pick=("meni", ["meni", "mi", "mene"]), alt=["Hladno je i meni."], mean=["I'm not cold either."]),
    S("I njoj je dosadno.", "She's bored too.", "i-meni", pick=("njoj", ["njoj", "joj", "nju"]), alt=["Dosadno je i njoj."], mean=["She isn't bored either.", "He's bored too."]),
    S("Volim čaj, a ti?", "I like tea, and you? (to a friend)", "i-meni", pick=("ti", ["ti", "tebi", "tebe"]), mean=["You like tea, and I do too. (to a friend)"],
      ask=[("You like tea too. Choose the answer.", ["I ja.", "I meni."], "I ja.", "The question was **a ti**, so you answer with **ja**.")]),
    S("Hladno mi je, a tebi?", "I'm cold, and you? (to a friend)", "i-meni", pick=("tebi", ["tebi", "ti", "tebe"]), mean=["Are you cold? (to a friend)"],
      ask=[("You're cold too. Choose the answer.", ["I meni.", "I ja."], "I meni.", "The question was **a tebi**, so you answer with **meni**.")]),
    S("Ni ja ne volim ribu.", "I don't like fish either. (just like you)", "i-meni", bite=2, pick=("Ni", ["Ni", "I", "Ne"]), mean=["I like fish too. (just like you)"]),
    S("Ni meni nije hladno.", "I'm not cold either.", "i-meni", bite=2, pick=("meni", ["meni", "mi", "ja"]), mean=["I'm cold too."]),
    S("Ni Ana ne zna plivati.", "Ana can't swim either.", "i-meni", bite=2, pick=("Ni", ["Ni", "I", "Ne"]), mean=["Ana can swim too.", "Ana can't cook either."]),
    S("Ni njemu se ne sviđa film.", "He doesn't like the movie either.", "i-meni", bite=2, pick=("njemu", ["njemu", "njega", "mu"]), alt=["Ni njemu se film ne sviđa.", "Film se ne sviđa ni njemu.", "Ne sviđa mu se ni film."], mean=("He likes the movie too.", "She likes the movie too.")),
    S("Nije mi dosadno, a tebi?", "I'm not bored, and you? (to a friend)", "i-meni", bite=2, pick=("tebi", ["tebi", "ti", "tebe"]), alt=["Meni nije dosadno, a tebi?"], mean=("Aren't you bored? (to a friend)", "Aren't you cold? (to a friend)"),
      ask=[("You aren't bored either. Choose the answer.", ["Ni meni.", "I meni.", "Ni ja."], "Ni meni.", "There's a not, so **ni**. And the question was a tebi, so **meni**.")]),
    # sebe
    S("Goran voli samo sebe.", "Goran loves only himself.", "sebe", pick=("sebe", ["sebe", "se", "sebi"]), mean=["Goran loves only her.", "Goran washes only himself."]),
    S("Kuham ručak za sebe.", "I'm cooking lunch for myself.", "sebe", pick=("sebe", ["sebe", "se", "sebi"]), alt=["Kuham sebi ručak.", "Kuham za sebe ručak.", "Kuham si ručak."], mean=["I'm cooking lunch for you. (to a friend)", "I'm cooking supper for myself."]),
    S("Moj brat radi za sebe.", "My brother works for himself.", "sebe", pick=("sebe", ["sebe", "se", "njega"]), mean=["My brother works for me."]),
    S("Ana se smije sebi.", "Ana is laughing at herself.", "sebe", pick=("sebi", ["sebi", "sebe", "njoj"]), mean=["Ana is laughing at her friend.", "Ana is smiling at him."]),
    S("Pišem sebi poruku.", "I'm writing myself a message.", "sebe", pick=("sebi", ["sebi", "sebe", "se"]), alt=["Pišem si poruku.", "Pišem poruku sebi."], mean=["He's writing me a message."]),
    S("Imaš li telefon kod sebe?", "Do you have your phone on you? (to a friend)", "sebe", pick=("sebe", ["sebe", "sebi", "tebe"]), alt=["Imaš li svoj telefon kod sebe?"], mean=["Do you have a phone at home? (to a friend)", "Do you have your key on you? (to a friend)"]),
    S("Nemam ključ kod sebe.", "I don't have the key on me.", "sebe", pick=("kod", ["kod", "za", "od"]), mean=["The key isn't for me.", "I don't have any money on me."]),
    # Practice
    X("Meni jednu kavu, molim.", "A coffee for me, please.", "meni", pick=("Meni", ["Meni", "Mi"]), alt=["Jednu kavu za mene, molim.", "Meni kavu, molim.", "Za mene jednu kavu, molim.", "Kavu za mene, molim."], mean=["A coffee for her, please.", "A tea for me, please."]),
    X("Ovaj krevet je samo za mene.", "This bed is only for me.", "za-mene mene", pick=("mene", ["mene", "me"]), alt=["Ovaj je krevet samo za mene."], mean=("Only this bed is mine.", "Only this room is mine.")),
    X("Je li Ana kod tebe?", "Is Ana at your place? (to a friend)", "za-mene", bite=2, pick=("tebe", ["tebe", "tebi"]), mean=["Are you at Ana's place? (to a friend)"]),
    X("Fleka se boji samo nje.", "Fleka is only afraid of her.", "za-mene mene", bite=2, pick=("nje", ["nje", "nju"]), alt=["Fleka se samo nje boji."], mean=("Only she is afraid of Fleka.", "Only he is afraid of Fleka."),
      note="bojati se takes the genitive, so *her* is **nje** here as well."),
    X("I Goran zna kuhati.", "Goran can cook too.", "i-meni", pick=("kuhati", ["kuhati", "kuha"]), alt=["Goran zna i kuhati."], mean=["Goran can't cook either.", "Goran can swim too."]),
    X("I nama se sviđa hotel.", "We like the hotel too.", "i-meni", pick=("nama", ["nama", "nam"]), alt=["I nama se hotel sviđa.", "Hotel se sviđa i nama.", "Sviđa nam se i hotel."], mean=["We don't like the hotel either.", "They like the hotel too."]),
    X("Tko večeras dolazi kod nas?", "Who's coming to our place tonight?", "za-mene", bite=2, pick=("nas", ["nas", "nama"]), alt=["Tko dolazi kod nas večeras?", "Tko nam dolazi večeras?", "Tko nam večeras dolazi?"], mean=("Whose place are we going to tonight?", "Whose place are we going to tomorrow?")),
    X("Tata pjeva samo za nas.", "Dad is singing only for us.", "za-mene mene", pick=("nas", ["nas", "nam"]), alt=["Tata samo za nas pjeva."], mean=["We're singing only for Dad.", "Dad is singing only for her."]),
], Story("Za koga je torta?", "Who is the cake for?",
    L("baka", "Evo torte!", "Here's a cake!"),
    L("ivan", "Je li torta za mene, baka?", "Is the cake for me, Grandma?"),
    L("baka", "Nije za tebe. Ana ima rođendan!", "It's not for you. It's Ana's birthday!",
      ask=("Who is the cake for?", ["Ana", "Ivan"], "Ana", "Nije za **tebe**, she tells Ivan. It's Ana's birthday.")),
    L("ana", "Hvala, baka! Ova torta mi se sviđa.", "Thanks, Grandma! I like this cake."),
    L("ivan", "Sviđa se i meni.", "I like it too."),
    L("ana", "Dobro. Torta je za nas. I za baku!", "All right. The cake is for us. And for Grandma!"),
    L("baka", "Gdje je Fleka?", "Where's Fleka?"),
    L("ana", "Kod mene u sobi. On ima tortu samo za sebe!", "In my room. He has a cake all to himself!",
      ask=("How much of his cake does Fleka share?", ["nothing", "half of it"], "nothing", "**samo za sebe**: only for himself.")),
    L(None, "Baka je pekla dvije torte, jednu za njih i jednu za Fleku.", "Grandma baked two cakes, one for them and one for Fleka."),
))

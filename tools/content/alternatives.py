"""Other correct answers to the translation and sentence-builder items.

A correct answer that Fleka rejects does more harm than a missing exercise: it teaches the wrong thing
and lands in the error log. The sentence itself, free word order (AnswerChecker) and missing diacritics
are already accepted; this module adds what they don't cover:

- ALSO: hand-written alternatives, mostly the other places a little word like se or je can go.
- SWAPS: words with an equally good twin (kad for kada), applied to every accepted answer.
- wider(): what else says the same English: tu for here, at four or at four o'clock, a glass or one glass.
- subject(): the same sentence with its pronoun said (Sutra idem -> Ja sutra idem).
"""
import re

ALSO = {
    # EC 1-4
    "cura": ["djevojka", "djevojčica"],
    "novac": ["novci"],
    "Trebam čašu.": ["Treba mi čaša."],
    "Što trebaš?": ["Što ti treba?"],
    "Možda trebam vodu.": ["Možda mi treba voda."],
    "Nemam šalicu, trebam čašu.": ["Nemam šalicu, treba mi čaša."],
    "Tata opet čeka sestru.": ["Tata opet čeka moju sestru."],
    "Goran uči.": ["Goran studira."],
    "Učim.": ["Studiram."],
    "Goran još plače.": ["Goran još uvijek plače."],
    "Još spavam.": ["Još uvijek spavam.", "Ja još uvijek spavam."],
    "Ivan čeka baku.": ["Ivan čeka svoju baku."],
    "Čekam sestru.": ["Čekam moju sestru."],
    "Goran čeka tatu.": ["Goran čeka svog tatu.", "Goran čeka svojeg tatu."],
    "Što radiš?": ["Što ti radiš?"],
    # The -m already says I, as the card in EC 2 explains.
    "Ja čitam, Ana spava.": ["Čitam, Ana spava.", "Čitam, a Ana spava."],
    "Ja kuham, Marko uči.": ["Kuham, Marko uči.", "Kuham, a Marko uči."],
    "Ja pjevam, on spava.": ["Pjevam, on spava.", "Pjevam, a on spava."],
    "Skoro nikad ne pijem kavu.": ["Ja skoro nikad ne pijem kavu."],
    "Ivan stalno jede.": ["Ivan jede cijelo vrijeme."],
    # EC 5-6
    "Goran treba pivo.": ["Goranu treba pivo."],
    "Trebam kruh i mlijeko.": ["Trebaju mi kruh i mlijeko.", "Trebam mlijeko i kruh."],
    "Ivan čeka brata.": ["Ivan čeka svog brata.", "Ivan čeka svojeg brata."],
    "Tražim psa.": ["Tražim mog psa."],
    "Ne poznajem Krunu.": ["Ne poznajem Kruna."],
    "Goran ide van.": ["Goran izlazi."],
    "Sljedeći tjedan putujemo na Brač.": ["Idući tjedan putujemo na Brač.", "Sljedećeg tjedna putujemo na Brač."],
    # EC 7: the place of se
    "Ne brijem se.": ["Ja se ne brijem."],
    "Danas se brijem.": ["Brijem se danas.", "Ja se danas brijem.", "Ja se brijem danas."],
    "Ana se često pere.": ["Ana se pere često.", "Često se Ana pere."],
    "Skoro nikad se ne brijem.": ["Skoro se nikad ne brijem.", "Ja se skoro nikad ne brijem."],
    "Zovem se Goran.": ["Moje ime je Goran.", "Moje je ime Goran.", "Ime mi je Goran."],
    "Ona se zove Ivana.": ["Zove se Ivana.", "Njezino ime je Ivana.", "Njeno ime je Ivana.", "Ime joj je Ivana."],
    "Ne zabavljam se.": ["Ja se ne zabavljam."],
    "Zabavljamo se.": ["Zabavno nam je."],
    "Zabavno nam je.": ["Zabavljamo se."],
    "Sutra se vraćam.": ["Vraćam se sutra.", "Ja se sutra vraćam.", "Ja se vraćam sutra."],
    # EC 8: the place of je
    "Danas je malo hladno.": ["Danas je pomalo hladno.", "Malo je hladno danas."],
    "Vruće je, trebam vodu.": ["Vruće je, treba mi voda."],
    "Jako puše vjetar.": ["Puše jak vjetar."],
    "Danas je hladno.": ["Hladno je danas."],
    "Danas je lijepo, idemo na plažu.": ["Lijepo je danas, idemo na plažu."],
    "Sunčano je.": ["Sja sunce.", "Sunce sja."],
    "Danas je sunčano.": ["Sunčano je danas.", "Danas sja sunce.", "Sunce danas sja."],
    "Danas je oblačno.": ["Oblačno je danas."],
    "Danas je jako hladno.": ["Jako je hladno danas."],
    "Malo je hladno.": ["Pomalo je hladno."],
    "Prevruće je.": ["Previše je vruće."],
    "Užasno je dosadno.": ["Strašno je dosadno."],
    "Ovdje je toplo.": ["Toplo je ovdje."],
    "Vani je oblačno.": ["Oblačno je vani."],
    "Tamo je dosadno.": ["Dosadno je tamo."],
    "Unutra je toplo.": ["Toplo je unutra."],
    "Jako pada.": ["Jako pada kiša.", "Pada jaka kiša.", "Lije kiša."],
    "Malo pada.": ["Malo pada kiša.", "Rominja."],
    # EC 9
    "Film je u osam.": ["Film počinje u osam."],
    "Vlak odlazi u šest i deset.": ["Vlak odlazi u šest deset.", "Vlak ide u šest i deset."],
    "Tata odlazi na posao u sedam.": ["Tata ide na posao u sedam."],
    "Brod dolazi u tri i pol.": ["Brod dolazi u pola četiri.", "Brod dolazi u tri i trideset."],
    "Vlak dolazi u tri i dvadeset.": ["Vlak dolazi u tri dvadeset."],
    "Ana se vraća u četiri.": ["Ana se u četiri vraća.", "U četiri se Ana vraća."],
    "Danas je srijeda.": ["Srijeda je danas."],
    "U srijedu se vraćamo u Zagreb.": ["Vraćamo se u Zagreb u srijedu.", "Vraćamo se u srijedu u Zagreb.",
                                       "Mi se u srijedu vraćamo u Zagreb.", "Mi se vraćamo u Zagreb u srijedu."],
    # EC 10-11
    "Trebam novi stol.": ["Treba mi novi stol."],
    "Auto je preskup.": ["Auto je previše skup."],
    "Zdrava je.": ["Ona je zdrava."],
    "Visoka je.": ["Ona je visoka."],
    "Visok je.": ["On je visok."],
    "Nova kuća je velika.": ["Nova je kuća velika."],
    "Restoran nije preskup.": ["Restoran nije previše skup."],
    "Vino je preskupo.": ["Vino je previše skupo."],
    "Pas loše vidi.": ["Pas ne vidi dobro."],
    "Goran kuha odlično.": ["Goran kuha jako dobro.", "Goran kuha stvarno dobro."],
    "Ivan vozi sporo.": ["Ivan vozi polako."],
    "Ivan puno radi.": ["Ivan mnogo radi."],
    # Two words for cake: both fit all of these.
    "Torta je slatka.": ["Kolač je sladak."],
    "Baka daje Ivanu kolač.": ["Baka daje Ivanu tortu."],
    "Ivan daje baki kolač.": ["Ivan daje baki tortu."],
    "Bakin kolač je odličan.": ["Bakina torta je odlična.", "Bakina je torta odlična."],
    "Baka nam peče kolač.": ["Baka nam peče tortu."],
    "Baka im daje kolač.": ["Baka im daje tortu."],
    "Baka je pekla kolač.": ["Baka je pekla tortu."],
    "Baka nam je pekla kolač.": ["Baka nam je pekla tortu."],
    "Tko je jeo moj kolač?": ["Tko je jeo moju tortu?"],
    "Kolači su slatki.": ["Torte su slatke."],
    "Baka peče kolače.": ["Baka peče torte."],
    "Ovi kolači su dobri.": ["Ove torte su dobre.", "Ove su torte dobre."],
    "Fleka jede tri kolača.": ["Fleka jede tri torte."],
    # EC 12
    "Pivo, molim Vas.": ["Jedno pivo, molim Vas.", "Pivo, molim.", "Jedno pivo, molim.", "Molim Vas pivo.", "Molim Vas jedno pivo.",
                         "Molim jedno pivo."],
    "Čaj i vodu, molim Vas.": ["Čaj i vodu, molim.", "Jedan čaj i jednu vodu, molim Vas.", "Jedan čaj i jednu vodu, molim.",
                               "Molim Vas čaj i vodu.", "Molim čaj i vodu."],
    "Bok, Ana!": ["Zdravo, Ana!", "Bog, Ana!"],
    "Do viđenja!": ["Doviđenja!"],
    "Sretan put!": ["Ugodan put!"],
    "Kamo ideš?": ["Kamo ti ideš?"],
    "Kamo idete?": ["Kamo vi idete?"],
    "Što pijete?": ["Što Vi pijete?"],
    "Dobro, hvala.": ["Dobro sam, hvala."],
    "A kako si ti?": ["Kako si ti?", "I kako si ti?", "A ti?"],
    "Dobro je.": ["Ona je dobro."],
    "Kako se zoveš?": ["Kako ti je ime?", "Kako se ti zoveš?"],
    "Kako se zovete?": ["Kako Vam je ime?", "Kako se Vi zovete?"],
    "Zovem se Ivana.": ["Moje ime je Ivana.", "Moje je ime Ivana.", "Ime mi je Ivana."],
    "Jednu kavu, molim Vas.": ["Jednu kavu, molim.", "Kavu, molim Vas.", "Kavu, molim.", "Molim Vas jednu kavu.",
                               "Molim Vas kavu.", "Molim jednu kavu."],
    "Čašu vode, molim te.": ["Čašu vode, molim.", "Molim te čašu vode.", "Molim čašu vode."],
    "Kartu za Split, molim Vas.": ["Jednu kartu za Split, molim Vas.", "Kartu za Split, molim.",
                                   "Jednu kartu za Split, molim.", "Molim Vas kartu za Split.",
                                   "Molim Vas jednu kartu za Split."],
    "Hvala lijepo!": ["Hvala lijepa!", "Lijepo hvala!", "Lijepa hvala!", "Puno hvala!", "Hvala puno!"],
    "Dobro došli u Hrvatsku!": ["Dobrodošli u Hrvatsku!"],
    # EC 13: the place of me, te, ga and the forms of biti
    "Ne vidim te.": ["Ja te ne vidim.", "Ne mogu te vidjeti."],
    "Volim ju.": ["Volim je.", "Ja ju volim.", "Ja je volim."],
    "Čitam ju.": ["Čitam je.", "Ja ju čitam.", "Ja je čitam."],
    "Jedem ju.": ["Jedem je.", "Ja ju jedem.", "Ja je jedem."],
    "Ona ga ne poznaje.": ["Ne poznaje ga."],
    "Mi smo Ana i Ivan.": ["Mi smo Ivan i Ana."],
    "Ana je profesorica.": ["Ana je učiteljica.", "Ana je nastavnica."],
    "Ana nije profesorica.": ["Ana nije učiteljica.", "Ana nije nastavnica."],
    "Vi ste profesorica.": ["Vi ste učiteljica.", "Vi ste nastavnica.", "Profesorica ste."],
    "Vi niste profesor.": ["Niste profesor.", "Vi niste učitelj.", "Niste učitelj.", "Vi niste nastavnik.", "Niste nastavnik."],
    "Umorna si.": ["Ti si umorna."],
    "Umorni smo.": ["Mi smo umorni."],
    "Umorne smo.": ["Mi smo umorne."],
    "Gladni ste.": ["Vi ste gladni."],
    "Uopće nisam umorna.": ["Ja uopće nisam umorna."],
    "Dobro sam.": ["Ja sam dobro."],
    "Ne vidim ju.": ["Ne vidim je."],
    "Puno radim.": ["Mnogo radim."],
    "Puno radi.": ["Mnogo radi."],
    # EC 14
    "Puno jede.": ["Mnogo jede."],
    "Moje pivo je hladno.": ["Moje je pivo hladno."],
    "Ana je moja cura.": ["Ana je moja djevojka."],
    "Marko je moj dečko.": ["Marko je moj momak."],
    # EC 15-16
    "Goran je na putu.": ["Goran je na putovanju."],
    "Baka je na odmoru.": ["Baka je na godišnjem.", "Baka je na godišnjem odmoru."],
    "Nogomet je na televiziji.": ["Nogomet je na TV-u.", "Na TV-u je nogomet."],
    "Mama je na telefonu.": ["Mama telefonira."],
    "Vraćam Ani knjigu.": ["Vraćam knjigu Ani."],
    "Šaljem sestri poruku.": ["Šaljem mojoj sestri poruku."],
    "Pišem pismo profesoru.": ["Pišem pismo svom profesoru.", "Pišem pismo mom profesoru.", "Pišem pismo profesorici.", "Pišem profesorici pismo.", "Pišem pismo svojoj profesorici."],
    # EC 18-19
    "Preskupa je.": ["Previše je skupa."],
    "Gdje je moj telefon?": ["Gdje mi je telefon?"],
    "Kako se zove tvoj pas?": ["Kako se tvoj pas zove?", "Kako ti se zove pas?"],
    "To sam ja.": ["Ja sam."],
    "To smo mi.": ["Mi smo."],
    "Goran želi onu crvenu jaknu.": ["Goran bi želio onu crvenu jaknu.", "Goran bi htio onu crvenu jaknu."],
    # EC 20: English has more than one way to say these, and so does Croatian.
    "Spavam kod brata.": ["Spavam kod mog brata."],
    "Ključ je kod Ane.": ["Ana ima ključ."],
    "Telefon je kod mame.": ["Mama ima telefon."],
    "Torba je kod Gorana.": ["Goran ima torbu."],
    "Auto je kod mog brata.": ["Moj brat ima auto."],
    "Zbog kiše smo doma.": ["Kod kuće smo zbog kiše.", "Mi smo kod kuće zbog kiše."],
    "Auto moje sestre je crven.": ["Sestrin auto je crven."],
    "Kuća moje bake je stara.": ["Bakina kuća je stara."],
    "To je torba moje mame.": ["To je mamina torba."],
    "Pas moje sestre voli ribu.": ["Sestrin pas voli ribu."],
    "Pas mog susjeda uvijek pjeva.": ["Susjedov pas uvijek pjeva."],
    "To je auto mog prijatelja.": ["To je prijateljev auto."],
    # EC 23
    "Danas se osjećam loše.": ["Danas se loše osjećam."],
    "Goran ide na nogomet.": ["Goran ide na utakmicu.", "Goran ide na nogometnu utakmicu."],
    "Vlak dolazi tek u osam.": ["Vlak ne dolazi do osam."],
    "Vidimo se sutra!": ["Do sutra!"],
    "Mama, to sam ja!": ["Mama, ja sam!"],
    # To Ana's place, as in EC 16: Idem zubaru.
    "Idemo u Aninu kuću.": ["Idemo Ani.", "Idemo k Ani.", "Idemo kod Ane.", "Idemo Ani kući."],
    "Hvala Vam na pomoći!": ["Hvala Vam za pomoć!", "Hvala Vam na Vašoj pomoći!", "Hvala Vam za Vašu pomoć!"],
    "Hladno mi je.": ["Zima mi je."],
    "Loše mi je.": ["Osjećam se loše.", "Loše se osjećam.", "Muka mi je."],
    "Ani je loše.": ["Ana se osjeća loše.", "Ana se loše osjeća.", "Ani je muka."],
    "Baka je bolesna i loše joj je.": ["Baka je bolesna i osjeća se loše.", "Baka je bolesna i loše se osjeća.", "Baka je bolesna i muka joj je."],
    # Whose pocket it is: the owner as to me.
    "Ključ je u džepu.": ["Ključ mi je u džepu."],
    "Ključ je u mojoj torbi.": ["Ključ mi je u torbi."],
    "Telefon je u mom autu.": ["Telefon mi je u autu."],
    # EC 22: not being here is also being not here.
    "Nema ih.": ["Nisu ovdje.", "Oni nisu ovdje."],
    "Danas je nema.": ["Danas nije ovdje.", "Nije danas ovdje."],
    "Pas mu pripada.": ["Pas pripada njemu."],
    # EC 26
    "Je li to tvoj pas?": ["Je li ono tvoj pas?"],
    "Je li ovaj vlak za Split?": ["Je li ovo vlak za Split?", "Da li je ovo vlak za Split?", "Je li to vlak za Split?"],
    "Tko je bio ovdje?": ["Tko je ovdje bio?"],
    # EC 28: the everyday question for the same thing.
    "Zbog čega plačeš?": ["Zašto plačeš?"],
    # EC 25-29: te is those here, so it stays in its place.
    "Ne znam te riječi.": ["Ja ne znam te riječi."],
    "Ne poznajem te ljude.": ["Ja ne poznajem te ljude."],
    # Right answers a learner can give that were refused (learner review, Dec 2026).
    "Nedostaje mu njegov pas.": ["Pas mu nedostaje."],
    "Kako se osjećaš?": ["Kako ti je?"],
    "Dokad danas radiš?": ["Do kada danas radiš?", "Do kada radiš danas?"],
    "Dokad ste ovdje?": ["Do kada ste ovdje?"],
    "Jeste li umorni?": ["Jeste li vi umorni?"],
    "Čije su ove cipele?": ["Čije su ovo cipele?"],
    "Čekamo samo tebe.": ["Samo te čekamo.", "Samo tebe čekamo."],
    "Volim ljubavne filmove.": ["Sviđaju mi se ljubavni filmovi."],
    "Djetetu je lijepo na plaži.": ["Dijete se lijepo zabavlja na plaži."],
    "Jeste li sami?": ["Jeste li vi sami?"],
    "Ana se smije sebi.": ["Ana se smije samoj sebi."],
    "Više nisam na poslu, doma sam.": ["Nisam više na poslu, doma sam.", "Nisam više na poslu, ja sam doma."],
    "Idem u staru školu, moj brat je u novoj školi.": ["Ja idem u staru školu, a moj brat je u novoj školi."],
    "Učim hrvatski jer moja baka živi u Hrvatskoj.": ["Učim hrvatski jer mi baka živi u Hrvatskoj."],
    "Što želiš, ovu majicu ili onu?": ["Što želiš, ovu majicu ili tu?"],
    "Njegov auto je spor, ali on brzo vozi.": ["Njegov auto je spor, ali on vozi brzo.", "Njegov je auto spor, ali on brzo vozi."],
    "Naš pas je velik, ali se boji vode.": ["Naš pas je velik, ali on se boji vode."],
    "Zbog snijega vlak vozi do Rijeke.": ["Zbog snijega vlak ide do Rijeke.", "Vlak zbog snijega ide do Rijeke.", "Vlak ide do Rijeke zbog snijega."],
    "Goran je kod zubara do tri.": ["Goran je do tri kod zubara."],
    "Na plaži im nikad nije dosadno.": ["Nije im nikad dosadno na plaži."],
    "Hladno mi je jer nemam jaknu.": ["Meni je hladno jer nemam jaknu."],
    "Na poslu mi je bilo dosadno.": ["Dosadno mi je bilo na poslu."],
    "Bili smo na plaži, ali nismo plivali.": ["Bili smo na plaži, ali se nismo kupali."],
    "Moje naočale su bile u torbi.": ["Naočale su mi bile u torbi."],
    "Boli me ruka i ne pišem.": ["Ruka me boli i ne pišem."],
    "Boljela me je glava, ali sam radio.": ["Boljela me glava, ali sam radio.", "Boljela me glava, ali radio sam."],
    "Fleka ima male noge, ali velike uši.": ["Fleka ima male noge, a velike uši."],
    "Naša soba je na prvom katu.": ["Soba nam je na prvom katu."],
    "Gdje je moja četka za kosu?": ["Gdje mi je četka za kosu?"],
    "Baka kuha juhu od morske ribe.": ["Baka radi juhu od morske ribe."],
}

# One-word twins. Each pair is tried on every answer that has the first word.
SWAPS = [("kada", "kad"), ("nikad", "nikada"), ("jako", "vrlo"), ("skoro", "gotovo"), ("stvarno", "zaista"),
         ("dosta", "prilično"), ("prilično", "dosta"), ("strašno", "užasno"), ("auto", "automobil"), ("autu", "automobilu"),
         ("auta", "automobila"), ("centru", "središtu"),
         ("televiziju", "TV"), ("što", "šta"), ("opet", "ponovno"), ("opet", "ponovo"), ("još", "još uvijek"),
         ("mom", "mojem"), ("mog", "mojeg"), ("tvom", "tvojem"), ("tvog", "tvojeg"), ("svom", "svojem"), ("svog", "svojeg"),
         ("kome", "komu"), ("njezin", "njen"), ("njezina", "njena"), ("njezino", "njeno"), ("njezinu", "njenu"), ("njezinog", "njenog"),
         ("zadnji", "posljednji"), ("zadnja", "posljednja"), ("zadnjem", "posljednjem"), ("avionom", "zrakoplovom")]
# Where a twin would change the meaning or sound wrong.
KEEP = {("Jako pada.", "jako"), ("Jako pada kiša.", "jako"), ("Jako puše vjetar.", "jako"), ("Vjetar jako puše.", "jako"),
        ("Jako puše.", "jako")}

HOURS = {"jedan": "sat", **dict.fromkeys(("dva", "tri", "četiri"), "sata"),
         **dict.fromkeys(("pet", "šest", "sedam", "osam", "devet", "deset", "jedanaest", "dvanaest"), "sati")}
ENGLISH_HOURS = "one|two|three|four|five|six|seven|eight|nine|ten|eleven|twelve"
RESIDE = {"živim": "stanujem", "živiš": "stanuješ", "živi": "stanuje", "živimo": "stanujemo", "živite": "stanujete", "žive": "stanuju"}
WANT = {"želim": "hoću", "želiš": "hoćeš", "želi": "hoće", "želimo": "hoćemo", "želite": "hoćete", "žele": "hoće"}
THAT = {"taj": "onaj", "ta": "ona", "to": "ono", "tu": "onu", "tog": "onog", "toj": "onoj", "tom": "onom"}
WHOSE = {"i": "taj", "a": "ta", "e": "to"}
FAMILY = "dečko|momak|cura|djevojka|brat|sestra|prijatelj|prijateljica|susjed|susjeda|teta|tata|mama|baka"
COUNTRIES = "Hrvatskoj|Njemačkoj|Italiji|Austriji|Francuskoj|Engleskoj|Americi"
# (what the English has to say, the Croatian it can stand for, what does the job as well)
WIDER = [
    (r"\bhere\b", r"\bovdje\b", lambda m: "tu"),
    (rf"\b(at|until|till|around|about|early as) (exactly )?({ENGLISH_HOURS})\b",
     rf"\b(u|oko|do) ({'|'.join(HOURS)})(?=[.,?!]| se\b)", lambda m: f"{m[0]} {HOURS[m[2].lower()]}"),
    (r"\blives? (in|on|at)\b", rf"\b({'|'.join(RESIDE)})(?= (u|na) (?!{COUNTRIES}))", lambda m: RESIDE[m[0].lower()]),
    (r"\btickets? to Split\b", r"\bza Split\b", lambda m: "do Splita"),
    (r"\barrives?\b", r"\bdolazi\b", lambda m: "stiže"),
    (r"\b(go|goes|going|coming back)\b.*\bhome\b", r"\bkući\b", lambda m: "doma"),
    (r"\b(go|goes|going|coming back)\b.*\bhome\b", r"\bdoma\b", lambda m: "kući"),
    (r"\bat home\b", r"\bdoma\b", lambda m: "kod kuće"),
    (r"\bat home\b", r"\bkod kuće\b", lambda m: "doma"),
    (r"\bafter \w", r"\bposlije(?= \w)", lambda m: "nakon"),
    (r"\ba (glass|cup) of\b", r"(?<!jednu )\b(čašu|šalicu)\b", lambda m: f"jednu {m[0].lower()}"),
    (r"\bplease\b(?!.*to a friend)", r"(?<=, )molim(?=[.!])", lambda m: "molim Vas"),
    (r"\bplease\b(?!.*to a friend)", r"^Molim(?! Vas| te)", lambda m: "Molim Vas"),
    (r"\b(trains?|bus(es)?|ships?) \w+ (going )?to\b", r"\bid(e|u)\b", lambda m: "vozi" if m[1] == "e" else "voze"),
    (r"^Whose .*\bthat\b", r"^(Čij[aei]) je to (?=\w+\?)", lambda m: f"{m[1]} je {WHOSE[m[1][-1]]} "),
    # The helper may stay away after me and te: Ana me čekala.
    (r"", r"\b(me|te) je (?=\w+(o|la|lo)\b)", lambda m: f"{m[1]} "),
    (r"\bwants?\b", rf"\b({'|'.join(WANT)})\b", lambda m: WANT[m[0].lower()]),
    (r"\bthat\b(?!.*over there)", rf"\b({'|'.join(THAT)})(?= \w)(?! (radi|sam|smo|ne)\b)", lambda m: THAT[m[0].lower()]),
    (r"\buntil noon\b", r"\bdo podneva\b", lambda m: "do podne"),
    (r"\bat least\b", r"\bbar\b", lambda m: "barem"),
    (r"\bat least\b", r"\bbar\b", lambda m: "najmanje"),
    (r"\bphone\b", r"\btelefon\b", lambda m: "mobitel"),
    (r"^Thanks for\b", r"^Hvala (?=na |za )", lambda m: "Hvala ti "),
    (r"^Thanks for\b(?!.*Mom)", r"^Hvala (?=na |za )", lambda m: "Hvala Vam "),
    # EC 26: in everyday speech, only the voice goes up.
    (r"^Is that\b", r"^Je li (to|ono)\b", lambda m: f"{m[1]} je"),
    (r"\bin (English|German|Croatian)\b", r"\bna (engleskom|njemačkom|hrvatskom)\b", lambda m: f"{m[0]} jeziku"),
    (r"\bmy\b", rf"\bje moj(?:a|e)? ({FAMILY})(?=\.)", lambda m: f"mi je {m[1]}"),
    (r"", r"\bju\b(?!.*\bje\b)(?<!\bje ju)", lambda m: "je"),
]


def wider(answers, en):
    """These answers, and what else says the same English."""
    out = list(answers)
    for said, a, b in WIDER:
        if not re.search(said, en, re.IGNORECASE):
            continue
        for text in list(out):
            new = re.sub(a, lambda m: b(m)[0].upper() + b(m)[1:] if m[0][0].isupper() else b(m), text, count=1, flags=re.IGNORECASE)
            if new not in out:
                out.append(new)
    return out


PERSON = {"pres-1": "Ja", "pres-2": "Ti", "pres-1pl": "Mi", "pres-2pl": "Vi"}
QUESTION = {"što", "šta", "tko", "koga", "kome", "zašto", "kamo", "gdje", "kada", "kad", "kako", "koliko", "kakvo", "čiji", "čija", "čije"}
SECOND = {"se", "me", "te", "ga", "ju", "je", "nas", "vas", "ih", "mu", "joj", "nam", "vam", "im", "sam", "si", "smo", "ste", "mi", "ti", "ja", "vi", "on", "ona"}
FUSED = {"nemam": "Ja", "nemamo": "Mi", "nisam": "Ja", "nismo": "Mi", "znam": "Ja"}
WORD = re.compile(r"[^\W\d_]+")


def swap(text, a, b):
    """The sentence with word a replaced by b, keeping a capital; None if a isn't there."""
    m = re.search(rf"(?<![^\W\d_]){re.escape(a)}(?![^\W\d_])", text, re.IGNORECASE)
    if not m:
        return None
    new = b[0].upper() + b[1:] if m.group(0)[0].isupper() else b
    return text[:m.start()] + new + text[m.end():]


def subject(text, tag_of):
    """The sentence with its left-out subject in front. Only where no little word has to move."""
    words = [w.lower() for w in WORD.findall(text)]
    # "Kavu, molim" and "Ne mogu te vidjeti" don't take a pronoun in front.
    if not words or words[0] in QUESTION or "molim" in words or any(w in SECOND for w in words):
        return None
    for w in words:
        who = FUSED.get(w) or PERSON.get(tag_of(w))
        if who:
            return f"{who} {text[0].lower()}{text[1:]}"
    return None


def extra(hr, answers, tag_of):
    """Everything else to accept as a translation of hr, beyond the answers given."""
    out = list(answers)
    for text in list(out):
        # Not in "Od koga je to pismo?" or "Da, imam.": the pronoun can't just go in front there.
        plain = not re.match(r"(Da|Ne)[ ,]*,|Da ", text) and not re.search(r"\b(li|koga|čega|kim|čime)\b", text, re.IGNORECASE)
        said = subject(text, tag_of) if plain else None
        if said:
            out.append(said)
    # I'd like: the polite conditional is as good as želim.
    for text in list(out):
        if text.startswith("Želim "):
            out += [f"{polite} bih {text[6:]}" for polite in ("Želio", "Željela", "Htio", "Htjela")]
    return swaps(out, tag_of)


def swaps(answers, tag_of):
    """These answers, and each of them with a word's twin."""
    out = list(answers)
    for a, b in SWAPS:
        for text in list(out):
            # Vrlo is only for how something is, jako also for how hard it snows. And zato što stays zato što.
            after = re.search(r"\bjako(?: (\w+))?", text, re.IGNORECASE) if a == "jako" else None
            if after and (not after[1] or str(tag_of(after[1])).startswith("pres")) or a == "što" and "zato što" in text.lower():
                continue
            if (text, a) in KEEP or (a == "još" and re.search(r"\bjoš (jed(an|n)|dv|tri|četiri)", text, re.IGNORECASE)):
                continue
            new = swap(text, a, b)
            if new and new not in out:
                out.append(new)
    return out

"""EC 1: the letters. Words are picked so that most of them come back in the next chapters."""
from fleka import (M, BITE, P, Q, S, T, X, chapter, means, noun_a, noun_alive, noun_thing, phrases)

for lemma, a, g, dl in [
    ("čaša", "čašu", "čaše", "čaši"), ("šalica", "šalicu", "šalice", "šalici"), ("škola", "školu", "škole", "školi"),
    ("žena", "ženu", "žene", "ženi"), ("voda", "vodu", "vode", "vodi"), ("knjiga", "knjigu", "knjige", "knjizi"),
    ("juha", "juhu", "juhe", "juhi"), ("kuća", "kuću", "kuće", "kući"), ("cura", "curu", "cure", "curi"),
]:
    noun_a(lemma, a, g, dl)
for lemma, g, dl in [("ručak", "ručka", "ručku"), ("mlijeko", "mlijeka", "mlijeku"), ("trg", "trga", "trgu")]:
    noun_thing(lemma, g, dl)
for lemma, ag, dl in [("zec", "zeca", "zecu"), ("konj", "konja", "konju")]:
    noun_alive(lemma, ag, dl)

means("""
zec: rabbit
cura: girl
novac: money
čaša: glass
noć: night
ručak: lunch
kuća: house, home
škola: school
šalica: cup, mug
žena: woman
jež: hedgehog
vođa: leader
voda: water
knjiga: book
konj: horse
svinja: pig
ljudi: people
ljubav: love
džep: pocket
krv: blood
trg: square (in a town)
mlijeko: milk
lijepo: nice, beautifully
juha: soup
prije: before
""")
phrases("dobar dan: good day, hello")

CH = chapter(1, [
    P("cc", "c, č and ć", "c is always ts. č and ć are both ch.",
      T("Croatian is spelled the way it sounds: **one letter, one sound**. Learn a few letters and you can read every word aloud.",
        "Start with **c**. Tap the word and listen:",
        examples=["zec"], de="It's the German z: **Z**eit.",
        q=Q("How do you say the c in *zec*?", ["ts, as in cats", "k, as in cat"], "ts, as in cats", "c is always ts, never k."),
        more=[
            M("The letters you already know", "Most letters sound roughly as in English. A few need a second look, because German gets in the way:",
              table=[["**z**", "a buzzing z, as in *zoo*, not the German z"], ["**s**", "always sharp, as in *sea*"], ["**v**", "as in *very*, never an f"], ["**g**", "always hard, as in *go*"]]),
            M("The vowels", "**a, e, i, o** and **u** each have one sound, as in Spanish or Italian. An English *o* slides towards a u at the end (*go*). The Croatian one stays put from beginning to end.",
              "Two vowels side by side are said one after the other: *auto* (car) is *a-u-to*, with no German au.",
              "Some speakers also make vowels long or short: the o is long in *noć* (night) and short in *vođa* (leader). In Zagreb, Rijeka and Pula, most people don't, so you needn't worry about it."),
            M("Letters that aren't there", "Croatian has 30 letters. **q, w, x** and **y** aren't among them and only turn up in foreign names and in abbreviations such as *WC*. Foreign names keep their spelling: *New York*. Serbian writes them down as they sound: *Njujork*."),
        ]),
      BITE,
      T("With a mark on top, c turns into *ch*:",
        table=[["**č**", "ch in church"], ["**ć**", "a softer ch"]], examples=["čaša", "noć"],
        de="č is tsch in deu**tsch**. ć is close to dch in Mä**dch**en.",
        q=Q("Which word has a *ch* sound in it?", ["čaša", "zec"], "čaša", "č and ć are both *ch*. The c in zec is *ts*."),
        more=[
            M("How to make the two", "For **č**, the tip of your tongue touches the roof of your mouth just behind the teeth, and your lips come forward a little.",
              "For **ć**, the tip stays down behind the lower teeth and the flat of the tongue does the work, further back. Say *t* and *y* at the same moment, and you're close."),
            M("What Croatians call them", "Because the two sound so alike, people say which one they mean when they spell a name on the phone: **tvrdo č** is *hard č* and **meko ć** is *soft ć*."),
        ]),
      T("Many Croatians say č and ć the same way, so you can't always hear which one it is. But each word is spelled with one of them: **noć**, never *noč*.",
        q=Q("How do you spell *night*?", ["noć", "noč"], "noć",
            "If you mix the two up, Fleka points it out, but your answer still counts."),
        more=[
            M("How do you know which one to write?", "By ear you often can't, so learn the letter along with the word. Two things help:",
              table=[["family names end in **-ić**", "Marić, Kovačić: always the soft one"], ["**č** often stands where a relative has a **k**", "you'll see many of these later"]]),
            M("Everyone gets it wrong", "Croatians mix the two up as well, on websites and even on shop signs. That's the best proof that most of them hear no difference. In writing it still counts as a mistake."),
            M("Put it together", "With these letters, you can read a whole word aloud. Capitals show the stress:",
              table=[["čaša", "**CHA**-sha", "glass"], ["šalica", "**SHA**-li-tsa", "cup"], ["jež", "yezh", "hedgehog"], ["ljudi", "**LYU**-di", "people"], ["svinja", "**SVI**-nya", "pig"], ["vođa", "**VO**-ja (as in *joke*)", "leader"]]),
        ]),
      goal="Read c, č and ć"),
    P("hooks", "š, ž and đ", "š is sh, ž is the s in pleasure, đ is the j in joke.",
      T("A little hook changes the sound of s and z:",
        table=[["s → **š**", "sh in ship"], ["z → **ž**", "s in pleasure"]], examples=["škola", "žena"],
        de="š is **sch** in Schule. ž is the **J** in Journalist.",
        q=Q("How do you write the *sh* sound?", ["š", "s", "ž"], "š", "s with a hook is sh: škola."),
        more=[
            M("One family of letters", "The hook is called **kvačica**. The marked letters belong together with **j**, **lj**, **nj** and **c**. Keep the group in mind: these *soft* letters change some endings later on."),
            M("Texting without hooks", "In quick messages, many Croatians leave the marks out and write *sto* for *što* (what). The reader guesses from the context. In Fleka, keep them: it's the only way to learn which word has one."),
            M("A mark makes another word", "These pairs differ in nothing but the mark:",
              table=[["**s**ok – **š**ok", "juice – shock"], ["ko**z**a – ko**ž**a", "goat – skin"], ["vo**d**a – vo**đ**a", "water – leader"]]),
        ]),
      BITE,
      T("**đ** has a stroke instead of a hook, and sounds like the j in *joke*:", examples=["vođa", "voda"],
        q=Q("Which one is a leader?", ["vođa", "voda"], "vođa", "d and đ are different letters: voda is water, vođa is a leader."),
        more=[
            M("Four pairs", "Croatian consonants come in pairs. Your mouth does the same, once without your voice and once with it. Put a finger on your throat and feel the second one buzz:",
              table=[["**s** – **z**", "sea – zoo"], ["**š** – **ž**", "ship – pleasure"], ["**č** – **dž**", "church – jungle"], ["**ć** – **đ**", "the soft versions of the two above"]]),
            M("đ or dž?", "**đ** is to **dž** what ć is to č: a little softer. Most Croatians say both the same way. **dž** is rare and comes mostly in borrowed words, such as *džep* (pocket, from Turkish) and *džem* (jam, from English). So if you're unsure, write đ."),
            M("Another way to write it", "In old family names and on foreign keyboards, đ can appear as **dj**. It's the same sound."),
        ]),
      goal="Read š, ž and đ"),
    P("pairs", "nj, lj and dž: two letters, one sound", "nj is ny in canyon, lj is lli in million, dž is the j in jungle.",
      T("Some sounds are written with two letters, but you say them as one:",
        table=[["**nj**", "ny in canyon"], ["**lj**", "lli in million"]], examples=["knjiga", "ljudi"],
        de="nj is the gn in Champa**gn**er.",
        q=Q("*konj* is a horse. How many sounds does its **nj** make?", ["one", "two"], "one", "nj is one sound, like the ny in canyon."),
        more=[
            M("One letter, not two", "**nj**, **lj** and **dž** count as single letters of the alphabet. In a dictionary, words in *lj* have a section of their own after all the words in *l*, and in a crossword *lj* goes into one box."),
            M("If you know other languages", table=[["**nj**", "Spanish ñ (se**ñ**or), Italian gn (ba**gn**o)"], ["**lj**", "Italian gl (fi**gl**ia)"]]),
            M("Rare exceptions", "In a handful of words, n and j only happen to stand side by side, and you say both: *injekcija* (injection) is *in-yek-tsi-ya*."),
        ]),
      BITE,
      T("**dž** is one sound too: the j in *jungle*. And **j** on its own is always the y in *yes*.", examples=["džep"],
        de="dž is the **Dsch** in Dschungel. j is simply the German j.",
        q=Q("*jež* is a hedgehog. How does it begin?", ["like yes", "like joke"], "like yes", "j is always the y in yes."),
        more=[
            M("j never becomes an English j", "This is the slip English spelling invites. *Jadran* (the Adriatic) begins like *yard*, and so do the names *Josip* and *Jakov*. If you need the sound in *joke*, it's written đ or dž."),
        ]),
      goal="Read nj, lj and dž"),
    P("r-ije", "r, h and ije", "r can stand without a vowel (krv), h is always heard (juha), ije is one long sound (mlijeko).",
      T("**r** can stand between consonants, with no vowel next to it. Roll it a little:", examples=["krv", "trg"],
        q=Q("Which word has no vowel at all?", ["krv", "zec"], "krv", "Here the r does the vowel's job: krv."),
        more=[
            M("The hidden vowel", "Between the consonants, many speakers slip in a tiny sound like the *e* in English *the*. Nobody writes it: *krv* (blood) comes out close to English *curve*, and *čvrst* (hard) is roughly *chuh-rst*.",
              "You also hear it in *bicikl* (bike): three syllables, *bi-ci-kuhl*. And when Croatians name letters, they often put it after the consonant: b is *buh*."),
        ]),
      BITE,
      T("Two more things you'll see all the time:",
        table=[["**ije**", "one long sound: m*lyeh*-ko", "mlijeko"], ["**h**", "always heard", "juha"]],
        examples=["mlijeko", "juha"], de="h is a soft version of the ch in a**ch**.",
        q=Q("Is the h in *juha* silent?", ["No, you hear it.", "Yes, it's silent."], "No, you hear it.",
            "Croatian has no silent letters."),
        more=[
            M("ije has two readings", "Inside a word, **ije** is usually one syllable, *ye*. At the very end of a word, you hear every letter:",
              table=[["mlijeko", "mlye-ko", "milk"], ["lijepo", "lye-po", "beautifully"], ["prije", "pri-ye", "before"], ["pije", "pi-ye", "he or she drinks"]]),
            M("One word, three regions", "This **ije** is the best-known difference between Croatia's neighbours. In Serbia, there's mostly a plain **e** in its place, on much of the Croatian coast an **i**:",
              table=[["mlijeko", "standard Croatian"], ["mleko", "most of Serbia"], ["mliko", "on the coast, in speech and in songs"]]),
            M("In Montenegro and parts of Bosnia", "People there say both vowels everywhere: *mli-ye-ko*. You'll be understood either way."),
            M("h before another letter", "It's spoken even there, as a light breath at the back of your mouth: *hvala* (thank you), *hrana* (food). German speakers tend to say the ch of *ach* a bit too hard. Aim for something between that and the h in *Haus*."),
        ]),
      T("Now say them aloud. The stress is mostly on the **first** syllable. Where it comes later, the word card underlines the vowel.",
        q=Q("Which part of *šalica* is the loudest?", ["ša", "li", "ca"], "ša", "Nothing is underlined, so it's the first one: **ša**lica."),
        more=[
            M("Nobody writes the stress", "You simply have to know it, as in English. The marks on Fleka's word cards are there to help you. They aren't part of the spelling."),
            M("Two ways to stress", "Croatia has two systems side by side. The **standard** one is what newsreaders use, and people in Split, Osijek and Dubrovnik. In and around **Zagreb** and in Rijeka, many words are stressed one syllable later:",
              table=[["", "standard", "Zagreb"], ["kolač (cake)", "**KO**-lač", "ko-**LAČ**"], ["ponekad (sometimes)", "**PO**-nekad", "po-**NE**-kad"]]),
            M("Which one should you learn?", "Either works, and mixing them is no disaster. Fleka marks the standard one. It has a catch, though: the stress can move when a word gets an ending. In Zagreb it mostly stays where it is:",
              table=[["kolač (cake)", "**KO**-lač", "the word alone"], ["kolači (cakes)", "ko-**LA**-či", "one syllable later"]]),
            M("And the melody", "Standard Croatian also has a rising and a falling tone on the stressed syllable, a little like Swedish. Most language courses leave them out. Many Croatians don't have them either, so you can forget about them."),
            M("Almost never at the end", "In standard Croatian, the last syllable of a longer word isn't stressed. German does stress it in many borrowed words, so watch out for these:",
              table=[["restoran", "re-**STO**-ran", "restaurant"], ["telefon", "te-**LE**-fon", "phone"], ["student", "**STU**-dent", "student"]]),
            M("How much does it matter?", "Less than the letters do. With the wrong stress, you'll sound foreign, but you'll be understood. A c read as k makes another word, or none at all."),
        ]),
      goal="Read r, h and ije"),
], {
    "title": "The letters",
    "paragraphs": [
        "Croatian is spelled as it sounds. Most letters sound roughly as in English; g is always hard, as in go.",
        "The letters with marks are the ones to learn. Typing them matters: voda is water, but vođa is a leader.",
        "Stress the first syllable, unless the word card underlines another vowel.",
    ],
    "table": {"head": ["Letter", "Sounds like"], "rows": [
        ["c", "ts in cats"], ["č", "ch in church"], ["ć", "a softer ch"], ["đ", "j in joke"], ["dž", "j in jungle"],
        ["j", "y in yes"], ["lj", "lli in million"], ["nj", "ny in canyon"], ["š", "sh in ship"], ["ž", "s in pleasure"]]},
    "examples": ["čaša", "džep", "noć", "jež"],
}, [
    S("zec", "rabbit", "cc", pick=("zec", ["zec", "zek", "ček"]),
      ask=[("How do you say the c?", ["ts", "k", "ch"], "ts", "c is always ts.")]),
    S("cura", "girl", "cc", pick=("cura", ["cura", "kura", "čura"])),
    S("novac", "money", "cc", pick=("novac", ["novac", "novak", "novas"])),
    S("čaša", "glass", "cc", pick=("čaša", ["čaša", "caša", "šaša"]), chip=("ča", "š", ["š", "s", "ž"]), bite=2),
    S("noć", "night", "cc", pick=("noć", ["noć", "noc", "nož"]), bite=2),
    S("ručak", "lunch", "cc", pick=("ručak", ["ručak", "rucak", "rušak"]), bite=2),
    S("kuća", "house", "cc", pick=("kuća", ["kuća", "kuca", "kuha"]), bite=2),
    S("škola", "school", "hooks", pick=("škola", ["škola", "skola", "čkola"])),
    S("šalica", "cup", "hooks", pick=("šalica", ["šalica", "salica", "žalica"])),
    S("žena", "woman", "hooks", pick=("žena", ["žena", "zena", "šena"])),
    S("jež", "hedgehog", "hooks", pick=("jež", ["jež", "ješ", "jez"])),
    S("vođa", "leader", "hooks", pick=("vođa", ["vođa", "voda", "voća"]), bite=2, mean=["water"]),
    S("voda", "water", "hooks", pick=("voda", ["voda", "vođa", "vota"]), bite=2, mean=["leader"]),
    S("knjiga", "book", "pairs", pick=("knjiga", ["knjiga", "kniga", "kljiga"])),
    S("konj", "horse", "pairs", pick=("konj", ["konj", "kon", "kolj"])),
    S("ljudi", "people", "pairs", pick=("ljudi", ["ljudi", "ludi", "njudi"])),
    S("svinja", "pig", "pairs", pick=("svinja", ["svinja", "svina", "svilja"])),
    S("džep", "pocket", "pairs", pick=("džep", ["džep", "žep", "dep"]), bite=2),
    X("ljubav", "love", "pairs", pick=("ljubav", ["ljubav", "lubav", "njubav"])),
    S("krv", "blood", "r-ije", pick=("krv", ["krv", "kerv", "kriv"])),
    S("trg", "square", "r-ije", pick=("trg", ["trg", "terg", "trog"])),
    S("mlijeko", "milk", "r-ije", pick=("mlijeko", ["mlijeko", "mljeko", "mleko"]), bite=2),
    S("juha", "soup", "r-ije", pick=("juha", ["juha", "jua", "juka"]), bite=2),
    S("lijepo", "nice", "r-ije", pick=("lijepo", ["lijepo", "ljepo", "lepo"]), bite=2),
    X("prije", "before", "r-ije", pick=("prije", ["prije", "prje", "pre"])),
    X("Dobar dan!", "Good day!", "r-ije", speak=True, wrong=["ručak", "noć"], mean=["Good night!", "Good lunch!"]),
])

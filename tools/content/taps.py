"""Which Croatian words stand behind each English one, so the English side of an exercise can be tapped too.

`link(en, words)` returns, for each English word, the Croatian forms it stands for. Most pairs follow from the glosses;
ALSO adds what a gloss doesn't say (free translations, idioms).
"""
import re

BASES = """
'd: would
has have had having: have
does do did doing done: do
goes going went gone: go
men: man
women: woman
children kids kid: child
people: person people
feet: foot
teeth: tooth
better best: good
says said: say
sees saw seen: see
sent sends sending: send
gives gave giving: give
brought: bring
lies lying: lie
me: i
mine: my
him: he
her: she
us: we
them: they
these: this
those: that
an: a
mum mom mummy: mom
dad daddy: dad
knives: knife
wolves: wolf
ate eaten: eat
drank: drink
went: go
slept: sleep
wrote written: write
sang: sing
came: come
drove: drive
fell: fall
felt: feel
knew: know
understood: understand
swam: swim
"""
BE = {"am", "is", "are", "was", "were", "be", "been", "being", "'re", "'m"}
IRREGULAR = {}
for line in BASES.strip().splitlines():
    left, right = line.split(":")
    for word in left.split():
        IRREGULAR.setdefault(word, set()).update(right.split())

SPLIT = {"can't": ["can", "not"], "won't": ["will", "not"], "let's": ["let", "us"], "cannot": ["can", "not"]}
SKIP = {"a", "an", "the", "to", "my", "of", "some"}
# Words after which 's is "is"; after a noun it's a possessive.
IS = {"it", "he", "she", "that", "what", "who", "where", "there", "here", "how", "this", "everything"}

# What else a word can be in these sentences, beside its gloss.
ALSO = {}
for line in """
biti: are, am, is, has
nisam: not, never
željeti: like
u: for, on, at, until
na: for, in, north, south, bunk, electric
kod: at, to, has, have, where
sjever: north
jug: south
kiša: raining, rained
snijeg: snowing, snows
pas: dog
tri: 3:20
dvadeset: 3:20
šest: 6:10
deset: 6:10
vraćati: go back, giving
buditi: waking
oblačiti: get dressed
se: myself, yourself, himself, herself, itself, ourselves, yourselves, themselves
svoj: my, your, his, her, its, our, their
zvati: name
dobar: well, fine
lijepo: beautiful
padati: raining, snowing, drizzling, pouring, rained, snows, rains
ne: never, not
kamo: where
kako: what
taj: it, this
onaj: that, over there
zabavljati: have fun
malo: a little, small, drizzling
jako: hard, pouring, a lot
tek: until
crn: red
odličan: great, really well
bojati: afraid, scared
spavati: is asleep, asleep
glava: headache
boljeti: headache
strašno: awfully
možda: might
već: early
plav: blond
loš: well
cura: girlfriend
kome: who
bratov: brother's
voziti: running, goes
jak: heavy
večer: evening
težak: difficult, hard
jedan: a
me: i, me, my
nas: we, us, our
ga: he, him, his, it
ju: she, her
te: you, your
ih: they, them
mi²: i, me, my
ti²: you, your
mu: he, him, his
joj: she, her
nam: we, us, our
vam: you, your
im: they, them, their
je²: she, her, it
evo: here
nema²: no, not
nije: never
ima²: is there, there, any
da²: should
to²: there
još²: more, another
ljudi: people, man
čega: what
koga: who, whose
čovjek: man
susjed: neighbor
kuhati: brewing, make, making
čekati: wait
zbog: about
past³: was, were, did, have
notpast³: no, never
do: to, until, till, as far as
od: from, of
iz: from
odakle: where
nedostajati: miss
dosadno: bored, boring
zabavno: fun
drvo: wood
se²: each other, you
hvala vam: thank you
hvala ti: thank you
prvi: first, front, january
drugi²: second, february
treći: march
četvrti: fourth, april
peti: may
šesti: june
sedmi: july
osmi: august
mjesec: january, february, march, april, may, june, july, august
na kraju: end
poslije: then
ručni: handbag
torba: handbag
šalica: teacup
čaj: teacup
četka: hairbrush
četkica: toothbrush
kosa: hairbrush
pasta: toothpaste
zub: toothbrush, toothpaste
kat: bunk
za: glass, glasses, cup, teacup, hairbrush, toothbrush, toothpaste, dog
a: not
struja: electric
raditi: runs
ići: runs, coming, taking
pripadati: belong
grad: capital
zadnji: last, top
trideset: thirty
sviđati: like, likes, liked
svidjeti: like, likes, liked
voljeti: like
znati: can, know how
zanimati: interested
obožavati: adore
morski: sea
splitski: Split
zagrebački: Zagreb
glavni: main, capital
ljubavni: love, romantic
hrana: food
njih: they, them
mene: i, me
tebe: you, your
njega: he, him, his
nju: she, her
nje: she, her
meni: i, me
tebi: you
njemu: he, him
njoj: she, her
nama: we, us
vama: you
njima: they, them
sebe: myself, yourself, himself, herself, itself, me, on you
sebi: myself, yourself, himself, herself
ni: either, neither, not
i: and, too
čime: what, with
kim: who
mnom: me
tobom: you
njim: him
njom: her
s²: with, to
rođen: born
""".strip().splitlines():
    left, right = line.split(":", 1)
    ALSO[left] = [x.strip() for x in right.split(",")]



def bases(word):
    """The dictionary forms an English word may belong to."""
    out = {word} | IRREGULAR.get(word, set())
    for end, new in [("ies", "y"), ("es", ""), ("s", ""), ("ing", ""), ("ing", "e"), ("ed", ""), ("ed", "e"), ("ied", "y"),
                     ("ly", ""), ("ying", "ie")]:
        if word.endswith(end) and len(word) - len(end) >= 3:
            stem = word[: -len(end)] + new
            out.add(stem)
            if new == "" and len(stem) > 2 and stem[-1] == stem[-2]:
                out.add(stem[:-1])
    return out


def same(written, wanted):
    return wanted in bases(written) or (written in BE and wanted in BE)


def parts(token):
    """The words inside one written word: isn't = is + not, thirty-five = thirty + five."""
    low = token.lower().replace("’", "'").strip(".,!?;:\"()“”…–")
    if low in SPLIT:
        return SPLIT[low]
    if low.endswith("n't"):
        return [low[:-3], "not"]
    match = re.fullmatch(r"(.+)('s|'re|'m|'d|'ll|'ve)", low)
    if match:
        return [match[1], "is" if match[2] == "'s" and match[1] in IS else match[2]]
    return low.split("-")


def phrases(gloss, lemma):
    text = re.sub(r"\([^)]*\)", "", gloss.lower())
    out = []
    for piece in re.split(r"[;,/]", text) + ALSO.get(lemma, []):
        words = [p for w in piece.split() for p in parts(w)]
        while len(words) > 1 and words[0] in {"to", "a", "an", "the"}:
            words = words[1:]
        if words and words not in out:
            out.append(words)
    return out


def find(atoms, phrase, free):
    """Where a phrase stands among the English words; little words may come in between."""
    if len(phrase) > 1 and phrase[0] == "not":  # isn't sleeping anymore
        rest = find(atoms, phrase[1:], free)
        no = find(atoms, ["not"], free)
        return rest and no and no + rest
    for k in range(len(atoms)):
        at, found = k, []
        for word in phrase:
            while found and at < len(atoms) and atoms[at][1] in SKIP and atoms[at][1] != word:
                at += 1
            if at >= len(atoms) or at not in free or not same(atoms[at][1], word):
                break
            found.append(at)
            at += 1
        if len(found) == len(phrase):
            return found
    return None


def link(en, words):
    """`words`: (form, lemma, gloss) of the Croatian words in order. Returns the forms behind each English word, and the
    Croatian words that no English one stands for."""
    tokens = en.split()
    atoms, remark = [], False
    for i, token in enumerate(tokens):
        remark = remark or token.startswith("(")
        if not remark:
            atoms += [(i, part) for part in parts(token)]
        remark = remark and not token.rstrip(".,!?").endswith(")")
    out = [[] for _ in tokens]
    free = set(range(len(atoms)))
    left, spots = [], {}
    for form, lemma, gloss in words:
        hit = next((h for h in (find(atoms, p, free) for p in phrases(gloss, lemma)) if h), None)
        if hit is None and lemma in ALSO:  # raining = padati + kiša: two words for one
            hit = next((h for h in (find(atoms, p, set(range(len(atoms)))) for p in phrases(", ".join(ALSO[lemma]), "")) if h), None)
        if hit is None:
            left.append((form, lemma, gloss))
            continue
        spots[form] = sorted({atoms[k][0] for k in hit})
        free -= set(hit)
        for i in spots[form]:
            out[i].append(form)
    # se without a -self belongs to its verb: shaving = brijati + se.
    order = [form for form, _, _ in words]
    verbs = [form for form, _, gloss in words if gloss.startswith("to ") and form in spots]
    if verbs and any(lemma == "se" for _, lemma, _ in left):
        verb = min(verbs, key=lambda form: abs(order.index(form) - order.index("se")))
        for i in spots[verb]:
            out[i].append("se")
        left = [word for word in left if word[1] != "se"]
    return out, left


JOINERS = {"ali": "but", "a": "but", "jer": "because", "ili": "or"}


def link_joined(en, words):
    """Like `link`, but clause by clause where a joiner stands between two: in "I'm eating because I'm hungry.", sam belongs
    to the second I'm. Here `words` may name a word twice, once in each clause."""
    def once(some):
        """Each word once, the helper last, so that "was" goes to bila first: Ana je bila."""
        seen = {}
        for word in some:
            seen.setdefault(word[1], word)
        return sorted(seen.values(), key=lambda w: w[1] == "past³")
    tokens = en.split()
    for k, (form, _, _) in enumerate(words):
        at = next((i for i, t in enumerate(tokens) if i and t == JOINERS.get(form)), None)
        if k and at:
            first, left = link(" ".join(tokens[:at]), once(words[:k]))
            second, more = link(" ".join(tokens[at:]), once(words[k:]))
            return first + second, left + more
    return link(en, once(words))

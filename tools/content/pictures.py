"""Which words have a picture, and what else could stand beside it in "Which picture fits?".

Only words a picture shows without doubt. The pictures are Microsoft's Fluent Emoji (MIT), flat style;
`python3 tools/content/draw_pictures.py` renders them to content/pictures.
"""
# group: lemma = Fluent name. Nouns in one group are each other's wrong answers.
GROUPS = {
    "animal": """zec=Rabbit face, jež=Hedgehog, konj=Horse face, svinja=Pig face, pas=Dog face, mačka=Cat face, riba=Fish""",
    "drink": """kava=Hot beverage, sok=Beverage box, pivo=Beer mug, vino=Wine glass, voda=Droplet""",
    "food": """jabuka=Red apple, juha=Bowl with spoon, kruh=Bread, pizza=Pizza, kokice=Popcorn, meso=Cut of meat, torta=Shortcake, salata=Green salad""",
    "ride": """vlak=Locomotive, auto=Automobile, autobus=Bus, brod=Passenger ship""",
    "place": """kuća=House, škola=School, bolnica=Hospital, plaža=Beach with umbrella, planina=Snow-capped mountain, otok=Desert island, hotel=Hotel, grad=Cityscape, more=Water wave""",
    "thing": """knjiga=Closed book, novac=Money bag, televizija=Television, pismo=Envelope, majica=T-shirt, prozor=Window, ključ=Key, torba=Handbag, slika=Framed picture, telefon=Mobile phone, poklon=Wrapped gift, jakna=Coat, karta=Ticket""",
    "sport": """nogomet=Soccer ball, košarka=Basketball, šah=Chess pawn""",
    "weather": """kiša=Cloud with rain, snijeg=Snowflake, sunce=Sun, vjetar=Wind face""",
}
# On word cards and in bubbles only: what they show is clear beside the word, not on its own.
ALONE = """magarac=Donkey, mlijeko=Glass of milk, čaj=Teacup without handle, kolač=Cupcake, noć=Crescent moon, krv=Drop of blood, ljubav=Red heart, baka=Old woman, film=Clapper board, rođendan=Birthday cake, posao=Briefcase,
restoran=Fork and knife with plate, hrast=Deciduous tree, selo=Houses, most=Bridge at night, student=Student, profesor=Man teacher,
profesorica=Woman teacher, dijete=Child, zubar=Tooth, put=Motorway, poruka=Speech balloon, žena=Woman,
spavati=Sleeping face, jesti=Fork and knife, plivati=Person swimming, trčati=Person running, plesati=Woman dancing, pjevati=Microphone,
plakati=Loudly crying face, pisati=Pencil, čitati=Open book, kuhati=Cooking, zijevati=Yawning face, brijati=Razor, slušati=Headphone,
smijati=Face with tears of joy, govoriti=Speaking head, crven=Red circle, žut=Yellow circle, zelen=Green circle, plav=Blue circle,
crn=Black circle, bijel=White circle, smeđ=Brown circle, narančast=Orange circle, sretan=Grinning face, tužan=Crying face,
umoran=Weary face, oblačno=Cloud, vruće=Hot face, hladno=Cold face"""


# Too alike to stand side by side: going to the sea, the beach or an island looks the same.
ALIKE = [{"more", "plaža", "otok"}]
FILL = {"sport": "thing"}  # groups with fewer than four pictures borrow from another


def pairs(text):
    return [tuple(x.strip() for x in item.split("=")) for item in text.replace("\n", " ").split(",")]


def file_name(fluent):
    return fluent.lower().replace(" ", "-")


GROUP_OF = {lemma: group for group, text in GROUPS.items() for lemma, _ in pairs(text)}
FLUENT = {lemma: name for text in [*GROUPS.values(), ALONE] for lemma, name in pairs(text)}
PICTURE = {lemma: file_name(name) for lemma, name in FLUENT.items()}


def options(lemma, order):
    """The picture of a word and three others that could stand there too; `order` shuffles them the same way each time."""
    group = GROUP_OF[lemma]
    alike = next((s for s in ALIKE if lemma in s), {lemma})
    near = [x for x in GROUP_OF if GROUP_OF[x] == group and x not in alike]
    more = [x for x in GROUP_OF if GROUP_OF[x] == FILL.get(group)]
    chosen = (order(near, "near") + order(more, "more"))[:3]
    assert len(chosen) == 3, f"too few pictures beside {lemma}"
    return order([PICTURE[x] for x in [lemma, *chosen]], "all")


assert len(set(PICTURE.values())) == len(PICTURE), "two words share a picture"

"""Which words have a picture, and which of them can be asked about: "Which of these is pas?".

Only words a picture shows without doubt. The pictures are Microsoft's Fluent Emoji (MIT), flat style;
`python3 tools/content/draw_pictures.py` renders them to content/pictures.
"""
# group: lemma = Fluent name. Words of one group stand beside each other in a question. After a slash, a name for
# words too alike to do so: the sea, the beach and an island.
GROUPS = {
    "animal": """zec=Rabbit face, jež=Hedgehog, konj=Horse face, svinja=Pig face, pas=Dog face, mačka=Cat face, riba=Fish, ptica=Bird""",
    "drink": """kava=Hot beverage, sok=Beverage box, pivo=Beer mug, vino=Wine glass, voda=Droplet""",
    "food": """jabuka=Red apple, juha=Bowl with spoon, kruh=Bread, pizza=Pizza, kokice=Popcorn, meso=Cut of meat, torta=Shortcake, salata=Green salad, sladoled=Soft ice cream, čokolada=Chocolate bar""",
    "ride": """vlak=Locomotive, auto=Automobile, autobus=Bus, brod=Passenger ship, avion=Airplane, bicikl=Bicycle""",
    "place": """kuća=House, škola=School, bolnica=Hospital, planina=Snow-capped mountain, hotel=Hotel, grad=Cityscape""",
    "place/water": """plaža=Beach with umbrella, otok=Desert island, more=Water wave""",
    "thing": """knjiga=Closed book, novac=Money bag, televizija=Television, pismo=Envelope, prozor=Window, ključ=Key, torba=Handbag, slika=Framed picture, telefon=Mobile phone, poklon=Wrapped gift, karta=Ticket, vrata=Door, novine=Newspaper, krevet=Bed, nož=Kitchen knife, žlica=Spoon""",
    "body": """oči=Eyes, uho=Ear, nos=Nose, zub=Tooth, noga=Leg, ruka=Raised hand, usta=Mouth""",
    "wear": """majica=T-shirt, jakna=Coat, hlače=Jeans, naočale=Glasses, cipela=Mans shoe""",
    "sport": """nogomet=Soccer ball, košarka=Basketball, šah=Chess pawn""",
    "weather": """kiša=Cloud with rain, snijeg=Snowflake, sunce=Sun, vjetar=Wind face""",
    "action": """plivati=Person swimming, trčati=Person running, plesati=Woman dancing, pjevati=Microphone, plakati=Loudly crying face, pisati=Pencil, čitati=Open book, kuhati=Cooking, jesti=Fork and knife, slušati=Headphone""",
    "action/tired": """spavati=Sleeping face, zijevati=Yawning face""",
    "color": """crven=Red circle, žut=Yellow circle, zelen=Green circle, plav=Blue circle, crn=Black circle, bijel=White circle, smeđ=Brown circle, narančast=Orange circle""",
}
# On word cards and in bubbles only: what they show is clear beside the word, not on its own.
ALONE = """magarac=Donkey, mlijeko=Glass of milk, čaj=Teacup without handle, kolač=Cupcake, noć=Crescent moon, krv=Drop of blood, ljubav=Red heart, baka=Old woman, film=Clapper board, rođendan=Birthday cake, posao=Briefcase,
restoran=Fork and knife with plate, hrast=Deciduous tree, selo=Houses, most=Bridge at night, student=Student, profesor=Man teacher,
profesorica=Woman teacher, dijete=Child, put=Motorway, poruka=Speech balloon, žena=Woman, brijati=Razor,
smijati=Face with tears of joy, govoriti=Speaking head, sretan=Grinning face, tužan=Crying face, umoran=Weary face, oblačno=Cloud,
vruće=Hot face, hladno=Cold face, kamen=Rock, drvo=Wood,
igračka=Teddy bear, baterija=Battery, struja=High voltage, četkica=Toothbrush"""


def pairs(text):
    return [tuple(x.strip() for x in item.split("=")) for item in text.replace("\n", " ").split(",")]


def file_name(fluent):
    return fluent.lower().replace(" ", "-")


GROUP_OF = {lemma: group for group, text in GROUPS.items() for lemma, _ in pairs(text)}
FLUENT = {lemma: name for text in [*GROUPS.values(), ALONE] for lemma, name in pairs(text)}
PICTURE = {lemma: file_name(name) for lemma, name in FLUENT.items()}


assert len(set(PICTURE.values())) == len(PICTURE), "two words share a picture"

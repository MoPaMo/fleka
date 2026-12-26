#!/usr/bin/env python3
"""Draw the pictures of the stories: for each one how it starts, and how it ends.

The cast and Fleka come from draw_fleka.py; this file puts them on the page with a few props. The first
picture must not give away what the story asks about. The second one may: it comes after the last question.

Usage: python3 -I tools/art/draw_scenes.py content/pictures [ec03 ec04 ...]
Writes ec02-scene.png and ec02-ending.png and so on; afterwards run tools/content/build.py, which lists them in the pack.
Needs: pip install cairocffi pillow
"""
import io
import math
import os
import sys
from contextlib import contextmanager

import cairocffi as cairo

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import draw_fleka as d  # noqa: E402
from draw_fleka import (WHITE, INK, GOLD, block, brow, curve, disc, drop, ellipse, eye, fill, frown, heart, hex_rgb, inside, limb,  # noqa: E402
                        note, pill, poly, rrect, shut_eye, smile, snore, sparkle, stroke, turned)

W, H = 1600, 900
WOOD, WOOD_SH, WOOD_LT = hex_rgb(0xC98A55), hex_rgb(0xA66B3B), hex_rgb(0xDDA872)
STEEL, STEEL_SH = hex_rgb(0xB8C6D2), hex_rgb(0x93A5B4)
RED, RED_SH, BLUE, NAVY = hex_rgb(0xF1413B), hex_rgb(0xC42B2B), hex_rgb(0x43A5E8), hex_rgb(0x2C4A7C)
LEAF = hex_rgb(0x6DBB6A)
PLATE, PLATE_SH = hex_rgb(0xD9E4ED), hex_rgb(0xB4C4D1)
CREAM, CAKE, CAKE_SH, BURNT = hex_rgb(0xFFF3DD), hex_rgb(0xE7A95E), hex_rgb(0xC98440), hex_rgb(0x4A3B3A)
SKY, SAND, SAND_SH = hex_rgb(0xBDE8FB), hex_rgb(0xF7DFA6), hex_rgb(0xE9C982)
NIGHT, MOON = hex_rgb(0x34427A), hex_rgb(0xFFE9A8)

# Faces that only the stories need.
d.FLEKA_FRAMES.update(chew=dict(tail=1, lift=6, eyes="shut", blush=1.35), wired=dict(lift=26, eyes="wide", mouth="grin", tail=2),
                      cry=dict(lift=-14, tilt=6, eyes="beg", mouth="oops"), scared=dict(lift=-18, tilt=3, eyes="worried", mouth="oops"),
                      sick=dict(lift=-12, tilt=9, eyes="away", mouth="hmm"), howl=dict(lift=-26, tilt=-12, eyes="squeeze", mouth="howl"),
                      beg=dict(lift=-6, tilt=10, eyes="beg"), specs=dict(lift=10, tilt=-5, mouth="grin", glasses=True, tail=1),
                      teeth=dict(lift=-4, tilt=0, eyes="wide", mouth="chatter"))


# ---------------------------------------------------------------- the page
#
# No rooms. The picture is transparent and stands on the page like the cast does: a ground line, two or three big figures,
# and only the things the joke needs, each in one or two flat colours. A night gets one colour behind it.

FLOOR = 846  # where everyone stands
CARD = None  # the colour behind the picture, if it has one

d.ground = lambda *_, **__: None  # one line under all of them instead of a shadow each


def floor(ctx, x0=50, x1=1550):
    rrect(ctx, x0, FLOOR, x1 - x0, 22, 11)
    fill(ctx, hex_rgb(0x8597A3), 0.26)


def card(ctx, rgb):
    global CARD
    CARD = rgb
    rrect(ctx, 0, 0, W, H, 70)
    fill(ctx, rgb)


def edged(ctx, draw, width):
    """What draw() draws, with a thin light edge: white Fleka would get lost on a white page."""
    ctx.push_group()
    draw()
    group = ctx.pop_group()
    if CARD is None:
        for i in range(24):
            a = math.radians(15 * i)
            ctx.save()
            ctx.translate(width * math.cos(a), width * math.sin(a))
            ctx.set_source_rgb(*d.RIM)
            ctx.mask(group)
            ctx.restore()
    ctx.set_source(group)
    ctx.paint()


# ---------------------------------------------------------------- putting things in place

@contextmanager
def at(ctx, x, y, s=1.0, flip=False, degrees=0.0):
    """What is drawn inside has its origin at (x, y)."""
    ctx.save()
    ctx.translate(x, y)
    ctx.rotate(math.radians(degrees))
    ctx.scale(-s if flip else s, s)
    yield
    ctx.restore()


@contextmanager
def instead(**names):
    """Other colours or props in draw_fleka for a while: Goran's new jacket, Ivan without his fish."""
    before = {k: getattr(d, k) for k in names}
    for k, v in names.items():
        setattr(d, k, v)
    yield
    for k, v in before.items():
        setattr(d, k, v)


def nothing(*_, **__):
    pass


def who(ctx, name, x, y=FLOOR, frame="rest", flip=False, s=1.0):
    """One of the cast, standing on (x, y). They look right unless flipped."""
    with at(ctx, x, y, s, flip):
        ctx.translate(-300, -690)
        d.CAST_DRAW["Cast" + name](ctx, frame)


def ivan(ctx, x, y=FLOOR, frame="rest", flip=False, s=1.0):
    """Ivan without the fish he always has with him: in these stories, a fish matters."""
    with instead(fish=nothing):
        who(ctx, "Ivan", x, y, frame, flip, s)


def fleka_lying(ctx, x, y=FLOOR, frame="w_asleep", flip=False, s=0.43, zzz=True):
    """Flat out, his chin on the floor."""
    def figure():
        with at(ctx, x, y, s, flip):
            ctx.translate(-700, -955)
            d.bent(ctx, d.F_WHITE, d.F_BLACK, 50, (1110, 900), (1200, 940), (1290, 900), (1250, 820))
            block(ctx, d.F_WHITE, (560, 640, 130), (1150, 660, 150), (1170, 955, 90), (560, 955, 40))
            disc(ctx, d.F_BLACK, 880, 760, 62, 52, -12)
            disc(ctx, d.F_BLACK, 1040, 850, 40, 36)
            disc(ctx, d.F_SHADE, 1070, 930, 84, 34)
            with turned(ctx, 512, 600, 0, dy=330):
                d.fleka_head(ctx, frame)
            pill(ctx, d.F_SHADE, 700, 938, 780, 938, 58)
            pill(ctx, d.F_WHITE, 690, 932, 772, 932, 54)
    edged(ctx, figure, 5)
    if zzz:
        with at(ctx, x, y, s, flip):
            ctx.translate(-700, -955)
            for i, (dx, dy, size) in enumerate(((800, 360, 50), (880, 260, 68), (980, 130, 88))):
                snore(ctx, dx, dy, size, STEEL)


def fleka_running(ctx, x, y=FLOOR, flip=False, s=0.43):
    """Off he goes, to the right unless flipped."""
    def figure():
        with at(ctx, x, y, s, not flip):
            ctx.translate(-600, -955)
            d.bent(ctx, d.F_WHITE, d.F_BLACK, 50, (930, 640), (1040, 620), (1100, 540), (1070, 440))
            for p in (((820, 780), (900, 850), (1010, 870)), ((420, 790), (360, 870), (250, 880))):
                limb(ctx, d.F_SHADE, 74, *p)
            block(ctx, d.F_WHITE, (300, 560, 130), (980, 540, 150), (960, 830, 130), (340, 830, 120))
            disc(ctx, d.F_BLACK, 800, 640, 62, 50, 14)
            disc(ctx, d.F_BLACK, 640, 760, 40, 34)
            for p in (((880, 760), (960, 800), (1080, 790)), ((470, 780), (440, 880), (340, 930))):
                limb(ctx, d.F_WHITE, 74, *p)
            with turned(ctx, 512, 600, -8, dx=-170, dy=60):
                d.checker_scarf(ctx)
                d.fleka_head(ctx, "happy")
    edged(ctx, figure, 5)


def head(ctx, x, y, s, frame, extra=None):
    """Fleka's head over the edge of a table whose top is at y."""
    def figure():
        with at(ctx, x, y, s):
            ctx.translate(-512, -636)
            d.fleka_head(ctx, frame)
            if extra:
                extra()
    edged(ctx, figure, 5)


def shape(ctx, draw, rgb):
    """Only the outline of what draw() draws, in one colour."""
    ctx.push_group()
    draw()
    group = ctx.pop_group()
    ctx.set_source_rgb(*rgb)
    ctx.mask(group)


# ---------------------------------------------------------------- food

def fish(ctx, x, y, s=1.0, degrees=90, bones=False):
    """A fish lying down, its middle on (x, y)."""
    with at(ctx, x, y, s, degrees=degrees):
        d.fish(ctx, 0, -76, 0, bones)


def plate(ctx, x, y, w=170):
    """Seen from the side, standing on y."""
    block(ctx, PLATE_SH, (x - w * 0.25, y - 8, 3), (x + w * 0.25, y - 8, 3), (x + w * 0.2, y, 3), (x - w * 0.2, y, 3))
    block(ctx, PLATE, (x - w / 2, y - 20, 8), (x + w / 2, y - 20, 8), (x + w * 0.3, y - 5, 8), (x - w * 0.3, y - 5, 8))


def cake(ctx, x, y, s=1.0, rgb=CAKE, top=CREAM, cut=False, cherries=True):
    """A cake standing on (x, y)."""
    with at(ctx, x, y, s):
        plate(ctx, 0, 0, 240)
        right = 30 if cut else 92
        shape_ = [(-92, -110, 16), (right, -110, 4 if cut else 16), (right, -18, 4 if cut else 10), (-92, -18, 10)]
        block(ctx, rgb, *shape_)
        with inside(ctx, *shape_):
            ctx.rectangle(-100, -72, 200, 14)
            fill(ctx, top)
            ctx.rectangle(-100, -120, 200, 32)
            fill(ctx, top)
            for i in range(5):
                disc(ctx, top, -78 + 39 * i, -88, 20, 16)
        if cherries:
            for cx in (-58, -4) + (() if cut else (50,)):
                disc(ctx, RED, cx, -120, 14)


def crumbs(ctx, x, y, w=150, rgb=CAKE):
    for i, (k, r) in enumerate(((-0.9, 7), (-0.55, 10), (-0.2, 6), (0.12, 9), (0.5, 7), (0.82, 10))):
        disc(ctx, rgb, x + k * w, y - 5 * (i % 3), r, r * 0.8)


def bowl(ctx, x, y, w=150, full=None, rgb=RED):
    """Fleka's bowl. full is the colour of what's in it."""
    if full:
        disc(ctx, full, x, y - w * 0.38, w * 0.36, w * 0.17)
    block(ctx, rgb, (x - w * 0.42, y - w * 0.4, 6), (x + w * 0.42, y - w * 0.4, 6), (x + w / 2, y, 8), (x - w / 2, y, 8))
    d.pill(ctx, WHITE, x - w * 0.13, y - w * 0.19, x + w * 0.13, y - w * 0.19, w * 0.09)
    for side in (-1, 1):
        for dy in (-0.05, 0.05):
            disc(ctx, WHITE, x + side * w * 0.14, y - w * (0.19 + dy), w * 0.055)


def pot(ctx, x, y, s=1.0, rgb=BLUE):
    with at(ctx, x, y, s):
        for side in (-1, 1):
            pill(ctx, STEEL_SH, side * 92, -78, side * 112, -78, 18)
        block(ctx, rgb, (-88, -110, 6), (88, -110, 6), (80, 0, 22), (-80, 0, 22))
        block(ctx, PLATE, (-96, -122, 9), (96, -122, 9), (96, -102, 9), (-96, -102, 9))
        for dx in (-34, 4, 40):
            curve(ctx, d.G_STEAM, 10, (dx, -142), (dx - 20, -168, dx + 20, -188, dx, -218))


def glass(ctx, x, y, s=1.0, rgb=None):
    with at(ctx, x, y, s):
        block(ctx, hex_rgb(0xD9F1FC), (-24, -76, 4), (24, -76, 4), (18, 0, 6), (-18, 0, 6))
        block(ctx, rgb or hex_rgb(0x8AD3F5), (-21, -52, 2), (21, -52, 2), (18, 0, 6), (-18, 0, 6))


def beer(ctx, x, y, s=1.0):
    with at(ctx, x, y, s):
        rrect(ctx, 30, -76, 34, 50, 16)
        stroke(ctx, hex_rgb(0xF6D27A), 11)
        block(ctx, hex_rgb(0xF9B93A), (-36, -96, 6), (36, -96, 6), (32, 0, 10), (-32, 0, 10))
        for dx, r in ((-26, 16), (0, 20), (26, 16)):
            disc(ctx, hex_rgb(0xFFF0CF), dx, -100, r)


def cup(ctx, x, y, s=1.0):
    with at(ctx, x, y, s):
        d.coffee(ctx, 0, 0)


def popcorn(ctx, x, y, s=1.0):
    with at(ctx, x, y, s):
        for dx, dy, r in ((-52, -150, 24), (-20, -166, 28), (18, -164, 27), (52, -148, 24), (-36, -140, 24), (0, -142, 28), (36, -138, 24)):
            disc(ctx, hex_rgb(0xFFF0BF), dx, dy, r)
            disc(ctx, hex_rgb(0xF6D27A), dx + 6, dy + 6, r * 0.34)
        tub = [(-74, -136, 6), (74, -136, 6), (54, 0, 10), (-54, 0, 10)]
        with inside(ctx, *tub):
            ctx.set_source_rgb(*WHITE)
            ctx.paint()
            for i in range(-3, 4, 2):
                poly(ctx, [(i * 21 - 11, -140), (i * 21 + 11, -140), (i * 15 + 8, 4), (i * 15 - 8, 4)])
                fill(ctx, RED)


# ---------------------------------------------------------------- things

def book(ctx, x, y, s=1.0, degrees=0.0, rgb=RED):
    """An open book, its cover towards us."""
    with at(ctx, x, y, s, degrees=degrees):
        block(ctx, PLATE, (-74, -58, 6), (0, -48, 2), (74, -58, 6), (70, 44, 6), (0, 52, 2), (-70, 44, 6))
        block(ctx, rgb, (-82, -48, 8), (-2, -36, 2), (-2, 62, 2), (-82, 50, 8))
        block(ctx, RED_SH if rgb == RED else NAVY, (82, -48, 8), (2, -36, 2), (2, 62, 2), (82, 50, 8))
        pill(ctx, CREAM, -58, -12, -28, -8, 10)


def parcel(ctx, x, y, s=1.0, rgb=BLUE, ribbon=GOLD, degrees=0.0):
    with at(ctx, x, y, s, degrees=degrees):
        block(ctx, rgb, (-62, -92, 8), (62, -92, 8), (62, 0, 8), (-62, 0, 8))
        ctx.rectangle(-10, -92, 20, 92)
        fill(ctx, ribbon)
        for side in (-1, 1):
            disc(ctx, ribbon, side * 24, -108, 24, 14, side * -24)
        disc(ctx, d.GOLD_SH, 0, -98, 11)


def bag(ctx, x, y, s=1.0, rgb=hex_rgb(0x6BB38A), shade=hex_rgb(0x4A9470), degrees=0.0):
    """A shopping bag standing on (x, y)."""
    with at(ctx, x, y, s, degrees=degrees):
        curve(ctx, shade, 13, (-42, -150), (-40, -222, 40, -222, 42, -150))
        block(ctx, rgb, (-82, -160, 10), (82, -160, 10), (92, 0, 16), (-92, 0, 16))
        block(ctx, shade, (-82, -160, 10), (82, -160, 10), (84, -136, 2), (-84, -136, 2))
        heart(ctx, 0, -72, 26, CREAM)


def suitcase(ctx, x, y, s=1.0, rgb=hex_rgb(0xE07B4F), shade=hex_rgb(0xB85B34)):
    with at(ctx, x, y, s):
        rrect(ctx, -30, -176, 60, 46, 14)
        stroke(ctx, shade, 13)
        block(ctx, rgb, (-100, -150, 18), (100, -150, 18), (100, 0, 18), (-100, 0, 18))
        for dx in (-62, 50):
            ctx.rectangle(dx, -150, 14, 150)
            fill(ctx, shade)


def balloon(ctx, x, y, rgb, tail=170):
    curve(ctx, STEEL_SH, 4, (x, y + 62), (x + 18, y + 62 + tail * 0.4, x - 18, y + 62 + tail * 0.7, x, y + 62 + tail))
    disc(ctx, rgb, x, y, 50, 60)
    block(ctx, rgb, (x - 10, y + 70, 3), (x, y + 54, 3), (x + 10, y + 70, 3))
    disc(ctx, WHITE, x - 17, y - 22, 9, 15, 24)


def clock(ctx, x, y, r, hour, minute):
    disc(ctx, NAVY, x, y, r)
    disc(ctx, PLATE, x, y, r * 0.84)
    for i in range(12):
        a = math.radians(30 * i)
        disc(ctx, INK, x + r * 0.68 * math.sin(a), y - r * 0.68 * math.cos(a), r * (0.06 if i % 3 else 0.09))
    for a, length, w in ((30 * (hour % 12) + minute / 2, 0.42, 0.12), (6 * minute, 0.6, 0.08)):
        a = math.radians(a)
        pill(ctx, INK, x, y, x + r * length * math.sin(a), y - r * length * math.cos(a), r * w)


def bed(ctx, x, y, w, sheet, shade, sleeper):
    """A bed from its foot end: the sleeper's head on the pillow, the rest under the blanket."""
    block(ctx, WOOD_SH, (x - w / 2 - 20, y - 470, 60), (x + w / 2 + 20, y - 470, 60), (x + w / 2 + 20, y, 6), (x - w / 2 - 20, y, 6))
    block(ctx, PLATE, (x - w * 0.42, y - 420, 70), (x + w * 0.42, y - 420, 70), (x + w * 0.42, y - 210, 60), (x - w * 0.42, y - 210, 60))
    ctx.save()
    ctx.rectangle(x - w, y - 900, 2 * w, 900 - 60)
    ctx.clip()
    sleeper()
    ctx.restore()
    block(ctx, sheet, (x - w / 2, y - 232, 50), (x + w / 2, y - 232, 50), (x + w / 2 + 10, y - 26, 20), (x - w / 2 - 10, y - 26, 20))
    block(ctx, shade, (x - w / 2, y - 232, 40), (x + w / 2, y - 232, 40), (x + w / 2, y - 176, 20), (x - w / 2, y - 176, 20))
    block(ctx, WOOD, (x - w / 2 - 30, y - 64, 16), (x + w / 2 + 30, y - 64, 16), (x + w / 2 + 30, y, 8), (x - w / 2 - 30, y, 8))


def tub(ctx, x, y, w=430):
    for side in (-1, 1):
        pill(ctx, GOLD, x + side * w * 0.34, y - 20, x + side * w * 0.38, y - 8, 26)
    block(ctx, hex_rgb(0x8ED0EC), (x - w / 2, y - 190, 14), (x + w / 2, y - 190, 14), (x + w * 0.42, y - 14, 90), (x - w * 0.42, y - 14, 90))
    block(ctx, PLATE, (x - w / 2 - 18, y - 206, 15), (x + w / 2 + 18, y - 206, 15), (x + w / 2 + 18, y - 174, 15), (x - w / 2 - 18, y - 174, 15))


def suds(ctx, x, y, w):
    n = int(w // 46)
    for i in range(n):
        d.bubble(ctx, x - w / 2 + (i + 0.5) * w / n, y - 16 * math.sin(math.pi * (i + 0.5) / n) - 8 * (i % 2), 34 - 6 * (i % 3))


def cat(ctx, x, y, s=1.0, rgb=hex_rgb(0xF0944A), shade=hex_rgb(0xD0702A), flip=False, mood="smile"):
    """A sitting cat."""
    with at(ctx, x, y, s, flip):
        d.ground(ctx, 0, 200, 0, 18)
        curve(ctx, shade, 26, (52, -24), (120, -10, 146, -70, 112, -120))
        block(ctx, rgb, (-46, -170, 40), (46, -170, 40), (74, 0, 40), (-74, 0, 40))
        for dx in (-26, 22):
            pill(ctx, shade, dx, -10, dx + 10, -10, 22)
        for side in (-1, 1):
            block(ctx, shade if side > 0 else rgb, (side * 74, -300, 8), (side * 78, -210, 10), (side * 14, -250, 10))
        block(ctx, rgb, (-84, -262, 60), (84, -262, 60), (80, -134, 54), (-80, -134, 54))
        for dx in (-22, 0, 22):
            pill(ctx, shade, dx, -258, dx, -238, 9)
        for ex, r in ((-22, 22), (40, 20)):
            if mood == "shut":
                shut_eye(ctx, ex, -198, r, width=7)
            else:
                eye(ctx, ex, -198, r, (0.2, 0.05))
        disc(ctx, hex_rgb(0xFF9AA6), 14, -172, 8, 6)
        smile(ctx, 14, -160, 14, INK, 5)
        for side, x0 in ((-1, -40), (1, 66)):
            for dy in (-4, 8):
                pill(ctx, WHITE, x0, -164 + dy / 2, x0 + side * 34, -168 + dy * 2, 4)


def gull(ctx, x, y, s=1.0, flip=False):
    with at(ctx, x, y, s, flip):
        for dx in (-12, 12):
            pill(ctx, hex_rgb(0xFF9130), dx, -26, dx, -4, 7)
            pill(ctx, hex_rgb(0xFF9130), dx, -3, dx + 14, -3, 7)
        block(ctx, STEEL_SH, (-104, -70, 8), (-30, -100, 20), (20, -60, 20), (-40, -36, 20))
        block(ctx, WHITE, (-52, -92, 40), (34, -110, 30), (44, -40, 40), (-34, -22, 40))
        block(ctx, STEEL, (-84, -72, 8), (0, -92, 20), (22, -56, 20), (-26, -40, 20))
        disc(ctx, WHITE, 34, -126, 34)
        eye(ctx, 44, -132, 11, (0.2, 0))
        block(ctx, GOLD, (58, -134, 6), (100, -118, 7), (60, -112, 6))


def big_dog(ctx, x, y, s, coat, shade, flip=False):
    """A neighbour's dog: like Fleka, in another coat and without a cap."""
    with instead(F_WHITE=coat, F_SHADE=shade, F_BLACK=shade, F_MUZZLE=CREAM, checker_scarf=nothing, captain_cap=nothing):
        fleka(ctx, x, y, "cheer" if flip is None else "happy", bool(flip), s)


# ---------------------------------------------------------------- places

def sun(ctx, x, y, r=60):
    for i in range(12):
        a = math.radians(30 * i)
        pill(ctx, GOLD, x + r * 1.28 * math.cos(a), y + r * 1.28 * math.sin(a), x + r * 1.52 * math.cos(a), y + r * 1.52 * math.sin(a), r * 0.16)
    disc(ctx, GOLD, x, y, r)


def moon(ctx, x, y, r=56, sky_rgb=NIGHT):
    disc(ctx, MOON, x, y, r)
    disc(ctx, sky_rgb, x + r * 0.42, y - r * 0.2, r * 0.82)


def stars(ctx, *points):
    for x, y in points:
        sparkle(ctx, x, y, 15, MOON)




def parasol(ctx, x, y, s=1.0):
    with at(ctx, x, y, s, degrees=-7):
        pill(ctx, WOOD_LT, 0, 0, 0, -470, 16)
        dome = lambda: (ctx.new_sub_path(), ctx.arc(0, -400, 250, math.pi, 2 * math.pi), ctx.close_path())
        ctx.save()
        ctx.translate(0, -400)
        ctx.scale(1, 0.62)
        ctx.translate(0, 400)
        dome()
        ctx.clip()
        ctx.set_source_rgb(*hex_rgb(0xFFDCA8))
        ctx.paint()
        for a0, a1 in ((-250, -160), (-55, 55), (160, 250)):
            poly(ctx, [(0, -660), (a0, -395), (a1, -395)])
            fill(ctx, RED)
        ctx.restore()


def train(ctx, x, y, cars=2, rider=None):
    """A train standing on the rail at y, its nose at x, the rest to the right. rider(ctx) is drawn in the second window."""
    for c in range(cars):
        x0 = x + c * 700
        for wx in (130, 250, 470, 590):
            disc(ctx, INK, x0 + wx, y - 22, 34)
            disc(ctx, STEEL, x0 + wx, y - 22, 14)
        nose = 130 if c == 0 else 20
        body = [(x0, y - 400, nose), (x0 + 686, y - 400, 20), (x0 + 686, y - 44, 10), (x0, y - 44, 30)]
        block(ctx, RED, *body)
        with inside(ctx, *body):
            ctx.rectangle(x0, y - 170, 700, 34)
            fill(ctx, WHITE)
            ctx.rectangle(x0, y - 74, 700, 40)
            fill(ctx, RED_SH)
        first = 40 if c == 0 else 70
        for i in range(3):
            wx = x0 + first + i * 214
            glass_ = [(wx, y - 350, 60 if c == 0 and i == 0 else 16), (wx + 176, y - 350, 16), (wx + 176, y - 200, 16), (wx, y - 200, 16)]
            block(ctx, hex_rgb(0xCDEBF8), *glass_)
            if rider and c == 0 and i == 1:
                with inside(ctx, *glass_):
                    rider(wx + 88, y - 200)


def fleka(ctx, x, y=FLOOR, frame="rest", flip=False, s=0.56, deco=False):
    def figure():
        with at(ctx, x, y, s, flip):
            ctx.translate(-512, -955)
            d.fleka_figure(ctx, frame)
    edged(ctx, figure, 5)
    if deco:
        with at(ctx, x, y, s, flip):
            ctx.translate(-512, -955)
            d.fleka_deco(ctx, frame)


def munching(ctx, x, s=0.64, size=1.75):
    """Fleka with a fish in his mouth, delighted."""
    fleka(ctx, x, frame="chew", s=s)
    fish(ctx, x, FLOOR - 392 * s, s * size, 95)


def seated(ctx, name, x, frame="rest", flip=False, seat=hex_rgb(0x2FA89B)):
    """Ana or Ivan on a chair: their upper half, lowered, and new legs."""
    with at(ctx, x, FLOOR, 1.0, flip):
        ctx.translate(-300, -690)
        for p in ((214, 430, 200, 612), (212, 620, 204, 680), (382, 620, 390, 680)):
            pill(ctx, seat, *p, 22)
        pill(ctx, seat, 206, 614, 388, 614, 26)
        cut, low = (494, 76) if name == "Ana" else (560, 46)
        if name == "Ana":
            limb(ctx, hex_rgb(0xD63A32), 50, (300, 574), (446, 578), (452, 652))
            pill(ctx, d.A_NAVY, 444, 676, 500, 676, 27)
        else:
            limb(ctx, hex_rgb(0x244B8A), 60, (300, 590), (452, 596), (456, 650))
            block(ctx, hex_rgb(0x244B8A), (426, 640, 8), (486, 640, 8), (520, 660, 16), (520, 690, 12), (426, 690, 12))
        ctx.save()
        ctx.rectangle(-300, -300, 1300, 300 + cut + low)
        ctx.clip()
        ctx.translate(0, low)
        with instead(fish=nothing):
            d.CAST_DRAW["Cast" + name](ctx, frame)
        ctx.restore()
        if name == "Ana":
            limb(ctx, d.A_RED, 54, (276, 572), (408, 578), (408, 652))
            pill(ctx, d.A_NAVY, 398, 676, 456, 676, 27)
        else:
            limb(ctx, d.I_BLUE, 62, (320, 590), (396, 596), (398, 650))
            block(ctx, d.I_BLUE, (366, 640, 8), (428, 640, 8), (464, 660, 16), (464, 690, 12), (366, 690, 12))
            limb(ctx, d.I_COAT, 92, (224, 580), (346, 588))


def bistro(ctx, x, w=320, y=596, rgb=hex_rgb(0x2FA89B)):
    """A small round table."""
    pill(ctx, rgb, x, y + 10, x, FLOOR - 14, 26)
    pill(ctx, rgb, x - 66, FLOOR - 11, x + 66, FLOOR - 11, 22)
    pill(ctx, rgb, x - w / 2, y + 12, x + w / 2, y + 12, 24)


def table(ctx, x, w, y=600, rgb=WOOD):
    """A long one. Whoever is drawn before it stands behind it."""
    for side in (-1, 1):
        pill(ctx, rgb, x + side * (w / 2 - 50), y + 10, x + side * (w / 2 - 36), FLOOR - 12, 26)
    pill(ctx, rgb, x - w / 2, y + 15, x + w / 2, y + 15, 30)


def stove(ctx, x):
    block(ctx, STEEL, (x - 140, 566, 16), (x + 140, 566, 16), (x + 140, FLOOR, 10), (x - 140, FLOOR, 10))
    block(ctx, hex_rgb(0xFF9A4D), (x - 96, 656, 16), (x + 96, 656, 16), (x + 96, 796, 16), (x - 96, 796, 16))
    for dx in (-70, 0, 70):
        disc(ctx, STEEL_SH, x + dx, 612, 15)
    pot(ctx, x, 566, 1.05)


def window(ctx, x, y, w, h, rgb, wide_open=False):
    """A frame and one colour behind it."""
    if wide_open:
        for side, edge in ((-1, x), (1, x + w)):
            pane = [(edge, y, 4), (edge + side * 92, y - 40, 8), (edge + side * 92, y + h + 40, 8), (edge, y + h, 4)]
            block(ctx, WOOD_LT, *pane)
            block(ctx, hex_rgb(0xD9F1FC), (edge + side * 26, y + 16, 4), (edge + side * 70, y - 4, 4), (edge + side * 70, y + h + 4, 4), (edge + side * 26, y + h - 16, 4))
    rrect(ctx, x, y, w, h, 14)
    ctx.set_source_rgb(*rgb)
    ctx.fill_preserve()
    stroke(ctx, WOOD_LT, 30)
    if not wide_open:
        pill(ctx, WOOD_LT, x + w / 2, y, x + w / 2, y + h, 16)
        pill(ctx, WOOD_LT, x, y + h * 0.46, x + w, y + h * 0.46, 16)
    pill(ctx, WOOD_LT, x - 34, y + h + 18, x + w + 34, y + h + 18, 26)


def rain(ctx, x, y, w, h):
    for i in range(6):
        for j in range(3):
            rx, ry = x + 26 + (i + 0.45 * (j % 2)) * (w - 40) / 6, y + 26 + j * h / 3
            pill(ctx, hex_rgb(0xDDF0FA), rx, ry, rx - 12, ry + 40, 9)


def cushion(ctx, x, w=470):
    """Fleka's bed."""
    disc(ctx, hex_rgb(0x8A6FB8), x, FLOOR - 24, w / 2, 40)
    disc(ctx, hex_rgb(0xBBA4DC), x, FLOOR - 36, w / 2 - 40, 22)


def cottage(ctx, x, wall, roof, pane, shutter):
    """The old house, small enough to have people in front of it."""
    block(ctx, wall, (x + 110, 130, 4), (x + 180, 130, 4), (x + 180, 300, 0), (x + 110, 300, 0))
    block(ctx, roof, (x - 330, 390, 14), (x - 190, 200, 16), (x + 190, 200, 16), (x + 330, 390, 14))
    block(ctx, wall, (x - 280, 384, 0), (x + 280, 384, 0), (x + 280, FLOOR, 0), (x - 280, FLOOR, 0))
    for wx, tilt in ((x - 160, 0), (x + 160, 9)):
        block(ctx, pane, (wx - 44, 460, 6), (wx + 44, 460, 6), (wx + 44, 580, 6), (wx - 44, 580, 6))
        for side in (-1, 1):
            with turned(ctx, wx + side * 68, 460, tilt):
                block(ctx, shutter, (wx + side * 50, 452, 4), (wx + side * 92, 452, 4), (wx + side * 92, 588, 4), (wx + side * 50, 588, 4))
    block(ctx, shutter, (x - 62, 640, 14), (x + 62, 640, 14), (x + 62, FLOOR, 0), (x - 62, FLOOR, 0))
    disc(ctx, GOLD, x + 38, 750, 9)


def tooth(ctx, x, y, s=1.0, rgb=WHITE):
    with at(ctx, x, y, s):
        block(ctx, rgb, (-52, -64, 34), (0, -52, 20), (52, -64, 34), (44, 14, 20), (30, 60, 12), (8, 16, 10), (-8, 16, 10), (-30, 60, 12), (-44, 14, 20))


def cloche(ctx, x, y):
    """A silver lid: something is under it."""
    disc(ctx, STEEL_SH, x, y - 158, 15)
    ctx.new_sub_path()
    ctx.arc(x, y - 20, 124, math.pi, 2 * math.pi)
    ctx.close_path()
    fill(ctx, STEEL)
    pill(ctx, STEEL_SH, x - 134, y - 12, x + 134, y - 12, 18)


def swim_ring(ctx, x, y, part):
    """Round somebody's waist: the back of it first, the front after them."""
    for i in range(6):
        a = math.pi * i / 6 + (0 if part == "front" else math.pi)
        ctx.save()
        ctx.translate(x, y)
        ctx.scale(1, 0.3)
        ctx.new_sub_path()
        ctx.arc(0, 0, 196, a, a + math.pi / 6 + 0.01)
        ctx.restore()
        ctx.set_source_rgb(*(RED if i % 2 else hex_rgb(0xFFDCA8)))
        ctx.set_line_width(58)
        ctx.set_line_cap(cairo.LINE_CAP_BUTT)
        ctx.stroke()


# ---------------------------------------------------------------- the stories
#
# Each function draws one story twice: end=False is where it starts, end=True how it turned out.

SCENES = {}
DUSK, DEEP = hex_rgb(0x4B5A97), hex_rgb(0x3B2A55)


def story(chapter):
    def keep(draw):
        SCENES[chapter] = draw
        return draw
    return keep


@story("ec02")
def fleka_the_dog(ctx, end):
    floor(ctx)
    if end:
        who(ctx, "Goran", 400, frame="sad")
        for x, y in ((330, 400), (468, 420), (480, 510)):
            drop(ctx, x, y, 17)
        bistro(ctx, 740, 280)
        plate(ctx, 740, 596, 190)
        munching(ctx, 1160, 0.7)
    else:
        stove(ctx, 220)
        ivan(ctx, 540, frame="talk", flip=True)
        fleka(ctx, 880, s=0.42)
        seated(ctx, "Ana", 1335, flip=True)
        book(ctx, 1155, 616, 1.05, -8)


@story("ec03")
def grandma_and_the_fish(ctx, end):
    floor(ctx)
    stove(ctx, 250)
    if end:  # behind her back
        who(ctx, "Baka", 610, frame="idle", flip=True)
        munching(ctx, 1190, 0.7)
    else:
        who(ctx, "Baka", 650, frame="think")
        seated(ctx, "Ana", 1290, flip=True)
        book(ctx, 1110, 616, 1.05, -8, BLUE)


@story("ec04")
def fleka_awake(ctx, end):
    card(ctx, DUSK)
    floor(ctx)
    bed(ctx, 1130, FLOOR, 620, hex_rgb(0x5AA9DD), hex_rgb(0xBFE3F6), lambda: ivan(ctx, 1130, 930, "sad" if end else "blink"))
    fleka(ctx, 450, frame="howl" if end else "wired", s=0.62)
    if end:
        for x, y, s, rgb in ((690, 300, 2.3, GOLD), (170, 420, 2.0, d.F_PINK), (790, 190, 1.7, d.F_PINK)):
            note(ctx, x, y, s, rgb)
    else:
        for x, y, size in ((1340, 270, 42), (1400, 180, 56), (1470, 70, 72)):
            snore(ctx, x, y, size, MOON)


@story("ec05")
def who_is_he_waiting_for(ctx, end):
    floor(ctx)
    if end:
        fleka(ctx, 480, frame="love", s=0.64, deco=True)
        with at(ctx, 940, FLOOR, 1.1):  # her basket
            for dx in (-36, 2):
                pill(ctx, CAKE_SH, dx, -110, dx + 6, -206, 42)
            fish(ctx, 50, -140, 0.62, 200)
            block(ctx, WOOD, (-94, -120, 8), (94, -120, 8), (74, 0, 16), (-74, 0, 16))
        who(ctx, "Baka", 1260, frame="happy2", flip=True)
    else:
        who(ctx, "Ana", 300, frame="think")
        ivan(ctx, 680, frame="think")
        fleka(ctx, 1240, frame="think", s=0.62)


@story("ec06")
def off_to_the_seaside(ctx, end):
    if end:  # the cinema
        card(ctx, DEEP)
        poly(ctx, [(1560, 40), (0, 250), (0, 560)])
        fill(ctx, WHITE, 0.12)
        for x in (290, 1310, 800):
            block(ctx, RED if x == 800 else RED_SH, (x - 210, 420 if x == 800 else 500, 80), (x + 210, 420 if x == 800 else 500, 80), (x + 210, H, 0), (x - 210, H, 0))
        fleka(ctx, 800, 884, "cheer", s=0.68)
        popcorn(ctx, 800, 900, 1.6)
        for x, y in ((470, 330), (1140, 280), (560, 200), (1060, 420), (400, 470), (1230, 420)):
            disc(ctx, hex_rgb(0xFFF0BF), x, y, 20)
            disc(ctx, hex_rgb(0xF6D27A), x + 5, y + 5, 7)
        return
    floor(ctx)
    suitcase(ctx, 160, FLOOR, 1.05)
    swim_ring(ctx, 490, 716, "back")
    ivan(ctx, 490)
    swim_ring(ctx, 490, 716, "front")
    fleka(ctx, 920, frame="happy", s=0.46)
    who(ctx, "Ana", 1320, frame="idle", flip=True)


@story("ec07")
def bath_time(ctx, end):
    floor(ctx)
    if end:
        who(ctx, "Baka", 220, frame="sad")
        tub(ctx, 640, FLOOR, 460)
        suds(ctx, 640, 642, 420)
        window(ctx, 1040, 130, 340, 420, SKY, True)
        fleka_running(ctx, 1170, 560, s=0.52)
        for x, y, r in ((1172, 170, 26), (1212, 150, 32), (1258, 172, 24), (880, 560, 26), (920, 480, 20), (960, 590, 16)):
            d.bubble(ctx, x, y, r)
    else:
        who(ctx, "Baka", 380, frame="idle")
        tub(ctx, 860, FLOOR, 480)
        suds(ctx, 860, 642, 440)
        fleka(ctx, 1360, frame="think", flip=True, s=0.56)


@story("ec08")
def cold_outside(ctx, end):
    floor(ctx)
    window(ctx, 620, 110, 380, 400, hex_rgb(0x8FA9BE), end)
    rain(ctx, 620, 110, 380, 400)
    if end:
        fleka(ctx, 810, frame="cheer", s=0.56)
        who(ctx, "Ana", 1390, frame="sad", flip=True)
        for y, x0, x1 in ((250, 480, 210), (390, 470, 130), (190, 1130, 1420)):
            k = 1 if x1 > x0 else -1
            curve(ctx, STEEL, 15, (x0, y), ((x0 * 2 + x1) / 3, y - 40, (x0 + 2 * x1) / 3, y + 40, x1, y), (x1 + k * 70, y - 28, x1 + k * 40, y - 80, x1, y - 58))
        for x, y in ((360, 560), (250, 660), (450, 680), (1110, 480), (1150, 640)):
            drop(ctx, x, y, 20)
    else:
        who(ctx, "Ana", 330)
        fleka(ctx, 1290, frame="beg", flip=True, s=0.58)


@story("ec09")
def train_to_split(ctx, end):
    floor(ctx)
    if end:
        ivan(ctx, 250, frame="sad")
        who(ctx, "Ana", 560, frame="sad")
        with at(ctx, 730, FLOOR, 1.18):
            train(ctx, 0, 0, 1, rider=lambda x, y: fleka(ctx, x, y + 104, "happy", s=0.3))
    else:
        pill(ctx, NAVY, 800, FLOOR - 8, 800, 200, 24)
        clock(ctx, 800, 140, 120, 6, 55)
        who(ctx, "Ana", 330)
        suitcase(ctx, 610, FLOOR, 1.0)
        fleka(ctx, 960, s=0.46, frame="think")
        ivan(ctx, 1340, flip=True)


@story("ec10")
def the_old_house(ctx, end):
    if end:
        card(ctx, NIGHT)
        moon(ctx, 190, 150, 74)
        stars(ctx, (390, 110), (1480, 140), (1380, 300))
        floor(ctx, 0, W)
        cottage(ctx, 960, hex_rgb(0xA9A3B8), hex_rgb(0x9A4A3A), hex_rgb(0xFFD978), hex_rgb(0x4A8575))
        with inside(ctx, (0, 0, 70), (W, 0, 70), (W, H, 70), (0, H, 70)):
            poly(ctx, [(690, 660), (690, 760), (0, 846), (0, 580)])
            fill(ctx, MOON, 0.5)
            train(ctx, 660, FLOOR)
        fleka(ctx, 330, frame="howl", s=0.58)
        for x, y, s in ((560, 330, 2.2), (110, 380, 1.8)):
            note(ctx, x, y, s, GOLD)
        for k, x in ((-1, 610), (1, 1310)):  # everything shakes
            for y in (180, 260, 340):
                curve(ctx, WHITE, 12, (x, y), (x + k * 24, y + 14, x + k * 24, y + 38, x, y + 52))
    else:
        floor(ctx)
        cottage(ctx, 800, hex_rgb(0xE6D7B8), hex_rgb(0xD96F4E), hex_rgb(0x9FD3EA), hex_rgb(0x4A8575))
        who(ctx, "Ana", 290)
        who(ctx, "Baka", 1310, flip=True)


@story("ec11")
def the_black_cake(ctx, end):
    floor(ctx)
    if end:
        head(ctx, 760, 612, 0.72, "chew", lambda: [disc(ctx, BURNT, x, y, r) for x, y, r in (
            (420, 560, 17), (452, 584, 25), (512, 592, 28), (574, 582, 24), (606, 556, 15), (380, 520, 9), (650, 530, 10))])
        table(ctx, 800, 1060)
        cake(ctx, 1170, 602, 1.15, BURNT, hex_rgb(0x6B5550), cut=True, cherries=False)
        crumbs(ctx, 960, 598, 80, BURNT)
        edged(ctx, lambda: gull(ctx, 400, 602, 1.25), 5)
    else:
        who(ctx, "Baka", 350, frame="idle")
        bistro(ctx, 800, 360)
        cloche(ctx, 800, 598)
        who(ctx, "Ana", 1260, flip=True)


@story("ec12")
def in_the_cafe(ctx, end):
    floor(ctx)
    seated(ctx, "Ana", 390, "sad" if end else "rest")
    bistro(ctx, 790, 340)
    for p in ((1180 - 100, 720, 1180 - 112, 834), (1180 + 100, 720, 1180 + 112, 834), (1080, 716, 1280, 716)):  # Fleka has a seat too
        pill(ctx, hex_rgb(0x2FA89B), *p, 26)
    fleka(ctx, 1180, 706, "wired" if end else "happy", True, 0.58)
    if end:
        glass(ctx, 700, 598, 1.25)
        cup(ctx, 880, 598, 1.3)
        for a in (-62, -31, 0, 31, 62):
            a = math.radians(a)
            pill(ctx, GOLD, 1180 + 310 * math.sin(a), 440 - 300 * math.cos(a), 1180 + 366 * math.sin(a), 440 - 356 * math.cos(a), 16)


@story("ec13")
def were_hungry(ctx, end):
    floor(ctx)
    if end:
        ivan(ctx, 250, frame="sad")
        who(ctx, "Ana", 570, frame="sad")
        bistro(ctx, 860, 240)
        plate(ctx, 860, 596, 190)
        munching(ctx, 1240, 0.68)
    else:
        ivan(ctx, 260, frame="sad")
        who(ctx, "Ana", 620, frame="sad")
        bistro(ctx, 990, 280)
        pot(ctx, 990, 598, 1.0, RED)
        who(ctx, "Baka", 1330, flip=True)


@story("ec14")
def my_fish(ctx, end):
    floor(ctx)
    if end:
        ivan(ctx, 420, frame="happy2")
        beer(ctx, 616, 510, 1.3)
        munching(ctx, 1100, 0.74, 2.5)
    else:
        parasol(ctx, 390, FLOOR, 1.2)
        ivan(ctx, 500)
        table(ctx, 790, 620)
        plate(ctx, 780, 600, 330)
        fish(ctx, 780, 548, 1.6, 90)
        beer(ctx, 1010, 600, 1.2)
        who(ctx, "Ana", 1330, flip=True)


@story("ec15")
def where_is_fleka(ctx, end):
    if end:
        disc(ctx, SAND, 800, FLOOR + 10, 760, 50)
        parasol(ctx, 420, FLOOR, 1.3)
        block(ctx, BLUE, (560, 812, 12), (1130, 812, 12), (1190, 872, 12), (500, 872, 12))
        fleka(ctx, 850, frame="happy", s=0.66)
        with at(ctx, 850, FLOOR, 0.66):  # sunglasses
            with turned(ctx, 0, -355, -2):
                for x in (-94, 94):
                    block(ctx, RED, (x - 92, -630, 24), (x + 92, -630, 24), (x + 74, -484, 58), (x - 74, -484, 58))
                    block(ctx, INK, (x - 74, -612, 16), (x + 74, -612, 16), (x + 58, -500, 46), (x - 58, -500, 46))
                pill(ctx, RED, -20, -606, 20, -606, 20)
        bag(ctx, 1270, 760, 1.05, degrees=84)
    else:
        floor(ctx)
        who(ctx, "Ana", 330, frame="think")
        cushion(ctx, 810)
        who(ctx, "Baka", 1320, frame="sad", flip=True)


@story("ec16")
def the_birthday(ctx, end):
    floor(ctx)
    if end:
        balloon(ctx, 200, 220, RED, 300)
        balloon(ctx, 310, 150, GOLD, 330)
        who(ctx, "Baka", 590, frame="happy")
        fleka(ctx, 1070, frame="love", s=0.64)
        with at(ctx, 1064, FLOOR, 0.64):  # a party hat over his cap
            block(ctx, d.F_PINK, (-88, -900, 10), (0, -1090, 12), (88, -900, 10))
            disc(ctx, GOLD, 0, -1090, 26)
            for x, y, r in ((-60, -395, 26), (8, -372, 32), (70, -392, 24), (112, -430, 15)):
                disc(ctx, CREAM, x, y, r)
        bag(ctx, 1330, 762, 1.0, degrees=84)
    else:
        ivan(ctx, 320)
        parcel(ctx, 486, 632, 1.05, hex_rgb(0x9268EC))
        who(ctx, "Ana", 850, frame="idle")
        bag(ctx, 1120, FLOOR, 1.1)
        fleka(ctx, 1370, frame="happy", flip=True, s=0.48)


@story("ec17")
def grandma_in_germany(ctx, end):
    floor(ctx)
    if end:
        fleka(ctx, 560, frame="cry", s=0.74)
        for x, y, s in ((400, 640, 26), (770, 660, 22), (430, 740, 18)):
            drop(ctx, x, y, s)
        with at(ctx, 1190, FLOOR, 1.12, degrees=5):  # the picture she sent
            block(ctx, INK, (-160, -500, 34), (160, -500, 34), (160, 0, 34), (-160, 0, 34))
            block(ctx, hex_rgb(0xBEE3C8), (-134, -468, 14), (134, -468, 14), (134, -34, 14), (-134, -34, 14))
            fish(ctx, 0, -216, 1.25, 90)
            heart(ctx, 0, -360, 46, RED)
    else:
        who(ctx, "Baka", 760)
        table(ctx, 780, 660)
        glass(ctx, 560, 602, 1.2)
        pill(ctx, STEEL_SH, 1010, 594, 1010, 330, 14)  # a little flag on the table
        for i, rgb in enumerate((INK, RED, GOLD)):
            ctx.rectangle(1012, 336 + 38 * i, 190, 38.5)
            fill(ctx, rgb)
        disc(ctx, STEEL_SH, 1010, 598, 34, 10)
        suitcase(ctx, 1330, FLOOR, 1.2)


@story("ec18")
def whos_that(ctx, end):
    floor(ctx)
    if end:
        who(ctx, "Baka", 230, frame="idle")
        fleka_lying(ctx, 800, 602, s=0.56)
        table(ctx, 800, 780)
        with instead(G_SHIRT=hex_rgb(0x96694A), G_WINE=hex_rgb(0xA9774F), G_WINE_SH=hex_rgb(0x4A5570)):
            who(ctx, "Goran", 1390, flip=True)
    else:
        who(ctx, "Baka", 290, frame="think")
        block(ctx, WOOD_LT, (570, 60, 20), (1540, 60, 20), (1540, FLOOR, 0), (570, FLOOR, 0))
        block(ctx, NIGHT, (606, 96, 6), (1504, 96, 6), (1504, FLOOR, 0), (606, FLOOR, 0))
        moon(ctx, 1080, 180, 50)
        dark = hex_rgb(0x1B2350)
        shape(ctx, lambda: who(ctx, "Ana", 800, s=0.92), dark)
        shape(ctx, lambda: ivan(ctx, 1060, s=0.92), dark)
        shape(ctx, lambda: who(ctx, "Goran", 1340, s=0.98, flip=True), dark)


@story("ec19")
def whose_dog(ctx, end):
    floor(ctx)
    if end:
        who(ctx, "Baka", 360, frame="happy2")
        fleka(ctx, 930, frame="love", s=0.68, deco=True)
        for x, y, r in ((896, 588, 18), (934, 600, 22), (972, 586, 16)):
            disc(ctx, CREAM, x, y, r)
        cake(ctx, 1380, FLOOR, 1.25, cut=True)
    else:
        who(ctx, "Ana", 340)
        fleka(ctx, 800, s=0.58)
        ivan(ctx, 1270, frame="think", flip=True)


@story("ec20")
def at_the_dentist(ctx, end):
    floor(ctx)
    if end:
        with at(ctx, 1140, 524, 1.05):  # the dentist, as far behind the chair as possible
            green = hex_rgb(0x4FB9A5)
            block(ctx, green, (-110, 60, 60), (110, 60, 60), (130, 306, 20), (-130, 306, 20))
            block(ctx, d.G_SKIN, (-96, -120, 50), (96, -120, 50), (90, 80, 70), (-90, 80, 70))
            block(ctx, green, (-104, -70, 10), (-96, -160, 60), (96, -160, 60), (104, -70, 10))
            for x, r in ((-44, 32), (26, 32)):
                eye(ctx, x, -24, r, (-0.4, 0.1), pupil=0.7)
            for x0, x1, y0, y1 in ((-78, -26, -52, -72), (8, 60, -72, -52)):
                brow(ctx, INK, x0, y0, x1, y1, 11)
            block(ctx, hex_rgb(0xD5E3EC), (-86, 14, 14), (80, 14, 14), (62, 84, 40), (-66, 84, 40))
            drop(ctx, 134, -60, 20)
            drop(ctx, 122, -140, 15)
        block(ctx, STEEL_SH, (610, 780, 0), (770, 780, 0), (810, FLOOR, 12), (570, FLOOR, 12))
        block(ctx, hex_rgb(0x5E9FD6), (450, 330, 110), (930, 330, 110), (960, 800, 70), (420, 800, 70))
        fleka(ctx, 690, 790, "teeth", s=0.68)
        sparkle(ctx, 772, 480, 34)
    else:
        who(ctx, "Ana", 330)
        fleka(ctx, 850, flip=True, s=0.58)
        curve(ctx, RED, 14, (500, 560), (540, 740, 680, 800, 782, 676))
        pill(ctx, STEEL_SH, 1330, FLOOR - 8, 1330, 330, 24)
        block(ctx, NAVY, (1180, 130, 40), (1480, 130, 40), (1480, 430, 40), (1180, 430, 40))
        tooth(ctx, 1330, 284, 1.7)


@story("ec21")
def where_from(ctx, end):
    floor(ctx)
    if end:
        head(ctx, 800, 612, 0.74, "cheer")
        table(ctx, 800, 1180)
        for x, n in ((390, 4), (1240, 7)):
            for i in range(n):
                plate(ctx, x + 8 * (i % 2), 602 - 24 * i, 230)
        crumbs(ctx, 570, 598, 70)
        crumbs(ctx, 1010, 598, 60)
        sun(ctx, 230, 200, 64)
        disc(ctx, NIGHT, 1390, 200, 84)
        moon(ctx, 1380, 200, 52)
    else:
        who(ctx, "Ana", 330)
        fleka(ctx, 800, frame="oops", s=0.58)
        who(ctx, "Luka", 1300, flip=True)
        for x in (1000, 1070, 1140):
            disc(ctx, SAND_SH, x, FLOOR - 6, 22, 11)


@story("ec22")
def no_cake(ctx, end):
    floor(ctx)
    if end:
        fleka_lying(ctx, 760, frame="talk", s=0.78, zzz=False)
        cake(ctx, 1390, FLOOR, 0.9, cut=True)
        crumbs(ctx, 1230, FLOOR - 4, 60)
        with at(ctx, 1010, 260, 1.35):
            curve(ctx, d.K_BLUE, 26, (-44, -60), (-40, -130, 60, -130, 52, -54), (46, -10, 4, -8, 4, 40))
            disc(ctx, d.K_BLUE, 4, 86, 17)
    else:
        who(ctx, "Baka", 390, frame="sad")
        bistro(ctx, 800, 320)
        plate(ctx, 800, 596, 240)
        crumbs(ctx, 800, 576, 80)
        ivan(ctx, 1230, flip=True)


@story("ec23")
def how_does_he_feel(ctx, end):
    floor(ctx)
    if end:
        who(ctx, "Luka", 370, frame="happy2")
        fleka(ctx, 890, frame="cheer", s=0.64, deco=True)
        bowl(ctx, 1350, FLOOR, 250)
        fish(ctx, 1350, FLOOR - 120, 1.15, 68)
    else:
        who(ctx, "Ana", 290, frame="think")
        cushion(ctx, 780, 520)
        fleka(ctx, 780, FLOOR - 20, "sick", s=0.56)
        bowl(ctx, 1090, FLOOR, 150, hex_rgb(0xB9824A))
        who(ctx, "Baka", 1360, frame="think", flip=True)


@story("ec24")
def where_was_he(ctx, end):
    if end:
        floor(ctx)
        fleka_lying(ctx, 700, s=0.78)
        fish(ctx, 1400, FLOOR - 40, 1.25, 90, bones=True)
    else:
        card(ctx, NIGHT)
        moon(ctx, 1360, 170, 74)
        stars(ctx, (1180, 120), (1480, 330), (120, 180))
        floor(ctx)
        poly(ctx, [(300, 170), (90, FLOOR), (510, FLOOR)])
        fill(ctx, MOON, 0.2)
        pill(ctx, INK, 300, FLOOR - 6, 300, 170, 22)
        disc(ctx, MOON, 300, 140, 58)
        who(ctx, "Ana", 660, frame="sad")
        ivan(ctx, 1080, frame="sad", flip=True)


@story("ec25")
def fleka_and_the_cats(ctx, end):
    floor(ctx)
    if end:
        cat(ctx, 250, FLOOR, 1.15, mood="shut")
        fleka(ctx, 740, frame="specs", s=0.74)
        cat(ctx, 1200, FLOOR, 1.25, STEEL_SH, hex_rgb(0x6F8292), True, "shut")
        cat(ctx, 1440, FLOOR, 0.85, hex_rgb(0x5A5D6B), hex_rgb(0x41434E), True)
        heart(ctx, 430, 300, 46, RED, -0.25)
        heart(ctx, 1080, 260, 56, RED, 0.2)
    else:
        with instead(B_FRAME=d.B_SKIN):
            who(ctx, "Baka", 390, frame="think")
        bistro(ctx, 800, 320)
        ivan(ctx, 1230, frame="think", flip=True)


@story("ec26")
def are_you_hungry(ctx, end):
    floor(ctx)
    if end:
        fleka(ctx, 540, frame="beg", s=0.8)
        for i, rgb in enumerate((RED, BLUE, GOLD, LEAF, hex_rgb(0x9268EC))):
            bowl(ctx, 1080 + (12 if i % 2 else -8), FLOOR - 88 * i, 230 - 8 * i, None, rgb)
        fish(ctx, 1390, FLOOR - 40, 1.1, 92, bones=True)
    else:
        who(ctx, "Ana", 420)
        fleka(ctx, 920, frame="beg", flip=True, s=0.64)
        bowl(ctx, 1290, FLOOR, 230)


@story("ec27")
def what_hurts(ctx, end):
    floor(ctx)
    if end:
        fleka_lying(ctx, 560, frame="sick", s=0.74, zzz=False)
        with at(ctx, 560, FLOOR, 0.74):  # tomato sauce
            for x, y, r in ((-268, -84, 21), (-110, -86, 23), (-236, -46, 17), (-146, -44, 18), (-60, -120, 11)):
                disc(ctx, RED, x, y, r)
        with at(ctx, 1110, FLOOR, 1.1):  # an empty pizza box
            block(ctx, hex_rgb(0xD6BC8E), (-124, -30, 2), (124, -30, 2), (150, -240, 8), (-98, -240, 8))
            block(ctx, hex_rgb(0xE8D3AE), (-134, -36, 6), (134, -36, 6), (134, 0, 6), (-134, 0, 6))
            block(ctx, RED, (-20, -96, 4), (72, -96, 4), (32, -186, 8))
        who(ctx, "Luka", 1410, frame="sad", flip=True)
    else:
        who(ctx, "Baka", 320, frame="think")
        fleka(ctx, 790, frame="sick", s=0.62)
        ivan(ctx, 1280, frame="think", flip=True)


@story("ec28")
def who_ate_it(ctx, end):
    floor(ctx)
    if end:
        who(ctx, "Baka", 290, frame="think")
        fleka(ctx, 800, frame="scared", s=0.7)
        cat(ctx, 1350, FLOOR, 0.72, flip=True)
        fish(ctx, 1190, FLOOR - 32, 0.8, 90, bones=True)
    else:
        who(ctx, "Baka", 390, frame="sad")
        bistro(ctx, 800, 340)
        plate(ctx, 800, 596, 280)
        ivan(ctx, 1230, frame="think", flip=True)


@story("ec29")
def guests(ctx, end):
    floor(ctx)
    if end:
        big_dog(ctx, 330, FLOOR, 0.7, hex_rgb(0xD9A066), hex_rgb(0x9E6A3A))
        big_dog(ctx, 1290, FLOOR, 0.68, hex_rgb(0x9AA7B8), hex_rgb(0x5F6D80), True)
        fleka(ctx, 810, frame="cheer2", s=0.56)
        for x, y in ((330, 566), (810, 626), (1290, 574)):
            for dx, r in ((-40, 16), (0, 22), (38, 15)):
                disc(ctx, CREAM, x + dx, y - abs(dx) * 0.3, r)
    else:
        who(ctx, "Baka", 300, frame="happy2")
        table(ctx, 860, 740)
        cake(ctx, 610, 602, 0.92)
        cake(ctx, 850, 602, 0.92, hex_rgb(0x8A5A3A), hex_rgb(0xFFB3C4))
        cake(ctx, 1090, 602, 0.92, hex_rgb(0xF2D27E), hex_rgb(0x9BE3C4))
        who(ctx, "Luka", 1410, flip=True)


@story("ec30")
def two_coffees(ctx, end):
    floor(ctx)
    if end:
        who(ctx, "Mama", 300)
        fleka(ctx, 800, frame="love", s=0.64, deco=True)
        cake(ctx, 540, FLOOR, 0.8)
        cake(ctx, 1080, FLOOR, 0.8, hex_rgb(0x8A5A3A), hex_rgb(0xFFB3C4))
        who(ctx, "Petra", 1330, flip=True)
    else:
        who(ctx, "Goran", 230)
        seated(ctx, "Ana", 730)
        bistro(ctx, 1050, 240)
        seated(ctx, "Ivan", 1370, flip=True)


def plane(ctx, x, y, rider):
    """A small plane in the air, flying right. rider(x, y) is drawn in its one big window."""
    body, shade, wing = hex_rgb(0xEAF1F6), hex_rgb(0xC9D6E0), BLUE
    block(ctx, NAVY, (x - 560, y - 300, 20), (x - 430, y - 300, 20), (x - 330, y - 60, 10), (x - 500, y - 40, 10))  # the tail
    block(ctx, NAVY, (x + 20, y - 150, 14), (x + 110, y - 150, 14), (x - 60, y - 250, 16), (x - 130, y - 250, 16))  # the far wing
    hull = [(x - 540, y - 110, 60), (x + 420, y - 170, 130), (x + 560, y + 20, 90), (x + 420, y + 130, 120), (x - 380, y + 90, 110)]
    block(ctx, body, *hull)
    with inside(ctx, *hull):
        ctx.rectangle(x - 600, y + 40, 1300, 120)
        fill(ctx, shade)
        ctx.rectangle(x - 600, y + 22, 1300, 22)
        fill(ctx, RED)
    disc(ctx, hex_rgb(0xCDEBF8), x + 180, y - 70, 118)
    ctx.save()
    ctx.new_sub_path()
    ctx.arc(x + 180, y - 70, 118, 0, 2 * math.pi)
    ctx.clip()
    rider(x + 180, y + 48)
    ctx.restore()
    ctx.new_sub_path()
    ctx.arc(x + 180, y - 70, 118, 0, 2 * math.pi)
    stroke(ctx, shade, 16)
    for dx in (-330, -210, -90):
        disc(ctx, hex_rgb(0xCDEBF8), x + dx, y - 50, 34, 40)
    block(ctx, wing, (x - 150, y + 40, 16), (x + 60, y + 40, 16), (x - 150, y + 250, 24), (x - 290, y + 250, 24))
    block(ctx, hex_rgb(0xCDEBF8), (x + 400, y - 110, 20), (x + 480, y - 80, 30), (x + 520, y - 20, 14), (x + 400, y - 20, 10))


def cloud(ctx, x, y, s=1.0):
    rgb = hex_rgb(0xDDEAF3)
    with at(ctx, x, y, s):
        pill(ctx, rgb, -90, 0, 90, 0, 64)
        disc(ctx, rgb, -36, -34, 48)
        disc(ctx, rgb, 34, -26, 38)


def car(ctx, x, y, rgb=RED, shade=RED_SH, driver=None):
    """Goran's new car from the side, its nose to the right. driver(x, y) sits behind the window."""
    cabin = [(x - 190, y - 330, 70), (x + 90, y - 330, 60), (x + 200, y - 180, 20), (x - 230, y - 180, 20)]
    block(ctx, rgb, *cabin)
    pane = [(x - 158, y - 300, 44), (x + 74, y - 300, 40), (x + 152, y - 186, 12), (x - 184, y - 186, 12)]
    block(ctx, hex_rgb(0xCDEBF8), *pane)
    if driver:
        with inside(ctx, *pane):
            driver(x - 20, y - 180)
    block(ctx, rgb, (x - 340, y - 200, 50), (x + 250, y - 200, 40), (x + 350, y - 150, 50), (x + 350, y - 50, 30), (x - 340, y - 50, 30))
    pill(ctx, shade, x - 320, y - 70, x + 330, y - 70, 30)
    disc(ctx, GOLD, x + 326, y - 134, 18, 24)
    for wx in (x - 200, x + 210):
        disc(ctx, INK, wx, y - 58, 60)
        disc(ctx, STEEL, wx, y - 58, 27)


@story("ec31")
def first_and_second_cake(ctx, end):
    floor(ctx)
    if end:
        for x, y, rgb in ((1130, 200, BLUE), (1420, 170, GOLD)):
            balloon(ctx, x, y, rgb, 220)
        who(ctx, "Ana", 400, frame="happy2")
        fleka(ctx, 830, frame="cheer2", s=0.62)
        plate(ctx, 1130, FLOOR, 240)
        crumbs(ctx, 1130, FLOOR - 20, 70)
        cake(ctx, 1390, FLOOR, 1.0, hex_rgb(0x8A5A3A), hex_rgb(0xFFB3C4), cut=True)
    else:
        for x, y, rgb in ((700, 250, RED), (810, 190, GOLD), (920, 260, BLUE)):
            balloon(ctx, x, y, rgb, 330)
        ivan(ctx, 420, frame="talk")
        parcel(ctx, 810, FLOOR, 1.5, LEAF, CREAM)
        who(ctx, "Luka", 1200, flip=True)


@story("ec32")
def goran_waits_in_the_car(ctx, end):
    floor(ctx)
    if end:
        car(ctx, 1190, FLOOR, driver=lambda x, y: who(ctx, "Goran", x + 10, y + 212, "sad", flip=True, s=0.5))
        who(ctx, "Ivana", 270, frame="happy2")
        fleka(ctx, 640, frame="cheer", s=0.56)
        for x, y, s, rgb in ((450, 190, 1.9, d.F_PINK), (760, 160, 1.6, GOLD), (90, 230, 1.5, BLUE)):
            note(ctx, x, y, s, rgb)
    else:
        who(ctx, "Goran", 270, frame="happy")
        car(ctx, 800, FLOOR)
        sparkle(ctx, 1040, 480, 34)
        sparkle(ctx, 600, 500, 24)
        who(ctx, "Ivana", 1370, frame="think", flip=True)


@story("ec33")
def cat_food(ctx, end):
    floor(ctx)
    if end:
        who(ctx, "Baka", 250, frame="sad")
        munching(ctx, 790, 0.72)
        bowl(ctx, 1180, FLOOR, 220, hex_rgb(0xB9824A))
        cat(ctx, 1430, FLOOR, 0.95, flip=True)
    else:
        stove(ctx, 250)
        who(ctx, "Baka", 650, frame="talk", flip=True)
        bistro(ctx, 1010, 280)
        plate(ctx, 1010, 596, 200)
        ivan(ctx, 1360, frame="think", flip=True)


@story("ec34")
def all_to_himself(ctx, end):
    floor(ctx)
    if end:
        fleka(ctx, 640, frame="love", s=0.78, deco=True)
        cake(ctx, 1130, FLOOR, 1.5, cut=True)
        crumbs(ctx, 900, FLOOR - 4, 60)
    else:
        who(ctx, "Baka", 380, frame="happy")
        bistro(ctx, 800, 340)
        cake(ctx, 800, 596, 1.15)
        ivan(ctx, 1230, frame="talk", flip=True)


@story("ec35")
def all_by_himself(ctx, end):
    if end:
        cloud(ctx, 190, 640, 1.5)
        cloud(ctx, 1330, 180, 1.3)
        sun(ctx, 640, 120, 60)
        plane(ctx, 820, 460, lambda x, y: head(ctx, x, y + 2, 0.34, "happy"))
        cloud(ctx, 1240, 780, 1.7)
    else:
        floor(ctx)
        ivan(ctx, 330, frame="think")
        who(ctx, "Ana", 860, frame="happy", flip=True)
        suitcase(ctx, 1200, FLOOR, 1.35)
        swim = hex_rgb(0xFFDCA8)
        disc(ctx, RED, 1450, FLOOR - 92, 92)
        disc(ctx, swim, 1450, FLOOR - 92, 60)
        disc(ctx, RED, 1450, FLOOR - 92, 30)


# ---------------------------------------------------------------- output

def render(path, draw, end, width=1080):
    """Transparent, and no higher than what's in it."""
    from PIL import Image
    global CARD
    CARD = None
    surface = cairo.ImageSurface(cairo.FORMAT_ARGB32, width, width * H // W)
    ctx = cairo.Context(surface)
    ctx.scale(width / W, width / W)
    draw(ctx, end)
    if CARD:  # the night falls on everyone a little
        rrect(ctx, 0, 0, W, H, 70)
        fill(ctx, CARD, 0.14)
    buf = io.BytesIO()
    surface.write_to_png(buf)
    buf.seek(0)
    image = Image.open(buf).convert("RGBA")
    if not CARD:
        top, low = image.getchannel("A").getbbox()[1::2]
        image = image.crop((0, max(0, top - 6), width, low))
    # 256 colours are enough for flat ones, and make the file a third of the size.
    image.quantize(256, method=Image.Quantize.FASTOCTREE, dither=Image.Dither.NONE).save(path, optimize=True)


def main():
    folder, only = sys.argv[1], sys.argv[2:]
    for chapter, draw in SCENES.items():
        if not only or chapter in only:
            for end in (False, True):
                render(os.path.join(folder, f"{chapter}-{'ending' if end else 'scene'}.png"), draw, end)
    print("drew", len(only or SCENES), "stories")


if __name__ == "__main__":
    main()

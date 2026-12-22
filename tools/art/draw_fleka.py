#!/usr/bin/env python3
"""Draw Fleka the Dalmatian, the cast who speak the lessons, the icons and the app icon, in a flat style:
no outlines, simple rounded shapes, one darker tone for shading, big heads and a soft ground shadow.

Usage: python3 -I tools/art/draw_fleka.py <assets.xcassets dir>
Writes Fleka, FlekaTalk, FlekaHappy, FlekaCheer, FlekaOops and FlekaLove; CastAna, CastIvan and CastBaka, each with
Happy, Sad and Talk (mouth open) variants; the tab icons, the flag and the chests; LaunchMascot, the LaunchBackground colour,
and AppIcon.appiconset/AppIcon-1024.png.
Needs: pip install cairocffi pillow
"""
import io
import json
import math
import os
import sys

import cairocffi as cairo


def hex_rgb(value):
    return ((value >> 16) & 255) / 255, ((value >> 8) & 255) / 255, (value & 255) / 255


WHITE = (1, 1, 1)
PUPIL = hex_rgb(0x3C3C3C)
MOUTH = hex_rgb(0x6E2730)
TONGUE = hex_rgb(0xFF8696)
BLUSH = hex_rgb(0xFF8A8A)
DROP = hex_rgb(0x8AD8FF)
GOLD = hex_rgb(0xFFC800)
GOLD_SH = hex_rgb(0xE6A700)


# ---------------------------------------------------------------- primitives

def ellipse(ctx, cx, cy, rx, ry, angle=0.0):
    ctx.save()
    ctx.translate(cx, cy)
    ctx.rotate(angle)
    ctx.scale(rx, ry)
    ctx.new_sub_path()
    ctx.arc(0, 0, 1, 0, 2 * math.pi)
    ctx.close_path()
    ctx.restore()


def rrect(ctx, x, y, w, h, r):
    r = max(0.0, min(r, w / 2, h / 2))
    ctx.new_sub_path()
    ctx.arc(x + w - r, y + r, r, -math.pi / 2, 0)
    ctx.arc(x + w - r, y + h - r, r, 0, math.pi / 2)
    ctx.arc(x + r, y + h - r, r, math.pi / 2, math.pi)
    ctx.arc(x + r, y + r, r, math.pi, 3 * math.pi / 2)
    ctx.close_path()


def poly(ctx, points):
    ctx.move_to(*points[0])
    for p in points[1:]:
        ctx.line_to(*p)
    ctx.close_path()


def fill(ctx, rgb, alpha=1.0):
    ctx.set_source_rgba(rgb[0], rgb[1], rgb[2], alpha)
    ctx.fill()


def stroke(ctx, rgb, width, alpha=1.0):
    ctx.set_source_rgba(rgb[0], rgb[1], rgb[2], alpha)
    ctx.set_line_width(width)
    ctx.set_line_cap(cairo.LINE_CAP_ROUND)
    ctx.set_line_join(cairo.LINE_JOIN_ROUND)
    ctx.stroke()


def shaded(ctx, path, base, shade, dx=-18, dy=-10):
    """Fill a shape in its base colour with a crescent of shade on the lower right."""
    ctx.save()
    path(ctx)
    ctx.clip()
    ctx.set_source_rgb(*shade)
    ctx.paint()
    ctx.translate(dx, dy)
    path(ctx)
    fill(ctx, base)
    ctx.restore()


def limb(ctx, a, b, c, width, rgb):
    """A bent limb: from a through a bend near b to c, with round ends."""
    ctx.move_to(*a)
    ctx.curve_to(b[0], b[1], b[0], b[1], c[0], c[1])
    stroke(ctx, rgb, width)


def ground(ctx, cx, cy, w, h=22):
    rrect(ctx, cx - w / 2, cy - h / 2, w, h, h / 2)
    fill(ctx, (0, 0, 0), 0.09)


def sparkle(ctx, cx, cy, r, rgb=GOLD):
    ctx.move_to(cx, cy - r)
    ctx.curve_to(cx + r * 0.15, cy - r * 0.15, cx + r * 0.15, cy - r * 0.15, cx + r, cy)
    ctx.curve_to(cx + r * 0.15, cy + r * 0.15, cx + r * 0.15, cy + r * 0.15, cx, cy + r)
    ctx.curve_to(cx - r * 0.15, cy + r * 0.15, cx - r * 0.15, cy + r * 0.15, cx - r, cy)
    ctx.curve_to(cx - r * 0.15, cy - r * 0.15, cx - r * 0.15, cy - r * 0.15, cx, cy - r)
    ctx.close_path()
    fill(ctx, rgb)


def heart(ctx, cx, cy, s, rgb, angle=0.0):
    ctx.save()
    ctx.translate(cx, cy)
    ctx.rotate(angle)
    ctx.scale(s, s)
    ctx.move_to(0, 0.9)
    ctx.curve_to(-1.25, 0.05, -1.05, -1.05, 0, -0.45)
    ctx.curve_to(1.05, -1.05, 1.25, 0.05, 0, 0.9)
    ctx.close_path()
    ctx.restore()
    fill(ctx, rgb)


def drop(ctx, cx, cy, s):
    ctx.move_to(cx, cy - s)
    ctx.curve_to(cx + s * 0.9, cy + s * 0.1, cx + s * 0.7, cy + s, cx, cy + s)
    ctx.curve_to(cx - s * 0.7, cy + s, cx - s * 0.9, cy + s * 0.1, cx, cy - s)
    ctx.close_path()
    fill(ctx, DROP)


# ---------------------------------------------------------------- faces

def eye(ctx, cx, cy, rx=25, ry=31, look=(4, 3), lid=0.0, lid_rgb=None, pupil=15, tilt=0.0):
    """A white eye with a big pupil; lid cuts the top flat (relaxed), tilt slants the cut."""
    ctx.save()
    ellipse(ctx, cx, cy, rx, ry)
    ctx.clip_preserve()
    fill(ctx, WHITE)
    ellipse(ctx, cx + look[0], cy + look[1], pupil, pupil * 1.08)
    fill(ctx, PUPIL)
    ellipse(ctx, cx + look[0] - pupil * 0.38, cy + look[1] - pupil * 0.42, pupil * 0.32, pupil * 0.32)
    fill(ctx, WHITE)
    if lid > 0 and lid_rgb:
        top = cy - ry - 2
        cut = cy - ry + 2 * ry * lid
        poly(ctx, [(cx - rx - 4, top), (cx + rx + 4, top), (cx + rx + 4, cut + tilt), (cx - rx - 4, cut - tilt)])
        fill(ctx, lid_rgb)
    ctx.restore()


def happy_eye(ctx, cx, cy, w=24, rgb=PUPIL, width=9):
    """A closed, smiling eye: ^."""
    ctx.move_to(cx - w, cy + w * 0.35)
    ctx.curve_to(cx - w * 0.5, cy - w * 0.55, cx + w * 0.5, cy - w * 0.55, cx + w, cy + w * 0.35)
    stroke(ctx, rgb, width)


def brow(ctx, x0, y0, x1, y1, bend=-6, rgb=PUPIL, width=12):
    ctx.move_to(x0, y0)
    ctx.curve_to((x0 + x1) / 2, (y0 + y1) / 2 + bend, (x0 + x1) / 2, (y0 + y1) / 2 + bend, x1, y1)
    stroke(ctx, rgb, width)


def smile(ctx, cx, cy, w, depth, rgb=MOUTH, width=9):
    ctx.move_to(cx - w, cy)
    ctx.curve_to(cx - w * 0.4, cy + depth, cx + w * 0.4, cy + depth, cx + w, cy)
    stroke(ctx, rgb, width)


def open_mouth(ctx, cx, cy, w, h, teeth=True):
    """A D-shaped open smile with tongue."""
    def path(c):
        c.move_to(cx - w, cy)
        c.curve_to(cx - w, cy + h * 1.25, cx + w, cy + h * 1.25, cx + w, cy)
        c.close_path()
    ctx.save()
    path(ctx)
    ctx.clip_preserve()
    fill(ctx, MOUTH)
    ellipse(ctx, cx, cy + h * 1.05, w * 0.62, h * 0.5)
    fill(ctx, TONGUE)
    if teeth:
        ctx.rectangle(cx - w, cy - 2, 2 * w, h * 0.22)
        fill(ctx, WHITE)
    ctx.restore()


def o_mouth(ctx, cx, cy, rx, ry):
    ellipse(ctx, cx, cy, rx, ry)
    fill(ctx, MOUTH)
    ellipse(ctx, cx, cy + ry * 0.45, rx * 0.6, ry * 0.4)
    fill(ctx, TONGUE)


def blush(ctx, cx, cy, rx=22, ry=12, alpha=0.32):
    ellipse(ctx, cx, cy, rx, ry)
    fill(ctx, BLUSH, alpha)


# ---------------------------------------------------------------- Ana

A_SKIN, A_SKIN_SH = hex_rgb(0xF8C9A8), hex_rgb(0xEAAE8A)
A_HAIR, A_HAIR_SH = hex_rgb(0x6B3A26), hex_rgb(0x522B1B)
A_RED, A_RED_SH = hex_rgb(0xEF4B3C), hex_rgb(0xCB3A2D)
A_TOP, A_TOP_SH = hex_rgb(0xF3F7FC), hex_rgb(0xD8E1EC)
A_NAVY, A_NAVY_SH = hex_rgb(0x2F5597), hex_rgb(0x25467C)
A_PANTS, A_PANTS_SH = hex_rgb(0x1FAE9B), hex_rgb(0x178D7E)


def arm(ctx, shoulder, elbow, hand, skin, sleeve=None, stripe=None, width=44, hand_r=23, sleeve_len=58):
    """An arm from the shoulder, bending at the elbow, with a round hand and an optional short sleeve."""
    limb(ctx, shoulder, elbow, hand, width, skin)
    ellipse(ctx, hand[0], hand[1], hand_r, hand_r); fill(ctx, skin)
    if sleeve:
        angle = math.atan2(elbow[1] - shoulder[1], elbow[0] - shoulder[0])
        w = width + 14
        ctx.save()
        ctx.translate(*shoulder)
        ctx.rotate(angle)
        rrect(ctx, -w * 0.45, -w / 2, sleeve_len + w * 0.45, w, w * 0.42)
        ctx.clip_preserve()
        fill(ctx, sleeve)
        if stripe:
            ctx.rectangle(sleeve_len - 26, -w, 13, 2 * w); fill(ctx, stripe)
        ctx.restore()


def face_parts(ctx, mood, x, y, skin, skin_sh, brow_rgb, spacing=82, look=6, lid=0.0):
    """Eyes, brows, nose and mouth for a head turned three-quarters to the right.
    x, y: the near (left) eye's centre."""
    far = x + spacing
    if mood == "happy":
        happy_eye(ctx, x, y + 4, 24)
        happy_eye(ctx, far, y + 4, 22)
        brow(ctx, x - 24, y - 44, x + 20, y - 50, -6, brow_rgb)
        brow(ctx, far - 18, y - 50, far + 22, y - 44, -6, brow_rgb)
    elif mood == "sad":
        eye(ctx, x, y + 2, look=(look - 2, 8), lid=0.22, lid_rgb=skin, tilt=-6)
        eye(ctx, far, y + 2, rx=23, look=(look - 2, 8), lid=0.22, lid_rgb=skin, tilt=6)
        brow(ctx, x - 26, y - 38, x + 22, y - 52, 4, brow_rgb)
        brow(ctx, far - 20, y - 52, far + 24, y - 38, 4, brow_rgb)
    else:
        eye(ctx, x, y, look=(look, 2), lid=lid, lid_rgb=skin)
        eye(ctx, far, y, rx=23, look=(look, 2), lid=lid, lid_rgb=skin)
        brow(ctx, x - 24, y - 46, x + 22, y - 50, -6, brow_rgb)
        brow(ctx, far - 20, y - 50, far + 22, y - 46, -6, brow_rgb)


def nose(ctx, x, y, rgb, size=1.0):
    """A rounded nose that pokes out past the right edge of the face; (x, y) is its root."""
    s = size
    ctx.move_to(x, y - 30 * s)
    ctx.curve_to(x + 20 * s, y - 12 * s, x + 46 * s, y + 4 * s, x + 40 * s, y + 20 * s)
    ctx.curve_to(x + 34 * s, y + 34 * s, x + 6 * s, y + 32 * s, x - 6 * s, y + 22 * s)
    ctx.close_path()
    fill(ctx, rgb)


def draw_ana(ctx, mood="neutral"):
    ground(ctx, 300, 698, 250)
    # Ponytail at the back of the head (the left), tied with a red scrunchie.
    def tail(c):
        c.move_to(214, 96)
        c.curve_to(120, 70, 86, 150, 104, 236)
        c.curve_to(116, 296, 150, 330, 176, 344)
        c.curve_to(150, 286, 150, 214, 196, 150)
        c.close_path()
    ctx.save()
    if mood == "happy":
        ctx.translate(214, 110); ctx.rotate(math.radians(10)); ctx.translate(-214, -110)
    shaded(ctx, tail, A_HAIR, A_HAIR_SH, 10, -8)
    ctx.restore()
    # Legs: teal culottes, ankles, red shoes pointing right.
    for x in (262, 340):
        rrect(ctx, x - 13, 612, 26, 60, 12); fill(ctx, A_SKIN_SH if x == 262 else A_SKIN)
        shaded(ctx, lambda c, x=x: rrect(c, x - 28, 662, 74, 30, 15), A_RED, A_RED_SH, -8, -6)
    def pants(c):
        c.move_to(222, 508); c.line_to(380, 508)
        c.line_to(398, 628); c.line_to(312, 628); c.line_to(301, 590); c.line_to(290, 628)
        c.line_to(204, 628); c.close_path()
    shaded(ctx, pants, A_PANTS, A_PANTS_SH)
    # Neck.
    rrect(ctx, 280, 300, 48, 80, 20); fill(ctx, A_SKIN_SH)
    # Breton top with navy stripes.
    def top(c):
        c.move_to(226, 364)
        c.curve_to(254, 352, 350, 352, 378, 364)
        c.curve_to(398, 374, 402, 392, 400, 410)
        c.line_to(390, 522); c.line_to(214, 522); c.line_to(204, 410)
        c.curve_to(202, 392, 206, 374, 226, 364)
        c.close_path()
    shaded(ctx, top, A_TOP, A_TOP_SH)
    ctx.save()
    top(ctx); ctx.clip()
    for y in (392, 428, 464, 500):
        ctx.rectangle(150, y, 300, 15); fill(ctx, A_NAVY)
    ctx.restore()
    # Arms.
    if mood == "happy":
        arm(ctx, (222, 384), (176, 440), (196, 506), A_SKIN, A_TOP, A_NAVY)
        arm(ctx, (382, 384), (452, 336), (446, 250), A_SKIN, A_TOP, A_NAVY)
    elif mood == "sad":
        arm(ctx, (222, 384), (212, 458), (276, 486), A_SKIN, A_TOP, A_NAVY)
        arm(ctx, (382, 384), (392, 458), (318, 488), A_SKIN, A_TOP, A_NAVY)
    else:
        arm(ctx, (222, 384), (196, 450), (196, 516), A_SKIN, A_TOP, A_NAVY)
        arm(ctx, (382, 384), (408, 450), (412, 516), A_SKIN, A_TOP, A_NAVY)
    # Head, turned three-quarters to the right.
    shaded(ctx, lambda c: rrect(c, 172, 80, 262, 246, 92), A_SKIN, A_SKIN_SH, 12, -10)
    nose(ctx, 414, 254, A_SKIN, 0.9)
    # Ear and earring on the near side.
    ellipse(ctx, 222, 232, 22, 30); fill(ctx, A_SKIN_SH)
    ellipse(ctx, 226, 234, 10, 16); fill(ctx, A_SKIN)
    ellipse(ctx, 224, 274, 10, 10); fill(ctx, GOLD)
    # Hair: covers the back and top, with a fringe swept to the right.
    def hair(c):
        c.move_to(176, 262)
        c.curve_to(150, 140, 214, 62, 304, 62)
        c.curve_to(390, 62, 444, 108, 440, 178)
        c.curve_to(404, 152, 356, 150, 318, 168)
        c.curve_to(290, 150, 266, 150, 250, 160)
        c.curve_to(244, 200, 246, 228, 252, 262)
        c.curve_to(236, 236, 214, 228, 196, 236)
        c.curve_to(190, 248, 182, 258, 176, 262)
        c.close_path()
    shaded(ctx, hair, A_HAIR, A_HAIR_SH, 10, -8)
    shaded(ctx, lambda c: ellipse(c, 206, 92, 30, 22, math.radians(30)), A_RED, A_RED_SH, 5, -4)
    # Face.
    face_parts(ctx, mood, 318, 222, A_SKIN, A_SKIN_SH, A_HAIR)
    if mood == "happy":
        open_mouth(ctx, 372, 282, 34, 24)
        blush(ctx, 290, 276)
    elif mood == "sad":
        ctx.move_to(352, 300); ctx.curve_to(366, 288, 382, 288, 394, 298); stroke(ctx, MOUTH, 9)
        drop(ctx, 456, 150, 16)
    elif mood == "talk":
        open_mouth(ctx, 376, 282, 20, 16, teeth=False)
        blush(ctx, 290, 276)
    else:
        smile(ctx, 376, 288, 24, 16)
        blush(ctx, 290, 276)


CAST = {"CastAna": draw_ana}



# ---------------------------------------------------------------- Ivan, the fisherman

I_SKIN, I_SKIN_SH = hex_rgb(0xE9A47E), hex_rgb(0xD48C66)
I_BEARD, I_BEARD_SH = hex_rgb(0xD8692B), hex_rgb(0xB8541F)
I_CAP, I_CAP_SH, I_CUFF = hex_rgb(0x2B4A7A), hex_rgb(0x213A61), hex_rgb(0x3B5E96)
I_COAT, I_COAT_SH = hex_rgb(0xFFC21A), hex_rgb(0xE3A400)
I_PANTS = hex_rgb(0x2B4A7A)
I_BOOT, I_BOOT_SH = hex_rgb(0x34424A), hex_rgb(0x27323A)
I_TOGGLE = hex_rgb(0x8A5A32)


def draw_ivan(ctx, mood="neutral"):
    ground(ctx, 300, 698, 290)
    # Boots and trousers.
    for x in (262, 344):
        rrect(ctx, x - 22, 590, 44, 70, 14); fill(ctx, I_PANTS)
        shaded(ctx, lambda c, x=x: rrect(c, x - 34, 636, 80, 56, 18), I_BOOT, I_BOOT_SH, -8, -6)
    # Arms behind the coat when they hang, in front when raised.
    def arms():
        if mood == "happy":
            arm(ctx, (204, 392), (168, 470), (194, 540), I_SKIN, width=54, hand_r=27)
            arm(ctx, (396, 392), (474, 340), (466, 248), I_SKIN, width=54, hand_r=27)
            # Thumb up.
            rrect(ctx, 458, 206, 20, 40, 10); fill(ctx, I_SKIN)
        elif mood == "sad":
            arm(ctx, (204, 392), (168, 470), (194, 548), I_SKIN, width=54, hand_r=27)
            arm(ctx, (396, 392), (462, 310), (412, 176), I_SKIN, width=54, hand_r=27)
        else:
            arm(ctx, (204, 392), (176, 470), (184, 550), I_SKIN, width=54, hand_r=27)
            arm(ctx, (396, 392), (424, 470), (416, 550), I_SKIN, width=54, hand_r=27)
    def sleeves():
        pts = {"happy": [((204, 392), (168, 470)), ((396, 392), (474, 340))],
               "sad": [((204, 392), (168, 470)), ((396, 392), (462, 310))]}.get(
            mood, [((204, 392), (176, 470)), ((396, 392), (424, 470))])
        for (s, e) in pts:
            end = (s[0] + (e[0] - s[0]) * 1.25, s[1] + (e[1] - s[1]) * 1.25)
            mid = ((s[0] + e[0]) / 2, (s[1] + e[1]) / 2)
            limb(ctx, s, mid, end, 70, I_COAT_SH)
            limb(ctx, s, mid, end, 58, I_COAT)
    arms()
    # The yellow oilskin coat.
    def coat(c):
        c.move_to(214, 360)
        c.curve_to(250, 346, 350, 346, 386, 360)
        c.curve_to(414, 372, 424, 396, 424, 420)
        c.line_to(438, 618); c.line_to(162, 618); c.line_to(176, 420)
        c.curve_to(176, 396, 186, 372, 214, 360)
        c.close_path()
    shaded(ctx, coat, I_COAT, I_COAT_SH, -20, -8)
    ctx.move_to(300, 380); ctx.line_to(300, 612); stroke(ctx, I_COAT_SH, 6)
    for y in (430, 490, 550):
        rrect(ctx, 286, y, 28, 14, 7); fill(ctx, I_TOGGLE)
    # Collar.
    poly(ctx, [(238, 352), (300, 368), (362, 352), (346, 392), (300, 380), (254, 392)]); fill(ctx, I_COAT_SH)
    sleeves()
    # Redraw the hands over the sleeves.
    hands = {"happy": [(194, 540), (466, 248)], "sad": [(194, 548), (412, 176)]}.get(mood, [(184, 550), (416, 550)])
    for h in hands:
        ellipse(ctx, h[0], h[1], 27, 27); fill(ctx, I_SKIN)
    if mood == "happy":
        rrect(ctx, 458, 206, 20, 40, 10); fill(ctx, I_SKIN)
    # Head.
    shaded(ctx, lambda c: rrect(c, 184, 96, 246, 232, 84), I_SKIN, I_SKIN_SH, 12, -10)
    ellipse(ctx, 214, 238, 22, 30); fill(ctx, I_SKIN_SH)
    ellipse(ctx, 218, 240, 10, 15); fill(ctx, I_SKIN)
    # Beard around the jaw and chin, with a moustache.
    def beard(c):
        c.move_to(196, 236)
        c.curve_to(196, 330, 238, 390, 318, 392)
        c.curve_to(390, 392, 432, 344, 436, 262)
        c.curve_to(420, 282, 400, 286, 384, 278)
        c.curve_to(360, 266, 334, 268, 318, 282)
        c.curve_to(290, 280, 262, 262, 248, 236)
        c.close_path()
    shaded(ctx, beard, I_BEARD, I_BEARD_SH, 10, -10)
    # Mouth in the beard.
    if mood == "happy":
        open_mouth(ctx, 372, 300, 32, 24)
    elif mood == "sad":
        ctx.move_to(350, 316); ctx.curve_to(364, 304, 382, 304, 394, 316); stroke(ctx, MOUTH, 9)
    elif mood == "talk":
        open_mouth(ctx, 374, 298, 20, 18, teeth=False)
    else:
        smile(ctx, 374, 304, 22, 14)
    # Moustache over the mouth.
    def tache(c):
        c.move_to(318, 290)
        c.curve_to(340, 266, 376, 264, 394, 280)
        c.curve_to(412, 266, 436, 270, 440, 290)
        c.curve_to(420, 300, 404, 298, 394, 292)
        c.curve_to(368, 304, 338, 304, 318, 290)
        c.close_path()
    fill_tache = I_BEARD_SH
    tache(ctx); fill(ctx, fill_tache)
    # Nose: big and round, poking out.
    ellipse(ctx, 424, 252, 28, 24); fill(ctx, I_SKIN_SH)
    ellipse(ctx, 418, 246, 24, 20); fill(ctx, I_SKIN)
    blush(ctx, 300, 266, 24, 13, 0.4)
    # Knitted watch cap with a folded cuff.
    def cap(c):
        c.move_to(178, 178)
        c.curve_to(172, 92, 232, 52, 306, 52)
        c.curve_to(384, 52, 440, 96, 436, 178)
        c.close_path()
    shaded(ctx, cap, I_CAP, I_CAP_SH, 10, -6)
    for x in range(200, 430, 26):
        ctx.move_to(x, 80 if 240 < x < 380 else 100); ctx.line_to(x, 160); stroke(ctx, I_CAP_SH, 6)
    shaded(ctx, lambda c: rrect(c, 172, 150, 270, 52, 24), I_CUFF, I_CAP, -8, -6)
    # Eyes and brows.
    face_parts(ctx, mood, 320, 236, I_SKIN, I_SKIN_SH, I_BEARD_SH, spacing=78)
    if mood == "sad":
        drop(ctx, 168, 170, 16)


# ---------------------------------------------------------------- Baka Mara, the grandmother

B_SKIN, B_SKIN_SH = hex_rgb(0xF6CDB2), hex_rgb(0xE8B394)
B_HAIR, B_HAIR_SH = hex_rgb(0xE9ECF1), hex_rgb(0xC7CFD9)
B_KNIT, B_KNIT_SH = hex_rgb(0x3F9160), hex_rgb(0x32764D)
B_APRON, B_APRON_SH = hex_rgb(0xFFFFFF), hex_rgb(0xE4E8EE)
B_HEART, B_HEART_SH = hex_rgb(0xE4322B), hex_rgb(0xC02520)
B_FRAME = hex_rgb(0x8A4B2F)
B_SHOE = hex_rgb(0x5B3A29)
B_STOCK = hex_rgb(0xD9B79F)


def draw_baka(ctx, mood="neutral"):
    ground(ctx, 300, 698, 300)
    # Short legs and shoes.
    for x in (262, 340):
        rrect(ctx, x - 16, 600, 32, 70, 14); fill(ctx, B_STOCK)
        rrect(ctx, x - 30, 664, 72, 30, 15); fill(ctx, B_SHOE)
    # Arms.
    if mood == "happy":
        poses = [((196, 420), (130, 380), (140, 290)), ((404, 420), (470, 380), (460, 290))]
    elif mood == "sad":
        poses = [((196, 420), (190, 520), (262, 540)), ((404, 420), (452, 360), (412, 300))]
    else:
        poses = [((196, 420), (196, 520), (270, 548)), ((404, 420), (404, 520), (330, 548))]
    raised = mood == "happy"
    # A round cardigan body.
    def body(c):
        c.move_to(222, 372)
        c.curve_to(150, 380, 136, 470, 146, 540)
        c.curve_to(152, 600, 196, 624, 300, 624)
        c.curve_to(404, 624, 448, 600, 454, 540)
        c.curve_to(464, 470, 450, 380, 378, 372)
        c.close_path()
    if raised:
        for s, e, h in poses:
            arm(ctx, s, e, h, B_SKIN, width=48, hand_r=26)
    shaded(ctx, body, B_KNIT, B_KNIT_SH, -22, -10)
    # Apron with a red licitar heart.
    shaded(ctx, lambda c: rrect(c, 226, 446, 148, 178, 30), B_APRON, B_APRON_SH, -10, -6)
    heart(ctx, 300, 530, 44, B_HEART)
    for a in range(0, 360, 36):
        r = math.radians(a)
        ellipse(ctx, 300 + 30 * math.cos(r), 526 + 26 * math.sin(r), 4, 4); fill(ctx, WHITE)
    if not raised:
        for s, e, h in poses:
            limb(ctx, s, e, h, 50, B_KNIT_SH)
            limb(ctx, s, e, (s[0] + (h[0] - s[0]) * 0.92, s[1] + (h[1] - s[1]) * 0.92), 50, B_KNIT)
            ellipse(ctx, h[0], h[1], 26, 26); fill(ctx, B_SKIN)
    else:
        for s, e, h in poses:
            limb(ctx, s, ((s[0] + e[0]) / 2, (s[1] + e[1]) / 2), e, 52, B_KNIT)
    # Head.
    shaded(ctx, lambda c: rrect(c, 182, 112, 244, 236, 100), B_SKIN, B_SKIN_SH, 12, -10)
    ellipse(ctx, 214, 252, 20, 28); fill(ctx, B_SKIN_SH)
    nose(ctx, 410, 270, B_SKIN, 0.8)
    # A cloud of white curls over the top and back.
    def curls(c):
        for cx, cy, r in ((196, 196, 46), (212, 140, 50), (262, 104, 52), (322, 96, 52), (378, 112, 48),
                          (414, 152, 40), (176, 250, 34), (190, 288, 28)):
            c.new_sub_path(); c.arc(cx, cy, r, 0, 2 * math.pi); c.close_path()
    ctx.save()
    curls(ctx); ctx.set_source_rgb(*B_HAIR_SH); ctx.fill()
    ctx.translate(8, -6); curls(ctx); ctx.set_source_rgb(*B_HAIR); ctx.fill()
    ctx.restore()
    # Eyes behind round glasses.
    if mood == "happy":
        happy_eye(ctx, 318, 242, 22)
        happy_eye(ctx, 394, 242, 20)
    elif mood == "sad":
        eye(ctx, 318, 242, rx=22, ry=26, look=(2, 7), lid=0.25, lid_rgb=B_SKIN, tilt=-5, pupil=13)
        eye(ctx, 394, 242, rx=20, ry=26, look=(2, 7), lid=0.25, lid_rgb=B_SKIN, tilt=5, pupil=13)
        brow(ctx, 296, 196, 334, 186, 3, B_HAIR_SH, 10)
        brow(ctx, 374, 186, 412, 196, 3, B_HAIR_SH, 10)
    else:
        eye(ctx, 318, 242, rx=22, ry=26, look=(5, 3), lid=0.2, lid_rgb=B_SKIN, pupil=13)
        eye(ctx, 394, 242, rx=20, ry=26, look=(5, 3), lid=0.2, lid_rgb=B_SKIN, pupil=13)
    for cx, r in ((318, 36), (394, 33)):
        ellipse(ctx, cx, 244, r, r); stroke(ctx, B_FRAME, 8)
    ctx.move_to(354, 240); ctx.curve_to(358, 234, 358, 234, 361, 240); stroke(ctx, B_FRAME, 7)
    ctx.move_to(282, 238); ctx.line_to(232, 230); stroke(ctx, B_FRAME, 7)
    blush(ctx, 296, 296, 24, 13, 0.42)
    blush(ctx, 410, 300, 16, 11, 0.42)
    if mood == "happy":
        open_mouth(ctx, 368, 312, 30, 22)
    elif mood == "sad":
        o_mouth(ctx, 370, 318, 13, 15)
    elif mood == "talk":
        open_mouth(ctx, 370, 306, 18, 15, teeth=False)
    else:
        smile(ctx, 370, 312, 22, 15)


CAST.update({"CastIvan": draw_ivan, "CastBaka": draw_baka})



# ---------------------------------------------------------------- Fleka, the Dalmatian mascot (1024 x 1024)

F_WHITE, F_SHADE = hex_rgb(0xFFFFFF), hex_rgb(0xDDE3E8)
F_SPOT, F_SPOT_SH = hex_rgb(0x343A40), hex_rgb(0x23282C)
F_MUZZLE = hex_rgb(0xF0F3F6)
F_NOSE = hex_rgb(0x23282C)
F_CROWN, F_CROWN_SH = hex_rgb(0xF4F7FA), hex_rgb(0xD5DDE6)
F_BAND, F_BAND_SH = hex_rgb(0x24406B), hex_rgb(0x1B3255)
F_VISOR = hex_rgb(0x2A2E33)
F_RED = hex_rgb(0xE4322B)
F_PAW_LINE = hex_rgb(0xC9D1D8)
F_PINK = hex_rgb(0xFF7A8C)


def fleka_ears(ctx, mood):
    lift = {"cheer": 38, "happy": 10, "love": 6, "oops": -10}.get(mood, 0)
    for side in (-1, 1):
        ctx.save()
        ctx.translate(512 + side * 232, 218)
        ctx.scale(side, 1)
        ctx.rotate(math.radians(-(8 + lift)))
        def ear(c):
            c.move_to(-34, -6)
            c.curve_to(-30, 120, -10, 240, 44, 286)
            c.curve_to(96, 322, 132, 260, 118, 160)
            c.curve_to(106, 74, 70, 6, -34, -6)
            c.close_path()
        shaded(ctx, ear, F_SPOT, F_SPOT_SH, -12, -10)
        ctx.restore()


def fleka_head(ctx, mood, cap=True):
    """Fleka's head, centred at (512, 380)."""
    fleka_ears(ctx, mood)
    shaded(ctx, lambda c: rrect(c, 242, 152, 540, 458, 206), F_WHITE, F_SHADE, -26, -18)
    # Spots: a patch round the left eye and a few freckles.
    ctx.save()
    rrect(ctx, 242, 152, 540, 458, 206); ctx.clip()
    ellipse(ctx, 412, 396, 96, 102, math.radians(-14)); fill(ctx, F_SPOT)
    ellipse(ctx, 700, 262, 40, 34); fill(ctx, F_SPOT)
    ellipse(ctx, 736, 334, 20, 20); fill(ctx, F_SPOT)
    ellipse(ctx, 300, 532, 24, 22); fill(ctx, F_SPOT)
    ellipse(ctx, 712, 546, 17, 17); fill(ctx, F_SPOT)
    ctx.restore()
    # Muzzle.
    ellipse(ctx, 512, 506, 118, 80); fill(ctx, F_MUZZLE)
    # Eyes.
    if mood in ("cheer", "love"):
        happy_eye(ctx, 412, 404, 44, WHITE, 18)
        happy_eye(ctx, 612, 404, 44, F_SPOT, 18)
    elif mood == "oops":
        eye(ctx, 412, 404, rx=50, ry=58, look=(-14, 4), pupil=28, lid=0.12, lid_rgb=F_SPOT, tilt=-8)
        eye(ctx, 612, 404, rx=50, ry=58, look=(-14, 4), pupil=28, lid=0.12, lid_rgb=F_WHITE, tilt=8)
        brow(ctx, 372, 318, 440, 300, 6, F_SPOT, 18)
        brow(ctx, 584, 300, 652, 318, 6, F_SPOT, 18)
    else:
        eye(ctx, 412, 404, rx=50, ry=58, look=(6, 4), pupil=29)
        eye(ctx, 612, 404, rx=50, ry=58, look=(6, 4), pupil=29)
    # Nose.
    ctx.move_to(466, 462)
    ctx.curve_to(486, 448, 538, 448, 558, 462)
    ctx.curve_to(572, 474, 560, 500, 512, 512)
    ctx.curve_to(464, 500, 452, 474, 466, 462)
    ctx.close_path()
    fill(ctx, F_NOSE)
    ellipse(ctx, 494, 466, 16, 8, math.radians(-10)); fill(ctx, WHITE, 0.7)
    # Mouth.
    if mood in ("happy", "cheer", "talk"):
        width, height = {"cheer": (62, 50), "talk": (40, 34)}.get(mood, (52, 38))
        open_mouth(ctx, 512, 534, width, height, teeth=False)
    elif mood == "oops":
        ctx.move_to(474, 552); ctx.curve_to(494, 536, 506, 566, 524, 548); ctx.curve_to(536, 538, 546, 548, 552, 556)
        stroke(ctx, F_NOSE, 11)
    else:
        ctx.move_to(512, 512); ctx.line_to(512, 530); stroke(ctx, F_NOSE, 10)
        ctx.move_to(468, 532); ctx.curve_to(486, 556, 506, 552, 512, 530)
        ctx.curve_to(518, 552, 538, 556, 556, 532); stroke(ctx, F_NOSE, 10)
    blush(ctx, 338, 500, 34, 18, 0.38 if mood != "love" else 0.6)
    blush(ctx, 686, 500, 34, 18, 0.38 if mood != "love" else 0.6)
    if cap:
        captain_cap(ctx)


def captain_cap(ctx):
    ctx.save()
    ctx.translate(520, 176)
    ctx.rotate(math.radians(-6))
    # Crown.
    def crown(c):
        c.move_to(-190, 30)
        c.curve_to(-220, -40, -120, -96, 0, -96)
        c.curve_to(120, -96, 220, -40, 190, 30)
        c.close_path()
    shaded(ctx, crown, F_CROWN, F_CROWN_SH, -14, -10)
    # Band.
    shaded(ctx, lambda c: rrect(c, -192, 6, 384, 52, 20), F_BAND, F_BAND_SH, -10, -6)
    # Visor.
    ctx.move_to(-160, 50)
    ctx.curve_to(-90, 104, 90, 104, 160, 50)
    ctx.curve_to(90, 76, -90, 76, -160, 50)
    ctx.close_path()
    fill(ctx, F_VISOR)
    # Gold badge with an anchor.
    shaded(ctx, lambda c: ellipse(c, 0, 4, 40, 36), GOLD, GOLD_SH, -6, -4)
    ctx.move_to(0, -18); ctx.line_to(0, 22); stroke(ctx, F_BAND, 7)
    ctx.move_to(-12, -10); ctx.line_to(12, -10); stroke(ctx, F_BAND, 6)
    ctx.move_to(-18, 8); ctx.curve_to(-14, 24, 14, 24, 18, 8); stroke(ctx, F_BAND, 6)
    ctx.restore()


def checker_scarf(ctx):
    def scarf(c):
        c.move_to(352, 600)
        c.curve_to(430, 632, 594, 632, 672, 600)
        c.line_to(600, 700)
        c.line_to(512, 742)
        c.line_to(424, 700)
        c.close_path()
    ctx.save()
    scarf(ctx); ctx.clip()
    ctx.set_source_rgb(*WHITE); ctx.paint()
    cell = 30
    for row in range(-2, 8):
        for col in range(-2, 14):
            if (row + col) % 2 == 0:
                ctx.rectangle(340 + col * cell, 584 + row * cell, cell, cell); fill(ctx, F_RED)
    ctx.translate(-16, -10)
    ctx.restore()
    rrect(ctx, 356, 588, 312, 34, 17); fill(ctx, F_RED)


def fleka_body(ctx, mood):
    jump = mood == "cheer"
    # Tail.
    if mood in ("happy", "cheer", "love"):
        limb(ctx, (676, 860), (790, 840), (806, 700), 46, F_WHITE)
        ellipse(ctx, 806, 700, 30, 30); fill(ctx, F_SPOT)
    else:
        limb(ctx, (676, 880), (780, 900), (832, 836), 46, F_WHITE)
        ellipse(ctx, 832, 836, 28, 28); fill(ctx, F_SPOT)
    # Body.
    def body(c):
        c.move_to(512, 586)
        c.curve_to(660, 586, 716, 720, 712, 840)
        c.curve_to(708, 930, 640, 950, 512, 950)
        c.curve_to(384, 950, 316, 930, 312, 840)
        c.curve_to(308, 720, 364, 586, 512, 586)
        c.close_path()
    shaded(ctx, body, F_WHITE, F_SHADE, -22, -12)
    ctx.save()
    body(ctx); ctx.clip()
    ellipse(ctx, 640, 760, 34, 30); fill(ctx, F_SPOT)
    ellipse(ctx, 372, 820, 28, 26); fill(ctx, F_SPOT)
    ellipse(ctx, 600, 892, 20, 18); fill(ctx, F_SPOT)
    ctx.restore()
    # Hind paws.
    for x in (370, 654):
        shaded(ctx, lambda c, x=x: ellipse(c, x, 930, 74, 40), F_WHITE, F_SHADE, -10, -8)
    # Front legs and paws.
    if jump:
        for side in (-1, 1):
            limb(ctx, (512 + side * 80, 700), (512 + side * 270, 690), (512 + side * 318, 540), 74, F_WHITE)
            shaded(ctx, lambda c, side=side: ellipse(c, 512 + side * 320, 526, 50, 46), F_WHITE, F_SHADE, -8, -8)
            for dx in (-14, 14):
                ctx.move_to(512 + side * 320 + dx, 500); ctx.line_to(512 + side * 320 + dx, 516); stroke(ctx, F_PAW_LINE, 6)
    else:
        for x in (456, 568):
            shaded(ctx, lambda c, x=x: rrect(c, x - 38, 700, 76, 230, 38), F_WHITE, F_SHADE, -10, -6)
            shaded(ctx, lambda c, x=x: rrect(c, x - 52, 904, 104, 52, 26), F_WHITE, F_SHADE, -8, -8)
            for dx in (-16, 16):
                ctx.move_to(x + dx, 918); ctx.line_to(x + dx, 940); stroke(ctx, F_PAW_LINE, 6)
    checker_scarf(ctx)


def fleka_shadow(ctx, mood):
    if mood == "cheer":
        ground(ctx, 512, 984, 300, 28)
    else:
        ground(ctx, 512, 966, 470, 34)


def fleka_figure(ctx, mood):
    ctx.save()
    if mood == "cheer":
        ctx.translate(0, -40)
    fleka_body(ctx, mood)
    fleka_head(ctx, mood)
    ctx.restore()


def fleka_deco(ctx, mood):
    if mood == "cheer":
        sparkle(ctx, 140, 120, 44); sparkle(ctx, 900, 96, 52); sparkle(ctx, 86, 400, 28); sparkle(ctx, 950, 380, 32)
    elif mood == "love":
        heart(ctx, 150, 220, 48, F_RED, math.radians(-18))
        heart(ctx, 880, 150, 62, F_RED, math.radians(16))
        heart(ctx, 900, 380, 34, F_PINK, math.radians(10))
    elif mood == "oops":
        drop(ctx, 840, 230, 40)


def draw_fleka(ctx, mood="neutral"):
    fleka_shadow(ctx, mood)
    fleka_figure(ctx, mood)
    fleka_deco(ctx, mood)


# Talk is the neutral pose with the mouth open: the two alternate while the voice reads, and nothing else may move.
FLEKA_MOODS = {"Fleka": "neutral", "FlekaTalk": "talk", "FlekaHappy": "happy", "FlekaCheer": "cheer", "FlekaOops": "oops",
               "FlekaLove": "love"}



RIM = hex_rgb(0xD6DEE5)


def render_rimmed(path, shadow, figure, deco, mood, size_px, canvas=1024, rim=10, background=None):
    """Shadow, then the figure with a light rim round its outline, then decorations."""
    from PIL import Image, ImageFilter

    def layer(draw):
        surface = cairo.ImageSurface(cairo.FORMAT_ARGB32, size_px, size_px)
        ctx = cairo.Context(surface)
        ctx.scale(size_px / canvas, size_px / canvas)
        if draw:
            draw(ctx, mood)
        buf = io.BytesIO()
        surface.write_to_png(buf)
        buf.seek(0)
        return Image.open(buf).convert("RGBA")

    fig = layer(figure)
    out = Image.new("RGBA", fig.size, (0, 0, 0, 0))
    if background:
        out = Image.new("RGBA", fig.size, tuple(int(v * 255) for v in background) + (255,))
    out.alpha_composite(layer(shadow))
    if rim > 0.05:
        radius = max(1, round(rim * size_px / canvas))
        alpha = fig.getchannel("A").point(lambda a: 255 if a > 40 else 0)
        grown = alpha.filter(ImageFilter.MaxFilter(2 * radius + 1)).filter(ImageFilter.GaussianBlur(max(0.6, radius * 0.25)))
        rim_layer = Image.new("RGBA", fig.size, tuple(int(v * 255) for v in RIM) + (0,))
        rim_layer.putalpha(grown)
        out.alpha_composite(rim_layer)
    out.alpha_composite(fig)
    out.alpha_composite(layer(deco))
    out.save(path)


# ---------------------------------------------------------------- icons (200 x 200)

BLUE, BLUE_SH = hex_rgb(0x1CB0F6), hex_rgb(0x1494D2)
BLUE_LIGHT = hex_rgb(0x7FD3FF)
RED, RED_SH = hex_rgb(0xE4322B), hex_rgb(0xC02520)
TOWER, TOWER_SH = hex_rgb(0xFFFFFF), hex_rgb(0xDCE3EA)
NAVY, NAVY_SH = hex_rgb(0x24406B), hex_rgb(0x1B3255)
STEEL, STEEL_SH = hex_rgb(0xB7C2CA), hex_rgb(0x95A2AC)
WOOD, WOOD_SH = hex_rgb(0xC8783A), hex_rgb(0xA45F2A)
LID, LID_SH = hex_rgb(0xDE9150), hex_rgb(0xBB743B)
BEAM = hex_rgb(0xFFE99A)
GEM, GEM_SH = hex_rgb(0x49C0F8), hex_rgb(0x1899D6)


def icon_lighthouse(ctx, mood=None):
    # Beams.
    poly(ctx, [(100, 56), (24, 38), (24, 70)]); fill(ctx, BEAM)
    poly(ctx, [(100, 56), (176, 38), (176, 70)]); fill(ctx, BEAM)
    # Sea and rock.
    shaded(ctx, lambda c: rrect(c, 16, 166, 168, 26, 13), BLUE, BLUE_SH, -6, -4)
    shaded(ctx, lambda c: rrect(c, 50, 156, 100, 24, 12), STEEL, STEEL_SH, -6, -4)
    # Tapered tower with two red bands.
    def tower(c):
        poly(c, [(72, 164), (84, 80), (116, 80), (128, 164)])
    ctx.save()
    tower(ctx); ctx.clip()
    ctx.set_source_rgb(*TOWER); ctx.paint()
    for y in (100, 136):
        ctx.rectangle(0, y, 200, 18); fill(ctx, RED)
    ctx.rectangle(108, 0, 40, 200); fill(ctx, (0, 0, 0), 0.08)
    ctx.restore()
    rrect(ctx, 92, 142, 16, 22, 7); fill(ctx, NAVY)
    # Gallery, lantern and roof.
    shaded(ctx, lambda c: rrect(c, 74, 70, 52, 14, 6), NAVY, NAVY_SH, -4, -3)
    shaded(ctx, lambda c: rrect(c, 84, 42, 32, 30, 6), GOLD, GOLD_SH, -6, -4)
    ctx.rectangle(98, 42, 4, 30); fill(ctx, GOLD_SH)
    shaded(ctx, lambda c: poly(c, [(78, 44), (100, 18), (122, 44)]), RED, RED_SH, -6, -2)
    ellipse(ctx, 100, 16, 5, 5); fill(ctx, RED)


def icon_dumbbell(ctx, mood=None):
    shaded(ctx, lambda c: rrect(c, 40, 90, 120, 20, 10), STEEL, STEEL_SH, -4, -6)
    for x in (22, 142):
        shaded(ctx, lambda c, x=x: rrect(c, x, 48, 36, 104, 16), BLUE, BLUE_SH, -8, -6)
        rrect(ctx, x + 8, 58, 9, 44, 5); fill(ctx, WHITE, 0.45)
    for x in (58, 128):
        shaded(ctx, lambda c, x=x: rrect(c, x, 68, 14, 64, 7), BLUE_SH, hex_rgb(0x117CB0), -4, -4)


def icon_chest(ctx, mood=None, opened=False):
    if opened:
        ellipse(ctx, 100, 74, 92, 64); fill(ctx, hex_rgb(0xFFF3C4))
        for angle in range(-160, -10, 25):
            a = math.radians(angle)
            ctx.move_to(100 + 64 * math.cos(a), 84 + 64 * math.sin(a))
            ctx.line_to(100 + 92 * math.cos(a), 84 + 92 * math.sin(a))
            stroke(ctx, GOLD, 8)
        # Lid swung open behind.
        shaded(ctx, lambda c: poly(c, [(34, 96), (48, 34), (152, 34), (166, 96)]), LID_SH, WOOD_SH, -6, -4)
        rrect(ctx, 46, 44, 108, 40, 10); fill(ctx, hex_rgb(0x7A4520))
        for x in (60, 124):
            rrect(ctx, x, 34, 16, 62, 5); fill(ctx, GOLD_SH)
        # Treasure.
        for cx, cy in ((74, 100), (96, 92), (120, 98), (140, 104), (86, 106), (110, 106)):
            shaded(ctx, lambda c, cx=cx, cy=cy: ellipse(c, cx, cy, 15, 10), GOLD, GOLD_SH, -3, -3)
        shaded(ctx, lambda c: poly(c, [(104, 72), (124, 72), (132, 84), (114, 102), (96, 84)]), GEM, GEM_SH, -4, -3)
    # Body.
    shaded(ctx, lambda c: rrect(c, 28, 96, 144, 78, 16), WOOD, WOOD_SH, -14, -8)
    ctx.rectangle(30, 128, 140, 6); fill(ctx, WOOD_SH)
    if not opened:
        def lid(c):
            c.move_to(28, 104); c.line_to(28, 84)
            c.curve_to(28, 42, 172, 42, 172, 84)
            c.line_to(172, 104); c.close_path()
        shaded(ctx, lid, LID, LID_SH, -14, -6)
    for x in (56, 128):
        top = 52 if not opened else 96
        shaded(ctx, lambda c, x=x, top=top: rrect(c, x, top, 16, 174 - top, 5), GOLD, GOLD_SH, -4, -2)
    if not opened:
        shaded(ctx, lambda c: rrect(c, 84, 84, 32, 38, 9), GOLD, GOLD_SH, -6, -4)
        ellipse(ctx, 100, 98, 6, 6); fill(ctx, hex_rgb(0x5A3A1E))
        rrect(ctx, 97, 98, 6, 12, 3); fill(ctx, hex_rgb(0x5A3A1E))


def icon_flag(ctx, mood=None):
    rrect(ctx, 10, 36, 180, 128, 24)
    ctx.save()
    ctx.clip()
    ctx.set_source_rgb(*WHITE); ctx.paint()
    ctx.rectangle(0, 0, 200, 79); fill(ctx, RED)
    ctx.rectangle(0, 121, 200, 60); fill(ctx, NAVY)
    # A simplified chequered shield.
    sx, sy, cell = 76, 60, 9.6
    def shield(c):
        c.move_to(sx, sy); c.line_to(sx + 5 * cell, sy); c.line_to(sx + 5 * cell, sy + 42)
        c.curve_to(sx + 5 * cell, sy + 64, sx, sy + 64, sx, sy + 42); c.close_path()
    ctx.save()
    shield(ctx); ctx.clip()
    ctx.set_source_rgb(*WHITE); ctx.paint()
    for row in range(8):
        for col in range(5):
            if (row + col) % 2 == 0:
                ctx.rectangle(sx + col * cell, sy + row * cell, cell, cell); fill(ctx, RED)
    ctx.restore()
    ctx.restore()


def icon_fleka(ctx, mood=None):
    ctx.save()
    ctx.translate(100, 114)
    ctx.scale(0.27, 0.27)
    ctx.translate(-512, -392)
    fleka_head(ctx, "happy")
    ctx.restore()



ORANGE, ORANGE_SH = hex_rgb(0xFF9600), hex_rgb(0xE47A00)
FLAME_IN, FLAME_IN_SH = hex_rgb(0xFFD23F), hex_rgb(0xFFB800)


def icon_flame(ctx, mood=None):
    """The streak flame: an orange flame round a yellow core."""
    def outer(c):
        c.move_to(104, 10)
        c.curve_to(134, 46, 174, 80, 172, 126)
        c.curve_to(170, 168, 140, 194, 100, 194)
        c.curve_to(58, 194, 28, 166, 28, 126)
        c.curve_to(28, 96, 42, 76, 58, 60)
        c.curve_to(58, 82, 68, 96, 82, 102)
        c.curve_to(78, 66, 86, 34, 104, 10)
        c.close_path()
    shaded(ctx, outer, ORANGE, ORANGE_SH, -16, -8)
    def core(c):
        c.move_to(106, 90)
        c.curve_to(126, 112, 144, 132, 142, 154)
        c.curve_to(140, 176, 122, 186, 102, 186)
        c.curve_to(80, 186, 62, 174, 62, 152)
        c.curve_to(62, 130, 80, 118, 90, 102)
        c.curve_to(94, 116, 100, 122, 108, 124)
        c.curve_to(104, 112, 104, 100, 106, 90)
        c.close_path()
    shaded(ctx, core, FLAME_IN, FLAME_IN_SH, -8, -6)
    ellipse(ctx, 74, 128, 9, 16, math.radians(20)); fill(ctx, WHITE, 0.35)

ICONS = {"TabJourney": icon_lighthouse, "TabPractice": icon_dumbbell, "TabQuests": icon_chest,
         "TabMe": icon_fleka, "FlagHR": icon_flag, "Chest": icon_chest,
         "ChestOpen": lambda ctx, mood=None: icon_chest(ctx, opened=True), "Flame": icon_flame}


# ---------------------------------------------------------------- output

def render_cast(path, draw, mood, width_pt=120, scale=3):
    w, h = width_pt * scale, int(width_pt * scale * 720 / 600)
    surface = cairo.ImageSurface(cairo.FORMAT_ARGB32, w, h)
    ctx = cairo.Context(surface)
    ctx.scale(w / 600, h / 720)
    draw(ctx, mood)
    surface.write_to_png(path)


def render_app_icon(path):
    size = 1024
    surface = cairo.ImageSurface(cairo.FORMAT_RGB24, size, size)
    ctx = cairo.Context(surface)
    ctx.set_source_rgb(*BLUE)
    ctx.paint()
    # Two flat waves along the bottom.
    for top, rgb, phase in ((820, BLUE_SH, 0.0), (900, hex_rgb(0x117CB0), 1.7)):
        ctx.move_to(0, size)
        ctx.line_to(0, top)
        for x in range(0, size + 1, 8):
            ctx.line_to(x, top + 18 * math.sin(x / size * 2.5 * 2 * math.pi + phase))
        ctx.line_to(size, size)
        ctx.close_path()
        fill(ctx, rgb)
    ctx.save()
    ctx.translate(512, 470)
    ctx.scale(1.12, 1.12)
    ctx.translate(-512, -392)
    fleka_head(ctx, "happy")
    ctx.restore()
    surface.write_to_png(path)


def colorset(path, light, dark):
    def entry(rgb):
        r, g, b = rgb
        return {"color-space": "srgb", "components": {"red": f"{r:.3f}", "green": f"{g:.3f}", "blue": f"{b:.3f}",
                                                       "alpha": "1.000"}}
    os.makedirs(path, exist_ok=True)
    with open(os.path.join(path, "Contents.json"), "w") as f:
        json.dump({"colors": [{"color": entry(light), "idiom": "universal"},
                              {"appearances": [{"appearance": "luminosity", "value": "dark"}],
                               "color": entry(dark), "idiom": "universal"}],
                   "info": {"author": "xcode", "version": 1}}, f, indent=2)


def imageset(assets, name, draw_file, scales=(3,)):
    """Write <name>.imageset with one PNG per scale; draw_file(path, scale) draws it."""
    folder = os.path.join(assets, name + ".imageset")
    os.makedirs(folder, exist_ok=True)
    for old in os.listdir(folder):
        if old.endswith(".png"):
            os.remove(os.path.join(folder, old))
    images = []
    for scale in scales:
        filename = f"{name.lower()}@{scale}x.png" if scale else f"{name.lower()}.png"
        draw_file(os.path.join(folder, filename), scale)
        entry = {"filename": filename, "idiom": "universal"}
        if scale:
            entry["scale"] = f"{scale}x"
        images.append(entry)
    with open(os.path.join(folder, "Contents.json"), "w") as f:
        json.dump({"images": images, "info": {"author": "xcode", "version": 1}}, f, indent=2)


CAST_DRAW = {"CastAna": draw_ana, "CastIvan": draw_ivan, "CastBaka": draw_baka}
CAST_MOODS = {"": "neutral", "Happy": "happy", "Sad": "sad", "Talk": "talk"}


def main():
    assets = sys.argv[1]
    icon_dir = os.path.join(assets, "AppIcon.appiconset")
    os.makedirs(icon_dir, exist_ok=True)
    render_app_icon(os.path.join(icon_dir, "AppIcon-1024.png"))
    with open(os.path.join(icon_dir, "Contents.json"), "w") as f:
        json.dump({"images": [{"filename": "AppIcon-1024.png", "idiom": "universal",
                               "platform": "ios", "size": "1024x1024"}],
                   "info": {"author": "xcode", "version": 1}}, f, indent=2)
    # Fleka's moods: one 768 px image each, scaled to fit wherever they appear.
    for name, mood in FLEKA_MOODS.items():
        imageset(assets, name, lambda path, scale, mood=mood: render_rimmed(
            path, fleka_shadow, fleka_figure, fleka_deco, mood, 768), scales=(None,))
    # Launch screen: Fleka at 150 pt.
    imageset(assets, "LaunchMascot", lambda path, scale: render_rimmed(
        path, fleka_shadow, fleka_figure, None, "neutral", 150 * scale), scales=(2, 3))
    colorset(os.path.join(assets, "LaunchBackground.colorset"), WHITE, hex_rgb(0x131F24))
    # The cast at 120 pt wide.
    for base, draw in CAST_DRAW.items():
        for suffix, mood in CAST_MOODS.items():
            imageset(assets, base + suffix, lambda path, scale, draw=draw, mood=mood: render_cast(path, draw, mood, 120, scale))
    # Icons at 40 pt, chests at 64 pt; white ones get a thin rim.
    for name, draw in ICONS.items():
        size = {"Chest": 64, "ChestOpen": 64, "Flame": 160}.get(name, 40)
        rim = 6 if name in ("TabJourney", "TabMe") else 0.01
        imageset(assets, name, lambda path, scale, draw=draw, size=size, rim=rim: render_rimmed(
            path, None, draw, None, None, size * scale, canvas=200, rim=rim))
    with open(os.path.join(assets, "Contents.json"), "w") as f:
        json.dump({"info": {"author": "xcode", "version": 1}}, f, indent=2)
    print("drew", ", ".join(list(FLEKA_MOODS) + [b + s for b in CAST_DRAW for s in CAST_MOODS] + list(ICONS)))


if __name__ == "__main__":
    main()

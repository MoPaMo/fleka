#!/usr/bin/env python3
"""Draw Fleka the Dalmatian, the cast who speak the lessons, the icons and the app icon.

The characters are flat and geometric: no outlines, gradients or shading; a big head on a small body; each one built
from a few blocks with a silhouette and a colour of their own; and a pose with some attitude. One darker tone of a
colour is allowed where two parts of the same colour would run together.

Usage: python3 -I tools/art/draw_fleka.py <assets.xcassets dir>
Writes Fleka, FlekaTalk, FlekaHappy, FlekaCheer, FlekaOops and FlekaLove; CastAna, CastIvan, CastBaka, CastGoran,
CastIvana and CastLuka, each with Happy, Sad and Talk (mouth open) variants; the tab icons, the flag and the chests;
LaunchMascot, the LaunchBackground colour, and AppIcon.appiconset/AppIcon-1024.png.
Needs: pip install cairocffi pillow
"""
import io
import json
import math
import os
import sys
from contextlib import contextmanager

import cairocffi as cairo


def hex_rgb(value):
    return ((value >> 16) & 255) / 255, ((value >> 8) & 255) / 255, (value & 255) / 255


WHITE = (1, 1, 1)
INK = hex_rgb(0x454852)  # black hair, spots and trousers: light enough to show on the dark background
PUPIL = hex_rgb(0x36373F)
MOUTH = hex_rgb(0x8E2436)
TONGUE = hex_rgb(0xFF7F8A)
DROP = hex_rgb(0x7FD3FF)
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


def corners(ctx, points):
    """A closed shape from (x, y, radius) corners. Radii that don't fit an edge shrink to share it; inward corners work too."""
    n = len(points)
    spec = []
    for i, (x, y, r) in enumerate(points):
        (x0, y0, _), (x2, y2, _) = points[i - 1], points[(i + 1) % n]
        la, lb = math.hypot(x0 - x, y0 - y), math.hypot(x2 - x, y2 - y)
        a, b = ((x0 - x) / la, (y0 - y) / la), ((x2 - x) / lb, (y2 - y) / lb)
        angle = math.acos(max(-1.0, min(1.0, a[0] * b[0] + a[1] * b[1])))
        spec.append([x, y, a, b, angle, r / max(1e-6, math.tan(angle / 2)), lb])
    shrink = [1.0] * n
    for i in range(n):
        j, total = (i + 1) % n, spec[i][5] + spec[(i + 1) % n][5]
        if total > spec[i][6]:
            shrink[i] = min(shrink[i], spec[i][6] / total)
            shrink[j] = min(shrink[j], spec[i][6] / total)
    ctx.new_sub_path()
    for (x, y, a, b, angle, d, _), s in zip(spec, shrink):
        d *= s
        r = d * math.tan(angle / 2)
        if r < 0.5 or math.pi - angle < 1e-3:
            ctx.line_to(x, y)
            continue
        mx, my = a[0] + b[0], a[1] + b[1]
        k = r / math.sin(angle / 2) / math.hypot(mx, my)
        cx, cy = x + mx * k, y + my * k
        start = math.atan2(y + a[1] * d - cy, x + a[0] * d - cx)
        end = math.atan2(y + b[1] * d - cy, x + b[0] * d - cx)
        clockwise = a[1] * b[0] - a[0] * b[1] > 0
        (ctx.arc if clockwise else ctx.arc_negative)(cx, cy, r, start, end)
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


def block(ctx, rgb, *points):
    corners(ctx, points)
    fill(ctx, rgb)


def disc(ctx, rgb, x, y, rx, ry=None, degrees=0.0):
    ellipse(ctx, x, y, rx, ry or rx, math.radians(degrees))
    fill(ctx, rgb)


def pill(ctx, rgb, x0, y0, x1, y1, width):
    ctx.move_to(x0, y0)
    ctx.line_to(x1, y1)
    stroke(ctx, rgb, width)


def curve(ctx, rgb, width, start, *segments):
    """A line of cubic segments, each six numbers, with round ends."""
    ctx.move_to(*start)
    for s in segments:
        ctx.curve_to(*s)
    stroke(ctx, rgb, width)


@contextmanager
def turned(ctx, x=0.0, y=0.0, degrees=0.0, dx=0.0, dy=0.0):
    """What is drawn inside is turned around (x, y) and moved by (dx, dy)."""
    ctx.save()
    ctx.translate(x + dx, y + dy)
    ctx.rotate(math.radians(degrees))
    ctx.translate(-x, -y)
    yield
    ctx.restore()


@contextmanager
def inside(ctx, *points):
    """What is drawn inside stays within a shape."""
    ctx.save()
    corners(ctx, points)
    ctx.clip()
    yield
    ctx.restore()


def shaded(ctx, path, base, shade, dx=-18, dy=-10):
    """Icons only: a shape in its base colour with a crescent of shade on the lower right."""
    ctx.save()
    path(ctx)
    ctx.clip()
    ctx.set_source_rgb(*shade)
    ctx.paint()
    ctx.translate(dx, dy)
    path(ctx)
    fill(ctx, base)
    ctx.restore()


def ground(ctx, cx, w, y=698, h=22):
    """The flat shadow. Grey rather than black, so it shows in dark mode too."""
    rrect(ctx, cx - w / 2, y - h / 2, w, h, h / 2)
    fill(ctx, hex_rgb(0x8597A3), 0.26)


def sparkle(ctx, cx, cy, r, rgb=GOLD):
    ctx.move_to(cx, cy - r)
    ctx.curve_to(cx + r * 0.15, cy - r * 0.15, cx + r * 0.15, cy - r * 0.15, cx + r, cy)
    ctx.curve_to(cx + r * 0.15, cy + r * 0.15, cx + r * 0.15, cy + r * 0.15, cx, cy + r)
    ctx.curve_to(cx - r * 0.15, cy + r * 0.15, cx - r * 0.15, cy + r * 0.15, cx - r, cy)
    ctx.curve_to(cx - r * 0.15, cy - r * 0.15, cx - r * 0.15, cy - r * 0.15, cx, cy - r)
    ctx.close_path()
    fill(ctx, rgb)


def heart_path(ctx, cx, cy, s, angle=0.0):
    ctx.save()
    ctx.translate(cx, cy)
    ctx.rotate(angle)
    ctx.scale(s, s)
    ctx.move_to(0, 0.9)
    ctx.curve_to(-1.25, 0.05, -1.05, -1.05, 0, -0.45)
    ctx.curve_to(1.05, -1.05, 1.25, 0.05, 0, 0.9)
    ctx.close_path()
    ctx.restore()


def heart(ctx, cx, cy, s, rgb, angle=0.0):
    heart_path(ctx, cx, cy, s, angle)
    fill(ctx, rgb)


def drop(ctx, cx, cy, s, rgb=DROP):
    ctx.move_to(cx, cy - s)
    ctx.curve_to(cx + s * 0.9, cy + s * 0.1, cx + s * 0.7, cy + s, cx, cy + s)
    ctx.curve_to(cx - s * 0.7, cy + s, cx - s * 0.9, cy + s * 0.1, cx, cy - s)
    ctx.close_path()
    fill(ctx, rgb)


def note(ctx, cx, cy, s, rgb):
    """A music note."""
    disc(ctx, rgb, cx, cy, 11 * s, 8.5 * s, -18)
    ctx.move_to(cx + 9 * s, cy - 2 * s)
    ctx.line_to(cx + 9 * s, cy - 38 * s)
    ctx.line_to(cx + 24 * s, cy - 30 * s)
    stroke(ctx, rgb, 6.5 * s)


# ---------------------------------------------------------------- arms, hands and faces

def upto(points, part):
    """The first part (0 to 1) of a bent line."""
    lengths = [math.dist(a, b) for a, b in zip(points, points[1:])]
    left, out = part * sum(lengths), [points[0]]
    for a, b, length in zip(points, points[1:], lengths):
        if left >= length:
            out.append(b)
            left -= length
        else:
            k = left / length
            out.append((a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k))
            break
    return out


def limb(ctx, rgb, width, *points):
    """An arm, leg or tail of one width, with round joints."""
    ctx.move_to(*points[0])
    for p in points[1:]:
        ctx.line_to(*p)
    stroke(ctx, rgb, width)


def hand(ctx, rgb, x, y, degrees=0.0, kind="fist", thumb=1, s=1.0):
    """A hand at (x, y). degrees is where the fingers point (0 right, -90 up); thumb = 1 or -1 is its side."""
    def finger(a, length, width=16):
        a = math.radians(a)
        pill(ctx, rgb, x, y, x + length * s * math.cos(a), y + length * s * math.sin(a), width * s)
    with turned(ctx, x, y, degrees):
        if kind == "flat":  # palm up, offering something
            pill(ctx, rgb, x - 4 * s, y, x + 40 * s, y, 27 * s)
            finger(-62 * thumb, 34)
        else:
            disc(ctx, rgb, x, y, 25 * s)
            if kind == "open":
                for a in (-30, 0, 30):
                    finger(a, 48)
                finger(-92 * thumb, 38)
            elif kind == "point":
                finger(0, 58, 17)
                finger(-80 * thumb, 33)


def arm(ctx, points, width, sleeve, skin, part=0.8, degrees=0.0, kind="fist", thumb=1, s=1.0):
    """A bent arm with a hand. The sleeve covers the first part of it: round at the shoulder, cut straight at the end."""
    limb(ctx, skin, width * 0.86, *points)
    hand(ctx, skin, *points[-1], degrees, kind, thumb, s)
    disc(ctx, sleeve, *points[0], width / 2)
    ctx.move_to(*points[0])
    for p in upto(points, part)[1:]:
        ctx.line_to(*p)
    ctx.set_source_rgb(*sleeve)
    ctx.set_line_width(width)
    ctx.set_line_cap(cairo.LINE_CAP_BUTT)
    ctx.set_line_join(cairo.LINE_JOIN_ROUND)
    ctx.stroke()


def eye(ctx, x, y, r, look=(0.2, 0.06), lid=0.0, lid_rgb=None, slant=0.0):
    """A big round eye. lid closes it from above with a straight cut, which slant tilts; without a colour the skin shows."""
    cut = y - r + 2 * r * lid
    left, right = (x - 2 * r, cut - 2 * slant * r), (x + 2 * r, cut + 2 * slant * r)
    if lid and lid_rgb:
        ctx.save()
        poly(ctx, [(left[0], y - 2 * r), (right[0], y - 2 * r), (right[0], right[1] + 1), (left[0], left[1] + 1)])
        ctx.clip()
        disc(ctx, lid_rgb, x, y, r)
        ctx.restore()
    ctx.save()
    if lid:
        poly(ctx, [left, right, (right[0], y + 2 * r), (left[0], y + 2 * r)])
        ctx.clip()
    disc(ctx, WHITE, x, y, r)
    ellipse(ctx, x, y, r, r)
    ctx.clip()
    px, py = x + look[0] * r, y + look[1] * r
    disc(ctx, PUPIL, px, py, r * 0.47, r * 0.58)
    disc(ctx, WHITE, px + r * 0.15, py - r * 0.24, r * 0.16)
    ctx.restore()


def shut_eye(ctx, x, y, r, rgb=PUPIL, width=10):
    """An eye closed in a smile."""
    curve(ctx, rgb, width, (x - r * 0.72, y + r * 0.22), (x - r * 0.4, y - r * 0.5, x + r * 0.4, y - r * 0.5, x + r * 0.72, y + r * 0.22))


def brow(ctx, rgb, x0, y0, x1, y1, width=12, arch=0):
    """A short bar, or a raised arch."""
    curve(ctx, rgb, width, (x0, y0), ((2 * x0 + x1) / 3, y0 - arch, (x0 + 2 * x1) / 3, y1 - arch, x1, y1))


def smile(ctx, x, y, w, rgb=MOUTH, width=9, lift=0.35):
    """A closed smile, higher on one side."""
    curve(ctx, rgb, width, (x - w, y - w * 0.12), (x - w * 0.45, y + w * 0.62, x + w * 0.55, y + w * 0.5, x + w, y - w * lift))


def frown(ctx, x, y, w, rgb=MOUTH, width=9):
    curve(ctx, rgb, width, (x - w, y + w * 0.4), (x - w * 0.5, y - w * 0.45, x + w * 0.5, y - w * 0.5, x + w, y + w * 0.3))


def grin(ctx, x, y, w, h, degrees=-6.0, teeth=True, gap=False):
    """An open mouth: straight on top, round below, with teeth and tongue."""
    with turned(ctx, x, y, degrees):
        ctx.save()
        corners(ctx, [(x - w, y, w * 0.28), (x + w, y, w * 0.28), (x + w * 0.82, y + h, h * 0.86), (x - w * 0.82, y + h, h * 0.86)])
        ctx.clip()
        ctx.set_source_rgb(*MOUTH)
        ctx.paint()
        disc(ctx, TONGUE, x + w * 0.1, y + h * 1.02, w * 0.62, h * 0.42)
        if teeth:
            rrect(ctx, x - w * 0.72, y - h * 0.3, w * 1.44, h * 0.6, h * 0.14)
            fill(ctx, WHITE)
        if gap:
            ctx.rectangle(x - 3, y - 2, 6, h * 0.34)
            fill(ctx, MOUTH)
        ctx.restore()


# ---------------------------------------------------------------- the cast (600 x 720, feet at 690)
#
# Everyone looks right, towards their speech bubble, and stays between x = 100 and x = 500 at rest. "talk" is the neutral
# pose with the mouth open: the two alternate while the voice reads, and nothing else may move.

def pose_of(mood):
    return "neutral" if mood == "talk" else mood


# Ana: friendly and quick. Ponytail, sailor stripes, wide red trousers.

A_SKIN, A_SKIN_SH = hex_rgb(0xFFCBA6), hex_rgb(0xE99B78)
A_HAIR = hex_rgb(0x7E4128)
A_BLUE, A_NAVY = hex_rgb(0x2F7DE8), hex_rgb(0x2459A8)
A_RED = hex_rgb(0xF5493F)


def draw_ana(ctx, mood="neutral"):
    pose = pose_of(mood)
    happy, sad = pose == "happy", pose == "sad"
    ground(ctx, 300, 170 if happy else 250)
    tilt = {"happy": 5, "sad": 7}.get(pose, -3)
    head = dict(x=300, y=340, degrees=tilt, dy=8 if sad else 0)
    with turned(ctx, dy=-34 if happy else 0):
        with turned(ctx, **head), turned(ctx, 226, 116, {"happy": 13, "sad": -10}.get(pose, 0)):
            ctx.move_to(246, 96)
            ctx.curve_to(176, 34, 82, 84, 84, 196)
            ctx.curve_to(85, 268, 108, 312, 62, 356)
            ctx.curve_to(150, 372, 222, 306, 222, 214)
            ctx.curve_to(222, 180, 226, 150, 250, 132)
            ctx.close_path()
            fill(ctx, A_HAIR)
        # Legs.
        if happy:
            pill(ctx, A_NAVY, 158, 672, 208, 690, 27)
            pill(ctx, A_NAVY, 404, 690, 454, 666, 27)
            block(ctx, A_RED, (240, 474, 8), (370, 474, 8), (446, 640, 12), (362, 672, 12), (306, 570, 6), (254, 676, 12), (166, 648, 12))
        else:
            pill(ctx, A_NAVY, 212, 676, 272, 676, 27)
            pill(ctx, A_NAVY, 342, 676, 404, 676, 27)
            block(ctx, A_RED, (238, 474, 8), (370, 474, 8), (406, 656, 10), (318, 656, 10), (304, 560, 4), (292, 656, 10), (196, 656, 10))
        # The far arm, the striped top, then the near arm.
        far = {"happy": ([(358, 384), (430, 338), (462, 236)], -76, "open", 1),
               "sad": ([(358, 384), (392, 454), (374, 528)], 100, "fist", 1)}.get(pose, ([(358, 384), (422, 452), (470, 396)], -28, "flat", 1))
        arm(ctx, far[0], 42, A_BLUE, A_SKIN, 0.78, far[1], far[2], far[3])
        block(ctx, A_SKIN_SH, (284, 316, 0), (330, 316, 0), (330, 380, 12), (284, 380, 12))
        with turned(ctx, 300, 480, 0 if happy else (3 if sad else -3)):
            shirt = [(228, 354, 40), (380, 354, 40), (368, 486, 10), (242, 486, 10)]
            block(ctx, A_BLUE, *shirt)
            with inside(ctx, *shirt):
                for y in (394, 436):
                    ctx.rectangle(200, y, 200, 19)
                    fill(ctx, WHITE)
        near = {"happy": ([(248, 384), (176, 338), (142, 238)], -106, "open", -1),
                "sad": ([(248, 384), (210, 454), (222, 528)], 80, "fist", 1)}.get(pose, ([(246, 384), (168, 446), (228, 500)], 40, "fist", 1))
        arm(ctx, near[0], 42, A_BLUE, A_SKIN, 0.78, near[1], near[2], near[3])
        with turned(ctx, **head):
            block(ctx, A_HAIR, (180, 290, 20), (180, 60, 122), (430, 60, 122), (430, 188, 12), (300, 188, 0), (300, 290, 0))
            block(ctx, A_SKIN, (206, 120, 40), (422, 120, 40), (422, 338, 108), (206, 338, 116))
            # Hair in front: a side parting swept down to the ear.
            ctx.move_to(180, 262)
            ctx.line_to(180, 182)
            ctx.arc(302, 182, 122, math.pi, 1.5 * math.pi)
            ctx.line_to(308, 60)
            ctx.arc(308, 182, 122, 1.5 * math.pi, 2 * math.pi)
            ctx.curve_to(430, 150, 408, 132, 372, 132)
            ctx.curve_to(300, 134, 250, 164, 244, 262)
            ctx.close_path()
            fill(ctx, A_HAIR)
            disc(ctx, A_RED, 218, 108, 31, 21, 38)
            disc(ctx, A_SKIN, 220, 258, 24)
            disc(ctx, A_RED, 218, 296, 10)
            if sad:
                eye(ctx, 312, 224, 37, (0.16, 0.34), 0.2, slant=-0.1)
                eye(ctx, 382, 224, 33, (0.16, 0.34), 0.2, slant=0.1)
                brow(ctx, A_HAIR, 288, 182, 326, 166)
                brow(ctx, A_HAIR, 372, 166, 404, 182)
            else:
                eye(ctx, 312, 218, 37)
                eye(ctx, 382, 218, 33)
                if happy:
                    brow(ctx, A_HAIR, 294, 168, 330, 164, arch=9)
                    brow(ctx, A_HAIR, 368, 164, 398, 168, arch=9)
                else:
                    brow(ctx, A_HAIR, 292, 166, 328, 160)
                    brow(ctx, A_HAIR, 370, 160, 400, 166)
            block(ctx, A_SKIN_SH, (344, 236, 6), (356, 236, 6), (366, 268, 11), (334, 268, 11))
            if happy:
                grin(ctx, 352, 282, 36, 36)
            elif mood == "talk":
                grin(ctx, 354, 284, 25, 25)
            elif sad:
                frown(ctx, 356, 300, 20, A_SKIN_SH)
            else:
                smile(ctx, 356, 294, 24, A_SKIN_SH)


# Ivan: a big fisherman of few words. Orange beard, yellow oilskin, and the catch of the day.

I_SKIN, I_SKIN_SH = hex_rgb(0xF6AE88), hex_rgb(0xD77F5C)
I_BEARD, I_TACHE = hex_rgb(0xF07A2B), hex_rgb(0xCF5A17)
I_BLUE, I_CUFF = hex_rgb(0x2E5DA8), hex_rgb(0x4F86D6)
I_COAT, I_COAT_SH = hex_rgb(0xFFC526), hex_rgb(0xF2A60C)
FISH, FISH_SH, FISH_BONE = hex_rgb(0x58C4EE), hex_rgb(0x2B93C9), hex_rgb(0xB4C4D0)


def fish(ctx, x, y, degrees, bones=False):
    """A fish hanging by its tail from (x, y); turned by 180 degrees, it stands on it."""
    with turned(ctx, x, y, degrees):
        ctx.translate(x, y)
        ctx.scale(1.12, 1.12)
        ctx.translate(-x, -y)
        if bones:
            pill(ctx, FISH_BONE, x, y + 8, x, y + 104, 9)
            for i, w in enumerate((14, 21, 21, 15)):
                pill(ctx, FISH_BONE, x - w, y + 36 + 19 * i, x + w, y + 36 + 19 * i, 8)
            block(ctx, FISH_BONE, (x, y + 14, 4), (x + 25, y - 20, 6), (x, y - 10, 2), (x - 25, y - 20, 6))
            block(ctx, FISH_BONE, (x - 26, y + 108, 12), (x + 26, y + 108, 12), (x + 6, y + 152, 12), (x - 6, y + 152, 12))
            disc(ctx, WHITE, x + 5, y + 122, 9)
            disc(ctx, PUPIL, x + 6, y + 123, 4)
            return
        block(ctx, FISH_SH, (x, y + 16, 6), (x + 31, y - 26, 8), (x, y - 12, 2), (x - 31, y - 26, 8))
        ctx.move_to(x, y)
        ctx.curve_to(x + 46, y + 40, x + 46, y + 116, x, y + 152)
        ctx.curve_to(x - 46, y + 116, x - 46, y + 40, x, y)
        ctx.close_path()
        ctx.save()
        ctx.clip()
        ctx.set_source_rgb(*FISH)
        ctx.paint()
        ctx.rectangle(x - 60, y, 46, 160)
        fill(ctx, FISH_SH)
        ctx.restore()
        disc(ctx, WHITE, x + 8, y + 114, 12)
        disc(ctx, PUPIL, x + 9, y + 116, 6)
        block(ctx, FISH_SH, (x + 2, y + 48, 5), (x + 26, y + 70, 7), (x + 2, y + 84, 5))


def draw_ivan(ctx, mood="neutral"):
    pose = pose_of(mood)
    happy, sad = pose == "happy", pose == "sad"
    ground(ctx, 292, 330)
    for x in (190, 304):
        block(ctx, I_BLUE, (x, 600, 8), (x + 72, 600, 8), (x + 72, 646, 6), (x + 92, 656, 18), (x + 92, 690, 14), (x, 690, 14))
    # The coat, one big block, with a pocket for the near hand.
    coat = [(190, 330, 82), (386, 330, 82), (434, 632, 24), (136, 632, 24)]
    block(ctx, I_COAT, *coat)
    near = {"happy": [(198, 398), (116, 350), (112, 252)], "sad": [(198, 398), (100, 320), (172, 160)]}.get(pose)
    if near:
        arm(ctx, near, 66, I_COAT_SH, I_SKIN, 0.8, {"happy": -90, "sad": -30}[pose], "fist", s=1.1)
    else:
        limb(ctx, I_COAT_SH, 66, (194, 400), (134, 484), (206, 552))
        with inside(ctx, *coat):
            ctx.rectangle(100, 540, 180, 100)
            fill(ctx, I_COAT)
        pill(ctx, I_COAT_SH, 168, 540, 256, 540, 10)
    for y in (482, 540):
        pill(ctx, I_BLUE, 292, y, 314, y, 15)
    # The far arm, with the fish by its tail.
    far = [(376, 398), (478, 376), (470, 262)] if happy else [(376, 398), (462, 452), (460, 512)]
    fish(ctx, far[-1][0], far[-1][1] - (2 if happy else 6), 178 if happy else 0, bones=sad)
    arm(ctx, far, 66, I_COAT_SH, I_SKIN, 0.8, s=1.1)
    # Head: cap, eyes, and a beard as big as a bib.
    with turned(ctx, 290, 330, {"happy": 3, "sad": 6}.get(pose, -2)):
        block(ctx, I_SKIN, (184, 130, 40), (404, 130, 40), (404, 330, 60), (184, 330, 60))
        block(ctx, I_BEARD, (172, 212, 14), (226, 212, 14), (240, 294, 34), (418, 294, 26), (418, 448, 118), (172, 448, 126))
        lid = {"happy": 0.0, "sad": 0.22}.get(pose, 0.46)
        slant = 0.1 if sad else 0
        look = (0.3, 0.36) if sad else (0.24, 0.1 if happy else 0.24)
        eye(ctx, 288, 238, 39, look, lid, None if sad else I_SKIN_SH, -slant)
        eye(ctx, 361, 238, 34, look, lid, None if sad else I_SKIN_SH, slant)
        if happy:
            grin(ctx, 346, 336, 40, 40, -4)
        elif mood == "talk":
            grin(ctx, 346, 334, 28, 30, -2)
        elif sad:
            frown(ctx, 346, 356, 22, MOUTH, 10)
        # Moustache and a proper nose.
        ctx.move_to(342, 292)
        ctx.curve_to(296, 276, 254, 300, 236, 346)
        ctx.curve_to(280, 352, 326, 346, 344, 326)
        ctx.curve_to(362, 344, 396, 348, 428, 338)
        ctx.curve_to(416, 298, 382, 278, 342, 292)
        ctx.close_path()
        fill(ctx, I_TACHE)
        disc(ctx, I_SKIN_SH, 344, 288, 36, 29)
        with turned(ctx, 290, 170, -3):
            block(ctx, I_BLUE, (178, 176, 8), (178, 44, 116), (410, 44, 104), (410, 176, 8))
            block(ctx, I_CUFF, (164, 146, 26), (424, 146, 26), (424, 202, 26), (164, 202, 26))


# Baka Mara: small, round and in charge. White curls, big glasses, licitar heart, wooden spoon.

B_SKIN, B_SKIN_SH = hex_rgb(0xFFD6BC), hex_rgb(0xEBA68A)
B_HAIR = hex_rgb(0xD5DCEB)
B_GREEN, B_GREEN_SH = hex_rgb(0x35B26E), hex_rgb(0x25925A)
B_APRON = hex_rgb(0xFFF2DC)
B_RED = hex_rgb(0xEF3E3A)
B_FRAME = hex_rgb(0xB5472F)
SPOON, SPOON_SH = hex_rgb(0xD9995A), hex_rgb(0xB97838)


def draw_baka(ctx, mood="neutral"):
    pose = pose_of(mood)
    happy, sad = pose == "happy", pose == "sad"
    ground(ctx, 296, 320)
    for x in (236, 322):
        pill(ctx, B_SKIN_SH, x + 8, 620, x + 8, 662, 30)
        pill(ctx, B_RED, x - 8, 676, x + 42, 676, 27)
    # The spoon arm, behind the body when it is raised.
    far = {"happy": [(384, 462), (456, 420), (462, 322)], "sad": [(384, 462), (450, 498), (458, 532)]}.get(pose, [(384, 462), (450, 536), (458, 456)])
    hx, hy = far[-1]
    with turned(ctx, hx, hy, {"happy": 10, "sad": 172}.get(pose, 4)):
        pill(ctx, SPOON, hx, hy + 40, hx, hy - 100, 13)
        disc(ctx, SPOON, hx, hy - 126, 25, 34)
        disc(ctx, SPOON_SH, hx, hy - 128, 14, 21)
    if happy:
        arm(ctx, far, 50, B_GREEN_SH, B_SKIN, 0.78)
    body = [(206, 402, 96), (386, 402, 96), (462, 640, 78), (130, 640, 78)]
    block(ctx, B_GREEN, *body)
    with inside(ctx, *body):
        block(ctx, B_APRON, (226, 484, 22), (366, 484, 22), (392, 660, 0), (200, 660, 0))
    heart(ctx, 296, 566, 50, B_RED)
    heart_path(ctx, 296, 565, 35)
    stroke(ctx, WHITE, 6)
    if not happy:
        arm(ctx, far, 50, B_GREEN_SH, B_SKIN, 0.78)
    near = {"happy": ([(208, 462), (108, 446), (84, 352)], -104, "open", -1),
            "sad": ([(208, 462), (166, 540), (268, 470)], -40, "fist", 1)}.get(pose, ([(206, 462), (130, 536), (206, 596)], 30, "fist", 1))
    if not sad:
        arm(ctx, near[0], 50, B_GREEN_SH, B_SKIN, 0.8, near[1], near[2], near[3])
    with turned(ctx, 296, 430, {"happy": -3, "sad": 5}.get(pose, 0), dy=4 if sad else 0):
        for x, y, r in ((190, 368, 38), (172, 308, 44), (196, 246, 50), (250, 208, 52), (316, 200, 52), (376, 224, 48), (412, 272, 36)):
            disc(ctx, B_HAIR, x, y, r)
        block(ctx, B_SKIN, (188, 256, 74), (420, 256, 74), (416, 444, 96), (192, 444, 96))
        for x, y, r in ((206, 262, 38), (258, 238, 40), (318, 230, 38), (374, 246, 32)):
            disc(ctx, B_HAIR, x, y, r)
        disc(ctx, B_SKIN_SH, 206, 354, 20)
        disc(ctx, GOLD, 206, 386, 8)
        # Glasses, with the eyes filling the lenses.
        pill(ctx, B_FRAME, 262, 332, 206, 338, 9)
        near_eye, far_eye = (304, 334, 41), (386, 334, 36)
        if happy:
            for x, y, r in (near_eye, far_eye):
                disc(ctx, WHITE, x, y, r)
                shut_eye(ctx, x, y + 4, r * 0.8)
        else:
            look, lid, slant = ((0.18, 0.3), 0.24, 0.1) if sad else ((0.22, 0.12), 0.32, 0)
            eye(ctx, *near_eye, look, lid, None if sad else B_SKIN_SH, -slant)
            eye(ctx, *far_eye, look, lid, None if sad else B_SKIN_SH, slant)
        for x, y, r in (near_eye, far_eye):
            ellipse(ctx, x, y, r, r)
            stroke(ctx, B_FRAME, 9)
        disc(ctx, B_SKIN_SH, 350, 372, 15, 13)
        if happy:
            grin(ctx, 350, 396, 34, 30, -4)
        elif mood == "talk":
            grin(ctx, 350, 396, 24, 22, -3)
        elif sad:
            frown(ctx, 358, 414, 18, B_SKIN_SH)
        else:
            smile(ctx, 350, 404, 24, B_SKIN_SH)
    if sad:
        arm(ctx, near[0], 50, B_GREEN_SH, B_SKIN, 0.8, near[1], near[2], near[3])


# Goran: very tall, very tired, works in a restaurant. Quiff, long nose, long apron, coffee on a tray.

G_SKIN, G_SKIN_SH, G_STUBBLE = hex_rgb(0xF7C29B), hex_rgb(0xD98F68), hex_rgb(0xDDA684)
G_SHIRT = hex_rgb(0xD3E4F4)
G_WINE, G_WINE_SH = hex_rgb(0xC03A63), hex_rgb(0x97264A)
G_TRAY = hex_rgb(0xA5B6C4)
COFFEE = hex_rgb(0x99643A)


def coffee(ctx, x, y, degrees=0, steam=True):
    """A cup standing on (x, y)."""
    with turned(ctx, x, y, degrees):
        ellipse(ctx, x + 26, y - 26, 13, 12)
        stroke(ctx, GOLD, 8)
        block(ctx, GOLD, (x - 30, y - 48, 5), (x + 26, y - 48, 5), (x + 18, y, 14), (x - 22, y, 14))
        if steam:
            for dx in (-14, 8):
                curve(ctx, hex_rgb(0xB9C7D2), 7, (x + dx, y - 64), (x + dx - 12, y - 78, x + dx + 12, y - 88, x + dx, y - 104))


def draw_goran(ctx, mood="neutral"):
    pose = pose_of(mood)
    happy, sad = pose == "happy", pose == "sad"
    ground(ctx, 244, 240)
    for x in (184, 254):
        pill(ctx, INK, x + 4, 676, x + 60, 676, 27)
        block(ctx, INK, (x - 4, 560, 0), (x + 40, 560, 0), (x + 40, 664, 4), (x - 4, 664, 4))
    # The tray arm.
    far = {"happy": [(284, 344), (394, 336), (424, 222)], "sad": [(284, 344), (356, 428), (408, 372)]}.get(pose, [(284, 344), (358, 424), (406, 346)])
    tx, ty = far[-1]
    arm(ctx, far, 36, G_SHIRT, G_SKIN, 0.8, -90, "fist", s=0.95)
    if sad:
        with turned(ctx, tx, ty - 24, 30):
            pill(ctx, G_TRAY, tx - 66, ty - 30, tx + 66, ty - 30, 13)
        coffee(ctx, tx + 56, ty + 56, 163, steam=False)
        for dx, dy, s in ((34, 128, 9), (48, 152, 13), (60, 124, 8)):
            drop(ctx, tx + dx, ty + dy, s, COFFEE)
    else:
        pill(ctx, G_TRAY, tx - 66, ty - 30, tx + 66, ty - 30, 13)
        coffee(ctx, tx + 2, ty - 38 - (26 if happy else 0), 10 if happy else 0, steam=not happy)
    # Waistcoat, shirt front, apron to the shins.
    block(ctx, G_SKIN_SH, (216, 250, 0), (262, 250, 0), (262, 330, 0), (216, 330, 0))
    block(ctx, G_WINE, (176, 312, 40), (302, 312, 40), (298, 450, 4), (182, 450, 4))
    poly(ctx, [(210, 311), (270, 311), (241, 388)])
    fill(ctx, G_SHIRT)
    poly(ctx, [(241, 326), (212, 310), (212, 344)])
    fill(ctx, INK)
    poly(ctx, [(241, 326), (270, 310), (270, 344)])
    fill(ctx, INK)
    disc(ctx, INK, 241, 327, 8)
    block(ctx, G_WINE_SH, (180, 438, 8), (300, 438, 8), (314, 634, 14), (168, 634, 14))
    pill(ctx, G_WINE, 262, 500, 290, 500, 8)
    near = {"happy": ([(196, 344), (118, 330), (88, 244)], -110, "open", -1),
            "sad": ([(196, 344), (106, 262), (168, 136)], -40, "fist", 1)}.get(pose, ([(194, 344), (124, 424), (194, 472)], 30, "fist", 1))
    if not sad:
        arm(ctx, near[0], 36, G_SHIRT, G_SKIN, 0.8, near[1], near[2], near[3], 0.95)
    with turned(ctx, 240, 280, {"happy": 4, "sad": 5}.get(pose, -4)):
        face = [(160, 78, 24), (334, 78, 24), (330, 292, 78), (166, 292, 66)]
        block(ctx, G_SKIN, *face)
        with inside(ctx, *face):
            ctx.move_to(150, 200)
            ctx.curve_to(190, 240, 232, 230, 258, 222)
            ctx.curve_to(290, 214, 312, 214, 350, 200)
            ctx.line_to(350, 310)
            ctx.line_to(150, 310)
            ctx.close_path()
            fill(ctx, G_STUBBLE)
        # A quiff like a breaking wave.
        ctx.move_to(152, 186)
        ctx.line_to(152, 88)
        ctx.curve_to(152, 36, 200, 12, 268, 12)
        ctx.curve_to(340, 10, 396, 30, 386, 74)
        ctx.curve_to(380, 104, 346, 110, 318, 100)
        ctx.curve_to(272, 84, 222, 90, 194, 118)
        ctx.curve_to(190, 144, 190, 164, 188, 186)
        ctx.close_path()
        fill(ctx, INK)
        disc(ctx, G_SKIN, 170, 200, 23)
        near_eye, far_eye = (232, 160, 36), (298, 160, 31)
        if happy:
            eye(ctx, *near_eye, (0.24, -0.1), 0.1, G_SKIN_SH)
            eye(ctx, *far_eye, (0.24, -0.1), 0.1, G_SKIN_SH)
        elif sad:
            eye(ctx, *near_eye, (0.36, 0.3))
            eye(ctx, *far_eye, (0.36, 0.3))
        else:
            eye(ctx, *near_eye, (0.24, 0.26), 0.48, G_SKIN_SH)
            eye(ctx, *far_eye, (0.24, 0.26), 0.48, G_SKIN_SH)
        lift = -8 if happy or sad else 0
        brow(ctx, INK, 210, 114 + lift, 250, 110 + lift)
        brow(ctx, INK, 284, 114 + lift, 318, 120 + lift)
        block(ctx, G_SKIN_SH, (260, 166, 8), (276, 166, 8), (304, 234, 17), (250, 234, 17))
        if happy:
            grin(ctx, 272, 246, 32, 28, -4)
        elif mood == "talk":
            grin(ctx, 270, 248, 23, 20, -3)
        elif sad:
            curve(ctx, MOUTH, 9, (244, 262), (254, 248, 264, 272, 274, 258), (282, 248, 288, 260, 296, 262))
        else:
            smile(ctx, 272, 254, 22, MOUTH, 9, 0.1)
    if sad:
        arm(ctx, near[0], 36, G_SHIRT, G_SKIN, 0.8, near[1], near[2], near[3], 0.95)


# Ivana: a student who never stops dancing. Flipped bob, big headphones, lavender dress, yellow trainers.

V_SKIN, V_SKIN_SH = hex_rgb(0xEDB48C), hex_rgb(0xCB8560)
V_DRESS, V_HEM = hex_rgb(0x9268EC), hex_rgb(0xBDA2FA)
V_PHONE, V_PHONE_SH = hex_rgb(0xFFC531), hex_rgb(0xF09A1A)


def draw_ivana(ctx, mood="neutral"):
    pose = pose_of(mood)
    happy, sad = pose == "happy", pose == "sad"
    ground(ctx, 306, 160 if happy else 220)
    sway = {"happy": -6, "sad": 0}.get(pose, 7)
    tilt = {"happy": -8, "sad": 6}.get(pose, 9)
    with turned(ctx, dy=-34 if happy else 0):
        # Legs: one down, one kicked back.
        if sad:
            for x in (272, 336):
                limb(ctx, V_SKIN, 30, (x, 540), (x, 660))
                pill(ctx, V_PHONE, x - 6, 676, x + 42, 676, 30)
        elif happy:
            limb(ctx, V_SKIN, 30, (276, 540), (206, 590), (232, 664))
            pill(ctx, V_PHONE, 222, 682, 268, 672, 30)
            limb(ctx, V_SKIN, 30, (330, 540), (404, 586), (450, 636))
            pill(ctx, V_PHONE, 446, 664, 482, 632, 30)
        else:
            limb(ctx, V_SKIN, 30, (276, 540), (216, 606), (150, 582))
            pill(ctx, V_PHONE, 138, 600, 122, 556, 30)
            limb(ctx, V_SKIN, 30, (322, 540), (318, 660))
            pill(ctx, V_PHONE, 312, 676, 362, 676, 30)
        far = {"happy": ([(338, 402), (438, 380), (486, 290)], -66, "open", 1),
               "sad": ([(338, 402), (372, 470), (366, 540)], 90, "fist", 1)}.get(pose, ([(344, 404), (430, 436), (474, 360)], -80, "point", -1))
        arm(ctx, far[0], 36, V_DRESS, V_SKIN, 0.3, far[1], far[2], far[3])
        block(ctx, V_SKIN_SH, (282, 336, 0), (322, 336, 0), (322, 392, 0), (282, 392, 0))
        with turned(ctx, 300, 380, sway):
            dress = [(236, 372, 44), (364, 372, 44), (418, 578, 30), (186, 578, 30)]
            block(ctx, V_DRESS, *dress)
            with inside(ctx, *dress):
                ctx.rectangle(150, 536, 300, 60)
                fill(ctx, V_HEM)
        near = {"happy": ([(262, 402), (162, 384), (106, 300)], -118, "open", -1),
                "sad": ([(262, 402), (230, 470), (238, 540)], 90, "fist", 1)}.get(pose, ([(260, 404), (188, 440), (128, 404)], 168, "flat", 1))
        arm(ctx, near[0], 36, V_DRESS, V_SKIN, 0.3, near[1], near[2], near[3])
        with turned(ctx, 302, 350, tilt):
            # Hair behind, flicking out at both ends.
            ctx.move_to(302, 78)
            ctx.curve_to(218, 76, 172, 132, 172, 214)
            ctx.curve_to(172, 286, 166, 316, 128, 326)
            ctx.curve_to(150, 356, 206, 356, 236, 322)
            ctx.line_to(380, 318)
            ctx.curve_to(404, 344, 446, 340, 466, 310)
            ctx.curve_to(436, 300, 432, 272, 432, 214)
            ctx.curve_to(432, 132, 386, 80, 302, 78)
            ctx.close_path()
            fill(ctx, INK)
            block(ctx, V_SKIN, (206, 140, 60), (414, 140, 60), (408, 356, 108), (212, 356, 108))
            # Fringe, parted on the far side.
            ctx.move_to(196, 236)
            ctx.curve_to(176, 120, 226, 90, 306, 90)
            ctx.curve_to(392, 90, 430, 126, 424, 224)
            ctx.curve_to(410, 196, 392, 172, 366, 152)
            ctx.curve_to(330, 178, 262, 186, 228, 188)
            ctx.curve_to(222, 208, 216, 224, 212, 246)
            ctx.close_path()
            fill(ctx, INK)
            near_eye, far_eye = (308, 236, 37), (378, 236, 33)
            if happy:
                shut_eye(ctx, 308, 240, 36)
                shut_eye(ctx, 378, 240, 32)
            elif sad:
                eye(ctx, *near_eye, (0.14, 0.36), 0.22, slant=-0.1)
                eye(ctx, *far_eye, (0.14, 0.36), 0.22, slant=0.1)
            else:
                eye(ctx, *near_eye)
                eye(ctx, *far_eye)
            block(ctx, V_SKIN_SH, (342, 256, 6), (354, 256, 6), (362, 284, 10), (334, 284, 10))
            if happy:
                grin(ctx, 346, 298, 36, 36)
            elif mood == "talk":
                grin(ctx, 348, 300, 24, 26)
            elif sad:
                frown(ctx, 352, 316, 18, V_SKIN_SH)
            else:
                smile(ctx, 348, 308, 26, V_SKIN_SH)
            # Headphones: on the ears, or round the neck when the music stops.
            if not sad:
                ctx.new_sub_path()
                ctx.arc(302, 210, 130, math.radians(184), math.radians(-4))
                stroke(ctx, V_PHONE, 22)
                block(ctx, V_PHONE_SH, (152, 190, 24), (208, 190, 24), (208, 284, 24), (152, 284, 24))
                block(ctx, V_PHONE, (144, 200, 14), (174, 200, 14), (174, 274, 14), (144, 274, 14))
                block(ctx, V_PHONE_SH, (416, 194, 18), (454, 194, 18), (454, 276, 18), (416, 276, 18))
        if sad:
            ctx.new_sub_path()
            ctx.arc(306, 366, 66, math.radians(10), math.radians(170))
            stroke(ctx, V_PHONE, 17)
            for x in (226, 350):
                block(ctx, V_PHONE_SH, (x, 366, 18), (x + 44, 366, 18), (x + 44, 432, 18), (x, 432, 18))
        if happy:
            note(ctx, 92, 176, 1.25, V_PHONE)
            note(ctx, 484, 168, 1.0, V_DRESS)


# Luka: football before anything else. Curls with a fade, chequered shirt, one foot on the ball.

L_SKIN, L_SKIN_SH = hex_rgb(0xB9774C), hex_rgb(0x8A5130)
L_HAIR, L_FADE = hex_rgb(0x473C40), hex_rgb(0x7C5340)
L_RED, L_SHORTS = hex_rgb(0xF1413B), hex_rgb(0x2F7DE8)
L_BOOT = hex_rgb(0xFFC531)
BALL = hex_rgb(0xE6EDF4)


def football(ctx, x, y, r):
    ellipse(ctx, x, y, r, r)
    ctx.save()
    ctx.clip()
    ctx.set_source_rgb(*BALL)
    ctx.paint()
    def pentagon(cx, cy, s, turn):
        poly(ctx, [(cx + s * math.sin(math.radians(72 * i + turn)), cy - s * math.cos(math.radians(72 * i + turn))) for i in range(5)])
        fill(ctx, INK)
    pentagon(x, y, r * 0.42, 0)
    for i in range(5):
        a = math.radians(72 * i)
        pentagon(x + r * 1.02 * math.sin(a), y - r * 1.02 * math.cos(a), r * 0.36, 180 + 72 * i)
    ctx.restore()


def draw_luka(ctx, mood="neutral"):
    pose = pose_of(mood)
    happy, sad = pose == "happy", pose == "sad"
    ground(ctx, 316 if not happy else 292, 330 if not happy else 200)
    # Legs and ball.
    if pose == "neutral":
        football(ctx, 428, 640, 47)
        limb(ctx, L_SKIN, 36, (320, 566), (396, 552), (412, 590))
        pill(ctx, L_BOOT, 400, 586, 446, 580, 30)
    elif sad:
        ctx.move_to(372, 688)
        ctx.curve_to(366, 650, 400, 640, 428, 656)
        ctx.curve_to(452, 636, 490, 652, 484, 688)
        ctx.close_path()
        ctx.save()
        ctx.clip()
        ctx.set_source_rgb(*BALL)
        ctx.paint()
        poly(ctx, [(404, 664), (430, 658), (450, 672), (436, 692), (408, 690)])
        fill(ctx, INK)
        poly(ctx, [(472, 646), (496, 650), (492, 692), (474, 676)])
        fill(ctx, INK)
        ctx.restore()
        limb(ctx, L_SKIN, 36, (322, 566), (322, 660))
        pill(ctx, L_BOOT, 316, 676, 356, 676, 28)
    if happy:
        limb(ctx, L_SKIN, 36, (258, 560), (212, 634))
        pill(ctx, L_BOOT, 190, 648, 226, 668, 28)
        limb(ctx, L_SKIN, 36, (326, 560), (378, 630))
        pill(ctx, L_BOOT, 364, 662, 402, 640, 28)
        football(ctx, 306, 54, 46)
    else:
        limb(ctx, L_SKIN, 36, (246, 566), (244, 660))
        pill(ctx, WHITE, 232, 624, 256, 618, 13)
        pill(ctx, L_BOOT, 234, 676, 284, 676, 28)
    block(ctx, L_SHORTS, (210, 500, 6), (366, 500, 6), (382, 590, 14), (298, 590, 10), (290, 560, 4), (282, 590, 10), (196, 590, 14))
    # Shirt: red, with the chequers kept inside so they never eat into the outline.
    far = {"happy": ([(348, 412), (430, 384), (456, 290)], -72, "open", 1),
           "sad": ([(348, 412), (386, 476), (376, 540)], 96, "fist", 1)}.get(pose, ([(350, 412), (436, 462), (374, 516)], 150, "fist", 1))
    near = {"happy": ([(218, 412), (140, 384), (112, 290)], -108, "open", -1),
            "sad": ([(218, 412), (186, 476), (198, 540)], 84, "fist", 1)}.get(pose, ([(218, 412), (136, 462), (202, 516)], 30, "fist", 1))
    if pose != "neutral":
        arm(ctx, far[0], 42, L_RED, L_SKIN, 0.36, far[1], far[2], far[3])
    block(ctx, L_RED, (200, 380, 46), (376, 380, 46), (368, 516, 8), (208, 516, 8))
    for row in range(4):
        for col in range(5):
            if (row + col) % 2:
                ctx.rectangle(220.5 + 27 * col, 402 + 27 * row, 27, 27)
                fill(ctx, WHITE)
    if pose == "neutral":
        arm(ctx, far[0], 42, L_RED, L_SKIN, 0.36, far[1], far[2], far[3])
    arm(ctx, near[0], 42, L_RED, L_SKIN, 0.36, near[1], near[2], near[3])
    with turned(ctx, 288, 380, {"happy": -4, "sad": 7}.get(pose, 3), dy=6 if sad else (8 if happy else 0)):
        disc(ctx, L_SKIN, 398, 290, 20)
        block(ctx, L_SKIN, (180, 170, 40), (398, 170, 40), (398, 392, 92), (180, 392, 92))
        block(ctx, L_FADE, (180, 176, 0), (212, 176, 0), (208, 270, 12), (180, 270, 6))
        block(ctx, L_HAIR, (178, 150, 20), (402, 150, 20), (402, 222, 14), (178, 222, 14))
        for x, y, r in ((206, 168, 40), (250, 142, 42), (302, 132, 44), (352, 144, 40), (386, 176, 32)):
            disc(ctx, L_HAIR, x, y, r)
        disc(ctx, L_SKIN, 182, 292, 28)
        disc(ctx, L_SKIN_SH, 182, 292, 13)
        near_eye, far_eye = (290, 278, 40), (361, 278, 35)
        if sad:
            eye(ctx, *near_eye, (0.2, 0.34), 0.2, slant=-0.1)
            eye(ctx, *far_eye, (0.2, 0.34), 0.2, slant=0.1)
            brow(ctx, L_HAIR, 262, 244, 304, 232)
            brow(ctx, L_HAIR, 348, 232, 382, 244)
        else:
            look = (0.1, -0.3) if happy else (0.2, 0.06)
            eye(ctx, *near_eye, look)
            eye(ctx, *far_eye, look)
        block(ctx, L_SKIN_SH, (318, 304, 8), (342, 304, 8), (350, 330, 12), (310, 330, 12))
        if happy:
            grin(ctx, 332, 342, 38, 34, -4, gap=True)
        elif mood == "talk":
            grin(ctx, 332, 342, 27, 25, -4, gap=True)
        elif sad:
            frown(ctx, 336, 358, 20, L_SKIN_SH, 10)
        else:
            smile(ctx, 334, 352, 27, L_SKIN_SH, 10)


CAST_DRAW = {"CastAna": draw_ana, "CastIvan": draw_ivan, "CastBaka": draw_baka, "CastGoran": draw_goran,
             "CastIvana": draw_ivana, "CastLuka": draw_luka}
CAST_MOODS = {"": "neutral", "Happy": "happy", "Sad": "sad", "Talk": "talk"}


# ---------------------------------------------------------------- Fleka, the Dalmatian mascot (1024 x 1024)
#
# White on a white screen needs an outline or a tint: his coat is a pale ice blue, and only what lies inside it is white.

F_WHITE, F_SHADE, F_LIGHT = hex_rgb(0xDBE6F2), hex_rgb(0xBCCDDF), hex_rgb(0xF3F7FB)
F_CAP, F_BAND = hex_rgb(0x2B66C2), hex_rgb(0x1E4788)
F_RED = hex_rgb(0xF1413B)
F_PINK = hex_rgb(0xFF9AA6)


def paw(ctx, x, y, degrees=0.0):
    """A raised paw: three toes on a round pad."""
    with turned(ctx, x, y, degrees):
        disc(ctx, F_WHITE, x, y, 42)
        for dx, dy in ((-28, -26), (0, -40), (28, -26)):
            disc(ctx, F_WHITE, x + dx, y + dy, 19)


def fleka_head(ctx, mood, cap=True):
    """Fleka's head, centred at (512, 380)."""
    smiling = mood in ("happy", "cheer")
    # Ears: one block each. They fly up when he cheers and hang when he's sorry.
    lift = {"cheer": 40, "happy": 12, "love": 8, "oops": -12}.get(mood, 0)
    with turned(ctx, 296, 236, lift):
        block(ctx, INK, (344, 190, 40), (226, 186, 70), (140, 452, 84), (282, 492, 74), (330, 340, 30))
    with turned(ctx, 734, 236, -lift):
        block(ctx, INK, (688, 190, 40), (802, 186, 70), (884, 440, 84), (748, 480, 74), (700, 340, 30))
    head = [(284, 164, 150), (746, 164, 150), (806, 614, 206), (224, 614, 206)]
    block(ctx, F_WHITE, *head)
    with inside(ctx, *head):
        disc(ctx, INK, 418, 372, 132, 142, -12)
        disc(ctx, INK, 724, 286, 42, 36)
        disc(ctx, INK, 770, 372, 22)
        disc(ctx, INK, 312, 566, 28)
    disc(ctx, WHITE, 546, 542, 150, 84)
    # Eyes.
    if mood in ("cheer", "love"):
        shut_eye(ctx, 444, 392, 66, WHITE, 19)
        shut_eye(ctx, 604, 392, 60, INK, 19)
    elif mood == "oops":
        eye(ctx, 444, 388, 68, (-0.3, -0.1))
        eye(ctx, 604, 388, 62, (-0.3, -0.1))
        brow(ctx, WHITE, 400, 296, 460, 276, 20)
        brow(ctx, INK, 590, 280, 648, 302, 20)
    else:
        eye(ctx, 444, 388, 68)
        eye(ctx, 604, 388, 62)
    # Mouth, then the nose on top of it.
    if smiling:
        grin(ctx, 548, 526, 78, 70, -3, teeth=False)
        block(ctx, TONGUE, (556, 566, 10), (614, 562, 10), (620, 644, 29), (562, 648, 29))
        pill(ctx, MOUTH, 587, 572, 589, 606, 6)
    elif mood == "talk":
        grin(ctx, 548, 534, 50, 48, -3, teeth=False)
    elif mood == "oops":
        curve(ctx, INK, 13, (498, 570), (516, 548, 532, 588, 550, 566), (566, 548, 584, 572, 598, 562))
    else:
        pill(ctx, INK, 546, 510, 546, 548, 12)
        smile(ctx, 552, 560, 46, INK, 13)
    block(ctx, INK, (484, 454, 32), (608, 454, 32), (570, 524, 28), (522, 524, 28))
    pill(ctx, WHITE, 512, 474, 532, 472, 11)
    if mood == "love":
        disc(ctx, F_PINK, 346, 500, 34, 24)
        disc(ctx, F_PINK, 716, 496, 32, 24)
    if cap:
        captain_cap(ctx)


def captain_cap(ctx):
    with turned(ctx, 520, 190, -7):
        block(ctx, F_CAP, (330, 176, 10), (286, 58, 62), (754, 58, 70), (708, 176, 10))
        block(ctx, F_BAND, (322, 146, 18), (716, 146, 18), (716, 206, 18), (322, 206, 18))
        block(ctx, INK, (356, 200, 6), (726, 200, 6), (738, 246, 40), (392, 246, 60))
        disc(ctx, GOLD, 530, 150, 44)
        pill(ctx, F_BAND, 530, 130, 530, 174, 9)
        pill(ctx, F_BAND, 516, 140, 544, 140, 8)
        curve(ctx, F_BAND, 8, (508, 158), (512, 178, 548, 178, 552, 158))


def checker_scarf(ctx):
    kerchief = [(364, 590, 30), (676, 590, 30), (536, 748, 20)]
    with inside(ctx, *kerchief):
        ctx.set_source_rgb(*WHITE)
        ctx.paint()
        for row in range(4):
            for col in range(8):
                if (row + col) % 2 == 0:
                    ctx.rectangle(352 + 42 * col, 596 + 42 * row, 42, 42)
                    fill(ctx, F_RED)
    pill(ctx, F_RED, 384, 598, 656, 598, 38)


def fleka_body(ctx, mood):
    jump = mood == "cheer"
    wag = mood in ("happy", "cheer", "love")
    tail = [(670, 890), (806, 862), (816, 716)] if wag else [(670, 900), (812, 906), (862, 812)]
    limb(ctx, F_SHADE, 48, *tail)
    end = tail[-1]
    k = 0.45
    limb(ctx, INK, 48, (end[0] + (tail[1][0] - end[0]) * k, end[1] + (tail[1][1] - end[1]) * k), end)
    body = [(410, 560, 60), (622, 560, 60), (718, 954, 120), (308, 954, 120)]
    if jump:
        for x0, y0, x1, y1 in ((400, 900, 330, 972), (628, 900, 700, 966)):
            pill(ctx, F_SHADE, x0, y0, x1, y1, 66)
    block(ctx, F_WHITE, *body)
    with inside(ctx, *body):
        disc(ctx, INK, 662, 782, 50, 46)
        disc(ctx, INK, 352, 838, 38)
    if jump:
        for side in (-1, 1):
            limb(ctx, F_WHITE, 66, (516 + 96 * side, 706), (516 + 256 * side, 690), (516 + 330 * side, 566))
            paw(ctx, 516 + 336 * side, 544, 22 * side)
    else:
        for x0, x1 in ((286, 372), (656, 742)):
            pill(ctx, F_SHADE, x0, 938, x1, 938, 50)
        pill(ctx, F_LIGHT, 458, 740, 458, 912, 72)
        pill(ctx, F_LIGHT, 442, 936, 492, 936, 54)
        if mood in ("neutral", "talk", "happy"):  # one paw up, talking to you
            limb(ctx, F_WHITE, 66, (590, 742), (716, 764), (768, 664))
            paw(ctx, 774, 644, 14)
        else:
            pill(ctx, F_LIGHT, 580, 740, 580, 912, 72)
            pill(ctx, F_LIGHT, 566, 936, 616, 936, 54)
    checker_scarf(ctx)


def fleka_shadow(ctx, mood):
    if mood == "cheer":
        ground(ctx, 512, 320, 992, 28)
    else:
        ground(ctx, 520, 560, 970, 34)


def fleka_figure(ctx, mood):
    with turned(ctx, dy=-36 if mood == "cheer" else 0):
        fleka_body(ctx, mood)
        with turned(ctx, 512, 600, {"cheer": 0, "oops": 5, "love": -5}.get(mood, -3)):
            fleka_head(ctx, mood)


def fleka_deco(ctx, mood):
    if mood == "cheer":
        sparkle(ctx, 120, 110, 44)
        sparkle(ctx, 914, 92, 52)
        sparkle(ctx, 70, 330, 28)
        sparkle(ctx, 968, 320, 32)
    elif mood == "love":
        heart(ctx, 128, 190, 50, F_RED, math.radians(-18))
        heart(ctx, 902, 130, 64, F_RED, math.radians(16))
        heart(ctx, 944, 330, 34, F_PINK, math.radians(10))
    elif mood == "oops":
        drop(ctx, 858, 214, 42)


def draw_fleka(ctx, mood="neutral"):
    fleka_shadow(ctx, mood)
    fleka_figure(ctx, mood)
    fleka_deco(ctx, mood)


# Talk is the neutral pose with the mouth open: the two alternate while the voice reads, and nothing else may move.
FLEKA_MOODS = {"Fleka": "neutral", "FlekaTalk": "talk", "FlekaHappy": "happy", "FlekaCheer": "cheer", "FlekaOops": "oops",
               "FlekaLove": "love"}


RIM = hex_rgb(0xD6DEE5)


def render_square(path, shadow, figure, deco, mood, size_px, canvas=1024, rim=0):
    """Shadow, figure and decorations; rim puts a light edge round a white icon."""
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
    out = layer(shadow)
    if rim:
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
    ctx.translate(100, 102)
    ctx.scale(0.235, 0.235)
    ctx.translate(-512, -338)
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

def render_cast(path, draw, mood, width_pt, scale):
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
        imageset(assets, name, lambda path, scale, mood=mood: render_square(
            path, fleka_shadow, fleka_figure, fleka_deco, mood, 768), scales=(None,))
    # Launch screen: Fleka at 150 pt.
    imageset(assets, "LaunchMascot", lambda path, scale: render_square(
        path, fleka_shadow, fleka_figure, None, "neutral", 150 * scale), scales=(2, 3))
    colorset(os.path.join(assets, "LaunchBackground.colorset"), WHITE, hex_rgb(0x131F24))
    # The cast at 150 pt wide, sharp up to the 176 pt height they have on the path.
    for base, draw in CAST_DRAW.items():
        for suffix, mood in CAST_MOODS.items():
            imageset(assets, base + suffix, lambda path, scale, draw=draw, mood=mood: render_cast(path, draw, mood, 150, scale))
    # Icons at 40 pt, chests at 64 pt; white ones get a thin rim.
    for name, draw in ICONS.items():
        size = {"Chest": 64, "ChestOpen": 64, "Flame": 160}.get(name, 40)
        rim = 6 if name == "TabJourney" else 0
        imageset(assets, name, lambda path, scale, draw=draw, size=size, rim=rim: render_square(
            path, None, draw, None, None, size * scale, canvas=200, rim=rim))
    with open(os.path.join(assets, "Contents.json"), "w") as f:
        json.dump({"info": {"author": "xcode", "version": 1}}, f, indent=2)
    print("drew", ", ".join(list(FLEKA_MOODS) + [b + s for b in CAST_DRAW for s in CAST_MOODS] + list(ICONS)))


if __name__ == "__main__":
    main()

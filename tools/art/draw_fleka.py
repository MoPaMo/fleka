#!/usr/bin/env python3
"""Draw Fleka the Dalmatian, the cast who speak the lessons, the icons and the app icon.

The characters are flat and geometric: no outlines, gradients or shading; a big head on a small body; each one built
from a few blocks with a silhouette and a colour of their own; and a pose with some attitude. One darker tone of a
colour is allowed where two parts of the same colour would run together. The icons follow the same rules.

Usage: python3 -I tools/art/draw_fleka.py <assets.xcassets dir>
       python3 -I tools/art/draw_fleka.py --widgets Widgets/Assets.xcassets
Writes one image per frame: CastAna, CastAnaBlink, CastAnaTalk and so on for each of CAST_DRAW and CAST_FRAMES, Fleka's
FLEKA_IMAGES, and the ICONS; also LaunchMascot, the LaunchBackground colour, and AppIcon.appiconset/AppIcon-1024.png.
Core/Sources/FlekaCore/Cast.swift plays the frames; its tests check that every frame it asks for is drawn.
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


def eye(ctx, x, y, r, look=(0.2, 0.06), lid=0.0, lid_rgb=None, slant=0.0, pupil=1.0):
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
    disc(ctx, PUPIL, px, py, r * 0.47 * pupil, r * 0.58 * pupil)
    disc(ctx, WHITE, px + r * 0.15 * pupil, py - r * 0.24 * pupil, r * 0.16 * pupil)
    ctx.restore()


def shut_eye(ctx, x, y, r, rgb=PUPIL, width=10):
    """An eye closed in a smile."""
    curve(ctx, rgb, width, (x - r * 0.72, y + r * 0.22), (x - r * 0.4, y - r * 0.5, x + r * 0.4, y - r * 0.5, x + r * 0.72, y + r * 0.22))


def blink_eye(ctx, x, y, r, lid_rgb=None, rgb=PUPIL, width=9):
    """The lid all the way down."""
    if lid_rgb:
        disc(ctx, lid_rgb, x, y, r)
    curve(ctx, rgb, width, (x - r * 0.74, y + r * 0.14), (x - r * 0.36, y + r * 0.54, x + r * 0.36, y + r * 0.54, x + r * 0.74, y + r * 0.14))


def eyes(ctx, near, far, pose, face, rest=(0.2, 0.06), lid=0.0, lid_rgb=None, happy=None, sad=(0.18, 0.34), sad_lid=0.21):
    """Both eyes in any frame, each (x, y, r). rest, happy and sad are where they look; happy=None closes them in a smile.
    lid and lid_rgb are heavy eyelids."""
    for (x, y, r), side in ((near, -1), (far, 1)):
        if face == "blink":
            blink_eye(ctx, x, y, r, lid_rgb)
        elif pose in ("happy", "happy2") and happy is None:
            shut_eye(ctx, x, y + 4, r)
        elif pose in ("happy", "happy2"):
            eye(ctx, x, y, r, happy)
        elif pose == "sad":
            eye(ctx, x, y, r, sad, sad_lid, slant=0.1 * side)
        elif pose == "think":
            eye(ctx, x, y, r, (0.3, -0.36), lid * 0.3, lid_rgb)
        else:
            eye(ctx, x, y, r, rest, lid, lid_rgb)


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


def oh(ctx, x, y, r):
    """The mouth rounded, as in o and u."""
    ctx.save()
    ellipse(ctx, x, y, r * 0.8, r)
    ctx.clip()
    ctx.set_source_rgb(*MOUTH)
    ctx.paint()
    disc(ctx, TONGUE, x, y + r * 1.05, r * 0.7, r * 0.6)
    ctx.restore()


def hmm(ctx, x, y, w, rgb=MOUTH, width=9):
    """A mouth pulled to one side while thinking."""
    curve(ctx, rgb, width, (x - w, y + w * 0.1), (x - w * 0.2, y + w * 0.16, x + w * 0.4, y - w * 0.02, x + w, y - w * 0.34))


def snore(ctx, x, y, s, rgb):
    """One letter z."""
    ctx.move_to(x, y)
    ctx.line_to(x + s, y)
    ctx.line_to(x, y + s)
    ctx.line_to(x + s, y + s)
    stroke(ctx, rgb, s * 0.3)


def read(frame):
    """A frame is a pose (rest, idle, think, happy, happy2, sad), or the resting pose with another face: blink, talk or oh.
    Those three are shown in turn with rest, so nothing but the face may move."""
    return ("rest", frame) if frame in ("blink", "talk", "oh") else (frame, "")


# ---------------------------------------------------------------- the cast (600 x 720, feet at 690)
#
# Everyone looks right, towards their speech bubble, and stays between x = 60 and x = 520 at rest. Each draw function
# knows every frame in CAST_FRAMES; an arm is its joints, where the fingers point, the kind of hand and the thumb's side.

# Ana: friendly and quick. Ponytail, sailor stripes, wide red trousers.

A_SKIN, A_SKIN_SH = hex_rgb(0xFFCBA6), hex_rgb(0xE99B78)
A_HAIR = hex_rgb(0x7E4128)
A_BLUE, A_NAVY = hex_rgb(0x2F7DE8), hex_rgb(0x2459A8)
A_RED = hex_rgb(0xF5493F)


def draw_ana(ctx, frame="rest"):
    pose, face = read(frame)
    happy, sad = pose in ("happy", "happy2"), pose == "sad"
    ground(ctx, 300, 170 if pose == "happy" else 250)
    head = dict(x=300, y=340, degrees={"happy": 5, "happy2": 1, "sad": 7, "idle": -7, "think": -6}.get(pose, -3), dy=8 if sad else 0)
    far = {"happy": ([(358, 384), (430, 338), (462, 236)], -76, "open", 1),
           "happy2": ([(358, 384), (446, 386), (486, 302)], -62, "open", 1),
           "sad": ([(358, 384), (392, 454), (374, 528)], 100, "fist", 1),
           "idle": ([(358, 384), (436, 414), (474, 312)], -78, "open", 1),
           "think": ([(358, 384), (446, 462), (380, 352)], -120, "fist", 1)}.get(pose, ([(358, 384), (422, 452), (470, 396)], -28, "flat", 1))
    near = {"happy": ([(248, 384), (176, 338), (142, 238)], -106, "open", -1),
            "happy2": ([(248, 384), (160, 386), (112, 304)], -120, "open", -1),
            "sad": ([(248, 384), (210, 454), (222, 528)], 80, "fist", 1)}.get(pose, ([(246, 384), (168, 446), (228, 500)], 40, "fist", 1))
    with turned(ctx, dy={"happy": -34, "happy2": -4}.get(pose, 0)):
        with turned(ctx, **head), turned(ctx, 226, 116, {"happy": 13, "happy2": -9, "sad": -10, "idle": 6}.get(pose, 0)):
            ctx.move_to(246, 96)
            ctx.curve_to(176, 34, 82, 84, 84, 196)
            ctx.curve_to(85, 268, 108, 312, 62, 356)
            ctx.curve_to(150, 372, 222, 306, 222, 214)
            ctx.curve_to(222, 180, 226, 150, 250, 132)
            ctx.close_path()
            fill(ctx, A_HAIR)
        # Legs.
        if pose == "happy":
            pill(ctx, A_NAVY, 158, 672, 208, 690, 27)
            pill(ctx, A_NAVY, 404, 690, 454, 666, 27)
            block(ctx, A_RED, (240, 474, 8), (370, 474, 8), (446, 640, 12), (362, 672, 12), (306, 570, 6), (254, 676, 12), (166, 648, 12))
        elif pose == "happy2":
            pill(ctx, A_NAVY, 188, 680, 248, 680, 27)
            pill(ctx, A_NAVY, 360, 680, 422, 680, 27)
            block(ctx, A_RED, (240, 474, 8), (370, 474, 8), (424, 660, 10), (338, 662, 10), (305, 568, 5), (270, 662, 10), (176, 660, 10))
        else:
            pill(ctx, A_NAVY, 212, 676, 272, 676, 27)
            pill(ctx, A_NAVY, 342, 676, 404, 676, 27)
            block(ctx, A_RED, (238, 474, 8), (370, 474, 8), (406, 656, 10), (318, 656, 10), (304, 560, 4), (292, 656, 10), (196, 656, 10))
        # The far arm, the striped top, then the near arm.
        if pose != "think":
            arm(ctx, far[0], 42, A_BLUE, A_SKIN, 0.78, *far[1:])
        block(ctx, A_SKIN_SH, (284, 316, 0), (330, 316, 0), (330, 380, 12), (284, 380, 12))
        with turned(ctx, 300, 480, 0 if happy else (3 if sad else -3)):
            shirt = [(228, 354, 40), (380, 354, 40), (368, 486, 10), (242, 486, 10)]
            block(ctx, A_BLUE, *shirt)
            with inside(ctx, *shirt):
                for y in (394, 436):
                    ctx.rectangle(200, y, 200, 19)
                    fill(ctx, WHITE)
        arm(ctx, near[0], 42, A_BLUE, A_SKIN, 0.78, *near[1:])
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
            eyes(ctx, (312, 220, 37), (382, 220, 33), pose, face, happy=(0.2, 0.06))
            if sad:
                brow(ctx, A_HAIR, 288, 180, 326, 164)
                brow(ctx, A_HAIR, 372, 164, 404, 180)
            elif happy:
                brow(ctx, A_HAIR, 294, 169, 330, 165, arch=9)
                brow(ctx, A_HAIR, 368, 165, 398, 169, arch=9)
            else:
                brow(ctx, A_HAIR, 292, 166, 328, 160)
                brow(ctx, A_HAIR, 370, 160, 400, 166)
            block(ctx, A_SKIN_SH, (344, 236, 6), (356, 236, 6), (366, 268, 11), (334, 268, 11))
            if happy or pose == "idle":
                grin(ctx, 352, 282, 36, 36)
            elif face == "talk":
                grin(ctx, 354, 284, 25, 25)
            elif face == "oh":
                oh(ctx, 356, 297, 14)
            elif sad:
                frown(ctx, 356, 300, 20, A_SKIN_SH)
            elif pose == "think":
                hmm(ctx, 352, 296, 20, A_SKIN_SH)
            else:
                smile(ctx, 356, 294, 24, A_SKIN_SH)
        if pose == "think":
            arm(ctx, far[0], 42, A_BLUE, A_SKIN, 0.78, *far[1:])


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


def draw_ivan(ctx, frame="rest"):
    pose, face = read(frame)
    happy, sad = pose in ("happy", "happy2"), pose == "sad"
    ground(ctx, 292, 330)
    for x in (190, 304):
        block(ctx, I_BLUE, (x, 600, 8), (x + 72, 600, 8), (x + 72, 646, 6), (x + 92, 656, 18), (x + 92, 690, 14), (x, 690, 14))
    # The coat, one big block, with a pocket for the near hand.
    coat = [(190, 330, 82), (386, 330, 82), (434, 632, 24), (136, 632, 24)]
    block(ctx, I_COAT, *coat)
    near = {"happy": ([(198, 398), (116, 350), (112, 252)], -90), "happy2": ([(198, 398), (104, 376), (82, 284)], -100),
            "sad": ([(198, 398), (100, 320), (172, 160)], -30), "think": ([(198, 398), (138, 486), (246, 424)], -30)}.get(pose)
    if near and pose != "think":
        arm(ctx, near[0], 66, I_COAT_SH, I_SKIN, 0.8, near[1], s=1.1)
    elif not near:
        limb(ctx, I_COAT_SH, 66, (194, 400), (134, 484), (206, 552))
        with inside(ctx, *coat):
            ctx.rectangle(100, 540, 180, 100)
            fill(ctx, I_COAT)
        pill(ctx, I_COAT_SH, 168, 540, 256, 540, 10)
    for y in (482, 540):
        pill(ctx, I_BLUE, 292, y, 314, y, 15)
    # The far arm, with the fish by its tail. It still wriggles.
    far = [(376, 398), (478, 376), (470, 262)] if happy else [(376, 398), (462, 452), (460, 512)]
    fish(ctx, far[-1][0], far[-1][1] - (2 if happy else 6), {"happy": 186, "happy2": 162, "idle": -19}.get(pose, 0), bones=sad)
    arm(ctx, far, 66, I_COAT_SH, I_SKIN, 0.8, s=1.1)
    # Head: cap, eyes, and a beard as big as a bib.
    with turned(ctx, 290, 330, {"happy": 3, "happy2": -2, "sad": 6, "idle": 4, "think": -5}.get(pose, -2)):
        block(ctx, I_SKIN, (184, 130, 40), (404, 130, 40), (404, 330, 60), (184, 330, 60))
        block(ctx, I_BEARD, (172, 212, 14), (226, 212, 14), (240, 294, 34), (418, 294, 26), (418, 448, 118), (172, 448, 126))
        idle = pose == "idle"
        eyes(ctx, (288, 238, 39), (361, 238, 34), pose, face, rest=(0.34, 0.42) if idle else (0.24, 0.24), lid=0.3 if idle else 0.46,
             lid_rgb=I_SKIN_SH, happy=(0.24, 0.1), sad=(0.3, 0.36))
        if happy:
            grin(ctx, 346, 336, 40, 40, -4)
        elif face == "talk":
            grin(ctx, 346, 334, 28, 30, -2)
        elif face == "oh":
            oh(ctx, 346, 350, 16)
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
    if pose == "think":  # a stroke of the beard
        arm(ctx, near[0], 66, I_COAT_SH, I_SKIN, 0.74, near[1], s=1.1)


# Baka Mara: small, round and in charge. White curls, big glasses, licitar heart, wooden spoon.

B_SKIN, B_SKIN_SH = hex_rgb(0xFFD6BC), hex_rgb(0xEBA68A)
B_HAIR = hex_rgb(0xD5DCEB)
B_GREEN, B_GREEN_SH = hex_rgb(0x35B26E), hex_rgb(0x25925A)
B_APRON = hex_rgb(0xFFF2DC)
B_RED = hex_rgb(0xEF3E3A)
B_FRAME = hex_rgb(0xB5472F)
SPOON, SPOON_SH = hex_rgb(0xD9995A), hex_rgb(0xB97838)


def draw_baka(ctx, frame="rest"):
    pose, face = read(frame)
    happy, sad = pose in ("happy", "happy2"), pose == "sad"
    ground(ctx, 296, 320)
    for x in (236, 322):
        pill(ctx, B_SKIN_SH, x + 8, 620, x + 8, 662, 30)
        pill(ctx, B_RED, x - 8, 676, x + 42, 676, 27)
    # The spoon: up like a sceptre, wagging, cheering, or tapping her chin.
    far, turn = {"happy": ([(384, 462), (456, 420), (462, 322)], 10), "happy2": ([(384, 462), (462, 446), (478, 356)], 0),
                 "sad": ([(384, 462), (450, 498), (458, 532)], 172), "idle": ([(384, 462), (446, 538), (450, 456)], 26),
                 "think": ([(384, 462), (462, 500), (438, 540)], -32)}.get(pose, ([(384, 462), (450, 536), (458, 456)], 4))

    def spoon():
        hx, hy = far[-1]
        with turned(ctx, hx, hy, turn):
            pill(ctx, SPOON, hx, hy + 40, hx, hy - 100, 13)
            disc(ctx, SPOON, hx, hy - 126, 25, 34)
            disc(ctx, SPOON_SH, hx, hy - 128, 14, 21)

    if pose != "think":
        spoon()
    if happy:
        arm(ctx, far, 50, B_GREEN_SH, B_SKIN, 0.78)
    body = [(206, 402, 96), (386, 402, 96), (462, 640, 78), (130, 640, 78)]
    block(ctx, B_GREEN, *body)
    with inside(ctx, *body):
        block(ctx, B_APRON, (226, 484, 22), (366, 484, 22), (392, 660, 0), (200, 660, 0))
    heart(ctx, 296, 566, 50, B_RED)
    heart_path(ctx, 296, 565, 35)
    stroke(ctx, WHITE, 6)
    if not happy and pose != "think":
        arm(ctx, far, 50, B_GREEN_SH, B_SKIN, 0.78)
    near = {"happy": ([(208, 462), (108, 446), (84, 352)], -104, "open", -1),
            "happy2": ([(208, 462), (112, 482), (66, 400)], -118, "open", -1),
            "sad": ([(208, 462), (166, 540), (268, 470)], -40, "fist", 1)}.get(pose, ([(206, 462), (130, 536), (206, 596)], 30, "fist", 1))
    if not sad:
        arm(ctx, near[0], 50, B_GREEN_SH, B_SKIN, 0.8, *near[1:])
    with turned(ctx, 296, 430, {"happy": -3, "happy2": 3, "sad": 5, "idle": 4, "think": -5}.get(pose, 0), dy=4 if sad else 0):
        for x, y, r in ((190, 368, 38), (172, 308, 44), (196, 246, 50), (250, 208, 52), (316, 200, 52), (376, 224, 48), (412, 272, 36)):
            disc(ctx, B_HAIR, x, y, r)
        block(ctx, B_SKIN, (188, 256, 74), (420, 256, 74), (416, 444, 96), (192, 444, 96))
        for x, y, r in ((206, 262, 38), (258, 238, 40), (318, 230, 38), (374, 246, 32)):
            disc(ctx, B_HAIR, x, y, r)
        disc(ctx, B_SKIN_SH, 206, 354, 20)
        disc(ctx, GOLD, 206, 386, 8)
        # Glasses, with the eyes filling the lenses.
        pill(ctx, B_FRAME, 262, 332, 206, 338, 9)
        lenses = (304, 334, 41), (386, 334, 36)
        if happy:
            for x, y, r in lenses:
                disc(ctx, WHITE, x, y, r)
                shut_eye(ctx, x, y + 4, r * 0.8)
        else:
            eyes(ctx, *lenses, pose, face, rest=(0.22, 0.12), lid=0.4 if pose == "idle" else 0.32, lid_rgb=B_SKIN_SH, sad_lid=0.24)
        for x, y, r in lenses:
            ellipse(ctx, x, y, r, r)
            stroke(ctx, B_FRAME, 9)
        disc(ctx, B_SKIN_SH, 350, 372, 15, 13)
        if happy:
            grin(ctx, 350, 396, 34, 30, -4)
        elif face == "talk":
            grin(ctx, 350, 396, 24, 22, -3)
        elif face == "oh":
            oh(ctx, 352, 408, 12)
        elif sad:
            frown(ctx, 358, 414, 18, B_SKIN_SH)
        elif pose == "think":
            hmm(ctx, 338, 408, 18, B_SKIN_SH)
        else:
            smile(ctx, 350, 404, 24, B_SKIN_SH)
    if sad:
        arm(ctx, near[0], 50, B_GREEN_SH, B_SKIN, 0.8, *near[1:])
    elif pose == "think":
        spoon()
        arm(ctx, far, 50, B_GREEN_SH, B_SKIN, 0.72)


# Goran: very tall, very tired, works in a restaurant. Quiff, long nose, long apron, coffee on a tray.

G_SKIN, G_SKIN_SH, G_STUBBLE = hex_rgb(0xF7C29B), hex_rgb(0xD98F68), hex_rgb(0xDDA684)
G_SHIRT = hex_rgb(0xD3E4F4)
G_WINE, G_WINE_SH = hex_rgb(0xC03A63), hex_rgb(0x97264A)
G_TRAY, G_STEAM = hex_rgb(0xA5B6C4), hex_rgb(0xB9C7D2)
COFFEE = hex_rgb(0x99643A)


def coffee(ctx, x, y, degrees=0, steam=True):
    """A cup standing on (x, y)."""
    with turned(ctx, x, y, degrees):
        ellipse(ctx, x + 26, y - 26, 13, 12)
        stroke(ctx, GOLD, 8)
        block(ctx, GOLD, (x - 30, y - 48, 5), (x + 26, y - 48, 5), (x + 18, y, 14), (x - 22, y, 14))
        if steam:
            for dx in (-14, 8):
                curve(ctx, G_STEAM, 7, (x + dx, y - 64), (x + dx - 12, y - 78, x + dx + 12, y - 88, x + dx, y - 104))


def draw_goran(ctx, frame="rest"):
    pose, face = read(frame)
    happy, sad, doze = pose in ("happy", "happy2"), pose == "sad", pose == "idle"
    ground(ctx, 244, 240)
    for x in (184, 254):
        pill(ctx, INK, x + 4, 676, x + 60, 676, 27)
        block(ctx, INK, (x - 4, 560, 0), (x + 40, 560, 0), (x + 40, 664, 4), (x - 4, 664, 4))
    # The tray arm. The coffee flies when he's glad, spills when he isn't, and slides when he nods off.
    far = {"happy": [(284, 344), (394, 336), (424, 222)], "happy2": [(284, 344), (394, 356), (422, 250)],
           "sad": [(284, 344), (356, 428), (408, 372)]}.get(pose, [(284, 344), (358, 424), (406, 346)])
    tx, ty = far[-1]
    arm(ctx, far, 36, G_SHIRT, G_SKIN, 0.8, -90, "fist", s=0.95)
    if sad:
        with turned(ctx, tx, ty - 24, 30):
            pill(ctx, G_TRAY, tx - 66, ty - 30, tx + 66, ty - 30, 13)
        coffee(ctx, tx + 56, ty + 56, 163, steam=False)
        for dx, dy, s in ((34, 128, 9), (48, 152, 13), (60, 124, 8)):
            drop(ctx, tx + dx, ty + dy, s, COFFEE)
    else:
        with turned(ctx, tx, ty - 24, 11 if doze else 0):
            pill(ctx, G_TRAY, tx - 66, ty - 30, tx + 66, ty - 30, 13)
            coffee(ctx, tx + (30 if doze else 2), ty - 38 - (26 if pose == "happy" else 0), 10 if pose == "happy" else 0, steam=not happy)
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
            "happy2": ([(196, 344), (110, 352), (66, 276)], -120, "open", -1),
            "sad": ([(196, 344), (106, 262), (168, 136)], -40, "fist", 1),
            "think": ([(194, 344), (146, 440), (238, 304)], -50, "fist", 1)}.get(pose, ([(194, 344), (124, 424), (194, 472)], 30, "fist", 1))
    in_front = pose in ("sad", "think")
    if not in_front:
        arm(ctx, near[0], 36, G_SHIRT, G_SKIN, 0.8, *near[1:], 0.95)
    with turned(ctx, 240, 280, {"happy": 4, "happy2": -2, "sad": 5, "idle": 12, "think": -7}.get(pose, -4), dy=8 if doze else 0):
        jaw = [(160, 78, 24), (334, 78, 24), (330, 292, 78), (166, 292, 66)]
        block(ctx, G_SKIN, *jaw)
        with inside(ctx, *jaw):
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
        eyes(ctx, (232, 160, 36), (298, 160, 31), pose, "blink" if doze else face, rest=(0.24, 0.26), lid=0.48, lid_rgb=G_SKIN_SH,
             happy=(0.24, -0.1), sad=(0.36, 0.3), sad_lid=0)
        lift = -8 if happy or sad else 0
        brow(ctx, INK, 210, 114 + lift, 250, 110 + lift - (8 if pose == "think" else 0))
        brow(ctx, INK, 284, 114 + lift, 318, 120 + lift)
        block(ctx, G_SKIN_SH, (260, 166, 8), (276, 166, 8), (304, 234, 17), (250, 234, 17))
        if happy:
            grin(ctx, 272, 246, 32, 28, -4)
        elif face == "talk":
            grin(ctx, 270, 248, 23, 20, -3)
        elif face == "oh":
            oh(ctx, 274, 260, 12)
        elif doze:
            oh(ctx, 276, 262, 15)
        elif sad:
            curve(ctx, MOUTH, 9, (244, 262), (254, 248, 264, 272, 274, 258), (282, 248, 288, 260, 296, 262))
        elif pose == "think":
            hmm(ctx, 276, 260, 18, MOUTH)
        else:
            smile(ctx, 272, 254, 22, MOUTH, 9, 0.1)
    if in_front:
        arm(ctx, near[0], 36, G_SHIRT, G_SKIN, 0.8, *near[1:], 0.95)
    if doze:
        snore(ctx, 414, 128, 24, G_STEAM)
        snore(ctx, 456, 76, 34, G_STEAM)


# Ivana: a student who never stops dancing. Flipped bob, big headphones, lavender dress, yellow trainers.

V_SKIN, V_SKIN_SH = hex_rgb(0xEDB48C), hex_rgb(0xCB8560)
V_DRESS, V_HEM = hex_rgb(0x9268EC), hex_rgb(0xBDA2FA)
V_PHONE, V_PHONE_SH = hex_rgb(0xFFC531), hex_rgb(0xF09A1A)


def draw_ivana(ctx, frame="rest"):
    pose, face = read(frame)
    happy, sad = pose in ("happy", "happy2"), pose == "sad"
    ground(ctx, 306, 160 if pose == "happy" else 220)
    sway, tilt = {"happy": (-6, -8), "happy2": (5, 6), "sad": (0, 6), "idle": (-7, -8), "think": (0, -5)}.get(pose, (7, 9))
    # Legs as (joints, shoe): one down, one kicked back; the other way round on the next beat.
    legs = {"happy": (([(276, 540), (206, 590), (232, 664)], (222, 682, 268, 672)), ([(330, 540), (404, 586), (450, 636)], (446, 664, 482, 632))),
            "happy2": (([(280, 540), (240, 606), (214, 660)], (196, 682, 240, 684)), ([(330, 540), (362, 606), (392, 660)], (386, 684, 432, 682))),
            "sad": (([(272, 540), (272, 660)], (266, 676, 314, 676)), ([(336, 540), (336, 660)], (330, 676, 378, 676))),
            "idle": (([(326, 540), (390, 606), (456, 582)], (470, 600, 486, 556)), ([(284, 540), (290, 660)], (284, 676, 334, 676)))}
    legs["think"] = legs["sad"]
    far = {"happy": ([(338, 402), (438, 380), (486, 290)], -66, "open", 1),
           "happy2": ([(338, 402), (440, 412), (494, 340)], -56, "open", 1),
           "sad": ([(338, 402), (372, 470), (366, 540)], 90, "fist", 1),
           "idle": ([(338, 402), (416, 440), (468, 400)], 8, "flat", -1),
           "think": ([(338, 402), (430, 478), (382, 376)], -120, "fist", 1)}.get(pose, ([(344, 404), (430, 436), (474, 360)], -80, "point", -1))
    near = {"happy": ([(262, 402), (162, 384), (106, 300)], -118, "open", -1),
            "happy2": ([(262, 402), (156, 412), (92, 348)], -128, "open", -1),
            "sad": ([(262, 402), (230, 470), (238, 540)], 90, "fist", 1),
            "idle": ([(256, 404), (172, 436), (128, 360)], -100, "point", 1),
            "think": ([(260, 404), (186, 452), (238, 510)], 30, "fist", 1)}.get(pose, ([(260, 404), (188, 440), (128, 404)], 168, "flat", 1))
    with turned(ctx, dy={"happy": -34, "happy2": -8}.get(pose, 0)):
        for joints, shoe in legs.get(pose, (([(276, 540), (216, 606), (150, 582)], (138, 600, 122, 556)), ([(322, 540), (318, 660)], (312, 676, 362, 676)))):
            limb(ctx, V_SKIN, 30, *joints)
            pill(ctx, V_PHONE, *shoe, 30)
        if pose != "think":
            arm(ctx, far[0], 36, V_DRESS, V_SKIN, 0.3, *far[1:])
        block(ctx, V_SKIN_SH, (282, 336, 0), (322, 336, 0), (322, 392, 0), (282, 392, 0))
        with turned(ctx, 300, 380, sway):
            dress = [(236, 372, 44), (364, 372, 44), (418, 578, 30), (186, 578, 30)]
            block(ctx, V_DRESS, *dress)
            with inside(ctx, *dress):
                ctx.rectangle(150, 536, 300, 60)
                fill(ctx, V_HEM)
        arm(ctx, near[0], 36, V_DRESS, V_SKIN, 0.3, *near[1:])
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
            eyes(ctx, (308, 236, 37), (378, 236, 33), pose, face)
            block(ctx, V_SKIN_SH, (342, 256, 6), (354, 256, 6), (362, 284, 10), (334, 284, 10))
            if happy or pose == "idle":
                grin(ctx, 346, 298, 36, 36)
            elif face == "talk":
                grin(ctx, 348, 300, 24, 26)
            elif face == "oh":
                oh(ctx, 350, 314, 14)
            elif sad:
                frown(ctx, 352, 316, 18, V_SKIN_SH)
            elif pose == "think":
                hmm(ctx, 340, 312, 19, V_SKIN_SH)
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
        if pose == "think":
            arm(ctx, far[0], 36, V_DRESS, V_SKIN, 0.3, *far[1:])
        if happy:
            up = 0 if pose == "happy" else 26
            note(ctx, 92, 176 + up, 1.25, V_PHONE)
            note(ctx, 484, 194 - up, 1.0, V_DRESS)


# Luka: football before anything else. Curls with a fade, chequered shirt, one foot on the ball.

L_SKIN, L_SKIN_SH = hex_rgb(0xB9774C), hex_rgb(0x8A5130)
L_HAIR, L_FADE = hex_rgb(0x473C40), hex_rgb(0x7C5340)
L_RED, L_SHORTS = hex_rgb(0xF1413B), hex_rgb(0x2F7DE8)
L_BOOT = hex_rgb(0xFFC531)
BALL = hex_rgb(0xE6EDF4)


def football(ctx, x, y, r, spin=0):
    ellipse(ctx, x, y, r, r)
    ctx.save()
    ctx.clip()
    ctx.set_source_rgb(*BALL)
    ctx.paint()

    def pentagon(cx, cy, s, turn):
        poly(ctx, [(cx + s * math.sin(math.radians(72 * i + turn)), cy - s * math.cos(math.radians(72 * i + turn))) for i in range(5)])
        fill(ctx, INK)

    pentagon(x, y, r * 0.42, spin)
    for i in range(5):
        a = math.radians(72 * i + spin)
        pentagon(x + r * 1.02 * math.sin(a), y - r * 1.02 * math.cos(a), r * 0.36, 180 + 72 * i + spin)
    ctx.restore()


def draw_luka(ctx, frame="rest"):
    pose, face = read(frame)
    happy, sad, kick = pose in ("happy", "happy2"), pose == "sad", pose == "idle"
    low = 14 if pose == "happy2" else 0  # knees bent before the next header
    ground(ctx, 292 if happy else 316, 200 if happy else 330)
    # Legs and ball: under his boot, on it, over his head, or flat.
    if happy:
        limb(ctx, L_SKIN, 36, (258, 560 + low), (212 - low, 634 + low / 2))
        pill(ctx, L_BOOT, 190 - low, 648 + low, 226 - low, 668 + low / 2, 28)
        limb(ctx, L_SKIN, 36, (326, 560 + low), (378 + low, 630 + low / 2))
        pill(ctx, L_BOOT, 364 + low, 662 + low / 2, 402 + low, 640 + low, 28)
        football(ctx, 306, 54 - low / 2, 46, spin=40 if low else 0)
    else:
        if sad:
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
        elif kick:
            football(ctx, 450, 560, 47, spin=36)
            limb(ctx, L_SKIN, 36, (320, 566), (396, 570), (420, 624))
            pill(ctx, L_BOOT, 410, 630, 458, 624, 30)
        else:
            football(ctx, 428, 640, 47)
            limb(ctx, L_SKIN, 36, (320, 566), (396, 552), (412, 590))
            pill(ctx, L_BOOT, 400, 586, 446, 580, 30)
        limb(ctx, L_SKIN, 36, (246, 566), (244, 660))
        pill(ctx, WHITE, 232, 624, 256, 618, 13)
        pill(ctx, L_BOOT, 234, 676, 284, 676, 28)
    with turned(ctx, dy=low):
        block(ctx, L_SHORTS, (210, 500, 6), (366, 500, 6), (382, 590, 14), (298, 590, 10), (290, 560, 4), (282, 590, 10), (196, 590, 14))
        # Shirt: red, with the chequers kept inside so they never eat into the outline.
        far = {"happy": ([(348, 412), (430, 384), (456, 290)], -72, "open", 1),
               "happy2": ([(348, 412), (436, 402), (476, 318)], -60, "open", 1),
               "sad": ([(348, 412), (386, 476), (376, 540)], 96, "fist", 1)}.get(pose, ([(350, 412), (436, 462), (374, 516)], 150, "fist", 1))
        near = {"happy": ([(218, 412), (140, 384), (112, 290)], -108, "open", -1),
                "happy2": ([(218, 412), (132, 402), (92, 318)], -120, "open", -1),
                "sad": ([(218, 412), (186, 476), (198, 540)], 84, "fist", 1),
                "think": ([(218, 412), (112, 350), (166, 214)], -50, "fist", 1)}.get(pose, ([(218, 412), (136, 462), (202, 516)], 30, "fist", 1))
        hips = not (happy or sad)
        if not hips:
            arm(ctx, far[0], 42, L_RED, L_SKIN, 0.36, *far[1:])
        block(ctx, L_RED, (200, 380, 46), (376, 380, 46), (368, 516, 8), (208, 516, 8))
        for row in range(4):
            for col in range(5):
                if (row + col) % 2:
                    ctx.rectangle(220.5 + 27 * col, 402 + 27 * row, 27, 27)
                    fill(ctx, WHITE)
        if hips:
            arm(ctx, far[0], 42, L_RED, L_SKIN, 0.36, *far[1:])
        if pose != "think":
            arm(ctx, near[0], 42, L_RED, L_SKIN, 0.36, *near[1:])
        with turned(ctx, 288, 380, {"happy": -4, "happy2": 2, "sad": 7, "idle": 7, "think": -5}.get(pose, 3), dy=6 if sad else (8 if happy else 0)):
            disc(ctx, L_SKIN, 398, 290, 20)
            block(ctx, L_SKIN, (180, 170, 40), (398, 170, 40), (398, 392, 92), (180, 392, 92))
            block(ctx, L_FADE, (180, 176, 0), (212, 176, 0), (208, 270, 12), (180, 270, 6))
            block(ctx, L_HAIR, (178, 150, 20), (402, 150, 20), (402, 222, 14), (178, 222, 14))
            for x, y, r in ((206, 168, 40), (250, 142, 42), (302, 132, 44), (352, 144, 40), (386, 176, 32)):
                disc(ctx, L_HAIR, x, y, r)
            disc(ctx, L_SKIN, 182, 292, 28)
            disc(ctx, L_SKIN_SH, 182, 292, 13)
            eyes(ctx, (290, 278, 40), (361, 278, 35), pose, face, rest=(0.32, 0.36) if kick else (0.2, 0.06), happy=(0.1, -0.3))
            if sad:
                brow(ctx, L_HAIR, 262, 244, 304, 232)
                brow(ctx, L_HAIR, 348, 232, 382, 244)
            block(ctx, L_SKIN_SH, (318, 304, 8), (342, 304, 8), (350, 330, 12), (310, 330, 12))
            if happy:
                grin(ctx, 332, 342, 38, 34, -4, gap=True)
            elif face == "talk":
                grin(ctx, 332, 342, 27, 25, -4, gap=True)
            elif face == "oh":
                oh(ctx, 336, 356, 14)
            elif sad:
                frown(ctx, 336, 358, 20, L_SKIN_SH, 10)
            elif pose == "think":
                hmm(ctx, 334, 356, 20, L_SKIN_SH, 10)
            else:
                smile(ctx, 334, 352, 27, L_SKIN_SH, 10)
        if pose == "think":
            arm(ctx, near[0], 42, L_RED, L_SKIN, 0.36, *near[1:])


CAST_DRAW = {"CastAna": draw_ana, "CastIvan": draw_ivan, "CastBaka": draw_baka, "CastGoran": draw_goran,
             "CastIvana": draw_ivana, "CastLuka": draw_luka}
CAST_FRAMES = {"": "rest", "Blink": "blink", "Talk": "talk", "Oh": "oh", "Idle": "idle", "Think": "think",
               "Happy": "happy", "Happy2": "happy2", "Sad": "sad"}


# ---------------------------------------------------------------- Fleka, the Dalmatian mascot (1024 x 1024)
#
# A white puppy in a white captain's cap: round cheeks, button eyes, pink blush. He is as flat as the cast, but white on a
# white screen gets lost, so he alone keeps a thin light edge (render_square's rim) round his outline.

F_WHITE, F_SHADE, F_MUZZLE = WHITE, hex_rgb(0xDCE5EE), hex_rgb(0xEAF0F6)
F_BLACK = hex_rgb(0x3B3F48)
F_CROWN, F_BAND = hex_rgb(0xF4F8FB), hex_rgb(0x24508F)
F_RED = hex_rgb(0xF1413B)
F_BLUSH, F_PINK = hex_rgb(0xFFC6CE), hex_rgb(0xFF9AA6)

# How each frame differs from sitting still. lift raises the ears; tail 0 lies, 1 and 2 wag; paw is a raised front paw;
# jump is off the ground with both paws up.
FLEKA_FRAMES = {
    "rest": {},
    "blink": dict(eyes="blink"),
    "talk": dict(mouth="talk"),
    "oh": dict(mouth="oh"),
    "idle": dict(paw=True, tail=1, lift=10, tilt=-6, mouth="grin"),
    "think": dict(tilt=13, eyes="up", mouth="hmm", lift=4),
    "happy": dict(tail=1, lift=12, mouth="grin"),
    "happy2": dict(tail=2, lift=4, tilt=1, mouth="grin"),
    "oops": dict(tilt=4, lift=-9, eyes="away", mouth="oops"),
    "cheer": dict(jump=30, lift=33, tilt=0, tail=1, eyes="shut", mouth="tongue", arms=0),
    "cheer2": dict(jump=4, lift=12, tilt=0, tail=2, eyes="shut", mouth="tongue", arms=1),
    "love": dict(tail=1, lift=8, tilt=-6, eyes="shut", blush=1.35),
    "love2": dict(tail=2, lift=3, tilt=1, eyes="shut", blush=1.35),
    # Faces for the Home Screen widgets, where only his head and paws show.
    "w_calm": dict(lift=8, tilt=-5, mouth="grin"),
    "w_beg": dict(lift=-6, tilt=12, eyes="beg"),
    "w_worried": dict(lift=-18, tilt=3, eyes="worried", mouth="oops"),
    "w_howl": dict(lift=-26, tilt=-15, eyes="squeeze", mouth="howl"),
    "w_done": dict(lift=24, tilt=5, eyes="shut", mouth="tongue", blush=1.3),
    "w_frozen": dict(lift=-12, tilt=0, eyes="wide", mouth="chatter"),
    "w_asleep": dict(lift=-12, tilt=14, eyes="blink"),
    "w_read": dict(lift=10, tilt=-7, mouth="grin", glasses=True),
}


def bent(ctx, rgb, tip, width, p0, p1, p2, p3, part=0.3):
    """A tail: one curve, with the last part in another colour."""
    curve(ctx, rgb, width, p0, (*p1, *p2, *p3))
    t = 1 - part
    mix = lambda a, b: (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t)
    a, b, c = mix(p0, p1), mix(p1, p2), mix(p2, p3)
    d, e = mix(a, b), mix(b, c)
    curve(ctx, tip, width, mix(d, e), (*e, *c, *p3))


def fleka_head(ctx, frame, cap=True):
    """Fleka's head, centred at (512, 380)."""
    f = FLEKA_FRAMES[frame]
    look, mouth, lift = f.get("eyes"), f.get("mouth"), f.get("lift", 0)
    for side in (-1, 1):
        ctx.save()
        ctx.translate(512 + side * 236, 222)
        ctx.scale(side, 1)
        ctx.rotate(math.radians(-(8 + lift)))
        ctx.move_to(-44, -10)
        ctx.curve_to(-36, 120, -14, 236, 40, 284)
        ctx.curve_to(94, 326, 138, 262, 124, 158)
        ctx.curve_to(110, 68, 70, 0, -44, -10)
        ctx.close_path()
        fill(ctx, F_BLACK)
        ctx.restore()
    head = [(248, 150, 196), (776, 150, 196), (800, 612, 220), (224, 612, 220)]
    block(ctx, F_WHITE, *head)
    with inside(ctx, *head):
        disc(ctx, F_BLACK, 408, 392, 112, 122, -14)
        disc(ctx, F_BLACK, 712, 264, 48, 42)
        disc(ctx, F_BLACK, 762, 350, 24)
        disc(ctx, F_BLACK, 272, 540, 28)
    disc(ctx, F_MUZZLE, 512, 514, 128, 84)
    near, far = (418, 400, 60), (606, 400, 60)
    if look == "shut":
        shut_eye(ctx, *near, WHITE, 19)
        shut_eye(ctx, *far, F_BLACK, 19)
    elif look == "blink":
        blink_eye(ctx, *near, rgb=WHITE, width=17)
        blink_eye(ctx, *far, rgb=F_BLACK, width=17)
    elif look == "squeeze":  # screwed shut: > <
        for (x, y, r), side, rgb in ((near, 1, WHITE), (far, -1, F_BLACK)):
            curve_to = [(x - 34 * side, y - 30), (x + 30 * side, y), (x - 34 * side, y + 30)]
            limb(ctx, rgb, 19, *curve_to)
    elif look in ("beg", "worried", "wide"):
        for (x, y, r), side in ((near, -1), (far, 1)):
            if look == "beg":  # huge wet eyes, two glints
                eye(ctx, x, y, r * 1.14, (0.02, -0.04), pupil=1.62)
                disc(ctx, WHITE, x - 14, y + 20, 9)
            else:
                eye(ctx, x, y, r, (0.0, -0.22 if look == "worried" else 0.04), pupil=1.2 if look == "worried" else 0.72)
            if look != "wide":  # brows raised in the middle
                brow(ctx, WHITE if side < 0 else F_BLACK, x + side * 36, y - 82, x - side * 34, y - 110, 19)
    else:
        where = {"up": (0.3, -0.3), "away": (-0.32, 0.04)}.get(look, (0.12, 0.06))
        for x, y, r in (near, far):
            eye(ctx, x, y, r, where, pupil=1.16)
        if look == "away":
            brow(ctx, WHITE, 372, 316, 440, 296, 19)
            brow(ctx, F_BLACK, 584, 296, 652, 316, 19)
        elif look == "up":
            brow(ctx, F_BLACK, 576, 300, 640, 296, 19, arch=12)
    if f.get("mouth") == "tongue":
        grin(ctx, 512, 536, 72, 64, 0, teeth=False)
        block(ctx, TONGUE, (486, 574, 10), (540, 574, 10), (542, 640, 28), (484, 640, 28))
        pill(ctx, MOUTH, 513, 580, 513, 606, 6)
    elif mouth == "grin":
        grin(ctx, 512, 538, 60, 50, 0, teeth=False)
    elif mouth == "talk":
        grin(ctx, 512, 540, 44, 40, 0, teeth=False)
    elif mouth == "oh":
        oh(ctx, 512, 564, 26)
    elif mouth == "oops":
        curve(ctx, F_BLACK, 12, (468, 562), (484, 542, 500, 580, 518, 560), (532, 544, 546, 566, 558, 560))
    elif mouth == "hmm":
        hmm(ctx, 516, 556, 34, F_BLACK, 12)
    elif mouth == "howl":
        oh(ctx, 512, 564, 58)
    elif mouth == "chatter":
        rrect(ctx, 462, 532, 100, 46, 18)
        fill(ctx, MOUTH)
        rrect(ctx, 470, 538, 84, 34, 10)
        fill(ctx, WHITE)
        limb(ctx, MOUTH, 6, (470, 555), (491, 547), (512, 561), (533, 547), (554, 555))
    else:  # the puppy's w
        pill(ctx, F_BLACK, 512, 506, 512, 532, 11)
        curve(ctx, F_BLACK, 11, (464, 534), (480, 562, 506, 558, 512, 534), (518, 558, 544, 562, 560, 534))
    block(ctx, F_BLACK, (454, 450, 32), (570, 450, 32), (536, 516, 28), (488, 516, 28))
    pill(ctx, WHITE, 484, 468, 502, 466, 10)
    k = f.get("blush", 1)
    disc(ctx, F_BLUSH if k == 1 else F_PINK, 318, 504, 36 * k, 22 * k)
    disc(ctx, F_BLUSH if k == 1 else F_PINK, 706, 504, 36 * k, 22 * k)
    if f.get("glasses"):  # round reading glasses, gold so they show on the black patch and on the white
        for x, y, r in (near, far):
            ellipse(ctx, x, y + 2, 88, 88)
            ctx.set_source_rgba(1, 1, 1, 0.16)
            ctx.fill_preserve()
            stroke(ctx, GOLD, 18)
        curve(ctx, GOLD, 16, (500, 388), (506, 372, 518, 372, 524, 388))
        pill(ctx, GOLD, 332, 392, 268, 368, 16)
        pill(ctx, GOLD, 692, 392, 756, 368, 16)
    if cap:
        captain_cap(ctx)


def captain_cap(ctx):
    with turned(ctx, 520, 190, -6):
        block(ctx, F_CROWN, (322, 180, 20), (292, 62, 74), (744, 62, 80), (712, 180, 20))
        ctx.move_to(350, 200)
        ctx.curve_to(430, 262, 620, 262, 716, 200)
        ctx.close_path()
        fill(ctx, F_BLACK)
        block(ctx, F_BAND, (314, 152, 22), (724, 152, 22), (724, 212, 22), (314, 212, 22))
        disc(ctx, GOLD, 520, 152, 46)
        pill(ctx, F_BAND, 520, 132, 520, 176, 9)
        pill(ctx, F_BAND, 506, 142, 534, 142, 8)
        curve(ctx, F_BAND, 8, (498, 160), (502, 180, 538, 180, 542, 160))


def checker_scarf(ctx):
    kerchief = [(350, 596, 24), (674, 596, 24), (600, 706, 20), (512, 758, 18), (424, 706, 20)]
    with inside(ctx, *kerchief):
        ctx.set_source_rgb(*WHITE)
        ctx.paint()
        for row in range(5):
            for col in range(9):
                if (row + col) % 2 == 0:
                    ctx.rectangle(341 + 38 * col, 606 + 38 * row, 38, 38)
                    fill(ctx, F_RED)
    pill(ctx, F_RED, 368, 606, 656, 606, 36)


def paw(ctx, x, y, degrees=0.0):
    """A raised paw: three toes on a round pad."""
    with turned(ctx, x, y, degrees):
        disc(ctx, F_WHITE, x, y, 48)
        for dx, dy in ((-30, -28), (0, -42), (30, -28)):
            disc(ctx, F_WHITE, x + dx, y + dy, 22)


def fleka_body(ctx, f):
    jump = "jump" in f
    bent(ctx, F_WHITE, F_BLACK, 50, *(((660, 890), (770, 936), (850, 900), (852, 812)), ((660, 876), (780, 892), (832, 806), (800, 700)),
                                      ((660, 882), (790, 920), (872, 850), (866, 744)))[f.get("tail", 0)])
    for x, dx in ((370, -22), (654, 22)):  # hind paws
        if jump:
            disc(ctx, F_SHADE, x + 1.6 * dx, 946, 64, 38, -dx)
        else:
            disc(ctx, F_SHADE, x, 928, 78, 38)

    def outline():
        ctx.move_to(512, 586)
        ctx.curve_to(660, 586, 720, 720, 716, 840)
        ctx.curve_to(712, 930, 640, 950, 512, 950)
        ctx.curve_to(384, 950, 312, 930, 308, 840)
        ctx.curve_to(304, 720, 364, 586, 512, 586)
        ctx.close_path()

    outline()
    fill(ctx, F_WHITE)
    ctx.save()
    outline()
    ctx.clip()
    disc(ctx, F_BLACK, 350, 826, 36, 34)
    if f.get("paw"):  # the raised leg hides the other spot, and a grey edge sets it off from the body
        limb(ctx, F_SHADE, 74, (590, 756), (724, 784), (790, 676))
    else:
        disc(ctx, F_BLACK, 664, 772, 42, 38)
    ctx.restore()
    if jump:
        for side in (-1, 1):
            hand_at = (512 + side * 336, 520) if f["arms"] == 0 else (512 + side * 352, 612)
            limb(ctx, F_WHITE, 74, (512 + side * 96, 712), (512 + side * 262, 706), hand_at)
            paw(ctx, hand_at[0] + side * 6, hand_at[1] - 18, side * (18 if f["arms"] == 0 else 34))
    else:
        # Front legs: white on white, told apart by a flat grey gap.
        right = 504 if f.get("paw") else 616
        block(ctx, F_SHADE, (408, 720, 30), (right, 720, 30), (right, 952, 26), (408, 952, 26))
        for x in (456, 568) if not f.get("paw") else (456,):
            pill(ctx, F_WHITE, x, 700, x, 912, 80)
            pill(ctx, F_WHITE, x - 20, 930, x + 20, 930, 52)
        if f.get("paw"):
            limb(ctx, F_WHITE, 74, (572, 736), (724, 768), (790, 660))
            paw(ctx, 798, 636, 14)
    checker_scarf(ctx)


def fleka_shadow(ctx, frame):
    if "jump" in FLEKA_FRAMES[frame]:
        ground(ctx, 512, 320 if frame == "cheer" else 400, 992, 26)
    else:
        ground(ctx, 520, 540, 968, 32)


def fleka_figure(ctx, frame):
    f = FLEKA_FRAMES[frame]
    with turned(ctx, dy=-f.get("jump", 0)):
        fleka_body(ctx, f)
        with turned(ctx, 512, 600, f.get("tilt", -2)):
            fleka_head(ctx, frame)


def fleka_deco(ctx, frame):
    """Sparkles, hearts and a drop. The second frame of a pair moves them."""
    up = 26 if frame.endswith("2") else 0
    if frame in ("cheer", "cheer2"):
        sparkle(ctx, 116, 130 + up, 46 - up * 0.5)
        sparkle(ctx, 916, 96 + up, 54 - up * 0.6)
        sparkle(ctx, 60, 380 - up, 26 + up * 0.4)
        sparkle(ctx, 972, 360 - up, 30 + up * 0.5)
    elif frame in ("love", "love2"):
        heart(ctx, 122, 214 - up, 50, F_RED, math.radians(-18))
        heart(ctx, 902, 150 - up, 64, F_RED, math.radians(16))
        heart(ctx, 950, 352 - up, 34, F_PINK, math.radians(10))
    elif frame == "oops":
        drop(ctx, 872, 226, 42)


def draw_fleka(ctx, frame="rest"):
    fleka_shadow(ctx, frame)
    fleka_figure(ctx, frame)
    fleka_deco(ctx, frame)


# Fleka's images by frame. In lessons he is one of the cast, so he has their frames; the big Fleka also cheers and loves.
FLEKA_IMAGES = {"Fleka": "rest", "FlekaBlink": "blink", "FlekaTalk": "talk", "FlekaOh": "oh", "FlekaIdle": "idle", "FlekaThink": "think",
                "FlekaHappy": "happy", "FlekaHappy2": "happy2", "FlekaOops": "oops", "FlekaCheer": "cheer", "FlekaCheer2": "cheer2",
                "FlekaLove": "love", "FlekaLove2": "love2"}


RIM = hex_rgb(0xD6DEE5)


def render_square(path, shadow, figure, deco, mood, size_px, canvas=1024, rim=0):
    """Shadow, figure and decorations; rim puts a light edge round the figure, for white Fleka."""
    from PIL import Image, ImageFilter
    big = size_px * (4 if size_px < 300 else 2) if rim else size_px  # the edge is made of pixels, so make it large and shrink it

    def layer(draw):
        surface = cairo.ImageSurface(cairo.FORMAT_ARGB32, big, big)
        ctx = cairo.Context(surface)
        ctx.scale(big / canvas, big / canvas)
        if draw:
            draw(ctx, mood)
        buf = io.BytesIO()
        surface.write_to_png(buf)
        buf.seek(0)
        return Image.open(buf).convert("RGBA")

    fig = layer(figure)
    out = layer(shadow)
    if rim:
        # Blurred by its own width and cut at one sigma, an outline grows by that width and stays round.
        width = rim * big / canvas
        grown = fig.getchannel("A").filter(ImageFilter.GaussianBlur(width)).point(lambda a: 255 if a > 40 else 0)
        edge = Image.new("RGBA", fig.size, tuple(int(v * 255) for v in RIM) + (0,))
        edge.putalpha(grown.filter(ImageFilter.GaussianBlur(1)))
        out.alpha_composite(edge)
    out.alpha_composite(fig)
    out.alpha_composite(layer(deco))
    if big != size_px:
        out = out.convert("RGBa").resize((size_px, size_px), Image.LANCZOS).convert("RGBA")
    out.save(path)


# ---------------------------------------------------------------- icons (200 x 200)
#
# Like the cast: a few big flat blocks, one darker tone at most, nothing that disappears at 26 points. Where an icon can be
# off (no practice yet, no freezes, no more towns), the app shows its outline in grey, so the outline has to say what it is.

BLUE, BLUE_SH = hex_rgb(0x1CB0F6), hex_rgb(0x1494D2)
RED = hex_rgb(0xF1413B)
NAVY = hex_rgb(0x24508F)
PALE = hex_rgb(0xE2EAF3)
STEEL = hex_rgb(0xA5B6C4)
BEAM = hex_rgb(0xFFE07A)
WOOD, WOOD_SH, WOOD_IN = hex_rgb(0xD0793A), hex_rgb(0xAF5E28), hex_rgb(0x7A3F1C)
LID = hex_rgb(0xE8954F)
GEM, GEM_SH = hex_rgb(0x58C4EE), hex_rgb(0x2B93C9)
VIOLET, VIOLET_SH = hex_rgb(0x9268EC), hex_rgb(0x744BD0)
ORANGE, YELLOW = hex_rgb(0xFF8A1F), hex_rgb(0xFFC931)


def anchor(ctx, x, y, s, rgb):
    pill(ctx, rgb, x, y - 11 * s, x, y + 12 * s, 5 * s)
    pill(ctx, rgb, x - 7 * s, y - 6 * s, x + 7 * s, y - 6 * s, 4.6 * s)
    curve(ctx, rgb, 5 * s, (x - 12 * s, y + 3 * s), (x - 10 * s, y + 15 * s, x + 10 * s, y + 15 * s, x + 12 * s, y + 3 * s))


def icon_lighthouse(ctx, mood=None):
    """The journey: a lighthouse in the waves."""
    poly(ctx, [(104, 50), (190, 24), (190, 78)])
    fill(ctx, BEAM)
    poly(ctx, [(96, 50), (10, 24), (10, 78)])
    fill(ctx, BEAM)
    tower = [(70, 82, 0), (130, 82, 0), (146, 184, 0), (54, 184, 0)]
    block(ctx, PALE, *tower)
    with inside(ctx, *tower):
        for y in (82, 136):
            ctx.rectangle(0, y, 200, 27)
            fill(ctx, RED)
    block(ctx, GOLD, (78, 34, 4), (122, 34, 4), (122, 74, 4), (78, 74, 4))
    block(ctx, NAVY, (72, 40, 6), (82, 10, 24), (118, 10, 24), (128, 40, 6))
    block(ctx, NAVY, (58, 68, 8), (142, 68, 8), (142, 86, 8), (58, 86, 8))
    # Three waves.
    ctx.move_to(12, 192)
    ctx.line_to(12, 168)
    for x in (12, 70, 128):
        ctx.curve_to(x + 14, 150, x + 44, 150, x + 58, 168)
    ctx.line_to(186, 184)
    ctx.curve_to(186, 190, 182, 192, 176, 192)
    ctx.close_path()
    fill(ctx, BLUE)


def icon_dumbbell(ctx, mood=None):
    """Practice."""
    with turned(ctx, 100, 100, -38):
        pill(ctx, STEEL, 40, 100, 160, 100, 24)
        for side in (-1, 1):
            block(ctx, VIOLET, *(corner(100 + side * 62, 100, w, h, 13) for w, h in ((-17, -58), (17, -58), (17, 58), (-17, 58))))
            block(ctx, VIOLET_SH, *(corner(100 + side * 88, 100, w, h, 10) for w, h in ((-12, -38), (12, -38), (12, 38), (-12, 38))))


def corner(x, y, w, h, r):
    return x + w, y + h, r


def chest_front(ctx):
    """The box itself, with its straps and the captain's anchor on the lock."""
    box = [(20, 98, 8), (180, 98, 8), (172, 184, 18), (28, 184, 18)]
    block(ctx, WOOD, *box)
    with inside(ctx, *box):
        ctx.rectangle(0, 150, 200, 40)
        fill(ctx, WOOD_SH)
        for x in (42, 138):
            ctx.rectangle(x, 90, 20, 100)
            fill(ctx, GOLD)


def chest_lock(ctx, y=100):
    block(ctx, GOLD_SH, (74, y - 22, 12), (126, y - 22, 12), (126, y + 34, 16), (74, y + 34, 16))
    block(ctx, GOLD, (74, y - 24, 12), (126, y - 24, 12), (126, y + 26, 16), (74, y + 26, 16))
    anchor(ctx, 100, y, 1.25, WOOD_IN)


def icon_chest(ctx, mood=None):
    chest_front(ctx)
    lid = [(14, 100, 8), (22, 34, 40), (178, 34, 40), (186, 100, 8)]
    block(ctx, LID, *lid)
    with inside(ctx, *lid):
        for x in (42, 138):
            ctx.rectangle(x, 20, 20, 90)
            fill(ctx, GOLD)
    ctx.rectangle(18, 98, 164, 7)
    fill(ctx, WOOD_IN)
    chest_lock(ctx)


def icon_chest_ajar(ctx, mood=None):
    """Between closed and open: the lid lifts and light gets out."""
    block(ctx, WOOD_IN, (22, 76, 8), (178, 62, 8), (180, 110, 0), (20, 110, 0))
    block(ctx, YELLOW, (28, 90, 12), (172, 84, 12), (174, 110, 0), (26, 110, 0))
    chest_front(ctx)
    with turned(ctx, 20, 92, -9, dy=-8):
        lid = [(14, 92, 8), (22, 28, 40), (178, 28, 40), (186, 92, 8)]
        block(ctx, LID, *lid)
        with inside(ctx, *lid):
            for x in (42, 138):
                ctx.rectangle(x, 20, 20, 90)
                fill(ctx, GOLD)
    chest_lock(ctx, 118)


def icon_chest_open(ctx, mood=None):
    """Full of gold, a gem, and somebody's bone."""
    block(ctx, LID, (24, 84, 8), (34, 14, 34), (166, 14, 34), (176, 84, 8))
    block(ctx, WOOD_IN, (38, 90, 4), (46, 28, 22), (154, 28, 22), (162, 90, 4))
    # The bone, the gem and the gold.
    with turned(ctx, 66, 74, -28):
        pill(ctx, PALE, 66, 52, 66, 100, 13)
        for dx in (-8, 8):
            disc(ctx, PALE, 66 + dx, 48, 10)
    block(ctx, GEM, (104, 60, 3), (118, 44, 4), (142, 44, 4), (156, 60, 3), (130, 94, 5))
    poly(ctx, [(130, 94), (130, 60), (156, 60)])
    fill(ctx, GEM_SH)
    for x, y in ((52, 98), (148, 98), (84, 90), (116, 92), (100, 100)):
        disc(ctx, GOLD_SH, x, y + 4, 21, 17)
        disc(ctx, YELLOW, x, y, 21, 17)
    chest_front(ctx)
    chest_lock(ctx, 118)
    sparkle(ctx, 14, 30, 15)
    sparkle(ctx, 187, 22, 18)
    sparkle(ctx, 190, 66, 10)


def icon_flag(ctx, mood=None):
    """Croatia: the tricolour with the chequered shield, big enough to count the squares."""
    field = [(8, 34, 30), (192, 34, 30), (192, 166, 30), (8, 166, 30)]
    with inside(ctx, *field):
        for y, rgb in ((34, RED), (78, PALE), (122, NAVY)):
            ctx.rectangle(0, y, 200, 45)
            fill(ctx, rgb)
    for grow, rgb in ((6, WHITE), (0, RED)):
        shield = [(64 - grow, 54 - grow, 4 + grow), (136 + grow, 54 - grow, 4 + grow), (136 + grow, 116, 34 + grow),
                  (100, 150 + grow, 14 + grow), (64 - grow, 116, 34 + grow)]
        block(ctx, rgb, *shield)
    with inside(ctx, *shield):
        for row in range(7):
            for col in range(5):
                if (row + col) % 2:
                    ctx.rectangle(64 + 14.4 * col, 54 + 14.4 * row, 14.4, 14.4)
                    fill(ctx, WHITE)


def icon_fleka(ctx, mood=None):
    ctx.save()
    ctx.translate(100, 102)
    ctx.scale(0.226, 0.226)
    ctx.translate(-512, -338)
    fleka_head(ctx, "talk")  # ears down, so the face can be bigger
    ctx.restore()


def flame(ctx, beat):
    """The streak flame. It leans the other way on the second beat."""
    k = 7 * beat
    ctx.move_to(112 + k, 6)
    ctx.curve_to(124 + k, 48, 184, 78, 182, 130)
    ctx.curve_to(180, 172, 146, 196, 100, 196)
    ctx.curve_to(54, 196, 18, 170, 18, 126)
    ctx.curve_to(18, 98, 30, 76, 44 - k, 56 - k)
    ctx.curve_to(52, 74, 60, 84, 74, 88)
    ctx.curve_to(72, 54, 86, 26, 112 + k, 6)
    ctx.close_path()
    fill(ctx, ORANGE)
    ctx.move_to(108 - k, 82)
    ctx.curve_to(116, 108, 148, 118, 146, 150)
    ctx.curve_to(144, 176, 124, 188, 100, 188)
    ctx.curve_to(76, 188, 54, 176, 54, 150)
    ctx.curve_to(54, 134, 60, 124, 68 + k, 112)
    ctx.curve_to(74, 122, 80, 126, 88, 128)
    ctx.curve_to(88, 110, 94, 96, 108 - k, 82)
    ctx.close_path()
    fill(ctx, YELLOW)


def icon_flame(ctx, mood=None):
    flame(ctx, 0)


def flame_face(beat):
    """The same flame with a face, for where it is big: two frames that flicker."""
    def draw(ctx, mood=None):
        flame(ctx, beat)
        for x, r in ((86, 13), (114, 13)):
            eye(ctx, x, 142, r, (0.16, 0.1), pupil=1.15)
        grin(ctx, 100, 160, 12, 12, 0, teeth=False)
    return draw


def icon_freeze(ctx, mood=None):
    """A streak freeze: a fat snowflake."""
    for i in range(6):
        with turned(ctx, 100, 100, 60 * i):
            pill(ctx, GEM, 100, 100, 100, 18, 21)
            for side in (-1, 1):
                pill(ctx, GEM, 100, 58, 100 + side * 25, 36, 16)
    block(ctx, GEM_SH, *((100 + 27 * math.sin(math.radians(60 * i + 30)), 100 - 27 * math.cos(math.radians(60 * i + 30)), 5) for i in range(6)))


# Icon by name: how it is drawn and how many points wide it is stored.
ICONS = {"TabJourney": (icon_lighthouse, 40), "TabPractice": (icon_dumbbell, 40), "TabQuests": (icon_chest, 40), "TabMe": (icon_fleka, 40),
         "FlagHR": (icon_flag, 40), "Freeze": (icon_freeze, 40), "Flame": (icon_flame, 40),
         "FlameFace": (flame_face(0), 160), "FlameFace2": (flame_face(1), 160),
         "Chest": (icon_chest, 150), "ChestAjar": (icon_chest_ajar, 150), "ChestOpen": (icon_chest_open, 150)}


# ---------------------------------------------------------------- widgets (1024 x 620, the bottom edge is the widget's)
#
# Fleka peeks over the bottom of the widget. Each mood is one picture; StreakWidget.Mood picks it.

WIDGET_IMAGES = {"WidgetCalm": "w_calm", "WidgetNudge": "w_beg", "WidgetUrgent": "w_worried", "WidgetLast": "w_howl",
                 "WidgetDone": "w_done", "WidgetFrozen": "w_frozen", "WidgetAsleep": "w_asleep", "WidgetRead": "w_read"}
ICE, ICE_EDGE = hex_rgb(0xBDEBFF), hex_rgb(0xF2FCFF)


def edge_paw(ctx, x, y, degrees=0.0):
    """A paw hooked over the edge, with a grey rim so it shows against his white head."""
    with turned(ctx, x, y, degrees):
        disc(ctx, F_SHADE, x, y, 82, 70)
        disc(ctx, F_WHITE, x, y + 4, 70, 60)
        for dx in (-24, 24):
            pill(ctx, F_SHADE, x + dx, y - 26, x + dx, y + 8, 11)


def draw_widget(ctx, frame):
    f = FLEKA_FRAMES[frame]
    with turned(ctx, dy=8):
        with turned(ctx, 512, 600, f["tilt"]):
            fleka_head(ctx, frame)
    if frame == "w_beg":  # both paws together under his chin
        edge_paw(ctx, 430, 596, 8)
        edge_paw(ctx, 594, 596, -8)
    elif frame == "w_done":  # both paws up
        edge_paw(ctx, 148, 430, -30)
        edge_paw(ctx, 876, 430, 30)
        for x, y, r in ((92, 150, 50), (930, 110, 62), (60, 560, 30), (962, 570, 34)):
            sparkle(ctx, x, y, r)
    elif frame != "w_asleep":
        edge_paw(ctx, 268, 594, 6)
        edge_paw(ctx, 756, 594, -6)
    if frame == "w_worried":
        drop(ctx, 884, 190, 56)
    elif frame == "w_howl":  # a crescent moon and his howl
        ctx.arc(116, 138, 70, math.radians(62), math.radians(298))
        ctx.curve_to(96, 104, 96, 172, 149, 200)
        ctx.close_path()
        fill(ctx, GOLD)
        for r in (46, 92):
            ctx.arc(866, 300, r, math.radians(-52), math.radians(16))
            stroke(ctx, WHITE, 18, 0.85)
    elif frame == "w_asleep":
        for x, y, s in ((820, 252, 46), (890, 160, 62), (936, 40, 80)):
            snore(ctx, x, y, s, WHITE)
        edge_paw(ctx, 300, 600, 14)
        edge_paw(ctx, 724, 600, -4)
    elif frame == "w_frozen":  # stuck in a block of ice
        rrect(ctx, 150, 26, 724, 640, 70)
        ctx.set_source_rgba(*ICE, 0.34)
        ctx.fill_preserve()
        stroke(ctx, ICE_EDGE, 16, 0.9)
        pill(ctx, ICE_EDGE, 196, 118, 262, 66, 24)
        pill(ctx, ICE_EDGE, 196, 206, 232, 176, 24)
        for x, y, r in ((74, 190, 46), (952, 330, 40), (70, 470, 28)):
            for i in range(3):
                a = math.radians(60 * i + 15)
                pill(ctx, ICE_EDGE, x - r * math.cos(a), y - r * math.sin(a), x + r * math.cos(a), y + r * math.sin(a), 13)


def render_widget(path, frame, width=540):
    height = width * 620 // 1024
    surface = cairo.ImageSurface(cairo.FORMAT_ARGB32, width, height)
    ctx = cairo.Context(surface)
    ctx.scale(width / 1024, height / 620)
    draw_widget(ctx, frame)
    surface.write_to_png(path)


def widgets(assets):
    """The widget extension has a catalog of its own, so it doesn't carry the whole app's art."""
    os.makedirs(assets, exist_ok=True)
    for name, frame in WIDGET_IMAGES.items():
        imageset(assets, name, lambda path, scale, frame=frame: render_widget(path, frame), scales=(None,))
    imageset(assets, "WidgetFlame", lambda path, scale: render_square(
        path, None, icon_flame, None, None, 40 * scale, canvas=200), scales=(3,))
    with open(os.path.join(assets, "Contents.json"), "w") as f:
        json.dump({"info": {"author": "xcode", "version": 1}}, f, indent=2)
    print("drew", ", ".join(list(WIDGET_IMAGES) + ["WidgetFlame"]))


# ---------------------------------------------------------------- output

def render_cast(path, draw, frame, width_pt, scale):
    w, h = width_pt * scale, int(width_pt * scale * 720 / 600)
    surface = cairo.ImageSurface(cairo.FORMAT_ARGB32, w, h)
    ctx = cairo.Context(surface)
    ctx.scale(w / 600, h / 720)
    draw(ctx, frame)
    surface.write_to_png(path)


def render_app_icon(path):
    size = 1024
    surface = cairo.ImageSurface(cairo.FORMAT_RGB24, size, size)
    ctx = cairo.Context(surface)
    ctx.set_source_rgb(*BLUE)
    ctx.paint()
    # Fleka having a swim: his head, then two flat waves over his chin.
    ctx.save()
    ctx.translate(512, 588)
    ctx.scale(1.1, 1.1)
    ctx.translate(-512, -392)
    fleka_head(ctx, "happy")
    ctx.restore()
    for top, rgb, phase in ((812, BLUE_SH, 0.0), (900, hex_rgb(0x117CB0), 1.7)):
        ctx.move_to(0, size)
        ctx.line_to(0, top)
        for x in range(0, size + 1, 8):
            ctx.line_to(x, top + 18 * math.sin(x / size * 2.5 * 2 * math.pi + phase))
        ctx.line_to(size, size)
        ctx.close_path()
        fill(ctx, rgb)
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
    if sys.argv[1] == "--widgets":
        widgets(sys.argv[2])
        return
    assets = sys.argv[1]
    icon_dir = os.path.join(assets, "AppIcon.appiconset")
    os.makedirs(icon_dir, exist_ok=True)
    render_app_icon(os.path.join(icon_dir, "AppIcon-1024.png"))
    with open(os.path.join(icon_dir, "Contents.json"), "w") as f:
        json.dump({"images": [{"filename": "AppIcon-1024.png", "idiom": "universal",
                               "platform": "ios", "size": "1024x1024"}],
                   "info": {"author": "xcode", "version": 1}}, f, indent=2)
    # Fleka: one 640 px image per frame, sharp at the 210 pt he has after a lesson.
    for name, frame in FLEKA_IMAGES.items():
        imageset(assets, name, lambda path, scale, frame=frame: render_square(
            path, fleka_shadow, fleka_figure, fleka_deco, frame, 640, rim=9), scales=(None,))
    # Launch screen: Fleka at 150 pt.
    imageset(assets, "LaunchMascot", lambda path, scale: render_square(
        path, fleka_shadow, fleka_figure, None, "rest", 150 * scale, rim=9), scales=(2, 3))
    colorset(os.path.join(assets, "LaunchBackground.colorset"), WHITE, hex_rgb(0x131F24))
    # The cast at 150 pt wide, sharp up to the 176 pt height they have on the path.
    for base, draw in CAST_DRAW.items():
        for suffix, frame in CAST_FRAMES.items():
            imageset(assets, base + suffix, lambda path, scale, draw=draw, frame=frame: render_cast(path, draw, frame, 150, scale))
    for name, (draw, size) in ICONS.items():
        rim = 4 if name == "TabMe" else 0
        imageset(assets, name, lambda path, scale, draw=draw, size=size, rim=rim: render_square(
            path, None, draw, None, None, size * scale, canvas=200, rim=rim))
    with open(os.path.join(assets, "Contents.json"), "w") as f:
        json.dump({"info": {"author": "xcode", "version": 1}}, f, indent=2)
    print("drew", ", ".join(list(FLEKA_IMAGES) + [b + s for b in CAST_DRAW for s in CAST_FRAMES] + list(ICONS)))


if __name__ == "__main__":
    main()

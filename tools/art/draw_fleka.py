#!/usr/bin/env python3
"""Draw Fleka, the Dalmatian mascot, the cast who speak the lessons, the icons and the app icon.

Usage: python3 -I tools/art/draw_fleka.py <assets.xcassets dir>
Writes Fleka.imageset (neutral), FlekaHappy, FlekaOops and FlekaCheer image sets (transparent),
LaunchMascot.imageset and the LaunchBackground colour for the launch screen,
and AppIcon.appiconset/AppIcon-1024.png (opaque): Fleka in a captain's cap over the Adriatic.
Needs: pip install cairocffi
"""
import json
import math
import os
import sys

import cairocffi as cairo

INK = (0.118, 0.118, 0.141)
WHITE = (1, 1, 1)
CREAM = (0.98, 0.972, 0.953)
SHADE = (0.91, 0.91, 0.89)
RED = (0.898, 0.145, 0.165)
PINK = (1.0, 0.478, 0.565)
def hex_rgb(value):
    return tuple(((value >> shift) & 0xFF) / 255 for shift in (16, 8, 0))


SEA = hex_rgb(0x0E5A8A)
SEA_DARK = hex_rgb(0x0A4167)
WATER = hex_rgb(0x3FA9E0)
FOAM = hex_rgb(0xD7ECF6)
SUN = hex_rgb(0xF2B33D)
SAND_LIGHT = hex_rgb(0xF7F1E6)
SAND_DARK = hex_rgb(0x0B1A24)
MOODS = {"neutral": "Fleka", "happy": "FlekaHappy", "oops": "FlekaOops", "cheer": "FlekaCheer"}


def ellipse(ctx, cx, cy, rx, ry, angle=0.0):
    ctx.save()
    ctx.translate(cx, cy)
    ctx.rotate(angle)
    ctx.scale(rx, ry)
    ctx.arc(0, 0, 1, 0, 2 * math.pi)
    ctx.restore()


def fill(ctx, rgb, alpha=1.0):
    ctx.set_source_rgba(*rgb, alpha)
    ctx.fill()


def sparkle(ctx, cx, cy, r):
    ctx.move_to(cx, cy - r)
    for k in range(1, 8):
        angle = k * math.pi / 4
        radius = r if k % 2 == 0 else r * 0.28
        ctx.line_to(cx + radius * math.sin(angle), cy - radius * math.cos(angle))
    ctx.close_path()
    fill(ctx, SUN)


def draw_dog(ctx, mood="neutral"):
    happy = mood in ("happy", "cheer")
    # Ears, behind the head, tilted outwards.
    ellipse(ctx, 282, 470, 92, 185, math.radians(18)); fill(ctx, INK)
    ellipse(ctx, 742, 470, 92, 185, math.radians(-18)); fill(ctx, INK)

    # Collar: a curved band of red and white checks, the Croatian šahovnica.
    ctx.save()
    steps = 60
    outer = [(512 + 236 * math.cos(math.radians(a)), 700 + 118 * math.sin(math.radians(a)))
             for a in (15 + 150 * k / steps for k in range(steps + 1))]
    inner = [(512 + 214 * math.cos(math.radians(a)), 690 + 82 * math.sin(math.radians(a)))
             for a in (15 + 150 * k / steps for k in range(steps, -1, -1))]
    ctx.move_to(*outer[0])
    for p in outer[1:] + inner:
        ctx.line_to(*p)
    ctx.close_path()
    ctx.clip()
    size = 30
    for i in range(-2, 36):
        for j in range(-2, 10):
            ctx.rectangle(240 + i * size, 690 + j * size, size, size)
            fill(ctx, RED if (i + j) % 2 == 0 else WHITE)
    ctx.restore()

    # Head with a soft shadow on the lower half.
    ellipse(ctx, 512, 500, 262, 252); fill(ctx, WHITE)
    ctx.save()
    ellipse(ctx, 512, 500, 262, 252)
    ctx.clip()
    ellipse(ctx, 512, 760, 330, 140); fill(ctx, SHADE)
    ctx.restore()
    ellipse(ctx, 512, 640, 172, 122); fill(ctx, CREAM)

    # Spots, including a patch around the left eye.
    for cx, cy, r in [(372, 318, 36), (648, 292, 26), (716, 440, 28), (318, 560, 22),
                      (600, 360, 15), (452, 242, 18)]:
        ellipse(ctx, cx, cy, r, r * 0.9); fill(ctx, INK)
    ellipse(ctx, 404, 458, 88, 80, math.radians(-20)); fill(ctx, INK)

    # Eyes: white with an outline, big pupils looking slightly inwards; closed happy arcs when pleased.
    for ex in (418, 606):
        on_patch = ex < 512
        if happy:
            ctx.set_source_rgb(*(WHITE if on_patch else INK))
            ctx.set_line_width(16)
            ctx.set_line_cap(cairo.LINE_CAP_ROUND)
            ctx.arc(ex, 500, 40, math.pi * 1.12, math.pi * 1.88)
            ctx.stroke()
            continue
        ellipse(ctx, ex, 474, 50, 52); fill(ctx, WHITE)
        ellipse(ctx, ex, 474, 50, 52)
        ctx.set_source_rgb(*INK)
        ctx.set_line_width(7)
        ctx.stroke()
        if mood == "oops":
            ellipse(ctx, ex, 470, 22, 24); fill(ctx, INK)
            ellipse(ctx, ex - 4, 462, 8, 8); fill(ctx, WHITE)
            # Raised eyebrows.
            ctx.set_source_rgb(*INK)
            ctx.set_line_width(13)
            ctx.set_line_cap(cairo.LINE_CAP_ROUND)
            if on_patch:
                ctx.move_to(366, 362); ctx.curve_to(386, 342, 432, 338, 452, 350)
            else:
                ctx.move_to(566, 380); ctx.curve_to(586, 368, 632, 372, 652, 392)
            ctx.stroke()
        else:
            ellipse(ctx, ex + (9 if ex < 512 else -9), 484, 33, 36); fill(ctx, INK)
            ellipse(ctx, ex - 4, 468, 11, 11); fill(ctx, WHITE)

    # Cheeks.
    for cx in (352, 672):
        ellipse(ctx, cx, 600, 32, 24); fill(ctx, PINK, 0.35)

    # Mouth, by mood, then the nose on top.
    ctx.set_line_cap(cairo.LINE_CAP_ROUND)
    if happy:
        ctx.move_to(438, 650)
        ctx.curve_to(450, 760, 574, 760, 586, 650)
        ctx.close_path()
        fill(ctx, INK)
        ctx.save()
        ctx.move_to(438, 650)
        ctx.curve_to(450, 760, 574, 760, 586, 650)
        ctx.close_path()
        ctx.clip()
        ellipse(ctx, 512, 736, 52, 34); fill(ctx, PINK)
        ctx.restore()
    elif mood == "oops":
        ellipse(ctx, 512, 684, 24, 28); fill(ctx, INK)
    else:
        ellipse(ctx, 512, 708, 34, 42); fill(ctx, PINK)
        ctx.set_source_rgb(*INK)
        ctx.set_line_width(12)
        ctx.move_to(512, 626)
        ctx.line_to(512, 664)
        ctx.move_to(512, 664)
        ctx.curve_to(504, 690, 454, 698, 432, 668)
        ctx.move_to(512, 664)
        ctx.curve_to(520, 690, 570, 698, 592, 668)
        ctx.stroke()
    ellipse(ctx, 512, 590, 58, 40); fill(ctx, INK)
    ellipse(ctx, 494, 578, 16, 9); fill(ctx, WHITE, 0.8)
    draw_cap(ctx)
    if mood == "cheer":
        for cx, cy, r in [(150, 260, 70), (880, 230, 58), (110, 640, 46), (915, 620, 64)]:
            sparkle(ctx, cx, cy, r)


def draw_cap(ctx):
    """A captain's cap, tilted a little: white crown, sea-blue band, black peak, gold anchor badge."""
    ctx.save()
    ctx.translate(520, 250)
    ctx.rotate(math.radians(-7))
    ctx.set_line_join(cairo.LINE_JOIN_ROUND)
    # Crown.
    ctx.move_to(-150, 22)
    ctx.curve_to(-176, -40, -150, -96, -60, -104)
    ctx.curve_to(10, -110, 120, -106, 160, -70)
    ctx.curve_to(186, -44, 170, 0, 150, 22)
    ctx.close_path()
    ctx.set_source_rgb(*WHITE)
    ctx.fill_preserve()
    ctx.set_source_rgb(*INK)
    ctx.set_line_width(11)
    ctx.stroke()
    # Band.
    ctx.move_to(-152, 8)
    ctx.curve_to(-60, 26, 60, 26, 152, 8)
    ctx.line_to(152, 46)
    ctx.curve_to(60, 64, -60, 64, -152, 46)
    ctx.close_path()
    ctx.set_source_rgb(*SEA)
    ctx.fill_preserve()
    ctx.set_source_rgb(*INK)
    ctx.set_line_width(11)
    ctx.stroke()
    # Peak.
    ctx.move_to(-140, 50)
    ctx.curve_to(-70, 104, 90, 104, 160, 46)
    ctx.curve_to(80, 70, -60, 72, -140, 50)
    ctx.close_path()
    ctx.set_source_rgb(*INK)
    ctx.fill()
    # Badge with an anchor.
    ellipse(ctx, 0, -34, 40, 36); fill(ctx, SUN)
    ellipse(ctx, 0, -34, 40, 36)
    ctx.set_source_rgb(*INK)
    ctx.set_line_width(7)
    ctx.stroke()
    ctx.set_source_rgb(*SEA_DARK)
    ctx.set_line_width(7)
    ctx.set_line_cap(cairo.LINE_CAP_ROUND)
    ctx.move_to(0, -56); ctx.line_to(0, -14)
    ctx.move_to(-13, -46); ctx.line_to(13, -46)
    ctx.stroke()
    ctx.arc(0, -30, 17, math.radians(20), math.radians(160))
    ctx.stroke()
    ctx.restore()


def waves(ctx, top, color, amplitude, phase, alpha=1.0):
    ctx.move_to(0, 1024)
    ctx.line_to(0, top)
    for x in range(0, 1025, 8):
        ctx.line_to(x, top + amplitude * math.sin((x / 1024) * 2.5 * 2 * math.pi + phase))
    ctx.line_to(1024, 1024)
    ctx.close_path()
    fill(ctx, color, alpha)


def render(path, background, mood="neutral", size=1024):
    surface = cairo.ImageSurface(cairo.FORMAT_RGB24 if background else cairo.FORMAT_ARGB32, size, size)
    ctx = cairo.Context(surface)
    ctx.scale(size / 1024, size / 1024)
    if background:
        ctx.set_source_rgb(*SEA)
        ctx.paint()
        ellipse(ctx, 800, 210, 120, 120); fill(ctx, SUN)
        ctx.save()
        ctx.translate(512, 470)
        ctx.scale(0.8, 0.8)
        ctx.translate(-512, -512)
        draw_dog(ctx, mood)
        ctx.restore()
        waves(ctx, 838, WATER, 16, 0.0)
        waves(ctx, 900, FOAM, 14, 1.9)
    else:
        draw_dog(ctx, mood)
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


# ---------------------------------------------------------------------------------------------
# The cast: original characters who say the lesson sentences, drawn in Fleka's style (flat
# colours, ink outlines). Each is an upper-body portrait on a 600 x 720 canvas.

SKIN_LIGHT = hex_rgb(0xF3C9A6)
SKIN_TAN = hex_rgb(0xDDA27B)
SKIN_ROSE = hex_rgb(0xF1C6A8)
NAVY = hex_rgb(0x274472)
MOUTH = hex_rgb(0x8E2A2A)
OUTLINE = 13


def outline(ctx, width=OUTLINE):
    ctx.set_source_rgb(*INK)
    ctx.set_line_width(width)
    ctx.set_line_join(cairo.LINE_JOIN_ROUND)
    ctx.set_line_cap(cairo.LINE_CAP_ROUND)
    ctx.stroke()


def filled(ctx, rgb, width=OUTLINE):
    ctx.set_source_rgb(*rgb)
    ctx.fill_preserve()
    outline(ctx, width)


def torso(ctx, left=110, right=490, shoulder=545, top=515):
    mid = (left + right) / 2
    ctx.move_to(left - 15, 740)
    ctx.line_to(left, 610)
    ctx.curve_to(left + 8, shoulder, left + 70, top + 8, mid, top)
    ctx.curve_to(right - 70, top + 8, right - 8, shoulder, right, 610)
    ctx.line_to(right + 15, 740)
    ctx.close_path()


def open_smile(ctx, cx, cy, rx, ry):
    ctx.move_to(cx - rx, cy)
    ctx.curve_to(cx - rx, cy + ry * 1.3, cx + rx, cy + ry * 1.3, cx + rx, cy)
    ctx.close_path()
    ctx.save()
    ctx.clip_preserve()
    ctx.set_source_rgb(*MOUTH)
    ctx.fill_preserve()
    ellipse(ctx, cx, cy + ry * 0.95, rx * 0.55, ry * 0.45); fill(ctx, PINK)
    ctx.rectangle(cx - rx, cy - 2, rx * 2, ry * 0.32); fill(ctx, WHITE)
    ctx.restore()
    ctx.move_to(cx - rx, cy)
    ctx.curve_to(cx - rx, cy + ry * 1.3, cx + rx, cy + ry * 1.3, cx + rx, cy)
    ctx.close_path()
    outline(ctx, 9)


def eye(ctx, cx, cy, look=6):
    ellipse(ctx, cx, cy, 29, 33)
    filled(ctx, WHITE, 8)
    ellipse(ctx, cx + look, cy + 6, 14, 16); fill(ctx, INK)
    ellipse(ctx, cx + look + 5, cy + 1, 4.5, 4.5); fill(ctx, WHITE)


def brow(ctx, x0, y0, x1, y1, bend=-10, width=10):
    ctx.move_to(x0, y0)
    ctx.curve_to(x0 + (x1 - x0) * 0.3, y0 + bend, x0 + (x1 - x0) * 0.7, y1 + bend, x1, y1)
    outline(ctx, width)


def cheeks(ctx, y=392, spread=78):
    ellipse(ctx, 300 - spread, y, 26, 15); fill(ctx, PINK, 0.45)
    ellipse(ctx, 300 + spread, y, 26, 15); fill(ctx, PINK, 0.45)


def draw_ana(ctx):
    hair = hex_rgb(0x4A2C2A)
    # Bun and hair behind the head.
    ellipse(ctx, 300, 142, 62, 58); filled(ctx, hair)
    ctx.move_to(128, 470)
    ctx.curve_to(110, 300, 160, 170, 300, 165)
    ctx.curve_to(440, 170, 490, 300, 472, 470)
    ctx.curve_to(420, 490, 180, 490, 128, 470)
    ctx.close_path()
    filled(ctx, hair)
    # Neck and a Breton top: white with navy stripes.
    ctx.rectangle(262, 455, 76, 80); filled(ctx, SKIN_LIGHT)
    torso(ctx)
    ctx.save()
    ctx.clip_preserve()
    ctx.set_source_rgb(*WHITE)
    ctx.fill()
    for y in range(560, 740, 44):
        ctx.rectangle(0, y, 600, 20); fill(ctx, NAVY)
    ctx.restore()
    torso(ctx); outline(ctx)
    ctx.move_to(255, 520); ctx.curve_to(270, 552, 330, 552, 345, 520); outline(ctx, 9)
    # Face.
    ellipse(ctx, 300, 330, 132, 146); filled(ctx, SKIN_LIGHT)
    # Fringe.
    ctx.move_to(170, 320)
    ctx.curve_to(160, 205, 230, 178, 300, 178)
    ctx.curve_to(372, 178, 442, 205, 430, 320)
    ctx.curve_to(420, 262, 372, 246, 318, 256)
    ctx.curve_to(270, 236, 205, 250, 170, 320)
    ctx.close_path()
    filled(ctx, hair)
    eye(ctx, 250, 338)
    eye(ctx, 352, 338)
    brow(ctx, 222, 290, 272, 286)
    brow(ctx, 330, 286, 380, 290)
    ctx.move_to(298, 362); ctx.curve_to(290, 380, 296, 390, 308, 388); outline(ctx, 8)
    cheeks(ctx)
    open_smile(ctx, 300, 414, 38, 24)
    # Small gold earrings.
    ellipse(ctx, 168, 392, 10, 10); filled(ctx, SUN, 6)
    ellipse(ctx, 432, 392, 10, 10); filled(ctx, SUN, 6)


def draw_ivan(ctx):
    coat = hex_rgb(0xF6C431)
    beard = hex_rgb(0x3B2A25)
    hat = hex_rgb(0x2E4A7A)
    cuff = hex_rgb(0x3D5E96)
    # Yellow raincoat with a collar and buttons.
    torso(ctx, 95, 505, 545, 512)
    filled(ctx, coat)
    ctx.move_to(225, 510); ctx.line_to(300, 600); ctx.line_to(375, 510); outline(ctx, 10)
    for y in (640, 700):
        ellipse(ctx, 300, y, 11, 11); filled(ctx, hex_rgb(0xC9961B), 6)
    # Face.
    ellipse(ctx, 300, 330, 136, 146); filled(ctx, SKIN_TAN)
    ellipse(ctx, 166, 340, 22, 32); filled(ctx, SKIN_TAN)
    ellipse(ctx, 434, 340, 22, 32); filled(ctx, SKIN_TAN)
    # Beard over the lower face.
    ctx.move_to(166, 340)
    ctx.curve_to(170, 470, 240, 505, 300, 505)
    ctx.curve_to(360, 505, 430, 470, 434, 340)
    ctx.curve_to(410, 380, 380, 392, 300, 390)
    ctx.curve_to(220, 392, 190, 380, 166, 340)
    ctx.close_path()
    filled(ctx, beard)
    # Fisherman's beanie.
    ctx.move_to(160, 280)
    ctx.curve_to(150, 150, 230, 118, 300, 118)
    ctx.curve_to(370, 118, 450, 150, 440, 280)
    ctx.close_path()
    filled(ctx, hat)
    ctx.move_to(150, 236)
    ctx.curve_to(240, 222, 360, 222, 450, 236)
    ctx.line_to(452, 290)
    ctx.curve_to(360, 276, 240, 276, 148, 290)
    ctx.close_path()
    filled(ctx, cuff)
    for x in range(190, 430, 34):
        ctx.move_to(x, 240); ctx.line_to(x - 4, 280); outline(ctx, 4)
    ellipse(ctx, 300, 104, 30, 26); filled(ctx, cuff)
    eye(ctx, 250, 338, 4)
    eye(ctx, 350, 338, 4)
    brow(ctx, 218, 300, 274, 298, -6, 15)
    brow(ctx, 326, 298, 382, 300, -6, 15)
    ellipse(ctx, 300, 378, 24, 20); filled(ctx, hex_rgb(0xC98B63), 8)
    open_smile(ctx, 300, 425, 34, 22)


def draw_baka(ctx):
    hair = hex_rgb(0xCFD4DC)
    cardigan = hex_rgb(0x7E57C2)
    # Grey curls and a bun behind the head.
    ellipse(ctx, 300, 150, 58, 50); filled(ctx, hair)
    for cx, cy, r in ((170, 300, 58), (430, 300, 58), (190, 220, 60), (410, 220, 60), (300, 190, 80)):
        ellipse(ctx, cx, cy, r, r); filled(ctx, hair)
    # Cardigan with a white collar and buttons.
    ctx.rectangle(264, 455, 72, 80); filled(ctx, SKIN_ROSE)
    torso(ctx, 105, 495, 550, 520)
    filled(ctx, cardigan)
    for side in (-1, 1):
        ctx.move_to(300, 530)
        ctx.curve_to(300 + side * 40, 515, 300 + side * 95, 520, 300 + side * 105, 545)
        ctx.curve_to(300 + side * 90, 590, 300 + side * 30, 590, 300, 560)
        ctx.close_path()
        filled(ctx, WHITE, 9)
    for y in (620, 680):
        ellipse(ctx, 300, y, 10, 10); filled(ctx, WHITE, 6)
    # Face.
    ellipse(ctx, 300, 335, 138, 142); filled(ctx, SKIN_ROSE)
    # Hair line over the forehead.
    ctx.move_to(178, 290)
    ctx.curve_to(190, 215, 250, 200, 300, 205)
    ctx.curve_to(350, 200, 410, 215, 422, 290)
    ctx.curve_to(380, 250, 340, 245, 300, 255)
    ctx.curve_to(260, 245, 220, 250, 178, 290)
    ctx.close_path()
    filled(ctx, hair)
    # Smiling eyes behind round glasses.
    for cx in (248, 352):
        ctx.move_to(cx - 22, 345); ctx.curve_to(cx - 10, 325, cx + 10, 325, cx + 22, 345); outline(ctx, 9)
        ellipse(ctx, cx, 340, 44, 42)
        ctx.set_source_rgba(1, 1, 1, 0.18)
        ctx.fill_preserve()
        outline(ctx, 9)
    ctx.move_to(292, 336); ctx.curve_to(296, 328, 304, 328, 308, 336); outline(ctx, 8)
    ctx.move_to(298, 372); ctx.curve_to(290, 390, 296, 398, 308, 396); outline(ctx, 8)
    cheeks(ctx, 405, 92)
    open_smile(ctx, 300, 428, 32, 20)


CAST = {"CastAna": draw_ana, "CastIvan": draw_ivan, "CastBaka": draw_baka}


def render_cast(path, draw, width_pt=100, scale=3):
    width = width_pt * scale
    height = int(width * 1.2)
    surface = cairo.ImageSurface(cairo.FORMAT_ARGB32, width, height)
    ctx = cairo.Context(surface)
    ctx.scale(width / 600, height / 720)
    draw(ctx)
    surface.write_to_png(path)


# ---------------------------------------------------------------------------------------------
# Icons: the tab bar, the Croatian flag and the quest chest, on a 200 x 200 canvas.

GOLD = hex_rgb(0xFFC800)
GOLD_DARK = hex_rgb(0xD9A300)
WOOD = hex_rgb(0xB46A2E)
WOOD_LIGHT = hex_rgb(0xD48A45)
BLUE = hex_rgb(0x1CB0F6)
BLUE_DARK = hex_rgb(0x1480B8)
HR_RED = hex_rgb(0xD7141A)
HR_BLUE = hex_rgb(0x1E3A8A)


def rounded_rect(ctx, x, y, w, h, r):
    ctx.new_sub_path()
    ctx.arc(x + w - r, y + r, r, -math.pi / 2, 0)
    ctx.arc(x + w - r, y + h - r, r, 0, math.pi / 2)
    ctx.arc(x + r, y + h - r, r, math.pi / 2, math.pi)
    ctx.arc(x + r, y + r, r, math.pi, 3 * math.pi / 2)
    ctx.close_path()


def icon_lighthouse(ctx):
    ellipse(ctx, 100, 178, 78, 16); fill(ctx, BLUE, 0.9)
    # Beams.
    beam = hex_rgb(0xFFE58A)
    ctx.move_to(100, 52); ctx.line_to(22, 34); ctx.line_to(22, 66); ctx.close_path(); fill(ctx, beam)
    ctx.move_to(100, 52); ctx.line_to(178, 34); ctx.line_to(178, 66); ctx.close_path(); fill(ctx, beam)
    # Tower with red bands.
    ctx.move_to(66, 176); ctx.line_to(80, 74); ctx.line_to(120, 74); ctx.line_to(134, 176); ctx.close_path()
    ctx.save()
    ctx.clip_preserve()
    ctx.set_source_rgb(*WHITE)
    ctx.fill()
    for y in (96, 140):
        ctx.rectangle(0, y, 200, 20); fill(ctx, HR_RED)
    ctx.restore()
    ctx.move_to(66, 176); ctx.line_to(80, 74); ctx.line_to(120, 74); ctx.line_to(134, 176); ctx.close_path()
    outline(ctx, 7)
    rounded_rect(ctx, 72, 64, 56, 12, 4); filled(ctx, INK, 7)
    rounded_rect(ctx, 84, 38, 32, 28, 5); filled(ctx, GOLD, 7)
    ctx.move_to(78, 40); ctx.line_to(100, 16); ctx.line_to(122, 40); ctx.close_path(); filled(ctx, HR_RED, 7)
    rounded_rect(ctx, 92, 150, 16, 26, 7); filled(ctx, HR_BLUE, 6)


def icon_dumbbell(ctx):
    rounded_rect(ctx, 44, 90, 112, 20, 8); filled(ctx, hex_rgb(0xA9B4BB), 7)
    for x in (24, 144):
        rounded_rect(ctx, x, 52, 32, 96, 12); filled(ctx, BLUE, 7)
        rounded_rect(ctx, x + 7, 60, 9, 40, 4); fill(ctx, WHITE, 0.45)
    for x in (56, 130):
        rounded_rect(ctx, x, 70, 14, 60, 6); filled(ctx, BLUE_DARK, 7)


def icon_chest(ctx, opened=False):
    if opened:
        # Glow and coins.
        ellipse(ctx, 100, 70, 84, 58); fill(ctx, hex_rgb(0xFFF1B8))
        for angle in range(-150, -20, 26):
            a = math.radians(angle)
            ctx.move_to(100 + 70 * math.cos(a), 80 + 70 * math.sin(a))
            ctx.line_to(100 + 96 * math.cos(a), 80 + 96 * math.sin(a))
            ctx.set_source_rgb(*GOLD); ctx.set_line_width(7); ctx.set_line_cap(cairo.LINE_CAP_ROUND); ctx.stroke()
        ctx.move_to(32, 96); ctx.line_to(48, 30); ctx.line_to(152, 30); ctx.line_to(168, 96); ctx.close_path()
        filled(ctx, WOOD_LIGHT, 7)
        rounded_rect(ctx, 60, 30, 16, 66, 4); filled(ctx, GOLD, 6)
        rounded_rect(ctx, 124, 30, 16, 66, 4); filled(ctx, GOLD, 6)
        for cx, cy in ((80, 98), (100, 90), (120, 98), (92, 104), (110, 104)):
            ellipse(ctx, cx, cy, 14, 9); filled(ctx, GOLD, 5)
    rounded_rect(ctx, 30, 96, 140, 76, 14); filled(ctx, WOOD, 7)
    ctx.move_to(36, 134); ctx.line_to(164, 134); outline(ctx, 5)
    if not opened:
        ctx.move_to(30, 100); ctx.line_to(30, 82)
        ctx.curve_to(30, 40, 170, 40, 170, 82)
        ctx.line_to(170, 100); ctx.close_path()
        filled(ctx, WOOD_LIGHT, 7)
    for x in (58, 126):
        top = 48 if not opened else 96
        rounded_rect(ctx, x, top, 16, 172 - top, 4); filled(ctx, GOLD, 6)
    if not opened:
        rounded_rect(ctx, 86, 84, 28, 34, 7); filled(ctx, GOLD, 6)
        ellipse(ctx, 100, 98, 5, 5); fill(ctx, INK)
        ctx.rectangle(98, 98, 4, 10); fill(ctx, INK)


def icon_flag(ctx):
    rounded_rect(ctx, 10, 34, 180, 132, 22)
    ctx.save()
    ctx.clip_preserve()
    ctx.set_source_rgb(*WHITE)
    ctx.fill()
    ctx.rectangle(0, 0, 200, 78); fill(ctx, HR_RED)
    ctx.rectangle(0, 122, 200, 60); fill(ctx, HR_BLUE)
    # A simplified chequered shield.
    shield_x, shield_y, cell = 75, 62, 10
    ctx.move_to(shield_x, shield_y)
    ctx.line_to(shield_x + 5 * cell, shield_y)
    ctx.line_to(shield_x + 5 * cell, shield_y + 42)
    ctx.curve_to(shield_x + 5 * cell, shield_y + 62, shield_x, shield_y + 62, shield_x, shield_y + 42)
    ctx.close_path()
    ctx.save()
    ctx.clip_preserve()
    ctx.set_source_rgb(*WHITE)
    ctx.fill()
    for row in range(7):
        for col in range(5):
            if (row + col) % 2 == 0:
                ctx.rectangle(shield_x + col * cell, shield_y + row * cell, cell, cell); fill(ctx, HR_RED)
    ctx.restore()
    ctx.move_to(shield_x, shield_y)
    ctx.line_to(shield_x + 5 * cell, shield_y)
    ctx.line_to(shield_x + 5 * cell, shield_y + 42)
    ctx.curve_to(shield_x + 5 * cell, shield_y + 62, shield_x, shield_y + 62, shield_x, shield_y + 42)
    ctx.close_path()
    ctx.set_source_rgb(*HR_RED); ctx.set_line_width(3); ctx.stroke()
    ctx.restore()
    rounded_rect(ctx, 10, 34, 180, 132, 22)
    ctx.set_source_rgba(0, 0, 0, 0.18); ctx.set_line_width(5); ctx.stroke()


def icon_fleka(ctx):
    ctx.save()
    ctx.translate(100, 112)
    ctx.scale(0.27, 0.27)
    ctx.translate(-512, -500)
    draw_dog(ctx, "happy")
    ctx.restore()


ICONS = {"TabJourney": icon_lighthouse, "TabPractice": icon_dumbbell, "TabQuests": icon_chest,
         "TabMe": icon_fleka, "FlagHR": icon_flag, "Chest": icon_chest,
         "ChestOpen": lambda ctx: icon_chest(ctx, opened=True)}


def render_icon(path, draw, size_pt=32, scale=3):
    size = size_pt * scale
    surface = cairo.ImageSurface(cairo.FORMAT_ARGB32, size, size)
    ctx = cairo.Context(surface)
    ctx.scale(size / 200, size / 200)
    draw(ctx)
    surface.write_to_png(path)


def imageset(assets, name, draw_file):
    folder = os.path.join(assets, name + ".imageset")
    os.makedirs(folder, exist_ok=True)
    for old in os.listdir(folder):
        if old.endswith(".png"):
            os.remove(os.path.join(folder, old))
    filename = name.lower() + "@3x.png"
    draw_file(os.path.join(folder, filename))
    with open(os.path.join(folder, "Contents.json"), "w") as f:
        json.dump({"images": [{"filename": filename, "idiom": "universal", "scale": "3x"}],
                   "info": {"author": "xcode", "version": 1}}, f, indent=2)


def main():
    assets = sys.argv[1]
    icon_dir = os.path.join(assets, "AppIcon.appiconset")
    os.makedirs(icon_dir, exist_ok=True)
    render(os.path.join(icon_dir, "AppIcon-1024.png"), background=True)
    with open(os.path.join(icon_dir, "Contents.json"), "w") as f:
        json.dump({"images": [{"filename": "AppIcon-1024.png", "idiom": "universal",
                               "platform": "ios", "size": "1024x1024"}],
                   "info": {"author": "xcode", "version": 1}}, f, indent=2)
    for mood, name in MOODS.items():
        img_dir = os.path.join(assets, name + ".imageset")
        os.makedirs(img_dir, exist_ok=True)
        filename = name.lower() + ".png"
        for old in os.listdir(img_dir):
            if old.endswith(".png") and old != filename:
                os.remove(os.path.join(img_dir, old))
        render(os.path.join(img_dir, filename), background=False, mood=mood)
        with open(os.path.join(img_dir, "Contents.json"), "w") as f:
            json.dump({"images": [{"filename": filename, "idiom": "universal"}],
                       "info": {"author": "xcode", "version": 1}}, f, indent=2)
    # Launch screen: the mascot at 150 pt on sand.
    launch_dir = os.path.join(assets, "LaunchMascot.imageset")
    os.makedirs(launch_dir, exist_ok=True)
    for scale in (2, 3):
        render(os.path.join(launch_dir, f"launch@{scale}x.png"), background=False, size=150 * scale)
    with open(os.path.join(launch_dir, "Contents.json"), "w") as f:
        json.dump({"images": [{"filename": "launch@2x.png", "idiom": "universal", "scale": "2x"},
                              {"filename": "launch@3x.png", "idiom": "universal", "scale": "3x"}],
                   "info": {"author": "xcode", "version": 1}}, f, indent=2)
    colorset(os.path.join(assets, "LaunchBackground.colorset"), WHITE, hex_rgb(0x131F24))
    # The cast at 120 pt wide, icons at 40 pt (chests at 64 pt).
    for name, draw in CAST.items():
        imageset(assets, name, lambda path, draw=draw: render_cast(path, draw, 120))
    for name, draw in ICONS.items():
        size = 64 if name.startswith("Chest") else 40
        imageset(assets, name, lambda path, draw=draw, size=size: render_icon(path, draw, size))
    with open(os.path.join(assets, "Contents.json"), "w") as f:
        json.dump({"info": {"author": "xcode", "version": 1}}, f, indent=2)
    print("drew icon, launch screen, mascot moods, cast and icons:", ", ".join(list(MOODS) + list(CAST) + list(ICONS)))


if __name__ == "__main__":
    main()

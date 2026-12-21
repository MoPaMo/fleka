#!/usr/bin/env python3
"""Draw Fleka, the Dalmatian mascot, and the app icon.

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
    colorset(os.path.join(assets, "LaunchBackground.colorset"), SAND_LIGHT, SAND_DARK)
    with open(os.path.join(assets, "Contents.json"), "w") as f:
        json.dump({"info": {"author": "xcode", "version": 1}}, f, indent=2)
    print("drew icon, launch screen and mascot moods:", ", ".join(MOODS))


if __name__ == "__main__":
    main()

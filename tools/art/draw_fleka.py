#!/usr/bin/env python3
"""Draw Fleka, the Dalmatian mascot, and the app icon.

Usage: python3 -I tools/art/draw_fleka.py <assets.xcassets dir>
Writes Fleka.imageset/fleka.png (transparent) and AppIcon.appiconset/AppIcon-1024.png (opaque).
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
BLUE = (0.106, 0.435, 0.659)
BLUE_LIGHT = (0.18, 0.545, 0.788)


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


def draw_dog(ctx):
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

    # Eyes: white with an outline, big pupils looking slightly inwards.
    for ex in (418, 606):
        ellipse(ctx, ex, 474, 50, 52); fill(ctx, WHITE)
        ellipse(ctx, ex, 474, 50, 52)
        ctx.set_source_rgb(*INK)
        ctx.set_line_width(7)
        ctx.stroke()
        ellipse(ctx, ex + (9 if ex < 512 else -9), 484, 33, 36); fill(ctx, INK)
        ellipse(ctx, ex - 4, 468, 11, 11); fill(ctx, WHITE)

    # Cheeks.
    for cx in (352, 672):
        ellipse(ctx, cx, 600, 32, 24); fill(ctx, PINK, 0.35)

    # Tongue, nose and smile.
    ellipse(ctx, 512, 708, 34, 42); fill(ctx, PINK)
    ellipse(ctx, 512, 590, 58, 40); fill(ctx, INK)
    ellipse(ctx, 494, 578, 16, 9); fill(ctx, WHITE, 0.8)
    ctx.set_source_rgb(*INK)
    ctx.set_line_width(12)
    ctx.set_line_cap(cairo.LINE_CAP_ROUND)
    ctx.move_to(512, 626)
    ctx.line_to(512, 664)
    ctx.move_to(512, 664)
    ctx.curve_to(504, 690, 454, 698, 432, 668)
    ctx.move_to(512, 664)
    ctx.curve_to(520, 690, 570, 698, 592, 668)
    ctx.stroke()


def render(path, background):
    surface = cairo.ImageSurface(cairo.FORMAT_RGB24 if background else cairo.FORMAT_ARGB32, 1024, 1024)
    ctx = cairo.Context(surface)
    if background:
        ctx.set_source_rgb(*BLUE)
        ctx.paint()
        ellipse(ctx, 512, 540, 430, 430); fill(ctx, BLUE_LIGHT)
        ctx.translate(512, 520)
        ctx.scale(0.86, 0.86)
        ctx.translate(-512, -512)
    draw_dog(ctx)
    surface.write_to_png(path)


def main():
    assets = sys.argv[1]
    icon_dir = os.path.join(assets, "AppIcon.appiconset")
    img_dir = os.path.join(assets, "Fleka.imageset")
    os.makedirs(icon_dir, exist_ok=True)
    os.makedirs(img_dir, exist_ok=True)
    render(os.path.join(icon_dir, "AppIcon-1024.png"), background=True)
    render(os.path.join(img_dir, "fleka.png"), background=False)
    with open(os.path.join(icon_dir, "Contents.json"), "w") as f:
        json.dump({"images": [{"filename": "AppIcon-1024.png", "idiom": "universal",
                               "platform": "ios", "size": "1024x1024"}],
                   "info": {"author": "xcode", "version": 1}}, f, indent=2)
    with open(os.path.join(img_dir, "Contents.json"), "w") as f:
        json.dump({"images": [{"filename": "fleka.png", "idiom": "universal"}],
                   "info": {"author": "xcode", "version": 1}}, f, indent=2)
    with open(os.path.join(assets, "Contents.json"), "w") as f:
        json.dump({"info": {"author": "xcode", "version": 1}}, f, indent=2)
    print("drew icon and mascot")


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Renders the Fluent Emoji named in pictures.py to content/pictures/*.png.

Run: python3 tools/content/draw_pictures.py <clone of microsoft/fluentui-emoji>    (needs: pip install cairosvg pillow)
"""
import glob
import io
import os
import sys

import cairosvg
from PIL import Image

from pictures import FLUENT, PICTURE

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "content", "pictures")
SIZE = 288  # 96 points at three pixels each


def main(clone):
    os.makedirs(OUT, exist_ok=True)
    missing = []
    for lemma, name in FLUENT.items():
        found = [f for style in ("Flat", "Default/Flat") for f in glob.glob(os.path.join(clone, "assets", name, style, "*.svg"))]
        if not found:
            missing.append(name)
            continue
        image = Image.open(io.BytesIO(cairosvg.svg2png(url=found[0], output_width=SIZE, output_height=SIZE))).convert("RGBA")
        image.quantize(96, method=Image.Quantize.FASTOCTREE).save(os.path.join(OUT, PICTURE[lemma] + ".png"))
    for path in glob.glob(os.path.join(OUT, "*.png")):
        name = os.path.basename(path)[:-4]
        if name not in PICTURE.values() and not name.endswith(("-scene", "-ending")):  # those are the stories'
            os.remove(path)
    if missing:
        raise SystemExit(f"not in the clone: {missing}")


if __name__ == "__main__":
    main(sys.argv[1])

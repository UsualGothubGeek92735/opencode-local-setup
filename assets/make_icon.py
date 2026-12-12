#!/usr/bin/env python3
"""Generate the opencode-local-setup icon (original artwork, CC0-1.0).

Run from the repo root:

    python3 assets/make_icon.py

Creates assets/icon.png (256x256) and assets/icon.ico (Windows).
The matching assets/icon.svg is hand-written.
"""

import math
import os

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
SIZE = 256

TOP = (20, 28, 62)
BOTTOM = (0, 122, 140)
ACCENT = (120, 240, 255)
WHITE = (255, 255, 255)


def gradient(size, top, bottom):
    img = Image.new("RGB", (size, size))
    px = img.load()
    for y in range(size):
        t = y / float(size - 1)
        color = tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3))
        for x in range(size):
            px[x, y] = color
    return img


def rounded_mask(size, radius):
    mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, size - 1, size - 1],
                                          radius=radius, fill=255)
    return mask


def node_graph(draw, cx, cy, color, ring=True):
    """A small neural graph: a hub with four satellite nodes."""
    satellites = [(cx, cy - 68), (cx + 68, cy), (cx, cy + 68), (cx - 68, cy)]
    if ring:
        for i, (x, y) in enumerate(satellites):
            nx, ny = satellites[(i + 1) % 4]
            draw.line([x, y, nx, ny], fill=color + (90,), width=5)
    for x, y in satellites:
        draw.line([cx, cy, x, y], fill=color + (170,), width=6)
        draw.ellipse([x - 14, y - 14, x + 14, y + 14], fill=color + (255,))
    draw.ellipse([cx - 30, cy - 30, cx + 30, cy + 30], fill=WHITE + (255,))


def make():
    base = gradient(SIZE, TOP, BOTTOM).convert("RGBA")
    layer = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    node_graph(draw, 128, 128, ACCENT)
    base.alpha_composite(layer)
    base.putalpha(rounded_mask(SIZE, 56))
    png = os.path.join(HERE, "icon.png")
    base.save(png)
    base.save(os.path.join(HERE, "icon.ico"),
              format="ICO", sizes=[(16, 16), (32, 32), (48, 48), (64, 64),
                                   (128, 128), (256, 256)])
    print("wrote", png, "and icon.ico")


if __name__ == "__main__":
    make()

#!/usr/bin/env python3
# /// script
# dependencies = ["pillow==12.2.0"]
# ///
"""Generate the textures of the objective markers (DXCHUDObjectives.uc), Revision port.

  ObjectiveIcons.png  128x64. Top: three 32x32 cells, same floor (cross), above, below; then
                      the same three for the radar, 16x16, at (96,0), (112,0) and (96,16).
                      From y = 32: 16 arrows, 16x16, turned clockwise by 22.5 degrees
  ObjectiveFrame.png  128x32, the outline of the label in the top left LABEL_W x LABEL_H
  ObjectiveBack.png   same shape, filled: a modulation veil (128 = unchanged, see gen-veil.py)

White on black, drawn DSTY_Translucent with the tile colour. LABEL_W, LABEL_H and the cells MUST
match the constants of the class.

Run by gen-textures.sh, or standalone: python3 gen-objectives.py [OUT_DIR]
"""
import math
import sys
from pathlib import Path

from PIL import Image, ImageDraw

LABEL_W, LABEL_H = 112, 26
NOTCH = 7
SS = 8
BACK = 40


def icon(d, cx, cy, size, shape):
    """size: half the width. shape: 0 cross, 1 pointing up, -1 pointing down."""
    def line(points, w):
        points = [(x * SS, y * SS) for x, y in points]
        d.line(points, fill=255, width=round(w * SS), joint="curve")

    def cross(y, k, w):
        line([(cx - k, y - k), (cx + k, y + k)], w)
        line([(cx + k, y - k), (cx - k, y + k)], w)

    if shape == 0:
        cross(cy, size * 0.72, size * 0.32)
        return
    s = shape
    outer = [(cx - size, cy + s * size * 0.66), (cx + size, cy + s * size * 0.66), (cx, cy - s * size)]
    k = 0.62 if size > 8 else 0.56
    gx, gy = cx, cy + s * size * 0.107          # its centre
    d.polygon([(x * SS, y * SS) for x, y in outer], fill=255)
    d.polygon([((gx + (x - gx) * k) * SS, (gy + (y - gy) * k) * SS) for x, y in outer], fill=0)
    if size > 8:
        cross(gy, size * 0.2, 1.7)


def icons():
    im = Image.new("L", (128 * SS, 64 * SS), 0)
    d = ImageDraw.Draw(im)
    for i, shape in enumerate((0, 1, -1)):
        icon(d, i * 32 + 16, 16, 14, shape)
    for (x, y), shape in zip(((96, 0), (112, 0), (96, 16)), (0, 1, -1)):
        icon(d, x + 8, y + 8, 6, shape)
    for i in range(16):
        a = math.radians(i * 22.5)
        cx, cy = i % 8 * 16 + 8, 32 + i // 8 * 16 + 8
        d.polygon([((cx + x * math.cos(a) - y * math.sin(a)) * SS,
                    (cy + x * math.sin(a) + y * math.cos(a)) * SS)
                   for x, y in ((0, -6.5), (4.2, 4.5), (-4.2, 4.5))], fill=255)
    return im.resize((128, 64), Image.BOX)


def label(fill, outline, ground):
    im = Image.new("L", (128 * SS, 32 * SS), ground)
    d = ImageDraw.Draw(im)
    x0, y0, x1, y1 = 0.8, 0.8, LABEL_W - 0.8, LABEL_H - 0.8
    p = [(x0 + NOTCH, y0), (x1, y0), (x1, y1 - NOTCH), (x1 - NOTCH, y1), (x0, y1), (x0, y0 + NOTCH)]
    p = [(x * SS, y * SS) for x, y in p]
    if fill is not None:
        d.polygon(p, fill=fill)
    if outline is not None:
        d.line(p + p[:2], fill=outline, width=round(1.6 * SS), joint="curve")
    return im.resize((128, 32), Image.BOX)


def main():
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else (Path(__file__).parent / "objectives-gen")
    out.mkdir(parents=True, exist_ok=True)
    icons().save(out / "ObjectiveIcons.png")
    label(None, 255, 0).save(out / "ObjectiveFrame.png")
    label(BACK, None, 128).save(out / "ObjectiveBack.png")


if __name__ == "__main__":
    main()

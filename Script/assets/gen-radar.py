#!/usr/bin/env python3
# /// script
# dependencies = ["pillow==12.2.0"]
# ///
"""Generate the radar's textures (DXCHUDRadarDisplay.uc), Revision port.

  RadarFrame.png   128x128, the outline in the top left BOX_W x BOX_H
  RadarBack.png    same shape, filled: a modulation veil (128 = unchanged, see gen-veil.py)
  RadarArrows.png  128x128. Top half, 8 x 4 cells: the arrow turned clockwise by 11.25
                   degrees. Below, on the left: the player's, bigger

The arrows are drawn 1:1, the game does not smooth them. The frame and the arrows are white on black, drawn DSTY_Translucent with the tile
colour. BOX_W, BOX_H and the cells MUST match the constants of the class.

Run by gen-textures.sh, or standalone: python3 gen-radar.py [OUT_DIR]
"""
import math
import sys
from pathlib import Path

from PIL import Image, ImageDraw

BOX_W, BOX_H = 124, 86
RADIUS = 9
LINE = 1.6
CELL = 16
PLAYER_CELL = 20
SS = 8                  # supersampling
BACK = 32               # x0.25
# Pointing up, around the centre, in pixels.
ARROW = [(0, -4.9), (4.4, 4.2), (0, 2.4), (-4.4, 4.2)]
PLAYER_ARROW = [(0, -6.4), (6, 5.6), (0, 3.2), (-6, 5.6)]


def box(fill, outline, ground):
    im = Image.new("L", (128 * SS, 128 * SS), ground)
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((SS, SS, (BOX_W - 1) * SS, (BOX_H - 1) * SS), RADIUS * SS,
                        fill=fill, outline=outline, width=round(LINE * SS))
    return im.resize((128, 128), Image.BOX)


def arrows():
    im = Image.new("L", (128 * SS, 128 * SS), 0)
    d = ImageDraw.Draw(im)
    for i in range(32):
        a = math.radians(i * 11.25)
        cx = (i % 8 + 0.5) * CELL
        cy = (i // 8 + 0.5) * CELL
        d.polygon([((cx + x * math.cos(a) - y * math.sin(a)) * SS,
                    (cy + x * math.sin(a) + y * math.cos(a)) * SS) for x, y in ARROW], fill=255)
    c = PLAYER_CELL / 2
    d.polygon([((c + x) * SS, (4 * CELL + c + y) * SS) for x, y in PLAYER_ARROW], fill=255)
    return im.resize((128, 128), Image.BOX)


def main():
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else (Path(__file__).parent / "radar-gen")
    out.mkdir(parents=True, exist_ok=True)
    box(None, 255, 0).save(out / "RadarFrame.png")
    box(BACK, BACK, 128).save(out / "RadarBack.png")
    arrows().save(out / "RadarArrows.png")


if __name__ == "__main__":
    main()

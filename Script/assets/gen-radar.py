#!/usr/bin/env python3
# /// script
# dependencies = ["pillow==12.2.0"]
# ///
"""Generate the radar's textures (DXCHUDRadarDisplay.uc), Revision port.

  RadarFrame.png   256x128, the outline in the top left BOX_W x BOX_H
  RadarBack.png    same shape, filled: a modulation veil (128 = unchanged, see gen-veil.py)
  RadarArrows.png  128x128. Top half, 8 x 4 cells: the arrow turned clockwise by 11.25
                   degrees. Below, on the left: the player's
  RadarDevices.png 128x128, the same 8 x 4 cells twice: security camera (a ring, the
                   lens sticking out), then turret (full body, two short barrels, a small fork behind)
  RadarMinute.png  64x64, the icon of the memory augmentation (Human Revolution style), in the
                   top left 52x52. Font: Noto Serif CJK Black (SIL Open Font License)

The arrows are drawn 1:1, the game does not smooth them. The frame and the arrows are white on black, drawn DSTY_Translucent with the tile
colour. BOX_W, BOX_H and the cells MUST match the constants of the class.

Run by gen-textures.sh, or standalone: python3 gen-radar.py [OUT_DIR]
"""
import math
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

MINUTE_FONT = "/usr/share/fonts/opentype/noto/NotoSerifCJK-Black.ttc"

BOX_W, BOX_H = 180, 124
RADIUS = 9
LINE = 1.6
CELL = 16
PLAYER_CELL = 20
SS = 8                  # supersampling
BACK = 32               # x0.25
# Pointing up, around the centre, in pixels.
ARROW = [(0, -5.4), (4.9, 4.7), (0, 2.6), (-4.9, 4.7)]
PLAYER_ARROW = [(0, -6.2), (5.8, 5.4), (0, 3.1), (-5.8, 5.4)]


def box(fill, outline, ground):
    im = Image.new("L", (256 * SS, 128 * SS), ground)
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((SS, SS, (BOX_W - 1) * SS, (BOX_H - 1) * SS), RADIUS * SS,
                        fill=fill, outline=outline, width=round(LINE * SS))
    return im.resize((256, 128), Image.BOX)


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


def devices():
    im = Image.new("L", (128 * SS, 128 * SS), 0)
    d = ImageDraw.Draw(im)

    def turned(cx, cy, a, points):
        return [((cx + x * math.cos(a) - y * math.sin(a)) * SS,
                 (cy + x * math.sin(a) + y * math.cos(a)) * SS) for x, y in points]

    def disc(cx, cy, a, y, radius, fill):
        (x0, y0), = turned(cx, cy, a, [(0, y)])
        d.ellipse((x0 - radius * SS, y0 - radius * SS, x0 + radius * SS, y0 + radius * SS), fill=fill)

    for i in range(32):
        a = math.radians(i * 11.25)
        cx = (i % 8 + 0.5) * CELL
        cy = (i // 8 + 0.5) * CELL
        disc(cx, cy, a, 1.9, 4.4, 255)
        disc(cx, cy, a, 1.9, 3.1, 0)
        disc(cx, cy, a, 1.7, 1.7, 255)
        d.polygon(turned(cx, cy, a, [(-1.7, 1.7), (-1.9, -5.0), (-1.0, -6.6), (1.0, -6.6), (1.9, -5.0), (1.7, 1.7)]), fill=255)
        cy += 4 * CELL
        # A full body, two short barrels in front, a small fork behind.
        d.polygon(turned(cx, cy, a, [(-3.4, -2.2), (0.0, -3.4), (3.4, -2.2), (4.6, 1.6), (2.6, 3.8), (-2.6, 3.8), (-4.6, 1.6)]), fill=255)
        for side in (-1, 1):
            d.polygon(turned(cx, cy, a, [(side * x, y) for x, y in
                      [(2.0, 0.0), (3.0, -5.6), (4.9, -5.6), (4.9, 1.6), (3.4, 2.8)]]), fill=255)
            d.polygon(turned(cx, cy, a, [(side * x, y) for x, y in
                      [(0.0, 3.0), (0.0, 5.0), (0.8, 6.6), (2.1, 6.6), (1.8, 3.0)]]), fill=255)
    return im.resize((128, 128), Image.BOX)


def minute():
    im = Image.new("L", (64 * SS, 64 * SS), 0)
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((3 * SS, 14 * SS, 50 * SS - 1, 38 * SS - 1), 4 * SS, outline=255, width=SS)
    font = ImageFont.truetype(MINUTE_FONT, 150)
    x0, y0, x1, y1 = d.textbbox((0, 0), "1:00", font=font)
    d.text((26.5 * SS - (x0 + x1) / 2, 26 * SS - (y0 + y1) / 2), "1:00", font=font, fill=255)
    return im.resize((64, 64), Image.BOX)


def main():
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else (Path(__file__).parent / "radar-gen")
    out.mkdir(parents=True, exist_ok=True)
    box(None, 255, 0).save(out / "RadarFrame.png")
    box(BACK, BACK, 128).save(out / "RadarBack.png")
    arrows().save(out / "RadarArrows.png")
    devices().save(out / "RadarDevices.png")
    minute().save(out / "RadarMinute.png")


if __name__ == "__main__":
    main()

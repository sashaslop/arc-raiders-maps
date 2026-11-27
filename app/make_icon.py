#!/usr/bin/env python3
"""Draw the Riven Tides Map app icon (icon.png, 1024x1024) from the stitched map image."""
import os
from PIL import Image, ImageDraw, ImageFilter, ImageEnhance

Image.MAX_IMAGE_PIXELS = None
HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, "..", "riven-tides_z5.png")  # run from the app folder
import sys
FULL = "--full" in sys.argv          # full-bleed square for the app icon (macOS rounds it itself)
S, INSET, R = (1024, 0, 0) if FULL else (1024, 100, 185)
BODY = S - 2 * INSET
SS = 2                                  # supersample for smooth edges

def rounded_mask(size, radius):
    m = Image.new("L", (size * SS, size * SS), 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, size * SS - 1, size * SS - 1], radius * SS, fill=255)
    return m.resize((size, size), Image.LANCZOS)

# 1. Map background: coastline + harbour area, darkened and tinted teal
src = Image.open(SRC).convert("RGB")
crop = src.crop((3900, 1500, 3900 + 6200, 1500 + 6200)).resize((BODY, BODY), Image.LANCZOS)
crop = ImageEnhance.Contrast(crop).enhance(1.25)
crop = ImageEnhance.Brightness(crop).enhance(0.62)
tint = Image.new("RGB", crop.size, (14, 44, 58))
bg = Image.blend(crop, tint, 0.38)

# vignette
vig = Image.new("L", (BODY, BODY), 0)
ImageDraw.Draw(vig).ellipse([-BODY * .25, -BODY * .25, BODY * 1.25, BODY * 1.25], fill=255)
vig = vig.filter(ImageFilter.GaussianBlur(120))
bg = Image.composite(bg, Image.new("RGB", bg.size, (6, 10, 14)), vig)

# 2. Overlay: radar rings, crosshair and a map pin
ov = Image.new("RGBA", (BODY * SS, BODY * SS), (0, 0, 0, 0))
d = ImageDraw.Draw(ov)
c = BODY * SS / 2
ACC = (255, 166, 43)
for r, a in ((300, 70), (215, 95), (130, 120)):
    r *= SS
    d.ellipse([c - r, c - r, c + r, c + r], outline=(255, 255, 255, a), width=3 * SS)
for x0, x1 in ((c - 360 * SS, c - 150 * SS), (c + 150 * SS, c + 360 * SS)):
    d.line([x0, c, x1, c], fill=(255, 255, 255, 90), width=3 * SS)
    d.line([c, x0, c, x1], fill=(255, 255, 255, 90), width=3 * SS)

# pin (circle head + point), with shadow
px, py, pr = c, c - 40 * SS, 120 * SS
def pin(draw, dx, dy, fill):
    draw.ellipse([px - pr + dx, py - pr + dy, px + pr + dx, py + pr + dy], fill=fill)
    draw.polygon([(px - pr * .78 + dx, py + pr * .62 + dy), (px + pr * .78 + dx, py + pr * .62 + dy),
                  (px + dx, py + pr * 2.05 + dy)], fill=fill)
sh = Image.new("RGBA", ov.size, (0, 0, 0, 0))
pin(ImageDraw.Draw(sh), 0, 14 * SS, (0, 0, 0, 170))
sh = sh.filter(ImageFilter.GaussianBlur(14 * SS))
ov = Image.alpha_composite(sh, ov)
d = ImageDraw.Draw(ov)
pin(d, 0, 0, ACC + (255,))
hr = pr * .42
d.ellipse([px - hr, py - hr, px + hr, py + hr], fill=(18, 24, 30, 255))
ov = ov.resize((BODY, BODY), Image.LANCZOS)

body = Image.alpha_composite(bg.convert("RGBA"), ov)

# 3. Thin inner border, rounded body, drop shadow, place on 1024 canvas
edge = Image.new("RGBA", (BODY * SS, BODY * SS), (0, 0, 0, 0))
ImageDraw.Draw(edge).rounded_rectangle([2, 2, BODY * SS - 3, BODY * SS - 3], R * SS,
                                       outline=(255, 255, 255, 40), width=3 * SS)
body = Image.alpha_composite(body, edge.resize((BODY, BODY), Image.LANCZOS))
mask = rounded_mask(BODY, R)
body.putalpha(mask)

out = Image.new("RGBA", (S, S), (0, 0, 0, 0))
shadow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
shadow.paste((0, 0, 0, 110), (INSET, INSET + 12), mask)
out = Image.alpha_composite(out, shadow.filter(ImageFilter.GaussianBlur(18)))
out.alpha_composite(body, (INSET, INSET))
if FULL:
    body.putalpha(255)
    body.save(os.path.join(HERE, "icon_app.png"))
    print("icon_app.png written")
else:
    out.save(os.path.join(HERE, "icon.png"))
    print("icon.png written")

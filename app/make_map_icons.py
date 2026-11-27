#!/usr/bin/env python3
"""Draw one app icon per map from that map's own tiles.

Writes icons/maps/<id>.png (1024px, full-bleed square - macOS rounds the corners itself)
and icons/maps/<id>-tab.png (256px, rounded, for the browser tab).
  python3 make_map_icons.py              all maps in MAPS
  python3 make_map_icons.py dam          just one
"""
import glob, json, os, sys
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
CFG = {m["id"]: m for m in json.load(open(os.path.join(HERE, "config.json")))["maps"]}
FONT = "/System/Library/Fonts/Supplemental/DIN Condensed Bold.ttf"
S, SS = 1024, 2

# id: (label on the icon, pin colour)
MAPS = {
    "dam":          ("DAM",          (255, 166, 43)),
    "spaceport":    ("SPACEPORT",    (77, 182, 255)),
    "buried-city":  ("BURIED CITY",  (232, 193, 112)),
    "blue-gate":    ("BLUE GATE",    (90, 140, 255)),
    "stella-montis": ("STELLA MONTIS", (180, 140, 255)),
    "riven-tides":  ("RIVEN TIDES",  (38, 214, 196)),
    "pendola-pass": ("PENDOLA PASS", (236, 96, 120)),
}


def map_image(m):
    """Stitch the surface layer at a medium zoom and crop a square around the map's start view."""
    li = m.get("baseTileLayerIndex") or 0
    ts = m["tileSize"]
    z = 3 if ts == 512 else 4
    base = f"{HERE}/tiles/{m['id']}/{li}/{z}"
    if not os.path.isdir(base):
        z -= 1; base = f"{HERE}/tiles/{m['id']}/{li}/{z}"
    files = glob.glob(f"{base}/*/*.webp")
    xy = [(int(f.split("/")[-2]), int(os.path.basename(f)[:-5]), f) for f in files]
    x0, y0 = min(p[0] for p in xy), min(p[1] for p in xy)
    img = Image.new("RGB", ((max(p[0] for p in xy) - x0 + 1) * ts, (max(p[1] for p in xy) - y0 + 1) * ts))
    for x, y, f in xy:
        try:
            t = Image.open(f).convert("RGB")
            if t.size != (ts, ts):          # some maps (Dam) serve 512px images for 256px tiles
                t = t.resize((ts, ts), Image.LANCZOS)
            img.paste(t, ((x - x0) * ts, (y - y0) * ts))
        except Exception:
            pass
    bx0, by0, bx1, by1 = img.convert("L").point(lambda v: 255 if v > 18 else 0).getbbox()
    # map's start view centre -> pixel at this zoom
    a, b, c, d = m["transform"]
    lat, lng = m["center"]
    cx = (a * lng + b) * 2 ** z - x0 * ts
    cy = (c * lat + d) * 2 ** z - y0 * ts
    side = int(min(bx1 - bx0, by1 - by0) * 0.82)
    cx = min(max(cx, bx0 + side / 2), bx1 - side / 2)
    cy = min(max(cy, by0 + side / 2), by1 - side / 2)
    return img.crop((int(cx - side / 2), int(cy - side / 2), int(cx + side / 2), int(cy + side / 2))).resize((S, S), Image.LANCZOS)


def draw_icon(mid):
    label, acc = MAPS[mid]
    bg = map_image(CFG[mid])
    bg = ImageEnhance.Contrast(bg).enhance(1.2)
    bg = ImageEnhance.Brightness(bg).enhance(0.6)
    bg = Image.blend(bg, Image.new("RGB", bg.size, tuple(int(v * .25) for v in acc)), 0.22)
    vig = Image.new("L", (S, S), 0)
    ImageDraw.Draw(vig).ellipse([-S * .2, -S * .3, S * 1.2, S * 1.1], fill=255)
    bg = Image.composite(bg, Image.new("RGB", bg.size, (6, 9, 13)), vig.filter(ImageFilter.GaussianBlur(110)))

    W = S * SS
    ov = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    c, cy = W / 2, W * 0.43
    for r, al in ((330, 60), (240, 85), (150, 115)):
        r *= SS
        d.ellipse([c - r, cy - r, c + r, cy + r], outline=(255, 255, 255, al), width=3 * SS)
    for o0, o1 in ((390, 170), (-170, -390)):
        d.line([c - o0 * SS, cy, c - o1 * SS, cy], fill=(255, 255, 255, 80), width=3 * SS)
        d.line([c, cy - o0 * SS, c, cy - o1 * SS], fill=(255, 255, 255, 80), width=3 * SS)

    px, py, pr = c, cy - 70 * SS, 125 * SS
    def pin(dr, dy, fill):
        dr.ellipse([px - pr, py - pr + dy, px + pr, py + pr + dy], fill=fill)
        dr.polygon([(px - pr * .78, py + pr * .62 + dy), (px + pr * .78, py + pr * .62 + dy), (px, py + pr * 2.05 + dy)], fill=fill)
    sh = Image.new("RGBA", ov.size, (0, 0, 0, 0))
    pin(ImageDraw.Draw(sh), 16 * SS, (0, 0, 0, 170))
    ov = Image.alpha_composite(sh.filter(ImageFilter.GaussianBlur(16 * SS)), ov)
    d = ImageDraw.Draw(ov)
    pin(d, 0, acc + (255,))
    hr = pr * .42
    d.ellipse([px - hr, py - hr, px + hr, py + hr], fill=(16, 22, 28, 255))

    # name band
    band_top = W * 0.735
    band = Image.new("RGBA", ov.size, (0, 0, 0, 0))
    ImageDraw.Draw(band).rectangle([0, band_top, W, W], fill=(8, 11, 15, 200))
    ImageDraw.Draw(band).rectangle([0, band_top, W, band_top + 7 * SS], fill=acc + (255,))
    ov = Image.alpha_composite(band, ov)
    d = ImageDraw.Draw(ov)
    size = 210 * SS
    font = ImageFont.truetype(FONT, size)
    while d.textlength(label, font=font) > W * 0.86:
        size -= 6 * SS; font = ImageFont.truetype(FONT, size)
    tw = d.textlength(label, font=font)
    asc, desc = font.getmetrics()
    ty = band_top + 7 * SS + (W - band_top - 7 * SS - asc) / 2 + 10 * SS
    d.text(((W - tw) / 2, ty), label, font=font, fill=(240, 243, 246, 255))

    icon = Image.alpha_composite(bg.convert("RGBA"), ov.resize((S, S), Image.LANCZOS))
    os.makedirs(f"{HERE}/icons/maps", exist_ok=True)
    icon.convert("RGB").save(f"{HERE}/icons/maps/{mid}.png")
    # rounded small version for the browser tab
    tab = icon.resize((256, 256), Image.LANCZOS)
    m = Image.new("L", (512, 512), 0); ImageDraw.Draw(m).rounded_rectangle([0, 0, 511, 511], 110, fill=255)
    tab.putalpha(m.resize((256, 256), Image.LANCZOS))
    tab.save(f"{HERE}/icons/maps/{mid}-tab.png")
    print(mid, "ok")


for mid in (sys.argv[1:] or MAPS):
    draw_icon(mid)

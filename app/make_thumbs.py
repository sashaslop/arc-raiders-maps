#!/usr/bin/env python3
"""Make menu preview images (thumbs/<map>.webp) from the downloaded tiles."""
import json, os, glob
from PIL import Image, ImageEnhance

HERE = os.path.dirname(os.path.abspath(__file__))
CFG = json.load(open(os.path.join(HERE, "config.json")))
W, H = 800, 500
os.makedirs(f"{HERE}/thumbs", exist_ok=True)

for m in CFG["maps"]:
    li = m.get("baseTileLayerIndex") or 0
    base = f"{HERE}/tiles/{m['id']}/{li}"
    zooms = sorted(int(z) for z in os.listdir(base)) if os.path.isdir(base) else []
    if not zooms:
        print(m["id"], "no tiles"); continue
    z = 3 if 3 in zooms else zooms[min(len(zooms) - 1, 2)]
    files = glob.glob(f"{base}/{z}/*/*.webp")
    ts = m["tileSize"]
    xy = [(int(f.split("/")[-2]), int(os.path.basename(f)[:-5]), f) for f in files]
    x0, y0 = min(p[0] for p in xy), min(p[1] for p in xy)
    x1, y1 = max(p[0] for p in xy), max(p[1] for p in xy)
    img = Image.new("RGB", ((x1 - x0 + 1) * ts, (y1 - y0 + 1) * ts))
    for x, y, f in xy:
        try:
            img.paste(Image.open(f).convert("RGB").resize((ts, ts)), ((x - x0) * ts, (y - y0) * ts))
        except Exception:
            pass
    box = img.convert("L").point(lambda v: 255 if v > 18 else 0).getbbox() or (0, 0, *img.size)
    img = img.crop(box)
    # cover-crop to the card shape, centred
    r = max(W / img.width, H / img.height)
    img = img.resize((max(W, round(img.width * r)), max(H, round(img.height * r))), Image.LANCZOS)
    l, t = (img.width - W) // 2, (img.height - H) // 2
    img = ImageEnhance.Contrast(img.crop((l, t, l + W, t + H))).enhance(1.1)
    img.save(f"{HERE}/thumbs/{m['id']}.webp", quality=82)
    print(m["id"], "ok")

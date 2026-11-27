#!/usr/bin/env python3
"""Download markers, icons and map tiles for every ARC Raiders map listed in config.json.

  python3 build.py                 refresh markers for all maps (tiles are kept)
  python3 build.py dam spaceport   only these maps
  python3 build.py --tiles         also (re)check tiles that are missing
"""
import json, os, sys, warnings, concurrent.futures as cf
warnings.filterwarnings("ignore")   # hide the harmless macOS-Python SSL notice
import requests

HERE = os.path.dirname(os.path.abspath(__file__))
CFG = json.load(open(os.path.join(HERE, "config.json"), encoding="utf-8"))
S = requests.Session()
S.headers["User-Agent"] = "Mozilla/5.0"
S.mount("https://", requests.adapters.HTTPAdapter(pool_maxsize=32, max_retries=3))
ALL_LAYERS = 2147483647


def save(url, path):
    if os.path.exists(path):
        return True
    try:
        r = S.get(url, timeout=30)
    except requests.RequestException:
        return False
    if not r.ok or not r.content:
        return False
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as f:
        f.write(r.content)
    return True


def tiles(m):
    jobs = []
    for li, layer in enumerate(m["tileLayers"]):
        top = layer.get("maxNativeZoom") or m["maxZoom"]
        for z in range(max(0, m["minZoom"]), top + 1):
            for x in range(2 ** z):
                for y in range(2 ** z):
                    url = layer["server"].replace("{z}", str(z)).replace("{x}", str(x)).replace("{y}", str(y))
                    jobs.append((url, f"{HERE}/tiles/{m['id']}/{li}/{z}/{x}/{y}.webp"))
    ok = 0
    with cf.ThreadPoolExecutor(24) as ex:
        for i, got in enumerate(ex.map(lambda j: save(*j), jobs), 1):
            ok += got
            if i % 200 == 0 or i == len(jobs):
                print(f"\r  tiles {i}/{len(jobs)} checked, {ok} present", end="", flush=True)
    print()


def icon_key(url):
    return url.rsplit("/", 1)[-1]


def title(slug):
    return " ".join(w.capitalize() for w in slug.replace("_", "-").split("-"))


def build_map(m, frames, extra_icons):
    a = S.get(f"https://metaforge.app/api/game-map-data?tableID=arc_map_data&mapID={m['id']}", timeout=90).json()["allData"]
    try:
        loc = S.get(f"https://metaforge.app/api/arc-raiders/maps/locations?map={m['id']}", timeout=90).json()
    except Exception:
        loc = {}
    b = loc.get("markers", [])
    mpu = loc.get("metresPerUnit")
    extra = {x["id"]: x for x in b if x.get("name") or x.get("description")}

    # categories, keeping only subcategories this map actually uses
    used = {}
    for x in a:
        used.setdefault(x["category"], {}).setdefault(x["subcategory"], 0)
        used[x["category"]][x["subcategory"]] += 1
    cats = []
    for c in CFG["categories"]:
        copt = c.get("iconOptions") or {}
        subs = []
        known = set()
        for s in c["subcategories"]:
            known.add(s["key"])
            if s["key"] not in used.get(c["key"], {}):
                continue
            opt = {**copt, **(s.get("iconOptions") or {})}
            subs.append({"key": s["key"], "name": s["displayName"], "icon": opt})
        for k in sorted(used.get(c["key"], {})):          # e.g. quests: subcategories come from the data
            if k not in known:
                subs.append({"key": k, "name": title(k), "icon": dict(copt)})
        for s in subs:
            url = s["icon"].get("url")
            if url and icon_key(url) not in frames:
                extra_icons.add(url)
        if subs:
            cats.append({"key": c["key"], "name": c["displayName"], "subs": subs})

    markers = []
    for x in a:
        e = extra.get(x.get("sourceID") or "", {})
        name = (x.get("instanceName") or "").strip() or e.get("name", "")
        markers.append([x["category"], x["subcategory"], round(x["lat"], 1), round(x["lng"], 1), name,
                        e.get("description", ""), 1 if x.get("behindLockedDoor") else 0,
                        x.get("zlayers") or ALL_LAYERS])

    layers = []
    for li, l in enumerate(m["tileLayers"]):
        nm = (m.get("layerNames") or {}).get(l["name"], "Surface" if len(m["tileLayers"]) == 1 else l["name"])
        layers.append({"name": nm, "maxNative": l.get("maxNativeZoom") or m["maxZoom"]})

    data = {
        "id": m["id"], "name": m["name"], "mpu": mpu, "transform": m["transform"], "tileSize": m["tileSize"],
        "minZoom": m["minZoom"], "maxZoom": m["maxZoom"], "center": m["center"], "initialZoom": m["initialZoom"],
        "layers": layers, "baseLayer": m.get("baseTileLayerIndex") or 0,
        "labels": [{"key": l["key"], "name": l["displayName"], "size": l.get("textStyle", {}).get("fontSize", 22),
                    "labels": [[round(p["lat"]), round(p["lng"]), p["text"]] for p in l["labels"]]}
                   for l in m["labelCategories"]],
        "zones": [{"key": z["key"], "name": z["displayName"], "border": z["borderStyle"]["color"],
                   "fill": z["fillStyle"]["color"], "fillAlpha": z["fillStyle"].get("alpha", .1),
                   "areas": [[a2["key"], [[round(p["lat"]), round(p["lng"])] for p in a2["polygon"]]]
                             for a2 in z["zoneData"]]}
                  for z in m["zoneCategories"]],
        "cats": cats, "markers": markers,
    }
    os.makedirs(f"{HERE}/data", exist_ok=True)
    with open(f"{HERE}/data/{m['id']}.js", "w", encoding="utf-8") as f:
        f.write("window.MAP_DATA = " + json.dumps(data, separators=(",", ":"), ensure_ascii=False) + ";\n")
    return len(markers)


def main():
    pick = [a for a in sys.argv[1:] if not a.startswith("-")]
    maps = [m for m in CFG["maps"] if not pick or m["id"] in pick]
    save(CFG["atlas"]["imageURL"], f"{HERE}/icons/atlas.webp")
    frames = {icon_key(k): [v["x"], v["y"], v["w"], v["h"]] for k, v in CFG["atlas"]["frames"].items()}
    extra_icons = set()
    index = []
    for m in maps:
        print(f"{m['name']}:")
        if "--tiles" in sys.argv or not os.path.isdir(f"{HERE}/tiles/{m['id']}"):
            tiles(m)
        n = build_map(m, frames, extra_icons)
        print(f"  {n} markers")
        index.append({"id": m["id"], "name": m["name"], "markers": n,
                      "floors": len(m["tileLayers"])})
    for url in extra_icons:
        save(url, f"{HERE}/icons/extra/{icon_key(url)}")
    shared = {"frames": frames, "extra": sorted(icon_key(u) for u in extra_icons)}
    if os.path.exists(f"{HERE}/data/shared.js") and pick:      # keep other maps' extra icons
        old = json.loads(open(f"{HERE}/data/shared.js", encoding="utf-8").read().split("=", 1)[1].rstrip(";\n"))
        shared["extra"] = sorted(set(shared["extra"]) | set(old.get("extra", [])))
        idx = {x["id"]: x for x in old.get("maps", [])}
        idx.update({x["id"]: x for x in index})
        index = [idx[m["id"]] for m in CFG["maps"] if m["id"] in idx]
    shared["maps"] = index
    with open(f"{HERE}/data/shared.js", "w", encoding="utf-8") as f:
        f.write("window.SHARED = " + json.dumps(shared, separators=(",", ":")) + ";\n")
    print("done")


main()

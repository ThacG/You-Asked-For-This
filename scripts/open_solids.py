"""Measures finished models of an open place and writes scripts/blender/shop/<place>.json: size, what stops people, weight, material, colour.

    python scripts/open_solids.py desert [models folder]        then python scripts/open_pieces.py

Every model gets one box around what is really there between knee and head height, so that sand skirts and thin branches stop nobody. Whatever people walk into,
over or under is listed in SOLIDS by hand: [x, y, z, w, d, h] in Blender axes (front -Y), and after that how far it is tilted around X and Y in degrees."""
import json
import pathlib
import sys

import numpy as np

ROOT = pathlib.Path(__file__).resolve().parents[1]
HOUSE = lambda h, roof: [[0, 0, -.15, 38, 38, .5], [0, 18.5, h / 2, 38, 1, h], [0, 0, h + .3, 38, 38, .6], [-18.5, 2.5, h / 2, 1, 31, h], [18.5, 2.5, h / 2, 1, 31, h],
                         [-11, -13.5, h / 2, 16, 1, h], [11, -13.5, h / 2, 16, 1, h], [0, -13.5, (h + 8.6) / 2, 6, 1, h - 8.6]] + roof
SOLIDS = {"desert": {
    "PlaneFront": [[0, -4, .95, 10.5, 18, 1.9], [0, -15.76, .83, 9.4, 7, .4, 16.2], [6.9, -4, 6.5, 1, 18, 9.5], [-6.9, 2, 6.5, 1, 6, 9.5], [0, 5.4, 7, 13, 1, 11], [0, -4, 13.6, 9, 18, 1], [0, 10.2, 6.3, 10.6, 9, 11]],
    "PlaneTail": [[0, -6.6, .95, 9.5, 13.6, 1.9], [0, -14.3, .5, 9, 1.6, 1], [-6.3, -6.6, 6.1, 1, 13.6, 9], [6.3, -6.6, 6.1, 1, 13.6, 9], [0, -6.6, 12.6, 8, 13.6, 1], [0, 5.5, 7, 8.5, 10, 8.5], [0, 14, 8.7, 3.5, 7, 4]],
    "PlaneWing": [[0, 0, 3.55, 28.5, 9.5, .8, 0, 13.6], [-6, -5, 3, 4.6, 4, 5], [-11, 1, 2, 7, 6, 4]],
    "DinoSkull": [[-5.3, -2, 1.4, 2.6, 15, 2.8], [5.3, -2, 1.4, 2.6, 15, 2.8], [0, -9.6, 1.2, 8, 3, 2.4], [0, -2, 11, 10, 18, 6], [0, 8, 7, 12, 5, 14], [-6.3, 6, 5, 2.5, 5, 8], [6.3, 6, 5, 2.5, 5, 8], [0, 2, 3, 8, 9, 6]],
    "GiantRibs": [[s * .95 * 8.6 * (1.05 - .055 * i), (i - 3) * 4.5, 4.5, 1.8, 1.8, 9] for i in range(7) for s in (-1, 1)],
    "StoneHead": [[0, 0, 7.5, 14, 12, 15], [2, 6.5, 5, 12, 5, 10]],
    "WindPump": [[-5.4, 0, 2.4, 7, 7, 4.8], [5.4, 0, 1.6, 6.6, 6, 3.2], [-5.4, 0, 15, 2, 2, 20]],
    "RockArch": [[-11, 0, 8, 10, 8, 16], [11, 0, 7, 10, 8, 14], [0, 0, 14, 14, 6, 5]],
    "RuinStairs": [[-2.2, -4.4 + 1.75 * j, 1.55 * (j + 1) / 2, 12, 1.8, 1.55 * (j + 1)] for j in range(5)],
    "DesertTent": [[-9.2, 0, 2.2, 1, 9, 4.4], [9.2, 0, 2.2, 1, 9, 4.4], [0, 5.4, 3, 17, 1, 6], [1.6, .6, 4.5, .8, .8, 9]],
    "DesertTemple": HOUSE(17, [[-10.8, -18.4, 5.5, 6, 6, 11], [10.8, -18.4, 5.5, 6, 6, 11]]),
    "TradingPost": HOUSE(12, [[-6.4, 10.6, 16.6, 20, 13, 9]]),
    "MesaEdgeA": [[0, -1, 12, 44, 13, 24]], "MesaEdgeB": [[0, -1, 12, 44, 13, 24]],
    "MarketStallDesert": [[-.5, -1.6, 1.8, 11.5, 4.6, 3.6]], "MarketStallBlue": [[0, -.3, 1.8, 11.4, 5.4, 3.6]], "RuinColumn": [[-.27, -.62, 6.4, 4.2, 4, 12.8]],
    "DigMound": [[0, 0, .55, 4, 4, 1.1]], "DryGrass": [], "Pebbles": [],
}, "beach": {
    "Lighthouse": [[-1, -1, 3.3, 36, 26, 6.6], [10, 2, 25, 13, 13, 37], [-11, 0, 12, 15, 13, 11]],
    "ShipWreck": [[-10.4, -1, 7, 20, 14, 14], [17, 0, 6.5, 13, 14, 13], [5, 0, 12.6, 11, 12, 6]],
    "TikiBar": [[0, .2, 2.1, 18, 10.4, 4.2], [0, 4.9, 5, 17.4, 1, 10], [-8.6, -5.6, 3.4, 7, 2, 6.8], [0, .4, 12.6, 18, 10, 5]],
    "GiantSandcastle": [[-6.8, -1, 8, 14.4, 15, 16], [10.4, 0, 7, 8.6, 12, 14], [3.2, -1, 12, 6, 8, 7]],
    "SurfShack": HOUSE(12, []), "LifeguardStation": HOUSE(12, []),
    **{hut: [[0, -.6, 1.95, 13, 13.6, 3.9], [0, 1.4, 8.6, 10.6, 8.8, 9.4], [3.2, -9.2, 1.7, 3.5, 5.6, .4, 42]] for hut in ("StiltHut", "StiltHutB", "StiltHutC", "StiltHutD")},
    "PierWheel": [[0, 0, 6.6, 45, 18, 1.6]], "SeaCliffA": [[0, -1, 12, 46, 16, 24]], "SeaCliffB": [[0, -1, 12, 46, 16, 24]],
    "TidePool": [[0, 5.2, 1.3, 13, 4, 2.6], [0, -5.4, .9, 13, 3.8, 1.8], [-6.2, 0, 1, 4.4, 9, 2], [6.2, 0, 1, 4.4, 9, 2], [0, 0, .35, 9, 7.4, .7]],
    "DuneGrass": [], "ShellHeap": [],
}, "forest": {
    "RangerTower": [[x, y, 8, 3.4, 3.4, 16] for x in (-8.6, 8.6) for y in (-8.6, 8.6)] + [[0, 1.8, 5.5, 8.8, 3, 11], [5.2, 4.4, 1.3, 6.4, 3.6, 2.6], [0, 0, 32.4, 13.2, 13.2, 8.4]],
    "HollowTree": [[-9.4, 1.5, 8, 6, 15, 16], [9.4, 1.5, 8, 6, 15, 16], [0, 10, 8, 15, 6, 16], [-6.3, -8.8, 8, 4.8, 5.6, 16], [6.3, -8.8, 8, 4.8, 5.6, 16], [0, 1, 17, 20, 18, 8]],
    "LogCabin": HOUSE(12, [[-14.9, -15.9, 6.7, 6.4, 4.6, 13.4]]), "RangerHut": HOUSE(12, [[-12, -15.6, 2.7, 10, 3, 5.4]]),
    "OldBus": [[0, .6, 6.2, 11.4, 35.4, 12.4]],
    "CaveMouth": [[-17, -1, 12, 14, 14, 24], [17, -1, 12, 14, 14, 24], [0, 3, 13, 20, 8, 26]],
    "FootBridge": [[0, 0, 2.1, 9, 20, .8], [-4.35, 0, 4, .5, 20, 3], [4.35, 0, 4, .5, 20, 3]],
    "Waterfall": [[0, 3, 8, 26, 12, 16]], "FallenTrunk": [[-4.6, 0, 2.05, 18.4, 4, 4.1]], "CampfireRing": [[0, 0, .8, 5.2, 5.2, 1.6]],
    "TallPine": [[0, 0, 6, 3, 3, 12]], "PineFar": [[0, 0, 6, 2, 2, 12]], "GnarledOak": [[0, 0, 6, 6.4, 6, 12]],
    "ForestCliffA": [[0, -1, 12, 46, 13, 24]], "ForestCliffB": [[0, -1, 12, 46, 13, 24]], "FernPatch": [], "ForestLitter": [],
}}
STEM = ("Saguaro", "SaguaroSmall", "DeadTree", "TelegraphPole", "CowSkullPost", "DesertSign", "PalmTall", "PalmTwin", "LifeRing", "TikiFlame", "SilverBirch", "LanternPost")      # only the trunk stops people
KIND = {"desert": {                                                                                             # weight, material, colour, does it hide somebody
    "DinoSkull": ("Fixed", "Stone", "F0E4CB", 1), "PlaneFront": ("Fixed", "Metal", "A9B1B8", 1), "PlaneTail": ("Fixed", "Metal", "A9B1B8", 1), "PlaneWing": ("Fixed", "Metal", "A9B1B8", 0),
    "GiantRibs": ("Fixed", "Stone", "F0E4CB", 0), "WindPump": ("Fixed", "Wood", "8A5C42", 0), "RuinStairs": ("Fixed", "Stone", "DBA05A", 1), "LuggagePile": ("Light", "Cloth", "8A5C42", 0),
    "DesertSign": ("Light", "Wood", "6E5238", 0), "MarketStallBlue": ("Firm", "Wood", "3C7FC0", 0),
}, "beach": {"StiltHutB": ("Fixed", "Wood", "E0B23A", 1), "StiltHutC": ("Fixed", "Wood", "D982A0", 1), "StiltHutD": ("Fixed", "Wood", "2F9C8A", 1)},
        "forest": {"PineFar": ("Tall", "Wood", "5B4632", 0)}}
GONE = {"desert": ("CargoPlane", "RugStack", "JerryCans", "SandStones")}


def points(at):
    """Many points on the surface, evenly spread, in Blender axes."""
    v = np.load(at)["Body"][:, :3].astype("f8") + np.array(json.loads(at.with_suffix(".json").read_text())["parts"]["Body"]["centre"])
    t = v.reshape(-1, 3, 3)
    area = np.linalg.norm(np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0]), axis=1)
    rng = np.random.default_rng(1)
    pick = rng.choice(len(t), 40000, p=area / area.sum())
    a, b = rng.random((2, 40000))
    a, b = np.where(a + b > 1, 1 - a, a), np.where(a + b > 1, 1 - b, b)
    p = t[pick, 0] + (t[pick, 1] - t[pick, 0]) * a[:, None] + (t[pick, 2] - t[pick, 0]) * b[:, None]
    return np.stack([p[:, 0], -p[:, 2], p[:, 1]], 1)


def box(name, at):
    p = points(at)
    top = float(np.percentile(p[:, 2], 99))
    band = p[(p[:, 2] > min(.8, top * .3)) & (p[:, 2] < (3.4 if name in STEM else 7))]
    lo, hi = np.percentile(band[:, :2], 5, 0), np.percentile(band[:, :2], 95, 0)
    if name in STEM:                                              # around the thickest part, without arms and rubble
        mid = np.median(band[:, :2], 0)
        lo, hi = np.maximum(lo, mid - 1), np.minimum(hi, mid + 1)
    x, y, w, d = (lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2, max(1, hi[0] - lo[0]), max(1, hi[1] - lo[1])
    h = min(top, 12) if name in STEM else top * .92
    return [[round(float(v), 2) for v in (x, y, h / 2, w, d, h)]]


def main(place, models=None):
    models = pathlib.Path(models or ROOT / f"assets/.local/CapsuleRun/{place.title()}/models")
    out = ROOT / f"scripts/blender/shop/{place}.json"
    rows = json.loads(out.read_text(encoding="utf-8"))
    for name in GONE.get(place, ()):
        rows.pop(name, None)
    for at in sorted(models.glob("*.npz")):
        if at.stem in GONE.get(place, ()):
            continue
        row = rows.setdefault(at.stem, {})
        w, h, d = json.loads(at.with_suffix(".json").read_text())["size"]
        row["size"] = [round(w, 1), round(d, 1), round(h, 1)]
        row["solid"] = [[round(v, 2) for v in s] for s in SOLIDS[place][at.stem]] if at.stem in SOLIDS[place] else box(at.stem, at)
        if at.stem in KIND[place]:
            row["weight"], row["material"], row["colour"], hides = KIND[place][at.stem]
            row["hides"] = bool(hides)
        if at.stem not in SOLIDS[place]:
            print(at.stem, row["size"], row["solid"][0])
    out.write_text("{\n" + ",\n".join(f' "{n}": {json.dumps(r)}' for n, r in rows.items()) + "\n}\n", encoding="utf-8", newline="\n")


if __name__ == "__main__":
    main(*sys.argv[1:])

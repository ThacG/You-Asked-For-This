"""Writes src/run/shared/OpenPieces.luau from the sizes the model scripts of the open places give (scripts/blender/shop/<place>.json).

    python scripts/open_pieces.py [more.json ...]        files named here only fill gaps, for pieces that are not modelled yet

A model says: size, solid boxes as [x, y, z, w, d, h, tilt around X, tilt around Y] in Blender axes (front -Y, up +Z, degrees, tilts are optional), weight, material, colour, hides.
A model people can walk into has a block as well: the one box the planner sees. square: it only ever stands in quarter turns.
"""
import glob, json, os, sys

here = os.path.dirname(os.path.abspath(__file__))
PLACES = ("desert", "beach", "farm", "graveyard", "forest")
rows = {}
for path in [os.path.join(here, "blender", "shop", p + ".json") for p in PLACES] + sys.argv[1:]:
    if os.path.exists(path):
        for name, row in json.load(open(path, encoding="utf-8")).items():
            if not name.startswith("_"):
                rows.setdefault(name, row)

number = lambda v: ("%.2f" % v).rstrip("0").rstrip(".").replace("-0", "-0") or "0"
lines = []
for name in sorted(rows):
    row = rows[name]
    w, d, h = row["size"]
    # Studio looks along +Z where Blender looks along -Y.
    # Tilted ones have two angles more. Around X they turn the same way in both, around Blender's Y the other way.
    solids = ", ".join("{ %s }" % ", ".join(number(v) for v in (x, z, -y, sw, sh, sd, *([tilt[0], -(tilt + [0])[1]] if tilt else []))) for x, y, z, sw, sd, sh, *tilt in row.get("solid", []))
    more = ""
    if "block" in row:                                      # one box for the planner, when people can walk into the model
        x, y, z, sw, sd, sh = row["block"]
        more = ", block = { %s }" % ", ".join(number(v) for v in (x, z, -y, sw, sh, sd))
    if row.get("square"):
        more += ", square = true"
    lines.append('\t%s = { w = %s, d = %s, h = %s, class = "%s", made = "%s", color = "%s", solids = { %s }%s },' % (
        name, number(w), number(d), number(h), row.get("weight", "Fixed"), row.get("material", "Wood"), row.get("colour", "8C8C8C").lstrip("#").upper(), solids, more))
out = os.path.join(here, "..", "src", "run", "shared", "OpenPieces.luau")
with open(out, "w", encoding="utf-8", newline="\n") as f:
    f.write("--!strict\n-- Written by scripts/open_pieces.py from the model scripts, do not edit. What stands in the open places: the size of the whole model, and\n"
            "-- the boxes that stop people as { x, y, z, w, h, d, tilt around X, tilt around Z } around the middle of its foot, looking along +Z.\n"
            "return {\n%s\n} :: { [string]: any }\n" % "\n".join(lines))
print(len(rows), "pieces")

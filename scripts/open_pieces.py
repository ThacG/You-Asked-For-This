"""Writes src/run/shared/OpenPieces.luau from the sizes the model scripts of the open places give (scripts/blender/shop/<place>.json or scripts/blender/<place>/<place>.json).

    python scripts/open_pieces.py [more.json ...]        files named here only fill gaps, for pieces that are not modelled yet

A model says: size, solid boxes as [x, y, z, w, d, h, tilt around X, tilt around Y] in Blender axes (front -Y, up +Z, degrees, tilts are optional), weight, material, colour, hides.
moving: parts of their own, as name, at and turn around Z.
A model people can walk into has a block as well: the one box the planner sees. square: it only ever stands in quarter turns. floor: the numbers of the boxes somebody walks on.
"""
import glob, json, os, sys

here = os.path.dirname(os.path.abspath(__file__))
PLACES = ("desert", "beach", "farm", "graveyard", "forest", "museum", "castle", "arctic", "circus", "hotel", "candy", "volcano", "underwater", "moon", "airport", "jungle", "pool", "zoo", "cruise", "themepark")
TOWN = os.path.join(here, "blender", "city", "town.json")
HOMES = ("Diner", "LaunderetteHouse")                       # people walk in, so the planner has to see their walls
NAMES = {"farm": {"StoneWell": "FarmWell"}, "arctic": {"IronBrazier": "SnowBrazier"}, "volcano": {"StoneHead": "TickleHead"}, "moon": {"CrystalCluster": "MoonCrystals"}, "airport": {"LuggagePile": "TerminalBags"}, "jungle": {"FallenTrunk": "GorgeTrunk"}, "zoo": {"TicketBooth": "ZooBooth"}}  # other places have those names, and pieces are found by name. stage.py uses this too
SQUARE = ("RedBarn", "SlothTemple")
BLOCKS = {"KapokTree": [0, 0, 15, 15, 15, 30]}             # its roots reach further, but they are low and everybody jumps over them. See Open/Vale
FLOORS = {"SlothTemple": (7.4, 10.5)}                       # buildings with a raised floor: boxes that come closer to the middle than this and end below that are walked on


def town(name, row):
    """Pieces of the city stand in quarter turns and nobody walks through them, so one box each is enough to plan with."""
    row = dict(row)
    if row["size"][2] > 25:                                 # only giants bring a house down
        row["weight"] = "Fixed"
    low = [s for s in row.get("solid", []) if s[2] - s[5] / 2 < 8]
    if low and name not in HOMES:
        x1, x2 = min(s[0] - s[3] / 2 for s in low), max(s[0] + s[3] / 2 for s in low)
        y1, y2 = min(s[1] - s[4] / 2 for s in low), max(s[1] + s[4] / 2 for s in low)
        high = max(s[2] + s[5] / 2 for s in row["solid"])
        row["block"] = [(x1 + x2) / 2, (y1 + y2) / 2, high / 2, x2 - x1, y2 - y1, high]
    return row


# boxes for roofs, stairs and walls that the scripts of the models left open, in the axes of Studio. scripts/quality/solid_fit.py finds
# more, hand is written by hand. without: the numbers of older boxes they replace
MORE = json.load(open(os.path.join(here, "blender", "more_solids.json"), encoding="utf-8"))
rows = {}
for path in [f for p in PLACES for f in (os.path.join(here, "blender", "shop", p + ".json"), os.path.join(here, "blender", p, p + ".json"))] + [TOWN] + sys.argv[1:]:
    if os.path.exists(path):
        for name, row in json.load(open(path, encoding="utf-8")).items():
            if not name.startswith("_"):
                name = NAMES.get(os.path.basename(path)[:-5], {}).get(name, name)
                rows.setdefault(name, town(name, row) if path == TOWN else {**row, "square": True} if name in SQUARE else row)

number = lambda v: ("%.2f" % v).rstrip("0").rstrip(".").replace("-0", "-0") or "0"
lines = []
for name in sorted(rows):
    row = rows[name]
    w, d, h = row["size"]
    # Studio looks along +Z where Blender looks along -Y.
    # Tilted ones have two angles more. Around X they turn the same way in both, around Blender's Y the other way.
    own = [(x, z, -y, sw, sh, sd, *([tilt[0], -(tilt + [0])[1]] if tilt else [])) for x, y, z, sw, sd, sh, *tilt in row.get("solid", [])]
    extra = MORE.get(name, {})
    own = [s for i, s in enumerate(own) if i + 1 not in extra.get("without", [])]
    solids = ", ".join("{ %s }" % ", ".join(number(v) for v in s) for s in own + extra.get("hand", []) + extra.get("more", []))
    more = ", shown = %d" % len(own) if extra else ""   # how many of them a camera may stop at
    row = {**({"block": BLOCKS[name]} if name in BLOCKS else {}), **row}
    if "block" in row:                                      # one box for the planner, when people can walk into the model
        x, y, z, sw, sd, sh = row["block"]
        more += ", block = { %s }" % ", ".join(number(v) for v in (x, z, -y, sw, sh, sd))
    if name in FLOORS:                                      # which of the boxes, counted from 1
        near, high = FLOORS[name]
        more += ", floor = { %s }" % ", ".join(str(i + 1) for i, s in enumerate(row["solid"]) if abs(s[0]) - s[3] / 2 < near and s[2] + s[5] / 2 < high)
    if row.get("square"):
        more += ", square = true"
    if "moving" in row:                                     # parts that clients turn: where they sit, and which way they look
        more += ", moving = { %s }" % ", ".join('{ "%s", %s }' % (m["name"], ", ".join(number(v) for v in (m["at"][0], m["at"][2], -m["at"][1], m["turn"]))) for m in row["moving"])
    lines.append('\t%s = { w = %s, d = %s, h = %s, class = "%s", made = "%s", color = "%s", solids = { %s }%s },' % (
        name, number(w), number(d), number(h), row.get("weight", "Fixed"), row.get("material", "Wood"), row.get("colour", "8C8C8C").lstrip("#").upper(), solids, more))
out = os.path.join(here, "..", "src", "run", "shared", "OpenPieces.luau")
with open(out, "w", encoding="utf-8", newline="\n") as f:
    f.write("--!strict\n-- Written by scripts/open_pieces.py from the model scripts, do not edit. What stands in the open places: the size of the whole model, and\n"
            "-- the boxes that stop people as { x, y, z, w, h, d, tilt around X, tilt around Z } around the middle of its foot, looking along +Z.\n"
            "return {\n%s\n} :: { [string]: any }\n" % "\n".join(lines))
print(len(rows), "pieces")

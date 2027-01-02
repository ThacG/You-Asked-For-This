"""Compares what a model shows with the boxes that stop people, for every piece of furniture of every place. Worst first.

    python scripts/quality/solid.py [Place or Piece ...] [--all] [--stop]

Needs NumPy, Lune and the exported models in assets/.local/CapsuleRun, no Blender. Answers with 1 when something is open.
--all also lists what stays open on purpose.

fall   somebody standing on a surface they can see sinks or falls through it
walk   somebody walks through a wall or a body they can see
air    a box stands where nothing is to be seen, and somebody can get there
stop   with --stop: the same above something open to the sky, an invisible wall on a stair, a deck or a roof
"""
import json
import subprocess
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

import gate
from solid_open import OPEN

ROOT = Path(__file__).resolve().parents[2]
LOCAL = gate.LOCAL / "CapsuleRun"                           # the main folder, also from a worktree
# The order of ShopDress.Load. A later place that has a model of the same name replaces it.
INSIDE = ("Shop", "Office", "School", "Hospital", "Prison", "Mansion", "Station", "Cavern", "Museum", "Hotel", "Airport", "Pool", "Cruise", "PrisonHall", "StationHall", "SchoolHall", "HospitalHall", "Manor", "Flights")
ORDER = ("Shop", "Office", "School", "Hospital", "Prison", "Mansion", "Station", "Forest", "Beach", "Museum", "Circus", "Castle", "Desert", "Cavern", "Graveyard", "Town", "Farm", "Keep", "Arctic", "Candy", "Fair", "Hotel", "Finds",
         "Volcano", "Underwater", "Moon", "Airport", "Jungle", "Pool", "Zoo", "Cruise", "ThemePark", "PrisonHall", "StationHall", "SchoolHall", "HospitalHall", "Manor", "Flights")
NAMES = {"Farm": {"StoneWell": "FarmWell"}, "Arctic": {"IronBrazier": "SnowBrazier"}, "Volcano": {"StoneHead": "TickleHead", "Basket": "LiftCage"}, "Moon": {"CrystalCluster": "MoonCrystals"},
         "Airport": {"LuggagePile": "TerminalBags"}, "Jungle": {"FallenTrunk": "GorgeTrunk"}, "Zoo": {"TicketBooth": "ZooBooth"}}
CELL = 0.5                                                 # studs of one square of the plans below
SINK, PRESS = 1.0, 1.5                                     # so far a foot and a shoulder may go in
LEAST = {"fall": 4, "walk": 5, "air": 3, "stop": 6}                   # square studs that count


def load(path):
    """Every triangle of a model in studs, around the middle of its foot, looking along +Z, and which way it looks."""
    blob, parts = np.load(path), json.loads(path.with_suffix(".json").read_text(encoding="utf-8"))["parts"]
    points, looks = [], []
    for name in blob.files:
        if name in parts:
            a = blob[name].astype("f8").reshape(-1, 3, blob[name].shape[-1])
            points.append(a[:, :, :3] + parts[name]["centre"])
            looks.append(a[:, :, 3:6].mean(1))
    return np.concatenate(points), np.concatenate(looks)


def sample(tris, looks, each):
    """Points spread evenly over the triangles, about one on every `each` squared studs."""
    cross = np.cross(tris[:, 1] - tris[:, 0], tris[:, 2] - tris[:, 0])
    size = np.linalg.norm(cross, axis=1)
    flat = cross / np.maximum(size, 1e-9)[:, None]
    flat *= np.where((flat * looks).sum(1) < 0, -1, 1)[:, None]
    count = np.ceil(size / 2 / each ** 2).astype(int).clip(1)
    which = np.repeat(np.arange(len(tris)), count)
    nth = np.arange(len(which)) - np.repeat(np.cumsum(count) - count, count)
    u = (nth + 0.5) / count[which]
    v = (nth * 0.6180339887 + 0.37) % 1
    u = np.sqrt(u)
    t = tris[which]
    return t[:, 0] * (1 - u)[:, None] + t[:, 1] * (u * (1 - v))[:, None] + t[:, 2] * (u * v)[:, None], flat[which]


def frame(box):
    """Middle, half size and turn of a box, as CFrame.Angles(tilt, 0, roll) turns it."""
    x, y, z, w, h, d, *tilt = box
    a, b = np.radians((list(tilt) + [0, 0])[:2])
    rx = np.array([[1, 0, 0], [0, np.cos(a), -np.sin(a)], [0, np.sin(a), np.cos(a)]])
    rz = np.array([[np.cos(b), -np.sin(b), 0], [np.sin(b), np.cos(b), 0], [0, 0, 1]])
    return np.array([x, y, z]), np.array([w, h, d]) / 2, rx @ rz


def outside(points, boxes):
    """How far each point is from the nearest box. 0 inside."""
    best = np.full(len(points), 99.0)
    for box in boxes:
        mid, half, turn = frame(box)
        over = np.maximum(np.abs((points - mid) @ turn) - half, 0)
        best = np.minimum(best, np.sqrt((over ** 2).sum(1)))
    return best


def span(x, z, boxes):
    """For every column the lower and the upper end of each box there, nan where it is not."""
    out = []
    for box in boxes:
        mid, half, turn = frame(box)
        low, high = np.full(len(x), -1e9), np.full(len(x), 1e9)
        start = np.stack([x - mid[0], np.zeros(len(x)), z - mid[2]], 1) @ turn
        for axis in range(3):
            slope = turn[1, axis]
            if abs(slope) < 1e-6:
                away = np.abs(start[:, axis]) > half[axis]
                low[away], high[away] = 1, 0
            else:
                a, b = (-half[axis] - start[:, axis]) / slope, (half[axis] - start[:, axis]) / slope
                low, high = np.maximum(low, np.minimum(a, b)), np.minimum(high, np.maximum(a, b))
        gone = low > high
        out.append((np.where(gone, np.nan, low + mid[1]), np.where(gone, np.nan, high + mid[1])))
    return out


def grow(grid, steps):
    for _ in range(steps):
        new = grid.copy()
        new[1:] |= grid[:-1]
        new[:-1] |= grid[1:]
        new[:, 1:] |= grid[:, :-1]
        new[:, :-1] |= grid[:, 1:]
        grid = new
    return grid


def grow3(grid, steps):
    """Grows a block sideways only."""
    for _ in range(steps):
        new = grid.copy()
        new[1:] |= grid[:-1]
        new[:-1] |= grid[1:]
        new[:, :, 1:] |= grid[:, :, :-1]
        new[:, :, :-1] |= grid[:, :, 1:]
        grid = new
    return grid


def reached(wall):
    """Where a person gets to from outside. wall: a plan of what is in the way."""
    free = ~wall
    now = np.zeros_like(free)
    now[0], now[-1], now[:, 0], now[:, -1] = free[0], free[-1], free[:, 0], free[:, -1]
    while True:
        new = grow(now, 1) & free
        if (new == now).all():
            return now
        now = new


def patches(cells):
    """Groups of touching cells, largest first. cells: whole numbers (x, y, z)."""
    left, out = {tuple(c) for c in cells}, []
    near = [(a, b, c) for a in (-1, 0, 1) for b in (-1, 0, 1) for c in (-1, 0, 1)]
    while left:
        first = left.pop()
        group, todo = [first], [first]
        while todo:
            x, y, z = todo.pop()
            for a, b, c in near:
                one = (x + a, y + b, z + c)
                if one in left:
                    left.remove(one)
                    group.append(one)
                    todo.append(one)
        out.append(np.array(group))
    return sorted(out, key=lambda g: -len(g))


class Model:
    """Points all over a model, and a plan in squares of half a stud of where it is."""

    def __init__(self, path, moving=()):
        tris, looks = load(path)
        for part, x, y, z, turn in moving:
            if Path(part).exists():
                a = np.radians(turn)
                spin = np.array([[np.cos(a), 0, np.sin(a)], [0, 1, 0], [-np.sin(a), 0, np.cos(a)]])
                t, l = load(Path(part))
                tris, looks = np.concatenate([tris, t @ spin.T + [x, y, z]]), np.concatenate([looks, l @ spin.T])
        self.points, self.flat = sample(tris, looks, 0.4)
        self.low = np.minimum(self.points.min(0), [-3, 0, -3]) - 4
        high = np.maximum(self.points.max(0), [3, 6, 3]) + 4
        self.size = np.ceil((high - self.low) / CELL).astype(int) + 1
        self.grid = np.zeros(self.size, bool)
        self.at = ((self.points - self.low) / CELL).astype(int)
        self.grid[self.at[:, 0], self.at[:, 1], self.at[:, 2]] = True
        self.base = int((0 - self.low[1]) / CELL)

    def stands(self, boxes):
        """Where somebody can stand, with room for a head, and how far they sink in there. The ground holds too."""
        top = (self.flat[:, 1] > 0.5) & (self.points[:, 1] > 1.6)
        spots, cell = self.points[top], self.at[top]
        room = np.ones(len(spots), bool)
        for up in range(4, 9):
            room &= ~self.grid[cell[:, 0], np.minimum(cell[:, 1] + up, self.size[1] - 1), cell[:, 2]]
        spots = spots[room]
        under = np.zeros(len(spots))
        for a, b in span(spots[:, 0], spots[:, 2], boxes):
            fits = ~np.isnan(a) & (a <= spots[:, 1] + 0.5)
            under = np.where(fits, np.maximum(under, np.minimum(b, spots[:, 1])), under)
        return spots, spots[:, 1] - under

    def slab(self, y0=1, y1=5):
        """The plan of what is to be seen between two heights."""
        return self.grid[:, self.base + int(y0 / CELL):self.base + int(y1 / CELL)].any(1)

    def plan(self, boxes, y0=1.5, y1=4.5):
        """The same for the boxes."""
        ix, iz = np.indices(self.size[[0, 2]])
        x, z = self.low[0] + (ix.ravel() + 0.5) * CELL, self.low[2] + (iz.ravel() + 0.5) * CELL
        full = np.zeros(len(x), bool)
        for a, b in span(x, z, boxes):
            full |= ~np.isnan(a) & (b > y0) & (a < y1)
        return full.reshape(ix.shape)


def squares(spots, wrong):
    """The squares of one stud in which most points are wrong."""
    cells, number = np.unique(np.floor(spots).astype(int), axis=0, return_inverse=True)
    number = number.ravel()
    return cells, number, np.bincount(number, wrong) / np.bincount(number) > 0.5


def check(name, path, boxes, moving):
    model, boxes, found = Model(path, moving), boxes or [], []

    # fall: surfaces somebody can stand on
    spots, gap = model.stands(boxes)
    if len(spots):
        cells, number, wrong = squares(spots, gap > SINK)
        deep = np.zeros(len(cells))
        np.maximum.at(deep, number, gap)
        bad = {tuple(c): deep[i] for i, c in enumerate(cells) if wrong[i]}
        for group in patches(bad):
            plan = {(x, z) for x, _, z in group.tolist()}
            broad = {(x + a, z + b) for x, z in plan if {(x + 1, z), (x, z + 1), (x + 1, z + 1)} <= plan for a in (0, 1) for b in (0, 1)}  # not the top of a rail
            if len(broad) >= LEAST["fall"]:
                found.append(("fall", len(broad), group.min(0).tolist(), (group.max(0) + 1).tolist(), float(np.median([bad[tuple(c)] for c in group.tolist()]))))

        # stop: a box in the room above those surfaces, with nothing of the model near it
        full = grow3(model.grid, 2)
        sky = np.where(model.grid.any(1), model.size[1] - 1 - model.grid[:, ::-1].argmax(1), 0)
        cell = ((spots - model.low) / CELL).astype(int)
        clear = sky[cell[:, 0], cell[:, 2]] <= cell[:, 1] + 1
        for up in range(5, 9):
            clear &= ~full[cell[:, 0], np.minimum(cell[:, 1] + up, model.size[1] - 1), cell[:, 2]]
        held = np.zeros(len(spots), bool)
        for a, b in span(spots[:, 0], spots[:, 2], boxes):
            held |= ~np.isnan(a) & (b > spots[:, 1] + 2) & (a < spots[:, 1] + 4.5)
        cells, _, wrong = squares(spots, held & clear)
        for group in patches(cells[wrong]):
            if len(group) >= LEAST["stop"]:
                found.append(("stop", len(group), group.min(0).tolist(), (group.max(0) + 1).tolist(), 0.0))

    # walk: upright surfaces beside somebody who stands on the ground
    side = (np.abs(model.flat[:, 1]) < 0.6) & (model.points[:, 1] > 1) & (model.points[:, 1] < 5)
    spots = model.points[side]
    if len(spots):
        cells, _, wrong = squares(spots, outside(spots, boxes) > PRESS)
        for group in patches(cells[wrong]):
            ends = group.max(0) - group.min(0) + 1
            if ends[1] >= 2 and max(ends[0], ends[2]) >= 2 and len(group) >= LEAST["walk"]:
                found.append(("walk", len(group), group.min(0).tolist(), (group.max(0) + 1).tolist(), 0.0))

    # air: boxes where somebody can be and nothing is to be seen
    slab = model.slab()
    free = reached(grow(slab, 1)) & ~grow(slab, 3) & model.plan(boxes)
    ix, iz = np.nonzero(free)
    for group in patches(np.stack([ix, ix * 0, iz], 1)):
        if len(group) * CELL ** 2 >= LEAST["air"]:
            a, b = model.low + group.min(0) * CELL, model.low + (group.max(0) + 1) * CELL
            found.append(("air", len(group) * CELL ** 2, [round(a[0], 1), 0, round(a[2], 1)], [round(b[0], 1), 5, round(b[2], 1)], 0.0))
    return name, found


def excused(name, one, feet=()):
    kind, _, a, b, _ = one
    for rule in OPEN.get(name, []):
        zone = rule.get("zone", [-999, -999, -999, 999, 999, 999])
        if kind in rule["what"] and all(a[i] >= zone[i] - 0.6 and b[i] <= zone[i + 3] + 0.6 for i in range(3)):
            return rule["why"]
    # feet: the boxes the maps were laid out with. A wider one and the planner finds no land for the piece, see trim in solid_fit.py
    if feet and kind != "air" and a[1] < 8:
        low, high = [min(f[i] - f[i + 3] / 2 for f in feet) for i in (0, 2)], [max(f[i] + f[i + 3] / 2 for f in feet) for i in (0, 2)]
        if b[0] <= low[0] + 1 or a[0] >= high[0] - 1 or b[2] <= low[1] + 1 or a[2] >= high[1] - 1:
            return "roots, steps and eaves further out than the ground the maps keep free for this"
    return None


def weight(one):
    kind, size, a, b, deep = one
    return size * (3 if kind == "fall" and deep > 2.5 else 1) * (0.4 if kind == "fall" and a[1] > 20 else 1)


def pieces():
    """Every piece with a model: name, file, boxes and moving parts. And where each comes from, and all rows."""
    lune = gate.LOCAL / "tools/lune.exe"
    rows = json.loads(subprocess.run([str(lune) if lune.exists() else "lune", "run", "scripts/luau/pieces"], cwd=ROOT, capture_output=True, check=True).stdout)
    files, home = {}, {}
    for place in ORDER:
        for path in sorted((LOCAL / place / "models").glob("*.npz")):
            baked = LOCAL / place / "baked/models" / path.name
            name = NAMES.get(place, {}).get(path.stem, path.stem)
            files[name], home[name] = baked if baked.exists() else path, place
    todo = []
    for name, row in rows.items():
        if name in files:
            boxes = row["solids"] or None
            if not boxes and (row["solids"] is False or home[name] in INSIDE):   # Rooms.luau puts one box of its whole size there
                boxes = [[0, row["h"] / 2, 0, row["w"], row["h"], row["d"]]]
            todo.append((name, files[name], boxes, [(str(files[m[0]]), *m[1:5]) for m in row["moving"] or [] if m[0] in files]))
    return todo, home, rows


def main():
    todo, home, rows = pieces()
    bare = sorted(set(rows) - {t[0] for t in todo})
    want = [a for a in sys.argv[1:] if not a.startswith("--")]
    todo = [t for t in todo if not want or t[0] in want or home[t[0]] in want]
    count = {}
    for name, *_ in todo:
        count[home[name]] = count.get(home[name], 0) + 1
    lines, calm = [], 0
    with ProcessPoolExecutor(6) as pool:
        for name, found in pool.map(check, *zip(*todo), chunksize=4):
            for one in found:
                why = excused(name, one, [f for f in (rows[name]["solids"] or [])[:rows[name].get("shown") or None] if f[1] - f[4] / 2 < 8])
                calm += why is not None
                if why is None or "--all" in sys.argv:
                    lines.append((why is None, weight(one), name, one, why))
    lines.sort(key=lambda l: (not l[0], -l[1]))
    if "--stop" not in sys.argv:                             # old boxes are often a little larger than their model, so this is only for looking
        lines = [l for l in lines if l[3][0] != "stop"]
    for _, _, name, (kind, size, a, b, deep), why in lines:
        print(f"{home[name]:12} {name:18} {kind}  {size:6.1f}  x {a[0]:g}..{b[0]:g}  y {a[1]:g}..{b[1]:g}  z {a[2]:g}..{b[2]:g}" + (f"  {deep:.1f} deep" if kind == "fall" else "") + (f"   ON PURPOSE: {why}" if why else ""))
    print(f"{len(todo)} pieces checked:", ", ".join(f"{p} {n}" for p, n in count.items()))
    print(f"{sum(l[0] for l in lines)} open, {calm} open on purpose. {len(bare)} pieces have no model yet" + (": " + ", ".join(bare) if "--all" in sys.argv else ""))
    return any(l[0] for l in lines)


if __name__ == "__main__":
    sys.exit(main())

"""Finds the boxes a model still needs so that nobody walks or falls through it, and writes them to scripts/blender/more_solids.json.

    python scripts/quality/solid_fit.py Piece ...        then python scripts/open_pieces.py

A roof or a flight of stairs gets slabs with its own slope, a wall or a rock upright boxes. What solid_open.py leaves open stays open.
The hand of a piece are boxes somebody wrote down, without are numbers of older boxes they replace. Both stay as they are.
Look at the result, with solid.py and in Studio: a box may cover no doorway.
"""
import json
import sys
from concurrent.futures import ProcessPoolExecutor

import numpy as np

import solid
from solid import CELL, Model, grow, outside, reached

OUT = solid.ROOT / "scripts/blender/more_solids.json"
BODIES, SLABS = 8, 10                                      # at most so many of each, and fewer for what is small
WIDE = (2, 4, 5, 7, 12, 14)                                # bodies the planner sends through, Layout.Body on both sides


def best(grid):
    """The rectangle with the largest sum: sum, x0, x1, z0, z1, the ends not included."""
    flip = grid.shape[0] > grid.shape[1]
    g = grid.T if flip else grid
    total = np.concatenate([np.zeros((1, g.shape[1])), np.cumsum(g, 0)])
    top = (0.0, 0, 0, 0, 0)
    for a in range(g.shape[0]):
        run = np.concatenate([np.zeros((g.shape[0] - a, 1)), np.cumsum(total[a + 1:] - total[a], 1)], 1)
        least = np.minimum.accumulate(run, 1)
        gain = run - least
        k = int(gain.argmax())
        row, end = divmod(k, gain.shape[1])
        if gain[row, end] > top[0]:
            start = int(run[row, :end + 1].argmin())
            top = (float(gain[row, end]), a, a + 1 + row, start, end)
    s, a, b, c, d = top
    return (s, c, d, a, b) if flip else top


def excluded(name, kind, points):
    """Which points lie where a piece is open on purpose."""
    out = np.zeros(len(points), bool)
    for rule in solid.OPEN.get(name, []):
        if kind in rule["what"]:
            zone = rule.get("zone", [-999, -999, -999, 999, 999, 999])
            out |= ((points >= zone[:3]) & (points <= zone[3:])).all(1)
    return out


def bodies(name, model, boxes, most):
    new = []
    seen = model.slab(1.5, 5)
    within = ~reached(grow(seen, 1)) & ~grow(seen, 1)
    body = seen | within
    ix, iz = np.indices(body.shape)
    spots = np.stack([model.low[0] + (ix.ravel() + .5) * CELL, np.full(ix.size, 3.0), model.low[2] + (iz.ravel() + .5) * CELL], 1)
    calm = excluded(name, "walk", spots).reshape(body.shape)
    tall = np.where(model.grid.any(1), model.size[1] - 1 - model.grid[:, ::-1].argmax(1), 0)
    for _ in range(most):
        bare = seen & ~grow(model.plan(boxes + new), 3) & ~calm
        gain, a, b, c, d = best(np.where(bare, 1.0, np.where(body, 0.004, -2.5)))
        part = model.grid[a:b, :, c:d]
        if bare[a:b, c:d].sum() < 9 or not part.any():
            break
        layers = part.sum((0, 2))
        need = max(1, 0.3 * min(b - a, d - c))
        top = model.base + 4
        while (layers[top + 1:top + 4] >= need).any():
            top += 1
        top = min(top, int(np.percentile(tall[a:b, c:d][model.grid[a:b, :, c:d].any(1)], 65 if min(b - a, d - c) * CELL < 3 else 12)))  # a wall up to its top, a rock where it is wide
        first = model.base + int(np.argmax(layers[model.base:] > 0))
        y0, y1 = (0 if first < model.base + 4 else (first - model.base) * CELL), (top + 1 - model.base) * CELL
        if y1 - y0 < 1:
            y1 = y0 + 1
        x0, x1, z0, z1 = model.low[0] + a * CELL, model.low[0] + b * CELL, model.low[2] + c * CELL, model.low[2] + d * CELL
        new.append([(x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2, x1 - x0, y1 - y0, z1 - z0])
    return new


def slabs(name, model, boxes, least, most):
    new, random = [], np.random.default_rng(7)
    for _ in range(most):
        spots, gap = model.stands(boxes + new)
        bare = (gap > 0.8) & ~excluded(name, "fall", spots)
        if bare.sum() < 20:
            break
        top, pick = 0.0, None
        for seed in spots[bare][random.integers(0, bare.sum(), 36)]:
            for reach in (2.5, 5):
                near = spots[((spots - seed) ** 2).sum(1) < reach ** 2]
                if len(near) < 12:
                    continue
                mid = near.mean(0)
                up = np.linalg.svd(near - mid, full_matrices=False)[2][2]
                up = up if up[1] > 0 else -up
                if up[1] < 0.52:
                    continue
                if up[1] > 0.995:
                    up = np.array([0.0, 1, 0])
                a, b = np.arctan2(up[2], up[1]), np.arcsin(-up[0])
                turn = solid.frame([0, 0, 0, 1, 1, 1, round(np.degrees(a), 1), round(np.degrees(b), 1)])[2]
                on, every = (spots - mid) @ turn, (model.points - mid) @ turn
                lies = np.abs(on[:, 1]) < 0.6
                if lies.sum() < 12:
                    continue
                shift = float(np.median(on[lies][:, 1]))
                broad = every[np.abs(every[:, 1]) < 2][:, [0, 2]]
                low = broad.min(0)
                size = ((broad.max(0) - low) / CELL).astype(int) + 1
                value = np.full(size, -1.5)
                flat = lambda p: ((p[:, [0, 2]] - low) / CELL).astype(int)
                at = flat(every[np.abs(every[:, 1] - shift) < 0.9])
                value[at[:, 0], at[:, 1]] = 0
                at = flat(on[lies & bare])
                value[at[:, 0], at[:, 1]] = 1
                gain, x0, x1, z0, z1 = best(value)
                if gain > top:
                    thick = 1.0
                    centre = mid + turn @ np.array([low[0] + (x0 + x1) / 2 * CELL, shift - thick / 2, low[1] + (z0 + z1) / 2 * CELL])
                    top, pick = gain, [*centre, (x1 - x0) * CELL, thick, (z1 - z0) * CELL, np.degrees(a), np.degrees(b)]
        if top * CELL ** 2 < least or not pick:
            break
        new.append(pick[:6] if abs(pick[6]) + abs(pick[7]) < 0.5 else pick)
    return new


def ground(box):
    """Where a box stands in the way of somebody on the ground, as Field.boxes sees it: x0, x1, z0, z1, or None."""
    x, y, z, w, h, d, *tilt = box
    a, b = np.radians((list(tilt) + [0, 0])[:2])
    if y - h / 2 >= 8 or y + h / 2 < 0.3:
        return None
    w, d = w * np.cos(b) + h * abs(np.sin(b)), d * np.cos(a) + h * abs(np.sin(a))
    return x - w / 2, x + w / 2, z - d / 2, z + d / 2


def trim(own, new, room=1.0):
    """Cuts new boxes off where they reach further out on the ground than the boxes the maps were laid out with. Otherwise the planner
    finds no land for the piece, or no way to its door. Roots, steps and porches outside of that stay open."""
    feet = [g for g in map(ground, own) if g]
    if not feet:
        return [b for b in new if ground(b) is None]
    feet = np.array(feet)
    low, high = (feet[:, 0].min() - room, feet[:, 2].min() - room), (feet[:, 1].max() + room, feet[:, 3].max() + room)
    out = []
    for box in new:
        box = list(box)
        turn = solid.frame(box)[2]
        for axis, size in ((0, 3), (2, 5)):
            for side in (-1, 1):
                def over():
                    g = ground(box)
                    ends = g and ((low[0] - g[0], g[1] - high[0]) if axis == 0 else (low[1] - g[2], g[3] - high[1]))
                    return bool(g) and ends[side > 0] > 0.01
                while box[size] > 0.5 and over():
                    step = min(0.25, box[size] - 0.25)
                    box[size] -= step
                    for i in range(3):
                        box[i] -= turn[i, axis] * side * step / 2
        if min(box[3], box[5]) >= 0.5 and max(box[3], box[5]) >= 1:
            out.append([round(v, 1 if i > 5 else 2) for i, v in enumerate(box)])
    return out


def shut(feet, bodies=WIDE):
    """For bodies of several widths: how many squares are free but cut off from outside, and how many are left to walk on."""
    if not feet:
        return [(0, 0)] * len(bodies)
    feet = np.array(feet)
    x = np.arange(feet[:, 0].min() - 8, feet[:, 1].max() + 8, CELL)
    z = np.arange(feet[:, 2].min() - 8, feet[:, 3].max() + 8, CELL)
    out = []
    for wide in bodies:
        full, r = np.zeros((len(x), len(z)), bool), wide / 2
        for a, b, c, d in feet:
            full |= ((x > a - r) & (x < b + r))[:, None] & ((z > c - r) & (z < d + r))[None]
        free = reached(full)
        out.append(((~full & ~free).sum(), free.sum()))
    return out


def passable(own, new):
    """Leaves out new boxes that cut a part of a house or the room under a roof off from its door. Then a map has pockets without a way out."""
    low = [b for b in new if ground(b)]
    keep = [b for b in new if not ground(b)]
    have = [ground(b) for b in own if ground(b)]
    first = before = shut(have)
    for box in sorted(low, key=lambda b: -b[3] * b[4] * b[5]):
        now = shut(have + [ground(box)])
        a, b, c, d = ground(box)
        if all(n[0] <= f[0] + 4 for n, f in zip(now, first)) and all(
                p[1] - n[1] <= ((b - a + w) * (d - c + w)) / CELL ** 2 * 1.15 + 6 for p, n, w in zip(before, now, WIDE)):
            keep.append(box)
            have.append(ground(box))
            before = now
    return [b for b in new if b in keep]


def fit(name, path, boxes, moving):
    model, boxes = Model(path, moving), boxes or []
    wide = np.ptp(model.points[:, 0]) * np.ptp(model.points[:, 2])
    few = 0.35 if wide < 200 else 0.6 if wide < 700 else 1
    new = bodies(name, model, boxes, round(BODIES * few))
    new += slabs(name, model, boxes + new, 4 if wide < 200 else 5 if wide < 700 else 9, round(SLABS * (few if wide < 2500 else 1.6)))
    return name, passable(boxes, trim(boxes, new))


def main():
    want = sys.argv[1:]
    todo, _, rows = solid.pieces()
    book = json.loads(OUT.read_text(encoding="utf-8")) if OUT.exists() else {}
    jobs = []
    for name, path, boxes, moving in todo:
        if name in want:
            own = len(book.get(name, {}).get("more", []))  # without what was found last time
            jobs.append((name, path, boxes[:-own] if own else boxes, moving))
    with ProcessPoolExecutor(8) as pool:
        for name, new in pool.map(fit, *zip(*jobs)):
            book[name] = {**book.get(name, {}), "more": new}
            print(name, len(new))
    OUT.write_text("{\n" + ",\n".join(f'"{n}": {json.dumps(book[n])}' for n in sorted(book)) + "\n}\n", encoding="utf-8", newline="\n")


if __name__ == "__main__":
    main()

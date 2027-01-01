"""Finds what would flicker in the office hall. Roblox draws a Texture on a block slightly towards the camera, further with every stud of
distance, so a surface close in front of one loses against it from some angles. Lists every such surface of a model with its gap. Backs of models that touch the
block are in the list too, nobody sees those.

  python scripts/blender/offices/clash.py [gap in studs, .3 if left out]"""
import json
import math
import pathlib
import sys

import numpy as np

sys.dont_write_bytecode = True
HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import layout as L

MODELS, NEAR = HERE.parents[2]/"assets/.local/CapsuleRun/Offices/baked/models", float(sys.argv[1]) if len(sys.argv) > 1 else .3
loaded, found = {}, {}


def triangles(model):
    if model not in loaded:
        npz, head = np.load(MODELS/f"{model}.npz", allow_pickle=True), json.loads((MODELS/f"{model}.json").read_text())
        loaded[model] = [(slot, mesh(npz[slot], part)) for slot, part in head["parts"].items()]
    return loaded[model]


def mesh(a, part):
    """Corners of all triangles, in the axes of the model."""
    points = np.asarray(a, float).reshape(-1, a.shape[-1])[:, :3]
    return points.reshape(-1, 3, 3)+np.array(part["centre"])


def faces():
    for s in L.SOLID:
        if not s["look"]:
            continue
        size, at = s["size"], s["at"]
        axis = 1 if size[1] <= size[0] and size[1] <= size[2] else 0 if size[0] <= size[2] else 2
        only = s["faces"]                                   # Back is +Z, the others never stand alone
        for sign in (-1, 1) if only is None else [1 for f in only if f == "Back"]:
            yield s["name"], axis, sign, at[axis]+sign*size[axis]/2, [at[k]-size[k]/2 for k in range(3)], [at[k]+size[k]/2 for k in range(3)]


for p in L.P:
    if p["m"] not in {f.stem for f in MODELS.glob("*.npz")}:
        continue
    a = math.radians(p["yaw"])
    turn = np.array([[math.cos(a), 0, math.sin(a)], [0, 1, 0], [-math.sin(a), 0, math.cos(a)]])
    for slot, tri in triangles(p["m"]):
        t = (tri*p["scale"])@turn.T+np.array(p["at"])
        n = np.cross(t[:, 1]-t[:, 0], t[:, 2]-t[:, 0])
        area = np.linalg.norm(n, axis=1)/2
        n = n/np.maximum(area[:, None]*2, 1e-9)
        mid = t.mean(axis=1)
        for name, axis, sign, level, lo, hi in faces():
            gap = (mid[:, axis]-level)*sign
            on = (np.abs(n[:, axis]) > .98) & (gap > -.01) & (gap < NEAR)
            for k in {0, 1, 2}-{axis}:
                on &= (t[:, :, k].max(axis=1) > lo[k]) & (t[:, :, k].min(axis=1) < hi[k])
            if on.any():
                key = (name, "XYZ"[axis]+("+" if sign > 0 else "-"), p["m"], slot)
                best = found.setdefault(key, [9, 0, 0, 0])
                best[0], best[1], best[2], best[3] = min(best[0], gap[on].min()), max(best[1], gap[on].max()), best[2]+area[on].sum(), best[3]+1
for key, (low, high, area, n) in sorted(found.items(), key=lambda v: -v[1][2]):
    print(f"{key[0]:10} {key[1]}  {key[2]:12} {key[3]:12} gap {low:.3f} to {high:.3f}, {area:8.1f} square studs in {n} places")
print(len(found), "surfaces nearer than", NEAR)

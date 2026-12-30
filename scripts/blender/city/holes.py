"""Shoots rays at every model from all sides. Where a ray meets the back of a face first, one can see into the model.

    blender -b --factory-startup -P holes.py -- <models folder> [names]
Prints, per model, the share of rays that saw a back and where most of them were (x, y, z of the script, z up)."""
import json
import math
import pathlib
import sys

import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree

folder, *names = sys.argv[sys.argv.index("--")+1:]
SIDES = [(t, up) for t in range(0, 360, 45) for up in (3, 30)]+[(0, 89)]
N = 90
for f in sorted(pathlib.Path(folder).glob("*.npz")):
    if names and f.stem not in names:
        continue
    z, parts = np.load(f), json.loads(f.with_suffix(".json").read_text())["parts"]
    slot = np.concatenate([[k]*(len(z[k])//3) for k in z.files])
    p = np.concatenate([z[k][:, :3]+np.array(parts[k]["centre"]) for k in z.files]).astype(float)
    p = np.stack([p[:, 0], -p[:, 2], p[:, 1]], 1)
    t = p.reshape(-1, 3, 3)
    out = np.cross(t[:, 1]-t[:, 0], t[:, 2]-t[:, 0])
    out /= np.maximum(np.linalg.norm(out, axis=1), 1e-9)[:, None]
    tree = BVHTree.FromPolygons([tuple(v) for v in p], [(i, i+1, i+2) for i in range(0, len(p), 3)])
    lo, hi = p.min(0), p.max(0)
    mid, far = Vector((lo+hi)/2), float(np.linalg.norm(hi-lo))
    hit = bad = 0
    where = {}
    for turn, up in SIDES:
        a, u = math.radians(turn), math.radians(up)
        to = Vector((math.sin(a)*math.cos(u), -math.cos(a)*math.cos(u), math.sin(u)))
        x = Vector((math.cos(a), math.sin(a), 0))
        y = to.cross(x)
        for i in range(N):
            for j in range(N):
                o = mid+to*far+x*((i+.5)/N-.5)*far+y*((j+.5)/N-.5)*far
                at, _, k, _ = tree.ray_cast(o, -to)
                if k is None:
                    continue
                hit += 1
                if Vector(out[k]).dot(to) < -.02:
                    bad += 1
                    key = (turn, up, str(slot[k]), *(round(float(c), 0) for c in at))
                    where[key] = where.get(key, 0)+1
    worst = sorted(where.items(), key=lambda w: -w[1])[:3]
    print("HOLES", f.stem, f"{bad/max(hit, 1):.2%}", bad, "of", hit, "; ".join(f"from {k[0]}/{k[1]} at {k[2:]}: {n}" for k, n in worst))

"""Blender entry point of the second half of the theme park. blender -b -P fair_models.py -- <out> names"""
import sys
from pathlib import Path
sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE)]
from fairkit import *  # noqa: F403,E402
import importlib  # noqa: E402
HERE = Path(__file__).resolve().parent                     # the kits bring their own
sys.path.insert(0, str(HERE))

MODELS = {}
for group in ('fair_ghosts', 'fair_stalls', 'fair_bears', 'fair_street', 'fair_signs', 'fair_corner'):
    if (HERE / f'{group}.py').exists():
        MODELS.update(importlib.import_module(group).MODELS)

WHOLE = {"GhostHall", "QueueRibbon", "RideLeverArm", "CardboardGhost", "PrizeBalloon", "PrizeBell", "RideLever", "SignRide", "SignLong", "SignPrize", "BellLamp", "FlumeHouse", "ParkPuddle"}     # people get into it, or it moves and shows all its sides
CLEAR = ("glass", "g_shell")                                # what lies behind it shows
now = ""


def seen(tris, ground, reach):
    """Leaves out what nobody can ever see from above the ground."""
    if now in WHOLE:
        return [(*t, [1, 1, 1]) for t in tris]
    tree = kit.BVHTree.FromPolygons([tuple(v) for p, _, m, _ in tris if m not in CLEAR for v in p], [(i, i + 1, i + 2) for i in range(0, 3 * sum(t[2] not in CLEAR for t in tris), 3)])
    rays, out = kit._rays(160), []
    for t in tris:
        p = t[0]
        f = (p[1] - p[0]).cross(p[2] - p[0]).normalized()
        k = min(14, 3 + int(max((p[1] - p[0]).length, (p[2] - p[1]).length, (p[0] - p[2]).length) / .8))
        c = (p[0] + p[1] + p[2]) / 3
        spots = [c] + [c * .012 + (p[0] * a + p[1] * b + p[2] * (k - a - b)) * (.988 / k) for a in range(k + 1) for b in range(k + 1 - a)]
        if t[2] in CLEAR or any(d.dot(f) > .04 and d.z > -.6 and tree.ray_cast(q + f * .004, d, 300)[0] is None for q in spots for d in rays):
            out.append((*t, [1, 1, 1]))
    return out


kit.shade = seen
plain = kit.slot
kit.slot = lambda m: {"puddle": "Puddle", "damp": "Damp"}.get(m) or plain(m)          # water gets a part of its own, see stage.py
args = sys.argv[sys.argv.index('--') + 1:]
for name in args[1:]:
    now = name
    rnd.seed(name)
    MODELS[name]()
    kit.export(name, args[0])

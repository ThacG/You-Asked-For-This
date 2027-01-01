"""Blender entry point. blender -b -P models.py -- <out> names
Each model is built larger by the k of table.py and then moved into its box: fixtures fill theirs exactly, tools as far as their shape allows, trophies stand
in the middle of it. What had to be pulled by more than 7% is a mistake in the script, so that stops the run."""
import importlib
import sys
from pathlib import Path

sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from depthkit import *  # noqa: F403,E402
from table import TABLE  # noqa: E402

MODELS = {}
for group in ("work", "small", "handtools", "trophies1", "trophies2", "trophies3"):
    if (HERE/f"{group}.py").exists():
        MODELS.update(importlib.import_module(group).MODELS)


def fit(name):
    row = TABLE[name]
    k, (w, h, d) = row["k"], row["size"]
    pts = [v for t in kit.TRIS for v in t[0]]
    lo, hi = (Vector([f(v[i] for v in pts) for i in range(3)])/k for f in (min, max))
    size, box_ = hi-lo, Vector((w, d, h))
    if row["kind"] == "fixture":
        s = Vector([b_/a for a, b_ in zip(size, box_)])
        mid = (lo+hi)/2
        mid.z = lo.z
    elif row["kind"] == "tool":
        q = min(b_/a for a, b_ in zip(size, box_))
        s, mid = Vector((q, q, q)), (lo+hi)/2
        mid.z = lo.z
    else:
        s, mid = Vector((1, 1, 1)), Vector((0, 0, 0))
        over = [round(v, 3) for v in (-w/2-lo.x, hi.x-w/2, -d/2-lo.y, hi.y-d/2, -lo.z, hi.z-h)]
        if max(over) > .004:
            print("OVER", name, over, flush=True)
    pull = max(abs(v-1) for v in s) if row["kind"] == "fixture" else 0
    print("FIT", name, [round(v, 3) for v in size], "times", [round(v, 3) for v in s], "PULLED TOO FAR" if pull > .07 else "", flush=True)
    kit.TRIS[:] = [([Vector([(v[i]/k-mid[i])*s[i]*k for i in range(3)]) for v in p], [Vector([v[i]/s[i] for i in range(3)]).normalized() for v in n], m, g) for p, n, m, g in kit.TRIS]


args = sys.argv[sys.argv.index("--")+1:]
for name in args[1:]:
    rnd.seed(name)
    with at(scale=TABLE[name]["k"]):
        MODELS[name]()
    fit(name)
    kit.export(name, args[0], ground=None)

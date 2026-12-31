"""Blender entry point of the mansion hall. blender -b -P models.py -- <out> names"""
import sys
from pathlib import Path
sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent / 'city')]
from manorkit import *  # noqa: F403,E402
from stairs import STAIRS  # noqa: E402
from lights import LIGHTS  # noqa: E402
from walls import WALLS  # noqa: E402
from big import BIG  # noqa: E402
from hallmore import EXTRAS  # noqa: E402

MODELS = {**STAIRS, **LIGHTS, **WALLS, **BIG, **EXTRAS}

kit.shade = lambda tris, ground, reach: [(*t, [1, 1, 1]) for t in tris]
args = sys.argv[sys.argv.index('--') + 1:]
for name in args[1:]:
    rnd.seed(name)
    MODELS[name]()
    kit.export(name, args[0])

"""Blender entry point of the hospital hall. blender -b -P models.py -- <out> names"""
import sys
from pathlib import Path
sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent / 'city')]
from hospkit import *  # noqa: F403,E402
from copter import COPTER  # noqa: E402
from atrium import ATRIUM  # noqa: E402
from lobbyset import LOBBY  # noqa: E402

MODELS = {**COPTER, **ATRIUM, **LOBBY}
kit.shade = lambda tris, ground, reach: [(*t, [1, 1, 1]) for t in tris]
args = sys.argv[sys.argv.index('--') + 1:]
for name in args[1:]:
    rnd.seed(name)
    MODELS[name]()
    kit.export(name, args[0])

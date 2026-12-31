"""Blender entry point of the prison hall. blender -b -P models.py -- <out> names"""
import sys
from pathlib import Path
sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent / 'city')]
from prisonkit import *  # noqa: F403,E402
from prtower import TOWER  # noqa: E402
from prcells import CELLS  # noqa: E402
from pryard import YARD  # noqa: E402

MODELS = {**TOWER, **CELLS, **YARD}
kit.shade = lambda tris, ground, reach: [(*t, [1, 1, 1]) for t in tris]
args = sys.argv[sys.argv.index('--') + 1:]
for name in args[1:]:
    rnd.seed(name)
    MODELS[name]()
    kit.export(name, args[0])

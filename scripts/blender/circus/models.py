"""Blender entry point of the fair. blender -b -P models.py -- <out> names"""
import sys
from pathlib import Path
sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent / 'city')]
from fairkit import *  # noqa: F403,E402

MODELS = {}
for group, table in (('tent', 'TENT'), ('rides', 'RIDES'), ('camp', 'CAMP'), ('stalls', 'STALLS'), ('yard', 'YARD')):
    if (HERE / (group + '.py')).exists():
        MODELS.update(getattr(__import__(group), table))

kit.shade = lambda tris, ground, reach: [(*t, [1, 1, 1]) for t in tris]
args = sys.argv[sys.argv.index('--') + 1:]
for name in args[1:]:
    rnd.seed(name)
    MODELS[name]()
    kit.export(name, args[0])

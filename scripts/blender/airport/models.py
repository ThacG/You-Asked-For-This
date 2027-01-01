"""Blender entry point of the airport. blender -b -P models.py -- <out> names"""
import sys
from pathlib import Path
sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE)]
from airkit import *  # noqa: F403,E402
import importlib  # noqa: E402
HERE = Path(__file__).resolve().parent                     # the kits bring their own
sys.path.insert(0, str(HERE))
import rubber  # noqa: E402
import belts  # noqa: E402

MODELS = {}
for group in ('belts', 'bagtower', 'hall', 'gates', 'field', 'plane', 'things', 'cases'):
    if (HERE / f'{group}.py').exists():
        MODELS.update(importlib.import_module(group).MODELS)

kit.shade = lambda tris, ground, reach: [(*t, [1, 1, 1]) for t in tris]
args = sys.argv[sys.argv.index('--') + 1:]
for name in args[1:]:
    if name in belts.RUBBER:
        rubber.export(name, args[0], belts.RUBBER[name]())
        continue
    rnd.seed(name)
    MODELS[name]()
    kit.export(name, args[0])

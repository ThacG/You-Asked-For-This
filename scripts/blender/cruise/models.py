"""Blender entry point of the cruise ship. blender -b -P models.py -- <out> names"""
import sys
from pathlib import Path
sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE)]
from cruisekit import *  # noqa: F403,E402
import importlib  # noqa: E402
HERE = Path(__file__).resolve().parent                     # the kits bring their own
sys.path.insert(0, str(HERE))

MODELS = {}
for group in ('hall', 'feast', 'deck', 'hold', 'bridge', 'small', 'fittings'):
    if (HERE / f'{group}.py').exists():
        MODELS.update(importlib.import_module(group).MODELS)

kit.shade = lambda tris, ground, reach: [(*t, [1, 1, 1]) for t in tris]
args = sys.argv[sys.argv.index('--') + 1:]
for name in args[1:]:
    rnd.seed(name)
    MODELS[name]()
    kit.export(name, args[0])

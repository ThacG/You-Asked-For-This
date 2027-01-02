"""Blender entry point of the theme park. blender -b -P models.py -- <out> names. Every ride_*.py and stall_*.py brings a table MODELS."""
import sys
from pathlib import Path
sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE)]
from parkkit import *  # noqa: F403,E402
import importlib  # noqa: E402
HERE = Path(__file__).resolve().parent                     # the kits bring their own
sys.path.insert(0, str(HERE))

MODELS = {}
for path in sorted([*HERE.glob('ride_*.py'), *HERE.glob('stall_*.py')]):
    MODELS.update(getattr(importlib.import_module(path.stem), 'MODELS', {}))

kit.shade = lambda tris, ground, reach: [(*t, [1, 1, 1]) for t in tris]
args = sys.argv[sys.argv.index('--') + 1:]
for name in args[1:]:
    rnd.seed(name)
    MODELS[name]()
    kit.export(name, args[0])

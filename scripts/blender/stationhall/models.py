"""Blender entry point of the station hall. blender -b -P models.py -- <out> names"""
import sys
from pathlib import Path
sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from hallkit import *  # noqa: F403,E402
import deck, planet, things  # noqa: E401,E402

MODELS = {**deck.TABLE, **things.TABLE, **planet.TABLE}
kit.shade = lambda tris, ground, reach: [(*t, [1, 1, 1]) for t in tris]
args = sys.argv[sys.argv.index('--') + 1:]
for name in args[1:]:
    rnd.seed(name)
    MODELS[name]()
    kit.export(name, args[0])
    print('MODEL', name)

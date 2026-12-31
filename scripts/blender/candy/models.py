"""Blender entry point of Candyland. blender -b -P models.py -- <out> names"""
import sys
from pathlib import Path
sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from candykit import kit, rnd  # noqa: E402

MODELS = {}
for group, table in (('sweets', 'THINGS'), ('sweethouses', 'HOUSES')):
    if (HERE / (group + '.py')).exists():
        MODELS.update(getattr(__import__(group), table))

kit.shade = lambda tris, ground, reach: [(*t, [1, 1, 1]) for t in tris]
args = sys.argv[sys.argv.index('--') + 1:]
for name in args[1:] or list(MODELS):
    if name in MODELS:
        rnd.seed(name)
        MODELS[name]()
        kit.export(name, args[0])

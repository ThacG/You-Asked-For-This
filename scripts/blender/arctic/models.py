"""Blender entry point of the arctic. blender -b -P models.py -- <out> names"""
import sys
from pathlib import Path
sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent / 'city')]
from snowkit import *  # noqa: F403,E402

MODELS = {}
for group in ('polar', 'lodges', 'wilds', 'gear'):
    if (HERE / (group + '.py')).exists():
        MODELS.update(__import__(group).MODELS)

kit.shade = lambda tris, ground, reach: [(*t, [1, 1, 1]) for t in tris]
_slot = kit.slot
kit.slot = lambda m: 'Ice' if m.startswith('ICEPART') else _slot(m)       # the block around the mammoth is a part of its own
args = sys.argv[sys.argv.index('--') + 1:]
for name in args[1:]:
    rnd.seed(name)
    MODELS[name]()
    kit.export(name, args[0])

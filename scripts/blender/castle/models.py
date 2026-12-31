"""Blender entry point of the castle. blender -b -P models.py -- <out> names"""
import sys
from pathlib import Path
sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent / 'city')]
import numpy as np  # noqa: E402
from stonework import *  # noqa: F403,E402
import stonework  # noqa: E402

MODELS = {}
for group, table in (('fort', 'FORT'), ('homes', 'HOUSES'), ('yard', 'YARD')):
    if (HERE / (group + '.py')).exists():
        MODELS.update(getattr(__import__(group), table))

kit.FAMILIES += tuple(stonework.paints.patches.SHEET)
kit.shade = lambda tris, ground, reach: [(*t, [1, 1, 1]) for t in tris]
args = sys.argv[sys.argv.index('--') + 1:]
for name in args[1:]:
    rnd.seed(name)
    MODELS[name]()
    kit.export(name, args[0])
    folder = Path(args[0]).parent / 'patches'                  # which part of a painted patch each corner shows
    (folder / (name + '.npz')).unlink(missing_ok=True)
    if stonework.SHOWN:
        folder.mkdir(exist_ok=True)
        np.savez(folder / (name + '.npz'), **{k: np.array(v) for k, v in zip(('name', 'p', 'uv'), zip(*stonework.SHOWN))})
        stonework.SHOWN.clear()

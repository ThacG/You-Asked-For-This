"""Blender entry point of the straight flights. blender -b -P models.py -- <out> names"""
import sys
from pathlib import Path
sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent / 'city')]
from flightkit import *  # noqa: F403,E402
from public import PUBLIC  # noqa: E402
from grand import GRAND  # noqa: E402

args = sys.argv[sys.argv.index('--') + 1:]
MODELS = {**PUBLIC, **GRAND}
if 'FlightMine' in args:
    import shaft
    MODELS.update(shaft.MINE)
for name in args[1:]:
    rnd.seed(name)
    MODELS[name]()
    if name == 'FlightMine':
        shaft.marks(name, args[0])
    high = min(HIGH + .02, max(v.z for p, *_ in kit.TRIS for v in p))
    for p, *_ in kit.TRIS:                                  # exactly 17 x 32 x 18, whatever a bevel or a strip adds
        p[:] = [Vector((max(-WIDE / 2, min(WIDE / 2, v.x)), max(-DEEP / 2, min(DEEP / 2, v.y)), min(HIGH, max(0, v.z) * HIGH / high))) for v in p]
    kit.shade = seen
    kit.export(name, args[0])

"""Blender entry point of the gear. blender -b -P models.py -- <out> names"""
import sys
from pathlib import Path
sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE)]
from gearkit import *  # noqa: F403,E402
import boss, clause, deadline, doors, espresso, firedrill, fan, glue, hits, lift, lunch, magnet, meet, note, notice, opener, paper, promote, scroll, shock, slide, staff, stamps, swap, tools, undo, wraps  # noqa: E401,E402

MODELS = {**stamps.MODELS, **tools.MODELS, **wraps.MODELS, **glue.MODELS, **paper.MODELS, **fan.MODELS, **swap.MODELS, **boss.MODELS, **opener.MODELS, **slide.MODELS, **doors.MODELS, **lunch.MODELS, **lift.MODELS, **shock.MODELS, **meet.MODELS, **note.MODELS, **espresso.MODELS, **undo.MODELS, **magnet.MODELS, **scroll.MODELS, **staff.MODELS, **firedrill.MODELS, **hits.MODELS, **clause.MODELS, **notice.MODELS, **deadline.MODELS, **promote.MODELS}
kit.shade = lambda tris, ground, reach: [(*t, [1, 1, 1]) for t in tris]
args = sys.argv[sys.argv.index('--') + 1:]
for name in args[1:]:
    rnd.seed(name)
    MODELS[name]()
    kit.export(name, args[0])

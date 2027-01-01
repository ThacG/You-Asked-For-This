"""Blender entry point of the tutorial. blender -b -P models.py -- <out> names
Small things are built larger and the giant ones smaller, as table.py says, because the surfaces are meant for things the size of furniture."""
import importlib
import sys
from pathlib import Path

sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from coursekit import *  # noqa: F403,E402
from table import TABLE  # noqa: E402

MODELS = {}
for room in ("reception", "library", "shop_", "toyroom", "yard", "lunchbox", "around"):
    if (HERE/f"{room}.py").exists():
        MODELS.update(importlib.import_module(room).MODELS)
args = sys.argv[sys.argv.index("--")+1:]
for name in args[1:]:
    rnd.seed(name)
    with at(scale=TABLE[name][4]):
        MODELS[name]()
    kit.export(name, args[0], ground=None)

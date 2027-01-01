"""scripts/materials/bake.py with five threads, for a shared computer: python scripts/blender/shop/bake5.py <Set> <names>"""
import os
import subprocess
import sys
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "materials"))
sys.path.insert(1, str(Path(__file__).resolve().parents[2] / "quality"))
import bake  # noqa: E402
import gate  # noqa: E402

bake.LOCAL = gate.LOCAL  # the main folder, also from a worktree

_popen = subprocess.Popen


def five(cmd, *a, **k):
    if "-t" in cmd:
        cmd = list(cmd)
        cmd[cmd.index("-t") + 1] = "5"
    return _popen(cmd, *a, **k)


bake.subprocess.Popen = five
bake.run(sys.argv[1], sys.argv[2:])

"""make.py for the items of the theme park, with everything it writes in the folder this runs in, also in a worktree.

    python scripts/blender/items/park_go.py [ThemeParkRoll ...] [--look 200]"""
import json
import os
import pathlib
import subprocess
import sys

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[2]
MAIN = pathlib.Path(subprocess.run(["git", "rev-parse", "--path-format=absolute", "--git-common-dir"], cwd=ROOT, capture_output=True, text=True, check=True).stdout.strip()).parent
os.environ.setdefault("QUALITY_PREVIEWS", str(ROOT/"assets/previews"))
os.environ.setdefault("QUALITY_MODELS", str(ROOT/"assets/.local/Items"))
sys.path[:0] = [str(HERE), str(ROOT/"scripts/quality"), str(ROOT/"scripts/materials"), str(ROOT/"scripts/blender/boss_desk")]
import gate
gate.LOCAL = ROOT/"assets/.local"
import bake
bake.surface.PHOTOS = MAIN/"assets/.local/Materials"
sys.argv = [str(HERE/"make.py"), "themepark", *sys.argv[1:]]
code = (HERE/"make.py").read_text(encoding="utf-8")
exec(compile(code, str(HERE/"make.py"), "exec"), {"__name__": "__main__", "__file__": str(HERE/"make.py")})

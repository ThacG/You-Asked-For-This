"""Puts models of one or more sheets into a .blend at their real size, to look at and measure through the Blender MCP.

    blender -b --factory-startup -P blend.py -- <out.blend> <Sheet or name>...
The same as boss_desk/blend.py, but for things so small that corners of one triangle can meet when they are rounded, which that one cannot open."""
import os
import sys

sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, here)
from table import TABLE  # noqa: E402

out, *want = sys.argv[sys.argv.index("--")+1:]
names = [n for w in want for n in ([w] if w in TABLE else [m for m, r in TABLE.items() if r["sheet"] == w])]
sys.argv = ["", "--", os.path.join(here, "../../../assets/.local/CapsuleRun/Depth"), out, ".5", *names]
code = open(os.path.join(here, "../boss_desk/blend.py"), encoding="utf-8").read()
old = "_, first, back = np.unique(np.round(p, 3), axis=0, return_index=True, return_inverse=True)"
assert old in code
code = code.replace(old, "_, first, back = np.unique(np.round(p, 5), axis=0, return_index=True, return_inverse=True); q = back.reshape(-1, 3); keep = np.repeat((q[:, 0] != q[:, 1]) & (q[:, 1] != q[:, 2]) & (q[:, 0] != q[:, 2]), 3); a, back = a[keep], back.ravel()[keep]")
exec(compile(code, "blend", "exec"))

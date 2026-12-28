"""Turn the exported models into Roblox .mesh files and copy them where local Studio can read them.

Local preview only. Players cannot see these files until the models are uploaded.
Usage: python stage.py <models folder> [<Studio content folder>]
"""
import json, pathlib, shutil, struct, sys
import numpy as np

FOLDER = "doubleg_scrapyard"

def mesh_bytes(a):
    a = np.round(a, 5); v, inv = np.unique(a, axis=0, return_inverse=True); f = inv.reshape(-1, 3).astype("<u4")
    d = np.zeros(len(v), np.dtype([("p", "<f4", 3), ("n", "<f4", 3), ("u", "<f4", 3), ("c", "u1", 4)])); d["p"], d["n"], d["u"][:, :2], d["c"] = v[:, :3], v[:, 3:6], v[:, 6:], 255
    return b"version 2.00\n" + struct.pack("<HBBII", 12, 40, 12, len(v), len(f)) + d.tobytes() + f.tobytes()

def studio_content():
    import winreg
    with winreg.OpenKey(winreg.HKEY_CURRENT_USER, r"Software\Roblox\RobloxStudio") as k: return winreg.QueryValueEx(k, "ContentFolder")[0]

src = pathlib.Path(sys.argv[1]); dst = pathlib.Path(sys.argv[2] if len(sys.argv) > 2 else studio_content()) / "textures" / FOLDER; dst.mkdir(parents=True, exist_ok=True)
allm = {}
for m in sorted(src.glob("*.manifest.json")): allm.update(json.loads(m.read_text()))
for name, e in allm.items():
    for part, a in np.load(src / f"{name}.npz").items(): (dst / f"{name}_{part}.mesh").write_bytes(mesh_bytes(a))
for a in {e["atlas"] for e in allm.values() if e["atlas"]}: shutil.copyfile(src / f"{a}.png", dst / f"{a}.png")
pathlib.Path(__file__).with_name("models.json").write_text(json.dumps(allm, indent=1) + "\n", newline="\n")
print(dst, len(allm), "models", sum(e["tris"] for e in allm.values()), "triangles")

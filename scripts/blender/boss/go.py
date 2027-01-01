"""Builds, bakes, puts together and looks at the boss. Files end up in assets/.local/CapsuleRun/Boss. Without anything: build, bake and whole.
    go.py build [pieces]    go.py bake    go.py whole    go.py look <name> <Pose:turn[:zoom[:height]]>... [--flat]      then stage.py for Studio"""
import json
import os
import pathlib
import subprocess
import sys

import numpy as np

sys.dont_write_bytecode = True
HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[2]
OUT = ROOT/"assets/.local/CapsuleRun/Boss"
EXE = "C:/Program Files/Blender Foundation/Blender 5.2/blender.exe"
sys.path[:0] = [str(HERE), str(ROOT/"scripts/materials"), str(ROOT/"scripts/blender/boss_desk")]
os.environ.update(BLENDER=EXE, PYTHONDONTWRITEBYTECODE="1", OPTIX_CACHE_PATH=str(OUT/"optix"))
import joints

PICTURE = {"class": "normal", "picture": "Concept_Boss_A.png", "box": [.33, .1, .59, .53], "turn": 0}


def blender(script, *args):
    log = subprocess.run([EXE, "-b", "--factory-startup", "-t", "5", "--python-exit-code", "1", "-P", str(HERE/script), "--", *map(str, args)], capture_output=True, text=True, errors="replace")
    text = log.stdout+log.stderr
    if log.returncode:
        sys.exit(text[text.find("Traceback"):][:2500])
    return text


def build(names):
    text = blender("models.py", OUT/"models", *["Boss"+n for n in names])
    print("  ".join(" ".join(s.split()[1:3]) for s in text.splitlines() if s.startswith("MODEL")))


def bake():
    import bake as oven
    import tones
    tones.add()
    for f in (OUT/"models").glob("Boss.*"):                     # the whole one is only for the gate
        f.unlink()
    oven.atlas.batches = lambda all_: [all_] if all_ else []
    oven.atlas.BLURRED = 17
    oven.run("Boss", [])
    for s, info in json.loads((OUT/"baked/sheets.json").read_text()).items():
        print(s, "pixels for a stud:", dict(list(info["density"].items())[:3]))


def whole():
    """All pieces in their place as one model, because the gate rates him as one."""
    for root in (OUT/"models", OUT/"baked/models"):
        rows, sheet = {}, None
        for k in joints.PIECES:
            f = root/f"Boss{k}.json"
            if not f.exists():
                return print("not there yet:", f.name)
            head, blob = json.loads(f.read_text()), np.load(f.with_suffix(".npz"))
            sheet = head.get("sheet") or sheet
            for slot, a in blob.items():
                a = a.copy()
                a[:, :3] += np.array(head["parts"][slot]["centre"], "f")
                rows.setdefault(slot, []).append(a)
        ent, blob = {"parts": {}, "whole": True, **({"sheet": sheet} if sheet else {})}, {}
        for slot, r in rows.items():
            a = np.concatenate(r)
            lo, hi = a[:, :3].min(0), a[:, :3].max(0)
            a[:, :3] -= (lo+hi)/2
            blob[slot] = a
            ent["parts"][slot] = {"tris": len(a)//3, "centre": [round(float(v), 4) for v in (lo+hi)/2], "size": [round(float(v), 4) for v in hi-lo]}
        c, z = (np.array([p[k] for p in ent["parts"].values()]) for k in ("centre", "size"))
        lo, hi = (c-z/2).min(0), (c+z/2).max(0)
        ent.update(centre=((lo+hi)/2).round(4).tolist(), size=(hi-lo).round(4).tolist(), tris=sum(p["tris"] for p in ent["parts"].values()))
        np.savez_compressed(root/"Boss.npz", **blob)
        (root/"Boss.json").write_text(json.dumps(ent))
        print(root.relative_to(OUT), ent["tris"], "triangles,", " x ".join(f"{v:.2f}" for v in ent["size"]), "studs")
    f = ROOT/"assets/quality/Boss.json"
    b = json.loads(f.read_text(encoding="utf-8")) if f.exists() else {"models": {}}
    b["models"].setdefault("Boss", {}).update(PICTURE)
    f.write_text(json.dumps(b, indent=1), encoding="utf-8", newline="\n")


if __name__ == "__main__":
    todo, *rest = sys.argv[1:] or ["all"]
    if todo in ("build", "all"):
        build(rest)
    if todo in ("bake", "all"):
        bake()
    if todo in ("whole", "all"):
        whole()
    if todo == "look":
        name, *shots = rest
        (OUT/"shots").mkdir(parents=True, exist_ok=True)
        blender("look.py", OUT/f"shots/{name}.png", 900 if len(shots) == 1 else 560, 32, *shots)
        print(OUT/f"shots/{name}.png")

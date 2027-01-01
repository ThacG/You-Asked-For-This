"""Builds, bakes and looks at the item models.

    python make.py general1 [Coupons ...]       build, bake, shrink, enter in the book assets/quality/Items.json, compare with the picture
    python make.py general1 --look 200          only a picture, turned by 200 degrees more
Files end up in assets/.local/Items: models and baked/models in true size, baked/textures, shots. big holds the large version they come from.
Where each item is in its concept sheet, and how it is turned, is in sheets.json."""
import json
import os
import pathlib
import shutil
import subprocess
import sys
import types

sys.dont_write_bytecode = True
HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path[:0] = [str(HERE), str(ROOT/"scripts/materials"), str(ROOT/"scripts/quality"), str(ROOT/"scripts/blender/boss_desk")]
import numpy as np
import bake
import colours
import gate
import palette
import surface
sys.path.append(str(HERE.parent/"decor"))
import brush

OUT, K = gate.LOCAL/"Items", 4
BIG = OUT/"big"
SET = BIG/"CapsuleRun/Items"

colours.add()
BRUSH = {"ToolPen": brush.red_pen}                                 # painted over by hand after the bake
_paint = surface.paint


def sheets(models):
    """One picture for each concept sheet, about 100 pixels for a stud. What is painted by hand gets more of it."""
    for m in models:
        m.density = 96 if m.name in BRUSH else m.density
    return [models] if models else []


bake.atlas.batches = sheets


def paint(model, baked, out):
    y, x = _paint(model, baked, out)
    return brush.over(model, out, y, x, BRUSH[model.name], surface, .12) if model.name in BRUSH else (y, x)


surface.paint = paint
SHEETS = json.loads((HERE/"sheets.json").read_text())


def build(batch, names):
    exe = "C:/Program Files/Blender Foundation/Blender 5.2/blender.exe"
    log = subprocess.run([exe, "-b", "--factory-startup", "-P", str(HERE/f"{batch}.py"), "--", str(SET/"models"), *names], capture_output=True, text=True, errors="replace")
    text = log.stdout+log.stderr
    for line in text.splitlines():
        if line.startswith("MODEL"):
            n, t = line.split()[1:3]
            size = json.loads((SET/f"models/{n}.json").read_text())["size"]
            print(f"{n:<20}{t:>5} tris  {' x '.join(f'{s/K:.2f}' for s in size)}")
    if "Traceback" in text:
        print(text[text.index("Traceback"):][:1800])
        return False
    return True


def shrink(names):
    for sub in ("models", "baked/models"):
        (OUT/sub).mkdir(parents=True, exist_ok=True)
        for n in names:
            with np.load(SET/f"{sub}/{n}.npz") as z:
                blob = {s: z[s].copy() for s in z.files}
            for a in blob.values():
                a[:, :3] /= K
            head = json.loads((SET/f"{sub}/{n}.json").read_text())
            for part in [head, *head["parts"].values()]:
                part["centre"], part["size"] = [round(v/K, 5) for v in part["centre"]], [round(v/K, 5) for v in part["size"]]
            np.savez_compressed(OUT/f"{sub}/{n}.npz", **blob)
            (OUT/f"{sub}/{n}.json").write_text(json.dumps(head))
    (OUT/"baked/textures").mkdir(parents=True, exist_ok=True)
    for f in (SET/"baked/textures").glob("*.png"):
        to = OUT/"baked/textures"/f.name
        if not to.exists() or to.stat().st_mtime < f.stat().st_mtime:
            shutil.copyfile(f, to)


def enter(batch, names):
    f = ROOT/"assets/quality/Items.json"
    b = json.loads(f.read_text(encoding="utf-8")) if f.exists() else {"models": {}}
    info = SHEETS[batch]
    for n in names:
        row = b["models"].setdefault(n, {"class": "small"})
        x0, y0, x1, y1, turn, height = info["items"][n]
        row.update(picture=info.get("pictures", {}).get(n, info["picture"]), box=[x0, y0, x1, y1], turn=turn, height=height)
    f.write_text(json.dumps(b, indent=1), encoding="utf-8", newline="\n")


def loose(names):
    """The gate looks for loose pieces in steps of .3 studs, which is coarse for something so small, so look at the large version too."""
    for n in names:
        z, e = np.load(SET/f"models/{n}.npz"), json.loads((SET/f"models/{n}.json").read_text())["parts"]
        p = np.concatenate([z[s][:, :3]+np.array(e[s]["centre"], "f") for s in z.files])
        p[:, 1] -= p[:, 1].min()
        hang = gate.hanging(p)
        if hang:
            print("LOOSE", n, [tuple(round(v/K, 2) for v in q) for q in hang[:4]])


def render(cmd, cwd=None, env=None, check=None):
    """Stands in for make.sh sheet <out> <columns> <names> with our own sheet.py."""
    shot, cols, *what = cmd[3:]
    (OUT/"shots").mkdir(exist_ok=True)
    subprocess.run(["C:/Program Files/Blender Foundation/Blender 5.2/blender.exe", "-b", "--factory-startup", "-P", str(HERE/"sheet.py"), "--", OUT.as_posix(), str(OUT/f"shots/{shot}.png"), cols, *what], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def look(batch, names, more):
    rows, shot = SHEETS[batch]["items"], "turned"
    render(["", "", "", shot, "4", *[f"{n}:{rows[n][4]+more}:{rows[n][5]}" for n in names]])
    import cv2
    im = cv2.imread(str(OUT/f"shots/{shot}.png"), -1).astype("f")
    a = im[..., 3:]/255
    cv2.imwrite(str(OUT/f"shots/{shot}.jpg"), im[..., :3]*a+np.array([200, 198, 196])*(1-a))
    print(OUT/f"shots/{shot}.jpg")


if __name__ == "__main__":
    batch, *names = sys.argv[1:]
    more = None
    if "--look" in names:
        i = names.index("--look")
        more = float(names[i+1])
        del names[i:i+2]
    names = names or list(SHEETS[batch]["items"])
    if more is None:
        for d in (SET/"models", BIG/"optix", OUT/"textures"):
            d.mkdir(parents=True, exist_ok=True)
        if not (OUT/"textures/Palette.png").exists():
            palette.paint(OUT/"textures")
        if not build(batch, names):
            sys.exit(1)
        loose(names)
        bake.LOCAL = BIG
        for n in set(names) & set(BRUSH):                          # the brush is not part of what bake.py remembers
            (SET/f"baked/models/{n}.npz").unlink(missing_ok=True)
        bake.run("Items", names)
        group = {m for info in json.loads((SET/"baked/sheets.json").read_text()).values() if set(names) & set(info["names"]) for m in info["names"]}
        shrink(sorted(group))
        enter(batch, names)
        gate.subprocess = types.SimpleNamespace(run=render)
        gate.compare("Items", names)
    else:
        look(batch, names, more)

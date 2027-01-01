"""Builds, bakes and looks at the models for side jobs, locks, tools and trophies.

    python scripts/blender/depth/go.py Work|Small|TrophyA|TrophyB|<names> [--build] [--bake] [--look] [--check]     no flag: all four
Files end up in assets/.local/CapsuleRun/Depth, pictures in its shots folder. big holds the larger versions they come from. Then gate.py rate Depth, then stage.py."""
import json
import os
import pathlib
import shutil
import subprocess
import sys
import time

sys.dont_write_bytecode = True
HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[2]
OUT = ROOT/"assets/.local/CapsuleRun/Depth"
BIG = OUT/"big"
SET = BIG/"CapsuleRun/Depth"
EXE = "C:/Program Files/Blender Foundation/Blender 5.2/blender.exe"
os.environ.update(BLENDER=EXE, PYTHONDONTWRITEBYTECODE="1")
sys.path[:0] = [str(HERE), str(ROOT/"scripts/blender/items"), str(ROOT/"scripts/materials"), str(ROOT/"scripts/quality"), str(ROOT/"scripts/blender/boss_desk")]
import cv2
import numpy as np
import bake
import depthpaint  # noqa: F401
import colours
import gate
import palette
from table import GROUPS, TABLE

colours.add()
bake.LOCAL = BIG
bake.atlas.BLURRED = 0                                                # always sheets of 1024
SHARP = {"Shutter": .5, "TargetCrate": .8, "Briefing": .7, "Intern": 1.7, "Vending": 1.2, "Flag": .9, "Flagpole": .8, "BaitTray": .8, "ParcelDesk": .6}     # how finely a surface is drawn beside the others on its sheet


def batches(models):
    for m in models:
        m.density *= SHARP.get(m.name, 1)
    return [b for g in GROUPS for b in [[m for m in models if TABLE[m.name]["sheet"] == g]] if b]


bake.atlas.batches = batches


def blender(tmp, review=False, cpu=False):
    cmd = [EXE, "-b", "--factory-startup", "-t", "5", "--python-exit-code", "1", "-P", str(ROOT/"scripts/materials/cycles_bake.py"), "--", str(tmp), *["--cpu"]*cpu]
    return subprocess.Popen(cmd, env=dict(os.environ, OPTIX_CACHE_PATH=str(ROOT/"assets/.local/optix")), stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, errors="replace")


bake.blender = blender


def free():
    """Blender shares this computer with others, so it waits until 3 GB are free."""
    for _ in range(30):
        mb = int(subprocess.run(["powershell", "-NoProfile", "-Command", "(Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory/1KB -as [int]"], capture_output=True, text=True).stdout)
        if mb > 3000:
            return
        print("only", mb, "MB free, waiting", flush=True)
        time.sleep(10)
    sys.exit("not enough memory")


def build(names):
    free()
    log = subprocess.run([EXE, "-b", "--factory-startup", "-t", "5", "--python-exit-code", "1", "-P", str(HERE/"models.py"), "--", str(SET/"models"), *names], capture_output=True, text=True, errors="replace")
    for s in (log.stdout+log.stderr).splitlines():
        if s.startswith(("OVER", "FIT")) and ("OVER" in s or "PULLED" in s):
            print(s)
        if s.startswith("MODEL"):
            n, t = s.split()[1:3]
            print(f"{n:<20}{t:>5} of {TABLE[n]['most']}", "TOO MANY" if int(t) > TABLE[n]["most"] else "")
    if log.returncode:
        text = log.stdout+log.stderr
        sys.exit(text[text.find("Traceback"):][:2500])


def shrink(names):
    for sub in ("models", "baked/models"):
        (OUT/sub).mkdir(parents=True, exist_ok=True)
        for n in names:
            if not (SET/f"{sub}/{n}.npz").exists():
                continue
            k = TABLE[n]["k"]
            with np.load(SET/f"{sub}/{n}.npz") as z:
                blob = {s: z[s].copy() for s in z.files}
            for a in blob.values():
                a[:, :3] /= k
            head = json.loads((SET/f"{sub}/{n}.json").read_text())
            for part in [head, *head["parts"].values()]:
                part["centre"], part["size"] = [round(v/k, 5) for v in part["centre"]], [round(v/k, 5) for v in part["size"]]
            np.savez_compressed(OUT/f"{sub}/{n}.npz", **blob)
            (OUT/f"{sub}/{n}.json").write_text(json.dumps(head))
    (OUT/"baked/textures").mkdir(parents=True, exist_ok=True)
    for f in (SET/"baked/textures").glob("*.png"):
        to = OUT/"baked/textures"/f.name
        if not to.exists() or to.stat().st_mtime < f.stat().st_mtime:
            shutil.copyfile(f, to)


def enter(names):
    f = gate.BOOK/"Depth.json"
    b = json.loads(f.read_text(encoding="utf-8")) if f.exists() else {"models": {}}
    for n in names:
        r = TABLE[n]
        b["models"].setdefault(n, {}).update({"class": "normal", "most": r["most"], "picture": r["picture"], "box": r["box"], "turn": r["turn"], "height": r["height"]})
    f.write_text(json.dumps(b, indent=1), encoding="utf-8", newline="\n")


def look(names, shot):
    """Each model beside the picture: as there, from the side, from behind, and from above."""
    free()
    (OUT/"shots").mkdir(exist_ok=True)
    what = []
    for n in names:
        t, h = TABLE[n]["turn"], TABLE[n]["height"]
        what += [f"{n}:{t}:{h}", f"{n}:{t-75}:12", f"{n}:{t+180}:16", f"{n}:{t+35}:58"]
    f = OUT/f"shots/{shot}.png"
    subprocess.run([EXE, "-b", "--factory-startup", "-t", "5", "-P", str(ROOT/"scripts/blender/items/sheet.py"), "--", OUT.as_posix(), str(f), "4", *what], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    im = cv2.imread(str(f), -1).astype("f")
    a = im[..., 3:]/255
    im = (im[..., :3]*a+np.array([200, 198, 196])*(1-a)).astype("uint8")
    h, rows = im.shape[0]//len(names), []
    for i, n in enumerate(names):
        art = cv2.imread(str(gate.PREVIEWS/TABLE[n]["picture"]))
        x0, y0, x1, y1 = (np.array(TABLE[n]["box"])*np.tile(art.shape[1::-1], 2)).astype(int)
        crop = art[y0:y1, x0:x1]
        k = min(h/crop.shape[0], h*1.1/crop.shape[1])*.96
        crop = cv2.resize(crop, None, fx=k, fy=k, interpolation=cv2.INTER_AREA if k < 1 else cv2.INTER_CUBIC)
        card = np.full((h, int(h*1.1), 3), 200, "uint8")
        y, x = (h-crop.shape[0])//2, (card.shape[1]-crop.shape[1])//2
        card[y:y+crop.shape[0], x:x+crop.shape[1]] = crop
        row = np.hstack([card, im[i*h:(i+1)*h]])
        small = cv2.resize(row, None, fx=.16, fy=.16, interpolation=cv2.INTER_AREA)                     # as small as it is from far away
        row[-small.shape[0]:, -small.shape[1]:] = small
        cv2.putText(row, n, (8, 24), cv2.FONT_HERSHEY_SIMPLEX, .7, (30, 30, 30), 2, cv2.LINE_AA)
        rows.append(row)
    for k in range(0, len(rows), 4):
        f = OUT/f"shots/{shot}{k//4+1}.jpg"
        cv2.imwrite(str(f), np.vstack(rows[k:k+4]), [cv2.IMWRITE_JPEG_QUALITY, 90])
        print(f)


def audit(names):
    """Triangles, whether it fills its box, faces that look the wrong way and loose pieces, also in the larger version, where the gate sees finer."""
    for n in names:
        p, r = gate.points("Depth", n)
        t, row = p.reshape(-1, 3, 3), TABLE[n]
        wrong = int(((np.cross(t[:, 1]-t[:, 0], t[:, 2]-t[:, 0])*r[:, :3].reshape(-1, 3, 3).sum(1)).sum(1) < 0).sum())
        size, want = p.max(0)-p.min(0), np.array(row["size"])
        bad = (np.abs(size-want) > .01).any() if row["kind"] == "fixture" else (size > want+.01).any()
        big = p*row["k"]
        big[:, 1] -= big[:, 1].min()
        loose = [tuple(round(v/row["k"], 2) for v in q) for q in gate.hanging(big)]
        print(f"{n:<20}{len(t):>5}/{row['most']}  {np.round(size, 3).tolist()}", "BOX" if bad else "", f"wrong {wrong}" if wrong else "", f"LOOSE {loose[:5]}" if loose else "")


if __name__ == "__main__":
    flags = {a for a in sys.argv[1:] if a.startswith("--")}
    names = [n for a in sys.argv[1:] if not a.startswith("--") for n in ([a] if a in TABLE else [m for m, r in TABLE.items() if r["sheet"] == a] or sys.exit(a+"?"))]
    for d in (SET/"models", BIG/"optix", OUT/"textures"):
        d.mkdir(parents=True, exist_ok=True)
    if not (OUT/"textures/Palette.png").exists():
        palette.paint(OUT/"textures")
    if not flags or "--build" in flags:
        build(names)
        shrink(names)
    if not flags or "--bake" in flags:
        free()
        old = SET/"baked/sheets.json"
        if old.exists():                                              # a sheet that gets more models is laid out anew
            info = json.loads(old.read_text())
            keep = {k: v for k, v in info.items() if set(v["names"]) == {m for m, r in TABLE.items() if r["sheet"] == TABLE[v["names"][0]]["sheet"] and (SET/f"models/{m}.npz").exists()}}
            old.write_text(json.dumps(keep, indent=1))
            names_ = [m for m, r in TABLE.items() if r["sheet"] in {TABLE[n]["sheet"] for n in names} and (SET/f"models/{m}.npz").exists()]
        else:
            names_ = names
        bake.run("Depth", names_)
        shrink(names_)
        enter(names)
    if not flags or "--check" in flags:
        audit(names)
    if not flags or "--look" in flags:
        look(names, TABLE[names[0]]["sheet"] if len(names) > 4 else "few")

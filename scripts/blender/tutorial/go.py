"""Builds, bakes and looks at the models of the tutorial: python scripts/blender/tutorial/go.py [names or a group such as Shop] [--build|--bake|--look|--check]
Files end up in assets/.local/CapsuleRun/Tutorial, pictures in its shots folder. big holds the versions they are made from, see table.py. Then stage.py."""
import json
import os
import pathlib
import shutil
import subprocess
import sys

sys.dont_write_bytecode = True
HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[2]
OUT = ROOT/"assets/.local/CapsuleRun/Tutorial"
BIG = OUT/"big"
SET = BIG/"CapsuleRun/Tutorial"
EXE = "C:/Program Files/Blender Foundation/Blender 5.2/blender.exe"
os.environ.update(BLENDER=EXE, PYTHONDONTWRITEBYTECODE="1")
sys.path[:0] = [str(HERE), str(ROOT/"scripts/blender/city"), str(ROOT/"scripts/materials"), str(ROOT/"scripts/quality"), str(ROOT/"scripts/blender/boss_desk")]
import cv2
import numpy as np
import bake
import gate
import paints  # noqa: F401
from table import PICTURE, TABLE, WHOLE

gate.KNOWN, gate.HELD = OUT/"checks", OUT/"Unfinished.luau"        # other helpers write the real ones
bake.LOCAL = BIG
bake.atlas.BLURRED = 17


def batches(models):
    groups = {}
    for m in models:
        groups.setdefault(TABLE[m.name][0], []).append(m)
    return list(groups.values())


bake.atlas.batches = batches


def blender(tmp, review=False, cpu=False):
    """Like bake.blender, with fewer threads and the cache everybody shares."""
    cmd = [EXE, "-b", "--factory-startup", "-t", "5", "--python-exit-code", "1", "-P", str(ROOT/"scripts/materials/cycles_bake.py"), "--", str(tmp), *["--cpu"]*cpu]
    return subprocess.Popen(cmd, env=dict(os.environ, OPTIX_CACHE_PATH=str(ROOT/"assets/.local/optix")), stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, errors="replace")


bake.blender = blender


def free():
    """Blender shares this computer with others, so it waits until 4 GB are free."""
    import time
    for _ in range(60):
        mb = int(subprocess.run(["powershell", "-NoProfile", "-Command", "(Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory/1KB -as [int]"], capture_output=True, text=True).stdout)
        if mb > 4000:
            return
        print("only", mb, "MB free, waiting", flush=True)
        time.sleep(10)
    sys.exit("not enough memory")


def build(names):
    free()
    log = subprocess.run([EXE, "-b", "--factory-startup", "-t", "5", "--python-exit-code", "1", "-P", str(HERE/"models.py"), "--", str(SET/"models"), *names], capture_output=True, text=True, errors="replace")
    text = log.stdout+log.stderr
    for s in text.splitlines():
        if s.startswith("MODEL"):
            n, t = s.split()[1:3]
            print(n, t, [round(v/TABLE[n][4], 2) for v in json.loads((SET/f"models/{n}.json").read_text())["size"]])
    if log.returncode:
        sys.exit(text[text.find("Traceback"):][:2500])


def shrink(names):
    for sub in ("models", "baked/models"):
        (OUT/sub).mkdir(parents=True, exist_ok=True)
        for n in names:
            k = TABLE[n][4]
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
    f = gate.BOOK/"Tutorial.json"
    b = json.loads(f.read_text(encoding="utf-8")) if f.exists() else {"models": {}}
    for n in names:
        _, kind, box, turn, _, hangs, _ = TABLE[n]
        b["models"].setdefault(n, {}).update({"class": kind, "picture": PICTURE, "box": [round(v/d, 5) for v, d in zip(box, (1280, 720)*2)], "turn": turn, **({"hangs": True} if hangs else {})})
    f.write_text(json.dumps(b, indent=1), encoding="utf-8", newline="\n")


def whole(n):
    """Everything of a toy in one file, beside the others, only to look at it."""
    blob, head = {}, None
    for one in [n, *(f"{n}_{p}" for p in WHOLE[n])]:
        e, z = json.loads((OUT/f"baked/models/{one}.json").read_text()), np.load(OUT/f"baked/models/{one}.npz")
        head = head or {"parts": {}, "sheet": e.get("sheet")}
        for s in z.files:
            blob[f"{s}@{one}"], head["parts"][f"{s}@{one}"] = z[s], {**e["parts"][s], "sheet": e.get("sheet")}
    np.savez_compressed(OUT/f"baked/models/{n}-whole.npz", **blob)
    (OUT/f"baked/models/{n}-whole.json").write_text(json.dumps(head))
    return f"{n}-whole"


def look(names, shot="look"):
    """Each model beside the picture: as there, from the front, from behind and from the side above."""
    free()
    (OUT/"shots").mkdir(exist_ok=True)
    what = []
    for n in names:
        t, m = TABLE[n][3], whole(n) if n in WHOLE else n
        what += [f"{m}:{t}:24", f"{m}:{t-70}:12", f"{m}:{t+180}:20", f"{m}:{t+40}:55"]
    f = OUT/f"shots/{shot}.png"
    subprocess.run([EXE, "-b", "--factory-startup", "-t", "5", "-P", str(ROOT/"scripts/blender/boss_desk/sheet.py"), "--", OUT.as_posix(), str(f), "4", *what], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, env=dict(os.environ, OPTIX_CACHE_PATH=str(ROOT/"assets/.local/optix")))
    im = cv2.imread(str(f), -1).astype("f")
    a = im[..., 3:]/255
    im = (im[..., :3]*a+np.array([200, 198, 196])*(1-a)).astype("uint8")
    art, h, rows = cv2.imread(str(gate.PREVIEWS/PICTURE)), im.shape[0]//len(names), []
    for i, n in enumerate(names):
        x0, y0, x1, y1 = TABLE[n][2]
        crop = art[y0:y1, x0:x1]
        k = min(h/crop.shape[0], h*1.1/crop.shape[1])*.96
        crop = cv2.resize(crop, None, fx=k, fy=k, interpolation=cv2.INTER_CUBIC)
        card = np.full((h, int(h*1.1), 3), 200, "uint8")
        y, x = (h-crop.shape[0])//2, (card.shape[1]-crop.shape[1])//2
        card[y:y+crop.shape[0], x:x+crop.shape[1]] = crop
        cv2.putText(card, n, (8, 24), cv2.FONT_HERSHEY_SIMPLEX, .7, (30, 30, 30), 2, cv2.LINE_AA)
        rows.append(np.hstack([card, im[i*h:(i+1)*h]]))
    for k in range(0, len(rows), 4):
        f = OUT/f"shots/{shot}{k//4+1}.jpg"
        cv2.imwrite(str(f), np.vstack(rows[k:k+4]), [cv2.IMWRITE_JPEG_QUALITY, 90])
        print(f)


def audit(names):
    """Triangles, whether it fits its box, and faces that look the wrong way."""
    for n in names:
        p, r = gate.points("Tutorial", n)
        t, want = p.reshape(-1, 3, 3), TABLE[n][6]
        wrong = int(((np.cross(t[:, 1]-t[:, 0], t[:, 2]-t[:, 0])*r[:, :3].reshape(-1, 3, 3).sum(1)).sum(1) < 0).sum())
        lo, hi = p.min(0), p.max(0)
        half = np.array([want[0]/2, want[1], want[2]/2])
        over = [round(float(v), 2) for v in (*(np.array([-half[0], 0, -half[2]])-lo), *(hi-half))]
        loose = [] if TABLE[n][5] else gate.floating(p)
        print(f"{n:<26}{len(t):>6}  size {np.round(hi-lo, 2).tolist()}", f"wrong {wrong}" if wrong else "", "OVER "+str(dict(zip(("-x", "-y", "-z", "+x", "+y", "+z"), over))) if max(over) > .06 else "", f"LOOSE {loose[:4]}" if loose else "")


if __name__ == "__main__":
    flags = {a for a in sys.argv[1:] if a.startswith("--")}
    names = [n for a in sys.argv[1:] if not a.startswith("--") for n in ([a] if a in TABLE else [m for m, r in TABLE.items() if r[0] == a] or sys.exit(a+"?"))] or list(TABLE)
    shell = [n for n in names if TABLE[n][0] == "Shell"]                # these need neither Blender nor a bake
    if shell and (not flags or flags & {"--build", "--bake"}):
        subprocess.run([sys.executable, str(HERE/"shell.py")], check=True)
        enter(shell)
    rest = [n for n in names if n not in shell]
    if rest and (not flags or "--build" in flags):
        (SET/"models").mkdir(parents=True, exist_ok=True)
        build(rest)
    if rest and (not flags or "--bake" in flags):
        free()
        bake.run("Tutorial", rest)
        group = {m for info in json.loads((SET/"baked/sheets.json").read_text()).values() if set(rest) & set(info["names"]) for m in info["names"]}
        shrink(sorted(group))
        enter(rest)
    if not flags or "--check" in flags:
        audit(names)
    if not flags or "--look" in flags:
        look([n for n in names if not any(n.startswith(w+"_") for w in WHOLE)], TABLE[names[0]][0])

"""Builds, bakes, enters in the book and looks at the models of the graveyard.

    python go.py GraveRound Chapel           build, bake, compare with the picture
    python go.py --quick Chapel              build and compare without baked surfaces
    python go.py --look 180 Chapel           only a picture, turned by 180 degrees more, a second number is the height it is seen from
    python go.py --bake | --compare          only bake, only compare
Output: assets/.local/CapsuleRun/Graveyard. Nothing is baked while less than 4 GB of memory are free."""
import ctypes
import json
import os
import pathlib
import subprocess
import sys
import time

sys.dont_write_bytecode = True
HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[2]
OUT = ROOT/"assets/.local/CapsuleRun/Graveyard"
sys.path[:0] = [str(HERE), str(ROOT/"scripts/materials"), str(ROOT/"scripts/quality"), str(ROOT/"scripts/blender/boss_desk")]
import cv2
import bake
import gate
import palette
import skins
import surface

skins.add()
skins.paint_on(surface)
bake.atlas.BLURRED = 12
BOOK = json.loads((HERE/"sheet.json").read_text())
SIZES = json.loads((HERE/"graveyard.json").read_text())
EXE = "C:/Program Files/Blender Foundation/Blender 5.2/blender.exe"


def free():
    class Memory(ctypes.Structure):
        _fields_ = [("size", ctypes.c_ulong), ("load", ctypes.c_ulong)]+[(n, ctypes.c_ulonglong) for n in ("all", "free", "a", "b", "c", "d", "e")]
    m = Memory()
    m.size = ctypes.sizeof(m)
    ctypes.windll.kernel32.GlobalMemoryStatusEx(ctypes.byref(m))
    return m.free/2**30


def most(n):
    return BOOK["models"][n].get("most", gate.MOST[BOOK["models"][n]["class"]])


def build(names):
    files = {}
    for n in names:
        files.setdefault(BOOK["models"][n]["file"], []).append(n)
    jobs = [subprocess.Popen([EXE, "-b", "--factory-startup", "-P", str(HERE/f"{f}.py"), "--", str(OUT/"models"), *ns], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, errors="replace") for f, ns in files.items()]
    good = True
    for j in jobs:
        text = j.communicate()[0]
        for line in text.splitlines():
            if line.startswith("SCALED"):
                print("  ", line)
            if line.startswith("MODEL"):
                n = line.split()[1]
                e = json.loads((OUT/f"models/{n}.json").read_text())
                (x, z, y), c, want = e["size"], e["centre"], SIZES[n]["size"]
                top = c[1]+z/2
                off = [round(a-b, 1) for a, b in zip((x, y, top), want)]
                print(f"{n:<17}{e['tris']:>6} of {most(n):<6}{x:.1f} x {y:.1f} x {top:.1f}  off {off}  x {c[0]-x/2:.1f}..{c[0]+x/2:.1f} y {-c[2]-y/2:.1f}..{-c[2]+y/2:.1f}")
                loose = gate.floating(gate.points("Graveyard", n)[0])
                if loose:
                    print("   LOOSE", len(loose), loose[:6])
        if "Traceback" in text:
            good = print(text[text.index("Traceback"):][:1500])
    return good is not None


def enter(names):
    f = ROOT/"assets/quality/Graveyard.json"
    b = json.loads(f.read_text(encoding="utf-8")) if f.exists() else {"models": {}}
    for n in names:
        row = {k: v for k, v in BOOK["models"][n].items() if k in ("class", "most", "turn", "height", "hangs")}
        x0, y0, x1, y1 = BOOK["models"][n]["px"]
        b["models"].setdefault(n, {}).update(row, picture=BOOK["models"][n].get("picture", BOOK["picture"]), box=[round(v, 4) for v in (x0/1280, y0/720, x1/1280, y1/720)])
    f.write_text(json.dumps(b, indent=1), encoding="utf-8", newline="\n")


if __name__ == "__main__":
    args = sys.argv[1:]
    numbers = [n for n in args if n.lstrip("-").replace(".", "").isdigit()]
    flags = [n for n in args if n.startswith("--")]
    names = [n for n in args if n not in numbers and n not in flags] or list(BOOK["models"])
    for sub in ("models", "textures", "shots", "logs"):
        (OUT/sub).mkdir(parents=True, exist_ok=True)
    if not (OUT/"textures/Palette.png").exists():
        palette.paint(OUT/"textures")
    quick = "--quick" in flags
    if not flags or quick:
        if not build(names):
            sys.exit(1)
        enter(names)
        if quick:
            for n in names:
                (OUT/f"baked/models/{n}.json").unlink(missing_ok=True)
    if not flags or "--bake" in flags:
        while free() < 4:
            print("waiting for memory", round(free(), 1), flush=True)
            time.sleep(20)
        lone = [n for n in names if (OUT/f"models/{n}.npz").exists()]
        bake.run("Graveyard", lone)
    if "--look" in flags:
        import cv2
        import numpy as np
        rows = BOOK["models"]
        what = [f"{n}:{rows[n]['turn']+float(numbers[0])}:{numbers[1] if len(numbers) > 1 else rows[n]['height']}" for n in names]
        subprocess.run(["bash", "scripts/blender/boss_desk/make.sh", "sheet", "turned", str(min(4, len(names))), *what], cwd=ROOT, env=dict(os.environ, BOSSDESK=OUT.as_posix()))
        im = cv2.imread(str(OUT/"shots/turned.png"), cv2.IMREAD_UNCHANGED)
        a = im[..., 3:]/255
        cv2.imwrite(str(OUT/"shots/turned.jpg"), (im[..., :3]*a+np.array([200, 198, 196])*(1-a)).astype("uint8"), [cv2.IMWRITE_JPEG_QUALITY, 88])
        print(OUT/"shots/turned.jpg")
    else:
        gate.compare("Graveyard", names)
        im = cv2.imread(str(OUT/"shots/compare.jpg"))
        cv2.imwrite(str(OUT/"shots/half.jpg"), cv2.resize(im, None, fx=.7, fy=.7, interpolation=cv2.INTER_AREA), [cv2.IMWRITE_JPEG_QUALITY, 88])

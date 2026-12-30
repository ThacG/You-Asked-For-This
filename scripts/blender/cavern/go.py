"""Builds, bakes, enters in the book and looks at the models of the cavern.

    python go.py DripColumn CaveTicketHut    build, bake, compare with the picture
    python go.py --quick DripColumn          build and compare without baked surfaces
    python go.py --look 180 DripColumn       only a picture, turned by 180 degrees more, a second number is the height it is seen from
    python go.py --bake | --compare          only bake, only compare
Output: assets/.local/CapsuleRun/Cavern. At most three Blender programs run at once, and nothing is baked while less than 3 GB of memory are free."""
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
OUT = ROOT/"assets/.local/CapsuleRun/Cavern"
VIEW = OUT/"view/Cavern"
sys.path[:0] = [str(HERE), str(ROOT/"scripts/materials"), str(ROOT/"scripts/quality"), str(ROOT/"scripts/blender/boss_desk")]
import cv2
import numpy as np
import bake
import gate
import hues
import palette
import surface

BOOK = json.loads((HERE/"sheet.json").read_text())["models"]
EXE = "C:/Program Files/Blender Foundation/Blender 5.2/blender.exe"
hues.add()
hues.paint_on(surface, OUT/"marks", BOOK)
bake.atlas.BLURRED = 13
bake.looks.OUTSIDE.add("Cavern")


def free():
    class Memory(ctypes.Structure):
        _fields_ = [("size", ctypes.c_ulong), ("load", ctypes.c_ulong)]+[(n, ctypes.c_ulonglong) for n in ("all", "free", "a", "b", "c", "d", "e")]
    m = Memory()
    m.size = ctypes.sizeof(m)
    ctypes.windll.kernel32.GlobalMemoryStatusEx(ctypes.byref(m))
    return m.free/2**30


def most(n):
    return BOOK[n].get("most", gate.MOST[BOOK[n]["class"]])


def build(names):
    lots = [names[i::3] for i in range(3)]
    jobs = [subprocess.Popen([EXE, "-b", "--factory-startup", "-P", str(HERE/"make.py"), "--", str(OUT/"models"), *lot], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, errors="replace") for lot in lots if lot]
    good = True
    for j in jobs:
        text = j.communicate()[0]
        scale = ""
        for line in text.splitlines():
            if line.startswith("SCALED"):
                scale = line.split(" ", 2)[2]
            if line.startswith("MODEL"):
                n = line.split()[1]
                e = json.loads((OUT/f"models/{n}.json").read_text())
                loose = [] if BOOK[n].get("hangs") else gate.floating(gate.points("Cavern", n)[0])
                print(f"{n:<16}{e['tris']:>5} of {most(n):<5} {e['size'][0]:.1f} x {e['size'][2]:.1f} x {e['size'][1]:.1f}  scaled {scale}{'  TOO MANY' if e['tris'] > most(n) else ''}{f'  LOOSE {loose[:5]}' if loose else ''}")
        if "Traceback" in text:
            good = False
            print(text[text.index("Traceback"):][-900:])
    return good


def enter(names):
    f = ROOT/"assets/quality/Cavern.json"
    b = json.loads(f.read_text(encoding="utf-8")) if f.exists() else {"models": {}}
    for n in names:
        row = {k: BOOK[n][k] for k in ("class", "turn", "height", "picture", "hangs", "most") if k in BOOK[n]}
        x0, y0, x1, y1 = BOOK[n]["px"]
        b["models"].setdefault(n, {}).update(row, box=[round(v, 4) for v in (x0/1280, y0/720, x1/1280, y1/720)])
    f.write_text(json.dumps(b, indent=1), encoding="utf-8", newline="\n")


def render(out, cols, what):
    """The shared sheet with one more colour of light: violet."""
    base = OUT if baked else OUT/"view/Plain"
    (OUT/"shots").mkdir(exist_ok=True)
    run = subprocess.run([EXE, "-b", "--factory-startup", "-P", str(HERE/"view.py"), "--", str(base).replace("\\", "/"), str(out).replace("\\", "/"), str(cols), *what], capture_output=True, text=True, errors="replace")
    if "Error" in run.stdout+run.stderr:
        print((run.stdout+run.stderr)[-900:])


def show(names, turn=None, up=None):
    what = [f"{n}:{BOOK[n]['turn']+(turn or 0)}:{up if up is not None else BOOK[n]['height']}" for n in names]
    if turn is not None:
        out = OUT/"shots/turned.png"
        render(out, min(6, len(names)), what)
        im = cv2.imread(str(out), -1).astype("f")
        a = im[..., 3:]/255
        im = (im[..., :3]*a+np.array([200, 198, 196])*(1-a)).astype("uint8")
        im = cv2.resize(im, None, fx=.75, fy=.75, interpolation=cv2.INTER_AREA)
        cv2.imwrite(str(out.with_suffix(".jpg")), im, [cv2.IMWRITE_JPEG_QUALITY, 86])
        return print(out.with_suffix(".jpg"))

    class shim:                                                     # the gate draws its own sheet, only the renderer is ours
        run = staticmethod(lambda cmd, **_: render(OUT/"shots/gate.png", int(cmd[4]), cmd[5:]))
    held, gate.subprocess = gate.subprocess, shim
    try:
        gate.compare("Cavern", names)
    finally:
        gate.subprocess = held
    im = cv2.imread(str(OUT/"shots/compare.jpg"))                  # pages of eight models
    for old in (OUT/"shots").glob("page*.jpg"):
        old.unlink()
    for k in range(0, im.shape[0], 1800):
        cv2.imwrite(str(OUT/f"shots/page{k//1800}.jpg"), im[k:k+1800], [cv2.IMWRITE_JPEG_QUALITY, 88])


def plain():
    """The unbaked models in a folder of their own, so that the renderer does not take the baked ones."""
    base = OUT/"view/Plain"
    (base/"textures").mkdir(parents=True, exist_ok=True)
    palette.paint(base/"textures")
    if not (base/"models").exists():
        subprocess.run(["cmd", "/c", "mklink", "/J", str(base/"models"), str(OUT/"models")], stdout=subprocess.DEVNULL)


if __name__ == "__main__":
    args = sys.argv[1:]
    names = [n for n in args if n in BOOK]
    flags = [n for n in args if n.startswith("--")]
    numbers = [float(n) for n in args if n not in names and n not in flags]          # an unknown name stops here
    names = names or list(BOOK)
    quick = "--quick" in flags
    baked = not quick
    (OUT/"models").mkdir(parents=True, exist_ok=True)
    if not flags or quick:
        if not build(names):
            sys.exit(1)
    enter(names)
    if quick:
        plain()
    if not flags or "--bake" in flags:
        while free() < 3:
            time.sleep(10)
        bake.run("Cavern", names)
    if "--look" in flags:
        show(names, *(numbers or [180]))
    else:
        show(names)

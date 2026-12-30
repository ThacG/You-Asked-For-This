"""Builds, bakes, enters in the book and looks at the models of the new city.

    python go.py ClockTower Diner            build, bake, compare with the picture
    python go.py --quick ClockTower          build and compare without baked surfaces
    python go.py --look 180 ClockTower       only a picture, turned by 180 degrees more
    python go.py --bake ClockTower           only bake and compare
    python go.py --compare ClockTower        only compare
Output: assets/.local/CapsuleRun/Town. The pictures show the clock with its hands and the fountain with its water, which are models of their own."""
import json
import os
import pathlib
import shutil
import subprocess
import sys

sys.dont_write_bytecode = True
HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[2]
OUT = ROOT/"assets/.local/CapsuleRun/Town"
VIEW = OUT/"view/Town"
sys.path[:0] = [str(HERE), str(ROOT/"scripts/materials"), str(ROOT/"scripts/quality"), str(ROOT/"scripts/blender/boss_desk")]
import numpy as np
import bake
import gate
import palette
import surface
import tones

tones.add()
bake.atlas.BLURRED = 15                                             # bricks need more pixels than sand
bake.looks.OUTSIDE.add("Town")
FILES = {"tower": ("ClockTower", "Hour", "Minute"), "houses": ("BakeryHouse", "BarberHouse", "FireEscapeHouse", "BrownstoneHouse"), "rooms": ("Diner", "LaunderetteHouse", "Cinema"),
         "cars": ("CityBus", "CityTaxi", "CityVan"), "street": ("SubwayStairs", "BusShelter", "CallBox", "OldStreetLamp", "TrafficLight", "PavementTree", "RedHydrant", "WasteContainer", "StoneFountain", "Water", "PaperKiosk"),
         "edge": ("TownEdgeA", "TownEdgeB")}
BOOK = json.loads((HERE/"sheet.json").read_text())
plain = surface.sample


def level(finish, pos, frame, flat, offset, density):
    """Bricks and slates lie level on every wall and carry on around the corner."""
    if finish not in LEVEL:
        return plain(finish, pos, frame, flat, offset, density)
    up = np.array([0, 1, 0], "f")
    side = np.cross(up, flat)
    long = np.linalg.norm(side, axis=1, keepdims=True)
    side = np.where(long > .1, side/np.maximum(long, 1e-6), np.array([1, 0, 0], "f")).astype("f")
    rise = np.cross(flat, side)
    turned = np.stack([side, rise, flat], 2).astype("f")            # the pole is the third axis, so u and v are the first two
    return plain(finish, pos, turned, flat, offset*0, density)


LEVEL = [tones.FINISHES[k][0] for k in tones.WALLS]
surface.sample = level


def build(names):
    exe = "C:/Program Files/Blender Foundation/Blender 5.2/blender.exe"
    jobs = [subprocess.Popen([exe, "-b", "--factory-startup", "-P", str(HERE/f"{f}.py"), "--", str(OUT/"models"), n], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, errors="replace")
            for f, all_ in FILES.items() for n in names if n in all_]
    good = True
    for j in jobs:
        text = j.communicate()[0]
        for line in text.splitlines():
            if line.startswith("MODEL"):
                n = line.split()[1]
                e = json.loads((OUT/f"models/{n}.json").read_text())
                (x, z, y), c = e["size"], e["centre"]
                print(f"{n:<17}{e['tris']:>6} of {MOST(n):<6} {x:.1f} x {y:.1f} x {z:.1f}   x {c[0]-x/2:.1f}..{c[0]+x/2:.1f} y {-c[2]-y/2:.1f}..{-c[2]+y/2:.1f} z {c[1]-z/2:.1f}..{c[1]+z/2:.1f}")
                loose = [] if BOOK["models"][n].get("hangs") else gate.floating(gate.points("Town", n)[0])
                if loose:
                    print("   LOOSE", loose[:6])
        if "Traceback" in text:
            good = print(text[text.index("Traceback"):][:1500])
    return good is not None


def MOST(n):
    row = BOOK["models"][n]
    return row.get("most", gate.MOST[row["class"]])


def enter(names):
    f = ROOT/"assets/quality/Town.json"
    b = json.loads(f.read_text(encoding="utf-8")) if f.exists() else {"models": {}}
    for n in names:
        row = dict(BOOK["models"][n])
        x0, y0, x1, y1 = row.pop("px")
        b["models"].setdefault(n, {}).update(row, picture=BOOK["picture"], box=[round(v, 4) for v in (x0/1280, y0/720, x1/1280, y1/720)])
    f.write_text(json.dumps(b, indent=1), encoding="utf-8", newline="\n")


def dress(names, baked=True):
    """Copies for the pictures, with hands and water in their places."""
    import cv2
    for sub in ("models", "baked/models", "textures", "shots", "logs"):
        (VIEW/sub).mkdir(parents=True, exist_ok=True)
    if not (VIEW/"textures/Palette.png").exists():
        palette.paint(VIEW/"textures")
    for n, c in (("WoodDark", (30, 27, 25)), ("Cork", (232, 205, 160))):
        cv2.imwrite(str(VIEW/f"textures/{n}.png"), np.full((8, 8, 3), c, "uint8"))
    if not (VIEW/"baked/textures").exists() and (OUT/"baked/textures").exists():
        subprocess.run(["cmd", "/c", "mklink", "/J", str(VIEW/"baked/textures"), str(OUT/"baked/textures")], stdout=subprocess.DEVNULL)
    spots = json.loads((HERE/"moving.json").read_text())
    for n in names:
        for sub in ("models", "baked/models"):
            (VIEW/f"{sub}/{n}.json").unlink(missing_ok=True)
            if not (OUT/f"{sub}/{n}.json").exists() or (sub != "models" and not baked):
                continue
            head = json.loads((OUT/f"{sub}/{n}.json").read_text())
            with np.load(OUT/f"{sub}/{n}.npz") as z:
                blob = {s: z[s] for s in z.files}
            extra = {}
            made = json.loads((OUT/f"models/{n}.json").read_text())["made"]
            for name, at in spots.get(n, []):
                if not (OUT/f"models/{name}.npz").exists():
                    continue
                e = json.loads((OUT/f"models/{name}.json").read_text())["parts"]["Body"]
                a = np.load(OUT/f"models/{name}.npz")["Body"].copy()
                a[:, :3] += e["centre"]
                x, y, z, turn, clock = at
                t, k = np.radians(clock), np.radians(turn)
                spin = np.array([[np.cos(t), np.sin(t), 0], [-np.sin(t), np.cos(t), 0], [0, 0, 1]])       # clockwise, seen from the front
                yaw = np.array([[np.cos(k), 0, np.sin(k)], [0, 1, 0], [-np.sin(k), 0, np.cos(k)]])
                for c in (slice(0, 3), slice(3, 6)):
                    a[:, c] = a[:, c] @ (yaw @ spin).T
                a[:, :3] += (x, z, -y)
                tag = made["names"].index("tskyD:ceramic" if name == "Water" else "tblack:ceramic")      # borrows a spot of the same colour
                a[:, 6:8] = blob["Body"].reshape(-1, 3, 11)[made["faces"].index(tag)][:, 6:8].mean(0)
                extra.setdefault("Cork" if name == "Water" else "WoodDark", []).append(a)
            for s, a in extra.items():
                a = np.concatenate(a)
                lo, hi = a[:, :3].min(0), a[:, :3].max(0)
                a[:, :3] -= (lo+hi)/2
                blob[s] = a
                head["parts"][s] = {"tris": len(a)//3, "centre": ((lo+hi)/2).tolist(), "size": (hi-lo).tolist()}
            np.savez(VIEW/f"{sub}/{n}.npz", **blob)
            (VIEW/f"{sub}/{n}.json").write_text(json.dumps(head))


def small(src, dst):
    import cv2
    im = cv2.imread(str(src), cv2.IMREAD_UNCHANGED)
    if im.shape[2] == 4:
        a = im[..., 3:]/255
        im = (im[..., :3]*a+np.array([200, 198, 196])*(1-a)).astype("uint8")
        im = cv2.resize(im, None, fx=.72, fy=.72, interpolation=cv2.INTER_AREA)
    cv2.imwrite(str(dst), im, [cv2.IMWRITE_JPEG_QUALITY, 88])
    print(dst)


if __name__ == "__main__":
    names = [n for n in sys.argv[1:] if not n.startswith("--") and not n.lstrip("-").replace(".", "").isdigit()]
    flags = [n for n in sys.argv[1:] if n.startswith("--")]
    numbers = [n for n in sys.argv[1:] if n.lstrip("-").replace(".", "").isdigit()]
    names = names or list(BOOK["models"])
    os.environ.pop("QUALITY_MODELS", None)
    quick = "--quick" in flags
    (OUT/"models").mkdir(parents=True, exist_ok=True)
    if not flags or quick:
        if not build(names):
            sys.exit(1)
        enter(names)
    if not flags or "--bake" in flags:
        bake.run("Town", names)
    dress(names, not quick)
    if "--look" in flags:
        what = [f"{n}:{BOOK['models'][n]['turn']+float(numbers[0])}:{numbers[1] if len(numbers) > 1 else BOOK['models'][n]['height']}" for n in names]
        subprocess.run(["bash", "scripts/blender/boss_desk/make.sh", "sheet", "turned", str(min(4, len(names))), *what], cwd=ROOT, env=dict(os.environ, BOSSDESK=VIEW.as_posix()))
        small(VIEW/"shots/turned.png", VIEW/"shots/turned.jpg")
    else:
        os.environ["QUALITY_MODELS"] = str(VIEW)
        gate.compare("Town", names)

"""python scripts/blender/themepark/fair_go.py [names] [--build|--bake|--quick|--look|--check|--audit]

Builds and bakes the second half of the theme park, from GhostFront to InfoDesk. Without a flag it builds, bakes and looks. review/<Name>.jpg shows the
picture beside the model from all sides. --audit measures sizes, limits, loose pieces and the free openings. The steps are those of the cruise ship.
Sizes and limits come from themepark.json and sheet.json, where each model is on its picture stands below. Everything lands in assets/.local of the
folder this runs in, also in a worktree. Only the photos of the surfaces come from the main folder."""
import json
import os
import subprocess
import sys
from pathlib import Path
sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
MAIN = Path(subprocess.run(['git', 'rev-parse', '--path-format=absolute', '--git-common-dir'], cwd=ROOT, capture_output=True, text=True, check=True).stdout.strip()).parent
LOCAL, PLACE, PICTURE = ROOT / 'assets/.local', 'ThemePark', 'Concept_Park_Models2.png'
OUT = LOCAL / 'CapsuleRun' / PLACE
OUT.mkdir(parents=True, exist_ok=True)
os.environ.update(QUALITY_PREVIEWS=str(ROOT / 'assets/previews'), QUALITY_MODELS=str(OUT))
sys.argv.append('--place=' + PLACE)
sys.path.insert(0, str(HERE.parent / 'moon'))
import go as moon  # noqa: E402  (the moon's, because this file runs as __main__)
sys.argv.remove('--place=' + PLACE)
sys.path[:0] = [str(HERE), *(str(HERE.parent / k) for k in ('cruise', 'zoo', 'pool', 'jungle'))]
import fairpaint  # noqa: E402,F401
import parkpaint  # noqa: E402,F401  (the house over the flume borrows its timber)

# x0 y0 x1 y1 on the picture, and how far the model is turned to look like it
PX = {"GhostFront": (2, 5, 252, 228, -14), "GhostHall": (258, 58, 508, 228, -22), "GhostCar": (510, 58, 690, 224, -32), "CardboardGhost": (696, 32, 850, 228, -18), "PrizeStall": (856, 32, 1034, 228, -10),
      "GrandStall": (1036, 0, 1280, 230, -6), "PrizeBell": (42, 236, 196, 490, -22), "TinPyramid": (222, 280, 394, 474, -8), "PlushBear": (418, 254, 648, 480, -6), "PrizeBalloon": (672, 256, 786, 480, 0),
      "HeightBear": (856, 254, 1024, 484, -12), "QueuePost": (1104, 256, 1210, 476, 0), "QueueRibbon": (8, 538, 236, 668, 0), "RideLever": (266, 530, 426, 704, -24), "RideLeverArm": (500, 504, 580, 650, -60),
      "SnackCart": (648, 482, 832, 710, -18), "BulbLamp": (908, 486, 980, 712, 0), "InfoDesk": (1052, 478, 1258, 712, -22),
      "SignRide": (1104, 92, 1216, 176, -16), "SignLong": (1104, 92, 1216, 176, -16), "SignPrize": (1104, 92, 1216, 176, -16), "BellLamp": (908, 486, 980, 560, -24)}
# what only the picture of the whole park shows
PARK = "Concept_Park_A.png"
IN_PARK = {"FlumeHouse": (890, 70, 1015, 175, -28), "ParkHedge": (440, 500, 640, 620, -30), "ParkPuddle": (385, 460, 480, 495, 0)}
PX.update(IN_PARK)
HANGS = {"QueueRibbon", "RideLeverArm", "PrizeBalloon", "SignRide", "SignLong", "SignPrize", "BellLamp"}
TALL = {"GhostFront": .75, "GhostHall": 1.15, "FlumeHouse": 1.0}
# what has to stay empty, in Blender axes: (x0, x1), (y0, y1), (z0, z1)
FREE = {"GhostFront": [((s * 9.5 - 5, s * 9.5 + 5), (-6, 6), (.5, 13)) for s in (-1, 1)] + [((s * 9.5 - 7.2, s * 9.5 + 7.2), (-6, 6), (.5, 8.5)) for s in (-1, 1)],
        "GhostHall": [((s * 9.5 - 7.5, s * 9.5 + 7.5), (-20, 18), (.5, 13.5)) for s in (-1, 1)] + [((-17, 17), (5.2, 18), (.5, 13.5))],
        "GhostCar": [((-2, 2), (-1.1, .9), (2.1, 9))],
        "PrizeStall": [((-7.2, 7.2), (-6.7, -4.35), (4.05, 8.15)), ((-7.05, 7.05), (-6.5, -5.35), (11.8, 14.25))],
        "GrandStall": [((-9.05, 9.05), (-7.5, -6.35), (14, 17.05))],
        "PrizeBell": [((-1.5, 1.5), (-1.9, -1.33), (2.5, 18.5))],
        "RideLever": [((-.52, .52), (-2.3, 2.3), (3.3, 6.9))]}

table, book = json.loads((HERE / 'themepark.json').read_text()), json.loads((HERE / 'sheet.json').read_text())
BOOK = {'picture': PICTURE, 'pixels': {PICTURE: [1280, 720], PARK: [1280, 720]}, 'models': {n: {**book['models'][n], 'px': list(v[:4]), 'turn': v[4], **({'picture': PARK} if n in IN_PARK else {}), **({'hangs': True, 'swims': True} if n in HANGS else {}), **({'over': TALL[n]} if n in TALL else {})} for n, v in PX.items()}}
home = OUT / 'work/themepark'                              # the steps of the moon read both lists from a folder
home.mkdir(parents=True, exist_ok=True)
(home / 'sheet.json').write_text(json.dumps(BOOK, indent=1))
(home / 'themepark.json').write_text(json.dumps(table))

bake, gate = moon.bake, moon.gate
moon.OUT, moon.BOOK = OUT, BOOK
bake.LOCAL = gate.LOCAL = LOCAL
bake.surface.PHOTOS = MAIN / 'assets/.local/Materials'
gate.PREVIEWS, gate.KNOWN, gate.HELD = ROOT / 'assets/previews', OUT / 'checks', OUT / 'Unfinished.luau'


def enter(names):
    """Like the moon, but the gate turns the model and review.py the camera, so the gate gets the other sign."""
    moon.enter(names)
    path = gate.BOOK / f'{PLACE}.json'
    data = json.loads(path.read_text(encoding='utf-8'))
    for name in names:
        data['models'][name]['turn'] = -BOOK['models'][name]['turn']
    path.write_text(json.dumps(data, indent=1), encoding='utf-8', newline='\n')


def review(names, quick):
    import review as r
    from milky import milky
    r.ROOT, r.HERE = ROOT, home
    milky(r)
    r.compare(PLACE, names, quick)


if __name__ == '__main__':
    flags = {a for a in sys.argv[1:] if a.startswith('--')}
    names = [n for n in sys.argv[1:] if not n.startswith('--')] or list(PX)
    if not flags or '--build' in flags:
        subprocess.run([moon.exe, '-b', '--factory-startup', '-t', '5', '--python-exit-code', '1', '-P', str(HERE / 'fair_models.py'), '--', str(OUT / 'models'), *names], check=True)
        enter(names)
    if not flags or '--bake' in flags:
        from local import inherited
        with inherited(OUT):
            bake.run(PLACE, names)
    if flags & {'--look', '--quick'} or not flags:
        review(names, '--quick' in flags)
    if '--audit' in flags:
        import audit
        audit.ZONES.update(FREE)
        audit.HERE = home
        sys.exit(not audit.run(PLACE, names))
    if '--check' in flags:
        sys.exit(bool(gate.check(PLACE)))

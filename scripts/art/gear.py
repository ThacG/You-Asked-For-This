"""The pictures of the items and abilities a player can buy, cut out of paper like those of faces.py and made from the models of scripts/blender/gear.

    python scripts/art/gear.py            render, lay out the sheet, copy it into Studio's folder (--keep leaves that folder alone)

Writes assets/ui/OfficeGear.png, six in a row, 170 px each like OfficeGoods.png. ORDER is the order of GEAR in src/lobby/client/Icons.luau.
Nothing is uploaded."""
import json
import math
import pathlib
import sys

HERE = pathlib.Path(__file__).resolve()
ROOT = HERE.parents[2]
sys.dont_write_bytecode = True
sys.path[:0] = [str(HERE.parent), str(ROOT / "scripts")]
import faces  # noqa: E402
from quality import gate  # noqa: E402

faces.LOCAL = gate.LOCAL / "CapsuleRun/Gear"                                               # the finished models lie in the main folder, also for a worktree
faces.WORK = faces.LOCAL / "pictures"
faces.CELL, ROW = 170, 6
UP, NOSE = ((1, 0, 0), (0, 1, 0), (0, 0, 1)), ((-1, 0, 0), (0, -1, 0), (0, 0, 1))     # the stapler looks to -Z in the game, here to the front


def leaning(side, back=0.):
    """A turn to the side and to the back, in degrees."""
    a, b = math.radians(side), math.radians(back)
    return ((math.cos(a), 0, math.sin(a)), (math.sin(b) * math.sin(a), math.cos(b), -math.sin(b) * math.cos(a)), (-math.cos(b) * math.sin(a), math.sin(b), math.cos(b) * math.cos(a)))


def around(turn, size):
    """One piece of a ring on the floor."""
    a = math.radians(turn)
    return ((size * math.cos(a), -size * math.sin(a), 0), (size * math.sin(a), size * math.cos(a), 0), (0, 0, size))


# which models, how each is turned, and where it stands, in studs
ORDER = {"BubbleWrap": [("GearWrapRoll", UP, (0, 0, 0))], "GrapplingStapler": [("GearStapler", NOSE, (0, 0, 0))],
         "Overtime": [("GearClock", UP, (0, 0, 0)), ("GearCard", leaning(10, -8), (-.5, -.72, -.25))], "Stamp": [("GearStampHand", UP, (0, 0, 0))],
         "GlueBottle": [("GearGlueBottle", UP, (0, 0, 0))],
         "PaperStorm": [("GearPaperStack", UP, (0, 0, 0))],
         "DeskFan": [("GearFanHand", UP, (0, 0, 0))], "SwapShift": [("GearSwapCards", UP, (0, 0, 0))],
         "InflatableBoss": [("GearBossHead", NOSE, (0, 0, 0))], "LetterOpener": [("GearOpenerBlade", leaning(0, 90), (0, 0, 0))],
         "EmergencySlide": [("GearSlideCase", NOSE, (0, 0, 0))], "RevolvingDoors": [("GearDoorsPack", NOSE, (0, 0, 0))],
         "LunchBreak": [("GearLunchWatch", NOSE, (0, 0, 0))], "PersonalSpace": [("IconAlone", UP, (0, 0, 0)), *[("GearShockPuffsA", around(i * 60, .3), (0, 0, -.6)) for i in range(6)]],
         "FirmHandshake": [("IconFist", UP, (0, 0, 0))], "GoingUp": [("GearLiftCabin", NOSE, (0, 0, 0))],
         "StickyNote": [("GearNotePad", leaning(0, 50), (0, 0, 0))], "TripleEspresso": [("GearEspressoCup", UP, (0, 0, 0))],
         "CtrlZ": [("GearUndoKeys", leaning(0, 45), (0, 0, 0))], "CompanyMagnet": [("GearMagnet", UP, (0, 0, 0))],
         "StaplerScroll": [("GearScrollRoller", UP, (0, 0, 0))], "StaffEntrance": [("GearStaffFrame", UP, (0, 0, 0))],
         "FireDrill": [("GearDrillBell", NOSE, (0, 0, 0))], "HundredHits": [("GearHitsPen", leaning(0, 0), (0, 0, 0))],
         "FinalDeadline": [("GearDeadlineBall", UP, (0, 0, 0))], "Promotion": [("GearPromotionBadge", NOSE, (0, 0, 0))],
         "ImmortalityClause": [("GearClauseSeal", UP, (0, 0, 0))], "Termination": [("GearNoticeBox", NOSE, (0, 0, 0))],
         "OutOfOffice": [], "ConflictOfInterest": []}
# Made of light: these are laid on top of each other from the baked pictures of their effects, each with its size and its turn
LIGHT = {"OutOfOffice": ("GearAway", (("AwaySwirl", 1, 0), ("AwayFlow", .74, 40), ("AwayHole", .5, 0), ("AwayRing", .98, 0))),
         "ConflictOfInterest": ("GearConflict", (("ConflictBall", 1, 0), ("ConflictThreads", .99, 8), ("ConflictRim", 1, 0)))}
faces.TURN = {"BubbleWrap": 20, "GrapplingStapler": -52, "Overtime": -24, "Stamp": 32, "GlueBottle": -28, "PaperStorm": -32, "DeskFan": 148, "SwapShift": -24, "InflatableBoss": -24, "LetterOpener": -24, "EmergencySlide": -24, "RevolvingDoors": -20, "LunchBreak": -14, "PersonalSpace": -18, "FirmHandshake": -30, "GoingUp": -24, "StickyNote": -14, "TripleEspresso": -20, "CtrlZ": -18, "CompanyMagnet": -18, "StaplerScroll": -28, "StaffEntrance": -24, "FireDrill": -24, "HundredHits": -20, "FinalDeadline": 10, "Promotion": -14, "ImmortalityClause": -14, "Termination": -24}


def toys():
    """A fist out of a white cuff and somebody who wants to be alone, from rounded boxes. Only for their pictures, the game draws real people."""
    SKIN, CUFF, SLEEVE, GOLD = range(4)
    boxes = [((0, 0, 0), (1.9, 1.75, 1.3), .32, SKIN)]
    boxes += [((-.72 + .48 * i, .18 + (.05 if i in (1, 2) else 0), .66), (.47, 1.15, .62), .2, SKIN) for i in range(4)]
    boxes += [((.12, -.62, .78), (1.35, .48, .6), .22, SKIN), ((0, -.02, -1.0), (2.15, 2.0, .9), .22, CUFF), ((0, -.02, -2.0), (2.45, 2.3, 1.6), .25, SLEEVE), ((1.1, .1, -.95), (.2, .36, .36), .09, GOLD)]
    alone = [((0, 2.05, 0), (.95, .95, .95), .28, SKIN), ((0, 1.1, 0), (1.25, 1.1, .7), .14, CUFF), ((0, 1.18, .36), (.26, .9, .08), .035, SLEEVE)]
    alone += [((k * .33, .0, 0), (.58, 1.2, .62), .14, SLEEVE) for k in (-1, 1)]
    alone += [((k * 1.08, 1.45, 0), (1.05, .46, .5), .14, CUFF) for k in (-1, 1)] + [((k * 1.66, 1.45, 0), (.34, .46, .5), .13, SKIN) for k in (-1, 1)]
    for name, parts in (("IconFist", boxes), ("IconAlone", alone)):
        toy(name, parts)


def toy(name, boxes):
    import cv2
    import numpy as np
    rows = []
    for at, size, soft, colour in boxes:
        half, n = np.array(size) / 2, 14
        for axis in range(3):
            for sign in (-1, 1):
                g = np.linspace(-1, 1, n + 1)
                u, v = np.meshgrid(g, g, indexing="ij")
                q = np.zeros((n + 1, n + 1, 3))
                q[..., axis], q[..., (axis + 1) % 3], q[..., (axis + 2) % 3] = sign, u * sign, v
                q *= half
                core = np.clip(q, -half + soft, half - soft)
                k = q - core
                k /= np.linalg.norm(k, axis=-1, keepdims=True)
                w = np.dstack([core + k * soft + at, k, np.full((n + 1, n + 1), (colour + .5) / 4), np.full((n + 1, n + 1), .5)])
                a, b, c, d = w[:-1, :-1], w[1:, :-1], w[1:, 1:], w[:-1, 1:]
                rows.append(np.stack([a, b, c, a, c, d], 2).reshape(-1, 8))
    home = faces.LOCAL / "baked"
    np.savez(home / f"models/{name}.npz", Body=np.concatenate(rows).astype("f"))
    (home / f"models/{name}.json").write_text(json.dumps({"sheet": name, "parts": {"Body": {"centre": [0, 0, 0]}}}))
    for suffix, row in (("color", ((58, 166, 240), (236, 246, 252), (96, 52, 34), (60, 170, 226))), ("rough", ((140,) * 3, (190,) * 3, (200,) * 3, (70,) * 3)), ("metal", ((0,) * 3, (0,) * 3, (0,) * 3, (255,) * 3))):
        cv2.imwrite(str(home / f"textures/{name}_{suffix}.png"), np.repeat(np.array([row], "uint8"), 16, 1).repeat(16, 0))


def light(name):
    """One made of light, as a picture for the sticker."""
    import cv2
    import numpy as np
    effect, layers = LIGHT[name]
    side = (faces.CELL - 2 * (faces.EDGE + faces.FREE)) * faces.BIG
    seen = np.zeros((side, side, 4), "f")
    for art, size, turn in layers:
        a = cv2.imread(str(ROOT / f"vfx/{effect}/baked/{art}.png"), cv2.IMREAD_UNCHANGED).astype("f") / 255
        a[..., :3] *= a[..., 3:]
        m = cv2.getRotationMatrix2D((a.shape[1] / 2, a.shape[0] / 2), turn, size * side / a.shape[1])
        m[:, 2] += (side - a.shape[1]) / 2, (side - a.shape[0]) / 2
        a = cv2.warpAffine(a, m, (side, side), flags=cv2.INTER_AREA)
        seen = a + seen * (1 - a[..., 3:])
    seen[..., :3] /= np.maximum(seen[..., 3:], .004)
    cv2.imwrite(str(faces.WORK / f"{name}.png"), (seen * 255).clip(0, 255).astype("uint8"))


def main():
    import shutil
    import subprocess
    import cv2
    import numpy as np
    from studio_folder import textures
    faces.WORK.mkdir(exist_ok=True)
    (faces.WORK / "job.json").write_text(json.dumps({n: rows for n, rows in ORDER.items() if rows}))
    toys()
    for n in LIGHT:
        light(n)
    program = max(pathlib.Path("C:/Program Files/Blender Foundation").glob("Blender */blender.exe"), key=lambda f: float(f.parent.name.split()[1]))
    done = subprocess.run([str(program), "-b", "--factory-startup", "--python-exit-code", "1", "-P", str(HERE)], capture_output=True, text=True)
    assert done.returncode == 0, done.stdout[-1500:] + done.stderr[-1500:]
    C = faces.CELL
    sheet = np.zeros((-(-len(ORDER) // ROW) * C, ROW * C, 4), "f")
    for i, n in enumerate(ORDER):
        one = faces.sticker(n)
        assert max(one[0, :, 3].max(), one[-1, :, 3].max(), one[:, 0, 3].max(), one[:, -1, 3].max()) < .02, f"{n} touches the edge of its cell"
        sheet[i // ROW * C:(i // ROW + 1) * C, i % ROW * C:(i % ROW + 1) * C] = one
    out = ROOT / "assets/ui/OfficeGear.png"
    cv2.imwrite(str(out), (sheet * 255 + .5).clip(0, 255).astype("uint8"))
    if "--keep" not in sys.argv:
        shutil.copy(out, textures() / out.name)
    print(out.name, sheet.shape[1], "x", sheet.shape[0])


if __name__ == "__main__":
    try:
        import bpy  # noqa: F401
        inside = True
    except ImportError:
        inside = False
    if inside:
        faces.blender(json.loads((faces.WORK / "job.json").read_text()))
    else:
        main()

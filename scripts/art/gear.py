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


# which models, how each is turned, and where it stands, in studs
ORDER = {"BubbleWrap": [("GearWrapRoll", UP, (0, 0, 0))], "GrapplingStapler": [("GearStapler", NOSE, (0, 0, 0))],
         "Overtime": [("GearClock", UP, (0, 0, 0)), ("GearCard", leaning(10, -8), (-.5, -.72, -.25))], "Stamp": [("GearStampHand", UP, (0, 0, 0))],
         "GlueBottle": [("GearGlueBottle", UP, (0, 0, 0))],
         "PaperStorm": [("GearPaperStack", UP, (0, 0, 0))],
         "DeskFan": [("GearFanHand", UP, (0, 0, 0))], "SwapShift": [("GearSwapCards", UP, (0, 0, 0))],
         "InflatableBoss": [("GearBossHead", NOSE, (0, 0, 0))], "LetterOpener": [("GearOpenerBlade", leaning(0, 90), (0, 0, 0))],
         "EmergencySlide": [("GearSlideCase", NOSE, (0, 0, 0))], "RevolvingDoors": [("GearDoorsPack", NOSE, (0, 0, 0))]}
faces.TURN = {"BubbleWrap": 20, "GrapplingStapler": -52, "Overtime": -24, "Stamp": 32, "GlueBottle": -28, "PaperStorm": -32, "DeskFan": 148, "SwapShift": -24, "InflatableBoss": -24, "LetterOpener": -24, "EmergencySlide": -24, "RevolvingDoors": -20}


def main():
    import shutil
    import subprocess
    import cv2
    import numpy as np
    from studio_folder import textures
    faces.WORK.mkdir(exist_ok=True)
    (faces.WORK / "job.json").write_text(json.dumps(ORDER))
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

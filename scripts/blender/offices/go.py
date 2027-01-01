"""Builds, bakes and looks at the office hall: python scripts/blender/offices/go.py [names] [--build] [--bake] [--textures]
Files end up in assets/.local/CapsuleRun/Offices. Afterwards: view.py for pictures of the hall, stage.py for Studio."""
import json
import os
import pathlib
import subprocess
import sys

sys.dont_write_bytecode = True
HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[2]
OUT = ROOT/"assets/.local/CapsuleRun/Offices"
EXE = "C:/Program Files/Blender Foundation/Blender 5.2/blender.exe"
sys.path[:0] = [str(HERE), str(ROOT/"scripts/materials"), str(ROOT/"scripts/quality"), str(ROOT/"scripts/blender/boss_desk")]
os.environ.update(BLENDER=EXE, PYTHONDONTWRITEBYTECODE="1")
BOOK = json.loads((HERE/"sheet.json").read_text())
SMALL = {"RoomWall", "RoomFloor", "Nameplate", "Plinth", "PlinthHigh", "Shelf", "DeskBits", "OfficeLamp", "LikeStamp", "VacantNote", "LiftCar", "LiftBell", "NoteBlock", "Planter", "ClipRail", "OfficeDesk", "OfficeChair", "RulerEdge", "RoomTrim", "EndDoorLeaf", "EndRoom"}
HANGS = {"RoomWall", "Nameplate", "RoomTrim", "Shelf", "VacantNote", "RulerEdge", "DrawerHandle", "PencilLamp", "DeskBits", "OfficeLamp", "LiftCar", "EndDoorLeaf", "EndRoom"}      # they hang on something else
# Three pictures for everything: the fronts, what stands in an office, and the hall.
SHEETS = ({"FrontLowA", "FrontLowB", "FrontUpA", "FrontUpB", "FrontUpC", "Nameplate"},
          {"Plinth", "PlinthHigh", "Shelf", "OfficeDesk", "DeskBits", "OfficeChair", "OfficeLamp", "Planter", "LikeStamp", "VacantNote", "RoomTrim", "ClipRail"},
          {"RulerEdge", "Carpet", "FoldStairs", "DrawerHandle", "PencilLamp", "ArchiveBox", "ArchiveBoxB", "NoteBlock", "LiftCar", "LiftFrame", "LiftBell", "ExitDoor", "Yonder"}, {"RoomWall", "RoomFloor"}, {"EndDoor", "EndDoorLeaf", "EndRoom"})


def enter():
    f = ROOT/"assets/quality/Offices.json"
    b = json.loads(f.read_text(encoding="utf-8")) if f.exists() else {"models": {}}
    for n, box in BOOK["models"].items():
        b["models"].setdefault(n, {}).update({"class": "small" if n in SMALL else "normal", "picture": BOOK["picture"], "box": box, "turn": 25, **({"hangs": True} if n in HANGS else {})})
    f.write_text(json.dumps(b, indent=1), encoding="utf-8", newline="\n")


def main():
    names, flags = [a for a in sys.argv[1:] if not a.startswith("--")], {a for a in sys.argv[1:] if a.startswith("--")}
    if not flags or "--build" in flags:
        log = subprocess.run([EXE, "-b", "--factory-startup", "-t", "5", "--python-exit-code", "1", "-P", str(HERE/"models.py"), "--", str(OUT/"models"), *names], capture_output=True, text=True, errors="replace")
        text = log.stdout+log.stderr
        print("\n".join(" ".join(s.split()[:3]) for s in text.splitlines() if s.startswith("MODEL")))
        if log.returncode:
            sys.exit(text[text.find("Traceback"):][:2500])
        enter()
    if not flags or "--textures" in flags:
        import textures
        textures.main(OUT/"tiles")
    if not flags or "--bake" in flags:
        import bake
        import colours
        colours.add()
        bake.looks.FINISH["satin"] = bake.looks.Finish("leather_white", 2, .99, (.2, .4), 0, .3, "F4ECFF", .1)
        bake.atlas.batches = lambda models: [g for s in SHEETS for g in [[m for m in models if m.name in s]] if g]
        bake.atlas.BLURRED = 17
        bake.run("Offices", names)
        state = json.loads((OUT/"baked/sheets.json").read_text())
        for s, info in state.items():
            print(s, "pixels for a stud:", {k: round(v, 1) for k, v in list(info["density"].items())[:3]})


if __name__ == "__main__":
    main()

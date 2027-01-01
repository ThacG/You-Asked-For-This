"""Puts the office hall into Studio's local content folder and writes the module that builds it: OfficeHall<n>.rbxmx.

Local preview only, nothing is uploaded. Usage: python scripts/blender/offices/stage.py, then run the printed line in Studio, in Edit.
It makes Workspace.OfficeHall, far away from the plaza, and replaces an older one. What is called how: docs/maps/OfficeHall/BRIEF.md.
Models that have not passed the quality gate stop it. --trial takes them along, to look at them in the private test place."""
import json
import pathlib
import shutil
import sys

import numpy as np

sys.dont_write_bytecode = True
HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[2]
LOCAL, FOLDER = ROOT/"assets/.local/CapsuleRun/Offices", "doubleg_run"
sys.path[:0] = [str(HERE), str(ROOT/"maps/BossDeskLobby"), str(ROOT/"scripts"), str(ROOT/"scripts/quality")]
import gate
import layout as L
from dress import item, mesh_bytes
from studio_folder import textures

AT = (3000, 0, 0)                                              # the lobby is 1,000 wide


def main():
    refused = gate.refused("Offices")
    for n, why in refused.items():
        print("NOT PASSED", n, "- "+". ".join(why))
    if refused and "--trial" not in sys.argv:
        sys.exit(1)
    dst, models, sheets = textures(FOLDER), {}, {}
    for name in sorted({p["m"] for p in L.P} | {"VacantNote"}):
        f = LOCAL/f"baked/models/{name}.json"
        head, npz = json.loads(f.read_text()), np.load(f.with_suffix(".npz"))
        tag = int(f.with_suffix(".npz").stat().st_mtime) % 10**7           # Studio remembers files by name
        for old in dst.glob(f"OfficeHall-{name}-*.mesh"):
            old.unlink()
        sheet = head.get("sheet")
        if sheet and sheet not in sheets:
            picture = LOCAL/f"baked/textures/{sheet}_color.png"
            for old in dst.glob(f"Sheet-{sheet}-*.png"):
                old.unlink()
            sheets[sheet] = f"Sheet-{sheet}-{int(picture.stat().st_mtime) % 10**7}.png"
            shutil.copyfile(picture, dst/sheets[sheet])
        models[name] = []
        for slot, p in head["parts"].items():
            file = f"OfficeHall-{name}-{slot}-{tag}.mesh"
            (dst/file).write_bytes(mesh_bytes(npz[slot]))
            size = [max(v, .05) for v in p["size"]]                        # a flat floor still needs some thickness as a part
            models[name].append({"slot": slot, "file": file, "size": size, "centre": p["centre"], **({"sheet": sheets[sheet]} if slot == "Body" else {})})
    for f in (LOCAL/"tiles").glob("Office*.png"):
        shutil.copyfile(f, dst/f.name)
    data = {"at": AT, "models": models, "place": L.P, "solid": L.SOLID, "sheet": L.SHEETS, "lights": L.LIGHTS, "anchors": L.ANCHORS}
    n = 1+max([int(f.stem[10:]) for f in dst.glob("OfficeHall*.rbxmx") if f.stem[10:].isdigit()] or [0])
    for f in dst.glob("OfficeHall*.rbxmx"):
        f.unlink()
    code = (HERE/"build.luau").read_text(encoding="utf-8").replace("__DATA__", json.dumps(data, separators=(",", ":")))
    (dst/f"OfficeHall{n}.rbxmx").write_text(f'<roblox version="4">{item("OfficeHall", text=code)}</roblox>', encoding="utf-8")
    (LOCAL/"OfficeHall.luau").write_text(code, encoding="utf-8")           # for check.luau
    tris = {m: json.loads((LOCAL/f"baked/models/{m}.json").read_text())["tris"] for m in models}
    office = sum(tris[p["m"]] for p in L.P if p["group"] == "Office1")
    print(len(models), "models,", len(L.P), "placed,", sum(tris[p["m"]] for p in L.P), "triangles altogether,", office, "for one office,", sum(len(models[p["m"]]) for p in L.P), "mesh parts")
    print(f'return require(game:GetObjects("rbxasset://textures/{FOLDER}/OfficeHall{n}.rbxmx")[1])()')


if __name__ == "__main__":
    main()

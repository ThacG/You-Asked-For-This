"""Puts the models for side jobs, locks, tools and trophies that passed into Studio's local content folder and writes a module that adds them to ReplicatedStorage.DepthPieces.

Local preview only, nothing is uploaded. Usage: python scripts/blender/depth/stage.py [--trial] [names], then run the printed line in Studio, in Edit.
Pieces with the same name are replaced, all others in the folder stay, such as ToolRack and PhotoFrame from scripts/blender/items/stage.py.
--trial takes along what has not passed the quality gate. The game puts every piece by its pivot, which is the middle of its box in the game:
a piece in one part is a MeshPart with a pivot offset, one with glass, ice or lamps is a Model with parts named Body, Glass, Ice or Glow_<colour>."""
import json
import pathlib
import shutil
import sys

sys.dont_write_bytecode = True
ROOT = pathlib.Path(__file__).resolve().parents[3]
LOCAL, FOLDER, SET = ROOT/"assets/.local/CapsuleRun/Depth/baked", "doubleg_run", "DepthPieces"
sys.path[:0] = [str(ROOT/"scripts/blender/items"), str(ROOT/"scripts/blender/capsule"), str(ROOT/"scripts/quality"), str(pathlib.Path(__file__).parent)]
import importlib.util

spec = importlib.util.spec_from_file_location("items_stage", ROOT/"scripts/blender/items/stage.py")       # the same way of building and replacing
items = importlib.util.module_from_spec(spec)
spec.loader.exec_module(items)
import gate
import numpy as np
from dress import item, mesh_bytes
from studio_folder import textures
from table import TABLE

PLACE = """			part.Parent = folder
"""
OWN = """			if v.off then -- a lamp that is not lit: the same colour, but dark
				part.Material, part.Color = Enum.Material.SmoothPlastic, part.Color:Lerp(Color3.new(0, 0, 0), 0.72)
			end
			if v.middle then
				local model = folder:FindFirstChild(v.name) or Instance.new("Model")
				model.Name, part.Name, part.CFrame = v.name, v.surface, CFrame.new(unpack(v.centre))
				part.Parent, model.Parent = model, folder
				model.WorldPivot = CFrame.new(0, v.middle, 0)
			else
				part.Parent = folder
			end
"""
OFF = {"TargetCrate": ("Glow_yellow", "Glow_mint")}


def main():
    trial, only = "--trial" in sys.argv, [a for a in sys.argv[1:] if not a.startswith("--")]
    mark = '\t\t\tpart:SetAttribute("Surface", v.surface)\n'
    build = items.capsule.BUILD
    for old, new in ((items.OLD, items.NEW), (mark, items.PIVOT), (PLACE, OWN)):
        assert build.count(old) == 1, "capsule/stage.py builds its folder in another way now"
        build = build.replace(old, new)
    dst, refused, rows, sheets = textures(FOLDER), gate.refused("Depth"), [], {}
    for name, want in TABLE.items():
        if only and name not in only:
            continue
        if name in refused:
            print("ON TRIAL" if trial else "LEFT OUT", name, "- "+". ".join(refused[name]))
            if not trial:
                continue
        f = LOCAL/f"models/{name}.npz"
        tag = int(f.stat().st_mtime) % 10**7                      # Studio remembers files by name
        blob, row, high = np.load(f), json.loads(f.with_suffix(".json").read_text()), want["size"][1]/2
        for stale in dst.glob(f"{SET}-{name}-*.mesh"):
            stale.unlink()
        sheet = row["sheet"]
        if sheet not in sheets:
            picture = LOCAL/f"textures/{sheet}_color.png"
            sheets[sheet] = f"Sheet-{sheet}-{int(picture.stat().st_mtime) % 10**7}.png"
            for stale in dst.glob(f"Sheet-{sheet}-*.png"):
                stale.unlink()
            shutil.copyfile(picture, dst/sheets[sheet])
        for surface, p in row["parts"].items():
            file, c = f"{SET}-{name}-{surface}-{tag}.mesh", p["centre"]
            (dst/file).write_bytes(mesh_bytes(blob[surface]))
            where = {"middle": high} if len(row["parts"]) > 1 else {"pivot": [round(-c[0], 5), round(high-c[1], 5), round(-c[2], 5)]}
            rows.append({**where, "name": name, "surface": surface, "file": file, "centre": c, "size": p["size"], **({"off": True} if surface in OFF.get(name, ()) else {}), **({"sheet": sheets[sheet], "dull": False} if surface == "Body" else {})})
    n = 1
    if not only:
        for f in dst.glob("Depth*.rbxmx"):
            f.unlink()
    while (dst/f"Depth{n}.rbxmx").exists():
        n += 1
    (dst/f"Depth{n}.rbxmx").write_text(f'<roblox version="4">{item("Depth", text=build.replace("__DATA__", json.dumps({SET: rows})))}</roblox>', encoding="utf-8")
    print(SET, len({r["name"] for r in rows}), "models,", len(rows), "parts,", len(sheets), "sheets")
    print(f'return require(game:GetObjects("rbxasset://textures/{FOLDER}/Depth{n}.rbxmx")[1])()')


if __name__ == "__main__":
    main()

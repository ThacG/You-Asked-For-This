"""Puts the item models that passed into Studio's local content folder and writes a module that adds them to ReplicatedStorage.LootPieces.

Local preview only, nothing is uploaded. Usage: python scripts/blender/items/stage.py [--trial] [ids], then run the printed line in Studio, in Edit.
Run it after scripts/blender/capsule/stage.py, because that one makes LootPieces anew. Older pieces with the same name are replaced, all others stay.
--trial takes along what has not passed the quality gate, to look at it in the private test place.
--pack NAME gives the file a name of its own, so that it can lie beside the Items pack: --pack Tools takes the tools of the tasks alone.
Without it the tools are left out. Models that are named are always taken: --pack Pen ToolPen adds the red pen alone. The pieces in DEPTH go into DepthPieces, where the game puts them by their middle."""
import json
import pathlib
import shutil
import sys

sys.dont_write_bytecode = True
ROOT = pathlib.Path(__file__).resolve().parents[3]
sys.path[:0] = [str(ROOT/"scripts/blender/capsule"), str(ROOT/"scripts/quality")]
import stage as capsule                                           # the same way of building the parts
import gate
import numpy as np
from dress import item, mesh_bytes
from studio_folder import textures

LOCAL, FOLDER = gate.LOCAL/"Items", "doubleg_run"

OLD = """		local old = home:FindFirstChild(set)
		if old then
			old:Destroy()
		end
		local folder = Instance.new("Folder")
		folder.Name = set
"""
# The middle of the thing in the game, in studs from the floor of the model, where that is not the middle of the model itself.
DEPTH = {"ToolNetCast": .25, "ToolCoverOn": 1.12, "ToolRack": 1.1, "PhotoFrame": 1.55}
PIVOT = """			part:SetAttribute("Surface", v.surface)
			if v.pivot then
				part.PivotOffset = CFrame.new(unpack(v.pivot))
			end
"""
NEW = """		local folder = home:FindFirstChild(set) or Instance.new("Folder")
		folder.Name = set
		local fresh = {}
		for _, v in pieces do
			fresh[v.name] = true
		end
		for _, old in folder:GetChildren() do
			if fresh[old.Name] then
				old:Destroy()
			end
		end
"""


def main():
    args = sys.argv[1:]
    pack = args.pop(args.index("--pack")+1) if "--pack" in args else "Items"
    trial, only = "--trial" in args, [a for a in args if not a.startswith("--")]
    tools = json.loads((pathlib.Path(__file__).parent/"sheets.json").read_text())["tools"]["items"]
    assert OLD in capsule.BUILD, "capsule/stage.py builds its folder in another way now"
    dst, rows, sheets = textures(FOLDER), {"LootPieces": [], "DepthPieces": []}, {}
    refused = gate.refused("Items")
    for f in sorted((LOCAL/"models").glob("*.json")):
        if f.stem not in only if only else (f.stem in tools) != (pack == "Tools"):
            continue
        if f.stem in refused:
            print("ON TRIAL" if trial else "LEFT OUT", f.stem, "- "+". ".join(refused[f.stem]))
            if not trial:
                continue
        f = LOCAL/"baked/models"/f.name
        npz = f.with_suffix(".npz")
        tag = int(npz.stat().st_mtime) % 10**7                    # Studio remembers files by name
        blob, row = np.load(npz), json.loads(f.read_text())
        for stale in dst.glob(f"LootPieces-{f.stem}-*.mesh"):
            stale.unlink()
        sheet, home = row["sheet"], "DepthPieces" if f.stem in DEPTH else "LootPieces"
        if f.stem in DEPTH:
            assert len(row["parts"]) == 1, f"{f.stem} has to be one part"
        if sheet not in sheets:
            picture = LOCAL/f"baked/textures/{sheet}_color.png"
            sheets[sheet] = f"Sheet-{sheet}-{int(picture.stat().st_mtime) % 10**7}.png"
            for stale in dst.glob(f"Sheet-{sheet}-*.png"):
                stale.unlink()
            shutil.copyfile(picture, dst/sheets[sheet])
        for surface, p in row["parts"].items():
            file = f"LootPieces-{f.stem}-{surface}-{tag}.mesh"
            (dst/file).write_bytes(mesh_bytes(blob[surface]))
            pivot = {"pivot": [-p["centre"][0], round(DEPTH[f.stem]-p["centre"][1], 4), -p["centre"][2]]} if f.stem in DEPTH else {}
            rows[home].append({**pivot, "name": f.stem, "surface": surface, "file": file, "centre": p["centre"], "size": p["size"], **({"sheet": sheets[sheet], "dull": False} if surface == "Body" else {})})
    n = 1+max([int(f.stem[len(pack):]) for f in dst.glob(f"{pack}*.rbxmx") if f.stem[len(pack):].isdigit()] or [0])
    for f in dst.glob(f"{pack}*.rbxmx"):
        if f.stem[len(pack):].isdigit():
            f.unlink()
    mark = """			part:SetAttribute("Surface", v.surface)
"""
    assert mark in capsule.BUILD, "capsule/stage.py names its surfaces in another way now"
    code = capsule.BUILD.replace(OLD, NEW).replace(mark, PIVOT).replace("__DATA__", json.dumps({k: v for k, v in rows.items() if v}))
    (dst/f"{pack}{n}.rbxmx").write_text(f'<roblox version="4">{item(pack, text=code)}</roblox>', encoding="utf-8")
    for k, v in rows.items():
        print(k, len({r["name"] for r in v}), "models,", len(v), "parts")
    print(f'return require(game:GetObjects("rbxasset://textures/{FOLDER}/{pack}{n}.rbxmx")[1])()')


if __name__ == "__main__":
    main()

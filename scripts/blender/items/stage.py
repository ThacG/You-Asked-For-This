"""Puts the item models that passed into Studio's local content folder and writes a module that adds them to ReplicatedStorage.LootPieces.

Local preview only, nothing is uploaded. Usage: python scripts/blender/items/stage.py [--trial] [ids], then run the printed line in Studio, in Edit.
Run it after scripts/blender/capsule/stage.py, because that one makes LootPieces anew. Older pieces with the same name are replaced, all others stay.
--trial takes along what has not passed the quality gate, to look at it in the private test place."""
import json
import pathlib
import shutil
import sys

sys.dont_write_bytecode = True
ROOT = pathlib.Path(__file__).resolve().parents[3]
LOCAL, FOLDER = ROOT/"assets/.local/Items", "doubleg_run"
sys.path[:0] = [str(ROOT/"scripts/blender/capsule"), str(ROOT/"scripts/quality")]
import stage as capsule                                           # the same way of building the parts
import gate
import numpy as np
from dress import item, mesh_bytes
from studio_folder import textures

OLD = """		local old = home:FindFirstChild(set)
		if old then
			old:Destroy()
		end
		local folder = Instance.new("Folder")
		folder.Name = set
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
    trial, only = "--trial" in sys.argv, [a for a in sys.argv[1:] if not a.startswith("--")]
    assert OLD in capsule.BUILD, "capsule/stage.py builds its folder in another way now"
    dst, rows, sheets = textures(FOLDER), [], {}
    refused = gate.refused("Items")
    for f in sorted((LOCAL/"models").glob("*.json")):
        if only and f.stem not in only:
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
        sheet = row["sheet"]
        if sheet not in sheets:
            picture = LOCAL/f"baked/textures/{sheet}_color.png"
            sheets[sheet] = f"Sheet-{sheet}-{int(picture.stat().st_mtime) % 10**7}.png"
            for stale in dst.glob(f"Sheet-{sheet}-*.png"):
                stale.unlink()
            shutil.copyfile(picture, dst/sheets[sheet])
        for surface, p in row["parts"].items():
            file = f"LootPieces-{f.stem}-{surface}-{tag}.mesh"
            (dst/file).write_bytes(mesh_bytes(blob[surface]))
            rows.append({"name": f.stem, "surface": surface, "file": file, "centre": p["centre"], "size": p["size"], **({"sheet": sheets[sheet], "dull": False} if surface == "Body" else {})})
    n = 1+max([int(f.stem[5:]) for f in dst.glob("Items*.rbxmx")] or [0])
    for f in dst.glob("Items*.rbxmx"):
        f.unlink()
    code = capsule.BUILD.replace(OLD, NEW).replace("__DATA__", json.dumps({"LootPieces": rows}))
    (dst/f"Items{n}.rbxmx").write_text(f'<roblox version="4">{item("Items", text=code)}</roblox>', encoding="utf-8")
    print(len({r["name"] for r in rows}), "items,", len(rows), "parts")
    print(f'return require(game:GetObjects("rbxasset://textures/{FOLDER}/Items{n}.rbxmx")[1])()')


if __name__ == "__main__":
    main()

"""Puts the models of the tutorial into Studio's local content folder and writes the module that makes ReplicatedStorage.CoursePieces: Course<n>.rbxmx.

Local preview only, nothing is uploaded. Usage: python scripts/blender/tutorial/stage.py [--trial], then run the printed line in Studio, in Edit.
How the game puts them together: src/tutorial/client/Dress.luau. Every MeshPart is called like its piece, Centre says where its middle is, measured
from the middle of the underside, and Joint what moves by itself: Key, Wheel, Jaw, Dome, Light. --trial takes along what has not passed the gate."""
import json
import pathlib
import shutil
import sys

import numpy as np

sys.dont_write_bytecode = True
ROOT = pathlib.Path(__file__).resolve().parents[3]
LOCAL, FOLDER = ROOT/"assets/.local/CapsuleRun/Tutorial", "doubleg_run"
sys.path[:0] = [str(pathlib.Path(__file__).parent), str(ROOT/"maps/BossDeskLobby"), str(ROOT/"scripts"), str(ROOT/"scripts/quality")]
import gate
from dress import item, mesh_bytes
from studio_folder import textures
from table import TABLE

gate.KNOWN = LOCAL/"checks"
JOINT = {"Key": "Key", "WheelFront": "Wheel", "WheelBack": "Wheel", "Jaw": "Jaw", "Dome": "Dome"}
LAMPS = {"FrontDesk": 9, "WallLamp": 16, "MugStand": 9, "HangingLamp": 28, "LunchCapsule": 22, "HomePad": 14, "Lantern": 40}      # how far each one shines, as in Pieces.luau
FLAT = {"Carpet", "FloorStar", "PaintedRing", "FloorArrow", "LanternString"} | {n for n, r in TABLE.items() if r[0] == "Shell"}     # without a shadow. Those of the box come from the server's walls
BUILD = """-- Neon burns brighter than its colour, so these are darker than they look.
local GLOW = { warm = "E8943C", yellow = "EE9A4A", mint = "3FB08C", pale = "8FE3C8", cyan = "38B4D0", violet = "6A45E0" }
return function()
	local AssetService, Http = game:GetService("AssetService"), game:GetService("HttpService")
	local home = game:GetService("ReplicatedStorage")
	local folder, count = Instance.new("Folder"), 0
	folder.Name = "CoursePieces"
	for _, v in Http:JSONDecode([==[__DATA__]==]) do
		local part = AssetService:CreateMeshPartAsync(Content.fromUri("rbxasset://textures/doubleg_run/" .. v.file), { CollisionFidelity = Enum.CollisionFidelity.Box })
		part.Name, part.Size = v.name, Vector3.new(unpack(v.size))
		local glow = string.match(v.surface, "^Glow_(.+)")
		if glow then
			part.Material, part.Color = Enum.Material.Neon, Color3.fromHex(GLOW[glow])
			if v.lamp then
				local light = Instance.new("PointLight")
				light.Range, light.Brightness, light.Shadows, light.Color = v.lamp, 0.8, false, Color3.fromHex(if glow == "mint" then "65F5BE" else "FFD08A")
				light.Parent = part
			end
		else
			part.Material, part.TextureID, part.Color = Enum.Material.SmoothPlastic, "rbxasset://textures/doubleg_run/" .. v.sheet, Color3.new(1, 1, 1)
		end
		part.CastShadow = not glow and not v.flat
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
		part:SetAttribute("Centre", Vector3.new(unpack(v.centre)))
		part:SetAttribute("Surface", v.surface)
		if v.joint then
			part:SetAttribute("Joint", v.joint)
		end
		part.Parent = folder
		count += 1
	end
	local old = home:FindFirstChild("CoursePieces")
	if old then
		old:Destroy()
	end
	folder.Parent = home
	return count .. " pieces"
end"""


def main():
    refused, trial = gate.refused("Tutorial"), "--trial" in sys.argv
    dst, rows, sheets, tris = textures(FOLDER), [], {}, 0
    for name in TABLE:
        if name in refused:
            print("ON TRIAL" if trial else "LEFT OUT", name, "- "+". ".join(refused[name]))
            if not trial:
                continue
        f = LOCAL/f"baked/models/{name}.json"
        head, npz = json.loads(f.read_text()), np.load(f.with_suffix(".npz"))
        tag = int(f.with_suffix(".npz").stat().st_mtime) % 10**7        # Studio remembers files by name
        for old in dst.glob(f"CoursePieces-{name}-*.mesh"):
            old.unlink()
        sheet = head["sheet"]
        if sheet not in sheets:
            picture = LOCAL/f"baked/textures/{sheet}_color.png"
            for old in dst.glob(f"Sheet-{sheet}-*.png"):
                old.unlink()
            sheets[sheet] = f"Sheet-{sheet}-{int(picture.stat().st_mtime) % 10**7}.png"
            shutil.copyfile(picture, dst/sheets[sheet])
        piece, _, part = name.partition("_")
        for surface, p in head["parts"].items():
            file = f"CoursePieces-{name}-{surface}-{tag}.mesh"
            (dst/file).write_bytes(mesh_bytes(npz[surface]))
            tris += p["tris"]
            row = {"name": piece, "surface": surface, "file": file, "centre": p["centre"], "size": [max(v, .02) for v in p["size"]]}
            joint = JOINT.get(part) or ("Light" if piece == "HomePad" and surface != "Body" else None)
            if joint:
                row["joint"] = joint
            if surface == "Body":
                row["sheet"] = sheets[sheet]
            elif piece in LAMPS and surface != "Glow_pale":
                row["lamp"] = LAMPS[piece]
            if piece in FLAT:
                row["flat"] = True
            rows.append(row)
    n = 1+max([int(f.stem[6:]) for f in dst.glob("Course*.rbxmx") if f.stem[6:].isdigit()] or [0])
    for f in dst.glob("Course*.rbxmx"):
        if f.stem[6:].isdigit():
            f.unlink()
    (dst/f"Course{n}.rbxmx").write_text(f'<roblox version="4">{item("Course", text=BUILD.replace("__DATA__", json.dumps(rows, separators=(",", ":"))))}</roblox>', encoding="utf-8")
    print(len({r["name"] for r in rows}), "models,", len(rows), "parts,", tris, "triangles")
    print(f'return require(game:GetObjects("rbxasset://textures/{FOLDER}/Course{n}.rbxmx")[1])()')


if __name__ == "__main__":
    main()

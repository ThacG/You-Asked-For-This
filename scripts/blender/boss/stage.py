"""Puts the boss into Studio's local content folder and writes the module that makes his pieces: Boss<n>.rbxmx. Local preview only, nothing is uploaded.

Usage: python scripts/blender/boss/stage.py, then run the printed line in Studio, in Edit. It makes ReplicatedStorage.BossPieces, like CreaturePieces:
one MeshPart for each joint, named Boss<Joint>, with the attributes Surface and Centre, and besides them Joint (where it turns) and Under (its parent).
With the name of a pose, as in (...)("Talk"), it also stands him up in Workspace.BossPreview. Poses are in joints.py.
He has to have passed the quality gate. --trial takes him along without."""
import json
import pathlib
import shutil
import sys

import numpy as np

sys.dont_write_bytecode = True
HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[2]
LOCAL, FOLDER = ROOT/"assets/.local/CapsuleRun/Boss", "doubleg_run"
sys.path[:0] = [str(HERE), str(ROOT/"maps/BossDeskLobby"), str(ROOT/"scripts"), str(ROOT/"scripts/quality")]
import gate
import joints as J
from dress import item, mesh_bytes
from studio_folder import textures

BUILD = """return function(pose: string?): string
	local AssetService, Http = game:GetService("AssetService"), game:GetService("HttpService")
	local data = Http:JSONDecode([==[__DATA__]==])
	local home, folder = game:GetService("ReplicatedStorage"), Instance.new("Folder")
	local old = home:FindFirstChild("BossPieces")
	if old then
		old:Destroy()
	end
	folder.Name = "BossPieces"
	for _, v in data.pieces do
		local part = AssetService:CreateMeshPartAsync(Content.fromUri("rbxasset://textures/doubleg_run/" .. v.file), { CollisionFidelity = Enum.CollisionFidelity.Box })
		part.Name, part.Size, part.Material = "Boss" .. v.name, Vector3.new(v.size[1], v.size[2], v.size[3]), Enum.Material.SmoothPlastic
		part.TextureID, part.Color = "rbxasset://textures/doubleg_run/" .. data.sheet, Color3.new(1, 1, 1)
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
		part:SetAttribute("Surface", "Body")
		part:SetAttribute("Centre", Vector3.new(v.centre[1], v.centre[2], v.centre[3]))
		part:SetAttribute("Joint", Vector3.new(v.at[1], v.at[2], v.at[3]))
		part:SetAttribute("Under", v.under or "")
		part.Parent = folder
	end
	folder.Parent = home
	if pose then
		local turns = assert(data.poses[pose], "no such pose")
		local before = workspace:FindFirstChild("BossPreview")
		if before then
			before:Destroy()
		end
		local model, placed, ats = Instance.new("Model"), {}, {}
		model.Name = "BossPreview"
		for _, v in data.pieces do -- parents come first
			local at, turn = Vector3.new(v.at[1], v.at[2], v.at[3]), turns[v.name] or { 0, 0, 0 }
			local up = if v.under then placed[v.under] * CFrame.new(at - ats[v.under]) else CFrame.new(at)
			placed[v.name], ats[v.name] = up * CFrame.Angles(math.rad(turn[1]), math.rad(turn[2]), math.rad(turn[3])), at
			local part = (folder:FindFirstChild("Boss" .. v.name) :: BasePart):Clone()
			part.CFrame = placed[v.name] * CFrame.new(Vector3.new(v.centre[1], v.centre[2], v.centre[3]) - at)
			part.Parent = model
		end
		model.Parent = workspace
	end
	return #folder:GetChildren() .. " pieces"
end"""


def main():
    good, _, why, _ = gate.state("Boss", "Boss")
    if good != "PASS":
        print("NOT PASSED", ". ".join(why))
        if "--trial" not in sys.argv:
            sys.exit(1)
    dst, pieces, sheet, tris = textures(FOLDER), [], None, 0
    for old in [*dst.glob("Boss-*.mesh"), *dst.glob("Sheet-Boss_*.png")]:
        old.unlink()
    for k, (under, at) in J.JOINTS.items():
        f = LOCAL/f"baked/models/Boss{k}.json"
        head, npz = json.loads(f.read_text()), f.with_suffix(".npz")
        (slot, p), = head["parts"].items()
        tag = int(npz.stat().st_mtime) % 10**7                 # Studio remembers files by name
        if not sheet:
            picture = LOCAL/f"baked/textures/{head['sheet']}_color.png"
            sheet = f"Sheet-{head['sheet']}-{int(picture.stat().st_mtime) % 10**7}.png"
            shutil.copyfile(picture, dst/sheet)
        name = f"Boss-{k}-{tag}.mesh"
        (dst/name).write_bytes(mesh_bytes(np.load(npz)[slot]))
        pieces.append({"name": k, "file": name, "size": p["size"], "centre": p["centre"], "at": at, **({"under": under} if under else {})})
        tris += p["tris"]
    n = 1+max([int(f.stem[4:]) for f in dst.glob("Boss*.rbxmx") if f.stem[4:].isdigit()] or [0])
    for f in dst.glob("Boss[0-9]*.rbxmx"):
        f.unlink()
    code = BUILD.replace("__DATA__", json.dumps({"pieces": pieces, "sheet": sheet, "poses": J.POSES}, separators=(",", ":")))
    (dst/f"Boss{n}.rbxmx").write_text(f'<roblox version="4">{item("Boss", text=code)}</roblox>', encoding="utf-8")
    (LOCAL/"Boss.luau").write_text(code, encoding="utf-8")     # for a check without Studio
    print(len(pieces), "pieces,", tris, "triangles")
    print(f'return require(game:GetObjects("rbxasset://textures/{FOLDER}/Boss{n}.rbxmx")[1])()')


if __name__ == "__main__":
    main()

"""Puts creature models and sounds into Studio's local content folder and writes a module that builds the MeshParts.

Local preview only, nothing is uploaded. Usage: python stage.py  (needs NumPy), then run the printed line in Studio, in Edit.
Models that have not passed the quality gate stay out. --trial takes them along, to look at them in the private test place.
"""
import json
import pathlib
import shutil
import sys

ROOT = pathlib.Path(__file__).resolve().parents[3]
LOCAL = ROOT / "assets/.local/Creatures"
FOLDER = "doubleg_run"
sys.path[:0] = [str(ROOT / "maps/BossDeskLobby"), str(ROOT / "scripts"), str(ROOT / "scripts/quality")]
import gate
from dress import item, mesh_bytes
from studio_folder import textures

import numpy as np

BUILD = """return function()
	local AssetService, Http = game:GetService("AssetService"), game:GetService("HttpService")
	local home = game:GetService("ReplicatedStorage")
	local old = home:FindFirstChild("CreaturePieces")
	if old then
		old:Destroy()
	end
	local folder = Instance.new("Folder")
	folder.Name = "CreaturePieces"
	for _, v in Http:JSONDecode([==[__DATA__]==]) do
		local part = AssetService:CreateMeshPartAsync(Content.fromUri("rbxasset://textures/doubleg_run/" .. v[7]), { CollisionFidelity = Enum.CollisionFidelity.Box })
		part.Name, part.Size, part.Material = v[8], Vector3.new(v[4], v[5], v[6]), Enum.Material.SmoothPlastic
		if v[9] == "Body" then
			part.TextureID, part.Color = "rbxasset://textures/doubleg_run/__PALETTE__", Color3.new(1, 1, 1)
		elseif v[9] == "Glass" then -- a body you can see through
			part.Color, part.Transparency, part.CastShadow = Color3.fromHex("5FDB4E"), 0.38, false
		else -- a lamp or an eye
			part.Material, part.Color = Enum.Material.Neon, Color3.fromHex(({ Glow_iceA = "7FC8F2", Glow_iceB = "2F86E0", Glow_iceC = "1548B0", Glow_core = "38B0FF", Glow_cyan = "7FE6FF", Glow_red = "FF4A3A", Glow_mint = "65F5BE", Glow_violet = "9A5CFF", Glow_yellow = "FFD23F" })[v[9]] or "FFE2A0")
		end
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
		part:SetAttribute("Surface", v[9])
		part:SetAttribute("Centre", Vector3.new(v[1], v[2], v[3]))
		part.Parent = folder
	end
	folder.Parent = home
	return #folder:GetChildren() .. " pieces"
end"""


def main():
    dst = textures(FOLDER)
    data, trial = [], "--trial" in sys.argv
    refused = gate.refused("Creatures")
    for n, why in refused.items():
        print("ON TRIAL" if trial else "LEFT OUT", n, "- " + ". ".join(why))
    for f in sorted((LOCAL / "models").glob("*.json")):
        if f.stem in refused and not trial:
            continue
        npz = f.with_suffix(".npz")
        tag = int(npz.stat().st_mtime) % 10 ** 7                # Studio remembers files by name
        for stale in dst.glob(f"{f.stem}_*_*.mesh"):
            stale.unlink()
        for slot, p in json.loads(f.read_text())["parts"].items():
            name = f"{f.stem}_{slot}_{tag}.mesh"
            (dst / name).write_bytes(mesh_bytes(np.load(npz)[slot]))
            data.append([*p["centre"], *p["size"], name, f.stem, slot])
    colours = LOCAL / "textures/Palette.png"
    palette = f"CreaturePalette{int(colours.stat().st_mtime) % 10 ** 7}.png"       # also remembered by name
    for stale in dst.glob("CreaturePalette[0-9]*.png"):
        stale.unlink()
    shutil.copyfile(colours, dst / palette)
    shutil.copyfile(colours, dst / "CreaturePalette.png")                          # for the capsule and the loot
    for f in (LOCAL / "audio").glob("*.mp3"):
        shutil.copyfile(f, dst / f.name)
    n = 1 + max([int(f.stem[6:]) for f in dst.glob("Pieces*.rbxmx")] or [0])
    for f in dst.glob("Pieces*.rbxmx"):
        f.unlink()
    (dst / f"Pieces{n}.rbxmx").write_text(f'<roblox version="4">{item("Pieces", text=BUILD.replace("__PALETTE__", palette).replace("__DATA__", json.dumps(data)))}</roblox>', encoding="utf-8")
    print(len(data), "pieces")
    print(f'return require(game:GetObjects("rbxasset://textures/{FOLDER}/Pieces{n}.rbxmx")[1])()')


if __name__ == "__main__":
    main()

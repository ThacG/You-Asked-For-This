"""Puts creature models and sounds into Studio's local content folder and writes a module that builds the MeshParts.

Local preview only, nothing is uploaded. Usage: python stage.py  (needs NumPy), then run the printed line in Studio, in Edit.
A character that has not passed the quality gate yet keeps its old look from before/models, or stays out if it has none.
--trial takes the new ones along, to look at them in the private test place. The gate rates whole characters, see whole.py. Those
that are not in assets/quality/Creatures.json are older than the gate. Baked pieces bring their own picture.
"""
import json
import pathlib
import re
import shutil
import sys

ROOT = pathlib.Path(__file__).resolve().parents[3]
LOCAL = ROOT / "assets/.local/Creatures"
FOLDER = "doubleg_run"
sys.path[:0] = [str(ROOT / "maps/BossDeskLobby"), str(ROOT / "scripts"), str(ROOT / "scripts/quality"), str(ROOT / "scripts/publish"), str(pathlib.Path(__file__).resolve().parent)]
import gate
import joints_huge
import sounds
import whole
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
			part.TextureID, part.Color = "rbxasset://textures/doubleg_run/" .. (v[10] or "__PALETTE__"), Color3.new(1, 1, 1)
		elseif v[9] == "Glass" then -- a body you can see through
			part.Color, part.Transparency, part.CastShadow = Color3.fromHex("5FDB4E"), 0.38, false
		else -- a lamp or an eye
			part.Material, part.Color = Enum.Material.Neon, Color3.fromHex(({ Glow_iceA = "7FC8F2", Glow_iceB = "2F86E0", Glow_iceC = "1548B0", Glow_core = "38B0FF", Glow_cyan = "7FE6FF", Glow_red = "FF4A3A", Glow_mint = "65F5BE", Glow_violet = "9A5CFF", Glow_yellow = "FFD23F", Glow_fire = "F0701C" })[v[9]] or "FFE2A0")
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
    data, sheets, trial = [], {}, "--trial" in sys.argv
    files, ready = {f.stem: f for f in sorted((LOCAL / "models").glob("*.json"))}, []
    for n in sorted(whole.wholes()):
        if n not in whole.SINGLE:
            files.pop(n, None)                                   # the whole character is only for the gate
        good, _, why, _ = gate.state("Creatures", n)
        pieces = [p for p, *_ in whole.parts(n)]
        if good == "PASS" or trial:
            ready += pieces
        if good != "PASS":
            old = [p for p in pieces if p not in ready and (LOCAL / f"before/models/{p}.json").exists()]
            print("ON TRIAL" if trial else "OLD LOOK" if old else "LEFT OUT", n, "- " + ". ".join(why))
            if not trial:
                for p in pieces:
                    if p in old:
                        files[p] = LOCAL / f"before/models/{p}.json"
                    elif p not in ready:
                        files.pop(p, None)
    for p in set(ready) & files.keys():
        files[p] = LOCAL / f"models/{p}.json"                    # shared by many, so one that passed is enough
    for n, f in sorted(files.items()):
        baked = LOCAL / f"baked/models/{f.name}"                 # the same form, with coordinates for its own picture
        if n in ready and baked.exists():
            f = baked
        npz = f.with_suffix(".npz")
        tag = int(npz.stat().st_mtime) % 10 ** 7                # Studio remembers files by name
        for stale in dst.glob(f"{f.stem}_*_*.mesh"):
            stale.unlink()
        head = json.loads(f.read_text())
        sheet = head.get("sheet")
        if sheet and sheet not in sheets:
            picture = LOCAL / f"baked/textures/{sheet}_color.png"
            sheets[sheet] = f"Sheet-{sheet}-{int(picture.stat().st_mtime) % 10 ** 7}.png"
            for stale in dst.glob(f"Sheet-{sheet}-*.png"):
                stale.unlink()
            shutil.copyfile(picture, dst / sheets[sheet])
        for slot, p in head["parts"].items():
            name = f"{f.stem}_{slot}_{tag}.mesh"
            (dst / name).write_bytes(mesh_bytes(np.load(npz)[slot]))
            k, down = joints_huge.grown(f.stem)                  # what is bigger than a house is modelled small
            x, h, z = p["centre"]
            data.append([*(round(v, 4) for v in (x * k, (h - down) * k, z * k, *(v * k for v in p["size"]))), name, f.stem.replace("_", ""), slot, *([sheets[sheet]] if sheet and slot == "Body" else [])])
    colours = LOCAL / "textures/Palette.png"
    palette = f"CreaturePalette{int(colours.stat().st_mtime) % 10 ** 7}.png"       # also remembered by name
    for stale in dst.glob("CreaturePalette[0-9]*.png"):
        stale.unlink()
    shutil.copyfile(colours, dst / palette)
    shutil.copyfile(colours, dst / "CreaturePalette.png")                          # for the capsule and the loot
    sounds.stage(LOCAL / "audio", dst)
    n = 1 + max([int(f.stem[6:]) for f in dst.glob("Pieces*.rbxmx")] or [0])
    for f in dst.glob("Pieces*.rbxmx"):
        f.unlink()
    (dst / f"Pieces{n}.rbxmx").write_text(f'<roblox version="4">{item("Pieces", text=BUILD.replace("__PALETTE__", palette).replace("__DATA__", json.dumps(data)))}</roblox>', encoding="utf-8")
    print(len(data), "pieces")
    print(f'return require(game:GetObjects("rbxasset://textures/{FOLDER}/Pieces{n}.rbxmx")[1])()')


if __name__ == "__main__":
    main()

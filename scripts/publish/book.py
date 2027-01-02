"""Writes the numbers of everything that is uploaded to where the game and the places need them.

    python scripts/publish/book.py          writes src/common/shared/Published.luau for the scripts, and a swap for Studio

Run the printed line in Studio, in Edit, in a place that is about to be published: it gives every model and picture that still points
to this computer its uploaded number, and lists what is left. Upload first, see upload.py and sounds.py."""
import json
import re
import sys

from upload import FOLDERS, ROOT, book, sha, staged
from studio_folder import textures

SWAP = """local A, Http = game:GetService("AssetService"), game:GetService("HttpService")
local IDS = Http:JSONDecode([==[__DATA__]==])
local PICTURES = { MeshPart = { "TextureID" }, Decal = { "Texture" }, Texture = { "Texture" }, ParticleEmitter = { "Texture" }, Beam = { "Texture" }, Trail = { "Texture" },
	ImageLabel = { "Image" }, ImageButton = { "Image" }, MaterialVariant = { "ColorMap", "NormalMap", "RoughnessMap", "MetalnessMap" },
	Sky = { "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp" } }
return function()
	local meshes, pictures, left = 0, 0, {}
	local function look(item: Instance)
		for _, p in PICTURES[item.ClassName] or {} do
			local old = (item :: any)[p]
			if string.sub(old, 1, 11) == "rbxasset://" and string.find(old, "doubleg", 1, true) then
				if IDS[old] then
					(item :: any)[p] = "rbxassetid://" .. IDS[old]
					pictures += 1
				else
					left[old] = item:GetFullName()
				end
			end
		end
	end
	local parts = {}
	for _, item in game:GetDescendants() do
		pcall(look, item)
		if item:IsA("MeshPart") and string.sub(item.MeshId, 1, 11) == "rbxasset://" then
			table.insert(parts, item)
		end
	end
	local fresh, at = {}, 0 -- one new part per model, the others copy it
	local running = 0
	for _ = 1, 16 do
		running += 1
		task.spawn(function()
			while at < #parts do
				at += 1
				local part = parts[at]
				local id = IDS[part.MeshId]
				if not id then
					left[part.MeshId] = part:GetFullName()
				else
					local ok, why = pcall(function()
						local size, key = part.Size, id .. part.CollisionFidelity.Name
						fresh[key] = fresh[key] or A:CreateMeshPartAsync(Content.fromUri("rbxassetid://" .. id), { CollisionFidelity = part.CollisionFidelity, RenderFidelity = Enum.RenderFidelity.Automatic })
						local paint = part.TextureID
						part:ApplyMesh(fresh[key]) -- takes the picture off along with the old mesh
						part.Size, part.TextureID = size, paint
						meshes += 1
					end)
					if not ok then
						left[part.MeshId] = tostring(why)
					end
				end
			end
			running -= 1
		end)
	end
	while running > 0 do
		task.wait(0.2)
	end
	local bare = 0
	for _, part in parts do
		bare += if part.TextureID == "" and not part:FindFirstChildOfClass("SurfaceAppearance") then 1 else 0
	end
	return Http:JSONEncode({ meshes = meshes, pictures = pictures, bare = bare, left = left })
end"""


def main():
    rows, ids, pictures = book(), {}, {}
    for f, kind, uri in staged():
        row = rows.get(sha(f))
        if row:
            ids[uri] = row["id"]
            if kind == "Image" and f.parent.name != "doubleg_loading":          # those are in Loading/Art.luau, which comes first
                where = f.parent.relative_to(textures(FOLDERS[0]).parent).as_posix()
                pictures[f.name if where == FOLDERS[0] else f"{where}/{f.name}"] = row["id"]
    packed = ROOT / "assets/published_sounds.json"
    packs = json.loads(packed.read_text(encoding="utf-8")) if packed.exists() else {"packs": {}, "sounds": {}}
    heard = {n: (packs["packs"][s["pack"]], s["from"], s["to"]) for n, s in packs["sounds"].items() if packs["packs"].get(s["pack"])}
    lines = ["--!strict", "-- Written by scripts/publish/book.py. Do not edit by hand. Pictures: file and number. Sounds: number of the pack, and from which second to which.",
             "return {", "\tPictures = {"]
    lines += [f'\t\t["{n}"] = {i},' for n, i in sorted(pictures.items()) if not n.startswith(("Sheet-", "Still-")) and "CreaturePalette" not in n]
    lines += ["\t} :: { [string]: number },", "\tSounds = {"]
    lines += [f'\t\t["{n}"] = {{ {p}, {a}, {b} }},' for n, (p, a, b) in sorted(heard.items())]
    lines += ["\t} :: { [string]: { number } },", "}", ""]
    (ROOT / "src/common/shared/Published.luau").write_text("\n".join(lines), encoding="utf-8", newline="\n")
    # The blue second picture of a sheet, by the number of the sheet
    twins = {i: pictures["Still-" + n[6:]] for n, i in pictures.items() if n.startswith("Sheet-") and "Still-" + n[6:] in pictures}
    twins |= {i: pictures["Still-" + n] for n, i in pictures.items() if n.startswith("CreaturePalette") and "Still-" + n in pictures}
    (ROOT / "src/run/shared/Stills.luau").write_text("\n".join(["--!strict", "-- Written by scripts/publish/book.py. Do not edit by hand. The number of a sheet, and that of its steel-blue second picture, see scripts/art/still.py.",
        "return {", *[f"\t[{a}] = {b}," for a, b in sorted(twins.items())], "} :: { [number]: number }", ""]), encoding="utf-8", newline="\n")
    from dress import item
    home = textures(FOLDERS[0])
    n = 1 + max([int(f.stem[4:]) for f in home.glob("Swap*.rbxmx")] or [0])
    for f in home.glob("Swap*.rbxmx"):
        f.unlink()
    (home / f"Swap{n}.rbxmx").write_text(f'<roblox version="4">{item("Swap", text=SWAP.replace("__DATA__", json.dumps(ids)))}</roblox>', encoding="utf-8")
    print(len(pictures), "pictures and", len(heard), "sounds written,", len(ids), "numbers in the swap")
    print(f'return require(game:GetObjects("rbxasset://textures/{FOLDERS[0]}/Swap{n}.rbxmx")[1])()')


if __name__ == "__main__":
    sys.exit(__doc__) if len(sys.argv) > 1 else main()

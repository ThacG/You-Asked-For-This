"""Turns photo materials into the grounds of the open places and shows them in Studio without an upload.

Usage: python grounds.py [names]      then run the line it prints in Studio, in Edit, once after every start of Studio

Every ground keeps the structure of its photo and gets the colour we want, because a photo of sand is grey and ours is a desert. The names
and base materials are those in src/run/server/Open/Soils.luau. Results are in assets/.local/Grounds, ready for an upload one day.
"""
import json
import pathlib
import shutil
import subprocess
import sys

HERE = pathlib.Path(__file__).resolve()
ROOT = HERE.parents[2]
PHOTOS, OUT = ROOT / "assets/.local/Materials", ROOT / "assets/.local/Grounds"
BLENDER = "C:/Program Files/Blender Foundation/Blender 5.2/blender.exe"
# photo, base material, colour, contrast, studs per tile
GROUNDS = {
    "Dune": ("aerial_beach_01", "Sand", "E6BE85", 1.0, 22),
    "RedSand": ("sandstone_cracks", "Ground", "CC7E4E", 1.1, 18),
    "Track": ("gravel_floor", "Mud", "C99F6C", 0.6, 12),
    "Paving": ("cobblestone_floor_08", "Sandstone", "CFAF7E", 0.8, 13),
    "Clay": ("mud_cracked_dry_03", "Salt", "DDB283", 1.0, 16),
    "BeachSand": ("coast_sand_01", "Sand", "E8CB9A", 0.9, 16),
    "WetSand": ("damp_beach_sand", "Ground", "B08C62", 0.9, 14),
    "DuneSand": ("aerial_beach_01", "Sand", "DDB47C", 1.0, 20),
    "Boardwalk": ("wood_floor_deck", "Mud", "B08A5E", 0.9, 10),
    "Rock": ("rock_face_03", "Rock", "7C746C", 0.9, 20),
    "ForestFloor": ("forrest_ground_01", "Ground", "5E5238", 1.0, 14),
    "Moss": ("moss_wood", "Grass", "5C7A3C", 0.9, 12),
    "Trail": ("rocky_trail", "Mud", "8E7050", 0.8, 14),
    "Leaves": ("leaves_forest_ground", "LeafyGrass", "85613C", 1.0, 10),
    "Stream": ("gravel_floor", "Cobblestone", "4A5C58", 0.8, 10),
}


def recolour(names):
    """Runs inside Blender, which can read and write pictures."""
    import bpy
    import numpy as np
    for name in names:
        photo, _, want, contrast, _ = GROUNDS[name]
        picture = bpy.data.images.load(str(PHOTOS / f"{photo}_diff.jpg"))
        picture.colorspace_settings.name = "Non-Color"      # the numbers as they are in the file
        px = np.empty(len(picture.pixels), dtype=np.float32)
        picture.pixels.foreach_get(px)
        px = px.reshape(-1, 4)
        goal = np.array([int(want[i:i + 2], 16) / 255 for i in (0, 2, 4)])
        rgb = px[:, :3]
        mean = rgb.mean(axis=0)
        px[:, :3] = np.clip(goal * (1 + (rgb / mean - 1) * contrast), 0, 1)
        picture.pixels.foreach_set(px.ravel())
        picture.filepath_raw, picture.file_format = str(OUT / f"{name}_diff.jpg"), "JPEG"
        picture.save(quality=92)
        for kind, short in (("nor_gl", "nor"), ("rough", "rough")):
            shutil.copyfile(PHOTOS / f"{photo}_{kind}.jpg", OUT / f"{name}_{short}.jpg")
        print("GROUND", name)


LOAD = """return function()
	local rows = game:GetService("HttpService"):JSONDecode([==[__DATA__]==])
	local assets, store = game:GetService("AssetService"), game:GetService("MaterialService")
	local function picture(file)
		local image = assets:CreateEditableImageAsync(Content.fromUri("rbxasset://textures/doubleg_run/" .. file))
		local result, content = assets:CreateDataModelContentAsync(Content.fromObject(image))
		assert(result == Enum.CreateContentResult.Success, `{file}: {result}`)
		image:Destroy()
		return content
	end
	for _, row in rows do
		local new = store:FindFirstChild(row.name) or Instance.new("MaterialVariant") -- never a second one, or the terrain loses it
		new.Name, new.BaseMaterial, new.StudsPerTile, new.MaterialPattern = row.name, Enum.Material[row.base], row.studs, Enum.MaterialPattern.Organic
		new.ColorMapContent, new.NormalMapContent, new.RoughnessMapContent = picture(row.diff), picture(row.nor), picture(row.rough)
		new.Parent = store
	end
	return #rows .. " grounds"
end"""


def stage():
    sys.path[:0] = [str(ROOT / "scripts"), str(ROOT / "scripts/blender/capsule")]
    from stage import FOLDER, item
    from studio_folder import textures
    home, rows = textures(FOLDER), []
    for old in home.glob("Ground*"):
        old.unlink()
    for name, (_, base, _, _, studs) in GROUNDS.items():
        row = {"name": name, "base": base, "studs": studs}
        for kind in ("diff", "nor", "rough"):
            source = OUT / f"{name}_{kind}.jpg"
            row[kind] = f"Ground{name}_{kind}_{int(source.stat().st_mtime) % 10 ** 7}.jpg"      # Studio remembers files by name
            shutil.copyfile(source, home / row[kind])
        rows.append(row)
    tag = max(int(f.stat().st_mtime) for f in [HERE, *OUT.glob("*_diff.jpg")]) % 10 ** 7
    (home / f"Grounds{tag}.rbxmx").write_text(f'<roblox version="4">{item("Grounds", text=LOAD.replace("__DATA__", json.dumps(rows)))}</roblox>', encoding="utf-8")
    print(f'return require(game:GetObjects("rbxasset://textures/{FOLDER}/Grounds{tag}.rbxmx")[1])()')


if __name__ == "__main__":
    if "--" in sys.argv:
        recolour(sys.argv[sys.argv.index("--") + 1:])
    else:
        OUT.mkdir(parents=True, exist_ok=True)
        todo = sys.argv[1:] or [n for n in GROUNDS if not (OUT / f"{n}_diff.jpg").exists()]
        if todo:
            done = subprocess.run([BLENDER, "-b", "--factory-startup", "-P", str(HERE), "--", *todo], capture_output=True, text=True).stdout
            print("\n".join(x for x in done.splitlines() if x.startswith("GROUND") or "Error" in x))
        stage()

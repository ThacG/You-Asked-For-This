"""Puts the capsule, loot, window, film and shop pieces into Studio's local content folder and writes a module that builds the MeshParts.

Local preview only, nothing is uploaded. Usage: python stage.py  (needs NumPy), then run the printed line in Studio, in Edit.
--only ForestPieces,DecorPieces makes a small file with these sets alone. It removes nothing, so the last whole line keeps working.
Models that have not passed the quality gate stay out. --trial takes them along, to look at them in the private test place.
Each piece becomes one MeshPart per surface: Body takes its colours from the palette picture, or from its own sheet when it is baked, Glow_* parts shine.
"""
import json
import pathlib
import shutil
import sys

ROOT = pathlib.Path(__file__).resolve().parents[3]
FOLDER = "doubleg_run"
SETS = {"CapsulePieces": "models", "LootPieces": "Loot/models", "WindowPieces": "Window/models", "FilmPieces": "Film/models", "ShopPieces": "Shop/models", "SmashPieces": "Smash/models", "OfficePieces": "Office/models",
        "SchoolPieces": "School/models", "HospitalPieces": "Hospital/models", "PrisonPieces": "Prison/models", "MansionPieces": "Mansion/models", "StationPieces": "Station/models", "ForestPieces": "Forest/models", "CityPieces": "City/models", "BeachPieces": "Beach/models", "MuseumPieces": "Museum/models",
        "CircusPieces": "Circus/models", "CastlePieces": "Castle/models", "DesertPieces": "Desert/models",
        "TownPieces": "Town/models", "GraveyardPieces": "Graveyard/models", "CavernPieces": "Cavern/models", "FarmPieces": "Farm/models", "KeepPieces": "Keep/models", "ArcticPieces": "Arctic/models", "CandyPieces": "Candy/models", "VolcanoPieces": "Volcano/models", "UnderwaterPieces": "Underwater/models", "FairPieces": "Fair/models", "HotelPieces": "Hotel/models", "MoonPieces": "Moon/models", "JunglePieces": "Jungle/models", "PoolPieces": "Pool/models", "ZooPieces": "Zoo/models", "CruisePieces": "Cruise/models", "ThemeParkPieces": "ThemePark/models", "AirportPieces": "Airport/models",
        "PartyPieces": "Party/models", "FindPieces": "Finds/models", "GearPieces": "Gear/models", "DecorPieces": "Decor/models",
        **{f"{n}Pieces": f"{n}/models" for n in ("Manor", "PrisonHall", "StationHall", "SchoolHall", "HospitalHall", "Flights")}}
NAMES = {"FarmPieces": {"StoneWell": "FarmWell"}, "ArcticPieces": {"IronBrazier": "SnowBrazier"}, "VolcanoPieces": {"StoneHead": "TickleHead", "Basket": "LiftCage"}, "MoonPieces": {"CrystalCluster": "MoonCrystals"}, "AirportPieces": {"LuggagePile": "TerminalBags"}, "JunglePieces": {"FallenTrunk": "GorgeTrunk"}, "ZooPieces": {"TicketBooth": "ZooBooth"}}  # names other places have, see scripts/open_pieces.py
LOBBY = ["CapsuleStapler", "CapsuleClock", "CapsuleLunchbox", "CapsuleTape", "CapsuleGlobe", "Desk", "Pad", "Mug", "Monitor", "BooksA", "NoteBig", "Pencil", "BossChair"]  # the films borrow these
SHINY = ("Metal", "Glass")                                         # everything else is matt, or the sun makes plastic of it
sys.path[:0] = [str(ROOT / "maps/BossDeskLobby"), str(ROOT / "scripts"), str(ROOT / "scripts/quality")]
import gate
LOCAL = gate.LOCAL / "CapsuleRun"                                     # the main folder, also from a worktree
import sounds
from dress import item, mesh_bytes
from studio_folder import textures

import numpy as np

BUILD = """local GLOW = { warm = "FFD79A", mint = "3A8C6E", cyan = "2F7FB0", blue = "2A5FD0", red = "B8281E", state = "B8281E", violet = "6A4FD0", pink = "D0508A", yellow = "E0A030", fire = "F0701C", core = "FFD08A", shell = "FFB45C" }
local OWN = { MoonPieces = { warm = "E8943C" }, UnderwaterPieces = { warm = "E8943C" }, ThemeParkPieces = { warm = "EE8F34", core = "FFD590", shell = "FFAE52" } } -- under a bright sky or through water the usual one turns white
-- Neon burns brighter than its colour, so these are darker than they look.
return function()
	local AssetService, Http = game:GetService("AssetService"), game:GetService("HttpService")
	local home, count = game:GetService("ReplicatedStorage"), 0
	for set, pieces in Http:JSONDecode([[__DATA__]]) do
		local old = home:FindFirstChild(set)
		if old then
			old:Destroy()
		end
		local folder = Instance.new("Folder")
		folder.Name = set
		for _, v in pieces do
			if v.tone then -- another picture for the same pieces, in the colour of another floor, see GearFx.tint
				local tone = Instance.new("Decal")
				tone.Name, tone.Color3, tone.Texture, tone.Parent = "Tone", Color3.fromHex(v.tone), "rbxasset://textures/doubleg_run/" .. v.file, folder
				tone:SetAttribute("Sheet", v.sheet)
				continue
			end
			local part = AssetService:CreateMeshPartAsync(Content.fromUri("rbxasset://textures/doubleg_run/" .. v.file), { CollisionFidelity = Enum.CollisionFidelity.Box })
			part.Name, part.Size = v.name, Vector3.new(unpack(v.size))
			local glow = string.match(v.surface, "^Glow_(.+)")
			if glow then
				part.Material, part.Color, part.CastShadow = Enum.Material.Neon, Color3.fromHex((OWN[set] or GLOW)[glow] or GLOW[glow] or GLOW.warm), false
				part.Transparency = if glow == "shell" then 0.5 else 0 -- milky glass around a lamp, its core shines through
			elseif v.surface == "Orb" then
				part.Material, part.Color, part.Transparency, part.Reflectance = Enum.Material.SmoothPlastic, Color3.fromHex("8FD3F2"), 0.25, 0.15
			elseif v.surface == "Glass" then
				part.Material, part.Color, part.Transparency = Enum.Material.Glass, Color3.fromHex("CFEFFF"), 0.7
			elseif v.surface == "Ice" then
				part.Material, part.Color, part.Transparency = Enum.Material.SmoothPlastic, Color3.fromHex("9FD0E6"), 0.45 -- not Glass, which hides what shines behind it
			elseif v.surface == "Puddle" then -- rain on the ground mirrors the sky, its damp edge only darkens the stones
				part.Material, part.Color, part.Transparency, part.Reflectance = Enum.Material.SmoothPlastic, Color3.fromHex("1B2533"), 0.12, 0.35
			elseif v.surface == "Damp" then
				part.Material, part.Color, part.Transparency, part.Reflectance = Enum.Material.SmoothPlastic, Color3.fromHex("2A2624"), 0.55, 0.05
			elseif v.sheet then
				part.Material, part.TextureID, part.Color = if v.dull then Enum.Material.Concrete else Enum.Material.SmoothPlastic, "rbxasset://textures/doubleg_run/" .. v.sheet, Color3.new(1, 1, 1) -- concrete is matt and keeps the colours
			elseif v.surface ~= "Body" then
				part.Material, part.TextureID, part.Color = Enum.Material.SmoothPlastic, "rbxasset://textures/doubleg_run/Film" .. v.surface .. ".png", Color3.new(1, 1, 1)
			else
				part.Material, part.TextureID, part.Color = Enum.Material.SmoothPlastic, "rbxasset://textures/doubleg_run/CreaturePalette.png", Color3.new(1, 1, 1)
			end
			part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
			part:SetAttribute("Centre", Vector3.new(unpack(v.centre)))
			part:SetAttribute("Surface", v.surface)
			part:SetAttribute("Sheet", v.tints) -- which tones belong to it
			part.Parent = folder
			count += 1
		end
		folder.Parent = home
	end
	return count .. " pieces"
end"""


TINTED = ("GearShockSlab", "GearShockStones", "GearShockPuffs", "GearShakeTrough", "GearDeadlineCorner")
FLOORS = ("E3B36C", "D2CBBF", "8E9092", "55565C", "97653F", "B96E48", "78893F", "E6ECF6", "34343C", "E59DB4", "5FA3AE")   # sand, tiles, concrete, asphalt, wood, red earth, grass, snow, basalt, candy, under water


def toned(sheet, picture, file, dst):
    """Broken floor in the colour of the floor: one picture for each of them. Gives the rows that stage.py hands over."""
    import cv2
    light, rows = cv2.imread(str(picture)).astype("f4") / 255, []
    for tone in FLOORS:
        paint = np.array(list(bytes.fromhex(tone))[::-1], "f4") / 255
        bright = np.clip((light.mean(2, keepdims=True) - .93) / .07, 0, 1)                                        # of all three colours together, or cream turns pink on a dark floor
        out = np.minimum(light / .93, 1) * paint
        out += (1 - out) * bright * .55                                                                          # the brightest stays nearly white
        name = f"{file.removesuffix('.png')}-{tone}.png"
        cv2.imwrite(str(dst / name), np.clip(out * 255, 0, 255).astype("u1"))
        rows.append({"tone": tone, "file": name, "sheet": file})
    return rows


SLIDES = ("E8B930", "E07060", "6FC0A4")                          # the same order as COLORS in PoolHall.luau


def painted(picture, piece, dst):
    """A part with a picture never shows its own colour. So a piece of a slide gets its picture three times: yellow, coral and mint."""
    import cv2
    light = cv2.imread(str(picture)).astype("f4")
    for i, tone in enumerate(SLIDES, 1):
        paint = np.array(list(bytes.fromhex(tone))[::-1]) / 255
        cv2.imwrite(str(dst / f"Pool{piece}{i}.png"), np.clip(light * 1.05 * paint, 0, 255).astype("u1"))


def main():
    dst = textures(FOLDER)
    data, sheets, trial = {}, {}, "--trial" in sys.argv
    only = sys.argv[sys.argv.index("--only") + 1].split(",") if "--only" in sys.argv else []
    assert set(only) <= set(SETS), f"no such set: {set(only) - set(SETS)}"
    for name, where in SETS.items():
        if only and name not in only:
            continue
        rows = data[name] = []
        low = name.removesuffix("Pieces").lower()
        made = {}                                                    # a place can have an older and a newer set
        for sizes in (ROOT / f"scripts/blender/shop/{low}.json", ROOT / f"scripts/blender/city/{low}.json", ROOT / f"scripts/blender/{low}/{low}.json"):
            if sizes.exists():
                made |= json.loads(sizes.read_text())
        refused = gate.refused(name.removesuffix("Pieces"))
        for n, why in refused.items():
            print("ON TRIAL" if trial else "LEFT OUT", n, "- " + ". ".join(why))
        for f in sorted((LOCAL / where).glob("*.json")) + ([ROOT / f"assets/.local/BossDesk/models/{n}.json" for n in LOBBY] if name == "FilmPieces" else []):
            if f.stem in refused and not trial:
                continue
            baked = f.parents[1] / ("Capsule" if name == "CapsulePieces" else "") / "baked/models" / f.name  # has the same form, but coordinates for its own picture
            if baked.exists():
                f = baked
            npz = f.with_suffix(".npz")
            tag = int(npz.stat().st_mtime) % 10 ** 7                # Studio remembers files by name
            blob = np.load(npz)
            for stale in [] if only else dst.glob(f"{name}-{f.stem}-*.mesh"):
                stale.unlink()
            row = json.loads(f.read_text())
            sheet = row.get("sheet")
            if sheet and sheet not in sheets:
                picture = f.parents[1] / f"textures/{sheet}_color.png"
                sheets[sheet] = f"Sheet-{sheet}-{int(picture.stat().st_mtime) % 10 ** 7}.png"
                for stale in [] if only else dst.glob(f"Sheet-{sheet}-*.png"):
                    stale.unlink()
                shutil.copyfile(picture, dst / sheets[sheet])
                if name == "GearPieces" and f.stem.startswith(TINTED):
                    rows += toned(sheet, picture, sheets[sheet], dst)
            if sheet and "Slide" in row["parts"]:
                painted(f.parents[1] / f"textures/{sheet}_color.png", f.stem, dst)
            for surface, p in row["parts"].items():
                file = f"{name}-{f.stem}-{surface}-{tag}.mesh"
                (dst / file).write_bytes(mesh_bytes(blob[surface]))
                rows.append({"name": NAMES.get(name, {}).get(f.stem, f.stem), "surface": "Orb" if (f.stem, surface) == ("FindCrystalBall", "Glow_cyan") else surface, "file": file, "centre": p["centre"], "size": p["size"], **({"tints": sheets[sheet]} if sheet and f.stem.startswith(TINTED) else {}), **({"sheet": sheets[sheet], "dull": surface != "Slide" and made.get(f.stem, {}).get("material") not in SHINY} if sheet and surface in ("Body", "Slide") else {})})
    if only:
        n = 1 + max([int(f.stem[4:]) for f in dst.glob("Some*.rbxmx")] or [0])
        (dst / f"Some{n}.rbxmx").write_text(f'<roblox version="4">{item("Some", text=BUILD.replace("__DATA__", json.dumps(data)))}</roblox>', encoding="utf-8")
        print({k: len(v) for k, v in data.items()})
        return print(f'return require(game:GetObjects("rbxasset://textures/{FOLDER}/Some{n}.rbxmx")[1])()')
    for f in (ROOT / "vfx/CapsuleLaunch/baked").glob("*.png"):
        shutil.copyfile(f, dst / f"FilmFx{f.name}")
    for name, art in {"City": "CityA", "Wood": "Wood", "WoodDark": "WoodDark", "Desk": "Desk", "Cork": "Cork"}.items():
        shutil.copyfile(ROOT / f"assets/.local/BossDesk/textures/{art}.png", dst / f"Film{name}.png")
    for where in (LOCAL / "Film/audio", LOCAL / "audio", ROOT / "assets/.local/Music"):
        sounds.stage(where, dst)
    for f in (ROOT / "vfx/SpaceSky/baked").glob("*.png"):           # six faces per sky, Ft has a second one for when the crew is parked
        shutil.copyfile(f, dst / f"{f.stem if f.stem.startswith('Planet') else 'Sky' + f.stem}.png")
    for f in [*(ROOT / "vfx/DesertSky/baked").glob("*.png"), *(ROOT / "vfx/EveningSky/baked").glob("*.png"), *(ROOT / "vfx/PolarSky/baked").glob("*.png"), *(ROOT / "vfx/MoonSky/baked").glob("*.png"), *(ROOT / "vfx/ShipSky/baked").glob("*.png"), *(ROOT / "vfx/LunarSky/baked").glob("*.png"), *(ROOT / "vfx/SeaSky/baked").glob("*.png")]:
        shutil.copyfile(f, dst / f"Sky{f.name}")
    for f in (ROOT / "vfx/DesertStorm/baked").glob("*.png"):
        shutil.copyfile(f, dst / f"Sand{f.name}")
    for f in (ROOT / "vfx/ShopSurfaces/baked").glob("*.png"):
        shutil.copyfile(f, dst / f"ShopSurface{f.name}")
    for f in (ROOT / "vfx/OfficeSurfaces/baked").glob("*.png"):
        shutil.copyfile(f, dst / f"OfficeSurface{f.name}")
    for f in [*(LOCAL / "Foam").glob("Fx*.png"), *(LOCAL / "Foam").glob("PlaceSurface*.png")]:   # scripts/materials: foam.py, gleam.py, cave.py, lava.py
        shutil.copyfile(f, dst / f.name)
    for f in (ROOT / "vfx/PlaceSurfaces/baked").glob("*.png"):
        shutil.copyfile(f, dst / f"PlaceSurface{f.name}")
    for where in ("CapsuleRun", "Tornado", "Volcano", "Fire", "CapsuleSteam", "Glow", "GearStamp", "GearOvertime", "GearWrap", "GearGlue", "GearPaper", "GearFan", "GearSwap", "GearBoss", "GearOpener", "GearSlide", "GearDoors", "GearLift", "GearNote", "GearEspresso", "GearUndo", "GearMagnet", "GearDrill", "GearHits", "GearDeadline", "GearPromotion", "GearClause", "GearNotice", "GearAway", "GearConflict", "GearStaff", "HugeWorm", "HugeCyclops", "HugeHouse", "HugeColossus", "HugePlant", "HugeHydra", "HugeJellyfish", "HugeCentipede", "HugeVolcano", "HugeWhale", "Meet"):   # each effect bakes its own pictures, they share one book
        for f in (ROOT / f"vfx/{where}/baked").glob("*.png"):
            shutil.copyfile(f, dst / f"Fx{f.name}")
    n = 1 + max([int(f.stem[4:]) for f in dst.glob("Room*.rbxmx")] or [0])
    for f in dst.glob("Room*.rbxmx"):
        f.unlink()
    (dst / f"Room{n}.rbxmx").write_text(f'<roblox version="4">{item("Room", text=BUILD.replace("__DATA__", json.dumps(data)))}</roblox>', encoding="utf-8")
    print({k: len(v) for k, v in data.items()})
    print(f'return require(game:GetObjects("rbxasset://textures/{FOLDER}/Room{n}.rbxmx")[1])()')


if __name__ == "__main__":
    main()

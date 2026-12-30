"""Fetches photo materials from Poly Haven into assets/.local/Materials. They are CC0, free to use without credit.

Usage: python fetch.py          (only what is missing)
The list below is everything the game uses. "for" says what it stands for, so both agents pick the same ones.
"""
import concurrent.futures
import json
import pathlib
import urllib.request

OUT = pathlib.Path(__file__).resolve().parents[2] / "assets/.local/Materials"
LIST = {
    # wood
    "oak_veneer_01": "light furniture wood", "wood_table_001": "warm furniture wood", "dark_wood": "dark furniture wood", "weathered_planks": "old boards outside",
    "brown_planks_03": "grey weathered boards", "wood_planks_dirt": "dirty boards", "distressed_painted_planks": "boards with old paint", "wood_peeling_paint_weathered": "peeling paint",
    "rough_wood": "raw timber", "plywood": "crates", "wood_floor_deck": "beach deck", "old_wood_floor": "old house floor", "herringbone_parquet": "manor floor", "bamboo_wall": "bamboo", "stained_pine": "pine beams",
    # bark, leaves, plants
    "bark_brown_02": "bark", "pine_bark": "pine bark", "palm_tree_bark": "palm trunk", "fever_tree_bark": "pale bark", "leaves_forest_ground": "leaves on the ground", "forest_leaves_03": "fallen leaves",
    "thatch_roof_angled": "thatch", "reed_roof_03": "straw", "withered_grass": "dry grass", "leafy_grass": "short grass", "sparse_grass": "thin grass", "moss_wood": "moss",
    # ground
    "aerial_beach_01": "rippled sand", "coast_sand_01": "beach sand", "damp_beach_sand": "wet sand", "sand_03": "desert sand", "red_sand": "red desert sand", "cracked_red_ground": "cracked desert ground",
    "mud_cracked_dry_03": "dry mud", "brown_mud_leaves_01": "forest mud", "forest_ground_04": "forest floor", "forrest_ground_01": "forest floor with needles", "farm_soil": "field", "farm_furrows": "ploughed field",
    "gravel_floor": "gravel", "dirt_floor": "packed dirt", "rocky_trail": "stony path", "snow_02": "snow", "volcanic_rock_tiles": "volcanic rock", "burned_ground_01": "burnt ground", "park_dirt": "worn earth", "brown_mud": "mud",
    # stone and brick
    "rock_face_03": "cliff", "seaside_rock": "rock at the sea", "mossy_rock": "mossy rock", "large_sandstone_blocks": "temple blocks", "sandstone_cracks": "sandstone", "castle_wall_slates": "castle wall", "medieval_blocks_02": "big old blocks",
    "castle_brick_07": "castle bricks", "cobblestone_floor_08": "castle yard", "mossy_brick": "old mossy brick", "red_brick": "red brick", "dark_brick_wall": "dark brick", "white_bricks": "white brick", "marble_01": "marble", "marble_tiles": "marble floor",
    "granite_tile": "granite", "slate_floor": "slate", "old_stone_wall": "field stone wall", "mossy_stone_wall": "graveyard wall",
    # built
    "concrete_floor_worn_001": "worn concrete", "concrete_wall_008": "concrete wall", "damaged_plaster": "damaged plaster", "white_plaster_02": "plaster", "beige_wall_001": "beige wall", "decrepit_wallpaper": "old wallpaper", "peeling_painted_wall": "peeling wall",
    "asphalt_02": "road", "pavement_02": "pavement", "interior_tiles": "wall tiles", "long_white_tiles": "white wall tiles", "large_grey_tiles": "grey floor tiles", "square_tiles_03": "small floor tiles", "terrazzo_tiles": "terrazzo", "linoleum_brown": "linoleum",
    "old_linoleum_flooring_01": "old linoleum", "ceiling_interior": "ceiling tiles", "clay_roof_tiles_02": "roof tiles", "roof_slates_02": "slate roof", "grey_roof_tiles": "grey roof tiles", "rubber_tiles": "gym floor",
    # metal
    "metal_plate": "bare metal", "metal_plate_02": "scratched metal", "blue_metal_plate": "painted metal", "rusty_painted_metal": "painted metal with rust", "rusty_metal_02": "rust", "rusty_metal_04": "heavy rust", "green_metal_rust": "old paint on metal",
    "corrugated_iron_02": "corrugated iron", "rusty_corrugated_iron": "rusty corrugated iron", "box_profile_metal_sheet": "metal cladding", "container_side": "container", "painted_metal_shutter": "shutter",
    # cloth, leather, paper
    "denim_fabric": "strong cloth", "rough_linen": "linen", "hessian_230": "sackcloth", "cotton_jersey": "fine cloth", "velour_velvet": "velvet", "wool_boucle": "wool", "faux_fur_geometric": "fur", "curly_teddy_natural": "shaggy fur", "dirty_carpet": "carpet",
    "polar_fleece": "fleece", "fabric_leather_01": "leather", "brown_leather": "brown leather", "leather_white": "smooth leather", "scuba_suede": "suede", "gingham_check": "picnic cloth",
}
MAPS = {"diff": "Diffuse", "nor_gl": "nor_gl", "rough": "Rough", "disp": "Displacement"}


def get(url):
    return urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": "asset-fetch"}), timeout=60).read()


def one(name):
    need = [m for m in MAPS if not (OUT / f"{name}_{m}.jpg").exists()]
    if need:
        try:
            files = json.loads(get(f"https://api.polyhaven.com/files/{name}"))
        except Exception as e:
            return f"{name}: {e}"
        for m in need:
            if MAPS[m] in files:
                (OUT / f"{name}_{m}.jpg").write_bytes(get(files[MAPS[m]]["1k"]["jpg"]["url"]))
    return None


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    with concurrent.futures.ThreadPoolExecutor(8) as pool:
        print("\n".join(x for x in pool.map(one, LIST) if x) or "all there")
    print(len(LIST), "materials,", len(list(OUT.glob("*.jpg"))), "pictures")

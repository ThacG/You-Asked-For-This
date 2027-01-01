"""Prepares a place for publishing. See docs/TESTER_RELEASE.md.

    python scripts/publish/release.py Run|Lobby|Tutorial      prints two lines to run in Studio, in Edit, one after the other: the swap, then the clean-up
"""
import json
import pathlib
import sys

from extras import folder
from upload import FOLDERS, ROOT, book, sha, staged
from studio_folder import textures

SKIN = {"Body": {"ColorMap": "Palette", "RoughnessMap": "PaletteRough", "MetalnessMap": "PaletteMetal"},
        **{slot: {"ColorMap": slot, "RoughnessMap": f"{slot}Rough", "NormalMap": f"{slot}Normal"} for slot in ("Wood", "WoodDark", "Cork", "Desk")}}


def main(kind):
    import book as numbers
    numbers.main()
    sys.path.insert(0, str(ROOT / "scripts/materials"))
    from grounds import GROUNDS
    from dress import item
    rows, files, lobby, photo = book(), {}, {}, {}
    for f, k, _ in staged():
        if k == "Image" and sha(f) in rows:
            where = f.parent.relative_to(textures(FOLDERS[0]).parent).as_posix()
            name = f.name if where == FOLDERS[0] else f"{where}/{f.name}"
            files[name] = rows[sha(f)]["id"]
            if where == FOLDERS[1]:
                lobby[f.stem.rsplit("_", 1)[0]] = name
            elif f.name.startswith("Ground"):
                photo[f.stem.rsplit("_", 1)[0]] = name
    files["__grounds"] = {n: {"base": b, "studs": s, **{p: photo[f"Ground{n}_{p}"] for p in ("diff", "nor", "rough")}} for n, (_, b, _, _, s) in GROUNDS.items()}
    files["__skin"] = {slot: {m: lobby[f] for m, f in maps.items()} for slot, maps in SKIN.items()}
    place = folder()  # optional modules, only on this computer. Without them the published place has none either
    files["__extras"] = {f.stem: f.read_text(encoding="utf-8") for f in sorted(place.glob("*.luau"))} if place else {}
    home = textures(FOLDERS[0])
    n = 1 + max([int("".join(c for c in f.stem if c.isdigit())) for f in home.glob("Release*.rbxmx")] or [0])
    for f in home.glob("Release*.rbxmx"):
        f.unlink()
    text = pathlib.Path(__file__).with_name("release.luau").read_text(encoding="utf-8").replace("__KIND__", kind).replace("__DATA__", json.dumps(files))
    (home / f"Release{n}.rbxmx").write_text(f'<roblox version="4">{item("Release", text=text)}</roblox>', encoding="utf-8")
    print(f'return require(game:GetObjects("rbxasset://textures/{FOLDERS[0]}/Release{n}.rbxmx")[1])()')


if __name__ == "__main__":
    main(sys.argv[1]) if sys.argv[1:] in (["Run"], ["Lobby"], ["Tutorial"]) else sys.exit(__doc__)

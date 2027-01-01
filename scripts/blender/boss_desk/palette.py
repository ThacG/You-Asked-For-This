"""Shared colours and surfaces for every Boss's Desk model.

Each swatch is a vertical ramp from shadow to light, so models get soft shading without a baked texture.
Usage: python palette.py <output folder>   (writes the colour, roughness and metalness maps, needs NumPy)
"""
COLS = 8
# name: colour, roughness, metalness
SWATCHES = {
    "charcoal": ("2A313B", .5, 0), "ink": ("12161D", .35, 0), "gunmetal": ("55616F", .4, .3), "steel": ("A9B1B8", .34, .25),
    "chrome": ("D3D8DC", .16, .45), "white": ("E6E3DB", .34, 0), "ceramic": ("F1ECE0", .32, 0), "cream": ("F0E4CB", .55, 0),
    "red": ("E03A30", .22, 0), "darkred": ("9E211F", .3, 0), "blue": ("2F7FF2", .24, 0), "navy": ("22346B", .45, 0),
    "teal": ("17A398", .3, 0), "green": ("22A05A", .22, 0), "darkgreen": ("14663D", .32, 0), "yellow": ("FFC933", .3, 0),
    "orange": ("F5772A", .3, 0), "pink": ("FF8DB9", .45, 0), "violet": ("6D4FD6", .35, 0), "lilac": ("AE98F0", .45, 0),
    "brass": ("E0A640", .22, .95), "copper": ("CF7A4A", .28, .95), "gold": ("F6BC3C", .3, .6), "rubber": ("1C1F25", .9, 0),
    "paper": ("E9E2CF", .9, 0), "noteY": ("FFE169", .85, 0), "noteP": ("FF93BC", .85, 0), "noteB": ("74D2F7", .85, 0),
    "noteG": ("A2E88F", .85, 0), "woodL": ("D09A60", .6, 0), "woodM": ("A66B3D", .55, 0), "woodD": ("6E442A", .5, 0),
    "bark": ("6A4732", .9, 0), "leafA": ("35884D", .75, 0), "leafB": ("58A852", .75, 0), "leafC": ("23714F", .8, 0),
    "moss": ("5C8A41", .95, 0), "stone": ("8B93A3", .85, 0), "stoneD": ("5C6474", .85, 0), "soil": ("45301F", .95, 0),
    "crust": ("DBA05A", .7, 0), "lettuce": ("93DB54", .6, 0), "tomato": ("F0523D", .35, 0), "cheese": ("FFCB4A", .45, 0),
    "screen": ("0E1C3D", .4, 0), "warmwall": ("FFD79A", .6, 0), "coffee": ("3B1E10", .06, 0), "crema": ("A8693A", .2, 0),
    "leather": ("2B2440", .4, 0), "leatherL": ("43376A", .4, 0), "wall": ("2A2342", .9, 0), "wallL": ("3A3160", .85, 0),
    "matt": ("262B45", .92, 0), "mattL": ("39406A", .85, 0), "glaze": ("1F4E79", .12, 0), "glazeL": ("3D86B8", .12, 0),
    "snow": ("F4F9FF", .6, 0), "brick": ("B5573E", .8, 0), "tan": ("C9A27A", .8, 0), "mint": ("65F5BE", .4, 0),
    "fur": ("7B7499", .75, 0), "furD": ("373248", .8, 0),
    "rot": ("93A874", .7, 0), "skin": ("E3A982", .6, 0),
}
NAMES = list(SWATCHES)         # the picture is full, and wider fields would shift the colours of every model that uses it
MARGIN = .08
# Colours only for models with baked surfaces. Until they are baked they borrow the field of the second one.
MORE = {"cactus": ("587334", "moss"), "berry": ("BF2A66", "pink"), "redrock": ("BF4B26", "brick"), "sandstone": ("DB9C61", "tan"), "bone": ("E9C09A", "cream"),
        "hull": ("D2C0AB", "cream"), "hullD": ("B3A08C", "tan"), "hullred": ("BE3224", "red"), "adobe": ("DB9A5C", "tan"), "royal": ("2A56C8", "blue"),
        "water": ("86B8EA", "glazeL"), "waterD": ("5C93D4", "glazeL"), "felt": ("8E8C92", "stone"),
        "trunk": ("8A5531", "woodM"), "trunkD": ("4E3322", "woodD"), "army": ("56632F", "moss"), "dune": ("DE9450", "crust"), "sandstoneD": ("B27745", "tan"), "straw": ("EDB05C", "crust"),
        "greyrock": ("978A80", "stone"), "greyrockD": ("6B6058", "stoneD"), "searock": ("C09A82", "tan"), "castle": ("E8BC7C", "crust"), "beach": ("EBC58C", "tan"), "frond": ("7BA32C", "moss"), "frondD": ("47782A", "leafC"),
        "kelp": ("8E8C24", "moss"), "kelpL": ("ADA935", "moss"), "driftw": ("C4AA8E", "tan"), "thatch": ("D9A45C", "crust"), "meadow": ("9BA13A", "moss"), "sedge": ("C9B347", "moss"), "coral": ("EE6A2E", "orange"), "coral2": ("E3A48C", "tan"), "marine": ("2E6FD0", "blue"),
        "lagoon": ("3E9C96", "teal"), "shell": ("F1D9C4", "cream"), "pine": ("4A7440", "leafC"), "pineL": ("8AA63A", "moss"), "mossy": ("A3A32C", "moss"), "autumn": ("C07A2E", "crust"), "mossrock": ("938A84", "stone"),
        "mossrockD": ("756E6C", "stoneD"), "oldwood": ("8A6A4C", "woodD"), "birch": ("EAE3D3", "ceramic"), "bus": ("E3A42C", "yellow"), "tarp": ("C6AC92", "tan"), "fern": ("8FB23A", "moss"), "streamw": ("5E9FA8", "glazeL"), "leafD": ("55803A", "leafC"), "tarpD": ("A08872", "tan"), "patch": ("9A4A48", "darkred"),
        "coon": ("93796A", "stone"), "coonD": ("4B352E", "furD"), "coonL": ("F0DEC6", "cream"), "coonP": ("D9AE97", "skin"), "enamel": ("E2D5B8", "cream"), "enamelG": ("2F6353", "darkgreen"), "mustard": ("B9812F", "crust"), "awning": ("8CC7A6", "mint"),
        "gust": ("94A8C8", "stone"), "gustD": ("6B80A4", "stoneD"), "gustL": ("C0CEE2", "steel"),
        "baby": ("EBA896", "skin"), "babyD": ("DB7F72", "skin"), "denim": ("747CA0", "stone"), "dummy": ("6E9AA8", "glazeL"), "hide": ("8D837D", "stone"), "hideD": ("6C625D", "stoneD"), "trollN": ("B8917A", "skin"), "hatblue": ("434A63", "navy"), "drawers": ("98583F", "brick"), "drawersD": ("7E4431", "brick"), "trollM": ("A3A01F", "moss"), "troll": ("9C8F5C", "moss"), "trollL": ("ACA473", "moss"),
        "trollD": ("66683A", "moss"), "crab": ("CF5234", "brick"), "crabL": ("E6B07C", "tan"), "crabD": ("A83C26", "brick"), "plum": ("7D5579", "fur"), "plumD": ("553A5E", "furD"), "blob": ("7C93C6", "stone"), "workwear": ("DE7630", "orange"),
        "turtle": ("A9B26E", "moss"), "turtleD": ("78864A", "moss")}
SWATCHES.update({n: (c, *SWATCHES[like][1:]) for n, (c, like) in MORE.items()})


def uv(name, shade):
    """Texture coordinate (v runs down) for a swatch at shade 0 to 1. A name may carry what it is made of, "red:cloth"."""
    name = name.split(":")[0]
    i = NAMES.index(MORE[name][1] if name in MORE else name)
    return (i % COLS + .5) / COLS, (i // COLS + 1 - MARGIN - max(0, min(1, shade)) * (1 - 2 * MARGIN)) / COLS


def paint(out):
    import pathlib
    import struct
    import zlib
    import numpy as np
    px = 64
    n = COLS * px
    col, rough, metal = np.zeros((n, n, 3)), np.zeros((n, n)), np.zeros((n, n))
    s = np.clip((1 - (np.arange(px) + .5) / px - MARGIN) / (1 - 2 * MARGIN), 0, 1)
    for i, (hexa, r, m) in enumerate(SWATCHES[n] for n in NAMES):
        base = np.array([int(hexa[k:k + 2], 16) for k in (0, 2, 4)], float)
        dark = base * .34 + np.array([34, 18, 62]) * .28          # shadows lean violet, lights lean warm
        light = np.minimum(255, base * 1.05 + np.array([8, 5, 0]))
        t = np.interp(s, [0, .72, 1], [0, 1, 1])[:, None]
        u = np.interp(s, [0, .72, 1], [0, 0, 1])[:, None]
        ramp = (dark * (1 - t) + base * t) * (1 - u) + light * u
        y, x = i // COLS * px, i % COLS * px
        col[y:y + px, x:x + px] = ramp[:, None]
        rough[y:y + px, x:x + px], metal[y:y + px, x:x + px] = r * 255, m * 255
    out = pathlib.Path(out)
    out.mkdir(parents=True, exist_ok=True)
    for name, a in (("Palette", col), ("PaletteRough", rough), ("PaletteMetal", metal)):
        a = np.clip(a, 0, 255).astype("uint8")
        rows = b"".join(b"\0" + row.tobytes() for row in a)
        chunks = ((b"IHDR", struct.pack(">IIBBBBB", n, n, 8, 2 if a.ndim == 3 else 0, 0, 0, 0)), (b"IDAT", zlib.compress(rows, 9)), (b"IEND", b""))
        (out / f"{name}.png").write_bytes(b"\x89PNG\r\n\x1a\n" + b"".join(struct.pack(">I", len(d)) + k + d + struct.pack(">I", zlib.crc32(k + d)) for k, d in chunks))


if __name__ == "__main__":
    import sys
    paint(sys.argv[1])
    print(len(NAMES), "swatches")

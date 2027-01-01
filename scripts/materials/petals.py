"""Colours only the hungry plant uses, and the fresh stone and the moss of the boulder, added to the shared table when it is built or baked. Nothing in the shared file changes.

The baked surface mixes a fifth of grey into every colour, so these are stronger by just as much and come out as written here."""
WANTED = {  # name: what it should look like, and the field of the plain palette it borrows
    "petal": ("9C42AE", "violet"), "petalL": ("B562C6", "lilac"), "lime": ("A3B23A", "lettuce"), "limeD": ("84982F", "moss"), "limeL": ("BCC64C", "lettuce"), "vein": ("D6CF62", "cheese"),
    "stalk": ("72893A", "moss"), "stalkD": ("566E2E", "leafC"), "gum": ("C43268", "pink"), "gumD": ("8E1F48", "pink"), "pollen": ("F2B02E", "yellow"), "pot": ("C0693C", "brick"),
    "chip": ("DAD5CD", "stone"), "bog": ("7F8E2B", "moss"), "bogL": ("9CA236", "moss")}


def add():
    import palette
    for name, (hexa, like) in WANTED.items():
        c = [int(hexa[i:i+2], 16) for i in (0, 2, 4)]
        mean = sum(c)/3
        strong = "".join(f"{round(max(0, min(255, (v-.2*mean)/.8))):02X}" for v in c)
        palette.MORE[name] = (strong, like)
        palette.SWATCHES[name] = (strong, *palette.SWATCHES[like][1:])

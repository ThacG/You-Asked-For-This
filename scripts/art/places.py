"""Photos of all places for the slips of a Quick shift: python scripts/art/places.py
Cuts the concept picture of every place to 256 x 160 and lays 24 on a sheet, assets/ui/RunPlaces1.png and so on, 4 in a row.
Writes src/run/shared/PlacePhotos.luau, which says who is where. Uploads nothing. Needs Pillow."""
import pathlib
import re

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parents[2]
W, H, ROW, EACH = 256, 160, 4, 24
OTHER = {"Supermarket": "Shop"}  # the picture has an older name
# Where to look in the picture: middle across and down, and how much of its width.
LOOK = {}

places = re.search(r"Floors\s*=\s*\{(.*?)\n\s*\}", (ROOT / "src/run/shared/Places.luau").read_text("utf8"), re.S).group(1)
names = sorted(set(re.findall(r"(\w+) = \d", re.sub(r"--.*", "", places))))
found = []
for name in names:
    file = ROOT / f"assets/previews/Concept_{OTHER.get(name, name)}_A.png"
    if not file.exists():
        print("no picture:", name)
        continue
    found.append((name, file))
for old in (ROOT / "assets/ui").glob("RunPlaces*.png"):
    old.unlink()
for s in range(0, len(found), EACH):
    part = found[s : s + EACH]
    sheet = Image.new("RGB", (W * ROW, H * -(-len(part) // ROW)))
    for i, (name, file) in enumerate(part):
        im = Image.open(file).convert("RGB")
        x, y, share = LOOK.get(name, (0.5, 0.5, 1))
        w = min(im.width * share, im.height * W / H)
        h = w * H / W
        left, top = min(max(im.width * x - w / 2, 0), im.width - w), min(max(im.height * y - h / 2, 0), im.height - h)
        sheet.paste(im.resize((W, H), Image.LANCZOS, (left, top, left + w, top + h)), (i % ROW * W, i // ROW * H))
    out = ROOT / f"assets/ui/RunPlaces{s // EACH + 1}.png"
    sheet.save(out, optimize=True)
    print(out.name, sheet.size, out.stat().st_size // 1024, "KB")
(ROOT / "src/run/shared/PlacePhotos.luau").write_text(
    "--!strict\n-- Which place is where on RunPlaces1.png and so on: 4 in a row, 256 x 160 each, 24 on a sheet.\n"
    "-- Written by scripts/art/places.py, do not edit.\nreturn {\n"
    + "".join("\t" + " ".join(f'"{n}",' for n, _ in found[i : i + 8]) + "\n" for i in range(0, len(found), 8))
    + "} :: { string }\n",
    "utf8", newline="\n")

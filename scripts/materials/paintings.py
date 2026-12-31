"""Cuts the painted sheet into the canvases that hang in the gilded frames of the museum.

    python scripts/materials/paintings.py

Every cell is cut twice: wide for PaintingLarge and tall for PaintingSmall. stage.py copies them from the Foam folder to Studio."""
import pathlib

import cv2

ROOT = pathlib.Path(__file__).resolve().parents[2]
SHEET = ROOT / "assets/previews/Concept_Paintings_A.png"
OUT = ROOT / "assets/.local/CapsuleRun/Foam"
NAMES = ("Lighthouse", "Lake", "Manager", "Landing", "Still", "Admiral")
MIDDLE = {"Lighthouse": .36, "Lake": .6, "Manager": .55, "Landing": .62, "Still": .5, "Admiral": .5}    # where the tall cut looks, from the left

if __name__ == "__main__":
    im = cv2.imread(str(SHEET))
    high, wide = im.shape[0]//2, im.shape[1]/3
    for i, name in enumerate(NAMES):
        x, y = round(i % 3*wide), i//3*high
        cell = im[y+5:y+high-5, x+5:x+round(wide)-5]
        h, w = cell.shape[:2]
        tall = round(h*3.74/4.74)
        at = min(max(0, round(w*MIDDLE[name]-tall/2)), w-tall)
        for kind, cut in (("Wide", cell), ("Tall", cell[:, at:at+tall])):
            cv2.imwrite(str(OUT / f"PlaceSurfacePainting{name}{kind}.png"), cv2.resize(cut, (512, 512), interpolation=cv2.INTER_CUBIC))
    print(len(NAMES)*2, "canvases")

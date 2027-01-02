"""The artwork of the screen during a run: clock, ticket, lunch box, badges and icons. Words, numbers and states are Roblox UI.

    python scripts/art/hud_parts.py      writes assets/ui/OfficeHud*.png and copies them into Studio's own folder for tests

After assets/previews/Concept_RunHUD_B.png and Concept_RunTags_A.png. The pieces were drawn with Sunburst 2.6 and the icons by Codex on
2 January 2027, as whole sheets in assets/.local/Drawn (raw_runhud.png, raw_runicons.png). Cells of the icons are in src/run/client/Sticker.luau."""
import pathlib
import shutil
import sys

import cv2
import numpy as np

sys.dont_write_bytecode = True
HERE = pathlib.Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent)]
from party_parts import bleed
from studio_folder import textures

ROOT = HERE.parents[1]
OUT, DRAWN = ROOT / "assets/ui", ROOT / "assets/.local/Drawn"
# name: a point inside the piece in the sheet of 1280 x 720, and how wide it becomes
PIECES = {
    "HudClock": ((380, 155), 490), "HudBox": ((640, 350), 1000), "HudHandle": ((216, 520), 318),
    "HudBar": ((680, 545), 510), "HudShoe": ((1130, 560), 233), "HudTag": ((280, 662), 228), "HudTicks": ((590, 650), 156), "HudStrap": ((950, 656), 340),
}
CELL, ACROSS, DOWN = 146, 7, 4  # of the icons: 1022 x 584


def keyed(sheet):
    """A sheet on flat green becomes clear around the pieces. One that is clear already stays as it is."""
    if sheet.shape[2] == 4 and (sheet[..., 3] < 20).mean() > .1:
        alpha = sheet[..., 3].astype("f4")
        sheet = sheet.copy()
        sheet[..., 3] = np.clip((alpha - 60) / 170 * 255, 0, 255)
        return sheet
    b, g, r = [sheet[..., i].astype("f4") for i in range(3)]
    green = np.clip((g - np.maximum(b, r)) / 150, 0, 1)
    clean = np.dstack([b, np.minimum(g, np.maximum(b, r) + 255 * (green < .25) * green), r, 255 * (1 - green)])
    return np.clip(clean, 0, 255).astype("u1")


def pieces():
    sheet = keyed(cv2.imread(str(DRAWN / "raw_runhud.png"), -1))
    near = cv2.dilate((sheet[..., 3] > 120).astype("u1"), np.ones((9, 9)))  # the shoe and its lines belong together
    _, marks, stats, _ = cv2.connectedComponentsWithStats(near)
    for name, ((x, y), wide) in PIECES.items():
        found = marks[y, x]
        assert found, name
        left, top, w, h, _ = stats[found]
        cut = sheet[top:top + h, left:left + w].copy()
        cut[marks[top:top + h, left:left + w] != found] = 0
        yield name, cv2.resize(bleed(cut), (wide, round(h * wide / w)), interpolation=cv2.INTER_AREA)


def ticket(w=300, h=56, k=3):
    """The ticket under the clock, drawn here so that its teeth stay round at this size. k: pixels for one of the screen's. 8 of border all around."""
    big, pad = k * 4, 8
    W, H = (w + pad * 2) * big, (h + pad * 2) * big
    yy, xx = np.mgrid[0:H, 0:W].astype("f4")
    x, y = (xx + .5) / big - pad, (yy + .5) / big - pad
    edge = np.minimum(np.minimum(x, w - x), np.minimum(y, h - y))  # how far inside
    for i in range(round(w / 12)):  # bites out of the lower edge and the sides
        edge = np.minimum(edge, np.hypot(x - (i + .5) * w / round(w / 12), y - h) - 3.1)
    for i in range(round(h / 12)):
        for side in (0, w):
            edge = np.minimum(edge, np.hypot(x - side, y - (i + .5) * h / round(h / 12)) - 3.1)
    far = cv2.distanceTransform((edge <= 0).astype("u1"), cv2.DIST_L2, 5) / big  # how far outside
    cream, navy = np.array((220, 243, 255), "f4"), np.array((43, 13, 10), "f4")
    shade = np.clip((y - h + 9) / 9, 0, 1)[..., None] * .06
    line = far > 0
    colour = np.where(line[..., None], navy, cream * (1 - shade))
    colour = np.where((far > 2.4)[..., None], np.array((240, 250, 255), "f4"), colour)
    image = np.dstack([colour, np.where(far < 5.4, 255, 0)]).astype("f4")
    image = cv2.resize(image, (W // 4, H // 4), interpolation=cv2.INTER_AREA)
    return bleed(image.round().astype("u1"))


def icons():
    """Every icon is found on its own and set into the middle of its cell, all as large as they can be."""
    raw = cv2.imread(str(DRAWN / "raw_runicons.png"), -1)
    sheet = keyed(raw)
    high, wide = sheet.shape[:2]
    ys, xs = np.where(sheet[high * 3 // DOWN:, wide * 3 // ACROSS:wide * 4 // ACROSS, 3] > 200)
    x, y = (xs.min() + xs.max()) // 2 + wide * 3 // ACROSS, (ys.min() + ys.max()) // 2 + high * 3 // DOWN  # the mint sign for "good" is green itself, so inside of it nothing is cleared
    inner = np.zeros((high, wide), "u1")
    cv2.circle(inner, (x, y), round((xs.max() - xs.min()) / 2 - wide / 200), 1, -1)
    sheet[inner > 0, :3], sheet[inner > 0, 3] = raw[inner > 0, :3], 255
    out = np.zeros((CELL * DOWN, CELL * ACROSS, 4), "u1")
    near = cv2.dilate((sheet[..., 3] > 120).astype("u1"), np.ones((3, 3)))
    _, marks, stats, middle = cv2.connectedComponentsWithStats(near)
    homes = np.zeros(len(stats), int) - 1
    for i in range(1, len(stats)):
        if stats[i][4] > 30:
            homes[i] = min(DOWN - 1, int(middle[i][1] / high * DOWN)) * ACROSS + min(ACROSS - 1, int(middle[i][0] / wide * ACROSS))
    for cell in range(ACROSS * DOWN):
        mine = np.isin(marks, np.where(homes == cell)[0]) & (sheet[..., 3] > 0)
        ys, xs = np.where(mine)
        if not len(ys):
            print("nothing in cell", cell + 1)
            continue
        cut = sheet[ys.min():ys.max() + 1, xs.min():xs.max() + 1].copy()
        cut[~mine[ys.min():ys.max() + 1, xs.min():xs.max() + 1]] = 0
        share = (CELL - 10) / max(cut.shape[:2])
        small = cv2.resize(bleed(cut), None, fx=share, fy=share, interpolation=cv2.INTER_AREA if share < 1 else cv2.INTER_CUBIC)
        h, w = small.shape[:2]
        y, x = cell // ACROSS * CELL + (CELL - h) // 2, cell % ACROSS * CELL + (CELL - w) // 2
        out[y:y + h, x:x + w] = small
    return bleed(out)


if __name__ == "__main__":
    made = dict(pieces()) | {"HudTicket": ticket()}
    if (DRAWN / "raw_runicons.png").exists():
        made["HudIcons"] = icons()
    for name, image in made.items():
        file = OUT / f"Office{name}.png"
        cv2.imwrite(str(file), image)
        shutil.copy(file, textures())
        print(name, image.shape[1], "x", image.shape[0])

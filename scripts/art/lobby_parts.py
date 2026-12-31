"""The pictures of the lobby screens: shop, passes, boards, settings, invitation and party panel. Words, buttons and states are Roblox UI.

    python scripts/art/lobby_parts.py          writes assets/ui/*.png and copies them into Studio's own folder for tests
    python scripts/art/lobby_parts.py passes   also writes the five round pass icons for the Creator page to assets/ui/passes

White pieces get their colour in Studio. Paper, cork and stripes are made here. Goods, passes and props were drawn with Sunburst 2.6 on
31 December 2026 after assets/previews/ui/Concept_*.png, as whole sheets in the art folder (parts/raw_goods, raw_passes, raw_props).
Icons, loose pieces, the box and the faces of the boss came on 1 January 2027 (raw_icons, raw_loose, raw_box, raw_boss).
Sizes and cells of the sheets are repeated in src/lobby/client/Icons.luau."""
import pathlib
import shutil
import sys

import cv2
import numpy as np

sys.dont_write_bytecode = True
HERE = pathlib.Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent)]
from party_parts import bleed
from photocraft import ART
from studio_folder import textures

OUT = HERE.parents[1] / "assets/ui"
CREAM = (203, 230, 244)     # blue, green, red
CREW = ("Paper", "Monster", "Claw", "Pencil", "Doll", "DollOpen")       # made by party_parts.py


def noise(w, h, size, seed):
    """Smooth random hills between -1 and 1, about size pixels wide."""
    small = np.random.default_rng(seed).normal(size=(max(2, h // size + 3), max(2, w // size + 3))).astype("f4")
    return np.clip(cv2.resize(small, (w, h), interpolation=cv2.INTER_CUBIC) / 2, -1, 1)


def fibre(w, h, seed, much=1.0):
    """Brightness of handmade paper, around 1: grain, soft clouds and a few loose hairs."""
    rng = np.random.default_rng(seed)
    grain = cv2.GaussianBlur(rng.normal(size=(h, w)).astype("f4"), (0, 0), .8)
    grain /= np.abs(grain).max()
    hairs = np.zeros((h, w), "f4")
    for _ in range(w * h // 1500):
        x, y, a, r = rng.uniform(0, w), rng.uniform(0, h), rng.uniform(0, np.pi), rng.uniform(4, 13)
        bend = np.array([[x + np.cos(a + t * rng.normal(0, .25)) * r * t, y + np.sin(a) * r * t] for t in np.linspace(-1, 1, 5)])
        cv2.polylines(hairs, [(bend * 8).astype("i4")], False, float(rng.choice([-1, 1])), 1, cv2.LINE_AA, 3)
    return 1 + much * (.045 * grain + .016 * noise(w, h, 60, seed + 1) + .02 * cv2.GaussianBlur(hairs, (0, 0), .6))


def inside(w, h, gap, rough, seed, cuts=0, sides="ltrb"):
    """How many pixels a point lies inside a rectangle whose edges are torn (rough) by that many pixels."""
    y, x = np.mgrid[0:h, 0:w].astype("f4")
    waves = [rough * (.65 * noise(w, h, 26, seed + i) + .35 * noise(w, h, 7, seed + 9 + i)) for i in range(4)]
    edges = {"l": x - gap, "t": y - gap, "r": w - 1 - gap - x, "b": h - 1 - gap - y}
    return np.minimum.reduce([edges[k] + (waves[i] if k in sides else 0) for i, k in enumerate("ltrb")])


def picture(colour, depth):
    """Colour and depth inside the shape make a picture with a soft edge."""
    alpha = np.clip(depth + .5, 0, 1)
    return np.dstack([np.clip(colour, 0, 255), alpha * 255]).round().astype("u1")


def paint(shade, colour=(255, 255, 255)):
    return shade[..., None] * np.array(colour, "f4")


def paper():
    """A cream sheet with a torn, paler edge. The lines are drawn in Roblox, so that they fit the rows."""
    w, h = 1024, 700
    depth = inside(w, h, 10, 9, 5, sides="tb")
    side = inside(w, h, 10, 2.5, 5)
    depth = np.minimum(depth, side)
    core = inside(w, h, 17, 13, 40, sides="tb")
    pale = np.clip((3 - core) / 3, 0, 1)[..., None]
    age = np.clip(1 - np.minimum(core, 90) / 90, 0, 1) ** 2 * .06
    body = paint(fibre(w, h, 3) - age, CREAM)
    return picture(body * (1 - pale) + paint(fibre(w, h, 4, .6), (238, 247, 252)) * pale, depth)


def scrap():
    w = h = 256
    return picture(paint(fibre(w, h, 11) * .985, (255, 255, 255)), inside(w, h, 5, 1.6, 21))


def tab():
    w, h = 400, 170
    y, x = np.mgrid[0:h, 0:w].astype("f4")
    depth = np.minimum(inside(w, h, 5, 1.4, 31, sides="trb"), (w - 5 - x + (y - 5) - 32) / 1.414)
    depth = np.minimum(depth, (w - 5 - x + (h - 5 - y) - 32) / 1.414)
    return picture(paint(fibre(w, h, 12) * .985), depth)


def strip():
    """A stroke of marker, a tape or a time strip: both ends are frayed."""
    w, h = 512, 96
    return picture(paint(fibre(w, h, 13) * .985), np.minimum(inside(w, h, 12, 11, 61, sides="lr"), inside(w, h, 6, 3.5, 71)))


def stamp():
    w = h = 256
    y, x = np.mgrid[0:h, 0:w].astype("f4")
    depth = inside(w, h, 14, 0, 1)
    for i in range(9):
        at = 14 + i * (w - 28) / 8
        for cx, cy in ((at, 13), (at, h - 14), (13, at), (w - 14, at)):
            depth = np.minimum(depth, np.hypot(x - cx, y - cy) - 8)
    return picture(paint(fibre(w, h, 14, .7)), depth)


def airmail():
    """Red and blue stripes that repeat from left to right."""
    w, h = 192, 32
    y, x = np.mgrid[0:h, 0:w].astype("f4")
    at = (x + y * .9) % w
    colour = np.tile(np.array([222, 238, 246], "f4"), (h, w, 1))
    for start, paint_ in ((0, (58, 62, 205)), (96, (176, 104, 48))):
        part = np.clip(np.minimum(at - start, start + 48 - at) + .5, 0, 1)[..., None]
        colour = colour * (1 - part) + np.array(paint_, "f4") * part
    shade = fibre(w, h, 15, .8)
    return np.dstack([np.clip(colour * shade[..., None], 0, 255), np.full((h, w), 255)]).round().astype("u1")


def cork():
    """A notice board: cork in a frame of wood."""
    w, h, rim = 1024, 640, 40
    rng = np.random.default_rng(8)
    crumbs = .5 * noise(w, h, 5, 81) + .35 * noise(w, h, 9, 82) + .15 * noise(w, h, 40, 83)
    body = np.array([108, 158, 206], "f4") * (1 + .16 * crumbs[..., None])
    for _ in range(1500):
        spot, r = rng.uniform((0, 0), (w, h)), rng.uniform(1, 3.4)
        tone = [(70, 104, 146), (134, 184, 226)][rng.integers(2)]
        cv2.ellipse(body, (spot * 8).astype("i4").tolist(), (int(r * 8), int(r * 5)), rng.uniform(0, 180), 0, 360, tone, -1, cv2.LINE_AA, 3)
    body = cv2.GaussianBlur(body, (0, 0), .55)
    y, x = np.mgrid[0:h, 0:w].astype("f4")
    edge = np.minimum.reduce([x, y, w - 1 - x, h - 1 - y])
    body *= (1 - .42 * np.clip(1 - (edge - rim) / 13, 0, 1) ** 2)[..., None]         # shadow that the frame throws
    lying = np.minimum(y, h - 1 - y) < np.minimum(x, w - 1 - x)
    grain = np.where(lying, cv2.resize(noise(24, h, 3, 84), (w, h)) + .5 * cv2.resize(noise(60, h, 2, 85), (w, h)),
                     cv2.resize(noise(w, 24, 3, 86), (w, h)) + .5 * cv2.resize(noise(w, 60, 2, 87), (w, h)))
    wood = np.array([62, 104, 162], "f4") * (1 + .17 * grain + .16 * np.clip(1 - edge / 5, 0, 1) - .2 * np.clip((edge - rim + 6) / 6, 0, 1))[..., None]
    joint = np.abs(np.minimum(y, h - 1 - y) - np.minimum(x, w - 1 - x)) < 1.2
    wood[joint] *= .62
    return picture(np.where((edge < rim)[..., None], wood, body), np.minimum(edge, 9 - np.hypot(np.maximum(9 - np.minimum(x, w - 1 - x), 0), np.maximum(9 - np.minimum(y, h - 1 - y), 0))) - 1)


def solid(sheet):
    """Takes away the faint glow that the drawing AI leaves around pieces."""
    alpha = sheet[..., 3].astype("f4")
    sheet = sheet.copy()
    sheet[..., 3] = np.clip((alpha - 40) / 175 * 255, 0, 255)
    return sheet


def fit(image, w, h):
    """Shrinks a clear picture without dark edges."""
    return cv2.resize(bleed(image), (w, h), interpolation=cv2.INTER_AREA)


def goods():
    return fit(solid(cv2.imread(str(ART / "parts/raw_goods.png"), -1)), 1020, 680)


def sheet_of(file, size=170):
    """Six icons in a row of 170 pixels each, or three faces of the boss in a row of 340. What a neighbour lets hang into a cell is wiped out."""
    sheet = fit(solid(cv2.imread(str(ART / f"parts/{file}.png"), -1)), 1020, 680)
    for y in range(0, 680, size):
        for x in range(0, 1020, size):
            cell = sheet[y:y + size, x:x + size]
            _, marks, stats, _ = cv2.connectedComponentsWithStats((cell[..., 3] > 8).astype("u1"))
            for i, (left, top, w, h, area) in enumerate(stats):
                edge = left == 0 or top == 0 or left + w == size or top + h == size
                if i and edge and area < 0.05 * size * size:
                    cell[marks == i] = 0
    return sheet


def box():
    """The open cardboard box of MY STUFF, cut to its edges."""
    image = solid(cv2.imread(str(ART / "parts/raw_box.png"), -1))
    ys, xs = np.where(image[..., 3] > 128)
    return fit(image[ys.min():ys.max() + 1, xs.min():xs.max() + 1], 1024, 640)


def badge(sheet, i):
    """One round pass icon, 512 wide. The circle is found by its white edge and cut out clean."""
    cell = sheet[i // 3 * 512:i // 3 * 512 + 512, i % 3 * 512:i % 3 * 512 + 512].copy()
    mask = (cell[..., 3] > 200).astype("u1")
    outline = max(cv2.findContours(mask, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)[0], key=cv2.contourArea)
    (x, y), r = cv2.minEnclosingCircle(outline)
    r = min(r, np.sqrt(cv2.contourArea(outline) / np.pi) + 2) - 2
    move = np.float32([[250 / r, 0, 256 - x * 250 / r], [0, 250 / r, 256 - y * 250 / r]])
    cell = cv2.warpAffine(cell, move, (512, 512), flags=cv2.INTER_CUBIC, borderMode=cv2.BORDER_REPLICATE)
    yy, xx = np.mgrid[0:512, 0:512]
    cell[..., 3] = np.clip(250.5 - np.hypot(xx - 256, yy - 256), 0, 1) * 255
    return cell


def passes():
    sheet = cv2.imread(str(ART / "parts/raw_passes.png"), -1)
    icons = [fit(badge(sheet, i), 340, 340) for i in range(6)]
    return np.vstack([np.hstack(icons[:3]), np.hstack(icons[3:])])


PROPS = ("Clip", "Paperclip", "Scissors", "Grip", "Reader", "Listener", "Peeker", "Photo", "Gold", "Silver", "Bronze", "Pin")


LOOSE = ("Peg", "RosetteRed", "RosetteBlue", "RosettePurple", "RosetteGold", "Ring", "Burst", "Fragile", "Padlock", "Magnifier", "Ink", "Arrow")


def props(file="raw_props", names=PROPS, size=384):
    """One file per piece, cut to its size, because their shapes differ too much for a sheet. Returns name and picture."""
    sheet = solid(cv2.imread(str(ART / f"parts/{file}.png"), -1))
    for i, name in enumerate(names):
        y, x = i // 4 * size, i % 4 * size
        cell = sheet[y:y + size, x:x + size].copy()
        _, marks, stats, _ = cv2.connectedComponentsWithStats((cell[..., 3] > 60).astype("u1"))
        big = [k for k in range(1, len(stats)) if stats[k, 4] > 300]               # crumbs of the neighbours go away
        left, top = (min(stats[k, a] for k in big) for a in (0, 1))
        right, low = (max(stats[k, a] + stats[k, a + 2] for k in big) for a in (0, 1))
        cell[~np.isin(marks, big) & (cell[..., 3] > 60)] = 0
        yield name, bleed(cell[max(0, top - 2):low + 2, max(0, left - 2):right + 2])


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    made = {"Paper": paper(), "Scrap": scrap(), "Tab": tab(), "Strip": strip(), "Stamp": stamp(), "Airmail": airmail(), "Cork": cork(),
            "Goods": goods(), "Passes": passes(), "Icons": sheet_of("raw_icons"), "Boss": sheet_of("raw_boss", 340), "Box": box()} | dict(props()) | dict(props("raw_loose", LOOSE, 256))
    for name in CREW:
        made["Crew" + name] = cv2.imread(str(ART / f"export/crew/Crew{name}.png"), -1)
    stage = textures()
    for name, image in made.items():
        path = OUT / f"Office{name}.png"
        cv2.imwrite(str(path), image)
        shutil.copy(path, stage)
        print(path.name, image.shape[1], "x", image.shape[0], path.stat().st_size // 1024, "KB")
    if "passes" in sys.argv:
        (OUT / "passes").mkdir(exist_ok=True)
        sheet = cv2.imread(str(ART / "parts/raw_passes.png"), -1)
        for i, name in enumerate(("CrewCoffee", "NightShift", "FirstAid", "PackedLunch", "GoldBadge")):
            cv2.imwrite(str(OUT / f"passes/{name}.png"), bleed(badge(sheet, i)))

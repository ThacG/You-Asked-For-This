"""Makes the loading screen pictures from 4K paintings: puts the red title panel on top and cuts them up, because Roblox shrinks big pictures.

    python scripts/art/loading.py                 cuts every painting in assets/.local/LoadingArt/4K and stages the pieces in Studio's folder
    python scripts/publish/upload.py plan         then uploads them, see there
    python scripts/art/loading.py numbers         writes the uploaded numbers to src/common/first/Loading/Art.luau

A painting is 3840 x 2160, has no writing in it and keeps its left third calm, because the panel covers it. Every picture becomes twelve tiles
of 960 x 720 and one small copy, which shows first. Screen.luau puts them together. Roblox gives back at most 1024 pixels a side, whatever was
uploaded: 1920 x 1080 came back as 1024 x 576 and a square of 2048 as 1024 (measured on 30 December 2026)."""
import pathlib
import re
import sys

import cv2
import numpy as np

ROOT = pathlib.Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT / "scripts"), str(ROOT / "scripts/publish")]
from studio_folder import textures  # noqa: E402

FOLDER, PAINTINGS, ART = "doubleg_loading", ROOT / "assets/.local/LoadingArt/4K", ROOT / "src/common/first/Loading/Art.luau"
ACROSS, DOWN = 4, 3                                               # the same numbers as in Screen.luau
WIDE, TALL, K = 3840, 2160, 3840 / 1672                           # the screen is designed at 1672 x 941
RED, DARK, NAVY = (36, 24, 230), (26, 14, 186), (32, 12, 18)     # blue, green, red
PANEL = [(-20, -20), (652, -20), (484, 706), (-20, 772)]
SPIKES = [[(40, -5), (62, -5), (92, 56)], [(-5, 60), (-5, 78), (8, 72)], [(604, -5), (622, -5), (530, 82)], [(622, 92), (617, 106), (566, 137)], [(196, 760), (219, 752), (231, 628)],
          [(272, 748), (286, 742), (283, 642)], [(424, 722), (437, 720), (400, 616)], [(464, 716), (474, 715), (450, 668)], [(-5, 770), (32, 760), (84, 632)], [(-5, 640), (-5, 652), (28, 616)]]


def panel(im):
    def shape(points, grow=0):
        mask = np.zeros((TALL, WIDE), "uint8")
        p = np.round(np.array(points) * K * 16).astype("int32")
        cv2.fillPoly(mask, [p], 255, cv2.LINE_AA, 4)
        return (cv2.dilate(mask, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (grow, grow))) if grow else mask)[..., None] / 255
    inside = shape(PANEL)
    edge = shape(PANEL, 45)
    shadow = cv2.GaussianBlur(edge.astype("f"), (0, 0), 26)[..., None] * .45
    yy, xx = np.mgrid[:TALL, :WIDE].astype("f")
    step = 26.0                                                   # dots in rows that are set off by half a step, smaller towards the middle
    row = np.round(yy / (step / 2))
    dx = (xx + (row % 2) * step / 2 + step / 2) % step - step / 2
    dy = yy - row * step / 2
    far = np.clip(np.hypot((xx - 300 * K) / (330 * K), (yy - 330 * K) / (420 * K)), 0, 1)
    dots = np.clip(2.2 + 4.6 * far - np.hypot(dx, dy) + .5, 0, 1)[..., None]
    paint = np.array(RED, "f") * (1 - dots * .75) + np.array(DARK, "f") * dots * .75
    ink = np.maximum.reduce([shape(s) for s in SPIKES])
    paint = paint * (1 - ink) + np.array(NAVY, "f") * ink
    out = im.astype("f") * (1 - shadow)
    out = out * (1 - edge) + np.array(NAVY, "f") * edge
    return np.clip(out * (1 - inside) + paint * inside + .5, 0, 255).astype("uint8")


def main():
    dst = textures(FOLDER)
    dst.mkdir(parents=True, exist_ok=True)
    for old in dst.glob("Load*.png"):
        old.unlink()
    for f in sorted(PAINTINGS.glob("*.png")):
        im = cv2.imread(str(f))
        if im.shape[:2] != (TALL, WIDE):
            sys.exit(f"{f.name} is {im.shape[1]} x {im.shape[0]}, not {WIDE} x {TALL}")
        im = panel(im)
        h, w = TALL // DOWN, WIDE // ACROSS
        for i in range(ACROSS * DOWN):
            y, x = i // ACROSS * h, i % ACROSS * w
            cv2.imwrite(str(dst / f"Load{f.stem}{i + 1}.png"), im[y:y + h, x:x + w], [cv2.IMWRITE_PNG_COMPRESSION, 9])
        cv2.imwrite(str(dst / f"Load{f.stem}Small.png"), cv2.resize(im, (1024, 576), interpolation=cv2.INTER_AREA))
        cv2.imwrite(str(ROOT / f"assets/previews/Concept_Loading_{f.stem}.jpg"), cv2.resize(im, (1920, 1080), interpolation=cv2.INTER_AREA), [1, 88])
        print(f.stem, "cut")


def numbers():
    from upload import book, sha
    rows, out = book(), []
    for f in sorted(textures(FOLDER).glob("Load*Small.png")):
        name = f.stem[4:-5]
        ids = [rows[sha(f.with_name(f"Load{name}{k}.png"))]["id"] for k in ("Small", *range(1, ACROSS * DOWN + 1))]
        tiles = ", ".join(f'"rbxassetid://{i}"' for i in ids[1:])
        out.append(f'\t\t{{ small = "rbxassetid://{ids[0]}", tiles = {{ {tiles} }} }}, -- {name}\n')
    text = ART.read_text(encoding="utf-8")
    text = re.sub(r"\tBackgrounds = \{\n.*?\n\t\}( :: [^\n]*)?,\n", lambda _: "\tBackgrounds = {\n" + "".join(out) + "\t} :: { { small: string, tiles: { string } } },\n", text, flags=re.S)
    ART.write_text(text, encoding="utf-8", newline="\n")
    print(len(out), "pictures entered")


if __name__ == "__main__":
    {(): main, ("numbers",): numbers}.get(tuple(sys.argv[1:]), lambda: sys.exit(__doc__))()

"""The pictures of the CREW UP! request (concept C). Everything else on that screen is Roblox UI.

    python scripts/art/party_parts.py        writes export/crew/*.png in the art folder and copies them into Studio's own folder for tests

White pieces get their colour in Studio. Paper, monster, claw and pencil were drawn for the concept, see party_concepts.py."""
import math
import pathlib
import shutil
import sys

import cv2
import numpy as np

sys.dont_write_bytecode = True
sys.path[:0] = [str(pathlib.Path(__file__).resolve().parents[1])]
from photocraft import ART, Canvas
from party_concepts import dots

OUT = ART / "export/crew"


def tab():
    c = Canvas(400, 170)
    c.shape("Tab", points=[(4, 6), (356, 9), (394, 42), (391, 132), (360, 163), (4, 166)], fill="#FFFFFF")
    return c


def doll(line=None):
    def draw():
        c = Canvas(176, 248)
        x = 88
        body = dots(x, 46, 1, 1, 1000, 38) + [[[x - 82, 122], [x - 76, 95], [x - 30, 90], [x + 30, 90], [x + 76, 95], [x + 82, 122], [x + 37, 132], [x + 52, 238], [x + 12, 238], [x, 182], [x - 12, 238], [x - 52, 238], [x - 37, 132]]]
        if line:
            c.shape("Not cut out", curves=body, line=(5, "#FFFFFF", {"dashes": [2.2, 1.6]}))
        else:
            c.shape("Paper person", curves=body, fill="#FFFFFF")
        return c
    return draw


def torn():
    c = Canvas(1024, 160)
    ragged = [(-10 + i * 24, 26 + 9 * math.sin(i * 2.3) + 6 * math.sin(i * 5.1)) for i in range(45)]
    c.shape("Torn strip", points=[(-10, 170)] + ragged + [(1040, 170)], fill="#FFFFFF")
    return c


def bleed(image):
    """Carries the colour of the edge into what is clear, or Roblox shows a pale line around it."""
    alpha = image[..., 3:] / 255.0
    colour, weight = image[..., :3] * alpha, alpha.copy()
    out, known = image[..., :3].astype("f8"), alpha[..., 0] > .5
    for size in (5, 17, 65):
        near = cv2.blur(colour, (size, size))
        much = cv2.blur(weight, (size, size))[..., None]
        todo = ~known & (much[..., 0] > 1e-3)
        out[todo] = (near / np.maximum(much, 1e-6))[todo]
        known |= todo
    return np.dstack([out.round().clip(0, 255).astype("u1"), image[..., 3]])


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    for name, draw in {"Tab": tab, "Doll": doll(), "DollOpen": doll(True), "Torn": torn}.items():
        canvas = draw()
        canvas.save(f"source/Crew{name}.pcraft")
        canvas.export(f"export/crew/Crew{name}.png")
        canvas.close()
    for name, wide in {"paper": 1024, "monster": 477, "claw": 467, "pencil": 283}.items():
        image = cv2.imread(str(ART / f"parts/{name}.png"), -1)
        h = round(image.shape[0] * wide / image.shape[1])
        cv2.imwrite(str(OUT / f"Crew{name.title()}.png"), bleed(cv2.resize(image, (wide, h), interpolation=cv2.INTER_AREA)))
    from studio_folder import textures
    to = pathlib.Path(textures("AskedParty"))
    to.mkdir(parents=True, exist_ok=True)
    for path in sorted(OUT.glob("*.png")):
        shutil.copy(path, to)
        print(path.name, cv2.imread(str(path), -1).shape)

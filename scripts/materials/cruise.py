"""The surfaces of the cruise ship, after Concept_Cruise_A.png: teal paper with compass roses over mahogany panels and a brass rail, a
polished parquet with an inlaid star, and a cream ceiling in panels with brass mouldings. All repeat without a seam.

python scripts/materials/cruise.py assets/.local/CapsuleRun/Foam [Wall|Floor|Ceiling]
"""
import sys

import cv2
import numpy as np

from hotel import SIZE, leaf, noise, panel, rgb, wood


def star(mask, x, y, r, points=8, thin=.2, long=(1, .6)):
    """A compass rose: every second ray is longer, each half of a ray is drawn by itself in the two masks."""
    for i in range(points):
        a = np.pi * 2 * i / points
        d, e = np.array([np.sin(a), -np.cos(a)]), np.array([np.cos(a), np.sin(a)])
        L = r * long[i % 2]
        for k, way in enumerate((-1, 1)):
            pts = np.stack([[x, y], [x, y] + d * L * .28 + e * way * r * thin * .8, [x, y] + d * L])
            for ox in (-SIZE, 0, SIZE):
                for oy in (-SIZE, 0, SIZE):
                    cv2.fillPoly(mask[k], [np.round((pts + (ox, oy)) * 16).astype(np.int32)], 255, cv2.LINE_AA, 4)


def ring(mask, x, y, r, t):
    for ox in (-SIZE, 0, SIZE):
        cv2.circle(mask, (int(x + ox), int(y)), int(r), 255, int(t), cv2.LINE_AA)


def wall():
    """17 studs: paper above, panels below, a brass rail at hand height and one under the ceiling."""
    low = int(SIZE * .6)
    bright, dark, line = (np.zeros((SIZE, SIZE), np.uint8) for _ in range(3))
    u = SIZE / 6
    for row in range(-1, 8):
        for col in range(6):
            x, y = (col + (row % 2) / 2 + .25) * u, 40 + row * u * .78
            if row % 2 == 0:
                star([bright, dark], x, y, u * .24)
                ring(line, x, y, u * .15, 5)
            else:                                     # an anchor between the roses
                h = u * .17
                for ox in (-SIZE, 0, SIZE):
                    X = x + ox
                    cv2.circle(bright, (int(X), int(y - h)), int(h * .2), 255, 6, cv2.LINE_AA)
                    cv2.line(bright, (int(X), int(y - h * .8)), (int(X), int(y + h * .95)), 255, 11, cv2.LINE_AA)
                    cv2.line(bright, (int(X - h * .42), int(y - h * .5)), (int(X + h * .42), int(y - h * .5)), 255, 9, cv2.LINE_AA)
                    cv2.ellipse(bright, (int(X), int(y + h * .2)), (int(h * .72), int(h * .76)), 0, 15, 165, 255, 10, cv2.LINE_AA)
                    for way in (-1, 1):
                        tip = np.array([[X + way * h * .92, y + h * .02], [X + way * h * .46, y + h * .34], [X + way * h * .84, y + h * .6]])
                        cv2.fillPoly(bright, [np.round(tip * 16).astype(np.int32)], 255, cv2.LINE_AA, 4)
    x = np.arange(SIZE)
    for k in range(-2, 14):                           # waving ropes that frame them
        y = (k * u * .78 + 40 + u * .39) + np.sin(x / u * 2 * np.pi + (k % 2) * np.pi) * u * .1
        cv2.polylines(line, [np.round(np.stack([x, y], 1) * 16).astype(np.int32)], False, 255, 6, cv2.LINE_AA, 4)
    worn = (.7 + .4 * noise(5, 103))[..., None]
    pic = rgb("245E63") * (.9 + .16 * noise(4, 101)[..., None]) * (.965 + .06 * noise(256, 102)[..., None])
    for mask, tone, k in ((dark, "3E7F7C", .8), (bright, "C2A25C", .62), (line, "4C8C86", .6)):
        m = mask[..., None] / 255 * worn * k
        pic = pic * (1 - m) + rgb(tone) * m
    pic[low - 130:low - 16] *= np.linspace(1, .78, 114)[:, None, None]
    pic[:110] *= np.linspace(.74, 1, 110)[:, None, None]
    pic[low:] = wood("7A3F28", 105)[low:]
    for i in range(3):
        x0, x1 = int(i * SIZE / 3) + 46, int((i + 1) * SIZE / 3) - 46
        panel(pic, x0, low + 78, x1, SIZE - 158, 18, .55)
        pic[low + 112:SIZE - 192, x0 + 34:x1 - 34] *= 1.16
        panel(pic, x0 + 34, low + 112, x1 - 34, SIZE - 192, 8, .45)
        cv2.rectangle(box := np.zeros((SIZE, SIZE), np.uint8), (x0 + 60, low + 138), (x1 - 60, SIZE - 218), 255, 7)
        m = box[..., None] / 255 * .85
        pic = pic * (1 - m) + rgb("C79A48") * m
    brass = rgb("C8963E") * (.92 + .14 * noise(40, 106)[..., None])
    for top, high in ((low - 18, 44), (0, 26)):
        t = np.linspace(0, 1, high)[:, None, None]
        pic[top:top + high] = brass[top:top + high] * (1.34 - .8 * np.abs(t - .25) * 1.5)
    pic[low + 26:low + 56] *= np.linspace(.55, 1, 30)[:, None, None]
    foot = wood("4A2618", 107)
    pic[SIZE - 110:] = foot[SIZE - 110:]
    pic[SIZE - 110:SIZE - 102] *= 1.5
    return pic


def floor():
    """18 studs: four squares of basket weave in polished wood, a dark frame around each, a star in every second one."""
    pic, half = np.zeros((SIZE, SIZE, 3), np.float32), SIZE // 2
    up, flat = [wood(t, 111 + i * 3) for i, t in enumerate(("93532F", "A5643A", "7F4528"))], [wood(t, 121 + i * 3, 1) for i, t in enumerate(("93532F", "A5643A", "7F4528"))]
    rng = np.random.default_rng(7)
    cell, board = SIZE // 16, SIZE // 64
    for j in range(16):
        for i in range(16):
            for k in range(4):
                source = (up if (i + j) % 2 else flat)[rng.integers(3)] * rng.uniform(.88, 1.1)
                y0, x0 = j * cell, i * cell
                s = np.s_[y0:y0 + cell, x0 + k * board:x0 + (k + 1) * board] if (i + j) % 2 else np.s_[y0 + k * board:y0 + (k + 1) * board, x0:x0 + cell]
                pic[s] = source[s]
                edge = np.s_[y0:y0 + cell, x0 + k * board:x0 + k * board + 3] if (i + j) % 2 else np.s_[y0 + k * board:y0 + k * board + 3, x0:x0 + cell]
                pic[edge] *= .55
    for a in range(2):
        for b in range(2):
            x0, y0 = b * half, a * half
            dark = wood("4E2617", 131 + a)
            for w0, w1, src in ((0, 44, dark), (58, 72, None)):
                band = np.zeros((SIZE, SIZE), np.uint8)
                cv2.rectangle(band, (x0 + w0, y0 + w0), (x0 + half - 1 - w0, y0 + half - 1 - w0), 255, -1)
                cv2.rectangle(band, (x0 + w1, y0 + w1), (x0 + half - 1 - w1, y0 + half - 1 - w1), 0, -1)
                m = band[..., None] / 255
                pic = pic * (1 - m) + (src if src is not None else np.ones((SIZE, SIZE, 1)) * rgb("C4924A")) * m
            if a == b:
                cx, cy, plate = x0 + half / 2, y0 + half / 2, np.zeros((SIZE, SIZE), np.uint8)
                cv2.circle(plate, (int(cx), int(cy)), 330, 255, -1, cv2.LINE_AA)
                m = plate[..., None] / 255
                pic = pic * (1 - m) + wood("5A2C1B", 141) * m
                bright, deep, line = (np.zeros((SIZE, SIZE), np.uint8) for _ in range(3))
                star([bright, deep], cx, cy, 300)
                ring(line, cx, cy, 322, 14)
                ring(line, cx, cy, 130, 7)
                for mask, tone in ((line, "C4924A"), (bright, "D9AE6A"), (deep, "96592F")):
                    m = mask[..., None] / 255 * .92
                    pic = pic * (1 - m) + rgb(tone) * (.9 + .18 * noise(60, 142)[..., None]) * m
    worn = np.clip((noise(3, 151) * .65 + noise(40, 152) * .35 - .48) * 2.2, 0, 1)[..., None]
    return pic * (1 - .2 * worn) + rgb("A98560").astype(np.float32) * .2 * worn


def ceiling():
    """20 studs: four cream panels between beams with a brass line, a rose of plaster in each."""
    half = SIZE // 2
    pic = rgb("D9CDB2") * (.88 + .16 * noise(7, 161)[..., None]) * (.97 + .05 * noise(220, 162)[..., None])
    for a in range(2):
        for b in range(2):
            x0, y0, x1, y1 = b * half + 84, a * half + 84, (b + 1) * half - 84, (a + 1) * half - 84
            panel(pic, x0, y0, x1, y1, 24, .22)
            pic[y0 + 24:y1 - 24, x0 + 24:x1 - 24] *= .93
            box = np.zeros((SIZE, SIZE), np.uint8)
            cv2.rectangle(box, (x0 + 60, y0 + 60), (x1 - 60, y1 - 60), 255, 12)
            m = box[..., None] / 255 * .9
            pic = pic * (1 - m) + rgb("BE9048") * m
            for i in range(50):
                k = 1 - .26 * (1 - i / 50) ** 2
                pic[y0 + 24 + i, x0 + 24 + i:x1 - 24 - i] *= k
                pic[y0 + 24 + i:y1 - 24 - i, x0 + 24 + i] *= k
            rose, line = np.zeros((SIZE, SIZE), np.uint8), np.zeros((SIZE, SIZE), np.uint8)
            cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
            for k in range(16):
                leaf(rose, cx, cy, k * np.pi / 8, 250 if k % 2 else 200, 66, 2)
            for r, t in ((275, 12), (70, 10)):
                ring(line, cx, cy, r, t)
            soft = cv2.GaussianBlur(rose, (0, 0), 7).astype(np.float32) / 255
            pic *= 1 + .5 * (np.roll(soft, (-5, -5), (0, 1)) - np.roll(soft, (5, 5), (0, 1)))[..., None]
            m = line[..., None] / 255 * .85
            pic = pic * (1 - m) + rgb("BE9048") * m
    for k in (0, half):                               # the seam of the beams, and a rivet where they cross
        pic[max(0, k - 3):k + 3] *= .7
        pic[:, max(0, k - 3):k + 3] *= .7
    damp = np.clip((noise(4, 171) * .6 + noise(18, 172) * .4 - .6) * 6, 0, 1)
    edge = np.clip(damp * (1 - damp) * 4, 0, 1)[..., None]
    return pic * (1 - .08 * damp[..., None]) * (1 - .1 * edge) + rgb("7A5C34") * .12 * edge


if __name__ == "__main__":
    for name, draw in {"Wall": wall, "Floor": floor, "Ceiling": ceiling}.items():
        if len(sys.argv) < 3 or name in sys.argv[2:]:
            pic = np.clip(draw(), 0, 255).astype("u1")
            cv2.imwrite(f"{sys.argv[1]}/PlaceSurfaceCruise{name}.png", cv2.resize(pic, (1024, 1024), interpolation=cv2.INTER_AREA))

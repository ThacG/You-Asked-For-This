"""The surfaces of the cruise ship, after Concept_Cruise_A.png: teal paper with compass roses over mahogany panels and a brass rail, a
polished parquet with an inlaid star, and a cream ceiling in panels with brass mouldings. Below decks it is riveted steel: painted plates
with rust in the seams, chequer plate to walk on, and beams with pipes overhead. All repeat without a seam.

python scripts/materials/cruise.py assets/.local/CapsuleRun/Foam [Wall|Floor|Ceiling|Hull|Plate|Beams]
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


def rivets(pic, points, r):
    """Round heads, lit from above, each with its little shadow."""
    top, low, all_ = (np.zeros((SIZE, SIZE), np.uint8) for _ in range(3))
    for x, y in points:
        for ox in (-SIZE, 0, SIZE):
            for oy in (-SIZE, 0, SIZE):
                X, Y = int(x + ox), int(y + oy)
                cv2.circle(low, (X + r // 4, Y + r // 2), int(r * 1.15), 255, -1, cv2.LINE_AA)
                cv2.circle(all_, (X, Y), r, 255, -1, cv2.LINE_AA)
                cv2.circle(top, (X - r // 4, Y - r // 3), int(r * .5), 255, -1, cv2.LINE_AA)
    pic *= 1 - .5 * (low[..., None] / 255) * (1 - all_[..., None] / 255)
    pic *= 1 + .1 * all_[..., None] / 255
    pic *= 1 + .28 * cv2.GaussianBlur(top, (0, 0), 3)[..., None] / 255


def rust(seed, much=.5):
    blot = noise(6, seed) * .5 + noise(22, seed + 1) * .3 + noise(90, seed + 2) * .2
    return np.clip((blot - (1 - much * .8)) * 7 + .5, 0, 1)


def hull():
    """17 studs: two rows of painted plates, cream above and sea green below a red line, rust where the water runs out of the seams."""
    split, half, third = int(SIZE * .56), SIZE // 2, SIZE // 3
    paint = .9 + .14 * noise(5, 201)[..., None]
    grain = .97 + .05 * noise(240, 202)[..., None]
    pic = np.ones((SIZE, SIZE, 1)) * rgb("CFC8B4") * paint * grain
    pic[split:] = (np.ones((SIZE, SIZE, 1)) * rgb("50685F") * paint * grain)[split:]
    seams = [(0, split, (0, half)), (split, SIZE, (third // 2, third // 2 + half))]
    near = np.zeros((SIZE, SIZE), np.uint8)           # how close a seam is, for the rust
    points = []
    for y0, y1, xs in seams:
        for x in xs:
            pic[y0:y1, x:x + 26] *= 1.07              # the plate that lies over the other
            pic[y0:y1, x + 26:x + 32] *= .5
            pic[y0:y1, x:x + 3] *= 1.15
            cv2.rectangle(near, (x - 8, y0), (x + 44, y1), 255, -1)
            points += [(x + 13, y) for y in range(y0 + 50, y1 - 20, 92)]
    for y in (0, split):
        pic[y:y + 44] *= 1.08
        pic[y:y + 4] *= 1.18
        pic[y + 44:y + 52] *= .48
        cv2.rectangle(near, (0, y), (SIZE, y + 70), 255, -1)
        points += [(x + 40, y + 22) for x in range(0, SIZE, 128)]
    pic[split - 44:split - 8] = (np.ones((SIZE, SIZE, 1)) * rgb("9C3F34") * paint * grain)[split - 44:split - 8]
    rivets(pic, points, 11)
    close = cv2.GaussianBlur(near, (0, 0), 26).astype(np.float32) / 255
    run = np.zeros((SIZE, SIZE), np.float32)          # streaks run down from the rivets
    rng = np.random.default_rng(11)
    for x, y in points:
        if rng.random() < .5:
            long, wide = int(rng.integers(70, 260)), int(rng.integers(4, 11))
            for i in range(long):
                row, k = (int(y) + 8 + i) % SIZE, (1 - i / long) ** 1.3 * .6
                a = int(x) - wide // 2 + int(2 * np.sin(i / 17 + x))
                cols = np.arange(a, a + wide) % SIZE
                run[row, cols] = np.maximum(run[row, cols], k)
    run = cv2.GaussianBlur(run, (0, 0), 2.2)
    m = np.clip(rust(210, .42) * close * 1.2 + run, 0, .9)[..., None]
    pic = pic * (1 - m) + rgb("8A4A28") * (.75 + .5 * noise(60, 215)[..., None]) * m
    foot = np.linspace(1, .62, 150)[:, None, None]
    pic[SIZE - 150:] *= foot
    return pic


def plate():
    """16 studs: chequer plate in four sheets, worn bright where people walk, rust along the seams."""
    half = SIZE // 2
    pic = np.ones((SIZE, SIZE, 1)) * rgb("5C6664") * (.86 + .2 * noise(5, 221)[..., None]) * (.97 + .06 * noise(250, 222)[..., None])
    bars, step = np.zeros((SIZE, SIZE), np.uint8), SIZE // 16
    for j in range(16):
        for i in range(16):
            x, y, way = (i + .5) * step, (j + .5) * step, 1 if (i + j) % 2 else -1
            d = np.array([.34, .34 * way]) * step
            n = np.array([-d[1], d[0]]) * .2
            pts = np.stack([np.array([x, y]) - d, np.array([x, y]) + n, np.array([x, y]) + d, np.array([x, y]) - n])
            cv2.fillPoly(bars, [np.round(pts * 16).astype(np.int32)], 255, cv2.LINE_AA, 4)
    soft = cv2.GaussianBlur(bars, (0, 0), 3).astype(np.float32) / 255
    pic *= 1 + .9 * (np.roll(soft, (-4, -3), (0, 1)) - np.roll(soft, (4, 3), (0, 1)))[..., None]
    pic *= 1 + .16 * soft[..., None]
    worn = np.clip((noise(4, 223) - .35) * 1.6, 0, 1)[..., None]
    pic *= 1 + .3 * worn * bars[..., None] / 255
    near, points = np.zeros((SIZE, SIZE), np.uint8), []
    for k in (0, half):
        flat = np.ones((SIZE, SIZE, 1)) * rgb("566160") * (.9 + .14 * noise(9, 224)[..., None])
        pic[k:k + 60], pic[:, k:k + 60] = flat[k:k + 60], flat[:, k:k + 60]
    for k in (0, half):
        pic[k + 28:k + 33] *= .42
        pic[:, k + 28:k + 33] *= .42
        cv2.rectangle(near, (0, k), (SIZE, k + 60), 255, -1)
        cv2.rectangle(near, (k, 0), (k + 60, SIZE), 255, -1)
        for i in range(8):
            at = k + 30 + (i + .5) * SIZE / 8
            points += [(at % SIZE, k + 14), (at % SIZE, k + 46), (k + 14, at % SIZE), (k + 46, at % SIZE)]
    rivets(pic, points, 9)
    close = cv2.GaussianBlur(near, (0, 0), 40).astype(np.float32) / 255
    m = np.clip(rust(230, .46) * (.25 + close), 0, .75)[..., None]
    return pic * (1 - m) + rgb("7C4528") * (.75 + .5 * noise(70, 235)[..., None]) * m


def beams():
    """20 studs: the deck above, seen from below. Steel plates between deep beams, with a fat pipe and two thin ones in every bay."""
    half = SIZE // 2
    pic = np.ones((SIZE, SIZE, 1)) * rgb("6F7A74") * (.84 + .18 * noise(5, 241)[..., None]) * (.97 + .05 * noise(230, 242)[..., None])
    points = []
    for k in (0, half):
        for i in range(90):                           # the shadow beside a beam
            s = 1 - .55 * (1 - i / 90) ** 1.6
            pic[:, (k + 120 + i) % SIZE] *= s
            pic[:, (k - 1 - i) % SIZE] *= s
        t = np.linspace(-1, 1, 120)
        pic[:, k:k + 120] = (np.ones((SIZE, SIZE, 1)) * rgb("A9A692") * (.9 + .14 * noise(8, 243)[..., None]))[:, k:k + 120] * (1.05 - .25 * np.abs(t) ** 6)[None, :, None]
        pic[:, k + 54:k + 66] *= .78
        points += [(k + x, y + 32) for x in (26, 94) for y in range(0, SIZE, 128)]
    def pipe(y, r, tone, seed):
        rows = (np.arange(y - r, y + r)) % SIZE
        t = np.linspace(-1, 1, 2 * r)
        shade = (.5 + .75 * np.sqrt(np.clip(1 - t ** 2, 0, 1)) - .18 * t)[:, None, None]
        over = (np.arange(y + r, y + r + int(r * 1.3))) % SIZE
        pic[over] *= np.linspace(.5, 1, len(over))[:, None, None]
        pic[rows] = (rgb(tone) * (.86 + .22 * noise(14, seed)[..., None]))[rows] * shade
        for x in range(200, SIZE, 512):               # a flange with its bolts
            pic[np.ix_((np.arange(y - int(r * 1.3), y + int(r * 1.3))) % SIZE, np.arange(x, x + 34))] = rgb(tone) * .82
            pic[np.ix_((np.arange(y - int(r * 1.3), y + int(r * 1.3))) % SIZE, np.arange(x, x + 6))] *= 1.35
            pic[np.ix_((np.arange(y - int(r * 1.3), y + int(r * 1.3))) % SIZE, np.arange(x + 28, x + 34))] *= .55
            points.append((x + 17, y))
    pipe(int(SIZE * .26), 62, "A8763C", 251)
    pipe(int(SIZE * .36), 24, "8C3A30", 252)
    pipe(int(SIZE * .76), 44, "7E8E86", 253)
    rivets(pic, points, 11)
    m = (rust(260, .34) * .55)[..., None]
    return pic * (1 - m) + rgb("7C4528") * (.75 + .5 * noise(60, 265)[..., None]) * m


if __name__ == "__main__":
    for name, draw in {"Wall": wall, "Floor": floor, "Ceiling": ceiling, "Hull": hull, "Plate": plate, "Beams": beams}.items():
        if len(sys.argv) < 3 or name in sys.argv[2:]:
            pic = np.clip(draw(), 0, 255).astype("u1")
            cv2.imwrite(f"{sys.argv[1]}/PlaceSurfaceCruise{name}.png", cv2.resize(pic, (1024, 1024), interpolation=cv2.INTER_AREA))

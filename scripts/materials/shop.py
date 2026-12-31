"""One wall for every department of the supermarket: steel above, a painted band with its goods, tiles or blocks below.
16 by 16 studs, repeats sideways without a seam.

python scripts/materials/shop.py assets/.local/CapsuleRun/Foam
"""
import sys

import cv2
import numpy as np

from hotel import SIZE, noise, rgb

U = SIZE / 16                                     # one stud
INK, CREAM = "2B2F3C", "F4E9CF"


class Board:
    """Paints flat shapes measured in studs, and again where they cross the edge."""

    def __init__(self, base):
        self.pic = np.ones((SIZE, SIZE, 3), np.float32) * rgb(base)

    def fill(self, points, tone):
        points = np.asarray(points, np.float32) * U
        for off in (-SIZE, 0, SIZE):
            cv2.fillPoly(self.pic, [np.round((points + (off, 0)) * 16).astype(np.int32)], rgb(tone).tolist(), cv2.LINE_AA, 4)

    def line(self, points, tone, wide):
        points = np.asarray(points, np.float32) * U
        for off in (-SIZE, 0, SIZE):
            cv2.polylines(self.pic, [np.round((points + (off, 0)) * 16).astype(np.int32)], False, rgb(tone).tolist(), max(1, int(wide * U)), cv2.LINE_AA, 4)

    def oval(self, x, y, a, b, tone, turn=0., start=0., end=360.):
        t = np.radians(np.linspace(start, end, 60))
        px, py = a * np.cos(t), b * np.sin(t)
        c, s = np.cos(turn), np.sin(turn)
        self.fill(np.stack([x + px * c - py * s, y + px * s + py * c], 1), tone)


def spin(points, x, y, turn, by=1.):
    c, s = np.cos(turn), np.sin(turn)
    return [(x + by * (a * c - b * s), y + by * (a * s + b * c)) for a, b in points]


def cereal(b):                                    # the shapes on the packets of the concept
    b.oval(2.2, 6.4, 1.3, 1.3, "D8432F")
    b.fill(spin([(-1.3, 1), (1.3, 1), (0, -1.3)], 5.6, 7, .2), "2F6FC4")
    b.fill(spin([(-1, -1), (1, -1), (1, 1), (-1, 1)], 8.7, 6.2, .35), "8A4BB5")
    b.oval(13, 7.1, 2.1, 1.7, CREAM, 0, 0, 180)
    for i, (x, y) in enumerate(((11.7, 6.7), (12.6, 6.3), (13.6, 6.35), (14.4, 6.75), (13.1, 5.7))):
        b.oval(x, y, .55, .5, "E2A33A" if i % 2 else "D08A2A")
    b.fill([(10.9, 6.95), (15.1, 6.95), (15.1, 7.25), (10.9, 7.25)], CREAM)


def fruit(b):
    for x, y, tone in ((2.4, 6.7, "D53A2E"), (10.4, 6.7, "E8922B")):        # apple, orange
        b.oval(x - .55, y, 1.15, 1.4, tone, .1), b.oval(x + .55, y, 1.15, 1.4, tone, -.1)
        b.line([(x, y - 1.2), (x + .2, y - 1.9)], "5A3A22", .2)
        b.oval(x + .8, y - 1.7, .7, .3, "2F7A3A", -.4)
    b.fill(spin([(-.75, -1.6), (.75, -1.6), (.35, .6), (0, 2), (-.35, .6)], 6.4, 6.9, .5), "EE7A24")      # carrot
    for turn in (-.35, 0, .35):
        b.oval(*spin([(np.sin(turn) * .9, -2.2)], 6.4, 6.9, .5)[0], .22, .75, "2F7A3A", .5 + turn)
    b.oval(14.2, 7.2, 1.25, 1.15, "E6C534"), b.oval(14.2, 5.9, .7, .9, "E6C534")                           # pear
    b.line([(14.2, 5.2), (14.4, 4.6)], "5A3A22", .2)


def cold(b):
    for x, y, r in ((3, 6.7, 1.9), (11, 6.7, 1.9)):                       # snowflakes
        for k in range(6):
            t = k * np.pi / 3
            end = np.array([x + r * np.cos(t), y + r * np.sin(t)])
            b.line([(x, y), end], "EAF7FF", .3)
            for way in (-.75, .75):
                at = np.array([x + r * .58 * np.cos(t), y + r * .58 * np.sin(t)])
                b.line([at, at + r * .36 * np.array([np.cos(t + way), np.sin(t + way)])], "EAF7FF", .24)
    for x, y, s in ((6.5, 7.5, .8), (7.7, 6.2, .65), (14.3, 7.4, .85), (15.4, 6, .6)):   # ice cubes
        b.fill(spin([(-1, -1), (1, -1), (1, 1), (-1, 1)], x, y, .2, s), "9ED9F5")
        b.fill(spin([(-.75, -.75), (.2, -.75), (-.75, .2)], x, y, .2, s), "EAF7FF")


def bread(b):
    for x, y in ((3.4, 6.8), (11.4, 6.8)):
        b.oval(x, y, 2.7, 1.55, "A85B1E", -.12)
        b.oval(x, y - .12, 2.5, 1.3, "F0B04A", -.12)
        for k in (-1.3, 0, 1.3):
            b.line([(x + k - .3, y + .65 - k * .1), (x + k + .4, y - .85 - k * .1)], "A85B1E", .28)
    b.oval(7.5, 6.8, 1.15, 1.1, "A85B1E"), b.oval(7.5, 6.7, 1, .92, "E59A3A")            # a ring
    b.oval(7.5, 6.75, .45, .4, "A85B1E"), b.oval(7.5, 6.8, .4, .34, "D9772E")
    b.fill([(14.5, 7.8), (16.1, 7.8), (15.85, 6.9), (14.75, 6.9)], "7FB6C9")                     # a small cake
    b.oval(15.3, 6.6, .95, .6, "F6D9C2"), b.oval(15.3, 6, .24, .24, "D53A2E")


def fish(b):
    for x, y, tone, way in ((3.2, 6.7, "3F8FB8", 1), (11.2, 6.7, "E0713A", -1)):
        b.oval(x, y, 2.1, 1.15, tone)
        b.fill([(x - way * 1.7, y), (x - way * 3, y - 1.1), (x - way * 2.6, y), (x - way * 3, y + 1.1)], tone)
        b.oval(x + way * 1.25, y - .3, .24, .24, CREAM), b.oval(x + way * 1.3, y - .3, .11, .11, INK)
        for k in (-.5, .2):
            b.line([(x + way * k, y - .6), (x + way * (k - .25), y), (x + way * k, y + .6)], CREAM, .13)
    for x in (7.3, 15.3):                                               # a sausage chain
        for k, y in enumerate((5.3, 6.7, 8.1)):
            b.oval(x + (.25 if k % 2 else -.1), y, .5, .72, "B23A34")


def crates(b):
    for x, y, s in ((3, 6.9, 1.7), (6.4, 7.4, 1.2), (11.6, 6.9, 1.7)):
        b.fill([(x - s, y - s), (x + s, y - s), (x + s, y + s), (x - s, y + s)], "3A3426")
        k = s * .82
        b.fill([(x - k, y - k), (x + k, y - k), (x + k, y + k), (x - k, y + k)], "D79A3C")
        b.line([(x - k, y - k), (x + k, y + k)], "3A3426", .2), b.line([(x + k, y - k), (x - k, y + k)], "3A3426", .2)
    for x in (14.6, 8.9):                                               # this way up
        b.fill([(x - .8, 6.5), (x, 5.3), (x + .8, 6.5), (x + .3, 6.5), (x + .3, 8.4), (x - .3, 8.4), (x - .3, 6.5)], "3A3426")


# band: behind the goods, stripe: the lines above and below, tile: two tones of the lower part, sheet: the steel above
WALLS = {
    "Front": ("F0C04A", "2FA487", ("DCE3DD", "2FA487"), "6E8A88", cereal),
    "Produce": ("A9CF7A", "2F7A3A", ("E2E6CC", "5E9A4C"), "6B8468", fruit),
    "Cold": ("2E6FB6", "CDEFFF", ("CFE5F0", "4A93C9"), "5F7F99", cold),
    "Bakery": ("D9772E", "FFE0A0", ("F0DEBB", "B5572A"), "8E6E58", bread),
    "Meat": ("F1D9CF", "B23A34", ("EFE6E0", "B9635C"), "8A6A6C", fish),
    "Store": ("B9AE98", "E3B02E", None, "77787A", crates),
    "Staff": ("C9CDBE", "6C8F8A", None, "7C8480", None),
}


def wall(name):
    band, stripe, tile, sheet, goods = WALLS[name]
    b = Board(band)
    if goods:
        goods(b)
    paint = b.pic
    yy, xx = np.mgrid[0:SIZE, 0:SIZE].astype(np.float32) / U
    pic = paint.copy()
    # Steel above, folded as before.
    fold = .5 + .5 * np.sin(xx * 2 * np.pi)
    steel = rgb(sheet) * (.66 + .3 * np.clip((fold - .3) / .4, 0, 1))[..., None]
    top = yy < 3.5
    pic[top] = steel[top]
    if tile:                                                            # glazed tiles, one row darker
        col, row = np.floor(xx * 1.0), np.floor((yy - 10) / 1.0)
        tone = np.random.default_rng(3).random((16, 16))[np.clip(row, 0, 15).astype(int), col.astype(int) % 16].astype(np.float32)
        low = np.where((row[..., None] == 0) | (row[..., None] >= 5), rgb(tile[1]), rgb(tile[0])) * (.9 + .13 * tone)[..., None]
        fx, fy = np.abs(xx % 1 - .5), np.abs((yy - 10) % 1 - .5)
        away = .5 - np.maximum(fx, fy)
        low *= (1 + .16 * np.clip(1 - np.abs(away - .1) / .04, 0, 1) * ((xx % 1 < .5) & ((yy - 10) % 1 < .5)))[..., None]
        low[away < .03] = rgb("8E8C84")
    elif name == "Store":                                               # painted blocks with a hazard edge
        row = np.floor((yy - 10) / 1.5)
        x2 = xx + row % 2 * 1.5
        low = rgb("8F8C84") * (.88 + .16 * noise(300, 4))[..., None]
        joint = (((yy - 10) % 1.5) < .08) | ((x2 % 4) < .08)
        low[joint] *= .7
        edge = (yy > 10) & (yy < 10.9)
        low[edge] = np.where((((xx + yy) % 2) < 1)[edge][:, None], rgb("E3B02E"), rgb("2F2E2C"))
    else:
        low = np.ones_like(pic) * rgb("7E9690")
    bottom = yy >= 10
    pic[bottom] = low[bottom]
    for a, z, tone in ((3.5, 4, stripe), (9.55, 10, stripe), (3.42, 3.5, INK), (4, 4.06, INK), (9.49, 9.55, INK), (9.96, 10, INK)):
        at = (yy >= a) & (yy < z)
        pic[at] = rgb(tone)
    # Years of trolleys and leaking pipes.
    middle = (yy > 3.5) & (yy < 10)
    chips = (noise(120, 5) * .6 + noise(300, 6) * .4 > .8) & middle
    pic[chips] = pic[chips] * .6 + rgb("9A9A96") * .4
    pic *= (.88 + .2 * noise(5, 7) + .05 * noise(420, 8))[..., None]
    run = np.clip(noise(40, 9)[:1].repeat(SIZE, 0) * 1.6 - .95, 0, 1) * np.clip((yy - 3.6) / 1.2, 0, 1) * np.clip(1 - (yy - 4) / (3 + 6 * noise(12, 10)[:1]), 0, 1)
    pic *= (1 - .4 * run)[..., None]
    pic *= (1 - .45 * np.clip((yy - 14.2) / 1.8, 0, 1) ** 1.5 * (.4 + .6 * noise(20, 11)))[..., None]
    return pic


if __name__ == "__main__":
    look = []
    for name in WALLS:
        out = cv2.resize(np.clip(wall(name), 0, 255).astype(np.uint8), (SIZE // 2, SIZE // 2), interpolation=cv2.INTER_AREA)
        cv2.imwrite(f"{sys.argv[1]}/PlaceSurfaceShop{name}.png", out)
        look.append(cv2.resize(out, (480, 480), interpolation=cv2.INTER_AREA))
    look.append(np.zeros_like(look[0]))
    if len(sys.argv) > 2:
        cv2.imwrite(sys.argv[2], np.vstack([np.hstack(look[:4]), np.hstack(look[4:8])]))

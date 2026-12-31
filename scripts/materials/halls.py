"""Three surfaces drawn after the review of 31 December: the pale stone of the museum, the carpet of the hotel and the chocolate of Candyland.

python scripts/materials/halls.py assets/.local/CapsuleRun/Foam
"""
import sys

import cv2
import numpy as np

from hotel import SIZE, noise, panel, rgb
from lava import noise as waves, warp

SMALL = 512


def stone(tone, seed, soft=.1):
    """Marble: soft clouds and a few thin veins."""
    cloud = .92 + soft * 1.6 * noise(5, seed) + soft * .5 * noise(40, seed + 1)
    vein = np.abs(noise(6, seed + 2) - .5)
    vein = np.clip(1 - vein / .012, 0, 1) * np.clip(noise(4, seed + 3) * 2.4 - 1.1, 0, 1)
    pic = rgb(tone) * cloud[..., None]
    return pic * (1 - .32 * vein[..., None])


def museum():
    """Blocks of pale stone with a blind arch in the middle of every tile, over a marble base with a brass line. The tile is 17 studs."""
    pic = stone("CFC4B4", 31)
    low, rows = int(SIZE * .7), 6                     # the base is as high as the walnut of the hotel
    tall = low / rows
    rng = np.random.default_rng(5)
    for row in range(rows):
        y0, y1 = int(row * tall), int((row + 1) * tall)
        for i in range(4):
            x0 = int((i + (row % 2) / 2) * SIZE / 4)
            tint = 1 + (rng.random() - .5) * .09
            for off in (0, -SIZE):
                a, b = max(0, x0 + off), min(SIZE, x0 + off + SIZE // 4)
                if b > a:
                    pic[y0:y1, a:b] *= tint
                    for k in range(9):                # a chamfer: dark joint, light upper edge
                        t = 1 - k / 9
                        pic[y0 + k, a:b] *= 1 + .16 * t if k > 2 else .62
                        pic[y1 - 1 - k, a:b] *= 1 - .26 * t
                        if a + k < b and x0 + off >= 0:
                            pic[y0:y1, a + k] *= 1 + .1 * t if k > 2 else .66
                        if b - 1 - k >= a:
                            pic[y0:y1, b - 1 - k] *= 1 - .22 * t
    # The arch: a recess with a rim of its own stones
    middle, spring, wide = SIZE // 2, int(SIZE * .36), int(SIZE * .3)
    foot = low - 20
    y, x = np.mgrid[0:SIZE, 0:SIZE].astype(np.float32)
    up = np.hypot(x - middle, np.minimum(y - spring, 0))
    away = np.where(y < spring, up, np.abs(x - middle))
    inside = (away < wide - 90) & (y < foot)
    rim = (away >= wide - 90) & (away < wide) & (y < foot)
    pic[inside] = (rgb("8E3038") * (.86 + .1 * noise(5, 61) + .1 * noise(200, 8))[..., None])[inside]      # burgundy cloth in the recess
    weave = .93 + .14 * ((np.sin(x * 2 * np.pi / 64) * np.sin(y * 2 * np.pi / 64)) > .35)
    pic[inside] *= weave[inside][:, None]
    depth = np.clip((wide - 90 - away) / 90, 0, 1)
    side = np.where(x < middle, .52, .74)[..., None]                                       # the light comes from the left and above
    pic[inside] *= (side + (1 - side) * depth[..., None])[inside]
    shade = np.clip((foot - y) / 60, 0, 1)
    pic[inside] *= (.75 + .25 * shade)[inside][:, None]
    pic[rim] = (stone("E0D7C8", 71))[rim]
    round_ = np.clip((away - (wide - 90)) / 90, 0, 1)
    pic[rim] *= (.8 + .34 * np.sin(np.pi * round_))[rim][:, None]
    turn = np.degrees(np.arctan2(spring - y, x - middle))
    joint = np.where(y < spring, np.abs((turn % 15) - 7.5) > 7.2, (y - spring) % 150 < 6)
    pic[rim & joint] *= .7
    for r, k in ((wide, .7), (wide - 90, .55)):
        pic[(np.abs(away - r) < 5) & (y < foot)] *= k
    key = (np.abs(x - middle) < 46 + (spring - wide - y) * .12) & (y > spring - wide - 34) & (y < spring - wide + 118)
    pic[key] = (stone("F0E8D8", 81))[key]
    pic[(np.abs(np.abs(x - middle) - 46) < 5) & (y > spring - wide - 34) & (y < spring - wide + 118)] *= .6
    # The base
    pic[low:] = stone("E6DECF", 41, .12)[low:]
    brass = rgb("C2934A")
    for top, high, tone in ((low - 20, 40, brass), (SIZE - 70, 70, rgb("6B6257"))):
        t = np.linspace(0, 1, high)[:, None, None]
        pic[top:top + high] = tone * (1.25 - .65 * t)
    for i in range(4):
        x = int((i + .5) * SIZE / 4)
        panel(pic, x - 200, low + 76, x + 200, SIZE - 126, 16, .25)
        pic[low + 100:SIZE - 150, x - 176:x + 176] *= rgb("A9B0A6") / rgb("D8D2C6")          # greenish slabs
    return cv2.resize(np.clip(pic, 0, 255), (SIZE // 2, SIZE // 2), interpolation=cv2.INTER_AREA).astype("u1")


def flower(pic, x, y, r, tones, turn=0.):
    for ring, (size, count) in enumerate(((1., 8), (.62, 8), (.3, 1))):
        for i in range(count):
            a = turn + i * 2 * np.pi / count + ring * .39
            at = (int(x + np.cos(a) * r * size * .55 * (count > 1)), int(y + np.sin(a) * r * size * .55 * (count > 1)))
            cv2.circle(pic, at, max(2, int(r * size * .42)), tones[ring], -1, cv2.LINE_AA)


def rug():
    """The runner of the hotel, as wide as the picture. It repeats along its length."""
    pic = np.zeros((1024, 1024, 3), np.float32) + rgb("7E1F2A")
    navy, gold, cream, rose = (tuple(float(c) for c in rgb(t)) for t in ("2A2440", "C49A4C", "E2CFA2", "B8505A"))
    for k, (a, b, tone) in enumerate(((0, 26, gold), (26, 150, navy), (150, 166, gold), (166, 182, cream), (182, 200, navy))):
        for x0, x1 in ((a, b), (1024 - b, 1024 - a)):
            pic[:, x0:x1] = tone
    for i in range(-1, 9):                            # blossoms in the border
        for x in (88, 1024 - 88):
            flower(pic, x, i * 128 + 64, 44, (rose, cream, gold), i)
            cv2.circle(pic, (x, i * 128 + 128), 10, gold, -1, cv2.LINE_AA)
    for cy in (0, 512, 1024):                         # large medallions, and small ones between them
        for r, tone in ((250, gold), (238, navy), (190, gold), (180, rgb("93303A")), (110, gold), (102, navy)):
            corners = [(512 + r * np.cos(a) * (1 if i % 2 == 0 else .8), cy + r * np.sin(a) * (1 if i % 2 == 0 else .8)) for i, a in enumerate(np.arange(16) * np.pi / 8)]
            cv2.fillPoly(pic, [np.round(np.array(corners) * 16).astype(np.int32)], tuple(float(c) for c in tone), cv2.LINE_AA, 4)
        flower(pic, 512, cy, 90, (rose, cream, gold))
        for i in range(8):
            a = i * np.pi / 4 + .39
            flower(pic, 512 + np.cos(a) * 212, cy + np.sin(a) * 212, 24, (cream, rose, gold))
    for cy in (256, 768):
        for x in (280, 744):
            flower(pic, x, cy, 56, (gold, rose, cream), .4)
        cv2.ellipse(pic, (512, cy), (60, 60), 45, 0, 360, gold, 5, cv2.LINE_AA)
        flower(pic, 512, cy, 38, (cream, rose, gold))
    y, x = np.mgrid[0:1024, 0:1024]
    pic *= (.93 + .1 * ((x // 3 + y // 3) % 2) * (.5 + .5 * ((y // 3) % 2)))[..., None]                       # the knots
    pic *= (.8 + .34 * cv2.resize(noise(4, 17), (1024, 1024)))[..., None]                                     # worn where people walk
    return np.clip(pic * .92, 0, 255).astype("u1")


def chocolate():
    """Thick chocolate in slow swirls, dark in the folds and gold where the evening catches it. It tiles both ways."""
    rng = np.random.default_rng(11)
    a, b = waves(rng, 3, 1.6) * 70, waves(rng, 3, 1.6) * 70
    base = warp(waves(rng, 3, 1.4), a, b)
    folds = np.sin(base * 4.2 + warp(waves(rng, 4, 1.2), b, a) * 1.1)
    ridge = np.clip(folds, 0, 1) ** 3
    fine = np.clip(np.sin(base * 9 + 1.1), 0, 1) ** 8
    dark, mid, light, gold = (rgb(t) for t in ("4A2413", "643219", "8A4C2A", "D99A66"))
    k = (folds * .5 + .5)[..., None]
    pic = dark * (1 - k) + mid * k
    pic = pic * (1 - .55 * ridge[..., None]) + light * .55 * ridge[..., None]
    shine = (np.clip(folds, 0, 1) ** 22 * np.clip(waves(rng, 4, 1.2) * .6, 0, 1))[..., None]
    pic = pic * (1 - .6 * shine) + gold * .6 * shine + light * .08 * fine[..., None]
    return np.clip(pic, 0, 255).astype("u1")


if __name__ == "__main__":
    for name, draw in {"MuseumStone": museum, "HotelRug": rug, "Chocolate": chocolate}.items():
        if len(sys.argv) < 3 or name in sys.argv[2:]:
            cv2.imwrite(f"{sys.argv[1]}/PlaceSurface{name}.png", draw())

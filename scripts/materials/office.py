"""Wallpaper, carpet tiles and ceiling of the back office. All three repeat without a seam.

python scripts/materials/office.py assets/.local/CapsuleRun/Foam
"""
import sys

import cv2
import numpy as np

from hotel import SIZE, leaf, noise, rgb  # noqa: F401

RNG = np.random.default_rng(8)


def clip(mask, x, y, turn, u):
    """A paper clip: one wire that goes round twice."""
    def arc(cx, cy, r, a, b):
        t = np.linspace(a, b, 14)
        return np.stack([cx + r * np.cos(t), cy + r * np.sin(t)], 1)
    p = np.pi
    wire = np.concatenate([[[-.5, .55]], arc(0, -.9, .5, p, 2 * p), arc(.02, 1.0, .48, 0, p)[:0], [[.5, .9]], arc(.05, .95, .45, 0, p), [[-.4, -.45]], arc(-.08, -.5, .32, p, 2 * p), [[.24, .5]]])
    c, s = np.cos(turn), np.sin(turn)
    wire = np.stack([x + u * (wire[:, 0] * c - wire[:, 1] * s), y + u * (wire[:, 0] * s + wire[:, 1] * c)], 1)
    for ox in (-SIZE, 0, SIZE):
        for oy in (-SIZE, 0, SIZE):
            cv2.polylines(mask, [np.round((wire + (ox, oy)) * 16).astype(np.int32)], False, 255, int(u * .2), cv2.LINE_AA, 4)


def wall():
    """12 studs: three strips of paper with stripes and clips, damp from above and scuffed below."""
    x = np.arange(SIZE)
    strip = SIZE / 3
    pic = rgb("CFC67A") * (.93 + .13 * noise(5, 1)[..., None]) * (.96 + .07 * noise(300, 2)[..., None])
    band = (np.sin(x / strip * 6 * 2 * np.pi) > .55).astype(np.float32)
    pic *= 1 - .055 * cv2.GaussianBlur(band[None, :, None].repeat(SIZE, 0), (5, 1), 0).reshape(SIZE, SIZE, 1)
    ink = np.zeros((SIZE, SIZE), np.uint8)
    for row in range(8):
        for column in range(8):
            clip(ink, (column + .5 + .25 * (row % 2 * 2 - 1)) * SIZE / 8, (row + .5) * SIZE / 8, .55 if (row + column) % 2 else -.55, 44)
    worn = np.clip(.45 + 1.1 * noise(6, 3), 0, 1)
    ink = ink.astype(np.float32) / 255 * worn
    lift = np.roll(ink, 5, (0, 1)) - np.roll(ink, -5, (0, 1))          # printed thickly enough to catch the light
    pic = pic * (1 - .17 * ink[..., None]) * (1 - .1 * lift[..., None])
    for i in range(3):                                                  # seams between the strips
        at = int(i * strip)
        for k, v in ((-3, .9), (-2, .8), (-1, .68), (0, .62), (1, .8), (2, 1.08), (3, 1.05)):
            pic[:, (at + k) % SIZE] *= v
    down = np.linspace(0, 1, SIZE)[:, None]
    run = np.clip(noise(26, 7)[:1].repeat(SIZE, 0) * 1.5 - .75, 0, 1)   # water that came through the ceiling
    damp = run * np.clip(1 - down * (1.3 + 1.6 * noise(9, 8)[:1]), 0, 1)
    pic = pic * (1 - .5 * damp[..., None]) + rgb("8A7236") * .5 * damp[..., None] * .9
    scuff = np.clip((down - .8) / .2, 0, 1) ** 1.6 * (.35 + .65 * noise(14, 9))
    pic = pic * (1 - .38 * scuff[..., None])
    return pic * (1 - .12 * np.clip(1 - down / .06, 0, 1)[..., None])


def carpet():
    """20 studs: four by four tiles of loop pile, laid crosswise, with flecks, wear and old stains."""
    cell = SIZE // 4
    pic = np.zeros((SIZE, SIZE, 3), np.float32)
    yy, xx = np.mgrid[0:SIZE, 0:SIZE]
    fine, broad = noise(520, 1), noise(170, 2)
    for a in range(4):
        for b in range(4):
            box = np.s_[a * cell:(a + 1) * cell, b * cell:(b + 1) * cell]
            line = (yy if (a + b) % 2 else xx)[box]
            loops = .5 + .5 * np.sin(line * 2 * np.pi / 13 + 1.6 * broad[box])
            tone = .93 + .1 * RNG.random()
            pic[box] = rgb("8C8152") * tone * (.68 + .26 * loops + .26 * fine[box])[..., None]
            edge = np.minimum.reduce([yy[box] - a * cell, xx[box] - b * cell, (a + 1) * cell - 1 - yy[box], (b + 1) * cell - 1 - xx[box]])
            pic[box] *= (1 - .42 * np.exp(-(edge / 4.) ** 2))[..., None]
    for tone, seed in (("C7B878", 4), ("5C5636", 5), ("A98A48", 6)):     # single coloured threads
        dots = noise(400, seed) > .93
        pic[dots] = pic[dots] * .45 + rgb(tone) * .55
    worn, stain = noise(4, 11), .5 * noise(6, 12) + .28 * noise(17, 13) + .22 * noise(48, 14)
    pic *= (.88 + .24 * worn)[..., None]
    wet = np.clip((stain - .62) / .2, 0, 1)
    return pic * (1 - .28 * wet)[..., None]


def ceiling():
    """16 studs: four by four mineral fibre tiles in a pressed steel grid, two of them stained."""
    cell = SIZE // 4
    pic = rgb("CFC9A4") * (.95 + .07 * noise(6, 1)[..., None])
    yy, xx = np.mgrid[0:SIZE, 0:SIZE]
    holes = np.zeros((SIZE, SIZE), np.uint8)
    for _ in range(9000):                                               # pin holes and short worm tracks
        x, y = RNG.integers(0, SIZE, 2)
        if RNG.random() < .7:
            cv2.circle(holes, (int(x), int(y)), int(RNG.integers(1, 4)), 255, -1, cv2.LINE_AA)
        else:
            t = RNG.random() * np.pi
            n = RNG.integers(5, 15)
            cv2.line(holes, (int(x), int(y)), (int(x + n * np.cos(t)), int(y + n * np.sin(t))), 255, 2, cv2.LINE_AA)
    holes = holes.astype(np.float32) / 255
    pic *= (1 - .3 * holes + .06 * np.roll(holes, (3, 3), (0, 1)) * (1 - holes))[..., None]
    for a in range(4):
        for b in range(4):
            box = np.s_[a * cell:(a + 1) * cell, b * cell:(b + 1) * cell]
            pic[box] *= .93 + .1 * RNG.random()
            if (a, b) in ((1, 2),):                              # a brown ring where it dripped
                far = np.hypot(yy[box] - (a + .55) * cell, xx[box] - (b + .42) * cell) / cell + .22 * (noise(9, 20 + a)[box] - .5)
                ring, inside = np.exp(-((far - .3) / .022) ** 2), np.clip((.3 - far) / .05, 0, 1)
                pic[box] = pic[box] * (1 - (.34 * ring + .14 * inside)[..., None]) + rgb("8F6A2E") * (.34 * ring + .14 * inside)[..., None]
            edge = np.minimum.reduce([yy[box] - a * cell, xx[box] - b * cell, (a + 1) * cell - 1 - yy[box], (b + 1) * cell - 1 - xx[box]])
            pic[box] *= (1 - .5 * np.exp(-((edge - 17) / 7.) ** 2))[..., None]    # shadow gap beside the bar
            bar = edge < 14
            shine = np.where(edge < 11, 1.0, .78)
            pic[box] = np.where(bar[..., None], rgb("A7A283") * shine[..., None], pic[box])
    return pic


if __name__ == "__main__":
    out = sys.argv[1]
    for name, make in (("Wall", wall), ("Floor", carpet), ("Ceiling", ceiling)):
        done = cv2.resize(np.clip(make(), 0, 255).astype(np.uint8), (1024, 1024), interpolation=cv2.INTER_AREA)
        cv2.imwrite(f"{out}/PlaceSurfaceOffice{name}.png", done)

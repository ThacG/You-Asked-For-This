"""The staff entrance: an ordinary grey office door with its frame that stands wherever somebody needs it, its lamp, and the handle that comes along.
As large as in the game: the way through is 4.3 wide and 7.75 high, the frame 6 wide and 8.9 high. Front -Y, Z up, all on z 0. The leaf hangs at x 0 and
runs to +x, seen from the front. The lamp stands on its foot, the handle turns round its own middle."""
from math import atan2, cos, hypot

import numpy as np

from gearkit import *  # noqa: F403

INK = "gscT:scroll"
GREY, DARK, SIGN, BLK, RED, GLOW = "gstf:enamel", "gstd:enamel", "givory:enamel", "gblk:enamel", "gred:enamel", "gstg:inlay"
W, H, SILL = 2.15, 7.9, .15                                                    # half the way through, its upper edge, and the sill
LEAF = 4.22


def words(s, x, y, z, size, m=INK, back=False):
    """Flat raised words on an upright face. back: to be read from behind."""
    with at((x, y, z), (90, 0, 180 if back else 0)):
        letters(s, (0, 0, 0), size, m, .05, bevel=0, fine=1, mirror=False)


def sign(x, y, z, w, h, rows, size, back=False):
    """A plate with four screws that somebody put up a little crooked."""
    s = 1 if back else -1
    with at((x, y, z), (0, 1.6 * s, 0)):
        a, b = sorted((0, s * .07))
        front(rounded(-w / 2, w / 2, -h / 2, h / 2, .1, 2), a, b, SIGN, b=.025, seg=1)
        for sx in (-1, 1):
            for sz in (-1, 1):
                screw((sx * (w / 2 - .13), s * .07, sz * (h / 2 - .13)), .065, 180 if back else 0, n=6, slot=False)
        for i, r in enumerate(rows):
            words(r, 0, s * .085, ((len(rows) - 1) / 2 - i) * size * 1.08, size, back=back)


def frame():
    """Two posts and a lintel of bent steel, hinges, rivets, a grating as its sill, and a back that does not lead anywhere."""
    for s in (-1, 1):
        box((s * (W + .41), 0, 4.0), (.82, 1.25, 8.0), GREY, .09, seg=2)
        box((s * (W + .04), -.30, 4.0), (.14, .22, 7.8), DARK, .03, seg=1)                       # the rebate that the leaf strikes
        box((s * (W + .46), 0, .2), (1.02, 1.5, .4), DARK, .08, seg=1)
        for z in (.85, 2.5, 4.15, 5.8, 7.45):
            ball((s * (W + .5), -.62, z), .105, STL, n=8)
            ball((s * (W + .5), .62, z), .105, STL, n=8)
    box((0, 0, 8.38), (6.1, 1.36, 1.0), GREY, .11, seg=2)
    for x in (-2.7, -1.35, 0, 1.35, 2.7):
        ball((x, -.67, 8.55), .105, STL, n=8)
        ball((x, .67, 8.55), .105, STL, n=8)
    for z in (1.5, 6.5):                                                       # hinges
        cyl((-W - .02, -.72, z), .15, .95, STL, b=.04, n=10)
        cyl((-W - .02, -.72, z), .175, .26, DARK, b=.03, n=10)
        box((-W - .32, -.66, z), (.55, .1, .8), STL, .03, seg=1)
    box((0, 0, .06), (2 * W, 1.3, .12), DARK, .03, seg=1)
    for i in range(13):
        box((-1.86 + i * .31, 0, .13), (.1, 1.2, .07), STL, .015, seg=1)
    box((0, .34, 4.0), (2 * W + .1, .2, 7.9), DARK, .03, seg=1)                 # seen from behind: shut, and it stays shut
    for x in (-1.05, 1.05):
        front(rounded(x - .82, x + .82, .7, 7.4, .12, 2), .44, .50, GREY, b=.03, seg=1)
    sign(0, .50, 5.2, 2.5, 1.5, ("OTHER", "SIDE"), .55, back=True)


def dent(x, z):
    """How far the metal is pushed out in front: one good kick from behind, two small knocks."""
    d = 0
    for cx, cz, r, deep in ((2.7, 2.2, 1.0, .42), (1.0, 6.9, .6, .10), (3.5, 4.75, .5, .09)):
        a = atan2(z - cz, x - cx)
        q = hypot(x - cx, z - cz) / (r * (1 + .28 * cos(5 * a + cx)))
        d = max(d, deep * max(0, 1 - q) ** .8)
    return d


def leaf():
    """It hangs at x 0. Kicked from behind, which is the side that is seen once it stands open."""
    lo, hi, t = SILL + .04, H - .06, .17
    xs = np.concatenate([[0, .5, 1.0, 1.5], np.linspace(1.72, 3.68, 15), [3.95, LEAF]])
    zs = np.concatenate([[lo, .7, 1.0], np.linspace(1.2, 3.2, 15), [3.7, 4.3, 4.75, 5.2, 5.9, 6.4, 6.9, 7.3, hi]])
    for s in (-1, 1):                                                          # the front is pushed in, behind it bulges
        rows = [[(x, s * t - dent(x, z), z) for x in xs] for z in zs]
        if s > 0:
            rows = [r[::-1] for r in rows]
        grid(rows, GREY, 32)
    rim = [(0, lo), (LEAF, lo), (LEAF, hi), (0, hi)]
    for (x0, z0), (x1, z1) in zip(rim, rim[1:] + rim[:1]):                     # its edge, as a folded rim
        sweep([(x0, 0, z0), (x1, 0, z1)], .2, GREY, 4, angle=30)
    for z in (1.5, 6.5):
        for y in (-t - .04, t + .04):
            box((.42, y, z), (.8, .09, .62), STL, .03, seg=1)
            for x in (.3, .62):
                ball((x, y * 1.35, z), .07, STL, n=6)
    sign(2.1, -t - .005, 5.65, 2.3, 1.35, ("STAFF", "ONLY"), .58)
    sign(2.1, t + .005, 5.65, 2.3, 1.35, ("STAFF", "ONLY"), .58, back=True)
    # the bar to push, behind
    for x in (.62, 3.62):
        box((x, t + .17, 3.75), (.34, .36, .62), DARK, .07, seg=1)
    sweep([(.62, t + .36, 3.75), (3.62, t + .36, 3.75)], .2, STL, 8, angle=50)
    box((2.1, t + .36, 3.75), (2.2, .2, .26), RED, .06, seg=1)
    # the plate under the handle, in front, with two holes too many
    front(rounded(3.38, 3.90, 2.95, 4.35, .14, 2), -t - .07, -t, STL, b=.025, seg=1)
    for z in (3.12, 4.18):
        cyl((3.64, -t - .075, z), .06, .03, HOLE, rot=(90, 0, 0), b=0, n=8)
    for x in (.9, 2.1, 3.3):                                                   # a kicking plate
        ball((x, -t - .06, 1.05), .06, STL, n=6)
    front(rounded(.3, 3.95, .42, 1.2, .1, 2), -t - .05, -t, STL, b=.02, seg=1)


def handle():
    """Round its middle, as large as on the door: a square plate, a flat bent lever to the left with a red rubber grip, and the pin that should hold it."""
    front(rounded(-.27, .27, -.34, .34, .09, 2), -.09, .05, STL, b=.03, seg=1)
    for z in (-.24, .24):
        screw((0, -.10, z), .05, 0, n=6)
    box((0, -.24, 0), (.24, .34, .24), DARK, .04, seg=1)
    box((-.16, -.42, 0), (.56, .15, .25), STL, .035, seg=1)
    box((-.80, -.42, 0), (.86, .24, .34), RED, .06, seg=1)                     # the grip, with grooves for the fingers
    for i in range(4):
        box((-1.08 + i * .19, -.42, 0), (.05, .27, .37), BLK, .012, seg=1)
    box((-1.27, -.36, 0), (.1, .38, .28), STL, .03, seg=1)                     # its end is bent back to the door
    box((0, .28, 0), (.14, .46, .14), DARK, .02, seg=1)


def lamp():
    """The green lamp above it, without its light: foot, a lid on each end and the wires round it."""
    box((0, 0, .09), (2.3, .95, .18), DARK, .06, seg=1)
    for s in (-1, 1):
        box((s * 1.02, 0, .62), (.26, .92, .95), DARK, .09, seg=2)
        ball((s * 1.17, 0, .62), .1, STL, n=8)
    for x in (-.5, .0, .5):
        sweep([(x, -.50, .16), (x, -.55, .6), (x, -.46, 1.06), (x, 0, 1.16), (x, .46, 1.06), (x, .55, .6), (x, .50, .16)], .055, BRASS, 6, angle=60)
    for z, y in ((.62, .56),):
        for s in (-1, 1):
            sweep([(-.95, s * y, z), (.95, s * y, z)], .05, BRASS, 6, angle=60)


def lens():
    """What shines in the lamp."""
    box((0, 0, .60), (1.84, .84, .86), GLOW, .16, seg=3)


MODELS = {"GearStaffFrame": frame, "GearStaffLeaf": leaf, "GearStaffHandle": handle, "GearStaffLamp": lamp, "GearStaffLens": lens}

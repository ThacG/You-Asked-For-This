"""The notice of termination: a clipboard with a form and three copies, a clock of wet ink with its hand, a box with everything that stood on a
desk, and the mug that stays behind. Front -Y, Z up. Clock, hand and clipboard have their middle on the origin, box and mug stand on it."""
import numpy as np
from gearkit import *  # noqa: F403

BOARD, FORM, COPYA, COPYB, COPYC, CLIP, INKN, CARDB, TAPE, LEAF, POT, EARTH, MUGW, MUGS, FRAMEW, VIEW, LAMPG, BULB, COFFEE = (f"{n}:notice" for n in (
    "gntB", "gntF", "gntY", "gntP", "gntM", "gntC", "gntI", "gntK", "gntT", "gntL", "gntO", "gntE", "gntW", "gntS", "gntR", "gntV", "gntG", "gntU", "gntQ"))


def page(x, z, w, h, y, m, curl, seed):
    """A sheet that hangs from the clip and comes off the board at its foot."""
    def surf(u, v):
        k = (1 - v) ** 2
        return x + (u - .5) * w, y - curl * k * (.5 + .7 * u) - .03 * sin(u * 6 + seed) * k, z + (v - .5) * h
    sheet(surf, 8, 8, m, m, 70, .02)


def clipboard():
    front(rounded(-1.36, 1.36, -1.86, 1.78, .22, 4), .0, .16, BOARD, b=.05, seg=2)
    page(.17, -.09, 2.3, 3.14, -.015, COPYC, .14, 1)
    page(.11, -.07, 2.3, 3.14, -.045, COPYB, .17, 2)
    page(.05, -.05, 2.3, 3.14, -.075, COPYA, .20, 3)
    page(-.03, -.03, 2.3, 3.14, -.115, FORM, .22, 4)
    front([(-.82, 1.36), (.82, 1.36), (.74, 1.78), (.34, 1.84), (.28, 2.02), (-.28, 2.02), (-.34, 1.84), (-.74, 1.78)], -.32, -.05, CLIP, .06, 2)
    cyl((0, -.18, 1.38), .10, 1.5, CLIP, rot=(0, 90, 0), b=.02, n=10)
    with at((0, -.19, 1.93), (90, 0, 0)):
        torus((0, 0, 0), .13, .05, CLIP, n=14, k=6)
    for s, size, z in (("NOTICE OF", .30, 1.02), ("TERMINATION", .34, .68)):
        with at((-.03, -.155, z), (90, 0, 0)):
            letters(s, (0, 0, 0), size, INKN, .03, bevel=0, fine=1, mirror=False)


def drop(x, z0, long, r):
    """A run of ink that ends in a drop."""
    pts = [(x - r * .55, z0)]
    pts += [(x - r * .34, z0 - long * .55), (x - r, z0 - long + r * .9)]
    pts += [(x + r * sin(a), z0 - long - r * cos(a) * 1.1) for a in np.linspace(-pi / 2, pi / 2, 7)]
    pts += [(x + r * .34, z0 - long * .55), (x + r * .55, z0)]
    front(pts[::-1], -.07, .07, INKN, .03, 1)


def clock():
    """A rubber stamp of a clock: a broad ring that is thick and thin, twelve strokes, and ink that runs."""
    q = np.random.default_rng(4)
    n = 72
    a = np.linspace(0, 2 * pi, n + 1)[:-1]
    far = 1.62 + .05 * np.sin(a * 3 + 1) * np.sin(a * 7) + q.normal(0, .016, n)
    near = 1.34 - .05 * np.sin(a * 2 + 2) * np.sin(a * 5) + q.normal(0, .016, n)
    rows = []
    for r, y in ((near, 0.), (near + .03, -.09), (far - .04, -.09), (far, 0.), (far - .04, .09), (near + .03, .09), (near, 0.)):
        rows.append([(rr * sin(t), y, rr * cos(t)) for rr, t in zip(r, a)])
    grid(rows, INKN, 50, True)
    for i in range(12):
        t = 2 * pi * i / 12
        long, w = (.30, .075) if i % 3 == 0 else (.18, .05)
        with at((0, 0, 0), (0, 360 * i / 12, 0)):
            front([(-w, 1.22 - long), (w * .8, 1.23 - long), (w, 1.22), (-w * .9, 1.20)], -.06, .06, INKN, .02, 1)
    for x, long, r in ((-.78, .62, .075), (-.44, .28, .055), (.30, .82, .085), (.62, .40, .06), (1.02, .30, .05)):
        drop(x, -math.sqrt(1.5 ** 2 - x * x), long, r)
    for x, z, r in ((1.86, .5, .07), (-1.84, -.5, .05), (-1.78, 1.0, .06), (1.5, 1.32, .045), (.2, 1.9, .05)):
        ico((x, 0, z), (r, r * .7, r), INKN, 1)


def hand():
    front([(-.055, -.28), (.055, -.28), (.045, .66), (.17, .64), (0, 1.06), (-.17, .64), (-.045, .66)], -.06, .06, INKN, .02, 1)
    cyl((0, 0, 0), .13, .16, INKN, rot=(90, 0, 0), b=.03, n=12)


def mug(at_=(0, 0, 0), k=1., n=18):
    with at(at_, (0, 0, 0), (k, k, k)):
        lathe([(0, .0), (.40, .0), (.44, .05), (.45, .10)], MUGW, n=n, angle=40)
        lathe([(.45, .10), (.46, .34)], MUGS, n=n, angle=40)
        lathe([(.46, .34), (.46, .62)], MUGW, n=n, angle=40)
        lathe([(.46, .62), (.45, .84)], MUGS, n=n, angle=40)
        lathe([(.45, .84), (.46, .95), (.44, .98), (.40, .95), (.39, .78)], MUGW, n=n, angle=40)
        lathe([(.39, .78), (0, .78)], COFFEE, n=n, angle=40)
        sweep(curve([(.42, 0, .78), (.72, 0, .80), (.80, 0, .50), (.70, 0, .22), (.43, 0, .22)], 3), .065, MUGW, 6)


def box_():
    """A cardboard box with the lid flaps cut off, and everything that stood on the desk."""
    w, d, h, t = 1.45, .92, 1.45, .07
    for s in (-1, 1):
        box((0, s * d, h / 2), (2 * w, 2 * t, h), CARDB, .025, seg=1)
        box((s * w, 0, h / 2), (2 * t, 2 * d, h), CARDB, .025, seg=1)
        for x in (-1, 1):                                                              # corners of tape
            box((x * (w - .16), s * (d + t + .008), .22), (.5, .02, .2), TAPE, 0, rot=(0, x * 24 * s, 0), seg=1)
        front(rounded(-.30, .30, .92, 1.16, .11, 3), s * (d + t) - .012, s * (d + t) + .012, EARTH, .004, 1)      # the hole to carry it
    box((0, 0, .05), (2 * w, 2 * d, .1), CARDB, 0, seg=1)
    box((0, 0, .95), (2 * w - .1, 2 * d - .1, .08), EARTH, 0, seg=1)
    box((0, -d - t - .012, .62), (.34, .03, 1.25), TAPE, 0, seg=1)
    with at((-.86, .18, .95)):                                                         # the plant
        lathe([(0, 0), (.33, 0), (.42, .55), (.48, .56), (.48, .72), (.40, .72), (.38, .62), (0, .62)], POT, n=14, angle=40)
        for i in range(11):
            a = 137.5 * i
            r = .25 + .065 * i
            high = 1.45 - .085 * i
            with at((0, 0, .6), (0, 0, a)):
                def surf(u, v, r=r, high=high):
                    x = (2 * u - 1) * .20 * sin(pi * min(1, .06 + v * .94)) ** .8
                    return x, -r * 1.55 * v - .08 * v, high * (v ** .75) * (1 - .42 * v * v) + .10 * abs(2 * u - 1) * v
                sheet(surf, 4, 6, LEAF, LEAF, 70, .03)
    mug((.02, -.34, .96), .88, 14)
    with at((.52, .36, 1.0), (-10, 0, -12)):                                            # the picture of somewhere nice
        front(rounded(-.52, .52, 0, 1.15, .05, 2), -.07, .07, FRAMEW, .03, 1)
        front(rounded(-.40, .40, .12, 1.03, .02, 1), -.10, -.05, VIEW, .0, 1)
    with at((1.05, -.05, .95), (0, 0, 20)):                                             # the lamp, which is still on
        cyl((0, 0, .06), .30, .12, LAMPG, b=.03, n=14)
        sweep(curve([(0, 0, .1), (.14, 0, .75), (.0, -.12, 1.35)], 4), .05, CLIP, 6)
        with at((-.02, -.22, 1.45), (52, 0, 0)):
            lathe([(.05, .30), (.16, .28), (.24, .12), (.40, -.14), (.44, -.18), (.38, -.16), (.22, .10), (0, .18)], LAMPG, n=16, angle=40)
            ball((0, 0, -.06), .17, BULB, n=10)


MODELS = {'GearNoticeBoard': clipboard, 'GearNoticeClock': clock, 'GearNoticeHand': hand, 'GearNoticeBox': box_, 'GearNoticeMug': mug}

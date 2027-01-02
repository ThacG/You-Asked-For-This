"""Luggage, towels and the little lift of the galley."""
from cruisekit import *  # noqa: F403


def suitcase(w, d, h, m, md, straps):
    """Lies on its side: the grip looks to the front."""
    box((0, 0, h / 2), (w, d, h), m, .14, seg=1)
    box((0, 0, h * .6), (w + .05, d + .05, .1), md, 0, seg=1)
    for x in SIDES:
        for y in SIDES:
            for z in (.2, h - .2):
                box((x * (w / 2 - .22), y * (d / 2 - .2), z), (.56, .52, .5), QB, .1 if y < 0 else 0, seg=1)
    f = -d / 2
    sweep(curve([(-.55, f, h * .48), (-.5, f - .2, h * .36), (0, f - .3, h * .3), (.5, f - .2, h * .36), (.55, f, h * .48)], 2), .09, md, 5, angle=70)
    for s in SIDES:
        box((s * .55, f - .04, h * .5), (.24, .12, .28), QB, .03, seg=1)
    if straps:
        for s in SIDES:
            x = s * w * .29
            box((x, 0, h / 2), (.34, d + .1, h + .1), md, .04, seg=1)
            box((x, f - .1, h * .55), (.5, .1, .5), QB, .03, seg=1)
            face([(x - .13, f - .16, h * .55 - .12), (x + .13, f - .16, h * .55 - .12), (x + .13, f - .16, h * .55 + .12), (x - .13, f - .16, h * .55 + .12)], md)
    else:
        for s in SIDES:
            box((s * w * .29, f - .06, h * .6), (.5, .14, .62), QB, .04, seg=1)
            box((s * w * .29, f - .15, h * .68), (.28, .1, .24), QBD, .02, seg=1)


def pair():
    with at((0, 0, 0)):
        suitcase(4.7, 2.7, 2.3, "qlrB:qleather", "qlrX:qleather", False)
        face([(-1.9, -1.36, .5), (-1.2, -1.36, .4), (-1.1, -1.36, .95), (-1.8, -1.36, 1.05)], "qaqua:zglossy")           # stickers of earlier voyages
        face([(1.15, -1.36, .35), (1.8, -1.36, .42), (1.74, -1.36, .92), (1.1, -1.36, .85)], "qgdL:zglossy")
    with at((-.1, .05, 2.3), (0, 0, 5)):
        suitcase(3.9, 2.3, 1.95, "qlr:qleather", "qlrD:qleather", True)
    with at((-.3, 0, 4.27), (0, 0, 20)):                                      # a straw hat on top
        lathe([(0, .0), (.95, .0), (1.0, .05), (.52, .1), (.48, .2), (.46, .48), (.3, .58), (0, .6)], ["qgdL:qlinen", "qgdL:qlinen", "qgdL:qlinen", RV, "qgdL:qlinen", "qgdL:qlinen", "qgdL:qlinen"], n=14, angle=50)


def swan(s):
    """A swan folded out of a towel, looking to the middle."""
    T, Td = "qlnL:qlinen", "qln:qlinen"
    c = Vector((s * 1.63, 0, 2.84))
    with at(tuple(c)):
        k = -s                                                               # the way it looks
        lathe([(0, 0), (.92, .0), (1.05, .25), (.85, .7), (0, .85)], Td, (0, 0, 0), n=8, angle=60, scale=(1.05, .95, 1))
        path = curve([(k * .55, 0, .3), (k * 1.0, 0, .8), (k * .78, 0, 1.45), (k * .5, 0, 2.05), (k * .72, 0, 2.66), (k * 1.14, 0, 2.66), (k * 1.38, 0, 2.3), (k * 1.58, 0, 1.92)], 2)
        sweep(path, [.5, .52, .48, .42, .38, .35, .33, .32, .31, .3, .3, .28, .24, .15, .05], T, 6, angle=70)
        for g in SIDES:                                                      # the wings: rolled folds like a fan
            for i in range(5):
                a = 12 + 15 * i
                L = 1.95 - .17 * i
                d = Vector((-k * cos(rad(a)), g * .16, sin(rad(a))))
                p = Vector((k * .42, g * (.78 - .07 * i), .32 + .1 * i))
                sweep([p, p + d * L * .5, p + d * L * .9, p + d * L], [.13, .27, .2, .06], T if i % 2 else Td, 5, caps=False, angle=70)


def swans():
    """Two swans on a table of steel, in love."""
    box((0, 0, 2.66), (5.9, 3.9, .26), SS, .08, seg=1)
    box((0, 0, .8), (5.1, 3.1, .16), SSD, .04, seg=1)
    for x in SIDES:
        for y in SIDES:
            lathe([(.2, 0), (.2, .3), (.13, .38), (.13, 2.3), (.2, 2.55)], [SSL, SSD, SS, SSL], (x * 2.5, y * 1.5, 0), n=5, angle=40)
    for x, m in ((-1.5, LNL), (-.2, "qaqua:qlinen"), (1.3, LND)):
        for i in range(3):
            box((x, 0, 1.02 + .26 * i), (1.15, 1.9, .24), m if i != 1 else LN, .07 if i == 2 else 0, seg=1)
    for s in SIDES:
        swan(s)


def waiter():
    """A small lift for plates: brass frame, its shutter half up, a tray that waits."""
    box((0, .85, 4.5), (5.9, 1.2, 9), CRD, .06, seg=1)
    for s in SIDES:
        box((s * 2.45, -.25, 4.3), (1.1, 1.6, 8.6), CR, .1, seg=1)
        rivets((s * 2.45, -1.06, .8), (s * 2.45, -1.06, 8.0), 6, .11, QB)
    box((0, -.25, 1.25), (4.0, 1.6, 2.5), CR, .06, seg=1)
    panel(0, 1.3, 3.2, 1.6, -1.05, CRL, .07, .16)
    box((0, -.25, 7.7), (4.0, 1.6, 1.9), CR, .06, seg=1)
    box((0, -.3, 2.6), (4.3, 2.2, .24), SSL, .06, seg=1)
    box((0, -.15, 8.8), (6, 2.5, .4), MH, .12, seg=1)
    plane([(-1.95, .22, 2.6), (1.95, .22, 2.6), (1.95, .22, 6.8), (-1.95, .22, 6.8)], "qbkD:qsteel", (0, -1, 0))
    for i in range(3):                                                       # the shutter
        box((0, -.55, 6.45 - .52 * i), (3.9, .2, .48), (SS, SSL, SS)[i], .06, seg=1)
    box((0, -.72, 5.25), (1.3, .2, .18), QB, .05, seg=1)
    frame([(-2.0, -1.08, 2.75), (2.0, -1.08, 2.75), (2.0, -1.08, 6.85), (-2.0, -1.08, 6.85)], .11, QB, 4)
    lathe([(0, 0), (1.1, 0), (1.3, .12), (1.1, .1), (.9, .1), (.85, .6), (.5, .95), (0, 1.05)], [SVD, SVL, SVL, SVL, SV, SV, SV], (0, -.3, 2.74), n=14, angle=50)
    ico((0, -.3, 3.9), .15, GI, 1)
    gauge((0, -1.05, 7.75), .62, -30, n=14, deep=.2, ticks=5)
    for s in SIDES:
        with at((s * 2.45, -1.05, 4.3), (90, 0, 0)):
            lathe([(.3, 0), (.3, .08), (.2, .12), (.16, .2), (0, .22)], [QB, QB, QB, ("qrd:zglossy" if s < 0 else "qgn:zglossy")], n=9, angle=40)


MODELS = {"SuitcasePair": pair, "TowelSwans": swans, "DumbWaiter": waiter}

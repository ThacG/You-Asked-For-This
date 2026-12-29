"""The biggest complaint head office ever received: a rock giant with ice-blue crystals down its back, after concept picture J.

Eleven pieces in one shared space like the dinosaur (feet on z 0, front towards -Y), modelled 12 studs tall and shown 4.5 times as big.
The crystals and everything that burns inside it are neon in a few blues, so facets stay visible and the game can light them up in turn.
The joints are repeated in src/run/shared/CreatureArt.luau.
Usage: ../boss_desk/make.sh build ../creatures/kaiju.py, with BOSSDESK set to the output folder.
"""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "boss_desk"))
from kit import *  # noqa: F403

HIDE, DEEP, EDGE, CLAW = "charcoal", "rubber", "gunmetal", "stoneD"
ICE = ["g_iceA", "g_iceB", "g_iceC"]     # light, middle, deep
CORE = "g_core"
FACET = 14


def piece(build):
    def run_():
        build()
        return dict(ground=None, reach=2.4, grad=.1)
    return run_


def rock(c, s, m=HIDE, rot=(0, 0, 0), seed=0, sub=1, bump=.16):
    ico(c, s, m, sub, bump, .7, rot, flat=True, seed=seed)


def crystal(c, h, w, rot, seed=0, n=5):
    """A straight blade with a slanted tip. Its sides take turns between three blues."""
    r = random.Random(seed)
    tip = Vector((r.uniform(-.2, .2) * w, r.uniform(-.1, .1) * w, h))
    bm = bmesh.new()
    rows = []
    for k, z in ((.72, -.18 * h), (1, .2 * h), (.78, .66 * h)):
        rows.append([bm.verts.new((w * k * cos(2 * pi * i / n + .3), w * k * .62 * sin(2 * pi * i / n + .3), z + (r.uniform(-.05, .05) * h if z > 0 else 0))) for i in range(n)])
    top = bm.verts.new(tip)
    for j, (a, b) in enumerate(zip(rows, rows[1:])):
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i])).material_index = (i + j) % 3
    for i in range(n):
        bm.faces.new((rows[-1][i], rows[-1][(i + 1) % n], top)).material_index = (i * 2) % 3
    with at(c, rot):
        emit(bm, ICE, 1, flat=True)


def rows(spots):
    """Pairs of crystals beside the spine: y, z, lean to the back, height, width, how far from the middle."""
    for i, (y, z, lean, h, w, x) in enumerate(spots):
        for s in (-1, 1):
            crystal((s * x, y, z), h * (1 if s > 0 else .93), w, (-lean, s * (16 + 5 * x), 0), i * 2 + (s > 0))


def crack(pts, r=.055):
    sweep(pts, r, CORE, 3)


def spike(c, h, r, rot, m=CLAW, n=5):
    lathe([(r, 0), (r * .74, h * .5), (0, h)], m, c, rot, n, angle=20)


def body():
    sweep([(0, 1.5, 4.7), (0, .7, 5.7), (0, -.35, 7.1), (0, -1.0, 8.35), (0, -1.6, 9.3), (0, -2.1, 9.95)], [2.1, 2.62, 2.75, 2.5, 1.9, 1.4], HIDE, 9, angle=FACET)
    # chest and belly in slabs, big ones on top
    for s in (-1, 1):
        rock((s * 1.15, -2.55, 8.15), (1.35, .95, 1.15), rot=(16, s * 8, s * -16), seed=2 + s)
        rock((s * 1.75, -1.7, 6.6), (1.15, 1.25, .95), rot=(0, 0, s * 20), seed=5 + s)
        rock((s * 1.7, -.7, 5.35), (1.2, 1.3, .85), rot=(-14, 0, s * 12), seed=8 + s)
        rock((s * 2.0, .9, 7.5), (1.15, 1.5, 1.35), rot=(20, s * 14, 0), seed=11 + s)
        rock((s * 1.6, 2.0, 6.0), (1.25, 1.35, 1.25), rot=(30, 0, 0), seed=14 + s)
        rock((s * 1.35, -.6, 9.5), (1.1, 1.25, .8), rot=(34, s * 22, 0), seed=17 + s)
    for z, y, w in ((6.95, -2.62, 1.25), (6.05, -2.3, 1.35), (5.1, -1.55, 1.2)):
        rock((0, y, z), (w, .62, .52), rot=(14, 0, 0), seed=int(z * 3))
    # the grate: five bars of light in a dark hole
    with at((0, -3.28, 8.02), (15, 0, 0)):
        plate([(-1.02, .72), (1.02, .72), (1.2, .1), (.78, -.86), (-.78, -.86), (-1.2, .1)], .2, DEEP, (0, .1, 0), UPRIGHT, 0)
        for i, (h, z) in enumerate(((.8, .1), (1.18, 0), (1.32, -.06), (1.18, 0), (.8, .1))):
            box(((i - 2) * .4, -.12, z), (.2, .12, h), "g_iceB" if i % 2 else "g_iceA", 0)
    for s in (-1, 1):
        crack([(s * .95, -3.12, 9.1), (s * 1.3, -2.85, 9.45), (s * 1.12, -2.72, 9.85), (s * 1.42, -2.2, 10.1)])
        crack([(s * 2.45, -1.95, 7.55), (s * 2.62, -1.4, 7.1), (s * 2.5, -1.25, 6.5), (s * 2.68, -.7, 6.15)])
        crack([(s * 2.3, 1.7, 6.9), (s * 2.55, 1.35, 6.3), (s * 2.35, 1.5, 5.6)])
    # the spine between the two rows
    for i, (y, z, w) in enumerate(((-.55, 10.0, .8), (.35, 9.45, .95), (1.2, 8.6, 1.0), (1.95, 7.6, 1.0), (2.6, 6.5, .95))):
        rock((0, y, z), (w, .8, .62), DEEP, (-48, 0, 0), 30 + i)
    rows([(-.85, 10.05, 24, 1.5, .4, .55), (-.1, 9.85, 32, 3.0, .62, .95), (.75, 9.2, 40, 3.7, .72, 1.1), (1.55, 8.3, 46, 3.2, .68, 1.1), (2.2, 7.35, 50, 2.6, .6, 1.0), (2.75, 6.35, 54, 2.1, .52, .9)])
    # a taxi that was in the way
    with at((1.95, 1.9, 11.35), (-28, 24, 60)):
        box((0, 0, 0), (.95, .44, .22), "yellow", .05, seg=1), box((-.04, 0, .2), (.5, .38, .2), "ink", .05, seg=1), box((-.04, 0, .33), (.16, .2, .07), "white", 0)
        for x in (-.3, .3):
            cyl((x, 0, -.12), .11, .48, "rubber", (90, 0, 0), 0, 6)


def block(y, w, low, mid, top, tw, bw, lean=0):
    return [(bw, y, low), (w, y, mid), (tw, y + lean, top), (-tw, y + lean, top), (-w, y, mid), (-bw, y, low)]


def head():
    # a wide flat hammer: skull, brow and a square snout
    loft([block(-1.3, 1.1, 9.4, 10.3, 11.3, .9, .9), block(-2.3, 1.62, 9.95, 10.9, 11.85, 1.25, 1.3), block(-3.2, 1.75, 10.45, 11.1, 11.95, 1.3, 1.5), block(-4.1, 1.62, 10.5, 10.95, 11.62, 1.2, 1.42), block(-5.0, 1.42, 10.5, 10.85, 11.3, 1.05, 1.25), block(-5.45, 1.1, 10.6, 10.82, 11.1, .8, .95)], HIDE)
    loft([block(-2.5, 1.95, 11.15, 11.45, 11.95, 1.3, 1.7), block(-3.75, 2.05, 11.12, 11.4, 11.92, 1.35, 1.8), block(-4.3, 1.5, 11.1, 11.3, 11.6, 1.0, 1.35)], DEEP)
    for i, (x, y, z, a) in enumerate(((0, -2.6, 12.0, 4), (.75, -3.3, 11.96, -2), (-.75, -3.3, 11.96, -2), (0, -4.35, 11.6, -20))):
        rock((x, y, z), (.72, .62, .24), HIDE, (a, 0, i * 40), 40 + i)
    for s in (-1, 1):
        rock((s * 1.72, -2.45, 10.75), (.62, .85, .75), HIDE, (0, 0, s * 10), 46 + s)
        with at((s * 1.52, -3.98, 11.02), (0, s * 14, s * 30)):
            plate([(-.34, .02), (.3, .16), (.34, -.03), (-.1, -.15)], .14, "g_iceA", (0, .06, 0), UPRIGHT, 0)                                 # small and angry
        rock((s * .42, -5.42, 11.0), (.2, .12, .12), "ink", seed=1)
        for y, x, h, r in ((-5.25, .82, .62, .2), (-4.7, 1.18, .5, .2), (-4.1, 1.3, .58, .2), (-3.5, 1.38, .44, .18)):
            spike((s * x, y, 10.62), h, r, (184, s * 5, 0), n=4)
    for x in (-.32, .32):
        spike((x, -5.4, 10.68), .5, .17, (188, 0, 0), n=4)
    box((0, -3.55, 10.42), (2.3, 3.3, .2), "g_iceB", 0)                     # the roof of a mouth full of light


def jaw():
    loft([block(-1.75, 1.2, 8.95, 9.5, 10.0, 1.1, .8), block(-3.0, 1.55, 9.05, 9.6, 10.1, 1.42, 1.1), block(-4.3, 1.5, 9.2, 9.65, 10.12, 1.35, 1.1), block(-5.2, 1.2, 9.35, 9.75, 10.12, 1.05, .85)], HIDE)
    box((0, -3.5, 10.1), (2.3, 3.1, .16), "g_iceC", 0)
    rock((0, -4.85, 9.35), (.85, .6, .38), DEEP, seed=51)
    for s in (-1, 1):
        rock((s * 1.3, -3.2, 9.35), (.5, 1.0, .5), DEEP, seed=52 + s)
        for y, x, h, r in ((-5.02, .8, .62, .19), (-4.45, 1.15, .74, .22), (-3.8, 1.26, .5, .18), (-3.2, 1.28, .56, .18)):
            spike((s * x, y, 10.05), h, r, (-4, s * -4, 0), n=4)
    spike((0, -5.12, 10.05), .46, .17, (0, 0, 0), n=4)


def tail():
    sweep([(0, 1.9, 5.0), (0, 3.1, 4.05), (0, 4.5, 3.0), (0, 5.9, 2.2)], [2.15, 1.85, 1.5, 1.2], HIDE, 8, angle=FACET)
    for i, (y, z, r) in enumerate(((2.7, 4.5, 1.98), (3.75, 3.62, 1.72), (4.8, 2.88, 1.46), (5.6, 2.45, 1.3))):      # overlapping plates
        with at((0, y, z), (-128 + i * 4, 0, 0)):
            lathe([(r - .12, 0), (r + .1, 0), (r + .18, .5), (r - .1, .62)], DEEP if i % 2 else HIDE, n=7, angle=FACET)
    for s in (-1, 1):
        crack([(s * 1.95, 3.0, 4.6), (s * 1.98, 3.35, 4.1), (s * 1.8, 3.9, 3.8)]), crack([(s * 1.58, 4.6, 3.35), (s * 1.6, 4.8, 2.9), (s * 1.42, 5.35, 2.65)])
    rows([(3.0, 5.7, 52, 1.8, .46, .8), (3.8, 5.0, 52, 1.55, .42, .7), (4.55, 4.35, 50, 1.3, .37, .62), (5.25, 3.8, 46, 1.1, .33, .54)])


def tail_tip():
    sweep([(0, 5.7, 2.3), (0, 7.2, 1.72), (0, 8.7, 1.62), (0, 10.1, 2.0)], [1.24, .98, .78, .7], HIDE, 7, angle=FACET)
    for i, (y, z, r) in enumerate(((6.5, 1.98, 1.12), (7.5, 1.7, .96), (8.5, 1.63, .84), (9.4, 1.8, .76))):
        with at((0, y, z), (-100 - i * -8, 0, 0)):
            lathe([(r - .1, 0), (r + .08, 0), (r + .14, .4), (r - .08, .5)], DEEP if i % 2 else HIDE, n=7, angle=FACET)
    rows([(6.1, 3.25, 40, .95, .3, .48), (6.9, 2.85, 34, .8, .27, .42), (7.7, 2.6, 26, .68, .24, .36), (8.5, 2.45, 18, .58, .21, .3), (9.2, 2.5, 10, .46, .18, .26)])
    rock((0, 10.9, 2.2), (1.25, 1.3, 1.25), DEEP, seed=60, bump=.12)
    for i, (a, b) in enumerate(((0, 0), (0, 72), (0, 144), (0, 216), (0, 288), (70, 36), (70, 108), (70, 180), (70, 252), (70, 324))):
        with at((0, 10.9, 2.2), (-90 + a * .9 if i < 5 else 0, 0, 0)):
            with at((0, 0, 0), ((62 if i < 5 else 96), 0, b)):
                spike((0, 0, .95), .85, .46, (0, 0, 0), HIDE, 4)


def arm(s):
    def build():
        rock((s * 2.7, -.75, 8.3), (1.4, 1.55, 1.4), HIDE, (0, s * 20, 0), 80 + s, 1, .2)
        rock((s * 3.15, -1.2, 8.75), (1.0, 1.05, .8), HIDE, (20, s * 30, 0), 130 + s, 1, .2), rock((s * 3.3, -.2, 8.0), (1.0, 1.15, 1.05), HIDE, (0, s * 20, 30), 133 + s, 1, .2), rock((s * 2.75, -1.75, 7.95), (.9, .75, .9), DEEP, (0, 0, s * 20), 136 + s)
        sweep([(s * 2.85, -.8, 8.0), (s * 3.45, -.55, 6.75), (s * 3.4, -1.2, 6.1)], [1.12, 1.0, .95], HIDE, 7, angle=FACET)
        rock((s * 3.5, -.45, 6.6), (.95, .95, .9), DEEP, seed=84 + s)
        sweep([(s * 3.4, -.9, 6.25), (s * 3.3, -2.1, 5.55), (s * 3.05, -3.0, 5.15)], [.98, 1.02, .82], HIDE, 7, angle=FACET)
        rock((s * 3.0, -3.45, 4.95), (.92, .85, .78), HIDE, seed=88 + s)
        crack([(s * 3.62, -1.75, 7.95), (s * 3.78, -1.25, 7.45), (s * 4.28, -1.0, 7.1), (s * 4.32, -.6, 6.7)]), crack([(s * 3.95, -1.5, 6.5), (s * 4.1, -2.0, 6.15), (s * 3.95, -2.5, 5.85)])
        for k, (x, y, z) in enumerate(((.62, -.35, .62), (.1, -.62, .72), (-.45, -.42, .62), (.78, .2, .3))):       # knuckles
            spike((s * (3.0 + x * .8), -3.45 + y * .8, 4.95 + z * .8), .5, .27, (28 - y * 40, s * x * 50, 0), HIDE, 4)
        for k in range(4):
            a = (k - 1.5) * .42
            sweep([(s * (3.0 + a), -3.95, 4.75), (s * (3.0 + a * 1.25), -4.3, 4.25)], [.24, .22], HIDE, 5, angle=FACET)
            spike((s * (3.0 + a * 1.25), -4.28, 4.32), .8, .2, (160, 0, 0))
    return build


def thigh(s):
    def build():
        rock((s * 2.25, .3, 4.3), (1.85, 2.2, 2.35), HIDE, (18, s * -6, 0), 90 + s, 1, .16)
        rock((s * 3.0, .1, 4.9), (1.2, 1.6, 1.3), HIDE, (30, s * 10, 0), 140 + s, 1, .18), rock((s * 2.9, .7, 3.7), (1.15, 1.45, 1.2), HIDE, (10, 0, s * -14), 143 + s, 1, .18), rock((s * 1.75, -1.35, 4.6), (1.05, .8, 1.3), DEEP, (14, 0, 0), 146 + s)
        rock((s * 2.75, -.95, 4.1), (1.15, 1.05, 1.45), HIDE, (12, 0, s * 20), 94 + s), rock((s * 3.1, .9, 5.1), (.95, 1.3, 1.15), DEEP, (20, 0, 0), 97 + s), rock((s * 2.4, -1.2, 2.95), (1.1, .9, .85), DEEP, seed=99 + s)
        crack([(s * 3.95, -1.0, 5.3), (s * 4.14, -.5, 4.85), (s * 4.12, -.55, 4.3), (s * 3.95, .1, 4.1)])
    return build


def shin(s):
    def build():
        x = s * 2.4
        sweep([(x, -.3, 3.3), (x, .1, 2.3), (x, .25, 1.4), (x, .1, .5)], [1.55, 1.5, 1.42, 1.5], HIDE, 8, angle=FACET)
        rock((x, -1.2, 2.2), (1.1, .7, 1.0), HIDE, seed=101 + s), rock((x + s * 1.0, .2, 1.95), (.85, 1.2, 1.0), DEEP, seed=103 + s), rock((x, .95, 1.0), (1.05, .8, .9), DEEP, seed=105 + s)
        loft([[(x - .95, 1.8, 0), (x + .95, 1.8, 0), (x + .7, 1.5, .9), (x - .7, 1.5, .9)], [(x - 1.62, 0, 0), (x + 1.62, 0, 0), (x + 1.25, 0, 1.35), (x - 1.25, 0, 1.35)], [(x - 1.75, -1.25, 0), (x + 1.75, -1.25, 0), (x + 1.4, -1.1, .95), (x - 1.4, -1.1, .95)]], HIDE)
        crack([(x + s * 1.18, -.55, 1.45), (x + s * 1.35, -.2, 1.15), (x + s * 1.42, -.55, .8)])
        for k in range(4):
            a = k - 1.5
            with at((x + a * .84, -1.35, 0), (0, 0, a * 11)):
                loft([[(-.46, .6, 0), (.46, .6, 0), (.34, .6, .95), (-.34, .6, .95)], [(-.52, -.25, 0), (.52, -.25, 0), (.34, -.2, 1.05), (-.34, -.2, 1.05)], [(-.4, -.95, .05), (.4, -.95, .05), (.24, -.9, .8), (-.24, -.9, .8)]], HIDE if k % 2 else DEEP)
                lathe([(.36, 0), (.32, .4), (0, 1.1)], CLAW, (0, -.75, .42), (100, 0, 0), 5, angle=20)
    return build


if __name__ == "__main__":
    K = "Kaiju"
    run({K + "Body": piece(body), K + "Head": piece(head), K + "Jaw": piece(jaw), K + "Tail": piece(tail), K + "TailTip": piece(tail_tip),
         K + "ArmL": piece(arm(1)), K + "ArmR": piece(arm(-1)), K + "LegL": piece(thigh(1)), K + "LegR": piece(thigh(-1)),
         K + "ShinL": piece(shin(1)), K + "ShinR": piece(shin(-1))})

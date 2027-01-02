"""The revolving doors, in the pieces they put themselves together from: foot, canopy, a curved side (the other one is the same, turned round),
a pair of wings with the post, the blue seam that says which two belong together, the curved glass, and the broken wall round it. Between the wings turns a whirl of
torn carbon paper with a dark hollow in its middle. Beside them the hub for the floor, two of them on a chain for the hand, and the shoe.
The door is as large as in the game: 7.5 wide, 9.6 high. Hubs and shoe are larger. Front -Y, which is the way out, Z up."""
import numpy as np
from gearkit import *  # noqa: F403

WOOD, WOODD, SEAM, GLASS = "gwal:walnut", "gwalD:walnut", "ginlay:inlay", "gfrost:inlay"
VIOLET, DEEP, DARK = "gswap:torn", "gswapV:torn", "gswapD:torn"
PLAS, PLASD = "gplas:plaster", "gplasD:plaster"
WIDE, LOW, TALL = 3.55, .36, 7.4                                                          # of the walls, where they begin, and where the canopy begins
HALF = 46                                                                                  # degrees a side reaches to both sides


def foot():
    lathe([(3.84, 0), (3.84, .20), (3.68, .32), (3.47, .32), (3.24, .36), (0, .36)], BRASS, n=48, angle=30)
    for i in range(8):
        screw((2.95 * sin(rad(22 + i * 45)), 2.95 * cos(rad(22 + i * 45)), .36), .11, 'up', BRASSD, 6, False)
    for i in range(4):      # a mat of curved ribs against slipping, two rings in quarters
        for r, q in ((2.28, 36), (1.5, 30)):
            A = [rad(i * 90 + 45 + q * (k / 4 - 1)) for k in range(9)]
            grid([[(s * cos(a), s * sin(a), z) for s, z in ((r - .2, .34), (r - .15, .42), (r + .15, .42), (r + .2, .34))] for a in A], WOODD, 35)


def canopy():
    lathe([(0, TALL), (3.55, TALL), (3.60, TALL + .05)], WOODD, n=30, angle=40)
    lathe([(3.55, TALL), (3.96, TALL + .02), (4.06, TALL + .12), (4.06, TALL + .24), (3.96, TALL + .34), (3.82, TALL + .38)], BRASS, n=30, angle=45)
    lathe([(3.82, TALL + .36), (3.80, TALL + .44), (3.72, TALL + .46), (3.72, TALL + .58), (3.80, TALL + .60), (3.82, TALL + .98)], WOOD, n=30, angle=40)
    lathe([(3.82, TALL + .94), (3.96, TALL + .98), (4.04, TALL + 1.06), (4.04, TALL + 1.17), (3.94, TALL + 1.26), (3.72, TALL + 1.28)], BRASS, n=30, angle=45)
    lathe([(3.74, TALL + 1.24), (3.55, TALL + 1.44), (2.95, TALL + 1.72), (2.05, TALL + 1.94), (1.0, TALL + 2.05), (0, TALL + 2.07)], WOOD, n=30, angle=70)
    lathe([(.62, TALL + 1.98), (.66, TALL + 2.1), (.50, TALL + 2.2), (.28, TALL + 2.24), (.24, TALL + 2.32)], BRASS, n=18, angle=50)
    ball((0, 0, TALL + 2.56), .38, BRASS, n=14)
    for i in range(10):
        with around(18 + i * 36, 3.82, TALL + .80):
            ball((0, 0, 0), (.13, .10, .13), BRASS, n=8)


def bent(a0, a1, r0, r1, z0, z1, m, n=6, b=.05):
    """A piece of a round wall: angles in degrees from +x, r0 inside and r1 outside."""
    A = [a0 + (a1 - a0) * i / n for i in range(n + 1)]
    p = lambda a, r, z: (r * cos(rad(a)), r * sin(rad(a)), z)
    ring = [(r0, z0 + b), (r0 + b, z0), (r1 - b, z0), (r1, z0 + b), (r1, z1 - b), (r1 - b, z1), (r0 + b, z1), (r0, z1 - b)]
    rows = [[p(a, r, z) for r, z in ring] for a in A]
    grid(rows, m, 35, closed=True, inside=True)
    face(rows[0], m), face(rows[-1][::-1], m)


def wall():
    """The side at +x."""
    for s in (-1, 1):
        with at((0, 0, 0), (0, 0, s * HALF)):
            box((WIDE - .02, 0, (LOW + TALL) / 2), (.52, .44, TALL - LOW), WOOD, .07, seg=1)
    a = HALF - 3
    bent(-a, a, WIDE - .20, WIDE + .24, LOW, LOW + .42, WOOD)                               # the foot rail
    bent(-a, a, WIDE - .12, WIDE + .10, LOW + .40, 2.35, WOODD)                           # the closed lower part with a raised field
    bent(-a + 7, a - 7, WIDE + .08, WIDE + .17, LOW + .66, 2.05, WOOD, b=.035)
    bent(-a, a, WIDE - .18, WIDE + .24, 2.32, 2.62, WOOD)
    bent(-a, a, WIDE - .18, WIDE + .20, TALL - .36, TALL, WOOD)
    for z in (2.62, TALL - .46):
        bent(-a, a, WIDE - .10, WIDE + .12, z, z + .10, BRASSD, b=.02)


def pane():
    """The curved glass that goes into it, as thin as it may be."""
    a, n = HALF - 3, 8
    for r, back in ((WIDE - .03, True), (WIDE + .03, False)):
        rows = [[(r * cos(rad(-a + 2 * a * i / n)), r * sin(rad(-a + 2 * a * i / n)), z) for i in range(n + 1)] for z in (2.55, TALL - .3)]
        grid(rows, GLASS, 80, inside=back)


def wings():
    """Two wings that stand opposite each other on the post. A second pair of them, turned by a quarter, makes the cross. No glass in them."""
    lathe([(.42, LOW), (.46, LOW + .05), (.46, LOW + .26), (.30, LOW + .36), (.21, LOW + .44), (.20, 3.7), (.20, TALL - .5), (.30, TALL - .42), (.44, TALL - .32), (.46, TALL - .06), (.42, TALL)], BRASS, n=14, angle=45)
    z0, z1, x0, x1, t, k = LOW + .22, TALL - .28, .24, 3.14, .17, .42
    for s in (1, -1):
        with at((0, 0, 0), (0, 0, 0 if s > 0 else 180)):
            for x, w in ((x0 + k / 2, k), (x1 - k / 2, k)):
                box((x, 0, (z0 + z1) / 2), (w, 2 * t, z1 - z0), WOOD, .07, seg=1)
            for z, h in ((z0 + .29, .58), (z1 - .23, .46)):
                box(((x0 + x1) / 2, 0, z), (x1 - x0 - .1, 2 * t - .05, h), WOOD, .06, seg=1)
            for y in (-1, 1):                                                              # a bar to push on both faces
                sweep([(x0 + .24, y * .42, 3.55), (x1 - .24, y * .42, 3.55)], .085, BRASS, 8, angle=80)
                for x in (x0 + .24, x1 - .24):
                    ball((x, y * .42, 3.55), .17, BRASS, n=9)
                    cyl((x, y * .26, 3.55), .09, .3, BRASS, (90, 0, 0), b=.02, n=7)


def seam():
    """One line of light round the foot, and one under the brass of the canopy, as thick as a thumb. Lit in the game."""
    for r, z, h in ((3.80, .05, .17), (4.00, TALL - .13, .19)):
        lathe([(r, z), (r + .09, z + .02), (r + .14, z + h / 2), (r + .09, z + h - .02), (r, z + h)], SEAM, n=36, angle=70)
        lathe([(r, z + h), (r - .06, z + h / 2), (r, z)], SEAM, n=36, angle=70)


def rubble():
    """What is left of the wall round a door: two rows of broken plaster from one foot over the top and down to the other. Its back is at y 0."""
    q = np.random.default_rng(64)
    def on(t, r):                                                                         # t 0 at the right foot, 1 at the left one
        side, top = 7.2, 3.75 * pi / 2 * 2
        d = t * (2 * side + top)
        if d < side:
            return Vector((r, 0, d))
        if d > side + top:
            return Vector((-r, 0, 2 * side + top - d))
        a = (d - side) / 3.75
        return Vector((r * cos(a), 0, side + r * .92 * sin(a)))
    for row, (r0, r1, n, deep) in enumerate(((3.05, 4.55, 15, .95), (4.35, 5.55, 19, .55))):
        cuts = [(i + (q.uniform(-.42, .42) if 0 < i < n else 0)) / n for i in range(n + 1)]
        for i in range(n):
            t0, t1, gap = cuts[i], cuts[i + 1], .0008
            a, b = r0 + q.uniform(-.25, .15), r1 + q.uniform(-.45, .45)
            ring = [on(t0 + gap, a), on((t0 + t1) / 2, a + q.uniform(-.2, .1)), on(t1 - gap, a + q.uniform(-.1, .2)), on(t1 - gap, b + q.uniform(-.3, .1)), on(t0 + (t1 - t0) * q.uniform(.35, .65), b + q.uniform(.1, .8)), on(t0 + gap, b + q.uniform(-.3, .2))]
            mid = sum(ring, Vector()) / 6
            out = -(deep + q.uniform(-.22, .3))
            tx, tz = q.uniform(-.16, .16), q.uniform(-.16, .16)                          # each leans a little its own way
            def at_(p, k, y):
                p = mid + (p - mid) * k
                return (p.x, y + (p.x - mid.x) * tx + (p.z - mid.z) * tz, max(0., p.z))
            rows = [[at_(p, 1.02, 0) for p in ring], [at_(p, 1., out + .09) for p in ring], [at_(p, .93, out) for p in ring]]
            grid(rows, PLASD, 30, closed=True, inside=True)
            face(rows[-1][::-1], PLAS)


def ribbon(path, side, wide, m, q, rough, rim):
    """Torn paper, its edges pale and thin. rim: the material of the edges, or None."""
    n = len(path) - 1
    L = []
    for i, (p, s) in enumerate(zip(path, side)):
        w, p, s = wide(i / n) / 2, np.array(p), np.array(s)
        a, b = w * max(.6, 1 + q.normal(0, rough)), w * max(.6, 1 + q.normal(0, rough))
        e = min(.07, w * .3)
        L.append([p - s * a, p - s * (a - e * q.uniform(.5, 1.5)), p + s * (b - e * q.uniform(.5, 1.5)), p + s * b])
    for j, mat in enumerate((rim or m, m, rim or m)):
        P = [[tuple(r[j]), tuple(r[j + 1])] for r in L]
        grid(P, mat, 75), grid([r[::-1] for r in P], mat, 75)


def whirl():
    """Seen from -y: torn strips that run round and inwards into the dark, each a little deeper than the one before."""
    q = np.random.default_rng(31)
    def arm(ph, turn, r0, r1, y0, y1, w, m, rough, n, rim="gswapL:torn"):
        path, side = [], []
        for t in np.linspace(0, 1, n):
            a, r = ph + turn * t, r0 + (r1 - r0) * t ** .85
            path.append((r * .93 * cos(a), y0 + (y1 - y0) * t ** 1.3, r * 1.06 * sin(a)))
            side.append((cos(a) * .9, .42, sin(a) * .9))
        ribbon(path, side, lambda t: w * (.06 + .94 * sin(pi * min(1, .04 + t * .9)) ** .8) * (1 - .5 * t), m, q, rough, rim)
    for i in range(7):                                                                    # the dark behind, broad
        arm(i * 2 * pi / 7 + .3, 2.2, 2.8, .5, .05, .66, 2.3, DARK, .05, 9, None)
    for i in range(8):
        arm(i * 2 * pi / 8, 2.9 + .4 * (i % 2), 3.1 - .12 * (i % 3), .8, -.5 - .1 * (i % 3), .40, 1.15 + .3 * (i % 3), (VIOLET, DEEP)[i % 2], .07, 15)
    for i in range(6):
        arm(i * 2 * pi / 6 + .7, 2.0, 2.8 - .2 * (i % 2), 1.05, -.95, -.05, .46, (VIOLET, DARK, VIOLET, DEEP)[i % 4], .10, 10, "gswapL:torn" if i % 2 else None)
    rim = [(1.0 * .93 * cos(2 * pi * j / 16) * (1 + q.uniform(-.1, .1)), .52, 1.06 * sin(2 * pi * j / 16)) for j in range(16)]      # nothing at all in the middle
    face(rim, HOLE), face(rim[::-1], HOLE)


def hub():
    """Six studs wide here. A thick coin, a blue line, and the stump of the post that will grow out of it."""
    lathe([(0, 0), (2.85, 0), (3.0, .14), (3.0, .92), (2.86, 1.08), (2.52, 1.12), (2.48, 1.06), (1.98, 1.06), (1.94, 1.14), (1.3, 1.34), (1.02, 1.52), (.90, 1.8), (.90, 2.9), (1.02, 2.98), (1.02, 3.1), (.94, 3.2), (.94, 3.5), (.72, 3.74), (.3, 3.86), (0, 3.88)], BRASS, n=30, angle=42)
    lathe([(2.02, 1.07), (2.02, 1.12), (2.44, 1.12), (2.44, 1.07)], SEAM, n=30, angle=42)


def pack():
    """Two of them on a chain, for the hand."""
    for s in (-1, 1):
        with at((s * 1.75, 0, 0), (0, s * 8, 0), (.47, .47, .47)):
            hub()
    line = [(-.95, -.05, .34), (-.55, -.12, .10), (-.18, -.14, .0), (.18, -.14, .0), (.55, -.12, .10), (.95, -.05, .34)]
    for i, (a, b) in enumerate(zip(line, line[1:])):
        mid = [(u + v) / 2 for u, v in zip(a, b)]
        chainlink(mid, [v - u for u, v in zip(a, b)], (0, 0, 1) if i % 2 else (0, 1, .2), .62, .36, .075, BRASS, 5)


def shoe():
    """Six studs long here. A brown office shoe with a loose lace, its toe to the front."""
    sole = [(-.95, 2.55), (-1.0, 1.2), (-.84, 0), (-1.12, -1.3), (-1.0, -2.5), (-.45, -3.15), (.35, -3.15), (1.0, -2.55), (1.22, -1.4), (.98, 0), (1.02, 1.3), (.92, 2.5), (.4, 2.95), (-.4, 2.95)]
    plate(sole[::1], .34, "gshoeD:leather", (0, 0, 0), b=.08, seg=1)
    box((0, 2.05, -.22), (1.75, 1.5, .5), "gshoeD:leather", .1, seg=1)
    toe = S.join(S.ball((.06, -2.0, .75), (1.12, 1.25, .85)), S.ball((.04, -.9, .95), (1.10, 1.3, .95)), S.path([(0, -.6, 1.2), (0, .6, 1.55), (0, 1.9, 1.55)], [.95, .95, .98], .4), S.ball((0, 2.0, 1.1), (.98, .95, 1.15)), S.block((.03, -.1, .62), (1.75, 5.2, .9), .4), k=.4)
    hole_ = S.join(S.ball((0, 1.45, 2.75), (.72, 1.15, .95)), S.ball((0, 1.7, 1.9), (.66, .95, .9)), k=.3)
    low = S.block((0, 0, -1.3), (6, 9, 2.9), .1)
    S.sculpt(S.cut(toe, hole_, low, k=.1), (-1.6, -3.5, .05), (1.6, 3.3, 3.2), "gshoe:leather", 1250, 64)
    rim = [(.74 * cos(2 * pi * i / 16), 1.42 + 1.18 * sin(2 * pi * i / 16), 2.05 + .12 * sin(2 * pi * i / 16)) for i in range(16)]
    sweep(rim, .11, "gshoeD:leather", 5, closed=True, angle=80)
    face([(.66 * cos(2 * pi * i / 12), 1.42 + 1.05 * sin(2 * pi * i / 12), 1.85) for i in range(12)], HOLE)
    for i in range(3):
        y, z = -.72 + .40 * i, 2.02 + .16 * i
        sweep([(-.62, y, z - .22), (-.2, y - .06, z + .08), (.25, y + .05, z + .08), (.64, y + .1, z - .2)], .10, "glace:raft", 5, angle=80)
        for s in (-1, 1):
            torus((s * .66, y + (.1 if s > 0 else 0), z - .2), .13, .05, BRASS, (0, s * 62, 0), n=8, k=4)
    for line in ([(.5, .2, 2.16), (.95, -.1, 2.1), (1.25, -.35, 1.5), (1.4, -.5, .7), (1.75, -.85, .22), (2.35, -.7, .18), (2.7, -1.2, .16), (2.3, -1.75, .16)], [(-.4, .2, 2.16), (-.7, -.2, 2.35), (-.3, -.55, 2.45), (.1, -.1, 2.3)]):
        pts = [tuple(p) for p in curve(line, 3)]
        sweep(pts, .095, "glace:raft", 5, angle=80)
    with at((2.17, -1.95, .16), (90, 0, -32)):
        cyl((0, 0, 0), .12, .46, BRASS, b=.03, n=7)


MODELS = {"GearDoorsFoot": foot, "GearDoorsCanopy": canopy, "GearDoorsSide": wall, "GearDoorsPane": pane, "GearDoorsWings": wings, "GearDoorsSeam": seam, "GearDoorsRubble": rubble, "GearDoorsWhirl": whirl, "GearDoorsHub": hub, "GearDoorsPack": pack, "GearDoorsShoe": shoe}

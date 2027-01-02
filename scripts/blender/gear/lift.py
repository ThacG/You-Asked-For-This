"""The lift somebody called three floors down: a cabin of worn ivory and brass with lattice gates, scissor arms, and the deck on its roof.
As large as in the game: the deck is 9 wide and 8 deep, the cabin 6.6 wide and 7.6 high. Front -Y, Z up. Cabin and button stand on z 0, the top of the deck is z 0,
arms turn round their middle, a gate hangs at its left edge (x 0) and is pushed together by scale."""
from gearkit import *  # noqa: F403

YEL, BLK, OLD = "gyel:enamel", "gblk:enamel", "gwor:enamel"
WOOD, WOODD, GLOW = "gwal:walnut", "gwalD:walnut", "gglow:inlay"
CW, CD, CH = 3.3, 3.0, 7.6                                                     # half width, half depth and height of the cabin
ARM = 6.9                                                                       # from pin to pin


def stripes(w, z0, z1, out, step_=.92):
    """Slanting yellow bars on a black rim, seen from the front, w wide, out in front of the y 0."""
    n = round(w / (2 * step_))
    d, h = w / n, z1 - z0
    for i in range(n):
        x = -w / 2 + i * d + .08
        pts = [(x, z0), (x + d * .5, z0), (min(x + d * .5 + h * .62, w / 2), z1), (min(x + h * .62, w / 2 - .1), z1)]
        front(pts, -out, .02, YEL, b=.03, seg=1)


def rail(path, posts, top=2.5):
    """Brass tubes with balls at the joints: path of the top tube (x, y), posts at these points."""
    line = lambda z: [(x, y, z) for x, y in path]
    a, b = path[0], path[-1]
    sweep([(a[0], a[1], 0)] + line(top) + [(b[0], b[1], 0)], .15, BRASS, 8, angle=70)
    sweep(line(top * .52), .115, BRASS, 7, angle=70)
    for x, y in posts:
        cyl((x, y, top / 2), .125, top, BRASS, b=.02, n=8)
    for x, y in list(path) + list(posts):
        cyl((x, y, .09), .28, .18, BRASSD, b=.05, n=10)
        for z, r in ((top, .21), (top * .52, .17)):
            ball((x, y, z), r, BRASS, n=9)


def deck():
    """Nine by eight, railings on both sides and at the back, open at the front."""
    X, Y = 4.5, 4.0
    box((0, 0, -.11), (2 * X - .5, 2 * Y - .5, .22), STL, .05, seg=1)
    for i in range(-3, 4):                                                     # ribs against slipping
        box((i * 1.13, 0, .01), (.3, 2 * Y - 1.2, .07), STLD, .02, seg=1)
    for s, (w, off) in zip((0, 90, 180, 270), ((2 * X, Y), (2 * Y, X), (2 * X, Y), (2 * Y, X))):
        with at((0, 0, 0), (0, 0, s)):
            box((0, -off + .2, -.40), (w, .4, .94), BLK, .07, seg=1)
            with at((0, -off, 0)):
                stripes(w - .2, -.80, .0, .05)
            # the belly slants in towards the arms, with ribs on it
            face([(-w / 2 + .1, -off + .1, -.86), (-w / 2 + 1.1, -off + 1.0, -1.7), (w / 2 - 1.1, -off + 1.0, -1.7), (w / 2 - .1, -off + .1, -.86)], OLD)
            n = 5
            for i in range(n):
                t = i / (n - 1) * 2 - 1
                sweep([(t * (w / 2 - .25), -off + .12, -.86), (t * (w / 2 - 1.15), -off + 1.0, -1.72)], .13, BRASSD, 4, angle=30)
            box((0, -off + 1.05, -1.72), (w - 2.0, .3, .3), IV, .06, seg=1)
    face([(-X + 1, -Y + 1, -1.7), (-X + 1, Y - 1, -1.7), (X - 1, Y - 1, -1.7), (X - 1, -Y + 1, -1.7)], STLD)
    for s in (-1, 1):
        rail([(s * 2.1, -3.72), (s * 4.2, -3.72), (s * 4.2, 3.72), (s * .5, 3.72)], [(s * 4.2, 0)])
    dial()


def dial():
    """The round sign at the front edge. Its arrow is a part of its own, because it is lit."""
    with at((0, -4.12, .18)):
        box((0, .02, -.62), (2.7, .34, .24), BRASS, .07, seg=1)
        lathe([(0, .0), (.74, .0), (.76, .18), (.98, .26), (1.02, .12), (1.02, -.16), (.9, -.24), (0, -.24)][::-1], [BRASSD] * 3 + [BRASS] * 2 + [HOLE] * 2, rot=(90, 0, 0), n=26, angle=40)
        for s in (-1, 1):                                                      # a scroll on both sides
            pts = [(s * (1.0 + .36 * cos(rad(a)) * (1 - k * .07)), -.04, -.18 + .36 * sin(rad(a)) * (1 - k * .07)) for k, a in enumerate(range(200, -130, -42))]
            sweep([(s * 1.3, -.04, -.5)] + pts, [.13] * 4 + [.1] * (len(pts) - 3), BRASS, 6, angle=70)
            ball((s * 1.0, -.06, -.18), .12, BRASS, n=8)


def arrow():
    """Up. Lit in the game, its middle is the middle of the dial."""
    front([(-.13, -.46), (.13, -.46), (.13, .02), (.40, .02), (0, .48), (-.40, .02), (-.13, .02)], -.07, .07, GLOW, b=.02, seg=1)


def arms(half, w, m):
    """Two beams next to each other with one shaft through their middle and one at each end, half apart from the middle. Along x."""
    for s in (-1, 1):
        y = s * half
        out = rounded(-ARM / 2 - .52, ARM / 2 + .52, -.52, .52, .46, 3)
        front(out, y - w / 2, y + w / 2, m, b=.07, seg=1)
        front(rounded(-ARM / 2 + .75, -.75, -.2, .2, .18, 2), y + s * w / 2 - .03, y + s * w / 2 + .035, IVD, b=.02, seg=1)
        front(rounded(.75, ARM / 2 - .75, -.2, .2, .18, 2), y + s * w / 2 - .03, y + s * w / 2 + .035, IVD, b=.02, seg=1)
        for x, r in ((-ARM / 2, .37), (0, .45), (ARM / 2, .37)):
            with at((x, y + s * w / 2, 0), (0, 0, 0 if s < 0 else 180)):
                lathe([(r, -.02), (r, .10), (r * .82, .17), (r * .55, .17), (r * .5, .27), (0, .29)], BRASS, rot=(90, 0, 0), n=14, angle=45)


def arm_a():
    arms(2.35, .46, OLD)
    for x in (-ARM / 2, 0, ARM / 2):
        cyl((x, 0, 0), .2, 4.5, STL, (90, 0, 0), b=.02, n=10)


def arm_b():
    arms(1.78, .46, OLD)


def lattice(w, h, n, m, r=.055, y=.05):
    """Crossing bars between x 0 and w, z 0 and h, n crossings across."""
    step_ = w / n
    rows = round(h / (step_ * 1.9))
    dz = h / rows
    for s, yy in ((1, -y), (-1, y)):
        for i in range(-rows, n):
            # a bar goes up n cells at most, cut off at the frame
            pts = []
            for j in range(rows + 1):
                x = (i + j) * step_
                if -1e-6 <= x <= w + 1e-6:
                    pts.append(((x if s > 0 else w - x), yy, j * dz))
            if len(pts) > 1:
                a, b = pts[0], pts[-1]
                mid, d = [(p + q) / 2 for p, q in zip(a, b)], Vector(b) - Vector(a)
                box(mid, (d.length, r * 1.1, r * 2.3), m, 0, (0, -math.degrees(atan2(d.z, d.x)), 0))


def gate():
    """One leaf, 1.9 wide and 5.5 high. Its left edge is x 0."""
    for x in (.07, 1.83):
        box((x, 0, 2.75), (.16, .26, 5.5), BRASS, .04, seg=1)
    for z in (.07, 5.43):
        box((.95, 0, z), (1.8, .2, .16), BRASSD, .03, seg=1)
    with at((.14, 0, .14)):
        lattice(1.62, 5.22, 3, BRASS)
    cyl((1.83, -.26, 2.7), .07, .9, BRASS, b=.02, n=7)                        # a handle
    for z in (2.3, 3.1):
        cyl((1.83, -.18, z), .05, .2, BRASS, (90, 0, 0), b=.01, n=6)


def cabin():
    """Four pillars, wooden walls with lattice above them, an arch over the two open sides, and a lamp under the ceiling."""
    box((0, 0, .16), (2 * CW, 2 * CD, .32), BRASSD, .06, seg=1)
    for i in range(3):                                                         # a floor of small tiles
        for j in range(3):
            box(((i - 1) * 1.45, (j - 1) * 1.45, .33), (1.36, 1.36, .07), IV if (i + j) % 2 else WOOD, .03, seg=1)
    for sx in (-1, 1):
        for sy in (-1, 1):
            with at((sx * (CW - .05), sy * (CD - .05), 0)):
                p = [(-.7, -.7 + .22), (-.7 + .22, -.7), (.7 - .22, -.7), (.7, -.7 + .22), (.7, .7 - .22), (.7 - .22, .7), (-.7 + .22, .7), (-.7, .7 - .22)]
                plate([(x * 1.12, y * 1.12) for x, y in p], .5, BRASSD, b=.06, seg=1)
                plate([(x * 1.03, y * 1.03) for x, y in p], 2.0, WOODD, (0, 0, .45), b=.05, seg=1)
                plate([(x * 1.10, y * 1.10) for x, y in p], .22, BRASS, (0, 0, 2.38), b=.05, seg=1)
                plate(p, CH - 2.9, OLD, (0, 0, 2.55), b=.06, seg=1)
                plate([(x * 1.12, y * 1.12) for x, y in p], .36, IVD, (0, 0, CH - .48), b=.08, seg=1)
                with at((0, 0, 0), (0, 0, 0 if sy < 0 else 180)):
                    box((0, -.74, 1.42), (.62, .1, 1.3), BRASS, .04, seg=1)
                    for z in (3.42, 4.95):                                     # the lantern: its glass is a part of its own
                        box((0, -.95, z), (.62, .52, .17), BRASS, .05, seg=1)
                    box((0, -.72, 4.2), (.5, .1, 1.8), BRASSD, .03, seg=1)
                    for x in (-.25, .25):
                        box((x, -1.16, 4.18), (.07, .07, 1.5), BRASS, 0)
                    box((0, -1.17, 4.18), (.56, .05, .07), BRASS, 0)
                    lathe([(.2, 5.02), (.15, 5.16), (.06, 5.24), (0, 5.3)], BRASS, (0, -.95, 0), n=8, angle=50)
    for s in (0, 180):                                                         # the arch of the open sides
        with at((0, 0, 0), (0, 0, s)):
            a, top = CW - .72, CH - .1
            arch = [(-a - .1, 5.0), (-a - .1, 6.5), (-a + .8, top - .05), (a - .8, top - .05), (a + .1, 6.5), (a + .1, 5.0), (a - .32, 5.0), (a - .32, 6.15), (a - 1.0, 6.75), (-a + 1.0, 6.75), (-a + .32, 6.15), (-a + .32, 5.0)]
            front(arch, -CD - .22, -CD + .3, BRASS, b=.06, seg=1)
            front([(-a + .5, 6.45), (-a + 1.02, 6.9), (a - 1.02, 6.9), (a - .5, 6.45), (a - .5, 5.9), (-a + .5, 5.9)], -CD + .12, -CD + .34, WOODD, b=.03, seg=1)
            for x, z in ((-a + .1, 5.3), (a - .1, 5.3), (-a + .32, 6.72), (a - .32, 6.72), (-1.1, 7.13), (0, 7.13), (1.1, 7.13)):
                screw((x, -CD - .24, z), .13, 0, BRASSD, 7, False)
            for z in (.42, 5.85):                                              # rails the gates run on
                box((0, -CD + .02, z), (2 * a, .34, .14), BRASSD, .03, seg=1)
    for s in (90, 270):                                                        # the closed sides
        with at((0, 0, 0), (0, 0, s)):
            w = CD - .68
            box((0, -CW + .35, 1.5), (2 * w, .3, 2.4), WOOD, .05, seg=1)
            for x in (-w / 2, w / 2):
                for y in (-CW + .18, -CW + .52):
                    box((x, y, 1.5), (w - .5, .1, 1.6), WOODD, .04, seg=1)
            box((0, -CW + .35, 2.78), (2 * w, .46, .24), BRASS, .06, seg=1)
            box((0, -CW + .35, CH - .62), (2 * w + .1, .5, 1.1), OLD, .07, seg=1)
            with at((-w, -CW + .35, 2.9)):
                lattice(2 * w, 3.72, 6, BRASS, .06)
            sweep([(-w, -CW + .85, 3.2), (w, -CW + .85, 3.2)], .09, BRASS, 7, angle=70)
    box((0, 0, CH - .2), (2 * CW - .8, 2 * CD - .5, .36), IVD, .07, seg=1)
    box((0, 0, CH - .42), (2 * CW - 1.6, 2 * CD - .9, .1), WOOD, .03, seg=1)
    for s in (-1, 1):                                                          # the rails the scissors slide in
        box((0, s * 2.07, CH + .1), (2 * CW - .3, 1.15, .34), STLD, .07, seg=1)
    cyl((0, 0, CH - .62), .1, .5, BRASS, b=.01, n=7)
    lathe([(.52, CH - 1.0), (.5, CH - .86), (.3, CH - .78), (.1, CH - .74)], BRASS, n=14, angle=50)
    for i in range(4):                                                         # a cage round the globe
        with at((0, 0, CH - 1.28), (0, 0, i * 45)):
            torus((0, 0, 0), .6, .035, BRASS, (90, 0, 0), n=12, k=4)
    torus((0, 0, CH - 1.28), .6, .04, BRASS, n=14, k=4)


def lamp():
    """All that is lit in the cabin: the globe and four lanterns. In the place of the cabin."""
    ball((0, 0, CH - 1.28), .55, GLOW, n=12)
    for sx in (-1, 1):
        for sy in (-1, 1):
            box((sx * (CW - .05), sy * (CD - .05 + .95), 4.18), (.46, .36, 1.4), GLOW, .09, seg=1)


def cable():
    """Three cables that hang side by side, ten long, with a slack wave in them."""
    for i, x in enumerate((-.28, 0, .28)):
        pts = [(x + .07 * sin(k * .9 + i * 1.7), .1 * cos(k * 1.1 + i), -5 + k * 10 / 14) for k in range(15)]
        sweep(pts, .115, INK, 6, angle=80)
    for z in (-2.4, 2.4):
        box((0, 0, z), (1.15, .5, .3), BRASS, .06, seg=1)


def button():
    """It pops out of the floor. 2.2 wide here as in the game, because a foot presses it."""
    lathe([(1.1, 0), (1.1, .1), (1.0, .2), (.82, .2)], BLK, n=24, angle=40)
    for i in range(6):
        bent(i * 60, i * 60 + 30)
    lathe([(.82, .18), (.84, .34), (.74, .44), (.66, .44), (.62, .34)], BRASS, n=22, angle=45)
    lathe([(.62, .3), (.62, .62), (.54, .74), (.36, .78), (0, .78)], BRASS, n=22, angle=40)
    with at((0, .0, .78)):
        plate([(-.1, -.3), (.1, -.3), (.1, .02), (.27, .02), (0, .33), (-.27, .02), (-.1, .02)], .05, HOLE, b=.01, seg=1)


def bent(a0, a1):
    A = [rad(a0 + (a1 - a0) * i / 4) for i in range(5)]
    grid([[(r * cos(a), r * sin(a), z) for r, z in ((1.115, .02), (1.115, .11), (1.01, .215), (.85, .215))] for a in A[::-1]], YEL, 40)


def frame():
    """Flat on the floor before it comes: this is where it will be."""
    for s, (w, off) in zip((0, 90, 180, 270), ((9.3, 4.15), (8.3, 4.65), (9.3, 4.15), (8.3, 4.65))):
        with at((0, 0, 0), (0, 0, s)):
            long = w if s in (0, 180) else w - .9
            box((0, -off + .2, .05), (long, .5, .1), BLK, .02, seg=1)
            n = round(long / 1.3)
            for i in range(n):
                x = -long / 2 + (i + .25) * long / n
                plate([(x, -.25), (x + .5, -.25), (x + .78, .25), (x + .28, .25)], .03, YEL, (0, -off + .2, .09), b=.008, seg=1)


MODELS = {"GearLiftFrame": frame, "GearLiftDeck": deck, "GearLiftArrow": arrow, "GearLiftArmA": arm_a, "GearLiftArmB": arm_b, "GearLiftGate": gate, "GearLiftCabin": cabin, "GearLiftLamp": lamp, "GearLiftCable": cable, "GearLiftButton": button}

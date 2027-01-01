"""The baggage tower: a riveted steel tower in the middle of the carousel, a chute that winds around it and four belts."""
import random
from airkit import *  # noqa: F403

R = 5.2                                                     # of the tower
ARMS = [(-90, 25.2, 3), (88, 18.6, 3), (47, 9.3, 2), (-47, 8.6, 2)]         # direction, top of the belt, braces. 0 is the front, 90 the right
BAND = "asteelD:rusty"
SHELL = ("asteelS:shell", "asteelT:shell", "asteelU:shell")      # the plates come from different batches
CHUTE, CHUTEL = "asteelC:shell", "asteelL:tube"
RUST = ("arust:rusted", "arustD:rusted")
START, FALL, END = 42, 13.4, 424                            # where the chute begins, how far it comes down per turn, how many degrees it goes


def chute():
    """Comes out at the front right, goes left around the front and pours onto the lower left belt."""
    z0, ri, ro = 24.9, R + .02, R + 3.1
    steps = 54
    at_ = lambda t, r, z: (r * sin(rad(START - t)), -r * cos(rad(START - t)), z0 - FALL * t / 360 + z)
    # floor and outer wall in one skin: inner edge, floor, wall, rolled lip, back down, underside
    sec = [(ri, .55), (ri + .5, .1), (ro - .55, 0), (ro - .1, .35), (ro, .95), (ro, 2.3), (ro + .12, 2.5), (ro + .32, 2.42), (ro + .32, 2.2), (ro + .16, 2.1), (ro + .16, .3), (ro - .4, -.28), (ri, -.28)]
    bm = bmesh.new()
    rows = [[bm.verts.new(at_(END * i / steps, r, z)) for r, z in sec] for i in range(steps + 1)]
    n = len(sec)
    for a, b in zip(rows, rows[1:]):
        for k in range(n - 1):
            f = bm.faces.new((a[k], a[k + 1], b[k + 1], b[k]))
            f.material_index = 0 if k < 4 else 1 if k in (5, 6, 7, 8) else 2
    bm.faces.new(rows[0][::-1]), bm.faces.new(rows[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, [CHUTEL, CHUTEL, CHUTE], 50)
    for i in range(1, 15):                                  # flanges where the sheets of the chute meet
        t = END * (i - .4) / 14.3
        pts = [at_(t, r, z) for r, z in ((ri, -.34), (ro - .38, -.34), (ro + .22, .24), (ro + .25, 2.15))]
        sweep(pts, .13, BAND, 4, caps=False)
        for z in (.55, 1.1, 1.65):
            p = Vector(at_(t, ro + .22, z))
            with at(p, (0, 0, START - t)):
                stud(.36, 0, 0, .1, CHUTEL)
                stud(-.36, 0, 0, .1, CHUTEL)
    for i in range(9):                                      # brackets that carry it
        t = END * (i + .55) / 9
        p = at_(t, ro - .3, -.3)
        q = at_(t, R, -2.2)
        bar(p, q, .26, BAND)
        with turned(START - t, R, q[2]):
            plank((0, -.02, .1), (.7, .2, .9), BAND, 0)


def belt(a, z, braces):
    """One of the four belts that leave the tower, its far end 12 from the middle."""
    y0, y1, w = -12.0, -R + .6, 2.1
    with turned(a):
        # the hole in the tower it comes out of
        with at((0, -R * .965, z)):
            ringplate([(-2.95, -1.3), (2.95, -1.3), (2.95, 3.4), (-2.95, 3.4)], [(-2.35, -.8), (2.35, -.8), (2.35, 2.85), (-2.35, 2.85)], .9, 1.7, BAND, .1)
            face([(-2.4, -.24, -.9), (2.4, -.24, -.9), (2.4, -.24, 2.9), (-2.4, -.24, 2.9)], INKM)
            studs([(s * 2.65, h) for s in SIDES for h in (-.6, .8, 2.2, 3.1)] + [(x, 3.12) for x in (-1.3, 0, 1.3)], -.8, .13)
            for i in range(5):                              # strips of its curtain
                plank((-1.88 + i * .94, -.42 - .08 * (i % 2), 1.75 + .1 * (i % 2)), (.86, .07, 2.1 - .2 * (i % 2)), RUB if i % 2 else RUBD, 0, (4 + 2 * (i % 3), 0, 0))
        slats(-w + .1, w - .1, y0 + .8, y1, z, 7)
        for y, s in ((y0 + .5, 1),):                        # it turns down around the roller
            with at((0, y + .3, z - .66), (0, 90, 0)):
                lathe([(.72, -w + .1), (.72, w - .1)], RUB, n=12, angle=70)
                for i in range(5):
                    with at((0, 0, 0), (0, 0, 180 + i * 36 - 72)):
                        plank((.72, 0, 0), (.1, .1, 2 * w - .2), RUBD, 0)
        for s in SIDES:
            x = s * (w + .22)
            line = [(y0 + .75, z - 1.3), (y1, z - 1.3), (y1, z + .4), (y0 + .75, z + .4)] + [(y0 + .85 * (1 + cos(rad(b))), z - .45 + .85 * sin(rad(b))) for b in (115, 145, 180, 215, 245)]
            yz(line, x - .22, .44, YEL, .09)
            with side(s * (w + .44), 0, z):
                for i in range(4):
                    y = s * (y0 + .55 + i * 1.72)
                    with at((y + s * .25, 0, -.45), (90, 0, 0)):
                        lathe([(.3, 0), (.3, .08), (.14, .14), (0, .14)], [BAND, BAND, STLL], n=10, angle=35)
                    if i:
                        studs([(y - s * .6, .18), (y - s * .6, -1.08)], 0, .1, BAND)
                plank((s * (y0 + 3.9), -.02, .36), (6.2, .12, .14), YELL, 0)
                plank((s * (y0 + 1.95), -.06, -.75), (.66, .14, 1.3), BAND, 0)
                studs([(s * (y0 + 1.95), -.4), (s * (y0 + 1.95), -1.1)], -.13, .12)
        # the hood where it leaves the tower, with its signal lamp
        for s in SIDES:
            span(*sorted((s * (w - .02), s * (w + .58))), -R - 1.55, -R + .5, z - 1.5, z + .75, YELD, .1)
            with side(s * (w + .58), 0, z):
                studs([(s * (-R - 1.25), h) for h in (-1.15, .4)] + [(s * (-R - .45), h) for h in (-1.15, .4)], 0, .11)
        cage((1.65, -R - .55, z + 3.38), .3, .95)
        # a trestle down to the floor
        yy = y0 + 1.95
        for s in SIDES:
            chunk_ = [(s * (w + .1), yy, z - 1.2), (s * (w + .3), yy, .1)]
            bar(*chunk_, .6, BAND)
            bar((s * (w + .1), yy + 1.7, z - 1.2), (s * (w + .3), yy + 1.7, .1), .44, BAND)
            plank((s * (w + .35), yy, .11), (1.2, 1.1, .24), IRN, 0)
            plank((s * (w + .35), yy + 1.7, .11), (1.0, 1.0, .24), IRN, 0)
            for k in range(int(z // 4)):
                bar((s * (w + .2), yy, 1.6 + k * 4), (s * (w + .2), yy + 1.7, 2.8 + k * 4), .2, BAND)
        for i in range(braces + 1):
            h0 = (z - 1.6) * i / (braces + .6) + .9
            h1 = (z - 1.6) * (i + 1) / (braces + .6) + .5
            bar((-w - .3, yy, h0), (w + .3, yy, h0), .36, BAND)
            if h1 < z - .9:
                k = 1 if i % 2 else -1
                bar((-k * (w + .25), yy, h0), (k * (w + .2), yy, h1), .24, BAND)
        plank((0, yy, z - 1.36), (2 * w + .7, .7, .3), BAND, 0)
        for s in SIDES:                                     # stays back to the tower
            bar((s * (w - .1), yy + 1.2, z - 1.0), (s * (w - .5), -R + .2, z - 3.1), .28, BAND)


def suitcase(c, size, m, turn, trim="ahideBD:hide", tilt=0):
    w, d, h = size
    with at(c, (tilt, 0, turn)):
        box((0, 0, h / 2), (w, d, h), m, .14, seg=1)
        plank((0, 0, h * .55), (w + .05, d + .05, .07), trim, 0)
        for s in SIDES:
            plank((s * w * .27, 0, h / 2), (.16, d + .1, h + .06), trim, 0)
            plank((s * w * .27, -d / 2 - .06, h * .58), (.24, .08, .2), BRS, 0)
        sweep([(-.3, -d / 2, h * .55), (-.25, -d / 2 - .18, h * .6), (.25, -d / 2 - .18, h * .6), (.3, -d / 2, h * .55)], .06, trim, 4)


def baggagetower():
    n = 40
    # foot, shell, head
    lathe([(6.75, 0), (6.75, 1.0), (6.5, 1.3), (5.8, 1.38), (5.8, 1.75), (5.5, 2.0), (R, 2.05)], [SHELL[0], CHUTE, SHELL[2], BAND, BAND, SHELL[1]], n=24, angle=20)
    for i in range(20):
        with turned(i * 18 + 6, 6.15, 1.34):
            with at((0, 0, 0), (-90, 0, 0)):
                stud(0, 0, 0, .17, STLL, 6)
    rings = [1.5, 6.0, 12.6, 17.0, 21.8, 27.0]
    for i, (a, b) in enumerate(zip(rings, rings[1:])):
        for k in range(5):                                  # one plate from seam to seam
            lathe([(R, a), (R, b)], SHELL[(i * 2 + k * (1 + i % 2)) % 3], n=8, angle=40, arc=72, start=k * 72 + i * 31 + 15 - 90)
    for z in rings[1:]:
        lathe([(R, z - .32), (R + .17, z - .26), (R + .17, z + .26), (R, z + .32)], BAND, n=n, angle=35)
        for i in range(20):
            with turned(i * 18 + 4, R + .15, z):
                stud(0, 0, 0, .12, STLL)
    for i, (a, b) in enumerate(zip(rings, rings[1:])):      # upright seams, moved from ring to ring
        for k in range(5):
            with turned(k * 72 + i * 31 + 15, R - .02):
                plank((0, 0, (a + b) / 2), (.42, .16, b - a - .5), BAND, 0)
                m = max(2, int((b - a) / 1.5))
                studs([(0, a + .7 + (b - a - 1.4) * j / (m - 1)) for j in range(m)], -.08, .1)
    dice = random.Random(8)
    for z in rings[1:]:                                     # rust that ran down from the rivets
        for i in range(14):
            a, w, h = i * 360 / 14 + dice.uniform(-9, 9), dice.uniform(.08, .24), dice.uniform(.6, 2.6)
            with turned(a, R + .035, z - .28):
                face([(-w, 0, 0), (-w * .55, 0, -h * .45), (-w * .4, 0, -h), (w * .3, 0, -h * .96), (w * .6, 0, -h * .4), (w, 0, 0)], RUST[i % 2])
    # the lookout: a band of windows under the roof
    lathe([(R, 27.0), (R + .42, 27.3), (R + .5, 27.45), (R + .5, 27.95), (R + .36, 28.1), (R + .06, 28.14)], [STL, BAND, BAND, STLL, STLL], n=n, angle=35)
    lathe([(R - .12, 28.1), (R - .12, 31.3)], "apane:pane", n=20, angle=20)
    for i in range(20):
        with turned(i * 18, R - .02):
            plank((0, .02, 29.7), (.3, .4, 3.3), BAND, 0)
        if i % 3 == 1:
            with turned(i * 18 + 9, R - .2):
                face([(-.62, 0, 30.1), (.1, 0, 31.2), (-.62, 0, 31.2)], "apaneL:pane")
                face([(-.62, -.01, 28.3), (.62, -.01, 30.3), (.62, -.01, 31.0), (-.62, -.01, 29.0)], "apaneL:pane")
    lathe([(R, 29.62), (R + .1, 29.66), (R + .1, 29.86), (R, 29.9)], BAND, n=n, angle=35)
    lathe([(R + .06, 31.2), (R + .4, 31.3), (R + .62, 31.5), (R + .62, 31.95), (R + .4, 32.1), (4.9, 32.28), (3.2, 32.62), (2.2, 32.7), (2.2, 33.05), (1.95, 33.15), (0, 33.2)],
          [BAND, BAND, CHUTE, CHUTE, CHUTE, SHELL[2], SHELL[2], BAND, BAND, SHELL[0]], n=n, angle=30)
    for i in range(10):
        with turned(i * 36 + 10):
            bar((0, -2.3, 32.72), (0, -5.3, 32.3), .22, BAND)
    sweep([(-.9, 0, 33.1), (-.9, 0, 33.75), (.9, 0, 33.75), (.9, 0, 33.1)], .13, BAND, 6)
    for a in (200, 320):                                    # vents on the roof
        with turned(a, 3.6):
            lathe([(.42, 32.4), (.42, 33.1), (.66, 33.15), (.62, 33.35), (0, 33.6)], [BAND, IRN, BAND, BAND], n=10, angle=35)
    chute()
    for a, z, braces in ARMS:
        belt(a, z, braces)
    # where the chute begins
    with turned(START - 8, R * .95, 24.9):
        ringplate([(-2.3, -.7), (2.3, -.7), (2.3, 3.0), (1.3, 3.5), (-1.3, 3.5), (-2.3, 3.0)], [(-1.8, -.2), (1.8, -.2), (1.8, 2.7), (1.05, 3.0), (-1.05, 3.0), (-1.8, 2.7)], .8, 1.6, BAND, .1)
        face([(-1.85, -.3, -.3), (1.85, -.3, -.3), (1.85, -.3, 2.72), (1.05, -.3, 3.05), (-1.05, -.3, 3.05), (-1.85, -.3, 2.72)], INKM)
        studs([(s * 2.05, h) for s in SIDES for h in (.3, 1.4, 2.6)], -.8, .13)
    # a door for the mechanic at the front, a lamp over it, a ladder and a cupboard at the back
    with turned(4, R - .12):
        ringplate([(-1.65, 1.8), (1.65, 1.8), (1.65, 6.9), (-1.65, 6.9)], [(-1.3, 2.1), (1.3, 2.1), (1.3, 6.55), (-1.3, 6.55)], .5, .8, BAND, .08)
        plank((0, .02, 4.1), (2.6, .3, 4.9), BLU, .05)
        plank((0, -.16, 5.2), (1.5, .08, 1.3), BLUD, 0)
        for i in range(4):
            plank((0, -.22, 4.8 + i * .28), (1.3, .08, .1), BAND, 0)
        for h in (2.5, 5.7):
            plank((-1.32, -.25, h), (.26, .22, .6), BAND, 0)
        sweep([(.8, -.1, 3.5), (.8, -.45, 3.5), (.8, -.45, 4.3), (.8, -.1, 4.3)], .08, STLL, 5)
        plank((0, -1.1, 1.42), (3.2, 1.3, .2), BAND, 0)
        plank((0, -1.9, .5), (2.8, .9, 1.0), BAND, .06)
        sweep(curve([(0, -.1, 7.3), (0, -.6, 7.75), (0, -1.1, 7.7)], 3), .1, IRN, 5)
        lathe([(.16, 7.75), (.25, 7.6), (.62, 7.2), (.66, 7.1), (.3, 7.28)], [IRN, IRN, IRN, "acream:chip"], (0, -1.15, 0), n=12, angle=40)
        ball((0, -1.15, 7.14), (.27, .27, .24), "g_warm", n=8)
    with turned(172):
        for s in SIDES:
            bar((s * .75, -R - .55, 1.0), (s * .75, -R - .55, 27.2), .17, YELD)
            for z in (3, 9.5, 15, 20, 26):
                if not 16 < z < 19:
                    bar((s * .75, -R - .55, z), (s * .75, -R + .1, z), .16, BAND)
        for i in range(26):
            bar((-.75, -R - .55, 1.6 + i), (.75, -R - .55, 1.6 + i), .12, BAND)
    with turned(140, R - .2):
        plank((0, -.5, 4.3), (2.0, 1.3, 3.0), GRN, .1)
        plank((0, -1.18, 4.3), (1.6, .08, 2.5), GRND, 0)
        for i in range(3):
            with at((-.4 + i * .4, -1.2, 5.0), (90, 0, 0)):
                lathe([(.13, 0), (.13, .08), (0, .1)], (BRS, STLL, "ared:chip")[i], n=8)
        sweep([(.4, -.5, 5.7), (.4, -.5, 11.4), (.4, .2, 11.9)], .12, BAND, 5)
    # cases on their way
    for a, z, y, size, m, t in ((-47, 8.6, -9.4, (1.9, 1.1, 1.3), "ahideR:hide", 12), (47, 9.3, -8.4, (2.1, 1.2, 1.4), "ahideG:hide", -14), (88, 18.6, -9.2, (1.8, 1.1, 1.3), "ahideT:hide", 20), (-90, 25.2, -8.9, (2.0, 1.2, 1.4), "ahideB:hide", -8)):
        with turned(a):
            suitcase((0, y, z + .06), size, m, t)


MODELS = {"BaggageTower": baggagetower}

"""The sloth temple: a stepped pyramid with a sleeping face whose open mouth is the way in. Hollow: hall, straight ramp, two niches on each
side, the place of the boulder. All sizes come from solids.py, which also writes the collision boxes."""
from junglekit import *  # noqa: F403
from solids import BACK, DEEP, FLOOR, HIGH, HOUSE, NICHES, RAMP0, RAMP1, TIERS, TOP, slope

FA, FAD, FAL, NOSE = "jface:jfacing", "jfaceD:jfacing", "jfaceL:jfacing", "jnose:jslab"
W, HALL, SIDE, MID, UP = 7.15, 14.6, 13.25, 17.1, 23.45            # half the way in, half the hall, its height at the sides and in the middle, the height of the shaft
V = Vector


def head_shape():
    ball = S.ball((0, -12, 18.2), (17.2, 13.3, 15.6))
    cheeks = [S.ball((s * 11.3, -15.5, 11.5), (5.2, 8.0, 11.5)) for s in SIDES]
    snout = S.ball((0, -20.5, 20.3), (8.4, 7.4, 4.9))
    brows = [S.ball((s * 8.2, -20.2, 26.6), (4.6, 2.0, 1.0), (0, s * 20, 0)) for s in SIDES]
    form = S.join(S.join(ball, *cheeks, k=3.0), snout, k=2.6)
    form = S.join(form, *brows, k=2.0)
    patches = [S.ball((s * 9.5, -20.5, 22.9), (6.3, 7.4, 3.15), (0, s * 27, 0)) for s in SIDES]
    form = S.cut(form, *[S.ball((s * 9.1, -24.2, 23.1), (4.9, 3.6, 2.7), (0, s * 23, 0)) for s in SIDES], k=.9)
    lids = [S.ball((s * 8.7, -19.9, 23.2), (3.7, 2.9, 1.9), (0, s * 24, 0)) for s in SIDES]
    form = S.join(form, *lids, k=.3)
    lip = S.path([(8.6, -23.0, 1), (8.7, -23.3, 11), (7.9, -24.3, 15.6), (4.6, -25.6, 18.2), (0, -26.2, 19.0), (-4.6, -25.6, 18.2), (-7.9, -24.3, 15.6), (-8.7, -23.3, 11), (-8.6, -23.0, 1)], [1.5, 1.45, 1.3, 1.1, 1.0, 1.1, 1.3, 1.45, 1.5], .4)
    form = S.join(form, lip, k=.7)

    def combed(p):                                            # combed hair above the forehead
        x, y, z = p.T
        up = np.clip((z - 27.5 + .0 * x) / 3.5, 0, 1)
        return form(p) - .34 * up * np.abs(np.sin(x * .95 + .05 * (z - 27) * np.sign(x))) + .14 * up

    def mouth(p):
        x, y, z = p.T
        arch = z - (18.05 - .035 * x * x)
        d = np.maximum(np.maximum(np.abs(x) - W, arch), 3.4 - z)
        return np.maximum(d, y + 12).astype(np.float32)
    shape = lambda p: np.maximum(combed(p), -mouth(p)).astype(np.float32)
    dark = lambda p: -np.minimum(patches[0](p), patches[1](p)).astype(np.float32)
    light = lambda p: -np.minimum(S.ball((0, -22, 18.6), (7.6, 8, 5.2))(p), S.ball((0, -22, 26.5), (3.1, 9, 5.2))(p)).astype(np.float32)
    return shape, dark, light


def front_y(z):
    for w, y0, y1, z0, z1 in TIERS:
        if z < z1:
            return y0
    return 30


def inner(s, x):
    """Turns a wall that looks to the front so that it stands at x = s * x and looks to the middle. Its own x runs along y."""
    return at((s * x, 0, 0), (0, 0, -90 * s))


def along(s, y0, y1):
    return (-y1, -y0) if s > 0 else (y0, y1)


def stairs_and_front():
    n = 8
    for i in range(n):
        y, z = -32 + 9 / n * i, FLOOR * (i + 1) / n
        cut_ = rnd.uniform(-2.2, 2.2)
        for a, b in ((-7.45, cut_ - .03), (cut_ + .03, 7.45)):
            block(((a + b) / 2, y + .75, z - .5 - rnd.uniform(.03, .06)), (b - a, 1.5, .98), CUT, .1, .03, hide=('bottom', 'back'))
    for s in SIDES:
        block((s * 8.85, -30.6, 1.15), (2.5, 3.0, 2.3), CUT, .2, .08)
        block((s * 8.85, -27.9, 2.0), (2.4, 2.6, 4.0), CUT, .2, .08)
        block((s * 8.85, -25.2, 2.6), (2.6, 3.2, 5.2), CUT, .22, .08)
        with at((s * 19.5, -23.3, 0)):                        # the blocks with the spirals
            block((0, 0, .8), (8.0, 7.5, 1.6), CUT, .2, .08)
            box((0, 0, 4.4), (7.0, 6.6, 6.0), STB, 0, seg=1)
            for xx in SIDES:
                block((xx * 3.0, -2.85, 4.5), (1.3, 1.1, 5.8), CUT, .14, .05, hide=('bottom', 'top', 'back'))
            for xx in SIDES:
                block((xx * 2.0, 0, 7.9), (3.95, 7.6, 1.5), CUT, .22, .08, hide=())
            meander(4.0, STL, .3, c=(0, -3.3, 4.4), flip=s)
            with at((0, 0, 0), (0, 0, 90 * s)):
                meander(4.0, STL, .3, c=(0, -3.5, 4.4), flip=-s)
    box((0, -18, .6), (30, 9.4, 1.2), STB, 0, seg=1)


def tiers(shape):
    hid = lambda y: (lambda x, z: abs(x) < 20 and z < 34 and (abs(x) < 9 and z < 19 or max(float(shape(np.array([[x + o, y, z + u]], np.float32))[0]) for o in (-2.6, 2.6) for u in (-1.4, 1.4)) < -.25))
    for k, (w, y0, y1, z0, z1) in enumerate(TIERS):
        long = (5.6, 5.6, 5.2, 5.2, 4.8, 4.4)[k]
        cap, rows = 1.35, 2 if k < 4 else 1
        for turn, a, b, y, skip in ((0, -w, w, y0, hid(y0)), (90, y0, y1, -w, None), (-90, -y1, -y0, -w, None), (180, -w, w, -y1, None)):
            back = turn == 180
            with at((0, 0, 0), (0, 0, turn)):
                with at((0, y, 0)):
                    pillows(a + .1, b - .1, z0 - (.35 if k else 0), z1 - cap, long * (1.5 if back else 1), 1 if back else rows, CUT, .3, .34, skip, 0)
                    if back:
                        pillows(a, b, z1 - cap, z1, long * 1.5, 1, CUT, .3, .5)
                    else:
                        ledge(a, b, z1 - cap, z1, 1.9, long * .95, CUT, -.42, .24, .07, skip)
        for sx in SIDES:                                      # closes the slit between the stones at the corners
            for y, d in ((y0, 1), (y1, -1)):
                p, q = (sx * (w - .9), y + d * .02), (sx * (w - .02), y + d * .9)
                skin([(((*p, z0 - .3), (*q, z0 - .3), (*q, z1 - .2), (*p, z1 - .2)), V((sx, -d, 0)))], STD)
        nx = TIERS[k + 1] if k < 5 else None                  # what one can stand on
        z = z1 - .12
        if nx:
            w2, a2, b2 = nx[0], nx[1], nx[2]
            for x0, x1, p, q in ((-w, w, y0 + .8, a2 + .3), (-w, w, b2 - .3, y1), (-w, -w2 + .3, a2, b2), (w2 - .3, w, a2, b2)):
                cuts = ((x0, -15.0), (15.0, x1)) if k < 2 and p < 0 and x1 - x0 > 40 else ((x0, x1),)     # not through the mouth and the hall
                skin([(((u, p, z), (v, p, z), (v, q, z), (u, q, z)), Z) for u, v in cuts], STC)
        else:
            skin([(((-w, y0, z), (w, y0, z), (w, y1, z), (-w, y1, z)), Z)], STC)
    for s in SIDES:                                           # carved fields beside the head
        for x, k, size in ((27.5, 0, 4.0), (25.0, 1, 3.9), (21.6, 2, 3.7)):
            w, y0, y1, z0, z1 = TIERS[k]
            meander(size, STL, .34, c=(s * x, y0 - .36, (z0 + z1 - 1.35) / 2 + .05), flip=s)


def house():
    w, y0, y1, z0, z1 = HOUSE
    box((0, (y0 + y1) / 2, (z0 + z1) / 2 - .5), (2 * w - .8, y1 - y0 - .8, z1 - z0 - 1), STB, 0, seg=1)
    for sx in SIDES:
        for y in (y0 + .9, y1 - .9):
            block((sx * (w - .9), y, (z0 + z1 - 1.4) / 2), (1.9, 1.9, z1 - z0 - 1.4), CUT, .25, .08, hide=('bottom', 'top'))
        block((sx * 2.35, y0 + .55, 40.3), (1.1, 1.3, 6.4), CUT, .16, .06, hide=('bottom', 'top', 'back'))
        meander(3.3, STL, .3, c=(sx * 4.9, y0 + .42, 40.6), flip=sx)
        with at((0, (y0 + y1) / 2, 0), (0, 0, 90 * sx)):
            for x in (-2.6, 2.6):
                meander(3.4, STL, .3, c=(x, -w + .42, 40.6), flip=1 if x > 0 else -1)
    with at((0, y1, 0), (0, 0, 180)):
        pillows(-w + 1.7, w - 1.7, z0, z1 - 1.5, 4.6, 2, CUT, .25, .3, None, .4)
    skin([(((-1.9, y0 + .34, 37), (1.9, y0 + .34, 37), (1.9, y0 + .34, 42.6), (-1.9, y0 + .34, 42.6)), V((0, -1, 0)))], DARKH)
    block((0, y0 + .5, 43.2), (6.2, 1.4, 1.3), CUT, .18, .06)
    block((0, y0 + .35, 37.35), (4.4, 1.6, .7), CUT, .14, .05)
    for turn, a, b, y in ((0, -w - .3, w + .3, y0 - .3), (90, y0 - .3, y1 + .3, -w - .3), (-90, -y1 - .3, -y0 + .3, -w - .3), (180, -w - .3, w + .3, -y1 - .3)):
        with at((0, 0, 0), (0, 0, turn)):
            with at((0, y, 0)):
                ledge(a, b, z1 - 1.5, z1, 1.9, 4.2, CUT, 0, .24, .06)
    skin([(((-w, y0, z1 - .15), (w, y0, z1 - .15), (w, y1, z1 - .15), (-w, y1, z1 - .15)), Z)], MO)
    for i, (y, z) in enumerate(((5.4, 36.9), (3.4, 36.0), (1.6, 34.6), (-.6, 33.4), (-3.2, 32.6))):      # the stair from the house down to the forehead
        block((0, y, z), (4.3 - .1 * i, 2.5, 1.7), CUT, .2, .09, (0, 0, 2 * (-1) ** i))


def inside():
    dark = (STD, STD, STB)
    with at((0, 0, FLOOR - .2), (-90, 0, 0)):                # floors: a wall laid on its back
        pillows(-W, W, -23.2, -13.9, 4.6, 2, CUT, .16, .13)
        pillows(-HALL, HALL, -14, RAMP0, 5.2, 2, CUT, .16, .13)
        # nothing may stand above 4.0
    a = math.degrees(math.atan2(TOP - FLOOR, RAMP1 - RAMP0))
    with at((0, RAMP0, FLOOR - .2), (-90 + a, 0, 0)):
        pillows(-W, W, 0, math.hypot(TOP - FLOOR, RAMP1 - RAMP0), 4.8, 7, CUT, .16, .12)
    with at((0, 0, TOP - .2), (-90, 0, 0)):
        pillows(-W, W, RAMP1, BACK, 4.8, 3, CUT, .16, .13)
    F_, B_, UPW = V((0, -1, 0)), V((0, 1, 0)), Z
    q = lambda x0, x1, y0, y1, z: ((x0, y0, z), (x1, y0, z), (x1, y1, z), (x0, y1, z))
    for s in SIDES:
        skin([(((s * 8.3, -22.3, FLOOR - .6), (s * 8.3, -13.8, FLOOR - .6), (s * 8.3, -13.8, 8), (s * 8.3, -22.3, 8)), V((-s, 0, 0)))], FA)      # behind the foot of the cheek
        skin([(((s * 6.9, -23.4, FLOOR - .12), (s * 8.4, -23.4, FLOOR - .12), (s * 8.4, -13.7, FLOOR - .12), (s * 6.9, -13.7, FLOOR - .12)), Z)], ST)
        skin([(((s * 7.05, RAMP0 + .12, FLOOR - .4), (s * 9, RAMP0 + .12, FLOOR - .4), (s * 9, RAMP0 + .12, SIDE), (s * 7.05, RAMP0 + .12, SIDE)), F_)], STD)      # behind the corner at the ramp
        skin([(((s * 7.55, RAMP0 - .3, FLOOR - .4), (s * 7.55, .38, FLOOR - .4), (s * 7.55, .38, SIDE), (s * 7.55, RAMP0 - .3, SIDE)), V((-s, 0, 0)))], STD)
        with inner(s, HALL):
            l, h = along(s, -14, RAMP0)
            pillows(l, h, FLOOR - .3, SIDE, 4.2, 3, dark, .22, .3)
        x0, x1 = sorted((s * W, s * HALL))
        with at((0, -14, 0), (0, 0, 180)):                    # the wall around the mouth, seen from the hall
            pillows(-x1, -x0, FLOOR - .3, SIDE, 4.0, 3, dark, .22, .28)
        with at((0, RAMP0, 0)):
            pillows(x0, x1, FLOOR - .3, SIDE, 4.0, 3, dark, .22, .3)
        skin([(q(x0, x1, -14, RAMP0, SIDE), -Z), (((s * W, -14, SIDE), (s * W, RAMP0, SIDE), (s * W, RAMP0, MID), (s * W, -14, MID)), V((-s, 0, 0)))], STB)
        with inner(s, W + .05):                               # the walls of the shaft
            ys = [RAMP0, NICHES[0][0], NICHES[0][1], NICHES[1][0], NICHES[1][1], BACK]
            for i, (a_, b_) in enumerate(zip(ys, ys[1:])):
                l, h = along(s, a_, b_)
                f = slope((a_ + b_) / 2)
                if i % 2:
                    pillows(l, h, f + HIGH, UP, 5, 1, dark, .25, .0)
                else:
                    pillows(l, h, min(slope(a_), slope(b_)) - .4, UP, 4.4, 2 if h - l < 6 else 3, dark, .22, .07)
        for a_, b_ in NICHES:                                 # the niches
            f = slope((a_ + b_) / 2)
            t, X0, X1 = f + HIGH, s * (W - .05), s * DEEP
            skin([(q(X0, X1, a_, b_, f), Z), (q(X0, X1, a_, b_, t), -Z),
                  (((X1, a_, f), (X1, b_, f), (X1, b_, t), (X1, a_, t)), V((-s, 0, 0))), (((X0, a_, f), (X1, a_, f), (X1, a_, t), (X0, a_, t)), B_), (((X0, b_, f), (X1, b_, f), (X1, b_, t), (X0, b_, t)), F_),
                  (((X0, a_, slope(a_) - .4), (X0, b_, slope(a_) - .4), (X0, b_, f), (X0, a_, f)), V((-s, 0, 0))), (((X0, a_, f), (X0, b_, f), (X0, b_, slope(b_)), (X0, (a_ + b_) / 2, f)), V((s, 0, 0)))], STC)
            skin([(((s * 7.08, a_ - .03, slope(a_) - .5), (s * 8.6, a_ - .03, slope(a_) - .5), (s * 8.6, a_ - .03, t), (s * 7.08, a_ - .03, t)), F_)], STD)      # no slit beside the niche
            with inner(s, DEEP - .02):                        # a friendly mark says that it is safe in here
                l, h = along(s, a_, b_)
                meander(2.6, "jmint:jslab", .14, c=((l + h) / 2, 0, f + 4.4), flip=s)
        with at((s * (HALL - .08), -8, 9.2)):                 # two lights in the hall, in the wall
            lathe([(0, -.9), (.3, -.6), (.42, .1), (.3, .12)], STD, n=7, angle=40)
            bulb((0, 0, .32), .36, "g_fire")
    skin([(q(-W, W, -14, RAMP0, MID), -Z), (q(-W, W, RAMP0, BACK, UP), -Z), (((-W, RAMP0, MID), (W, RAMP0, MID), (W, RAMP0, UP), (-W, RAMP0, UP)), B_),
          (((-W, -14, MID), (W, -14, MID), (W, -14, 18.3), (-W, -14, 18.3)), F_)], STB)
    skin([(((s * W, -17.0, FLOOR - .2), (s * W, -14, FLOOR - .2), (s * W, -14, MID), (s * W, -17.0, MID)), V((-s, 0, 0))) for s in SIDES] + [(((-W, -18.0, MID), (W, -18.0, MID), (W, -14, MID), (-W, -14, MID)), -Z)], STD)
    with at((0, BACK, 0)):
        pillows(-W, W, TOP - .3, UP, 4.8, 3, dark, .25, .16)


def face_(shape, dark, light):
    moss = up_moss(shape, .78, .42, 3.4, 5, lambda p: np.where(p[:, 2] > 29.5 - .05 * p[:, 0] ** 2, .25, -.7) + np.clip((np.abs(p[:, 0]) - 9.5) * .035, -.1, .3))
    hide = lambda m: m[2] > .06 and not (m[1] > front_y(m[2]) + .9 and (abs(m[0]) > 7.7 or m[2] > 18.4)) and not (m[1] > -15.2 and abs(m[0]) < 7.7 and m[2] < 18.4) and not (m[2] < 3.6 and abs(m[0]) < 7)
    one_ = lambda f, m: f(np.array([m], np.float32))[0] > 0

    def tone(m):
        if one_(dark, m) and m[1] < -14:
            return FAD
        if one_(moss, m) and m[1] > -24.6:
            return MO
        if one_(light, m):
            return FAL
        return FA if m[2] < 31 else ST
    S.sculpt(shape, (-17.8, -28.6, 0), (17.8, 2.6, 34.6), FA, 4300, 132, keep=hide, tone=tone, lines=(dark,))
    nose = S.join(S.ball((0, -27.0, 23.2), (4.2, 2.3, 2.3)), S.ball((0, -26.8, 21.4), (2.0, 1.8, 1.7)), *[S.ball((s * 2.2, -27.6, 22.6), (2.0, 1.7, 1.8)) for s in SIDES], k=.8)
    nose = S.cut(nose, *[S.ball((s * 2.05, -29.65, 22.0), (.85, 1.3, .72), (0, s * 22, 0)) for s in SIDES], k=.25)
    S.sculpt(nose, (-5.2, -30.4, 19.0), (5.2, -24, 26.2), NOSE, 420, 60)

    def on(x, z, lift=.0):
        """The point of the face in front of x, z."""
        y = -33.
        for _ in range(60):
            d = float(shape(np.array([[x, y, z]], np.float32))[0])
            if d < .03:
                break
            y += max(.03, d * .8)
            if y > 8:
                return None
        return V((x, y - lift, z))
    for s in SIDES:                                           # the line of the closed eye, hanging, and a fold above it
        pts = [on(s * (8.7 + 3.9 * k), 22.9 - 1.35 * k - 1.15 * (1 - k * k) + .0, .05) for k in (-1, -.6, -.2, .2, .6, 1)]
        sweep([p for p in pts if p], [.07, .22, .28, .28, .22, .07], NOSE, 4)
        pts = [on(s * (8.7 + 3.7 * k), 24.4 - 1.35 * k + .45 * (1 - k * k), -.02) for k in (-1, -.3, .4, 1)]
        sweep([p for p in pts if p], [.05, .15, .15, .05], NOSE, 3)
    for line, r in (([(0, 20.3), (.05, 19.8), (-.05, 19.3)], .17), ([(3.4, 29.6), (3.0, 28.4), (3.5, 27.2), (3.1, 26.2)], .1), ([(-5.0, 31.0), (-5.6, 29.9), (-5.1, 29.2), (-5.8, 28.4)], .1), ([(12.0, 16.2), (11.3, 15.0), (11.8, 13.8), (11.0, 12.6), (11.3, 11.2)], .11), ([(-13.2, 19.0), (-12.2, 17.6), (-12.6, 16.2)], .1), ([(-10.6, 9.0), (-11.6, 7.6), (-11.0, 6.0)], .1)):
        pts = [on(x, z, .0) for x, z in line]                 # cracks
        sweep([p for p in pts if p], [r * .4] + [r] * (len(line) - 2) + [r * .3], FAD, 3)
    for x, s in ((-4.6, .8), (-2.5, 1.0), (-.1, .9), (2.4, 1.05), (4.7, .8)):      # round worn teeth
        z = 18.05 - .035 * x * x
        with at((x, -25.0 + .035 * x * x, z + .15), (180, 0, x * -2)):
            lathe([(.72 * s, 0), (.7 * s, .6 * s), (.44 * s, 1.12 * s), (0, 1.3 * s)], "jtooth:jsmooth", n=7, angle=75)
    for s in SIDES:                                           # door stones at both sides of the mouth
        for z, h, d in ((5.3, 2.5, 1.7), (7.9, 2.6, 1.5), (10.5, 2.5, 1.7), (13.0, 2.4, 1.5)):
            p = on(s * 8.7, z)
            block((s * 8.35, p.y + d * .32, z), (2.2, d, h - .06), (FA, FAL, FA), .2, .06, hide=('bottom', 'back'))
    return on


def jungle_over_it(on):
    def over(pts):
        """Points of a root: (x, z) lie on the face, (x, y, z) are free."""
        return [p if len(p) == 3 else tuple(on(*p) or (p[0], front_y(p[1]) - .6, p[1])) for p in pts]
    for s in SIDES:
        root(over([(s * 4.6, -3, 31.0), (s * 7.0, 32.4), (s * 10.6, 30.4), (s * 12.3, 27.2), (s * 14.9, 24.0), (s * 14.6, 20.2), (s * 16.0, 16.0), (s * 14.4, -21.8, 11.6), (s * 15.4, -24.2, 7.4), (s * 13.2, -26.6, 3.4), (s * 12.6, -29.6, .1)]), .95, 2.0, BK, 6, 3)
        root(over([(s * 14.7, 21.5), (s * 17.6, -14.2, 17.6), (s * 18.9, -17.8, 12.6), (s * 23.4, -18.6, 10.2), (s * 24.9, -21.6, 6.6), (s * 28.4, -22.8, 3.8), (s * 28.4, -26.4, 1.0), (s * 30.0, -28.0, .1)]), .85, 1.4, BKL, 5, 2)
        root(over([(s * 15.3, 14.8), (s * 17.2, -22.6, 9.6), (s * 16.0, -27.2, 5.6), (s * 17.6, -28.2, 2.4), (s * 16.8, -30.6, .1)]), .55, .8, BKD, 5, 2)
        root([(s * 14, 1, 33.0), (s * 16.9, -.9, 32.2), (s * 17.6, -2.2, 27.2), (s * 20.9, -4.2, 26.3), (s * 21.6, -6.0, 21), (s * 25.3, -8.2, 19.8), (s * 26.2, -11.2, 14.6), (s * 29.6, -13.4, 13.3), (s * 30.4, -16.4, 8.6), (s * 33, -19, 6.8)], .45, .6, BK, 5, 2)
        for x, l, k in ((3.6, 3.2, 6), (8.2, 3.2, 6), (12.6, 2.9, 5)):       # a crown of green on the head
            p = on(s * x, 33.1 - .09 * x * x) or V((s * x, -3, 32.5))
            bush(tuple(p + V((0, 1.2, .3))), l * 1.35, k, l * .56)
        for x, y, z, l, k in ((32.0, -18.2, 6.5, 4.3, 7), (21.6, -17.6, 6.5, 3.6, 6), (28.2, -13.3, 13, 4.3, 7), (19.0, -12.9, 13, 3.2, 5), (23.8, -8.2, 19.5, 4.2, 7), (19.5, -3.3, 26, 3.9, 7), (14.4, 1.6, 32, 3.9, 6), (10.7, 5.0, 37, 3.5, 6), (33, 6, 6.5, 3.4, 5), (28.6, 14, 13, 3.4, 5), (24, 22, 19.5, 3.4, 5), (13.0, 23.6, 32, 3.3, 5)):
            bush((s * min(x, 28.6), y, z), l * 1.95 * rnd.uniform(.9, 1.1), k, l * .86, (LF, LFL, LFD) if rnd.random() < .6 else (LF, LFD))
        for x0, x1, k, d in ((24.5, 34.6, 0, 2.6), (20.5, 30, 1, 3.0), (17.5, 22.5, 2, 2.6), (15, 21, 3, 3.0), (9, 16, 4, 2.4), (4.2, 12, 5, 2.2)):
            w, y0, y1, z0, z1 = TIERS[k]
            a, b = sorted((s * x0, s * x1))
            fringe((a, y0 - .45, z1), (b, y0 - .45, z1), 2.2, d, rnd.choice((MO, MOL)), 6, .14, (0, -1, 0))
            ya, yb = y0 + 3 + 3 * (k % 3), y0 + 14 + 2 * (k % 3)
            if k < 5:
                p, q = ((s * (w + .45), ya, z1), (s * (w + .45), yb, z1))
                fringe(p, q, 2.0, d, MO, 5, .14, (s, 0, 0))
        fringe((s * 19.5 - 3.9, -27.15, 8.65), (s * 19.5 + 2.5, -27.15, 8.65), 2.2, 1.7, MO, 6, .1, (0, -1, 0))
        bush((s * 21.6, -23, 8.6), 5.2, 6)
        bush((s * 12.4, -24.6, 1.0), 5.0, 7), bush((s * 29.0, -23.2, 0), 6.3, 8), rosette((s * 12.2, -29.2, 0), 8, 3.9, 1.9, (LF, LFD, LFL))
        bromeliad((s * 26.0, -27.6, 0), 4.3, 10)
        for line, n in (([(s * 17.3, -2.2, 31.6), (s * 17.6, -5.8, 27.6), (s * 17.0, -6.6, 23), (s * 17.9, -10.9, 19.4), (s * 17.5, -11.4, 15)], 15), ([(s * 28.4, -15.6, 13), (s * 28.9, -15.9, 9.4), (s * 28.3, -19, 7)], 8), ([(s * 24.5, -10.9, 19.2), (s * 25, -11, 15.8), (s * 24.4, -13.6, 13.2)], 8)):
            creeper(line, n, 1.55, .15, out=(0, -1, .1), fine=2)
        creeper([tuple(p - V((0, .15, 0))) for p in (on(s * 11.4, 30.4), on(s * 13.2, 28.2), on(s * 13.9, 25.0), on(s * 14.6, 21.5), on(s * 13.9, 17.5)) if p], 13, 1.5, .14, out=(s * .3, -1, .1), fine=2)
    for x, y, l in ((-5.6, 9.4, 3.0), (2.4, 9.0, 2.6), (6.4, 16, 2.8), (-4.6, 17, 2.6)):
        bush((x, y, 46.0), l * 1.7, 6, l * .76)
    fringe((-7.6, 6.65, 46.4), (-1.5, 6.65, 46.4), 2.2, 2.4, MO, 6, .12, (0, -1, 0))
    fringe((2.6, 6.65, 46.4), (8.0, 6.65, 46.4), 2.2, 1.9, MOL, 6, .12, (0, -1, 0))
    for a, b, k in ((28, 12, 0), (4, -16, 0), (-24, -33, 0), (20, 6, 1), (-6, -24, 1), (20, 2, 2), (-10, -22, 2), (14, -4, 3), (8, -10, 4)):      # the back
        w, y0, y1, z0, z1 = TIERS[k]
        fringe((a, y1 + .4, z1), (b, y1 + .4, z1), 2.0, 2.8, MO, 7, .14, (0, 1, 0))

    for x, k, l in ((-20, 0, 4.8), (14, 1, 5.4), (-17, 2, 5.2), (9, 4, 5.2)):
        bush((x, TIERS[k][2] - 2.6, TIERS[k][4]), l, 5, l * .44)


def slothtemple():
    shape, dark, light = head_shape()
    stairs_and_front(), tiers(shape), house(), inside()
    jungle_over_it(face_(shape, dark, light))


MODELS = {"SlothTemple": slothtemple}

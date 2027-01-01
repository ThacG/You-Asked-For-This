"""The moon base: dome, glass tunnel, air lock, solar panel, radar and drill."""
from moonkit import *  # noqa: F403
from ship import cargo, flatstripes, hazard


def arch_path(w, h, r, n=5, y=0.):
    """A door outline from the left foot over the top to the right foot, seen from the front."""
    a = w / 2
    pts = [(-a, 0)] + [(-a + r - r * cos(rad(90 * k / n)), h - r + r * sin(rad(90 * k / n))) for k in range(n + 1)]
    pts += [(a - r + r * sin(rad(90 * k / n)), h - r + r * cos(rad(90 * k / n))) for k in range(n + 1)] + [(a, 0)]
    return [(x, y, z) for x, z in pts]


def ribbed(w, h, r, t, y0, y1, m, b=.12, n=5):
    """The same with soft edges."""
    p = lambda g: arch_path(w + 2 * g, h + g, r + g, n)
    sh = lambda g, y: [(x, y, z) for x, _, z in p(g)]
    rings = [sh(0, y1 - b), sh(0, y0 + b), sh(b, y0), sh(t - b, y0), sh(t, y0 + b), sh(t, y1 - b), sh(t - b, y1), sh(b, y1), sh(0, y1 - b)]
    grid(rings, m, 50)


# The dome ----------------------------------------------------------------------------------------------------

def basedome():
    mid = (-.86, -.42, .42, .86)
    prof = [(20.9, 10.0, 0.0), (20.95, 10.0, .3), (20.8, 10.0, 2.0), (20.3, 9.9, 2.4), (20.25, 9.9, 3.4), (20.1, 9.9, 3.6), (19.95, 9.9, 9.2), (19.3, 10.1, 11.3), (18.0, 10.4, 13.4),
            (16.0, 10.4, 15.4), (13.2, 9.8, 17.1), (9.8, 8.6, 18.5), (6.2, 6.0, 19.4)]
    rows = [squircle(a, r, z, 5, mid) for a, r, z in prof]
    side = len(rows[0]) // 4
    def look(i, j):
        s, k = divmod(j, side)
        if i < 3:
            return DARK if i < 2 else DARKL
        if i == 3 or i == 4:
            return ORANGE
        return CREAM
    # the door is cut out in front, windows are cut out left, right and behind
    door = lambda i, j: j // side == 0 and j % side == 2 and i < 6
    grid(rows, look, 34, True, skip=lambda i, j: door(i, j))
    # seams: rings and ribs of the panels
    for k in (6, 8, 9, 10, 11):
        sweep([(x * 1.002, y * 1.002, z + .02) for x, y, z in rows[k]], .12, CREAMD, 3, closed=True, angle=80)
    for j in range(0, side * 4):
        s, k = divmod(j, side)
        if k in (0, 5, 7):
            sweep([(x * 1.002, y * 1.002, z + .02) for x, y, z in (rows[i][j] for i in range(6, len(rows)))], .12, CREAMD, 3, caps=False, angle=80)
    for i, row in ((5, rows[5]), (7, rows[7]), (9, rows[9])):
        for j in range(0, len(row)):
            p, q = Vector(row[j]), Vector(row[(j + 1) % len(row)])
            if i == 5 and j // side == 0 and j % side in (1, 2, 3):
                continue
            c = p.lerp(q, .5)
            up = Vector(rows[i + 1][j]) - p
            n_ = (q - p).cross(up).normalized()
            a_ = math.degrees(math.atan2(n_.x, -n_.y))
            with at(tuple(c + up.normalized() * .55 + n_ * .02), (-math.degrees(math.asin(max(-1, min(1, n_.z)))), 0, a_)):
                stud(0, 0, 0, .2, IRONSD)
    # window bands: warm glass in a dark frame, left, right, behind and beside the door
    def pane(w, z0, z1, bars):
        lean = math.degrees(math.atan2(.15, 5.6))
        with at((0, -20.3, 0), (-lean, 0, 0)):
            pts = soft([(-w / 2, 0, z0), (w / 2, 0, z0), (w / 2, 0, z1), (-w / 2, 0, z1)], 1.1, 3, True)
            face([(x, -.02, z) for x, _, z in pts], "g_warm")
            sweep(pts, .34, DARK, 5, closed=True, angle=50)
            for x in bars:
                plank((x, -.1, (z0 + z1) / 2), (.3, .3, z1 - z0), DARKL, 0)
            for x, zz, ww in ((-w * .28, .9, w * .3), (w * .2, .6, w * .4)):         # shelves and boxes behind the glass, as shadows
                plank((x, -.06, z0 + zz / 2 + .1), (ww * .5, .04, zz), "mwarmD:coat", 0)
                plank((x + ww * .32, -.06, z0 + zz * .8), (ww * .25, .04, zz * 1.4), "mwarmD:coat", 0)
    for a, w, bars in ((90, 15, (-3.8, 0, 3.8)), (-90, 15, (-3.8, 0, 3.8)), (180, 15, (-3.8, 0, 3.8))):
        with at((0, 0, 0), (0, 0, a)):
            pane(w, 4.2, 9.2, bars)
    for s in SIDES:
        with at((s * 9.3, 0, 0)):
            pane(7.4, 4.1, 9.3, (0,))
    # the porch: orange frame round an opening of 6.6 by 8.8
    ribbed(6.7, 8.8, 1.0, .75, -21.9, -20.6, ORANGE, .14, 3)
    ribbed(8.1, 9.5, 1.5, .85, -21.4, -18.8, DARK, .14, 3)
    ribbed(6.6, 8.8, .9, 1.0, -20.9, -15.0, "mwarm:coat", .08, 3)
    plank((0, -18.4, .14), (6.8, 6.9, .3), DARKL, .06)
    flatstripes(-3.2, 3.2, -21.9, -21.0, .31, 6)
    plank((0, -21.95, 9.25), (2.6, .2, .36), "g_warm", 0)
    for s in SIDES:
        for z in (1.0, 4.4, 7.4):
            stud(s * 3.72, -21.92, z, .2)
        cyl((s * 6.0, -20.9, 2.6), .42, .5, BRASSM, (90, 0, 0), .08, 8)
    for a in (0, 90, 180, 270):                              # warm slits in the ring wall
        with at((0, 0, 0), (0, 0, a)):
            for x in ((-9.5, 9.5) if a == 0 else (-6, 6)):
                plank((x, -20.95, 1.15), (3.0, .3, .8), DARK, .06)
                plank((x, -21.08, 1.15), (2.4, .12, .42), "g_warm", 0)
    # feet in the corners
    for sx in SIDES:
        for sy in SIDES:
            with at((sx * 17.75, sy * 17.75, 0), (0, 0, {(-1, -1): -45, (1, -1): 45, (1, 1): 135, (-1, 1): 225}[(sx, sy)])):
                plank((0, 0, 1.3), (4.4, 1.5, 2.6), DARKL, .3)
                stud(-1.4, -.78, 1.6, .28)
                stud(1.4, -.78, 1.6, .28)
    # vent on top
    lathe([(6.6, 19.05), (6.7, 19.5), (5.7, 19.85), (5.2, 19.9), (4.6, 20.2), (4.6, 20.5), (3.2, 20.5)], [DARKL, DARKL, DARK, BRASSM, BRASSM, DARK], n=24, angle=35)
    lathe([(3.3, 20.2), (3.3, 21.2), (3.9, 21.3), (3.9, 21.6), (2.4, 21.95), (0, 22.0)], [DARK, BRASSM, BRASSM, DARKL, DARKL], n=16, angle=35)
    for i in range(8):
        with around(i * 45, 3.35, 20.75):
            plank((0, 0, 0), (.5, .4, .95), BRASSM, 0)
    for i in range(4):
        with around(i * 90 + 45, 5.5, 19.8, 45):
            plank((0, -.05, 0), (1.3, .3, .5), "g_warm", 0)
    # inside: a room of 32 by 32 with ribs and a round ceiling
    inner = [(15.85, 5.5, .02), (15.85, 5.5, 1.1), (15.85, 5.5, 8.2), (15.2, 5.6, 9.9), (13.7, 5.6, 11.1), (11.5, 5.6, 11.7), (4.0, 3.9, 11.95)]
    irows = [squircle(a, r, z, 3, mid=(-.33, .33)) for a, r, z in inner]
    s4 = len(irows[0]) // 4
    grid(irows, lambda i, j: DARKL if i == 0 else "mwarmL:coat" if i < 3 else CREAMD, 34, True, skip=lambda i, j: i < 3 and j // s4 == 0 and j % s4 == 1, inside=True)
    # the wall over and beside the door inside
    q = irows[2]
    for (x0, x1) in ((-3.45, -3.3), (3.3, 3.45)):
        pass
    face([(3.45, -15.84, 8.75), (-3.45, -15.84, 8.75), (-3.45, -15.6, 9.0), (3.45, -15.6, 9.0)], "mwarmL:coat")
    face([(x, y, z) for x, y, z in ringat(4.05, 11.94, range(0, 360, 30))][::-1], DARK)
    lathe([(0, 11.7), (2.7, 11.72)], "g_warm", n=12, inside=True)
    lathe([(2.7, 11.74), (3.3, 11.6), (3.4, 11.95)], BRASSM, n=12, inside=False, angle=40)
    face([(-15.85, -15.85, .06), (15.85, -15.85, .06), (15.85, 15.85, .06), (-15.85, 15.85, .06)], "mtile:coat")
    for k in (-8, 0, 8):
        plank((k, 0, .08), (.18, 31, .06), DARKL, 0)
        plank((0, k, .08), (31, .18, .06), DARKL, 0)
    for a in (90, 180, 270):
        with at((0, 0, 0), (0, 0, a)):                      # looks into the room from the wall: front of the wall is at local y -15.85, seen from inside
            for x in (-9.5, 9.5):
                plank((x, -15.7, 4.6), (.8, .5, 9.0), ORANGE, .1)
            plank((0, -15.72, 6.2), (9.0, .3, 3.0), DARK, .1)
            plank((0, -15.54, 6.2), (8.4, .1, 2.4), "g_warm", 0)
            plank((0, -15.6, 2.6), (16, .3, .3), DARKL, 0)


# Tunnel and air lock ---------------------------------------------------------------------------------------------

def glasstunnel():
    W, H, R, N = 8.5, 9.2, 2.6, 5
    outline = lambda g, y: [(x, y, z) for x, _, z in arch_path(W + 2 * g, H + g, R + g, N)]
    ys = (-11.95, -5.95, 0, 5.95, 11.95)
    for k, y in enumerate(ys):
        end = k in (0, 4)
        a, b = (y, y + 1.5) if k == 0 else (y - 1.5, y) if k == 4 else (y - .55, y + .55)
        ribbed(W, H, R, .72 if end else .55, a, b, CREAM, .13, N)
        for s in SIDES:
            plank((s * 4.62, (a + b) / 2, 1.0), (.76, (b - a) + .24, 2.0), DARKL, .12)
            if end:
                with at((s * 5.0, (a + b) / 2, 0), (0, 0, 90 * s)):
                    stud(0, .02, 3.2, .2, BRASSM)
                    stud(0, .02, 5.0, .2, BRASSM)
    for s in SIDES:                                          # an orange inner frame at both mouths
        ribbed(W - .5, H - .25, R - .2, .3, s * 11.1 - .85, s * 11.1 + .85, ORANGE, .06, N)
        for x in SIDES:
            plank((x * 4.55, s * 11.98, 4.0), (.4, .1, .4), BRASSM, 0)
        plank((0, s * 11.96, 9.56), (1.8, .16, .3), "g_warm", 0)
    for a, b in zip(ys, ys[1:]):
        lo, hi = (a + 1.5 if a == ys[0] else a + .55), (b - 1.5 if b == ys[-1] else b - .55)
        path = outline(.24, 0)
        rows = [[(x, y, max(z, 1.4)) for x, _, z in path] for y in (hi, lo)]
        grid(rows, "glass", 50)
        grid([[(x * .985, y, z - .05) for x, y, z in r] for r in rows][::-1], "glass", 50)
        for s in SIDES:                                      # foot rail, sill and one bar along the glass
            plank((s * 4.6, (lo + hi) / 2, .75), (.72, hi - lo + .1, 1.5), DARK, .08)
            plank((s * 4.58, (lo + hi) / 2, 1.6), (.5, hi - lo + .1, .26), ORANGE, 0)
            plank((s * 4.98, (lo + hi) / 2, .85), (.1, 1.7, .4), "g_warm", 0)
            plank((s * 4.5, (lo + hi) / 2, 5.2), (.22, hi - lo + .1, .22), CREAMD, 0)
        plank((0, (lo + hi) / 2, 9.47), (.5, hi - lo + .1, .3), CREAMD, 0)
    plank((0, 0, .13), (8.5, 23.9, .26), DARKL, 0)
    for y in between(-9, 9, 4):
        plank((0, y, .28), (7.0, .24, .08), DARK, 0)
    for s in SIDES:
        plank((s * 3.9, 0, .29), (.2, 21, .08), YELM, 0)


def airlock():
    inner, outer = (lambda g, y: [(x, y, z) for x, _, z in arch_path(7.9 + 2 * g, 8.95 + g, 1.5 + g, 4)]), (lambda g, y: [(x, y, z) for x, _, z in arch_path(11.7 - 2 * g, 10.1 - g, 2.5 - g, 4)])
    grid([inner(0, 3.7), outer(.35, 3.7), outer(0, 3.35), outer(0, .12), outer(.14, 0), outer(0, -.12), outer(0, -3.35), outer(.35, -3.7), inner(0, -3.7)][::-1], CREAM, 34)      # one thick block
    for s in SIDES:                                                             # seams in front and behind
        for x in SIDES:
            plank((x * 4.92, s * 3.71, 6.1), (1.4, .06, .12), CREAMD, 0)
        plank((0, s * 3.71, 9.65), (.12, .06, .8), CREAMD, 0)
    for s in SIDES:
        plank((s * 4.95, 0, .9), (2.05, 7.95, 1.8), DARKL, .28)
        for y in (-3.99, 3.99):
            with at((s * 5.0, y, 0), (0, 0, 0 if y < 0 else 180)):
                stud(.5, 0, .9, .22)
                stud(-.5, 0, .9, .22)
        ribbed(7.2, 8.8, 1.3, .62, s * 3.55 - .38, s * 3.55 + .38, ORANGE, .1, 4)
        with at((0, s * 3.72, 0), (0, 0, 0 if s < 0 else 180)):
            for x in SIDES:
                for z in (3.4, 6.8):
                    stud(x * 4.85, 0, z, .24, BRASSM)
                stud(x * 3.6, 0, 9.3, .24, BRASSM)
            plank((0, -.35, 9.12), (2.0, .16, .34), "g_warm", 0)
        plank((s * 3.42, 0, 4.4), (.42, .5, 8.4), DARK, .06)                        # the door leaves, slid into the wall
        plank((s * 3.58, 0, 4.2), (.1, 5.4, .3), DARKL, 0)
        lathe([(.8, 9.95), (.8, 10.12), (.62, 10.18)], BRASSM, (s * 3.2, 0, 0), n=12, angle=40)
        lathe([(.56, 10.1), (.58, 10.55), (.36, 10.82), (0, 10.9)], "g_warm", (s * 3.2, 0, 0), n=12, angle=80)
        for a in (0, 90):
            with at((s * 3.2, 0, 0), (0, 0, a)):
                sweep([(-.68, 0, 10.1), (-.66, 0, 10.62), (-.36, 0, 10.93), (.36, 0, 10.93), (.66, 0, 10.62), (.68, 0, 10.1)], .07, BRASSM, 4, caps=False)
    plank((0, 0, .15), (7.4, 7.9, .3), DARKL, .06)
    for y in (-2.0, -.9, .2, 1.3, 2.4):
        plank((0, y, .31), (5.6, .22, .06), DARK, 0)
    flatstripes(-3.3, 3.3, -3.9, -3.15, .32, 7)
    flatstripes(-3.3, 3.3, 3.15, 3.9, .32, 7)
    with at((5.62, -.4, 4.9), (0, 0, 90)):
        cyl((0, .15, 0), .8, .5, DARKL, (90, 0, 0), .08, 10)
        handwheel(1.05, .14, spokes=6)
    tubeline([(5.7, 2.4, 1.6), (5.95, 2.4, 2.2), (5.95, 2.4, 7.2), (5.72, 2.4, 7.9)], .17, DARK, 6, .6, 2)
    tubeline([(-5.75, -1.6, 1.6), (-5.92, -1.6, 2.2), (-5.92, -1.6, 7.0), (-5.6, .6, 7.8), (-5.92, 1.8, 7.0), (-5.92, 1.8, 1.8)], .15, BRASSM, 6, .5, 2)
    with at((-5.8, 0, 4.4), (0, 0, -90)):
        plank((0, .06, 0), (1.7, .3, 2.2), DARK, .08)
        plank((0, -.1, .5), (1.2, .1, .6), "g_warm", 0)
        stud(-.35, -.08, -.5, .16, REDM)
        stud(.35, -.08, -.5, .16, YELM)


# Solar panel, radar, drill ---------------------------------------------------------------------------------------

def solarpanel():
    lathe([(0, .5), (1.5, .5), (1.75, .3), (1.75, 0)][::-1], DARKL, n=16, angle=35)
    for i in range(6):
        with around(i * 60 + 30, 1.4, .45, 90):
            stud(0, 0, 0, .17, BRASSM)
    lathe([(.95, .45), (.95, 1.0), (.8, 1.2), (.62, 1.25), (.62, 5.6), (.85, 5.7), (.85, 6.6), (.6, 6.75)], [BRASSM, DARK, DARK, DARKL, DARKL, BRASSM, DARK], n=12, angle=35)
    chunk((0, 0, 6.5), (0, .15, 7.9), 1.0, DARKL, .12)
    for s in SIDES:
        chunk((s * .3, 0, 5.9), (s * 3.2, .2, 8.0), .36, DARKL, .06)
    with at((0, 0, 8.28), (9, 0, 0)):                         # its front edge is the lower one
        plank((0, 0, 0), (11.8, 5.9, .46), CREAM, .16)
        plank((0, 0, -.32), (6.8, .8, .3), DARKL, .06)
        plank((0, 0, .235), (11.1, 5.2, .02), "mwhite:shiny", 0)
        w, d = 11.1 / 7, 5.2 / 3
        for i in range(7):
            for k in range(3):
                x, y = (i - 3) * w, (k - 1) * d
                c, a, b = .28, w / 2 - .055, d / 2 - .055
                pts = [(x - a + c, y - b), (x + a - c, y - b), (x + a, y - b + c), (x + a, y + b - c), (x + a - c, y + b), (x - a + c, y + b), (x - a, y + b - c), (x - a, y - b + c)]
                face([(px, py, .27) for px, py in pts], "msolar:shiny")
                for t in (-.33, .33):
                    face([(x - a + c * .4, y + t * b * 1.0 - .018, .285), (x + a - c * .4, y + t * b - .018, .285), (x + a - c * .4, y + t * b + .018, .285), (x - a + c * .4, y + t * b + .018, .285)], "msolarL:shiny")
        for sx in SIDES:
            for sy in SIDES:
                with at((sx * 5.6, sy * 2.65, .24), (-90, 0, 0)):
                    stud(0, 0, 0, .15, BRASSM)
        for sx in SIDES:
            plank((sx * 5.93, 0, 0), (.14, 1.3, .3), BRASSM, 0)
    rbox((0, 1.0, 5.6), (1.4, .7, 1.3), CREAMD, .12, .08, seg=2, bseg=1)
    sweep(curve([(.3, 1.2, 5.7), (.5, 1.3, 4.0), (.55, .7, 2.0), (.6, .6, .6)], 3), .11, "mrubber:rubber", 4)


def radardish():
    lathe([(5.0, 0), (5.1, .3), (5.1, 1.1), (4.85, 1.35)], DARKL, n=28, angle=35)
    lathe([(4.85, 1.3), (4.7, 2.5)], ORANGE, n=28)
    lathe([(4.72, 2.45), (4.86, 2.55), (4.86, 2.85), (4.62, 2.95)], DARKL, n=28, angle=40)
    lathe([(4.62, 2.9), (4.1, 6.4), (3.6, 9.2)], CREAM, n=28, angle=40)
    lathe([(3.6, 9.1), (3.95, 9.3), (3.95, 10.1), (3.6, 10.3)], BRASSM, n=28, angle=40)
    lathe([(3.55, 10.2), (3.35, 11.6)], ORANGE, n=28)
    lathe([(3.35, 11.5), (3.8, 11.7), (3.8, 12.5), (3.5, 12.7), (2.6, 12.75), (2.6, 13.0)], [DARKL, DARKL, DARKL, DARK, DARK], n=28, angle=40)
    for k in range(8):
        a = k * 45 + 22.5
        p, q = ringat(4.64, 2.95, (a,))[0], ringat(3.62, 9.1, (a,))[0]
        sweep([p, ringat(4.13, 6.4, (a,))[0], q], .1, CREAMD, 3, caps=False)
    sweep(ringat(4.14, 6.3, range(0, 360, 15)), .1, CREAMD, 3, closed=True, angle=80)
    for k in range(16):
        with around(k * 22.5, 5.1, .7):
            stud(0, 0, 0, .22)
        with around(k * 22.5 + 11, 3.95, 9.7):
            stud(0, 0, 0, .18)
    for a in (-38, 82, 142, -100):                            # lit windows
        with around(a, 4.24, 5.3, 8):
            rbox((0, .1, -.85), (2.4, .7, 1.7), BRASSM, .3, .12, seg=2, bseg=1)
            for x in (-.5, .5):
                plank((x, -.27, 0), (.8, .08, 1.1), "g_warm", 0)
    # door
    with around(-78 + 270 - 0, 4.35, 0):
        rbox((0, .1, 1.2), (2.9, 1.0, 5.0), DARK, .5, .12, seg=3, bseg=1)
        rbox((0, -.15, 1.4), (2.3, .9, 4.4), ORANGE, .4, .1, seg=3, bseg=1)
        with at((.55, -.62, 3.4)):
            handwheel(.42, .09, spokes=3)
    # ladder up to the turntable
    with at((0, 0, 0), (0, 0, 28)):
        for s in SIDES:
            tubeline([(s * .95, -6.1, 0), (s * .95, -4.35, 11.4), (s * .95, -3.4, 12.6)], .17, CREAMD, 5, .5, 2)
        for i in range(9):
            t = (i + .6) / 9.4
            sweep([(-.95, -6.1 + 1.75 * t, 11.4 * t), (.95, -6.1 + 1.75 * t, 11.4 * t)], .12, CREAMD, 4)
    # cabinet and cable
    with around(-140, 5.4, 0):
        rbox((0, 0, 0), (2.8, 1.8, 3.2), CREAMD, .2, .15, seg=2, bseg=1)
        for z in (1.5, 2.0, 2.5):
            plank((0, -.92, z), (1.8, .08, .2), DARK, 0)
    tubeline([(-4.2, 4.4, 2.6), (-3.7, 3.7, 4.4), (-2.9, 2.8, 9.0), (-2.4, 2.4, 11.8)], .22, "mrubber:rubber", 6, .8, 2)


def dish():
    """The bowl with its fork. It turns round the middle of the tower."""
    lathe([(3.1, 12.75), (3.1, 13.4), (2.7, 13.6), (0, 13.62)], [BRASSM, BRASSM, DARKL], n=20, angle=35)
    lean, c = 33, (0, -2.1, 19.5)
    n_ = Vector((0, -sin(rad(lean)), cos(rad(lean))))
    
    for s in SIDES:                                            # fork
        with at((s * 2.1, 0, 0), (90, 0, 90)):
            kit.plate([(-1.7, 13.4), (2.0, 13.4), (1.4, 14.7), (.8, 15.35), (-.4, 15.35), (-1.2, 14.7)], .9, DARKL, (0, 0, -.45), (0, 0, 0), .15, 1)
        cylb((s * 1.4, .2, 14.5), (s * 3.05, .2, 14.5), .95, BRASSM, 14, .15)
        with at((s * 3.06, .2, 14.5), (0, 0, 90 * s)):
            for i in range(6):
                stud(cos(i * pi / 3) * .6, 0, sin(i * pi / 3) * .6, .14, IRONSD)
    cylb((-1.5, .2, 14.5), (1.5, .2, 14.5), .7, DARK, 10, 0)
    with at(c, (lean, 0, 0)):
        R, D = 11.4, 3.7
        z = lambda r: -D + D * (r / R) ** 2
        ang = [i * 360 / 32 for i in range(32)]
        rr = (1.6, 4.6, 7.4, 9.7, R)
        grid([ringat(r, z(r), ang) for r in rr], CREAML, 60, True, inside=True)
        grid([ringat(r, z(r) - .36 - .5 * (1 - r / R), ang) for r in rr], CREAM, 60, True)
        lathe([(0, -D + .1), (1.7, -D + .1)], DARKL, n=16)
        lathe([(R - .12, -.32), (R + .28, -.22), (R + .28, .18), (R - .12, .22)], CREAMD, n=32, angle=50)
        for k in range(8):                                     # seams inside, ribs outside
            sweep([ringat(r, z(r) + .02, (k * 45,))[0] for r in rr], .08, CREAMD, 3, caps=False)
            a = k * 45 + 22.5
            sweep([ringat(r, z(r) - .5 - .5 * (1 - r / R), (a,))[0] for r in (2.2, 4.6, 7.4, 9.7, 11.2)], [.42, .4, .34, .28, .2], CREAMD, 4, angle=50)
        for r in (4.6, 7.4, 9.7):
            sweep(ringat(r, z(r) + .02, ang[::2] if r < 5 else ang), .07, CREAMD, 3, closed=True, angle=80)
        lathe([(1.5, -5.6), (1.5, -4.6), (3.2, -4.4), (3.6, -3.9)], [DARKL, DARKL, BRASSM], n=18, angle=35)
        lathe([(0, -5.6), (1.5, -5.6)], DARKL, n=18, inside=True)
        for k in range(3):                                     # three legs carry the receiver
            p = ringat(6.6, z(6.6), (k * 120 + 60,))[0]
            cylb(p, ringat(.45, 3.7, (k * 120 + 60,))[0], .17, DARKL, 6, 0)
            lathe([(.5, 0), (.4, .3), (0, .35)], BRASSM, p, n=8, angle=40)
        cylb((0, 0, 2.9), (0, 0, 4.3), .55, DARKL, 10, .08)
        lathe([(.75, 4.0), (.75, 4.5), (.5, 4.65)], BRASSM, n=12, angle=40)
        lathe([(.62, 2.95), (.95, 2.6), (.95, 2.45), (0, 2.4)][::-1], BRASSM, n=12, angle=40)
        lathe([(.42, 4.55), (.6, 4.95), (.4, 5.4), (0, 5.55)], "g_red", n=10, angle=80)


def moondrill():
    foot, top = 5.6, 3.5
    # stone feet, legs in two parts with orange shoes, struts
    for sx in SIDES:
        for sy in SIDES:
            plank((sx * foot, sy * foot, .8), (2.7, 2.7, 1.6), "mblock:sett", .3)
            plank((sx * foot, sy * foot, 1.75), (2.1, 2.1, .5), DARKL, .12)
            a, b = Vector((sx * foot, sy * foot, 1.8)), Vector((sx * top, sy * top, 18.2))
            chunk(a, b, 1.25, DARKL, .14)
            for t0, t1 in ((.02, .17), (.44, .56), (.86, 1.0)):
                chunk(a.lerp(b, t0), a.lerp(b, t1), 1.72, ORANGE, .16)
            for t in (.095, .5, .93):
                p = a.lerp(b, t)
                with at((p.x, p.y - .88 * (1 if sy < 0 else -1), p.z), (0, 0, 0 if sy < 0 else 180)):
                    stud(0, 0, 0, .3)
                with at((p.x + .88 * sx, p.y, p.z), (0, 0, 90 * sx)):
                    stud(0, 0, 0, .3)
    at_ = lambda s, u_, t: Vector((s * foot, u_ * foot, 1.8)).lerp(Vector((s * top, u_ * top, 18.2)), t)
    for i in range(4):
        (ax, ay), (bx, by) = [((-1, -1), (1, -1)), ((1, -1), (1, 1)), ((1, 1), (-1, 1)), ((-1, 1), (-1, -1))][i]
        chunk(at_(ax, ay, .5), at_(bx, by, .5), .72, ORANGE, .1)
        chunk(at_(ax, ay, .53), at_(bx, by, .9), .5, ORANGED, .07)
        chunk(at_(bx, by, .53), at_(ax, ay, .9), .5, ORANGED, .07)
        if i != 0:
            chunk(at_(ax, ay, .1), at_(bx, by, .47), .45, DARKL, .06)
            chunk(at_(bx, by, .1), at_(ax, ay, .47), .45, DARKL, .06)
    # platform
    plank((0, 0, 18.7), (9.6, 9.6, 1.2), DARKL, .2)
    for a in range(4):
        with at((0, 0, 0), (0, 0, 90 * a)):
            for x in (-4.4, 4.4):
                plank((x, -4.72, 18.7), (1.5, .5, 1.6), ORANGE, .12)
                stud(x, -4.98, 18.7, .26)
            plank((0, -4.8, 18.75), (3.4, .3, .8), DARK, .06)
            plank((0, -4.96, 18.75), (2.7, .1, .42), "g_warm", 0)
            tubeline([(-4.2, -4.4, 19.3), (-4.2, -4.4, 20.6), (4.2, -4.4, 20.6), (4.2, -4.4, 19.3)], .13, YELM, 5, .4, 1)
    # the engine
    rbox((0, 0, 19.3), (6.6, 5.6, .7), DARK, .3, .15, seg=2, bseg=1)
    rbox((0, 0, 19.9), (6.2, 5.0, 4.4), YELM, .7, .5, seg=3)
    plank((-.6, -2.5, 22.0), (3.4, .3, 2.4), DARK, .1)
    for i in range(5):
        plank((-.6, -2.68, 21.2 + i * .42), (2.9, .16, .18), "myelD:coat", 0)
    plank((2.2, -2.52, 21.6), (1.0, .2, 1.6), DARKL, .06)
    stud(2.2, -2.62, 22.0, .22, REDM)
    stud(2.2, -2.62, 21.3, .22, "mmint:coat")
    for x in (-2.0, 2.0):
        plank((x, 0, 24.35), (.7, 4.4, .3), DARKL, .06)
    lathe([(1.0, 24.1), (1.0, 24.9), (.6, 25.1), (.6, 25.7), (.95, 25.8), (.95, 26.0), (0, 26.0)], DARKL, (0, .8, 0), n=12, angle=35)
    cylb((-1.5, -1.0, 24.5), (1.5, -1.0, 24.5), .55, BRASSM, 10, .1)
    path = curve([(3.0, .6, 22.6), (5.6, .6, 23.4), (6.6, .6, 20.4), (6.2, .6, 16.6), (4.3, .8, 14.9)], 4)      # bellows hose
    for i, (p, q) in enumerate(zip(path, path[1:])):
        cylb(p, Vector(p).lerp(Vector(q), .72), .5, DARK, 8, .06)
        cylb(Vector(p).lerp(Vector(q), .6), Vector(p).lerp(Vector(q), 1.05), .38, INK, 6, 0)
    # shaft and screw
    lathe([(2.4, 18.2), (2.4, 17.2), (1.7, 16.9), (1.7, 15.6), (2.1, 15.4), (2.1, 14.7), (1.4, 14.5)][::-1], [DARKL, BRASSM, BRASSM, DARKL, DARK, DARK], n=16, angle=35)
    core = lambda z: .12 + 1.2 * min(1, max(0, (z - .5) / 8)) ** .8
    lathe([(0, .5)] + [(core(z), z) for z in (1.8, 3.4, 5.5, 8.5, 11.5, 14.7)], IRONSD, n=12, angle=60)
    per, turns = 14, 5.0
    n = int(per * turns)
    bm = bmesh.new()
    rings = []
    for i in range(n + 1):
        t = i / n
        a, z = i * 2 * pi / per, 14.2 - 12.4 * t ** .95
        cc = core(z)
        out = cc + (1.35 - .75 * t) * min(1, .3 + i / 8, .2 + (n - i) / 9)
        th = .5 - .18 * t
        rings.append([bm.verts.new((cos(a) * r, sin(a) * r, h)) for r, h in ((cc * .9, z + th), (out, z + .1), (out, z - .14), (cc * .9, z - th))])
    for i in range(n):
        for j in range(4):
            f = bm.faces.new((rings[i][j], rings[i + 1][j], rings[i + 1][(j + 1) % 4], rings[i][(j + 1) % 4]))
            f.material_index = int(j == 1)
    bm.faces.new(rings[0]), bm.faces.new(rings[-1][::-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, [IRONSD, IRONS], 50)
    q = kit.random.Random(4)
    for i in range(18):                                        # rubble around the hole
        a, r = i * 2.4, 1.6 + 2.6 * q.random()
        s = q.uniform(.7, 1.7)
        crag((cos(a) * r, sin(a) * r, s * .22), (s, s * .9, s * .8), (MROCK, MROCKD, MROCKL)[i % 3], 8, 60 + i, .07)


MODELS = {"BaseDome": basedome, "GlassTunnel": glasstunnel, "AirLock": airlock, "SolarPanel": solarpanel, "RadarDish": radardish, "Dish": dish, "MoonDrill": moondrill}

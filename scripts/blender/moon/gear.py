"""What the crew of the moon left lying about, and the shy alien."""
from moonkit import *  # noqa: F403
from ship import flatstripes


def blankflag():
    with at((-2.2, 0, 0)):
        lathe([(.9, 0), (.9, .3), (.8, .42), (.68, .44), (.5, .52), (.5, .8), (.18, .95)], [DARKL, DARKL, BRASSM, DARKL, DARKL, IRONSD], n=14, angle=35)
        for i in range(5):
            with around(i * 72 + 20, .72, .43, 90):
                stud(0, 0, 0, .13, BRASSM)
        cylb((0, 0, .85), (0, 0, 8.3), .2, IRONSD, 9, 0)
        for z in (5.0, 7.75):
            lathe([(.22, z - .2), (.32, z - .16), (.32, z + .16), (.22, z + .2)], BRASSM, n=9, angle=35)
            torus((.38, 0, z), .13, .045, IRONS, (90, 0, 0), n=6, k=3)
        ball((0, 0, 8.52), .42, BRASSM, n=10)
    # cloth: two sides, in waves
    def at_(u, v, side):
        x = -1.82 + 4.5 * u
        y = .3 * sin(u * 7.2 + v * .7) * min(1, u * 3) + side * .035
        return (x, y, 5.0 + 2.75 * v + .16 * sin(u * 6.0 + .6) * min(1, u * 2) - .1 * u)
    us, vs = between(0, 1, 10), (0, .5, 1)
    grid([[at_(u, v, -1) for u in us] for v in vs], "mwhite:cloth", 60)
    grid([[at_(u, v, 1) for u in us][::-1] for v in vs], "mwhite:cloth", 60)
    rim = [at_(u, 0, 0) for u in us] + [at_(1, v, 0) for v in vs[1:-1]] + [at_(u, 1, 0) for u in us[::-1]]
    sweep(rim, .05, "mcreamD:cloth", 3, caps=False)


def oxygentank():
    plank((0, 0, .6), (5.5, 2.9, .4), DARKL, 0)
    for sx in SIDES:
        for sy in SIDES:
            plank((sx * 2.65, sy * 1.3, .42), (.66, .66, .84), IRONSD, 0)
        tubeline([(sx * 2.7, -1.3, .8), (sx * 2.7, -1.3, 3.6), (sx * 2.7, 1.3, 3.6), (sx * 2.7, 1.3, .8)], .2, IRONSD, 5, .6, 1)
        with at((sx * 1.25, 0, 0)):
            lathe([(1.28, .8), (1.24, 1.2)], IRONS, n=11)
            lathe([(1.2, 1.1), (1.2, 4.15), (1.02, 4.75), (.5, 5.2)], BLUEM, n=12, angle=60)
            lathe([(1.18, 2.95), (1.32, 3.0), (1.32, 3.42), (1.18, 3.47)], BRASSM, n=11, angle=35)
            lathe([(.5, 5.1), (.5, 5.5), (.26, 5.52), (.26, 6.4)], [IRONSD, IRONSD, BRASSM], n=8, angle=35)
            torus((0, 0, 6.45), .68, .13, BRASSM, n=9, k=3)
            for a in (0, 90):
                with at((0, 0, 6.45), (0, 0, a)):
                    plank((0, 0, 0), (1.34, .15, .1), BRASSM, 0)
    tubeline([(-1.0, 0, 5.95), (-.05, -.2, 6.2), (.15, -1.1, 4.9), (-.1, -1.3, 3.3)], .19, "mrubber:rubber", 5, .6, 1)


def landinglamp():
    lathe([(1.5, 0), (1.5, .36), (1.38, .48), (.9, .56), (.84, .84), (.62, .9), (.62, 1.34), (.95, 1.44), (.95, 1.62), (.8, 1.64)], [DARKL, DARKL, ORANGE, IRONSD, IRONSD, DARKL, DARKL, IRONSD, IRONSD], n=14, angle=35)
    for i in range(6):
        with around(i * 60 + 30, 1.16, .52, 82):
            stud(0, 0, 0, .15, BRASSM)
    lathe([(.8, 1.62), (1.02, 1.95), (1.02, 2.85)], "g_warm", n=14, angle=60)
    for z, r in ((2.1, 1.1), (2.84, 1.13)):
        torus((0, 0, z), r, .08, DARKL, n=12, k=3)
    for i in range(6):
        a = i * 60 + 12
        sweep([ringat(.86, 1.55, (a,))[0], ringat(1.1, 1.95, (a,))[0], ringat(1.1, 2.9, (a,))[0]], .075, DARKL, 4, caps=False)
    lathe([(1.0, 2.8), (1.26, 2.86), (1.26, 3.06), (1.14, 3.12), (1.0, 3.5), (.66, 3.78), (.62, 3.9), (.3, 3.96), (0, 4.0)], [IRONSD, IRONSD, IRONSD, DARKL, DARKL, IRONSD, ORANGE, ORANGE], n=14, angle=40)


def strapcrate():
    kit.box((0, 0, 1.78), (5.4, 4.3, 3.36), TAN, .16, seg=1)
    kit.box((0, 0, 4.06), (5.5, 4.4, 1.2), TAN, .16, seg=1)
    plank((0, 0, 3.42), (5.3, 4.2, .1), DARK, 0)
    for sx in SIDES:
        for sy in SIDES:
            for z, h in ((.6, 1.2), (4.2, 1.06)):
                kit.box((sx * 2.48, sy * 1.92, z), (.86, .86, h), DARKL, .14, seg=1)
            for z in (.7, 4.15):
                with at((sx * 2.48, sy * 2.36, z), (0, 0, 0 if sy < 0 else 180)):
                    stud(0, 0, 0, .13, IRONS)
        with at((sx * 2.74, 0, 2.3), (0, 0, 90 * sx)):                 # handles
            plank((0, -.02, 0), (1.5, .1, 1.0), DARKL, 0)
            sweep([(-.5, -.1, .2), (-.5, -.3, -.1), (.5, -.3, -.1), (.5, -.1, .2)], .1, IRONS, 4)
    for x in (-1.2, 1.2):                                                # straps with buckles
        plank((x, 0, 2.5), (.62, 4.56, 4.52), "mstrap:coat", .05)
        plank((x, -2.3, 2.75), (.9, .14, .86), IRONS, .04)
        plank((x, -2.38, 2.75), (.56, .1, .52), "mseatD:coat", 0)
        plank((x, -2.42, 2.75), (.1, .1, .8), IRONS, 0)


def telescope():
    # three legs, a turntable, the fork
    for a in (0, 120, 240):
        p, q = ringat(.7, 4.2, (a,))[0], ringat(2.9, .45, (a,))[0]
        cylb(p, q, .4, DARKL, 7, 0)
        m_ = Vector(p).lerp(Vector(q), .8)
        cylb(Vector(p).lerp(Vector(q), .68), m_, .5, (BRASSM, ORANGE, BRASSM)[a // 120], 7, 0)
        lathe([(.78, 0), (.78, .3), (.35, .6)], IRONSD, q[:2] + (0,), n=8, angle=35)
    lathe([(.7, 3.7), (1.25, 4.05), (1.35, 4.15), (1.35, 4.55), (1.1, 4.62), (.6, 4.66), (.6, 5.1)], [DARKL, DARKL, ORANGE, DARKL, DARKL, IRONSD], n=12, angle=35)
    for s in SIDES:
        with at((s * 1.05, 0, 0), (90, 0, 90)):
            kit.plate([(-.5, 4.95), (.5, 4.95), (.42, 6.4), (-.42, 6.4)], .22, BRASSM, (0, 0, -.11), (0, 0, 0), .05, 1)
    plank((0, 0, 5.0), (2.3, 1.1, .3), BRASSM, .06)
    with at((0, .2, 6.9), (64, 0, 0)):                                   # the tube points forwards and up along its own z
        lathe([(.42, -4.1), (.66, -4.1), (.74, -3.95), (.74, -3.45), (.56, -3.4), (.56, -2.8), (.86, -2.7), (.86, -2.2), (.84, -2.2), (.84, -.4), (.94, -.4), (.94, .1), (.88, .1), (.98, 1.5), (1.2, 1.9), (1.22, 3.05), (1.44, 3.1), (1.44, 3.95), (1.18, 4.05), (1.12, 3.6)],
              [BRASSM, BRASSM, BRASSM, BRASSM, DARK, BRASSM, BRASSM, BRASSM, "mscope:chip", BRASSM, BRASSM, BRASSM, "mscope:chip", BRASSM, "mscope:chip", BRASSM, BRASSM, BRASSM, DARK], n=14, angle=35)
        lathe([(0, 3.86), (.6, 3.8), (1.14, 3.6)], ["mlens:shiny", "mlensD:shiny"], n=14, angle=80)
        lathe([(0, -4.02), (.5, -4.02)], PANE, n=10, inside=True)
        with at((.55, .95, -1.5)):                                       # finder on top
            lathe([(0, -1.0), (.26, -1.0), (.26, -.6), (.2, -.6), (.2, .55), (.3, .6), (.3, 1.05), (0, 1.0)], [DARK, DARK, BRASSM, "mscope:chip", BRASSM, BRASSM, PANE], n=8, angle=35)
            plank((-.05, -.25, 0), (.14, .4, .3), BRASSM, 0)
    for s in SIDES:
        with at((s * 1.2, 0, 6.35), (0, 0, 90 * s)):
            disc((0, 0, 0), .36, IRONSD, 8, -.02)
            if s < 0:
                handwheel(.66, .11, spokes=5)


def walkplate():
    plank((0, 0, .17), (7.96, 7.96, .34), DARKL, .08)
    for a in range(4):
        with at((0, 0, 0), (0, 0, 90 * a)):
            flatstripes(-2.9, 2.9, -3.7, -3.12, .345, 5)
            with at((-3.42, -3.42, .345), (-90, 0, 0)):
                stud(0, 0, 0, .28, BRASSM)
    n = 7
    for i in range(n):
        for k in range(n):
            x, y = (i - 3) * .86, (k - 3) * .86
            dx, dy = (.3, .3) if (i + k) % 2 else (.3, -.3)
            w = (.1, -.1) if (i + k) % 2 else (-.1, -.1)
            a, b = (x - dx, y - dy, .35), (x + dx, y + dy, .35)
            l, r = (x - w[0], y - w[1], .4), (x + w[0], y + w[1], .4)
            for tri in ((a, r, b), (b, l, a)):
                v = [Vector(p) for p in tri]
                face(tri if (v[1] - v[0]).cross(v[2] - v[0]).z > 0 else tri[::-1], IRONS)


def shyalien():
    mint = "mmint:skin"
    head = S.ball((0, 0, 2.16), (1.12, .88, .78))
    body = S.join(S.ball((0, .02, .98), (.52, .46, .62)), S.ball((0, .0, .68), (.66, .56, .5)), k=.3)
    legs = [S.join(S.rod((s * .33, 0, .55), (s * .36, 0, .2), .27), S.ball((s * .38, -.16, .15), (.27, .42, .18)), k=.15) for s in SIDES]
    arms = [S.path([(s * .5, -.05, 1.25), (s * .76, -.28, .98), (s * .5, -.56, .86), (s * .2, -.6, .94)], [.15, .16, .15, .17], .12) for s in SIDES]
    tail = S.ball((0, .55, .5), (.16, .2, .16))
    shape = S.join(S.join(head, body, k=.06), *legs, tail, k=.16)
    shape = S.join(shape, *arms, k=.05)
    belly = lambda p: np.sqrt((p[:, 0] / .4) ** 2 + ((p[:, 2] - .74) / .44) ** 2) - 1
    def tone(q):
        if q[1] < -.3 and q[2] < 1.25 and belly(np.array([q]))[0] < 0 and arms[0](np.array([q], 'f'))[0] > .035 and arms[1](np.array([q], 'f'))[0] > .035:
            return "mcreamL:skin"
        return None
    S.sculpt(shape, (-1.2, -.95, -.05), (1.2, .95, 3.0), mint, 1700, 90, tone=tone, lines=(belly,))
    for s in SIDES:
        sweep(curve([(s * .42, -.02, 2.78), (s * .5, -.04, 3.0), (s * .66, -.1, 3.2)], 3), [.11, .1, .09, .085, .08, .075, .07], mint, 6, caps=False)
        ball((s * .74, -.13, 3.33), .21, "g_warm", n=9)
        with at((s * .46, -.765, 2.14), (4, 0, s * 23)):                 # big friendly eyes
            dome((0, .06, 0), (.325, .15, .37), "mcreamL:eye", 16)
            dome((0, .05, 0), (.3, .18, .345), "mseatD:eye", 16)
            dome((0, .04, 0), (.25, .21, .295), "meye:eye", 14)
            dome((-.09, -.13, .12), (.085, .05, .095), "mwhite:eye", 8, 2)
            dome((.08, -.13, -.11), (.045, .05, .05), "mwhite:eye", 6, 2)
        with at((s * .8, -.585, 1.86), (0, 0, s * 42)):                  # blush
            disc((0, 0, 0), .13, "mblush:skin", 10, -.035)
        for i in (-1, 0, 1):
            dome((s * .38 + i * .13, -.5, .1), (.07, .1, .07), "mcreamL:skin", 6, 2)
    lip = [(x, -.88 * math.sqrt(1 - (x / 1.12) ** 2 - ((z - 2.16) / .78) ** 2) - .012, z) for x, z in ((-.22, 1.9), (-.12, 1.83), (0, 1.81), (.12, 1.83), (.22, 1.9))]
    sweep(lip, .026, "meye:eye", 4)
    for x, y, z, r in ((-.5, -.2, 2.0, .07), (.2, .1, 2.0, .1), (-.15, .35, 2.0, .08), (.55, .25, 2.0, .06), (-.55, .2, 2, .09)):      # light freckles on top
        zz = 2.16 + .78 * math.sqrt(1 - (x / 1.12) ** 2 - (y / .88) ** 2)
        nx = Vector((x / 1.25, y / .74, (zz - 2.16) / .55)).normalized()
        qn = nx.to_track_quat('Z', 'Y')
        face([tuple(Vector((x, y, zz)) + nx * .012 + qn @ Vector((cos(i * pi / 4) * r, sin(i * pi / 4) * r, 0))) for i in range(8)], "mmintL:skin")


MODELS = {"BlankFlag": blankflag, "OxygenTank": oxygentank, "LandingLamp": landinglamp, "StrapCrate": strapcrate, "Telescope": telescope, "WalkPlate": walkplate, "ShyAlien": shyalien}

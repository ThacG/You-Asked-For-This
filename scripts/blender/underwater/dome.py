"""What the divers built or brought: glass dome, diving bell, lamp, treasure chest, anchor."""
from seakit import *  # noqa: F403


def seadome():
    mid = (-.5, .5)
    N = 4
    # ring wall: dark steel, 5 high, with an opening of 7.4 in front
    half = 20.2
    prof = [(20.7, 7.5, 0), (20.7, 7.5, 1.0), (20.3, 7.4, 1.4), (20.2, 7.4, 4.6), (20.6, 7.5, 4.9), (20.6, 7.5, 5.6), (19.9, 7.3, 5.9)]
    rows = [squircle(a, r, z, N, (-3.9 / 12.8, 3.9 / 12.8)) for a, r, z in prof]
    side = len(rows[0]) // 4
    grid(rows, lambda i, j: (IRND, IRND, IRN, IRNL, IRNL, IRN)[i], 34, True, skip=lambda i, j: j == 1)
    inner = [(18.3, 6, .02), (18.3, 6, 5.7), (19.9, 7.3, 5.9)]
    irow = [squircle(a, r, z, N, (-3.9 / (a - r), 3.9 / (a - r))) for a, r, z in inner]
    grid(irow, lambda i, j: "swood:planks" if i == 0 else IRN, 34, True, skip=lambda i, j: j == 1, inside=True)
    # the glass above, in two skins, and its steel ribs
    gl = [(19.9, 7.3, 5.8), (19.7, 8.2, 10.0), (18.3, 9.4, 14.2), (15.2, 10.2, 17.9), (10.2, 8.6, 20.6), (5.0, 4.9, 21.9)]
    grow = [squircle(a, r, z, N, (-.5, .5)) for a, r, z in gl]
    gate_ = lambda i, j: i == 0 and j == 1
    grid(grow, "glass", 60, True, skip=gate_)
    grid([[(x * .985, y * .985, z - .1) for x, y, z in r] for r in grow], "glass", 60, True, skip=gate_, inside=True)
    s4 = len(grow[0]) // 4
    for q_ in range(4):
        for k, w in ((0, .42), (1, .34), (2, .34), (3, .42), (5, .42)):
            sweep([grow[i][q_ * s4 + k] for i in range(len(grow))], w, IRN if w > .4 else IRNL, 4, caps=False, angle=50)
    for i, w in ((1, .34), (2, .42), (3, .34), (4, .34)):
        sweep(grow[i], w, IRNL if i != 2 else IRN, 4, closed=True, angle=50)
    for q_ in range(4):                                       # bolts where the ribs cross
        for k in (0, 1, 2, 3, 5):
            p = Vector(grow[2][q_ * s4 + k])
            with at(tuple(p * 1.022), (0, 0, math.degrees(math.atan2(p.x, -p.y)))):
                stud(0, 0, 0, .34, BRS, 6)
    # lantern on top
    lathe([(5.6, 21.4), (5.9, 21.8), (5.7, 22.3), (4.2, 22.5), (4.0, 22.9)], [IRN, IRNL, IRN, IRN], n=20, angle=35)
    lathe([(3.4, 22.5), (3.4, 23.3)], "g_warm", n=12)
    lathe([(4.1, 23.2), (4.1, 23.55), (2.6, 23.9), (0, 24.0)], IRNL, n=20, angle=40)
    for k in range(8):
        with around(k * 45, 3.45, 22.9):
            plank((0, 0, 0), (.4, .4, .9), IRN, 0)
    # lit vents and buttresses in the ring wall
    for a in (0, 90, 180, 270):
        with at((0, 0, 0), (0, 0, a)):
            for x in (-9.4, 9.4):
                plank((x, -20.25, 2.9), (5.0, .5, 2.3), IRND, .16)
                for z in (2.3, 2.9, 3.5):
                    plank((x, -20.52, z), (4.2, .16, .32), "g_warm", 0)
            for x in ((-13.4, 13.4, -5.6, 5.6) if a == 0 else (-13.4, 13.4, -4.4, 4.4)):
                plank((x, -20.5, 2.4), (1.0, .9, 4.8), IRNL, .14)
                stud(x, -20.98, 4.1, .2, BRS)
                stud(x, -20.98, 1.0, .2, BRS)
    # the brass door frame: 6 x 8.5 stay free
    ribbed(7.3, 9.15, 1.7, 1.15, -22.3, -20.9, BRS, .2, 4)
    ribbed(7.5, 9.25, 1.8, 1.5, -21.2, -18.0, IRN, .16, 4)
    for s in SIDES:
        for z in (1.0, 3.4, 5.8):
            stud(s * 4.25, -22.3, z, .24, BRSD, 6)
        stud(s * 2.9, -22.3, 9.5, .24, BRSD, 6)
        plank((s * 4.4, -21.6, .5), (1.9, 2.0, 1.0), BRSD, .15)
        lathe([(.5, 0), (.5, .3), (.3, .4)], BRSD, (s * 3.9, -22.0, 10.0), n=8, angle=35)
        lathe([(.36, .35), (.4, 1.0), (.2, 1.3), (0, 1.35)], "g_warm", (s * 3.9, -22.0, 10.0), n=8, angle=70)
    plank((0, -22.2, 9.75), (2.2, .3, .5), "g_warm", 0)
    plank((0, -20.2, .16), (7.4, 4.3, .32), IRNL, .06)
    face([(-18.2, -18.2, .1), (18.2, -18.2, .1), (18.2, 18.2, .1), (-18.2, 18.2, .1)], "swoodL:planks")
    lathe([(0, .14), (7.0, .14)], "srustD:ironwork", n=24)
    lathe([(7.5, .1), (7.5, .22), (7.0, .22)], BRSD, n=24, angle=35)
    # inside along the back wall: desk, screens, shelves and two plants
    plank((0, 16.9, 1.5), (17, 2.0, 3.0), "swood:planks", .1)
    plank((0, 16.8, 3.1), (17.6, 2.3, .3), "swoodL:planks", .08)
    for x, w in ((-5.2, 3.0), (0, 4.0), (5.2, 3.0)):
        plank((x, 17.1, 4.5), (w, .6, 2.6), IRN, .2)
        plank((x, 16.76, 4.55), (w - .6, .1, 1.9), "g_cyan" if x == 0 else "g_warm", 0)
    for s in SIDES:
        lathe([(.9, 0), (1.15, 1.5), (1.0, 1.7), (0, 1.6)], "sora:coat", (s * 14.9, 15.6, .1), n=10, angle=40)
        for i in range(6):
            a = i * 60 + 10
            o = Vector((sin(rad(a)), cos(rad(a)), 0))
            b = Vector((s * 14.9, 15.6, 1.6))
            sweep([b, b + o * .5 + Vector((0, 0, 2.0)), b + o * 1.4 + Vector((0, 0, 3.4))], [.14, .34, .04], "skelp:leaf", 4)
    # lamp under the top
    cylb((0, 0, 17.6), (0, 0, 23.6), .14, BRSD, 5, 0)
    lathe([(0, 16.5), (1.2, 16.7), (2.4, 17.2)], "g_warm", n=14, inside=False, angle=60)
    lathe([(2.6, 17.1), (2.6, 17.5), (1.2, 17.9), (.3, 18.0)], BRS, n=14, angle=40)
    # weed over the edge of the wall, rocks at the foot
    for x, y, t in ((-15.5, -20.4, 0), (11.5, -20.4, 0), (20.4, -7, 90), (-20.4, 6, -90), (6, 20.4, 180)):
        strands((x, y, 5.7), 3.4, 3.4, int(x * 3) % 7 + 1, n=5, turn=t)
    for i, (x, y, r) in enumerate(((-19.4, -19.0, 2.6), (19.2, -19.2, 2.2), (19.5, 18.8, 2.8), (-19.0, 19.2, 2.4))):
        reef((x, y, 0), (r, r * 1.1, r * .8), 70 + i, n=11, moss=True)


def divingbell():
    # ball with a band, three legs, a ring on top and the chain
    with at((0, 0, 6.5)):
        prof = [(3.72 * sin(rad(a)), -3.72 * cos(rad(a))) for a in (25, 45, 63, 80, 97, 115, 133, 152)]
        lathe(prof, "sbell:sunk", n=24, angle=60)
        lathe([(3.75, -.3), (3.9, -.2), (3.9, .2), (3.75, .3)], BRSD, n=24, angle=40)
        lathe([(0, -3.4), (1.72, -3.4)], "sdark:coat", n=14, inside=True)
        for a in range(0, 360, 90):
            with at((0, 0, 0), (0, 0, a + 45)):
                with at((0, -3.3, .15)):
                    with at((0, 0, 0), (90, 0, 0)):
                        lathe([(1.75, -.3), (1.75, .5), (1.6, .72), (1.28, .72), (1.2, .4)], RUST, n=16, angle=35)
                        lathe([(0, .62), (.7, .58), (1.22, .42)], "g_warm", n=14, angle=80)
                    for i in range(8):
                        stud(cos(i * pi / 4 + .39) * 1.48, -.72, sin(i * pi / 4 + .39) * 1.48, .17, BRS)
                    plank((0, -.66, 0), (.16, .16, 2.4), RUST, 0)
                    plank((0, -.66, 0), (2.4, .16, .16), RUST, 0)
        for a in (0, 90, 180, 270):
            for z in (1.9, -1.7):
                r = math.sqrt(3.72 ** 2 - z * z)
                with around(a, r, z, math.degrees(math.atan2(z, r))):
                    stud(0, 0, 0, .2, BRSD)
        lathe([(2.1, 2.9), (2.3, 3.0), (2.3, 3.45), (1.4, 3.7), (1.1, 4.3), (.5, 4.4)], [BRSD, BRSD, RUST, RUST, RUST], n=18, angle=35)
        for a in range(0, 360, 60):
            with around(a, 2.3, 3.2):
                stud(0, 0, 0, .2, BRS)
        torus((0, 0, 3.9), 2.0, .24, RUST, n=18, k=5)
        for a in range(0, 360, 90):
            with around(a, 1.95, 3.55):
                plank((0, 0, 0), (.36, .36, .9), RUST, 0)
    for a in (0, 120, 240):
        p, q = ringat(2.0, 3.6, (a,))[0], ringat(3.2, .7, (a,))[0]
        cylb(p, q, .5, "sbell:sunk", 10, .08)
        m_ = Vector(p).lerp(Vector(q), .42)
        cylb(Vector(p).lerp(Vector(q), .05), m_, .7, RUST, 10, .1)
        lathe([(1.0, 0), (1.0, .45), (.85, .65), (.55, .8), (.5, 1.1)], RUST, ringat(3.25, 0, (a,))[0], n=12, angle=35)
    chain([(0, 0, 10.5), (0, 0, 14.3)], .62, .2, RUST, 9, 5)


def diverlamp():
    with at((0, .6, 0)):
        lathe([(1.25, 0), (1.25, .5), (.95, .85), (.75, 1.5)], IRN, n=10, angle=35)
        lathe([(.75, 1.4), (.88, 1.5), (.88, 1.8), (.6, 1.95)], BRSD, n=10, angle=35)
        sweep(soft([(0, 0, 1.6), (0, 0, 9.55), (0, -1.55, 9.75), (0, -1.5, 8.6)], 1.3, 3), .46, RUST, 6, caps=False, angle=70)
        for z in (3.6, 6.9):
            lathe([(.45, z), (.66, z + .08), (.66, z + .45), (.45, z + .53)], IRNL, n=6, angle=35)
        with at((0, -1.5, 0)):
            lathe([(.5, 8.9), (.56, 8.5), (1.2, 8.0), (1.35, 7.65), (1.35, 7.35), (1.0, 7.35)], IRN, n=9, angle=40)
            lathe([(1.08, 7.4), (1.06, 6.6), (.66, 5.95), (0, 5.75)], "g_warm", n=9, angle=70)
            torus((0, 0, 6.7), 1.12, .09, IRND, n=9, k=3)
            for a in range(4):
                with at((0, 0, 0), (0, 0, a * 90 + 45)):
                    sweep([(1.2, 0, 7.4), (1.14, 0, 6.6), (.7, 0, 5.88), (0, 0, 5.66)], .09, IRND, 3, caps=False)
        strands((.1, .5, 8.8), .9, 3.0, 3, n=2, turn=180, thick=.1)
        barnacles([(.42, -.1, 5.6, .36, 80, 0), (.3, -.34, 5.0, .3, 40, 0)][:1])
    coral((.95, -.35, 0), 1.7, VIO, 3, 3, k=4, r=.2)


def treasurecrate():
    w, d, h = 5.4, 4.2, 2.9
    plank((0, 0, .2 + h / 2), (w, d, h), "swood:planks", 0)
    for z in (1.15, 2.15):
        for s in SIDES:
            plank((0, s * (d / 2 + .01), z), (w, .05, .07), "swoodD:planks", 0)
    # the lid is half a barrel
    arc = [(-sin(rad(a)) * (d / 2 + .05) * -1, 3.15 + cos(rad(a)) * 1.75) for a in (-90, -58, -28, 0, 28, 58, 90)]
    grid([[(x, y, z) for y, z in arc] for x in (w / 2, -w / 2)], "swoodL:planks", 20)
    for s in SIDES:
        pts = [(s * w / 2, y, z) for y, z in arc]
        face(pts if s < 0 else pts[::-1], "swood:planks")
    for x in (-2.3, 2.3):
        out = [(y * 1.07, 3.1 + (z - 3.15) * 1.07 + .05) for y, z in arc]
        grid([[(x + .38, y, z) for y, z in out], [(x - .38, y, z) for y, z in out]], BRS, 20)
        for s in SIDES:
            pts = [(x + s * .38, y, z) for y, z in out]
            ins = [(x + s * .38, y, z) for y, z in arc]
            grid([pts, ins] if s < 0 else [ins, pts], BRSD, 20)
            plank((x, s * (d / 2 + .05), 1.6), (.72, .2, 3.1), BRS, 0)
    plank((0, 0, 3.12), (w + .25, d + .28, .36), BRS, 0)
    plank((0, 0, .25), (w + .5, d + .5, .5), BRSD, 0)
    for s in SIDES:
        for x in (-2.3, 2.3):
            for z in (.95, 1.7, 2.45):
                with at((x, s * (d / 2 + .16), z), (0, 0, 0 if s < 0 else 180)):
                    stud(0, 0, 0, .15, "sgold:shiny")
    with at((0, -d / 2 - .2, 2.9)):
        cylb((0, .1, 0), (0, -.14, 0), .62, "sgold:shiny", 10, .05)
        plank((0, -.17, -.12), (.14, .05, .46), "sdark:coat", 0)
        disc((0, -.19, .12), .15, "sdark:coat", 6)
    for i, (x, y, t) in enumerate(((1.3, -2.45, 0), (2.2, -2.35, 12), (.4, -2.55, 0))):
        with at((x, y, .1 + .05 * i), (t, 0, 0)):
            lathe([(.42, -.08), (.42, .08), (0, .09)], "sgold:shiny", n=9, angle=35)
    barnacles([(-2.72, -.6, 1.5, .34, -90, 0), (-2.72, .2, 2.2, .26, -90, 0), (1.3, -2.12, 2.1, .26, 0, 0), (1.0, -2.12, 1.5, .32, 0, 0)])
    strands((-1.1, -2.15, 3.3), 1.3, 1.8, 2, n=3)


def anchor():
    crag((0, 0, .1), (11.8, 4.5, 2.4), SANDM, 17, 3, .12)
    crag((-.3, 0, 1.2), (6.6, 3.6, 2.2), SANDM, 11, 5, .12)
    with at((-.3, 0, 0), (0, 9, 0)):
        with at((0, 0, .9)):
            kit.box((0, 0, 6.3), (1.35, 1.15, 9.6), RUST, .22, seg=1)
            # arms and flukes
            arc = [(sin(rad(a)) * 5.0, 0, 6.2 - cos(rad(a)) * 5.0) for a in (-74, -50, -25, 0, 25, 50, 74)]
            sweep(arc, [.5, .7, .82, .95, .82, .7, .5], RUST, 7)
            for s in SIDES:
                tip, way = Vector((s * 4.75, 0, 5.3)), Vector((s * .1, 0, 1)).normalized()
                sweep([tip - way * .55, tip - way * .35, tip + way * 2.5], [.5, 1.3, .06], RUSTD, 4, angle=20)
            # stock and ring
            cylb((-2.5, 0, 10.0), (2.5, 0, 10.0), .46, RUST, 8, .08)
            for x in (-2.3, 2.3):
                cylb((x - .35, 0, 10.0), (x + .35, 0, 10.0), .72, RUSTD, 8, .1)
            kit.box((0, 0, 10.0), (1.7, 1.5, 1.3), RUSTD, .18, seg=1)
            torus((0, 0, 12.3), 1.15, .28, RUST, (90, 0, 0), n=12, k=5)
    chain([(2.1, -.2, 12.1), (3.3, -.4, 8.0), (4.3, -.5, 4.2), (5.0, -.6, 1.5), (5.5, 1.2, .9)], .62, .19, RUST, 6, 3)
    barnacles([(-2.1, -.8, 2.7, .42, 0, 0), (2.6, -.8, 2.4, .42, 0, 0)])
    coral((-4.3, -1.1, .5), 2.4, CORA, 4, 3, k=4)
    coral((-2.9, -1.7, .4), 1.7, VIO, 5, 3, k=4)


MODELS = {"SeaDome": seadome, "DivingBell": divingbell, "DiverLamp": diverlamp, "TreasureCrate": treasurecrate, "Anchor": anchor}

"""The hall of the bumper cars and the cars in six colours. A pole on every car reaches the net under the roof, 13.9 over the floor."""
from parkkit import *  # noqa: F403
from ride_coaster import table

NET = 14.0


def hall():
    n = 14                                                     # stripes. The roof is a shallow barrel that also falls off towards the front and the back
    fall = lambda y: 1 - .62 * max(0, (abs(y) - 11) / 11) ** 1.8
    roof = lambda x, y: 15.35 + 5.0 * (1 - (x / 28) ** 2) * fall(y)
    xs, ys = between(-28, 28, n), (-22, -19.5, -16, -11, 11, 16, 19.5, 22)
    grid([[(x, y, roof(x, y)) for x in xs] for y in ys], lambda i, j: (RT, CT)[j % 2], 30)
    grid([[(x, y, roof(x, y) - .35) for x in xs] for y in (-22, -11, 11, 22)], TBD, 30, inside=True)
    for s in SIDES:                                            # seams of tin, where the ends bend down
        sweep([(x, s * 11, roof(x, 11) + .02) for x in xs], .13, RTL, 4, caps=False)
    sweep([(0, y, roof(0, y) + .04) for y in ys], .24, RTL, 5)
    def fascia(pts, k, lamp_):
        """A red board with golden edges and big bulbs along the edge of the roof. pts run from left to right, seen from outside."""
        lo, hi = -.95, .16
        for z0, z1, m, d in ((lo, hi, R_, .0), (hi - .1, hi + .14, GOLD, .12), (lo - .14, lo + .1, GOLD, .12)):
            f = [[p + Vector((0, -.16 - d, z)) for p in pts] for z in (z0, z1)]
            grid(f, m, 20)
            grid([[p + Vector((0, 0, z1)) for p in pts], f[1]][::-1], m, 20)
            grid([f[0], [p + Vector((0, 0, z0)) for p in pts]][::-1], m, 20)
        grid([[p + Vector((0, .02, z)) for p in pts] for z in (lo, hi)], RD, 20, inside=True)
        L = pts[-1].x - pts[0].x
        for i in range(k):
            x = pts[0].x + L * (i + .5) / k
            j = min(len(pts) - 2, int((x - pts[0].x) / L * (len(pts) - 1)))
            p = pts[j].lerp(pts[j + 1], (x - pts[j].x) / (pts[j + 1].x - pts[j].x))
            lampq((x, p.y - .17, p.z - .4), lamp_, FRONT, 6)
    for s in SIDES:
        with at((0, 0, 0), (0, 0, 0 if s < 0 else 180)):
            fascia([Vector((x, -22, roof(x, 22))) for x in xs], 24, .5)
            low = lambda x: 12.9 + (roof(x, 22) - 15.3) * .7       # a light girder below it
            sweep([(x, -21.6, low(x)) for x in xs], 1, T_, section=[(-.2, -.24), (.2, -.24), (.2, .24), (-.2, .24)], angle=20, caps=False)
            fine = between(-27, 27, 16)
            for i, (a, b) in enumerate(zip(fine, fine[1:])):
                up, dn = (a, b) if i % 2 else (b, a)
                sweep([(dn, -21.6, low(dn)), (up, -21.6, roof(up, 22) - .9)], .13, TL, 4, caps=False, angle=30)
        with side(s * 28, 0, 0):
            fascia([Vector((x, 0, 15.35)) for x in (-22, 0, 22)], 18, .5)
            box((0, .4, 12.9), (43, .4, .5), T_, 0, seg=1)
            fine = between(-21, 21, 12)
            for i, (a, b) in enumerate(zip(fine, fine[1:])):
                sweep([(a, .4, 13.0 if i % 2 else 14.5), (b, .4, 14.5 if i % 2 else 13.0)], .13, TL, 4, caps=False, angle=30)
    for a in SIDES:                                            # four posts of cast iron
        for b in SIDES:
            with at((a * 26.5, b * 20.5, 0)):
                box((0, 0, .4), (3.2, 3.2, .8), CO, .16, seg=1)
                box((0, 0, 1.9), (2.5, 2.5, 2.3), T_, .14, seg=1)
                for k in range(4):
                    with at((0, 0, 0), (0, 0, 90 * k)):
                        panel(0, 1.9, 1.7, 1.5, -1.25, TL, .08, .16)
                lathe([(1.25, 3.0), (1.3, 3.25), (1.0, 3.45), (.92, 3.7)], GOLDD, n=12, angle=40)
                m = 10
                rr = lambda z, r: [(r * (1 if j % 2 else .88) * cos(2 * pi * j / m), r * (1 if j % 2 else .88) * sin(2 * pi * j / m), z) for j in range(m)]
                grid([rr(3.6, .98), rr(11.3, .86)], lambda i, j: T_ if j % 2 else TL, 20, True)
                lathe([(.9, 11.2), (1.15, 11.4), (1.15, 11.7), (.9, 11.85), (1.0, 12.4), (1.45, 12.9)], [GOLDD, GOLDD, GOLDD, TL, TL], n=12, angle=40)
                box((0, 0, 13.3), (2.7, 2.7, .8), TL, .1, seg=1)
                for way, k in ((90 if a < 0 else -90, 0), (180 if b < 0 else 0, 1)):  # wrought brackets towards the middle
                    with at((0, 0, 0), (0, 0, way if k == 0 else way)):
                        sweep([(0, -.9, 9.6), (0, -1.5, 11.5), (0, -3.0, 12.7), (0, -4.6, 13.1)], .2, TD, 5, caps=False)
                        sweep([(0, -.95, 12.0), (0, -1.9, 12.3), (0, -2.1, 13.0)], .13, TD, 4, caps=False)
    # the net the poles of the cars touch
    for x in between(-26, 26, 20):
        sweep([(x, -21.7, NET + .03), (x, 21.7, NET + .03)], .07, IOL, 3, caps=False, angle=80)
    for y in between(-20, 20, 16):
        sweep([(-27.6, y, NET), (27.6, y, NET)], .07, IOL, 3, caps=False, angle=80)
    for x in (-14, 0, 14):                                     # rafters over it
        sweep([(x, -21.8, roof(x, 22) - .65), (x, 21.8, roof(x, 22) - .65)], 1, TD, section=[(-.2, -.3), (.2, -.3), (.2, .3), (-.2, .3)], angle=20, caps=False)
    for x in (-16, 0, 16):
        for y in (-9, 9):
            sweep([(x, y, 15.4), (x, y, 12.9)], .09, IOT, 4, caps=False)
            lathe([(1.35, 11.9), (1.28, 12.05), (.55, 12.6), (.22, 13.1), (0, 13.15)], R_, (x, y, 0), n=10, angle=50)
            lathe([(1.22, 12.0), (.4, 12.5)], CL_, (x, y, 0), n=10, inside=True)
            lathe([(0, 11.5), (.4, 11.65), (.46, 12.0), (.28, 12.4)], [CORE, LAMPM, LAMPM], (x, y, 0), n=8, angle=80)
    # the kerb, red and cream blocks with rubber on top, open in the middle of every side
    def kerb(x0, x1, y, turn_):
        with at((0, 0, 0), (0, 0, turn_)):
            k = round((x1 - x0) / 2.1)
            for i in range(k):
                a, b = x0 + (x1 - x0) * i / k, x0 + (x1 - x0) * (i + 1) / k
                box(((a + b) / 2, -y, 1.0), (b - a - .04, 1.0, 2.0), (RB, CB)[i % 2], .0, seg=1)
            box(((x0 + x1) / 2, -y, 2.24), (x1 - x0 + .1, 1.25, .55), RU, .16, seg=1)
            for x in (x0, x1):
                box((x, -y, 1.3), (.7, 1.4, 2.6), IOL, 0, seg=1)
                lampq((x, -y, 2.6), .45, (0, 0, 1), 6)
    for a in (0, 180):
        kerb(8.2, 24.8, 21, a)
        kerb(-24.8, -8.2, 21, a)
    for a in (90, 270):
        kerb(7.2, 18.8, 27, a)
        kerb(-18.8, -7.2, 27, a)


def car(key):
    """A chubby little car in a fat rubber ring. key: its colour."""
    def made():
        M, MD, ML = tone3(key, "pchip")
        # the ring: outline of the car, with a fat round section
        def outline(k=0.):
            pts = []
            for i in range(36):
                a = 2 * pi * i / 36
                c, s = cos(a), sin(a)
                pts.append(((2.28 + k) * math.copysign(abs(c) ** .72, c), .1 + (3.18 + k) * math.copysign(abs(s) ** .78, s)))
            return pts
        fat = [(-.2, .38), (.05, .28), (.38, .44), (.62, .8), (.64, 1.15), (.44, 1.5), (.1, 1.66), (-.3, 1.6)]
        rows = []
        for out, z in fat:
            rows.append([(x, y, z) for x, y in outline(out)])
        grid(rows, lambda i, j: (RUD, RUD, RU, RU, RUL, RU, RU)[i], 60, True)
        face([(x, y, .36) for x, y in outline(-.1)][::-1], IOD)
        for s in SIDES:                                        # little wheels you hardly see
            for y in (-1.9, 2.1):
                with at((s * 1.5, y, .3), (0, 90, 0)):
                    cyl((0, 0, 0), .3, .34, IOD, b=.06, n=10)
        # a steel band with rivets between the rubber and the body
        grid([[(x, y, z) for x, y in outline(k)] for k, z in ((.12, 1.6), (.15, 1.98), (.1, 2.06), (-.06, 2.06))], lambda i, j: (ST_, STL_, STL_)[i], 50, True)
        pts = outline(.14)
        for i in range(0, 36, 2):
            x, y = pts[i]
            u, v = Vector(pts[i - 1]), Vector(pts[(i + 1) % 36])
            d = Vector(((v - u).y, -(v - u).x, 0)).normalized()
            e = [math.degrees(v) for v in (-d).to_track_quat("Y", "Z").to_euler()]
            with at((x, y, 1.82), e):
                stud(0, 0, 0, .12, GOLDD, 5)
        # the body
        Y = [-3.14, -3.0, -2.62, -2.05, -1.4, -.8, -.2, .5, 1.2, 1.85, 2.45, 2.95, 3.18, 3.27]
        half = table([(-3.2, 1.25), (-3.02, 1.7), (-2.62, 2.05), (-2.05, 2.24), (-1.4, 2.3), (1.2, 2.3), (2.45, 2.12), (2.95, 1.85), (3.25, 1.5), (3.38, 1.15)])
        plain = half
        def half(y):                                           # never wider than the steel band it stands in
            t = min(1, abs(y - .1) / 3.31) ** (1 / .78)
            return min(plain(y), 2.3 * max(.02, math.sqrt(1 - t * t)) ** .72 + .02)
        high = table([(-3.2, 2.1), (-3.02, 2.45), (-2.62, 2.85), (-2.05, 3.16), (-1.4, 3.36), (-.8, 3.42), (-.2, 3.2), (.5, 3.2), (1.2, 3.65), (1.85, 4.3), (2.45, 4.35), (2.95, 3.8), (3.25, 3.0), (3.38, 2.5)])
        def tone(i, j):
            if j in (4, 5) and i < 5:
                return CL_
            return MD if j in (0, 9) and i < len(Y) - 2 else M
        rows = shell(Y, half, high, lambda y: 1.55, 10, M, (5, 9, 2, 8), STL_, .14, DK, 1.45, 2.9, 50, 7, tone)
        for j in (4, 6):
            sweep([rows[i][j] + Z * .02 for i in range(6)], .06, GOLD, 4, angle=70)
        for s, j in ((1, 1), (-1, 9)):
            sweep([rows[i][j] + Vector((s * .02, 0, 0)) for i in range(2, 14)], .06, STL_, 4, angle=70)
        for s in SIDES:                                        # big round eyes of lamps
            with at((s * 1.24, -2.86, 2.42), (-14, 0, s * 20)):
                headlamp(.5, .5, STL_, 18)
                with at((0, 0, 0), (90, 0, 0)):
                    lathe([(.3, -.9), (.5, -.2), (.5, -.02)], M, n=12, angle=60)
        # the grille between them, a golden star above it
        with at((0, -3.17, 1.98)):
            box((0, -.02, 0), (1.5, .2, .62), GOLDD, .08, seg=1)
            for i in range(6):
                box((-.55 + .22 * i, -.14, 0), (.1, .1, .5), STL_, 0, seg=1)
        with at((0, -2.42, 3.01), (-62, 0, 0)):
            star5(.44, GOLD, .1)
        # seat, steering wheel, pedal
        box((0, .45, 1.44), (4.1, 4.4, .12), DK, 0, seg=1)
        with at((0, 1.42, 2.06)):
            armchair(2.6, 2.0, 2.1, 5, back=.4)
        for s in SIDES:
            box((s * 1.72, .5, 2.55), (.3, 1.7, .9), HIDD, .12, seg=1)
        steering((0, -.68, 3.72), .74, 38, RU, L=1.3)
        box((0, -1.02, 2.72), (2.7, .24, .6), IO, .08, (-20, 0, 0), seg=1)
        with at((0, -.9, 2.82), (20, 0, 180)):
            for x in (-.85, .85):
                gauge((x, 0, 0), .24, 30 + 40 * x, GOLD, 10, .14, 5)
        # the pole that takes its power from the net
        lathe([(.5, 0), (.5, .22), (.3, .4), (.26, .9), (.17, 1.05)], IOL, (0, 2.72, 4.0), n=10, angle=40)
        sweep([(0, 2.72, 4.9), (0, 2.72, 13.2)], .12, STL_, 7, caps=False)
        for z in (6.4, 9.0):
            lathe([(.12, -.2), (.2, -.14), (.2, .14), (.12, .2)], GOLD, (0, 2.72, z), n=8, angle=40)
        with at((0, 2.72, 13.2)):
            lathe([(.3, 0), (.34, .12), (.16, .24), (.14, .4)], GOLD, n=10, angle=45)
            sweep([(0, -.62, .7), (0, -.3, .5), (0, .3, .5), (0, .62, .7)], 1, GOLD, section=[(-.3, -.05), (.3, -.05), (.3, .05), (-.3, .05)], angle=30)
            sweep([(0, 0, .2), (0, 0, .52)], .1, STL_, 6, caps=False)
        with at((0, 3.34, 0), (0, 0, 180)):                    # behind: two red lamps
            for s in SIDES:
                with at((s * .92, .12, 2.3), (90, 0, s * 18)):
                    lathe([(.3, -.1), (.3, .12), (.22, .18)], GOLD, n=10, angle=40)
                    lathe([(.22, .14), (.15, .26), (0, .3)], "g_red", n=10, angle=80)
    return made


MODELS = {"BumperHall": hall, "BumperCar": car("pye"), "BumperCar1": car("prd"), "BumperCar2": car("pbl"), "BumperCar4": car("pgn"), "BumperCar5": car("pvi"), "BumperCar6": car("por")}

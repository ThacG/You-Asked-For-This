"""The watch tower (18 x 18, about 34 high) and its searchlight, a model of its own named Lamp."""
from prisonkit import *  # noqa: F403

C8 = [(cos(rad(22.5 + 45 * i)), sin(rad(22.5 + 45 * i))) for i in range(8)]
K = 1 / cos(rad(22.5))          # flat side to corner
LAMP_AT = (3.6, -6.2, 31.1)     # the foot of the searchlight's mount on the roof


def ring8(r, z, th, m, k=6):
    sweep([(x * r, y * r, z) for x, y in C8], th, m, k=k, closed=True, angle=50)


def panes(lo, hi, z0, z1, m):
    """Eight faces of a leaning eight-sided band."""
    for i, (x, y) in enumerate(C8):
        nx, ny = C8[(i + 1) % 8]
        bm = bmesh.new()
        bm.faces.new([bm.verts.new(p) for p in ((x * lo, y * lo, z0), (nx * lo, ny * lo, z0), (nx * hi, ny * hi, z1), (x * hi, y * hi, z1))])
        emit(bm, m, flat=True)


def guardtower():
    """Foot 20, shaft 12, deck 20, cabin 18, roof 22; the roof ends at 30.5 and the fixtures near 35."""
    # round foot with the ringed guard rail; the lever stands just outside it, 10 in front
    lathe([(0, 0), (10, 0), (10, .5), (9.7, .9), (0, .9)], STONED, n=32)
    lathe([(8.2, .9), (8.2, 1.2), (7.9, 1.35), (0, 1.35)], STONED, n=32)
    posts = [-75 + 30 * i for i in range(12)]
    for i, deg in enumerate(posts):
        x, y = 9.0 * cos(rad(deg)), 9.0 * sin(rad(deg))
        cyl((x, y, 2.6), .56, 3.4, DARK, b=.14, n=10)
        box((x, y, 1.25), (1.15, 1.15, .7), DARKD, .18, rot=(0, 0, deg), seg=1)
        cyl((x, y, 4.25), .52, .4, DARKD, b=.1, n=10)
        ball_((x, y, 4.75), .46, LAMP if i % 2 == 0 else YELLOW)
    for z, r in ((3.9, .34), (2.55, .27)):
        sweep([(9.0 * cos(rad(d)), 9.0 * sin(rad(d)), z) for d in posts], r, YELLOW, k=8, closed=True)
    # stepped buttresses like short stairs at the four corners
    for i in range(4):
        with at((0, 0, .9), (0, 0, 45 + 90 * i)):
            plate([(5.6, 0), (8.9, 0), (8.9, 1.7), (8.0, 1.7), (8.0, 3.4), (7.1, 3.4), (7.1, 5.1), (5.6, 6.9)], 2.6, DARK, (0, 1.3, 0), UPRIGHT, .22, 1)
            for x, z in ((8.45, 1.75), (7.55, 3.45)):
                box((x, 0, z), (1.0, 2.85, .28), STONED, .09, seg=1)
    # shaft: 12 across, stone blocks, one thick orange band and one under the flare
    octa([(0, .9), (6.45 * K, .9), (6.35 * K, 2.4), (6.0 * K, 3.0), (5.85 * K, 16.6), (0, 16.6)], STONE)
    for z in (4.4, 10.6, 13.0):
        r = (5.97 - (z - 3) * .011) * K
        octa([(r - .12, z - .1), (r + .07, z - .1), (r + .07, z + .1), (r - .12, z + .1)], STONED)
    for z0, z1 in ((6.2, 8.6), (15.8, 16.5)):
        r = (5.97 - (z0 - 3) * .011) * K
        octa([(r - .1, z0), (r + .28, z0 + .15), (r + .24, z1 - .15), (r - .14, z1)], ORANGE)
    for k, (z0, z1) in enumerate(((3.0, 4.4), (4.4, 6.2), (8.6, 10.6), (10.6, 13.0), (13.0, 15.8))):
        for i in range(8):
            for off in ((-11, 11) if k % 2 else (0,)):
                a = rad(45 * i + off)
                d = (5.97 - ((z0 + z1) / 2 - 3) * .011) / cos(a - rad(45 * round(a / rad(45))))
                box((d * cos(a), d * sin(a), (z0 + z1) / 2), (.1, .1, z1 - z0 - .2), STONED, 0)
    # door plate with vent in front, big lit lanterns at the four diagonals
    box((0, -6.45, 3.4), (4.6, .7, 3.6), DARK, .18)
    vent((0, -6.85, 3.3), 3.6, 2.5, 5, DARKD)
    for deg in (-135, -45, 45, 135):
        d = (cos(rad(deg)), sin(rad(deg)))
        lantern((5.85 * d[0], 5.85 * d[1], 11.8), d, 2.3, 2)
        with at((5.85 * d[0], 5.85 * d[1], 11.8), (0, 0, deg + 90)):
            box((0, -1.5, 0), (.16, .12, 2.2), DARKD, 0)
            box((0, -1.5, .15), (1.45, .12, .16), DARKD, 0)
            for x in (-.72, .72):
                box((x, -1.45, 0), (.18, .18, 2.2), DARKD, 0)
            lathe([(1.15, 0), (.3, .85), (0, .95)], DARKD, (0, -.72, 1.55), n=4, start=45, angle=30)
            lathe([(0, -.75), (.3, -.65), (1.0, 0)], DARKD, (0, -.72, -1.55), n=4, start=45, angle=30)
    # the flare from shaft to deck
    octa([(0, 16.4), (5.9 * K, 16.4), (6.4 * K, 16.9), (6.4 * K, 17.3)], DARK)
    octa([(6.4 * K, 17.3), (9.2 * K, 20.0)], STONE)
    octa([(9.2 * K, 20.0), (9.5 * K, 20.2), (9.5 * K, 20.4), (0, 20.4)], DARK)
    for x, y in C8:
        sweep([(x * 6.0 * K, y * 6.0 * K, 16.0), (x * 6.5 * K, y * 6.5 * K, 17.2), (x * 9.3 * K, y * 9.3 * K, 19.9)], .45, DARKD, section=SQ, angle=30)
    # deck with bolts and the yellow rail
    octa([(0, 20.3), (9.75 * K, 20.3), (10 * K, 20.6), (10 * K, 21.7), (9.8 * K, 22.0), (0, 22.0)], STONE)
    for z in (20.55, 21.85):
        ring8(10.02 * K, z, .2, DARK, 6)
    for i, (x, y) in enumerate(C8):
        nx, ny = C8[(i + 1) % 8]
        for t in (.2, .5, .8):
            px, py = (x + (nx - x) * t) * 10.02 * K, (y + (ny - y) * t) * 10.02 * K
            cyl((px, py, 21.2), .24, .3, DARKD, (90, 0, 45 * i + 135), 0, 8)
        for t in (0, .5):
            px, py = (x + (nx - x) * t) * 9.55 * K, (y + (ny - y) * t) * 9.55 * K
            cyl((px, py, 23.2), .42 if t == 0 else .26, 2.5, YELLOW if t == 0 else DARK, b=.08, n=10)
            if t == 0:
                ball_((px, py, 24.65), .46, YELLOW)
    ring8(9.55 * K, 24.3, .36, YELLOW, 8)
    ring8(9.55 * K, 23.1, .26, YELLOW, 6)
    # cabin: a sill, big slanted windows, and a lit room behind them
    octa([(0, 22), (7.7 * K, 22), (7.7 * K, 23.0), (7.35 * K, 23.3), (0, 23.3)], DARKD)
    lo, hi, z0, z1 = 7.45 * K, 8.85 * K, 23.2, 28.4
    panes(lo - .12, hi - .12, z0, z1, "glass")
    for i, (x, y) in enumerate(C8):
        nx, ny = C8[(i + 1) % 8]
        sweep([(x * lo, y * lo, z0), (x * hi, y * hi, z1)], .42, DARK, section=SQ, angle=30)
        pill(((x + nx) / 2 * (lo - .1), (y + ny) / 2 * (lo - .1), z0), ((x + nx) / 2 * (hi - .1), (y + ny) / 2 * (hi - .1), z1), .14, DARK, 5)
    ring8(lo, 23.35, .26, YELLOW, 6)
    ring8(hi - .1, 28.15, .32, LAMP, 6)
    box((0, -8.2, 27.75), (3.6, .5, .3), LAMP, .08, seg=1)
    # inside: warm ceiling lights, a cream core, the desk with its lamp and screen, the orange chair, a radio
    octa([(0, 23.3), (3.0 * K, 23.3), (3.0 * K, 28.4), (0, 28.4)], DARK)
    octa([(3.02 * K, 26.6), (3.08 * K, 26.6), (3.08 * K, 27.9), (3.02 * K, 27.9)], LAMP)
    for i in range(8):
        a = rad(45 * i)
        box((5.6 * cos(a), 5.6 * sin(a), 28.2), (2.2, .9, .35), LAMP, .08, rot=(0, 0, 45 * i + 90), seg=1)
    octa([(0, 23.3), (6.7 * K, 23.3), (6.7 * K, 24.3), (0, 24.3)], DARK)
    with at((0, -.15, 1.0)):
        box((-1.7, -5.7, 24.7), (5.6, 2.0, .35), STONED, .1)
        for x in (-4.2, .8):
            box((x, -5.7, 23.95), (.4, 1.7, 1.3), DARKD, .07, seg=1)
        box((-3.1, -5.2, 25.75), (2.0, .3, 1.5), DARKD, .1)
        box((-3.1, -5.38, 25.75), (1.65, .06, 1.15), "pblue:plastic", 0)
        sweep([(.6, -6.3, 24.85), (.9, -6.4, 25.6), (-.1, -6.6, 26.2)], .22, DARKD, k=6)
        lathe([(1.15, 0), (.75, .8), (0, 1.1)], YELLOW, (-.3, -6.8, 25.6), (28, 20, 0), n=12)
        ball_((-.3, -6.8, 25.7), .65, LAMP)
        box((3.1, -4.9, 24.45), (2.4, 2.4, .65), OCLOTH, .28)
        box((3.1, -3.85, 26.0), (2.4, .65, 2.6), OCLOTH, .3)
        cyl((3.1, -4.9, 23.7), .32, 1.0, DARKD, b=0, n=8)
        box((-6.0, -1.5, 24.8), (.9, 1.3, 3.0), DARKD, .16)
    # roof deck, 22 across
    octa([(0, 28.35), (9.5 * K, 28.35), (10.5 * K, 28.5), (11 * K, 28.9), (10.9 * K, 29.4), (10.2 * K, 29.85), (8.5 * K, 30.3), (0, 30.3)], DARK)
    octa([(0, 30.3), (8.0 * K, 30.3), (8.0 * K, 30.95), (7.7 * K, 31.15), (0, 31.15)], DARK)
    for i, (x, y) in enumerate(C8):
        nx, ny = C8[(i + 1) % 8]
        for t in (.2, .5, .8):
            cyl(((x + (nx - x) * t) * 8.02 * K, (y + (ny - y) * t) * 8.02 * K, 30.65), .18, .24, STONEL, (90, 0, 45 * i + 135), 0, 8)
    ring8(10.95 * K, 29.1, .26, DARKD, 6)
    ring8(8.0 * K, 31.0, .2, STONED, 6)
    for i, (x, y) in enumerate(C8):
        sweep([(x * 10.3 * K, y * 10.3 * K, 29.85), (x * 8.3 * K, y * 8.3 * K, 30.4)], .24, STONED, section=SQ, angle=30)
        nx, ny = C8[(i + 1) % 8]
        for t in (.25, .75):
            cyl(((x + (nx - x) * t) * 11.02 * K, (y + (ny - y) * t) * 11.02 * K, 29.1), .2, .3, STONEL, (90, 0, 45 * i + 135), 0, 8)
    # red beacon in the middle, horn to the left
    lathe([(0, 0), (2.2, 0), (2.2, .6), (1.8, .9), (1.8, 1.35), (0, 1.35)], DARKD, (-.8, -3.6, 31.1), n=20, scale=(1.1, 1.1, 1))
    dome((-.8, -3.6, 32.4), 1.75, 2.35, "g_red", 18)
    horn((-5.2, -4.6, 31.05), 200, 1.45)
    # mount of the searchlight stays on the tower
    x, y, z = LAMP_AT
    lathe([(0, 0), (1.4, 0), (1.4, .35), (.95, .55), (0, .55)], DARKD, (x, y, z), n=12)


def horn(p, turn=180, s=1.0, n=14):
    """A red horn on a short post. turn is the direction it shouts in, degrees from +X."""
    with at(p, (0, 0, turn), s):
        cyl((0, 0, .8), .28, 1.6, DARK, b=.05 if n > 10 else 0, n=6)
        box((0, 0, .15), (.9, .9, .3), DARKD, .08 if n > 10 else 0, seg=1)
        with at((0, 0, 1.85), (0, 90, 0)):
            lathe([(0, -1.0), (.55, -1.0), (.55, -.2), (.3, 0), (.36, .5), (.62, 1.05), (1.08, 1.55), (1.08, 1.75), (.9, 1.75)], RED, n=n)
            lathe([(.92, 1.72), (.45, 1.1), (0, .9)], REDD, n=n, inside=True)
        ball_((-1.0, 0, 1.85), .42, DARKD)


def lamp():
    """The searchlight: foot, yoke and a drum that looks down towards the front."""
    x, y, z = LAMP_AT
    with at((x * -.4, y * -.4, z * -.4), scale=1.4):
        searchlight(x, y, z)


def searchlight(x, y, z):
    cyl((x, y, z + .9), .55, .9, DARK, b=.1, n=10)
    box((x, y, z + 1.4), (4.0, 1.0, .5), DARK, .14)
    for s in (-1, 1):
        box((x + s * 1.9, y, z + 2.5), (.45, .9, 2.4), DARK, .14)
        cyl((x + s * 2.15, y, z + 3.1), .5, .35, DARKD, (0, 90, 0), .08, 10)
    with at((x, y - .2, z + 3.1), (105, 0, 0)):     # the drum's axis: front and a little down
        lathe([(0, -1.9), (.9, -1.9), (1.35, -1.5), (1.45, -.9), (1.65, -.6), (1.65, 1.1), (1.85, 1.3), (1.85, 1.85), (1.5, 1.85)], DARK, n=20)
        for h in (-.45, .9):
            torus((0, 0, h), 1.66, .13, DARKD, n=20, k=6)
        torus((0, 0, 1.85), 1.66, .18, DARKD, n=20, k=6)
        lathe([(1.55, 1.75), (1.0, 1.95), (0, 2.05)], LAMP, n=20)
        torus((0, 0, 1.88), 1.45, .13, YELLOW, n=20, k=5)


TOWER = {"GuardTower": guardtower, "Lamp": lamp}

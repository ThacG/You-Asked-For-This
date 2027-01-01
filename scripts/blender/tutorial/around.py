"""What hangs over the course, and the giant things on the desk around it."""
from coursekit import *  # noqa: F403
from library import roll


def clip_(x, z):
    """A black clip with its two wire ears."""
    with at((x, 0, z)):
        yz([(-.42, -.85), (-.3, -.85), (.0, .25), (.3, -.85), (.42, -.85), (.3, .45), (-.3, .45)], -.95, .95, "cink:gloss", .04)
        for s in (-1, 1):
            lean = s*.16
            sweep([(-.5, s*.2, .3), (-.5, s*.2+lean*.8, .95), (-.33, s*.2+lean*1.2, 1.4), (0, s*.2+lean*1.3, 1.55), (.33, s*.2+lean*1.2, 1.4), (.5, s*.2+lean*.8, .95), (.5, s*.2, .3)], .07, STEEL, 6)


def banner():
    def top(x):
        return 6.2+.5*(abs(x)/22)**2
    def spot(x, v):
        """v from 0 below to 1 above. The sheet hangs in soft waves and curls at its lower edge."""
        low = .35+.42*(x/22)**2+.1*sin(x*.3)
        z = low+(top(x)-low)*v
        return (x*(1-.012*(1-v)), .13*sin(x*.45)*(1-v*.6)-.25*max(0, .25-v)**1.2*3, z)
    n = 44
    sheet([[spot(-21.9+43.8*i/n, j/6) for j in range(7)] for i in range(n+1)][::1], "cbanner:sheet", .16, 50)
    def stitch(a, b, v0, v1):
        rows = []
        for i in range(3):
            t = i/2
            x, v = a+(b-a)*t, v0+(v1-v0)*t
            p = Vector(spot(x, v))
            d = Vector((0, 0, .13)) if abs(b-a) > abs(v1-v0) else Vector((.13, 0, 0))
            rows.append([tuple(p-d+Vector((0, -.1, 0))), tuple(p+d+Vector((0, -.1, 0)))])
        sheet(rows, "cred:sheet", .05, 50)
    m = 26
    for k in range(m):
        x = -20.6+41.2*(k+.1)/m
        for v in (.13, .87):
            stitch(x, x+41.2*.62/m, v, v)
    for s in (-1, 1):
        for k in range(4):
            stitch(s*20.75, s*20.75, .17+k*.18, .17+k*.18+.11)
    for x in (-19, 19):
        clip_(x, 6.35)
    sweep([(x, 0, 6.9-.35*(1-(x/22)**2)+.0) for x in (-22, -19, -12, -6, 0, 6, 12, 19, 22)], .09, "cbrown:sheet", 6)


def lantern():
    c, r = 2.9, 2.42
    drum([(.72*1, c-2.35)]+[(r*cos(rad(a))*(1.0), c+r*.98*sin(rad(a))) for a in range(-68, 69, 8)]+[(.72, c+2.35)], "g_yellow", n=26, angle=70)
    for a in range(-60, 61, 20):
        torus((0, 0, c+r*.98*sin(rad(a))), r*cos(rad(a))+.0, .05, "crib:sheet", n=26, k=5)
    for k in range(8):
        with at(rot=(0, 0, 45*k)):
            sweep([(r*1.005*cos(rad(a)), 0, c+r*.985*sin(rad(a))) for a in range(-70, 71, 14)], .04, "crib:sheet", 4)
    drum([(0, .08), (.7, .08), (.86, .16), (.9, .34), (.9, .62), (.8, .74), (0, .74)], "cbrown:board", n=20)
    drum([(0, 5.06), (.8, 5.06), (.92, 5.16), (.92, 5.46), (.8, 5.62), (.4, 5.7), (.3, 5.86), (0, 5.86)], "cbrown:board", n=20)
    drum([(.9, 5.24), (.95, 5.28), (.95, 5.36), (.9, 5.4)], GOLDD, n=20)
    sweep([(-.3, 0, 5.75), (-.34, 0, 6.2), (0, 0, 6.45), (.34, 0, 6.2), (.3, 0, 5.75)], .07, "cink:gloss", 6)
    torus((0, 0, 6.68), .26, .07, "cink:gloss", (90, 0, 90), 14, 6)
    drum([(0, -.0), (.1, 0), (.16, .08), (.1, .14)], GOLDD, n=8)


def string():
    """One line from end to end that carries the lanterns and the sheet. x 0 is the middle of the course, the height is measured from the top of the walls."""
    mid = 146
    up_ = 14                                                     # where the lanterns hang: 26 above the floor, walls are 12 high
    spots = [(0, .1), (60, up_), (110, up_), (128, up_+1.9), (172, up_+1.9), (196, up_), (236, up_), (292, .1)]
    for (a, za), (b, zb) in zip(spots, spots[1:]):
        sag = (b-a)*.035
        n = 10
        sweep([(a+(b-a)*i/n-mid, 0, za+(zb-za)*i/n-sag*4*(i/n)*(1-i/n)) for i in range(n+1)], .1, "cbrown:sheet", 5)
    for x, z in spots[1:-1]:
        ball((x-mid, 0, z), .22, "cbrown:sheet", n=8)
    for x in (0, 292):
        torus((x-mid, 0, .2), .5, .12, "cbrown:sheet", (90, 0, 0), 12, 6)


def desk_pencil():
    with at((0, 0, .0)):
        pencil(60, 6)


def desk_tape():
    with at((1.3, 0, 0)):
        roll(11.5, 7.2, 12, "cclear:gloss", CARDD, "ctape:gloss", rings=5)
        for a, w in ((-112, 16), (-60, 12), (25, 18), (95, 10), (165, 14)):               # light that falls through the layers, brightest in the middle
            for k, (part, m) in enumerate(((1, "cclearL:gloss"), (.4, "cclearH:gloss"))):
                q = 11.505+k*.005
                lathe([(q, .5), (q+.004, .6), (q+.004, 11.4), (q, 11.5)], m, n=3, arc=w*part, start=a+w*(1-part)/2)


def desk_mug():
    r = 9.6
    with at((-3.2, 0, 0)):
        drum([(0, .4), (7.2, .4), (7.4, 0), (8.2, 0), (9.1, .6), (r, 2.2), (r, 31.0), (r-.25, 31.7), (r-.7, 32), (r-1.1, 31.7), (r-1.3, 31), (r-1.3, 26.5)], "cmug:gloss", n=48, angle=50)
        drum([(r-1.3, 26.4), (0, 26.4)], "coffee:ceramic", n=40)
        drum([(r-1.32, 26.5), (r-1.9, 26.48)], "crema:ceramic", n=40)
        drum([(r+.02, 2.6), (r+.05, 2.8), (r+.05, 3.5), (r+.02, 3.7)], GOLDD, n=48)
        h = curve([(r-.8, 0, 25.5), (r+4.2, 0, 26.2), (r+6.5, 0, 22.5), (r+6.3, 0, 14), (r+4.0, 0, 8.6), (r-.8, 0, 8.2)], 5)
        sweep(h, 1, "cmug:gloss", section=[(1.35*cos(rad(a)), 2.0*sin(rad(a))) for a in range(0, 360, 36)], angle=60)


def desk_books():
    with at(rot=(0, 0, 90)):
        z = 0
        for (long, wide, high, cover, x, y, rot, corner, band) in ((48, 30, 8, "cbookB:board", 0, 0, 1, "cgold:board", GOLD), (44, 28, 9, "cbookR:board", .6, 1, -4, "ccardL:board", GOLD), (41, 26, 9, "cbookT:board", -.4, -1, 3, "cgold:board", "cpage:sheet")):
            book((x, y, z), long, wide, high, cover, rot, corner=corner, band=band, layers=9)
            z += high


def desk_lamp():
    M, MD = "cbrass:gilt", "cbrassD:gilt"
    with at((-5.5, 0, 0)):
        drum([(0, 0), (13.4, 0), (14, .6), (14, 2.2), (13.2, 3.2), (11.6, 3.5), (11.2, 4.1), (11.2, 5.0), (10.4, 5.9), (6.4, 6.6), (4.6, 7.4), (4.2, 8.6), (0, 8.6)], M, n=48)
        drum([(14.0, 1.1), (14.15, 1.2), (14.15, 1.7), (14.0, 1.8)], MD, n=48)
        for s in (-1, 1):
            ball((s*3.1, 0, 10.2), (1.9, 1.9, 1.9), M, n=16)
        cyl((0, 0, 10.2), 1.35, 9.4, MD, (0, 90, 0), .3, 16)
    a, k, e = (-5.5, 0, 10.2), (-10.0, 0, 42), (3.0, 0, 62.5)
    for y in (-1.35, 1.35):
        sweep([(a[0], y, a[2]), (k[0], y, k[2])], 1.05, M, 10)
        sweep([(k[0], y*.8, k[2]), (e[0], y*.8, e[2])], .95, M, 10)
    for p, r in ((k, 2.5), (e, 2.1)):
        with at(p, (90, 0, 0)):
            drum([(0, -r*1.05), (r*.72, -r*1.05), (r, -r*.72), (r, r*.72), (r*.72, r*1.05), (0, r*1.05)], MD, n=24)
            for s in (-1, 1):
                drum([(0, r*1.05), (r*.4, r*1.05), (r*.4, r*1.3), (0, r*1.3)] if s > 0 else [(0, -r*1.3), (r*.4, -r*1.3), (r*.4, -r*1.05), (0, -r*1.05)], M, n=14)
    with at((9.0, 0, 55.8), (0, -24, 0)):                          # the shade looks down on the course
        S = "cmug:gilt"
        drum([(10.6, -6.2), (10.8, -5.9), (10.6, -5.5), (9.3, -1.2), (7.0, 3.2), (4.4, 6.0), (3.1, 6.8), (3.0, 9.4), (2.4, 10.3), (0, 10.5)], S, n=44, angle=40)
        drum([(10.6, -6.15), (9.1, -1.4), (6.8, 2.8), (4.0, 5.6), (0, 6.0)], "cwarm:gloss", n=44, inside=True)
        torus((0, 0, -6.1), 10.62, .26, M, n=44, k=6)
        drum([(0, -5.0), (2.2, -4.5), (3.5, -2.6), (3.6, -.6), (2.4, 1.8), (1.8, 6.6), (0, 6.6)], "g_warm", n=20, angle=70)
        drum([(3.1, 7.0), (3.25, 7.1), (3.25, 7.9), (3.1, 8.0)], M, n=28)
        drum([(0, 10.4), (.8, 10.4), (.9, 11.2), (.5, 11.8), (0, 11.9)], M, n=14)
    sweep(curve([(e[0], 0, e[2]+1.2), (5.6, 0, 65.2), (6.4, 0, 65.0)], 4), 1.0, M, 10)
    sweep(curve([(-16.5, 8, 2.0), (-18.5, 12, .6), (-17, 16, .5), (-12, 18, .5)], 4), .45, "cink:gloss", 7)


MODELS = {"Banner": banner, "Lantern": lantern, "LanternString": string, "DeskPencil": desk_pencil, "DeskTape": desk_tape, "DeskMug": desk_mug, "DeskBooks": desk_books, "DeskLamp": desk_lamp}

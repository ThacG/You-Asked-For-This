"""What hangs on the walls and runs along the gallery: the portrait and its eyes, the mirror, the moon window and the old rail."""
from manorkit import *  # noqa: F403

EYES = ((-.66, 5.55), (.66, 5.55))


def scroll(x, z, r, turn=0, s=1, y=-.3, th=.13, m=GOLDL):
    """A little curl of carved gold."""
    pts = []
    for i in range(9):
        a = rad(turn) + s * i * rad(52)
        k = r * (1 - i * .085)
        pts.append((x + cos(a) * k, y, z + sin(a) * k))
    sweep(pts, th, m, 4)


def moulding(pts, y, r, m=GOLD):
    sweep([(x, y, z) for x, z in pts], r, m, 6, closed=True, angle=50)


def dome(cx, cz, rx, rz, back, deep, m, n=16, rings=(.0, .5, .82, 1.0)):
    """A soft painted relief: an oval that swells towards the front and is shaded smoothly."""
    bm = bmesh.new()
    mid = bm.verts.new((cx, back - deep, cz))
    loops = [[bm.verts.new((cx + rx * r * cos(2 * pi * i / n), back - deep * max(0, 1 - r * r) ** .5, cz + rz * r * sin(2 * pi * i / n))) for i in range(n)] for r in rings[1:]]
    for i in range(n):
        bm.faces.new([mid, loops[0][i], loops[0][(i + 1) % n]])
    for a, b in zip(loops, loops[1:]):
        for i in range(n):
            bm.faces.new([a[i], b[i], b[(i + 1) % n], a[(i + 1) % n]])
    emit(bm, m, 80)


def eyeportrait():
    """A cheerful gentleman with a grey wig and a great moustache. His eyeballs are white here; what looks around is the model Eyes."""
    face([(-2.8, .2, .7), (2.8, .2, .7), (2.8, .2, 7.8), (-2.8, .2, 7.8)], "mncanvas:cloth")
    dome(0, 5.0, 2.45, 2.75, .2, .08, "mnback:cloth", 20, (0, .6, 1.0))

    # the frame: one carved moulding, its profile carried round the four corners
    bm = bmesh.new()
    loops = []
    for inset, y in ((0, .5), (0, -.16), (.14, -.42), (.3, -.34), (.4, -.2), (.52, -.22), (.6, -.4), (.72, -.14), (.72, .2)):
        w, z0, z1 = 3.3 - inset, .3 + inset, 8.2 - inset
        loops.append([bm.verts.new(p) for p in ((-w, y, z0), (w, y, z0), (w, y, z1), (-w, y, z1))])
    for p, q in zip(loops, loops[1:]):
        for i in range(4):
            bm.faces.new((p[i], p[(i + 1) % 4], q[(i + 1) % 4], q[i]))
    emit(bm, GOLD, 40)

    def carve(pts, th, y=-.45, m=GOLDL):
        sweep([(x, y, z) for x, z in pts], th, m, 6, angle=70)

    def curl(x, z, r, turn, s, th, y=-.45):
        at = [(rad(turn) + s * i * rad(50), r * (1 - i * .1)) for i in range(8)]
        carve([(x + cos(a) * k, z + sin(a) * k) for a, k in at], [th * t for t in (.6, 1, 1.1, 1, .9, .75, .6, .45)], y)

    for sx in (-1, 1):
        for sz, z in ((-1, .66), (1, 7.84)):                       # every corner: a boss and two leaves that curl away
            dome(sx * 2.94, z, .46, .46, -.2, .34, GOLDL, 10, (0, .55, 1.0))
            carve([(sx * 2.8, z + sz * .22), (sx * 2.2, z + sz * .36), (sx * 1.6, z + sz * .1)], [.2, .17, .09])
            curl(sx * 1.6, z - sz * .1, .22, 90 * sz, sx * sz, .1)
            carve([(sx * 3.16, z - sz * .25), (sx * 3.3, z - sz * .85), (sx * 2.98, z - sz * 1.45)], [.2, .17, .09])
            curl(sx * 2.98, z - sz * 1.22, .22, -90 * sz, -sx * sz, .1)
        curl(sx * 3.12, 4.62, .32, -90, sx, .13)                    # a double scroll half way up
        curl(sx * 3.12, 3.98, .32, 90, -sx, .13)
        dome(sx * 2.98, 4.3, .24, .24, -.3, .26, GOLDL, 8, (0, 1.0))
        curl(sx * .78, 8.28, .42, 180 if sx > 0 else 0, -sx, .17)   # the crest and the foot
        carve([(sx * 1.2, 8.2), (sx * 1.7, 8.34), (sx * 2.0, 8.12)], [.15, .13, .07])
        curl(sx * .74, .42, .34, 180 if sx > 0 else 0, sx, .14)
    dome(0, 8.45, .42, .53, -.15, .36, GOLDL, 12, (0, .55, 1.0))
    dome(0, .44, .46, .4, -.2, .34, GOLDL, 12, (0, .55, 1.0))

    # coat with a standing collar, waistcoat, gold edged lapels, the ruffle
    xz([(-2.55, 1.02), (2.55, 1.02), (2.45, 2.0), (2.05, 2.75), (1.35, 3.3), (.6, 3.55), (-.6, 3.55), (-1.35, 3.3), (-2.05, 2.75), (-2.45, 2.0)], .06, .22, "mncoat:velvet", 0)
    face([(-.62, -.07, 1.02), (.62, -.07, 1.02), (.85, -.07, 3.3), (-.85, -.07, 3.3)], "mnwoodL:velvet")
    for s in (-1, 1):
        sweep([(s * .55, -.1, 3.45), (s * 1.3, -.13, 2.85), (s * .92, -.12, 2.3), (s * .68, -.11, 1.02)], [.15, .2, .1, .08], "mncoat:velvet", 8, angle=80)
        sweep([(s * .66, -.2, 3.45), (s * 1.48, -.22, 2.86), (s * 1.08, -.2, 2.28), (s * .82, -.18, 1.02)], .055, GOLD, 5, angle=80)
        for z in (1.45, 1.95):
            ball_((s * .42, -.14, z), .1, GOLDL)
    for x, z, rx, rz, y in ((0, 3.24, .72, .3, -.1), (-.22, 2.82, .46, .38, -.14), (.22, 2.8, .46, .38, -.16), (-.12, 2.36, .36, .36, -.2), (.14, 2.14, .32, .34, -.22)):
        dome(x, z, rx, rz, y, .2, CREAM, 12, (0, .6, 1.0))

    # the wig: a soft mass behind, rolls at the sides and waves swept back from the forehead
    dome(0, 5.55, 2.02, 1.85, .1, .24, "mnhair:coat", 24, (0, .55, .85, 1.0))
    dome(0, 5.0, 1.38, 1.66, -.02, .34, "mnskin:coat", 24, (0, .4, .7, .9, 1.0))

    def lock(pts, th):
        sweep(pts, th, "mnhair:coat", 7, angle=100)

    for s in (-1, 1):
        dome(s * 1.4, 4.9, .25, .36, -.14, .12, "mnskin:coat", 10, (0, .6, 1.0))
        lock([(s * .02, -.3, 6.5), (s * .5, -.36, 6.92), (s * 1.05, -.32, 6.82), (s * 1.45, -.24, 6.35), (s * 1.62, -.16, 5.8)], [.14, .33, .36, .3, .18])
        lock([(s * .2, -.16, 7.0), (s * .9, -.16, 7.16), (s * 1.55, -.12, 6.75), (s * 1.86, -.1, 6.05)], [.1, .27, .3, .2])
        for z, x, r in ((5.45, 1.72, .34), (4.8, 1.76, .36), (4.18, 1.6, .32)):      # three rolled curls
            at = [(rad(100) + i * rad(52), r * (1 - i * .09)) for i in range(8)]
            lock([(s * (x - cos(a) * k), -.2 - i * .012, z + sin(a) * k) for i, (a, k) in enumerate(at)], [.13, .19, .2, .19, .17, .14, .11, .07])

    # eyes: the white, a lid and a brow; soft cheeks, a round nose, the moustache, a smile and a chin
    for x, z in EYES:
        s = 1 if x > 0 else -1
        disc(x, z, -.3, .5, .45, "mnwhite:coat", .1, 20)
        sweep([(x - .54, -.38, z + .12), (x - .3, -.42, z + .4), (x, -.43, z + .47), (x + .3, -.42, z + .4), (x + .54, -.38, z + .12)], .07, "mnskinD:coat", 5, angle=90)
        sweep([(x - s * .45, -.37, z + .72), (x, -.44, z + .92), (x + s * .5, -.36, z + .68)], [.07, .13, .05], "mnwoodD:coat", 6, angle=90)
        dome(s * .86, 4.62, .36, .26, -.285, .05, "mnrose:coat", 14, (0, .6, 1.0))
        sweep([(0, -.46, 4.3), (s * .34, -.52, 4.14), (s * .72, -.48, 4.12), (s * 1.02, -.42, 4.28), (s * 1.12, -.4, 4.55), (s * .98, -.4, 4.62)], [.14, .2, .16, .11, .06, .03], "mnhair:coat", 8, angle=100)
    dome(0, 4.66, .38, .46, -.28, .32, "mnskinD:coat", 14, (0, .55, .85, 1.0))
    sweep([(-.52, -.32, 3.94), (-.26, -.36, 3.78), (0, -.37, 3.73), (.26, -.36, 3.78), (.52, -.32, 3.94)], [.04, .075, .085, .075, .04], "mncoat:coat", 6, angle=90)
    dome(0, 3.52, .42, .2, -.22, .12, "mnskin:coat", 12, (0, .6, 1.0))


def eyes():
    """Irises that sit on the white of the portrait and slide 0.45 towards the loot."""
    for x, z in EYES:
        disc(x, z - .02, -.405, .27, .27, "mnwood:coat", .05, 10)
        disc(x, z - .02, -.455, .15, .15, BLACK, .04, 8)
        disc(x - .08, z + .08, -.495, .06, .06, WHITE, .025, 6)


def mirrorframe():
    w, top = 2.75, 9.0
    bow = [(w * cos(pi * i / 12), 7.3 + (top - 7.3) * sin(pi * i / 12) ** .8) for i in range(13)]
    out = [(-w, 1.3), (w, 1.3)] + bow
    xz(out, .42, .22, "mnmirror:shiny", 0)
    # the light that lies across the glass
    for x, z, k, t in ((-1.3, 6.4, 2.6, .42), (-.35, 6.9, 1.7, .16), (.55, 2.5, 1.6, .2)):
        face([(x - t / 2, .19, z), (x + t / 2, .19, z), (x + t / 2 + k * .7, .19, z + k), (x - t / 2 + k * .7, .19, z + k)], "mnmirrorL:shiny")
    sweep([(x, 0, z) for x, z in out], .42, GOLD, 8, closed=True, angle=50)
    sweep([(x * .88, -.3, 1.62 + (z - 1.3) * .945) for x, z in out], .13, GOLDL, 4, closed=True)
    B((0, .2, 1.0), (6.4, .5, .6), GOLDD, .14)
    for s in (-1, 1):
        xz([(s * 3.45, 0), (s * 2.3, 0), (s * 1.7, .8), (s * 3.2, .9)][::-s], .45, .8, GOLD, .14)
        ball_((s * 3.05, -.05, 1.6), .42)
        ball_((s * 2.9, -.05, 7.3), .4)
        scroll(s * 2.05, 9.0, .5, 90 - s * 40, -s, -.15, .15)
        scroll(s * .7, 9.75, .52, 90, -s, -.15, .16)
        scroll(s * 1.2, .72, .34, 180 if s < 0 else 0, s, -.35)
    ico((0, -.1, 9.85), (.75, .4, .8), GOLDL, 1, angle=80)
    ball_((0, -.1, 10.65), .34)
    ball_((0, -.3, .9), .38)


def fold(x0, x1, zs, pinch, y, m, waves=4, depth=.32, cols=12):
    """A hanging curtain from x0 to x1, gathered at the heights in pinch: {z: (from, to)}."""
    rows = []
    for z in zs:
        a, b = pinch.get(z, (x0, x1))
        rows.append([(a + (b - a) * i / cols, y - depth * abs(sin(i * waves * pi / cols)), z) for i in range(cols + 1)])
    grid(rows, m)


def grid(rows, m, angle=40):
    """One-sided skin: along a row towards +x, rows going up, it shows to the front."""
    bm = bmesh.new()
    vs = [[bm.verts.new(p) for p in r] for r in rows]
    for a, b in zip(vs, vs[1:]):
        for j in range(len(a) - 1):
            bm.faces.new((a[j], a[j + 1], b[j + 1], b[j]))
    emit(bm, m, angle)


def arch_line(w, spring, apex, n=8):
    """A pointed gothic arch from the right foot over the tip to the left foot."""
    right = []
    r = (w * w + (apex - spring) ** 2) / (2 * w)
    cx = w - r
    a1 = math.atan2(apex - spring, -cx)
    for i in range(n + 1):
        a = a1 * i / n
        right.append((cx + r * cos(a), spring + r * sin(a)))
    return right + [(-x, z) for x, z in right[::-1][1:]]


def moonwindow():
    spring, apex = 13.8, 19.2
    top = arch_line(4.0, spring, apex)
    xz([(-4.0, 1.6), (4.0, 1.6)] + top, 1.0, .3, "mnnight:coat", 0)
    # the night sky: lighter towards the trees, clouds and the moon
    xz([(-4.0, 1.6), (4.0, 1.6), (4.0, 7.4), (1.6, 6.6), (-.8, 7.8), (-4.0, 6.8)], .69, .02, "mnnightM:coat", 0)
    for x, z, a, b in ((-1.9, 12.6, 1.7, .55), (-.9, 13.1, 1.1, .6), (1.8, 10.2, 2.0, .5), (2.6, 10.8, 1.0, .5), (-2.0, 8.6, 1.6, .4), (1.3, 14.4, 1.4, .42)):
        disc(x, z, .66, a, b, "mnnightL:coat", .02, 12)
    disc(1.05, 14.4, .62, 1.7, 1.7, "g_warm", .06, 14)
    for x, z, r in ((.45, 15.0, .28), (1.35, 14.2, .36), (.75, 13.8, .18)):
        disc(x, z, .55, r, r, "mncream:coat", .02, 8)
    for x, h in ((-3.1, 4.6), (-1.9, 3.5), (-.6, 4.0), (.7, 3.0), (2.0, 4.4), (3.2, 3.6)):
        xz([(x - .85, 1.6), (x + .85, 1.6), (x + .4, h * .75), (x + .55, h * .75), (x, h + .5), (x - .55, h * .75), (x - .4, h * .75)], .64, .03, "mnblack:coat", 0)
    # the stone-dark wood of the frame and its tracery
    sweep([(4.0, 0, 1.6)] + [(x, 0, z) for x, z in top] + [(-4.0, 0, 1.6)], .55, WOOD, section=SQ, angle=30)
    sweep([(x * 1.13, -.15, 1.6 + (z - 1.6) * 1.02) for x, z in top], .16, GOLDD, 4)
    for x in (-2.0, 0, 2.0):
        B((x, .2, (1.6 + 12.8) / 2), (.22, .55, 11.2), WOODD, .05)
    for i in range(4):
        cx = -3.0 + 2.0 * i
        sweep([(x + cx, .2, z) for x, z in arch_line(1.0, 12.6, 14.9, 4)], .15, WOODD, 4)
    for s in (-1, 1):
        sweep([(s * 2.0, .2, 14.8), (s * 1.6, .2, 16.4), (s * .2, .2, 18.6)], .15, WOODD, 4)
    torus((0, .2, 17.0), .65, .11, WOODD, (90, 0, 0), n=12, k=4)
    for z in (6.6,):
        B((0, .2, z), (8.0, .5, .26), WOODD, .05)
    B((0, -.1, 1.0), (10.0, 1.6, .7), WOOD, .14)
    B((0, .1, .35), (9.0, 1.2, .7), WOODD, .12)
    # curtains, tied back with gold cord
    for s in (-1, 1):
        zs = [1.0, 3.6, 6.2, 7.6, 9.6, 13.0, 17.0, 20.3]
        sx = lambda a, b: tuple(sorted((s * a, s * b)))
        pinch = {1.0: sx(3.5, 6.0), 3.6: sx(3.9, 5.95), 6.2: sx(4.6, 5.95), 7.6: sx(5.0, 5.95), 9.6: sx(4.4, 5.95), 13.0: sx(3.5, 5.95), 17.0: sx(2.2, 5.95), 20.3: sx(.4, 5.95)}
        fold(*sx(.4, 5.95), zs, pinch, -.55, PLUM, 4, .42)
        B((s * 5.45, -.95, 7.6), (1.35, .3, .55), GOLD, .1)
        lathe([(0, 7.2), (.3, 7.0), (.26, 6.4), (.45, 5.5), (0, 5.55)], GOLDL, (s * 5.2, -1.0, 0), n=8, angle=20)
        ball_((s * 5.2, -1.0, 7.25), .26)
        sweep([(s * 5.9, -1.0, 1.15), (s * 3.6, -1.0, 1.15)], .12, GOLD, 4)
    rod((-5.9, -.6, 20.7), (5.9, -.6, 20.7), .26, GOLD, 8)
    for s in (-1, 1):
        ball_((s * 6.0, -.6, 20.7), .5)
    for i in range(6):
        x = -5.4 + 1.8 * i
        xz([(x, 20.7), (x, 19.8), (x + .45, 19.1), (x + .9, 18.85), (x + 1.35, 19.1), (x + 1.8, 19.8), (x + 1.8, 20.7)], -.9, .16, PLUMD, .03)
        sweep([(x, -1.12, 19.8), (x + .45, -1.12, 19.1), (x + .9, -1.12, 18.85), (x + 1.35, -1.12, 19.1), (x + 1.8, -1.12, 19.8)], .08, GOLD, 4)
        ball_((x + .9, -1.05, 18.7), .2)
    B((0, -.6, 21.3), (11.2, .7, .6), WOOD, .14)
    ball_((0, -.6, 21.75), .3)


def oldrail():
    """10 long and 4 high, stretched by the game to the length it needs."""
    span(-5, 5, -.5, .5, 0, .32, WOODD, 0)
    for i in range(6):
        x = -4.45 + 8.9 * (i + .5) / 6
        lathe([(.34, .3), (.22, .7), (.44, 1.3), (.18, 2.45), (.32, 3.25)], WOODL, (x, 0, 0), n=6, angle=70)
    span(-5, 5, -.42, .42, 3.2, 3.45, WOODD, 0)
    span(-5, 5, -.5, .5, 3.45, 3.95, WOOD, .18)
    rod((-5, -.52, 3.62), (5, -.52, 3.62), .07, GOLD, 4)
    for s in (-1, 1):
        B((s * 4.72, 0, 1.85), (.56, .7, 3.7), WOOD, 0)
        B((s * 4.72, -.37, 1.85), (.26, .05, 2.4), GOLDD, 0)
        lathe([(.2, 3.9), (.3, 4.12), (0, 4.4)], GOLDL, (s * 4.72, 0, 0), n=6)


WALLS = {"EyePortrait": eyeportrait, "Eyes": eyes, "MirrorFrame": mirrorframe, "MoonWindow": moonwindow, "OldRail": oldrail}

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


def eyeportrait():
    """A gentleman in a white wig. His eyeballs are white here; what looks around is the model Eyes."""
    xz([(-3.0, .5), (3.0, .5), (3.0, 8.0), (-3.0, 8.0)], .4, .3, "mncanvas:cloth", 0)
    # the frame: a broad moulding, two beads and carved corners
    for x0, x1, z0, z1 in ((-3.5, 3.5, .1, .95), (-3.5, 3.5, 7.55, 8.4), (-3.5, -2.65, .95, 7.55), (2.65, 3.5, .95, 7.55)):
        span(x0, x1, -.2, .5, z0, z1, GOLD, .18)
    moulding([(-2.62, .98), (2.62, .98), (2.62, 7.52), (-2.62, 7.52)], -.2, .12, GOLDL)
    rail([(-3.38, -.2, .24), (3.38, -.2, .24)], .12, GOLDD)
    for sx in (-1, 1):
        for z, t in ((.55, 90 if sx < 0 else 0), (7.95, 180 if sx < 0 else 270)):
            ball_((sx * 3.05, -.22, z), .42, GOLDL)
        disc(sx * 3.07, 4.25, -.2, .3, .42, GOLDL, .16, 6)
    for s in (-1, 1):
        scroll(s * .65, 8.45, .46, 90, -s)
    ball_((0, -.22, 8.5), .46, GOLDL)
    disc(0, .42, -.2, .5, .32, GOLDL, .2, 6)
    # coat, lapels, cravat
    xz([(-2.62, 1.0), (2.62, 1.0), (2.5, 2.2), (1.7, 3.0), (.7, 3.55), (-.7, 3.55), (-1.7, 3.0), (-2.5, 2.2)], .15, .3, "mncoat:velvet", .12)
    for s in (-1, 1):
        xz([(s * .45, 3.6), (s * 1.35, 3.1), (s * .8, 1.0), (s * .45, 1.0)][::s], -.14, .1, "mncoat:cloth", .03)
        for z in (1.6,):
            disc(s * 1.25, z, -.2, .16, .16, GOLDL, .1, 6)
    for z, w in ((3.3, .72), (2.75, .58), (2.25, .44), (1.8, .3)):
        disc(0, z, -.1, w, .4, WHITE, .18, 8)
    ball_((0, -.4, 3.55), .2)
    # head, ears and wig
    ico((0, -.03, 5.15), (1.45, .42, 1.75), "mnskin:coat", 1, angle=80)
    for x, z, rx, rz in ((-1.55, 5.9, .7, .75), (1.55, 5.9, .7, .75), (-1.75, 4.85, .62, .62), (1.75, 4.85, .62, .62), (-1.55, 3.95, .55, .55), (1.55, 3.95, .55, .55),
                          (-.85, 6.75, .78, .62), (.85, 6.75, .78, .62), (0, 7.02, .8, .5)):
        ico((x, .02, z), (rx, .38, rz), "mnhair:cloth", 1, angle=80)
        if z > 6:
            scroll(x, z, rz * .55, 40, 1 if x > 0 else -1, -.35, .09, "mnhair:coat")
    # eyes: the white, the lids and the brows
    for x, z in EYES:
        disc(x, z, -.3, .58, .5, "mnwhite:coat", .1, 12)
        sweep([(x - .66, -.4, z + .28), (x, -.44, z + .58), (x + .66, -.4, z + .28)], .09, "mnskinD:coat", 3)
        sweep([(x - .62, -.34, z + .86), (x, -.4, z + 1.05), (x + .62, -.34, z + .92)], .12, "mnhair:coat", 4)
    ico((0, -.34, 4.85), (.36, .3, .52), "mnskinD:coat", 1, angle=80)
    for s in (-1, 1):
        sweep([(s * .05, -.45, 4.32), (s * .55, -.45, 4.12), (s * 1.05, -.4, 4.2), (s * 1.28, -.36, 4.55)], [.24, .24, .14, .05], "mnhair:cloth", 4)
    sweep([(-.42, -.38, 3.92), (0, -.4, 3.8), (.42, -.38, 3.94)], .07, "mncoat:coat", 4)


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

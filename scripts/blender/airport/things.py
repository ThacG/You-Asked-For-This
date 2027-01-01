"""Luggage, the cabinet with sweets and toys, the rope posts and the desk of the control room with its lever."""
import math
from airkit import *  # noqa: F403


def trunk(c, size, m, turn=0., trim="ahideBD:hide", metal=BRS, straps=True, rot=(0, 0), bv=.16):
    """A case that lies flat, c the middle of its underside, its handle to the front."""
    w, d, h = size
    with at(c, (rot[0], rot[1], turn)):
        box((0, 0, h / 2), (w, d, h), m, bv, seg=1)
        plank((0, 0, h * .6), (w + .05, d + .05, .09), trim, 0)
        if straps:
            for s in SIDES:
                plank((s * w * .29, 0, h / 2), (.3, d + .09, h + .07), trim, 0)
                plank((s * w * .29, -d / 2 - .07, h * .6), (.38, .08, .32), metal, 0)
        else:
            for s in SIDES:
                plank((s * w * .29, -d / 2 - .05, h * .6), (.34, .1, .36), metal, 0)
        for sx in SIDES:                                      # corners of leather
            for z in (.16, h - .16):
                plank((sx * (w / 2 - .17), -d / 2 + .15, z), (.42, .42, .4), trim, 0)
        sweep([(-.45, -d / 2, h * .5), (-.4, -d / 2 - .22, h * .44), (.4, -d / 2 - .22, h * .44), (.45, -d / 2, h * .5)], .075, trim, 4, caps=False)


def luggagepile():
    trunk((-.3, -.6, 0), (5.2, 3.6, 2.35), "ahideB:hide", straps=False)
    trunk((.4, 1.9, 0), (5.4, 1.7, 2.3), "ahideN:hide", 180, straps=False)
    trunk((-.1, -.35, 2.38), (4.3, 3.0, 1.85), "ahideG:hide", 4, straps=False)
    trunk((2.55, .7, 2.32), (2.6, 2.6, 1.3), "ahideR:hide", -10, straps=False)
    trunk((1.75, .25, 4.24 - .58), (3.9, 2.6, 1.55), "ahideR:hide", -8)
    trunk((-1.55, .2, 4.26), (3.5, 2.5, 1.95), "ahideC:hide", 6, "ahideT:hide")
    with at((-3.55, -.5, .1), (0, 0, 0)):                     # one that leans on the others
        with at((0, 0, 0), (0, 14, 0)):
            box((0, 0, 1.95), (1.3, 3.0, 3.9), "ahideT:hide", .16, seg=1)
            for s in SIDES:
                plank((0, s * .85, 1.95), (1.38, .3, 3.98), "ahideBD:hide", 0)
                plank((-.72, s * .85, 2.3), (.08, .4, .32), BRS, 0)
            plank((.12, 0, 1.95), (.1, 3.06, 3.96), "ahideBD:hide", 0)
            sweep([(0, -.5, 3.9), (0, -.4, 4.15), (0, .4, 4.15), (0, .5, 3.9)], .08, "ahideBD:hide", 4, caps=False)
    lathe([(1.36, 0), (1.42, .1), (1.42, 1.72), (1.5, 1.76), (1.5, 2.2), (1.38, 2.32), (0, 2.38)], ["ahideN:hide", "ahideN:hide", "ahideT:hide", "ahideN:hide", "ahideT:hide", "ahideN:hide"], (3.05, -1.2, 0), n=16, angle=40)
    sweep([(2.5, -1.2, 2.36), (2.65, -1.2, 2.62), (3.45, -1.2, 2.62), (3.6, -1.2, 2.36)], .07, "ahideBD:hide", 4, caps=False)
    plank((-1.4, -2.43, 1.0), (.8, .05, .55), "apaper:paper", 0, (0, 0, 0))
    plank((.9, -1.9, 3.2), (.6, .05, .5), "alemon:paper", 0, (0, 8, 4))


def caster(x, y, r=.74):
    with at((x, y, 0)):
        with at((0, 0, r), (0, 90, 0)):
            lathe([(0, -.2), (r - .1, -.2), (r, -.1), (r, .1), (r - .1, .2), (0, .2)], TIRE, n=12, angle=40)
            lathe([(0, -.25), (r * .5, -.25), (r * .5, .25), (0, .25)], STLL, n=7, angle=35)
        for s in SIDES:
            yz([(-.14, r - .16), (.14, r - .16), (.42, r * 2.0), (-.42, r * 2.0)], s * .33 - .05, .1, STLL, 0)
        plank((0, 0, r * 2.05), (.8, .9, .16), STLL, 0)


def luggagecart():
    """The handle is at the back (+y)."""
    for sx in SIDES:
        for y in (-3.5, 3.1):
            caster(sx * 1.9, y)
    z = 1.6
    sweep(soft([(2.3, 4.0, z), (2.3, -4.3, z), (-2.3, -4.3, z), (-2.3, 4.0, z), (2.3, 4.0, z)], .6, 2), .2, STLL, 6)
    span(-2.2, 2.2, -4.1, 3.9, 1.47, 1.63, STLD, 0)
    n = 6
    for i in range(n):
        plank((-1.8 + i * .72, -.15, 1.75), (.66, 8.0, .24), ("aplank:planks", "aplankD:planks")[i in (1, 4)], .04 if i in (0, 5) else 0)
    for y in (-3.4, 0, 3.3):
        for x in (-1.8, 1.8):
            with at((x, y, 1.87), (-90, 0, 0)):
                stud(0, 0, 0, .1, STLL)
    # the bow with its grid and a rubber grip
    sweep(soft([(2.2, 4.0, 1.3), (2.2, 4.05, 6.2), (2.2, 4.35, 6.8), (-2.2, 4.35, 6.8), (-2.2, 4.05, 6.2), (-2.2, 4.0, 1.3)], .6, 2), .17, STLL, 7)
    cylb((-1.5, 4.35, 6.8), (1.5, 4.35, 6.8), .25, IRN, 8, 0)
    for zz in (2.6, 3.8, 5.0):
        sweep([(-2.2, 4.03, zz), (2.2, 4.03, zz)], .1, STLL, 5, caps=False)
    for x in (-1.1, 0, 1.1):
        sweep([(x, 4.03, 1.3), (x, 4.03, 5.0)], .09, STLL, 5, caps=False)
    for s in SIDES:
        bar((s * 2.2, 4.0, 2.9), (s * 2.2, 2.9, 1.65), .15, STLL)


def teddy(x, y, z, s=1., m="ateddy:fur", turn=0.):
    with at((x, y, z), (0, 0, turn), s):
        ico((0, 0, .42), (.42, .36, .46), m, 1)
        ico((0, -.06, 1.06), (.36, .32, .33), m, 1)
        ico((0, -.32, .98), (.19, .17, .15), "ateddyL:fur", 0)
        for k in SIDES:
            ico((k * .27, 0, 1.34), (.13, .09, .13), m, 0)
            ico((k * .26, -.4, .17), (.17, .26, .17), m, 0)
            ico((k * .42, -.16, .58), (.13, .15, .26), m, 0)
            stud(k * .14, -.3, 1.16, .05, INKM)
        stud(0, -.44, 1.03, .06, INKM)


def jar(x, y, z, r, h, sweets, lid):
    """A sweet jar: what is inside shows through, so it is drawn as the sweets themselves."""
    lathe([(r * .9, z), (r, z + h * .12), (r, z + h * .68), (r * .74, z + h * .78)], sweets, (x, y, 0), n=7, angle=50)
    lathe([(r * .84, z + h * .76), (r * .84, z + h * .94), (r * .5, z + h), (0, z + h)], lid, (x, y, 0), n=7, angle=40)


def flacon(x, y, z, m, top, s=1.):
    """Perfume: a low square flacon with a round stopper."""
    with at((x, y, z), (0, 0, 0), s):
        plank((0, 0, .26), (.62, .32, .52), m, 0)
        plank((0, 0, .58), (.2, .18, .12), BRSD, 0)
        ico((0, 0, .76), (.17, .17, .17), top, 0)


def giftbox(x, y, z, size, m, ribbon):
    w, d, h = size
    plank((x, y, z + h / 2), size, m, .04)
    plank((x, y, z + h / 2), (w * .16, d + .03, h + .03), ribbon, 0)
    for s in SIDES:
        plank((x + s * .13, y, z + h + .08), (.26, .12, .12), ribbon, 0, (0, s * 30, 0))


def sweetscabinet():
    W, D = 11.6, 3.5
    kit.rbox((0, 0, 0), (W, D, .4), BRSD, .5, .06, seg=2, bseg=1)
    kit.rbox((0, 0, .4), (W - .3, D - .25, 2.35), WALN, .5, 0, seg=2, bseg=1)
    kit.rbox((0, 0, 2.72), (W + .1, D + .1, .28), BRS, .5, .07, seg=2, bseg=1)
    for i in range(4):                                        # doors below
        x = -4.05 + i * 2.7
        plank((x, -D / 2 + .1, 1.55), (2.45, .1, 1.95), WALNL, .03)
        plank((x, -D / 2 + .05, 1.55), (1.9, .06, 1.4), WALND, 0)
        stud(x + (.95 if i % 2 == 0 else -.95), -D / 2 + .05, 1.7, .11, BRSL, 6)
    # back wall, posts, glass, shelves
    plank((0, D / 2 - .22, 5.6), (W - .8, .2, 5.4), WALN, 0)
    plank((0, D / 2 - .34, 5.6), (W - 1.0, .06, 5.3), "acreamL:paper", 0)
    for s in SIDES:
        for y in (-D / 2 + .22, D / 2 - .22):
            cylb((s * (W / 2 - .25), y, 2.95), (s * (W / 2 - .25), y, 8.3), .14, BRSL, 8, 0)
    cylb((0, -D / 2 + .16, 2.95), (0, -D / 2 + .16, 8.3), .09, BRSL, 6, 0)
    g = -D / 2 + .16
    for a, b in ((-W / 2 + .35, -.08), (.08, W / 2 - .35)):
        face([(a, g, 3.0), (b, g, 3.0), (b, g, 8.3), (a, g, 8.3)], "glass")
    for s in SIDES:
        x = s * (W / 2 - .2)
        p = [(x, -D / 2 + .35, 3.0), (x, D / 2 - .35, 3.0), (x, D / 2 - .35, 8.3), (x, -D / 2 + .35, 8.3)]
        face(p if s > 0 else p[::-1], "glass")
    shelf = (3.0, 5.62)
    plank((0, .15, 5.52), (W - .8, D - .9, .16), WALNL, 0)
    plank((0, -D / 2 + .58, 5.52), (W - .8, .1, .22), BRSL, 0)
    # the canopy, lit from inside
    kit.rbox((0, 0, 8.25), (W + .1, D + .1, .3), BRS, .55, .07, seg=2, bseg=1)
    kit.rbox((0, .02, 8.5), (W - .25, D - .25, 1.0), "g_warm", .5, 0, seg=2, bseg=1)
    for x in (-5.35, -3.9, -1.3, 1.3, 3.9, 5.35):
        plank((x, -D / 2 + .1, 9.0), (.22, .16, 1.05), BRS, 0)
    kit.rbox((0, 0, 9.45), (W + .3, D + .3, .3), BRS, .6, .1, seg=2, bseg=1)
    kit.rbox((0, .1, 9.72), (W - 1.2, D - .9, .24), BRSD, .5, .08, seg=2, bseg=1)
    # lower shelf: teddies and boxes. upper shelf: jars, perfume and sweets
    z = shelf[0]
    teddy(-4.6, -.1, z, 1.25, turn=10)
    teddy(-3.35, .15, z, 1.45, "ateddyL:fur", -6)
    giftbox(-2.1, .1, z, (.9, .9, .7), "apink:paper", "aface:paper")
    giftbox(-1.25, .3, z, (.75, .8, 1.25), "asky:paper", "alemon:paper")
    giftbox(-2.05, .1, z + .72, (.7, .7, .55), "amint:paper", "ared:coat")
    for i, (m, l) in enumerate((("apinkL:food", "ared:chip"), ("alemon:food", BRSD), ("amint:food", "ablue:chip"))):
        jar(.85 + i * .98, .1, z, .44, 1.45, m, l)
    teddy(4.35, .0, z, 1.5, "ateddy:fur", -12)
    z = shelf[1]
    for i, (m, l) in enumerate((("ared:food", BRSD), ("aorange:food", "ared:chip"), ("asky:food", BRSD), ("apink:food", "ablue:chip"))):
        jar(-4.75 + i * .95, .1, z, .42, 1.5, m, l)
    for i, (m, t) in enumerate((("apinkL:shiny", BRSL), ("alil:shiny", "aface:paper"), ("asky:shiny", BRSL))):
        flacon(.55 + i * .78, -.35 + .25 * (i % 2), z, m, t, 1.15)
        flacon(.95 + i * .78, .55, z, ("alemon:shiny", "amint:shiny", "apink:shiny")[i], BRSL, 1.3)
    for i in range(3):                                        # lollipops in a mug
        x, y = 3.35 + i * .3, .1 + .12 * (i % 2)
        sweep([(x * .5 + 1.82, .1, z + .4), (x, y, z + 1.3)], .035, "aface:paper", 3, caps=False)
        with at((x, y, z + 1.5), (90, 0, (i - 1) * 14)):
            lathe([(.27, -.06), (.27, .06), (.13, .08), (0, .08)], [("ared:food", "alemon:food", "amint:food")[i], "aface:food", "apink:food"], n=9, angle=35)
    lathe([(.3, z), (.36, z + .7), (.3, z + .7)], "ablue:ceramic", (3.64, .1, 0), n=9, angle=40)
    giftbox(4.75, .1, z, (1.0, .9, .8), "ared:paper", "alemon:paper")


def ropeposts():
    for s in SIDES:
        x = s * 3.85
        lathe([(.68, 0), (.68, .16), (.58, .24), (.3, .36), (.17, .62)], [BRSD, BRS, BRSL, BRS], (x, 0, 0), n=12, angle=35)
        lathe([(.15, .6), (.25, .68), (.25, .8), (.15, .88), (.15, 3.2), (.26, 3.28), (.26, 3.72), (.11, 3.86)], [BRS, BRS, BRS, BRSL, BRS, BRS, BRS], (x, 0, 0), n=8, angle=50)
        ball((x, 0, 4.13), .32, BRSL, n=8)
        sweep([(x - s * .15, 0, 3.48), (x - s * .5, 0, 3.4)], .12, BRSL, 4, caps=False)
        lathe([(.15, 0), (.21, .08), (.21, .46)], BRS, (x - s * .42, 0, 3.44), (0, -s * 118, 0), n=6, angle=40)
    pts = [(x, 0, 2.05 + 1.15 * (abs(x) / 3.1) ** 2.1) for x in between(-3.1, 3.1, 15)]
    # a twisted cord: six strands in two reds that wind around it
    P, T, X = kit.frames(pts)
    for half in (0, 1):
        bm = bmesh.new()
        rows = []
        for k, (p, t, x) in enumerate(zip(P, T, X)):
            y = t.cross(x)
            rows.append([bm.verts.new(p + (x * cos(pi / 3 * (i + k)) + y * sin(pi / 3 * (i + k))) * .2) for i in range(6)])
        for a, b in zip(rows, rows[1:]):
            for i in range(half, 6, 2):
                j = (i + 1) % 6
                bm.faces.new((a[i], a[j], b[j], b[i]))
        for v in [v for v in bm.verts if not v.link_faces]:
            bm.verts.remove(v)
        emit(bm, ("ared:cloth", "aredD:cloth")[half], 60)


def controldesk():
    """Front at -y, where the clerk sits. The console leans back behind the table top."""
    for s in SIDES:                                           # two blocks with drawers
        x = s * 4.7
        box((x, .6, 1.95), (3.5, 5.2, 3.7), GRN, .1, seg=1)
        plank((x, .6, .1), (3.3, 5.0, .2), IRN, 0)
        for i in range(3):
            plank((x, -2.02, .78 + i * 1.12), (3.0, .12, 1.0), GRNL if i == 1 else GRN, 0)
            sweep([(x - .5, -2.08, .85 + i * 1.12), (x - .45, -2.28, .85 + i * 1.12), (x + .45, -2.28, .85 + i * 1.12), (x + .5, -2.08, .85 + i * 1.12)], .07, STLL, 4, caps=False)
        with side(s * 6.45, .6):
            plank((0, 0, 2.0), (4.2, .08, 2.9), GRND, 0)
            studs([(a, z) for a in (-1.9, 1.9) for z in (.8, 3.2)], -.04, .1)
    plank((0, 2.9, 2.1), (6.2, .3, 3.4), GRND, 0)
    box((0, .5, 3.95), (13.0, 5.9, .36), GRND, .1, seg=1)
    plank((0, -2.42, 3.95), (12.8, .1, .2), STLL, 0)
    # the console
    yz([(.1, 4.1), (3.4, 4.1), (3.4, 6.95), (2.9, 7.0), (2.6, 6.9), (.1, 4.5)], -6.35, 12.7, GRN, .1)
    lean = degrees(math.atan2(2.4, 2.5))
    with at((0, .1, 4.5), (lean - 90, 0, 0)):                # its face: x to the right, z up the slope, 3.46 long
        plank((0, -.0, 1.72), (12.1, .08, 3.1), GRND, 0)
        for s in SIDES:
            studs([(s * 5.85, z) for z in (.4, 1.7, 3.0)], -.04, .09)
        for i, a in enumerate((-50, 20, 65)):                 # three dials
            x = -1.6 + i * 1.75
            with at((x, -.04, 2.2), (90, 0, 0)):
                lathe([(.82, 0), (.82, .16), (.64, .16)], BRS, n=12, angle=40)
                lathe([(.64, .1), (0, .1)], FACE_, n=12)
                for b in range(-30, 211, 80):
                    bar((cos(rad(b)) * .44, sin(rad(b)) * .44, .11), (cos(rad(b)) * .58, sin(rad(b)) * .58, .11), .05, INKM)
                bar((0, 0, .14), (cos(rad(90 - a)) * .5, sin(rad(90 - a)) * .5, .14), .07, "ared:coat")
        for i in range(8):                                    # lamps and knobs
            for k in range(2):
                x, z = -5.35 + (i % 4) * .78, 2.75 - k * .75 - (i // 4) * 1.5
                m = ("g_red", BRSL, "g_warm", "ared:chip", "g_mint", "ablue:chip", BRSL, "g_warm")[(i * 3 + k * 5) % 8]
                with at((x, -.04, z), (90, 0, 0)):
                    lathe([(.25, 0), (.17, .07), (.13, .2), (0, .2)], [STLD, m, m], n=6, angle=40)
        for i in range(9):                                    # a row of switches under the dials
            x = -1.95 + i * .48
            plank((x, -.07, .95), (.3, .08, .5), STLD, 0)
            plank((x, -.16, 1.0 + .1 * (1 if i % 3 else -1)), (.13, .2, .15), (STLL, BRSL)[i % 2], 0)
        plank((.0, -.06, .35), (4.4, .05, .3), INKM, 0)
        box((3.3, -.08, 1.7), (.95, .16, 2.3), STLD, .04, seg=1)      # three small levers
        for i in range(2):
            plank((3.08 + i * .44, -.17, 1.7), (.12, .04, 2.0), INKM, 0)
            z = 1.1 + i * .9
            bar((3.08 + i * .44, -.1, z), (3.08 + i * .44, -.62, z + .1), .1, STLL)
            ball((3.08 + i * .44, -.68, z + .1), .15, INKM, n=6)
        # the plate of the big lever, striped
        box((5.1, -.08, 1.72), (1.7, .2, 2.9), YEL, .05, seg=1)
        plank((5.1, -.2, 1.72), (1.1, .06, 2.5), IRN, 0)
        plank((5.1, -.24, 1.72), (.34, .04, 2.1), INKM, 0)
        for z in (.42, 3.0):
            for x in (-.68, .68):
                stud(5.1 + x, -.18, z, .09, STLL)
    plank((0, 3.42, 5.5), (11.6, .08, 2.3), GRND, 0)
    # the reading lamp, a cup and papers
    lathe([(.62, 4.13), (.62, 4.26), (.5, 4.36), (.14, 4.42)], GRND, (-5.5, -1.3, 0), n=12, angle=40)
    cylb((-5.5, -1.3, 4.4), (-5.9, -1.1, 5.75), .11, STLL, 6, 0)
    cylb((-5.9, -1.1, 5.75), (-4.9, -1.45, 6.6), .11, STLL, 6, 0)
    ball((-5.9, -1.1, 5.75), .2, STLD, n=6)
    with at((-4.72, -1.5, 6.55), (-14, 26, 0)):
        lathe([(.98, -.72), (.88, -.42), (.46, .0), (.24, .12), (.2, .4), (0, .44)], [GRNL, GRNL, GRNL, STLD, STLD], n=12, angle=60)
        lathe([(.9, -.64), (.42, -.06)], FACE_, n=12, angle=60, inside=True)
        ball((0, 0, -.36), (.27, .27, .22), "g_warm", n=8)
    for i in range(3):
        plank((-3.1 + i * .12, -1.35 + i * .05, 4.16 + i * .035), (1.1, 1.5, .03), FACE_, 0, (0, 0, 8 - i * 9))
    lathe([(.24, 4.13), (.27, 4.6), (.22, 4.6), (.2, 4.42), (0, 4.42)], ["ared:ceramic", "ared:ceramic", "ared:ceramic", "ahideBD:hide"], (3.6, -1.7, 0), n=8, angle=40)
    # the chair, turned a little
    with at((-.2, -2.25, 0), (0, 0, 158)):
        for i in range(5):
            a = 72 * i + 10
            p = (cos(rad(a)) * 1.0, sin(rad(a)) * 1.0)
            bar((0, 0, .5), (*p, .3), .17, STLD)
            plank((*p, .15), (.24, .24, .3), IRN, 0, (0, 0, 45))
        cylb((0, 0, .4), (0, 0, 1.75), .14, STLL, 7, 0)
        kit.rbox((0, 0, 1.7), (2.1, 2.0, .45), "ahideB:hide", .5, .16, seg=2, bseg=1)
        bar((0, .8, 1.75), (0, 1.15, 2.9), .2, STLD)
        with at((0, 1.05, 2.4), (-8, 0, 0)):
            with at((0, .2, 0), (90, 0, 0)):
                kit.rbox((0, .75, 0), (2.0, 1.5, .4), "ahideB:hide", .45, .14, seg=2, bseg=1)


def controllever():
    """The big lever. It turns around the x axis at its origin. At zero it stands straight up, 2.5 long."""
    with at((0, 0, 0), (0, 90, 0)):
        lathe([(0, -.3), (.34, -.3), (.34, .3), (0, .3)], STLD, n=10, angle=35)
        lathe([(0, -.38), (.14, -.38), (.14, .38), (0, .38)], BRSL, n=6, angle=35)
    plate([(-.16, .1), (.16, .1), (.1, 1.75), (-.1, 1.75)], .22, STLL, (0, .11, 0), (90, 0, 0), .04, 1)
    cylb((-.52, 0, 1.95), (.52, 0, 1.95), .24, "ared:chip", 8, .07)
    for s in SIDES:
        ball((s * .56, 0, 1.95), (.14, .25, .25), BRS, n=8)
    plank((0, 0, 1.72), (.42, .3, .2), BRSD, 0)


from math import degrees
MODELS = {"LuggagePile": luggagepile, "LuggageCart": luggagecart, "SweetsCabinet": sweetscabinet, "RopePosts": ropeposts, "ControlDesk": controldesk, "ControlLever": controllever}

"""The little train of the zoo: an old engine in red and brass, and wagons with wooden benches. Both look to the front, so they drive that way."""
from zookit import *  # noqa: F403
from huts import hole, panel

RE, RED, REL = "zred:zpaint", "zredD:zpaint", "zredL:zpaint"
BL, BLD, GU = "zblk:zpaint", "zblkD:ziron", "zgun:zpaint"
BR, BRD = "zbra:zpaint", "zbraD:zpaint"
SE, SEB = "zseat:zlog", "zseatB:zlog"


def along(y0, prof, m, x=0., z=0., n=14, angle=42):
    """A lathe that lies along the train: prof is (radius, way towards the back)."""
    with at((x, y0, z), (-90, 0, 0)):
        lathe([(r, d) for r, d in prof], m, n=n, angle=angle)


def spoked(s, y, r, w=.42, n=16, spokes=8, x=2.15, hub=RE, tyre_=GU):
    """A wheel with a flange and spokes that shows to the side s."""
    with at((s * x, y, r + .1), (0, 90 * s, 0)):
        lathe([(r * .74, -w * .5), (r * 1.06, -w * .5), (r * 1.06, -w * .2), (r, -w * .1), (r, w * .5), (r * .8, w * .5), (r * .74, w * .3), (r * .74, -w * .5)], [BLD, tyre_, tyre_, tyre_, tyre_, hub, hub], n=n, angle=40)
        lathe([(r * .26, -w * .3), (r * .26, w * .5), (r * .14, w * .72), (0, w * .72)], [hub, hub, BRD], n=8, angle=40)
        for i in range(spokes):
            a = 2 * pi * (i + .5) / spokes
            sweep([(cos(a) * r * .22, sin(a) * r * .22, 0), (cos(a) * r * .78, sin(a) * r * .78, 0)], [r * .1, r * .075], hub, 4, caps=False, angle=80)


def lining(x0, x1, z0, z1, y, c=.16, t=.05):
    """The thin yellow line on a panel, its corners cut."""
    sweep([(x0 + c, y, z0), (x1 - c, y, z0), (x1, y, z0 + c), (x1, y, z1 - c), (x1 - c, y, z1), (x0 + c, y, z1), (x0, y, z1 - c), (x0, y, z0 + c)], t, BR, 3, closed=True, angle=80)


def coupling(y, way, z=1.75):
    box((0, y, z), (.7, .5, .7), GU, .08, seg=1)
    torus((0, y + way * .42, z), .28, .11, BLD, (0, 90, 0), n=8, k=4)


def engine():
    # frame, running boards, cowcatcher
    box((0, .7, 1.75), (3.1, 11.6, .8), BL, .08, seg=1)
    for s in SIDES:
        box((s * 2.15, -1.3, 2.72), (1.35, 6.6, .26), RE, .06, seg=1)
        box((s * 2.82, -1.3, 2.62), (.1, 6.6, .34), BR, 0, seg=1)
        box((s * 1.5, -4.4, 1.85), (.9, 1.7, 1.0), GU, .12, seg=1)          # the cylinders
        along(-5.35, [(0, 0), (.34, 0), (.42, .08), (.42, 1.3)], BL, s * 2.15, 1.55, 10)
    box((0, -5.25, 2.05), (5.2, .5, .55), RE, .08, seg=1)
    low = [(-2.7, -6.45, .38), (-1.3, -7.0, .38), (0, -7.2, .38), (1.3, -7.0, .38), (2.7, -6.45, .38)]
    sweep(low, .2, RE, 4, angle=60)
    for k in range(11):
        t = k / 10
        x = -2.6 + 5.2 * t
        q = Vector((x, -7.2 + .75 * (abs(x) / 2.7) ** 1.5, .4))
        sweep([q, Vector((x * .82, -5.5, 2.0))], .125, (RE, REL)[k % 2], 4, caps=False, angle=60)
    # the boiler
    z, r = 4.15, 1.42
    along(-5.75, [(0, 0), (.3, .02), (.34, .12), (.86, .2), (.95, .32), (1.22, .36), (1.3, .5), (r + .06, .55), (r + .06, 2.3), (r, 2.36)], [BR, BR, GU, GU, BL, BL, GU, GU, GU], 0, z, 18, 38)
    along(-3.4, [(r, 0), (r, 5.6)], RE, 0, z, 18)
    for y in (-3.4, -2.0, .0, 1.5):
        along(y - .12, [(r, 0), (r + .09, .03), (r + .09, .21), (r, .24)], BR, 0, z, 18)
    for i in range(10):                                                  # rivets round the door
        a = 2 * pi * (i + .5) / 10
        stud(cos(a) * 1.16, -5.38, z + sin(a) * 1.16, .09, BRD, 4)
    rod((-.75, -5.62, z + .1), (.75, -5.62, z + .1), .07, GU, 4)
    for s in SIDES:                                                     # hand rails
        rod((s * 1.5, -5.0, z + .62), (s * 1.5, 1.4, z + .62), .07, BR, 4)
        for y in (-4.6, -1.0):
            rod((s * 1.2, y, z + .62), (s * 1.52, y, z + .62), .07, BR, 3)
    # chimney, lamp, bell, dome
    lathe([(.95, -.3), (.78, .12), (.56, .32), (.5, .6), (.52, 1.9), (.74, 2.2), (1.32, 3.35), (1.4, 3.6), (1.28, 3.72), (1.02, 3.72), (.6, 2.6)], [GU, GU, BL, BL, BR, GU, GU, BR, BL, BLD], (0, -4.45, 5.55), n=16, angle=40)
    box((0, -5.45, 5.62), (.7, .8, .5), BL, .06, seg=1)
    along(-6.5, [(.5, .0), (.84, -.1), (.92, .0), (.92, .2), (.78, .3), (.78, 1.1), (.5, 1.34), (0, 1.38)], [BR, BR, BR, BR, GU, GU, GU], 0, 6.65, 14)
    with at((0, -6.5, 6.65), (90, 0, 0)):
        lathe([(.62, .02), (.4, .16), (0, .22)], "g_warm", n=14, angle=80)
    lathe([(.2, 1.0), (.3, 1.0), (.26, .8), (0, .8)], BRD, (0, -6.0, 6.55), n=8)
    lathe([(.86, -.2), (.8, .1), (.72, .2), (.72, .95), (.8, 1.0), (.66, 1.35), (.3, 1.6), (.16, 1.72), (.2, 1.9), (0, 2.02)], [BRD, BR, BR, BRD, BR, BR, BR, BR, BR], (0, -1.0, 5.5), n=14, angle=50)
    lathe([(.2, -.1), (.2, .3), (.34, .36), (.3, .62), (.1, .74), (0, .86)], BR, (0, -2.75, 5.55), n=8, angle=60)
    lathe([(.16, -.1), (.16, .7), (.26, .74), (0, .95)], BR, (.5, .7, 5.3), n=6, angle=60)
    # the cab
    W, D, Y = 5.0, 4.6, 4.1
    zf, zt = 2.35, 7.75
    for a, w, off, holes in ((90, D, W / 2, "side"), (-90, D, W / 2, "side"), (0, W, D / 2, "front"), (180, W, D / 2, "back")):
        with at((0, Y, 0), (0, 0, a)), at((0, -off, 0)):
            if holes == "side":
                for s in SIDES:
                    with at((s * w / 4, 0, 0)):
                        hole(w / 2, zt - 4.75, 4.75, w / 2 - .6, 2.1, 5.1, .7, 0, .22, RE, RED, 3, back=RED, corners=True)
                        box((0, -.05, 5.02), (w / 2 - .4, .3, .16), BR, 0, seg=1)
                plane([(-w / 2, 0, zf), (w / 2, 0, zf), (w / 2, 0, 4.75), (-w / 2, 0, 4.75)], RE, (0, -1, 0))
                plane([(-w / 2, .22, zf), (w / 2, .22, zf), (w / 2, .22, 4.75), (-w / 2, .22, 4.75)], RED, (0, 1, 0))
                lining(-w / 2 + .35, w / 2 - .35, zf + .35, 4.5, -.02, .2, .06)
            elif holes == "front":
                for s in SIDES:
                    with at((s * w / 4, 0, 0)):
                        hole(w / 2, zt - 5.4, 5.4, .9, 1.4, 5.85, .44, 0, .22, RE, RED, 3, back=RED, corners=True)
                plane([(-w / 2, 0, zf), (w / 2, 0, zf), (w / 2, 0, 5.4), (-w / 2, 0, 5.4)], RE, (0, -1, 0))
                plane([(-w / 2, .22, zf), (w / 2, .22, zf), (w / 2, .22, 5.4), (-w / 2, .22, 5.4)], BL, (0, 1, 0))
            else:
                hole(w, zt - zf, zf, 2.6, 4.7, zf + .05, .8, 0, .22, RE, RED, 3, back=RED, corners=True)
    for s in SIDES:
        for y in (Y - D / 2, Y + D / 2):
            box((s * W / 2, y, (zf + zt) / 2), (.3, .3, zt - zf), REL, .06, seg=1)
    box((0, Y, 2.3), (W + .25, D + .3, .3), RE, .06, seg=1)
    box((0, Y, 2.48), (W - .3, D - .3, .08), LGD, 0, seg=1)
    along(Y - D / 2 + .2, [(0, .5), (.9, .45), (1.05, .3), (1.05, 0)], [BL, BR, BL], 0, 4.3, 12)     # the fire door, warm behind it
    plane([(-.35, Y - D / 2 + .72, 3.9), (.35, Y - D / 2 + .72, 3.9), (.35, Y - D / 2 + .72, 4.4), (-.35, Y - D / 2 + .72, 4.4)], "g_fire", (0, 1, 0))
    arc = [(-2.95 + 5.9 * i / 7, 7.62 + 1.0 * (1 - (2 * i / 7 - 1) ** 2)) for i in range(8)]
    roof = [[(x, y, q + h) for x, q in arc] for y, h in ((Y - 2.75, 0), (Y + 2.72, 0))]
    R = "zroof:zpaint"
    grid([[(x, Y - 2.8 + 5.55 * t, q + .2) for x, q in arc] for t in (0, .33, .67, 1)], R, 50)
    skin([((roof[0][i], roof[0][i + 1], roof[1][i + 1], roof[1][i]), (0, 0, -1)) for i in range(7)], LGD, 50)
    for y, n_ in ((Y - 2.8, -1), (Y + 2.75, 1)):
        skin([(((arc[i][0], y, arc[i][1]), (arc[i + 1][0], y, arc[i + 1][1]), (arc[i + 1][0], y, arc[i + 1][1] + .2), (arc[i][0], y, arc[i][1] + .2)), (0, n_, 0)) for i in range(7)], RE, 50)
    for s in SIDES:
        box((s * 2.95, Y - .02, 7.72), (.16, 5.55, .26), RE, .04, seg=1)
    for y in (Y - 1.0, Y + .9):
        sweep([(x, y, q + .22) for x, q in arc], .07, BL, 3, caps=False, angle=60)
    for x, yy, n_ in ((0, Y - 2.3, -1), (0, Y + 2.3, 1)):                # the gables under the roof
        pts = [(x_, yy, 8.6 - (x_ / 2.95) ** 2) for x_ in (-2.5, -2.1, -1.25, -.42, .42, 1.25, 2.1, 2.5)]
        plane([(-2.5, yy, 7.7), (2.5, yy, 7.7), *reversed(pts)], RE, (0, n_, 0))
        plane([(-2.5, yy - n_ * .2, 7.7), (2.5, yy - n_ * .2, 7.7), *reversed([(a_, yy - n_ * .2, c_) for a_, b_, c_ in pts])], RED, (0, -n_, 0))
    # wheels and rods
    for s in SIDES:
        for y, r_ in ((-2.5, 1.12), (.55, 1.2), (3.6, 1.2)):
            spoked(s, y, r_)
        box((s * 2.55, .55, 1.05), (.14, 6.3, .34), BR, .05, seg=1)
        for y in (-2.5, .55, 3.6):
            with at((s * 2.6, y, 1.05), (0, 90 * s, 0)):
                lathe([(.28, 0), (.28, .12), (.16, .2), (0, .2)], BRD, n=7)
        rod((s * 2.72, .55, 1.15), (s * 2.3, -4.2, 1.55), .1, GU, 4)
    for y in (-2.5, .55, 3.6):
        rod((-2.1, y, 1.25), (2.1, y, 1.25), .16, BLD, 5)
    box((0, 6.55, 1.75), (4.6, .4, .8), RE, .08, seg=1)
    coupling(6.62, 1)


def wagon():
    """Open at the top, two benches side by side for two people each. Whoever sits looks forward."""
    box((0, 0, 1.35), (2.6, 10.2, .5), BL, 0, seg=1)
    box((0, 0, 1.72), (5.2, 10.0, .24), LGD, 0, seg=1)
    L = 9.9
    for s in SIDES:
        box((s * 2.62, 0, 2.35), (.24, L, 1.5), RE, 0, seg=1)
        box((s * 2.64, 0, 3.16), (.42, L + .1, .2), REL, .05, seg=1)
        with at((s * 2.62, 0, 0), (0, 0, 90 * s)):
            for k in range(3):
                lining(-4.7 + 3.17 * k, -1.64 + 3.17 * k, 1.85, 2.85, -.14, .2, .055)
            for k in range(4):
                box((-4.8 + 3.2 * k, -.14, 2.35), (.16, .12, 1.5), RED, 0, seg=1)
            for k in range(4):
                stud(-4.8 + 3.2 * k, -.2, 1.85, .08, BRD, 4)
                stud(-4.8 + 3.2 * k, -.2, 2.8, .08, BRD, 4)
    for s in SIDES:                                                     # the ends are higher
        y = s * 4.95
        box((0, y, 2.55), (5.2, .24, 1.9), RE, 0, seg=1)
        xz([(-2.3, 3.4), (2.3, 3.4), (2.3, 4.0), (1.7, 4.5), (-1.7, 4.5), (-2.3, 4.0)], y + .11, .22, RE, .04)
        for x in SIDES:
            box((x * 2.55, y, 2.8), (.5, .5, 2.6), REL, 0, seg=1)
        box((0, s * 5.15, 1.35), (4.4, .3, .6), GU, 0, seg=1)
        coupling(s * 5.05, s, 1.35)
    for y in (0.0, 3.6):                                                # benches, one on each side of a gangway
        for x in SIDES:
            for k in range(3):
                box((x * 1.38, y - .62 + .56 * k, 2.42), (1.95, .5, .16), (SE, SEB)[k % 2], 0, seg=1)
            for k in range(3):
                box((x * 1.38, y + .86 + .09 * k, 2.95 + .6 * k), (1.95, .16, .52), (SEB, SE)[k % 2], .04, (-8, 0, 0), seg=1)
            for q in (-.86, .86):
                box((x * 1.38 + q, y + .1, 2.05), (.14, 1.6, .6), BLD, 0, seg=1)
                box((x * 1.38 + q, y + 1.06, 3.3), (.14, .16, 2.1), BLD, 0, (-8, 0, 0), seg=1)
    for y in (-3.2, 3.2):
        for s in SIDES:
            spoked(s, y, .8, .36, 11, 5, 1.95, GU, BL)
            box((s * 2.2, y, 1.0), (.3, .7, .5), GU, 0, seg=1)
        rod((-1.9, y, .9), (1.9, y, .9), .14, BLD, 5)


MODELS = {"ZooEngine": engine, "ZooWagon": wagon}

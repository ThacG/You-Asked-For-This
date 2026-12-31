"""The sweet factory and the gingerbread house. Studs, Z up, front -Y. Both hollow: walls, floor and ceiling where the solids are."""
from candykit import *  # noqa: F403
import candykit
from math import atan2

COPPER = "ccopperD:shiny"

TILE = ("cchocM:food", "cchoc:food", "cgingerD:food")


def wall(x0, x1, y0, y1, z0, z1, m=GINGER, b=.18):
    box(((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), (x1 - x0, y1 - y0, z1 - z0), m, b, seg=1)


def roof(profile, y0, y1, m=CHOCM, th=.7, under=True, cols=1, tiles_=TILE):
    """A pitched roof with its ridge along Y: profile (x, z) from left eave to right eave. Biscuit slates in alternating shades."""
    for (xa, za), (xb, zb) in zip(profile, profile[1:]):
        slope = Vector((xb - xa, 0, zb - za))
        n = max(1, round(slope.length / 2.6))
        for i in range(n):
            p, q = Vector((xa, 0, za)).lerp(Vector((xb, 0, zb)), i / n), Vector((xa, 0, za)).lerp(Vector((xb, 0, zb)), (i + 1) / n)
            tag = tiles_[i % 2]
            face([(p.x, y0, p.z), (q.x, y0, q.z), (q.x, y1, q.z), (p.x, y1, p.z)], tag) if False else face([(p.x, y0, p.z), (p.x, y1, p.z), (q.x, y1, q.z), (q.x, y0, q.z)][::-1], tag)
    pts = [Vector((x, 0, z)) for x, z in profile]
    low = [p - Vector((0, 0, th)) for p in pts]
    if under:
        for (a, b) in zip(low, low[1:]):
            face([(a.x, y0, a.z), (a.x, y1, a.z), (b.x, y1, b.z), (b.x, y0, b.z)], GINGERD)
    for y, s in ((y0, -1), (y1, 1)):          # the ends
        for a, b, c, d in zip(pts, pts[1:], low, low[1:]):
            q = [(c.x, y, c.z), (d.x, y, d.z), (b.x, y, b.z), (a.x, y, a.z)]
            face(q if s < 0 else q[::-1], GINGERD)
    for i in (0, -1):
        a, c = pts[i], low[i]
        q = [(c.x, y0, c.z), (a.x, y0, a.z), (a.x, y1, a.z), (c.x, y1, c.z)]
        face(q if i == 0 else q[::-1], GINGERD)


def gable(profile, base, y, way, m=GINGER, th=.5):
    """The wall under a roof: from height base up to the profile, at y, showing towards way."""
    pts = [(profile[0][0], base), (profile[-1][0], base)] + [(x, z - .4) for x, z in profile[::-1] if z - .4 > base]
    flat(pts, (0, y, 0), m, "-y" if way < 0 else "+y", th) if way < 0 else flat([(-x, z) for x, z in pts], (0, y, 0), m, "+y", th)


def trim(profile, y, way, drop=1.3, th=.5):
    """Icing along the front or back edge of a roof."""
    for (xa, za), (xb, zb) in zip(profile, profile[1:]):
        drip((xa, y, za - .1), (xb, y, zb - .1), (0, way, 0), ICING, .45, drop, th, 2.2)


def candypost(x, y, z0, z1, r=.8, ball_=True):
    cane([(x, y, z0), (x, y, z1)], r, 6, twist=.7, step=2.8, w=1, cap=False)
    if ball_:
        drop((x, y, z1 - .1), r * 1.25, "cred:food")


def tiles(a, b, way):
    """Raised ribs both ways on one face of a roof from a to b (x, z), ridge along Y over way = (y0, y1): a waffle."""


def rib(a, b, n, w, h, m):
    a, b, n = Vector(a), Vector(b), Vector(n).normalized()
    s = (b - a).cross(n).normalized() * w / 2
    lo = [a + s, b + s, b - s, a - s]
    up = [p + n * h for p in lo]
    face([up[0], up[1], up[2], up[3]][::-1] if (up[1] - up[0]).cross(up[2] - up[0]).dot(n) < 0 else up, m)
    for i, j, k in ((0, 1, 1), (2, 3, -1)):
        q = [lo[i], lo[j], up[j], up[i]]
        face(q if (q[1] - q[0]).cross(q[2] - q[0]).dot(s * k) > 0 else q[::-1], m)


def waffle(profile, y0, y1, every=4.4, rows=3.6, m="cginger:food"):
    for (xa, za), (xb, zb) in zip(profile, profile[1:]):
        a, b = Vector((xa, 0, za)), Vector((xb, 0, zb))
        up = Vector((-(zb - za), 0, xb - xa)).normalized()
        n = round((y1 - y0) / every)
        for i in range(n + 1):
            y = Vector((0, y0 + .4 + (y1 - y0 - .8) * i / n, 0))
            rib(a + y, b + y, up, .6, .45, m)
        k = max(1, round((b - a).length / rows))
        for i in range(k):
            p = a.lerp(b, (i + .5) / k)
            rib(p + Vector((0, y0, 0)), p + Vector((0, y1, 0)), up, .6, .42, m)


def masonry(x0, x1, z0, z1, holes=(), h=2.3, w=4.8, fill=.72):
    """Biscuit bricks in courses on a wall in the XZ plane at y 0; holes (x0, x1, z0, z1) stay free."""
    z, row = z0, 0
    while z + h <= z1 + .01:
        x = x0 - (w / 2 if row % 2 else 0)
        while x < x1:
            a, b = max(x, x0), min(x + w, x1)
            if b - a > 1.2 and rnd.random() < fill and not any(a < q[1] and b > q[0] and z < q[3] and z + h > q[2] for q in holes):
                brick((a + b) / 2, z + h / 2, b - a - .25, h - .25, ("cbiscuit:food", "cbiscuit:food", "cginger:food", "cbiscuitL:food", "cgingerD:food")[rnd.randrange(5)])
            x += w
        z += h
        row += 1


def drum(x, y, profile, n=18, sq=1.0, dark=()):
    """A copper body of rings (radius, z), its shine is painted by copper() in paints.py; the bands in dark are its shaded edges."""
    way = [(sin(2 * pi * j / n), -cos(2 * pi * j / n)) for j in range(n)]
    rows = [[Vector((x + u * r, y + v * r * sq, z)) for u, v in way] for r, z in profile]
    grid(rows, lambda i, j: "ccopperE:cmetal" if i in dark else "ccopperD:cmetal", 50, closed=True)


def chimney(x, y, z0, z1, r):
    """A straight polished copper chimney with two collars and a wide lip, as in the picture."""
    h = z1 - z0
    a, b = z0 + h * .5, z0 + h * .8
    prof = [(r, z0), (r, a - .7), (r, a), (r, b - .7), (r, b), (r, z1 - .9), (r, z1)]
    drum(x, y, prof, 12, dark=(1, 3, 5))
    for z in (a + .2, b + .2):
        drum(x, y, [(r, z - .35), (r * 1.17, z - .1), (r * 1.17, z + .35), (r, z + .55)], 12)
    drum(x, y, [(r, z1 - .1), (r * 1.3, z1 + .1), (r * 1.3, z1 + .9), (r * 1.08, z1 + 1.1), (r * .82, z1 + .7)], 12)
    lathe([(0, z1 + .7), (r * .82, z1 + .7)], "cliq:ceramic", (x, y, 0), n=12)


def rivet(p, r=.28, m=GOLD):
    x, y, z = p
    q = [(x - r, y, z), (x, y, z - r), (x + r, y, z), (x, y, z + r)]
    for i in range(4):
        face([q[i], q[(i + 1) % 4], (x, y - r, z)], m)


def pipe(path, r, flanges=()):
    sweep(curve(path, 3) if len(path) > 2 else path, r, "ccopper:shiny", 6, angle=60)
    for p, rot in flanges:
        with at(p, rot):
            torus((0, 0, 0), r * 1.15, r * .4, GOLD, n=8, k=4)


def lintel(x, y, z, w, h):
    """A thick brow of icing over a round window."""
    r = w / 2
    line = [(x + (r + .35) * cos(pi - pi * i / 6), y, z + h - r + (r + .35) * sin(pi - pi * i / 6)) for i in range(7)]
    sweep(line, [.35, .5, .6, .65, .6, .5, .35], ICING, 5, angle=80)


def bar_(a, b, w, m):
    sweep([a, b], w * .6, m, 4, angle=30)


def brick_at(p, turn, w, h, m, d):
    """One stone of an arch, leaning by turn degrees."""
    with at(p, (0, turn, 0)):
        brick(0, 0, w, h, m, d, .28)


def awning(x, y, z, w, depth=1.0, drop=1.3):
    n = max(3, int(w / 1.1))
    for i in range(n):
        a, b = x - w / 2 + w * i / n, x - w / 2 + w * (i + 1) / n
        m = RED if i % 2 == 0 else ICING
        face([(a, y - depth, z), (b, y - depth, z), (b, y, z + drop), (a, y, z + drop)], m)
        face([(a, y - depth, z - .45), ((a + b) / 2, y - depth, z - .7), (b, y - depth, z - .45), (b, y - depth, z), (a, y - depth, z)], m)
        face([(a, y, z + drop - .1), (b, y, z + drop - .1), (b, y - depth, z - .1), (a, y - depth, z - .1)], m)
    for s in (-1, 1):
        q = [(x + s * w / 2, y, z), (x + s * w / 2, y - depth, z), (x + s * w / 2, y, z + drop)]
        face(q if s < 0 else q[::-1], RED)
        face(q[::-1] if s < 0 else q, RED)


def puff(x, y, z, s):
    lump((x, y, z), s, "cwhite:food", 2, .16, 1.5, int(z))


def tank(x, y, z0, r, h, sq=.62):
    with at((x, y, z0), (0, 0, 0), (1, sq, 1)):
        lathe(soft([(0, 0), (r, 0), (r, h - r * .6), (r * .75, h - r * .15), (0, h)], .3, 1), COPPER, n=10, angle=50)
        for z in (.5, h * .5):
            torus((0, 0, z), r, .16, GOLD, n=10, k=3)
    cane([(x, y, z0 + h - .2), (x, y, z0 + h + 1.2)], .3, 6, "ccopper:shiny", "cgold:coat", cap=False)
    ico((x, y, z0 + h + 1.3), .5, GOLD, 1)


def bricks(x0, x1, y, way, z=0, h=1.2, step=4.4):
    n = max(1, round((x1 - x0) / step))
    for i in range(n):
        box((x0 + (x1 - x0) * (i + .5) / n, y, z + h / 2), ((x1 - x0) / n - .12, .7, h), BISCUIT if i % 2 else BISCUITL, 0)


def side_bricks(y0, y1, x, z=0, h=1.2, step=4.4):
    n = max(1, round((y1 - y0) / step))
    for i in range(n):
        box((x, y0 + (y1 - y0) * (i + .5) / n, z + h / 2), (.7, (y1 - y0) / n - .12, h), BISCUIT if i % 2 else BISCUITL, 0)


def gate(s):
    """One half of the gate, folded and standing open against the wall beside the opening."""
    w, h = 4.7, 12.4
    with at((s * 9.0, -22.62, .25), (0, 0, -s * 4)):
        for k, m in ((0, "cgingerD:food"), (1, GINGER)):          # two leaves behind each other
            flat(arched(w, h, 8), (s * w / 2, -.3 * k, 0), m, "-y", .4)
        line = [(s * w / 2 + x, -.74, z) for x, z in arched(w - .5, h - .3, 8)]
        sweep(line + line[:1], .27, ICING, 4, angle=80)
        for i in range(-1, 2):
            box((s * w / 2 + i * 1.15, -.74, 2.9), (.16, .1, 4.8), CHOC, 0)
        for z in (5.5, .75):
            box((s * w / 2, -.78, z), (w - .7, .2, .55), "cbiscuitL:food", 0)
        window((s * w / 2, -.71, 6.5), 2.7, 4.5)
        for z in (2.2, 9.6):                                      # gold straps on the hinge side
            box((s * .8, -.82, z), (1.7, .16, .5), GOLD, 0)
            ico((s * 1.6, -.88, z), .36, GOLD, 1)
        torus((s * (w - .75), -.86, 4.4), .5, .13, GOLD, (90, 0, 0), n=10, k=4)
        for x in (1.15, 3.55):
            ico((s * x, -.76, 3.1), (.5, .3, .5), "cred:food" if x < 2 else "cyellow:food", 1)


def stall():
    """The little shop in front of the left wing: a wide striped awning on two posts, a counter with sweets, lit panes behind."""
    x, w = -19.3, 7.6
    window((x, -12, 3.3), 5.6, 4.9)
    awning(x, -12, 7.7, w, 5.0, 2.7)
    for s in (-1, 1):
        box((x + s * 3.2, -16.4, .5), (1.3, 1.3, 1.0), "cbiscuitL:food", .12, seg=1)
        cane([(x + s * 3.2, -16.4, 1.0), (x + s * 3.2, -16.4, 7.9)], .42, 6, "cicing:ceramic", "cbiscuitL:food", twist=.5, step=1.8, w=1, cap=False)
    box((x, -13.7, 1.35), (6.9, 1.9, 2.7), "cgingerD:food", .12, seg=1)
    box((x, -13.8, 2.85), (7.4, 2.5, .4), ICING, .1, seg=1)
    for i in range(3):
        brick_at((x - 2.2 + i * 2.2, -14.65, 1.4), 0, 1.9, 1.7, "cbiscuit:food", .25)
    for i in range(5):
        drop((x - 2.6 + i * 1.3, -14.0, 3.0), .55)
    for dx in (-2.0, 2.0):                                        # the panes of the upper floor
        window((x + dx, -12, 10.9), 2.7, 4.3)
        lintel(x + dx, -12.3, 10.9, 2.7, 4.3)


def works():
    """The copper works in the outer corner of the yard: a kettle with its chimney, a bent pipe and a pump."""
    x, y = -26.2, -19.0
    bricks(-30.2, -23.0, -22.4, -1, 0, 1.3, 2.4)
    box((-26.6, -18.4, .5), (7.0, 7.4, 1.0), "cbiscuit:food", .15, seg=1)
    drum(x, y, [(2.9, 1.0), (2.9, 1.7), (2.55, 2.0), (2.55, 6.4), (2.9, 6.6), (2.9, 7.1), (2.65, 7.3), (2.35, 8.4), (1.6, 9.3), (1.05, 9.7), (1.0, 12.2), (1.3, 12.35), (1.3, 12.8), (1.0, 12.95), (.95, 15.0), (1.45, 15.2), (1.45, 16.1), (1.1, 16.4), (.8, 17.1), (0.02, 17.4)], n=16, dark=(1, 5, 9, 11, 14))
    for z in (2.9, 5.6):
        for i in range(7):
            a = -pi / 2 + (i - 3) * .42
            rivet((x + cos(a) * 2.55, y + sin(a) * 2.55 - .02, z), .2)
    cyl((x, y - 2.6, 4.3), .95, .35, GOLD, (90, 0, 0), .1, 10)
    cyl((x, y - 2.78, 4.3), .68, .1, "g_yellow", (90, 0, 0), 0, 10)
    drum(-29.2, -16.6, [(1.5, 1.0), (1.5, 1.4), (1.2, 1.6), (1.2, 2.9), (1.45, 3.05), (1.45, 3.4), (.72, 3.7)], n=10, dark=(1,))
    drum(-29.2, -16.6, [(.62, 3.6), (.62, 11.0), (.85, 11.05), (.85, 11.5), (.6, 11.6)], n=10)
    sweep(curve([(-29.2, -16.6, 11.4), (-28.9, -16.9, 13.0), (-28.0, -17.7, 13.7), (-26.4, -18.8, 13.8)], 3), .62, "ccopper:shiny", 8, angle=70)
    drum(-29.2, -16.6, [(.62, 6.6), (.85, 6.7), (.85, 7.1), (.62, 7.2)], n=10)
    sweep(curve([(-24.2, -20.4, 1.2), (-23.4, -21.0, 1.9), (-23.3, -21.0, 3.2), (-24.0, -20.6, 4.2)], 2), .34, "ccopper:shiny", 6, angle=70)
    torus((-23.3, -21.3, 2.6), .6, .13, "cred:ceramic", (90, 0, 0), n=9, k=4)


def inside():
    """The works behind the gate: tiled walls and floor, a sweet line under a hopper, shelves of jars, copper pipes, signs and lamps."""
    for i in range(19):                                          # white and pink tiles on the back wall
        for k in range(4):
            x, z = -28.5 + i * 3.0, .3 + k * 3.0
            if (i + k) % 2 == 0:
                face([(x, 20.93, z), (x + 3, 20.93, z), (x + 3, 20.93, z + 3), (x, 20.93, z + 3)], "cicing:ceramic" if i % 4 < 2 else "cpink:ceramic")
    box((0, 20.8, 12.6), (56, .4, .6), ICING, 0)
    for s, x in ((-1, -27.93), (1, 27.93)):                      # and on the outer walls of the wings
        for i in range(8):
            for k in range(3):
                y, z = -8 + i * 3.4, .3 + k * 3.4
                if (i + k) % 2 == 0:
                    q = [(x, y, z), (x, y + 3.4, z), (x, y + 3.4, z + 3.4), (x, y, z + 3.4)]
                    face(q[::-1] if s > 0 else q, "cicing:ceramic")
    for i in range(8):                                           # a chequered floor
        for k in range(10):
            if (i + k) % 2 == 0:
                x, y = -13 + i * 3.25, -20 + k * 4.0
                face([(x, y, .19), (x + 3.25, y, .19), (x + 3.25, y + 4, .19), (x, y + 4, .19)], "cicing:food")
    # the sweet line
    box((0, 13.5, 3.0), (25, 3.4, .5), "cliq:ceramic", 0)
    for y in (11.7, 15.3):
        box((0, y, 3.15), (25.4, .35, 1.0), "ccopperD:shiny", 0)
    for x in (-12.5, 12.5):
        cyl((x, 13.5, 2.9), .85, 3.8, GOLD, (90, 0, 0), 0, 8)
    for x in (-10.5, -3.5, 3.5, 10.5):
        for y in (12.1, 14.9):
            box((x, y, 1.35), (.5, .5, 2.7), "ccopperE:shiny", 0)
    for i in range(8):
        x = -10.2 + i * 2.9
        if i % 2:
            wrapped((x, 13.5, 3.95), .95, ("cred:ceramic", "corange:ceramic", "cpink:ceramic")[i % 3], "cicing:ceramic", (0, 0, 70 + i * 13), seg=6)
        else:
            drop((x, 13.3, 3.3), .8, ("cred:food", "cyellow:food", "cpink:food")[i % 3])
    drum(0, 13.5, [(.7, 6.4), (.8, 7.2), (2.6, 9.6), (2.6, 10.8), (2.9, 11.0), (2.9, 11.4), (.02, 11.9)], n=12, dark=(0, 4))          # the hopper over it
    sweep([(0, 13.5, 11.6), (0, 14.5, 18), (0, 17.5, 21.6), (-8, 19.5, 21.6), (-19, 16, 19), (-21, 14, 12)], .65, "ccopper:shiny", 6, angle=60)
    sweep([(0, 17.5, 21.6), (8, 19.5, 21.6), (19, 16, 19), (21, 14, 12)], .65, "ccopper:shiny", 6, angle=60)
    for x, y, z in ((-8, 19.5, 21.6), (8, 19.5, 21.6), (-19, 16, 19), (19, 16, 19)):
        ico((x, y, z), 1.0, GOLD, 1)
    for s in (-1, 1):
        tank(s * 21, 14, 0, 4.0, 11, 1)
        cyl((s * 21 - s * 1.0, 9.9, 6.5), 1.1, .5, GOLD, (90, 0, 0), 0, 10)
        cyl((s * 21 - s * 1.0, 9.6, 6.5), .8, .1, "cicing:ceramic", (90, 0, 0), 0, 10)
    # shelves of sweet jars on the back wall
    for s in (-1, 1):
        for row, z in enumerate((6.2, 10.0)):
            box((s * 10.6, 19.8, z), (11.6, 2.2, .45), "cchocM:food", 0)
            for i in range(3):
                x = s * (7.0 + i * 3.6)
                m = ("cred:ceramic", "corange:ceramic", "cyellow:ceramic", "cpink:ceramic", "cgreen:ceramic", "cblue:ceramic")[(i + row * 2 + (s > 0) * 3) % 6]
                lathe([(.9, .2), (1.05, .7), (1.05, 1.6), (.6, 2.15)], m, (x, 19.7, z), n=7, angle=60)
                lathe([(.7, 2.1), (0, 2.75)], ICING, (x, 19.7, z), n=7, angle=60)
    # the signs: a great lolly over the line, an arrow and a striped board
    cyl((0, 20.6, 17.0), 3.6, .5, "cbiscuitL:food", (90, 0, 0), 0, 14)
    coil((0, 20.1, 17.0), .2, 3.0, .5, RED, 2.4, 0, 4, 8)
    for s in (-1, 1):
        box((s * 11.0, 20.7, 16.4), (7.0, .4, 3.4), "cicing:ceramic", 0)
        flat([(-2.6, -.5), (.6, -.5), (.6, -1.2), (2.6, 0), (.6, 1.2), (.6, .5), (-2.6, .5)] if s < 0 else [(-2.6, 0), (-.6, -1.2), (-.6, -.5), (2.6, -.5), (2.6, .5), (-.6, .5), (-.6, 1.2)],
             (s * 11.0, 20.45, 16.4), "cred:ceramic", "-y", .1)
    # hanging lamps
    for x, y in ((-7, 3), (7, 3), (-7, -12), (7, -12)):
        box((x, y, 21.8), (.25, .25, 4.4), CHOC, 0)
        lathe([(1.7, 18.6), (1.5, 19.2), (.45, 19.9), (.01, 20.1)], "ccopper:shiny", (x, y, 0), n=9, angle=50)
        face([(x + 1.6 * cos(-2 * pi * i / 8), y + 1.6 * sin(-2 * pi * i / 8), 18.65) for i in range(8)], "g_yellow")


def SweetFactory():
    """A stepped, winged house: the tall gabled middle, a gabled wing on the right, a low wing turned sideways on the left with the copper works in its yard."""
    candykit.GLOW = "g_yellow"
    mark = lambda s: print("part", s, len(kit.TRIS), flush=True)
    W = lambda x0, x1, y0, y1, z0, z1, m=GINGER: wall(x0, x1, y0, y1, z0, z1, m, 0)
    # the middle: gate of 14 x 14
    for s in (-1, 1):
        W(*sorted((s * 7, s * 15)), -22.9, -21, 0, 33)
    W(-7.2, 7.2, -22.9, -21, 14, 33)
    W(-15, -13.2, -21, -12, 0, 33)
    W(-15, -13.2, -12, 22, 16, 33)
    W(13.2, 15, -21, -17, 0, 33)
    W(13.2, 15, -17, 22, 21, 33)
    W(-15, 15, 21, 22.9, 0, 33)
    W(-13.2, 13.2, -21, 21, 24, 25.2, GINGERD)
    # the right wing
    W(15, 29.8, -17, -15, 0, 22)
    W(28, 29.8, -15, 21, 0, 22)
    W(15, 29.8, 21, 22.9, 0, 22)
    W(15, 28, -15, 21, 20.8, 22, GINGERD)
    # the left wing
    W(-29.8, -15, -12, -10, 0, 17)
    W(-29.8, -28, -10, 21, 0, 17)
    W(-29.8, -15, 21, 22.9, 0, 17)
    W(-28, -15, -10, 21, 15.8, 17, GINGERD)
    box((0, 1, .01), (56.4, 40.4, .14), "cbiscuitL:food", 0)
    for i in range(1, 8):
        box((-28 + i * 7, 1, .1), (.25, 40, .06), "cginger:food", 0)
    box((-22.4, -17.5, .2), (14.8, 11, .4), "cbiscuit:food", 0)          # the yard of the stall and the copper works
    box((22.4, -20, .2), (14.8, 6, .4), "cbiscuit:food", 0)
    mark("walls")
    # the middle roof, the tallest
    mid = [(-16.4, 32.6), (-9, 39.2), (0, 43.4), (9, 39.2), (16.4, 32.6)]
    gable(mid, 32.4, -22.6, -1)
    gable(mid, 32.4, 22.6, 1)
    roof(mid, -23.3, 23.2, under=False)
    waffle(mid, -23.0, 23.0, 9.2, 6.6)
    frost([(x, -23.15, z) for x, z in mid], (0, -1, 0), 3.0, .75, .9, .85)
    frost([(x, 23.1, z) for x, z in mid], (0, 1, 0), 2.4, .85, .8, 2.5)
    for s in (-1, 1):
        frost([(s * 16.4, -23.2, 32.6), (s * 16.4, 23.1, 32.6)], (s, 0, 0), 2.2, .8, .6, 2.0)
    sweep([(0, -23.0, 43.9), (0, 23.0, 43.9)], .9, ICING, 6, angle=80)
    for x, z in ((-12.4, 36.6), (-5, 41.4), (0, 43.9), (5, 41.4), (12.4, 36.6)):
        drop((x, -22.3, z + .3), 1.65 if x == 0 else 1.55)
    for y in (-9, 4, 17):
        drop((0, y, 44.6), 1.6)
    for x in (-9, 9):
        drop((x, -12, 39.6), 1.6)
        drop((x, 11, 39.6), 1.6)
    mark("mid roof")
    # the right wing: a gable to the front
    cx = 22.4
    prof = [(cx - 8.4, 21.6), (cx - 4.6, 27.2), (cx, 31.4), (cx + 4.6, 27.2), (cx + 7.7, 21.8)]
    gable(prof, 22, -16.7, -1)
    gable(prof, 22, 22.8, 1)
    roof(prof, -18.2, 23.3, under=False)
    waffle(prof, -18.0, 23.0, 8.2, 5.6)
    frost([(x, -18.05, z) for x, z in prof], (0, -1, 0), 2.6, .85, .75, .85)
    frost([(x, 23.1, z) for x, z in prof], (0, 1, 0), 2.0, .75, .6, 2.6)
    frost([(cx + 7.7, -18.0, 21.8), (cx + 7.7, 23.2, 21.8)], (1, 0, 0), 2.2, .7, .55, 1.6)
    sweep([(cx, -18.0, 31.8), (cx, 23.0, 31.8)], .8, ICING, 6, angle=80)
    drop((cx, -17.3, 32.1), 1.6)
    for x in (cx - 4.6, cx + 4.6):
        drop((x, -17.4, 27.8), 1.4)
    for y in (-4, 13):
        drop((cx, y, 32.3), 1.5)
    window((cx, -17.1, 23.2), 3.4, 4.8)
    mark("right wing")
    # the left wing: its roof runs across, a gable to the side and a dormer to the front
    with at((-22.4, 5.0, 0), (0, 0, 90)):
        low = [(-18.4, 16.6), (-9, 22.6), (0, 25.6), (9, 22.6), (18.4, 16.6)]
        gable(low, 17, 6.9, 1)
        roof(low, -7.6, 7.2, under=False, tiles_=("croof:food", "croofD:food"))
        waffle(low, -7.4, 7.0, 7.0, 5.0, "croofL:food")
        frost([(x, 7.1, z) for x, z in low], (0, 1, 0), 2.4, .75, .7, 1.0)
        frost([(-18.0, -7.4, 16.6), (-18.0, 7.0, 16.6)], (-1, 0, 0), 1.7, .9, .75, .9)
        frost([(18.0, -7.4, 16.6), (18.0, 7.0, 16.6)], (1, 0, 0), 2.0, .7, .55, 1.8)
        sweep([(0, -7.4, 26.0), (0, 7.0, 26.0)], .75, ICING, 6, angle=80)
        for y in (-3.5, 4.5):
            drop((0, y, 26.4), 1.5)
    for i in range(4):                                       # a row of gumdrops over the eave
        drop((-27.0 + i * 3.4, -12.0, 17.2), 1.35)
    mark("left wing")
    # the great window with sugar panes
    window((0, -23.05, 18.6), 13.6, 16.6, frame=ICING, bars=False)
    for x in (-4.4, 0, 4.4):
        box((x, -23.3, 25.4), (.42, .24, 13.6 if x == 0 else 11.8), GINGERD, 0)
    for z in (22.0, 25.6, 29.2):
        box((0, -23.3, z), (13.2 if z < 28 else 12.0, .24, .42), GINGERD, 0)
    for i in range(1, 6):
        a = pi * i / 6
        bar_((0, -23.3, 28.4), (cos(a) * 6.4, -23.3, 28.4 + sin(a) * 6.4), .36, GINGERD)
    arc_ = [(7.9 * cos(pi - pi * i / 10), -23.3, 28.4 + 7.9 * sin(pi - pi * i / 10)) for i in range(11)]
    sweep([(-7.9, -23.3, 18.6)] + arc_ + [(7.9, -23.3, 18.6)], .65, ICING, 6, angle=80)
    for i in range(1, 10, 2):
        a = pi * i / 10
        brick_at((cos(a) * 9.4, -23.0, 28.4 + sin(a) * 9.4), 90 - i * 18, 2.4, 1.6, "cbiscuitL:food", .6)
    frost([(-9.6, -23.0, 18.2), (9.6, -23.0, 18.2)], (0, -1, 0), 1.3, .9, .35, .85)
    mark("window")
    # the door frame: biscuit stones in a round arch over the gate, icing and canes
    for s in (-1, 1):
        candypost(s * 8.1, -22.6, 0, 13.4, 1.05)
    for i in range(11):
        a = pi * (i + .5) / 11
        x, z = cos(a) * 8.5, 12.9 + sin(a) * 3.9
        brick_at((x, -22.9, z), -(a * 180 / pi - 90) * .7, 2.35, 1.9, "cbiscuitL:food" if i % 2 else "cbiscuit:food", .95)
    over = [(cos(pi - pi * i / 12) * 9.6, -23.0, 13.0 + sin(pi * i / 12) * 4.7) for i in range(13)]
    sweep(over, .55, ICING, 6, angle=80)
    drop((0, -22.7, 17.8), 1.2, "cred:food")
    mark("door")
    # canes at the corners, windows, awnings and icing ledges
    for x, y, h, ball_ in ((-14.6, -22.35, 31.6, True), (14.6, -22.35, 31.6, True), (29.2, -16.6, 21.2, True), (-29.2, -11.6, 16.4, True), (29.2, 22.4, 21.2, False), (-29.2, 22.4, 16.4, False)):
        candypost(x, y, 0, h, 1.2, ball_)
    for s in (-1, 1):
        gate(s)
        box((s * 6.83, -22.1, 6.7), (.34, 2.6, 13.2), "cchocM:food", 0)          # the lining of the opening
        box((s * 13.6, -23.1, .9), (1.6, .8, 1.8), "cbiscuitL:food", .12, seg=1)
    box((0, -22.1, 13.6), (14.0, 2.6, .7), "cchocM:food", 0)
    fan = [(6.7 * cos(pi * i / 10), 13.95 + 2.1 * sin(pi * i / 10)) for i in range(11)]
    flat(fan, (0, -22.95, 0), "g_yellow", "-y", .12)                                    # the lit fan over the gate
    for i in range(1, 6):
        a = pi * i / 6
        bar_((0, -23.15, 13.95), (cos(a) * 6.5, -23.15, 13.95 + sin(a) * 2.0), .3, GINGERD)
    for x in (18.8, 25.6):
        window((x, -17, 3.2), 3.8, 6.2)
        window((x, -17, 13.6), 3.6, 6.2)
        lintel(x, -17.35, 13.6, 3.6, 6.2)
    awning(22.2, -17, 10.4, 11.4, 1.3, 1.6)
    frost([(15.0, -17, 21.0), (28.4, -17, 21.0)], (0, -1, 0), 1.8, .8, .5, .85)
    stall()
    window((-26.2, -12, 10.9), 2.7, 4.3)
    for y in (-8, 4):
        window((29.8, y, 12.6), 3.6, 6.4, "+x")
    for y in (-8, 4, 15):
        window((29.8, y, 3.2), 3.6, 6.2, "+x")
    frost([(29.85, -16, 11.4), (29.85, 22, 11.4)], (1, 0, 0), 1.3, .6, .35, 2.0)
    for y in (-3, 15):
        window((-29.8, y, 4.0), 3.6, 6.6, "-x")
    window((-29.8, 5.0, 18.0), 3.4, 4.6, "-x")
    mark("fronts")
    # the back: a loading door under an awning, pipes to the roof, a swirl in the gable
    flat(arched(8, 10.5, 8), (0, 22.95, 0), "cchocM:food", "+y", .2)
    for x in (-2, 0, 2):
        box((x, 23.2, 4.2), (.2, .12, 8.2), CHOC, 0)
    sweep([(-4.3, 23.2, 0)] + [(-4.3 * cos(pi * i / 8), 23.2, 6.5 + 4.3 * sin(pi * i / 8)) for i in range(9)] + [(4.3, 23.2, 0)], .7, ICING, 5, angle=80)
    for x in (-1, 1):
        ico((x, 23.4, 4.6), .4, GOLD, 1)
    awning(0, 23.0, 12.0, -10.4, -1.0, 1.4)
    for x in (-20, -9, 9, 20):
        window((x, 22.9, 3.2), 3.6, 6.2, "+y", bars=False)
        box((x, 23.02, 5.6), (3.4, .1, .3), GINGERD, 0)
    for x in (-20, -6, 6, 20):
        window((x, 22.9, 11.0 if abs(x) > 15 else 17.0), 3.4, 5.6 if abs(x) < 15 else 4.4, "+y", bars=False)
    frost([(-14.8, 22.9, 26.4), (14.8, 22.9, 26.4)], (0, 1, 0), 2.2, .8, .5, 2.4)
    frost([(15.0, 22.9, 21.0), (28.6, 22.9, 21.0)], (0, 1, 0), 1.8, .8, .5, 2.4)
    frost([(-28.6, 22.9, 16.0), (-15.0, 22.9, 16.0)], (0, 1, 0), 1.8, .8, .5, 2.4)
    cyl((0, 22.95, 33.6), 2.9, .5, "cbiscuitL:food", (90, 0, 0), .12, 14)
    coil((0, 23.4, 33.6), .25, 2.5, .42, ICING, 2.0, 0, 4, 9)
    for x in (-12, 12):
        pipe([(x, 23.05, 0), (x, 23.05, 27), (x * .9, 23.05, 30), (x * .72, 22.9, 31.5)], .6, [((x, 23.05, z), (0, 0, 0)) for z in (8, 19)])
    mark("back")
    # biscuit brickwork with depth
    with at((0, -22.9, 0)):
        masonry(-14.0, -9.4, 14.8, 31, [], 2.3, 4.0, .65)
        masonry(9.4, 14.0, 14.8, 31, [], 2.3, 4.0, .65)
    with at((0, -17, 0)):
        masonry(15.4, 28.4, 11.8, 20.6, [(x - 2.4, x + 2.4, 12.8, 21) for x in (18.8, 25.6)], 2.3, 4.6, .55)
        masonry(15.4, 28.4, 1.4, 9.4, [(x - 2.4, x + 2.4, 0, 12) for x in (18.8, 25.6)], 2.3, 4.6, .55)
    upper = {180: [(u - 2.6, u + 2.6, z - .8, z + 6.6) for u, z in ((-20, 11.0), (20, 11.0), (-6, 17.0), (6, 17.0))],       # windows of the upper floor stay free
             90: [(u - 2.6, u + 2.6, 11.6, 20.0) for u in (-11, 1)]}
    for turn, x, y, half in ((90, 29.8, 3, 18), (-90, -29.8, -5.5 + 11, 15), (180, 0, 22.9, 27)):
        with at((x, y, 0), (0, 0, turn)):
            masonry(-half, half, 2.6, 15.4 if turn == -90 else 20.6, [(u - 2.4, u + 2.4, z - .8, z + 7.6) for u in range(-21, 22, 6) for z in (3.2,)] + upper.get(turn, []), 2.3, 5.2, .24)
    def plinth(a, b, turn, x, y):
        n = max(1, round((b - a) / 4.4))
        with at((x, y, 0), (0, 0, turn)):
            for i in range(n):
                tall = 2.5 if i % 3 == 0 else 1.9
                brick(a + (b - a) * (i + .5) / n, tall / 2, (b - a) / n - .2, tall, "cbiscuitL:food" if i % 2 else "cbiscuit:food", .85, .4)
    plinth(15.2, 29.6, 0, 0, -17)
    plinth(-29.6, -15, 0, 0, -12)
    plinth(-16, 22.4, 90, 29.8, 0)
    plinth(-22.4, 12, -90, -29.8, 0)
    plinth(5.0, 28.8, 180, 0, 22.9)
    plinth(-28.8, -5.0, 180, 0, 22.9)
    mark("bricks")
    # where the liquorice wheel turns: a bearing on the left wall
    cyl((-30.0, 0, 13), 3.0, .7, "cwheel:ceramic", (0, 90, 0), .2, 14)
    cyl((-30.35, 0, 13), 1.25, 1.1, COPPER, (0, 90, 0), .2, 10)
    for i in range(6):
        a = i * pi / 3
        ico((-30.4, cos(a) * 2.3, 13 + sin(a) * 2.3), .32, GOLD, 1)
    works()
    mark("works")
    chimney(-21.6, 4, 23, 38.0, 2.8)
    chimney(9.6, -3, 35, 46.5, 2.8)
    chimney(18.0, -7, 24, 37.0, 2.1)
    drum(-16.6, -6, [(1.1, 20), (1.1, 27.4), (1.45, 27.6), (1.45, 28.6), (1.15, 29.2), (.6, 29.8), (.02, 30)], n=10, dark=(1,))
    mark("chimneys")
    inside()
    mark("inside")


def scallop(a, b, n, y0, y1, m, lip=.28):
    """Biscuit roof tiles on a slope from a (lower) to b (x, z): rows with round lower edges, ridge along Y."""
    a, b = Vector((a[0], 0, a[1])), Vector((b[0], 0, b[1]))
    up = Vector((-(b.z - a.z), 0, b.x - a.x)).normalized()
    if up.z < 0:
        up = -up
    rows = max(1, round((b - a).length / 3.4))
    for i in range(rows):
        lo, hi = a.lerp(b, i / rows), a.lerp(b, (i + 1) / rows)
        w = (y1 - y0) / n
        for k in range(-1 if i % 2 else 0, n):
            ya, yb = max(y0, y0 + w * (k + (.5 if i % 2 else 0))) + .08, min(y1, y0 + w * (k + 1 + (.5 if i % 2 else 0))) - .08
            if yb - ya < .8 or not keep(lo.x, (ya + yb) / 2):
                continue
            step = hi - lo
            edge = [(.3, ya), (0, (ya + yb) / 2), (.3, yb)]
            low = [lo + step * t + Vector((0, y, 0)) + up * lip for t, y in edge]
            top = [hi + Vector((0, yb, 0)) + up * .06, hi + Vector((0, ya, 0)) + up * .06]
            poly = low + top
            if (poly[1] - poly[0]).cross(poly[2] - poly[0]).dot(up) < 0:
                poly = poly[::-1]
            tag = m[(i * 2 + k * (1 + i % 2)) % len(m)]
            face(poly, tag)
            for p, q in zip(low, low[1:]):
                quad = [p - up * lip, q - up * lip, q, p]
                if (quad[1] - quad[0]).cross(quad[2] - quad[0]).dot(lo - hi) < 0:
                    quad = quad[::-1]
                face(quad, tag)


BITE = 9.0                                                   # how far the bite reaches along the front left eave


def bitten(y, y0=-18.9):
    """How far up the lower left slope (0..1) the roof has been eaten at y."""
    q = (y - y0) / BITE
    return 0 if q >= 1 else .92 * (1 - q * q) ** .5 + .09 * abs(sin(q * pi * 3.5))


def keep(x, y):
    return not (x < -11 and y < -18.9 + BITE and bitten(y) > (x + 19) / 9 - .1)


def GingerHouse():
    candykit.GLOW = "g_yellow"
    mark = lambda s: print("part", s, len(kit.TRIS), flush=True)
    for s in (-1, 1):
        wall(*sorted((s * 17, s * 18.8)), -19, 19, 0, 18.2, b=0)
        wall(*sorted((s * 3, s * 17.2)), -18.9, -17, 0, 18.2, b=0)
    wall(-3.2, 3.2, -18.9, -17, 8.5, 18.2, b=0)
    wall(-17.2, 17.2, 17, 18.9, 0, 18.2, b=0)
    wall(-18, 18, -18, 18, 17.6, 18.4, GINGERD, 0)
    box((0, 0, .01), (34.2, 34.2, .14), "cbiscuitL:food", 0)
    for i in range(1, 6):
        box((-17 + i * 5.7, 0, .1), (.22, 34, .06), "cginger:food", 0)
    prof = [(-19, 17.6), (-10, 22.6), (0, 25.6), (10, 22.6), (19, 17.6)]
    for y, way in ((-18.6, -1), (18.6, 1)):
        gable(prof, 18, y, way)
    roof(prof[1:], -18.9, 18.9, th=.9)
    # the lower left slope in slices, so that the bite can be taken out of its front corner
    cuts = [-18.9 + BITE * i / 9 for i in range(10)] + [18.9]
    a, b = Vector((-19, 0, 17.6)), Vector((-10, 0, 22.6))
    down = Vector((0, 0, .9))
    for ya, yb in zip(cuts, cuts[1:]):
        p, q = a.lerp(b, bitten(ya)), a.lerp(b, bitten(yb))
        top = [b + Vector((0, ya, 0)), b + Vector((0, yb, 0)), q + Vector((0, yb, 0)), p + Vector((0, ya, 0))]
        top = top if (top[1] - top[0]).cross(top[2] - top[0]).z > 0 else top[::-1]
        face(top, "cchoc:food")
        face([v - down for v in top[::-1]], GINGERD)
        edge = [p + Vector((0, ya, 0)) - down, q + Vector((0, yb, 0)) - down, q + Vector((0, yb, 0)), p + Vector((0, ya, 0))]
        face(edge if (edge[1] - edge[0]).cross(edge[2] - edge[0]).x < 0 else edge[::-1], "cbiscuitL:food")     # the pale crumb of the bite
    for i in range(10):                                          # the toothed, crumbly rim
        y = -18.9 + BITE * i / 9
        p = a.lerp(b, bitten(y))
        lump((p.x + .25, max(y, -18.6), p.z - .25), .55, "cbiscuitL:food" if i % 2 else "cbiscuit:food", 1, .3, 2, i)
    for x, y, s in ((-18.4, -18.7, .7), (-16.6, -18.9, .45), (-19.0, -16.6, .55), (-14.8, -19.0, .35), (-19.1, -13.6, .4)):
        lump((x, y, s * .7), s, "cbiscuit:food", 1, .35, 2, int(-x * 5) % 9)
    mark("roof")
    scallop(prof[0], prof[1], 10, -18.4, 18.4, TILE)
    scallop(prof[1], prof[2], 10, -18.4, 18.4, TILE)
    scallop(prof[4], prof[3], 10, -18.4, 18.4, TILE)
    scallop(prof[3], prof[2], 10, -18.4, 18.4, TILE)
    mark("tiles")
    # the thick icing: over both gables, along both eaves, in long round tongues
    cut = a.lerp(b, bitten(-18.9) - .02)
    for y, way in ((-18.9, -1), (18.9, 1)):
        path = [(x, y, z) for x, z in prof]
        if way < 0:
            path = [(cut.x + .5, y, cut.z + .2)] + path[1:]
        frost(path, (0, way, 0), 3.8, 1.0, .85, 1.6)
    frost([(-19.0, -18.9 + BITE, 17.6), (-19.0, 18.9, 17.6)], (-1, 0, 0), 3.2, .9, .8, 1.6)
    frost([(19.0, -18.9, 17.6), (19.0, 18.9, 17.6)], (1, 0, 0), 3.2, .9, .8, 1.6)
    sweep([(0, -19.05, 25.75), (0, 19.05, 25.75)], .9, ICING, 6, angle=80)
    for y in range(-12, 13, 8):                                  # dollops along the ridge
        for s in (-1, 1):
            lump((s * 1.0, y + s * 1.2, 25.5), 1.1, ICING, 1, .2, 1.5, abs(y + s))
    mark("frost")
    for i, y in enumerate((-17.6, -11.8, -5.9, 0, 5.9, 11.8, 17.6)):
        drop((0, y, 26.0), 1.52, ("cred:food", "corange:food", "cyellow:food")[i % 3])
    for s in (-1, 1):
        for i, y in enumerate((-16.4, -10.4, -4.4, 1.6, 7.6, 13.6)):
            if s < 0 and y < -18.9 + BITE:
                continue
            drop((s * 17.45, y + (s > 0) * 1.4, 18.6), 1.85, ("corange:food", "cred:food", "cyellow:food")[(i + (s > 0)) % 3])
        for x, z in ((s * 9.6, 22.9), (s * 15.4, 19.7)):
            if keep(x, -17.8):
                drop((x, -17.8, z), 1.95 if abs(x) < 12 else 1.75)
            if abs(x) < 12:
                drop((x, 17.8, z), 1.9)
    mark("drops")
    # the corners: thick canes on icing mounds with a gumdrop
    for s in (-1, 1):
        for t in (-1, 1):
            candypost(s * 18.55, t * 18.6, 0, 16.6, 1.25, False)
            lathe([(1.45, 0), (1.45, .9), (1.2, 1.7), (.7, 2.3)], ICING, (s * 18.45, t * 18.45, 2.0), n=6, angle=80)
        drop((s * 16.4, -18.9, 3.1), 1.0, "cred:food")
        lump((s * 16.4, -18.7, 2.9), .85, ICING, 1, .2, 1.4, 3)
    # the plinth of chunky biscuit stones
    for turn, x, y, lo, hi in ((0, 0, -18.9, -18.0, -5.2), (0, 0, -18.9, 5.2, 18.0), (90, 18.8, 0, -18.6, 18.6), (-90, -18.8, 0, -18.6, 18.6), (180, 0, 18.9, -18.6, 18.6)):
        n = max(1, round((hi - lo) / 5.0))
        with at((x, y, 0), (0, 0, turn)):
            for i in range(n):
                tall = 2.9 if i % 2 == 0 else 2.4
                brick(lo + (hi - lo) * (i + .5) / n, tall / 2, (hi - lo) / n - .2, tall, "cbiscuit:food" if i % 2 else "cbiscuitL:food", .95, .45)
    mark("corners")
    # crumbs and spice in the gingerbread of the walls
    for turn, x, y, half in ((0, 0, -19.0, 16.4), (90, 18.8, 0, 16.6), (-90, -18.8, 0, 16.6), (180, 0, 18.9, 16.6)):
        with at((x, y, 0), (0, 0, turn)):
            for i in range(9):
                u, z = -half + 2 * half * ((i * .618 + x * .13 + y * .07) % 1), 3.6 + 12.4 * ((i * .414 + .3) % 1)
                if turn == 0 and (abs(u) < 6.6 or 7.6 < abs(u) < 14.8 and z < 14.5):
                    continue
                k = .35 + .45 * rnd.random()
                brick(u, z, k * 1.5, k, ("cgingerD:food", "cbiscuit:food", "cchocM:food")[i % 3], .16, k * .3)
    mark("crumbs")
    # the door: canes, biscuit stones, a thick icing arch and two wooden leaves swung inwards
    for s in (-1, 1):
        candypost(s * 4.5, -18.9, 0, 9.0, .85)
        with at((s * 3.05, -16.9, 0), (0, 0, s * 8)):
            box((s * .3, 1.55, 4.2), (.4, 3.1, 8.3), "cgingerD:food", 0)
            for y in (.6, 1.55, 2.5):
                box((s * .08, y, 4.2), (.08, .14, 7.8), CHOC, 0)
            ico((s * 0.0, 2.7, 4.2), .3, GOLD, 1)
    arc = [(4.3 * cos(pi - pi * i / 10), -19.0, 9.0 + 3.7 * sin(pi * i / 10)) for i in range(11)]
    sweep(arc, [.7, .8, .85, .85, .85, .9, .85, .85, .85, .8, .7], ICING, 7, angle=80)
    flat([(x * .9, z - .2) for x, _, z in arc], (0, -18.95, 0), "cchocM:food", "-y", .12)
    for x in (-2.0, 0, 2.0):
        box((x, -19.1, 10.2), (.18, .1, 2.6 if x == 0 else 1.8), CHOC, 0)
    for x in (-1.3, 1.3):
        ico((x, -19.35, 9.5), .4, GOLD, 1)
    for i in range(7):
        a_ = pi * (i + .5) / 7
        brick_at((cos(a_) * 5.9, -18.95, 9.0 + sin(a_) * 5.1), -(a_ * 180 / pi - 90) * .7, 2.1, 1.3, "cbiscuitL:food" if i % 2 else "cbiscuit:food", .7)
    box((0, -19.25, .2), (7.4, 1.3, .5), "cbiscuitL:food", .2, seg=1)
    # the swirl above the door
    cyl((0, -19.05, 18.3), 2.7, .5, "cbiscuitL:food", (90, 0, 0), .12, 16)
    coil((0, -19.45, 18.3), .25, 2.3, .38, ICING, 2.0, 0, 4, 9)
    mark("door")
    # windows with icing brows and sills
    for s in (-1, 1):
        window((s * 11.2, -18.95, 4.6), 5.2, 7.4)
        lintel(s * 11.2, -19.3, 4.6, 5.2, 7.4)
        frost([(s * 11.2 - 3.3, -18.95, 4.3), (s * 11.2 + 3.3, -18.95, 4.3)], (0, -1, 0), 1.3, .85, .35, 1.7)
        way = "-x" if s < 0 else "+x"
        for y in (-9.5, 9.5):
            window((s * 18.8, y, 4.6), 5.0, 7.4, way)
            frost([(s * 18.8, y - 3.2, 4.3), (s * 18.8, y + 3.2, 4.3)], (s, 0, 0), 1.2, .7, .35, 2.6)
    for x in (-9, 9):
        window((x, 18.9, 4.6), 5, 7.4, "+y", bars=False)
        for z in (6.8, 9.2):
            box((x, 19.02, z), (4.8, .1, .3), GINGERD, 0)
        box((x, 19.1, 4.3), (6.4, .7, .7), ICING, 0)
    mark("windows")
    # the chimney on the right
    box((11, 4, 23.6), (4.8, 4.8, 5.2), GINGERD, 0)
    for turn, x, y in ((0, 11, 1.6), (90, 13.4, 4), (-90, 8.6, 4), (180, 11, 6.4)):
        with at((x, y, 0), (0, 0, turn)):
            for i, z in enumerate((22.4, 24.2)):
                for u, w in ((-1.2, 2.15), (1.2, 2.15)) if i % 2 else ((-1.6, 1.4), (.7, 2.9)):
                    brick(u, z, w, 1.2, "cginger:food" if (i + int(u > 0)) % 2 else "cbiscuit:food", .28, .18)
    lathe([(0, 25.4), (3.05, 25.4), (3.45, 26.0), (3.0, 26.7), (1.5, 27.0), (0, 27.0)], ICING, (11, 4, 0), n=10, angle=80)
    for dx, dy, d in ((-2.0, -2.6, 1.8), (.2, -2.9, 2.9), (2.1, -2.6, 1.3), (2.9, .7, 2.2), (-2.9, -.5, 1.8), (.5, 2.9, 1.5)):
        sweep([(11 + dx, 4 + dy, 26.1), (11 + dx, 4 + dy, 26.1 - d)], [.55, .38], ICING, 6)
        pebble((11 + dx, 4 + dy, 26.1 - d), (.42, .42, .42), ICING)
    drop((11, 4, 26.3), 1.3, "cred:food")
    # inside
    for s in (-1, 1):
        box((s * 8, 0, 17.4), (4, 4, .3), GLOW, 0)
        cane([(s * 16.6, 16.6, 0), (s * 16.6, 16.6, 17.8)], .7, 6, twist=.85, step=3, w=1, cap=False)
    cyl((0, 2, .14), 7, .16, "cpink:food", b=0, n=14)
    cyl((0, 2, .2), 5, .16, "cicing:food", b=0, n=12)
    cyl((0, 2, .26), 3, .16, "cpink:food", b=0, n=10)
    box((0, 16.2, 3.2), (9, 1.8, 6.4), "cchocM:food", 0)
    flat(arched(6, 4.6, 8), (0, 15.3, .3), "cliq:ceramic", "-y", .1)
    flat(arched(3.4, 2.6, 8), (0, 15.15, .4), "g_fire", "-y", .08)
    box((0, 15.6, 6.8), (10, 2.8, .7), ICING, 0)
    box((0, 17.0, 12), (4, 1.4, 11), "cchocM:food", 0)


HOUSES = {f.__name__: f for f in (SweetFactory, GingerHouse)}

"""The hotel's flowers: hydrangea heads made of many four-petalled florets, lilies, a porcelain vase and a stone tub."""
from hotelkit import *  # noqa: F403

PINKS, LILACS = ("hpink:cloth", "hpinkL:cloth"), ("hlil:cloth", "hlilL:cloth")
LEAF, LEAFL = "hgreen:cloth", "hgreenL:cloth"
GOLDEN_ANGLE = 2.39996


def basis(n):
    u = n.orthogonal().normalized()
    return u, n.cross(u)


def out(pts, m, n):
    """A face turned to show towards n."""
    if (pts[1] - pts[0]).cross(pts[2] - pts[0]).dot(n) < 0:
        pts = pts[::-1]
    face([tuple(p) for p in pts], m)


def floret(c, n, r, m, turn):
    """Four cupped petals round a small eye."""
    u, v = basis(n)
    for i in range(4):
        a = turn + i * pi / 2
        d, e = u * cos(a) + v * sin(a), u * cos(a + pi / 2) + v * sin(a + pi / 2)
        out([c, c + d * r * .52 - e * r * .42 + n * r * .22, c + d * r * 1.08 + n * r * .12, c + d * r * .52 + e * r * .42 + n * r * .22], m, n)


def head(c, R, tones, count, seed, sub=1):
    """One round hydrangea head: florets all over a small dark heart."""
    c = Vector(c)
    ico(tuple(c), R * (.92 if sub == 1 else .88), "hpinkD:cloth" if tones == PINKS else "hlilD:cloth", sub, angle=80)
    for i in range(count):
        z = 1 - 1.7 * (i + .5) / count
        q = (1 - z * z) ** .5
        a = i * GOLDEN_ANGLE + seed
        n = Vector((cos(a) * q, sin(a) * q, z))
        lift = R * (.93 + .1 * rnd.random())
        floret(c + n * lift, n, R * .42, tones[(i * 7 + seed) % 3 == 0], rnd.random() * pi)


def leaf(base, tip, width, m):
    """A pointed leaf, folded along its middle, seen from both sides."""
    a, b = Vector(base), Vector(tip)
    d = b - a
    side = d.cross(Vector((0, 0, 1))).normalized() * width
    up = side.cross(d).normalized()
    if up.z < 0:
        up = -up
    mid, fold = a + d * .45, up * width * .35
    for s in (-1, 1):
        edge = mid + side * s + fold
        pts = [a, edge, b]
        out(pts, m, up)
        out(pts, m, -up)


def lily(c, n, r, turn):
    """Six pointed white petals with golden stamens."""
    c, n = Vector(c), Vector(n).normalized()
    u, v = basis(n)
    for i in range(6):
        a = turn + i * pi / 3
        d, e = u * cos(a) + v * sin(a), u * cos(a + pi / 2) + v * sin(a + pi / 2)
        lift = .34 if i % 2 else .5
        mid = c + d * r * .55 + n * r * lift * .55
        tip = c + d * r + n * r * lift
        out([c, mid - e * r * .24, tip, mid + e * r * .24], "hivory:cloth", n)
    for i in range(3):
        a = turn + .5 + i * 2 * pi / 3
        top = c + n * r * .62 + (u * cos(a) + v * sin(a)) * r * .22
        sweep([tuple(c), tuple(top)], .035, LEAFL, 3, caps=False)
        ico(tuple(top), .075, "hbrassL:brass", 1, angle=80)


def FlowerVase():
    prof = [(0, 0), (.52, 0), (.56, .14), (.4, .26), (.54, .42), (.72, .64), (.85, .92), (.87, 1.14), (.82, 1.36), (.68, 1.56), (.5, 1.72), (.45, 1.84), (.6, 2.05), (.48, 2.05), (.38, 1.86), (0, 1.86)]
    lathe(prof, IVORY, n=20, angle=60)
    for k in range(6):                                       # blue sprigs painted round the belly
        a = k * pi / 3 + .2
        for da, z, size, rr in ((0, 1.04, .17, .87), (.22, 1.3, .09, .83), (-.2, .78, .1, .79), (.3, .86, .07, .83), (-.28, 1.28, .07, .835)):
            n = Vector((cos(a + da), sin(a + da), 0))
            u = Vector((-n.y, n.x, 0))
            for i in range(4):
                t = i * pi / 2 + k + da
                d, e = u * cos(t) + Vector((0, 0, sin(t))), u * cos(t + pi / 2) + Vector((0, 0, sin(t + pi / 2)))
                base = n * (rr + .02) + Vector((0, 0, z))
                out([base, base + d * size * .55 - e * size * .4, base + d * size, base + d * size * .55 + e * size * .4], "hdelft:ceramic", n)
    for z, r in ((.16, .56), (1.99, .57)):
        torus((0, 0, z), r, .035, BRASSL, n=16, k=3)
    heads = (((-.55, -.12, 2.5), .6, PINKS, 24), ((.56, -.18, 2.45), .58, LILACS, 22), ((0, -.3, 2.85), .66, PINKS, 26),
             ((.12, .45, 2.75), .62, LILACS, 20), ((-.2, .1, 3.02), .46, PINKS, 16))
    for i, (c, R, tones, n) in enumerate(heads):
        sweep([(c[0] * .15, c[1] * .15, 1.8), c], .05, LEAF, 4, caps=False)
        head(c, R, tones, n, i * 3 + 1, 2)
    for i in range(7):
        a = i * 2 * pi / 7 + .25
        leaf((cos(a) * .35, sin(a) * .35, 2.02), (cos(a) * 1.28, sin(a) * 1.28, 2.2 - .25 * (i % 2)), .3, LEAF if i % 2 else LEAFL)


def FlowerTub():
    lathe([(0, 0), (1.45, 0), (1.45, .28), (1.05, .4), (.9, .62), (1.25, .9), (1.72, 1.5), (1.8, 2.05), (1.98, 2.15), (1.98, 2.4), (1.68, 2.42), (1.6, 2.2), (0, 2.2)], MARB, n=16, angle=40)
    torus((0, 0, 1.62), 1.76, .07, MARBP, n=16, k=3)
    ico((0, 0, 2.95), (1.35, 1.35, 1.2), LEAF, 2, angle=80)
    centre = Vector((0, 0, 3.45))
    spots = [(0, 0, 1)]
    for k, (z, count, off) in enumerate(((.55, 5, 0.3), (.02, 7, .75))):
        spots += [(cos(off + i * 2 * pi / count) * (1 - z * z) ** .5, sin(off + i * 2 * pi / count) * (1 - z * z) ** .5, z) for i in range(count)]
    lilies = {2, 4, 7, 10, 12}
    for i, d in enumerate(spots):
        d = Vector(d).normalized()
        c = centre + Vector((d.x * 1.32, d.y * 1.32, d.z * 1.4))
        if i in lilies:
            lily(tuple(c + d * .35), tuple(d), .74, i)
            u, v = basis(d)
            for k in range(5):
                a = k * 2 * pi / 5 + i
                leaf(tuple(c - d * .2), tuple(c + d * .12 + (u * cos(a) + v * sin(a)) * .8), .28, LEAFL if k % 2 else LEAF)
        else:
            head(tuple(c), .68, LILACS, 22, i)
    for i in range(14):
        a = i * 2 * pi / 14 + .1
        leaf((cos(a) * 1.15, sin(a) * 1.15, 2.45), (cos(a) * 1.97, sin(a) * 1.97, 2.55 + .7 * ((i * .618) % 1)), .34, LEAF if i % 2 else LEAFL)
    for i, a in enumerate((-2.2, -1.75, -1.0, -.45, .9, 2.4, 3.3)):
        c = Vector((cos(a) * 1.82, sin(a) * 1.82, 2.425))
        u, v = Vector((cos(a * 3), sin(a * 3), 0)) * .17, Vector((-sin(a * 3), cos(a * 3), 0)) * .1
        out([c - u, c + v, c + u, c - v], ("hlilL:cloth", "hivory:cloth", "hpinkL:cloth")[i % 3], Vector((0, 0, 1)))


FLOWERS = {f.__name__: f for f in (FlowerVase, FlowerTub)}

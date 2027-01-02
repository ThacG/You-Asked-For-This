"""The letter opener of legend: a round brass blade with a branch on it, a crown of five balls, a violet tassel, and its sheath. Both point
to the front and fit into each other. Beside them the crescent that flies: layers of torn violet and black paper behind one pale edge, and
an envelope that has been opened. The blade and the sheath are modelled four times too large, the envelope twice. Front -Y, Z up."""
import numpy as np
from gearkit import *  # noqa: F403

VIOLET, DEEP, DARK, RIM = "gswap:torn", "gswapV:torn", "gswapD:torn", "gswapL:torn"
ROYAL, CLOTH, EDGE = "groyal:royal", "gtassel:royal", "gedge:shine"
PAPER, LINED = "genvl:letter", "gviolin:letter"
TIP = 9.3                                                                            # how far the blade reaches from the grip


def along():
    """Inside it the length runs upwards and y looks up."""
    return at((0, 0, 0), (90, 0, 0))


def broad(z):
    """Half the width of the blade."""
    return float(np.interp(z, [1.0, 1.7, 3.5, 6.0, 7.8, 8.5, 9.0, 9.22, TIP], [.55, .72, .88, 1.06, 1.16, 1.06, .74, .42, .0]))


def blade():
    with along():
        lathe([(0, -3.55), (.30, -3.50), (.52, -3.28), (.58, -3.0), (.50, -2.72), (.34, -2.58), (.46, -2.52), (.50, -2.38), (.42, -2.28)], BRASS, n=18, angle=70)
        lathe([(.42, -2.32), (.60, -2.0), (.70, -1.5), (.64, -.8), (.48, -.2), (.46, .0)], "ghilt:hilt", n=18, angle=75)
        lathe([(.46, -.06), (.62, -.02), (.66, .12), (.56, .22), (.56, .30), (.74, .36), (.78, .52), (.70, .66), (.54, .72), (.58, .84), (.50, 1.02), (.0, 1.1)], BRASS, n=18, angle=45)
        for i in range(5):                                                             # the crown
            a = 2 * pi * i / 5 + .31
            sweep([(.55 * cos(a), .55 * sin(a), .62), (.86 * cos(a), .86 * sin(a), .84), (.98 * cos(a), .98 * sin(a), 1.10)], .11, BRASS, 5, angle=80)
            ball((1.0 * cos(a), 1.0 * sin(a), 1.20), .235, BRASS, n=9)
        zs = [1.0, 1.35, 1.9, 2.7, 3.6, 4.6, 5.6, 6.6, 7.4, 7.9, 8.35, 8.7, 8.95, 9.12, 9.24, TIP]
        for s in (1, -1):                                                              # two faces with a raised rim
            rows = []
            for z in zs:
                w = broad(z)
                q = max(0., w - .20)
                rows.append([(-w, 0, z), (-max(0, w - .05), .15, z), (-q, .17, z), (-max(0, q - .07), .09, z), (0, .10, z), (max(0, q - .07), .09, z), (q, .17, z), (max(0, w - .05), .15, z), (w, 0, z)])
            rows = [[(x, y * s, z) for x, y, z in r] for r in rows]
            grid(rows, BRASS, 40, inside=s > 0)
            stem = curve([(0, .10 * s, 1.7), (.07, .13 * s, 3.4), (-.05, .13 * s, 5.4), (0, .11 * s, 7.5)], 4)
            sweep(stem, [.075] * (len(stem) - 1) + [.03], BRASS, 5, angle=80)
            for i in range(6):                                                         # the branch, leaf by leaf
                for side_ in (-1, 1):
                    z = 2.1 + i * .88 + (.36 if side_ > 0 else 0)
                    big = .74 - .045 * i
                    with at((side_ * .04, .11 * s, z), (0, side_ * 33, 0)):
                        with at((0, 0, big * .58), (0, 0, 0), (.16, .10, big * .55)):
                            leaf = [(0, -1), (.75, -.35), (.95, .15), (.5, .65), (0, 1)]
                            tip_ = [[(x, 0, zz), (0, s * 1.0 * (1 - zz * zz * .9), zz), (-x, 0, zz)] for x, zz in leaf]
                            grid(tip_, BRASS, 30, inside=s < 0)
            with at((0, .09 * s, 7.95), (0, 0, 0), (.18, .1, .42)):
                leaf = [(0, -1), (.75, -.35), (.95, .15), (.5, .65), (0, 1)]
                grid([[(x, 0, zz), (0, s * 1.0 * (1 - zz * zz * .9), zz), (-x, 0, zz)] for x, zz in leaf], BRASS, 30, inside=s < 0)
    torus((0, 2.45, -.66), .17, .055, BRASS, (0, 90, 0), n=10, k=5)
    with at((0, 2.5, -.78), (-16, 0, 0)):                                              # the tassel hangs down
        lathe([(.10, 0), (.24, -.08), (.27, -.34), (.38, -.44), (.40, -.62), (.32, -.70)][::-1], BRASS, n=12, angle=45)
        for i in range(12):
            r, a = (.0, 0) if i == 0 else (.24, 2 * pi * i / 11)
            far = r * 2.3
            sweep([(r * cos(a), r * sin(a), -.62), (far * .72 * cos(a), far * .72 * sin(a), -1.2), (far * cos(a), far * sin(a), -1.95 - .12 * (i % 3))], [.10, .135, .085], CLOTH, 5, angle=80)


def sheath():
    n = 20
    def oval(z, w, d):
        return [(w * cos(2 * pi * j / n), d * sin(2 * pi * j / n), z) for j in range(n)]
    with along():
        line = [(1.55, 1.22, .50), (2.6, 1.28, .50), (4.0, 1.34, .48), (5.6, 1.40, .46), (7.2, 1.40, .44), (8.3, 1.20, .42), (9.0, .86, .38), (9.45, .5, .32)]
        grid([oval(z, w, d) for z, w, d in line], ROYAL, 70, closed=True)
        grid([oval(z, w - .12, d - .10) for z, w, d in line[:4]], HOLE, 70, closed=True, inside=True)
        mouth = [(1.70, 1.26, .54), (1.72, 1.42, .68), (1.52, 1.46, .72), (1.42, 1.36, .62), (1.34, 1.36, .62), (1.26, 1.46, .72), (1.06, 1.42, .68), (1.04, 1.16, .44), (1.5, 1.12, .42)]
        grid([oval(z, w, d) for z, w, d in mouth[::-1]], BRASS, 50, closed=True)
        for x, y in ((-1.35, 0), (1.35, 0), (0, .68)):
            ball((x * 1.1, y * 1.15, 1.95), .22, BRASS, n=9)
        lathe([(.62, 9.0), (.66, 9.16), (.58, 9.28), (.46, 9.34), (.56, 9.6), (.52, 9.9), (.34, 10.12), (0, 10.2)], BRASS, n=16, angle=60)


R0, SPREAD = 6.3, 76.


def arc(t, back):
    """A place on the crescent: t from tip to tip, back: studs behind its edge."""
    a = rad(SPREAD * t)
    k = 6.2 / (R0 * sin(rad(SPREAD)))
    x, y = k * R0 * sin(a), -R0 * 1.42 * (cos(a) - cos(rad(SPREAD)))
    lean = 1 - .28 * abs(t)
    return x * (1 - .012 * back), y + back * lean


def thick(t, w):
    return w * max(.0, 1 - abs(t) ** 2.3) ** .8


def crescent():
    q = np.random.default_rng(21)
    nu = 30
    ts = [-.99 + 1.98 * i / nu for i in range(nu + 1)]
    def layer(begin, wide_, lift, mat, rough, rim=.16, ripple=.16, t0=0, t1=nu, both=True):
        rows = [[], [], [], []]
        ph = q.uniform(0, 6)
        jag = np.convolve(q.normal(0, rough, nu + 3), (.25, .6, .25), 'valid')
        for i in range(t0, t1 + 1):
            t = ts[i]
            ends = max(0., sin(pi * (i - t0) / (t1 - t0))) ** .7 if (t0 or t1 < nu) else 1
            s0, w = thick(t, begin), max(.02, thick(t, wide_) * ends * (1 + jag[i]))
            for at_, f in enumerate((0, .5, 1, None)):
                back = s0 + (w * f if f is not None else w + rim * (.5 + .9 * q.random()) * (.15 + ends) * min(1, thick(t, 2)))
                z = lift + ripple * sin(i * .9 + ph + back * 1.7) * min(1, thick(t, 1.4)) + (.16 if f in (1, None) else 0) * min(1, thick(t, 1))
                rows[at_].append((*arc(t, back), z))
        for a, b, m in ((0, 1, mat), (1, 2, mat), (2, 3, RIM)):
            grid([rows[a], rows[b]], m, 60)
            if both:
                grid([rows[a][::-1], rows[b][::-1]], m, 60)
    mats = (VIOLET, DEEP, VIOLET, DEEP, VIOLET)
    for j, (begin, wide_, lift) in enumerate(((.85, 1.15, .22), (1.4, 1.2, .08), (2.0, 1.15, -.02), (2.55, 1.2, -.12), (3.1, 1.1, -.22))):
        layer(begin, wide_, lift, mats[j], .20)
    for t0, t1, begin, wide_, lift, m in ((4, 20, 3.9, 1.3, -.16, DEEP), (11, 26, 4.0, 1.2, -.30, DARK), (15, 26, 3.9, 1.9, -.08, VIOLET), (5, 17, 2.3, 1.1, .26, DARK), (14, 27, 1.5, 1.4, .32, VIOLET)):
        layer(begin, wide_, lift, m, .22, t0=t0, t1=t1)
    layer(.05, 1.45, .36, RIM, .26, ripple=.05)                                           # the pale paper that leads


def edge():
    """The light at the front of it: one thin line, thick in the middle."""
    n = 30
    rows = []
    for i in range(n + 1):
        t = -1 + 2 * i / n
        w, h = .10 + .26 * max(0, 1 - t * t), .05 + .13 * max(0, 1 - t * t)
        (x, y), (x1, y1) = arc(t, -.16 * (1 - t * t)), arc(t, -.16 * (1 - t * t) + w)
        rows.append([(x, y, .34), (x1, y1, .34 + h), (x1, y1, .34 - h)])
    P = [[r[k] for r in rows] for k in (0, 1, 2, 0)]
    grid(P, EDGE, 70)


def letter():
    """An envelope that was opened along its upper edge. There is nothing in it. It stands, its back looks to -y."""
    w, h = 1.6, 1.08
    front(rounded(-w, w, -h, h * .98, .10, 2), .0, .07, PAPER, b=.02, seg=1)              # its back wall
    q = np.random.default_rng(6)
    def rag_(x0, z0, x1, z1, n):
        return [(x0 + (x1 - x0) * i / n + (q.uniform(-.05, .05) if 0 < i < n else 0), z0 + (z1 - z0) * i / n + (q.uniform(-.06, .06) if 0 < i < n else 0)) for i in range(n + 1)]
    flap = [(-w, h * .95)] + rag_(-w, h, -.35, 2.02, 6) + rag_(-.2, 2.10, .25, 2.0, 3) + rag_(.4, 1.95, w, h, 6) + [(w, h * .95)]
    for y, m, back in ((-.01, LINED, False), (.05, PAPER, True)):                         # the flap, lined with violet paper
        c = (0, y - .03, 1.3)
        pts = [(x, y + .10 * max(0, z - h), z) for x, z in flap]
        for u, v in zip(pts, pts[1:] + pts[:1]):
            face([u, v, c] if back else [v, u, c], m)
    face([(-w, -.012, h), (-w * .98, -.012, -.1), (0, -.012, -.5), (w * .98, -.012, -.1), (w, -.012, h)], LINED)
    for s in (-1, 1):                                                                  # two sides and the lower part, folded over each other
        side_ = [(s * w, h * .92), (s * .10, -.24), (s * .02, -.34), (s * w, -h + .05)]
        front(side_ if s < 0 else side_[::-1], -.10, -.04, PAPER, b=.015, seg=1)
    front([(-w + .03, -h), (w - .03, -h), (.16, -.10), (0, -.02), (-.16, -.10)], -.16, -.10, PAPER, b=.02, seg=1)


MODELS = {"GearOpenerBlade": blade, "GearOpenerSheath": sheath, "GearOpenerCrescent": crescent, "GearOpenerEdge": edge, "GearOpenerLetter": letter}

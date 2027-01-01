"""The swap shift: two punch cards on a brass ring for the hand, a piece of the rope of torn paper that flies from one place to the other,
and what stays standing where somebody was: the torn outline of a person, and a torn hole for everything that is none. Only the cards are
modelled five times too large. Front -Y, Z up."""
import numpy as np
from gearkit import *  # noqa: F403

VIOLET, DARK, RIM = "gswap:torn", "gswapD:torn", "gswapL:torn"
PALE = "gswapC:stock"


def card(m, holes, turn, y):
    """Hangs from the ring at the origin."""
    with at((0, y, 0), (0, turn, 0)):
        x0, x1, z0, z1, c = -1.05, 1.95, -4.45, .55, .55
        front([(x0 + .12, z0), (x1 - .12, z0), (x1, z0 + .12), (x1, z1 - c), (x1 - c, z1), (x0 + .3, z1), (x0, z1 - .3), (x0, z0 + .12)], -.09, .09, m, b=.035, seg=1)
        for r, row in enumerate(holes):
            for i, on in enumerate(row):
                if on == "1":
                    box((x0 + .42 + i * .262, 0, -.72 - r * .62), (.12, .205, .33), HOLE, 0)
        torus((0, 0, 0), .27, .07, STL, (90, 0, 0), n=14, k=5)


def cards():
    card(CARD, ("1111111101", "1011101101", "1111011101", "1101111011", "1110111100", "1111011000"), 7, -.16)
    card(PALE, ("0011110111", "0111011101", "1110111011", "0111101110", "1101110111", "0111011010"), -14, .16)
    torus((-.10, 0, .50), .66, .10, BRASS, (0, 90, 28), n=24, k=7)


def strip(path, side, wide, m, q, rough=.16, angle=70, back=True):
    """Torn paper along a path: the colour in the middle, and a pale fibre at both edges, which are ragged."""
    path, side = [np.array(p) for p in path], [np.array(p) for p in side]
    rows = []
    n = len(path) - 1
    for i, (p, s) in enumerate(zip(path, side)):
        w = wide(i / n) / 2
        a, b = w * max(.5, 1 + q.normal(0, rough)), w * max(.5, 1 + q.normal(0, rough))
        rim = min(.13, w * .45)
        rows.append([p - s * (a + rim * .2), p - s * max(a * .3, a - rim * q.uniform(.6, 1.4)), p + s * max(b * .3, b - rim * q.uniform(.6, 1.4)), p + s * (b + rim * .2)])
    for j, mat in enumerate((RIM, m, RIM)):
        P = [[tuple(r[j]), tuple(r[j + 1])] for r in rows]
        grid(P, mat, angle)
        if back:
            grid([[a, b][::-1] for a, b in P], mat, angle)


def twist():
    """Six studs of it, from the origin to -y: seven torn strips round each other, thick in the middle and loose at both ends."""
    q = np.random.default_rng(16)
    for i in range(8):
        ph, m = 2 * pi * i / 8, (VIOLET, DARK, VIOLET, VIOLET, DARK, VIOLET, DARK, VIOLET)[i]
        r0, tw = .62 + .12 * (i % 3), 1.9 + .3 * (i % 2)
        t0, t1 = -.04 * (i % 3), 1 + .04 * ((i * 2) % 3)
        path, side = [], []
        for t in np.linspace(t0, t1, 11):
            a = ph + tw * t
            r = r0 * (.68 + .36 * max(0, sin(pi * min(1, max(0, t)))) ** .6)
            path.append((r * cos(a), -6 * t, r * sin(a)))
            side.append((-sin(a), 0, cos(a)))
        strip(path, side, lambda t: .30 + .78 * max(0, sin(pi * min(1, max(0, t)))) ** .5, m, q)
    for i in range(6):                                                               # torn tongues that stand off
        a, t = 2 * pi * i * .382 + .5, .15 + .7 * ((i * 3) % 6) / 6
        root = np.array((.66 * cos(a), -6 * t, .66 * sin(a)))
        out, along = np.array((cos(a), 0, sin(a))), np.array((0, -1., 0))
        path = [root + along * 1.5 * u + out * (.06 + .55 * u * u) for u in np.linspace(0, 1, 5)]
        strip(path, [(-sin(a), 0, cos(a))] * 5, lambda u: .46 * (1 - u) + .02, (RIM, VIOLET, DARK)[i % 3], q, .1)


def ring(outer, q, wide=.3, m=DARK):
    """A torn rim of paper along a closed outline (x, z), which looks to -y and stands free: pale fibre outside, colour inside."""
    pts = np.array(outer, float)
    n = len(pts)
    nxt, pre = np.roll(pts, -1, 0), np.roll(pts, 1, 0)
    d = nxt - pre
    nor = np.stack([d[:, 1], -d[:, 0]], 1)
    nor /= np.maximum(np.linalg.norm(nor, axis=1, keepdims=True), 1e-6)
    a = pts + nor * (.03 + .09 * q.random((n, 1)))
    b = pts - nor * wide * (.55 + .5 * q.random((n, 1)))
    c = pts - nor * ((wide * (.7 + .5 * q.random((n, 1))) + .10))
    y = .05 * np.sin(np.arange(n) * 1.7)
    for s in (1, -1):
        for inner, outer_, mat in ((b, a, RIM), (c, b, m)):
            P = [[(outer_[k % n][0], y[k % n] + .012 * s, outer_[k % n][1]), (inner[k % n][0], y[k % n] + .012 * s, inner[k % n][1])] for k in range(n + 1)]
            grid(P if s < 0 else [r[::-1] for r in P], mat, 80)


def fine(pts, step):
    out = []
    for p, q in zip(pts, pts[1:] + pts[:1]):
        k = max(1, int(round(math.dist(p, q) / step)))
        out += [(p[0] + (q[0] - p[0]) * i / k, p[1] + (q[1] - p[1]) * i / k) for i in range(k)]
    return out


def figure():
    """5 studs high, its feet on the floor."""
    half = [(.12, 2.0), (.16, 0), (1.06, 0), (1.06, 2.0), (1.08, 2.15), (1.15, 2.05), (1.98, 2.0), (2.0, 3.9), (1.0, 4.0), (.62, 4.02), (.66, 4.15), (.72, 5.15), (.5, 5.3)]
    pts = half + [(-x, z) for x, z in half[::-1]]
    ring(fine(pts, .36), np.random.default_rng(5), .26)


def rag():
    """A torn hole, 4 wide and 4 high, its lower edge on the floor."""
    q = np.random.default_rng(8)
    pts = []
    for i in range(40):
        a = 2 * pi * i / 40
        r = 1.8 * (1 + .10 * sin(a * 5 + 1) + .035 * q.normal()) / max(abs(cos(a)), abs(sin(a))) ** .55
        pts.append((r * cos(a), max(0., 2 + r * sin(a))))
    ring(pts, q, .28)


MODELS = {"GearSwapCards": cards, "GearSwapTwist": twist, "GearSwapFigure": figure, "GearSwapRag": rag}

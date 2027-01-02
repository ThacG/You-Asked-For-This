"""The jellyfish of the sky, after Concept_Huge_Jellyfish_Sheet.png: a lamp shade of twelve lobes that sleeps and smiles, petticoats and a bulb below, a braid with tassels,
six woven ribbons with little lights and a handle each, and a chain to put it out.

In studs of the game, and half of that in the model. It is mostly seen from below. Joints are in joints_huge.py and in src/run/shared/HugeBodies.luau. All thirty pieces of
ribbon are one model, and so are the handles and the pieces of the chain. Light, shine, weave and yarn are painted by scripts/materials/hides.py.
Usage: BOSSDESK=assets/.local/Creatures bash scripts/blender/boss_desk/make.sh build ../creatures/huge_jelly.py [names]
Then bake the pieces with scripts/materials/bake.py, and whole.py Jellyfish.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../materials"))
from wave7a import *  # noqa: F403
import hides
import joints_huge as H

hides.add()
S.kit.FAMILIES += hides.NAMES

K = .5
FREE = {"ground": None, "reach": .5}
BRASS, LINE = "brassL:metal", "sleep:eye"
TOP = 61.6


def g(x, y, z):
    return Vector((x * K, -z * K, y * K))


def round_(a, r, y):
    """At this angle from the front, so far from the middle, so high."""
    return g(r * sin(a), y, r * cos(a))


def shell(rows, m, angle=60, n=96, out=True):
    """Rings of points, from functions of the angle."""
    bm = bmesh.new()
    V = [[bm.verts.new(round_(2 * pi * j / n, *row(2 * pi * j / n))) for j in range(n)] for row in rows]
    for a, b in zip(V, V[1:]):
        for j in range(n):
            f = (a[j], b[j], b[(j + 1) % n], a[(j + 1) % n])
            bm.faces.new(f if out else f[::-1])
    return bm, V, m, angle


def dome(t):
    """A ring of the shade, 0 at the top and 1 at its edge."""
    u = t * pi / 2

    def at_(a):
        edge, low = hides.edge(a)
        s = 1 - hides.lobe(a)
        full = 1 - .075 * s                                                          # what the edge already has
        r = sin(u) ** .93 * edge / full * (1 - .1 * s * min(1, t * 2.2))
        return r, low + (TOP - low) * cos(u) ** .86 - .9 * s * sin(2 * u)
    return at_


def front(x, y):
    """The place on the front of the shade that is seen at x and y, in studs."""
    best = None
    for i in range(90):
        for j in range(61):
            a = rad(-45 + j * 1.5)
            r, h = dome(.1 + i * .01)(a)
            d = (r * sin(a) - x) ** 2 + (h - y) ** 2
            if best is None or d < best[0]:
                best = (d, r * cos(a))
    return best[1]


def bell():
    n = 96
    rows = [dome(t) for t in (.07, .17, .28, .4, .52, .64, .75, .85, .93, .98)] + [lambda a: hides.edge(a)]
    bm, V, m, angle = shell(rows, "lampP:shade", 80, n)
    tip = bm.verts.new(g(0, TOP + .05, 0))
    for j in range(n):
        bm.faces.new((tip, V[0][j], V[0][(j + 1) % n]))
    emit(bm, m, angle)
    # Below: its rolled edge, and three petticoats that hang one under the other.
    ripple = lambda a, k: .4 * abs(sin(k * a))
    under = [lambda a: hides.edge(a), lambda a: (hides.edge(a)[0] - .55, hides.edge(a)[1] + .1), lambda a: (12.6, 51.4), lambda a: (12.7 + 2 * ripple(a, 6), 49.5 + ripple(a, 6)), lambda a: (12.1 + 2 * ripple(a, 6), 50.0 + ripple(a, 6)), lambda a: (8.6, 52.0),
             lambda a: (8.8 + 1.5 * ripple(a, 6), 50.3 + ripple(a, 6)), lambda a: (8.2 + 1.5 * ripple(a, 6), 50.8 + ripple(a, 6)), lambda a: (4.0, 52.2), lambda a: (.2, 52.2)]
    bm, _, m, angle = shell(under, "lampO:frill", 50, 72)
    emit(bm, m, angle)
    # The socket, with six bolts, and twelve ribs of brass.
    with at(g(0, 0, 0)):
        lathe([(1.9 * K, 51.0 * K), (2.5 * K, 50.0 * K), (3.5 * K, 49.75 * K), (4.5 * K, 49.95 * K), (4.85 * K, 50.45 * K), (4.85 * K, 51.3 * K), (4.2 * K, 52.3 * K)], BRASS, n=24, angle=50)
    for k in range(6):
        ico(round_(rad(30 + 60 * k), 4.1, 49.85), (.34 * K, .34 * K, .24 * K), BRASS, 1)
    for k in range(12):
        a = rad(30 * k)
        cord([tuple(round_(a, 4.6, 50.6)), tuple(round_(a, 9, 49.95)), tuple(round_(a, 14.4, 48.9))], [.2 * K, .2 * K, .24 * K], BRASS, 6, 1)
        if k % 2 == 1:                                                                # a buckle where a ribbon goes through
            p, side = Vector((13.4 * sin(a), 48.95, 13.4 * cos(a))), Vector((cos(a), 0, -sin(a)))
            loop = [p + side * 1.3 * s + Vector((0, h, 0)) for s, h in ((-1, -.3), (-1, .35), (1, .35), (1, -.3))]
            sweep([g(*q) for q in loop], .18 * K, BRASS, 5, closed=True)
    # Asleep, and smiling.
    for pts in ([(s * (5.5 + 2.15 * t), 55.4 - 1.2 * (1 - t * t) + .15 * t) for t in (-1, -.55, 0, .55, 1)] for s in SIDES):
        cord([tuple(g(x, y, front(x, y) + .12)) for x, y in pts], [.18 * K, .36 * K, .4 * K, .36 * K, .18 * K], LINE, 7, 2)
    cord([tuple(g(x, 54.2 - 1.05 * (1 - (x / 1.9) ** 2), front(x, 54.2 - 1.05 * (1 - (x / 1.9) ** 2)) + .12)) for x in (-1.9, -1.1, 0, 1.1, 1.9)], [.18 * K, .36 * K, .4 * K, .36 * K, .18 * K], LINE, 7, 2)
    return FREE


def rim():
    n, k = 168, 7
    bm = bmesh.new()
    V = []
    for j in range(n):
        a = 2 * pi * j / n
        r, y = hides.edge(a)
        thick = hides.ROPE * (1.06 if j % 2 == 0 else .9)
        V.append([bm.verts.new(round_(a, r + thick * cos(2 * pi * i / k), y + thick * sin(2 * pi * i / k))) for i in range(k)])
    for a, b in zip(V, V[1:] + V[:1]):
        for i in range(k):
            bm.faces.new((a[i], b[i], b[(i + 1) % k], a[(i + 1) % k]))
    emit(bm, "braid:plait", 80)
    for j in range(24):
        a = rad(15 * j)
        r, y = hides.edge(a)
        with at(round_(a, r, y - hides.ROPE * .5), (0, 0, 0)):
            lathe([(0, -3.35 * K), (.95 * K, -3.3 * K), (1.08 * K, -2.9 * K), (.86 * K, -1.9 * K), (.5 * K, -1.25 * K), (.6 * K, -1.1 * K), (.5 * K, -.95 * K), (.66 * K, -.55 * K), (.45 * K, -.1 * K), (0, .1 * K)], "braid:yarn", n=8, angle=80)
    return FREE


def bulb(m):
    def make():
        with at(g(0, 47.7, 0)):
            ball((0, 0, 0), 3.5 * K, m, n=20)
        return FREE
    return make


RIBBON, WIDE, THIN = H.RIBBON, 1.06, .11


def ribbon():
    bm = bmesh.new()
    V = [[bm.verts.new(g(x * WIDE, y * THIN, z)) for x, y in ((-wide, thin), (wide, thin), (wide, -thin), (-wide, -thin))] for z, wide, thin in ((-.45, .6, .4), (-.1, .97, .5), (.15, 1, 1), (RIBBON - .15, 1, 1), (RIBBON + .1, .97, .5), (RIBBON + .45, .6, .4))]      # thin round ends, which lie in the next piece
    for a, b in zip(V, V[1:]):
        for j in range(4):
            bm.faces.new((a[j], b[j], b[(j + 1) % 4], a[(j + 1) % 4]))
    emit(bm, "lilac2:ribbon", 40)
    ball(g(0, 0, RIBBON / 2), .6 * K, "g_warm", n=8)
    return FREE


def hook():
    with at((0, 0, 0), (0, 0, 0), 1.2):
        handle()
    return FREE


def handle():
    corner = [(-.55, 2.2), (-1.62, .32), (-1.5, .03), (-1.1, 0), (1.1, 0), (1.5, .03), (1.62, .32), (.55, 2.2)]
    sweep([g(x, y, 0) for x, y in corner], .2 * K, BRASS, 7, closed=True)
    with at(g(0, 0, 0), (0, 90, 0)):
        lathe([(.2 * K, -1.2 * K), (.36 * K, -1.16 * K), (.34 * K, -.42 * K), (.37 * K, -.38 * K), (.34 * K, -.34 * K), (.34 * K, .34 * K), (.37 * K, .38 * K), (.34 * K, .42 * K), (.36 * K, 1.16 * K), (.2 * K, 1.2 * K)], "grip:leather", n=9, angle=50)
    with at(g(0, 2.35, 0)):
        slab((0, 0, 0), (1.5 * K, .5 * K, 1.0 * K), BRASS, .1 * K)
    with at(g(0, 2.98, 0)):
        slab((0, 0, 0), (2.5 * K, .56 * K, .5 * K), BRASS, .1 * K)


BEAD = .8


def chain():
    for k in range(11):
        ico(g(0, 0, BEAD * (k + .5)), .37 * K, BRASS, 0)
    return FREE


def drop():
    ball((0, 0, 0), .95 * K, BRASS, n=12)
    return FREE


if __name__ == "__main__":
    run({"Jellyfish_Bell": bell, "Jellyfish_Rim": rim, "Jellyfish_Lamp": bulb("g_warm"), "Jellyfish_LampOff": bulb("greyglass:bulb"), "Jellyfish_Thread1A": ribbon, "Jellyfish_Hook1": hook, "Jellyfish_Cord1": chain, "Jellyfish_Cord6": drop})

"""The stone colossus of Concept_Huge_Colossus_Sheet.png: a hill with a camp on top that turns out to have legs, a beard and a very mild face.

Everything here is written in studs of the game and comes out at a quarter of that: to the side, height above the ground it sits on, to the front. It stands, with its
soles on 0 and the grass of the camp on 24. Joints are in joints_huge.py and in src/run/shared/HugeBodies.luau. Usage: BOSSDESK=assets/.local/Creatures bash
scripts/blender/boss_desk/make.sh build ../creatures/huge_colossus.py [names], then whole.py Colossus, and bake the pieces with scripts/materials/bake.py.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from wave7a import *  # noqa: F403

STONE, STONE2, MOSS = "greyrock:slate", "mossrock:slate", "mossy:moss"
GREENS = ["mossy:moss", "frond:moss", "army:moss"]
ROOT, WOOD, ROPE = "trunk:bark", "woodM:timber", "crust:canvas"
K = .25
TOP = 24                                                                         # the grass: the guests stand on it
FREE = {"ground": None, "reach": .35}


def g(x, y, z):
    return Vector((x * K, -z * K, y * K + 5.25))


def E(c, r):
    """An ellipsoid: to the side, height, to the front."""
    return B(tuple(g(*c)), (r[0] * K, r[2] * K, r[1] * K))


def pipe_(pts, radii, k=.1):
    return S.path([tuple(g(*p)) for p in pts], [r * K for r in radii], k)


def up(a, above=True):
    """Everything over this height, or under it."""
    return plane(tuple(g(0, a, 0)), (0, 0, -1 if above else 1))


def studs(p):
    return p[:, 0] / K, (p[:, 2] - 5.25) / K, -p[:, 1] / K


mass = partial(mass, lo=(-6.5, -7, -.1), hi=(6.5, 5, 15))


def stroke(pts, radii, m, k=6, n=1):
    cord([tuple(g(*p)) for p in pts], [r * K for r in radii] if isinstance(radii, (list, tuple)) else radii * K, m, k, n)


def block_(c, size, m, turn=0, b=0, tip=(0, 0)):
    """A box: how wide, how high, how deep. turn: around the upright axis, tip: forward and to the side."""
    box(tuple(g(*c)), (size[0] * K, size[2] * K, size[1] * K), m, b, (tip[0], tip[1], turn), 1)


# ---------------------------------------------------------------- what hangs and grows on it

def strands(form, c, rows, size=1.0, seed=0, far=6, lie=70, bend=.25, inside=.07):
    """Moss that hangs down a stone in bunches, one lock over the other. rows: (turn, height where it begins, half as wide, how long), as degrees seen from c."""
    r, spots_ = random.Random(seed), [[], [], []]
    for a, h, wide, long in rows:
        n = max(2, round(long / (8 * size)) + 1)
        for i in range(n):
            t = i / (n - 1)
            w = wide * (1 - t ** 1.4)
            k = 1 + round(w / (7 * size))
            for j in range(k):
                x = 0 if k == 1 else w * (2 * j / (k - 1) - 1)
                p, way = look_in(a + x + r.uniform(-2, 2), h - long * t + r.uniform(-2, 2), far, c)
                spots_[r.randrange(3)].append((p, way, size * r.uniform(.85, 1.2) * (1 - .25 * t)))
    for m, q in zip(GREENS, spots_):
        coat(form, q, .8, .27, m, lie, bend, inside, n=4, steps=1, flat=.4)


def sprig(p, out, size=1.0, m="leafB:leaf"):
    """Two or three leaves on a root."""
    o = Vector(out).normalized()
    side = o.cross(Vector((0, 0, 1))).normalized()
    for k, (a, b) in enumerate(((1, .5), (-1, .35), (.15, 1.1))):
        d = (o * .6 + side * a + Vector((0, 0, b * .7))).normalized() * size * K * 1.7
        w = d.cross(o).normalized() * size * K * .5
        bm = bmesh.new()
        v = [bm.verts.new(q) for q in (Vector(p), Vector(p) + d * .5 + w + o * .05, Vector(p) + d, Vector(p) + d * .5 - w + o * .05)]
        bm.faces.new(v)
        bm.faces.new([bm.verts.new(q.co - o * .012) for q in v[::-1]])
        emit(bm, m, 40)


def ring_root(form, c, heights, r=.62, turns=1, start=0, far=5, k=6, sink=.35):
    """A root that lies around a stone. heights: how high it is at equal steps around it."""
    pts, n = [], 15 * turns
    for i in range(n + 1):
        t = i / n
        a = rad(start + 360 * turns * t)
        h = float(np.interp(t, np.linspace(0, 1, len(heights)), heights))
        d = Vector((sin(a), -cos(a), 0))
        o = Vector((g(*c).x, g(*c).y, g(0, h, 0).z))
        hit = S.touch(form, tuple(o + d * far), tuple(-d), far)
        pts.append((Vector(hit) if hit else o) + d * (r * K * (1 - sink) + .02 * sin(i * 2.3)))
    cord(pts, [r * K * (1 + .22 * sin(i * 1.7)) for i in range(len(pts))], ROOT, k)
    return pts


def along_root(form, pts, r, k=6, leaves=()):
    """A root over a form through points near it."""
    out = []
    for x, y, z in curve([g(*p) for p in pts], 3):
        p = Vector((x, y, z))
        d = normal(form, p)
        hit = S.touch(form, tuple(p + d * 1.2), tuple(-d), 2.4)
        out.append((Vector(hit) if hit else p) + d * r * K * .55)
    n = len(out)
    cord(out, [r * K * (1 - .45 * i / n + .15 * sin(i * 2.1)) for i in range(n)], ROOT, k)
    for i in leaves:
        sprig(out[i], normal(form, out[i]), 1.0)
    return out


# ---------------------------------------------------------------- the hill itself

WIDE = np.interp(np.linspace(-5, 25, 121), [-4.6, -3.8, -1.5, 2, 6, 11, 15, 20, 23, 25], [0, 5.2, 9.0, 11.9, 13.2, 13.6, 13.5, 13.0, 12.5, 12.2])
WIDE = np.convolve(np.pad(WIDE, 6, "edge"), np.ones(13) / 13, "valid")


def egg(p):
    x, y, z = studs(p)
    return (np.sqrt((x / 14.3) ** 2 + ((z + .3) / 11.7) ** 2) - np.interp(y, np.linspace(-5, 25, 121), WIDE) / 13) * 11.5 * K


HILL = inter(S.rough(egg, .05, 1.3, 2), S.boulder(tuple(g(0, 11, -.3)), (29.5 * K, 25 * K, 32 * K), 22, .25, .25), k=.2)
SHOULDER = (14, 18.5, .5)


def moss_edge(a, seed=0):
    """How far the moss comes down, seen from above at the turn a."""
    return 21.9 - .8 * np.sin(a * 5 + 1) - .7 * np.sin(a * 11 + 2) - .5 * np.sin(a * 23)


def hill_moss(p):
    x, y, z = studs(p)
    a = np.arctan2(x, z)
    cap_ = np.minimum(HILL(p), np.minimum(E(SHOULDER, (5.5, 5.5, 5.5))(p), E((-14, 18.5, .5), (5.5, 5.5, 5.5))(p))) - .5 * K
    out = np.abs(x) > 12.2                                                         # over the shoulders it lies like a cape
    return np.maximum(np.maximum(cap_, (np.where(out, moss_edge(a) - 1.1, moss_edge(a)) - y) * K * .7), (y - TOP) * K)


def camp(form):
    block = lambda *a, **k: block_(*a, **k)
    for z, y in ((-2.1, 25.75), (-1.35, 25.75), (-.6, 25.75)):                     # the bench: nothing in front of it, its back to the face
        block((0, y, z), (13.2, .28, .62), WOOD)
    for y in (26.75, 27.7):
        block((0, y, -.02 + (y - 26.7) * .22), (13.2, .7, .25), WOOD, tip=(-12, 0))
    for x in (-5.6, 0, 5.6):
        block((x, 24.8, -1.9), (.5, 1.7, .4), "gunmetal:metal"), block((x, 25.9, -.1), (.5, 3.9, .4), "gunmetal:metal", tip=(-10, 0))
        block((x, 25.5, -1.2), (.5, .26, 2.0), "gunmetal:metal")
    # the tent, open towards the front, and somebody has left the light on
    w, d, h, c = 3.1, 3.3, 5.1, (4.7, 5.0)
    P3 = lambda x, y, z: g(c[0] + x, TOP - .15 + y, c[1] + z)
    for s in SIDES:
        rows = [[P3(s * (w + .5) * (1 - t) - (s * .1 * sin(pi * t)), h * t - .35 * sin(pi * t), z * d) for z in (-1, 0, 1.15)] for t in (0, .5, 1)]
        sheet(rows if s < 0 else rows[::-1], .05, "straw:canvas")
        sheet([[P3(s * w * .98, .1, d * .98), P3(s * w * .55, .1, d * 1.06)], [P3(s * .15, h * .93, d * .95), P3(s * .1, h * .8, d * 1.05)]][::s], .04, "crust:canvas")      # flaps tied back
        stroke([(c[0] + s * 1.0, TOP + h * .78, c[1] + d * 1.02), (c[0] + s * .0, TOP + h + .35, c[1] + d * 1.1)], .13, WOOD, 4)
    sheet([[P3(-w, 0, -d * .95), P3(w, 0, -d * .95)], [P3(-.02, h, -d * .95), P3(.02, h, -d * .95)]], .04, "crust:canvas")
    block((c[0], TOP + .1, c[1] + .3), (2 * w - .3, .3, 5.6), "hullred:cloth")
    lamp = g(c[0], TOP + 2.5, c[1] + 2.6)
    ball(tuple(lamp), (.13, .13, .17), "g_warm", n=8)
    cyl(tuple(lamp + Vector((0, 0, .2))), .11, .07, "gunmetal:metal", n=6, b=0), cyl(tuple(lamp - Vector((0, 0, .18))), .12, .06, "gunmetal:metal", n=6, b=0)
    # the signpost
    block((9.3, 27.2, -.3), (.55, 6.8, .55), WOOD, tip=(0, 3))
    for y, s, t in ((29.7, 1, 2), (28.2, -1, -3)):
        with at(tuple(g(9.3, y, .05)), (90, 0, 0)):
            plate([(s * x * K, q * K) for x, q in ((-1.6, -.55), (1.5, -.55), (2.2, 0), (1.5, .55), (-1.6, .55))][::s], .09, "tan:timber", (0, 0, 0), (0, 0, t), 0)
    for x, z, high, wide, seed in ((-8.7, -6.9, 13, 3.8, 1), (8.9, -7.2, 11, 3.4, 2)):
        pine(x, z, high, wide, seed)
    r = random.Random(4)
    for i in range(17):                                                            # flowers and pebbles, where nobody stands
        a = 2 * pi * i / 17 + r.uniform(-.1, .1)
        k = r.uniform(.84, .93)
        x, z = 12 * k * sin(a), 11.2 * k * cos(a) - .3
        if abs(x) < 2.4 and z < 0 or x < .6 and z > 2 or abs(x - 6.5) < 6 and z > 1:
            continue
        p = g(x, TOP, z)
        for j in range(3):
            q = p + Vector((r.uniform(-.25, .25), r.uniform(-.25, .25), 0))
            with at(tuple(q), (r.uniform(-25, 25), r.uniform(-25, 25), 0)):
                lathe([(.0, .1), (.085, .15), (0, .135)], "snow:plaster" if j else "yellow:plaster", n=5, angle=10)
                box((0, 0, .05), (.02, .02, .11), "frond:leaf", 0)
        for j in range(3):
            tuft(tuple(p + Vector((r.uniform(-.2, .2), r.uniform(-.2, .2), -.03))), (r.uniform(-20, 30), 0, r.uniform(0, 360)), r.uniform(.22, .4), .05, GREENS[j], .3, 3, .5, 1)
    for x, z, q in ((-2.2, -10.0, .8), (3.0, -10.1, .6), (10.9, 1.6, .7), (-10.8, -1.2, .9), (.6, 8.9, .6)):
        ico(tuple(g(x, TOP, z)), (q * K, q * K * .9, q * K * .6), STONE2, 1, .2, 1, seed=int(x + 20), angle=40)


def pine(x, z, high, wide, seed):
    """A fir with five skirts that are cut like a saw."""
    r = random.Random(seed)
    with at(tuple(g(x, TOP - .2, z)), (r.uniform(-2, 2), r.uniform(-2, 2), r.uniform(0, 90)), K):
        lathe([(.62, 0), (.45, .8), (.4, 3.6), (0, 3.6)], ROOT, n=7)
        for i in range(5):
            t = i / 5
            y, w, h = 2.6 + (high - 2.6) * t * .86, wide * (1 - t * .78), (high - 2.6) * (.3 + .04 * i)
            spin([(w * .35, y + .25), (w, y - .1), (w * .52, y + h * .42), (.03, min(high, y + h))], ["pine:leaf", "leafD:leaf" if i % 2 else "pine:leaf", "pine:leaf"], 14, lambda a, j, _: (w * (.1 if round(a / (2 * pi) * 14) % 2 else -.16), -.3 * (round(a / (2 * pi) * 14) % 2)) if j == 1 else 0, (0, 0, 0), 1, 40, False)


def body():
    both_ = lambda p: np.minimum(HILL(p), hill_moss(p))
    form = inter(both_, up(TOP, False), k=.02)
    mass(form, STONE, 2750, (lambda p: np.minimum(np.maximum(hill_moss(p), -HILL(p)) - .01, (TOP - .3 - studs(p)[1]) * K), MOSS), fine=104)
    c = tuple(g(0, 12, 0))
    r = random.Random(7)
    strands(HILL, c, [(a, 39, 6.5, (9, 30, 16, 40, 12, 24)[i % 6]) for i, a in enumerate((10, 19, 28, 37, 46, 55, 114, 123, 132, 141, 150, 159, 202, 211, 220, 229, 238, 247, 302, 311))], 1.6, 3, 6, 80, .08, -.01)
    for s in SIDES:                                                                # and down from the cape
        o, cape = tuple(g(14 * s, 18.5, .5)), E((14 * s, 18.5, .5), (5.55, 5.55, 5.55))
        strands(cape, o, [(s * a, 24, 11, r.uniform(20, 52)) for a in (2, 24, 46, 68, 90, 112, 134, 156, 178)], 1.05, 5 + s)
    for s in SIDES:                                                                # roots hold the arms, and run down to the legs
        along_root(HILL, [(s * 9.2, 23, 8.4), (s * 10.6, 17, 7.3), (s * 11.2, 11, 6.3), (s * 9.6, 5, 7.2), (s * 6.2, 0, 7.4), (s * 2.2, -3, 3.8)], 1.1, 6, (6, 11))
        along_root(HILL, [(s * 9.6, 23, -7.4), (s * 11, 16, -6.4), (s * 11.1, 9, -6), (s * 8.4, 3, -6.6), (s * 3.4, -2.4, -4.8)], 1.05, 6, (5, 9))
        along_root(HILL, [(s * 11.4, 13, 5.9), (s * 9.4, 8.6, 8.6), (s * 7.6, 4, 8.6)], .6, 5, (4,))
    camp(form)
    return FREE


# ---------------------------------------------------------------- the head

HX = -5.5
SKULL = inter(S.rough(E((HX, 24.6, 8.4), (7.2, 6.9, 7.3)), .04, .9, 5), plane(tuple(g(0, 0, 14.5)), (0, -1, .04)), S.boulder(tuple(g(HX, 24.4, 8.4)), (14.8 * K, 14.6 * K, 14 * K), 14, .2, .3), k=.16)
BEARD = S.join(E((HX, 18.3, 11.2), (6.0, 4.4, 4.6)), E((HX, 15.0, 11.8), (3.6, 3.3, 3.2)), E((HX - 5.9, 21.4, 8.6), (1.7, 4.2, 3.4)), E((HX + 5.9, 21.4, 8.6), (1.7, 4.2, 3.4)), k=.18)


def head():
    hole = pipe_([(HX, 20.9, 11), (HX, 20.9, 19)], [1.0, 1.0])
    face = S.join(SKULL, E((HX, 21.2, 14.2), (2.0, 1.7, 1.3)), k=.1)

    def hair(p):                                                                  # from the brow over the crown to the back
        x, y, z = studs(p)
        line_ = 30.0 - .1 * np.maximum(0, 12.5 - z) ** 1.55 + .5 * np.sin(x * 2.4) + .35 * np.sin(x * 5 + z * 3)
        return np.maximum(SKULL(p) - .55 * K, (line_ - y) * K * .6)
    beard = S.cut(S.rough(BEARD, .05, .4, 3), E((HX, 21.9, 15.4), (2.1, 2.0, 2.6)), k=.06)
    form = S.cut(lambda p: np.minimum(np.minimum(face(p), hair(p)), beard(p)), hole, k=.03)
    dark = lambda p: hole(p) - .03
    green_ = lambda p: np.minimum(np.maximum(hair(p), -face(p)) - .01, np.maximum(beard(p) - .03, .02 - face(p)))
    mass(form, STONE, 2000, (dark, "soil:crag"), (green_, MOSS), fine=100)
    for s in SIDES:                                                                # round eyes that glow, in a dark socket
        x = HX + s * 2.95
        q = S.touch(SKULL, tuple(g(x, 24.3, 20)), (0, 1, 0), 4)
        with at(tuple(Vector(q) + Vector((0, .04, 0))), UPRIGHT):
            lathe([(0, .02), (.28, .02), (.31, .09), (.4, .09), (.43, -.06)], ["soil:crag", "greyrockD:crag", "greyrockD:crag", STONE2], n=16, angle=35)
            lathe([(.245, .0), (.245, .04), (.17, .07), (0, .085)], "g_mint", n=14, angle=80)
    c = tuple(g(HX, 18.6, 9.5))
    spots_ = []
    r = random.Random(12)
    for h, n, wide_, size in ((-62, 5, 36, 1.05), (-40, 8, 62, 1.1), (-18, 9, 80, 1.05), (2, 8, 92, .95), (20, 6, 100, .8)):
        for i in range(n):
            a = wide_ * (2 * i / (n - 1) - 1) + r.uniform(-4, 4)
            if h > 5 and abs(a) < 27:
                continue
            p, way = look_in(a, h + r.uniform(-4, 4), 4, c)
            spots_.append((p, way, size * r.uniform(.85, 1.15)))
    for i in range(3):
        coat(beard, spots_[i::3], 1.05, .3, GREENS[i], 66, .25, .1, n=5, steps=2)
    for s in SIDES:                                                                # the moustache: two thick bunches
        for j, (x0, y0, x1, y1, w) in enumerate(((.9, 22.6, 4.6, 19.6, 1.05), (.7, 22.0, 3.4, 18.5, .95), (1.6, 22.9, 5.7, 21.0, .85))):
            a, b = g(HX + s * x0, y0, 14.9 - j * .1), g(HX + s * x1, y1, 14.6 - .5 * j)
            m = (a + b) / 2 + Vector((0, -.22, .12))
            cord(curve([a, m, b], 2), [w * K * .55, w * K, w * K * .95, w * K * .6, .02], GREENS[(j + (s > 0)) % 3], 6)
    for i in range(13):                                                            # the fringe
        x = HX - 5.6 + 11.2 * i / 12
        hit = S.touch(lambda p: np.minimum(SKULL(p), hair(p)), tuple(g(x, 28.9 - .09 * abs(x - HX) ** 1.6, 22)), (0, 1, 0), 6)
        if hit:
            with at(tuple(Vector(hit) + Vector((0, .05, .1)))):
                tuft((0, 0, 0), (180 - 14, 0, (x - HX) * 6), r.uniform(.3, .5), .2, GREENS[i % 3], -.15, 4, .4, 1)
    return FREE


def lids():
    """Two heavy slabs, shut. They slide up, and then they are its eyebrows."""
    for s in SIDES:
        q = tuple(g(HX + s * 3.05, 24.0, 14.75))
        with at(q, (-3, s * 15, s * -5)):
            form = S.rough(S.block((0, 0, 0), (4.7 * K, 1.7 * K, 3.2 * K), .1), .016, .3, 3 + s)
            clay(form, (-.9, -.4, -.5), (.9, .4, .5), STONE2, 84, fine=40)
    return FREE


# ---------------------------------------------------------------- arms and hands

def mirror(s, f):
    return f if s > 0 else (lambda p: f(p * np.array([-1, 1, 1], np.float32)))


UPPER = inter(S.rough(E(SHOULDER, (5.1, 5.3, 5.1)), .025, .8, 3), E(SHOULDER, (5.2, 5.4, 5.2)), k=.05)
LOWER = S.rough(E((16.0, 7.6, .9), (5.4, 5.5, 5.4)), .05, .8, 4)


def patch_of_moss(form, c, a, h, size, seed, drops=3):
    """Moss on top of a stone with tongues that hang from it."""
    r = random.Random(seed)
    lay(form, c, blob(a, h, size * 1.1 / max(.5, cos(rad(h))), size * .62, 11, .25, seed), MOSS, .09, .6)
    k = 1 / max(.5, cos(rad(h)))
    strands(form, c, [(a + k * size * x, h + size * y, size * .3, 1) for x, y in ((-.5, .1), (0, .3), (.45, .15))], .9, seed + 50)
    strands(form, c, [(a + size * (i - (drops - 1) / 2) * .8 / max(.5, cos(rad(h))), h + size * .1, size * .38, size * r.uniform(.5, 1.25)) for i in range(drops)], .9, seed)


def arm(s):
    u, l = mirror(s, UPPER), mirror(s, LOWER)
    form = S.join(u, l, k=.08)
    mass(form, STONE, 560, fine=70)
    o = (s * 16.0, 7.4, .9)
    pts = ring_root(form, (s * 15.0, 0, .7), [14.0, 12.6, 11.9, 12.8, 14.2, 13.2, 14.0], .75, 1, 20, k=6)
    along_root(form, [(s * 11.3, 13.2, 2.6), (s * 11.3, 9, 2.8), (s * 12.4, 5, 3.6), (s * 14.4, 2.6, 5)], .6, 5, (4,))
    sprig(pts[2], Vector((0, -1, 0)), 1.1), sprig(pts[9], Vector((0, 1, 0)), 1.0)
    patch_of_moss(l, tuple(g(*o)), s * 50, 38, 34, 3 + s, 4)
    return FREE


def wrist(form, s):
    p = ring_root(form, (s * 16.2, 0, 1.4), [2.9, 2.2, 1.9, 2.5, 3.3, 2.9], .7, 1, 30)
    sprig(p[1], Vector((0, -1, 0)), 1.0)


def bigger(form, s, k=1.16):
    """The sheet has larger hands: grown from the wrist."""
    c = np.array(g(s * 16.2, 2.6, 1.5), np.float32)
    return lambda p: form((p - c) / k + c) * k


def fist(s):
    """The left hand is a fist."""
    X = lambda x, y, z: (s * x, y, z)
    palm = S.join(E(X(16.2, -1.3, 1.5), (3.9, 4.3, 4.3)), E(X(15.4, -4.3, 1.8), (3.2, 3.2, 4.3)), k=.1)
    rows = [pipe_([X(18.6, -3.8, z * 1.02), X(18.0, -6.6 - d, z), X(15.0, -7.0 - d, z), X(13.6, -4.6, z)], [1.3, 1.25, 1.25, 1.15], .05) for z, d in ((5.3, -.3), (2.75, .2), (.2, .2), (-2.3, -.3))]
    thumb = pipe_([X(15.8, .2, 5.4), X(14.0, -2.6, 6.6), X(13.9, -5.4, 6.3)], [1.6, 1.55, 1.4], .05)
    form, palm = bigger(S.join(palm, S.join(*rows, k=.015), thumb, k=.05), s, 1.26), bigger(palm, s, 1.26)
    mass(form, STONE, 820, fine=84)
    wrist(form, s)
    patch_of_moss(palm, tuple(g(*X(16.4, -1.6, 1.7))), s * 55, 36, 30, 8, 3)
    return FREE


def scoop(s):
    """The right hand is open and a little bent: with its arm stretched out, somebody can stand on the palm."""
    X = lambda x, y, z: (s * x, y, z)
    palm = S.join(E(X(16.3, -1.2, .6), (4.6, 4.6, 2.5)), E(X(16.2, 1.4, 1.2), (3.4, 2.4, 3.0)), k=.15)
    palm = S.cut(palm, E(X(16.2, -1.9, 6.4), (4.0, 4.0, 4.0)), k=.12)
    rows = [pipe_([X(16.3 + x, -4.6, .9), X(16.3 + x * 1.12, -7.6 + d, 1.5), X(16.3 + x * 1.12, -9.8 + d, 3.2)], [1.25, 1.25, 1.15], .05) for x, d in ((-3.5, .6), (-1.2, 0), (1.15, .1), (3.45, .8))]
    thumb = pipe_([X(13.3, .4, 2.2), X(11.7, -1.5, 4.8), X(12.0, -3.9, 6.6)], [1.7, 1.6, 1.4], .05)
    form, palm = bigger(S.join(palm, S.join(*rows, k=.015), thumb, k=.06), s), bigger(palm, s)
    mass(form, STONE, 820, fine=84)
    wrist(form, s)
    patch_of_moss(palm, tuple(g(*X(16.3, -1.2, .6))), s * 120, 30, 30, 9, 3)
    return FREE


# ---------------------------------------------------------------- legs

THIGH = S.rough(E((7.9, -3.0, 1.6), (5.9, 6.9, 5.8)), .05, .8, 9)


def leg(s):
    form = mirror(s, THIGH)
    mass(form, STONE, 360, fine=60)
    patch_of_moss(form, tuple(g(s * 7.9, -2.6, 1.6)), s * 18, 14, 34, 14 + s, 4)
    return FREE


def shin(s):
    X = lambda x, y, z: (s * x, y, z)
    main = S.join(E(X(8.3, -14.0, .8), (6.4, 6.6, 6.2)), E(X(8.5, -18.0, 2.4), (6.9, 4.8, 6.8)), k=.3)
    toes_ = S.join(*[E(X(8.6 + x, -18.2, z), (w, 3.6, 2.7)) for x, z, w in ((-5.0, 6.7, 1.95), (-1.75, 8.1, 1.95), (1.7, 8.1, 1.95), (5.0, 6.7, 1.9))], k=.015)
    form = inter(S.join(main, toes_, k=.05), up(-21), k=.05)
    mass(form, STONE, 640, fine=80)
    ring_root(form, (s * 8.3, 0, .8), [-10.9, -11.6, -10.8, -10.2, -11.2, -10.9], .75, 1, 160)
    patch_of_moss(main, tuple(g(*X(8.3, -16.5, .8))), s * 24, 50, 27, 17 + s, 4)
    return FREE


# ---------------------------------------------------------------- the ladder and the chest

def ladder():
    """Hangs from the edge of the grass. Two ropes and ten rungs."""
    path = [(24.35, -10.2), (24.4, -11.9), (23.2, -13.0), (18, -13.5), (12, -13.5), (6, -13.2), (.7, -12.9)]
    full = [Vector(q) for q in curve([Vector((0, y, z)) for y, z in path], 2)]
    for s in SIDES:
        rope([g(s * 1.65, q.y, q.z) for q in full], .32 * K, ROPE, .3, 4)
        with at(tuple(g(s * 1.65, 24.3, -10.0))):
            cyl((0, 0, 0), .07, .35, WOOD, (0, 0, 0), 0, 6), ball((0, 0, .06), (.13, .13, .09), ROPE, n=6)
    ys, zs = [q.y for q in full][::-1], [q.z for q in full][::-1]
    for i in range(10):
        y = 1.5 + 2.25 * i
        z = float(np.interp(y, ys, zs))
        stroke([(-2.35, y, z), (0, y, z), (2.35, y, z)], [.36, .32, .36], "tan:wood", 5)
        for s in SIDES:
            ball(tuple(g(s * 1.65, y, z)), (.13, .14, .13), ROPE, n=5)
    return FREE


def chest():
    """Full of gold, and open. It falls over its left edge, which is its joint."""
    w, h, d, c = 3.9, 1.9, 2.5, Vector((9.65, 24, 4.5))
    block = lambda x, y, z, a, b, e, m, **k: block_((c.x + x, c.y + y, c.z + z), (a, b, e), m, **k)
    for z in (-1, 1):
        block(0, h / 2, z * (d / 2 - .12), w, h, .25, "woodD:planks")
    for x in (-1, 1):
        block(x * (w / 2 - .12), h / 2, 0, .25, h, d - .4, "woodD:planks")
        for z in (-1, 1):
            block(x * (w / 2 - .1), h / 2, z * (d / 2 - .08), .42, h + .1, .4, "brass:metal")
    block(0, h - .1, d / 2 + .02, w + .1, .28, .22, "brass:metal"), block(0, h * .62, d / 2 + .1, .8, .8, .25, "gold:metal"), block(0, .3, 0, w - .4, .2, d - .3, "woodD:planks")
    g_ = random.Random(2)
    form = S.join(E((c.x, c.y + 1.35, c.z), (1.9, .95, 1.1)), E((c.x - .6, c.y + 1.9, c.z), (.9, .5, .7)), k=.04)
    clay(form, tuple(g(c.x - 2.1, 24.4, 6)), tuple(g(c.x + 2.1, 27, 3)), "gold:metal", 50, fine=26)
    for i in range(11):
        with at(tuple(g(c.x + g_.uniform(-1.5, 1.5), c.y + 2.15 + g_.uniform(-.1, .25), c.z + g_.uniform(-.8, .9))), (g_.uniform(-50, 50), g_.uniform(-50, 50), 0)):
            cyl((0, 0, 0), .1, .035, "gold:metal", n=7, b=0)
    n = 6                                                                          # the lid stands open behind it
    with at(tuple(g(c.x, c.y + h, c.z - d / 2)), (62, 0, 0), K):
        arc = [(d / 2 * (1 - cos(pi * i / n)), .1 + d * .42 * sin(pi * i / n)) for i in range(n + 1)]
        for x0, x1, m, o in ((-w / 2, w / 2, "woodD:planks", 0), (-w / 2 - .05, -w / 2 + .4, "brass:metal", .09), (w / 2 - .4, w / 2 + .05, "brass:metal", .09), (-.25, .25, "brass:metal", .09)):
            grid = [[(x, -(y - d / 2) * (1 + o * .8) - d / 2, z * (1 + o) + o * .3) for x in (x0, x1)] for y, z in arc]
            sheet(grid, .16, m)
        for x in (-w / 2 + .1, w / 2 - .1):
            bm = bmesh.new()
            bm.faces.new([bm.verts.new((x, -y, z)) for y, z in arc]), bm.faces.new([bm.verts.new((x + .12 * (1 if x > 0 else -1), -y, z)) for y, z in arc])
            bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
            fs = list(bm.faces)
            for f, want in zip(fs, (-1, 1)):
                if f.normal.x * (1 if x > 0 else -1) * want < 0:
                    f.normal_flip()
            emit(bm, "woodD:planks", 30)
    return FREE


if __name__ == "__main__":
    run(part("Colossus", {"Body": body, "Head": head, "Lids": lids, "Ladder": ladder, "Chest": chest, "HandL": partial(fist, 1), "HandR": partial(scoop, -1)}, {"Arm": arm, "Leg": leg, "Shin": shin}))

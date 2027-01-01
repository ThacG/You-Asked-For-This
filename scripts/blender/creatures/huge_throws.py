"""What the cyclops tears out and throws, after Concept_Huge_Throws_Sheet.png: a boulder, somebody's bathtub and a garden shed.

In studs of the game, one mesh each, standing on z 0. In the game a mesh is held by its own middle. Usage: BOSSDESK=assets/.local/Creatures bash scripts/blender/boss_desk/make.sh
build ../creatures/huge_throws.py [names], then bake the pieces with scripts/materials/bake.py.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from wave7a import *  # noqa: F403

mass = partial(mass, lo=(-7, -7, -7), hi=(7, 7, 7))
FREE = {"ground": None, "reach": .01}                                            # seen from below too, and the bake does the shading
ROCK, MOSS, EARTH, ROOT, PEBBLE = "felt:crag", "frond:moss", "soil:soil", "driftw:bark", ["greyrock:stone", "stone:stone"]


def green(form, spots, seed, k=.2):
    """Moss on a form: everything near these points that is not far above its skin. spots: (point, size)."""
    shape = S.join(*[B(p, r) for p, r in spots], k=.3)
    return lambda p: np.maximum(S.rough(shape, .28, .55, seed)(p), form(p) - k + .1 * np.sin(p[:, 0] * 7) * np.sin(p[:, 1] * 6 + 1) * np.sin(p[:, 2] * 7))


def clod(c, size, tris, seed, top=None):
    """Earth with stones and roots in it, that was torn out. size: half as wide, half as deep, how far down."""
    x, y, z = c
    form = S.rough(B((x, y, z), size), .22, .9, seed)
    form = inter(form, plane((0, 0, z + (top or 0)), (0, 0, 1)), k=.12)
    mass(form, EARTH, tris, fine=60)
    g = random.Random(seed)
    n = 9
    for i in range(n):
        a = 2 * pi * (i + g.uniform(-.25, .25)) / n
        h = -g.uniform(18, 48)
        hit, d = around_at(form, (x, y, z), math.degrees(a), h)
        if not hit:
            continue
        p, out = Vector(hit), Vector((d.x, d.y, -.9)).normalized()
        q = p + out * .55 + Vector((g.uniform(-.2, .2), g.uniform(-.2, .2), -.15))
        e = q + Vector((d.x * .2 + g.uniform(-.3, .3), d.y * .2 + g.uniform(-.3, .3), -.75))
        sweep([p - out * .25, q, e], [.13, .085, .015], ROOT, 4)
        sweep([q, q + Vector((d.x * .5 + g.uniform(-.2, .2), d.y * .5, -.3))], [.06, .012], ROOT, 3)
    for i in range(6):
        hit, d = around_at(form, (x, y, z), 60 * i + g.uniform(-15, 15), -g.uniform(6, 30))
        if hit:
            ico(hit, (g.uniform(.18, .32), g.uniform(.18, .32), g.uniform(.14, .22)), PEBBLE[i % 2], 1, .25, 1, seed=i, angle=30)


def rock():
    with at((0, 0, 4.4)):
        stone()
    return FREE


def stone():
    form = S.boulder((0, 0, .55), (8.6, 8.0, 6.3), faces=26, k=.05, square=.12)
    chips = S.cut(form, B((3.6, -3.6, 2.9), (1.5, 1.3, 1.2)), B((-4.2, -1.8, -.9), (1.0, 1.5, 1.0)), B((1.4, 4.2, .4), (1.6, 1.0, 1.1)), k=.08)
    crack = lambda p: chips(p) + .12 * np.exp(-((p[:, 0] * .5 + p[:, 2] * .9 - .4 + .25 * np.sin(p[:, 0] * 2)) / .07) ** 2) * (p[:, 1] < 0) * (np.abs(p[:, 0]) < 2.4)
    moss = green(chips, [((-1.2, .2, 3.1), 1.9), ((.9, .8, 3.0), 1.7), ((-2.6, -.8, 2.4), 1.2), ((1.9, -1.0, 2.7), 1.0), ((2.5, -1.9, 1.7), .75), ((2.9, -2.2, .9), .45), ((-.6, 2.9, 2.2), .9), ((-3.3, .6, 1.3), .6), ((-3.0, 1.9, .8), .5)], 3, .3)
    mass(lambda p: np.minimum(crack(p), moss(p)), ROCK, 1900, ((lambda p: np.maximum(moss(p), -crack(p)) - .02), MOSS), fine=100)
    clod((0, 0, -1.7), (3.2, 2.9, 2.1), 420, 4)


# ---------------------------------------------------------------- the bathtub

ENAMEL, GOLD_ = "cream:oldhull", "brass:metal"


def tub():
    lean = at()                                                                   # one end is higher
    lean.m = Matrix(((1, 0, 0, 0), (0, 1, 0, 0), (.06, 0, 1, 1.9), (0, 0, 0, 1)))
    with lean:
        with at((0, 0, 0), (0, 0, 0), (3.3, 1.95, 1)):
            lathe([(0, -.75), (.55, -.74), (.74, -.6), (.84, -.2), (.9, .5), (.94, 1.35), (.95, 1.62)], [ENAMEL] * 6, n=22, angle=70)
            lathe([(.95, 1.62), (1.04, 1.64), (1.07, 1.78), (1.03, 1.9), (.95, 1.9), (.91, 1.74), (.89, 1.3)], [ENAMEL] * 6, n=22, angle=70)
        g, balls = random.Random(8), []
        for i in range(34):
            a, k = i * 2.4, math.sqrt((i + .5) / 34)
            x, y = 2.75 * k * cos(a), 1.5 * k * sin(a)
            r = g.uniform(.32, .52) * (1.45 if i in (3, 8, 13) else 1)
            balls.append(B((x, y, 1.62 + .28 * (1 - k) + .25 * r), r))
        foam = S.join(*balls, B((0, 0, 1.45), (2.9, 1.66, .35)), k=.04)
        mass(inter(foam, plane((0, 0, 1.35), (0, 0, -1)), k=.02), "snow:plaster", 560, fine=80)
        duck()
        for sx in SIDES:
            for sy in SIDES:
                paw(sx * 2.25, sy * 1.28, sx, sy)
        taps()
    return FREE


def paw(x, y, sx, sy):
    """A lion's paw with four toes. A round mane where it holds the tub."""
    o = Vector((sx * .5, sy * .85, 0)).normalized()
    p = lambda f, z: (x + o.x * f, y + o.y * f, z)
    s = Vector((-o.y, o.x, 0))
    toes_ = [B(tuple(Vector(p(.52, -1.72)) + s * (.3 * k)), (.17, .17, .17)) for k in (-1, 0, 1)]
    form = S.join(P([p(-.02, .1), p(.26, -.45), p(.12, -1.1), p(.2, -1.62)], [.42, .44, .27, .33], .12), *toes_, k=.06)
    mass(inter(form, plane((0, 0, -1.88), (0, 0, -1)), k=.03), GOLD_, 150, fine=44)
    with toward(p(.34, -.12), tuple(o + Vector((0, 0, .1)))):
        lathe([(.6, -.16), (.62, .02), (.44, .12), (0, .16)], GOLD_, n=8, angle=25)
        ball((0, -.06, .2), (.27, .27, .2), GOLD_, n=6)


def duck():
    with at((1.85, -.35, 2.15), (0, 0, 40)):                                        # it looks over the edge
        body = S.join(B((0, .05, .1), (.62, .8, .48)), S.path([(0, .7, .25), (0, 1.0, .6)], [.3, .08], .1), B((0, -.42, .95), .52), k=.14)
        form = S.join(body, *[B((s * .58, .12, .18), (.16, .48, .28)) for s in SIDES], k=.05)
        mass(form, "yellow:plastic", 340, fine=56, lo=(-2, -2, -2), hi=(2, 2, 3))
        ball((0, -.98, .9), (.26, .26, .09), "orange:plastic", n=8), ball((0, -.9, .8), (.19, .2, .07), "orange:plastic", n=7)
        for s in SIDES:
            ball((s * .25, -.84, 1.1), (.09, .07, .12), "ink:eye", n=6)


def taps():
    x = -2.72
    for s in SIDES:
        lathe([(.24, 1.8), (.24, 1.95), (.15, 2.02), (.15, 2.5), (.2, 2.56), (.12, 2.7), (0, 2.74)], GOLD_, (x, s * .62, 0), n=8)
        for a in (0, 90):
            with at((x, s * .62, 2.66), (0, 0, a + 20)):
                box((0, 0, 0), (.62, .1, .1), GOLD_, 0), ball((.31, 0, 0), .1, GOLD_, n=5), ball((-.31, 0, 0), .1, GOLD_, n=5)
    cord([(x, -.62, 2.2), (x + .1, 0, 2.25), (x, .62, 2.2)], .14, GOLD_, 7)
    cord(soft([(x + .08, 0, 2.2), (x + .08, 0, 5.35), (x + 1.75, 0, 5.35), (x + 1.95, 0, 4.72)], 1.0, 4), .145, GOLD_, 8)
    for z in (2.5, 3.9):
        cyl((x + .08, 0, z), .22, .16, GOLD_, b=.03, n=8)
    with at((x + 1.97, 0, 4.66), (0, 15, 0)):
        lathe([(.0, -.34), (.52, -.34)], "gunmetal:metal", n=12, inside=True)
        lathe([(.52, -.34), (.56, -.26), (.42, -.06), (.17, .06), (.15, .16), (0, .16)], GOLD_, n=12, angle=35)


# ---------------------------------------------------------------- the shed

RED_, OLD, DOOR = ["patch:paintwood", "brick:paintwood"], "driftw:timber", "moss:paintwood"
W, D, LOW, HIGH = 2.65, 2.6, -1.6, 2.9                                             # half as wide, half as deep, floor and eaves


def quad(faces, mats, angle=30):
    bm = bmesh.new()
    for pts, m, out in faces:
        f = bm.faces.new([bm.verts.new(tuple(p)) for p in pts])
        f.material_index = m
        f.normal_update()
        if f.normal.dot(Vector(out)) < 0:
            f.normal_flip()
    emit(bm, mats, angle)


def planks(at_, a, b, z0, z1, n, out, seed):
    """Overlapping boards, each at its own angle, with an end that is torn here and there."""
    g, faces, o = random.Random(seed), [], Vector(out)
    for i in range(n):
        za, zb = z0 + (z1 - z0) * i / n, z0 + (z1 - z0) * (i + 1) / n
        k, l = g.uniform(-.05, .05), g.uniform(-.05, .05)
        p = [Vector(at_(a, za + k)) + o * .14, Vector(at_(b, za + l)) + o * .14, Vector(at_(b, zb + .05)) + o * .02, Vector(at_(a, zb + .05)) + o * .02]
        m = int(g.random() < .35)
        faces += [(p, m, o), ((p[0], p[1], p[1] - o * .14, p[0] - o * .14), m, (0, 0, -1))]
    quad(faces, RED_)


def shed():
    with at((0, 0, 5)):
        whole_shed()
    return FREE


def whole_shed():
    with at():
        clod((0, 0, -2.0), (5.3, 4.9, 2.5), 560, 9, top=.38)
        turf = S.rough(B((0, 0, -1.8), (5.5, 5.1, .42)), .12, .8, 5)
        mass(turf, "frond:moss", 280, fine=46)
        g = random.Random(3)
        for i in range(44):                                                        # grass at the edge
            a = 2 * pi * (i + g.uniform(-.3, .3)) / 44
            k = g.uniform(.82, 1.0)
            c = (5.2 * k * sin(a), -4.8 * k * cos(a), -1.62)
            if abs(c[0] - .1) < 1.6 and c[1] < -3.4:
                continue
            for j in range(2):
                w, l = g.uniform(.09, .15), g.uniform(.55, 1.05)
                with at(c, (g.uniform(-6, 24), 0, math.degrees(a) + g.uniform(-60, 60))):
                    quad([(((-w, 0, 0), (w, 0, 0), (.1, -.3 * l, l)), 0, (0, -1, .2)), (((-w, 0, 0), (w, 0, 0), (.1, -.3 * l, l)), 0, (0, 1, -.2))], ["frond:leaf", "fern:leaf"][j:j + 1])
    with at((0, .35, 0), (2.5, -4, 0)):                                            # it is crooked
        house()


def house():
    gable_ = 1.55
    planks(lambda u, z: (-W, u, z), -D, D, LOW, HIGH, 7, (-1, 0, 0), 1), planks(lambda u, z: (W, u, z), -D, D, LOW, HIGH, 7, (1, 0, 0), 2), planks(lambda u, z: (u, D, z), -W, W, LOW, HIGH, 7, (0, 1, 0), 3)
    for y, o in ((-D, -1), (D, 1)):                                                 # the gables
        rows = 3
        for i in range(rows):
            t0, t1 = i / rows, (i + 1) / rows
            a, b = W * (1 - t0), W * (1 - t1)
            quad([(((-a, y + o * .1, HIGH + gable_ * t0), (a, y + o * .1, HIGH + gable_ * t0), (b, y + o * .02, HIGH + gable_ * t1), (-b, y + o * .02, HIGH + gable_ * t1)), 0, (0, o, 0))], RED_[:1])
    quad([(((-W, D - .05, LOW), (W, D - .05, LOW), (W, D - .05, HIGH + .6), (-W, D - .05, HIGH + .6)), 0, (0, -1, 0)), (((-W + .05, -D, LOW), (-W + .05, D, LOW), (-W + .05, D, HIGH), (-W + .05, -D, HIGH)), 0, (1, 0, 0)),
          (((W - .05, -D, LOW), (W - .05, D, LOW), (W - .05, D, HIGH), (W - .05, -D, HIGH)), 0, (-1, 0, 0)), (((-W, -D, LOW + .06), (W, -D, LOW + .06), (W, D, LOW + .06), (-W, D, LOW + .06)), 0, (0, 0, 1))], ["oldwood:planks"])
    for x in SIDES:                                                                # posts
        for y in SIDES:
            box((x * W, y * D, (LOW + HIGH) / 2), (.46, .46, HIGH - LOW + .1), OLD, .05, (0, 0, 0), 1)
    dx0, dx1 = -1.95, .85                                                          # the door is at the left, a strip of wall at the right of it
    planks(lambda u, z: (u, -D, z), dx1 + .2, W, LOW, HIGH, 7, (0, -1, 0), 5)
    box((dx1 + .1, -D - .02, (LOW + HIGH) / 2), (.36, .44, HIGH - LOW), OLD, .04, (0, 2, 0), 1)
    box((0, -D - .05, HIGH - .05), (2 * W + .3, .46, .4), OLD, .04, (0, -1.5, 0), 1)
    box((-.6, -D - .2, LOW + .05), (3.1, .7, .2), OLD, .04, (0, 0, 0), 1)
    for s in SIDES:                                                                # the boards along the edge of the roof
        for y in (-D - .42, D + .42):
            n = math.degrees(math.atan2(gable_ + .1, W + .35))
            box((s * (W + .35) / 2, y, HIGH + (gable_ + .1) / 2 - .05), (math.hypot(W + .35, gable_ + .1) + .1, .2, .42), OLD, .03, (0, s * n, 0), 1)
        roof(s, gable_)
    for i, y in enumerate((-2.15, 0, 2.15)):                                        # the ridge in three pieces
        with at((0, y, HIGH + gable_ + .38), (0, 0, 0)):
            sheet([[(x, yy, -.42 * abs(x) / .62) for yy in (-1.1, 1.1)] for x in (-.62, 0, .62)], .1, "copper:rust")
            for s in SIDES:
                cyl((s * .38, -.8, -.16), .09, .12, "gunmetal:metal", (0, s * 34, 0), 0, 5)
    window_(), door_(dx0), inside(), ivy()


def roof(s, high):
    n, grid = 20, []
    for t in (-.02, .5, 1.0):
        x, z = (W + .55) * t, HIGH + high + .32 - (high + .36) * t
        grid.append([(s * x, -D - .7 + (2 * D + 1.4) * j / n, z + .1 * (1 if j % 2 else -1)) for j in range(n + 1)])
    sheet(grid if s > 0 else grid[::-1], .07, ["brick:rust", "stoneD:rust"], paint=lambda i, j: int((j * 7 + i * 3) % 11 < 3), angle=50)


def window_():
    with at((W + .12, .25, .6), (0, 0, 90)):
        box((0, .04, 0), (1.5, .08, 1.4), "gunmetal:ceramic", 0)
        for x, z, a, b in ((0, .76, 2.0, .26), (0, -.78, 2.2, .28), (-.84, 0, .26, 1.5), (.84, 0, .26, 1.5), (0, 0, .11, 1.4), (0, 0, 1.5, .11)):
            box((x, -.08, z), (a, .2, b), OLD if max(a, b) > 1.5 or a > .2 and b > .2 else "tan:timber", 0)


def door_(x):
    """It hangs open, and a little lower than it should."""
    w, h = 2.6, 4.1
    with at((x, -D - .18, LOW + .2), (0, 2.5, 200)):                                  # from its hinges
        for i in range(5):
            box((w * (i + .5) / 5, 0, h / 2 + .03 * (i % 2)), (w / 5 - .03, .16, h - .06 * (i % 3)), DOOR, 0)
        for y in (-.13, .13):
            for z in (.5, h - .5):
                box((w / 2, y, z), (w - .15, .1, .36), DOOR, 0)
            box((w / 2, y, h / 2), (3.3, .09, .32), DOOR, 0, (0, -50, 0))
        for z in (.5, h - .5):
            box((.18, .0, z), (.5, .42, .5), "drawers:rust", 0)
        for y in (-.24, .24):
            ball((w - .32, y, h * .46), (.17, .17, .17), GOLD_, n=7)


def inside():
    box((.1, 1.7, 1.3), (5.0, 1.4, .14), "woodM:wood", 0)                             # a shelf with pots on it
    pot = lambda c, r: lathe([(0, 0), (r * .7, 0), (r * .92, r * 1.25), (r * 1.1, r * 1.25), (r * 1.1, r * 1.6), (r * .9, r * 1.6), (0, r * 1.3)], "adobe:plaster", c, n=9, angle=35)
    pot((-.9, 1.4, 1.37), .42), pot((.15, 1.5, 1.37), .34), pot((.15, .2, LOW + .1), .55), pot((.15, .2, LOW + .7), .5)
    with at((-1.15, -1.1, LOW + .12), (-12, 6, 10)):                                 # a spade
        plate([(-.34, .75), (-.34, .2), (0, -.02), (.34, .2), (.34, .75)], .07, "steel:metal", (0, 0, 0), UPRIGHT, 0)
        cord([(0, 0, .7), (0, 0, 2.3)], .07, "tan:wood", 6)
        torus((0, 0, 2.52), .2, .06, "tan:wood", (90, 0, 0), n=8, k=5)


def ivy():
    g = random.Random(6)
    for x, y0, top in ((W + .2, 2.0, 1.5), (-W - .2, 1.7, 1.2)):
        o = Vector((1 if x > 0 else -1, 0, 0))
        at_ = lambda z: Vector((x, y0 + .3 * sin(z * 1.9), z))
        sweep([at_(z) for z in np.linspace(LOW - .1, top, 5)], [.07, .06, .05, .04, .015], ROOT, 3)
        for i in range(13):
            z = LOW + .2 + (top - LOW) * i / 13
            p = at_(z) + Vector((0, g.uniform(-.42, .42), 0)) + o * .05
            d = Vector((o.x * .5, g.uniform(-.7, .7), -1)).normalized()
            side = d.cross(o).normalized() * .21
            quad([((p, p + side + d * .2, p + d * .55, p - side + d * .2), 0, o)], [["moss:leaf", "leafB:leaf"][i % 2]])


if __name__ == "__main__":
    run({"CyclopsRock": rock, "CyclopsThing": tub, "CyclopsShed": shed})

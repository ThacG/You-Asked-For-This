"""The giant centipede of Concept_Huge_Centipede_Sheet.png: a friendly head with lost glasses, sixteen times the same shell, a tail, and eight different shoes that come round
again after four shells.

In studs of the game, and half of that in the model. Its golden ring is BEHIND a shell only, and the round front of the next one turns inside it. Joints are in joints_huge.py
and in src/run/shared/HugeBodies.luau. Scratches, rivets and the patterns of the shoes are painted by scripts/materials/plates.py, which knows a shoe by its place.
Usage: BOSSDESK=assets/.local/Creatures bash scripts/blender/boss_desk/make.sh build ../creatures/huge_centipede.py [names]
Then bake the pieces with scripts/materials/bake.py, and whole.py Centipede.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../materials"))
from wave7a import *  # noqa: F403
import hides
import joints_huge as H
import plates

hides.add()
plates.add()
S.kit.FAMILIES += hides.NAMES + plates.NAMES

SHELL, BELLY, GOLD, MASK, IRON = "shellM:lacquer", "shellD:lacquer", "gilt:plate", "shellM:mask", "iron:metal"
INK, WHITE, LACE = "ink:eye", "snow:eye", "lace:cloth"
K = .5
FREE = {"ground": None, "reach": .5}


BIG = plates.BIG                                                                   # its shoes are drawn in the size of a foot and grow by this much
AROUND = []


def g(x, y, z):
    if AROUND:
        x, y, z = AROUND[0] + (x - AROUND[0]) * BIG, y * BIG, AROUND[1] + (z - AROUND[1]) * BIG
    return Vector((x * K, -z * K, y * K))


def E(c, r):
    return B(tuple(g(*c)), (r[0] * K, r[2] * K, r[1] * K))


def studs(p):
    return p[:, 0] / K, p[:, 2] / K, -p[:, 1] / K


def place(joint):
    return Vector([v / K for v in H.JOINTS["Centipede"][joint]])


def tube(pts, radii, m, k=7, n=1):
    cord([tuple(g(*p)) for p in pts], [r * K for r in radii], m, k, n)


# ---------------------------------------------------------------- the shells

ARC = [(cos(rad(a)), .97 * sin(rad(a))) for a in (-6, 14, 34, 54, 73, 90, 107, 126, 146, 166, 186)]
SECTION = ARC + [(-1.0, -.42), (-.82, -.47), (-.42, -.73), (.42, -.73), (.82, -.47), (1.0, -.42)]      # from its left edge over the top: dome, skirt, belly
SKIRT = {len(ARC) - 1, len(SECTION) - 1}


def hull(c, rows, size, lift=0, ring=None, cap_=True):
    """Rows of (z, how wide) with the section of a shell. The last rows are the golden ring, seen from outside and from behind."""
    n, bm = len(SECTION), bmesh.new()
    V = []
    for z, w, *more in rows:
        belly = more[0] if more else 1
        V.append([bm.verts.new(g(c[0] + x * w * size * (1.03 if j in SKIRT or j - 1 in SKIRT or (j + 1) % n in SKIRT else 1), c[1] + lift + (y * w if j < len(ARC) else y * w * belly) * size, c[2] + z)) for j, (x, y) in enumerate(SECTION)])
    for i, (a, b) in enumerate(zip(V, V[1:])):
        for j in range(n):
            f = bm.faces.new((a[j], a[(j + 1) % n], b[(j + 1) % n], b[j]))
            f.material_index = 1 if (ring is not None and i >= ring) or j in SKIRT else 2 if len(ARC) - 1 < j < n - 1 else 0
    if cap_:
        bm.faces.new(V[0][::-1]).material_index = 0
    bm.normal_update()
    top = [f for f in bm.faces if f.material_index == 0][4]
    if top.normal.z < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    return bm


def segment():
    c = place("Seg1")
    bm = hull(c, [(5.5, .5), (4.5, .78), (2.9, .97), (1.1, 1.075), (-.8, 1.07), (-2.35, .96), (-2.36, 1.0), (-3.95, 1.0), (-3.96, .8)], 5.6, ring=6)
    emit(bm, [SHELL, GOLD, BELLY], 50)
    return FREE


def tail():
    c = place("Tail")
    size, z, lift = 5.55, 5.4, 0
    for k, (long, w0, w1) in enumerate(((8.9, .98, .84), (6.2, .83, .62), (5.2, .66, .42))):
        rows = [(z, (.5 if k else .7) * w0), (z - .12 * long, (.8 if k else .92) * w0), (z - .34 * long, .99 * w0), (z - .6 * long, 1.05 * w0), (z - .86 * long, .93 * w0), (z - long, .74 * w0)] + ([(z - long - .7, .4 * w0), (z - long - .9, .02)] if k == 2 else [])
        emit(hull(c, rows, size, lift), [SHELL, GOLD, BELLY], 50)
        z -= long - 3.1 * w0
        lift += .12
    tube([(c.x, c.y + lift - .1, c.z + z + 1.2), (c.x, c.y + lift + .2, c.z + z - 1.6), (c.x, c.y + lift + 1.9, c.z + z - 4.2), (c.x, c.y + lift + 4.8, c.z + z - 5.4), (c.x, c.y + lift + 7.4, c.z + z - 4.9)], [2.2, 2.0, 1.5, .95, .25], SHELL, 10, 3)
    return FREE


# ---------------------------------------------------------------- the head

def patch(c, r, over, m, n):
    """A round spot that lies on an eye: 2.2 wide, 1.2 times as high and half as deep."""
    bm = bmesh.new()
    rings = []
    for q, sunk in ((1.03, -.16), (1, 0), (.55, 0)):
        row = []
        for k in range(n):
            x, y = c[0] + r[0] * q * cos(2 * pi * k / n), c[1] + r[1] * q * sin(2 * pi * k / n)
            z = 1.1 * math.sqrt(max(.02, 1 - (x / 2.2) ** 2 - (y / 2.64) ** 2)) + over + sunk
            row.append(bm.verts.new((x * K, y * K, z * K)))
        rings.append(row)
    for a, b in zip(rings, rings[1:]):
        for k in range(n):
            bm.faces.new((a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]))
    bm.faces.new(rings[-1])
    emit(bm, [m], 70)


def head():
    c = place("Head")
    h = lambda p: studs(p)[1] - c.y
    ball_ = S.join(E((0, c.y, -.3), (6.6, 6.2, 6.1)), E((0, c.y - .9, 4.9), (3.0, 1.1, 1.5)), E((0, c.y - 3.9, 3.6), (3.4, 1.5, 2.2)), k=.35)
    smile_ = lambda p: np.maximum(E((0, c.y - 1.55, 6.0), (2.55, 2.45, 3.6))(p), (h(p) + 1.75 - .16 * studs(p)[0] ** 2) * K)
    form = S.cut(ball_, smile_, k=.06)
    mass(form, MASK, 2150, (lambda p: smile_(p) - .035, "maw:skin"), lo=(-3.6, -3.9, .4), hi=(3.6, 3.6, 7.6), fine=110)
    ball(g(0, c.y - 3.55, 4.7), (1.5 * K, 1.5 * K, .75 * K), "lick:skin", n=12)
    touch = lambda x, y: -S.touch(ball_, tuple(g(x, c.y + y, 12)), tuple(g(0, 0, -1)), 9)[1] / K
    for s in SIDES:                                                              # big round eyes
        z = touch(s * 2.45, 2.1)
        with toward(g(s * 2.45, c.y + 2.1, z - .25), (s * .42, -1, .22)):
            with at((0, 0, 0), (0, 0, 0), (1, 1.2, .5)):
                ball((0, 0, 0), 2.2 * K, WHITE, n=16)
            patch((-s * .55, -.35), (1.02, 1.3), .05, INK, 14)
            patch((-s * .55 - .32, .3), (.33, .38), .09, WHITE, 8)
        tube([(s * x, c.y + y, touch(s * x, y) + .16) for x, y in ((1.2, 4.7), (1.7, 5.0), (2.35, 5.08), (3.0, 4.85), (3.45, 4.4))], [.2, .4, .46, .4, .2], GOLD, 7, 1)
    with toward(g(0, c.y - 1.0, -4.9), (0, 1, 0)):                                       # the ring for the first shell
        lathe([(4.9 * K, -1.2 * K), (5.0 * K, 1.1 * K), (4.6 * K, 1.35 * K), (4.0 * K, 1.35 * K), (3.8 * K, .9 * K), (3.8 * K, -.4 * K)], GOLD, n=16, angle=45)
    return FREE


def horn(s):
    """A feeler that ends in a curl."""
    def make():
        c = place("FeelerL" if s > 0 else "FeelerR")
        pts = [(0, -1.2, 0), (.15, 1.6, .05), (.6, 4.2, .15), (1.7, 6.5, .3), (3.5, 7.6, .45), (5.4, 7.2, .6), (6.4, 5.5, .7), (6.0, 3.8, .8), (4.6, 3.3, .85), (3.7, 4.2, .85), (4.2, 5.1, .85)]
        tube([(c.x + s * x, c.y + y, c.z + z) for x, y, z in pts], [.74, .72, .68, .64, .62, .6, .58, .56, .52, .46, .3], GOLD, 8, 2)
        return FREE
    return make


def pincer(s):
    def make():
        c = place("PincerL" if s > 0 else "PincerR")
        pts = [(-.1, 1.5, -1.2), (.25, .9, .5), (.35, -.7, 1.7), (-.1, -2.5, 2.2), (-1.15, -3.9, 2.1)]
        tube([(c.x + s * x, c.y + y, c.z + z) for x, y, z in pts], [1.15, 1.55, 1.45, 1.0, .35], GOLD, 9, 2)
        return FREE
    return make


def glasses():
    c = place("Glasses")
    for s in SIDES:
        sweep([g(s * (1.55 + 1.15 * cos(2 * pi * k / 14)), c.y + 1.15 * sin(2 * pi * k / 14), c.z + .15) for k in range(14)], .17 * K, "rimgold:metal", 5, closed=True)
        tube([(s * 2.65, c.y + .2, c.z + .15), (s * 3.3, c.y + .35, c.z - .5), (s * 3.9, c.y + .5, c.z - 2.0)], [.13, .13, .12], "rimgold:metal", 5)
    tube([(-.45, c.y + .25, c.z + .15), (0, c.y + .55, c.z + .25), (.45, c.y + .25, c.z + .15)], [.14, .14, .14], "rimgold:metal", 5)
    return FREE


# ---------------------------------------------------------------- the shoes

FOOT = [(sin(2 * pi * k / 12), cos(2 * pi * k / 12)) for k in range(12)]


def outline(back, front_, wide, round_=.8):
    """A foot seen from above: wider at the toes."""
    out = []
    for x, z in FOOT:
        x, z = math.copysign(abs(x) ** round_, x), math.copysign(abs(z) ** round_, z)
        out.append((x * wide / 2 * (1 + .1 * z), (back + front_) / 2 + z * (front_ - back) / 2))
    return out


def loft(c, rows, m, s=1, cap_=None, open_=0):
    """Outlines one above the other: (height above the ground, back, front, wide). Closed on top with cap_, and open_ leaves out the top (1) or the bottom (-1) where another piece hides it."""
    bm = bmesh.new()
    V = [[bm.verts.new(g(c[0] + s * x, y, c[2] + z)) for x, z in outline(a, b, w)] for y, a, b, w in rows]
    for a, b in zip(V, V[1:]):
        for j in range(12):
            bm.faces.new((a[j], a[(j + 1) % 12], b[(j + 1) % 12], b[j]))
    if open_ <= 0:
        bm.faces.new(V[-1]).material_index = 1
    if open_ >= 0:
        bm.faces.new(V[0][::-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, [m, cap_ or m], 50)


def laced(c, rungs, m, r=.1):
    """Crossed laces up the front: (height, how far to the front) for each."""
    for (y0, z0), (y1, z1) in zip(rungs, rungs[1:]):
        for s in SIDES:
            tube([(c[0] - s * .55, y0, c[2] + z0), (c[0] + s * .55, y1, c[2] + z1)], [r, r], m, 4)


def shoe(k, s):
    def make():
        p = place(f"Shoe{'L' if s > 0 else 'R'}{k}")
        c = (p.x + s * .16, 0, p.z)
        which = {(4, 1): "slipper", (4, -1): "rubber", (1, 1): "hiker", (1, -1): "bunny", (2, 1): "leather", (2, -1): "clog", (3, 1): "buckles", (3, -1): "sneaker"}[k, s]
        up = {"slipper": 1.7, "rubber": 4.3, "hiker": 3.1, "bunny": 1.9, "leather": 2.2, "clog": 1.9, "buckles": 4.4, "sneaker": 3.1}[which]
        tube([(p.x - s * 1.9, p.y + 2.2, c[2] - .1), (p.x - s * .2, p.y + .8, c[2] - .25), (c[0], p.y - 1.2, c[2] - .4), (c[0], up * BIG - .5, c[2] - .4)], [1.16, 1.2, 1.16, 1.12], GOLD, 8, 1)
        AROUND[:] = c[0], c[2]
        sole = lambda m, h=.55, out=0.0: loft(c, [(.02, -1.85 - out, 3.05 + out, 2.55 + 2 * out), (h, -1.9 - out, 3.15 + out, 2.65 + 2 * out)], m, s)
        if which == "slipper":
            sole("felt:fluff", .5, .1)
            loft(c, [(.45, -1.8, 3.1, 2.65), (1.1, -1.85, 2.95, 2.7), (1.75, -1.7, 2.1, 2.5), (1.95, -1.55, 1.25, 2.2), (1.7, -1.3, 1.0, 1.9)], "tartan:shoe", s, "felt:fluff", open_=-1)
        elif which == "rubber":
            sole("gumR:tread", .7, .12)
            loft(c, [(.65, -1.75, 3.05, 2.5), (1.5, -1.75, 2.9, 2.5), (2.2, -1.6, 1.9, 2.3), (2.8, -1.55, 1.05, 2.15), (4.2, -1.65, 1.0, 2.35), (4.5, -1.75, 1.1, 2.5), (4.5, -1.4, .75, 1.9)], "gum:shoe", s, "gum:tread", open_=-1)
        elif which == "hiker":
            sole("cocoaD:tread", .6, .12)
            loft(c, [(.55, -1.85, 3.1, 2.6), (.85, -1.85, 3.1, 2.6)], "oliveO:tread", s)
            loft(c, [(.8, -1.7, 2.95, 2.4), (1.6, -1.7, 2.75, 2.4), (2.25, -1.6, 1.7, 2.2), (3.1, -1.6, .85, 2.15), (3.45, -1.7, .95, 2.35), (3.3, -1.4, .7, 1.9)], "olive:shoe", s, "cocoaD:tread", open_=-1)
            laced(c, [(1.95, 2.3), (2.4, 1.72), (2.85, 1.3), (3.3, 1.05)], "oliveO:tread", .11)
        elif which == "bunny":
            loft(c, [(.02, -1.9, 3.1, 2.7), (.7, -2.0, 3.35, 3.0), (1.5, -1.95, 3.1, 2.95), (2.15, -1.7, 2.1, 2.5), (2.2, -1.5, .9, 2.1)], "bunny:fluff", s, "bunnyL:fluff")
            for t in SIDES:
                with at(g(c[0] + t * .55, 2.95, c[2] + 1.5), (-18, t * 12, 0), (BIG, BIG, BIG)):
                    ball((0, 0, .2 * K), (.42 * K, .3 * K, 1.5 * K), "bunny:fluff", n=8)
        elif which == "leather":
            sole("cocoaD:tread", .6, .05)
            loft(c, [(.55, -1.75, 3.0, 2.45), (1.3, -1.75, 2.8, 2.45), (1.95, -1.6, 1.6, 2.2), (2.45, -1.55, .95, 2.05), (2.3, -1.3, .7, 1.75)], "cocoa:shoe", s, "cocoaD:tread", open_=-1)
            laced(c, [(1.65, 2.2), (2.05, 1.62), (2.4, 1.2)], "cocoaD:tread", .1)
        elif which == "clog":
            loft(c, [(.02, -1.9, 3.1, 2.6), (.5, -2.0, 3.25, 2.8), (1.2, -1.9, 3.15, 2.8), (1.95, -1.3, 2.45, 2.45), (2.35, -.9, 1.3, 2.1), (2.1, -.8, .8, 1.7)], "clogW:shoe", s, "clogW:tread")
            tube([(c[0] - 1.45, 1.75, c[2] + .3), (c[0] - 1.25, 2.0, c[2] - 1.4), (c[0], 2.05, c[2] - 2.05), (c[0] + 1.25, 2.0, c[2] - 1.4), (c[0] + 1.45, 1.75, c[2] + .3)], [.2, .24, .26, .24, .2], "clogW:tread", 5, 1)
            for t in SIDES:
                ico(g(c[0] + t * 1.42, 1.75, c[2] + .3), .34 * K, "clogW:tread", 0)
        elif which == "buckles":
            sole("gum:tread", .8, .12)
            loft(c, [(.75, -1.75, 3.0, 2.5), (1.5, -1.75, 2.8, 2.5), (2.2, -1.65, 1.8, 2.3), (2.8, -1.6, 1.1, 2.2), (4.4, -1.7, 1.05, 2.4), (4.6, -1.75, 1.1, 2.5), (4.5, -1.4, .75, 1.9)], "buckle:shoe", s, "gum:tread", open_=-1)
            for y, z in ((1.95, 2.15), (2.85, 1.25), (3.85, 1.15)):
                with at(g(c[0] + s * .35, y, c[2] + z), (-30 if y < 2 else -8, 0, 0), (BIG, BIG, BIG)):
                    sweep([(x * K, -.02, h * K) for x, h in ((-.5, -.36), (-.5, .36), (.5, .36), (.5, -.36))], .1 * K, IRON, 4, closed=True)
        else:
            sole("lace:tread", .75, .08)
            loft(c, [(.7, -1.75, 3.0, 2.5), (1.4, -1.75, 2.85, 2.5), (2.05, -1.65, 1.75, 2.25), (2.8, -1.6, .95, 2.1), (3.35, -1.65, .9, 2.2), (3.2, -1.4, .7, 1.8)], "canvas:shoe", s, "lace:tread", open_=-1)
            laced(c, [(1.8, 2.35), (2.25, 1.7), (2.7, 1.3), (3.15, 1.08)], LACE, .11)
        AROUND.clear()
        return FREE
    return make


# ---------------------------------------------------------------- what players tie

def loose():
    """An open lace: two long ends that hang over the shoe to both sides."""
    for s in SIDES:
        pts = [(s * .1, .1, .1), (s * .9, .75, .2), (s * 1.7, .5, .7), (s * 2.0, -.7, .9), (s * 1.7, -1.75, 1.3), (s * 2.3, -2.25, 2.1)]
        tube(pts, [.24] * 6, LACE, 5, 2)
        tube([pts[-1], (s * 2.65, -2.3, 2.65)], [.27, .22], "rimgold:metal", 4)
    return FREE


def tied():
    for s in SIDES:
        sweep([g(s * (.1 + 1.15 * (1 - cos(t))), .1 + .42 * (1 - cos(t)) + .62 * sin(t) * (1 - .35 * cos(t)), .32) for t in (rad(20 + 40 * k) for k in range(9))], .24 * K, LACE, 5, closed=True)
        tube([(s * .1, 0, .3), (s * .5, -.9, .8), (s * .75, -1.9, 1.3)], [.24, .24, .24], LACE, 5, 2)
        tube([(s * .75, -1.9, 1.3), (s * .85, -2.35, 1.55)], [.27, .22], "rimgold:metal", 4)
    ball(g(0, .15, .35), (.5 * K, .42 * K, .45 * K), LACE, n=8)
    return FREE


if __name__ == "__main__":
    run({"Centipede_Head": head, "Centipede_FeelerL": horn(1), "Centipede_FeelerR": horn(-1), "Centipede_PincerL": pincer(1), "Centipede_PincerR": pincer(-1), "Centipede_Glasses": glasses, "Centipede_Tail": tail,
         "Centipede_Seg1": segment, **{f"Centipede_Shoe{n}{k}": shoe(k, s) for k in range(1, 5) for n, s in (("L", 1), ("R", -1))}, "Centipede_Lace1": loose, "Centipede_LaceTied1": tied})

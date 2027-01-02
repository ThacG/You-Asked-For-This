"""The hydra of Concept_Huge_Hydra_Sheet.png: a round body with five collars, five necks of the same five pieces, and five heads that nobody mixes up.

In studs of the game, and half of that in the model: to the side, height, to the front. Joints are in joints_huge.py and in src/run/shared/HugeBodies.luau. The necks of the
heads 2 to 5 are Neck1A to Neck1E again. Scales, folds and rolls are painted by scripts/materials/hides.py.
Usage: BOSSDESK=assets/.local/Creatures bash scripts/blender/boss_desk/make.sh build ../creatures/huge_hydra.py [names]
Then bake the pieces with scripts/materials/bake.py, and whole.py Hydra.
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

FACE, REAR, PAW = "sea:face", "sea:rear", "sea:paw"                                 # cream snout, underside and toes are painted on
SEA, SEA_D, BELLY, THROAT, MUZZLE, MAW, LICK = "sea:hide", "seaD:hide", "buff:belly", "buff:throat", "buff:muzzle", "maw:skin", "lick:skin"
INK, WHITE = "ink:eye", "snow:eye"
K = .5
FREE = {"ground": None, "reach": .5}
mass = partial(mass, lo=(-8.6, -8, -.2), hi=(8.6, 17.5, 9.8))


def g(x, y, z):
    return Vector((x * K, -z * K, y * K))


def E(c, r):
    return B(tuple(g(*c)), (r[0] * K, r[2] * K, r[1] * K))


def L(pts, radii, k=.4):
    return P([tuple(g(*p)) for p in pts], [r * K for r in radii], k)


def studs(p):
    return p[:, 0] / K, p[:, 2] / K, -p[:, 1] / K


GROUND = plane((0, 0, 0), (0, 0, -1))


# ---------------------------------------------------------------- the body

def shoulders():
    for d in range(-2, 3):
        s = -1 if d < 0 else 1
        (x, y, z), (a, b, c) = H.SHOULDER[abs(d)], H.LEAVES[abs(d)]
        yield d, Vector((s * x, y, z)), Vector((s * a, b, c)).normalized()


def body():
    main = S.join(E((0, 8.9, -1.5), (12.8, 8.0, 12.4)), E((0, 8.4, 4.8), (12.0, 7.9, 9.0)), E((0, 12.0, 3.4), (11.6, 5.1, 6.9)), E((0, 7.2, -11), (6.3, 5.4, 5.6)), k=1.1)
    parts_, knobs = [main], []
    for d, p, w in shoulders():                                                     # a collar each: a neck that turns always leaves from inside it
        parts_.append(L([p - w * 5, p - w * 1.2, p + w * .5], [4.4, 3.9, 3.55]))
    form = S.join(*parts_, k=.75)
    for d, p, w in shoulders():
        lip = p + w * .75
        form = S.join(form, L([p + w * .1, lip], [3.5, 3.3]), k=.25)
        back = Vector((w.x * .1, .2, -1))
        knobs.append(E(p - w * 1.4 + back * 4.7, (2.4, 2.0, 2.2) if d else (2.6, 2.2, 2.4)))
    for z, y, r in ((-4.4, 16.4, 2.0), (-7.9, 15.1, 1.9), (-11.0, 13.2, 1.8), (-13.6, 11.2, 1.6)):
        knobs.append(E((0, y, z), (r, r * .95, r)))
    form = S.join(form, *knobs, k=.12)
    front_ = E((0, 7.9, 11.0), (10.3, 8.2, 9.6))
    low = plane(tuple(g(0, 2.9, 0)), (0, 0, 1))
    zone = S.join(front_, inter(low, E((0, 2, 0), (8.6, 5, 15)), k=.2), k=.3)
    mass(form, SEA, 3300, (zone, BELLY), fine=120)
    return FREE


def tail():
    form = L([(0, 7.2, -9.2), (0, 6.2, -13), (0, 4.8, -18), (0, 4.2, -21.5)], [5.2, 4.7, 3.7, 3.0], .5)
    knobs = [E((0, y, z), (r, r, r)) for z, y, r in ((-12.4, 11.7, 2.15), (-16.0, 10.1, 2.05), (-19.4, 8.6, 1.9))]
    mass(S.join(form, *knobs, k=.1), REAR, 590, fine=70)
    return FREE


def tail_tip():
    form = L([(0, 4.3, -19.6), (0, 3.9, -23), (0, 4.3, -27), (0, 5.8, -30.6), (0, 7.6, -33)], [3.1, 2.7, 2.0, 1.25, .65], .4)
    knobs = [E((0, y, z), (r, r, r)) for z, y, r in ((-22.6, 7.5, 1.7), (-25.6, 7.0, 1.5), (-28.3, 7.3, 1.3), (-30.6, 8.3, 1.05))]
    mass(S.join(form, *knobs, k=.1), REAR, 540, fine=76)
    return FREE


def leg(s, front):
    def make():
        z, big = (6, 1.0) if front else (-7, 1.1)
        foot = (s * 11.8, 1.9, z + 1.6)
        form = S.join(E((s * 10.4, 6.2, z), (4.4 * big, 5.7 * big, 4.9 * big)), L([(s * 10.8, 5, z), (s * 11.8, 2.2, z + .6)], [4.0 * big, 3.6 * big]), E(foot, (4.0 * big, 2.3, 4.5 * big)), k=.5)
        toes = [E((s * c[0], *c[1:]), d) for c, d in hides.TOES["F" if front else "B"]]
        form = inter(S.join(form, *toes, k=.12), GROUND, k=.15)
        crease = lambda p: form(p) + .09 * np.exp(-((studs(p)[1] - 4.4) / .35) ** 2)
        mass(crease, PAW, 640, fine=76)
        return FREE
    return make


# ---------------------------------------------------------------- the necks

THICK = (3.2, 2.98, 2.8, 2.65, 2.55)


def neck(n):
    def make():
        x, y, z = [v / K for v in H.JOINTS["Hydra"][f"Neck1{H.NECKS[n]}"]]
        r = THICK[n]
        k = 11
        e, long = (THICK + (THICK[-1],))[n + 1], H.NECK
        rows = ((-1.5, r * .6), (0, r), (long, e), (long + 1.4, e * .58))               # round at both ends, so that it may bend. The code stretches it along the way
        bm = bmesh.new()
        V = [[bm.verts.new(g(x + w * sin(2 * pi * (j + .5) / k), y - w * cos(2 * pi * (j + .5) / k), z + a)) for j in range(k)] for a, w in rows]
        for a, b in zip(V, V[1:]):
            for j in range(k):
                bm.faces.new((a[j], a[(j + 1) % k], b[(j + 1) % k], b[j])).material_index = 1 if j in (k - 3, k - 2, k - 1, 0, 1) else 0
        bm.normal_update()
        side = bm.faces[:][0]
        if side.normal.dot(side.calc_center_median() - g(x, y, z - .6)) < 0:
            bmesh.ops.reverse_faces(bm, faces=bm.faces)
        emit(bm, [SEA, THROAT], 70)
        for a, w in ((.9, 1.3), (3.2, 1.2)):
            w *= 1 - .05 * n
            with toward(g(x, y + r * .93, z + a), (0, 0, 1)):
                lathe([(w * 1.05 * K, -.3 * K), (w * .86 * K, .62 * K), (0, 1.02 * K)], SEA_D, n=8, angle=80)
        return FREE
    return make


# ---------------------------------------------------------------- the heads

def crest(lobes, m):
    """Plump petals in a fan over the back of the head: (turn from straight up to the back, long, wide, sideways)."""
    for a, long, wide, side in lobes:
        b, c = rad(a), rad(side)
        way = Vector((sin(c), cos(b) * cos(c), -sin(b) * cos(c)))
        o = Vector((0, 1.7, 1.9)) + way * 2.5
        with toward(g(*o), g(*way)):
            with at((0, 0, 0), (0, 0, 0), (1.3, 1.05, 1.22)):
                lathe([(wide * .55 * K, 0), (wide * .95 * K, long * .32 * K), (wide * K, long * .62 * K), (wide * .78 * K, long * .87 * K), (0, long * K)], m, n=8, angle=80)


CRESTS = {
    1: [(-34, 2.6, .95, 0), (-4, 3.7, 1.3, 0), (28, 4.1, 1.35, 0), (58, 4.0, 1.3, 0), (86, 3.5, 1.2, 0), (112, 2.8, 1.0, 0)],
    2: [(-14, 2.8, 1.1, 0), (18, 3.6, 1.3, 0), (48, 3.9, 1.25, 0), (76, 3.5, 1.15, 0), (102, 2.8, 1.0, 0)],
    3: [(-26, 3.5, 1.25, 0), (6, 4.7, 1.45, 0), (36, 4.8, 1.45, 0), (64, 4.3, 1.35, 0), (90, 3.6, 1.2, 0), (114, 2.9, 1.0, 0)],
    4: [(40, 3.6, 1.35, 0), (66, 3.8, 1.3, 0), (92, 3.3, 1.2, 0), (116, 2.7, 1.0, 0)],
    5: [(16, 3.7, 1.15, 0), (26, 3.5, 1.1, 36), (26, 3.5, 1.1, -36), (40, 3.2, 1.05, 66), (40, 3.2, 1.05, -66), (52, 3.9, 1.2, 0), (84, 3.6, 1.15, 0), (112, 2.9, 1.0, 0)],
}
COMB = {1: "combR:quill", 2: "combO:quill", 3: "combY:quill", 4: "combB:quill", 5: "combP:quill"}
BIG = hides.BIG                                                                   # heads are drawn at this size around their joint
LIP = -1.05                                                                       # where the mouth closes


def skull():
    dome = S.join(E((0, 1.7, 1.9), (3.35, 3.35, 3.5)), L([(0, .6, .6), (0, -2.0, -1.0)], [2.7, 2.35]), k=.5)
    nose = S.join(*[E(*e) for e in hides.SNOUT], k=.3)
    return dome, nose


def face_on(form, x, y):
    """Where the front of the head is at this place, in studs."""
    hit = S.touch(form, tuple(g(x, y, 12)), tuple(g(0, 0, -1)), 9)
    return -hit[1] / K if hit else 4


def brow(a, b, c, r=.34):
    cord([tuple(g(*p)) for p in (a, b, c)], [r * .5 * K, r * K, r * .55 * K], INK, 6, 2)


def eyes_(form, r, look, pupil, star=False, y=3.1, x=1.5):
    for s in SIDES:
        z = face_on(form, s * x, y) - r * .28
        with at(g(s * x, y, z), (0, 0, s * 12)):
            ball((0, 0, 0), (r * .95 * K, r * .7 * K, r * 1.1 * K), WHITE, n=10)
            q = Vector((look[0] * r * K, -r * .7 * K, look[1] * r * K))
            with toward(q * .9 + Vector((0, .05 * K, 0)), (look[0] * .5, -1, look[1] * .4)):
                lathe([(pupil * K, -.16 * K), (pupil * .8 * K, .12 * K), (0, .2 * K)], INK, n=9, angle=80)
                with at((0, 0, .17 * K)):
                    if star:
                        plate([((pupil * (.82 if i % 2 == 0 else .3)) * K * cos(pi * i / 4 + pi / 4 * 0), (pupil * (.82 if i % 2 == 0 else .3)) * K * sin(pi * i / 4)) for i in range(8)], .05 * K, "combY:eye", b=0)
                    else:
                        with at((-.3 * pupil * K, .38 * pupil * K, 0)):
                            lathe([(.26 * pupil * K, -.05 * K), (0, .05 * K)], WHITE, n=6, angle=80)


def head(i):
    def make():
        c = [v / K for v in H.JOINTS["Hydra"][f"Head{i}"]]
        with at(g(*c), (0, 0, 0), BIG):
            one_head(i)
        return FREE
    return make


def one_head(i):
    dome, nose = skull()
    whole = S.join(dome, nose, k=.3)
    roof = E((0, LIP - .2, 5.2), (2.2, 1.35, 2.9))
    under = lambda p: np.where(studs(p)[2] > 1.2, (LIP - studs(p)[1]) * K, -9)            # flat below, where the jaw meets it
    lower = inter(E((0, LIP - 4.6, 7.0), (7, 4.6, 6.0)), k=.1)
    form = S.cut(S.cut(whole, lower, k=.1), roof, k=.05)
    lids = [E((s * 1.5, 3.15, 4.3), (1.6, 1.75, 1.6)) for s in SIDES] if i in (4,) else []
    if lids:
        form = S.join(form, *lids, k=.1)
    mass(form, FACE, 960, (lambda p: roof(p) - .03, MAW), lo=(-3, -6, -3), hi=(3, 4, 4.5), fine=88)
    for s in SIDES:                                                              # nostrils
        z = face_on(form, s * .8, 1.75)
        ball(g(s * .8, 1.75, z - .05), (.27 * K, .14 * K, .2 * K), "sleep:eye", n=6)
    for k, (a, y_) in enumerate(((132, 1.15), (152, 1.0))):                            # knobs down its neck
        b = rad(a)
        p = Vector((0, 1.0, 1.0)) + Vector((0, cos(b), -sin(b))) * 2.9
        ico(g(*p), (y_ * .9 * K, y_ * .8 * K, y_ * .85 * K), SEA_D, 1)
    crest(CRESTS[i], COMB[i])
    if i == 1:                                                                    # angry
        eyes_(form, 1.45, (-.0, -.12), .62, y=2.75)
        for s in SIDES:
            z = face_on(form, s * 1.4, 3.9)
            brow((s * 2.7, 4.5, z - .9), (s * 1.7, 3.75, z + 1.0), (s * .35, 2.95, z + 1.15), .46)
    elif i == 2:                                                                  # greedy
        eyes_(form, 1.5, (0, .05), 1.02, True, y=3.0)
        for s in SIDES:
            z = face_on(form, s * 1.4, 4.2)
            brow((s * 2.3, 4.95 + .3 * (s > 0), z - .1), (s * 1.8, 4.85 + .5 * (s > 0), z + .6), (s * .5, 4.0 + .4 * (s > 0), z + .9), .36)
        tongue_out()
    elif i == 3:
        glasses(form)
    elif i == 4:                                                                  # asleep
        for s in SIDES:
            pts = []
            for t in (-1, -.5, 0, .5, 1):
                x_, y_ = s * 1.5 + 1.25 * t, 2.55 - .45 * (1 - t * t)
                pts.append(tuple(g(x_, y_, face_on(form, x_, y_) + .05)))
            cord(pts, [.08 * K, .17 * K, .2 * K, .17 * K, .08 * K], "sleep:eye", 5, 2)
            z = face_on(form, s * 1.5, 4.5)
            brow((s * 2.5, 4.3, face_on(form, s * 2.5, 4.3) + .1), (s * 1.6, 4.75, face_on(form, s * 1.6, 4.75) + .22), (s * .7, 4.6, face_on(form, s * .7, 4.6) + .22), .24)
        nightcap()
    else:                                                                         # worried
        eyes_(form, 1.65, (-.1, -.05), .62, y=3.1)
        for s in SIDES:
            z = face_on(form, s * 1.4, 4.4)
            brow((s * 2.8, 4.5, z + .2), (s * 1.8, 5.2, z + .75), (s * .7, 5.75, z + .5), .38)


def tongue_out():
    hose([tuple(g(*p)) for p in ((.6, LIP - .1, 5.6), (1.5, LIP + .1, 7.6), (2.1, LIP - .15, 8.35), (2.45, LIP - 1.1, 8.5), (2.55, LIP - 1.9, 8.2))], [.7 * K, .85 * K, .9 * K, .85 * K, .5 * K], [LICK], k=7, n=1, flat=.5, ends=(0, .6), ref=(1, .4, 0))


def glasses(form):
    """Big, golden, and plain dark inside with a little shine."""
    def rim_(s, k, z=0):
        out = [(-1, .62), (-.55, .98), (.35, 1.02), (1.05, .86), (1.02, .05), (.62, -.72), (-.1, -.95), (-.75, -.6), (-1.02, .05)]
        return [(s * (1.72 + a * 1.5 * k), 3.05 + b * 1.45 * k) for a, b in out]
    f = max(face_on(form, 1.2, 3.0), face_on(form, 2.0, 2.4)) + .35
    depth = lambda x: f + .35 - .1 * x * x
    for s in SIDES:
        pts = [g(x, y, depth(x)) for x, y in rim_(s, 1)]
        sweep(pts, .27 * K, "rimgold:metal", 6, closed=True)
        bm = bmesh.new()
        inner = [bm.verts.new(g(x, y, depth(x))) for x, y in rim_(s, .98)]
        mid = bm.verts.new(g(s * 1.75, 3.1, depth(1.75) + .28))
        for a, b in zip(inner, inner[1:] + inner[:1]):
            v = bm.faces.new((mid, a, b))
            v.normal_update()
            if v.normal.y > 0:
                v.normal_flip()
        emit(bm, "pane:eye", 80)
        for k_, w in ((-.5, .2), (-.1, .1)):                                      # the shine: two slanted bars
            bm = bmesh.new()
            q = [(s * 1.72 + k_ + .45, 3.75), (s * 1.72 + k_ + .45 + w * 1.4, 3.75), (s * 1.72 + k_ - .25 + w * 1.4, 2.45), (s * 1.72 + k_ - .25, 2.45)]
            fc = bm.faces.new([bm.verts.new(g(x, y, depth(x) + .24 + .1 * (1 - abs(abs(x) - 1.72)))) for x, y in q])
            fc.normal_update()
            if fc.normal.y > 0:
                fc.normal_flip()
            emit(bm, "greyglass:eye", 80)
        cord([tuple(g(*p)) for p in ((s * 3.25, 3.9, depth(3.2)), (s * 3.75, 3.9, 3.2), (s * 3.3, 3.3, .6))], .2 * K, "rimgold:metal", 5)
    cord([tuple(g(*p)) for p in ((-.35, 3.6, depth(.3)), (0, 3.95, depth(0) + .1), (.35, 3.6, depth(.3)))], .24 * K, "rimgold:metal", 5)


STARS = ((-20, 52, .8), (38, 40, .72), (95, 52, .8), (-85, 50, .8), (165, 46, .8), (-140, 52, .7))


def nightcap():
    """Sits on the front of its head and falls over to its left, with a bobble."""
    line_ = [(0, 4.1, 2.6), (.5, 5.6, 2.3), (2.2, 6.5, 2.2), (4.0, 5.9, 2.5), (4.9, 4.2, 2.8), (5.1, 2.9, 2.9)]
    rad_ = [2.85, 2.45, 1.75, 1.25, .8, .35]
    form = L(line_, rad_, .6)
    form = inter(form, plane(tuple(g(0, 4.5, 2.2)), tuple(g(-.14, -1, .24))), k=.03)
    mass(form, "night:velvet", 330, lo=(-3, -6, -3), hi=(4, 4, 5), fine=60)
    n = Vector((.14, 1, -.24)).normalized()
    u = Vector((1, 0, 0))
    u = (u - n * u.dot(n)).normalized()
    v = n.cross(u)
    sweep([g(*(Vector((0, 4.55, 2.3)) + (u * cos(2 * pi * k / 14) * 1.03 + v * sin(2 * pi * k / 14)) * 2.95)) for k in range(14)], .72 * K, "wool:fur", 7, closed=True)
    ico(g(5.05, 2.75, 2.85), 1.15 * K, "wool:fur", 2)
    spots = [(Vector((0, 5.0, 2.3)), Vector((sin(rad(a)) * cos(rad(h)), sin(rad(h)), cos(rad(a)) * cos(rad(h)))), r) for a, h, r in STARS] + [(Vector((3.3, 5.9, 2.4)), Vector((.3, .5, .8)), .58), (Vector((4.5, 4.9, 2.7)), Vector((.3, .1, .9)), .5)]
    for c, d, r in spots:
        d.normalize()
        hit = S.touch(form, tuple(g(*(c + d * 6))), tuple(-g(*d)), 5)
        if not hit:
            continue
        w = normal(form, hit)
        with toward(Vector(hit) + w * .015, w):
            bm = bmesh.new()
            m = bm.verts.new((0, 0, .03))
            ring = [bm.verts.new((r * K * (1 if k % 2 == 0 else .45) * cos(pi * k / 5), r * K * (1 if k % 2 == 0 else .45) * sin(pi * k / 5), -.01)) for k in range(10)]
            for a, b in zip(ring, ring[1:] + ring[:1]):
                bm.faces.new((m, a, b))
            emit(bm, "wool:eye", 80)


def jaw(i):
    def make():
        c = [v / K for v in H.JOINTS["Hydra"][f"Head{i}"]]
        with at(g(*c), (0, 0, 0), BIG):
            bowl = S.join(E((0, LIP - .15, 4.5), (2.75, 1.65, 3.4)), E((0, LIP - .2, 2.4), (3.0, 1.7, 2.4)), k=.3)
            top = plane(tuple(g(0, LIP - .05, 0)), (0, 0, 1))
            hole = E((0, LIP + .1, 4.9), (1.95, .95, 2.55))
            form = S.cut(inter(bowl, top, k=.12), hole, k=.05)
            mass(form, MUZZLE, 270, (lambda p: hole(p) - .03, MAW), lo=(-3, -6, -3), hi=(3, 4, 4.5), fine=60)
            if i != 2:
                ball(g(0, LIP - .5, 4.9), (1.35 * K, 2.0 * K, .55 * K), LICK, n=8)
        return FREE
    return make


def bubble():
    ball((0, 0, 0), 1.2 * K, "air:bulb", n=9)
    return FREE


if __name__ == "__main__":
    run({"Hydra_Body": body, "Hydra_Tail": tail, "Hydra_TailTip": tail_tip, "Hydra_LegFL": leg(1, True), "Hydra_LegFR": leg(-1, True), "Hydra_LegBL": leg(1, False), "Hydra_LegBR": leg(-1, False),
         **{f"Hydra_Neck1{n}": neck(k) for k, n in enumerate(H.NECKS)}, **{f"Hydra_Head{i}": head(i) for i in H.HEADS}, **{f"Hydra_Jaw{i}": jaw(i) for i in H.HEADS}, "Hydra_Bubble": bubble})

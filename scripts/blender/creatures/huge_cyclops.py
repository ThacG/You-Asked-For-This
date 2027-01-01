"""The cyclops of Concept_Huge_Cyclops_Sheet.png: shoulders like a hill, one tired eye, a circus tent for a kilt and two rowing boats for shoes.

Modelled at a sixth of its size, standing, feet on z 0, front towards -Y, L is +X. The eye looks straight ahead, the lid is shut. Joints are in
joints_huge.py and in src/run/shared/HugeBodies.luau. Usage: BOSSDESK=assets/.local/Creatures bash scripts/blender/boss_desk/make.sh build ../creatures/huge_cyclops.py [names]
Then whole.py Cyclops, and bake the pieces with scripts/materials/bake.py.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from wave7a import *  # noqa: F403
import joints_huge as H

SKIN_, FRECKLE, PALE, LIP_, LID_, ROSE, IVORY = "fur:skin", "leatherL:skin", "coonP:skin", "searock:skin", "gustD:skin", "baby:skin", "bone:ceramic"
TENT, ROPE, HULL_, RAIL = ["hullred:canvas", "hull:canvas"], "crust:canvas", "brick:oldhull", "driftw:timber"
mass = partial(mass, hi=(5.6, 5, 12.4))


def freckled(form, c, spots, size=.1, m=FRECKLE, seed=1):
    """Freckles on a form. spots: (turn from, to, height from, to, how many), seen from c."""
    r = random.Random(seed)
    for a0, a1, h0, h1, n in spots:
        done = []
        for _ in range(n * 6):
            a, h = r.uniform(a0, a1), r.uniform(h0, h1)
            if len(done) < n and all(math.hypot((a - x) * cos(rad(h)), h - y) > .62 * math.sqrt(abs(a1 - a0) * abs(h1 - h0) / n) for x, y in done):
                done.append((a, h))
                spot(form, c, a, h, size * r.uniform(.55, 1.35), m, .12, .012, 6, flat=True)


# ---------------------------------------------------------------- the body

TORSO = S.join(B((0, .15, 6.3), (2.45, 1.75, 1.6)), B((0, -.45, 7.1), (2.68, 2.0, 1.45)), B((0, .55, 8.6), (2.55, 1.8, 1.5)), *[B((s * 2.1, .35, 8.55), (1.2, 1.3, 1.15)) for s in SIDES], k=.75)
BELLY_ = B((0, -2.5, 6.55), (3.3, 2.0, 1.55))


def body():
    form = inter(TORSO, plane((0, 0, 5.7), (0, 0, -1)), k=.1)
    folds = lambda p: form(p) + .05 * np.exp(-((np.abs(p[:, 0]) - .05) / .1) ** 2) * (p[:, 1] > 1.2) * (p[:, 2] > 7.2) + .05 * np.exp(-((p[:, 2] - 8.28 + .1 * p[:, 0] ** 2) / .09) ** 2) * (p[:, 1] < -.8)
    mass(folds, SKIN_, 1650, (BELLY_, PALE), fine=100)
    c = (0, .2, 7.9)
    freckled(TORSO, c, [(-70, 70, 2, 16, 12), (-64, 64, -13, 2, 24), (-46, 46, -24, -14, 7), (100, 260, 4, 62, 42), (100, 260, -34, 2, 20)], .1, seed=4)


# ---------------------------------------------------------------- the kilt

KN, KS = 18, 4                                                                   # stripes around, steps in each


def kilt_at(a, z, lift=0):
    """A point on the kilt: turn from the front in degrees, height."""
    t = (6.95 - z) / 3.8
    r = 2.62 - .12 * math.exp(-((z - 6.25) / .22) ** 2) + .95 * max(0, t - .18) ** .85 + .05 * cos(rad(a * KN)) * min(1, t * 2) + max(0, (z - 6.3) / .4) * (.05 + .3 * max(0, .35 + .65 * cos(rad(a)))) + lift
    return Vector((r * sin(rad(a)), .05 - r * .84 * cos(rad(a)), z))


def kilt():
    n, g = KN * KS, random.Random(5)
    torn = {9: .42, 26: .3, 35: .36, 54: .4, 63: .28}
    rows = []
    for z in (6.7, 6.3, 5.5, 3.6):
        rows.append([kilt_at(180 + 360 * j / n, z + (.05 * sin(j * 1.9) if z > 6.6 else 0)) for j in range(n + 1)])
    rows.append([kilt_at(180 + 360 * j / n, 3.42 - (0, .2, .29, .2)[j % KS] + torn.get(j, 0)) for j in range(n + 1)])
    sheet(rows[::-1], .09, TENT, paint=lambda i, j: j // KS % 2)
    for a, z, w, h, tilt in ((-38, 4.45, 12, .42, 6), (40, 3.95, 9, .4, -5), (100, 4.4, 9, .42, 4), (160, 4.5, 11, .42, -6), (-155, 4.1, 8, .36, 5), (-100, 4.2, 9, .42, -4)):
        put = lambda x, y, l: kilt_at(a + x * w + y * tilt * .3, z + y * h + x * tilt * .012, l)
        sheet([[put(x, y, .09) for x in (-1, 0, 1)] for y in (-1, 0, 1)], .05, "tarpD:sack")
        for k in range(3):
            for x0, y0, x1, y1 in ((-1.16, -.7 + .7 * k, -.78, -.7 + .7 * k), (1.16, -.7 + .7 * k, .78, -.7 + .7 * k), (-.7 + .7 * k, 1.2, -.7 + .7 * k, .78), (-.7 + .7 * k, -1.2, -.7 + .7 * k, -.78)):
                sweep([put(x0, y0, .1), put(x1, y1, .15)], .028, "straw:cloth", 3)
    rope([kilt_at(a, 6.24 + .04 * sin(rad(a * 3)), .12) for a in range(8, 353, 10)], .15, ROPE, .5, 6)
    f = kilt_at(0, 6.2, .2)
    for p, r, s in (((-.22, 0, .1), .2, (1.2, 1, .9)), ((.2, .02, .12), .2, (1.1, 1, .9)), ((0, -.12, -.02), .22, (1, 1, 1))):
        with at(tuple(f + Vector(p)), (20, 30, 40)):
            torus((0, 0, 0), r, .12, ROPE, n=9, k=5)
    rope([f + Vector(p) for p in ((-.1, -.08, .0), (-.06, -.2, -.3), (.0, -.24, -.55))], .1, ROPE, .5, 5)
    cord([f + Vector(p) for p in ((.3, -.05, -.05), (.44, -.12, -.35), (.5, -.16, -.62))], [.1, .09, .13], ROPE, 5)
    b = f + Vector((0, -.3, -1.72))                                               # the bell
    with at(tuple(b), (-4, 0, 0)):
        lathe([(.0, .0), (.5, .0), (.66, -.04), (.7, .03), (.66, .12), (.53, .3), (.44, .62), (.4, .88), (.28, 1.06), (.1, 1.12), (0, 1.12)], ["ink:metal", "brass:metal"] + ["brass:metal"] * 9, n=18, angle=45)
        torus((0, 0, .3), .535, .035, "gold:metal", n=18, k=4), torus((0, 0, .9), .405, .03, "gold:metal", n=18, k=4)
        torus((0, 0, 1.22), .14, .05, "brass:metal", (90, 0, 0), n=9, k=5)
        ball((0, 0, -.06), (.17, .17, .19), "gunmetal:metal", n=8)


# ---------------------------------------------------------------- the head

BIG = ((0, .096, -1.08), (0, 0, 0), 1.12)                                          # the whole head is a little larger than it was drawn up
EYE_C = (0, -1.28, 10.3)
SKULL = S.join(B((0, -.82, 9.32), (1.7, 1.2, .8)), B((0, -.62, 10.25), (1.3, 1.2, 1.1)), k=.55)
LIP_Z = lambda x: 9.3 - .16 * np.minimum(np.abs(x), 1.3) ** 2


def face_form(p):
    d = SKULL(p)
    front_ = p[:, 1] < -.9
    d = d + .1 * front_ * np.exp(-((p[:, 2] - LIP_Z(p[:, 0])) / .055) ** 2) * (np.abs(p[:, 0]) < 1.34)
    return d - .09 * front_ * np.exp(-((p[:, 2] - LIP_Z(p[:, 0]) + .2) / .14) ** 2) * np.exp(-(p[:, 0] / 1.15) ** 4)


def larger(f):
    def build():
        with at(*BIG):
            f()
    return build


def head():
    form = S.cut(S.join(face_form, lambda p: np.maximum(B((0, -1.25, 9.98), (1.06, 1.0, .9))(p), p[:, 2] - 10.1), k=.16), B(EYE_C, .9), k=.05)      # a bag under the eye
    mass(form, SKIN_, 1750, (lambda p: np.maximum(B((0, -1.9, 9.0), (1.35, .8, .36))(p), p[:, 2] - LIP_Z(p[:, 0]) + .02), LIP_), fine=100)
    y = lambda x, z: front(form, x, z)
    zs = [(x, float(LIP_Z(np.array(x)))) for x in (-1.3, -1.0, -.65, -.3, 0, .3, .65, 1.0, 1.3)]
    cord([(x, y(x, z) + .03, z) for x, z in zs], [.015] + [.05] * 7 + [.015], FRECKLE, 5)
    ball((0, y(0, 9.72) - .1, 9.72), (.44, .36, .27), ROSE, n=14)
    for s in SIDES:
        ball((s * .4, y(.4, 9.66) - .03, 9.66), (.2, .2, .17), ROSE, n=9)
        ball((s * .2, y(0, 9.5) - .3, 9.53), (.1, .08, .05), "babyD:skin", n=6)
        x = s * .86                                                             # tusks that stick up out of the lower lip
        z = float(LIP_Z(np.array(x)))
        cord([(x, y(x, z) + .1, z - .14), (x + s * .02, y(x, z) - .1, z + .14), (x - s * .03, y(x, z) - .1, z + .42), (x - s * .09, y(x, z) - .03, z + .6)], [.2, .21, .16, .05], IVORY, 9, 2)
        with at((s * 1.42, -.55, 10.28), (0, s * 12, s * 22)):                    # ears
            lathe([(0, .12), (.2, .1), (.3, .0), (.37, -.06), (.42, .02), (.4, .14), (.28, .3), (0, .36)], ["babyD:skin", "babyD:skin"] + [ROSE] * 5, (0, 0, 0), (-90, 0, 0), 14, angle=80, scale=1)
        cord([Vector((s * q[0], q[1], q[2])) for q in ((.55, -1.9, 9.95), (.78, -1.72, 9.9), (.98, -1.45, 10.0))], [.01, .03, .01], FRECKLE, 4)
    freckled(SKULL, (0, -.7, 9.9), [(-85, -38, -14, 16, 13), (38, 85, -14, 16, 13), (-150, 150, 48, 78, 12), (95, 265, -6, 46, 22)], .075, seed=8)
    for a, t, l, w in ((0, 4, .78, .13), (-62, 34, .62, .11), (62, 36, .6, .11), (-75, 62, .6, .09), (75, 64, .58, .09)):
        d, p = Vector((sin(rad(a)) * sin(rad(t)), -.15, cos(rad(t)))), Vector((sin(rad(a)) * .12, -.55, 11.28))
        out = Vector((sin(rad(a)) or -.5, 0, 0))
        cord([p, p + d * l * .5, p + d * l * .85 + out * .1, p + d * l + out * .26], [w, w * .85, w * .55, .015], "trunk:hay", 6, 2)


def eye():
    orb(EYE_C, .86, (0, 0), 0, 1.0, "gold:eye", .54, .27, 17, "ceramic:eye")
    with at((EYE_C[0], EYE_C[1] - .845, EYE_C[2]), UPRIGHT):                       # rays and a dark rim around the iris
        torus((0, 0, 0), .475, .035, "trunk:eye", n=17, k=3)
        for i in range(10):
            a = 2 * pi * i / 10
            sweep([(.27 * cos(a), .27 * sin(a), .07), (.4 * cos(a), .4 * sin(a), .035)], .018, "orange:eye", 3)


def lids():
    """The upper lid, shut. Turned back by WAKE around the middle of the eye it hangs half over it, as in the picture."""
    with at(EYE_C, (-27 + math.degrees(H.WAKE), 0, 0)):
        rows = [(.9, -.03), (.99, -.06), (1.06, .0), (1.06, .1), (1.0, .17), (.97, .32), (.85, .58), (.62, .82), (.32, .97), (0, 1.02)]
        lathe(rows, [LID_] * 9, n=26, angle=70)
        lathe([(.9, -.03), (.88, .3), (.6, .66), (0, .9)], "hatblue:skin", n=20, inside=True, angle=80)


# ---------------------------------------------------------------- arms and hands

ARM = P([(2.5, .3, 8.5), (3.25, .25, 7.75), (3.66, .15, 6.45)], [1.2, 1.16, .92], .4)
FORE = P([(3.66, .15, 6.45), (3.88, -.05, 5.85), (3.82, -.3, 4.9)], [.93, .95, .62], .3)


def sided(form, s):
    return form if s > 0 else (lambda p: form(p * np.array([-1, 1, 1], np.float32)))


def arm(s):
    form = sided(ARM, s)
    mass(form, SKIN_, 620, fine=72)
    c = (s * 3.2, .2, 7.6)
    freckled(form, c, [(s * 10, s * 170, -38, 62, 38), (s * -30, s * 15, -30, 30, 9), (s * 165, s * 215, -25, 30, 9)], .1, seed=11 + s)


def fore(s):
    form = sided(FORE, s)
    wrinkled = lambda p: form(p) + .035 * np.exp(-((p[:, 2] - 6.1) / .05) ** 2) + .03 * np.exp(-((p[:, 2] - 5.22) / .05) ** 2)
    mass(wrinkled, SKIN_, 620, fine=72)
    freckled(form, (s * 3.78, 0, 5.8), [(s * 10, s * 175, -40, 30, 20)], .085, seed=21 + s)


def hand(s):
    """Hangs with its palm towards the kilt and the thumb in front. The fingers are a little bent, as if around a house."""
    c = Vector((s * 3.86, -.35, 4.55))
    put = lambda x, y, z: tuple(c + Vector((s * x, y, z)))                          # x to the back of the hand, y along the knuckles, z down the fingers
    palm = S.join(B(put(0, 0, -.1), (.56, .74, .66)), P([put(0, .05, .42), put(0, 0, -.1)], [.6, .62], .1), k=.25)
    rows = [([put(.06, y, -.42), put(.1, y * 1.18, -.88 + d), put(-.06, y * 1.24, -1.26 + d), put(-.32, y * 1.2, -1.5 + d)], r) for y, r, d in ((-.47, .29, .06), (.02, .31, -.04), (.5, .28, .1))]
    thumb = [put(-.05, -.5, .05), put(-.2, -.92, -.18), put(-.42, -1.02, -.62)]
    form = S.join(palm, *[S.path(q, [r, r, r * .98, r * .9], .1) for q, r in rows], S.path(thumb, [.36, .33, .29], .12), k=.07)
    mass(form, SKIN_, 900, fine=92, lo=(-5.8, -3, 2), hi=(5.8, 2, 6))
    nails(form, [(Vector(q[3]), Vector((s * .75, 0, -.62))) for q, _ in rows] + [(Vector(thumb[2]), Vector((s * .1, -.8, -.45)))], .17, "coonP:skin")
    freckled(form, tuple(c), [(s * 40, s * 140, -25, 45, 8)], .07, seed=31 + s)


# ---------------------------------------------------------------- legs and boats

def leg(s):
    form = P([(s * 1.42, .1, 4.3), (s * 1.5, .1, 2.45)], [1.2, 1.16], .2)
    mass(form, SKIN_, 300, fine=52)
    freckled(form, (s * 1.5, .1, 2.9), [(-180, 180, -20, 20, 11)], .09, seed=41 + s)


BOAT = Vector((1.62, -.35, 0))


def boat_at(t, k, z, rise=.0):
    """A point on the hull: t around it from the stern (0..1), k how wide, z how high. The bow is towards -Y."""
    a = 2 * pi * t
    y = -cos(a)                                                                   # 1 is the bow
    w = 1.5 * (1 - max(0, y) ** 3.2) ** .62 * min(1, (1.0 - abs(min(0, y)) ** 7) ** .5 + .0)
    x = sin(a) / (abs(sin(a)) ** .35 + 1e-6)
    return Vector((w * x * k * (1 if y > -.97 else .0) if abs(sin(a)) > 1e-6 else 0, -y * 2.12 * (.16 * (1 - k) * -1 + 1 if False else (k * .55 + .45)), z + rise * max(0, y) ** 2 * .5 + rise * .2 * max(0, -y) ** 3))


def shin(s):
    o = Vector((s * BOAT.x, BOAT.y, 0))
    ankle = (s * 1.5, .1, 1.9)
    toes_ = [((s * (1.58 + x), -1.42 - d, 1.3), r) for x, d, r in ((-.62, -.04, .4), (-.1, .08, .37), (.36, .0, .35), (.74, -.2, .3))]
    form = S.join(P([(s * 1.5, .1, 2.5), (s * 1.5, .1, 1.3)], [1.0, 1.08], .2), B((s * 1.55, -.55, 1.25), (1.1, 1.1, .74)), S.join(*[B(p, (r, r * 1.25, r)) for p, r in toes_], k=.03), k=.16)
    form = inter(form, plane((0, 0, .66), (0, 0, -1)), k=.05)
    mass(form, SKIN_, 560, fine=72)
    nails(form, [(Vector(p), Vector((0, -.8, .62))) for p, _ in toes_], .17, "coonP:skin")
    freckled(form, (s * 1.5, .1, 2.0), [(-180, 180, -4, 24, 9)], .08, seed=51 + s)
    n = 24
    rows = [(.70, .0, 0), (.80, .36, .3), (.845, .36, .3), (.90, .74, .6), (.945, .74, .6), (.985, 1.08, 1), (1.06, 1.08, 1), (1.06, 1.3, 1), (.9, 1.3, 1), (.84, .62, .6)]
    mats = [HULL_] * 5 + [RAIL] * 3 + ["trunk:planks"]
    with at(tuple(o)):
        bm = bmesh.new()
        V = [[bm.verts.new(boat_at((i + .5) / n, k, z, .36 * q)) for i in range(n)] for k, z, q in rows]
        for j, (a, b) in enumerate(zip(V, V[1:])):
            for i in range(n):
                bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i])).material_index = {HULL_: 0, RAIL: 1}.get(mats[j], 2)
        bm.faces.new(V[0][::-1]).material_index = 0
        bm.faces.new(V[-1]).material_index = 2
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        emit(bm, [HULL_, RAIL, "trunk:planks"], 30)
    ring_ = [(s * 1.5 + 1.16 * sin(rad(a)), .1 - 1.14 * cos(rad(a)), 1.9 + .1 * cos(rad(a))) for a in range(0, 361, 20)]
    rope(ring_, .12, ROPE, .5, 5)
    rail = lambda t, k=1.1, z=1.2: tuple(o + boat_at(t, k, z, .36))
    knot = Vector((s * 1.54, -1.1, 2.08))
    over = lambda p, up=0: tuple(Vector(p) + normal(form, p) * .1 + Vector((0, 0, up)))
    for sx in SIDES:
        t = .5 - sx * .2
        low = Vector(rail(t))
        rope(curve([tuple(low + Vector((sx * .03, 0, -.75))), tuple(low + Vector((sx * .05, -.02, .02))), tuple(Vector((low.x * .62 + knot.x * .38, low.y * .8 + knot.y * .2, 1.86))), tuple(knot)], 3), .1, ROPE, .5, 5)
        back = Vector(rail(.5 - sx * .34))
        rope(curve([tuple(back + Vector((0, 0, -.12))), tuple(back + Vector((0, 0, .16))), tuple(Vector((s * 1.5 + sx * 1.0, -.5, 1.9)))], 2), .1, ROPE, .5, 5)
        torus(tuple(low + Vector((sx * .02, 0, .1))), .12, .09, ROPE, (30, 20, 40), n=8, k=5)
    ball(tuple(knot), (.24, .2, .19), ROPE, n=9)


if __name__ == "__main__":
    run({k: piece(f) for k, f in part("Cyclops", {"Body": lambda: (body(), kilt()), "Head": larger(head), "Eye": larger(eye), "Lid": larger(lids)}, {"Arm": lambda s: (arm(s), fore(s)), "Hand": hand, "Leg": leg, "Shin": shin}).items()})

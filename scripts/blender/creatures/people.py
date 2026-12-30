"""Everything that hunts on two legs. One skeleton, one set of builders, and a costume for each of them.

Every figure is made of the same pieces (Body, Head, Jaw, ArmL/R, ForeL/R, LegL/R, ShinL/R), so one set of movements in src/run/client/Rigs.luau
plays all of them. Feet on z 0, front towards -Y, arms hanging down. The joints are repeated in src/run/shared/CreatureArt.luau.
Usage: ../boss_desk/make.sh build ../creatures/people.py [names], with BOSSDESK set to the output folder.
"""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "boss_desk"))
from kit import *  # noqa: F403

HIP, KNEE, SHOULDER, ELBOW, NECK, MOUTH = (.52, 2.25), (.56, 1.2), (1.1, 3.72), (1.3, 2.8), 4.05, 4.62


def piece(build):
    def run_():
        build()
        return dict(ground=None, reach=.9, grad=.12)
    return run_


def skin(rings, mats, paint=None, n=12, caps=True, angle=38):
    """Skin over level rings of (x, y, z, half width, half depth). paint(ring, front, side) picks the material: front is 1 in front, side 1 on the left."""
    bm = bmesh.new()
    rows = [[bm.verts.new((x + w * sin(2 * pi * (i + .5) / n), y - d * cos(2 * pi * (i + .5) / n), z)) for i in range(n)] for x, y, z, w, d in rings]
    for j, (a, b) in enumerate(zip(rows, rows[1:])):
        for i in range(n):
            f = bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
            f.material_index = paint(j, cos(2 * pi * (i + 1) / n), sin(2 * pi * (i + 1) / n)) if paint else 0
    if caps:
        for row, j in ((rows[0][::-1], 0), (rows[-1], len(rows) - 2)):
            bm.faces.new(row).material_index = paint(j, 0, 0) if paint else 0
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, mats, angle)


def torso(shirt, trousers, fat=1.0, paint=None, extra=()):
    mats = [shirt, trousers, *extra]
    rows = [(1.86, .5, .4), (2.02, .82, .58), (2.3, .9, .64), (2.42, .88, .63), (2.85, .9 * fat, .64 * fat), (3.3, 1.0, .66), (3.68, 1.02, .6), (3.92, .8, .52), (4.08, .46, .42)]
    skin([(0, 0, z, w, d) for z, w, d in rows], mats, paint or (lambda j, f, s: 1 if j < 3 else 0), 14)


def belt(m="ink", buckle="gold"):
    lathe([(.9, -.09), (.95, 0), (.9, .09)], m, (0, 0, 2.37), n=14, scale=(1, .73, 1), angle=30)
    if buckle:
        box((0, -.68, 2.37), (.3, .1, .22), buckle, .03, seg=1)


def upper(s, sleeve, r=.31, end=None):
    """Upper arm. end: another material for the part below the sleeve."""
    x0, z0 = SHOULDER
    x1, z1 = ELBOW
    skin([(s * (x0 - .12), 0, z0 + .24, r * .62, r * .7), (s * x0, 0, z0 + .12, r * 1.08, r * 1.08), (s * (x0 + .06), 0, z0 - .2, r * 1.1, r * 1.05), (s * (x0 + .12), 0, z0 - .5, r, r), (s * x1, 0, z1 - .04, r * .92, r * .92), (s * x1, 0, z1 - .14, r * .6, r * .6)],
         [sleeve, end or sleeve], lambda j, f, q: 1 if end and j >= 2 else 0, 9)


def fore(s, sleeve, hand, r=.27, cuff=None, claws=None, big=1.0):
    x, z = ELBOW[0], ELBOW[1]
    skin([(s * x, 0, z + .16, r * .6, r * .6), (s * x, 0, z + .04, r * 1.04, r * 1.04), (s * (x + .03), -.03, z - .4, r * 1.02, r * 1.02), (s * (x + .04), -.06, z - .8, r * .86, r * .86)], sleeve, None, 9)
    if cuff:
        lathe([(r * .86, -.09), (r * 1.12, 0), (r * .86, .09)], cuff, (s * (x + .04), -.06, z - .78), n=9)
    with at((s * (x + .04), -.08, z - 1.02), (0, s * 4, 0), big):
        ball((0, 0, 0), (.25, .3, .3), hand, n=8)
        for k in (-1, 0, 1):
            sweep([(0, k * .15, -.16), (s * .02, k * .17, -.38), (s * -.05, k * .17, -.56)], [.1, .1, .07], hand, 6)
            if claws:
                lathe([(.06, 0), (0, .22)], claws, (s * -.05, k * .17, -.54), (180, s * 12, 0), 5)
        sweep([(s * -.1, -.2, .04), (s * -.16, -.36, -.12), (s * -.14, -.4, -.3)], [.1, .095, .06], hand, 6)


def thigh(s, m, r=.4):
    skin([(s * .44, 0, 2.42, r * .8, r * .95), (s * HIP[0], 0, 2.2, r * 1.06, r * 1.12), (s * .54, 0, 1.7, r, r * 1.02), (s * KNEE[0], 0, 1.22, r * .86, r * .88), (s * KNEE[0], 0, 1.08, r * .6, r * .6)], m, None, 10)


def shin(s, m, shoe="ink", r=.33, sole="rubber", bare=None, big=1.0, end=None):
    x = KNEE[0]
    skin([(s * x, 0, 1.36, r * .6, r * .6), (s * x, 0, 1.24, r * 1.04, r * 1.04), (s * x, .02, .8, r, r), (s * x, .04, .42, r * .98, r * 1.02), (s * x, .05, .22, r * .8, r * .86)], [m, end or m], lambda j, f, q: 1 if j >= 2 else 0, 9)
    with at((s * x, .02, 0), (0, 0, s * 7), big):
        if bare:
            skin([(0, -.18, 0, .3, .56), (0, -.18, .16, .33, .6), (0, -.02, .34, .24, .34)], bare, None, 10)
            for k in range(4):
                ball((s * (.22 - k * .14), -.76 + abs(k - .6) * .05, .1), (.09 + .03 * (k == 3), .12, .1), bare, n=6)
        else:
            skin([(0, -.2, .0, .33, .66), (0, -.2, .12, .34, .67)], sole, None, 12)
            skin([(0, -.2, .1, .32, .64), (0, -.2, .24, .33, .64), (0, -.1, .4, .28, .46), (0, .06, .5, .25, .29)], shoe, None, 12)


def neck(m, low=3.95, high=4.5):
    skin([(0, .1, low, .36, .34), (0, .08, high, .36, .34)], m, None, 9)


def skull(m, wide=1.0, high=1.0, paint=None, extra=(), n=14, tall=()):
    rows = [(MOUTH - .1, .5, .5), (MOUTH, .8, .8), (4.9, .92, .9), (5.25, .94, .92), (5.6, .82, .82), (5.86, .5, .52), (5.95, .2, .2)]
    skin([(0, 0, MOUTH + (z - MOUTH) * high, w * wide, d) for z, w, d in rows], [m, *extra], paint, n)
    skin([(0, -.06, MOUTH - .13, .66 * wide, .66), (0, -.06, MOUTH - .09, .7 * wide, .72)], "darkred", None, n)        # the roof of the mouth


def chin(m, wide=1.0, tongue=True, low=4.06):
    skin([(0, -.1, low, .36 * wide, .36), (0, -.08, low + .1, .62 * wide, .6), (0, -.03, 4.36, .8 * wide, .8), (0, 0, MOUTH - .03, .84 * wide, .84)], m, None, 14)
    skin([(0, -.05, MOUTH - .05, .66 * wide, .68), (0, -.05, MOUTH - .015, .62 * wide, .64)], "darkred", None, 14)
    if tongue:
        ball((0, -.32, MOUTH - .01), (.3 * wide, .38, .08), "pink", n=8)


def teeth(up, spots, m="cream", wide=1.0, r=.83):
    """Teeth along the edge of the mouth: (degrees from the front, half width, length)."""
    for a, w, h in spots:
        with at((r * wide * sin(rad(a)), -r * cos(rad(a)) + (.02 if up else 0), MOUTH - .06 if up else MOUTH - .06), (0, 0, a)):
            box((0, .1, -h / 2 if up else h / 2), (w * 2, .13, h), m, .035, seg=1)


def eye(x, z, r, pupil=.42, white="snow", m="ink", look=(0, 0), turn=16, y=-.8, flat=.5):
    s = 1 if x > 0 else -1
    with at((x, y, z), (0, 0, s * turn)):
        ball((0, 0, 0), (r, r * flat, r), white, n=10)
        ball((look[0] * r, -r * flat * .72, look[1] * r), (r * pupil, r * flat * .42, r * pupil), m, n=8)


def lid(x, z, r, m, drop=.0, tilt=0, turn=16, y=-.8, flat=.5):
    """Half a shell over an eye. drop 0 is wide open, 1 is shut."""
    s = 1 if x > 0 else -1
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=10, v_segments=8, radius=1)
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.co.z < -.02], context="VERTS")
    with at((x, y, z), (0, 0, s * turn)):
        with at((0, .02, 0), (62 * drop - 28, s * tilt, 0), (r * 1.14, r * flat * 1.35, r * 1.14)):
            emit(bm, m, 40)


def badge(c, rot=(0, 0, 0), m="white", band="red"):
    with at(c, rot):
        box((0, 0, 0), (.4, .05, .52), m, .02, seg=1)
        box((0, -.03, .17), (.4, .03, .13), band, 0)
        box((-.08, -.03, -.04), (.16, .03, .18), "ink", 0)
        for k in range(2):
            box((.0, -.03, -.17 - k * .07), (.28, .02, .025), "charcoal", 0)


def tie(m, c=(0, -.62, 3.72), rot=(-6, 0, 0), long=1.15, w=.2):
    with at(c, rot):
        plate([(-.14, .12), (.14, .12), (.1, -.1), (-.1, -.1)], .13, m, (0, 0, 0), UPRIGHT, .03, 1)
        plate([(-.09, -.09), (.09, -.09), (w, -long + .2), (0, -long), (-w, -long + .2)], .07, m, (0, 0, 0), UPRIGHT, .02, 1)


def collar(m, y=-.3):
    for s in (-1, 1):
        with at((s * .24, y - .16, 3.95), (18, 0, s * 24)):
            plate([(-.22, .14), (.22, .14), (s * -.1, -.2)], .08, m, (0, 0, 0), UPRIGHT, .02, 1)


# ---------------------------------------------------------------- the zombie: died at its desk, still at work

ROT = "rot"


def zombie_body():
    r = random.Random(4)
    torso("white", "navy", 1.05, lambda j, f, s: 1 if j < 3 else (2 if (j == 4 and s > .75) or (j == 3 and s < -.8 and f > 0) else 0), (ROT,))
    belt("woodD", "steel")
    collar("white")
    tie("red", (.05, -.6, 3.72), (-8, 9, 0), 1.25)
    for x, z, a in ((-.62, 2.52, 20), (-.2, 2.48, -8), (.5, 2.5, 14)):                                   # shirt tails out
        with at((x, -.6, z), (6, a, x * 40)):
            plate([(-.22, .1), (.22, .1), (.16, -.3), (-.1, -.42)], .07, "white", (0, 0, 0), UPRIGHT, .01, 1)
    ball((.45, -.6, 3.05), (.24, .06, .2), "coffee", (0, 0, 30), 8)                                          # its last coffee
    ball((.56, -.6, 2.78), (.1, .05, .15), "coffee", (0, 0, 34), 7)
    badge((-.5, -.71, 3.08), (-4, -8, -28))
    sweep([(-.3, -.42, 3.98), (-.44, -.66, 3.62), (-.5, -.72, 3.34)], .03, "blue", 5)
    neck(ROT)


def zombie_head():
    skull(ROT, 1.0, 1.0, lambda j, f, s: 1 if (j == 3 and s > .3 and f < .3) or (j == 2 and s < -.8) else 0, ("moss",))
    teeth(True, ((-46, .09, .2), (-20, .1, .16), (6, .11, .26), (38, .08, .14)))
    eye(.42, 5.12, .34, .3, "noteY", look=(-.1, -.1), y=-.72)
    eye(-.4, 5.06, .24, .45, "noteY", look=(.1, .1), y=-.76)
    lid(-.4, 5.06, .24, "moss", .55, 10, y=-.76)
    lid(.42, 5.12, .34, "moss", .12, -14, y=-.72)
    ball((.02, -.9, 4.86), (.15, .14, .12), ROT, n=7)
    for s in (-1, 1):
        ball((s * .95, .02, 4.98), (.1, .2, .26), ROT, (0, s * 14, 0), 7)
    # what is left of a neat haircut
    for x, y, z, a, b, h in ((-.5, -.42, 5.72, -30, -26, .5), (-.18, -.5, 5.86, -38, -10, .62), (.14, -.3, 5.94, -20, 8, .46), (-.4, .1, 5.84, 10, -28, .52), (.06, .2, 5.92, 24, 4, .5), (.42, .3, 5.72, 34, 32, .5), (-.6, .42, 5.5, 44, -40, .42), (-.1, .6, 5.62, 60, -6, .5)):
        lathe([(.2, 0), (.17, h * .4), (0, h)], "bark", (x, y, z - .1), (a, b, 0), 5)
    skin([(-.08, .22, 5.58, .84, .7), (-.08, .2, 5.82, .6, .52), (-.06, .16, 5.96, .3, .26)], "bark", None, 11)
    with at((.5, -.3, 5.66), (-24, 36, 0)):                                                                    # a sticky note nobody told it about
        box((0, 0, .06), (.42, .42, .03), "noteP", 0), box((0, -.05, .085), (.26, .03, .02), "ink", 0), box((0, .06, .085), (.26, .03, .02), "ink", 0)


def zombie_jaw():
    chin(ROT)
    teeth(False, ((-34, .1, .2), (-10, .09, .28), (18, .1, .16), (44, .09, .22)))


def ragged(s, z, r, m, n=9, x=0):
    """A torn hem: teeth of cloth around an arm or a leg."""
    for i in range(n):
        a = 360 / n * i
        with at((x + r * sin(rad(a)), -r * cos(rad(a)), z), (0, 0, a)):
            plate([(-.13, .06), (.13, .06), (.02 + .05 * (i % 3 - 1), -.16 - .07 * (i % 2))], .04, m, (0, .02, 0), UPRIGHT, 0)


def zombie():  # the one in the game is in crowd.py
    Z = "Zombie"

    def arm(s):
        def f():
            upper(s, "white", .32, ROT if s > 0 else None)
            if s > 0:
                ragged(s, 3.42, .33, "white", 8, s * 1.18)
        return f

    def low(s):
        def f():
            fore(s, ROT, ROT, .25, claws="stoneD", big=1.12)
            if s < 0:
                ragged(s, 2.62, .27, "white", 8, s * 1.31)
            else:
                lathe([(.23, -.08), (.27, 0), (.23, .08)], "gold", (s * 1.34, -.05, 2.08), n=9), ball((s * 1.34, -.32, 2.08), (.13, .05, .13), "snow", n=8)      # still wears its watch
        return f

    def foot(s):
        def f():
            if s > 0:
                shin(s, "navy", "woodD")
            else:
                shin(s, ROT, r=.29, bare=ROT)
                ragged(s, 1.02, .33, "navy", 8, s * .56), lathe([(.3, 0), (.36, .12), (.36, .34)], "navy", (s * .56, 0, .98), n=9)
        return f
    return {Z + "Body": zombie_body, Z + "Head": zombie_head, Z + "Jaw": zombie_jaw, Z + "ArmL": arm(1), Z + "ArmR": arm(-1), Z + "ForeL": low(1), Z + "ForeR": low(-1),
            Z + "LegL": lambda: thigh(1, "navy"), Z + "LegR": lambda: thigh(-1, "navy"), Z + "ShinL": foot(1), Z + "ShinR": foot(-1)}


# ---------------------------------------------------------------- the statue: our founder. Nobody ever saw it move.

STONE, DARK, MOSS = "stone", "stoneD", "moss"


def statue_body():
    torso(STONE, DARK, 1.22, lambda j, f, s: 2 if (j == 6 and s > .5) or (j == 5 and s > .8 and f < 0) else (1 if j < 2 else 0), (MOSS,))
    skin([(0, .02, 1.6, .98, .74), (0, .02, 1.72, 1.02, .78), (0, 0, 2.35, 1.0, .76), (0, 0, 2.75, 1.1, .8)], STONE, None, 14)                       # skirts of the coat
    for s in (-1, 1):
        with at((s * .3, -.66, 3.36), (-5, 0, s * 12)):                                                                                              # lapels
            plate([(-.1 * s, .5), (.26 * s, .42), (.34 * s, .1), (-.18 * s, -.62)][::s], .12, DARK, (0, 0, 0), UPRIGHT, .03, 1)
        ball((s * .98, 0, 3.86), (.34, .4, .16), STONE, (0, s * 16, 0), 9)
    tie(DARK, (0, -.6, 3.76), (-7, 0, 0), .9, .16)
    collar(STONE)
    for z in (2.5, 2.05):
        ball((.0, -.8, z), (.09, .06, .09), "brass", n=7)
    plate([(-.36, -.13), (.36, -.13), (.36, .13), (-.36, .13)], .06, "brass", (-.52, -.72, 2.98), (84, 0, -22), .02, 1)
    sweep([(.34, -.86, 2.42), (.5, -.84, 2.62), (.42, -.88, 2.86), (.62, -.76, 3.1)], .022, "ink", 3)                                                # a crack or two
    neck(STONE)


def statue_head():
    skull(STONE, .96, 1.0, lambda j, f, s: 1 if (j == 4 and s < -.2 and f < .4) else 0, (MOSS,))
    teeth(True, [(a, .1, .3) for a in (-50, -30, -10, 10, 30, 50)], DARK, .92)
    for s in (-1, 1):                                                                                                                                # eyes without pupils
        ball((s * .38, -.72, 5.1), (.25, .16, .2), "ink", n=9), ball((s * .38, -.77, 5.08), (.18, .12, .14), "ceramic", n=9)
        with at((s * .4, -.86, 5.36), (0, s * -16, s * 14)):
            box((0, 0, 0), (.52, .2, .14), DARK, .04, seg=1)
        ball((s * .94, .02, 4.98), (.1, .2, .27), STONE, n=7)
        sweep([(s * .06, -.94, 4.72), (s * .34, -.98, 4.66), (s * .6, -.88, 4.72), (s * .74, -.74, 4.9)], [.13, .15, .1, .03], DARK, 6)                    # a proud moustache
    loft([[(-.09, -.86, 5.2), (.09, -.86, 5.2), (.09, -.8, 5.2), (-.09, -.8, 5.2)], [(-.17, -1.08, 4.84), (.17, -1.08, 4.84), (.17, -.8, 4.84), (-.17, -.8, 4.84)]], STONE)
    with at((0, .04, 5.62), (-6, 0, 0)):                                                                                                             # top hat
        lathe([(0, .02), (1.12, .02), (1.2, .09), (1.12, .16), (.74, .18), (.7, .3), (.76, 1.18), (.68, 1.26), (0, 1.26)], STONE, n=16)
        lathe([(.72, .2), (.77, .24), (.77, .4), (.73, .44)], DARK, n=16)
        ball((.5, .3, 1.22), (.34, .26, .1), MOSS, n=8), ball((-.96, -.2, .15), (.24, .2, .07), MOSS, n=7)
    with at((-.2, .3, 6.92), (0, 0, 20)):                                                                                                            # and a pigeon that noticed nothing
        ball((0, 0, .16), (.17, .26, .17), "glazeL", n=8), ball((0, -.2, .36), (.11, .12, .12), "glaze", n=7)
        lathe([(.04, 0), (0, .12)], "orange", (0, -.3, .35), (90, 0, 0), 5), box((0, .3, .18), (.14, .26, .05), "glaze", .02, seg=1)


def statue():
    S = "Statue"

    def low(s):
        def f():
            fore(s, STONE, STONE, .31, DARK, big=1.12)
            if s < 0:                                                                                                                                # a briefcase of solid stone
                with at((s * 1.34, -.06, 1.02), (0, 0, 0)):
                    box((0, 0, -.16), (.42, 1.36, .92), DARK, .07), box((0, 0, .12), (.46, 1.4, .08), STONE, .02, seg=1)
                    sweep([(0, -.24, .3), (0, -.22, .48), (0, .22, .48), (0, .24, .3)], .06, STONE, 6)
                    box((s * .22, 0, .1), (.06, .26, .2), "brass", .02, seg=1)
        return f
    return {S + "Body": statue_body, S + "Head": statue_head, S + "Jaw": lambda: (chin(STONE, .96, False), teeth(False, [(a, .1, .26) for a in (-46, -23, 0, 23, 46)], DARK, .92)),
            S + "ArmL": lambda: upper(1, STONE, .36), S + "ArmR": lambda: upper(-1, STONE, .36), S + "ForeL": low(1), S + "ForeR": low(-1),
            S + "LegL": lambda: thigh(1, DARK), S + "LegR": lambda: thigh(-1, DARK), S + "ShinL": lambda: shin(1, DARK, STONE, .34, STONE), S + "ShinR": lambda: shin(-1, DARK, STONE, .34, MOSS)}


# ---------------------------------------------------------------- the clown: comes with every birthday, invited or not

def clown_body():
    torso("yellow", "violet", 1.3, lambda j, f, s: 1 if s < 0 else 0)
    skin([(0, 0, 1.92, .8, .62), (0, 0, 2.15, 1.1, .84), (0, 0, 2.6, 1.16, .9), (0, 0, 3.05, 1.06, .78)], ["yellow", "violet"], lambda j, f, s: 1 if s < 0 else 0, 16)
    for z, y in ((3.25, -.74), (2.75, -.9), (2.25, -.86)):
        ball((0, y, z), .17, "red", n=8)
    for x, y, z, c in ((.62, -.62, 2.9, "teal"), (.8, -.34, 2.35, "teal"), (.45, -.62, 3.45, "teal"), (-.62, -.62, 2.9, "orange"), (-.8, -.34, 2.35, "orange"), (-.45, -.62, 3.45, "orange")):
        ball((x, y, z), (.17, .1, .17), c, (0, 0, x * 60), 8)
    for k, (r, z, c) in enumerate(((1.12, 3.86, "white"), (.92, 4.04, "red"))):                          # two ruffs
        bm = bmesh.new()
        n = 28
        rim = [bm.verts.new((r * sin(2 * pi * i / n), -r * .9 * cos(2 * pi * i / n), z + (.13 if i % 2 else -.09))) for i in range(n)]
        up = [bm.verts.new((.4 * sin(2 * pi * i / n), -.4 * cos(2 * pi * i / n), z + .12)) for i in range(n)]
        dn = [bm.verts.new((.4 * sin(2 * pi * i / n), -.4 * cos(2 * pi * i / n), z - .1)) for i in range(n)]
        for i in range(n):
            j = (i + 1) % n
            bm.faces.new((rim[i], rim[j], up[j], up[i])), bm.faces.new((rim[j], rim[i], dn[i], dn[j]))
        emit(bm, c, 1, flat=True)
    neck("white")


def clown_head():
    skull("white", 1.04, 1.0)
    teeth(True, [(a, .115, .26) for a in (-54, -36, -18, 0, 18, 36, 54)], "cream", 1.02)
    for s in (-1, 1):
        ball((s * .4, -.68, 5.14), (.36, .26, .46), "glazeL" if s > 0 else "pink", (0, s * 10, s * 16), 10)
        eye(s * .4, 5.12, .28, .4, "noteY", look=(-s * .15, -.05), y=-.84)
        sweep([(s * .62, -.74, 4.66), (s * .84, -.52, 4.86), (s * .9, -.36, 5.02)], [.09, .07, .02], "red", 6)                                                      # the smile goes on
        with at((s * .42, -.88, 5.62), (0, s * -24, s * 16)):
            box((0, 0, 0), (.46, .14, .1), "ink", .03, seg=1)
        for x, y, z, r in ((.98, .0, 5.2, .42), (1.18, .1, 5.55, .4), (.92, .3, 5.72, .4), (1.02, .42, 5.12, .36), (1.34, .1, 5.2, .32)):
            ico((s * x, y, z), r, "orange", 1, .12, .9, flat=True, seed=int(r * 90 + s))
    ball((0, -1.02, 4.96), .23, "red", n=10)
    with at((.18, -.05, 5.86), (-10, 16, 0)):                                                                                                                       # a hat two sizes too small
        lathe([(.42, 0), (.44, .06), (0, 1.0)], ["teal", "teal"], n=10), ball((0, 0, 1.02), .15, "yellow", n=8)
        for a, z in ((20, .3), (150, .34), (270, .26), (80, .6), (215, .62)):
            q = .43 * (1 - z / 1.0) + .02
            ball((q * sin(rad(a)), -q * cos(rad(a)), z), .07, "yellow", n=6)


def clown():
    K = "Clown"
    suit = {1: "yellow", -1: "violet"}

    def low(s):
        def f():
            fore(s, suit[s], "white", .29, big=1.24)
            for r, z, c in ((.44, 2.06, "red"),):
                lathe([(.24, -.08), (r, -.02), (r, .06), (.24, .1)], c, (s * 1.34, -.05, z), n=12)
        return f

    def foot(s):
        def f():
            x = KNEE[0]
            shin(s, suit[s], "red", .36, "white", big=1.0)
            with at((s * x, -.5, 0), (0, 0, s * 12)):
                skin([(0, -.3, 0, .44, .72), (0, -.3, .1, .46, .74)], "white", None, 12), ball((0, -.42, .26), (.46, .62, .34), "red", n=10)
                ball((0, -.1, .52), .14, "yellow", n=7)
            lathe([(.3, -.08), (.46, -.02), (.46, .06), (.3, .1)], suit[-s], (s * x, .03, .5), n=12)
        return f

    def box_():
        """The present it waits in. Two studs of cardboard, and a bow."""
        for x, d in ((0, 0),):
            box((0, 0, 1.25), (3.0, 3.0, 2.5), "red", .08)
        for a in (0, 90):
            with at((0, 0, 0), (0, 0, a)):
                box((0, 0, 1.25), (.5, 3.06, 2.52), "yellow", .04, seg=1)
        with at((0, -1.56, 1.7), (0, -14, 0)):
            box((.62, 0, -.3), (.8, .06, .5), "cream", .03, seg=1), box((.62, -.04, -.24), (.5, .02, .05), "ink", 0), box((.56, -.04, -.38), (.38, .02, .05), "ink", 0)

    def lid_():
        box((0, 0, 2.62), (3.24, 3.24, .42), "red", .08)
        for a in (0, 90):
            with at((0, 0, 0), (0, 0, a)):
                box((0, 0, 2.62), (.52, 3.3, .46), "yellow", .04, seg=1)
        for a in (30, 150, 270):
            with at((0, 0, 2.84), (0, 0, a)):
                sweep([(0, 0, 0), (0, -.5, .5), (0, -.95, .46), (0, -.8, .08), (0, 0, .02)], .16, "yellow", 6)
        ball((0, 0, 2.98), .26, "yellow", n=8)
    return {K + "Body": clown_body, K + "Head": clown_head, K + "Jaw": lambda: (chin("white", 1.04), teeth(False, [(a, .115, .2) for a in (-46, -28, -9, 9, 28, 46)], "cream", 1.0)),
            K + "ArmL": lambda: upper(1, "yellow", .37), K + "ArmR": lambda: upper(-1, "violet", .37), K + "ForeL": low(1), K + "ForeR": low(-1),
            K + "LegL": lambda: thigh(1, "violet", .46), K + "LegR": lambda: thigh(-1, "yellow", .46), K + "ShinL": foot(1), K + "ShinR": foot(-1), K + "Box": box_, K + "Lid": lid_}


if __name__ == "__main__":
    run({name: piece(build) for who in (statue, clown) for name, build in who().items()})

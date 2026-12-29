"""Animals to catch, next to the cat and the chicken: a dog, a pig, a cow, a rabbit, a monkey, a capybara, a duck and a penguin.

The ones on four legs have the cat's joints and move like it, the birds have the chicken's (see src/run/shared/PetArt.luau). Everybody here
works in the office, so everybody wears something. Feet on z 0, front towards -Y.
Usage: ../boss_desk/make.sh build ../creatures/pets.py [names], with BOSSDESK set to the output folder.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from people import *  # noqa: F403

UPRIGHT = (90, 0, 0)


def coat(rings, mats, paint=None, n=16, angle=36):
    """Skin over rings of (centre, half width, half height, tilt back). paint(ring, up, side) picks the material: up is 1 on top and -1 below."""
    bm = bmesh.new()
    rows = []
    for (x, y, z), w, h, tilt in rings:
        a = rad(tilt)
        rows.append([bm.verts.new((x + w * sin(2 * pi * (i + .5) / n), y + h * cos(2 * pi * (i + .5) / n) * sin(a), z + h * cos(2 * pi * (i + .5) / n) * cos(a))) for i in range(n)])
    paint = paint or (lambda j, up, side: 0)
    for j, (a, b) in enumerate(zip(rows, rows[1:])):
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i])).material_index = paint(j, cos(2 * pi * (i + 1) / n), sin(2 * pi * (i + 1) / n))
    bm.faces.new(rows[0][::-1]).material_index = paint(0, 0, 0)
    bm.faces.new(rows[-1]).material_index = paint(len(rows) - 2, 0, 0)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, mats, angle)


SIDE = [(2.3, .42, .46), (2.12, .92, .95), (1.72, 1.24, 1.2), (1.2, 1.4, 1.3), (.6, 1.44, 1.32), (0, 1.4, 1.28), (-.55, 1.34, 1.24), (-1.05, 1.2, 1.14), (-1.48, .92, .94), (-1.75, .5, .58)]


def barrel(mats, paint=None, wide=1.0, high=1.0, long=1.0, z=1.95, n=16):
    """From rump to chest."""
    coat([((0, y * long, z), w * wide, h * high, -12 * (y < 1.5)) for y, w, h in SIDE], mats, paint, n)


def face(eye, r=.3, brow=None, turn=16, white="snow"):
    x, y, z = eye
    for s in (-1, 1):
        with at((s * x, y, z), (0, 0, s * turn)):
            ball((0, 0, 0), (r, r * .72, r * 1.06), white, n=11), ball((s * -.12 * r, -r * .6, -.04), (r * .48, r * .28, r * .54), "ink", n=8), ball((s * -.12 * r - .05, -r * .84, .07), (.05, .03, .055), "snow", n=5)
            if brow:
                box((0, -.06, r * 1.36), (r * 2, .16, .13), brow, .03, (0, s * -10, 0), 1)


def lids(eye, fur, r=.3, turn=16):
    def build():
        for s in (-1, 1):
            with at((s * eye[0], eye[1], eye[2]), (0, 0, s * turn)):
                bm = bmesh.new()
                bmesh.ops.create_uvsphere(bm, u_segments=9, v_segments=8, radius=1)
                bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.co.z < -.02], context="VERTS")
                with at((0, 0, 0), (12, 0, 0), (r * 1.12, r * .86, r * 1.18)):
                    emit(bm, fur, 40)
    return build


def paw(s, front, fur, foot, r=.5, x=None, y=None, top=2.0, toes=3, paint=None, mats=()):
    """A leg like the cat's. toes: 0 makes a hoof."""
    def build():
        px, py = s * (x or (.86 if front else .92)), y if y is not None else (-1.02 if front else 1.4)
        k = top / 2.0
        rows = [((px - s * .08, py + .1, 1.96 * k), r, r * 1.2), ((px, py + .06, 1.5 * k), r * 1.06, r * 1.22), ((px, py + .02, 1.1 * k), r * .96, r * 1.02), ((px, py, .7 * k), r * .88, r * .9), ((px, py - .02, .4 * k), r * .84, r * .86)]
        coat([(c, w, d, 90) for c, w, d in rows], [fur, *mats], paint, 10)
        if toes:
            lathe([(r * .86, .46 * k), (r * 1.0, .28 * k), (r * 1.04, .1), (r * .96, 0)][::-1], foot, (px, py - .06, 0), n=10, angle=30, scale=(1, 1.12, 1))
            for t in range(toes):
                ball((px + (t - (toes - 1) / 2) * r * .54, py - r * 1.05, .18), (r * .38, r * .46, r * .38), foot, n=7)
        else:
            lathe([(r * .86, .5 * k), (r * .98, .36 * k), (r * 1.08, .04), (r * 1.0, 0)][::-1], foot, (px, py - .02, 0), n=10, angle=30, scale=(1, 1.1, 1))
            box((px, py - r * 1.1, .2 * k), (.06, .12, .34 * k), "ink", 0)
    return build


def four(name, fur, foot, **k):
    front, back = k.pop("front", None), k.pop("back", None)
    return {name + "PawFL": paw(1, True, fur, foot, y=front, **k), name + "PawFR": paw(-1, True, fur, foot, y=front, **k), name + "PawBL": paw(1, False, fur, foot, y=back, **k), name + "PawBR": paw(-1, False, fur, foot, y=back, **k)}


def collar(m, y, z, r, tilt=52, thick=.12, scale=(1, .95, 1)):
    lathe([(r - .08, -thick), (r, 0), (r - .08, thick)], m, (0, y, z), (tilt, 0, 0), 16, angle=30, scale=scale)


# ---------------------------------------------------------------- the dog: head of reception, loves everybody

GOLD, PALE = "woodL", "cream"
DOG_EYE = (.46, -2.3, 3.45)


def dog_body():
    barrel([GOLD, PALE], lambda j, up, x: 1 if up < -.45 or (j >= 7 and up < .35) else 0, .92, .92, 1.0, 1.98)
    collar("red", -1.12, 2.62, 1.06)
    with at((0, -1.98, 2.0), (82, 0, 0)):                                       # its badge says GOOD
        cyl((0, 0, 0), .42, .1, "gold", b=.03, n=14)
        text("GOOD", (0, 0, .06), .22, "ink", (0, 0, 0), .02)
    sweep([(0, -1.72, 2.34), (0, -1.96, 2.24)], .06, "steel", 5)


def dog_head():
    rows = [(-1.0, .6, .58), (-1.2, .96, .86), (-1.6, 1.12, .98), (-2.0, 1.06, .92), (-2.3, .82, .72), (-2.42, .5, .5)]
    coat([((0, y, 3.24), w, h, -6) for y, w, h in rows], [GOLD, PALE], lambda j, up, x: 1 if j >= 3 and abs(x) < .4 and up > -.2 else 0)
    coat([((0, -2.1, 2.92), .62, .5, 0), ((0, -2.5, 2.9), .66, .5, 0), ((0, -2.86, 2.92), .56, .42, 0), ((0, -3.02, 2.95), .3, .26, 0)], [PALE], None, 12)          # muzzle
    ball((0, -3.02, 3.2), (.27, .2, .19), "ink", n=9)
    sweep(curve([(-.4, -2.9, 2.72), (-.2, -3.0, 2.62), (0, -3.02, 2.74), (.2, -3.0, 2.62), (.4, -2.9, 2.72)], 2), .035, "ink", 4)
    skin([(.06, -2.72, 2.62, .24, .2), (.08, -2.86, 2.46, .27, .14), (.1, -2.9, 2.16, .25, .1), (.1, -2.86, 2.0, .14, .06)], "pink", None, 9)                               # tongue, always out
    face(DOG_EYE, .3, "woodM")
    for s in (-1, 1):                                                                                                                                                         # ears that flop
        coat([((s * .78, -1.42, 4.06), .2, .42, 90), ((s * 1.18, -1.46, 3.94), .2, .5, 90), ((s * 1.42, -1.5, 3.4), .17, .52, 90), ((s * 1.44, -1.52, 2.8), .13, .44, 90), ((s * 1.36, -1.52, 2.56), .07, .24, 90)], ["woodM"], None, 9)


def dog_tail():
    coat([((0, 1.96, 2.5), .26, .26, 40), ((0, 2.34, 2.9), .34, .34, 40), ((0, 2.62, 3.4), .38, .38, 60), ((0, 2.7, 3.9), .34, .34, 80)], [GOLD], None, 9)


def dog_tip():
    coat([((0, 2.7, 3.86), .34, .34, 84), ((0, 2.62, 4.3), .3, .3, 100), ((0, 2.44, 4.66), .18, .18, 120), ((0, 2.32, 4.82), .06, .06, 120)], [PALE], None, 9)


# ---------------------------------------------------------------- the pig: canteen quality control

PIG_EYE = (.52, -2.34, 3.0)


def pig_body():
    barrel(["pink"], None, 1.06, 1.08, .95, 1.98)
    with at((0, -1.35, 2.05), (0, 0, 0)):                                               # a napkin
        collar("white", 0, .3, 1.24, 60, .14)
        plate([(-.95, .5), (.95, .5), (.5, -.5), (0, -1.05), (-.5, -.5)], .08, "white", (0, -.62, .1), (76, 0, 0), .03, 1)
        for k in range(3):
            for j in range(3 - k):
                box(((j - (2 - k) / 2) * .46, -.76 - .03 * k, .3 - k * .36), (.2, .05, .2), "red", 0, (-14, 0, 0))


def pig_head():
    rows = [(-1.0, .7, .7), (-1.2, 1.1, 1.0), (-1.65, 1.26, 1.1), (-2.05, 1.16, 1.0), (-2.4, .84, .76), (-2.5, .5, .5)]
    coat([((0, y, 2.86), w, h, -6) for y, w, h in rows], ["pink"])
    coat([((0, -2.3, 2.62), .56, .48, 0), ((0, -2.72, 2.62), .6, .5, 0), ((0, -2.82, 2.62), .5, .42, 0)], ["noteP"], None, 14)
    for s in (-1, 1):
        ball((s * .2, -2.82, 2.64), (.09, .05, .16), "darkred", n=7)
        with at((s * .78, -1.5, 3.8), (-34, s * 20, s * -10)):
            loft([[(-.44, .14, -.1), (.44, .14, -.1), (.44, -.14, -.1), (-.44, -.14, -.1)], [(-.3, -.1, .42), (.3, -.1, .42), (.3, -.24, .4), (-.3, -.24, .4)], [(-.04, -.42, .68), (.04, -.42, .68), (.04, -.5, .62), (-.04, -.5, .62)]], "pink", 30)
        ball((s * .92, -2.18, 2.5), (.2, .12, .14), "noteP", n=8)
    sweep(curve([(-.4, -2.46, 2.1), (0, -2.6, 2.0), (.4, -2.46, 2.1)], 3), .035, "darkred", 4)
    face(PIG_EYE, .25, None, 18)
    with at((0, -1.75, 4.02), (-6, 0, 0)):                                                                                                                              # a paper hat
        loft([[(-.62, -.42, 0), (.62, -.42, 0), (.62, .42, 0), (-.62, .42, 0)], [(-.7, -.3, .36), (.7, -.3, .36), (.7, .3, .36), (-.7, .3, .36)], [(-.5, -.03, .66), (.5, -.03, .66), (.5, .03, .66), (-.5, .03, .66)]], "white", 20)
        box((0, -.41, .14), (1.3, .05, .16), "red", 0, (-14, 0, 0))


def pig_tail():
    pts = [(.3 * sin(t * 1.9) * min(1, t), 2.05 + t * .22, 2.5 + .3 * cos(t * 1.9) * min(1, t)) for t in [i * .34 for i in range(13)]]
    sweep(pts, [.14, .14, .14, .135, .13, .13, .12, .12, .11, .1, .09, .08, .05], "noteP", 7)


# ---------------------------------------------------------------- the cow: human resources

COW_EYE = (.62, -2.42, 3.7)


def cow_paint(j, up, x):
    return 1 if (j in (1, 2, 3) and .1 < x and up > -.1) or (j in (4, 5) and x < -.1 and up > .1) or (j in (6, 7) and x > .4 and up > -.2) else (2 if up < -.7 and j in (1, 2, 3) else 0)


def cow_body():
    barrel(["ceramic", "charcoal", "noteP"], cow_paint, 1.04, 1.02, 1.08, 2.25, 18)
    collar("orange", -1.25, 2.92, 1.12)
    with at((0, -2.1, 2.05)):                                                                                                                                                # the bell
        lathe([(0, .3), (.14, .3), (.24, .16), (.3, -.18), (.42, -.3), (.36, -.34), (0, -.26)], "gold", n=12), ball((0, 0, -.38), .1, "ink", n=7)
    for s in (-1, 1):
        ball((s * .2, .95, .88), (.12, .12, .2), "noteP", n=7)
    ball((0, .95, 1.06), (.6, .6, .36), "noteP", n=11)


def cow_head():
    rows = [(-1.05, .56, .56), (-1.3, .88, .8), (-1.75, .98, .88), (-2.15, .92, .8), (-2.5, .8, .66)]
    coat([((0, y, 3.5), w, h, -6) for y, w, h in rows], ["ceramic", "charcoal"], lambda j, up, x: 1 if x > .3 and j >= 1 and up > -.3 else 0)
    coat([((0, -2.3, 3.16), .72, .5, 0), ((0, -2.75, 3.06), .84, .54, 0), ((0, -3.12, 3.04), .74, .46, 0), ((0, -3.24, 3.04), .44, .3, 0)], ["noteP"], None, 14)
    for s in (-1, 1):
        ball((s * .32, -3.2, 3.2), (.13, .07, .1), "darkred", n=7)
        coat([((s * .78, -1.4, 4.0), .14, .2, 0), ((s * 1.3, -1.36, 4.04), .1, .3, 0), ((s * 1.66, -1.32, 3.9), .05, .12, 0)] if False else [((s * .85, -1.44, 3.86), .16, .24, 90), ((s * 1.3, -1.44, 3.78), .16, .34, 90), ((s * 1.72, -1.44, 3.6), .08, .18, 90)], ["charcoal" if s > 0 else "ceramic"], None, 8)
        sweep(curve([(s * .5, -1.5, 4.24), (s * .82, -1.52, 4.44), (s * .86, -1.54, 4.8)], 3), [.17, .17, .16, .14, .11, .07, .02], "cream", 8)
    ball((.0, -1.75, 4.36), (.34, .42, .2), "charcoal", n=9)
    sweep(curve([(-.44, -3.04, 2.78), (0, -3.2, 2.72), (.44, -3.04, 2.78)], 3), .035, "darkred", 4)
    face(COW_EYE, .27, None, 14)
    for s in (-1, 1):                                                                                                                                                              # reading glasses
        with at((s * .6, -2.72, 3.62), (0, 0, s * 12)):
            lathe([(.36, -.03), (.41, 0), (.36, .03), (.33, 0), (.36, -.03)], "red", (0, 0, 0), UPRIGHT, 14)
    sweep([(-.24, -2.8, 3.66), (0, -2.86, 3.72), (.24, -2.8, 3.66)], .04, "red", 5)


def cow_tail():
    sweep(curve([(0, 2.42, 3.0), (0, 2.78, 2.9), (0, 2.92, 2.3), (0, 2.9, 1.7)], 3), [.14, .13, .12, .11, .1, .1, .1, .1, .1, .1], "ceramic", 7)


def cow_tip():
    coat([((0, 2.9, 1.76), .1, .1, 90), ((0, 2.92, 1.5), .22, .22, 90), ((0, 2.92, 1.2), .2, .2, 90), ((0, 2.9, .92), .05, .05, 90)], ["charcoal"], None, 8)


# ---------------------------------------------------------------- the rabbit: deliveries

HARE_EYE = (.52, -2.12, 2.94)


def hare_body():
    coat([((0, y, z), w, h, t) for y, z, w, h, t in ((1.75, 1.35, .4, .5, 0), (1.55, 1.45, .92, .96, 0), (1.05, 1.62, 1.22, 1.24, 0), (.45, 1.68, 1.24, 1.22, 0), (-.2, 1.72, 1.1, 1.06, 0), (-.75, 1.86, .92, .92, -8), (-1.15, 2.0, .72, .74, -14), (-1.35, 2.08, .4, .44, -14))],
         ["cream", "snow"], lambda j, up, x: 1 if up < -.4 or (j >= 5 and up < .1) else 0)
    # the satchel
    sweep(curve([(-.98, -.3, 1.1), (-.9, -.42, 2.2), (0, -.46, 2.86), (.9, -.42, 2.1), (1.12, -.2, 1.3)], 3), .1, "blue", section=[(-1, -.3), (1, -.3), (1, .3), (-1, .3)], angle=30)
    with at((1.16, .1, 1.3), (0, -6, 90)):
        box((0, 0, 0), (1.1, .4, .8), "blue", .08, seg=1), plate([(-.56, .1), (.56, .1), (.5, -.44), (-.5, -.44)], .07, "navy", (0, -.2, .3), UPRIGHT, .03, 1), cyl((0, -.3, -.02), .09, .06, "gold", UPRIGHT, .01, 8)
        box((.1, .02, .5), (.8, .06, .5), "white", .01, (0, 6, 0), 1), box((-.2, -.06, .46), (.7, .05, .5), "tan", .01, (0, -8, 0), 1)


def hare_head():
    rows = [(-.95, .5, .5), (-1.15, .86, .78), (-1.5, 1.02, .92), (-1.85, .98, .88), (-2.15, .76, .66), (-2.26, .44, .4)]
    coat([((0, y, 2.74), w, h, -6) for y, w, h in rows], ["cream", "snow"], lambda j, up, x: 1 if j >= 3 and up < -.1 else 0)
    for s in (-1, 1):
        ball((s * .2, -2.26, 2.46), (.27, .2, .2), "snow", n=8)
        with at((s * .38, -1.4, 3.4), (12, s * 9, 0)):                                                                                                                             # ears. One has an opinion.
            bend = .55 if s > 0 else .12
            coat([((0, 0, -.1), .17, .16, 90), ((s * .04, .02, .5), .27, .15, 90), ((s * .1, .06, 1.15), .29, .14, 90), ((s * (.14 + bend * .5), .1, 1.72), .24, .12, 90), ((s * (.2 + bend * 1.3), .1, 2.05 - bend * .3), .07, .06, 90)], ["cream", "pink"], lambda j, up, x: 1 if up < -.35 and j in (1, 2) else 0, 10)
        for a in (0, 1):
            sweep([(s * .34, -2.3, 2.5 - a * .1), (s * .8, -2.4, 2.56 - a * .16), (s * 1.16, -2.3, 2.56 - a * .24)], [.022, .02, .01], "snow", 3)
    ico((0, -2.4, 2.62), (.13, .09, .09), "pink", 1, flat=True)
    box((0, -2.4, 2.26), (.22, .06, .22), "white", .02, seg=1), box((0, -2.44, 2.26), (.02, .02, .22), "stone", 0)
    face(HARE_EYE, .27, None, 30)


def hare_tail():
    ico((0, 1.98, 1.7), (.44, .4, .44), "snow", 2, .16, 1.4, flat=True, seed=2)


# ---------------------------------------------------------------- the monkey: the reason nobody has a printer

APE_EYE = (.32, -2.24, 3.34)


def ape_body():
    coat([((0, y, z), w, h, t) for y, z, w, h, t in ((1.85, 1.85, .4, .44, 0), (1.62, 1.9, .84, .84, 0), (1.1, 1.98, 1.04, 1.0, 0), (.4, 2.05, 1.02, .98, 0), (-.3, 2.14, 1.08, 1.04, 0), (-.9, 2.26, 1.02, 1.0, -8), (-1.35, 2.4, .72, .74, -14))],
         ["woodD", "skin"], lambda j, up, x: 1 if up < -.6 else 0)
    collar("yellow", -1.0, 2.76, .9, 56)
    with at((0, -1.72, 2.12), (-12, 0, 0)):                                                                                                                                       # a tie, stolen
        plate([(-.2, .16), (.2, .16), (.13, -.14), (-.13, -.14)], .2, "yellow", (0, 0, 0), UPRIGHT, .04, 1), plate([(-.13, -.12), (.13, -.12), (.3, -.86), (0, -1.12), (-.3, -.86)], .1, "yellow", (0, .03, 0), UPRIGHT, .03, 1)


def ape_head():
    rows = [(-1.05, .5, .5), (-1.25, .86, .84), (-1.6, 1.0, .98), (-1.95, .94, .9), (-2.16, .7, .7)]
    coat([((0, y, 3.26), w, h, -4) for y, w, h in rows], ["woodD"])
    for s in (-1, 1):
        ball((s * .36, -2.1, 3.42), (.44, .22, .46), "skin", n=10)
        with at((s * 1.12, -1.66, 3.3), (0, 0, s * 20)):
            ball((0, 0, 0), (.36, .14, .42), "woodD", n=10), ball((0, -.08, 0), (.24, .1, .28), "skin", n=9)
        ball((s * .12, -2.72, 3.06), (.05, .05, .04), "ink", n=5)
    ball((0, -2.24, 2.92), (.66, .5, .46), "skin", n=12)
    sweep(curve([(-.42, -2.6, 2.84), (0, -2.76, 2.7), (.42, -2.6, 2.84)], 4), .035, "darkred", 4)
    for a in (-24, 0, 24):
        sweep([(sin(rad(a)) * .2, -1.6, 4.14), (sin(rad(a)) * .5, -1.7, 4.5), (sin(rad(a)) * .5, -1.9, 4.66)], [.13, .09, .02], "woodD", 5)
    face(APE_EYE, .24, "woodD", 8)


def ape_tail():
    sweep(curve([(0, 1.8, 2.1), (0, 2.4, 2.2), (0, 2.8, 2.8), (0, 2.78, 3.6)], 3), [.2, .19, .18, .17, .17, .16, .16, .15, .15, .15], "woodD", 8)


def ape_tip():
    sweep(curve([(0, 2.78, 3.56), (0, 2.6, 4.2), (0, 2.1, 4.4), (0, 1.78, 4.05), (0, 2.0, 3.74), (0, 2.26, 3.86)], 3), [.15] * 10 + [.14, .13, .12, .11, .1, .05], "woodD", 8)


# ---------------------------------------------------------------- the capybara: has never been in a hurry

CAPY_EYE = (.74, -2.05, 3.32)


def capy_body():
    barrel(["woodM", "woodL"], lambda j, up, x: 1 if up < -.6 else 0, 1.08, 1.04, 1.0, 1.98)
    lathe([(1.02, -.2), (1.2, -.12), (1.24, 0), (1.2, .12), (1.02, .2)], "teal", (0, -.98, 2.44), (60, 0, 0), 18, angle=40)                                                    # a towel
    with at((.5, -1.66, 1.7), (-16, 0, 6)):
        box((0, 0, 0), (.56, .12, 1.1), "teal", .04, seg=1), box((0, -.01, -.42), (.58, .13, .14), "white", .02, seg=1)


def capy_head():
    rows = [(-1.0, .7, .64), (-1.25, .96, .86), (-1.7, 1.02, .94), (-2.2, .96, .9), (-2.65, .9, .84), (-2.95, .76, .7), (-3.06, .46, .44)]
    coat([((0, y, 2.86), w, h, 0) for y, w, h in rows], ["woodM", "woodD"], lambda j, up, x: 1 if j >= 4 and up > -.4 else 0, 14, 44)
    for s in (-1, 1):
        ball((s * .26, -3.08, 3.12), (.12, .06, .09), "ink", n=6)
        with at((s * .7, -1.3, 3.76), (-10, s * 14, 0)):
            ball((0, 0, 0), (.24, .14, .24), "woodD", n=9)
    sweep(curve([(-.34, -3.0, 2.48), (0, -3.1, 2.54), (.34, -3.0, 2.48)], 3), .04, "ink", 4)
    face(CAPY_EYE, .2, None, 42)
    ball((0, -1.9, 4.06), (.36, .36, .32), "orange", n=12), sweep([(0, -1.9, 4.34), (.03, -1.9, 4.46)], .04, "darkgreen", 5), plate([(-.0, 0), (.2, .12), (.42, 0), (.2, -.12)], .03, "leafB", (.02, -1.9, 4.42), (0, -16, 20), 0)      # nobody knows why


def capy_tail():
    ball((0, 2.2, 2.3), (.24, .24, .2), "woodD", n=8)


# ---------------------------------------------------------------- birds

DUCK_EYE = (.42, -.86, 3.62)


def duck_body():
    lathe([(0, .95), (.7, 1.0), (1.2, 1.36), (1.38, 1.9), (1.22, 2.45), (.86, 2.86), (.7, 3.1), (0, 3.1)], "yellow", (0, .1, 0), n=16, angle=60, scale=(1, 1.12, 1))
    loft([[(-.6, 1.1, 2.3), (.6, 1.1, 2.3), (.6, 1.2, 1.6), (-.6, 1.2, 1.6)], [(-.34, 1.8, 2.66), (.34, 1.8, 2.66), (.34, 1.85, 2.2), (-.34, 1.85, 2.2)], [(-.06, 2.15, 3.02), (.06, 2.15, 3.02), (.06, 2.2, 2.9), (-.06, 2.2, 2.9)]], "yellow", 40)
    lathe([(1.36, 1.55), (1.62, 1.6), (1.76, 1.82), (1.62, 2.04), (1.36, 2.1)], "white", (0, .1, 0), n=20, angle=60, scale=(1, 1.1, 1))                                                          # it does not trust floors
    for a in (20, 110, 200, 290):
        with at((0, .1, 0), (0, 0, a), (1, 1, 1)):
            with at((1.56, 0, 1.82)):
                lathe([(.17, -.24), (.2, -.2), (.24, 0), (.2, .2), (.17, .24)] and [(.29, -.2), (.33, 0), (.29, .2)], "red", (0, 0, 0), UPRIGHT, 12, scale=(.92, 1, 1))


def duck_head():
    ball((0, -.1, 3.6), (.94, .92, .88), "yellow", n=16)
    for x, a in ((-.1, -18), (.06, 6), (.2, 30)):
        sweep([(x * .5, .05, 4.36), (x, .2, 4.66), (x * 1.8, .5, 4.8)], [.12, .09, .02], "yellow", 5)
    face(DUCK_EYE, .29, None, 24)


def bill(z, up):
    def build():
        rows = [(-.85, .44, .12), (-1.2, .46, .1), (-1.55, .52, .08), (-1.78, .34, .05)]
        coat([((0, y, z + (.05 if up else -.02) + (.03 * k if up else 0)), w * (1 if up else .84), h * (1 if up else .8), 0) for k, (y, w, h) in enumerate(rows)], ["orange"], None, 10)
    return build


def duck_top():
    duck_head(), bill(3.36, True)()


def wing(s, fur, x, z, long, wide=.62):
    def build():
        coat([((s * x, 0, z), .16, wide * .7, 90), ((s * (x + .16), .1, z - long * .3), .17, wide, 90), ((s * (x + .18), .22, z - long * .7), .13, wide * .86, 90), ((s * (x + .12), .42, z - long), .05, wide * .36, 90)], [fur], None, 10)
    return build


def web(s, x=.55, top=1.3, m="orange"):
    def build():
        sweep([(s * x, .06, top), (s * x, .1, .7), (s * x, .1, .2)], [.24, .17, .15], m, 7)
        with at((s * x, .1, 0), (0, 0, s * 10)):
            plate([(-.14, .3), (.14, .3), (.5, -.72), (.24, -.6), (0, -.86), (-.24, -.6), (-.5, -.72)], .16, m, b=.05, seg=1)
    return build


PENG_EYE = (.36, -.86, 3.9)


def peng_body():
    rows = [(0, 0, .7, .7, .62), (0, 0, .95, 1.16, 1.04), (0, 0, 1.6, 1.36, 1.22), (0, 0, 2.3, 1.24, 1.1), (0, 0, 2.9, .98, .9), (0, 0, 3.2, .84, .8)]
    skin(rows, ["navy", "snow"], lambda j, f, s: 1 if f > .42 else 0, 18, angle=60)
    loft([[(-.4, .9, 1.4), (.4, .9, 1.4), (.4, .9, .8), (-.4, .9, .8)], [(-.1, 1.5, .6), (.1, 1.5, .6), (.1, 1.5, .5), (-.1, 1.5, .5)]], "navy", 40)
    with at((0, -.92, 2.86), (-6, 0, 0)):                                                                                                                                                    # overdressed since birth
        for s in (-1, 1):
            plate([(0, .08), (s * .5, .26), (s * .5, -.26), (0, -.08)], .14, "red", (0, 0, 0), UPRIGHT, .04, 1)
        box((0, -.1, 0), (.2, .16, .22), "darkred", .05, seg=1)
    for z in (2.3, 1.9):
        ball((0, -1.2 + (.0 if z < 2 else .04), z), (.09, .06, .09), "ink", n=7)


def peng_head():
    skin([(0, .02, 3.1, .8, .78), (0, 0, 3.5, .98, .94), (0, 0, 3.95, 1.0, .96), (0, .02, 4.36, .78, .76), (0, .04, 4.62, .4, .4), (0, .04, 4.68, .14, .14)], ["navy", "snow"], lambda j, f, s: 1 if f > .3 and abs(s) > .1 and j in (1, 2) or (f > .3 and j == 0) else 0, 18, angle=60)
    for s in (-1, 1):
        ball((s * .8, -.42, 3.6), (.17, .2, .2), "noteP", n=8)
    face(PENG_EYE, .27, None, 20)
    lathe([(.24, 0), (.2, .3), (0, .62)], "orange", (0, -.86, 3.6), (94, 0, 0), 9, scale=(1.2, .6, 1))


def peng_jaw():
    lathe([(.2, 0), (.16, .26), (0, .5)], "orange", (0, -.86, 3.46), (84, 0, 0), 9, scale=(1.1, .5, 1))


def models():
    out = {"DogBody": dog_body, "DogHead": dog_head, "DogLids": lids(DOG_EYE, GOLD), "DogTail": dog_tail, "DogTailTip": dog_tip, **four("Dog", GOLD, PALE, r=.44),
           "PigBody": pig_body, "PigHead": pig_head, "PigLids": lids(PIG_EYE, "pink", .25, 18), "PigTail": pig_tail, **four("Pig", "pink", "darkred", r=.44, top=1.7, toes=0),
           "CowBody": cow_body, "CowHead": cow_head, "CowLids": lids(COW_EYE, "tan", .27, 14), "CowTail": cow_tail, "CowTailTip": cow_tip, **four("Cow", "ceramic", "charcoal", r=.46, top=2.1, toes=0, front=-1.1, back=1.5),
           "RabbitBody": hare_body, "RabbitHead": hare_head, "RabbitLids": lids(HARE_EYE, "cream", .27, 30), "RabbitTail": hare_tail,
           "RabbitPawFL": paw(1, True, "cream", "snow", .3, .62, -.95, 1.5), "RabbitPawFR": paw(-1, True, "cream", "snow", .3, .62, -.95, 1.5), "RabbitPawBL": paw(1, False, "cream", "snow", .46, .98, .8, 1.5), "RabbitPawBR": paw(-1, False, "cream", "snow", .46, .98, .8, 1.5),
           "MonkeyBody": ape_body, "MonkeyHead": ape_head, "MonkeyLids": lids(APE_EYE, "woodD", .24, 8), "MonkeyTail": ape_tail, "MonkeyTailTip": ape_tip, **four("Monkey", "woodD", "skin", r=.35, x=.84),
           "CapybaraBody": capy_body, "CapybaraHead": capy_head, "CapybaraLids": lids(CAPY_EYE, "woodM", .2, 42), "CapybaraTail": capy_tail, **four("Capybara", "woodM", "woodD", r=.44, top=1.7),
           "DuckBody": duck_body, "DuckHead": duck_top, "DuckJaw": bill(3.26, False), "DuckLids": lids(DUCK_EYE, "yellow", .29, 24), "DuckWingL": wing(1, "yellow", 1.02, 2.62, 1.3), "DuckWingR": wing(-1, "yellow", 1.02, 2.62, 1.3), "DuckLegL": web(1), "DuckLegR": web(-1),
           "PenguinBody": peng_body, "PenguinHead": peng_head, "PenguinJaw": peng_jaw, "PenguinLids": lids(PENG_EYE, "navy", .27, 20), "PenguinWingL": wing(1, "navy", .98, 2.85, 1.7, .5), "PenguinWingR": wing(-1, "navy", .98, 2.85, 1.7, .5), "PenguinLegL": web(1, .5, .9), "PenguinLegR": web(-1, .5, .9)}
    return {name: piece(build) for name, build in out.items()}


if __name__ == "__main__":
    run(models())

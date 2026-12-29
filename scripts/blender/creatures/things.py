"""Things that grew legs and do not want to be caught: lunch, a phone, a toilet, somebody's homework.

Each one is a single body. Eyes, eyelids, arms and legs are shared by all of them (Walker...), and the game moves them to where the joints
in src/run/shared/PetArt.luau say. Feet on z 0, front towards -Y, the body starts at z 1.1 so that the legs disappear in it.
Usage: ../boss_desk/make.sh build ../creatures/things.py [names], with BOSSDESK set to the output folder.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from people import *  # noqa: F403

UPRIGHT = (90, 0, 0)
EYE = (.42, -1.0, 2.6)                       # where the shared eyes are modelled


# ---------------------------------------------------------------- what they share

def eyes():
    for s in (-1, 1):
        with at((s * EYE[0], EYE[1], EYE[2]), (0, 0, s * 8)):
            ball((0, 0, 0), (.37, .3, .4), "snow", n=12)
            ball((s * -.05, -.25, -.03), (.17, .09, .2), "ink", n=9), ball((s * -.05 - .06, -.325, .06), (.055, .03, .06), "snow", n=5)


def lids():
    for s in (-1, 1):
        with at((s * EYE[0], EYE[1], EYE[2]), (0, 0, s * 8)):
            bm = bmesh.new()
            bmesh.ops.create_uvsphere(bm, u_segments=10, v_segments=8, radius=1)
            bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.co.z < -.02], context="VERTS")
            with at((0, 0, 0), (12, 0, 0), (.41, .35, .44)):
                emit(bm, "charcoal", 40)


def arm(s):
    def build():
        sweep(curve([(s * 1.1, 0, 2.3), (s * 1.42, -.02, 2.0), (s * 1.5, -.08, 1.55)], 4), .095, "ink", 7)
        with at((s * 1.52, -.1, 1.32), (0, s * -8, 0)):                          # one cartoon glove
            lathe([(.13, .14), (.2, .18), (.2, .28), (.13, .32)], "white", n=9)
            ball((0, 0, 0), (.2, .26, .24), "white", n=9)
            for k in (-1, 0, 1):
                ball((s * .02, k * .15, -.24), (.1, .1, .15), "white", n=7)
            ball((s * -.16, -.2, -.02), (.09, .13, .1), "white", (0, 0, s * 30), 7)
    return build


def leg(s):
    def build():
        x = s * .42
        sweep([(x, 0, 1.4), (x, .02, .9), (x, .04, .4)], .105, "ink", 7)
        lathe([(.12, .44), (.2, .46), (.2, .66), (.13, .7)], "white", (x, .06, 0), n=9)   # a sock that gave up
        with at((x, 0, 0), (0, 0, s * 9)):
            skin([(0, -.16, 0, .3, .58), (0, -.16, .13, .32, .6)], "white", None, 12)
            skin([(0, -.16, .11, .29, .56), (0, -.14, .27, .29, .52), (0, .04, .42, .24, .32), (0, .08, .52, .21, .22)], "red", None, 12)
            for q in (.0, .14):
                box((0, -.3 + q, .37 + q * .45), (.34, .06, .05), "white", 0, (28, 0, 0))
    return build


def mouth(y, z, w=.34, mood="smile", rot=(0, 0, 0)):
    """smile, worry, or an open one with a tongue."""
    with at((0, y, z), rot):
        if mood == "open":
            plate([(-w, .12), (0, .16), (w, .12), (w * .8, -.2), (w * .35, -.34), (-w * .35, -.34), (-w * .8, -.2)][::-1], .08, "darkred", (0, .03, 0), UPRIGHT, .02, 1)
            box((0, -.05, .08), (w * 1.3, .05, .1), "snow", .02, seg=1), ball((0, -.05, -.22), (w * .5, .04, .08), "pink", n=7)
        else:
            k = 1 if mood == "smile" else -1
            sweep(curve([(-w, 0, .1 * k), (-w * .5, -.03, -.05 * k), (0, -.04, -.1 * k), (w * .5, -.03, -.05 * k), (w, 0, .1 * k)], 2), .045, "ink", 5)


# ---------------------------------------------------------------- lunch

def pizza():
    """A slice that stands on its crust."""
    pts = [(-1.3, 1.5), (1.3, 1.5), (.16, 4.3), (0, 4.42), (-.16, 4.3)]
    plate(pts, .3, "crust", (0, .3, 0), UPRIGHT, .05, 1)
    plate([(-1.16, 1.62), (1.16, 1.62), (.95, 2.2), (.62, 2.95), (.12, 4.12), (0, 4.2), (-.12, 4.12), (-.62, 2.95), (-.95, 2.2)], .16, "cheese", (0, .06, 0), UPRIGHT, .06, 1)
    for x, z, r in ((-.72, 1.98, .27), (.75, 2.05, .25), (.02, 3.6, .22)):
        cyl((x, -.13, z), r, .1, "red", UPRIGHT, .03, 11)
        ball((x - .06, -.19, z + .06), (.05, .02, .05), "tomato", n=5)
    for x, z, a in ((-.2, 1.86, 20), (.3, 2.02, -40), (-.5, 2.9, 60)):
        plate([(-.16, 0), (0, .09), (.16, 0), (0, -.09)], .06, "leafA", (x, -.1, z), (90, a, 0), .01, 1)
    for x, l in ((-.95, .5), (-.42, .34), (.98, .42)):                                          # it drips
        sweep([(x, -.14, 1.7), (x + .02, -.36, 1.45), (x, -.38, 1.7 - l)], [.12, .13, .1], "cheese", 7)
    sweep(curve([(-1.42, 0, 1.42), (-.8, -.04, 1.34), (0, -.05, 1.36), (.8, -.04, 1.33), (1.42, 0, 1.42)], 3), [.2, .3, .34, .33, .35, .34, .36, .33, .35, .33, .32, .3, .2], "crust", 9)
    mouth(-.12, 2.34, .3, "open")


def burger():
    lathe([(0, 1.05), (1.2, 1.05), (1.38, 1.18), (1.4, 1.42), (1.3, 1.56), (0, 1.56)], "crust", n=18)
    r = random.Random(4)
    bm = bmesh.new()                                                                                 # lettuce with waves
    n, rows = 36, []
    for k, z, w in ((1.0, 1.62, 0), (1.5, 1.6, 1), (1.52, 1.68, 1), (1.0, 1.76, 0)):
        rows.append([bm.verts.new((k * cos(2 * pi * i / n), k * sin(2 * pi * i / n), z + w * .09 * sin(i * 2 * pi / 4 + .6))) for i in range(n)])
    for a, b in zip(rows, rows[1:]):
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, "lettuce", 40)
    lathe([(0, 1.7), (1.36, 1.7), (1.46, 1.8), (1.46, 2.0), (1.36, 2.1), (0, 2.1)], "woodD", n=18)
    with at((0, 0, 2.12), (0, 0, 12)):                                                                 # cheese, folded over the edge
        loft([[(-1.2, -1.2, .06), (1.2, -1.2, .06), (1.2, 1.2, .06), (-1.2, 1.2, .06)], [(-1.2, -1.2, 0), (1.2, -1.2, 0), (1.2, 1.2, 0), (-1.2, 1.2, 0)]], "cheese")
        for a in range(4):
            with at((0, 0, 0), (0, 0, a * 90 + 45)):
                plate([(-.4, 0), (.4, 0), (0, -.44)], .05, "cheese", (0, -1.42, .03), (100, 0, 0), 0)
    lathe([(0, 2.14), (1.3, 2.14), (1.38, 2.22), (1.3, 2.34), (0, 2.34)], "tomato", n=18)
    lathe([(0, 2.34), (1.36, 2.34), (1.5, 2.5), (1.5, 2.8), (1.32, 3.3), (.9, 3.68), (.4, 3.86), (0, 3.9)], "crust", n=20)
    for i in range(22):                                                                                     # sesame
        a, q = r.uniform(0, 360), r.uniform(12, 62)
        d = Vector((sin(rad(q)) * cos(rad(a)), sin(rad(q)) * sin(rad(a)), cos(rad(q))))
        if d.y < -.42 and abs(d.x) < .6:
            continue
        ball((d.x * 1.47, d.y * 1.47, 2.62 + d.z * 1.27), (.07, .1, .05), "cream", (0, q, a), 5)
    mouth(-1.42, 2.02, .42, "worry")


def donut():
    """The hole is the mouth, and it is a surprised one."""
    with at((0, 0, 2.55), UPRIGHT):
        lathe([(.92 + .62 * cos(2 * pi * i / 12), .56 * sin(2 * pi * i / 12)) for i in range(13)], "crust", n=22, angle=80)
        n, k, bm = 30, 6, bmesh.new()                                                                         # icing with a wavy edge
        rows = []
        for j in range(k + 1):
            a = pi * (.04 + .92 * j / k)
            ring = []
            for i in range(n):
                t = 2 * pi * i / n
                w = .05 * sin(t * 5) if j == 0 else (.04 * sin(t * 4 + 1) if j == k else 0)
                ring.append(bm.verts.new(((.92 + (.67 + w) * cos(a)) * cos(t), (.92 + (.67 + w) * cos(a)) * sin(t), .6 * sin(a) + .02)))
            rows.append(ring)
        for a, b in zip(rows, rows[1:]):
            for i in range(n):
                bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        emit(bm, "pink", 60)
        r = random.Random(3)
        for i in range(30):
            t, q = r.uniform(0, 2 * pi), r.uniform(.6, 2.5)
            x, y = (.92 + .68 * cos(q)) * cos(t), (.92 + .68 * cos(q)) * sin(t)
            if y > .55 and abs(x) < 1:
                continue
            with at((x, y, .61 * sin(q) + .03), (0, 0, r.uniform(0, 180))):
                box((0, 0, 0), (.22, .07, .07), ("yellow", "white", "teal", "blue", "red")[i % 5], .03, seg=1)
    skin([(-.42, 0, 1.0, .16, .2), (-.42, 0, 1.4, .2, .24)], "crust", None, 7), skin([(.42, 0, 1.0, .16, .2), (.42, 0, 1.4, .2, .24)], "crust", None, 7)


def banana():
    path = curve([(-.1, .1, 1.15), (.0, -.12, 1.8), (.05, -.2, 2.6), (.0, -.02, 3.3), (-.06, .3, 3.75)], 3)
    sweep(path, [.4, .56, .64, .68, .7, .71, .7, .69, .67, .64, .6, .54, .46], "yellow", section=[(cos(2 * pi * i / 6), sin(2 * pi * i / 6)) for i in range(6)], angle=24)
    sweep(curve([(-.05, .2, 3.6), (-.08, .46, 4.0), (-.1, .8, 4.3)], 3), [.46, .4, .34, .3, .24, .19, .1], "cream", 8)      # already peeled a little
    for a, out in ((20, 1.0), (140, .95), (262, .8)):
        c, s_ = cos(rad(a)), sin(rad(a))
        sweep(curve([(-.05 + c * .42, .2 + s_ * .42, 3.5), (-.06 + c * .86 * out, .3 + s_ * .86 * out, 3.72), (-.06 + c * 1.24 * out, .3 + s_ * 1.24 * out, 3.3), (-.06 + c * 1.3 * out, .3 + s_ * 1.3 * out, 2.86)], 3),
              [.34, .36, .37, .36, .34, .31, .27, .22, .1], "yellow", section=[(1, 0), (.5, .2), (-.5, .2), (-1, 0), (-.5, -.16), (.5, -.16)], angle=30)
    skin([(-.42, .02, 1.0, .15, .18), (-.3, .02, 1.4, .24, .26)], "yellow", None, 7), skin([(.42, .02, 1.0, .15, .18), (.3, .02, 1.4, .24, .26)], "yellow", None, 7)
    mouth(-.84, 2.18, .24, "smile")
    with at((.36, -.72, 1.78), (0, 0, 26)):                                                                     # a price sticker
        cyl((0, 0, 0), .17, .05, "blue", UPRIGHT, .01, 10)


def taco():
    for y, m in ((-.3, "crust"), (.3, "crust")):
        with at((0, y, 0), (5 if y < 0 else -5, 0, 0)):
            plate(arcpts(1.62, 0, 180, 14, (0, 1.2)), .14, m, (0, .07, 0), UPRIGHT, .05, 1)
    plate(arcpts(1.46, 0, 180, 12, (0, 1.24)), .44, "woodD", (0, .22, 0), UPRIGHT, .1, 1)
    r = random.Random(9)
    for i in range(15):
        a = 14 + i * 152 / 14
        x, z = 1.6 * cos(rad(a)), 1.25 + 1.6 * sin(rad(a))
        m = ("lettuce", "tomato", "lettuce", "cheese", "lettuce")[i % 5]
        if m == "lettuce":
            ico((x, r.uniform(-.1, .1), z), (.3, .34, .22), m, 1, .3, 1.2, (0, 90 - a, 0), flat=True, seed=i)
        else:
            box((x, r.uniform(-.14, .14), z + .04), (.26, .3, .26), m, .04, (r.uniform(-30, 30), 90 - a, r.uniform(0, 90)), 1)
    for x, z in ((-.9, 1.7), (.95, 1.9), (.7, 1.45), (-1.1, 2.1), (-.62, 1.42)):
        ball((x, -.4 - z * .09, z), (.07, .04, .07), "woodL", n=5)
    mouth(-.56, 1.68, .3, "open")


def cake():
    """The last slice, with a candle on it."""
    pts = [(-1.15, -.95), (1.15, -.95), (.12, 1.35), (-.12, 1.35)]
    for z, h, m, k in ((1.1, .62, "crema", 1), (1.72, .18, "white", 1.02), (1.9, .62, "crema", 1), (2.52, .3, "pink", 1.06)):
        plate([(x * k, y * k) for x, y in pts], h, m, (0, 0, z), b=.05, seg=1)
    for x, l in ((-1.0, .5), (-.62, .28), (.6, .3), (.98, .62)):
        sweep([(x, -.96, 2.7), (x, -1.06, 2.5), (x, -1.06, 2.55 - l)], [.12, .15, .11], "pink", 7)
    for x, y in ((-.75, -.6), (.75, -.6), (0, .7)):
        lathe([(.24, 0), (.27, .1), (.2, .24), (.1, .36), (0, .44)], "snow", (x, y, 2.8), n=9)
    ball((0, .7, 3.28), .16, "red", n=9)
    with at((.0, -.1, 2.8)):
        cyl((0, 0, .5), .09, 1.0, "blue", b=.02, n=8)
        for z in (.2, .5, .8):
            lathe([(.095, -.05), (.105, 0), (.095, .05)], "white", (0, 0, z), n=8)
        lathe([(0, 0), (.13, .12), (.11, .26), (0, .5)], "g_warm", (0, 0, 1.04), n=7)
    mouth(-.99, 1.62, .32, "open")


def icecream():
    lathe([(0, 1.0), (.5, 1.0), (.62, 1.3), (.95, 2.3), (1.06, 2.42), (1.06, 2.62), (.9, 2.66), (0, 2.66)], ["crust", "crust", "crust", "woodL", "woodL", "woodL", "woodL"], n=14)
    for i in range(9):                                                                                               # the waffle
        a = 2 * pi * i / 9
        for d in (-1, 1):
            sweep([((.5 + .115 * j) * cos(a + d * j * .13) * 1.02, (.5 + .115 * j) * sin(a + d * j * .13) * 1.02, 1.06 + j * .31) for j in range(5)], .035, "woodL", 4)
    ball((0, 0, 3.05), (1.12, 1.08, .85), "noteP", n=16)
    for i in range(9):
        a = 2 * pi * i / 9
        ball((cos(a) * .96, sin(a) * .93, 2.66 - .08 * (i % 3)), (.3, .3, .22 + .08 * (i % 3)), "noteP", n=8)
    ball((.12, .1, 3.98), (.86, .84, .7), "cream", n=14)
    sweep(curve([(-.3, .1, 4.62), (.1, -.32, 4.58), (.62, -.5, 4.2), (.78, -.5, 3.8)], 3), [.16, .2, .22, .2, .17, .15, .13, .14, .1], "coffee", 7)
    ball((.1, .1, 4.7), .2, "red", n=10), sweep([(.1, .1, 4.86), (.2, .1, 5.1)], .03, "darkgreen", 4)
    with at((-.55, .4, 4.4), (14, -30, 0)):
        tube((0, 0, 0), .07, .16, .9, "woodM", b=.02, n=8)


def cheese():
    """A wedge. Something small has been here first."""
    front, top = [(-1.35, -.8), (1.35, -.8), (1.05, .95), (-1.05, .95)], 3.3
    loft([[(x, y, 1.1) for x, y in front], [(x, y, 1.2) for x, y in front], [(-1.35, -.8, 2.6), (1.35, -.8, 2.6), (1.05, .95, top), (-1.05, .95, top)], [(-1.28, -.7, 2.68), (1.28, -.7, 2.68), (1.0, .85, top + .02), (-1.0, .85, top + .02)]], "cheese", 30)
    for x, y, z, r, k in ((-.85, -.8, 1.55, .24, 0), (.98, -.8, 2.0, .18, 0), (.75, -.8, 1.4, .13, 0), (-1.28, -.1, 1.9, .26, 1), (1.27, -.05, 2.2, .24, 1), (1.24, .3, 1.5, .18, 1)):
        with at((x, y, z), (90, 0, 0) if not k else (0, 90, 9 if x > 0 else -9)):
            lathe([(r * 1.02, .015), (r * .94, .03), (r * .8, .012), (0, .012)] if not k else [(r, .03), (0, .03)], ["yellow", "orange", "orange"] if not k else "orange", (0, 0, 0 if x > 0 or not k else -.06), n=11)
    for x, y, z, r in ((-.6, .3, 3.05, .26), (.5, .55, 3.16, .2), (.8, -.1, 2.9, .16)):
        with at((x, y, z), (21, 0, 0)):
            lathe([(r, .0), (r * .9, .03), (0, .03)], ["yellow", "orange"], (0, 0, 0), n=11)
    mouth(-.84, 1.72, .32, "smile")


def coffee():
    """Paper cup, far too much of it."""
    lathe([(0, 1.05), (.8, 1.05), (.84, 1.12), (1.12, 3.4), (0, 3.4)], "white", n=18)
    lathe([(.9, 1.55), (.955, 1.56), (1.09, 2.62), (1.02, 2.64)], "tan", n=18)
    lathe([(1.08, 3.36), (1.22, 3.38), (1.22, 3.52), (1.12, 3.56), (1.06, 3.76), (.94, 3.8), (.9, 3.68), (0, 3.68)], "charcoal", n=18)
    cyl((0, -.7, 3.7), .13, .08, "ink", b=.01, n=8)
    for x, y, h, k in ((-.2, .1, 0, 1), (.25, .2, .1, -1)):                                                      # steam, solid enough to see
        sweep(curve([(x, y, 3.75 + h), (x + .16 * k, y, 4.05 + h), (x - .14 * k, y, 4.4 + h), (x + .08 * k, y, 4.75 + h)], 3), [.02, .09, .11, .12, .12, .11, .1, .08, .06, .02], "snow", 6)
    mouth(-1.0, 1.98, .36, "open")
    with at((.62, -.78, 1.4), (0, 0, 38)):
        text("BOSS", (0, -.02, 0), .2, "ink", (90, 0, 0), .02)


# ---------------------------------------------------------------- things people miss

def phone():
    """One per cent."""
    with at((0, .24, 1.1), UPRIGHT):
        plate(soft([(-1.05, 0), (1.05, 0), (1.05, 3.3), (-1.05, 3.3)], .28, 4, True), .48, "navy", b=.08, seg=2)
        plate(soft([(-.93, .12), (.93, .12), (.93, 3.18), (-.93, 3.18)], .18, 3, True), .04, "screen", (0, 0, .46), b=0)
    for k in range(4):
        box((-.72 + k * .13, -.26, 4.06 + k * .02), (.08, .03, .1 + k * .05), "white", 0)
    box((.62, -.26, 4.09), (.42, .03, .2), "white", .02, seg=1), box((.62, -.275, 4.09), (.36, .03, .14), "screen", 0), box((.48, -.29, 4.09), (.06, .03, .12), "red", 0), box((.86, -.26, 4.09), (.05, .03, .1), "white", 0)
    with at((0, -.27, 2.02)):
        rbox((0, 0, -.62), (1.5, .06, .52), "g_warm", .03, .02, seg=2, bseg=1)
        text("37 MISSED", (0, -.04, -.27), .19, "ink", (90, 0, 0), .01), text("CALLS", (0, -.04, -.47), .17, "ink", (90, 0, 0), .01)
    for path in ([(.92, 3.6), (.4, 3.35), (.55, 3.0), (.1, 2.92)], [(.4, 3.35), (.1, 3.62), (-.1, 3.95)], [(.55, 3.0), (.92, 2.8)]):           # dropped only once
        sweep([(x, -.265, z) for x, z in path], .018, "white", 3)
    box((1.07, 0, 3.4), (.06, .2, .5), "steel", .02, seg=1)
    with at((-.62, .28, 3.9)):
        rbox((.22, .02, -.36), (.8, .1, .72), "ink", .05, .03, seg=2, bseg=1)
        for x, z in ((0, .1), (.42, .1), (0, -.22)):
            cyl((x, .09, z), .14, .06, "glazeL", UPRIGHT, .01, 9)
    mouth(-.28, 2.2, .3, "worry")


def toilet():
    lathe([(0, 1.0), (.62, 1.0), (.66, 1.1), (.6, 1.4), (.78, 1.75), (1.12, 2.1), (1.18, 2.3), (0, 2.3)], "ceramic", (0, -.3, 0), n=18, scale=(1, 1.12, 1))
    with at((0, -.3, 2.3), (0, 0, 0), (1, 1.12, 1)):
        tube((0, 0, 0), .74, 1.22, .16, "white", b=.06, n=20)
        lathe([(.76, .04), (0, .04)], "noteB", n=18)
    ball((.2, -.7, 2.36), (.2, .14, .05), "snow", n=7)
    with at((0, .72, 0)):
        rbox((0, .2, 2.0), (2.1, .8, 1.8), "ceramic", .18, .1, seg=3, bseg=2), rbox((0, .2, 3.76), (2.3, .98, .24), "white", .2, .08, seg=3, bseg=1)
        cyl((0, .2, 4.03), .2, .1, "chrome", b=.03, n=10)
    with at((0, .5, 2.46), (4, 0, 0)):                                                                 # the lid is its forehead
        plate([(1.12 * cos(rad(a)), .78 + 1.0 * sin(rad(a))) for a in range(0, 360, 20)], .14, "white", (0, .1, 0), UPRIGHT, .05, 1)
    sweep(curve([(.7, -.9, 2.42), (.82, -1.42, 2.36), (.8, -1.6, 1.9), (.86, -1.56, 1.4)], 3), [.2] * 10, "snow", section=[(1, .1), (-1, .1), (-1, -.1), (1, -.1)], angle=30)     # paper, stuck to it
    for s in (-1, 1):
        cyl((s * .4, .3, 2.5), .1, .3, "chrome", (0, 90, 0), .03, 8)


def money():
    """A sack of it."""
    lathe([(0, 1.02), (.9, 1.02), (1.28, 1.3), (1.42, 1.85), (1.3, 2.5), (.95, 3.0), (.52, 3.3), (.46, 3.42), (.62, 3.62), (.86, 3.86), (.72, 3.9), (.4, 3.7), (0, 3.6)], "tan", n=16, angle=50, scale=(1, .92, 1))
    lathe([(.5, 3.26), (.58, 3.3), (.58, 3.42), (.5, 3.46)], "red", n=14)
    sweep(curve([(.4, -.4, 3.36), (.72, -.62, 3.2), (.78, -.7, 2.9)], 3), .06, "red", 6), sweep(curve([(.4, -.4, 3.36), (.5, -.74, 3.14), (.42, -.84, 2.92)], 3), .06, "red", 6)
    for x, y, t, r in ((-.5, .1, -24, 8), (-.16, -.12, -8, -14), (.26, .12, 12, 18), (.56, 0, 28, -6)):                 # and more on top
        with at((x * .7, y, 3.7), (4, t, r)):
            box((0, 0, .5), (.72, .05, 1.2), "leafB", .01, seg=1), box((0, -.03, .5), (.56, .03, 1.02), "noteG", 0), cyl((0, -.05, .62), .18, .03, "leafA", UPRIGHT, 0, 10)
    with at((0, -1.32, 1.62), (-10, 0, 0)):
        text("$", (0, 0, 0), 1.0, "darkgreen", (90, 0, 0), .05)
    with at((-1.06, .3, 1.3), (12, -22, 20)):
        plate([(-.34, -.34), (.34, -.34), (.34, .34), (-.34, .34)], .08, "woodL", (0, -.62, 0), UPRIGHT, .01, 1)


def diamond():
    n = 8
    rows = [(.62, 1.05), (1.0, 1.75), (1.55, 2.75), (1.45, 2.95), (1.0, 3.5), (0, 3.5)]
    bm = bmesh.new()
    rings = [[bm.verts.new((r * sin(2 * pi * (i + .5 * (k % 2)) / n), -r * cos(2 * pi * (i + .5 * (k % 2)) / n), z)) for i in range(n)] if r else None for k, (r, z) in enumerate(rows)]
    faces = []
    for k in range(4):
        a, b = rings[k], rings[k + 1]
        for i in range(n):
            j = (i + 1) % n
            if k % 2 == 0:
                faces += [(a[i], a[j], b[i]), (a[j], b[j], b[i])]
            else:
                faces += [(a[i], b[j], b[i]), (a[i], a[j], b[j])]
    r = random.Random(5)
    for f in faces:
        bm.faces.new(f).material_index = r.choice((0, 0, 1, 2, 0, 3))
    bm.faces.new(rings[4]).material_index = 1
    bm.faces.new(rings[0][::-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, ["noteB", "snow", "glazeL", "g_cyan"], 1)
    for x, z, s in ((-1.25, 3.5, .34), (1.45, 3.75, .24), (1.5, 1.5, .2)):                                              # it knows what it is worth
        plate([(s * (1 if i % 2 == 0 else .24) * sin(rad(45 * i)), s * 1.3 * (1 if i % 2 == 0 else .24) * cos(rad(45 * i))) for i in range(8)], .05, "g_warm", (x, -.4, z), UPRIGHT, 0)
    mouth(-1.1, 1.95, .24, "smile", (24, 0, 0))


def sock():
    """The other one is still in the machine."""
    skin([(0, .1, 1.05, .72, .82), (0, .1, 1.3, .82, .92), (0, .1, 2.0, .78, .84), (0, .1, 2.9, .76, .8), (0, .1, 3.5, .8, .84), (0, .1, 3.62, .82, .86)], ["red", "white"], lambda j, f, s: 1 if j in (1, 3) else 0, 14, angle=60)
    lathe([(.84, 3.3), (.92, 3.36), (.93, 4.05), (.84, 4.14), (.72, 4.1), (.72, 3.8), (0, 3.8)], ["white", "white", "white", "white", "ink", "ink"], (0, .1, 0), n=18, angle=30)
    for i in range(18):
        a = 2 * pi * i / 18
        box((.93 * cos(a), .1 + .93 * sin(a), 3.7), (.05, .07, .66), "steel", .01, (0, 0, math.degrees(a)), 1)
    skin([(0, -.5, 1.05, .62, .8), (0, -.62, 1.2, .7, .95), (0, -.55, 1.7, .64, .82), (0, -.3, 2.1, .5, .5)], ["red", "white"], lambda j, f, s: 1 if f > .5 else 0, 14, angle=60)     # the toe, curled up in front
    with at((.3, -1.42, 1.55), (-14, 0, 14)):
        box((0, 0, 0), (.4, .06, .4), "noteB", .01, seg=1)                                                                  # a patch
        for x, z in ((-.16, .22), (.16, .22), (.24, 0), (-.24, 0), (.0, -.24)):
            box((x, -.03, z), (.05, .04, .14), "white", 0, (0, 30, 0))


def book():
    """Homework. It is running because it is due today."""
    with at((0, 0, 1.08)):
        for s in (-1, 1):
            box((0, s * .42, 1.5), (2.3, .12, 3.0), "blue", .04, seg=1)
        box((-1.12, 0, 1.5), (.14, .9, 3.0), "navy", .05, seg=1)
        box((.02, 0, 1.5), (2.1, .74, 2.84), "paper", .02, seg=1)
        for k in range(5):
            box((1.075, -.24 + k * .12, 1.5), (.02, .02, 2.8), "tan", 0)
        box((0, -.5, 2.55), (1.7, .05, .6), "white", .02, seg=1)
        text("MATHS", (0, -.53, 2.62), .34, "ink", (90, 0, 0), .02), text("DUE TODAY", (0, -.53, 2.36), .17, "red", (90, 0, 0), .02)
        with at((.55, .0, 3.0), (0, 8, 0)):
            box((0, -.1, .14), (.3, .05, .7), "red", 0), box((-.5, .1, .1), (.26, .05, .5), "yellow", 0)
        with at((-1.32, .1, 1.9), (0, 0, 0)):                                                                                   # a pencil, just in case
            cyl((0, 0, 0), .11, 1.9, "yellow", n=6, b=0), lathe([(.11, 0), (.04, .3)], "woodL", (0, 0, .95), n=6), lathe([(.04, 0), (0, .1)], "ink", (0, 0, 1.25), n=6), cyl((0, 0, -1.03), .12, .2, "pink", b=.03, n=8)
    mouth(-.5, 1.98, .34, "worry")


def goldfish():
    """Out of the water, and it has noticed."""
    rows = [(-1.25, 2.5, .5, .55), (-1.05, 2.5, .88, .95), (-.6, 2.5, 1.12, 1.25), (0, 2.5, 1.16, 1.3), (.6, 2.55, .95, 1.05), (1.1, 2.65, .6, .7), (1.5, 2.72, .32, .42)]
    bm, n = bmesh.new(), 16
    rings = [[bm.verts.new((w * sin(2 * pi * (i + .5) / n), y, z + h * cos(2 * pi * (i + .5) / n))) for i in range(n)] for y, z, w, h in rows]
    for k, (a, b) in enumerate(zip(rings, rings[1:])):
        for i in range(n):
            c = cos(2 * pi * (i + 1) / n)
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i])).material_index = 1 if c < -.55 else (2 if k in (2, 4) and c > -.2 else 0)
    bm.faces.new(rings[0][::-1]), bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, ["orange", "cream", "yellow"], 60)
    plate([(1.35, 2.72), (2.0, 3.7), (2.5, 3.95), (2.35, 2.85), (2.5, 1.75), (1.95, 1.9)], .12, "yellow", (-.06, 0, 0), (90, 0, 90), .03, 1)               # tail
    plate([(-.5, 3.6), (-.2, 4.35), (.5, 4.2), (.95, 3.3), (.2, 3.5)], .12, "yellow", (-.06, 0, 0), (90, 0, 90), .03, 1)
    lathe([(0, 0), (.3, .0), (.34, .1), (.2, .16), (0, .1)], ["darkred", "pink", "pink", "darkred"], (0, -1.3, 2.05), (100, 0, 0), 12)                          # a round mouth
    with at((0, .0, 3.62), (-6, 0, 0)):                                                                                                                            # its bowl, worn as a hat
        lathe([(0, .0), (.7, .0), (.78, .1), (.66, .14), (.6, .5), (.3, .62), (0, .64)], "noteB", n=14)
    skin([(-.42, .05, 1.0, .15, .18), (-.42, .05, 1.6, .26, .3)], "cream", None, 7), skin([(.42, .05, 1.0, .15, .18), (.42, .05, 1.6, .26, .3)], "cream", None, 7)


THINGS = {"Pizza": pizza, "Burger": burger, "Donut": donut, "Banana": banana, "Taco": taco, "Cake": cake, "IceCream": icecream, "Cheese": cheese, "Coffee": coffee,
          "Phone": phone, "Toilet": toilet, "Money": money, "Diamond": diamond, "Sock": sock, "Homework": book, "Fish": goldfish}

if __name__ == "__main__":
    W = "Walker"
    out = {W + "Eyes": eyes, W + "Lids": lids, W + "WingL": arm(1), W + "WingR": arm(-1), W + "LegL": leg(1), W + "LegR": leg(-1)}
    out.update({name + "Body": build for name, build in THINGS.items()})
    run({name: piece(build) for name, build in out.items()})

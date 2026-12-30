"""Things that grew legs and do not want to be caught: lunch, a phone, a toilet, somebody's homework.

Each one is a single body. Eyes, eyelids, arms and legs are shared by all of them (Walker...), and the game moves them to where the joints
in src/run/shared/PetArt.luau say. Feet on z 0, front towards -Y, the body starts at z 1.1 so that the legs disappear in it.
Usage: ../boss_desk/make.sh build ../creatures/things.py [names], with BOSSDESK set to the output folder.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *  # noqa: F403

EYE = (.33, -1.0, 2.6)                       # where the shared eyes are modelled


# ---------------------------------------------------------------- what they share

def eyes():
    for s in (-1, 1):
        gaze((s * EYE[0], EYE[1], EYE[2]), .335, (.2 - s * .06, .0), s * 7, .8, .54, n=16)


def lids():
    for s in (-1, 1):
        hood((s * EYE[0], EYE[1], EYE[2]), .335, LID, -27, s * 7, .8, s * -3, 16)


def arm(s):
    """A noodle with a felt glove, hanging down with the fingers curled."""
    def build():
        sweep(curve([(s * 1.02, 0, 2.3), (s * 1.3, -.01, 2.22), (s * 1.5, -.03, 1.95), (s * 1.55, -.08, 1.52)], 3), .1, "ink:rubber", 8)
        x, z = s * 1.56, 1.5
        torus((x, -.09, z - .02), .15, .085, "white:cloth", (6, 0, 0), 12, 6)
        hand = S.join(S.ball((x, -.1, z - .3), (.17, .24, .24)), S.rod((x, -.1, z - .1), (x, -.1, z - .3), .14, .2), k=.12)
        fingers = [S.path([(x + s * .03, -.1 + k, z - .4), (x + s * .05, -.13 + k * 1.15, z - .6 + abs(k) * .16), (x - s * .1, -.14 + k * 1.1, z - .7 + abs(k) * .2)], [.1, .105, .085], .04) for k in (-.17, 0, .17)]
        thumb = S.path([(x - s * .06, -.26, z - .24), (x - s * .12, -.4, z - .4), (x - s * .1, -.36, z - .55)], [.1, .095, .08], .04)
        clay(S.join(hand, *fingers, thumb, k=.035), (x - .4, -.62, z - .9), (x + .4, .3, z + .02), "white:cloth", 560, fine=64)
    return build


def leg(s):
    def build():
        x = s * .42
        sweep([(x, 0, 1.42), (x, .02, .9), (x, .05, .5)], .11, "ink:rubber", 8)
        spin([(.13, .4), (.2, .45), (.215, .53), (.175, .585), (.21, .64), (.225, .71), (.18, .77), (.225, .84), (.21, .91), (.12, .93)], "white:cloth", 12, c=(x, .06, 0))      # a sock that gave up
        with at((x, 0, 0), (0, 0, s * 10)):
            foot = [(.3 * (1 - .12 * cos(a) * (1 if cos(a) < 0 else .2)) * sin(a), -.16 - .6 * cos(a)) for a in (2 * pi * i / 18 for i in range(18))]
            plate(foot, .17, "white:rubber", b=.045, seg=2)
            shoe = inter(S.join(S.ball((0, -.42, .16), (.285, .34, .27)), S.ball((0, .1, .2), (.265, .32, .36)), S.rod((0, -.3, .3), (0, .08, .5), .13, .16), k=.22), plane((0, 0, .13), (0, 0, -1)), plane((0, .06, .53), (0, -.12, 1)), k=.03)
            toe = lambda p: np.linalg.norm(p - np.array((0, -.72, .1), np.float32), axis=1) - .37
            clay(shoe, (-.36, -.85, .08), (.36, .5, .7), "red:canvas", 420, lambda q: "white:rubber" if toe(np.array([q], np.float32))[0] < 0 else None, [toe], 64)
            top = lambda y: S.touch(shoe, (0, y, 2), (0, 0, -1))[2]
            for y in (-.3, -.19, -.08):                                                                  # laces
                sweep([(-.17, y + .05, top(y) - .055), (-.09, y + .02, top(y) + .012), (.09, y - .02, top(y) + .012), (.17, y - .05, top(y) - .055)], .026, "snow:cloth", 5)
            for q in (-1, 1):
                sweep(curve([(0, -.03, top(-.03) + .02), (q * .13, -.12, top(-.08) + .05), (q * .2, -.02, .42), (q * .06, 0, top(-.03) + .02)], 2), .02, "snow:cloth", 4)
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
    rr = random.Random(5)
    base = inter(plane((1.36, 0, 1.5), (2.86, 0, 1.3)), plane((-1.36, 0, 1.5), (-2.86, 0, 1.3)), plane((0, 0, 1.3), (0, 0, -1)), plane((0, .3, 0), (0, 1, 0)), plane((0, -.1, 0), (0, -1, 0)), k=.1)
    drips = [S.path([(x, -.08, 1.8), (x, -.26, 1.62), (x + .01, -.33, 1.46 - l * .5), (x + .01, -.3, 1.4 - l)], [.14, .1, .055, .07], .1) for x, l in ((-1.12, .02), (-.72, .4), (-.2, .0), (.5, .06), (1.0, .34))]
    lumps = [S.ball((x, -.1, z), (a, .06, b)) for x, z, a, b in ((-.6, 2.4, .3, .2), (.5, 2.55, .22, .24), (.05, 3.3, .2, .3), (-.1, 1.9, .4, .16), (.8, 1.85, .26, .2), (-.3, 3.05, .16, .2))]
    clay(S.join(base, *lumps, *drips, k=.12), (-1.5, -.6, .95), (1.5, .4, 4.45), "cheese:ceramic", 1150, lambda q: "crust:food" if q[1] > .08 else None, [lambda p: p[:, 1] - .08], 110)
    crust = S.rough(S.join(S.path([(-1.3, .06, 1.4), (-.5, .03, 1.33), (.4, .04, 1.36), (1.3, .06, 1.42)], [.27, .33, .34, .27], .2), S.ball((-.7, .0, 1.4), .34), S.ball((.75, .02, 1.4), .35), k=.15), .03, .5, 4)
    clay(crust, (-1.7, -.5, .9), (1.7, .55, 1.9), "crust:food", 640, None, (), 110)
    burnt = lambda x, z: front(crust, x, z)
    dots(burnt, [(-1.2, 1.36, .12, .7), (-.86, 1.24, .09), (-.16, 1.26, .14, .7), (.34, 1.4, .08), (.62, 1.24, .13, .7), (1.18, 1.4, .11, .8), (.98, 1.52, .06)], "woodM:food", .012, 8)
    dots(burnt, [(-1.2, 1.36, .07, .7), (-.16, 1.26, .08, .7), (.62, 1.24, .07, .7)], "woodD:food", .024, 7)
    face = lambda x, z: front(S.join(base, *lumps, k=.12), x, z)
    dots(face, [(-.98, 1.86, .07), (.32, 2.02, .06), (-.24, 2.2, .055), (.5, 3.05, .06), (-.4, 3.42, .05), (.16, 3.98, .05), (-.86, 2.3, .04), (.98, 1.98, .05), (-.1, 3.12, .04)], "coral:food", .012, 7)
    for x, z, r in ((-.8, 2.0, .28), (.86, 1.96, .27), (-.14, 3.48, .25), (.04, 4.02, .11)):                     # pepperoni with crisp rims
        y = face(x, z) or -.1
        with at((x, y - .02, z), (90 + rr.uniform(-5, 5), rr.uniform(-5, 5), 0)):
            lathe([(r * .9, -.03), (r, .0), (r * 1.02, .06), (r * .93, .09), (r * .84, .055), (0, .045)], ["darkred:ceramic", "darkred:ceramic", "red:ceramic", "patch:ceramic", "patch:ceramic"], n=13, angle=50)
            for u, v in ((.35, .1), (-.3, .35), (.0, -.42), (-.42, -.2)):
                ball((u * r, v * r, .055), (.035, .03, .018), "coral2:ceramic", n=6)
    for x, z, a in ((.4, 1.9, -18), (.24, 3.36, 20)):                                                                  # mushrooms, sliced
        with at((x, (face(x, z) or -.1) - .03, z), (0, a, 0)):
            plate([(-.055, -.2), (.055, -.2), (.05, 0), (.2, .0), (.21, .08), (.13, .19), (0, .23), (-.13, .19), (-.21, .08), (-.2, .0), (-.05, 0)], .07, "enamel:food", (0, .03, 0), UPRIGHT, .02, 1)
            plate([(-.13, .02), (.13, .02), (.09, .07), (-.09, .07)], .02, "driftw:food", (0, -.035, 0), UPRIGHT, 0)
    for x, z in ((-.7, 2.42), (.1, 1.72)):
        with at((x, (face(x, z) or -.1) - .02, z), (82, 6, 0)):
            tube((0, 0, 0), .045, .115, .075, "ink:ceramic", b=.02, n=10)
    for x, z, a, l in ((.6, 2.4, -52, .32), (-.34, 1.9, -30, .38)):                        # basil
        y = (face(x, z) or -.1) - .05
        with at((x, y, z), (0, a, 0)):
            sheet([[(q * w * l, -.05 * (1 - abs(q)) * 0 + .06 * abs(q) - .03 * sin(v * 3), (v - .5) * l * 1.3) for q in (-1, -.5, 0, .5, 1)] for v, w in ((0, .04), (.2, .3), (.45, .4), (.7, .3), (1, .02))], .025, "leafB:leaf")
            sweep([(0, -.03, -.6 * l), (0, -.05, .5 * l)], .014, "leafA:leaf", 4)
    yell((0, 2.38), .27, .32, lambda x, z: (face(x, z) or -.1) - .01)


def burger():
    """It has seen what happens to burgers."""
    rr = random.Random(4)
    lathe([(0, 1.04), (1.1, 1.04), (1.32, 1.12), (1.38, 1.28), (1.33, 1.42), (0, 1.44)], ["autumn:ceramic", "autumn:ceramic", "crust:ceramic", "enamel:food", "enamel:food"], n=24, angle=60)
    lathe([(1.2, 1.42), (1.4, 1.43), (1.42, 1.49), (1.2, 1.52)], ["berry:ceramic", "coonP:ceramic", "berry:ceramic"], n=24)
    patty = S.rough(S.pipe((0, 0, 1.7), 1.34, .22), .035, .28, 3)
    clay(lambda p: patty(p) - .1, (-1.6, -1.6, 1.4), (1.6, 1.6, 2.0), "trunkD:food", 640, None, (), 110, keep=lambda q: abs(q[2] - 1.7) < .19 or np.hypot(q[0], q[1]) > 1.25)
    grid = []                                                                                    # cheese that has given up at the corners
    for i in range(8):
        row = []
        for j in range(8):
            x, y = -1.3 + 2.6 * i / 7, -1.3 + 2.6 * j / 7
            c, q = rad(18), np.hypot(x, y)
            x, y = x * cos(c) - y * sin(c), x * sin(c) + y * cos(c)
            k = max(0, q - 1.36)
            f = (1.36 + .14 * min(1, k * 3)) / q if q > 1.36 else 1
            row.append((x * f, y * f, 1.94 - k * 1.45))
        grid.append(row)
    sheet(grid, .07, "bus:ceramic", None, None, None, 60)
    lathe([(0, 1.96), (1.3, 1.96), (1.42, 2.02), (1.42, 2.1), (1.3, 2.14), (0, 2.14)], ["tomato:ceramic"] * 2 + ["red:ceramic"] + ["tomato:ceramic"] * 2, n=24, angle=60)
    n, rows = 56, []
    for k, (q, z, w) in enumerate(((.95, 2.18, 0), (1.32, 2.2, .3), (1.52, 2.17, .8), (1.62, 2.1, 1.1))):
        rows.append([((q + .05 * w * sin(i * 2.1)) * sin(2 * pi * i / n), -(q + .05 * w * sin(i * 2.1)) * cos(2 * pi * i / n), z + .1 * w * sin(i * 1.35 + .4 * sin(i))) for i in range(n + 1)])
    sheet(rows, .04, ["leafB:leaf", "leafB:leaf", "lettuce:leaf"], None, "lettuce:leaf", lambda i, j: i, 60)
    dome = [(0, 2.2), (1.32, 2.2), (1.47, 2.3), (1.5, 2.56), (1.42, 2.86), (1.22, 3.2), (.9, 3.48), (.5, 3.65), (0, 3.7)]
    lathe(dome, ["enamel:food", "enamel:food", "crust:ceramic", "autumn:ceramic", "autumn:ceramic", "autumn:ceramic", "autumn:ceramic", "autumn:ceramic"], n=25, angle=70)
    rs, zs = [q for q, _ in dome[1:]], [z for _, z in dome[1:]]
    skin_ = lambda x, z: -float(max(np.interp(z, zs, rs) ** 2 - x * x, 0)) ** .5
    for i in range(48):                                                                                       # sesame
        a, z = i * 137.5, 3.62 - .92 * (i / 52) ** .8
        q = float(np.interp(z, zs, rs))
        x, y = q * sin(rad(a)), -q * cos(rad(a))
        if y < 0 and abs(x) < .78 and z < 3.32:
            continue
        ball((x, y, z), (.045, .03, .07), "shell:food", (-70 + (z - 2.6) * 60, rr.uniform(-30, 30), a), 5)
    top = [(x, 2.3 + .2 * (1 - (x / .4) ** 2)) for x in (-.38, -.28, -.14, 0, .14, .28, .38)]                # worried
    hole_ = drawing(top + [(.26, 2.25), (.13, 2.31), (0, 2.33), (-.13, 2.31), (-.26, 2.25)])
    onto(hole_, skin_, "darkred:skin", .02), line([(x, z + .02) for x, z in top], .035, "ink", skin_, 5, 2), line([(-.38, 2.3), (-.26, 2.24), (0, 2.32), (.26, 2.24), (.38, 2.3)], .025, "ink", skin_, 4, 2)
    with at((-.34, .1, 3.64), (4, -8, 0)):                                                                       # an olive on a stick
        sweep([(0, 0, -.1), (0, 0, .78)], .028, "woodL", 5), ball((0, 0, .2), (.24, .24, .21), "moss:ceramic", n=11), ball((-.04, -.21, .2), (.08, .05, .08), "red:ceramic", n=8)
        sheet([[(.03 + .42 * u - (.08 if u == 1 and v == .5 else 0), .05 * sin(u * 5), .5 + .28 * v) for u in (0, .33, .66, 1)] for v in (0, .5, 1)], .025, ["red:cloth", "snow:cloth"], None, None, lambda i, j: (i + j) % 2, 30)


def donut():
    """The hole is the mouth, and it is a surprised one."""
    c, R, r0 = np.array((0, 0, 2.55), np.float32), .92, .6

    def ring(r, flat=1.0):
        def f(p):
            q = p - c
            return np.sqrt((np.hypot(q[:, 0], q[:, 2]) - R) ** 2 + (q[:, 1] / flat) ** 2) - r
        return f

    def edge(p):                                                                      # how far the icing runs, on the outside and in the hole
        q = p - c
        t, out = np.arctan2(q[:, 2], q[:, 0]), np.hypot(q[:, 0], q[:, 2]) > R
        return q[:, 1] - np.where(out, -.14 + .15 * np.sin(t * 7 + .6) + .06 * np.sin(t * 4) + .2 * np.sin(t), -.1 + .06 * np.sin(t * 5))
    bites = [S.ball((1.12, -.1, 3.74), .5), S.ball((.7, -.1, 4.0), .3), S.ball((1.46, -.1, 3.4), .3), S.ball((.86, -.5, 3.6), .2), S.ball((1.12, -.5, 3.36), .2)]
    dough, icing = ring(r0, .98), ring(r0 + .065, 1.0)
    far = lambda p: dough(p) + .03
    clay(S.cut(dough, *bites, k=.02), (-1.6, -.7, .95), (1.6, .7, 4.15), "crust:food", 1000, lambda q: "shell:food" if far(np.array([q], np.float32))[0] < 0 else None, [far], 96)
    clay(S.cut(inter(icing, edge, lambda p: -dough(p) - .05, k=.07), *bites, k=.02), (-1.65, -.75, .9), (1.65, .4, 4.2), "pink:ceramic", 1550, None, (), 110)
    rr = random.Random(3)
    for i in range(70):
        t, q = i * 2.399963, rr.uniform(.7, 2.2)
        x, z = (R + .67 * cos(q)) * cos(t), (R + .67 * cos(q)) * sin(t)
        y = -.665 * sin(q)
        at_ = np.array([(x, y, 2.55 + z)], np.float32)
        if min(b(at_)[0] for b in bites) < .1 or (abs(x) < .75 and .55 < z < 1.35):
            continue
        up = Vector((cos(q) * cos(t), -sin(q), cos(q) * sin(t)))
        way = up.cross(Vector((rr.uniform(-1, 1), rr.uniform(-1, 1), rr.uniform(-1, 1)))).normalized() * .085
        m = Vector((x, y, 2.55 + z)) + up * .02
        bar(m - way, m + way, .036, ("yellow", "snow", "teal", "marine", "red", "lilac")[i % 6] + ":plastic", 5)
    tongue((0, -.44, 2.24), .28, rot=(28, 0, 0), long=.55)


def banana():
    """Dressed for the heat."""
    path = curve([(-.04, .14, 3.42), (-.08, .02, 3.05), (-.08, -.1, 2.55), (-.02, -.16, 2.05), (.16, -.14, 1.64), (.6, -.12, 1.32), (.98, -.12, 1.16)], 4)
    radii = [.5, .57, .63, .68, .71, .73, .74, .745, .75, .75, .745, .735, .72, .7, .67, .63, .58, .52, .46, .39, .32, .26, .21, .17, .15]
    P, T, X = frames(path)
    ring = lambda a: 1 + .07 * cos(5 * a) + .02 * cos(10 * a)
    bm, n, rows = bmesh.new(), 20, []
    for p, t, x, r in zip(P, T, X, radii):
        y = t.cross(x)
        rows.append([bm.verts.new(p + (x * cos(2 * pi * i / n) + y * sin(2 * pi * i / n)) * r * ring(2 * pi * i / n)) for i in range(n)])
    for j, (a, b) in enumerate(zip(rows, rows[1:])):
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i])).material_index = 1 if j > len(rows) - 5 else 0
    bm.faces.new(rows[0][::-1]), bm.faces.new(rows[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, ["yellow:plastic", "mustard:plastic"], 80)
    sweep([(.94, -.12, 1.15), (1.08, -.12, 1.09), (1.13, -.12, 1.07)], [.17, .19, .15], "trunkD:bark", 8)
    hull = S.path(path[::3], radii[::3], .1)
    skin_ = lambda x, z: front(hull, x, z)
    dots(skin_, [(-.5, 2.9, .04, 1.5), (-.6, 2.45, .03, 1.8), (-.44, 2.2, .055, 1.3), (-.56, 1.98, .025), (-.28, 1.98, .028, 1.4), (-.34, 1.56, .045, 1.2), (.06, 1.36, .055, .7), (.34, 1.3, .03), (.48, 1.62, .06, .9), (.68, 1.36, .035), (.44, 2.3, .035, 1.6), (.56, 2.02, .05, 1.3), (.36, 1.95, .025), (.24, 1.6, .025), (.5, 2.72, .03, 1.7), (.58, 1.18, .035, .6), (-.1, 1.16, .03, .6), (-.4, 2.6, .025, 1.6), (-.2, 1.3, .03), (.62, 1.75, .028)], "trunkD:plastic")
    dots(skin_, [(-.44, 2.2, .085, 1.3), (.06, 1.36, .09, .7), (.48, 1.62, .09, .9), (.56, 2.02, .08, 1.3), (-.34, 1.56, .07, 1.2)], "mustard:plastic", .004, 8)
    spin([(.5, 3.1), (.47, 3.4), (.44, 3.7), (.39, 3.98), (.29, 4.23), (.14, 4.37), (0, 4.4)], "shell:food", 18, lambda a, j, z: (.03 if round(a / (2 * pi) * 18) % 3 else -.05) * min(1, (4.4 - z)), c=(-.06, .2, 0))       # the fruit
    for a, far, drop, w0 in ((-80, 1.3, .95, .4), (-30, 1.0, .72, .36), (58, 1.25, .9, .4), (168, 1.2, .8, .42)):                                                          # peel, with its pale side up
        with at((-.05, .13, 0), (0, 0, a)):
            grid = []
            for y, z, w in ((-.4, 3.0, .92), (-.5, 3.3, 1), (-.62, 3.52, 1), (-.62 - far * .24, 3.62, .95), (-.62 - far * .46, 3.52, .85), (-.62 - far * .62, 3.52 - drop * .42, .66), (-.62 - far * .68, 3.52 - drop * .82, .4), (-.62 - far * .66, 3.52 - drop, .12)):
                grid.append([(w * w0 * q, y - .1 * w * (1 - q * q), z + .03 - .13 * w * q * q) for q in (-1, -.5, 0, .5, 1)])
            sheet(grid[::-1], [.06, .08, .09, .1, .1, .1, .1, .1], "shell:food", "yellow:plastic", "cheese:food", None, 80)
    with at((-.12, front(hull, -.12, 1.78) - .005, 1.78), (-8, 0, -18)):                                                                        # where it was bought
        with at((0, 0, 0), UPRIGHT):
            lathe([(.2, 0), (.2, .025), (.17, .035), (.17, .03), (0, .03)], ["glazeL:plastic", "glazeL:plastic", "royal:plastic", "royal:plastic"], n=16)
        sheet([[(-.1 + .2 * t, -.045, -.05 + .16 * t * t + w) for t in (0, .35, .7, 1)] for w in (-.025, .03)], .015, "yellow")
    smile((-.02, 2.2), .23, skin_)


def taco():
    """Folded, and proud of it."""
    width = lambda z: .2 + .4 * np.sqrt(np.clip((z - 1.08) / 1.6, 0, 1))
    disc = lambda p: np.hypot(p[:, 0] / 1.06, p[:, 2] - 1.16) - 1.62
    form = S.cut(inter(disc, plane((0, 0, 1.1), (0, 0, -1)), lambda p: np.abs(p[:, 1]) - width(p[:, 2]), k=.12), lambda p: np.maximum(np.abs(p[:, 1]) - width(p[:, 2]) + .13, 1.32 - p[:, 2]), k=.04)
    clay(S.rough(form, .012, .35, 2), (-1.85, -.75, 1.0), (1.85, .75, 2.9), "bus:food", 950, None, (), 110)
    skin_ = lambda x, z: front(form, x, z)
    spots = [(-1.2, 1.5, .09), (-.86, 1.86, .06), (1.15, 1.6, .1), (.86, 2.12, .07), (-1.3, 1.95, .05), (.62, 1.36, .06), (-.55, 1.35, .05), (1.4, 1.32, .06), (-1.02, 2.2, .07), (-.1, 1.26, .05), (.98, 1.34, .04)]
    dots(skin_, spots, "autumn:food", .01, 8), dots(skin_, [(x, z, q * .5) for x, z, q in spots[::2]], "woodM:food", .02, 6)
    rr = random.Random(9)
    for i in range(11):                                                                                            # what is in it: meat, lettuce, tomato
        a = rad(12 + i * 15.6)
        x, z = 1.55 * cos(a), 1.14 + 1.46 * sin(a)
        ico((x, rr.uniform(-.06, .06), z), (.23, .3, .2), "trunkD:food", 1, .3, 1.3, (0, 90 - math.degrees(a), 0), seed=i) if i in (0, 1, 9, 10) else None
    for k, y in enumerate((-.26, .22)):
        grid = []
        for i in range(45):
            a = rad(17 + i * 146 / 44)
            row = []
            for j, q in enumerate((1.3, 1.66, 1.86)):
                w = .1 * j * sin(i * .98 + k) * (1.5 if j == 2 else 1)
                q += .035 * j * sin(i * 1.4 + k) + .06 * j * sin(i * .45 + 2 * k)
                row.append((q * cos(a) * 1.03, y * (1 + .1 * j) + w * .7, 1.16 + q * sin(a)))
            grid.append(row)
        sheet(grid, .03, ["leafB:leaf", "lettuce:leaf"], None, "lettuce:leaf", lambda i, j: j, 70)
    for x, y, t, q in ((-1.15, -.12, 50, .15), (-.72, .1, 12, .17), (-.3, -.2, 30, .15), (.5, .16, 20, .15), (.98, -.1, -40, .16), (1.32, .08, -50, .13), (-1.42, .1, 62, .13)):
        z = 1.16 + 1.8 * (max(0, 1 - (x / 1.86) ** 2)) ** .5
        box((x, y, z), (q * 2,) * 3, "tomato:ceramic", .035, (rr.uniform(-20, 20), t, rr.uniform(0, 60)), 1)
    for i in range(20):                                                                                               # cheese, from a bag
        a = rad(rr.uniform(25, 155))
        x, y, z = 1.8 * cos(a), rr.uniform(-.5, .1), 1.2 + 1.8 * sin(a)
        d = Vector((rr.uniform(-1, 1), rr.uniform(-.6, .2), rr.uniform(-.8, .2))).normalized() * .2
        m = Vector((x, y, z))
        bar(m - d, m + d, .045, "yellow:ceramic", 4)
    cream = S.join(S.ball((-.5, -.3, 2.84), (.32, .24, .13)), S.path([(-.52, -.52, 2.78), (-.54, -.64, 2.56), (-.54, -.63, 2.34)], [.14, .1, .1], .08), S.ball((-.3, -.44, 2.78), (.16, .14, .12)), k=.14)
    clay(cream, (-1, -.9, 2.1), (.1, .1, 3.1), "snow:ceramic", 260, None, (), 60)
    with at((.72, .02, 2.72), (0, 24, 8)):                                                                               # lime
        plate(arcpts(.46, 0, 180, 12), .2, "leafB:ceramic", (0, .1, 0), UPRIGHT, .03, 1)
        plate(arcpts(.4, 0, 180, 12), .02, "enamel:ceramic", (0, -.1, .02), UPRIGHT, 0)
        for k in range(5):
            a = 18 + k * 36
            plate([(0.05 * cos(rad(a)), .04 + .05 * sin(rad(a))), (.35 * cos(rad(a - 14)), .03 + .34 * sin(rad(a - 14))), (.35 * cos(rad(a + 14)), .03 + .34 * sin(rad(a + 14)))], .02, "lettuce:ceramic", (0, -.12, .02), UPRIGHT, 0)
    yell((0, 1.72), .3, .4, skin_)


def cake():
    """The last slice, with a candle on it."""
    r_ = random.Random(8)

    def slab(z, h, grow, m, b, wob=.02):
        out, pts = [], [(-1.15 - grow, -.95 - grow * .8), (1.15 + grow, -.95 - grow * .8), (.16 + grow * .6, 1.32 + grow), (-.16 - grow * .6, 1.32 + grow)]
        for i, (x, y) in enumerate(pts):
            u, v = pts[(i + 1) % 4]
            n = 7 if i != 2 else 1
            out += [(x + (u - x) * k / n + r_.uniform(-wob, wob), y + (v - y) * k / n + r_.uniform(-wob, wob)) for k in range(n)]
        plate(out, h, m, (0, 0, z), b=b, seg=2 if b > .04 else 1)
    for z in (1.06, 1.68, 2.3):
        slab(z, .42, 0, "trunkD:food", .03)
        for _ in range(9):                                                                     # crumbs and air
            x, w = r_.uniform(-1.05, 1.05), r_.uniform(.03, .055)
            dots(lambda a, b: -.955, [(x, z + r_.uniform(.09, .34), w, r_.uniform(.6, 1.0))], r_.choice(("soil:food", "ink:food", "trunk:food")), .012, 6)
    for z in (1.46, 2.08):
        slab(z - .03, .27, .06, "shell:food", .1, .035)
        slab(z + .19, .07, .05, "red:ceramic", .03, .035)
    tri = inter(plane((0, -1.02, 0), (0, -1, 0)), plane((1.22, -1.0, 0), (2.42, 1.0, 0)), plane((-1.22, -1.0, 0), (-2.42, 1.0, 0)), plane((0, 1.42, 0), (0, 1, 0)), k=.16)
    top = inter(tri, plane((0, 0, 3.0), (0, 0, 1)), plane((0, 0, 2.7), (0, 0, -1)), k=.14)
    drips = [S.path([(x, -1.0, 2.8), (x + d, -1.05, 2.7 - l * .5), (x + d, -1.04, 2.7 - l)], [.13, .11, .13], .05) for x, l, d in ((-1.06, 1.02, 0), (-.78, .42, 0), (-.54, .3, .0), (.62, .2, 0), (.9, .46, 0), (1.08, .22, 0))]
    side = [S.path([(sx * 1.0, .0 - .5, 2.8), (sx * (1.02), -.5, 2.7 - l)], [.13, .12], .05) for sx, l in ((-1, .55), (1, .7))] + [S.path([(sx * .58, .55, 2.8), (sx * .58, .56, 2.75 - l)], [.13, .12], .05) for sx, l in ((-1, .85), (1, .4))]
    clay(S.join(top, *drips, *side, k=.1), (-1.4, -1.3, 1.5), (1.4, 1.6, 3.1), "pink:ceramic", 1300, None, (), 96)
    face = lambda x, z: -.985
    for r, z, k in ((.43, 3.03, 0), (.34, 3.18, 40), (.22, 3.32, 80)):                    # cream from a bag
        spin([(r - .14, z - .1), (r, z - .06), (r + .04, z + .02), (r - .06, z + .12), (r - .16, z + .13)], "shell:food", 16, lambda a, j, q, k=k: (.035 * cos(8 * a + j * 1.2 + k), .02 * sin(8 * a + k)), (-.42, .18, 0), angle=80)
    ball((-.42, .18, 3.58), (.23, .23, .22), "red:ceramic", n=14), ball((-.5, .0, 3.68), (.05, .025, .05), "snow:ceramic", (-50, 0, 0), 6)
    sweep(curve([(-.42, .18, 3.74), (-.5, .16, 3.98), (-.72, .1, 4.14)], 3), .026, "darkgreen", 5)
    with at((.48, -.32, 2.95)):
        cyl((0, 0, .38), .095, .82, "snow:plastic", b=.02, n=10)
        for k in range(2):
            rope_ = [(.098 * cos(a), .098 * sin(a), .02 + a / (2 * pi) * .3) for a in (k * pi + 2 * pi * i / 9 for i in range(23)) if .02 + a / (2 * pi) * .3 < .8]
            sweep([(x, y, z - k * .15 + .03) for x, y, z in rope_], .034, "marine:plastic", 4)
        cyl((0, 0, .84), .015, .1, "ink", b=0, n=5)
        lathe([(0, 0), (.1, .1), (.105, .2), (.05, .36), (0, .48)], "g_warm", (0, 0, .85), n=9)
    yell((0, 1.66), .32, .4, lambda x, z: -1.03)


def icecream():
    """Three scoops, no regrets."""
    rows = [(0, .98), (.24, 1.0), (.36, 1.12), (.56, 1.42), (.92, 2.3), (1.1, 3.08), (1.15, 3.32), (1.08, 3.4), (.9, 3.36), (0, 3.3)]
    lathe(rows, "straw:food", n=22, angle=60)
    rs, zs = [q for q, _ in rows[1:7]], [z for _, z in rows[1:7]]
    rad_ = lambda z: float(np.interp(z, zs, rs))
    for i in range(11):                                                                                                 # the waffle
        for d in (-1, 1):
            sweep([((rad_(z) + .012) * sin(2 * pi * i / 11 + d * (z - 1.9) * .62), -(rad_(z) + .012) * cos(2 * pi * i / 11 + d * (z - 1.9) * .62), z) for z in (1.9, 2.25, 2.6, 2.95, 3.3)], .03, "autumn:food", 4)
    lathe([(.24, .96), (.4, 1.1), (.61, 1.42), (.83, 1.96), (.85, 2.02), (.78, 2.02)], "enamel:paper", n=22, angle=60)          # paper
    for z in (1.58, 1.74):
        n = 22
        sheet([[((np.interp(z + w + .12 * sin(2 * pi * j / n), (1.1, 1.42, 1.96), (.4, .61, .83)) + .014) * sin(2 * pi * j / n), -(np.interp(z + w + .12 * sin(2 * pi * j / n), (1.1, 1.42, 1.96), (.4, .61, .83)) + .014) * cos(2 * pi * j / n), z + w + .12 * sin(2 * pi * j / n)) for j in range(n + 1)] for w in (0, .07)], .012, "red:paper")
    scoops = (("pink:food", (-.5, .02, 3.72), .74, 5, "patch:food"), ("mint:food", (.58, .06, 3.7), .64, 9, "trunkD:food"), ("shell:food", (.02, .12, 4.3), .7, 2, None))
    for m, c, q, seed, bits in scoops:
        skirt = [S.ball((c[0] + q * .92 * sin(a), c[1] - q * .92 * cos(a), c[2] - q * .42 - .06 * sin(a * 3 + seed)), .17) for a in (2 * pi * i / 9 for i in range(9))]
        drips = [S.rod((c[0] + q * sin(a), c[1] - q * cos(a), c[2] - q * .4), (c[0] + q * 1.0 * sin(a), c[1] - q * 1.0 * cos(a), c[2] - q * .4 - l), .12, .1) for a, l in (((-1.3, .5), (-.75, .3)) if seed == 5 else ((1.2, .42),) if seed == 9 else ())]
        form = S.rough(S.join(S.ball(c, (q, q, q * .92)), *skirt, *drips, k=.13), .018, .22, seed)
        clay(form, [v - q - .3 for v in c[:2]] + [c[2] - q - .4], [v + q + .3 for v in c[:2]] + [c[2] + q + .2], "noteG:food" if m[0] == "m" else m, 440, None, (), 76)
        if bits:
            for p_, way in around(c, (2, 2, 2), [(50, 4, -60, 200), (20, 5, -90, 130), (-6, 4, -90, 100)]):
                hit = S.touch(form, p_, way, 9)
                if hit and hit[2] > 3.3:
                    ball(hit, (.055, .055, .045), bits, (rnd.uniform(0, 90), 0, rnd.uniform(0, 90)), 4)
    c = (.02, .12, 4.3)
    sauce = S.join(inter(S.ball(c, (.75, .75, .7)), plane((0, 0, 4.62), (0, 0, -1)), k=.08), *[S.path([(c[0] + .62 * sin(a), c[1] - .62 * cos(a), 4.64), (c[0] + .74 * sin(a), c[1] - .74 * cos(a), 4.42), (c[0] + .74 * sin(a), c[1] - .74 * cos(a), 4.42 - l)], [.11, .1, .085], .06) for a, l in ((-1.1, .2), (-.35, .34), (.5, .12), (1.2, .3), (2.2, .2), (3.1, .3), (4.1, .16))], k=.08)
    clay(sauce, (-.95, -.9, 3.8), (1, 1.1, 5.1), "trunkD:ceramic", 600, None, (), 80)
    ball((.02, .08, 5.1), (.2, .2, .19), "red:ceramic", n=12), sweep(curve([(.02, .08, 5.24), (.08, .06, 5.42), (.24, .04, 5.48)], 2), .024, "darkred", 5), ball((-.05, -.08, 5.16), (.04, .02, .05), "snow:ceramic", n=4)
    with at((.78, .3, 3.9), (-6, 24, 0)):                                                                                       # a wafer
        cyl((0, 0, .5), .13, 1.2, "straw:food", b=.02, n=8)
        for k in range(4):
            sweep([(.135 * cos(a), .135 * sin(a), .0 + k * .28 + a * .05) for a in (2 * pi * i / 9 for i in range(10))], .035, "trunk:food", 4)
    smile((0, 2.62), .24, lambda x, z: -float(max(rad_(z) ** 2 - x * x, 0)) ** .5 - .05)


def cheese():
    """A wedge. Something small has been here first."""
    rim = lambda p: 2.35 - np.linalg.norm(p[:, :2] - np.array((.92, -.35), np.float32), axis=1)                # how far inside the rind
    wedge = inter(plane((0, -.8, 0), (0, -1, 0)), plane((-1.38, 1.1, 0), (1.12, 2.75, 0)), plane((-1.4, 0, 3.4), (.24, 0, 1)), plane((0, 0, 1.06), (.03, 0, -1)), lambda p: -rim(p), plane((1.5, 0, 0), (1, 0, 0)), k=.13)
    holes = [((-1.02, -.88, 2.62), .27), ((-.72, -.9, 1.98), .29), ((-.98, -.86, 1.36), .15), ((-.28, -.88, 1.42), .19), ((.92, -.92, 1.72), .29), ((-.52, -.86, 2.98), .12),
             ((-.62, -.18, 3.32), .3), ((.08, -.42, 3.26), .25), ((-.95, .42, 3.4), .2), ((.55, -.1, 3.14), .2), ((.02, .2, 3.2), .15), ((-.35, .85, 2.3), .27), ((.45, .5, 1.7), .24), ((-1.0, 1.0, 1.7), .2)]
    bites = [((1.42, -.55, 2.92), .46), ((1.6, -.55, 2.4), .3), ((1.0, -.5, 3.14), .22), ((1.62, -.72, 2.06), .16), ((1.12, -.84, 2.7), .14)]
    gone = [S.ball(c, r) for c, r in holes]
    form = S.cut(wedge, *gone, *[S.ball(c, r) for c, r in bites], k=.04)
    clay(form, (-1.6, -1.05, .95), (1.7, 1.25, 3.5), "cheese:food", 3000, lambda q: "straw:food" if wedge(np.array([q], np.float32))[0] < -.035 and any(h(np.array([q], np.float32))[0] < .05 for h in gone) else "orange:plastic" if rim(np.array([q], np.float32))[0] < .17 else None,
         [lambda p: wedge(p) + .035, lambda p: rim(p) - .17], 110)
    smile((0, 1.72), .26, lambda x, z: front(wedge, x, z))


def coffee():
    """Paper cup, far too much of it."""
    spin([(0, 1.05), (.8, 1.05), (.86, 1.1), (.92, 1.6), (.99, 2.2), (1.08, 2.9), (1.13, 3.38), (1.0, 3.42)], "ceramic:paper", 24, lambda a, j, z: -.05 * np.exp(-((a - 5.3) / .3) ** 2 - ((z - 2.95) / .3) ** 2) if j > 1 else 0, angle=60)
    spin([(.86, 1.42), (.95, 1.42), (.965, 1.5), (1.045, 2.3), (1.05, 2.4), (.95, 2.4)], "tan:canvas", 40, lambda a, j, z: (.008 * (1 if round(a / (2 * pi) * 40) % 2 else -1) if 0 < j < 5 else 0, -.16 * np.exp(-((min(a, 2 * pi - a)) / .36) ** 2) if j in (4, 5) else 0), angle=30)
    lathe([(1.1, 3.32), (1.24, 3.34), (1.27, 3.42), (1.24, 3.5), (1.17, 3.53), (1.15, 3.6), (1.09, 3.63), (1.06, 3.84), (1.0, 3.92), (.93, 3.9), (.9, 3.8), (0, 3.8)], "ink:plastic", n=26, angle=40)
    hull = lambda x, z: -float(np.interp(z, (1.05, 1.1, 1.6, 2.2, 2.9, 3.4), (.8, .86, .92, .99, 1.08, 1.13)) ** 2 - x * x) ** .5 if abs(x) < .8 else None
    wrap = lambda x, z: -float(np.interp(z, (1.42, 2.4), (.965, 1.07)) ** 2 - x * x) ** .5 if abs(x) < .9 else None
    spill = S.join(S.path([(.3, -.35, 3.78), (.42, -.4, 4.02), (.62, -.42, 4.2), (.84, -.46, 4.34)], [.17, .1, .08, .1], .1), S.ball((.92, -.47, 4.42), .13), S.path([(.44, -.38, 4.0), (.7, -.34, 4.05), (.9, -.32, 3.98)], [.07, .05, .07], .05), S.path([(.4, -.6, 3.8), (.56, -.9, 3.78), (.62, -1.12, 3.6), (.64, -1.14, 3.36)], [.12, .1, .08, .1], .06), k=.12)
    clay(spill, (0, -1.4, 3.1), (1.2, 0, 4.7), "trunk:ceramic", 620, None, (), 72)
    sweep(curve([(-.12, -.42, 3.78), (-.24, -.42, 4.02), (.0, -.4, 4.28), (-.2, -.38, 4.52), (-.06, -.36, 4.72), (-.12, -.36, 4.86)], 4), [.05, .1, .13, .15, .155, .15, .145, .15, .155, .15, .14, .12, .11, .1, .09, .08, .07, .06, .05, .035, .015], "snow:cloth", 8)        # steam, solid enough to see
    write("BOSS", (.26, 1.72), .42, "ink:paper", wrap, HAND, 7, 1, .02), line([(.0, 1.48), (.26, 1.5), (.54, 1.55)], .018, "ink", wrap, 4, 2)
    ring = [(-.52 + .2 * cos(a), 1.78 + .22 * sin(a)) for a in (2 * pi * i / 14 for i in range(13))]                       # somebody put a cup on the cup
    line(ring, .022, "bark:paper", wrap, 4, 1), line([(-.44, 1.58), (-.43, 1.46)], .02, "bark:paper", wrap, 4, 1)
    dots(wrap, [(-.24, 1.64, .03), (-.74, 1.6, .025)], "bark:paper")
    yell((0, 2.22), .3, .32, lambda x, z: min(hull(x, z) or 0, wrap(x, z) or 0) - .01, 5)


# ---------------------------------------------------------------- things people miss

def phone():
    """One per cent, 37 missed calls, dropped only once."""
    case = S.block((0, .02, 2.72), (2.3, .62, 3.36), .26)
    corners = [S.block((sx * .915, .02, 2.72 + sz * 1.445), (.62, .69, .62), .2) for sx in (-1, 1) for sz in (-1, 1)]
    form = S.cut(S.join(case, *corners, k=.1), S.block((0, -.5, 2.72), (2.0, .74, 3.06), .2), k=.05)
    clay(form, (-1.4, -.5, .95), (1.4, .5, 4.55), "yellow:rubber", 1500, None, (), 92)
    for z, h in ((3.32, .42), (2.78, .42)):                                                                               # buttons
        rbox((-1.17, 0, z), (.12, .26, h), "mustard:rubber", .05, .04, seg=2, bseg=1)
    face = lambda x, z: -.22
    with at((0, -.1, 1.28), UPRIGHT):
        plate(soft([(-1.02, -.07), (1.02, -.07), (1.02, 2.95), (-1.02, 2.95)], .2, 4, True), .1, "ink:ceramic", b=.02, seg=1)
        plate(soft([(-.95, .0), (.95, .0), (.95, 2.88), (-.95, 2.88)], .16, 4, True), .02, "royal:ceramic", (0, 0, .1), b=0)
        plate([(-.86, 1.1), (-.86, .24), (-.7, .07), (.55, .07)], .012, "navy:ceramic", (0, 0, .115), b=0)                       # the light falls across the glass
        plate([(.86, 2.2), (.86, 2.68), (.72, 2.81), (-.1, 2.81)], .012, "marine:ceramic", (0, 0, .115), b=0)
    with at((-.5, -.2, 3.78), (0, 0, 0)):                                                                                  # two lenses
        with at((0, 0, 0), UPRIGHT):
            plate(soft([(-.24, -.42), (.24, -.42), (.24, .3), (-.24, .3)], .12, 3, True), .08, "navy:metal", b=.03, seg=1)
        for z in (.13, -.21):
            with at((0, -.07, z), UPRIGHT):
                lathe([(.17, 0), (.17, .07), (.14, .09), (.11, .05), (0, .05)], ["gunmetal", "steel", "ink:ceramic", "ink:ceramic"], n=14)
                ball((-.03, .04, .06), (.03, .03, .012), "glazeL:ceramic", n=6)
    for a, b, c, d, m in ((.3, .74, 3.44, 3.48, "snow"), (.3, .74, 3.62, 3.66, "snow"), (.3, .34, 3.46, 3.64, "snow"), (.7, .74, 3.46, 3.64, "snow"), (.36, .44, 3.50, 3.60, "red"), (.75, .79, 3.51, 3.59, "snow")):       # the battery
        box(((a + b) / 2, -.225, (c + d) / 2), (b - a, .02, d - c), m, 0)
    for pts in ([(.6, 4.14), (.62, 3.98), (.55, 3.8)], [(.93, 3.96), (.62, 3.98), (.36, 4.04), (.12, 3.98)], [(.62, 3.98), (.82, 3.8), (.8, 3.62), (.93, 3.4)], [(.62, 3.98), (.42, 4.14)], [(.62, 3.98), (.84, 4.14)], [(.46, 4.02), (.47, 3.9), (.58, 3.87), (.72, 3.89), (.77, 3.97), (.7, 4.06), (.6, 4.08), (.46, 4.02)]):
        sweep([(x, -.228, z) for x, z in pts], .013, "snow:ceramic", 3)
    with at((0, -.24, 1.78), (0, -4, 0)):
        with at((0, 0, 0), UPRIGHT):
            plate(soft([(-.78, -.36), (.78, -.36), (.78, .36), (-.78, .36)], .07, 2, True), .05, "enamel:paper", b=.015, seg=1)
        write("37 MISSED", (0, .15), .27, "ink:paper", lambda x, z: -.05, HAND), write("CALLS", (0, -.15), .27, "ink:paper", lambda x, z: -.05, HAND)
    smile((0, 2.33), .19, face, -1)


def toilet():
    """Nobody asks how its day was."""
    c = "ceramic:ceramic"
    lathe([(.6, 1.0), (.68, 1.0), (.72, 1.08), (.62, 1.3), (.66, 1.55), (.9, 1.86), (1.14, 2.12), (1.2, 2.32), (1.12, 2.38), (.8, 2.36), (.7, 2.2), (0, 2.12)], [c] * 10 + ["water:ceramic"], (0, -.3, 0), n=26, scale=(1, 1.14, 1), angle=50)
    with at((0, -.3, 2.36), (0, 0, 0), (1, 1.14, 1)):
        lathe([(.76, .04), (.8, .0), (1.2, .0), (1.25, .05), (1.25, .12), (1.18, .17), (.84, .17), (.76, .12), (.76, .04)], "ceramic:plastic", n=26, angle=45), lathe([(.78, .03), (0, .03)], "water:ceramic", n=20)
    for x, y, q in ((.2, -.72, .15), (-.18, -.6, .1), (.42, -.5, .08), (-.36, -.86, .075), (.02, -.98, .065)):                      # bubbles
        ball((x, y, 2.42 + q * .5), q, "shell:ceramic" if q > .1 else "snow:ceramic", n=9)
    tank = S.block((0, .98, 2.78), (2.16, .84, 1.72), .16)
    clay(S.join(tank, S.block((0, .5, 1.9), (1.2, .8, 1.3), .2), k=.15), (-1.2, .1, 1.1), (1.2, 1.5, 3.8), c, 330, None, (), 72)
    rbox((0, .98, 3.62), (2.34, .98, .24), c, .22, .09, seg=3, bseg=2)
    with at((-.72, .5, 3.3)):                                                                                                       # the handle
        cyl((0, 0, 0), .12, .12, "chrome", UPRIGHT, .03, 10), sweep([(0, -.08, 0), (-.16, -.12, -.01), (-.36, -.12, -.04)], [.05, .05, .07], "chrome", 7)
    with at((0, .44, 2.44), (-4, 0, 0)):                                                                                              # the lid is its forehead
        lid_ = [(1.13 * sin(a) * (1 - .06 * cos(a)), .84 - .98 * cos(a)) for a in (2 * pi * i / 28 for i in range(28))]
        plate(lid_, .17, "ceramic:plastic", (0, .1, 0), UPRIGHT, .06, 2)
        plate([(x * .84, .84 + (z - .84) * .84) for x, z in lid_], .02, c, (0, -.07, 0), UPRIGHT, .015, 1)
    for s in (-1, 1):
        rbox((s * .42, .3, 2.44), (.26, .24, .2), "ceramic:plastic", .08, .05, seg=2)
    rr = random.Random(2)
    lathe([(.6, 1.02), (1.1, 1.0), (1.2, 1.08), (1.14, 1.2), (1.0, 1.24), (.6, 1.2)], "pink:fur", (0, -.3, 0), n=20, scale=(1, 1.12, 1), angle=80)
    for k, (q, z, n) in enumerate(((1.18, 1.1, 17), (1.04, 1.22, 4))):                                                                       # its bath mat
        for i in range(n):
            a = 2 * pi * (i + .5 * k) / n
            ico(((q + rr.uniform(-.03, .03)) * sin(a), -.3 - (q + rr.uniform(-.03, .03)) * 1.12 * cos(a), z + rr.uniform(-.03, .03)), (.15, .15, .1), "pink:fur" if (i + k) % 3 else "noteP:fur", 0, rot=(0, 0, i * 40), seed=i)
    with at((1.12, -.78, 1.98), (0, 0, 48)):                                                                                             # paper
        sweep(curve([(-.36, .14, .1), (-.4, -.16, .12), (-.34, -.2, 0), (0, -.2, 0), (.36, -.2, 0)], 2), .04, "chrome", 6)
        tube((-.28, -.2, 0), .07, .21, .54, "snow:paper", (0, 90, 0), .02, 14)
        sheet([[(-.27 + .52 * u, -.2 - .215 + .02 * sin(v * 6), .02 - v * .72 - (.05 * (round(u * 4) % 2) if v == 1 else 0)) for u in (0, .25, .5, .75, 1)] for v in (0, .3, .6, 1)][::-1], .02, "snow:paper")
    with at((-1.16, .72, 2.0), (0, 0, 0)):                                                                                                  # for emergencies
        cyl((0, 0, .72), .075, 1.62, "woodL", b=.04, n=9), lathe([(.09, .1), (.14, .02), (.16, -.1), (.36, -.24), (.42, -.42), (.36, -.5), (.3, -.46), (0, -.34)], "red:rubber", n=16, angle=50)
        torus((.04, 0, .86), .13, .05, "leatherL", n=10, k=5), box((.0, -.14, .86), (.16, .06, .16), "brass", .02, seg=1)
    yell((0, 2.84), .25, .27, lambda x, z: .34 + (z - 2.44) * .07)


def money():
    """A sack of it, and more on top."""
    prof = [(0, 1.02), (.72, 1.0), (1.08, 1.1), (1.32, 1.34), (1.44, 1.72), (1.43, 2.1), (1.3, 2.5), (1.06, 2.86), (.78, 3.12), (.6, 3.28), (.55, 3.38), (.62, 3.5), (.82, 3.66), (1.0, 3.8), (1.03, 3.87), (.94, 3.87), (.72, 3.72), (.5, 3.55), (0, 3.5)]
    fold = lambda z: 0 if z < 2.3 else min(1, (z - 2.3) / .8) * .07 if z < 3.45 else .06
    spin(prof, "tan:canvas", 28, lambda a, j, z: (fold(z) * cos(14 * a) * (1 if j < 15 else .5) + (.03 * sin(3 * a + z * 2) if 1 < j < 9 else 0), .05 * sin(4 * a + 1) if 11 < j < 16 else 0), deep=.93, angle=75)
    rs, zs = [p[0] for p in prof[1:11]], [p[1] for p in prof[1:11]]

    def skin_(x, z):
        r = np.interp(z, zs, rs)
        return -.93 * (r * r - x * x) ** .5 - .02 if abs(x) < r else None
    rope([(.66 * sin(a), -.63 * cos(a), 3.38 + .02 * sin(a)) for a in (2 * pi * i / 26 for i in range(27))], .1, "red:cloth")
    ball((-.42, -.57, 3.36), (.16, .13, .16), "red:cloth", n=9)
    for pts in ([(-.42, -.6, 3.36), (-.8, -.76, 3.5), (-1.22, -.74, 3.32), (-1.14, -.8, 3.02), (-.76, -.8, 3.12), (-.44, -.62, 3.32)], [(-.42, -.62, 3.34), (-.76, -.86, 3.02), (-.98, -.98, 2.66), (-1.04, -1.02, 2.46)], [(-.4, -.64, 3.34), (-.6, -.94, 3.04), (-.76, -1.1, 2.7)]):
        rope(curve(pts, 4), .068, "red:cloth", k=5)
    for x, y, t, r, h in ((-.52, .02, -20, 14, .0), (-.16, -.1, -5, -10, .12), (.14, .22, 6, 12, .1), (.42, -.02, 20, 8, .04), (-.3, .36, -12, -8, .06)):       # a bill has a frame, a number and somebody important
        with at((x, y, 3.42 + h), (6, t, r)):
            sheet([[(q * .36, -.06 * q * q - .05 * v, v * .98) for q in (-1, -.33, .33, 1)] for v in (0, .5, 1)], .035, "noteG:paper")
            box((0, -.075, .55), (.56, .02, .76), "leafB:paper", 0), box((0, -.09, .55), (.47, .02, .67), "noteG:paper", 0), cyl((0, -.1, .56), .18, .03, "leafB:paper", UPRIGHT, 0, 10)
            cyl((0, -.105, .58), .08, .04, "leafA:paper", UPRIGHT, 0, 8)
    for x, y, a in ((.2, -.5, 10), (.44, -.46, 24)):
        with at((x, y, 3.76), (78, 0, a)):
            lathe([(0, -.04), (.2, -.04), (.22, -.02), (.22, .02), (.2, .04), (.16, .04), (.15, .025), (0, .025)], "gold", n=16)
    write("$", (.1, 1.62), 1.75, "darkgreen:paper", skin_, PLAIN, 0, 1, .02, 3)
    patch((-.86, 1.62), .44, .42, "patch:canvas", skin_, "cream:cloth", 8)
    line([(-1.08, 2.62), (-1.24, 2.2), (-1.26, 1.7), (-1.12, 1.25)], .025, "crema:cloth", skin_, 4, 3)
    smile((0, 2.3), .2, skin_)


def diamond():
    """It knows what it is worth."""
    n, bm = 8, bmesh.new()
    ring = lambda r, z, o, m=n: [bm.verts.new((r * sin(2 * pi * (i + o) / m), -r * cos(2 * pi * (i + o) / m), z)) for i in range(m)]
    table, star, girdle, low = ring(.92, 3.52, .5), ring(1.26, 3.24, 0), ring(1.62, 2.74, .5), ring(1.62, 2.62, .5)
    mids, lows = ring(1.6, 2.74, 0), ring(1.6, 2.62, 0)
    pav, tip = ring(.92, 1.78, 0), ring(.42, 1.2, .5)
    faces = [table]
    for i in range(n):
        j, h = (i + 1) % n, (i - 1) % n
        faces += [(table[h], star[i], table[i]), (star[i], girdle[h], mids[i]), (star[i], mids[i], girdle[i]), (star[i], girdle[i], table[i]), (table[i], girdle[i], star[j])]
        faces += [(girdle[h], low[h], lows[i], mids[i]), (mids[i], lows[i], low[i], girdle[i])]
        faces += [(low[h], pav[i], lows[i]), (lows[i], pav[i], low[i]), (low[i], pav[i], tip[i]), (low[i], tip[i], pav[j])]
        faces += [(pav[i], tip[h], tip[i])]
    faces.append(tip[::-1])
    r = random.Random(12)
    for k, f in enumerate(faces):
        q = bm.faces.new(f)
        lightness = sum(v.co.z for v in f) / len(f)
        q.material_index = 4 if k == 0 else r.choice((4, 5, 0, 0) if lightness > 3 else (0, 1, 1, 3, 5) if lightness > 2.2 else (1, 2, 2, 3, 0))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, ["water:ceramic", "marine:ceramic", "royal:ceramic", "waterD:ceramic", "snow:ceramic", "noteB:ceramic"], 1)
    lathe([(.3, 1.02), (.62, 1.06), (.78, 1.22), (.95, 1.52), (.98, 1.62), (.9, 1.66), (.8, 1.56), (.4, 1.2)], "brass", n=18, angle=50)                 # its setting
    for i in range(6):
        with at((0, 0, 0), (0, 0, i * 60 + 30)):
            sweep(curve([(0, -.86, 1.42), (0, -1.02, 1.64), (0, -1.15, 1.9), (0, -1.16, 2.08)], 2), [.12, .13, .13, .12, .12, .13, .1], "brass", 7), ball((0, -1.14, 2.06), (.13, .11, .13), "gold", n=8)
    with at((-.86, -.12, 3.38), (8, -24, 0)):                                                                                                                      # a crown, a little too small
        spin([(.4, 0), (.44, .02), (.44, .14), (.41, .16), (.45, .3), (.5, .42), (.45, .42), (.37, .16), (.36, .02)], ["gold", "gold", "brass", "gold", "gold", "gold", "brass", "brass"], 20, lambda a, j, z: (.03 * max(0, cos(5 * a)) if j in (5, 6) else 0, .26 * abs(cos(2.5 * a)) ** 1.5 if j in (5, 6) else .03 * abs(cos(2.5 * a)) if j == 4 else 0), angle=50)
        for i in range(5):
            a = 2 * pi * i / 5
            ball((.53 * sin(a), -.53 * cos(a), .74), .075, "gold", n=8), ball((.44 * sin(a + .6), -.44 * cos(a + .6), .08), (.05, .05, .05), "red:ceramic", n=6)
    for x, y, z, k in ((-1.12, -.98, 2.36, .26),):                                                                        # the light catches it
        plate([(k * (1 if i % 2 == 0 else .2) * sin(rad(45 * i)) * (1 if i % 4 == 0 else .75), k * 1.2 * (1 if i % 2 == 0 else .2) * cos(rad(45 * i))) for i in range(8)], .05, "snow:ceramic", (x, y, z), (90, 0, math.degrees(math.atan2(x, -y))), 0)
    cone = lambda x, z: -float(np.interp(z, (1.78, 2.62), (.9, 1.58))) * (1 - .1 * abs(x))
    smile((0, 2.24), .22, cone, .8)


def sock():
    """The other one is still in the machine."""
    legs = S.join(S.rod((0, .3, 1.8), (0, .14, 3.5), .74, .8), S.path([(0, .3, 1.72), (.24, -.3, 1.62), (.74, -.92, 1.56)], [.66, .58, .49], .2), S.ball((0, .42, 1.66), (.7, .66, .62)), k=.3)
    folds = lambda p: legs(p) + .045 * np.sin(p[:, 2] * 7.5 + 2.2 * np.sin(p[:, 0] * 1.7 + 1)) * np.exp(-((p[:, 2] - 2.12) / .34) ** 2)                    # it has slipped down
    form = inter(folds, plane((0, 0, 3.52), (0, 0, 1)), plane((0, 0, 1.06), (0, 0, -1)), k=.1)
    toe = lambda p: (p - np.array((.66, -.8, 1.6), np.float32)) @ np.array((.63, -.78, .0), np.float32)
    heel = lambda p: np.linalg.norm((p - np.array((0, .98, 1.34), np.float32)) / np.array((1.0, .8, .78), np.float32), axis=1) - 1
    one = lambda f, q: f(np.array([q], np.float32))[0]
    clay(form, (-1.1, -1.8, .95), (1.5, 1.4, 3.7), "bus:cloth", 2000, lambda q: "greyrock:cloth" if one(toe, q) > 0 or one(heel, q) < 0 else None, [toe, heel], 100)
    rib = lambda a, j, z: .028 * cos(20 * a)
    spin([(.8, 3.3), (.9, 3.36), (.93, 3.5), (.935, 3.58), (.945, 3.68), (.95, 3.76), (.96, 3.86), (.98, 4.02), (.95, 4.12), (.84, 4.1), (.78, 3.9), (.74, 3.6), (0, 3.55)],
         ["enamel:cloth", "enamel:cloth", "royal:cloth", "enamel:cloth", "royal:cloth", "enamel:cloth", "enamel:cloth", "enamel:cloth", "enamel:cloth", "tarpD:cloth", "tarpD:cloth", "tarpD:cloth"], 40, rib, (0, .14, 0), .98, 50)
    skin_ = lambda x, z: front(form, x, z)
    patch((-.28, 1.78), .42, .42, "darkred:canvas", skin_, "snow:cloth", 14)
    sweep(curve([(-.1, (skin_(-.1, 1.56) or 0) - .05, 1.56), (.03, (skin_(.0, 1.4) or 0) - .1, 1.36), (-.05, (skin_(.0, 1.4) or 0) - .1, 1.2), (.04, (skin_(.0, 1.4) or 0) - .12, 1.08)], 2), .02, "darkred:cloth", 4)       # a thread that has come loose
    with at((-.62, -.68, 3.72), (4, -9, -42)):                                                       # a clothes peg
        for q, a in ((-1, 5), (1, -5)):
            with at((0, q * .085, .05), (a, 0, 0)):
                rbox((0, 0, -.52), (.2, .11, 1.08), "woodL", .04, .03, seg=1, bseg=1)
        torus((0, 0, .1), .1, .03, "steel", (0, 90, 0), 10, 5), cyl((0, 0, .1), .05, .26, "steel", (0, 90, 0), 0, 7)
    smile((0, 2.3), .2, skin_, .7)


def book():
    """Homework. It is running because it is due today."""
    def slab(c, size, m, r=.05, tris=300):
        lo, hi = [c[i] - size[i] / 2 - .05 for i in range(3)], [c[i] + size[i] / 2 + .05 for i in range(3)]
        clay(S.block(c, size, r), lo, hi, m, tris, None, (), 72)
    H, z0 = 3.12, 1.06
    mid = z0 + H / 2
    for s in (-1, 1):                                                                                              # two boards and a round spine
        rbox((.02, s * .43, z0), (2.3, .15, H), "glaze:canvas", .07, .05, seg=2, bseg=2)
    with at((-1.1, 0, z0)):
        lathe([(0, 0), (.47, 0), (.51, .05), (.51, H - .05), (.47, H), (0, H)], "glaze:canvas", n=14, arc=180, start=90, angle=50, scale=(.42, 1, 1))
        for z in (.55, 1.0, 2.1, 2.56):
            lathe([(.5, -.1), (.55, -.06), (.55, .06), (.5, .1)], "enamel:canvas" if z in (.55, 2.56) else "navy:canvas", (0, 0, z), n=14, arc=180, start=90, scale=(.46, 1.02, 1))
    for y in (-.505, .505):
        box((-.93, y, mid), (.05, .02, H - .12), "navy:canvas", 0)                                             # where the cover bends
    box((.0, 0, mid), (2.12, .72, H - .2), "paper", .03, seg=1)
    for k in range(6):                                                                                            # pages, not quite straight
        box((1.05 + .012 * (k % 2), -.3 + k * .12, mid), (.03, .05, H - .24 - .05 * (k % 3)), "enamel:paper", 0)
        box((0, -.3 + k * .12, z0 + H - .1), (2.08, .05, .03 + .012 * (k % 2)), "enamel:paper", 0)
    for y, z, h, t, l in ((-.16, 3.3, 1.15, 9, .62), (.05, 2.5, .95, -7, .56), (.14, 1.82, .8, 12, .5), (-.2, 1.5, .6, -14, .4)):              # torn sheets
        with at((1.0, y, z), (0, t, 8)):
            sheet([[(0, 0, -h / 2), (l * .6, .03, -h / 2 + .06), (l * 1.0, .0, -h / 2 + .16)], [(0, 0, 0), (l * .7, .02, 0), (l * 1.18, -.03, .02)], [(0, 0, h / 2), (l * .5, .02, h / 2 - .03), (l * .82, .05, h / 2 - .12)]], .025, "paper", None, None, None, 30)
            for v in (-.25, 0, .25):
                box((l * .42, -.02, v * h), (l * .8, .02, .02), "glazeL:paper", 0)
    for sx, sz in ((1, 0), (1, 1)):                                                                             # corners rubbed down to the board
        plate([(1.18, 0), (.94, 0), (1.18, .28)] if not sz else [(1.18, H), (1.18, H - .2), (.98, H)], .02, "tan:paper", (0, -.505, z0), UPRIGHT, 0)
    skin_ = lambda x, z: -.505
    for (x, z), (w, h), a, m, e in (((.06, 3.62), (1.3, .62), 1, "enamel:paper", "patch:paper"), ((.2, 1.52), (1.02, .74), 7, "enamel:paper", "red:paper")):
        with at((x, -.5, z), (0, -a, 0)):
            with at((0, 0, 0), UPRIGHT):
                plate(soft([(-w / 2, -h / 2), (w / 2, -h / 2), (w / 2, h / 2), (-w / 2, h / 2)], .08, 2, True), .035, m, b=.01, seg=1)
            for u, v, a_, b_ in ((0, h / 2 - .06, w - .16, .028), (0, -h / 2 + .06, w - .16, .028), (w / 2 - .07, 0, .028, h - .14), (-w / 2 + .07, 0, .028, h - .14)):
                box((u, -.036, v), (a_, .012, b_), e, 0)
    write("MATHS", (.06, 3.62), .37, "ink:paper", lambda x, z: -.535, HAND, 1), write("DUE", (.18, 1.67), .27, "red:paper", lambda x, z: -.535, PLAIN, 7), write("TODAY", (.21, 1.37), .27, "red:paper", lambda x, z: -.535, PLAIN, 7)
    for x, m, y, h in ((-.36, "red:cloth", -.12, .42), (.22, "yellow:cloth", .1, .36)):                              # what it wanted to remember
        plate([(-.16, -.3), (.16, -.3), (.16, h), (0, h - .15), (-.16, h)], .04, m, (x, y, z0 + H - .06), UPRIGHT, 0)
    with at((-1.1, .62, 1.9), (0, -9, 0)):                                                                          # a pencil, just in case
        cyl((0, 0, .7), .14, 2.2, "yellow:plastic", n=6, b=0), cyl((0, 0, 1.9), .15, .24, "steel", b=.03, n=10), cyl((0, 0, 2.12), .14, .24, "pink:rubber", b=.06, n=10)
        lathe([(.14, 0), (.045, -.3)], "woodL", (0, 0, -.4), n=6), lathe([(.045, 0), (0, -.13)], "ink", (0, 0, -.7), n=6)
    with at((.78, -.53, 2.52)):                                                                                   # nerves
        lathe([(0, -.2), (.08, -.16), (.11, -.07), (.085, .04), (.03, .17), (0, .24)], "water:ceramic", n=10, scale=(1, .6, 1))
    line([(-.24, 2.1), (-.14, 2.2), (-.04, 2.12), (.06, 2.2), (.16, 2.12), (.24, 2.02)], .045, "ink", skin_)


def goldfish():
    """Out of the water, and it has noticed."""
    body = S.join(S.ball((0, -.05, 2.42), (1.12, 1.16, 1.2)), S.ball((0, .75, 2.55), (.55, .85, .66)), k=.5)
    low = lambda p: p[:, 2] - (1.98 - .12 * np.cos(p[:, 0] * 2) + .28 * np.maximum(p[:, 1], 0))                       # a pale belly
    mid = lambda p: low(p) - .3
    clay(body, (-1.3, -1.35, 1.1), (1.3, 1.75, 3.8), "orange:plastic", 900, lambda q: "shell:plastic" if low(np.array([q], np.float32))[0] < 0 else None, [low], 84)
    paint = lambda h: "coral2:plastic" if low(np.array([h], np.float32))[0] < .16 else "orange:plastic" if h[2] < 2.8 else "coral:plastic"
    spots = around((0, -.05, 2.42), (2, 2, 2), [(26, 13, 44, 330), (12, 14, 40, 332), (-2, 15, 34, 336), (-15, 15, 28, 340)])
    scales(body, spots, .27, (0, .75, -.45), paint, .034, 6)
    lip = (0, front(body, 0, 2.0) + .0, 2.0)
    torus((lip[0], lip[1] - .05, lip[2]), .18, .1, "red:skin", (84, 0, 0), 14, 7)
    ball((lip[0], lip[1] + .02, lip[2]), (.15, .07, .15), "darkred", n=9)

    def fin(rays, root, length, up, side=0, wave=.032, cols=6):
        """rays: angles in degrees in the plane of y and z, 0 straight back."""
        grid = []
        for i, a in enumerate(rays):
            far = length * (.9 + .1 * cos(i * 1.7)) 
            row = []
            for j in range(cols + 1):
                t = j / cols
                b = rad(a - up * t * t)
                row.append((side * t * t + wave * (1 if i % 2 else -1) * min(1, t * 2), root[1] + far * t * cos(b), root[2] + (i / (len(rays) - 1) - .5) * .34 + far * t * sin(b)))
            grid.append(row)
        sheet(grid, [.075] * len(rays), ["orange:plastic", "coral:plastic", "coral2:plastic", "shell:plastic"], None, "shell:plastic", lambda i, j: (0, 0, 0, 1, 1, 2)[min(j, 5)], 80)
    for s in (-1, 1):                                                                                                     # a tail like a veil, in two halves
        fin([98, 86, 74, 62, 50, 38, 26, 14, 2], (0, 1.35, 2.75), 2.15, 26, s * 1.0)
        fin([4, -8, -20, -32, -44, -56, -68, -80], (0, 1.35, 2.5), 1.9, 8, s * 1.0)
    fin([132, 120, 108, 96, 84, 72, 60, 48], (0, .45, 3.42), 1.35, 34, 0, .06)                                                 # the sail on its back
    for s in (-1, 1):                                                                                                     # small fins at the sides
        grid = [[(s * (.86 + .62 * t * cos(rad(a))), -.42 + .1 * t + .035 * (1 if k % 2 else -1) * t, 1.98 + .85 * t * sin(rad(a)) - .07 * k) for t in (0, .35, .7, 1)] for k, a in enumerate((-14, -30, -46, -62, -78))]
        sheet(grid if s > 0 else [r[::-1] for r in grid], .09, ["orange:plastic", "coral:plastic", "coral2:plastic"], None, "shell:plastic", lambda i, j: j if s > 0 else 2 - j, 80)
    with at((0, .02, 3.24), (-13, 0, 0)):                                                                                # its bowl, worn as a hat
        spin([(1.02, -.03), (1.1, .02), (1.1, .1), (1.02, .16), (.98, .34), (.82, .64), (.6, .82), (.52, .88), (.6, .96), (.58, 1.02), (.46, .98), (.4, .8), (0, .74)],
             ["waterD:ceramic", "waterD:ceramic", "waterD:ceramic", "water:ceramic", "water:ceramic", "water:ceramic", "water:ceramic", "waterD:ceramic", "waterD:ceramic", "waterD:ceramic", "waterD:ceramic"], 22)
        for a, z, r in ((-38, .4, .08), (-27, .3, .045)):                                             # a glint
            ball((sin(rad(a)) * (1.06 - z * .3), -cos(rad(a)) * (1.06 - z * .3), z), (r, .03, r * 2.4), "snow:ceramic", (0, 14, a), 8)


THINGS = {"Pizza": pizza, "Burger": burger, "Donut": donut, "Banana": banana, "Taco": taco, "Cake": cake, "IceCream": icecream, "Cheese": cheese, "Coffee": coffee,
          "Phone": phone, "Toilet": toilet, "Money": money, "Diamond": diamond, "Sock": sock, "Homework": book, "Fish": goldfish}

if __name__ == "__main__":
    W = "Walker"
    out = {W + "Eyes": eyes, W + "Lids": lids, W + "WingL": arm(1), W + "WingR": arm(-1), W + "LegL": leg(1), W + "LegR": leg(-1)}
    out.update({name + "Body": build for name, build in THINGS.items()})
    run({name: piece(build) for name, build in out.items()})

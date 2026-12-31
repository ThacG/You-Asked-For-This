"""Small stock that lies about on its own: in the crew's hands, on the floor and flying through the air.

Shared by smash.py, goods.py, rooms.py, extras.py and ../capsule/loot.py. 1 unit is 1 stud, Z up, front -Y. Hundreds of the
single goods can lie around at once, so each stays below 750 triangles and spends them on the outline.
"""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "../boss_desk"))
from kit import *  # noqa: F403

UP = (90, 0, 0)
OUT = {-1: (90, 0, -90), 1: (90, 0, 90)}     # turns a flat drawing so that it faces -X or +X


def bands(rings, mats, pick, angle=50, close=True):
    """Skin over rings like loft, with pick(ring, point) giving the material of every face."""
    bm = bmesh.new()
    rows = [[bm.verts.new(p) for p in ring] for ring in rings]
    n = len(rows[0])
    for k, (a, b) in enumerate(zip(rows, rows[1:])):
        for i in range(n):
            j = (i + 1) % n
            bm.faces.new((a[i], a[j], b[j], b[i])).material_index = pick(k, i)
    if close:
        bm.faces.new(rows[0][::-1]).material_index = pick(0, 0)
        bm.faces.new(rows[-1]).material_index = pick(len(rows) - 2, 0)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, mats, angle)


def carton(c, mark, h=1.85):
    """Box of cereal, .78 wide and 1.5 deep, with a bowl on both large sides and the small print on the narrow ones."""
    box((0, 0, h / 2), (.78, 1.5, h), c, .035, seg=1)
    box((0, 0, h + .012), (.5, 1.42, .025), "tan", 0)                                     # the glued flap
    for s in (-1, 1):
        with at((s * .39, 0, 0), OUT[s]):                                                 # x along the side, y up, z outwards
            plate([(-.75, .1), (.75, .1), (.75, .82), (.3, .98), (-.25, .8), (-.75, .96)], .014, "cream", b=0)
            box((0, h * .8, .01), (1.16, .3, .03), mark, 0, (0, 0, 4))
            for k, w in enumerate((.2, .13, .24, .16)):                                   # a name nobody can read
                box((-.36 + k * .24, h * .8 - .025 + k * .017, .03), (w * .8, .13, .02), "cream", 0, (0, 0, 4))
            plate([(-.42, .55), (-.3, .28), (-.14, .19), (.14, .19), (.3, .28), (.42, .55)], .04, "blue", b=0)
            plate([(-.42, .55), (.42, .55), (.3, .68), (0, .74), (-.3, .68)], .03, "white", b=0)
            for x, y in ((-.24, .61), (-.03, .68), (.2, .62), (.36, 1.08), (-.4, 1.14)):
                cyl((x, y, .045), .085, .05, mark, b=0, n=6)
        with at((0, s * .75, 0), (90, 0, 0 if s < 0 else 180)):
            box((0, h * .45, .005), (.56, h * .5, .02), "cream", 0)
            for k in range(4):
                box((-.03 * (k % 2), h * (.3 + k * .09), .018), (.42 - .06 * (k % 2), .04, .02), "ink", 0)


def trout(eyes="snow", brows=False):
    """A fish 2 long and .7 high. Swims towards -X and stands upright, so it has to be turned to lie down."""
    line = ((-.97, .05, .035, -.03), (-.88, .14, .1, -.02), (-.66, .25, .17, 0), (-.25, .335, .2, .01), (.2, .28, .16, .01), (.52, .16, .09, .01), (.76, .085, .045, .01))
    n = 10
    rings = [[(x, w * cos(rad(36 * i + 18)), z + h * sin(rad(36 * i + 18))) for i in range(n)] for x, h, w, z in line]
    bands(rings, ["glaze", "glazeL", "snow"], lambda k, i: 0 if i in (1, 2) else 2 if i in (5, 6, 7, 8) and k > 0 else 1, 60)
    tail = [(.7, -.06), (1.08, -.36), (1.16, -.33), (1.0, .01), (1.16, .37), (1.08, .4), (.7, .08)]
    plate(tail, .05, "glaze", (0, .025, 0), UP, .015, 1)
    plate([(-.42, .28), (.32, .22), (.24, .4), (-.06, .46), (-.3, .5)], .045, "glaze", (0, .022, 0), UP, .012, 1)
    plate([(.18, -.2), (.5, -.12), (.42, -.33)], .04, "glaze", (0, .02, 0), UP, 0)
    for s in (-1, 1):
        ball((-.71, s * .135, .075), (.085, .045, .085), eyes, n=8), ball((-.725, s * .17, .075), (.045, .025, .045), "ink", n=6)
        sweep([(-.5, s * .165, .2), (-.43, s * .2, .06), (-.45, s * .195, -.08), (-.53, s * .14, -.2)], .022, "glaze", 4)      # gill
        sweep([(-.94, s * .06, -.055), (-.82, s * .118, -.085)], .016, "ink", 4)                                                # mouth
        with at((-.36, s * .195, -.07), (0, 0, s * 14)):
            plate([(0, .03), (.3, .1), (.36, -.03), (.26, -.13), (0, -.05)], .035, "glaze", (0, .017, 0), UP, 0)
        for x, z in ((-.2, .14), (.02, .17), (.22, .11), (-.06, .04)):
            ball((x, s * (.185 - abs(x) * .1), z), (.035, .02, .035), "glaze", n=5)
        if brows:
            box((-.7, s * .16, .19), (.2, .05, .045), "ink", 0, (0, 16, 0))


def crisp_apple(c="red"):
    lathe([(0, -.29), (.09, -.34), (.2, -.33), (.33, -.17), (.4, .06), (.36, .25), (.22, .335), (.1, .31), (0, .22)], c, n=12, angle=80)
    sweep([(0, 0, .2), (.02, 0, .34), (.07, .01, .46)], [.028, .025, .036], "woodD", 5)
    with at((.05, 0, .36), (14, -24, 25)):
        plate([(0, 0), (.1, -.075), (.24, -.07), (.34, .02), (.2, .08), (.08, .06)], .025, "leafB", b=0)


def head(seed=3):
    """A cabbage: a tight ball inside loose leaves with ragged rims and pale ribs."""
    ico((0, 0, .03), (.43, .43, .4), "lettuce", 2, .1, 1.2, seed=seed)
    r = random.Random(seed)
    cols, rows = 5, 4
    for k in range(7):
        turn, low = k * 137.5, k < 4
        reach = r.uniform(38, 58) if low else r.uniform(66, 80)                          # how far up the leaf goes
        bm = bmesh.new()
        skin, rim = [], []
        for j in range(rows):
            for i in range(cols):
                u, v = i / (cols - 1) * 2 - 1, j / (rows - 1)
                up = rad(-78 + (reach + 78) * v * (1 - .16 * u * u))
                wide = rad(u * (56 if low else 62) * (.6 + .5 * v))
                lift = .455 + (.03 if low else .012) + v ** 3 * (.1 if low else .025) + (r.uniform(-.02, .05) if j == rows - 1 else 0) + .02 * (1 - u * u)
                p = Vector((sin(wide) * cos(up), -cos(wide) * cos(up), sin(up) * .92))
                skin.append(bm.verts.new(p * lift)), rim.append(bm.verts.new(p * (lift - (.03 if j == rows - 1 else .05))))
        at_ = lambda j, i: j * cols + i
        for j in range(rows - 1):
            for i in range(cols - 1):
                q = (at_(j, i), at_(j, i + 1), at_(j + 1, i + 1), at_(j + 1, i))
                bm.faces.new([skin[x] for x in q])
                if j == rows - 2:
                    bm.faces.new([rim[x] for x in q[::-1]])
        edge = [at_(j, 0) for j in range(rows)] + [at_(rows - 1, i) for i in range(1, cols)] + [at_(j, cols - 1) for j in range(rows - 2, -1, -1)]
        for a, b in zip(edge, edge[1:]):
            bm.faces.new((skin[a], skin[b], rim[b], rim[a]))
        mid = [tuple(skin[at_(j, 2)].co * 1.01) for j in range(rows)]
        with at((0, 0, 0), (0, 0, turn)):
            emit(bm, "leafB" if low else "lettuce", 60)
            sweep(mid, [.045, .035, .022, .01], "cream", 4)
    cyl((0, 0, -.42), .13, .12, "cream", b=0, n=7)


def crisps(c="red", mark="yellow", shelf=False):
    """A blown-up bag of crisps with crimped ends. shelf: only ever seen from the front, so it costs a third."""
    line = ((.1, .52, .025), (.24, .53, .12), (.55, .5, .23), (.95, .49, .27), (1.35, .5, .22), (1.64, .53, .11), (1.78, .52, .025))
    n = 10 if shelf else 14
    if shelf:
        line = line[:1] + line[2:5] + line[6:]
    rings = []
    for k, (z, w, d) in enumerate(line):
        ring = []
        for i in range(n):
            a = 2 * pi * i / n
            x, y = cos(a), sin(a)
            ring.append((w * math.copysign(abs(x) ** .8, x), d * math.copysign(abs(y) ** .9, y) * (1 + .1 * ((i + k) % 2) * (d < .2)), z))
        rings.append(ring)
    bands(rings, [c, mark], lambda k, i: 1 if k == (1 if shelf else 2) else 0, 50)
    for z, s in ((.05, -1), (1.84, 1)):
        for k in range(0 if shelf else 8):                                                # the crimp
            box((-.455 + k * .13, 0, z), (.13, .05 if k % 2 else .085, .14), "steel" if k % 2 else "chrome", 0)
        if shelf:
            box((0, 0, z), (1.04, .07, .14), "chrome", 0)
    for s in (-1,) if shelf else (-1, 1):
        with at((0, s * .235, 1.18), (80, 0, 0 if s < 0 else 180)):
            m = 7 if shelf else 10
            star = [(cos(rad(a * 180 / m)) * (.33 if a % 2 else .4), sin(rad(a * 180 / m)) * (.25 if a % 2 else .31)) for a in range(2 * m)]
            plate(star, .05, "cream", b=0)
            sweep([(-.2, -.02, .06), (-.08, .05, .1), (.07, -.02, .07), (.2, .06, .1)], .075, "crust" if shelf else mark, 5 if shelf else 6)          # one golden crisp
        with at((0, s * .27, .74), (90, 0, 0 if s < 0 else 180)):
            for k, w in enumerate((.15, .1, .17)):
                box((-.2 + k * .2, 0, 0), (w, .14, .03), "ink", 0)


def crumpled(c, size, m="paper", seed=0):
    ico(c, size, m, 1, .55, 1.1, flat=True, seed=seed)


def sheet(c, w, d, m="paper", turn=0, lines=4, mark="red", lift=.12):
    """A page on the floor with two corners curling up, a coloured heading and lines of print."""
    with at(c, (0, 0, turn)):
        rows = []
        for x, z in ((-.5, lift), (-.34, .03), (.3, .012), (.5, lift * .6)):
            rows.append([(x * w, y * d, z + t) for y, t in ((-.5, 0), (.5, 0), (.5, .015), (-.5, .015))])
        loft(rows, m, 60)
        box((0, d * .33, .04), (w * .52, d * .16, .02), mark, 0)
        for k in range(lines):
            box((-.03 * w * (k % 2), d * (.14 - k * .14), .038), (w * (.54 - .08 * (k % 2)), .035, .02), "ink", 0)


def bone(length, r=.13, m="cream"):
    """Lies along X. Waisted in the middle, with two knobs at each end."""
    k = length / 2
    sweep([(-k, 0, 0), (-k * .72, 0, .01), (0, 0, .03), (k * .72, 0, .01), (k, 0, 0)], [r * 1.35, r, r * .82, r, r * 1.35], m, 8, angle=70)
    for e in (-1, 1):
        for w in (-1, 1):
            ball((e * (k + r * .3), w * r * 1.05, r * .12), (r * 1.35, r * 1.25, r * 1.25), m, n=8)

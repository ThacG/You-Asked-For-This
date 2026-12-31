"""Shared pieces of Candyland: canes, icing, gumdrops, swirls, wrapped sweets. Studs, Z up, front -Y."""
import sys
from pathlib import Path
import bmesh
from mathutils import Matrix, Vector, noise
HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE.parent / 'boss_desk'), str(HERE.parent / 'city'), str(HERE.parents[1] / 'materials')]
import kit  # noqa: E402
from kit import *  # noqa: F401,F403,E402
from kit import at, emit, cos, sin, pi, rad, rnd  # noqa: E402
import paints  # noqa: E402,F401
import tones  # noqa: E402
tones.add(kit)
kit.FAMILIES += ("cmetal",)

GINGER, GINGERD, BISCUIT, BISCUITL = "cginger:food", "cgingerD:food", "cbiscuit:food", "cbiscuitL:food"
ICING, ICINGD, RED, REDD, WHITE = "cicing:ceramic", "cicingD:ceramic", "cred:ceramic", "credD:ceramic", "cwhite:ceramic"
PINK, PINKL, PINKD = "cpink:food", "cpinkL:food", "cpinkD:food"
CHOC, CHOCM = "cchoc:ceramic", "cchocM:food"
COPPER, GOLD = "ccopper:coat", "cgold:coat"
GLOW = "g_warm"
DROPS = ("cred:ceramic", "corange:ceramic", "cyellow:ceramic", "cpink:ceramic")
BALLS = ("cred:ceramic", "corange:ceramic", "cyellow:ceramic", "cpink:ceramic", "cgreen:ceramic", "cblue:ceramic", "cwhite:ceramic", "cviolet:ceramic")


def face(pts, m, angle=30, flat=True):
    """One flat face, anticlockwise seen from the side that shows."""
    bm = bmesh.new()
    bm.faces.new([bm.verts.new(p) for p in pts])
    emit(bm, m, angle, flat=flat)


def grid(rows, m, angle=40, closed=False):
    """One-sided skin over rows of points. m may depend on (row, column). Anticlockwise: along a row, then to the next."""
    bm = bmesh.new()
    mats = []
    vs = [[bm.verts.new(p) for p in r] for r in rows]
    for i, (a, b) in enumerate(zip(vs, vs[1:])):
        for j in range(len(a) if closed else len(a) - 1):
            k = (j + 1) % len(a)
            quad = []
            for v in (a[j], a[k], b[k], b[j]):
                if all((v.co - q.co).length > 1e-4 for q in quad):
                    quad.append(v)
            if len(quad) < 3:
                continue
            f = bm.faces.new(quad)
            tag = m(i, j) if callable(m) else m
            if tag not in mats:
                mats.append(tag)
            f.material_index = mats.index(tag)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
    emit(bm, mats, angle)


def cane(path, r, k=8, a=RED, b=WHITE, twist=.55, step=.9, w=2, cap=True):
    """A candy cane along a path: k sides, every ring turned a little, so that the stripes wind."""
    pts = [Vector(p) for p in path]
    fine = [pts[0]]
    for p, q in zip(pts, pts[1:]):
        n = max(1, round((q - p).length / step))
        fine += [p.lerp(q, (i + 1) / n) for i in range(n)]
    P, T, X = kit.frames([tuple(v) for v in fine])
    rows = []
    for i, (p, t, x) in enumerate(zip(P, T, X)):
        y = t.cross(x)
        rows.append([p + (x * cos(2 * pi * j / k + i * twist) + y * sin(2 * pi * j / k + i * twist)) * r for j in range(k)])
    grid(rows, lambda i, j: a if (j // w) % 2 == 0 else b, 70, closed=True)
    if cap:
        face(rows[-1], a)
        face(rows[0][::-1], a)


def gumdrop(p, r, m=None, h=None):
    """A sugared dome that sits on p."""
    m = m or DROPS[rnd.randrange(len(DROPS))]
    h = h or r * 1.25
    lathe([(0, -.05), (r, 0), (r * .96, h * .45), (r * .62, h * .85), (0, h)], m, p, n=8 if r < .9 else 10, angle=75)


def pebble(p, s, m, sub=1):
    ico(p, s, m, sub, angle=80)


def drip(a, b, way, m=ICING, top=.35, low=1.2, th=.3, step=1.3):
    """Icing along an edge from a to b with rounded tongues below, th thick towards way."""
    a, b, way = Vector(a), Vector(b), Vector(way).normalized()
    n = max(1, round((b - a).length / step))
    lows = []
    for i in range(n):
        d = low * (.55 + .45 * rnd.random())
        for t, z in ((0, .12), (.28, .85), (.55, 1), (.8, .7)):
            lows.append(((i + t) / n, z * d + .08))
    lows.append((1, .2))
    up = [a.lerp(b, t) + Vector((0, 0, top)) for t, _ in lows]
    dn = [a.lerp(b, t) - Vector((0, 0, z)) for t, z in lows]
    if (b - a).cross(Vector((0, 0, 1))).dot(way) < 0:
        up, dn = up[::-1], dn[::-1]
    out = way * th
    grid([[v + out for v in dn], [v + out for v in up]], m, 60)          # front
    grid([[v + out for v in up], [v - way * .05 for v in up]], m, 60)    # top
    grid([[v - way * .05 for v in dn], [v + out for v in dn]], m, 60)    # under the tongues
    for i in (0, -1):
        q = [dn[i] - way * .05, dn[i] + out, up[i] + out, up[i] - way * .05]
        face(q if i == -1 else q[::-1], m)


def coil(c, r0, r1, tube_, m, turns, phase=0., k=6, per=16):
    """A rope wound flat in the XZ plane, from radius r1 outside to r0 in the middle."""
    n = max(6, round(turns * per))
    pts, rs = [], []
    for i in range(n + 1):
        q = i / n
        a = phase + q * turns * 2 * pi
        d = r1 + (r0 - r1) * q
        pts.append((c[0] + cos(a) * d, c[1], c[2] + sin(a) * d))
        rs.append(tube_ * (.75 if i == 0 else 1))
    sweep(pts, rs, m, k, angle=80)


def lump(c, s, m, sub=2, bump=.3, freq=1.1, seed=1):
    ico(c, s, m, sub, bump, freq, angle=85, seed=seed)


def wrapped(c, s, m, m2, rot=(0, 0, 0), seg=8):
    """A sweet in its paper: a plump middle and two twisted ends."""
    with at(c, rot, s):
        rows = []
        for i, (x, q) in enumerate(((-.8, .08), (-.55, .48), (0, .6), (.55, .48), (.8, .08))):
            rows.append([(x, q * cos(2 * pi * j / seg + i * .35), q * sin(2 * pi * j / seg + i * .35)) for j in range(seg)])
        grid(rows, lambda i, j: m if j % 2 else m2, 70, closed=True)
        for side in (-1, 1):
            fan = [(side * 1.25, .46 * cos(2 * pi * j / 4), .46 * sin(2 * pi * j / 4)) for j in range(4)]
            root = [(side * .74, .12 * cos(2 * pi * j / 4), .12 * sin(2 * pi * j / 4)) for j in range(4)]
            rows = [fan, root] if side < 0 else [root, fan]
            grid(rows, m, 30, closed=True)
            face(fan[::-1] if side < 0 else fan, m2)


def arched(w, h, n=8):
    """Outline (x, z) of a window or door with a round head, anticlockwise from the lower left."""
    r = w / 2
    return [(-r, 0), (r, 0)] + [(r * cos(pi * i / n), h - r + r * sin(pi * i / n)) for i in range(n + 1)]


def flat(pts, p, m, way="-y", thick=.18, edge=None):
    """A flat piece with outline pts (x, z) that lies on a surface and shows towards way. Only what can be seen."""
    turn = {"-y": (0, 0, 0), "+y": (0, 0, 180), "+x": (0, 0, 90), "-x": (0, 0, -90), "+z": (-90, 0, 0)}[way]
    if sum(pts[i - 1][0] * pts[i][1] - pts[i][0] * pts[i - 1][1] for i in range(len(pts))) < 0:
        pts = pts[::-1]
    with at(p, turn):
        front = [(x, -thick, z) for x, z in pts]
        face(front, m)
        for i in range(len(pts)):
            j = (i + 1) % len(pts)
            face([(pts[i][0], 0, pts[i][1]), (pts[j][0], 0, pts[j][1]), front[j], front[i]], edge or m)


def window(p, w, h, way="-y", frame=ICING, bars=True):
    """A lit arched window on a wall face at p (middle of the sill): glow, icing frame, mullions and a sill."""
    turn = {"-y": (0, 0, 0), "+y": (0, 0, 180), "+x": (0, 0, 90), "-x": (0, 0, -90)}[way]
    k = max(.18, min(.45, w * .07))
    with at(p, turn):
        flat(arched(w, h, 6), (0, 0, 0), GLOW, "-y", .06)
        line = [(x, -.14, z) for x, z in arched(w, h, 6)]
        sweep(line + [line[0]], k, frame, k=3, caps=False, angle=80)
        if bars:
            box((0, -.11, h * .47), (k * .7, .1, h * .9), GINGERD, 0)
            for z in (h * .34, h - w / 2):
                box((0, -.12, z), (w * .95, .1, k * .7), GINGERD, 0)
        box((0, -.18, -k * .6), (w + k * 3, .36, k * 1.6), frame, 0)


def frost(path, way, low=2.0, th=.9, top=.55, step=.9):
    """Thick icing over an edge (a polyline), with round tongues of different length hanging down on the side way."""
    pts = [Vector(p) for p in path]
    way = Vector(way).normalized()
    line = []
    for a, b in zip(pts, pts[1:]):
        n = max(1, round((b - a).length / step))
        line += [a.lerp(b, i / n) for i in range(n)]
    line.append(pts[-1])
    deep, long = [], 1
    for i in range(len(line)):
        if i % 4 == 0:
            long = .45 + .75 * rnd.random()
        deep.append(.35 + (low - .35) * long * (.08, .85, 1.0, .82)[i % 4])
    deep[-1] = min(deep[-1], .6)
    rows = []
    for p, d in zip(line, deep):
        sec = ((-.55, top * .7), (th * .45, top), (th, top * .15), (th * .95, -d * .75), (th * .45, -d), (-.02, -d * .8))
        rows.append([p + way * o + Vector((0, 0, z)) for o, z in sec])
    along = line[1] - line[0]
    flip = (rows[1][2] - rows[0][2]).cross(rows[0][3] - rows[0][2]).dot(way) > 0
    if flip:
        rows = [r[::-1] for r in rows]
    grid(rows, ICING, 70)
    for r, s_ in ((rows[0], -1), (rows[-1], 1)):
        d_ = along if s_ > 0 else -along
        n = (r[1] - r[0]).cross(r[2] - r[0])
        face(r if n.dot(d_) > 0 else r[::-1], ICING)


def drop(p, r, m=None):
    """A big sugared gumdrop."""
    m = m or "%s:food" % DROPS[rnd.randrange(4)].split(":")[0]
    lathe([(r, -.1), (r * .95, r * .55), (r * .6, r * 1.02), (0, r * 1.2)], m, p, n=8, angle=80)
    for k in range(5):                                       # grains of sugar
        a = k * 1.26 + rnd.random()
        q, z = (.93, .6) if k % 2 else (.7, .95)
        n = Vector((cos(a), sin(a), .7 if k % 2 == 0 else .2)).normalized()
        c = Vector(p) + Vector((cos(a) * r * q, sin(a) * r * q, r * z)) + n * .06
        u = n.orthogonal().normalized() * r * .17
        face([c + u, c + n.cross(u), c - u * .6 - n.cross(u) * .6], "cwhite:food")


def brick(x, z, w, h, m, d=.35, i=.2):
    """A biscuit brick that stands out from a wall in the XZ plane at y 0, with slanted sides."""
    lo = [(x - w / 2, 0, z - h / 2), (x + w / 2, 0, z - h / 2), (x + w / 2, 0, z + h / 2), (x - w / 2, 0, z + h / 2)]
    hi = [(x - w / 2 + i, -d, z - h / 2 + i), (x + w / 2 - i, -d, z - h / 2 + i), (x + w / 2 - i, -d, z + h / 2 - i), (x - w / 2 + i, -d, z + h / 2 - i)]
    face(hi, m)
    for k in range(4):
        j = (k + 1) % 4
        face([lo[k], lo[j], hi[j], hi[k]], m)

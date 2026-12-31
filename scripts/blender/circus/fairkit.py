"""Shared pieces of the fair: canvas, stars, bulbs, flags, scallops, half wheels. Studs, Z up, front -Y."""
from town import *  # noqa: F403
import kit
import math
import paints  # noqa: F401

RED, REDD, CREAM, CREAMD = "fred:canvas", "fredD:canvas", "fcream:canvas", "fcreamD:canvas"
PRED, PREDD, PBLUE, PCREAM = "fred:paintwood", "fredD:paintwood", "fblue:paintwood", "fcream:paintwood"
GOLD, GOLDL = "fgold:coat", "fgoldL:coat"
WOOD, WOODD, WOODL = "fwood:beam", "fwoodD:beam", "fwoodL:planks"
IRON = "firon:ironwork"
LAMP = "g_warm"


def face(pts, m, angle=30, flat=True):
    """One flat face, anticlockwise seen from the side that shows."""
    bm = bmesh.new()
    bm.faces.new([bm.verts.new(p) for p in pts])
    emit(bm, m, angle, flat=flat)


def twoface(pts, m, m2=None, thick=.04):
    """A sheet of cloth or tin that is seen from both sides."""
    a = [Vector(p) for p in pts]
    n = sum(((a[i] - a[0]).cross(a[i + 1] - a[0]) for i in range(1, len(a) - 1)), Vector()).normalized()
    face([p + n * thick for p in a], m)
    face([p - n * thick for p in a][::-1], m2 or m)


def grid(rows, m, angle=40):
    """One-sided skin over rows of points. m may depend on (row, column). Anticlockwise: along a row, then to the next."""
    bm = bmesh.new()
    mats = []
    vs = [[bm.verts.new(p) for p in r] for r in rows]
    for i, (a, b) in enumerate(zip(vs, vs[1:])):
        for j in range(len(a) - 1):
            f = bm.faces.new((a[j], a[j + 1], b[j + 1], b[j]))
            tag = m(i, j) if callable(m) else m
            if tag not in mats:
                mats.append(tag)
            f.material_index = mats.index(tag)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
    emit(bm, mats, angle)


def bulb(p, s=.34, m=LAMP):
    """A lamp: a round one of twenty triangles. Tiny ones, such as rivets and eyes, get ten."""
    bm = bmesh.new()
    p = Vector(p)
    if s >= .25:
        bmesh.ops.create_icosphere(bm, subdivisions=1, radius=s)
        bmesh.ops.translate(bm, verts=bm.verts, vec=p)
    else:
        v = [bm.verts.new(p + Vector((cos(i * 1.2566) * s, sin(i * 1.2566) * s, 0))) for i in range(5)]
        top, low = bm.verts.new(p + Vector((0, 0, s))), bm.verts.new(p - Vector((0, 0, s)))
        for i in range(5):
            bm.faces.new((v[i], v[(i + 1) % 5], top))
            bm.faces.new((v[(i + 1) % 5], v[i], low))
    emit(bm, m, 120)


def rope(a, b, w=.12, m=IRON):
    """A straight thin line with three sides: eight triangles."""
    a, b = Vector(a), Vector(b)
    q = (b - a).to_track_quat("Z", "Y").to_matrix()
    ring = [q @ Vector((cos(i * 2.094) * w, sin(i * 2.094) * w, 0)) for i in range(3)]
    for i in range(3):
        j = (i + 1) % 3
        face([a + ring[i], a + ring[j], b + ring[j], b + ring[i]], m)


def lights(a, b, n, sag=1., s=.34, wire=.07, parts=6):
    """A string of lamps that hangs between two points."""
    a, b = Vector(a), Vector(b)
    spot = lambda t: a + (b - a) * t - Vector((0, 0, sag * 4 * t * (1 - t)))
    for i in range(parts):
        rope(spot(i / parts), spot((i + 1) / parts), wire)
    for i in range(n):
        bulb(spot((i + .5) / n) - Vector((0, 0, s * .8)), s)


TURN = {"-y": (0, 0, 0), "+y": (0, 0, 180), "+x": (0, 0, 90), "-x": (0, 0, -90), "+z": (-90, 0, 0), "-z": (90, 0, 0)}


def flat(pts, p, m, way="-y", thick=.18, edge=None):
    """A flat piece with outline pts (x, z) that lies on a surface and shows towards way. Only what can be seen."""
    if sum(pts[i - 1][0] * pts[i][1] - pts[i][0] * pts[i - 1][1] for i in range(len(pts))) < 0:
        pts = pts[::-1]
    with at(p, TURN[way]):
        front = [(x, -thick, z) for x, z in pts]
        face(front, m)
        for i in range(len(pts)):
            j = (i + 1) % len(pts)
            face([(pts[i][0], 0, pts[i][1]), (pts[j][0], 0, pts[j][1]), front[j], front[i]], edge or m)


def star(p, r, m=GOLD, way="-y", thick=.18, turn=0):
    pts = [(cos(rad(90 + turn + i * 36)) * (r if i % 2 == 0 else r * .44), sin(rad(90 + turn + i * 36)) * (r if i % 2 == 0 else r * .44)) for i in range(10)]
    flat(pts, p, m, way, thick)


def disc(p, r, m, way="-y", thick=.15, n=10):
    flat([(cos(2 * pi * i / n) * r, sin(2 * pi * i / n) * r) for i in range(n)], p, m, way, thick)


def pennant(x, y, z, h, w=None, m=RED, turn=0, pole=WOODD, r=.22):
    """A pole with a gold ball and a flag in the wind."""
    w = w or h * .9
    with at((x, y, z), (0, 0, turn)):
        cyl((0, 0, h / 2), r, h, pole, b=.03, n=6)
        ico((0, 0, h + r * 1.6), r * 2, GOLD, 1)
        tall = h * .42
        pts = [(0, h - .2), (w * .5, h - .2 - tall * .22), (w, h - .2 - tall * .42), (w * .55, h - .2 - tall * .68), (0, h - tall - .2)]
        wave = [0, .3, -.1, .25, 0]
        twoface([(a, wave[i], b) for i, (a, b) in enumerate(pts)], m)


def scallop(a, b, drop, m, out=None, depth=.55):
    """A tongue of a valance between two points at the same height, seen from both sides."""
    a, b = Vector(a), Vector(b)
    d = Vector((0, 0, 1))
    mid = (a + b) / 2
    pts = [a, a - d * drop * (1 - depth), a.lerp(mid, .5) - d * drop * .9, mid - d * drop, b.lerp(mid, .5) - d * drop * .9, b - d * drop * (1 - depth), b]
    twoface(pts, m)


def half_wheel(x, y, r, way, rim=PRED, spokes=5, z=0.):
    """The upper half of a cart wheel on a wall that shows towards way (-1 front, 1 back)."""
    arc = lambda q: [(x + cos(pi * i / 10) * q, y, z + sin(pi * i / 10) * q) for i in range(11)]
    sec = [(1, 1), (-1, 1), (-1, -1), (1, -1)]
    sweep(arc(r - .25), .34, rim, section=sec, angle=30)
    sweep(arc(r + .15), .16, IRON, section=sec, angle=30)
    for i in range(spokes):
        a = pi * (i + .5) / spokes
        bar((x, y, z + .2), (x + cos(a) * (r - .4), y, z + .2 + sin(a) * (r - .4)), .32, GOLD)
    flat([(cos(pi * i / 6) * .9, sin(pi * i / 6) * .9) for i in range(7)], (x, y + way * .1, z), GOLD, "-y" if way < 0 else "+y", .35)


def wheel_(x, y, z, r, t=.7, way=-1, rim=PRED, spokes=8):
    """A whole cart wheel in the XZ plane, gold spokes and hub towards way."""
    with at((x, y, z), (90, 0, 0)):
        lathe([(r * .76, -t / 2), (r * .9, -t / 2), (r * .9, t / 2), (r * .76, t / 2), (r * .76, -t / 2)], rim, n=14)
        lathe([(r * .9, -t * .42), (r, -t * .42), (r, t * .42), (r * .9, t * .42)], IRON, n=14)
    for i in range(spokes):
        a = i * 2 * pi / spokes
        bar((x, y, z), (x + cos(a) * r * .8, y, z + sin(a) * r * .8), .26, GOLD)
    cyl((x, y + way * .2, z), r * .26, t + .3, GOLD, (90, 0, 0), .1, 10)
    star((x, y + way * (t / 2 + .36), z), r * .22, PRED, "-y" if way < 0 else "+y", .08)

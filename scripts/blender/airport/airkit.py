"""Shared pieces of the airport. Studs, Z up, front -Y. The rest comes from the kits of the moon, the volcano and the town."""
import sys
from pathlib import Path
HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent / 'moon')]
from moonkit import *  # noqa: F403,E402
import kit  # noqa: E402
import airpaint  # noqa: E402,F401
import tones  # noqa: E402

tones.add(kit)
YEL, YELD, YELL = "ayel:worn", "ayelD:worn", "ayelL:worn"
STL, STLD, STLL = "asteel:plates", "asteelD:plates", "asteelL:tube"
IRN, INKM = "airon:ironwork", "aink:coat"
RUB, RUBD, RUBL = "arub:rubber", "arubD:rubber", "arubL:rubber"
CONC, CONCD, CONCL = "aconc:wall", "aconcD:wall", "aconcL:wall"
BLU, BLUD, BLUG = "ablue:chip", "ablueD:chip", "ablueG:chip"
CRM, CRMD, CRML = "acream:chip", "acreamD:chip", "acreamL:chip"
NAV, NAVD, NAVL = "anavy:hide", "anavyD:hide", "anavyL:hide"
WALN, WALND, WALNL = "awal:desk", "awalD:desk", "awalL:desk"
BRS, BRSD, BRSL = "abrass:brassy", "abrassD:brassy", "abrassL:brassy"
GRN, GRND, GRNL = "agreen:chip", "agreenD:chip", "agreenL:chip"
STRIP, STRIPM = "arub:strip", "arubM:strip"
TIRE, FACE_ = "atire:rubber", "aface:paper"


def inset(pts, b):
    """The outline moved inwards by b, with its corners kept sharp."""
    s = 1 if sum(p[0] * q[1] - q[0] * p[1] for p, q in zip(pts, pts[1:] + pts[:1])) > 0 else -1
    out = []
    for p, q, r in zip(pts[-1:] + pts[:-1], pts, pts[1:] + pts[:1]):
        k, l = math.hypot(q[0] - p[0], q[1] - p[1]), math.hypot(r[0] - q[0], r[1] - q[1])
        n, o = (s * (p[1] - q[1]) / k, s * (q[0] - p[0]) / k), (s * (q[1] - r[1]) / l, s * (r[0] - q[0]) / l)
        d = b / max(.3, 1 + n[0] * o[0] + n[1] * o[1])
        out.append((q[0] + (n[0] + o[0]) * d, q[1] + (n[1] + o[1]) * d))
    return out


def xz(pts, y, h, m, b=.06, seg=1):
    """An outline (x, z) that stands upright, its back at y and h thick towards the front."""
    turns = [(q[0] - p[0]) * (r[1] - q[1]) - (q[1] - p[1]) * (r[0] - q[0]) for p, q, r in zip(pts, pts[1:] + pts[:1], pts[2:] + pts[:2])]
    if b and min(turns) < -1e-6 < 1e-6 < max(turns):          # the bevel of the kit grows into an opening, this one never does
        edge = inset(pts, b)
        ring = lambda q, at_: [(x, at_, z) for x, z in q]
        return loft([ring(edge, y), ring(pts, y - b), ring(pts, y - h + b), ring(edge, y - h)], m, 30)
    plate(pts, h, m, (0, y, 0), (90, 0, 0), b, seg)


def yz(pts, x, h, m, b=.06, seg=1):
    """An outline (y, z) that stands upright, from x to x + h."""
    plate(pts, h, m, (x, 0, 0), (90, 0, 90), b, seg)


def span(x0, x1, y0, y1, z0, z1, m, b=.06):
    plank(((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), (x1 - x0, y1 - y0, z1 - z0), m, b)


def side(x, y=0., z=0.):
    """Inside the block the front looks to the side x is on."""
    return at((x, y, z), (0, 0, 90 if x > 0 else -90))


def turned(a, r=0., z=0.):
    """Inside the block the front looks away from the axis: 0 is the front, 90 the right."""
    return at((r * sin(rad(a)), -r * cos(rad(a)), z), (0, 0, a))


def studs(pts, y=0., r=.12, m=STLL):
    for x, z in pts:
        stud(x, y, z, r, m)


def rounded(w, h, r, n=3, x=0., z=0.):
    """Outline (x, z) of a rectangle with round corners, z its lower edge."""
    out = []
    for sx, sz, a in ((1, 0, -90), (1, 1, 0), (-1, 1, 90), (-1, 0, 180)):
        cx, cz = x + sx * (w / 2 - r), z + (h - r if sz else r)
        out += [(cx + r * cos(rad(a + 90 * k / n)), cz + r * sin(rad(a + 90 * k / n))) for k in range(n + 1)]
    return out


def ringplate(outer, inner, y, h, m, b=.06):
    """A frame that stands upright between two outlines with the same number of points. Its back is at y."""
    n = len(outer)
    lo, li = outer, inner
    bm = bmesh.new()
    f = lambda p, yy: bm.verts.new((p[0], yy, p[1]))
    mix = lambda p, q, d: (p[0] + (q[0] - p[0]) * d, p[1] + (q[1] - p[1]) * d)
    width = min((Vector(p) - Vector(q)).length for p, q in zip(outer, inner))
    d = min(.4, b / max(width, .01))
    rows = [[f(p, y) for p in lo], [f(p, y - h + b) for p in lo], [f(mix(p, q, d), y - h) for p, q in zip(lo, li)],
            [f(mix(q, p, d), y - h) for p, q in zip(lo, li)], [f(q, y - h + b) for q in li], [f(q, y) for q in li]]
    for a, c in zip(rows, rows[1:]):
        for i in range(n):
            j = (i + 1) % n
            bm.faces.new((a[i], a[j], c[j], c[i]))
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new((rows[5][i], rows[5][j], rows[0][j], rows[0][i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, m, 30)


def wheel(x, y, r, w, m=TIRE, hub=YEL, n=12, face_=1, cap=STLD):
    """A tyre with a hub that shows to the side face_ (1 the right)."""
    with at((x, y, r), (0, 90 * face_, 0)):
        k = r * .2
        lathe([(0, -w / 2), (r * .8, -w / 2), (r, -w / 2 + k), (r, w / 2 - k), (r * .86, w / 2), (r * .62, w / 2), (r * .56, w / 2 - k * .8)], m, n=n, angle=45)
        lathe([(r * .58, w / 2 - k * .8), (r * .44, w / 2 - k * .3), (r * .3, w / 2 - k * .3), (r * .24, w / 2 + k * .3), (0, w / 2 + k * .3)], [hub, hub, cap, cap], n=n, angle=35)


def cage(p, r, h, glow="g_red", m=IRN, base=STLD, bars_=6, n=10):
    """A signal lamp under a wire cage, its foot at p."""
    x, y, z = p
    lathe([(r * 1.35, z), (r * 1.35, z + h * .12), (r * 1.1, z + h * .2), (r * .8, z + h * .22)], base, (x, y, 0), n=n, angle=35)
    lathe([(r * .8, z + h * .2), (r * .82, z + h * .6), (r * .6, z + h * .84), (0, z + h * .92)], glow, (x, y, 0), n=n, angle=70)
    for i in range(bars_):
        a = 2 * pi * i / bars_
        q = lambda k, zz: (x + cos(a) * r * k, y + sin(a) * r * k, z + h * zz)
        sweep([q(1.1, .15), q(1.1, .64), q(.72, .93), q(.1, 1.0)], r * .085, m, 3, caps=False)
    for zz, k in ((.45, 1.1),):
        torus((x, y, z + h * zz), r * k, r * .08, m, n=n, k=3)
    lathe([(r * .24, z + h * .95), (r * .2, z + h * 1.03), (0, z + h * 1.04)], m, (x, y, 0), n=6)


def slats(x0, x1, y0, y1, z, n, m=RUB, gap=RUBD):
    """A belt of cross plates between y0 and y1."""
    face([(x0, y0, z - .05), (x1, y0, z - .05), (x1, y1, z - .05), (x0, y1, z - .05)], gap)
    d = (y1 - y0) / n
    for i in range(n):
        plank(((x0 + x1) / 2, y0 + (i + .5) * d, z), (x1 - x0, d * .88, .12), m, 0)


def chip(x, z, k, y, m=CONC, n=6):
    """A spot where paint came off a wall that looks to the front."""
    face([(x + k * cos(a) * (1 + .3 * (i % 2)), y, z + k * 1.2 * sin(a) * (1 + .35 * ((i + 1) % 3 == 0))) for i, a in enumerate(between(0, 2 * pi, n)[:-1])], m)

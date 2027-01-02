"""Shared pieces of the cruise ship: turned brass, railings with rings, mahogany posts, drapes, gauges, rivets. Studs, Z up, front -Y.
The rest comes from the kits of the zoo, the pool, the airport and the moon."""
import sys
from pathlib import Path
HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent / 'zoo'), str(HERE.parent / 'pool'), str(HERE.parent / 'jungle')]
from zookit import *  # noqa: F403,E402
from huts import hole, pane, panel  # noqa: F401,E402
import cruisepaint  # noqa: E402,F401
import kit  # noqa: E402
import tones  # noqa: E402

tones.add(kit)
MH, MHD, MHL, MHX = "qmh:qwood", "qmhD:qwood", "qmhL:qwood", "qmhX:qrail"
TW, TWD, TWL = "qmh:qrail", "qmhD:qrail", "qmhL:qrail"                    # turned wood and hand rails
QB, QBD, QBL = "qbr:qbrass", "qbrD:qbrass", "qbrL:qbrass"
GI, GID, GIL = "qbr:qgilt", "qbrD:qgilt", "qbrL:qgilt"                    # thin brass
CR, CRD, CRL, CRS = "qcr:qenamel", "qcrD:qenamel", "qcrL:qenamel", "qcrS:qenamel"
RC, RCD, RCL = "qrd:qcarpet", "qrdD:qcarpet", "qrdL:qcarpet"
RV, RVD, RVL, RVX = "qrd:qvelvet", "qrdD:qvelvet", "qrdL:qvelvet", "qrdX:qvelvet"
RP_, RPD_, RPL_ = "qrd:qenamel", "qrdD:qenamel", "qrdL:qenamel"
FR, FRL, FRD = "qgd:qlinen", "qgdL:qlinen", "qgdD:qlinen"
GN, GND, GNL, GNX = "qgn:qmachine", "qgnD:qmachine", "qgnL:qmachine", "qgnX:qmachine"
SS, SSD, SSL = "qst:qsteel", "qstD:qsteel", "qstL:qsteel"
SV, SVD, SVL = "qsv:qsilver", "qsvD:qsilver", "qsvL:qsilver"
CXW, CXS, CXM = "qcxL:qcrystal", "qcxS:qcrystal", "qcxM:qcrystal"
CRF = "qcrL:ziron"                                                        # thin mouldings, too narrow for rust
CX, CXL, CXD, CXB = "qcx:qcrystal", "qcxL:qcrystal", "qcxD:qcrystal", "qcxB:qcrystal"
LN, LND, LNL = "qln:qlinen", "qlnD:qlinen", "qlnL:qlinen"
BK_, BKD_, BKL_ = "qbk:qenamel", "qbkD:qenamel", "qbkL:qenamel"
OR_, ORD, ORL = "qor:qorange", "qorD:qorange", "qorL:qorange"
MB, MBL = "qmb:qmarble", "qmbL:qmarble"
FACE, INKY = "qface:zglossy", "qbkD:zglossy"
PW = "g_warm"
OVAL = [(-.2, -.12), (.2, -.12), (.25, .02), (.14, .16), (-.14, .16), (-.25, .02)]


def hand(pts, sec=OVAL, m=TW, s=1., caps=True, closed=False):
    """A rail with a profile that stays upright: sec is (to the right, up)."""
    P = [Vector(p) for p in pts]
    n = len(P)
    rows = []
    for i, p in enumerate(P):
        t = (P[(i + 1) % n] - P[i - 1]) if closed else P[min(i + 1, n - 1)] - P[max(i - 1, 0)]
        t.z = 0
        t = t.normalized() if t.length > 1e-6 else Vector((0, 1, 0))
        x = Vector((t.y, -t.x, 0))
        rows.append([p + x * a * s + Z * b * s for a, b in sec])
    bm = bmesh.new()
    vs = [[bm.verts.new(v) for v in r] for r in rows]
    k = len(sec)
    for i in range(n if closed else n - 1):
        a, b = vs[i], vs[(i + 1) % n]
        for j in range(k):
            bm.faces.new((a[j], a[(j + 1) % k], b[(j + 1) % k], b[j]))
    if caps and not closed:
        bm.faces.new(vs[0][::-1]), bm.faces.new(vs[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, m, 50)


def balustrade(B, L, H=3.5, cells=5, r=.055, bars=2, m=GI, rail=TW, n=None, R=None, s=1.):
    """Brass bars with a ring in the middle of every cell under a wooden rail. B(u) is the foot line, u from 0 to L."""
    n = n or cells * 2
    line = lambda z: [Vector(B(L * i / n)) + Z * z for i in range(n + 1)]
    lo, hi = .32, H - .62
    for z in (lo, hi):
        sweep(line(z), r * 1.25, m, 4, caps=False, angle=80)
    hand(line(H), m=rail, s=s)
    c = L / cells
    R = R or min(c * .3, (hi - lo) * .34)
    mid = (lo + hi) / 2
    def bar_(u, a, b):
        p = Vector(B(u))
        sweep([p + Z * a, p + Z * b], r, m, 4, caps=False, angle=80)
    for i in range(cells):
        u0 = c * (i + .5)
        pts = [Vector(B(u0 + R * cos(2 * pi * k / 12))) + Z * (mid + R * sin(2 * pi * k / 12)) for k in range(12)]
        sweep(pts, r * 1.2, m, 4, closed=True, angle=80)
        for q in range(bars):
            d = R + (c / 2 - R) * q / bars
            for g in SIDES:
                bar_(u0 + g * d, lo, hi)
        bar_(u0, lo, mid - R)
        bar_(u0, mid + R, hi)
        if i:
            bar_(c * i, 0, H - .1)


def ballknob(p, r, m=QB, n=12, neck=.35):
    """The golden ball on a post."""
    lathe([(r * 1.15, 0), (r * 1.15, r * .16), (r * .5, r * neck)] + [(r * cos(rad(a)), r * (neck + .86) + r * sin(rad(a))) for a in (-55, -28, 0, 28, 55, 78)] + [(0, r * (neck + 1.86))], m, p, n=n, angle=60)


def newel(p, h, w=1., ball_=.58, base=True, foot=.9):
    """A mahogany post: marble foot, brass collars, sunk fields, golden ball."""
    x, y, z = p
    if base:
        box((x, y, z + foot / 2), (w * 1.5, w * 1.5, foot), MB, .1, seg=1)
        box((x, y, z + foot + .2), (w * 1.3, w * 1.3, .4), QB, .1, seg=1)
    z0 = z + (foot + .4 if base else 0)
    z1 = z + h - .6
    box((x, y, (z0 + z1) / 2), (w, w, z1 - z0), MH, .09, seg=1)
    if z1 - z0 > 1.2:
        for a in (0, 90, 180, 270):
            with at((x, y, 0), (0, 0, a)):
                panel(0, (z0 + z1) / 2, w * .62, (z1 - z0) * .78, -w / 2, MHL, .05, .08)
    box((x, y, z1 + .12), (w * 1.18, w * 1.18, .24), QB, .06, seg=1)
    box((x, y, z1 + .42), (w * 1.34, w * 1.34, .36), QB, .12, seg=1)
    ballknob((x, y, z1 + .58), ball_)


def frame(pts, t, m, k=3, lift=0):
    """A thin moulding around an outline."""
    sweep(pts, t, m, k, closed=True, angle=80)


def rivets(a, b, n, r=.09, m=CRD, way=(0, -1, 0)):
    """A row of small heads that look towards way."""
    a, b = Vector(a), Vector(b)
    e = [math.degrees(v) for v in (-Vector(way)).to_track_quat("Y", "Z").to_euler()]
    for i in range(n):
        p = a.lerp(b, i / max(1, n - 1))
        with at(tuple(p), e):
            stud(0, 0, 0, r, m, 5)


def gauge(c, r, hand_=30, m=QB, n=16, deep=.3, ticks=8, tube_=True):
    """A round dial that looks to the front, c the middle of its back."""
    with at(c):
        with at((0, 0, 0), (90, 0, 0)):
            lathe([(r * 1.16, 0), (r * 1.16, deep * .75), (r * 1.04, deep), (r * .9, deep), (r * .86, deep * .62)], m, n=n, angle=35)
            lathe([(0, deep * .6), (r * .9, deep * .6)], FACE, n=n)
        y = -deep * .6 - .015
        for i in range(ticks):
            a = rad(-45 + 270 * i / (ticks - 1))
            with at((0, y, 0), (0, math.degrees(a) - 90, 0)):
                face([(-r * .025, 0, r * .62), (r * .025, 0, r * .62), (r * .025, 0, r * .78), (-r * .025, 0, r * .78)], INKY)
        with at((0, y - .02, 0), (0, hand_, 0)):
            face([(-r * .07, 0, -r * .2), (r * .07, 0, -r * .2), (0, 0, r * .66)], INKY)
        with at((0, y - .02, 0), (90, 0, 0)):
            cyl((0, 0, .03), r * .11, .08, INKY, b=0, n=6)


def spokes(R, r, hub, n, m, t=.1, y=0., start=0., k=5):
    for i in range(n):
        a = 2 * pi * i / n + start
        sweep([(cos(a) * hub, y, sin(a) * hub), (cos(a) * R, y, sin(a) * R)], t, m, k, caps=False, angle=70)


def ringy(R, r, m, n=16, k=5, y=0.):
    """A torus that looks to the front."""
    with at((0, y, 0), (90, 0, 0)):
        torus((0, 0, 0), R, r, m, n=n, k=k)


def chain(a, b, n, r=.2, t=.06, m=QB, seg=8):
    """Links that hang from a to b, every other one turned."""
    a, b = Vector(a), Vector(b)
    e = [math.degrees(v) for v in (b - a).to_track_quat("X", "Z").to_euler()]
    long = (b - a).length / n
    for i in range(n):
        with at(tuple(a.lerp(b, (i + .5) / n)), e):
            with at((0, 0, 0), (90 * (i % 2), 0, 0), ((long / 2 + t * 1.6) / (r + t), .72, 1)):
                torus((0, 0, 0), r, t, m, n=seg, k=4)


def folds(rows, amp, waves, m, way=(0, -1, 0), n=24, phase=0., angle=60, tone=None, both=None):
    """A hanging cloth. rows: (x0, x1, y, z, how deep the folds are there from 0 to 1), from below upwards."""
    out = []
    w = Vector(way)
    for x0, x1, y, z, k in rows:
        out.append([Vector((x0 + (x1 - x0) * i / n, y, z)) + w * amp * k * (.5 + .5 * sin(2 * pi * waves * i / n + phase)) for i in range(n + 1)])
    pick = tone or (lambda i, j: m)
    grid(out, pick, angle)
    if both:
        grid(out, both, angle, inside=True)


def swag(x0, x1, y, z, drop, out=.35, m=RV, md=RVD, fr=FR, n=8, rows=3, top=.0, tassel=0.):
    """A gathered half moon of velvet with a golden fringe, hung from x0 to x1."""
    R = []
    for i in range(rows + 1):
        t = i / rows
        r = []
        for j in range(n + 1):
            u = j / n
            sagg = (1 - (2 * u - 1) ** 2)
            zz = z - (top + (drop - top) * t) * sagg - .08 * t
            bulge = out * sagg * sin(pi * min(1, .25 + .75 * t)) + (.07 if i % 2 else 0) * sagg
            r.append((x0 + (x1 - x0) * u, y - bulge, zz))
        R.append(r)
    grid(R[::-1], lambda i, j: (m, md, m)[i % 3], 50)
    low = R[-1]
    f = [(p[0], p[1] - .02, p[2] - .36) for p in low]
    grid([f, [(p[0], p[1] - .04, p[2] + .06) for p in low]], lambda i, j: fr if j % 2 else FRL, 50)
    if tassel:
        for x in (x0, x1):
            lathe([(0, -tassel), (.13, -tassel), (.1, -tassel * .5), (.14, -tassel * .36), (.06, -tassel * .2), (0, 0)], FR, (x, y - .12, z + .05), n=6, angle=60)

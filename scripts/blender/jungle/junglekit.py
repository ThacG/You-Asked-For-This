"""Shared pieces of the jungle: leaves with a raised rib, rosettes, creepers, moss, ropes, old cut stones, square spirals. Studs, Z up, front -Y.
Directions are degrees seen from above: 0 is the front, 90 the right side. The rest comes from the kits of the airport and the moon."""
import sys
from pathlib import Path
HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent / 'airport')]
from airkit import *  # noqa: F403,E402
import junglepaint  # noqa: E402,F401
import kit  # noqa: E402
import sculpt as S  # noqa: E402
import tones  # noqa: E402

tones.add(kit)
ST, STB, STC, STD, STL = "jst:jstone", "jstB:jstone", "jstC:jstone", "jstD:jstone", "jstL:jslab"
CUT = (ST, STB, STC, ST)
CL, CLB, CLD, CLL = "jcl:jcliff", "jclB:jcliff", "jclD:jcliff", "jclL:jcliff"
MO, MOL, MOD = "jmoss:jmossy", "jmossL:jmossy", "jmossD:jmossy"
LF, LFL, LFD, LFY, LFK = "jlf:jwaxy", "jlfL:jwaxy", "jlfD:jwaxy", "jlfY:jwaxy", "jlfK:jwaxy"
GREENS = (LF, LFL, LF, LFD)
BK, BKL, BKD, VN, VNL = "jbk:jbark", "jbkL:jbark", "jbkD:jbark", "jvine:jbark", "jvineL:jbark"
WD, WDB, WDD, WDL = "jwd:jplank", "jwdB:jplank", "jwdD:jplank", "jwdL:jlog"
RP, RPD = "jrope:jcord", "jropeD:jcord"
DARKH = "jdark:rubber"
Z = Vector((0, 0, 1))


def dirv(a):
    return Vector((sin(rad(a)), -cos(rad(a)), 0))


def skin(quads, m, angle=40):
    """Polygons given as (points, the side that shows)."""
    bm = bmesh.new()
    known = {}

    def vert(p):
        key = tuple(round(v, 4) for v in p)
        if key not in known:
            known[key] = bm.verts.new(p)
        return known[key]
    for pts, way in quads:
        q = []
        for p in pts:
            v = vert(p)
            if v not in q:
                q.append(v)
        if len(q) < 3:
            continue
        n = (q[1].co - q[0].co).cross(q[2].co - q[0].co)
        try:
            bm.faces.new(q if n.dot(way) > 0 else q[::-1])
        except ValueError:
            pass
    emit(bm, m, angle)


def leaf(p, a, pitch, L, W, m, bend=60, n=2, fold=.28, peak=.42, back=None, both=True, twist=0., thick=.03, angle=22):
    """A leaf that starts at p towards a, rises with pitch degrees and bends down by bend until its tip. 8 triangles with n 2, 16 with n 3."""
    way, side = dirv(a), dirv(a + 90)
    c, rows = Vector(p), []
    g = math.log(.5) / math.log(peak)
    for i in range(n + 1):
        t = i / n
        if i:
            b = rad(pitch - bend * (i - .5) / n)
            c = c + (way * cos(b) + Z * sin(b)) * (L / n)
        b = rad(pitch - bend * t)
        up = Z * cos(b) - way * sin(b)
        s = (side * cos(rad(twist)) + up * sin(rad(twist)))
        w = W / 2 * sin(pi * t ** g) if 0 < i < n else 0
        rows.append((c - s * w - up * fold * w, c.copy(), c + s * w - up * fold * w, up))
    top = []
    for (l0, c0, r0, u0), (l1, c1, r1, u1) in zip(rows, rows[1:]):
        top += [((l0, c0, c1, l1), u0 + u1), ((c0, r0, r1, c1), u0 + u1)]
    skin(top, m, angle)
    if both:
        skin([([v - Vector(u).normalized() * thick for v in q], -u) for q, u in top], back or m, angle)
    return rows[-1][1]


def rosette(p, n, L, W, ms=GREENS, pitch=(28, 62), bend=(50, 90), seg=2, a0=None, arc=360, back=None, fold=.28, peak=.42):
    """A plant with leaves all around, or only over an arc around a0."""
    start = rnd.uniform(0, 360) if a0 is None else a0
    for i in range(n):
        a = start + (arc * (i / n) if arc == 360 else arc * ((i + .5) / n - .5)) + rnd.uniform(-10, 10)
        k = rnd.uniform(.78, 1.1)
        high = pitch[1] if i % 2 else pitch[0]
        leaf(p, a, high + rnd.uniform(-8, 8), L * k, W * k, ms[i % len(ms)], rnd.uniform(*bend), seg, fold, peak, back)


def bush(p, L, n=8, W=None, ms=GREENS, seg=2, back=None):
    """Two storeys of leaves."""
    W = W or L * .42
    rosette(p, n, L, W, ms, (18, 40), (45, 80), seg, back=back)
    rosette(p, max(3, n // 2), L * .8, W * .9, ms, (58, 72), (40, 70), seg, back=back)


def bromeliad(p, L, n=10, m="jred:jwaxy", m2="jredL:jwaxy"):
    rosette(p, n, L, L * .24, (m, m2, m), (30, 58), (20, 50), 2, peak=.5)
    rosette(p, 4, L * .7, L * .2, (m2,), (76, 84), (10, 25), 2, peak=.5)


def creeper(line, n, size=.6, stem=.07, ms=(LF, LFL, LFD), out=(0, -1, 0), m=VN, k=3, fine=4, both=False):
    """A climber along a line with leaves on both sides of it. Flat leaves of 2 triangles."""
    P = [Vector(p) for p in curve(line, fine)]
    if stem:
        sweep(P, stem, m, k)
    O = Vector(out).normalized()
    for i in range(n):
        t = (i + .5) / n * (len(P) - 1)
        j = min(int(t), len(P) - 2)
        p, way = P[j].lerp(P[j + 1], t - j), (P[j + 1] - P[j]).normalized()
        s = way.cross(O)
        s = (s.normalized() if s.length > .1 else Vector((1, 0, 0))) * (1 if i % 2 else -1)
        d = (s + way * rnd.uniform(-.2, .5) + O * rnd.uniform(.25, .55) + Vector((0, 0, -.45))).normalized()
        l = size * rnd.uniform(.75, 1.25)
        w = d.cross(O).normalized() * l * .31
        b, tip, mid = p + O * .05, p + d * l, p + d * l * .42 + O * .12 * l
        q = [((b, mid - w - O * .1 * l, tip, mid), O), ((b, mid, tip, mid + w - O * .1 * l), O)]
        flat = [((b, mid + w, tip), O), ((b, tip, mid - w), O)]
        skin(flat, ms[i % len(ms)], 20)
        if both:
            skin([([v - O * .03 for v in f], -O) for f, _ in flat], ms[i % len(ms)], 20)


def strands(a, b, n, long, m=MO, w=.13):
    """Thin moss threads that hang from a line."""
    a, b = Vector(a), Vector(b)
    for i in range(n):
        p = a.lerp(b, (i + rnd.uniform(.2, .8)) / n)
        l = long * rnd.uniform(.45, 1.2)
        sweep([p, p + Vector((rnd.uniform(-.1, .1), rnd.uniform(-.1, .1), -l))], [w, w * .25], m, 3, caps=False)


def fringe(a, b, deep, drop, m=MO, n=None, lift=.09, out=None):
    """Moss that lies on a ledge and hangs over its edge from a to b. deep: how far it reaches back, out: the way the wall looks."""
    a, b = Vector(a), Vector(b)
    n = n or max(3, round((b - a).length / .8))
    way = (b - a).normalized()
    O = Vector(out).normalized() if out else way.cross(Z).normalized()
    f = lambda i: a.lerp(b, i / n)
    edge, back, low = [], [], []
    for i in range(n + 1):
        e = 0 if i in (0, n) else 1
        p = f(i)
        edge.append(p + O * lift * 1.6 + Z * lift * (.4 + .6 * e))
        back.append(p - O * (deep * rnd.uniform(.5, 1.1) * (.35 + .65 * e)) + Z * (-.02))
        low.append(p + O * lift + Z * (-drop * (rnd.uniform(.65, 1.2) if i % 2 else rnd.uniform(.12, .4)) * (.3 + .7 * e)))
    mid = [e.lerp(k, .5) + Z * lift * .9 for e, k in zip(edge, back)]
    q = []
    for i in range(n):
        q += [((back[i], back[i + 1], mid[i + 1], mid[i]), Z), ((mid[i], mid[i + 1], edge[i + 1], edge[i]), Z + O * .2), ((edge[i], edge[i + 1], low[i + 1], low[i]), O + Z * .1)]
    skin(q, m, 75)


def pad(c, rx, ry, h=.25, m=MO, rot=(0, 0, 0), n=10):
    """A cushion of moss with a ragged edge."""
    ring = [(rx * k * cos(t), ry * k * sin(t)) for i in range(n) for t, k in ((2 * pi * i / n, rnd.uniform(.86, 1.14) if i % 2 else rnd.uniform(.6, .85)),)]
    with at(c, rot):
        top = Vector((0, 0, h))
        q = []
        for i in range(n):
            p, r = ring[i], ring[(i + 1) % n]
            hi = lambda v: Vector((v[0] * .66, v[1] * .66, h * .86))
            lo = lambda v: Vector((v[0], v[1], -.05))
            q += [((top, hi(p), hi(r)), Z), ((hi(p), lo(p), lo(r), hi(r)), Vector((p[0] + r[0], p[1] + r[1], .5)))]
        skin(q, m, 80)


def block(c, size, m=ST, b=.14, jit=.06, rot=(0, 0, 0), hide=('bottom',)):
    """An old cut stone, c its middle. Sides nobody sees are left out: bottom, back, front, left, right, top."""
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1)
    bmesh.ops.scale(bm, vec=size, verts=bm.verts)
    bm.normal_update()
    ways = {'bottom': (0, 0, -1), 'top': (0, 0, 1), 'back': (0, 1, 0), 'front': (0, -1, 0), 'left': (-1, 0, 0), 'right': (1, 0, 0)}
    gone = [f for f in bm.faces if any(f.normal.dot(Vector(ways[h])) > .9 for h in hide)]
    bmesh.ops.delete(bm, geom=gone, context="FACES")
    for v in bm.verts:
        v.co += Vector([rnd.uniform(-jit, jit) for _ in range(3)])
    bevel(bm, min(b, min(size) * .3), 1)
    with at(c, rot):
        emit(bm, m if isinstance(m, str) else rnd.choice(m), 34)


def split(x0, x1, long, wob=.18, shift=0.):
    """Joints between stones."""
    n = max(1, round((x1 - x0) / long))
    d = (x1 - x0) / n
    xs = [x0] + [x0 + d * (i + shift + rnd.uniform(-wob, wob)) for i in range(1, n)] + [x1]
    return [x for i, x in enumerate(xs) if i in (0, len(xs) - 1) or x0 + .2 * d < x < x1 - .2 * d]


def pillows(x0, x1, z0, z1, long, rows=1, ms=CUT, b=.22, out=.3, skip=None, y=0.):
    """A wall of old stones that looks to the front: 10 triangles each, no gaps. skip(x, z) leaves stones out."""
    for r in range(rows):
        lo, hi = z0 + (z1 - z0) * r / rows, z0 + (z1 - z0) * (r + 1) / rows
        xs = split(x0, x1, long, shift=.5 * (r % 2) if rows > 1 else 0)
        for a, c in zip(xs, xs[1:]):
            if skip and skip((a + c) / 2, (lo + hi) / 2):
                continue
            o = out * rnd.uniform(.5, 1.25)
            outer = [Vector(p) for p in ((a, y, lo), (c, y, lo), (c, y, hi), (a, y, hi))]
            j = lambda: rnd.uniform(.7, 1.5) * b
            inner = [Vector(p) for p in ((a + j(), y - o, lo + j()), (c - j(), y - o, lo + j()), (c - j(), y - o, hi - j()), (a + j(), y - o, hi - j()))]
            F_ = Vector((0, -1, 0))
            skin([(inner, F_)] + [((outer[i], outer[(i + 1) % 4], inner[(i + 1) % 4], inner[i]), F_) for i in range(4)], rnd.choice(ms), 25)


def ledge(x0, x1, z0, z1, deep, long, ms=CUT, y=0., b=.2, jit=.07, skip=None, ends=()):
    """A row of stones on top of a wall, their front at y."""
    xs = split(x0, x1, long)
    for a, c in zip(xs, xs[1:]):
        if skip and skip((a + c) / 2, (z0 + z1) / 2):
            continue
        o = rnd.uniform(-.1, .16)
        block(((a + c) / 2, y + deep / 2 - o, (z0 + z1) / 2), (c - a - .05, deep, z1 - z0), ms, b, jit, hide=('back', 'bottom'))


def meander(w, m=STL, h=.14, band=None, flip=1, rounds=7, wall=True, c=(0, 0, 0), rot=(0, 0, 0)):
    """A square spiral w wide that stands out of a wall looking to the front, its middle at c."""
    k, q = w / 2, w * .29
    band = band or w * .15
    k -= band / 2
    path = [(-k, -k), (-k, k), (k, k), (k, -k), (-k + q, -k), (-k + q, k - q), (k - q, k - q), (k - q, -k + q), (-k + 2 * q, -k + q)][:rounds + 1]
    L, R = [], []
    for i, p in enumerate(path):
        p = Vector(p)
        d0 = (p - Vector(path[i - 1])).normalized() if i else None
        d1 = (Vector(path[i + 1]) - p).normalized() if i < len(path) - 1 else None
        d0, d1 = d0 or d1, d1 or d0
        n0, n1 = Vector((-d0.y, d0.x)), Vector((-d1.y, d1.x))
        o = (n0 + n1) * (band / 2) if (n0 - n1).length > .1 else n0 * (band / 2)
        L.append(p + o), R.append(p - o)
    up = lambda v, y: Vector((v.x * flip, y, v.y))
    F_ = Vector((0, -1, 0))
    with at(c, rot):
        quads, walls = [], []
        for i in range(len(path) - 1):
            quads.append(((up(L[i], -h), up(L[i + 1], -h), up(R[i + 1], -h), up(R[i], -h)), F_))
            n = (L[i] - R[i] + L[i + 1] - R[i + 1])
            walls += [((up(L[i], 0), up(L[i + 1], 0), up(L[i + 1], -h), up(L[i], -h)), up(n, 0)), ((up(R[i], 0), up(R[i + 1], 0), up(R[i + 1], -h), up(R[i], -h)), up(-n, 0))]
        skin(quads + (walls if wall else []), m, 30)


def twist(a, b, r, m=RP, turn=4., k=4, quarter=True):
    """A rope of four strands between two points, straight, its pattern whole numbers of quarters so that pieces join. turn: quarters per stud / 2."""
    a, b = Vector(a), Vector(b)
    L = (b - a).length
    q = max(1, round(L * turn / 2))
    n = q * 2
    way = (b - a).normalized()
    x = way.orthogonal().normalized()
    y = way.cross(x)
    rows = []
    for i in range(n + 1):
        t = 2 * pi / k * q * i / n
        rows.append([a.lerp(b, i / n) + (x * cos(t + 2 * pi * j / k) + y * sin(t + 2 * pi * j / k)) * r for j in range(k)])
    quads = []
    for i in range(n):
        for j in range(k):
            p = (rows[i][j], rows[i][(j + 1) % k], rows[i + 1][(j + 1) % k], rows[i + 1][j])
            quads.append((p, sum(p, Vector()) / 4 - a.lerp(b, (i + .5) / n)))
    skin(quads, m, 50)


def coil(c, r, R, n=2, m=RP, gap=None, rot=(0, 0, 0), seg=9, k=4):
    """Rope wound n times around a post, c the middle."""
    gap = gap or R * 1.9
    for i in range(n):
        torus((c[0], c[1], c[2] + (i - (n - 1) / 2) * gap), r + R * .6, R, m, rot, n=seg, k=k)


def root(pts, r0, r1, m=BK, k=5, fine=3, caps=False):
    P = curve(pts, fine)
    n = len(P) - 1
    sweep(P, [r0 + (r1 - r0) * (i / n) ** .8 for i in range(n + 1)], m, k, caps=caps)
    return P


def post(p, r, h, m=WD, top="jwdL:jlog", n=8, lean=(0, 0)):
    """A rough round post whose sawn end shows lighter wood."""
    with at(p, (lean[0], lean[1], 0)):
        ring = lambda rr, z, q=0.: [(rr * cos(2 * pi * i / n) * (1 + .07 * sin(i * 2.7 + q)), rr * sin(2 * pi * i / n) * (1 + .07 * sin(i * 2.7 + q)), z) for i in range(n)]
        rows = [ring(r * 1.08, 0), ring(r, h * .35, .6), ring(r * 1.02, h - r * .22, .2), ring(r * .84, h)]
        grid(rows, lambda i, j: m if i < 2 else top, 50, True)
        skin([([Vector(v) for v in rows[-1]], Z)], top, 30)


def up_moss(shape, level=.55, wave=.3, scale=2.4, seed=0, line=None):
    """A function that is positive where moss grows: on what looks upwards, with a ragged border. line(p): more or less of it."""
    g = np.random.default_rng(seed + 3)
    o = g.uniform(0, 6.28, 4)

    def f(p):
        e = .2
        d = [shape(p + np.array(v, np.float32)) - shape(p - np.array(v, np.float32)) for v in ((e, 0, 0), (0, e, 0), (0, 0, e))]
        up = d[2] / np.maximum(np.sqrt(sum(v * v for v in d)), 1e-6)
        x, y, z = p.T / scale
        w = np.sin(x * 2.1 + o[0] + z) * np.sin(y * 2.3 + o[1]) + .6 * np.sin((x - y) * 3.9 + o[2] + z * 1.7)
        return up - level + wave * w + (line(p) if line else 0)
    return f


def toned(moss, base, m=MO):
    """tone for sculpt: moss where the function is positive, otherwise base, which may be a function too."""
    def tone(mid):
        if moss(np.array([mid], np.float32))[0] > 0:
            return m
        return base(mid) if callable(base) else base
    return tone


def pebble(c, s, m=ST, seed=1, n=10, moss=True):
    crag((c[0], c[1], c[2] + s[2] * .42), s, m, n, seed, min(s) * .09, floor=c[2])
    if moss:
        pad((c[0], c[1], c[2] + s[2] * .84), s[0] * .36, s[1] * .36, .16, n=8)


def limb(pts, radii, ribs=0, depth=.16, wind=0., seed=0):
    """Like the limb of sculpt.py, but far away it knows its distance too, so that it can be blended over wide joints without spikes, and its
    furrows run on from one piece to the next."""
    P, R = np.array(pts, np.float32), np.array(radii, np.float32)
    ab = P[1:] - P[:-1]
    long = np.linalg.norm(ab, axis=1)
    before = np.concatenate([[0], np.cumsum(long)[:-1]])
    way = (P[-1] - P[0]) / np.linalg.norm(P[-1] - P[0])
    side = np.cross(way, (0, 1, 0) if abs(way[1]) < .8 else (1, 0, 0)).astype(np.float32)
    side /= np.linalg.norm(side)
    over = np.cross(way, side).astype(np.float32)

    def f(p):
        best = None
        for i in range(len(ab)):
            t = np.clip((p - P[i]) @ ab[i] / (ab[i] @ ab[i]), 0, 1)
            out = p - P[i] - t[:, None] * ab[i]
            far, r = np.linalg.norm(out, axis=1), R[i] + (R[i + 1] - R[i]) * t
            if ribs:
                turn = np.arctan2(out @ over, out @ side)
                along = (before[i] + t * long[i]) * wind + seed
                r = r * (1 + depth * .4 - depth * np.abs(np.sin(turn * ribs / 2 + along)) - depth * .3 * np.abs(np.sin(turn * (ribs / 2 + 2) - along * .7 + 1)))
            d = far - r
            best = d if best is None else np.minimum(best, d)
        return best.astype(np.float32)
    return f

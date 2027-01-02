"""Shared pieces of the theme park: bulbs in brass sockets, striped tents, peeling boards, shingles, friendly ghosts, little bears. Studs, Z up, front -Y.
The rest comes from the kits of the cruise ship, the zoo, the pool, the airport and the moon."""
import sys
from pathlib import Path
HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent / 'cruise')]
from cruisekit import *  # noqa: F403,E402
import fairpaint  # noqa: E402,F401
import kit  # noqa: E402
import tones  # noqa: E402

tones.add(kit)
tone = lambda n, f, more="": tuple(f"{n}{k}:{f}" for k in ("", *more))
PU, PUB, PUC, PUD, PUL, PUX = tone("ypu", "ypeel", "BCDLX")
SH, SHB, SHC, SHD = tone("yrf", "yshin", "BCD")
RD, RDB, RDD, RDL = tone("yrd", "ypeel", "BDL")
CM, CMB, CMD, CML = tone("ycr", "ycream", "BDL")
WO, WOB, WOC, WOD, WOL = tone("ywd", "ycarve", "BCDL")
YE, YED, YEL_ = tone("yye", "ymet", "DL")
LGR, LGRD, LGRL = tone("ygr", "ymet", "DL")
BU, BUB, BUD, BUL = tone("ybl", "ypeel", "BDL")
IO, IOD, IOL = tone("yir", "yiron", "DL")
TI, TID, TIL = tone("yti", "ytin", "DL")
GR_, GRD_, GRL_ = tone("ysn", "ygranite", "DL")
GHO, GHOD = "ygh:ypaint", "yghD:ypaint"
CRC, RDC, RDCD = "ycr:qlinen", "yrd:qlinen", "yrdD:qlinen"                       # canvas
DARKEST, PINKY = "yin:zglossy", "yto:zglossy"
RUBB, RUBD_ = "yirD:rubber", "yir:rubber"


def look_to(way):
    """Degrees that turn the front (-Y) towards way."""
    return [math.degrees(v) for v in (-Vector(way)).to_track_quat("Y", "Z").to_euler()]


def bulb(p, r=.24, way=(0, -1, 0), glow="g_warm", socket=QB, n=6, s=2):
    """A round bulb in its brass socket."""
    with at(tuple(p), look_to(way)):
        with at((0, 0, 0), (90, 0, 0)):
            if socket:
                lathe([(r * 1.3, 0), (r * 1.05, r * .5)], socket, n=n, angle=60)
            lathe([(r * 1.02, r * .48)] + ([(r * .68, r * 1.42)] if s == 2 else [(r * cos(rad(a)), r * .8 + r * .95 * sin(rad(a))) for a in (10, 42, 66)]) + [(0, r * 1.78)],
                  glow if glow != "g_warm" else ["g_warm", "g_core"] if s == 2 else ["g_warm", "g_warm", "g_core", "g_core"], n=n, angle=80)         # pale in the middle, orange around it


def bulbs(pts, r=.24, way=(0, -1, 0), **k):
    for p in pts:
        bulb(p, r, way(p) if callable(way) else way, **k)


def along(a, b, n, ends=True):
    a, b = Vector(a), Vector(b)
    return [a.lerp(b, i / (n - 1) if ends else (i + .5) / n) for i in range(n)]


def strips(xs, low, high, y, ms, lift=.07, gap=.04, way=-1, edge=True, deep=.12, back=None):
    """Upright boards between two lines low(x) and high(x). They look to the front with way -1, to the back with 1."""
    quads = {}
    for i, (a, b) in enumerate(zip(xs, xs[1:])):
        m = ms[i % len(ms)] if i % 3 else rnd.choice(ms)
        l = lift * rnd.uniform(.2, 1.3)
        a, b = a + gap / 2, b - gap / 2
        e = .0001
        za, zb, ya, yb = low(a + e), low(b - e), high(a + e), high(b - e)
        if max(ya - za, yb - zb) < .05:
            continue
        f = y + way * l
        g = y - way * deep
        if back:
            quads.setdefault(back, []).append((((a - gap / 2, g, za), (b + gap / 2, g, zb), (b + gap / 2, g, yb), (a - gap / 2, g, ya)), (0, way, 0)))
        q = quads.setdefault(m, [])
        q.append((((a, f, za), (b, f, zb), (b, f, yb), (a, f, ya)), (0, way, 0)))
        if edge:
            q.append((((a, f, za), (a, f, ya), (a, g, ya), (a, g, za)), (-1, 0, 0)))
            q.append((((b, f, zb), (b, f, yb), (b, g, yb), (b, g, zb)), (1, 0, 0)))
    for m, q in quads.items():
        skin([([Vector(p) for p in pts], Vector(w)) for pts, w in q], m, 10)


def boards(a, b, z0, z1, n, ms, lift=.06, gap=.05, back=PUX):
    """A wall of upright boards from a to b (x, y), seen from the right of the way from a to b."""
    a, b = Vector((*a, 0)), Vector((*b, 0))
    d = (b - a).normalized()
    with at(tuple(a), (0, 0, math.degrees(math.atan2(d.y, d.x)))):
        strips(between(0, (b - a).length, n), lambda x: z0, lambda x: z1, 0, ms, lift, gap, back=None)
        if back:
            plane([(0, .1, z0), ((b - a).length, .1, z0), ((b - a).length, .1, z1), (0, .1, z1)], back, (0, -1, 0))


def shingles(a, b, c, d, rows, cols, ms=(SH, SHB, SHC, SH), thick=.16, jag=.14, under=None, over=.22):
    """Shingles on a slope. a, b: the eaves from left to right as seen from outside, c, d: the ridge above b and above a."""
    a, b, c, d = (Vector(p) for p in (a, b, c, d))
    out = (b - a).cross(((c + d) - (a + b)) / 2).normalized()
    Q = {}
    for i in range(rows):
        t0, t1 = i / rows, min(1, (i + 1 + over) / rows)
        l0, r0, l1, r1 = a.lerp(d, t0), b.lerp(c, t0), a.lerp(d, t1), b.lerp(c, t1)
        wide = (r0 - l0).length
        n = max(1, round(cols * wide / (b - a).length))
        edges = [0] + [(k + (.5 if i % 2 else 0) + rnd.uniform(-.12, .12)) / n for k in range(0 if i % 2 else 1, n)] + [1]
        for u, v in zip(edges, edges[1:]):
            if v - u < .01:
                continue
            g = .03 / max(wide, .1)
            slip = (a - d).normalized() * rnd.uniform(-jag * .3, jag)
            p, q = l0.lerp(r0, u + g) + slip, l0.lerp(r0, v - g) + slip
            s, r = l1.lerp(r1, u + g), l1.lerp(r1, v - g)
            h = thick * rnd.uniform(.8, 1.25)
            m = rnd.choice(ms)
            e = Q.setdefault(m, [])
            e.append(((p + out * h, q + out * h, r + out * .02, s + out * .02), out))
            e.append(((p + out * h, q + out * h, q - out * .03, p - out * .03), a - d))
    for m, q in Q.items():
        skin(q, m, 12)
    if under:
        skin([((a - out * .03, b - out * .03, c - out * .03, d - out * .03), -out), ((a - out * .02, b - out * .02, c - out * .02, d - out * .02), out)], under)


def spire(c, w, h, rows=4, hang=.3, flare=.16, lean=(0, 0), ms=(SH, SHB, SHC, SH), cols=4, top=.12, ball_=.2, under=PUD):
    """A pointed roof of shingles over a square tower."""
    c = Vector(c)
    tip = c + Vector((lean[0], lean[1], h))
    k = w / 2 + hang
    for q in range(4):
        x, y = dirv(90 * q + 90), dirv(90 * q)
        a, b = c + y * k - x * k, c + y * k + x * k
        m0, m1 = a.lerp(tip, .34) + (x - y) * flare, b.lerp(tip, .34) + (-x - y) * flare
        shingles(a, b, m1, m0, max(1, rows // 3), cols, ms, thick=.11, jag=.08, under=SHD)
        shingles(m0, m1, tip + (x + y) * top * .5, tip + (-x + y) * top * .5, rows - max(1, rows // 3), max(2, cols - 1), ms, thick=.1, jag=.08, under=SHD)
        skin([((a, b, c), -Z)], under)
    lathe([(top * 1.9, -.16), (top * 1.1, .06), (ball_ * .4, .2), (ball_ * .4, .32)] + [(ball_ * cos(rad(e)), .32 + ball_ * (.8 + sin(rad(e)))) for e in (-50, -10, 30, 65)] + [(0, .32 + ball_ * 1.9)], QB, tuple(tip), n=7, angle=60)


def smooth(pts, n=2):
    """A closed outline through the given corners, without any corner."""
    k, out = len(pts), []
    for i in range(k):
        a, b, c, d = (Vector(pts[(i + j) % k]) for j in (-1, 0, 1, 2))
        for q in range(n):
            t = q / n
            out.append(tuple(.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3)))
    return out


GHOSTS = {  # clockwise from the top of the head, 1 high: with a tail, and with a broad foot
    "tail": [(0, 1), (.13, .975), (.21, .89), (.235, .78), (.25, .68), (.32, .695), (.40, .67), (.435, .6), (.395, .535), (.31, .52), (.24, .46), (.21, .36), (.165, .25), (.12, .15), (.1, .07), (.13, 0),
             (.04, .03), (-.03, .11), (-.1, .21), (-.17, .32), (-.215, .42), (-.25, .49), (-.32, .515), (-.41, .52), (-.45, .585), (-.42, .66), (-.33, .69), (-.25, .67), (-.235, .78), (-.21, .89), (-.13, .975)],
    "foot": [(0, 1), (.11, .978), (.18, .905), (.205, .8), (.212, .7), (.27, .725), (.33, .702), (.346, .64), (.32, .575), (.265, .55), (.215, .49), (.192, .39), (.2, .25), (.232, .1), (.268, 0),
             (-.268, 0), (-.235, .1), (-.2, .25), (-.192, .39), (-.208, .51), (-.27, .575), (-.335, .63), (-.346, .71), (-.31, .77), (-.25, .775), (-.212, .735), (-.2, .82), (-.175, .91), (-.105, .978)]}


def ghost_line(kind="tail", s=1., n=2, wide=1.):
    return [(x * s * wide, z * s) for x, z in smooth(GHOSTS[kind], n)[::-1]]


def flatly(pts, y, m, way=-1):
    """A flat shape (x, z) that looks to the front at y."""
    bm = bmesh.new()
    f = bm.faces.new([bm.verts.new((x, y, z)) for x, z in pts])
    bm.normal_update()
    if f.normal.y * way < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    if len(pts) > 12:                                     # no slivers, they cannot hold a surface
        bmesh.ops.triangulate(bm, faces=bm.faces, ngon_method='BEAUTY')
    bm.normal_update()
    emit(bm, m, 30)


def egg(x, z, a, b, n=10, tilt=0.):
    return [(x + a * cos(2 * pi * i / n) * cos(rad(tilt)) - b * sin(2 * pi * i / n) * sin(rad(tilt)), z + a * cos(2 * pi * i / n) * sin(rad(tilt)) + b * sin(2 * pi * i / n) * cos(rad(tilt))) for i in range(n)]


def grin(x, z, w, h, n=6):
    """An open smiling mouth."""
    return [(x - w + 2 * w * i / n, z + .12 * h * (2 * i / n - 1) ** 2) for i in range(n + 1)] + [(x + w * cos(pi * i / n), z - h * sin(pi * i / n)) for i in range(1, n)]


def ghost_face(y, s=1., x=0., z=0., eye=.055, blush=False, step=.02, gap=.085):
    """Two tall eyes and a laughing mouth on a ghost of the height s."""
    for g in SIDES:
        flatly([(x + a, z + b) for a, b in egg(g * gap * s, .8 * s, eye * .68 * s, eye * 1.15 * s, 10, -g * 6)], y, DARKEST)
        flatly([(x + a, z + b) for a, b in egg(g * gap * s - .01 * s, .825 * s, eye * .22 * s, eye * .32 * s, 6)], y - step, WHITE_)
        if blush:
            flatly([(x + a, z + b) for a, b in egg(g * .2 * s, .69 * s, .034 * s, .022 * s, 8)], y, "ymz:zglossy")
    flatly([(x + a, z + b) for a, b in grin(0, .7 * s, .09 * s, .115 * s)], y, DARKEST)
    flatly([(x + a, z + b) for a, b in egg(.006 * s, .622 * s, .046 * s, .025 * s, 8)], y - step, PINKY)


def star_line(r, r2=None, n=5, x=0., z=0.):
    r2 = r2 or r * .46
    return [(x + (r if i % 2 == 0 else r2) * cos(rad(90 + 180 * i / n)), z + (r if i % 2 == 0 else r2) * sin(rad(90 + 180 * i / n))) for i in range(2 * n)]


def star(c, r, deep, m=GI, r2=None):
    """A star with a raised middle on both sides."""
    P = star_line(r, r2)
    for s in SIDES:
        q = []
        for a, b in zip(P, P[1:] + P[:1]):
            q.append(((Vector((a[0], 0, a[1])), Vector((b[0], 0, b[1])), Vector((0, s * deep, 0))), Vector((0, s, 0))))
        with at(c):
            skin(q, m, 5)


def teddy(c, s=1., turn=0, m="yfu:ypelt", md="ymz:ypelt", bow_=True, fine=1):
    """A small bear for a shelf, sitting, 1.9 high before it grows by s."""
    with at(c, (0, 0, turn), s):
        ico((0, 0, .62), (.56, .5, .62), m, fine)
        ico((0, -.34, .6), (.34, .22, .4), md, 1)
        ico((0, -.04, 1.42), (.5, .45, .46), m, fine)
        ico((0, -.42, 1.3), (.22, .18, .16), md, 1)
        ico((0, -.6, 1.36), (.07, .05, .05), DARKEST, 0)
        for g in SIDES:
            ico((g * .4, .02, 1.8), (.18, .12, .18), m, 1)
            ico((g * .2, -.42, 1.54), .055, DARKEST, 0)
            sweep([(g * .42, -.06, .96), (g * .66, -.26, .6)], [.17, .15], m, 5, angle=80)
            sweep([(g * .26, -.2, .2), (g * .46, -.72, .2)], [.22, .2], m, 6, angle=80)
            with at((g * .47, -.75, .2), (0, 0, g * 20)):
                with at((0, 0, 0), (90, 0, 0)):
                    lathe([(.2, 0), (.15, .03), (0, .04)], md, n=6, angle=80)
        if bow_:
            for g in SIDES:
                skin([((Vector((0, -.46, 1.02)), Vector((g * .3, -.44, 1.14)), Vector((g * .3, -.44, .88))), Vector((0, -1, 0)))], RDC)
            ico((0, -.47, 1.02), .07, RDC, 0)


def valance(pts, drop, n, m=(RDC, CRC), out=(0, -1, 0), low=.35, y=0., both=True, step=4):
    """Scallops that hang from a line, each in the next colour of the stripes."""
    a, b = Vector(pts[0]), Vector(pts[1])
    o = Vector(out)
    for i in range(n):
        p, q = a.lerp(b, i / n), a.lerp(b, (i + 1) / n)
        top = [p, q]
        arc = [q.lerp(p, k / step) - Z * (drop * low + drop * (1 - low) * sin(pi * k / step) ** .7) for k in range(step + 1)]
        poly = top + arc
        skin([(poly, o)], m[i % len(m)], 20)
        if both:
            skin([([v - o * .05 for v in poly], -o)], m[i % len(m)], 20)


def tent(w, d, z0, h, top=(0, 0), nx=10, ny=6, m=(RDC, CRC), sag=.14, steps=3, y0=0., y1=0., under=CRD):
    """A striped tent roof over w x d that hangs in a soft curve. top: how long and deep the ridge is, y1 how far back it lies."""
    def line(t):
        k = 1 - t
        z = z0 + h * (t ** 1.0 + sag * (t * t - t) * 2)
        return k, z
    def side(p0, p1, q0, q1, n):
        R = []
        for i in range(steps + 1):
            k, z = line(i / steps)
            a, b = p0.lerp(q0, 1 - k), p1.lerp(q1, 1 - k)
            R.append([Vector((*(a.lerp(b, j / n)).xy, z)) for j in range(n + 1)])
        grid(R, lambda i, j: m[j % len(m)], 35)
    W, D, tx, ty = w / 2, d / 2, top[0] / 2, top[1] / 2
    c = [Vector(v) for v in ((-W, -D + y0, 0), (W, -D + y0, 0), (W, D + y0, 0), (-W, D + y0, 0))]
    t = [Vector(v) for v in ((-tx, -ty + y1, 0), (tx, -ty + y1, 0), (tx, ty + y1, 0), (-tx, ty + y1, 0))]
    for i, n in enumerate((nx, ny, nx, ny)):
        side(c[i], c[(i + 1) % 4], t[i], t[(i + 1) % 4], n)
    if under:
        skin([([v + Z * (z0 - .02) for v in c], -Z)], under)
    return z0 + h


def column(x, y, z0, z1, r=.34, m=CM, collar=QB, n=10, square=.5):
    """A turned wooden column with golden collars."""
    h = z1 - z0
    if square:
        box((x, y, z0 + .3), (r * 2.9, r * 2.9, .6), m, .07, seg=1)
        box((x, y, z1 - .24), (r * 2.9, r * 2.9, .48), m, .07, seg=1)
    lathe([(r * 1.35, .55), (r * 1.35, .75), (r, .9), (r * 1.12, h * .45), (r * .86, h - 1.1), (r * 1.25, h - .8), (r * 1.25, h - .46)], [collar, m, m, m, collar, collar], (x, y, z0), n=n, angle=40)


def crate_front(x0, x1, z0, z1, y, n, ms=(RD, CM), lift=.05):
    """Broad painted stripes of boards in front of a counter."""
    strips(between(x0, x1, n), lambda x: z0, lambda x: z1, y, ms, lift, .03)


def planked(x0, x1, z0, z1, y, n, a, b, **k):
    """Boards in two colours that take strict turns."""
    xs = between(x0, x1, n)
    for m, o in ((a, 0), (b, 1)):
        for i in range(o, n, 2):
            strips(xs[i:i + 2], lambda x: z0, lambda x: z1, y, (m,), **k)

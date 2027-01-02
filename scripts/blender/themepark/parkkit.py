"""Shared pieces of the theme park: round bulbs in rows, sun emblems, scalloped canvas, striped tin roofs, girders with lattice, painted boards, polka dots
on china, red leather seats, shells with a cockpit. Studs, Z up, front -Y. The rest comes from the kits of the cruise ship, the zoo, the pool, the airport, the moon."""
import sys
from pathlib import Path
HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent / 'cruise')]
from cruisekit import *  # noqa: F403,E402
import kit  # noqa: E402
import parkpaint  # noqa: E402,F401
import tones  # noqa: E402

tones.add(kit)


def tone3(key, finish):
    """Plain, dark and light of one colour."""
    return tuple(f"{key}{s}:{finish}" for s in ("", "D", "L"))


R_, RD, RL = tone3("prd", "pcoat")            # red enamel on iron
C_, CD, CL_ = tone3("pcr", "pcoat")
T_, TD, TL = tone3("pte", "pcoat")
Y_, YD, YL = tone3("pye", "pcoat")
RB, RBD, RBL = tone3("prd", "pboard")         # red paint on boards
CB, CBD, CBL = tone3("pcr", "pboard")
YB, YBD, YBL = tone3("pye", "pboard")
TB, TBD, TBL = tone3("pte", "pboard")
WB, WBD, WBL = tone3("pwh", "pwhite")         # the white posts of the coaster
RT, RTD, RTL = tone3("prd", "ptin")           # roofs of tin
CT, CTD, CTL = tone3("pcr", "ptin")
RC_, RCD_, RCL_ = tone3("prd", "qcanvas")     # striped canvas
CC_, CCD_, CCL_ = tone3("pcr", "qcanvas")
TIMB, TIMD, TIML = tone3("pwd", "ptimber")
TIM = (TIMB, "pwdB:ptimber", "pwdC:ptimber")
DECK = ("pgw:ptimber", "pgwB:ptimber", "pgwC:ptimber")
DECKD = "pgwD:ptimber"
ST_, STD_, STL_ = tone3("psl", "psteel")
IO, IOD, IOL = tone3("pir", "piron")          # dark iron
IOT = "pir:pthin"                             # thin bars of it
RU, RUD, RUL = tone3("prb", "prubber")
BRK = "pbk:pbrick"
CO, COD, COL = tone3("pcc", "pconc")
GC, GCD, GCL = tone3("pcr", "pglaze")         # china
GR_, GRD, GRL = tone3("prd", "pglaze")
HID, HIDD, HIDL = tone3("prd", "phide")       # red leather
DK = "pdk:piron"
GOLD, GOLDD, GOLDL = QB, QBD, QBL             # brass
GIF, GIFD, GIFL = GI, GID, GIL                # thin brass
LAMPM, CORE, SHELL = "g_warm", "g_core", "g_shell"          # a bulb is pale in the middle and orange around it. SHELL is milky glass around a core
FRONT = Vector((0, -1, 0))


class on:
    """Inside the block Z runs from a to b and the front (-Y) looks as far as it can towards look."""
    def __init__(self, a, b, look=(0, -1, 0)):
        a, b = Vector(a), Vector(b)
        z = (b - a).normalized()
        y = -(Vector(look) - z * Vector(look).dot(z)).normalized()
        x = y.cross(z)
        self.m = Matrix.Translation(a) @ Matrix((x, y, z)).transposed().to_4x4()
        self.long = (b - a).length

    def __enter__(self):
        kit.STACK.append(kit.STACK[-1] @ self.m)
        return self.long

    def __exit__(self, *_):
        kit.STACK.pop()


def lampq(p, r=.34, look=(0, -1, 0), n=6, cup=None):
    """A round bulb that sits on a face which looks towards look: 18 triangles, 36 with its brass cup."""
    e = [math.degrees(v) for v in Vector(look).to_track_quat("Z", "Y").to_euler()]
    if cup:
        lathe([(r * 1.5, -.02), (r * 1.4, r * .28), (r * .9, r * .28)], cup, p, e, n=n, angle=50)
    lathe([(r * .82, 0), (r, r * .5), (r * .66, r * 1.12), (0, r * 1.5)] if n > 6 else [(r, 0), (r * .68, r * .95), (0, r * 1.4)], [LAMPM, LAMPM, CORE][-3 if n > 6 else -2:], p, e, n=n, angle=85)


def lamps(a, b, n, r=.34, look=(0, -1, 0), cup=None, ends=True):
    """n bulbs in a row from a to b."""
    a, b = Vector(a), Vector(b)
    for i in range(n):
        lampq(tuple(a.lerp(b, i / max(1, n - 1) if ends else (i + .5) / n)), r, look, cup=cup)


def lampsat(pts, r=.34, look=(0, -1, 0), cup=None):
    for p in pts:
        lampq(tuple(p), r, look(p) if callable(look) else look, cup=cup)


def sun(r, m=R_, gold=GOLD, rim=GOLD, n=20, rays=12, deep=.3, y=0.):
    """A round shield with a golden sun that looks to the front, its back at y."""
    with at((0, y, 0), (90, 0, 0)):
        lathe([(r, 0), (r, deep), (r * .96, deep * 1.35), (r * .86, deep * 1.35), (r * .83, deep)], rim, n=n, angle=35)
        lathe([(r * .84, deep), (0, deep)], m, n=n)
        q = []
        for i in range(rays):
            a = 2 * pi * i / rays
            far = r * (.74 if i % 2 == 0 else .6)
            w = pi / rays * .78
            P = lambda d, b, z: Vector((cos(b) * d, sin(b) * d, z))
            lo, hi = deep + .01, deep + r * .07
            l, t, k, mid = P(r * .36, a - w, lo), P(far, a, lo), P(r * .36, a + w, lo), P(r * .36, a, hi)
            q += [((l, t, mid), Vector((0, 0, 1))), ((t, k, mid), Vector((0, 0, 1)))]
        skin(q, gold, 10)
        lathe([(r * .36, deep), (r * .36, deep + r * .09), (r * .2, deep + r * .17), (0, deep + r * .2)], gold, n=max(10, n // 2), angle=50)


def scallops(pts, drop, ms, look=None, k=4, thick=0., flat_=.35):
    """A hanging edge of half round flaps, one between every two points, seen from both sides. look: the side it shows (or a function of the middle)."""
    for i, (a, b) in enumerate(zip(pts, pts[1:])):
        a, b = Vector(a), Vector(b)
        w = look((a + b) / 2) if callable(look) else Vector(look) if look else (b - a).cross(Z)
        w = Vector(w).normalized()
        low = [a.lerp(b, .5 - .5 * cos(pi * j / k)) - Z * (drop * flat_ + drop * (1 - flat_) * sin(pi * j / k)) for j in range(k + 1)]
        m = ms[i % len(ms)]
        f = [a, b, *low[::-1]]
        skin([(f, w)], m, 20)
        skin([([p - w * .05 for p in f], -w)], m, 20)


def striped(rows, ms, angle=35, both=None, thick=.18, edge=None):
    """A roof over rows of points (from the eaves up), every column in the next colour. both: what its underside is made of."""
    grid(rows, lambda i, j: ms[j % len(ms)], angle)
    if both:
        grid([[(p[0], p[1], p[2] - thick) for p in r] for r in rows], both, angle, inside=True)


def lattice(w, L, n, t=.12, m=IOT, y=0., z0=0., cross=False, d=None):
    """Zigzag bars that fill a field from -w/2 to w/2 and from z0 up to z0 + L, in the plane y."""
    for i in range(n):
        a, b = z0 + L * i / n, z0 + L * (i + 1) / n
        s = 1 if i % 2 else -1
        for g in ((s, -s) if cross else (s,)):
            sweep([(-g * w / 2, y, a), (g * w / 2, y, b)], t, m, 4, caps=False, angle=30)


def girder(w, d, L, m=T_, md=TD, ml=TL, plate_=.22, cells=8, lamps_=0, r=.3, rivet=True, back=True, w1=None):
    """A box girder that stands on z 0: a wide plate with turned edges in front and behind, zigzag bars between them. w1: its width at the top."""
    w1 = w1 or w
    q = (w1 / w, 1)
    def wide(z):
        return w + (w1 - w) * z / L
    for s in ((-1, 1) if back else (-1,)):
        yy = s * (d / 2 - plate_ / 2)
        pts = [(-w / 2, 0), (w / 2, 0), (w1 / 2, L), (-w1 / 2, L)]
        xz(pts, yy + plate_ / 2, plate_, m, .05)
        for g in SIDES:                                     # the edges stand out like angle irons
            a, b = Vector((g * (w / 2 - .14), s * d / 2, 0)), Vector((g * (w1 / 2 - .14), s * d / 2, L))
            sweep([a, b], 1, ml, section=[(-.17, -.15), (.17, -.15), (.17, .15), (-.17, .15)], angle=20)
            if rivet:
                k = max(3, int(L / 1.9))
                with at((0, 0, 0), (0, 0, 0 if s < 0 else 180)):
                    for i in range(k):
                        z = L * (i + .5) / k
                        stud(g * (wide(z) / 2 - .14), -d / 2 - .15, z, .11, md, 4)
        if lamps_:
            e = (0, s, 0)
            for i in range(lamps_):
                lampq((0, s * d / 2, L * (i + .6) / lamps_), r, e)
    if back:
        for g in SIDES:
            for i in range(cells):
                a, b = L * i / cells, L * (i + 1) / cells
                s = 1 if i % 2 else -1
                sweep([(g * (wide(a) / 2 - .2), -s * (d / 2 - .1), a), (g * (wide(b) / 2 - .2), s * (d / 2 - .1), b)], .13, md, 4, caps=False, angle=30)


def footing(w, d, h, m=CO, steps=2, bolt=True, r=.2):
    """A block of concrete that got a little smaller over the years."""
    for i in range(steps):
        k = 1 - .16 * i
        block((0, 0, h * (i + .5) / steps), (w * k, d * k, h / steps), m if i % 2 == 0 else COL, .14, .05)
    if bolt:
        for a in SIDES:
            for b in SIDES:
                lathe([(r * 1.5, 0), (r * 1.5, .08), (r, .08), (r, .3), (0, .34)], STD_, (a * w * .33, b * d * .33, h), n=6, angle=35)


def plate4(w, d, h, m=STD_, r=.14, c=(0, 0, 0), bolt=STL_):
    """A foot plate with four bolts."""
    box((c[0], c[1], c[2] + h / 2), (w, d, h), m, .05, seg=1)
    for a in SIDES:
        for b in SIDES:
            lathe([(r, 0), (r, r), (0, r * 1.25)], bolt, (c[0] + a * w * .36, c[1] + b * d * .36, c[2] + h), n=5, angle=35)


def wallboards(x0, x1, z0, z1, n, ms, y=0., lift=.06, back=None, gap=.05):
    """Upright boards side by side in a wall that looks to the front."""
    w = (x1 - x0) / n
    rows = {}
    for i in range(n):
        l = lift * rnd.uniform(.6, 1.6)
        a, b = x0 + i * w + gap / 2, x0 + (i + 1) * w - gap / 2
        e = min(.05, w * .1)
        P = lambda x, d, z: Vector((x, y - d, z))
        rows.setdefault(ms[i % len(ms)], []).extend([((P(a + e, l, z0), P(b - e, l, z0), P(b - e, l, z1), P(a + e, l, z1)), FRONT),
                                                     ((P(a, 0, z0), P(a + e, l, z0), P(a + e, l, z1), P(a, 0, z1)), FRONT - Vector((1, 0, 0))),
                                                     ((P(b, 0, z0), P(b - e, l, z0), P(b - e, l, z1), P(b, 0, z1)), FRONT + Vector((1, 0, 0)))])
    for m, quads in rows.items():
        skin(quads, m, 10)
    plane([(x0, y, z0), (x1, y, z0), (x1, y, z1), (x0, y, z1)], back or DECKD, FRONT)


def profile_at(profile, z):
    """The radius of a turned body at a height, and how it leans there."""
    for (r0, z0), (r1, z1) in zip(profile, profile[1:]):
        if min(z0, z1) <= z <= max(z0, z1) and abs(z1 - z0) > 1e-6:
            return r0 + (r1 - r0) * (z - z0) / (z1 - z0)
    return profile[-1][0] if z > profile[-1][1] else profile[0][0]


def polka(profile, n, a, z, r, m=GR_, lift=.035, k=10):
    """A painted dot on a lathe with n sides: it follows every facet, so nothing of it sinks in. a in degrees from +X."""
    def P(u, v, up):
        zz = z + v
        R = profile_at(profile, zz)
        b = rad(a) + u / max(R, .2)
        t = (b % (2 * pi / n)) - pi / n
        R = R * cos(pi / n) / cos(t) + up
        return Vector((R * cos(b), R * sin(b), zz))
    mid = P(0, 0, lift * 1.6)
    way = Vector((cos(rad(a)), sin(rad(a)), 0))
    rings = [[P(q * r * cos(2 * pi * i / k), q * r * sin(2 * pi * i / k), lift * u) for i in range(k)] for q, u in ((.55, 1.5), (1, 1))]
    q = [((mid, rings[0][i], rings[0][(i + 1) % k]), way) for i in range(k)]
    q += [((rings[0][i], rings[1][i], rings[1][(i + 1) % k], rings[0][(i + 1) % k]), way) for i in range(k)]
    skin(q, m, 60)


def pleats(w, h, n, m=HID, md=HIDD, d=.34, b=.12):
    """A cushion of upright rolls that looks to the front, its back at y 0 and its foot at z 0."""
    t = w / n
    box((0, .06, h / 2), (w + .12, .16, h + .1), md, .04, seg=1)
    for i in range(n):
        box((-w / 2 + t * (i + .5), -d / 2, h / 2), (t - .03, d, h * (1 - .04 * abs(2 * (i + .5) / n - 1))), m, min(b, t * .3), seg=1)


def armchair(w, deep=1.7, high=2.2, n=4, m=HID, md=HIDD, lean=-12, back=.5, seat_=.42):
    """A seat of red leather that looks to the front, the top of its cushion at z 0, the back at y 0."""
    rbox((0, -deep / 2, -seat_), (w, deep, seat_), m, .3, .14, seg=3, bseg=1)
    with at((0, -.1, -.1), (lean, 0, 0)):
        rbox((0, back / 2, 0), (w, back, high), md, .22, .16, seg=2, bseg=1)
        with at((0, 0, .28)):
            pleats(w - .36, high - .5, n, m, md, .24)


def shell(Y, half, high, low, K=8, m=R_, cut_=None, rim=HIDD, rim_r=.14, inner=DK, floor=.8, round_=2.6, angle=40, rim_k=6, tone=None, drop=.0):
    """A body like that of a small car. Y: stations from the front (small) to the back. half, high, low give half its width, the height of its back and of
    its lower edge at a station. cut_ (i0, i1, j0, j1) leaves cells open for somebody to sit in, with a rolled edge and a lining down to floor."""
    rows = []
    for y in Y:
        w, h, l = half(y), high(y), low(y)
        r = []
        for j in range(K + 1):
            a = pi * j / K
            c, s = cos(a), sin(a)
            r.append(Vector((w * math.copysign(abs(c) ** (2 / round_), c), y, l + (h - l) * abs(s) ** (2 / round_))))
        rows.append(r)
    i0, i1, j0, j1 = cut_ or (0, 0, 0, 0)
    inside_ = lambda i, j: cut_ and i0 <= i < i1 and j0 <= j < j1
    F_ = {}
    for i in range(len(Y) - 1):
        for j in range(K):
            if inside_(i, j):
                continue
            a = (rows[i][j], rows[i][j + 1], rows[i + 1][j + 1], rows[i + 1][j])
            c = sum(a, Vector()) / 4
            mid = Vector((0, c.y, (low(c.y) + high(c.y)) * .4))
            F_.setdefault(tone(i, j) if tone else m, []).append((a, (a[1] - a[3]).cross(a[2] - a[0]) * (1 if (a[1] - a[3]).cross(a[2] - a[0]).dot(c - mid) > 0 else -1)))
    for t, q in F_.items():
        skin(q, t, angle)
    for i, s in ((0, -1), (-1, 1)):                         # both ends
        skin([(rows[i], Vector((0, s, 0)))], tone(0 if i == 0 else len(Y) - 2, 0) if tone else m, angle)
    if cut_:
        loop = [rows[i][j0] for i in range(i0, i1 + 1)] + [rows[i1][j] for j in range(j0 + 1, j1 + 1)] + [rows[i][j1] for i in range(i1 - 1, i0 - 1, -1)] + [rows[i0][j] for j in range(j1 - 1, j0, -1)]
        mid = sum(loop, Vector()) / len(loop)
        deep = [Vector((mid.x + (p.x - mid.x) * .9, mid.y + (p.y - mid.y) * .94, floor)) for p in loop]
        n = len(loop)
        skin([((loop[i], loop[(i + 1) % n], deep[(i + 1) % n], deep[i]), mid - (loop[i] + loop[(i + 1) % n]) / 2) for i in range(n)], inner, 45)
        skin([(deep, Z)], inner, 20)
        sweep([p + Z * drop for p in loop], rim_r, rim, rim_k, closed=True, angle=70)
    return rows


def steering(p, r=.62, lean=35, m=RU, post=STD_, spoke=ST_, L=1.1):
    """A wheel on its column: p is the middle of the wheel, which looks back (+Y) and up by lean."""
    with at(p, (90 - lean - 90 + 0, 0, 0)):
        pass
    with at(p, (lean - 90, 0, 0)):                          # Z of the wheel looks back and up
        torus((0, 0, 0), r, r * .15, m, n=14, k=6)
        lathe([(r * .3, -.06), (r * .3, .1), (0, .14)], GOLD, n=8, angle=40)
        for i in range(3):
            a = rad(90 + 120 * i)
            sweep([(0, 0, 0), (cos(a) * r, sin(a) * r, 0)], r * .1, spoke, 4, caps=False)
        sweep([(0, 0, 0), (0, 0, -L)], r * .14, post, 6, caps=False)


def headlamp(r=.45, deep=.3, rim=GOLD, n=12):
    """A round lamp at the origin that looks to the front."""
    with at((0, 0, 0), (90, 0, 0)):
        lathe([(r * .7, -deep * 1.4), (r * 1.18, -.05), (r * 1.22, deep * .45), (r * 1.08, deep * .75), (r * .95, deep * .55)], rim, n=n, angle=40)
        lathe([(r * .97, deep * .5), (r * .8, deep * .9), (r * .4, deep * 1.25), (0, deep * 1.35)], [LAMPM, CORE, CORE], n=n, angle=80)


def star5(r, m=GOLD, thick=.14, inner=.42, rot=0):
    """A raised star that looks to the front, its back at y 0."""
    P = [(r * (1 if i % 2 == 0 else inner) * sin(rad(36 * i + rot)), r * (1 if i % 2 == 0 else inner) * cos(rad(36 * i + rot))) for i in range(10)]
    top = Vector((0, -thick * 1.9, 0))
    q = []
    for i in range(10):
        a, b = P[i], P[(i + 1) % 10]
        A, B = Vector((a[0], -thick * .6, a[1])), Vector((b[0], -thick * .6, b[1]))
        q += [((A, B, top), FRONT), ((Vector((a[0], 0, a[1])), Vector((b[0], 0, b[1])), B, A), Vector((a[0] + b[0], 0, a[1] + b[1])))]
    skin(q, m, 10)


def hazard(x0, x1, z0, z1, y, n, ms=(YB, "pdk:pboard"), slant=.5):
    """Slanted stripes on a board that looks to the front. Made of strips, so that the baked surface stays sharp."""
    w = (x1 - x0) / n
    h = z1 - z0
    d = h * slant
    k = int(math.ceil(d / w)) + 1
    for i in range(-k, n):
        a = [(x0 + i * w, z0), (x0 + (i + 1) * w, z0), (x0 + (i + 1) * w + d, z1), (x0 + i * w + d, z1)]
        for lim, s in ((x0, 1), (x1, -1)):                   # cut it at both sides
            out = []
            for p, q in zip(a, a[1:] + a[:1]):
                u, v = s * (p[0] - lim), s * (q[0] - lim)
                if u >= 0:
                    out.append(p)
                if (u >= 0) != (v >= 0):
                    t = u / (u - v)
                    out.append((p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t))
            a = out
            if not a:
                break
        if len(a) > 2:
            plane([(x, y, z) for x, z in a], ms[i % len(ms)], FRONT)


def lampglobe(p, r, foot=GOLD, neck=.5):
    """A big round lamp on a brass foot."""
    x, y, z = p
    lathe([(r * .95, 0), (r * .95, neck * .25), (r * .5, neck * .45), (r * .42, neck * .8), (r * .62, neck)], foot, p, n=12, angle=40)
    lathe([(r * .5, neck), (r * .88, neck + r * .42), (r, neck + r * .95), (r * .84, neck + r * 1.45), (r * .45, neck + r * 1.82), (0, neck + r * 1.93)], SHELL, p, n=14, angle=85)
    lathe([(r * .2, neck), (r * .5, neck + r * .62), (r * .58, neck + r * .98), (r * .44, neck + r * 1.3), (0, neck + r * 1.5)], CORE, p, n=8, angle=85)


def fern(p, L=1.6, n=6, a0=0, arc=360):
    """A fern in a crack."""
    rosette(p, n, L, L * .2, (GA, GAL, GAD), (35, 65), (50, 90), 2, a0=a0, arc=arc)

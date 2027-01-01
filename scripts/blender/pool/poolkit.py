"""Shared pieces of the swimming pool: walls of single tiles, pipes, rails, planks, towels. Studs, Z up, front -Y.
The rest comes from the kits of the jungle, the airport and the moon."""
import sys
from pathlib import Path
HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent / 'jungle')]
from junglekit import *  # noqa: F403,E402
import poolpaint  # noqa: E402,F401
import kit  # noqa: E402
import sculpt as S  # noqa: E402,F401
import tones  # noqa: E402

tones.add(kit)
T = {"C": ("ptC:ptile", "ptC:ptile", "ptC2:ptile", "ptC3:ptile", "ptC3:ptile", "ptC4:ptile"), "M": ("ptM:ptile", "ptM:ptile", "ptM2:ptile", "ptM3:ptile"), "R": ("ptR:ptile", "ptR:ptile", "ptR2:ptile", "ptR3:ptile")}
GR, GRD = "pgrout:pgrouty", "pgroutD:pgrouty"
CON, COND, CONL, CONI = "pcon:pconc", "pconD:pconc", "pconL:pconc", "pconI:pconc"
BR, BRD, BRL, COP, COPD = "pbr:pbrassy", "pbrD:pbrassy", "pbrL:pbrassy", "pcop:pbrassy", "pcopD:pbrassy"
MI, MID, MIL = "pmint:pcoat", "pmintD:pcoat", "pmintL:pcoat"
CO, COD, COL = "pcor:pcoat", "pcorD:pcoat", "pcorL:pcoat"
SL = "pslide:pgel"
GS, GSD = "psteel:pcoat", "psteelD:pcoat"
CH, CHD, RU, IR, IRD = "pchr:pchrome", "pchrD:pchrome", "prust:prusty", "piron:prusty", "pironD:prusty"
WH, WHD = "pwh:pwhite", "pwhD:pwhite"
PW, PWB, PWC, PWD, PWI = "pwd:pboard", "pwdB:pboard", "pwdC:pboard", "pwdD:pboard", "pwdI:pboard"
RED, REDD = "pbell:pcoat", "pbellD:pcoat"
PLANKS = (PW, PWB, PWC, PW)
RB, RBL, RBD = "prub:prubber", "prubL:prubber", "prubD:prubber"
DK = "pdark:prubber"
CLW, CLR, CLM = "pcl:pcanvas", "pclR:pcanvas", "pclM:pcanvas"
TW, TR, TM = "pcl:pterry", "pclR:pterry", "pclM:pterry"


def bands(low="MMR", high="C"):
    """Rows of tiles from the floor up: two of mint and one of coral, as everywhere in this bath."""
    return lambda j: low[j] if j < len(low) else high


def tiles(o, u, v, nu, nv, tw, th, tone, gap=.075, lift=.045, miss=0., skip=None):
    """A wall of single tiles from the corner o, u and v its directions, u x v the side that shows. tone(row) is C, M or R. skip(column, row) leaves one out."""
    o, u, v = Vector(o), Vector(u).normalized(), Vector(v).normalized()
    out = u.cross(v)
    rows = {}
    for j in range(nv):
        for i in range(nu):
            if (skip and skip(i, j)) or (miss and rnd.random() < miss):
                continue
            a, b, c, d = (i * tw + gap / 2, (i + 1) * tw - gap / 2, j * th + gap / 2, (j + 1) * th - gap / 2)
            l = lift * rnd.uniform(.8, 1.3)
            q = [o + u * x + v * y + out * l for x, y in ((a, c), (b, c), (b, d), (a, d))]
            key = tone(j) if tone.__code__.co_argcount == 1 else tone(i, j)
            rows.setdefault(rnd.choice(T[key]), []).append((q, out))
    for m, quads in rows.items():
        skin(quads, m, 5)


def fit(long, t):
    n = max(1, round(long / t))
    return n, long / n


def tilebox(x0, x1, y0, y1, z0, z1, t=.72, tone=None, sides="FBLR", top=None, body=GR, miss=.012, skip=None, edge=.0, base=True):
    """A block clad in tiles. sides: front, back, left, right. top: colour of the tiles on it."""
    tone = tone or bands()
    if base:
        box(((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), (x1 - x0, y1 - y0, z1 - z0), body, edge, seg=1)
    nx, tx = fit(x1 - x0, t)
    ny, ty = fit(y1 - y0, t)
    nz, tz = fit(z1 - z0, t)
    Z_ = (0, 0, 1)
    for s, o, u, n, w in (("F", (x0, y0, z0), (1, 0, 0), nx, tx), ("B", (x1, y1, z0), (-1, 0, 0), nx, tx), ("L", (x0, y1, z0), (0, -1, 0), ny, ty), ("R", (x1, y0, z0), (0, 1, 0), ny, ty)):
        if s in sides:
            tiles(o, u, Z_, n, nz, w, tz, tone, miss=miss, skip=(lambda i, j, s=s: skip(s, i, j)) if skip else None)
    if top:
        tiles((x0, y0, z1), (1, 0, 0), (0, 1, 0), nx, ny, tx, ty, lambda j: top, miss=miss)


def tileround(r, z0, nz, th, n, tone, c=(0, 0), miss=.01, skip=None):
    """Tiles around a pillar with n flat sides whose corners are r away from the axis."""
    w = 2 * r * sin(pi / n)
    for i in range(n):
        a, b = 2 * pi * i / n, 2 * pi * (i + 1) / n
        p, q = Vector((c[0] + r * cos(a), c[1] + r * sin(a), z0)), Vector((c[0] + r * cos(b), c[1] + r * sin(b), z0))
        tiles(p, q - p, (0, 0, 1), 1, nz, w, th, tone, miss=miss, skip=(lambda _, j, i=i: skip(i, j)) if skip else None)


def pipe(pts, r=.14, m=BR, bend=.5, k=6, n=3, caps=False):
    sweep(soft(pts, bend, n) if len(pts) > 2 else pts, r, m, k, caps=caps, angle=70)


def flange(p, r, h=.16, m=BR, rot=(0, 0, 0), n=10, bolts=0, bm_=BRD):
    """A round foot of a pipe, its underside at p."""
    with at(p, rot):
        lathe([(r, 0), (r, h * .7), (r * .86, h), (0, h)], m, n=n, angle=35)
        for i in range(bolts):
            a = 2 * pi * (i + .5) / bolts
            bulb((cos(a) * r * .74, sin(a) * r * .74, h), r * .13, bm_)


def rail(pts, h=3.4, m=BR, r=.13, step=3.4, mid=(.5,), ends=(True, True), k=6, feet=True):
    """A railing of pipes along points of a floor, its corners round."""
    P = [Vector(p) for p in pts]
    up = Vector((0, 0, h))
    top = [p + up for p in P]
    if ends[0]:
        top = [P[0]] + top
    if ends[1]:
        top = top + [P[-1]]
    sweep(soft(top, .45, 2), r, m, k, caps=False, angle=70)
    for z in mid:
        for a, b in zip(P, P[1:]):
            sweep([a + up * z, b + up * z], r * .8, m, 5, caps=False, angle=70)
    for i, (a, b) in enumerate(zip(P, P[1:])):
        n = max(1, round((b - a).length / step))
        for j in range(n + 1):
            first, last = i == 0 and j == 0, i == len(P) - 2 and j == n
            if (j == 0 and i > 0) or (first and ends[0]) or (last and ends[1]):
                pass
            else:
                p = a.lerp(b, j / n)
                sweep([p, p + up], r * .9, m, 5, caps=False, angle=70)
            if feet and not (j == 0 and i > 0):
                p = a.lerp(b, j / n)
                lathe([(r * 2.1, -.02), (r * 2.1, .09), (r, .13)], BRD if m == BR else m, tuple(p), n=6, angle=40)


def planks(o, u, v, wide, high, n, ms=PLANKS, lift=.06, gap=.05, back=True):
    """A wall of boards beside each other along u, upright along v, seen from u x v. Every board stands out by its own amount."""
    o, u, v = Vector(o), Vector(u).normalized(), Vector(v).normalized()
    out = u.cross(v)
    w = wide / n
    rows = {}
    for i in range(n):
        l = lift * rnd.uniform(.6, 1.6)
        a, b = i * w + gap / 2, (i + 1) * w - gap / 2
        p = [o + u * a, o + u * b, o + u * b + v * high, o + u * a + v * high]
        e = min(.05, w * .1)
        q = [o + u * (a + e) + out * l, o + u * (b - e) + out * l, o + u * (b - e) + v * high + out * l, o + u * (a + e) + v * high + out * l]
        r = rows.setdefault(ms[i % len(ms)] if i % 3 else rnd.choice(ms), [])
        r += [(q, out), ((p[0], q[0], q[3], p[3]), out - u), ((q[1], p[1], p[2], q[2]), out + u)]
    for m, quads in rows.items():
        skin(quads, m, 10)
    if back:
        c = [o, o + u * wide, o + u * wide + v * high, o + v * high]
        skin([(c, out)], PWD, 10)


def towel(x, z, w, long, short, m, y=0., n=7, r=.17, thick=.09, white=TW, seg=5):
    """A striped towel over a bar that runs along x at the height z: long in front, short behind."""
    path = [(y - r, z - long)] + [(y - r - .03 * sin(i * 1.9), z - long * (1 - i / seg)) for i in range(1, seg)] + [(y - r, z), (y, z + r * 1.15), (y + r, z)] + [(y + r, z - short * i / 2) for i in (1, 2)]
    full = [(p, q) for p, q in path]
    inner = []
    for i, p in enumerate(full):
        a, b = Vector(full[max(0, i - 1)]), Vector(full[min(len(full) - 1, i + 1)])
        d = (b - a).normalized()
        inner.append((p[0] + d.y * thick, p[1] - d.x * thick))
    for k in range(n):
        a, b = x - w / 2 + w * k / n, x - w / 2 + w * (k + 1) / n
        mat = m if k % 2 else white
        q = []
        for (p0, p1), (i0, i1) in zip(zip(full, full[1:]), zip(inner, inner[1:])):
            o = Vector((0, p0[0] - i0[0], p0[1] - i0[1]))
            wave = lambda xx, zz: .05 * sin(xx * 3.1 + zz * 1.4) * min(1, max(0, (z - zz)) / 1.2)
            P = lambda xx, c: Vector((xx, c[0] + wave(xx, c[1]), c[1]))
            q.append(((P(a, p0), P(b, p0), P(b, p1), P(a, p1)), o))
            q.append(((P(a, i0), P(b, i0), P(b, i1), P(a, i1)), -o))
            for e, s, on in ((a, -1, k == 0), (b, 1, k == n - 1)):
                if on:
                    q.append(((P(e, p0), P(e, p1), P(e, i1), P(e, i0)), Vector((s, 0, 0))))
        for c, d in ((full[0], inner[0]), (full[-1], inner[-1])):
            q.append(((Vector((a, *c)), Vector((b, *c)), Vector((b, *d)), Vector((a, *d))), Vector((0, 0, -1))))
        skin(q, mat, 60)


def porthole2(r, n=14, glass="ppane:pglossy", m=BR, bolts=8):
    """A round window with a brass ring at the origin that looks to the front."""
    with at((0, 0, 0), (90, 0, 0)):
        lathe([(r * 1.26, 0), (r * 1.26, .14), (r * 1.18, .2), (r, .2), (r * .94, .07)], m, n=n, angle=35)
        lathe([(r * .96, .07), (0, .07)], glass, n=n)
    for i in range(bolts):
        a = 2 * pi * (i + .5) / bolts
        stud(cos(a) * r * 1.12, -.19, sin(a) * r * 1.12, .07 * max(1, r), BRD)


def stripes(rows, ms, angle=40):
    """A skin over rows of points, each strip between two columns in its own colour."""
    grid(rows, lambda i, j: ms[j % len(ms)], angle)

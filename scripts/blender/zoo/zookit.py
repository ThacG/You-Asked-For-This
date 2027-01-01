"""Shared pieces of the zoo: wrought iron, old stone piers, thatch, logs, grass, creepers on walls. Studs, Z up, front -Y.
The rest comes from the kits of the pool, the jungle, the airport and the moon."""
import sys
from pathlib import Path
HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent / 'pool'), str(HERE.parent / 'jungle')]
from junglekit import *  # noqa: F403,E402
import zoopaint  # noqa: E402,F401
import kit  # noqa: E402
import sculpt as S  # noqa: E402,F401
import tones  # noqa: E402

tones.add(kit)
IR, IRD, IRL = "zgr:ziron", "zgrD:ziron", "zgrL:ziron"                   # thin bars
GP, GPD, GPL = "zgr:zpaint", "zgrD:zpaint", "zgrL:zpaint"                # larger faces
ZS, ZSB, ZSC, ZSD, ZSL = "zst:zstone", "zstB:zstone", "zstC:zstone", "zstD:zstone", "zstL:zstone"
ZCUT = (ZS, ZSB, ZSC, ZS)
ZM, ZML, ZMD = "zmoss:jmossy", "zmossL:jmossy", "zmossD:jmossy"
LG, LGB, LGC, LGD, LGL = "zwd:zlog", "zwdB:zlog", "zwdC:zlog", "zwdD:zlog", "zwdL:zlog"
TH, THB, THD, THL = "zth:zthatch", "zthB:zthatch", "zthD:zthatch", "zthL:zthatch"
GA, GAL, GAD = "zlf:jwaxy", "zlfL:jwaxy", "zlfD:jwaxy"
ROPE = "zrope:jcord"
INK_, WHITE_ = "zink:zglossy", "zwhite:zglossy"
SIDES = (-1, 1)


def one(f, p):
    return float(f(np.array([p], np.float32))[0])


def tuft(p, n=6, L=1.1, W=.16, ms=(GA, GAL, GAD), spread=(48, 78), bend=45):
    """A tuft of grass: 4 triangles a blade, seen from both sides."""
    q = rnd.uniform(0, 360)
    for i in range(n):
        a = q + i * 137.5
        l = L * rnd.uniform(.7, 1.15)
        k = rad(rnd.uniform(*spread))
        way, side = dirv(a), dirv(a + 90)
        b = Vector(p) + way * .06
        m = b + (way * cos(k) + Z * sin(k)) * l * .6
        k2 = k - rad(bend)
        t = m + (way * cos(k2) + Z * sin(k2)) * l * .5
        up = Z * cos(k) - way * sin(k)
        f = [((b - side * W * .5, b + side * W * .5, m + side * W * .5, m - side * W * .5), up), ((m - side * W * .5, m + side * W * .5, t), up)]
        skin(f + [([v - up * .02 for v in g], -up) for g, _ in f], ms[i % len(ms)], 60)


def scroll(c, r, m=IR, t=.16, way=1, turns=1.5, start=0, k=4, flip=1, y=0., n=11):
    """A wrought spiral that stands upright, its outside at the angle start. flip mirrors it."""
    pts = []
    for i in range(n + 1):
        u = i / n
        a = rad(start + way * 360 * turns * u)
        q = r * (1 - .8 * u ** .8)
        pts.append((c[0] + flip * q * cos(a), c[1] + y, c[2] + q * sin(a)))
    sweep(pts, [t * (1 - .25 * i / n) for i in range(n + 1)], m, k, angle=70)
    return pts[0]


def rod(a, b, r, m=IR, k=6, caps=False):
    sweep([a, b], r, m, k, caps=caps, angle=70)


def knob(p, r, m=IR, n=8, neck=True):
    """A ball on a small neck, p its foot."""
    lathe(([(r * .6, 0), (r * .72, r * .18), (r * .42, r * .42)] if neck else []) + [(r * .5, r * .5), (r, r * 1.15), (r * .92, r * 1.7), (0, r * 2.15)], m, p, n=n, angle=75)


def spear(p, r, h, m=IR, n=6):
    """A finial of cast iron: ring, leaf, tip."""
    lathe([(r * .7, 0), (r, h * .07), (r * .45, h * .16), (r * .45, h * .28), (r * 1.05, h * .42), (r * .5, h * .7), (0, h)], m, p, n=n, angle=60)


def pier(x, y, z0, w, d, h, rows, ms=ZCUT, cap=True, b=.1, jit=.03, core=True):
    """A pillar of old stones, w and d from outside, with a cap that stands out."""
    dz = h / rows
    for r in range(rows):
        k = rnd.uniform(.95, 1.0)
        block((x, y, z0 + dz * (r + .5)), (w * k, d * k, dz - .05), rnd.choice(ms), b, jit, hide=('bottom',) if r else ('bottom',))
    if core:
        box((x, y, z0 + h / 2), (w * .9, d * .9, h), ZSD, 0, seg=1)


def log(a, b, r, m=LG, end=LGL, n=8, r2=None, k=2):
    """A round trunk between two points, its sawn ends lighter and a little uneven."""
    a, b = Vector(a), Vector(b)
    L = (b - a).length
    way = (b - a).normalized()
    x = way.orthogonal().normalized()
    y = way.cross(x)
    r2 = r if r2 is None else r2
    q = rnd.uniform(0, 6)
    rows = []
    for t, s in [(0, .86), (min(.12, r * .25 / L), 1)] + [(i / (k + 1), rnd.uniform(.94, 1.07)) for i in range(1, k + 1)] + [(1 - min(.12, r * .25 / L), 1), (1, .86)]:
        rr = (r + (r2 - r) * t) * s
        rows.append([a.lerp(b, t) + (x * cos(2 * pi * j / n + .0) + y * sin(2 * pi * j / n)) * rr * (1 + .06 * sin(j * 2.4 + q + t * 2)) for j in range(n)])
    grid(rows, lambda i, j: end if i in (0, len(rows) - 2) else m, 55, True)
    skin([([v for v in rows[0]], -way), ([v for v in rows[-1]], way)], end, 30)


def wrap(c, r, way=(0, 0, 1), n=3, t=.12, m=ROPE, seg=8):
    """Rope around a log at c whose axis is way."""
    q = Vector(way).normalized().to_track_quat("Z", "Y").to_euler()
    with at(c, [math.degrees(v) for v in q]):
        for i in range(n):
            torus((0, 0, (i - (n - 1) / 2) * t * 1.8), r + t * .5, t, m, n=seg, k=3)


def sag(a, b, drop, r=.13, m=ROPE, k=4, n=6):
    a, b = Vector(a), Vector(b)
    sweep([a.lerp(b, i / n) - Z * drop * sin(pi * i / n) for i in range(n + 1)], r, m, k, caps=False, angle=70)


def thatch(c, R, h, top=.5, layers=4, n=22, hang=.9, square=0., under=True, ms=(TH, THB, THL), jag=.3):
    """A roof of straw in layers that hang over each other with a ragged edge. c: the middle of the eaves. square 0 is round."""
    c = Vector(c)
    def ring(r, z, jag=0., off=0):
        out = []
        for i in range(n):
            a = 2 * pi * (i + off) / n
            s = 1 + square * (1 / max(abs(cos(a)), abs(sin(a))) - 1)
            k = rnd.uniform(-jag, jag)
            out.append(c + Vector((cos(a) * r * s, sin(a) * r * s, z + k - (jag * .9 if i % 2 else 0))))
        return out
    prof = lambda t: (R + (top - R) * t, h * (t ** .88))
    for l in range(layers):
        t0, t1 = l / layers, min(1, (l + 1.35) / layers)
        r0, z0 = prof(t0)
        r1, z1 = prof(t1)
        rm, zm = prof((t0 + t1) / 2)
        low = ring(r0 * 1.02 + .1, z0 - hang * (.75 if l else 1), jag, l % 2 * .5)
        inner = [c + (v - c) * .93 + Z * (v.z - c.z) * .07 + Z * .12 for v in low]
        rows = [inner, low, ring(rm * 1.0 + .2, zm + .22, .05, l % 2 * .5), ring(r1 * .99 + .03, z1 + .08, .02, l % 2 * .5)]
        tint = [rnd.choice(ms) for _ in range(n)]
        grid(rows, lambda i, j: THD if i == 0 else tint[j], 45, True)
        for i in range(n):                                    # bundles that hang out below the edge
            a, b = low[i], low[(i + 1) % n]
            way = (a + b) / 2 - c
            way.z = 0
            for u, v in ((0, .55), (.45, 1)):
                p, q = a.lerp(b, u), a.lerp(b, v)
                t = (p + q) / 2 - Z * hang * rnd.uniform(.35, .75) + way.normalized() * rnd.uniform(-.05, .12)
                up = Z * .12
                skin([((p + up, q + up, t), way)], rnd.choice(ms), 45)
                if l == 0:
                    skin([((p + up, q + up, t), -way)], THD, 45)
    z = prof(1)
    lathe([(top + .25, z[1] - .15), (top + .32, z[1] + .1), (top * .8, z[1] + .3), (0, z[1] + .36)], THL, tuple(c), n=10, angle=60)
    if under:                                                 # the dark inside
        r0 = R * .95
        rows = [ring(r0, -hang * .7), ring(.2, h * .86)]
        grid(rows, THD, 60, True, inside=True)


def ivy(line, n, size=.5, out=(0, -1, 0), stem=.05, fine=3, both=False):
    creeper(line, n, size, stem, (GA, GAD, GAL), out, "jvine:jbark", 3, fine, both)


def plane(pts, m, way):
    skin([(tuple(Vector(p) for p in pts), Vector(way))], m, 20)


def eyes(c, x, r, look=(0, -1, 0), iris=None, lid=None, glint=True, squash=(1, .55, 1)):
    """Two dark glossy eyes that sit on the skin."""
    for s in SIDES:
        d = Vector((look[0] * s, look[1], look[2])).normalized()
        p = Vector((c[0] + s * x, c[1], c[2]))
        rot = [math.degrees(v) for v in (-d).to_track_quat("Y", "Z").to_euler()]
        with at(tuple(p), rot):
            if iris:
                ico((0, .08 * r, 0), (r * 1.12 * squash[0], r * squash[1], r * 1.12 * squash[2]), iris, 2)
            ico((0, -.12 * r, 0), (r * .86 * squash[0], r * squash[1], r * .86 * squash[2]), INK_, 2)
            if glint:
                ico((-.28 * r, -.6 * r, .36 * r), (r * .24, r * .1, r * .24), WHITE_, 1)
            if lid:
                ico((0, .1 * r, .3 * r), (r * 1.2, r * squash[1] * 1.15, r * .95), lid, 2)


def smile(pts, r=.04, m=INK_):
    sweep(pts, [r * .4] + [r] * (len(pts) - 2) + [r * .4], m, 4, angle=80)

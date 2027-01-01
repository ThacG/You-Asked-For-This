"""Shared pieces of the sea floor: rocks with moss, corals, barnacles, chains, kelp. Studs, Z up, front -Y. The rest comes from the kit of the moon."""
import sys
from pathlib import Path
HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent / 'moon')]
from moonkit import *  # noqa: F403,E402
import seapaint  # noqa: E402,F401
from base import arch_path, ribbed  # noqa: E402,F401

tones.add(kit)
REDM, REDL, RAW = "sredM:sunk", "sredL:sunk", "sraw:rusty"
RED, REDD, WHITE, WHITED = "sred:sunk", "sredD:sunk", "scream:sunk", "screamD:sunk"
RUST, RUSTD, IRN, IRNL, IRND = "srust:rusty", "srustD:rusty", "siron:ironwork", "sironL:ironwork", "sironD:ironwork"
BRS, BRSD = "sbrass:brassy", "sbrassD:brassy"
RK, RKD, RKL = "srock:crag", "srockD:crag", "srockL:crag"
MOSS, MOSSD = "smoss:moss", "smossD:moss"
PINK, VIO, ORA, CORA = "spink:polyp", "svio:polyp", "sora:polyp", "scor:polyp"
BARN = "sbarn:bone"
ST, STD, STL = "sstone:carved", "sstoneD:carved", "sstoneL:carved"
SANDM = "ssand:sand"


def reef(c, s, seed, m=None, n=14, moss=False):
    """A rock on the sea floor, with a cushion of moss if asked."""
    m = m or (RK, RKD, RKL)[seed % 3]
    crag((c[0], c[1], c[2] + s[2] * .32), s, m, n, seed, min(s) * .035)
    if moss:
        crag((c[0], c[1], c[2] + s[2] * .72), (s[0] * .62, s[1] * .62, s[2] * .3), MOSS, 10, seed + 7, .06)


def knob(pts, r0, r1, m, k=5):
    """A branch of coral that ends in a round, thicker tip."""
    pts = [Vector(p) for p in pts]
    way = (pts[-1] - pts[-2]).normalized()
    n = len(pts) - 1
    radii = [r0 + (r1 - r0) * i / n for i in range(n)] + [r1 * 1.55, r1 * .9]
    sweep(pts + [pts[-1] + way * r1 * 1.05], radii, m, k, angle=100)


def coral(c, h, m, seed=1, arms=5, k=5, r=None):
    """A little branching coral with round tips."""
    q = kit.random.Random(seed)
    r = r or h * .1
    c = Vector(c)
    for i in range(arms):
        turn = i * 6.283 / arms + q.uniform(-.3, .3)
        lean = .25 if i == 0 else q.uniform(.55, .8)
        out = Vector((cos(turn) * lean, sin(turn) * lean, 0))
        mid = c + out * h * .42 + Vector((0, 0, h * .42))
        top = mid + out * h * .2 + Vector((0, 0, h * q.uniform(.3, .42)))
        knob([c, mid, top], r * 1.25, r, m, k)
        side = Vector((-out.y, out.x, 0)).normalized() * (.24 if i % 2 else -.24) + out * .2
        knob([mid - Vector((0, 0, h * .05)), mid + side * h + Vector((0, 0, h * .2))], r * .9, r * .85, m, k)


def barnacles(spots, seed=1):
    """Each spot is (x, y, z, r, turn, lean): a small cone with a dark mouth that looks away from the wall."""
    for x, y, z, r, turn, lean in spots:
        with at((x, y, z), (lean, 0, turn)):
            lathe([(r, -.05), (r * .62, r * .75), (r * .42, r * .72), (0, r * .4)], [BARN, BARN, "sbarnD:coat"], n=7, angle=35)


def strands(p, w, l, seed=1, m=MOSS, n=5, turn=0, thick=.3):
    """Weed that hangs over an edge, along x before it is turned."""
    q = kit.random.Random(seed)
    with at(p, (0, 0, turn)):
        for i in range(n):
            x = (i + .5 + q.uniform(-.28, .28)) / n * w - w / 2
            fat = w / n * q.uniform(.5, .85)
            long = l * q.uniform(.45, 1)
            sweep([(x, thick * 1.6, thick * .1), (x + q.uniform(-.1, .1), -thick * .45, thick * .05 - .1 * (i % 2)), (x + q.uniform(-.2, .2), -thick * .7, -long * .55), (x + q.uniform(-.3, .3), -thick * .5, -long)], [fat * .6, fat, fat * .72, .05], m if i % 2 else MOSSD, 3, angle=75)


def drape(shape, c, turn, w, top, l, n=5, seed=1, fat=.34, m=MOSS):
    """Weed that lies on a sculpted rock: it starts on the top and follows the face down. c: middle of the rock. turn: 0 hangs at the front."""
    q = kit.random.Random(seed)
    out, side = Vector((sin(rad(turn)), -cos(rad(turn)), 0)), Vector((cos(rad(turn)), sin(rad(turn)), 0))
    for i in range(n):
        x = ((i + .5 + q.uniform(-.25, .25)) / n - .5) * w
        long = l * q.uniform(.45, 1)
        pts = []
        for k in range(4):
            z = top - long * k / 3
            p = S.touch(shape, tuple(Vector((c[0], c[1], z)) + out * 20 + side * (x + q.uniform(-.15, .15))), tuple(-out), 30)
            if p:
                pts.append(Vector(p) + out * (.1 if k < 3 else .02))
        if len(pts) < 3:
            continue
        up = S.touch(shape, tuple(pts[0] - out * .9 + Vector((0, 0, 6))), (0, 0, -1), 12)
        pts = ([Vector(up) + Vector((0, 0, .04))] if up else []) + pts
        f = fat * q.uniform(.75, 1.25)
        sweep(pts, [f, f * 1.15, f, f * .7, .04][-len(pts):], m if i % 2 else MOSSD, 3, angle=75)


def link(c, r, w, m, rot=(0, 0, 0), n=8, k=4, long=1.35):
    """One link of a chain, its long side along z."""
    with at(c, rot, (1, 1, long)):
        torus((0, 0, 0), r, w, m, (90, 0, 0), n=n, k=k)


def chain(pts, r, w, m, n=8, k=4):
    """Links along a line, turned by a quarter each time."""
    pts = [Vector(p) for p in pts]
    long = [0]
    for a, b in zip(pts, pts[1:]):
        long.append(long[-1] + (b - a).length)
    step = (r * 1.35 - w) * 2
    count = max(1, int(long[-1] / step))
    for i in range(count):
        d = (i + .5) / count * long[-1]
        j = max(k_ for k_ in range(len(pts) - 1) if long[k_] <= d)
        p = pts[j].lerp(pts[j + 1], (d - long[j]) / (long[j + 1] - long[j]))
        quat = (pts[j + 1] - pts[j]).to_track_quat('Z', 'Y')
        kit.STACK.append(kit.STACK[-1] @ Matrix.Translation(p) @ quat.to_matrix().to_4x4())
        link((0, 0, 0), r, w, m, (0, 0, 90 * (i % 2)), n, k)
        kit.STACK.pop()


def starfish(c, r, m, rot=(0, 0, 0)):
    """Lies on the xy plane before it is turned."""
    with at(c, rot):
        ring = [(cos(i * pi / 5) * (r if i % 2 == 0 else r * .42), sin(i * pi / 5) * (r if i % 2 == 0 else r * .42), .02) for i in range(10)]
        mid = [(x * .36, y * .36, r * .2) for x, y, _ in ring]
        for i in range(10):
            j = (i + 1) % 10
            face([ring[i], ring[j], mid[j], mid[i]], m, 20)
        face(mid, m)


def fluted(r0, r1, z0, z1, m, n=10, deep=.12, bulge=.02):
    """A column shaft with flutes."""
    k = n * 2
    rows = []
    for t in (0, .5, 1):
        r = (r0 + (r1 - r0) * t) * (1 + bulge * (t == .5))
        rows.append([(cos(2 * pi * j / k) * r * (1 if j % 2 == 0 else 1 - deep), sin(2 * pi * j / k) * r * (1 if j % 2 == 0 else 1 - deep), z0 + (z1 - z0) * t) for j in range(k)])
    grid(rows, m, 20, True)


def shellface(c, r, m=None, md=None, n=7, rot=(0, 0, 0), deep=.3):
    """A carved scallop that looks to the front."""
    m, md = m or STL, md or STD
    with at(c, rot):
        foot = (0, -deep * .5, -r * .55)
        for i in range(n):
            a0, a1 = rad(-78 + 156 * i / n), rad(-78 + 156 * (i + 1) / n)
            am = (a0 + a1) / 2
            p = lambda a, k, y: (sin(a) * r * k, y, cos(a) * r * k - r * .2)
            l, t, h = p(a0, .93, -deep * .35), p(am, 1.06, -deep * 1.3), p(a1, .93, -deep * .35)
            face([foot, t, l], m)
            face([foot, h, t], m)
            face([l, t, p(am, 1.08, .1), p(a0, .95, .1)], md)
            face([t, h, p(a1, .95, .1), p(am, 1.08, .1)], md)
        plank((0, -deep * .4, -r * .62), (r * .7, deep * 1.3, r * .3), m, .04)

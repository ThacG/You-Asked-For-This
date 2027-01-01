"""Shared pieces of the moon and the sea floor: skins over rings, things that sit on a round wall, portholes, foil. Studs, Z up, front -Y.
The rest comes from the kit of the volcano: faceted rocks, beams, rails, lanterns."""
import sys
from pathlib import Path
HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent / 'volcano'), str(HERE.parent / 'city')]
from lavakit import *  # noqa: F403,E402
import kit  # noqa: E402
import tones  # noqa: E402
import moonpaint  # noqa: E402,F401
import sculpt as S  # noqa: E402

tones.add(kit)
kit.FAMILIES += ('eye',)
CREAM, CREAMD, CREAML = "mcream:chip", "mcreamD:chip", "mcreamL:chip"
ORANGE, ORANGED = "morange:chip", "morangeD:chip"
DARK, DARKL, INK = "mdark:ironwork", "mdarkL:ironwork", "mink:coat"
IRONS, IRONSD = "msteel:shiny", "msteelD:ironwork"
BRASSM, GOLDF, GOLDFD = "mbrass:brassy", "mgold:brassy", "mgoldD:brassy"
MROCK, MROCKD, MROCKL = "mrock:crag", "mrockD:crag", "mrockL:crag"
YELM, REDM, BLUEM, BLUEMD = "myel:chip", "mred:chip", "mblue:chip", "mblueD:chip"
TAN, TAND = "mtan:chip", "mtanD:chip"
PANE = "mpane:shiny"
SIDES = (-1, 1)


def grid(rows, m, angle=40, closed=False, skip=None, inside=False):
    """One-sided skin over rows of points, bottom row first, each row anticlockwise seen from above, so it shows outwards.
    m may depend on (row, column), skip leaves cells out."""
    bm = bmesh.new()
    mats, tags = [], {}
    vs = [[bm.verts.new(p) for p in r] for r in rows]
    for i, (a, b) in enumerate(zip(vs, vs[1:])):
        for j in range(len(a) if closed else len(a) - 1):
            if skip and skip(i, j):
                continue
            k = (j + 1) % len(a)
            q = []
            for v in (a[j], a[k], b[k], b[j]):
                if all((v.co - w.co).length > 1e-4 for w in q):
                    q.append(v)
            if len(q) < 3:
                continue
            tag = m(i, j) if callable(m) else m
            if tag not in tags:
                tags[tag] = len(mats)
                mats.append(tag)
            f = bm.faces.new(q[::-1] if inside else q)
            f.material_index = tags[tag]
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
    emit(bm, mats, angle)


def ringat(r, z, angles, cx=0., cy=0.):
    """Points of a circle, angles in degrees: 0 is the front, 90 the right side."""
    return [(cx + r * sin(rad(a)), cy - r * cos(rad(a)), z) for a in angles]


def around(a, r, z, lean=0., c=(0, 0)):
    """A place on a round wall: inside the block the front looks away from the axis. lean tips it upwards."""
    return at((c[0] + r * sin(rad(a)), c[1] - r * cos(rad(a)), z), (-lean, 0, a))


def squircle(a, r, z, n=5, mid=(-.42, .42), inset=0.):
    """A square with round corners, half as wide as a, anticlockwise from the front left. mid: extra points on the straight sides."""
    a -= inset
    r = max(.01, min(r - inset, a))
    q = a - r
    out = []
    for side in range(4):
        c, s = ((1, 0), (0, 1), (-1, 0), (0, -1))[side]
        pts = [(t * q, -a) for t in (-1, *mid, 1)] + [(q + r * sin(rad(90 * k / n)), -q - r * cos(rad(90 * k / n))) for k in range(1, n)]
        out += [(x * c - y * s, x * s + y * c, z) for x, y in pts]
    return out


def stud(x, y, z, r=.2, m=IRONS, n=5):
    """A rivet head that looks to the front: five triangles."""
    bm = bmesh.new()
    ring = [bm.verts.new((x + cos(i * 2 * pi / n + 1.57) * r, y, z + sin(i * 2 * pi / n + 1.57) * r)) for i in range(n)]
    tip = bm.verts.new((x, y - r * .7, z))
    for i in range(n):
        bm.faces.new((ring[i], ring[(i + 1) % n], tip))
    emit(bm, m, 80)


def disc(p, r, m, n=12, y=0.):
    """A flat round face that looks to the front."""
    face([(p[0] + r * cos(2 * pi * i / n), p[1] + y, p[2] + r * sin(2 * pi * i / n)) for i in range(n)], m)


def dome(c, s, m, n=14, steps=3, rot=(0, 0, 0)):
    """The front half of an egg with the radii s, which looks to the front."""
    with at(c, rot, s):
        lathe([(cos(pi / 2 * i / steps), sin(pi / 2 * i / steps)) for i in range(steps)] + [(0, 1)], m, rot=(90, 0, 0), n=n, angle=80)


def porthole(r=1.2, m=BRASSM, glass=PANE, n=14, bolts=6, deep=.35):
    """A round window at the origin that looks to the front."""
    with at((0, 0, 0), (90, 0, 0)):
        lathe([(r * 1.32, -.3), (r * 1.32, deep * .7), (r * 1.2, deep), (r * .98, deep), (r * .9, deep * .45)], m, n=n, angle=35)
        lathe([(0, deep * .45), (r * .92, deep * .45)], glass, n=n)
    for i in range(bolts):
        a = 2 * pi * (i + .5) / bolts
        stud(cos(a) * r * 1.12, -deep, sin(a) * r * 1.12, .13 * max(1, r * .8), IRONSD)


def plank(c, size, m, b=.1, rot=(0, 0, 0)):
    box(c, size, m, b, rot, seg=1)


def tubeline(pts, r, m, k=6, r_=.6, n=2):
    sweep(soft(pts, r_, n), r, m, k, angle=70)


def beacon(p, m="g_red", s=1.):
    """A small lamp with a foot."""
    lathe([(.42 * s, 0), (.42 * s, .22 * s), (.3 * s, .3 * s)], DARK, p, n=8, angle=35)
    lathe([(.3 * s, .28 * s), (.32 * s, .6 * s), (.18 * s, .85 * s), (0, .92 * s)], m, p, n=8, angle=70)


def handwheel(R=1., r=.13, m=BRASSM, spokes=4):
    """Looks to the front, its middle at the origin."""
    with at((0, 0, 0), (90, 0, 0)):
        torus((0, 0, .5), R, r, m, n=14, k=5)
        cyl((0, 0, .28), .22 * R + .05, .62, DARK, b=.06, n=8)
        for i in range(spokes):
            a = 2 * pi * i / spokes + .4
            bar((0, 0, .5), (cos(a) * R, sin(a) * R, .5), r * 1.3, m)


def foil(rows, m=GOLDF, closed=True, dent=.12, seed=3, skip=None, md=GOLDFD):
    """Crinkled foil over rows of points: every point is pushed a little, every facet stays flat."""
    q = kit.random.Random(seed)
    out = [[tuple(Vector(p) + Vector([q.uniform(-dent, dent) for _ in range(3)])) for p in r] for r in rows]
    tint = {}
    grid(out, lambda i, j: tint.setdefault((i, j), m if q.random() < .74 else md), 4, closed, skip)


def between(a, b, n):
    return [a + (b - a) * i / n for i in range(n + 1)]


def stone(c, size, tris, m, faces=12, k=.35, square=.5, rough=.08, seed=1, rot=(0, 0, 0), fine=None, parts=(), pits=(), scale=1.6, lo=None, hi=None):
    """A sculpted rock with chipped sides that stands on the ground. parts: more boulders as (c, size, faces). pits: craters as (place, radius)."""
    kit.rnd.seed(seed)
    shape = S.join(S.boulder(c, size, faces, k, square, rot), *(S.boulder(p, s, f, k, square) for p, s, f in parts), k=.12)
    for p, r in pits:
        p = np.array(p, 'f')
        shape = S.cut(shape, S.ball(tuple(p), r), k=.25)
    if rough:
        shape = S.rough(shape, rough, scale, seed)
    body = lambda p: np.maximum(shape(p), -p[:, 2] - .15)
    lo = lo or tuple(min(q[i] - s[i] * .62 for q, s in ((c, size), *((p, s) for p, s, _ in parts))) for i in range(2)) + (-.3,)
    hi = hi or tuple(max(q[i] + s[i] * .62 for q, s in ((c, size), *((p, s) for p, s, _ in parts))) for i in range(3))
    S.sculpt(body, lo, hi, m, tris, fine or 64, keep=lambda mid: mid[2] > -.1)

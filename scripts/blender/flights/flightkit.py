"""The measures every flight shares, and the shared pieces. Studs, Z up, front -Y: the lowest step is at y -16, which Roblox reads as z +16.

17 wide, 32 deep, 18 high, 18 steps. Nothing rises above the top step, because the floor upstairs has a rail of its own there, so the
handrails end in a last post on step 15. Everything beside the steps keeps outside of x 7.8, that leaves 15.6 to walk on."""
from town import *  # noqa: F403
import kit
import paints  # noqa: F401
import math

kit.FAMILIES += tuple(k for k in ("flgloss", "flbrass", "flwalnut", "flmarble", "flpolish", "flvelvet", "flbrush") if k not in kit.FAMILIES)

N, WIDE, DEEP, HIGH = 18, 17, 32, 18
RUN = DEEP / N
IN, OUT = 7.84, 8.5                                # inner and outer side of what stands beside the steps
MID = (IN + OUT) / 2
SLOPE = math.degrees(math.atan2(1, RUN))
THICK = 1.35                                       # from the inner corners of the steps down to the underside
SQ = [(1, 1), (-1, 1), (-1, -1), (1, -1)]
sides = (-1, 1)


def nose(y):
    """The line over the noses of the steps."""
    return 1 + (y + DEEP / 2) / RUN


def at_nose(z):
    return (z - 1) * RUN - DEEP / 2


def soffit(y):
    return max(0, nose(y) - 1 - THICK)


def steps():
    """Number, front, back and top of each step from the floor up."""
    return [(i, -DEEP / 2 + (i - 1) * RUN, -DEEP / 2 + i * RUN, i) for i in range(1, N + 1)]


def B(c, size, m, b=.08, rot=(0, 0, 0)):
    box(c, size, m, b, rot, seg=1)


def span(x0, x1, y0, y1, z0, z1, m, b=.08):
    box(((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), (x1 - x0, y1 - y0, z1 - z0), m, b, seg=1)


def face(pts, m, angle=30):
    """One flat face, anticlockwise seen from the side that shows."""
    bm = bmesh.new()
    bm.faces.new([bm.verts.new(p) for p in pts])
    emit(bm, m, angle, flat=True)


def flat(x0, x1, y0, y1, z, m):
    face([(x0, y0, z), (x1, y0, z), (x1, y1, z), (x0, y1, z)], m)


def front(x0, x1, z0, z1, y, m):
    face([(x0, y, z0), (x1, y, z0), (x1, y, z1), (x0, y, z1)], m)


def tile(x0, x1, y0, y1, z, m, rise=.05, c=.05):
    """A raised tile on a step, its top at z."""
    lo = [(x0, y0, z - rise), (x1, y0, z - rise), (x1, y1, z - rise), (x0, y1, z - rise)]
    hi = [(x0 + c, y0 + c, z), (x1 - c, y0 + c, z), (x1 - c, y1 - c, z), (x0 + c, y1 - c, z)]
    face(hi, m)
    for i in range(4):
        j = (i + 1) % 4
        face([lo[i], lo[j], hi[j], hi[i]], m)


def yz(pts, x0, x1, m, b=.06):
    """An outline (y, z) seen from the side, from x0 to x1."""
    x0, x1 = min(x0, x1), max(x0, x1)
    plate(pts, x1 - x0, m, (x0, 0, 0), (90, 0, 90), b, 1)


def rod(a, b, r, m, n=6):
    sweep([a, b], r, m, n)


def bar(pts, r, m):
    """A square moulded bar along a path."""
    sweep(pts, r * 1.3, m, section=SQ, angle=30)


def ball_(p, r, m, sub=1):
    ico(p, r, m, sub, angle=80)


def string(m, cap, up=.32, low=.3, capw=.0, caph=.22):
    """The board on both sides that carries the steps: its cap follows the noses and levels out at the top."""
    y0, y1 = -DEEP / 2, DEEP / 2
    level = at_nose(HIGH - up)
    foot = y0 + (THICK + low) * RUN
    for s in sides:
        yz([(y0, 0), (foot, 0), (y1, HIGH - THICK - low), (y1, HIGH), (level, HIGH), (y0, 1 + up)], s * IN, s * OUT, m, .05)
        if cap:
            top = [(y0 + .02, 1 + up), (level, HIGH), (y1 - .02, HIGH)]
            yz(top + [(y1 - .02, HIGH - caph), (level + .1, HIGH - caph), (y0 + .02, 1 + up - caph)], s * (IN - .01), s * OUT, cap, .04)


def closed(m, end=None):
    """The underside, from the floor to the top step, and the end below the edge of the floor upstairs."""
    y0, y1 = -DEEP / 2 + THICK * RUN, DEEP / 2 - .02
    face([(-IN, y1, HIGH - THICK), (IN, y1, HIGH - THICK), (IN, y0, 0), (-IN, y0, 0)], m)
    face([(IN, y1, HIGH - THICK - .05), (-IN, y1, HIGH - THICK - .05), (-IN, y1, HIGH - .3), (IN, y1, HIGH - .3)], end or m)


class under(at):
    """On the underside at y: x across, y up along the slope, minus z out of it."""
    def __init__(self, y):
        super().__init__((0, y, soffit(y)), (SLOPE, 0, 0))


def rib(y, w, d, m, b=.08, x=0, long=2 * IN):
    with under(y):
        B((x, 0, -d / 2 + .06), (long, w, d + .12), m, b)


def along(x, a, b, w, d, m, bev=.06):
    """A beam that runs up the underside from y a to y b."""
    with under((a + b) / 2):
        B((x, 0, -d / 2 + .06), (w, (b - a) / cos(rad(SLOPE)), d + .12), m, bev)


def lamps(ys, frame, w=4.2, long=1.3, glow="g_warm"):
    """Flat lamps in the fields of the underside."""
    for y in ys:
        with under(y):
            B((0, 0, -.12), (w, long, .36), frame, .1)
            B((0, 0, -.32), (w - .5, long - .5, .14), glow, 0)


def runner(half, m, riser, edge, rods, motif=None, line=None):
    """Carpet over all steps with an edge on both sides and a rod in every corner. It lies .05 above the stone or wood, and each layer .015 above the last, so that nothing flickers."""
    e = .3
    for i, y0, y1, z in steps():
        y, z = y0 + .03, z - .03
        z0 = max(0, z - .99)
        back = y1 + .16 if i < N else y1
        flat(-half, half, y, back, z, m)
        front(-half, half, z0, z, y, riser)
        if motif:                                             # woven diamonds, set off from step to step, with a leaf between them
            y_, n = y + RUN * .5, 3
            for k in range(-n, n + 1):
                x = (k + (i % 2) * .5) * half * .26
                if abs(x) > half * .74:
                    continue
                r = .42 if (k + i // 2) % 2 else .3
                flat_ = lambda q, h, mm: face([(x - q, y_, z + h), (x, y_ - q * .9, z + h), (x + q, y_, z + h), (x, y_ + q * .9, z + h)], mm)  # noqa: E731
                flat_(r, .015, motif)
                if r > .4 and line:
                    flat_(.17, .03, line)
        for s in sides:
            x0, x1 = sorted((s * (half - .22), s * (half - .22 - e)))
            flat(x0, x1, y, back, z + .03, edge)
            front(x0, x1, z0, z + .03, y - .03, edge)
        if rods and i > 1:
            rod((-half - .35, y0 - .07, z - .9), (half + .35, y0 - .07, z - .9), .075, rods, 5)


def seen(tris, ground, reach):
    """Leaves out what nobody can ever see. The bake makes the shadows."""
    solid = [t for t in tris if t[2] != "glass"]
    tree = kit.BVHTree.FromPolygons([tuple(v) for p, *_ in solid for v in p], [(i, i + 1, i + 2) for i in range(0, len(solid) * 3, 3)])
    rays, out = kit._rays(120), []
    for t in tris:
        p = t[0]
        f = (p[1] - p[0]).cross(p[2] - p[0]).normalized()
        c = (p[0] + p[1] + p[2]) / 3
        if f.z < -.97 and c.z < .1:
            continue
        k = min(7, 2 + int(max((p[1] - p[0]).length, (p[2] - p[1]).length, (p[0] - p[2]).length) / 1.6))
        spots = [c] + [c * .012 + (p[0] * a + p[1] * b + p[2] * (k - a - b)) * (.988 / k) for a in range(k + 1) for b in range(k + 1 - a)]
        if t[2] == "glass" or any(d.dot(f) > .05 and tree.ray_cast(q + f * .006, d, 300)[0] is None for q in spots for d in rays):
            out.append(t)
    return [(*t, [1, 1, 1]) for t in out]

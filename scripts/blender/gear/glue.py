"""The glue bottle for the hand, and its glue: a blob that flies, the crown that stands up, the puddle wet and dry, and a lump on a foot.
Only the bottle is modelled five times too large. The glue is as large as it is for a puddle 9 studs wide."""
import numpy as np
from gearkit import *  # noqa: F403

GLUE, DRY = "gglue:glue", "gglueD:dried"


def bottle():
    k = .82                                                                   # deep compared with its width
    dents = ((84, 3.0, 1.35, .62), (-98, 3.5, 1.1, .7), (-88, 2.0, 1.0, .42), (-120, 2.75, .8, -.22))     # where thumb and fingers press
    prof = [(1.72, .0), (1.9, .1), (1.98, .32), (1.98, .55), (1.94, 1.1), (1.9, 1.7), (1.88, 2.3), (1.88, 2.9), (1.9, 3.5), (1.94, 4.0), (1.94, 4.4), (1.86, 4.72), (1.66, 4.96), (1.36, 5.1), (1.22, 5.16), (1.18, 5.4)]
    n = 30

    def skin(a, z, out=0.):
        """A point on the body: a in degrees from the front to the right."""
        r = float(np.interp(z, [h for _, h in prof], [q for q, _ in prof])) + out
        p = Vector((r * sin(rad(a)), -r * cos(rad(a)), z))
        for da, dz, s, d in dents:
            c = Vector((1.9 * sin(rad(da)), -1.9 * cos(rad(da)), dz))
            p -= Vector((p.x, p.y, 0)).normalized() * d * max(0, 1 - (p - c).length / s) ** 1.2
        return (p.x, p.y * k, p.z)
    grid([[skin(360 * i / n, z) for i in range(n)] for _, z in prof], IV, 50, True)
    face([skin(360 * i / n, 0) for i in range(n)][::-1], IVD)
    # the label: paper around the front half, two printed bands on it, one corner has come off
    a0, a1, z0, z1 = -72, 62, 1.02, 3.95

    def label(out, lo, hi, m, steps=16):
        def at_(u, v):
            a, z = a0 + (a1 - a0) * u, lo + (hi - lo) * v
            lift = max(0, .3 - u) * max(0, 2.1 - z) * 2.3                       # curls up at its lower left corner
            return skin(a + lift * 9, z + lift * .5, out + lift * .8)
        grid([[at_(i / steps, j / 3) for i in range(steps + 1)] for j in range(4)], m, 60)
    label(.045, z0, z1, CARD)
    label(.085, z0 + .2, z0 + .72, "gorange:stock")
    label(.085, z1 - .8, z1 - .2, "gorange:stock")
    grid([[skin(a0 + (a1 - a0) * i / 12, z, d) for i in range(13)] for z, d in ((z0, -.02), (z0, .045))], CARD, 60)
    grid([[skin(a0 + (a1 - a0) * i / 12, z, d) for i in range(13)] for z, d in ((z1, .045), (z1, -.02))], CARD, 60)
    drop_ = [(0, 2.93), (.14, 2.62), (.3, 2.36), (.36, 2.14), (.29, 1.95), (.12, 1.85), (-.12, 1.85), (-.29, 1.95), (-.36, 2.14), (-.3, 2.36), (-.14, 2.62)]
    face([skin(-5 + math.degrees(x / 1.9), z, .13) for x, z in drop_][::-1], "gorange:stock")
    # the cap with its ribs, and the nozzle, which is not quite clean
    ribs = 22
    rows = []
    for r, z in ((1.42, 5.12), (1.52, 5.18), (1.52, 6.0), (1.42, 6.12)):
        rows.append([(r * (1 if i % 2 else .945) * sin(pi * i / ribs), -r * (1 if i % 2 else .945) * cos(pi * i / ribs), z) for i in range(ribs * 2)])
    grid(rows, ORG, 30, True)
    face([(.945 * 1.42 * (1 if i % 2 else 1) * sin(pi * i / ribs), -.945 * 1.42 * cos(pi * i / ribs), 5.12) for i in range(ribs * 2)][::-1], ORGD)
    lathe([(1.42, 6.1), (1.3, 6.18), (.82, 6.2), (.72, 6.3), (.72, 6.42), (.6, 6.52), (.56, 6.6), (.38, 7.42), (.36, 7.5), (.26, 7.56)], ORG, n=18, angle=40)
    lathe([(.27, 7.55), (.2, 7.5), (0, 7.5)], "gglue:glue", n=10)
    # glue that ran down the side, and a pearl at the tip
    side_ = [skin(33, z, .07) for z in (4.75, 4.35, 3.9, 3.4, 2.95)]
    top = [(.5, -1.28, 5.2), (.95, -1.3, 5.06)]
    pts = top + [tuple(p) for p in side_]
    shape = S.join(S.path(pts, [.2, .26, .26, .19, .15, .17, .24], .15), S.ball(skin(33, 2.86, .08), (.27, .2, .34)), S.path([skin(20, 4.72, .06), skin(21, 4.35, .07), skin(21, 4.15, .07)], [.17, .14, .18], .1), k=.16)
    lo = [min(p[i] for p in pts) - .5 for i in range(3)]
    hi = [max(p[i] for p in pts) + .5 for i in range(3)]
    S.sculpt(shape, (lo[0], lo[1], 2.35), (hi[0], hi[1] + .1, hi[2]), GLUE, 420, 64)
    S.sculpt(S.join(S.ball((.02, 0, 7.6), (.26, .26, .2)), S.ball((.16, -.1, 7.48), (.15, .15, .2)), k=.1), (-.4, -.45, 7.2), (.5, .4, 7.9), GLUE, 90, 30)


# The puddle ------------------------------------------------------------------------------------------------------------------------------
# angle from -y (the longest finger, it runs down a slope), how far its tip reaches, how fat the tip is
FINGERS = ((0, 3.86, .68), (47, 3.45, .56), (88, 3.72, .74), (139, 3.5, .54), (181, 3.66, .7), (232, 3.45, .58), (283, 3.8, .66))


def inland(p, grow=0.):
    """How far inside the outline a point lies, below 0 outside."""
    x, y = p[:, 0], p[:, 1]
    d = np.hypot(x * .97, y * 1.02) - 3.0 - .12 * np.sin(np.arctan2(y, x) * 3 + 1)
    for a, far, fat in FINGERS:
        sx, sy = math.sin(rad(a)), -math.cos(rad(a))
        t = np.clip((x * sx + y * sy) / (far - 0), 0, 1)
        bend = .22 * np.sin(t * 2.4 + a) * (1 - t)
        q = np.hypot(x - sx * far * t - sy * bend, y - sy * far * t + sx * bend) - (fat * (.78 + .22 * t ** 6) + .95 * (1 - t) ** 2)
        h = np.clip(.5 + .5 * (d - q) / .62, 0, 1)
        d = d + (q - d) * h - .62 * h * (1 - h)
    return -d - grow


def puddle():
    def shape(p):
        d, z = inland(p), p[:, 2]
        rim = np.hypot((d - .31) * 1.0, z - .19) - .30 - .035 * np.sin(p[:, 0] * 2.1 + 1) * np.cos(p[:, 1] * 1.7)
        low = .36 + .04 * np.sin(p[:, 0] * 1.3 + .6) * np.sin(p[:, 1] * 1.1 + 2) + .06 * np.exp(-(p[:, 0] ** 2 + p[:, 1] ** 2) / 3.5)
        slab = np.maximum(z - low, .3 - d)
        rim = rim - .06 * np.exp(-((d - .5) / .3) ** 2)
        h = np.clip(.5 + .5 * (slab - rim) / .2, 0, 1)
        d = slab + (rim - slab) * h - .2 * h * (1 - h)
        return np.maximum(d, -z)
    S.sculpt(S.join(shape, k=.01), (-4.6, -4.7, -.05), (4.6, 4.7, .62), GLUE, 2500, 150)
    for x, y, r in ((.75, .5, .62), (-1.35, -.9, .4), (-.2, 1.9, .26)):                   # air under its skin
        with at((x, y, .33), (0, 0, 20)):
            lathe([(r * 1.16, -.06), (r * 1.06, .05), (r * .98, r * .26), (r * .78, r * .56), (r * .42, r * .76), (0, r * .82)], GLUE, n=14 if r > .3 else 10, angle=85)


def dry():
    """What is left: thin flakes, their rims curled up, dark in the gaps."""
    q = np.random.default_rng(5)
    seeds = np.array([(r * math.cos(t), r * math.sin(t)) for r, t in ((3.5 * math.sqrt(a), b * 6.283) for a, b in q.random((26, 2)))])

    def shape(p):
        x = p[:, :2] + .12 * np.column_stack([np.sin(p[:, 1] * 3.1), np.cos(p[:, 0] * 2.7)])
        far = np.sort(np.hypot(x[:, None, 0] - seeds[None, :, 0], x[:, None, 1] - seeds[None, :, 1]), 1)
        gap = (far[:, 1] - far[:, 0]) * .5
        inside_ = np.minimum(inland(p, .14), gap - .035)
        curl = .05 + .20 * np.exp(-np.maximum(inside_, 0) / .22)
        return np.maximum(np.maximum(p[:, 2] - curl, .25 * curl - .03 - p[:, 2]), -inside_)
    S.sculpt(S.join(shape, k=.01), (-4.5, -4.6, -.05), (4.5, 4.6, .36), DRY, 2600, 150)


def crown():
    """Nine points, none like the other, each with a fat drop. Its foot is the middle of the puddle."""
    wall = [(-90 + i * 40 + d, far, high, fat) for i, (d, far, high, fat) in enumerate(((0, 2.5, 3.1, .34), (7, 2.25, 2.1, .25), (-4, 2.75, 3.7, .36), (5, 2.2, 1.8, .22), (-6, 2.65, 3.3, .32), (3, 2.45, 2.5, .27), (8, 2.6, 4.0, .38), (-3, 2.2, 2.0, .24), (-5, 2.7, 3.4, .33)))]

    def bowl(p):
        r, z = np.hypot(p[:, 0], p[:, 1]), p[:, 2]
        a = np.degrees(np.arctan2(p[:, 1], p[:, 0]))
        top = 1.05 + .55 * np.maximum.reduce([np.exp(-(((a - w[0] + 180) % 360 - 180) / 13) ** 2) * (w[2] / 3.2) for w in wall])
        lean = 1.5 + .22 * z ** 1.4
        skin_ = np.abs(r - lean) - (.27 - .09 * np.clip(z, 0, 1.4))
        foot = np.hypot(r - 1.52, (z - .12) * 1.4) - .42
        d = np.maximum(skin_, z - top)
        h = np.clip(.5 + .5 * (d - foot) / .25, 0, 1)
        return np.maximum(d + (foot - d) * h - .25 * h * (1 - h), -z)
    parts = [bowl]
    for a, far, high, fat in wall:
        c, s = cos(rad(a)), sin(rad(a))
        parts.append(S.path([(1.52 * c, 1.52 * s, .45), (1.72 * c, 1.72 * s, high * .42), ((far * .9) * c, (far * .9) * s, high * .78), (far * c, far * s, high)], [.46, .29, .13, .12], .16))
        parts.append(S.ball((far * c, far * s, high + fat * .5), (fat, fat, fat * 1.08)))
    S.sculpt(S.join(*parts, k=.2), (-3.3, -3.3, -.05), (3.3, 3.3, 4.7), GLUE, 2700, 130)


def blob():
    """The glue in the air. The fat end is the front (-y), a tail pulls behind it."""
    S.sculpt(S.join(S.ball((0, -.5, 0), (.62, .7, .58)), S.path([(0, -.1, 0), (.03, .7, .05), (-.02, 1.35, .02), (.02, 1.8, .06)], [.46, .24, .1, .05], .2), S.ball((.02, 1.82, .06), (.13, .15, .13)), k=.22), (-.8, -1.4, -.75), (.8, 2.1, .75), GLUE, 420, 60)


def lump():
    """Around a foot or a paw: it has climbed up, and hangs in folds."""
    parts = [S.ball((0, 0, .22), (1.05, 1.05, .42)), S.ball((0, 0, .55), (.74, .74, .62))]
    for i, (a, h, r) in enumerate(((10, 1.0, .2), (70, .78, .16), (128, 1.12, .22), (190, .84, .17), (250, 1.05, .2), (305, .72, .16))):
        c, s = cos(rad(a)), sin(rad(a))
        parts.append(S.path([(1.0 * c, 1.0 * s, .1), (.76 * c, .76 * s, .5), (.62 * c, .62 * s, h)], [r * 1.5, r, r * .7], .12))
    S.sculpt(lambda p, f=S.join(*parts, k=.24): np.maximum(f(p), -p[:, 2]), (-1.5, -1.5, -.05), (1.5, 1.5, 1.5), GLUE, 560, 64)


MODELS = {"GearGlueBottle": bottle, "GearGluePuddle": puddle, "GearGlueDry": dry, "GearGlueCrown": crown, "GearGlueBlob": blob, "GearGlueLump": lump}

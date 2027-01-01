"""The glue bottle for the hand, and its glue: a blob that flies, the crown that stands up, the puddle wet and dry, and a lump on a foot.
Only the bottle is modelled five times too large. The glue is as large as it is for a puddle 9 studs wide."""
import numpy as np
import gluepool as P
from gearkit import *  # noqa: F403

GLUE, DRY, SHINE = "gglue:glue", "gglueD:dried", "gshine:shine"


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
# The rim is thick and nearly closed, the middle is thin and the floor shows through it. Both are cut from the same form, so they fit.


def pool(middle):
    S.sculpt(lambda p: P.skin(p), (-4.7, -4.8, -.05), (4.7, 4.8, .68), GLUE, 3200, 150, keep=lambda c: c[2] > .012)
    whole, kit.TRIS[:] = list(kit.TRIS), []
    for pts, ns, m, g in whole:                                                       # cut exactly along the line, corner by corner
        far = (P.inland(np.array([tuple(v) for v in pts])) - P.CUT) * (1 if middle else -1)
        loop = []
        for i in range(3):
            j = (i + 1) % 3
            if far[i] >= 0:
                loop.append((pts[i], ns[i]))
            if (far[i] >= 0) != (far[j] >= 0):
                t = float(far[i] / (far[i] - far[j]))
                loop.append((pts[i].lerp(pts[j], t), ns[i].lerp(ns[j], t).normalized()))
        for i in range(1, len(loop) - 1):
            a, b, c = loop[0], loop[i], loop[i + 1]
            if (b[0] - a[0]).cross(c[0] - a[0]).length > 1e-5:
                kit.TRIS.append(([a[0], b[0], c[0]], [a[1], b[1], c[1]], m, g))


def gleam(odd):
    """Light on the skin: narrow strips that follow the rim round every second finger, and the window where the rim is fattest."""
    q = np.random.default_rng(3 + odd)

    def on(i, turn, deep):
        """A place on the rim round finger i. turn: degrees from where it points, deep: how far inside the outline."""
        a, far, _ = P.FINGERS[i]
        c = np.array([sin(rad(a)) * far, -cos(rad(a)) * far])
        way = np.array([sin(rad(a + turn)), -cos(rad(a + turn))])
        lo, hi = 0., 2.2
        for _ in range(20):
            mid = (lo + hi) / 2
            lo, hi = (mid, hi) if P.inland((c + way * mid)[None])[0] > deep else (lo, mid)
        return c + way * lo

    def strip(i, t0, t1, deep, wide, n=12):
        rows = [[], [], []]
        for k in range(n + 1):
            u = k / n
            w = wide * sin(pi * u) ** .6 * (1 - .25 * u) + .004
            for row, s in zip(rows, (-1, 0, 1)):
                xy = on(i, t0 + (t1 - t0) * u, deep + s * w)
                row.append((*xy, P.top(xy[None])[0] + .016))
        grid(rows, SHINE, 80)
    for i in range(7):
        if i % 2 != odd:
            continue
        a = P.FINGERS[i][0]
        lean = 46 * sin(rad(300 - a))                                                # all of them look to the same lamp
        strip(i, lean - 46, lean + 32, .27, .075)
        strip(i, lean + 42, lean + 60, .27, .05, 5)
        strip(i, lean - 64, lean - 4, .80, .03, 9)
    i, mid = (0, 24) if odd else (4, -30)                                            # the window: four panes, bent round the rim
    for u0, u1 in ((-21, -1.5), (1.5, 19)):
        for v0, v1 in ((.17, .34), (.38, .57)):
            grid([[(*on(i, mid + u0 + (u1 - u0) * k / 3, v0 + (v1 - v0) * j / 2), 0) for k in range(4)] for j in (0, 1, 2)], SHINE, 80)
            last = kit.TRIS[-12:]
            for pts, *_ in last:
                for v in pts:
                    v.z = P.top(np.array([[v.x, v.y]]))[0] + .018
    q.random()
    for k, (pts, ns, m, g) in enumerate(kit.TRIS):                                    # every strip looks up, whichever way it ran
        if (pts[1] - pts[0]).cross(pts[2] - pts[0]).z < 0:
            kit.TRIS[k] = (pts[::-1], [-n if n.z < 0 else n for n in ns][::-1], m, g)


def air():
    """A large clear bubble, half out of the glue. 2 wide. What shines on it is a model of its own, because that is not as clear."""
    lathe([(1.0 * cos(pi / 2 * i / 7), .86 * sin(pi / 2 * i / 7)) for i in range(7)] + [(0, .86)], "gair:air", n=22, angle=85)


def airgleam():
    def dome(a, h, out=.012):
        r = (1 + out) * cos(rad(h))
        return (r * sin(rad(a)), -r * cos(rad(a)), .86 * (1 + out) * sin(rad(h)))

    def patch(a0, a1, h0, h1, na=3, nh=2, m=SHINE):
        grid([[dome(a0 + (a1 - a0) * i / na, h0 + (h1 - h0) * j / nh) for i in range(na + 1)] for j in range(nh + 1)], m, 80)
    for side_ in (0, 180):                                                           # seen from everywhere
        for a0, a1 in ((-62, -43), (-40, -22)):
            for h0, h1 in ((36, 46), (48.5, 60)):
                patch(side_ + a0, side_ + a1, h0, h1)
        n = 12
        grid([[dome(side_ + 20 + 78 * i / n, 20 + s * 3.2 * sin(pi * i / n) ** .7) for i in range(n + 1)] for s in (-1, 1)], SHINE, 80)
    ring = [(sin(2 * pi * i / 22), -cos(2 * pi * i / 22)) for i in range(22)]
    grid([[(x * r, y * r, z) for x, y in ring] for r, z in ((1.17, -.02), (1.09, .05), (1.01, .11), (.97, .06))], "gamber:glue", 80, True)      # glue climbs a little way up
    for x, y, z, r in ((.42, -.30, .26, .13), (-.20, .36, .22, .16), (.12, -.52, .16, .085), (-.5, -.1, .18, .07)):
        with at((x, y, z)):
            lathe([(r * sin(pi * i / 5), -r * cos(pi * i / 5)) for i in range(1, 5)], SHINE, n=8, angle=85)


def note():
    """A form, folded twice, that fell in: one long flap in the glue, a high peak, the last flap hangs over."""
    import paper
    places = [0, .16, .32, .46, .60, .72, .82, .92, 1]
    high = [.05, .17, .13, .02, .20, .42, .50, .30, .04]

    def surf(u, v):
        return ((u - .5) * 1.5, (v - .5) * 1.15 + .07 * u, float(np.interp(u, places, high)) * (1.12 - .35 * v) + .035 * np.sin(v * 5 + u * 4))
    sheet(surf, 12, 3, paper.FORM, None, 80, .03)


def strand():
    """One string, 4 long, from the top of its mound at the origin to what it holds at -y, where it clings with a wider end."""
    def cone(p):
        t = np.clip(-p[:, 1] / 4, 0, 1)
        r = .125 + .10 * np.maximum(0, 1 - t / .30) ** 1.5 + .26 * np.maximum(0, (t - .72) / .28) ** 2.2 + .045 * np.exp(-((t - .46) / .04) ** 2)
        return np.maximum(np.hypot(p[:, 0] + .05 * np.sin(t * 9), p[:, 2] + .05 * np.sin(t * 6)) - r, np.maximum(p[:, 1] - .12, -4 - p[:, 1])) * .8
    parts = [cone, S.path([(.30, -3.95, .06), (.17, -3.3, .03), (.03, -2.6, 0)], [.11, .05, .05], .1)]     # a second one that has come loose from it
    S.sculpt(S.join(*parts, k=.08), (-.6, -4.05, -.6), (.6, .2, .6), GLUE, 380, 130)


def mound():
    """What a string stands on: the puddle is pulled up into a point that leans to -y. 1 high."""
    def peak(p):
        z = np.clip(p[:, 2], 0, 1.1)
        r = .15 + .30 * np.exp(-z / .12) + .22 * np.exp(-z / .5)
        ang = np.arctan2(p[:, 0], -(p[:, 1] + .30 * z ** 1.5))
        r = r * (1 + .10 * np.sin(ang * 3 + 1) * np.exp(-z / .35))
        return np.maximum(np.hypot(p[:, 0], p[:, 1] + .30 * z ** 1.5) - r, p[:, 2] - 1.0) * .7
    S.sculpt(lambda p: np.maximum(peak(p), -p[:, 2]), (-1.1, -1.3, -.05), (1.1, 1.1, 1.1), GLUE, 320, 80, keep=lambda c: c[2] > .012)


def torn():
    """What is left when one has snapped: the foot, and a tail that curls and ends in a drop. 2 long."""
    S.sculpt(S.join(S.path([(0, .1, 0), (0, -.35, 0), (.05, -.9, .05), (.22, -1.4, .12), (.5, -1.66, .05), (.66, -1.5, -.12)], [.58, .30, .16, .11, .09, .08], .2), S.ball((.68, -1.42, -.2), (.17, .17, .2)),
                    S.path([(.55, .1, .1), (.3, -.4, .05), (.06, -.9, .05)], [.17, .08, .07], .1), k=.14), (-.8, -2, -.8), (1.1, .25, .8), GLUE, 380, 80)


def dry():
    """What is left: thin flakes, their rims curled up, dark in the gaps."""
    q = np.random.default_rng(5)
    seeds = np.array([(r * math.cos(t), r * math.sin(t)) for r, t in ((3.5 * math.sqrt(a), b * 6.283) for a, b in q.random((26, 2)))])

    def shape(p):
        x = p[:, :2] + .12 * np.column_stack([np.sin(p[:, 1] * 3.1), np.cos(p[:, 0] * 2.7)])
        far = np.sort(np.hypot(x[:, None, 0] - seeds[None, :, 0], x[:, None, 1] - seeds[None, :, 1]), 1)
        gap = (far[:, 1] - far[:, 0]) * .5
        inside_ = np.minimum(P.inland(p, .14), gap - .035)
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
    """Around a foot or a paw: a skirt that stands up out of the puddle, a sleeve that has climbed the leg, and folds between them."""
    def sleeve(p):
        z, a = np.clip(p[:, 2], 0, 3), np.arctan2(p[:, 1], p[:, 0])
        r = .72 + .80 * np.exp(-z / .28) + (.045 + .05 * np.exp(-z / .4)) * np.sin(a * 6 + .8 * np.sin(a * 2)) + .03 * np.sin(z * 5 + a)
        return np.maximum(np.hypot(p[:, 0], p[:, 1]) - r, z - 1.35 - .26 * np.sin(a * 3 + .6) - .10 * np.sin(a * 7)) * .7
    S.sculpt(lambda p: np.maximum(sleeve(p), -p[:, 2]), (-1.9, -1.9, -.05), (1.9, 1.9, 1.9), GLUE, 700, 84)


def blot():
    """A drop that has landed, 1 wide."""
    S.sculpt(lambda p: np.maximum(np.maximum(np.hypot(p[:, 0] * (1 + .06 * np.sin(p[:, 1] * 5)), p[:, 1]) - .5 + .9 * np.maximum(p[:, 2], 0) ** 2, p[:, 2] - .30 + .25 * (p[:, 0] ** 2 + p[:, 1] ** 2)), -p[:, 2]) * .8, (-.62, -.62, -.05), (.62, .62, .45), GLUE, 130, 44, keep=lambda c: c[2] > .012)


MODELS = {"GearGlueBlot": blot, "GearGlueBottle": bottle, "GearGluePuddle": lambda: pool(False), "GearGlueCore": lambda: pool(True), "GearGlueGleam": lambda: gleam(0), "GearGlueGleamB": lambda: gleam(1), "GearGlueBubble": air, "GearGlueBubbleGleam": airgleam,
          "GearGlueNote": note, "GearGlueString": strand, "GearGlueMound": mound, "GearGlueTorn": torn, "GearGlueDry": dry, "GearGlueCrown": crown, "GearGlueBlob": blob, "GearGlueLump": lump}

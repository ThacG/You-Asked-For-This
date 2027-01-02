"""The hundred-hit shift: a fountain pen and its cap, strokes of ink as high as a house, paper people in four poses of somebody who writes very
fast, a drop, and a receipt for all of it. A stroke stands across the y axis, its foot is the origin, it bulges to -x and swings over to +x. Only
pen and cap are modelled five times too large. Front -Y, Z up."""
import numpy as np
from gearkit import *  # noqa: F403

INK, RIM, PAPER, LINE, RIMP, GOLD, LACK, DEEP = (f"{n}:hits" for n in ("ghtI", "ghtE", "ghtP", "ghtL", "ghtW", "ghtG", "ghtK", "ghtD"))


def path(s):
    """The middle of a stroke, s from 0 at its foot to 1 at the last bristle. Gives the place, and the way outwards."""
    a = rad(262 - 222 * s)
    r = 4.5 + .5 * sin(pi * min(1, s * 1.4)) + 3.3 * max(0, s - .52) ** 1.5 * 2
    x, z = 2.2 + r * .92 * cos(a), 4.72 + r * 1.05 * sin(a)
    return Vector((x, 0, z))


def frame(s):
    e = .004
    go = (path(min(1, s + e)) - path(max(0, s - e))).normalized()
    return path(s), Vector((-go.z, 0, go.x))                                        # to the outside, that is away from the middle of the curve


def wide(s):
    return 3.1 * min(1, s / .30) ** .8 * (1 - .42 * max(0, s - .38) / .62) + .05


def deep(s):
    return 1.02 * min(1, s / .26) ** .9 * (1 - .84 * max(0, s - .30) / .70) + .03


def strand(v, a, b, share, m, steps=22, over=1.5, thin=1., sag=0., q=None):
    """One bristle mark from s = a to b, v from -.5 (inside) to .5. share: of the whole width."""
    rows = []
    for i in range(steps + 1):
        u = i / steps
        s = a + (b - a) * u
        p, out = frame(s)
        fine = min(1, (1 - u) * (b - a) * 9 + .02) * min(1, u * (b - a) * 14 + .05)        # both ends come to a point
        fan = 1 + .55 * max(0, s - .62)                                             # and the bristles spread
        c = p + out * (wide(s) * v * fan) + Vector((0, 0, -sag * u * u))
        w = wide(s) * share * over * .5 * fine * thin + .012
        d = (deep(s) * math.sqrt(max(.04, 1 - (1.86 * v) ** 2)) + .05) * fine * thin + .012
        if q is not None:
            c += out * .035 * sin(i * 1.3 + q) + Vector((0, .05 * sin(i * .9 + q * 2), 0))
        rows.append([tuple(c + out * w), (c.x, c.y - d, c.z), tuple(c - out * w), (c.x, c.y + d, c.z)])
    grid(rows, m, 38, True)


def stroke():
    q = np.random.default_rng(61)
    n = 19
    for i in range(n):
        v = -.5 + (i + .5) / n
        b = 1 - abs(q.normal(0, .085)) - .10 * abs(v + .1)
        if i % 5 == 2:
            b -= .16
        strand(v, .0 + .05 * q.uniform(), b, 1 / n, INK, 24, 2.3 if abs(v) < .4 else 1.9, q=q.uniform(0, 6))
    for v, a, b in ((.60, .16, .42), (.66, .30, .58), (-.61, .22, .40), (.57, .52, .83), (-.58, .60, .90), (.72, .36, .47)):       # single hairs beside it
        strand(v, a, b, .030, INK, 9, 1.5, .55)


def edge():
    """Its inner rim, which shines at the hit."""
    strand(-.565, .03, .86, .05, RIM, 26, 1.5, .9)
    for v, a, b in ((-.64, .12, .34), (-.68, .28, .52), (-.63, .50, .74), (-.74, .40, .50), (-.60, .74, .95)):
        strand(v, a, b, .022, RIM, 8, 1.5, .6)


def torn():
    """The same a moment later: the ink lets go of itself, holes and hanging threads."""
    q = np.random.default_rng(67)
    n = 17
    for i in range(n):
        v = -.5 + (i + .5) / n
        s = .02 + .05 * q.uniform()
        while s < .92:
            long = q.uniform(.10, .30) * (1.1 - .55 * s)
            e = min(.99, s + long)
            strand(v, s, e, 1 / n, INK, 6, q.uniform(1.0, 2.0), q.uniform(.45, .95), sag=q.uniform(.0, .25), q=q.uniform(0, 6))
            s = e + q.uniform(.008, .055) * (.6 + 1.6 * s)
    for k in range(15):                                                             # threads that run down, each with a drop at its end
        s, v = q.uniform(.16, .80), q.uniform(-.5, .35)
        p, out = frame(s)
        c = p + out * wide(s) * v
        h = min(c.z - .2, q.uniform(.7, 2.4))
        y = q.uniform(-.25, .25)
        with at((c.x, y, c.z - h)):
            lathe([(0, -.16), (.13, -.06), (.15, .05), (.07, .24), (.035, .5), (.04, h * .8), (.10, h)], INK, n=6, angle=70)


def drop():
    """A drop in flight, it comes from +y. One long."""
    with at((0, 0, 0), (-90, 0, 0)):
        lathe([(0, -.30), (.17, -.25), (.27, -.10), (.27, .04), (.19, .22), (.10, .42), (.04, .62), (0, .78)], INK, n=10, angle=80)


# Pen and cap. The nib points up, and the cap has the same origin, so that the pen is shut when both stand at the same place -------------------------
def pen():
    lathe([(0, -4.6), (.40, -4.58), (.56, -4.40), (.60, -4.1)], GOLD, n=28, angle=45)
    lathe([(.60, -4.1), (.70, -3.9), (.80, -2.6), (.86, -.8), (.86, .55)], LACK, n=28, angle=45)
    lathe([(.86, .55), (.93, .60), (.93, .78), (.86, .84)], GOLD, n=28, angle=40)
    lathe([(.86, .84), (.66, 1.0), (.58, 1.7), (.60, 2.25), (.52, 2.4)], LACK, n=28, angle=45)
    lathe([(.52, 2.4), (.56, 2.44), (.54, 2.56), (.46, 2.6)], GOLD, n=24, angle=40)
    rows = []                                                                       # the nib, a bent leaf
    for z, w, y in ((2.35, .42, -.34), (2.75, .52, -.32), (3.15, .55, -.27), (3.6, .40, -.20), (4.05, .20, -.13), (4.42, .05, -.08), (4.5, .015, -.07)):
        rows.append([(w * x, y + .24 * x * x * min(1, w * 2.2), z) for x in (-1, -.6, -.25, 0, .25, .6, 1)])
    grid(rows, GOLD, 50)
    grid([[(x, y + .05, z) for x, y, z in r[::-1]] for r in rows], GOLD, 50)
    with at((0, -.315, 3.0), (90, 0, 0)):
        cyl((0, 0, .0), .085, .04, DEEP, b=0, n=12)
    front([(-.014, 3.05), (.014, 3.05), (.008, 4.4), (-.008, 4.4)], -.335, -.05, DEEP, 0)
    lathe([(.34, 2.5), (.33, 3.0), (.20, 3.55), (.05, 3.95)], LACK, (0, .02, 0), n=14, angle=60)      # the feed under it


def cap():
    lathe([(.97, .86), (1.02, .92), (1.02, 1.28), (.97, 1.34)], GOLD, n=28, angle=40)
    lathe([(.97, 1.34), (.97, 3.6), (.90, 4.7), (.80, 5.0)], LACK, n=28, angle=45)
    lathe([(.80, 5.0), (.83, 5.05), (.80, 5.2), (.60, 5.38), (.30, 5.46), (0, 5.48)], GOLD, n=28, angle=45)
    lathe([(.97, .86), (.88, .86), (.88, 4.4), (0, 4.5)], DEEP, n=20, angle=60, inside=True)
    with at((0, -.92, 0)):                                                          # the clip
        side([(-.02, 4.95), (-.34, 4.9), (-.36, 4.6), (-.30, 2.3), (-.20, 1.95), (-.06, 1.9), (-.10, 2.15), (-.18, 2.4), (-.20, 4.5), (-.02, 4.6)], -.15, .15, GOLD, .04, 1)
        ball((0, -.17, 2.0), .17, GOLD, n=12)


# Paper people -------------------------------------------------------------------------------------------------------------------------------------
def bar(a, b, w0, w1, grow=0.):
    (ax, az), (bx, bz) = a, b
    long = math.hypot(bx - ax, bz - az) or 1
    ux, uz = (bx - ax) / long, (bz - az) / long
    ax, az, bx, bz = ax - ux * grow, az - uz * grow, bx + ux * grow, bz + uz * grow
    w0, w1 = w0 / 2 + grow, w1 / 2 + grow
    cut = .30                                                                       # corners off, or everybody looks like a box
    l = math.hypot(bx - ax, bz - az)
    pt = lambda along, off: (ax + ux * along - uz * off, az + uz * along + ux * off)
    k0, k1 = w0 * cut, w1 * cut
    return [pt(k0, w0), pt(0, w0 - k0), pt(0, -w0 + k0), pt(k0, -w0), pt(l - k1, -w1), pt(l, -w1 + k1), pt(l, w1 - k1), pt(l - k1, w1)]


def ring(c, r, n=18, a0=0., a1=360., sx=1.):
    return [(c[0] + r * sx * cos(rad(a0 + (a1 - a0) * i / n)), c[1] + r * sin(rad(a0 + (a1 - a0) * i / n))) for i in range(n if a1 - a0 >= 360 else n + 1)]


def person(j, lean=0., look=1):
    """A cut-out like in the picture: white rim, lines of ink, hatched paper, and the same from behind. look: 1 when it looks to +x."""
    layer = [0]

    def piece(pts, d, m=PAPER, line=.055):
        if line:
            front(grown(pts, line), -d + .02, d - .02, LINE, 0)
        front(pts, -d, d, m, 0)

    def grown(pts, g):
        cx, cz = sum(p[0] for p in pts) / len(pts), sum(p[1] for p in pts) / len(pts)
        out = []
        for i, p in enumerate(pts):
            a, b = pts[i - 1], pts[(i + 1) % len(pts)]
            n1, n2 = Vector((p[1] - a[1], a[0] - p[0])), Vector((b[1] - p[1], p[0] - b[0]))
            n1, n2 = n1.normalized() if n1.length > 1e-6 else n1, n2.normalized() if n2.length > 1e-6 else n2
            n = n1 + n2
            n = n / max(.35, n.length_squared / 2) if n.length > 1e-6 else Vector((p[0] - cx, p[1] - cz)).normalized()
            out.append((p[0] + n.x * g, p[1] + n.y * g))
        return out
    hip, chest, head = j["hip"], j["chest"], j["head"]
    rim = lambda pts: front(grown(pts, .20), -.045, .045, RIMP, 0)
    parts = []
    for limb, d in (("armB", .09), ("legB", .10), ("legA", .15)):
        a, b, c = j[limb]
        w = .92 if "leg" in limb else .74
        parts += [(bar(a, b, w + .10, w), d, PAPER), (bar(b, c, w, w - .04), d + .012, PAPER)]
        if "leg" in limb:
            foot = j.get(limb + "foot", look)
            z = c[1]
            parts.append(([(c[0] - .42 * foot, z - .16), (c[0] + .78 * foot, z - .16), (c[0] + .80 * foot, z + .06), (c[0] + .34 * foot, z + .30), (c[0] - .42 * foot, z + .30)][::foot], d + .024, LINE))
    parts.append((bar(hip, chest, 1.34, 1.72), .17, PAPER))
    a, b, c = j["armA"]
    arm = [(bar(a, b, .84, .78), .222, PAPER), (bar(b, c, .78, .70), .234, PAPER)]
    hands = [(ring(j["armB"][2], .34, 10), .115, PAPER), (ring(c, .36, 10), .246, PAPER)]
    helm = ring(head, .95)
    for pts, d, m in parts + arm + hands + [(helm, .20, PAPER)]:
        rim(pts)
    for pts, d, m in parts:
        piece(pts, d, m, .055 if m == PAPER else 0)
    mid = lambda u: (hip[0] + (chest[0] - hip[0]) * u, hip[1] + (chest[1] - hip[1]) * u)
    front(bar(mid(.0), mid(.10), 1.38, 1.42), -.182, .182, LINE, 0)                  # belt, tie, bag
    front(bar(mid(.52), mid(.96), .34, .18), -.182, .182, LINE, 0)
    if "pen" in j:                                                                  # it is held by the far hand or by the near one, in front of everything
        p, e, d = j["pen"]
        ux, uz = e[0] - p[0], e[1] - p[1]
        on = lambda t: (p[0] + ux * t, p[1] + uz * t)
        for pts in (bar(p, on(.62), .34, .36), bar(on(.62), on(.72), .36, .20)):
            rim(pts), front(pts, -d, d, LINE, 0)
        tip = [on(.72), e]
        long = math.hypot(ux, uz)
        sx, sz = -uz / long * .17, ux / long * .17
        nib = [(tip[0][0] + sx, tip[0][1] + sz), (tip[0][0] - sx, tip[0][1] - sz), (on(.84)[0] - sx * 1.15, on(.84)[1] - sz * 1.15), e, (on(.84)[0] + sx * 1.15, on(.84)[1] + sz * 1.15)]
        rim(nib), piece(nib, d + .004, PAPER, .05)
        front(bar(on(.10), on(.13), .42, .42), -d - .006, d + .006, PAPER, 0)
    piece(helm, .20, PAPER)
    f = look
    visor = [(head[0] + f * x, head[1] + z) for x, z in ((.18, .62), (.50, .70), (.86, .36), (.92, -.05), (.76, -.44), (.40, -.62), (.14, -.40), (.05, .10))]
    front(visor[::-1] if f > 0 else visor, -.212, .212, LINE, 0)
    glint = [(head[0] + f * x, head[1] + z) for x, z in ((.44, .46), (.62, .42), (.74, .12), (.62, .16))]
    front(glint[::-1] if f > 0 else glint, -.222, .222, PAPER, 0)
    piece(ring((head[0] - f * .30, head[1] - .08), .24, 10), .222, PAPER, .05)       # the ear of the helmet
    for pts, d, m in arm + hands[1:]:
        piece(pts, d, m)
    piece(hands[0][0], hands[0][1], PAPER)


LUNGE = dict(hip=(-.2, 1.75), chest=(.45, 3.25), head=(.95, 4.45), armB=((.1, 3.3), (-.9, 3.0), (-1.55, 2.35)), armA=((.75, 3.3), (1.65, 3.55), (2.5, 3.9)), pen=((1.7, 3.55), (4.6, 4.75), .20), legB=((-.55, 1.7), (-1.5, 1.15), (-2.25, .25)), legA=((.2, 1.6), (1.35, 1.35), (1.45, .2)))
SWEEP = dict(hip=(.1, 1.6), chest=(-.35, 3.05), head=(.0, 4.3), armB=((-.6, 3.2), (-1.5, 2.75), (-2.15, 2.0)), armA=((.15, 3.2), (-.85, 2.7), (-1.75, 2.35)), pen=((-1.3, 2.5), (-3.9, 1.35), .20), legB=((-.3, 1.5), (-1.45, 1.15), (-1.75, .2)), legA=((.5, 1.5), (1.55, 1.05), (2.15, .2)))
RAISE = dict(hip=(0, 1.95), chest=(.0, 3.6), head=(.35, 4.75), armB=((-.55, 3.6), (-1.0, 4.5), (-.35, 5.35)), armA=((.65, 3.6), (1.35, 4.45), (.95, 5.45)), pen=((.35, 5.2), (-1.9, 7.1), .20), legB=((-.35, 1.9), (-.95, 1.1), (-1.25, .2)), legA=((.4, 1.9), (1.1, 1.2), (.95, .2)))
KNEEL = dict(hip=(-.3, 1.25), chest=(.15, 2.75), head=(.6, 3.95), armB=((-.3, 2.8), (-1.15, 2.35), (-.9, 1.55)), armA=((.5, 2.8), (1.3, 2.2), (2.15, 2.15)), pen=((1.5, 2.15), (4.3, 1.35), .20), legB=((-.5, 1.2), (-.9, .30), (-2.1, .22)), legA=((.1, 1.15), (1.25, 1.3), (1.3, .2)))


def receipt():
    """A receipt for a hundred. 1.5 wide, 4 long, both ends curl."""
    def surf(u, v):
        z = 2. - 4 * v
        y = .55 * max(0, (v - .72) / .28) ** 2 * 1.6 - .5 * max(0, (.16 - v) / .16) ** 2 + .10 * sin(v * 9)
        cut = .07 if (round(u * 10) % 2) else 0
        return (-.75 + 1.5 * u, y, z + (cut if v <= 0 else -cut if v >= 1 else 0))
    sheet(surf, 10, 16, "ghtR:hits", "ghtR:hits", thick=.035)
    with at((0, -.03, .78), (90, 0, 0)):
        letters("100", (0, 0, 0), .80, LINE, .09, bevel=0, mirror=False)


MODELS = {"GearHitsStroke": stroke, "GearHitsTorn": torn, "GearHitsEdge": edge, "GearHitsDrop": drop, "GearHitsPen": pen, "GearHitsCap": cap, "GearHitsReceipt": receipt,
          "GearHitsManA": lambda: person(LUNGE), "GearHitsManB": lambda: person(SWEEP), "GearHitsManC": lambda: person(RAISE, look=1), "GearHitsManD": lambda: person(KNEEL)}

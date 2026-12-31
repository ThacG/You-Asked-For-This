"""Shared pieces of the castle: dressed stones, tiled roofs, timber, banners, ivy. Studs, Z up, front -Y."""
from town import *  # noqa: F403
import kit
import math
import paints  # noqa: F401

STONES = ["kstone:sett"] * 4 + ["kstoneB:sett"] * 2 + ["kstoneC:sett"] * 2 + ["kstoneW:sett", "kstoneS:sett"]
MORTAR, DARK = "kmortar:sett", "kstoneB:sett"
WOOD, WOODD, WOODL = "kwood:beam", "kwoodD:beam", "kwoodL:planks"
SLATES = ["kslate:slate"] * 4 + ["kslateD:slate", "kslateL:slate"]
IRON, IRONL = "kiron:ironwork", "kironL:ironwork"
RED, GOLD, BLUE = "kred:cloth", "kgold:cloth", "kblue:paintwood"
FIRE = "g_warm"
GREEN = ["tleaf:foliage", "tleafD:foliage", "tleaf:foliage", "tleafL:foliage"]
pick = rnd.choice


FINE = [False]                                              # True while a model takes its stones and beams from the patches


def cell(m):
    """The part of a patch for one stone or one beam of this colour: patch, left, foot, width, height."""
    colour, _, kind = m.partition(":")
    P = paints.patches
    if kind == "sett":
        i = pick(P.STONE[colour])
        return "p_stones", i % 4 / 4, i // 4 / 3, 1 / 4, 1 / 3
    return "p_beam", 0, P.BEAM[colour] / 3, 1, 1 / 3


def dress(pts, m, uvs=None, spot=None):
    """Four corners that show a dressed stone or a beam. Grain and courses follow the longer side."""
    name, u0, v0, w, h = spot or cell(m)
    a, b = (Vector(pts[1]) - Vector(pts[0])).length, (Vector(pts[2]) - Vector(pts[1])).length
    if not uvs:
        uvs = WHOLE if a >= b else [(0, 1), (0, 0), (1, 0), (1, 1)]
        if name == "p_beam":                                # as much of the beam as this one is long
            part = min(1, max(a, b) / 22.6)
            at_ = u(0, 1 - part)
            uvs = [(at_ + k * part, v) for k, v in uvs]
    sharp(pts, [(u0 + k * w, v0 + v * h) for k, v in uvs], name)


def patched(m, *sizes):
    colour, _, kind = m.partition(":")
    return FINE[0] and (kind == "sett" and colour in paints.patches.STONE and max(sizes) < 11 or kind in ("beam", "planks") and colour in paints.patches.BEAM)


def block(x, y, z, w, d, h, m, b=0, rot=(0, 0, 0)):
    if not (b and min(w, d, h) > .72) and patched(m, w, d, h):
        with at((x, y, z), rot):
            X, Y, Z = w / 2, d / 2, h / 2
            for pts in ([(-X, -Y, -Z), (X, -Y, -Z), (X, -Y, Z), (-X, -Y, Z)], [(X, -Y, -Z), (X, Y, -Z), (X, Y, Z), (X, -Y, Z)], [(X, Y, -Z), (-X, Y, -Z), (-X, Y, Z), (X, Y, Z)],
                        [(-X, Y, -Z), (-X, -Y, -Z), (-X, -Y, Z), (-X, Y, Z)], [(-X, -Y, Z), (X, -Y, Z), (X, Y, Z), (-X, Y, Z)], [(-X, Y, -Z), (X, Y, -Z), (X, -Y, -Z), (-X, -Y, -Z)]):
                dress(pts, m)
        return
    box((x, y, z), (w, d, h), m, b if min(w, d, h) > .72 else 0, rot, seg=1)     # a thin bevel is never seen


def bracket(x, y, z, w, d, h, m):
    """A block under a ledge and against a wall: no top and no back."""
    a, b, f, r, lo, hi = x - w / 2, x + w / 2, y - d / 2, y + d / 2, z - h / 2, z + h / 2
    for pts in ([(a, f, lo), (b, f, lo), (b, f, hi), (a, f, hi)], [(b, f, lo), (b, r, lo), (b, r, hi), (b, f, hi)], [(a, r, lo), (a, f, lo), (a, f, hi), (a, r, hi)],
                [(a, r, lo), (b, r, lo), (b, f, lo), (a, f, lo)]):
        quadface(pts, m)


def quadface(pts, m):
    if patched(m, 0) and len(pts) == 4:
        return dress(pts, m)
    bm = bmesh.new()
    bm.faces.new([bm.verts.new(p) for p in pts])
    emit(bm, m, 30, flat=True)


SHOWN = []                                                  # every face that shows a painted patch: its name, its corners and what they show


def sharp(pts, uvs, name):
    """Four corners, counter-clockwise from the side one sees, that show this part of a patch. uvs run from 0 to 1, right and up."""
    M = STACK[-1]
    SHOWN.append((name, [[p.x, p.z, -p.y] for p in (M @ Vector(q) for q in pts)], [list(map(float, c)) for c in uvs]))
    quadface(pts, "kstone:" + name)


WHOLE = [(0, 0), (1, 0), (1, 1), (0, 1)]


def tiled(x0, x1, z0, z1, name, y=0., holes=(), way="wall", back=False):
    """A plane that repeats a patch. wall: x and z at depth y, looks to -Y. floor: x and y at height y, looks up. ceil: the same, looks down."""
    _, _, w, h = paints.patches.SHEET[name]
    if back:                                                # boards that run along the other axis
        w, h = h, w

    def cuts(a, b, step, more=()):
        lines = [a, b] + [k * step for k in range(math.floor(a / step), math.ceil(b / step) + 1)] + list(more)
        return sorted({round(v, 4) for v in lines if a <= v <= b})
    zs = cuts(z0, z1, h, [v for H in holes for v in H[2:]])
    for a, b in zip(zs, zs[1:]):
        spans = [(x0, x1)]
        for l, r, lo, hi in holes:
            if lo < b - .001 and hi > a + .001:
                spans = [s for p, q in spans for s in ((p, min(q, l)), (max(p, r), q)) if s[1] - s[0] > .001]
        for l, r in spans:
            xs = cuts(l, r, w)
            for p, q in zip(xs, xs[1:]):
                u0, v0 = math.floor((p + q) / 2 / w) * w, math.floor((a + b) / 2 / h) * h
                corner = [(p, a), (q, a), (q, b), (p, b)]
                uv = [((x - u0) / w, (z - v0) / h) for x, z in corner]
                if back:
                    uv = [(v, 1 - k) for k, v in uv]
                pts = [(x, y, z) if way == "wall" else (x, z, y) for x, z in corner]
                if way == "ceil":
                    pts, uv = pts[::-1], uv[::-1]
                    uv = [(1 - k, v) for k, v in uv]
                sharp(pts, uv, name)


def knob(x, y, z, r, m="kgold:coat"):
    """A cut knob for the end of a pole, a sword or a crown. z is its foot."""
    lathe([(0, 0), (r, r), (0, 2 * r)], m, (x, y, z), n=6)


def hanging(x, z, w, h, y=0., n=6, pole=True, deep=.3):
    """A banner of cloth in folds, on the wall plane y. The painted one is 6.4 wide and 23 high, with a tail that is cut in."""
    fold = lambda t: y - deep * (.55 + .45 * math.sin(t * pi * 6))
    top = lambda t: fold(t) if deep else y
    xs = [i / (n * 2) for i in range(n * 2 + 1)]
    foot = lambda t: max(0, (6.6 - abs(t - .5) * 6.4 * 2.06) / 23)
    for a, b in zip(xs, xs[1:]):
        uv = [(a, foot(a)), (b, foot(b)), (b, 1), (a, 1)]
        sharp([(x + (u_ - .5) * w, (top if v == 1 else fold)(u_), z - h + v * h) for u_, v in uv], uv, "p_banner")
    if pole:
        bar((x - w * .6, y - .25, z), (x + w * .6, y - .25, z), .35, WOODD)
        for s in (-1, 1):
            knob(x + s * w * .62, y - .25, z - .36, .36)
            block(x + s * w * .55, y - .05, z, .3, .6, .3, IRON)


def niche(x, z, w=2.6, h=5., deep=1., slope=.5):
    """A window seen from inside the room: leaded glass at the back of a deep niche with a slanting sill and arch stones around it. The
    wall plane is y=0 and looks to -Y. The wall needs a hole of w x h for it."""
    a, b = w / 2, w / 2 - .12
    lo, hi = z + slope, z + h
    front = [(x - a, 0, z), (x + a, 0, z), (x + a, 0, hi), (x - a, 0, hi)]
    rear = [(x - b, deep, lo), (x + b, deep, lo), (x + b, deep, hi - .1), (x - b, deep, hi - .1)]
    sharp(rear, WHOLE, "p_pane")
    for i in range(4):
        j = (i + 1) % 4
        sharp([front[i], front[j], rear[j], rear[i]], [(1, 1), (0, 1), (0, 0), (1, 0)], "p_reveal")
    with at((x, 0, 0)):
        voussoirs(w, hi - w / 2, w / 2, .62, .55, 5)
        for s in (-1, 1):
            dressed(s * (w / 2 + .32), 0, z + (h - w / 2) / 2, .66, h - w / 2 - .06, .32)
        block(0, -.28, z - .22, w + 1.7, .9, .44, "kstoneC:sett")


def stone(x0, x1, z0, z1, m=None, out=.3, ch=.24, gap=.1, back=.1):
    """One dressed stone on a wall that lies in the XZ plane at y=0, looking to -Y. Ten triangles, its back is in the wall."""
    x0, x1, z0, z1 = x0 + gap, x1 - gap, z0 + gap, z1 - gap
    if x1 - x0 < .1 or z1 - z0 < .1:
        return
    m = m or pick(STONES)
    c = min(ch, (x1 - x0) * .3, (z1 - z0) * .3)
    y = -out + u(-.05, .05)
    a = [(x0, back, z0), (x1, back, z0), (x1, back, z1), (x0, back, z1)]
    f = [(x0 + c, y, z0 + c), (x1 - c, y, z0 + c), (x1 - c, y, z1 - c), (x0 + c, y, z1 - c)]
    if patched(m, 0):
        raised(a, f, m)
        return
    bm = bmesh.new()
    A, F = [bm.verts.new(p) for p in a], [bm.verts.new(p) for p in f]
    bm.faces.new(F)
    for i in range(4):
        j = (i + 1) % 4
        bm.faces.new((A[i], A[j], F[j], F[i]))
    emit(bm, m, 20, flat=True)


def raised(a, f, m):
    """A stone with slanting edges, from its foot a to its face f."""
    spot = cell(m)
    turned = (Vector(f[1]) - Vector(f[0])).length < (Vector(f[2]) - Vector(f[1])).length
    out, mid = [(0, 0), (1, 0), (1, 1), (0, 1)], [(.045, .1), (.955, .1), (.955, .9), (.045, .9)]
    if turned:
        out, mid = out[1:] + out[:1], mid[1:] + mid[:1]
    dress(f, m, mid, spot)
    for i in range(4):
        j = (i + 1) % 4
        dress([a[i], a[j], f[j], f[i]], m, [out[i], out[j], mid[j], mid[i]], spot)


def prism(pts, y, m, ch=.14, back=.2):
    """A four-cornered stone standing out of the wall plane: pts in XZ counter-clockwise, front at y. Ten triangles."""
    cx, cz = sum(p[0] for p in pts) / len(pts), sum(p[1] for p in pts) / len(pts)
    foot, face_ = [(x, back, z) for x, z in pts], [(x + (ch if x < cx else -ch), y, z + (ch if z < cz else -ch)) for x, z in pts]
    if m.endswith(":sett") and patched(m, 0):
        raised(foot, face_, m)
        return
    bm = bmesh.new()
    A = [bm.verts.new(p) for p in foot]
    F = [bm.verts.new(p) for p in face_]
    bm.faces.new(F)
    for i in range(len(pts)):
        j = (i + 1) % len(pts)
        bm.faces.new((A[i], A[j], F[j], F[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, m, 20, flat=True)


def dressed(x, y, z, w, h, out=.4, m="kstoneC:sett", ch=.14):
    """A single cut stone on the wall plane y, centred on x and z."""
    prism([(x - w / 2, z - h / 2), (x + w / 2, z - h / 2), (x + w / 2, z + h / 2), (x - w / 2, z + h / 2)], y - out, m, ch, y + .2)


def courses(x0, x1, z0, z1, h=2.6, w=4.6, holes=(), core=1.0, coreM=MORTAR, out=.3, stones=STONES, top=None, skin=False):
    """A wall face at y=0: a core behind it, or only a skin of mortar, and rows of stones on it. holes are (x0, x1, z0, z1). top(x) may cap the height."""
    zs = sorted({z0, z1, *[v for H in holes for v in H[2:] if z0 < v < z1]})
    rows = []
    for a, b in zip(zs, zs[1:]):
        n = max(1, round((b - a) / h))
        rows += [(a + (b - a) * i / n, a + (b - a) * (i + 1) / n) for i in range(n)]
    for i, (a, b) in enumerate(rows):
        spans = [(x0, x1)]
        for hx0, hx1, hz0, hz1 in holes:
            if hz0 < b - .01 and hz1 > a + .01:
                spans = [s for l, r in spans for s in ((l, min(r, hx0)), (max(l, hx1), r)) if s[1] - s[0] > .05]
        for l, r in spans:
            if skin:
                sharp([(l, 0, a), (r, 0, a), (r, 0, b), (l, 0, b)], WHOLE, "p_mortar")
            elif core and not top:
                block((l + r) / 2, core / 2, (a + b) / 2, r - l, core, b - a, coreM)
            x = l
            first = w * (.5 if i % 2 else 1) * u(.8, 1.15)
            while x < r - .05:
                e = x + (first if x == l else w * u(.75, 1.3))
                if r - e < w * .4:
                    e = r
                if not top or b <= top((x + e) / 2):
                    if core and top:
                        block((x + e) / 2, core / 2, (a + b) / 2, e - x, core, b - a, coreM)
                    # weathering: green stones low down, where the wall stays damp
                    stone(x, e, a, b, "kstoneG:sett" if a < 6 and rnd.random() < (.45 if a < 3 else .2) else pick(stones), out)
                x = e


class face(at):
    """The wall of a box that stands at (0, cy) with width w and depth d: 0 front, 1 right, 2 back, 3 left. Inside is +y."""
    def __init__(self, side, w, d, cy=0.):
        super().__init__(((0, cy - d / 2, 0), (w / 2, cy, 0), (0, cy + d / 2, 0), (-w / 2, cy, 0))[side], (0, 0, 90 * side))


def quoins(x, y, z0, z1, sx, sy, h=2.6, long=3.6, short=2.2, out=.45):
    """Corner stones, long and short in turn, on the corner (x, y) that looks towards (sx, sy)."""
    n = max(1, round((z1 - z0) / h))
    h = (z1 - z0) / n
    for i in range(n):
        a, b = (long, short) if i % 2 else (short, long)
        block(x + sx * (out - a / 2), y + sy * (out - b / 2), z0 + (i + .5) * h, a, b, h - .18, "kstoneC:sett")


def ring(r, z0, z1, h=2.6, w=4.2, out=.3, holes=(), arc=360, start=0, stones=STONES, cx=0, cy=0, core=True):
    """Stones around a round tower. holes are (angle, half angle, z0, z1) with angles from the front."""
    n = max(1, round((z1 - z0) / h))
    h = (z1 - z0) / n
    k = max(8, round(2 * pi * r * arc / 360 / w))
    if core:
        lathe([(r - .12, z0), (r - .12, z1)], MORTAR, (cx, cy, 0), n=max(16, k * 2))
    for i in range(n):
        za, zb = z0 + i * h, z0 + (i + 1) * h
        for j in range(k):
            a = start + (j + (.5 if i % 2 else 0)) * arc / k
            if any(abs((a - ha + 180) % 360 - 180) < hw + 180 / k * .4 and hz0 < zb and hz1 > za for ha, hw, hz0, hz1 in holes):
                continue
            half = r * math.tan(rad(arc / k / 2))
            with at((cx, cy, 0), (0, 0, a)):
                with at((0, -r, 0)):
                    stone(-half, half, za, zb, pick(stones), out, back=.14)


def merlon(x, y, z, w, d, h, rot=0):
    with at((x, y, z), (0, 0, rot)):
        block(0, 0, h * .42, w, d, h * .84, pick(STONES))
        block(0, 0, h * .91, w + .3, d + .3, h * .18, "kstoneC:sett", .18)


def arch_pts(w, z0, spring, rise, n=8):
    """Outline of an arched opening in XZ, counter-clockwise."""
    return [(-w / 2, z0), (w / 2, z0)] + [(w / 2 * cos(pi * i / n), spring + rise * sin(pi * i / n)) for i in range(n + 1)]


def voussoirs(w, spring, rise, t=1.4, d=.9, n=9, y=0.):
    """The arch stones over an opening, on the wall plane y."""
    for i in range(n):
        a0, a1 = pi * i / n, pi * (i + 1) / n
        g = .018 * 9 / n
        pts = [((w / 2 + k) * cos(a), spring + (rise + k) * sin(a)) for a, k in ((a0 + g, 0), (a0 + g, t), (a1 - g, t), (a1 - g, 0))]
        prism(pts, y + .2 - d, "kstoneC:sett" if i % 2 else "kstone:sett", .12, y + .25)


def window(x, z, w=2.2, h=4.2, trim="kstoneC:sett", y=0., sill=True, bars=True, dim=False, leaded=False):
    """An arched window that glows, on the wall plane y."""
    with at((x, y, 0)):
        if leaded:
            sharp([(-w / 2, -.38, z), (w / 2, -.38, z), (w / 2, -.38, z + h), (-w / 2, -.38, z + h)], WHOLE, "p_pane")
        elif dim:
            plate(arch_pts(w, z, z + h - w / 2, w / 2, 6), .12, "ksoot:coat", (0, -.37, 0), (90, 0, 0), 0)
            plate(arch_pts(w * .5, z + .25, z + h * .46, w * .25, 4), .1, FIRE, (0, -.48, 0), (90, 0, 0), 0)
        else:
            plate(arch_pts(w, z, z + h - w / 2, w / 2, 6), .12, FIRE, (0, -.37, 0), (90, 0, 0), 0)
        for s in (-1, 1):
            dressed(s * (w / 2 + .3), 0, z + (h - w / 2) / 2, .6, h - w / 2, .66, trim)
        with at((0, -.3, 0)):
            voussoirs(w, z + h - w / 2, w / 2, .6, .75, 5)
        if sill:
            block(0, -.45, z - .25, w + 1.7, 1.1, .5, trim)
        if bars:
            block(0, -.5, z + h * .45, .18, .12, h * .9, WOODD)
            block(0, -.51, z + h * .45, w, .12, .18, WOODD)


def slit(x, z, h=3.6, y=0.):
    block(x, y - .28, z + h / 2, .7, .3, h, "ksoot:coat")
    for s in (-1, 1):
        dressed(x + s * .65, y, z + h / 2, .6, h + .4, .55)
    dressed(x, y, z + h + .35, 2.1, .5, .62)


def tiles(a, b, c, d, rows, width=2.6, thick=.3, m=SLATES, back=True):
    """A roof slope from the eave a-b up to the ridge d-c (a, b, c, d around it, seen from outside). Tiles in rows over a deck."""
    a, b, c, d = map(Vector, (a, b, c, d))
    up = (b - a).cross(d - a).normalized()
    if back:
        loft([[a, b, c, d], [a - up * .45, b - up * .45, c - up * .45, d - up * .45]], WOODD, 20)
    for i in range(rows):
        t0, t1 = i / rows, (i + 1) / rows + .04
        l0, r0 = a.lerp(d, t0), b.lerp(c, t0)
        l1, r1 = a.lerp(d, min(t1, 1)), b.lerp(c, min(t1, 1))
        n = max(1, round((r0 - l0).length / width))
        cuts = [0] + [(k - (.5 if i % 2 else 0)) / n for k in range(1, n + (1 if i % 2 else 0))] + [1]
        for s0, s1 in zip(cuts, cuts[1:]):
            g = .06 / max((r0 - l0).length, 1)
            p0, p1 = l0.lerp(r0, s0 + g), l0.lerp(r0, s1 - g)
            q0, q1 = l1.lerp(r1, s0 + g), l1.lerp(r1, s1 - g)
            lift = up * (thick + u(-.03, .05))
            v = [p0 + lift, p1 + lift, q1 + up * .05, q0 + up * .05]
            tag = pick(m)
            quadface(v, tag)
            quadface([p0, p1, v[1], v[0]], tag)
            quadface([p1, q1, v[2], v[1]], tag)
            quadface([q0, p0, v[0], v[3]], tag)


def gable_roof(w, d, z0, z1, rows=7, cy=0., width=2.6, along="y", over=0.):
    """Two tiled slopes. w is across the slopes, d along the ridge. along says where the ridge runs."""
    with at((0, cy, 0), (0, 0, 0 if along == "y" else 90)):
        h = d / 2
        tiles((-w / 2, h, z0), (-w / 2, -h, z0), (0, -h, z1), (0, h, z1), rows, width)
        tiles((w / 2, -h, z0), (w / 2, h, z0), (0, h, z1), (0, -h, z1), rows, width)
        n = max(2, round(d / 3.4))
        for i in range(n):
            block(0, -h + (i + .5) * d / n, z1 + .1, 1.0, d / n - .12, .6, "kslateD:slate")
        for s in (-1, 1):                                   # barge boards
            for e in (-1, 1):
                bar((s * w / 2, e * h, z0 - .15), (0, e * h, z1 - .15), .55, WOOD, .8)


def plankfill(x0, x1, z0, z1, y=0., d=.4, step=1.3, m=WOODL, top=None, vertical=True):
    n = max(1, round((x1 - x0) / step))
    for i in range(n):
        a, b = x0 + (x1 - x0) * i / n, x0 + (x1 - x0) * (i + 1) / n
        t = min(z1, top((a + b) / 2)) if top else z1
        if t > z0 + .1:
            block((a + b) / 2, y, (z0 + t) / 2, b - a - .08, d + u(-.06, .06), t - z0, m, .08)


def banner(x, z, w, h, y=0., pole=True):
    """A hanging banner, red with a gold edge and a gold stripe, with a swallow tail. z is its top."""
    def cut(x0, x1, m, depth):
        pts = [(x0, z - h + abs(x0) * -2.2 + w * 1.1), (x0, z), (x1, z), (x1, z - h + abs(x1) * -2.2 + w * 1.1)]
        if x0 < 0 < x1:
            pts.append((0, z - h + w * 1.1))
        plate([(a + x, b) for a, b in pts], depth, m, (0, y + depth / 2 - .11, 0), (90, 0, 0), 0)
    cut(-w / 2, w / 2, GOLD, .22)
    cut(-w * .36, 0, RED, .34)
    cut(0, w * .36, RED, .34)
    cut(-w * .09, w * .09, GOLD, .4)
    if pole:
        bar((x - w * .72, y - .25, z), (x + w * .72, y - .25, z), .35, WOODD)
        for s in (-1, 1):
            ico((x + s * w * .75, y - .25, z), .32, "kgold:coat", 1)
            block(x + s * w * .6, y - .05, z, .3, .6, .3, IRON)


def leaf(p, n, s, m):
    q = Vector(n).to_track_quat("X", "Z").to_matrix().to_4x4()
    STACK.append(STACK[-1] @ Matrix.Translation(p) @ q @ Euler((rnd.uniform(0, 6.3), 0, 0)).to_matrix().to_4x4())
    bm = bmesh.new()
    v = [bm.verts.new(c) for c in ((0, -.55 * s, 0), (.35 * s, 0, -.6 * s), (0, .55 * s, 0), (-.05, 0, .7 * s), (.45 * s, 0, 0))]
    for i in range(4):
        bm.faces.new((v[i], v[(i + 1) % 4], v[4]))
    emit(bm, m, 40)
    STACK.pop()


def ivy(x, z0, z1, y=0., n=40, spread=1.6, s=.75):
    """Ivy that climbs the wall plane y from z0 to z1."""
    pts = [(x + math.sin(i * 1.7 + x) * spread * .35, y - .3, z0 + (z1 - z0) * i / 6) for i in range(7)]
    sweep(pts, .13, "tleafD:foliage", 3)
    for i in range(n):
        t = rnd.random() ** 1.15
        k = min(5, int(t * 6))
        a, b = Vector(pts[k]), Vector(pts[k + 1])
        p = a.lerp(b, t * 6 - k)
        leaf(p + Vector((u(-1, 1) * spread * (1 - t * .6), -u(0, .25), u(-.5, .5))), (u(-.4, .4), -1, u(-.3, .5)), s * u(.7, 1.25), pick(GREEN))


def tuft(x, y, s=1.):
    for i in range(5):
        a = i * 72 + u(-20, 20)
        leaf((x + cos(rad(a)) * .45 * s, y + sin(rad(a)) * .45 * s, .35 * s), (cos(rad(a)) * .4, sin(rad(a)) * .4, 1), .9 * s, pick(GREEN))


def rock(x, y, z, s, m=None, seed=0):
    with at((x, y, z), (u(-12, 12), u(-12, 12), u(0, 90))):
        block(0, 0, 0, s, s * u(.7, 1), s * u(.55, .75), m or pick(STONES), s * .14 if s > 1.8 else 0)


def flame(x, y, z, s=1.):
    for dx, dz, r, h in [(0, 0, .55, 1.9), (-.38, -.1, .35, 1.2), (.35, -.05, .4, 1.4)]:
        lathe([(0, 0), (r * s, .35 * h * s), (r * .6 * s, .65 * h * s), (0, h * s)], FIRE, (x + dx * s, y, z + dz * s), n=6)


def brazier_bowl(x, y, z, s=1., n=10):
    lathe([(0, 0), (.45, .05), (1.0, .8), (1.15, 1.25), (.9, 1.25), (0, .9)], IRON, (x, y, z), n=n, scale=s)
    flame(x, y, z + 1.0 * s, s)


def barrel(x, y, z, r=1.5, h=3.4):
    """Staves with four iron hoops that stand out a little."""
    prof, mats = [(0, 0)], []

    def radius(t):
        return r * (.84 + .16 * math.sin(pi * t))
    cuts = [(0, 0), (.09, 0), (.1, 1), (.2, 1), (.21, 0), (.5, 0), (.79, 0), (.8, 1), (.9, 1), (.91, 0), (1, 0)]
    for t, iron in cuts:
        prof.append((radius(t) + (.08 if iron else 0), h * t))
    prof += [(r * .72, h), (r * .72, h - .18), (0, h - .18)]
    mats = [WOODD] + [IRON if cuts[i][1] or cuts[i + 1][1] else WOOD for i in range(len(cuts) - 1)] + [WOOD, WOODD, WOODL]
    lathe(prof, mats, (x, y, z), n=10)


def crate(x, y, z, s=2.8, turn=0):
    with at((x, y, z), (0, 0, turn)):
        block(0, 0, s / 2, s * .92, s * .92, s * .94, WOODL)
        for sx in (-1, 1):
            for sy in (-1, 1):
                block(sx * s * .43, sy * s * .43, s / 2, s * .16, s * .16, s, WOOD)
        for zz in (s * .08, s * .92):
            for e in (-1, 1):
                block(0, e * s * .44, zz, s * .7, s * .13, s * .14, WOOD)
                block(e * s * .44, 0, zz, s * .13, s * .7, s * .14, WOOD)
        for e in (-1, 1):
            bar((-s * .36, e * s * .47, s * .18), (s * .36, e * s * .47, s * .82), s * .1, WOOD)


def wheel(x, y, z, r, t=.6, spokes=8):
    """A cart wheel in the YZ plane, on an axle along X."""
    with at((x, y, z), (0, 90, 0)):
        lathe([(r * .78, -t / 2), (r, -t / 2), (r, t / 2), (r * .78, t / 2), (r * .78, -t / 2)], WOOD, n=12)
        torus((0, 0, 0), r, .13, IRON, n=12, k=4)
        for i in range(spokes):
            a = i * 2 * pi / spokes
            bar((0, 0, 0), (r * .82 * cos(a), r * .82 * sin(a), 0), r * .13, WOODL.replace("planks", "beam"))
        cyl((0, 0, 0), r * .22, t * 1.6, WOODD, b=0, n=8)
        cyl((0, 0, 0), r * .08, t * 1.9, IRON, n=8, b=0)


def straw(x, y, z, sx, sy, sz, n=30, seed=1):
    """A heap of straw with stalks that stick out."""
    for dx, dy, k in ((0, 0, 1), (.35, -.2, .72), (-.4, .2, .68)):     # a flat floor, so nothing sinks into the ground
        lathe([(0, 0), (.9, 0), (1, .2), (.82, .6), (.45, .9), (0, 1)], "kstraw:straw", (x + dx * sx, y + dy * sy, z), n=9, scale=(sx * k, sy * k, sz * k * .97), angle=70)
    for i in range(n):
        a, h = u(0, 6.3), u(.05, .95)
        k = (1 - h * h) ** .5
        p = Vector((x + sx * k * cos(a) * .93, y + sy * k * sin(a) * .93, z + sz * h * .93))
        d = Vector((cos(a) * k + u(-.5, .5), sin(a) * k + u(-.5, .5), h + u(-.4, .4))).normalized()
        bar(p, p + d * u(.6, 1.1), .1, "kstraw:straw")


def moss(x, y, z, w, d=.6, n=10):
    """Cushions of moss that lie on a ledge or in the corner at the foot of a wall."""
    for i in range(n):
        s = u(.35, .75)
        leaf((x + u(-w / 2, w / 2), y + u(-d / 2, d / 2), z + u(0, .15)), (u(-.25, .25), u(-.25, .25), 1), s, pick(["kmoss:foliage", "kmoss:foliage", "tleafD:foliage"]))

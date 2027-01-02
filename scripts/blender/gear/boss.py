"""The inflatable boss. He is put together from pieces, because every one of them swells at its own time: the body with its legs, the head, one
arm for both sides, the tie, the tape and the plug on its strap. Beside them the folded pack for the hand, and what is left after the bang: a
rag, the moustache, and the limp head with a sleeve. 15 studs high when he is full. Only the pack is modelled five times too large.
Front -Y, Z up. What is printed on him (shirt, lapels, seams, eyes) is painted, see gearpaint.vinyl."""
from math import sqrt
import numpy as np
from gearkit import *  # noqa: F403

SUIT, LINING, SKIN, HAIR = "gsuit:vinyl", "gsuitI:vinyl", "gskin:vinyl", "ghair:vinyl"
TIE, SHIRT, TAPE, TAPED = "gtie:vinyl", "gshirt:vinyl", "gtape:vinyl", "gtapeD:vinyl"
MOUTH, TONGUE = "gmouth:vinyl", "gtongue:vinyl"
NECK, SHOULDER, KNOT = 11.15, (3.55, .1, 9.95), 11.0
VALVE = (56, 3.95)                                                                  # degrees from the front, and how high

PEAR = [(0, .95), (1.6, 1.0), (3.0, 1.35), (4.3, 2.15), (5.25, 3.3), (5.8, 4.6), (5.95, 5.8), (5.75, 7.0), (5.25, 8.15), (4.55, 9.2), (3.75, 10.05), (2.9, 10.75), (2.2, 11.25), (1.7, 11.5)]
_r, _z = np.array(PEAR).T


def wide(z):
    return float(np.interp(z, _z, _r))


def skin(a, z, off=0.):
    """A place on his body: a in degrees from the front towards +x."""
    r = wide(z) + off
    return r * sin(rad(a)), -r * .92 * cos(rad(a)), z


def chest(x, z, off=0.):
    """The same, from how far to the side it is."""
    r = wide(z) + off
    return x, -.92 * sqrt(max(.01, r * r - x * x)), z


def shoe(s):
    S.sculpt(S.join(S.ball((s * 2.55, -.45, .85), (1.75, 2.15, .95)), S.ball((s * 2.45, .35, 1.9), (1.75, 1.6, 1.3)), k=.5), (-5, -3, 0) if s < 0 else (.3, -3, 0), (-.3, 2.6, 2.9) if s < 0 else (5, 2.6, 2.9), SUIT, 300, 44)


def valve():
    """A ring of pale plastic that he was blown up through."""
    a, z = VALVE
    p, q = Vector(skin(a, z, -.05)), Vector(skin(a, z, .6))
    slope = math.degrees(math.atan2(wide(z - .4) - wide(z + .4), .8))
    with at(tuple(p), (-slope * .9, 0, a)):
        torus((0, -.08, 0), .50, .17, IVD, (90, 0, 0), n=16, k=6)
        disc((0, -.06, 0), .40, HOLE, 12)


def body():
    n = 44
    rows = []
    zs = np.interp(np.linspace(0, 1, 17), np.linspace(0, 1, len(PEAR) - 1), _z[1:])
    for i, z in enumerate(zs):
        row = []
        for j in range(n):
            a = 2 * pi * j / n
            p = wide(z) * (1 + .014 * sin(a * 11 + i) * (z < 2.6))                       # creases that are left above the legs
            row.append((p * sin(a), -p * .92 * cos(a), float(z)))
        rows.append(row)
    grid(rows, SUIT, 80, closed=True)
    face([(1.6 * sin(2 * pi * j / 18), -1.6 * .92 * cos(2 * pi * j / 18), 1.0) for j in range(18)][::-1], SUIT)
    shoe(-1), shoe(1)
    valve()
    for s in (-1, 1):                                                                  # the collar of the shirt, two flaps
        out = [(.06, 11.35), (.62, 10.62), (1.18, 10.42), (1.86, 11.1), (1.95, 11.62), (1.0, 11.75)]
        for lift, back in ((.40, False), (.16, True)):
            pts = [chest(s * x, z, lift) for x, z in out]
            c = chest(s * 1.08, 11.05, lift + .10)
            for u, w in zip(pts, pts[1:] + pts[:1]):
                face([u, w, c] if (s > 0) != back else [w, u, c], SHIRT)
        hi, lo = ([chest(s * x, z, l_) for x, z in out] for l_ in (.40, .16))
        for k in range(len(out)):
            q = [lo[k], lo[(k + 1) % 6], hi[(k + 1) % 6], hi[k]]
            face(q if s > 0 else q[::-1], SHIRT)
    with at((0, .05, 11.3)):
        torus((0, 0, 0), 1.95, .34, SUIT, n=26, k=6, arc=262, start=-41)


def lobe(s, curl, y=0.):
    """One half of his moustache, a fat leaf."""
    line = [(.10, .14, .26), (.52, .13, .42), (1.0, -.06, .48), (1.45, -.36, .44), (1.76, -.66, .34)] if not curl else [(.08, .10, .34), (.50, .14, .48), (1.0, -.02, .48), (1.5, -.24, .36), (1.95, -.16, .22), (2.24, .16, .14), (2.20, .44, .09)]
    return S.path([(s * x, y - .10 - .14 * sin(x * 1.6), z) for x, z, _ in line], [r for *_, r in line], .22)


def moustache(y=0., k=1., tris=420, curl=False):
    with at((0, 0, 0), (0, 0, 0), (k, k, k)):
        S.sculpt(S.join(lobe(-1, curl, y), lobe(1, curl, y), k=.05), (-2.6, y - .9, -1.2), (2.6, y + .6, .9), HAIR, tris, 60)


def strand(pts, r, k=.2):
    return S.path(pts, r, k)


def head(fine=1.):
    """Its origin is the middle of his neck. 4.6 wide, 3.9 high: broad at his jaw, narrow at his forehead."""
    face_ = S.join(S.block((0, .05, 2.0), (3.55, 3.2, 3.1), 1.0), S.ball((0, .05, .95), (2.3, 1.95, 1.25)), S.ball((0, .05, 1.7), (2.0, 1.82, 1.6)), k=.7)
    S.sculpt(face_, (-2.7, -2.3, -.6), (2.7, 2.3, 3.9), SKIN, int(460 * fine), 50)
    cap = S.cut(S.join(S.block((0, .40, 2.45), (3.9, 3.3, 2.4), 1.2), S.ball((0, .45, 2.0), (2.2, 1.85, 1.5)), k=.6), S.block((0, -2.6, 1.3), (8, 3.25, 3.4), .25), S.block((0, -1.2, .2), (8, 3.1, 2.0), .3), k=.15)
    wave = [strand([(-1.45, -1.1 + i * .42, 3.05 + .05 * i), (-.5, -1.45 + i * .5, 3.55 - .04 * i), (.7, -1.25 + i * .55, 3.66 - .08 * i), (1.75, -.5 + i * .5, 3.05)], [.34, .46, .48, .36]) for i in range(5)]
    S.sculpt(S.join(cap, *wave, k=.07), (-2.6, -2.3, .2), (2.6, 2.5, 4.4), HAIR, int(880 * fine), 66)
    for s in (-1, 1):
        with at((s * .92, -1.66, 2.55), (0, s * -19, 0)):
            box((0, 0, 0), (1.3, .36, .36), HAIR, .13, seg=2)
    with at((0, -1.92, 1.22)):
        moustache(0, 1.0, int(740 * fine))
    ball((0, -2.12, 1.86), (.40, .38, .32), SKIN, n=14)


def arm():
    """Points to +x from his shoulder. The other one is the same, turned round."""
    with at((0, 0, 0), (0, 90, 0)):
        lathe([(2.05, -.8), (2.08, .2), (1.92, 1.1), (1.72, 2.0), (1.56, 2.65), (1.36, 2.90)], SUIT, n=24, angle=80)
        lathe([(1.30, 2.76), (1.52, 2.84), (1.60, 3.1), (1.55, 3.42), (1.38, 3.52), (1.1, 3.46)], SHIRT, n=24, angle=60)
        lathe([(1.14, 3.3), (1.28, 3.8), (1.24, 4.3), (1.0, 4.75), (.55, 5.02), (0, 5.1)], SKIN, n=22, angle=80)


def tie():
    """Lies on the shirt. Its origin is the knot."""
    with at((0, -chest(0, KNOT)[1], -KNOT)):
        line = [(10.75, .46), (10.0, .62), (9.0, .84), (8.0, 1.03), (7.0, 1.18), (6.0, 1.30), (5.45, 1.34)]
        for lift, back in ((.32, False), (.05, True)):
            rows = [[chest(-w, z, lift - .1), chest(-w * .5, z, lift), chest(0, z, lift + .05), chest(w * .5, z, lift), chest(w, z, lift - .1)] for z, w in line[::-1]]
            grid([[chest(0, 4.15, lift)] * 5] + rows, TIE, 50, inside=back)
        edge = [chest(0, 4.15, .32)] + [chest(w, z, .22) for z, w in line[::-1]]
        low = [chest(0, 4.15, .05)] + [chest(w, z, -.05) for z, w in line[::-1]]
        for s in (1, -1):
            a, b = ([(s * p[0], p[1], p[2]) for p in row] for row in (edge, low))
            grid([b, a] if s > 0 else [a, b], TIE, 50)
        with at(chest(0, KNOT, .30), (18, 0, 0)):
            front([(-.46, -.50), (.46, -.50), (.74, .48), (-.74, .48)], -.36, .30, TIE, b=.16, seg=2)


def strap(p, q, w, k, m, off):
    """One strip of tape on his belly, with jagged ends."""
    n = 6
    ax, az = q[0] - p[0], q[1] - p[1]
    l_ = math.hypot(ax, az)
    nx, nz = -az / l_ * w / 2, ax / l_ * w / 2
    rows = []
    for i in range(n + 1):
        t = i / n
        x, z = p[0] + ax * t, p[1] + az * t
        jag = (.13 if i in (0, n) else 0)
        rows.append([chest(x + nx * v + (jag if j % 2 else -jag) * ax / l_ * (1 if i else -1), z + nz * v, off) for j, v in enumerate((-1, -.5, 0, .5, 1))])
    grid(rows, m, 60), grid([[(x, y + .12, z) for x, y, z in r[::-1]] for r in rows], m, 60)


def tape():
    """Two strips crossed, where somebody mended him. In the place where they stick, seen from the middle of his feet."""
    strap((2.05, 5.0), (3.85, 7.1), .62, 0, TAPED, .07)
    strap((2.0, 7.0), (3.95, 5.1), .62, 1, TAPE, .14)


def plug(at_=(0, 0, 0)):
    """The strap begins at the origin and points to -y, the plug sits at its end."""
    path = curve([(0, 0, 0), (0, -.7, -.18), (0, -1.5, .05), (0, -2.1, .55)], 4)
    sweep(path, .13, IV, 6, angle=80)
    torus((0, -.05, 0), .3, .1, IV, (90, 0, 0), n=12, k=5)
    with at((0, -2.15, .6), (52, 0, 0)):
        lathe([(.0, -.1), (.40, -.1), (.44, .0), (.50, .55), (.72, .60), (.76, .70), (.76, .92), (.68, 1.02), (.50, 1.02), (.44, .86), (0, .84)], TIE, n=20, angle=45)


def torn(w, h, bend, seed, nu=12, nv=8, thick=.10, rough=.24, wave=.16):
    """A piece of his skin. All four edges are torn, with a pale rim, and it is pale inside. It looks to -y."""
    q = np.random.default_rng(seed)
    off = [q.uniform(-1, .35, (2, nv + 1)), q.uniform(-1, .35, (2, nu + 1))]
    def point(i, j, lift):
        u, v = i / nu, j / nv
        near = lambda t: max(0., 1 - t / .16)
        x = (u - .5) * w + rough * ((near(u) * -off[0][0][j]) + near(1 - u) * off[0][1][j])
        z = (v - .5) * h + rough * ((near(v) * -off[1][0][i]) + near(1 - v) * off[1][1][i])
        R = w / max(bend, .01)
        a, r = x / R, R + lift + wave * (sin(z * 2.1 + x * .8) + .6 * sin(x * 2.9 - z))
        return r * sin(a), R - r * cos(a), z
    P = [[point(i, j, 0) for i in range(nu + 1)] for j in range(nv + 1)]
    Q = [[point(i, j, -thick) for i in range(nu + 1)] for j in range(nv + 1)]
    grid(P, SUIT, 80)
    grid([r[::-1] for r in Q], LINING, 80)
    line = lambda G: G[0] + [r[-1] for r in G[1:]] + G[-1][-2::-1] + [r[0] for r in G[-2:0:-1]]
    a, b = line(P), line(Q)
    grid([b + b[:1], a + a[:1]], LINING, 60)


def rag():
    torn(4.6, 4.2, 2.0, 4, 14, 10, wave=.12)


def moustache_rag():
    """The last rag: a scrap with the moustache still on it. It lies flat, its front looks up."""
    with at((0, 0, .1), (-90, 0, 0)):
        torn(3.9, 1.9, .5, 9, 12, 6, rough=.34, wave=.06)
        with at((0, -.30, .12)):
            moustache(0, 1., 1000, True)


def limp():
    """What is left of him: his face on an empty cushion cover, and one sleeve. Flat, it looks to -y."""
    q = np.random.default_rng(3)
    n = 15
    def point(i, j, s):
        u, v = i / n * 2 - 1, j / n * 2 - 1
        rim = max(abs(u), abs(v))
        fat = (1 - rim ** 4) * .42 + .05
        crumple = .17 * sin(u * 9 + 2 * v) * sin(v * 8 - u * 3) * step_(.45, .8, rim) * (1 if rim < .99 else 1.4)
        k = 1 + .045 * sin(u * 11 + v * 7) * (rim > .9)
        return u * 2.75 * k, s * fat + crumple * (1 if s < 0 else .8), 1.75 + v * 2.6 * k
    step_ = lambda a, b, x: min(1, max(0, (x - a) / (b - a)))
    F_ = [[point(i, j, -1) for i in range(n + 1)] for j in range(n + 1)]
    B_ = [[point(i, j, 1) for i in range(n + 1)] for j in range(n + 1)]
    grid(F_, SUIT, 80), grid([r[::-1] for r in B_], SUIT, 80)
    line = lambda G: G[0] + [r[-1] for r in G[1:]] + G[-1][-2::-1] + [r[0] for r in G[-2:0:-1]]
    a, b = line(F_), line(B_)
    grid([b + b[:1], a + a[:1]], LINING, 60)
    with at((0, -.34, .16), (0, 0, 0), (.95, .30, .88)):
        head(.52)
    path = [tuple(p) for p in curve([(2.3, .05, 2.2), (3.1, 0, 2.18), (3.9, .03, 2.22), (4.9, 0, 2.02)], 4)]
    m, rows = 14, []
    for i, p in enumerate(path):
        t = (Vector(path[min(i + 1, len(path) - 1)]) - Vector(path[max(i - 1, 0)])).normalized()
        up = Vector((0, 1, 0)).cross(t).normalized()
        last = i >= len(path) - 4
        r = .86 if last else .80 + .08 * sin(i * 2.4)
        rows.append([tuple(Vector(p) + up * r * cos(2 * pi * j / m) * (1 if last else 1 + .07 * sin(j * 2.6 + i)) + Vector((0, .62 if last else .46, 0)) * sin(2 * pi * j / m)) for j in range(m)])
    k = len(path) - 4
    grid(rows, lambda i, j: SHIRT if i >= k else SUIT, 70, closed=True)
    grid(rows[-4:], LINING, 70, closed=True, inside=True)


def pack():
    """Folded and strapped, for the hand: five times too large. Three soft layers that hang together at their folds."""
    def puff(c, size, r=.33):
        b, go = S.block(c, size, r), np.array(c, np.float32)
        h = np.array(size) / 2
        def f(p):                                                                  # fat in the middle, flat at its edges
            q = (p - go) / h
            return b(p) - .13 * np.clip(1 - q[:, 0] ** 2, 0, 1) * np.clip(1 - q[:, 1] ** 2, 0, 1) * (1 - .25 * np.sin(p[:, 0] * 2.3 + p[:, 1] * 1.7))
        return f
    a, b, c = puff((.05, .02, .36), (5.0, 4.3, .68)), puff((-.05, -.06, 1.02), (4.85, 4.2, .66)), puff((0, .05, 1.66), (4.95, 4.15, .66))
    folds = [S.path([(s * 2.36, -1.75, z), (s * 2.50, 0, z + .03), (s * 2.36, 1.75, z)], .36, .2) for s, z in ((1, .70), (-1, 1.34))]
    S.sculpt(S.join(a, b, c, *folds, k=.05), (-3.1, -2.5, -.1), (3.1, 2.5, 2.4), SUIT, 1150, 72)
    with at((-.85, -.55, 2.06), (0, 0, 0)):
        plate([(.95, .28), (-.95, .28), (.2, -1.2)], .06, SHIRT, b=.025, seg=1)
    with at((-.9, .18, 2.14), (-90, 0, 0), (.66, .66, .66)):
        moustache(0, 1, 420)
    x = 1.05
    for lift, back in ((0, False), (-.1, True)):
        q = 2.15 + lift
        band = [(x, -q, .05 - lift), (x, -q - .04, 1.0), (x, -q + .12, 1.86), (x, -1.2, 2.17 + lift), (x, 0, 2.22 + lift), (x, 1.2, 2.17 + lift), (x, q - .12, 1.86), (x, q + .04, 1.0), (x, q, .05 - lift), (x, 0, -.05 - lift), (x, -q, .05 - lift)]
        pts = [tuple(v) for v in curve(band, 2)]
        grid([[(x - .44, p[1], p[2]) for p in pts][::-1], [(x + .44, p[1], p[2]) for p in pts][::-1]], TIE, 60, inside=not back)
    with at((x + .15, .35, 2.16), (0, 0, 0), (.86, .86, .86)):
        lathe([(.44, .0), (.50, .5), (.74, .56), (.78, .66), (.78, .9), (.68, 1.0), (.50, 1.0), (.44, .84), (0, .82)], TIE, n=22, angle=45)
        torus((-.66, -.1, .22), .46, .11, IV, (0, 18, 0), n=16, k=6)


MODELS = {"GearBossBody": body, "GearBossHead": head, "GearBossArm": arm, "GearBossTie": tie, "GearBossTape": tape, "GearBossPlug": plug,
          "GearBossPack": pack, "GearBossRag": rag, "GearBossMoustache": moustache_rag, "GearBossLimp": limp}

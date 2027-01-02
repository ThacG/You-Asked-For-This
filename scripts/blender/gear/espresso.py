"""The triple espresso: the paper cup with far too many warnings, the coffee that it runs on (a crown, a piece of river that is eight studs
long and fits to itself, a drop), legs that run so fast that they become a wheel of shoes, an eye and a bean. Only the cup is modelled five
times too large. Front -Y, Z up."""
import numpy as np
from gearkit import *  # noqa: F403

COF, RIVER, FOAM = "gcof:coffee", "gcofA:coffee", "gcofF:coffee"
CUP, CUPD, STRIPE, WARN, BLACK, TROU = "gcup:coffee", "gcupD:coffee", "gstri:coffee", "gwarn:coffee", "gblak:coffee", "gtrou:coffee"
WHITE, SOLE, BEAN, BEAND = "geye:coffee", "gsole:coffee", "gbean:coffee", "gbeanD:coffee"


def cup():
    q = np.random.default_rng(3)
    high, low, top = 5.4, 1.42, 2.15

    def on(a, z, out=0.):
        """A place on the cup: a in degrees, 0 is the front. It was squeezed."""
        r = low + (top - low) * z / high
        r -= .22 * math.exp(-((a - 62) / 20) ** 2 - ((z - 2.3) / .8) ** 2) + .16 * math.exp(-((a + 118) / 24) ** 2 - ((z - 3.1) / .7) ** 2)
        r += .035 * sin(rad(a * 7)) * sin(z * 2.2) + out
        return (r * sin(rad(a)), -r * cos(rad(a)), z)
    zs = [0, .6, 1.2, 1.82, 2.2, 2.42, 2.8, 3.4, 4.0, 4.7, 5.4]
    N = 40
    grid([[on(360 * i / N, z) for i in range(N)] for z in zs], lambda i, j: STRIPE if i in (3, 5) else CUP, 50, True)
    grid([[on(360 * i / N, z, -.14) for i in range(N)] for z in (3.2, 5.4)], CUPD, 50, True, inside=True)
    lathe([(top + .02 + .13 * cos(2 * pi * i / 8), high + .13 * sin(2 * pi * i / 8)) for i in range(9)], CUP, n=N, angle=80)
    lathe([(low - .25, 0), (low + .05, -.08), (low + .1, .1), (low, .22)], CUPD, n=24)
    face([on(-15 * i, .02, -.05) for i in range(24)], CUPD)

    def patch(pts, a, z, size, m, out):
        # Fans of small facets round its middle, or a large sign would cut through the round cup
        k = 57.3 * size / (low + (top - low) * z / high)
        cx, cz = sum(p[0] for p in pts) / len(pts), sum(p[1] for p in pts) / len(pts)
        cut = 1 if size < .3 or len(pts) < 4 and max(abs(p[0]) for p in pts) < .5 else 2
        rim = [(p[0] + (r[0] - p[0]) * i / cut, p[1] + (r[1] - p[1]) * i / cut) for p, r in zip(pts, list(pts[1:]) + [pts[0]]) for i in range(cut)]
        put = lambda x, y: on(a + x * k, z + y * size, out)
        for p, r in zip(rim, rim[1:] + [rim[0]]):
            h = [((cx + q[0]) / 2, (cz + q[1]) / 2) for q in (p, r)]
            face([put(cx, cz), put(*h[0]), put(*h[1])], m)
            face([put(*h[0]), put(*p), put(*r), put(*h[1])], m)

    def sign(a, z, s, kind, turn=0.):
        tri = [(-1, -.62), (1, -.62), (1.08, -.45), (.1, 1.12), (-.1, 1.12), (-1.08, -.45)]
        dia = [(0, -1.02), (1.02, 0), (0, 1.02), (-1.02, 0)]
        edge = tri if kind in "!b" else dia
        c, d = cos(rad(turn)), sin(rad(turn))
        R = lambda ps, k=1., up=0.: [(k * (x * c - y * d), k * (x * d + y * c) + up) for x, y in ps]
        patch(R(edge), a, z, s, BLACK, .035), patch(R(edge, .82), a, z, s, WARN, .06)
        marks = {"!": [[(-.13, .0), (.13, .0), (.17, .66), (-.17, .66)], [(-.13, -.38), (.13, -.38), (.13, -.14), (-.13, -.14)]],
                 "b": [[(-.08, -.42), (.3, .2), (.04, .16)], [(.04, .16), (.14, .74), (-.3, .0)], [(-.3, .0), (-.02, .06), (.04, .16)]],
                 "f": [[(-.34, -.42), (.34, -.42), (.42, -.05), (.18, .2), (.04, .62), (-.16, .22), (-.28, .3), (-.42, -.05)]],
                 "d": [[(-.5, -.3), (.5, -.3), (.56, -.02), (.4, .32), (0, .48), (-.4, .32), (-.56, -.02)]]}[kind]
        for m in marks:
            patch(R(m, .95), a, z, s, BLACK, .085)
        if kind == "d":
            patch(R([(-.06, -.2), (.06, -.2), (.34, .2), (.28, .24)]), a, z, s, STRIPE, .11)
    for i, kind in enumerate("!bf!b"):
        sign(i * 72 + 2, 3.95, .84, kind, q.uniform(-7, 7))
    for i, kind in enumerate("dfb!"):
        sign(i * 90 + 38, .98, .62, kind, q.uniform(-7, 7))
    # It is far too full
    spikes = [(200, 2.5, 2.2, .30), (245, 3.6, 1.3, .24), (150, 1.9, 1.2, .2), (300, 2.3, .8, .16), (80, 1.8, .7, .15)]
    parts = [S.ball((0, 0, 4.95), (2.0, 2.0, .62))]
    for a, far, up, fat in spikes:
        c, s = cos(rad(a)), sin(rad(a))
        parts.append(S.path([(.9 * c, .9 * s, 5.0), (far * .62 * c, far * .62 * s, 5.35 + up * .55), (far * .9 * c, far * .9 * s, 5.4 + up), (far * 1.08 * c, far * 1.08 * s, 5.35 + up * .96)], [.55, .3, .18, .08], .2))
        parts.append(S.ball((far * 1.2 * c, far * 1.2 * s, 5.4 + up * .8), (fat, fat, fat)))
    S.sculpt(S.join(*parts, k=.25), (-4.6, -4.6, 4.4), (4.6, 4.6, 8.2), COF, 1100, 84)


def wave():
    """A piece of river, from the origin to -y, 8 long. Both ends are the same, so that the next one goes on from it."""
    rows, cols = 24, 26

    def at_(t, u):
        s = 1 if u >= 0 else -1
        a = abs(u)
        ph = 2 * pi * (t * 2 + (0 if s > 0 else .37))
        wide = 1.25 + .22 * sin(ph) + .10 * sin(2 * ph + 1)
        r = .36 + .15 * sin(ph + .8)
        if a < .5:
            x = a / .5 * wide
            z = .05 + .05 * sin(2 * pi * (t * 3 + a)) * (1 - a)
        else:
            f = (a - .5) / .5 * (1.52 + .12 * sin(2 * ph)) * pi
            x, z = wide + r * sin(f) * (1 - .18 * f / pi), .05 + r - r * cos(f) * (1 - .10 * f / pi)
        return (s * x + .35 * sin(2 * pi * t), -8 * t, max(.02, z))

    def tone(i, j):
        u = abs((j + .5) / cols * 2 - 1)
        return FOAM if u > .88 else RIVER
    P = [[at_(i / rows, j / cols * 2 - 1) for j in range(cols + 1)] for i in range(rows + 1)]
    Q = [r[::-1] for r in P]
    grid(Q, lambda i, j: tone(i, cols - 1 - j), 70)                                   # seen from above
    grid([[(x, y, z - .05 if z > .1 else .0) for x, y, z in r] for r in P], lambda i, j: FOAM if abs((j + .5) / cols * 2 - 1) > .88 else RIVER, 70)


def crown():
    """What splashes up round the feet. 2.6 studs to its points, 3.4 high."""
    wall = [(i * 360 / 11 + d, far, high, fat) for i, (d, far, high, fat) in enumerate(((0, 2.5, 2.5, .24), (6, 2.1, 1.5, .18), (-5, 2.8, 3.1, .27), (4, 2.2, 1.7, .17), (-3, 2.6, 2.8, .25), (7, 2.0, 1.3, .15), (-6, 2.7, 3.3, .28), (2, 2.3, 1.9, .2), (-4, 2.5, 2.4, .22), (5, 2.9, 2.9, .26), (-2, 2.1, 1.6, .17)))]

    def bowl(p):
        r, z = np.hypot(p[:, 0], p[:, 1]), p[:, 2]
        a = np.degrees(np.arctan2(p[:, 1], p[:, 0]))
        top = .7 + .55 * np.maximum.reduce([np.exp(-(((a - w[0] + 180) % 360 - 180) / 11) ** 2) * (w[2] / 2.8) for w in wall])
        skin_ = np.abs(r - 1.45 - .30 * z ** 1.3) - (.22 - .07 * np.clip(z, 0, 1.4))
        d = np.maximum(skin_, z - top)
        foot = np.hypot(r - 1.5, (z - .1) * 1.3) - .36
        h = np.clip(.5 + .5 * (d - foot) / .25, 0, 1)
        return np.maximum(d + (foot - d) * h - .25 * h * (1 - h), -z)
    parts = [bowl]
    for a, far, high, fat in wall:
        c, s = cos(rad(a)), sin(rad(a))
        parts.append(S.path([(1.5 * c, 1.5 * s, .35), (1.75 * c, 1.75 * s, high * .45), (far * .9 * c, far * .9 * s, high * .82), (far * 1.04 * c, far * 1.04 * s, high)], [.4, .24, .12, .07], .14))
        parts.append(S.ball((far * 1.14 * c, far * 1.14 * s, high + fat * .8), (fat, fat, fat * 1.1)))
    S.sculpt(S.join(*parts, k=.16), (-3.8, -3.8, -.05), (3.8, 3.8, 4.3), COF, 2500, 130)


def drop():
    S.sculpt(S.join(S.ball((0, 0, 0), (.42, .5, .42)), S.path([(0, .1, 0), (.03, .7, .05), (0, 1.25, .16)], [.34, .17, .04], .15), k=.2), (-.7, -.8, -.7), (.7, 1.6, .7), COF, 300, 40)


def wheel():
    """One leg as it looks when it runs too fast: three shoes round a hip and the swing of the trousers between them. It turns round x, the
    front edge down. 1.55 studs from its middle to the soles."""
    for k in range(3):
        with at((0, 0, 0), (120 * k, 0, 0)):
            # The shoe, its sole outwards (down), its toe to the front
            plate([(-.34, .42), (-.38, -.2), (-.3, -.66), (.3, -.66), (.38, -.2), (.34, .42)], .13, SOLE, (0, 0, -1.55), b=.03, seg=1)
            S.sculpt(S.cut(S.join(S.ball((0, -.34, -1.25), (.34, .36, .24)), S.ball((0, .1, -1.15), (.33, .38, .36)), k=.2), S.block((0, 0, -1.8), (2, 3, .62), .05), k=.05), (-.5, -.9, -1.5), (.5, .6, -.7), BLACK, 260, 30)
            # The swing of the leg, a blade that gets thin behind the shoe
            def blade(x, out, inn, a0, a1, m, n=9):
                A, B = [], []
                for i in range(n):
                    t = i / (n - 1)
                    a = rad(a0 + (a1 - a0) * t)
                    w = (1 - t) ** .6
                    ro, ri = out - (out - inn) * .30 * t, inn + (out - inn) * (.70 * t)
                    if t == 1:
                        ro = ri = (ro + ri) / 2
                    A.append((x * (.35 + .65 * w), ro * sin(a), -ro * cos(a)))
                    B.append((x * (.35 + .65 * w), ri * sin(a), -ri * cos(a)))
                return A, B
            for m, out, inn, a0, a1, half in ((TROU, 1.02, .12, -10, 128, .30), (BLACK, 1.42, 1.06, 12, 96, .22), (CUP, 1.56, 1.48, 20, 112, .10)):
                A, B = blade(half, out, inn, a0, a1, m)
                C, D = blade(-half, out, inn, a0, a1, m)
                grid([B, A], m, 60), grid([C, D], m, 60)                              # the two sides, and the rim between them
                grid([A, C], m, 60), grid([D, B], m, 60)
                face([A[0], B[0], D[0], C[0]], m)


def eye():
    """Wide open. Its pupil is a point, and it has not slept."""
    ball((0, 0, 0), .5, WHITE, n=18)
    ball((0, -.43, 0), (.11, .09, .11), BLACK, n=12)
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=16, v_segments=10, radius=.575)
    bmesh.ops.reverse_faces(bm, faces=bm.faces)                                       # a dark rim: only its far side can be seen
    emit(bm, BLACK, 80)
    for z, w in ((-.56, .035), (-.68, .024)):                                          # bags below it
        sweep([(x, -.30 + .25 * abs(x) ** 2, z + .32 * x * x) for x in (-.42, -.22, 0, .22, .42)], [.01, w, w * 1.2, w, .01], TROU, 5, angle=80)


def bean():
    def half(s):
        return S.cut(S.ball((0, 0, 0), (.34, .5, .27)), S.path([(.02, -.7, .24), (.06, -.2, .27), (-.06, .2, .27), (0, .7, .24)], [.11, .11, .11, .11], .02), k=.05)
    S.sculpt(half(1), (-.5, -.7, -.4), (.5, .7, .4), BEAN, 420, 48)
    sweep([(.02, -.45, -.02), (.05, -.25, .13), (.03, -.05, .175), (-.03, .05, .175), (-.05, .25, .13), (0, .45, -.02)], .07, BEAND, 5, angle=80)


MODELS = {"GearEspressoCup": cup, "GearEspressoWave": wave, "GearEspressoCrown": crown, "GearEspressoDrop": drop, "GearEspressoWheel": wheel, "GearEspressoEye": eye, "GearEspressoBean": bean}

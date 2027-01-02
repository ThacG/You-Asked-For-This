"""The log flume: log, trough, trestle, rock and basin. The water comes from the game: in the trough it stands at 1.4, in the basin at 2.65."""
from parkkit import *  # noqa: F403
import kit
from ride_coaster import stud_up

BA, BAD, BAL = "pbs:pbarky", "pbsD:pbarky", "pbsL:pbarky"
EN, END, ENX = "pen:pcut", "penD:pcut", "penX:pcut"


def log_():
    n, C = 20, 2.25
    Y = [-6.45, -6.25, -4.9, -2.9, -1.0, 1.0, 3.2, 5.6, 6.2, 6.4]
    k = [1 + (.05 if j % 2 else -.045) + rnd.uniform(-.02, .02) for j in range(n)]
    def P(i, j, r=1.):
        a = 2 * pi * (j + .5) / n - pi / 2                     # j 0 begins at the bottom
        q = k[j % n] * (1 + .02 * sin(Y[i] * 1.7 + j)) * (.95 if i in (0, len(Y) - 1) else 1) * r
        return Vector((2.86 * q * cos(a), Y[i], max(.02, C + 2.2 * q * sin(a))))
    top = lambda j: 6 <= j % n <= 12                            # the part that is hollowed out
    F_ = {}
    for i in range(len(Y) - 1):
        for j in range(n):
            if 2 <= i <= 6 and top(j):
                continue
            a = (P(i, j), P(i, j + 1), P(i + 1, j + 1), P(i + 1, j))
            c = sum(a, Vector()) / 4
            F_.setdefault((BA, BAD, BAL, BAD, BA, BAD)[j % 6] if 0 < i < len(Y) - 2 else END, []).append((a, c - Vector((0, c.y, C))))
    for m, q in F_.items():
        skin(q, m, 24)
    for i, s in ((0, -1), (-1, 1)):                            # sawn ends with rings
        ii = i % len(Y)
        y = Y[ii] + .0
        for r0, r1, m in ((1, .88, ENX), (.88, .66, EN), (.66, .6, END), (.6, .4, EN), (.4, .34, END), (.34, .14, EN), (.14, 0, END)):
            skin([((P(ii, j, r0), P(ii, j + 1, r0), P(ii, j + 1, r1), P(ii, j, r1)) if r1 else (P(ii, j, r0), P(ii, j + 1, r0), Vector((0, y, C))), Vector((0, s, 0))) for j in range(n)], m, 20)
        for a in (20, 155, 262):                               # cracks
            d = Vector((cos(rad(a)), 0, sin(rad(a))))
            e = Vector((-d.z, 0, d.x)) * .07
            c = Vector((0, y + s * .02, C))
            skin([((c + d * .3, c + d * 1.9 + e, c + d * 1.9 - e), Vector((0, s, 0)))], ENX, 20)
    # the hollow
    loop = [P(i, 6) for i in range(2, 8)] + [P(7, j) for j in range(7, 13)] + [P(7, 13)] + [P(i, 13) for i in range(6, 1, -1)] + [P(2, j) for j in range(12, 6, -1)]
    mid = sum(loop, Vector()) / len(loop)
    low = [Vector((p.x * .93, mid.y + (p.y - mid.y) * .97, .95)) for p in loop]
    m = len(loop)
    skin([((loop[i], loop[(i + 1) % m], low[(i + 1) % m], low[i]), mid - (loop[i] + loop[(i + 1) % m]) / 2) for i in range(m)], EN, 40)
    skin([(low, Z)], END, 20)
    sweep(loop, .17, EN, 5, closed=True, angle=80)
    for y in (-1.75, 1.75):                                    # two rows of two
        with at((0, y, 1.66)):
            armchair(4.35, 1.95, 2.35, 7, lean=-8, back=.36)
    box((0, 3.9, 1.05), (4.2, 3.2, .2), TIMB, .04, seg=1)       # room for what has to come along
    for x in (-1.2, 0, 1.2):
        box((x, 3.9, 1.18), (.3, 3.1, .12), IO, 0, seg=1)
    for s in SIDES:                                             # handles: one in front of each row
        for y in (-5.15, -.75):
            p = soft([(s * .5, y, 2.6 if y > -3 else 3.9), (s * .5, y, 4.3 if y < -3 else 3.35), (s * 1.9, y, 4.3 if y < -3 else 3.35), (s * 1.9, y, 2.6 if y > -3 else 3.5)], .25, 2)
            sweep(p, .11, GOLD, 4, caps=False)
    for y in (-5.6, 5.9):                                       # iron hoops
        sweep([Vector((v.x, y, v.z)) for v in (P(2, j, 1.02) for j in range(n))], 1, IOL, section=[(-.28, -.14), (.28, -.14), (.28, .07), (-.28, .07)], closed=True, angle=40)
    for s, y, z, l in ((1, 1.6, 2.3, .55), (-1, -2.4, 2.0, .6), (-1, 4.1, 2.7, .5)):      # where branches were
        with at((s * 2.75, y, z), (0, s * 72, 0)):
            lathe([(.55, -.2), (.42, l * .6), (.36, l)], BAD, n=7, angle=50)
            lathe([(.36, l), (0, l + .03)], EN, n=7)


def trough():
    for s in SIDES:
        for i, (a, b) in enumerate(((.35, 1.6), (1.65, 2.85), (2.9, 4.1))):
            box((s * 3.66, 0, (a + b) / 2), (.52, 12.0, b - a), TIM[(i + (s > 0)) % 3], 0, seg=1)
        plane([(s * 3.39, -6, 1.2), (s * 3.39, 6, 1.2), (s * 3.39, 6, 3.6), (s * 3.39, -6, 3.6)], "paq:pboard", (-s, 0, 0))
        plane([(s * 3.39, -6, 1.3), (s * 3.39, 6, 1.3), (s * 2.5, 6, .62), (s * 2.5, -6, .62)], "paqD:pboard", (-s, 0, 1))
        box((s * 3.66, 0, 4.2), (.86, 12.0, .26), TIML, .07, seg=1)
    for i in range(4):
        box((-2.62 + 1.75 * i, 0, .36), (1.75, 12.0, .5), TIM[i % 3], 0, seg=1)
    plane([(-2.6, -6, .63), (2.6, -6, .63), (2.6, 6, .63), (-2.6, 6, .63)], "paq:pboard", Z)
    for y in (0, 5.95):                                         # the iron at the end covers the joint with the next piece
        w = .56
        for s in SIDES:
            box((s * 4.0, y, 2.1), (.16, w, 4.3), IOL, 0, seg=1)
            box((s * 3.66, y, 4.37), (.9, w, .12), IOL, 0, seg=1)
            box((s * 3.33, y, 3.9), (.12, w, 1.0), IOL, 0, seg=1)
            with side(s * 4.08, y, 0):
                for z in (.5, 2.1, 3.7):
                    stud(0, 0, z, .17, STL_, 6)
        box((0, y, .04), (8.1, w, .14), IOL, 0, seg=1)
    for y in (-3.0, 3.0):
        for s in SIDES:
            box((s * 4.02, y, 2.1), (.3, .62, 4.2), TIMD, 0, seg=1)


def base():
    """Two low trestles of thick timber in iron shoes, tied together along the trough. The trough lies on them, 2 over the ground, between their heads."""
    for w in SIDES:
        with at((0, w * 4.2, 0), (0, 0, 0 if w < 0 else 180)):
            box((0, 0, 1.56), (9.9, 1.3, .86), TIML, .1, seg=1)                 # the beam, its sawn ends stand out
            for s in SIDES:
                with at((s * 4.72, 0, 0)):
                    lathe([(1.12, 0), (1.08, .5), (.86, .82)], IOL, (0, 0, 0), (0, 0, 45), n=4, angle=30)
                    for a in range(4):                                          # moss in the corner where the shoe meets the earth
                        b = rnd.uniform(0, 360)
                        ico((.72 * cos(rad(b)), .72 * sin(rad(b)), .03), (rnd.uniform(.2, .32), rnd.uniform(.2, .32), .12), rnd.choice(("zmoss:jmossy", "zmossL:jmossy")), 0, rot=(0, 0, b), angle=80)
                    sweep([(s * .1, 0, .7), (-s * .04, 0, 2.62)], 1, TIMB if s < 0 else TIMD, section=[(-.46, -.38), (-.38, -.5), (.38, -.5), (.46, -.38), (.46, .38), (.38, .5), (-.38, .5), (-.46, .38)], angle=30)
                    box((-s * .04, 0, 2.66), (1.06, 1.22, .3), IOL, .06, seg=1)   # the cap
                    stud_up((-s * .04, 0, 2.81), .17)
                    box((0, 0, 1.56), (1.06, 1.5, .5), IOL, .05, seg=1)        # the strap around post and beam
                    for q in (0, 180):
                        with at((0, 0, 0), (0, 0, q)):
                            stud(0, -.75, 1.56, .18, STL_, 6)
                    stud(0, -.77, .34, .19, STL_, 6)
                    with side(s * .77):
                        stud(0, 0, .34, .19, STL_, 6)
                bar((s * 4.1, -.2, .62), (s * .55, -.2, 1.3), .5, TIMD, .42)     # braces that lean against the beam
            box((0, -.12, 1.0), (1.5, .9, .34), TIMB, .05, seg=1)
            for x in (-.4, .4):
                stud(x, -.57, 1.0, .1, STL_, 5)
    for s in SIDES:
        box((s * 4.72, 0, 1.98), (.66, 7.0, .66), TIMB, .07, seg=1)
        for w in SIDES:                                                        # crossed boards on the long sides
            bar((s * (4.72 + w * .12), -3.5 * w, .62), (s * (4.72 + w * .12), 3.5 * w, 1.7), .42, TIMD if w < 0 else TIMB, .22)
        with side(s * 4.86):
            stud(0, 0, 1.16, .15, STL_, 6)


def rock():
    """Ledges that lie on each other, each one a step back, with moss on the steps and ferns at the foot."""
    kit.rnd.seed(11)
    B = S.boulder
    S_ = S.join(B((0, .2, 2.0), (10.6, 23.4, 5.4), 12, .3, .7, (2, 0, 2)), B((.3, 1.6, 5.3), (9.5, 18.6, 4.6), 12, .25, .7, (-3, 3, -5)),
                B((-.4, -.6, 8.6), (8.8, 13.4, 4.7), 12, .25, .7, (4, -3, 6)), B((.3, 1.2, 11.5), (7.4, 9.2, 4.8), 12, .25, .65, (-4, 4, -7)),
                B((3.2, -9.0, 1.9), (4.6, 6.0, 4.6), 10, .25, .6, (0, 0, 20)), B((-3.4, 9.4, 2.2), (4.4, 6.0, 5.4), 10, .25, .6, (0, 0, -14)),
                B((3.4, 7.2, 4.6), (4.2, 5.4, 5.0), 10, .25, .6, (0, 8, 12)), B((-3.2, -6.6, 4.4), (4.4, 5.6, 5.2), 10, .25, .6, (0, -8, 9)), k=.14)
    S_ = S.rough(S_, .1, 1.1, 4)
    shape = lambda p: np.maximum(S_(p), -p[:, 2] - .15)
    def tone(m):                                               # moss lies where it is flat, stone everywhere else
        p = np.array(tuple(m), np.float32)[None]
        g = np.array([float((shape(p + np.eye(3, dtype=np.float32)[i:i + 1] * .25) - shape(p - np.eye(3, dtype=np.float32)[i:i + 1] * .25))[0]) for i in range(3)])
        up = g[2] / max(1e-6, float(np.linalg.norm(g))) + .09 * sin(m[0] * 1.9 + m[1] * 1.3) + .07 * sin(m[1] * 2.7)
        if up > .84 and m[2] > .8:
            return (ZM, ZML)[int(sin(m[0] * .9 + m[1] * .7) > .3)]
        return "pro:prock" if sin(m[1] * .5 + m[2] * 1.1) > -.4 else "proB:prock"
    S.sculpt(shape, (-7, -13, -.3), (7, 13, 14.6), "pro:prock", 2560, 84, keep=lambda m: m[2] > -.1, tone=tone)
    for i, (x, y, z) in enumerate(((1, 5.0, .6), (-1, -9.4, .6), (1, -10.6, .5), (-1, 4.4, .5), (1, -2.2, 4.2))):
        hit = S.touch(shape, (x * 12, y, z), (-x, 0, 0), 14)
        if hit is not None:
            q = Vector([float(v) for v in hit])
            fern((q.x - x * .1, q.y, q.z - .3), 3.2, 8, 90 if x > 0 else -90, 210)


def pool():
    def outline(w, d, r, n=4):
        pts = []
        for sx, sy, a in ((1, -1, -90), (1, 1, 0), (-1, 1, 90), (-1, -1, 180)):
            cx, cy = sx * (w / 2 - r), sy * (d / 2 - r)
            pts += [(cx + r * cos(rad(a + 90 * k / n)), cy + r * sin(rad(a + 90 * k / n))) for k in range(n + 1)]
        return pts
    def walk(w, d, r, n):
        """n + 1 points at even distances around the outline."""
        o = [Vector((x, y, 0)) for x, y in outline(w, d, r, 8)]
        o.append(o[0])
        L = [0.]
        for a, b in zip(o, o[1:]):
            L.append(L[-1] + (b - a).length)
        out = []
        for i in range(n):
            t = L[-1] * i / n
            j = max(k for k, v in enumerate(L) if v <= t + 1e-9)
            j = min(j, len(o) - 2)
            out.append(o[j].lerp(o[j + 1], (t - L[j]) / max(1e-9, L[j + 1] - L[j])))
        return out
    def course(z0, z1, wo, do, ro, wi, di, ri, n, shift, ms, b):
        A, B = walk(wo, do, ro, n * 4), walk(wi, di, ri, n * 4)
        for i in range(n):
            j0, j1 = (i * 4 + shift) % (n * 4), (i * 4 + 4 + shift) % (n * 4)
            g = .03
            a0, a1, b0, b1 = A[j0].lerp(A[j1], g), A[j1].lerp(A[j0], g), B[j0].lerp(B[j1], g), B[j1].lerp(B[j0], g)
            am, bm_ = A[(j0 + 2) % (n * 4)], B[(j0 + 2) % (n * 4)]
            e = rnd.uniform(-.06, .06)
            pts = [a0, am, a1, b1, bm_, b0]
            plate([(p.x + (p.x and p.x / abs(p.x)) * e * .5, p.y) for p in pts], z1 - z0 + e * .6, rnd.choice(ms), (0, 0, z0), b=b, seg=1)
    ms = (CO, COL, COD, CO)
    course(0, 1.05, 17.9, 23.9, 4.6, 15.6, 21.6, 3.6, 20, 2, ms, .1)
    course(1.08, 2.1, 17.6, 23.6, 4.5, 15.6, 21.6, 3.6, 20, 0, ms, .1)
    course(2.13, 2.95, 18.0, 24.0, 4.7, 15.0, 21.0, 3.3, 22, 1, (COL, CO, COL), .16)
    o = outline(15.1, 21.1, 3.35, 4)
    grid([[(x, y, z) for x, y in o] for z in (.5, 2.3)], "paqD:pboard", 50, True, inside=True)
    face([(x, y, .5) for x, y in o], "paq:pboard")
    for x, y, e in ((-8.3, -6, 90), (8.4, 4, 90), (2.5, -11.4, 0), (-5, 11.4, 0), (8.2, -8.6, 60)):
        pad((x, y, 2.9), 1.3, .55, .16, (ZM, ZML)[int(x > 0)], (0, 0, e), 9)
    for x, y in ((-9.05, 2), (9.05, -3), (-4, -12.0), (6, 12.0), (-8.2, -10.2)):
        tuft((x, y, 0), 6, 1.2, .18)


MODELS = {"FlumeLog": log_, "FlumeTrough": trough, "FlumeBase": base, "FlumeRock": rock, "FlumePool": pool}

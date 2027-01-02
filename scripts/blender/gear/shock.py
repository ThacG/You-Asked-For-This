"""What a blow leaves behind, shared by Personal space and Firm handshake: broken pieces of the floor, stones, a wall of dust, a torn ring of wind,
streaks. Then what belongs to one of them: the yellow words on the floor, the groove, the nose of the gust, the hole in the clouds, the torn sleeve.
As large as in the game unless it says ten wide to each side, then it is made as large as it has to be. Front -Y, which is outwards or ahead. Z up."""
import numpy as np
from gearkit import *  # noqa: F403

ROCK, ROCKD, PUFF = "grock:rock", "grockD:rock", "gpuff:puff"
GUST, GUSTR, GUSTD, SAFE, CLOUD = "ggust:gust", "ggustR:gust", "ggustD:gust", "gsafe:gust", "gcloud:cloud"
CLOTH, CLOTHD = "gcloth:cloth", "gclothD:cloth"


def chunk(q, line, top, foot=-1.1, lean=(0., -.22), rim=.10, m=ROCK, md=ROCKD):
    """One broken piece. line: its outline seen from above, anticlockwise. top(x, y): how high it is there."""
    pts = []
    for a, b in zip(line, line[1:] + line[:1]):                      # every side is broken, not cut
        a, b = np.array(a, float), np.array(b, float)
        pts.append(a)
        if np.linalg.norm(b - a) > .7:
            n = np.array([b[1] - a[1], a[0] - b[0]]) / np.linalg.norm(b - a)
            pts.append(a + (b - a) * q.uniform(.35, .65) + n * q.uniform(-.13, .10))
    mid = np.mean(pts, 0)
    def row(k, f, jag=0.):
        out = []
        for p in pts:
            x, y = mid + (p - mid) * k
            z = f(x, y)
            out.append((x + lean[0] * (z - foot) + q.uniform(-jag, jag), y + lean[1] * (z - foot) + q.uniform(-jag, jag), z))
        return out
    h = lambda x, y: max(top(x, y), foot + .2)
    rows = [row(.97, lambda x, y: foot), row(1.02, lambda x, y: foot + (h(x, y) - foot) * .55, .05), row(1., lambda x, y: h(x, y) - rim), row(1 - rim / .9, h)]
    grid(rows[:3], md, 22, closed=True), grid(rows[2:], m, 22, closed=True), face(rows[-1], m)


def slab(seed, wide, deep, high, split):
    """A plate of the floor that was pushed up at its outer edge and broke. The inner edge, at +y, lies on the floor."""
    q = np.random.default_rng(seed)
    w, d = wide / 2, deep / 2
    cx, cy = q.uniform(-.25, .25) * wide, q.uniform(-.2, .2) * deep
    e = [(cx + q.uniform(-.3, .3), -d * q.uniform(.92, 1.08)), (w * q.uniform(.9, 1.05), cy + q.uniform(-.3, .3)), (cx + q.uniform(-.3, .3), d * q.uniform(.92, 1.08)), (-w * q.uniform(.9, 1.05), cy + q.uniform(-.3, .3))]
    c = [(-w * q.uniform(.78, 1.), -d * q.uniform(.8, 1.)), (w * q.uniform(.78, 1.), -d * q.uniform(.8, 1.)), (w * q.uniform(.82, 1.), d * q.uniform(.85, 1.)), (-w * q.uniform(.82, 1.), d * q.uniform(.85, 1.))]
    m = (cx, cy)
    parts = {1: [[c[0], e[0], c[1], e[1], c[2], e[2], c[3], e[3]]],
             2: [[c[0], e[0], m, e[2], c[3], e[3]], [e[0], c[1], e[1], c[2], e[2], m]],
             3: [[c[0], e[0], m, e[3]], [e[0], c[1], e[1], c[2], e[2], m], [e[3], m, e[2], c[3]]],
             4: [[c[0], e[0], m, e[3]], [e[0], c[1], e[1], m], [m, e[1], c[2], e[2]], [e[3], m, e[2], c[3]]]}[split]
    for i, line in enumerate(parts):
        mx, my = np.mean(line, 0)
        up, tx, ty = q.uniform(-.16, .16) if split > 1 else 0, q.uniform(-.09, .09), q.uniform(-.06, .06)
        line = [(mx + (x - mx) * .965, my + (y - my) * .965) for x, y in line]
        chunk(q, line, lambda x, y, up=up, tx=tx, ty=ty, mx=mx, my=my: .10 + high * max(0., (d - y) / deep) ** .85 + up * ((d - y) / deep) + (x - mx) * tx + (y - my) * ty)
    for _ in range(5):                                               # chips at its foot
        x, y, s = q.uniform(-w, w), d * q.uniform(.95, 1.35), q.uniform(.12, .3)
        pebble(q, (x, y, s * .25), s)


def pebble(q, p, s, n=5):
    t = q.uniform(0, 6.28)
    k = lambda r, z: [(p[0] + s * r * q.uniform(.75, 1.2) * cos(t + 6.283 * i / n), p[1] + s * r * q.uniform(.75, 1.2) * sin(t + 6.283 * i / n), p[2] + z * s * q.uniform(.85, 1.15)) for i in range(n)]
    rows = [k(.8, -.5), k(1.05, .1), k(.62, .68)]
    grid(rows, ROCKD if q.random() < .4 else ROCK, 12, closed=True), face(rows[-1], ROCK), face(rows[0][::-1], ROCKD)


def stones():
    """A strip six long and two deep."""
    q = np.random.default_rng(15)
    for i in range(22):
        s = q.uniform(.12, .30) * (1.9 if i % 6 == 0 else 1)
        pebble(q, (-3 + 6 * (i + q.uniform(-.4, .4)) / 21, q.normal(0, .5), s * .35), s, 6 if s > .3 else 5)


def puffs(seed, tris):
    """A sixth of a ring of dust ten wide to each side, its front the outside. Six of them close it."""
    q = np.random.default_rng(seed)
    balls = []
    on = lambda a, r, z: (r * sin(rad(a)), -r * cos(rad(a)), z)
    for i in range(7):                                               # the large ones behind
        a = -31 + 62 * i / 6 + q.uniform(-2.5, 2.5)
        r = q.uniform(1.05, 1.6)
        balls.append(S.ball(on(a, 9.5 + q.uniform(-.3, .3), r * .8 + q.uniform(0, .5)), (r * 1.05, r, r)))
    for i in range(11):                                              # smaller ones that roll out at the foot
        a = -31 + 62 * i / 10 + q.uniform(-2, 2)
        r = q.uniform(.6, 1.05)
        balls.append(S.ball(on(a, 10.7 + q.uniform(-.2, .45), r * .55), (r * 1.1, r, r * .9)))
    for i in range(9):                                               # and crowns
        a = -28 + 56 * i / 8 + q.uniform(-3, 3)
        r = q.uniform(.45, .85)
        balls.append(S.ball(on(a, 9.6 + q.uniform(-.4, .5), 2.1 + q.uniform(-.3, .8)), (r, r, r)))
    for i in range(54):                                              # small heads all over it, so that it boils
        a, up = -31 + 62 * i / 53 + q.uniform(-1, 1), q.uniform(-.1, 1.35)
        r = q.uniform(.32, .68)
        balls.append(S.ball(on(a, 9.7 + 1.55 * cos(up) * q.uniform(.75, 1.1), .75 + 1.9 * sin(up) * q.uniform(.85, 1.15)), (r, r, r)))
    S.sculpt(S.join(*balls, k=.03), (-7, -13, -.3), (7, -4, 4.6), PUFF, tris, 150)


def spike(a, b, w, m=GUST, lead=.3):
    """A streak from a to b, widest soon after its beginning."""
    a, b = Vector(a), Vector(b)
    d = (b - a).normalized()
    u = d.cross(Vector((0, 0, 1)) if abs(d.z) < .9 else Vector((1, 0, 0))).normalized()
    v = d.cross(u)
    mid = a + (b - a) * lead
    ring_ = [tuple(mid + (u * cos(rad(t)) + v * sin(rad(t))) * w) for t in (0, 120, 240)]
    for i in range(3):
        p, r = ring_[i], ring_[(i + 1) % 3]
        face([tuple(a), r, p], m), face([p, r, tuple(b)], m)


def rays():
    """Streaks that shoot out over the floor, from ten to about sixteen."""
    q = np.random.default_rng(9)
    for i in range(46):
        a, r, z = rad(i * 360 / 46 + q.uniform(-4, 4)), q.uniform(9.2, 11.6), q.uniform(.25, 1.) ** 2 * 5.2
        long, rise = q.uniform(2, 5.5) * (1.35 if i % 5 == 0 else 1), q.uniform(.0, .22)
        spike((r * sin(a), r * cos(a), z), ((r + long) * sin(a), (r + long) * cos(a), z + long * rise), q.uniform(.10, .21) * (1.5 if i % 5 == 0 else 1))


def feather(points, side, wide, tip=True, m=GUST):
    """Torn wind: a blade along points, widest at a third. Seen from both sides."""
    n = len(points) - 1
    rows = []
    for i, (p, s) in enumerate(zip(points, side)):
        t = i / n
        w = wide * (.35 + 2.1 * t if t < .3 else max(0., 1 - ((t - .3) / .7) ** 1.6)) / 2
        p, s = np.array(p, float), np.array(s, float)
        rows.append([tuple(p - s * max(w, .004)), tuple(p + s * max(w, .004))])
    k = n if not tip else n - 1
    for part, m in ((rows[:k + 1], m), (rows[k:], GUSTD)):
        if len(part) > 1:
            grid(part, m, 80), grid([r[::-1] for r in part], m, 80)


def wind():
    """A ring of wind ten wide to each side, standing upright. It turns clockwise seen from behind, and is torn along its outside."""
    q = np.random.default_rng(21)
    N = 60
    fat = lambda a: 1.0 + .22 * sin(a * 2 + .6) + .12 * sin(a * 5) + .07 * sin(a * 11)
    rows = []
    for i in range(N):
        a = 2 * pi * i / N
        f = fat(a) * (1 + q.uniform(-.06, .06))
        rows.append([((9.6 + f * .95 * cos(t)) * sin(a), f * 1.25 * sin(t), (9.6 + f * .95 * cos(t)) * cos(a)) for t in [2 * pi * j / 9 for j in range(9)]])
    grid([list(r) for r in zip(*(rows + rows[:1]))] + [[r[0] for r in rows + rows[:1]]], GUSTR, 70)
    for i in range(84):                                              # blades that lie on it and run over its edge
        a0, t0 = 2 * pi * (i + q.uniform(-.4, .4)) / 96 * 1., q.choice([0, 0, .5, -.5, 1.2, -1.2, 2.4, -2.4, pi]) + q.uniform(-.3, .3)
        long, lift = q.uniform(.42, .95), q.uniform(.3, 1.9) * (1 if abs(t0) < 1 else .5)
        pts, side = [], []
        for t in np.linspace(0, 1, 8):
            a = a0 + long * t
            f = fat(a) * 1.05 + lift * t ** 2
            pts.append(((9.6 + f * .95 * cos(t0)) * sin(a), f * 1.25 * sin(t0), (9.6 + f * .95 * cos(t0)) * cos(a)))
            side.append((-sin(t0) * sin(a), cos(t0), -sin(t0) * cos(a)))
        feather(pts, side, q.uniform(1.0, 2.3), i % 3 == 0, GUSTR)


def nose():
    """The front of the gust, ten wide to each side and about as long. Blades that run back from one point, in three layers."""
    q = np.random.default_rng(5)
    for layer, (n, k, begin, end, wide) in enumerate(((15, 1., .0, 1.0, 3.3), (17, .86, .12, 1.1, 2.3), (22, 1.10, .25, 1.28, 1.0))):
        for i in range(n):
            a0 = 2 * pi * (i + q.uniform(-.25, .25)) / n
            b, e = begin + q.uniform(0, .18), end * q.uniform(.78, 1.06)
            pts, side = [], []
            for t in np.linspace(0, 1, 9):
                s = b + (e - b) * t
                a, r = a0 + .55 * s, 10 * k * s ** .62
                pts.append((r * sin(a), -9 + 13 * s ** 1.25, r * cos(a)))
                side.append((cos(a), 0, -sin(a)))
            feather(pts, side, wide * q.uniform(.75, 1.2), i % 2 == 0)


def streaks():
    """Ten long, for the tunnel: lines of speed on a round of about seven."""
    q = np.random.default_rng(33)
    for i in range(38):
        a, r = 2 * pi * i / 38 * 5 + q.uniform(-.2, .2), q.uniform(3.2, 7.4)
        y, long = q.uniform(-5, 5), q.uniform(3, 8)
        turn_ = long * .05
        spike((r * sin(a), y - long / 2, r * cos(a)), (r * sin(a + turn_), y + long / 2, r * cos(a + turn_)), q.uniform(.09, .22), lead=.25)


def trough():
    """Ten long, ploughed through the floor. What was in it lies left and right as a bank. Its ends fit to each other."""
    q = np.random.default_rng(17)
    U = [-7.2, -6.3, -5.4, -4.7, -4.1, -3.4, -2.5, -1.3, 0, 1.3, 2.5, 3.4, 4.1, 4.7, 5.4, 6.3, 7.2]
    H = [-.35, .28, .95, 1.5, 1.72, 1.35, .62, .16, .05, .16, .62, 1.35, 1.72, 1.5, .95, .28, -.35]
    n = 20
    low = []
    for j in range(n + 1):
        y = -5 + 10 * j / n
        free = min(1, min(j, n - j) / 2)                             # nothing moves at the ends
        rib = .13 * (1 if j % 2 else -.4) * free
        low.append([(x + q.normal(0, .12) * free, y + .35 * (x / 5) ** 2 + q.normal(0, .06) * free, max(-.35, z + (rib if 1 < i < 15 else 0) * (.6 + .5 * abs(x) / 5) + q.normal(0, .09) * free * (abs(x) > 1)) if abs(z) != .35 else z) for i, (x, z) in enumerate(zip(U, H))])
    grid(low, 'grockT:rock', 24)
    for s in (-1, 1):
        for i in range(9):
            r = q.uniform(.14, .42)
            pebble(q, (s * q.uniform(4.2, 7.4), -4.6 + 9.2 * i / 8 + q.uniform(-.4, .4), r * .4), r)


def cloud():
    """A sixth of the edge of the hole in the clouds. The hole is eight wide to each side, seen from below."""
    q = np.random.default_rng(52)
    on = lambda a, r, z: (r * sin(rad(a)), -r * cos(rad(a)), z)
    balls = []
    for r0, n, big in ((9.1, 8, 1.15), (11.0, 7, 1.7), (13.2, 6, 1.8)):
        for i in range(n):
            a, r = -31 + 62 * i / (n - 1) + q.uniform(-3, 3), big * q.uniform(.75, 1.25)
            balls.append(S.ball(on(a, r0 + q.uniform(-.4, .4), q.uniform(-.5, .5) + (r0 - 9) * .12), (r * 1.1, r * 1.1, r * .8)))
    for i in range(60):
        a, r, far = -31 + 62 * i / 59 + q.uniform(-1, 1), q.uniform(.45, 1.0), q.choice([8.5, 9.4, 10.8, 12.4])
        balls.append(S.ball(on(a, far + q.uniform(-.4, .4), -.9 - (far - 8.5) * .10 + q.uniform(-.35, .3)), (r, r, r * .8)))
    S.sculpt(S.join(*balls, k=.04), (-9, -16.5, -3.4), (9, -5.5, 3.2), CLOUD, 1900, 140)


def sign():
    """PLEASE KEEP YOUR DISTANCE, twice round on the floor, between two lines and round a pair of shoes. Ten wide to each side."""
    def flat(r0, r1, a0, a1, n):
        for i in range(n):
            a, b = rad(a0 + (a1 - a0) * i / n), rad(a0 + (a1 - a0) * (i + 1) / n)
            face([(r0 * sin(a), -r0 * cos(a), .03), (r1 * sin(a), -r1 * cos(a), .03), (r1 * sin(b), -r1 * cos(b), .03), (r0 * sin(b), -r0 * cos(b), .03)], SAFE)
    for i in range(24):
        flat(9.55, 10, i * 15 + .8, i * 15 + 14.2, 3)                # tape in short pieces, with gaps
    flat(7.05, 7.25, 0, 360, 72)
    for turn in (0, 180):
        cu = bpy.data.curves.new("t", "FONT")
        cu.body, cu.size, cu.align_x, cu.align_y, cu.resolution_u, cu.space_character = "PLEASE KEEP YOUR DISTANCE", 1.9, "CENTER", "CENTER", 2, 1.06
        cu.font = bpy.data.fonts.load("C:/Windows/Fonts/ariblk.ttf", check_existing=True)
        o = bpy.data.objects.new("t", cu)
        bpy.context.collection.objects.link(o)
        dg = bpy.context.evaluated_depsgraph_get()
        dg.update()
        bm = bmesh.new()
        bm.from_mesh(o.evaluated_get(dg).to_mesh())
        bpy.data.objects.remove(o)
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.002)
        bmesh.ops.triangulate(bm, faces=bm.faces)
        half = max(abs(v.co.x) for v in bm.verts)
        for f in bm.faces:
            pts = []
            for v in f.verts:
                x, y = v.co.x / half * 1.36, v.co.y + 8.4            # an angle, and how far out: its feet point to the middle
                a = rad(turn) + x
                pts.append((y * sin(a), y * cos(a), .03))
            n = (Vector(pts[1]) - Vector(pts[0])).cross(Vector(pts[2]) - Vector(pts[0]))
            face(pts if n.z > 0 else pts[::-1], SAFE)
        bm.free()
    for s in (-1, 1):
        for cy, rx, ry in ((-.62, .62, 1.0), (1.05, .50, .48)):
            line = [(s * 1.0 + rx * cos(t) * (1 - .18 * sin(t)), cy + ry * sin(t), .03) for t in np.linspace(0, 2 * pi, 20, endpoint=False)]
            face(line, SAFE)


def strip(q, a, b, wide, hang, m=CLOTH):
    """A rag from a to b that hangs through, frayed along both sides and into a point."""
    a, b = np.array(a, float), np.array(b, float)
    n, out = 7, []
    d = (b - a) / np.linalg.norm(b - a)
    s = np.cross(d, (0, 0, 1) if abs(d[2]) < .8 else (1, 0, 0)); s /= np.linalg.norm(s)
    k = np.cross(s, d)
    for i in range(n + 1):
        t = i / n
        p = a + (b - a) * t + k * hang * sin(pi * t * 1.3) + k * .10 * sin(t * 9)
        w = wide / 2 * (1 - .82 * t ** 1.6)
        out.append([tuple(p - s * w * q.uniform(.72, 1.15)), tuple(p + k * .05), tuple(p + s * w * q.uniform(.72, 1.15))])
    grid(out, m, 70), grid([[tuple(np.array(p) - k * .03) for p in r][::-1] for r in out], CLOTHD, 70)


def cuff():
    """What is left of a sleeve, round the upper arm, five times as large. Its middle is the middle of the arm."""
    q = np.random.default_rng(6)
    n, R = 28, 2.86
    sq = lambda a, r: (r * np.sign(cos(a)) * abs(cos(a)) ** .42, r * np.sign(sin(a)) * abs(sin(a)) ** .42)
    low = [-.6 - q.uniform(0, 1.9) * (1 if i % 2 else .25) for i in range(n)]
    def row(r, z, k=0.):
        return [(*sq(2 * pi * i / n, r + k * sin(i * 2.3)), z(i)) for i in range(n)]
    rows = [row(R + .22, lambda i: low[i], .06), row(R + .12, lambda i: .2 + .1 * sin(i * 1.7), .08), row(R + .18, lambda i: 1.5 + .12 * sin(i * 2.1), .09), row(R + .02, lambda i: 2.7)]
    grid(rows, CLOTH, 50, closed=True)
    grid([[(x * .965, y * .965, z) for x, y, z in r] for r in rows][::-1], CLOTHD, 50, closed=True)
    for a, long, w in ((.4, 2.6, 1.5), (1.9, 3.4, 1.7), (3.3, 2.2, 1.3), (4.6, 3.8, 1.6), (5.5, 2.5, 1.2)):
        x, y = sq(a, R + .2)
        strip(q, (x, y, -.2), (x * 1.22, y * 1.22, -.2 - long), w, .25)


def rag():
    """A piece of the sleeve that flies, 1.6 long."""
    q = np.random.default_rng(12)
    strip(q, (0, -.8, 0), (0, .85, .15), .62, .28)


MODELS = {"GearShockSlabA": lambda: slab(3, 3.3, 2.9, 2.3, 4), "GearShockSlabB": lambda: slab(8, 2.6, 2.6, 2.9, 3), "GearShockSlabC": lambda: slab(14, 3.7, 2.5, 1.7, 3), "GearShockSlabD": lambda: slab(22, 2.2, 2.3, 2.0, 2),
          "GearShockStones": stones, "GearShockPuffsA": lambda: puffs(4, 1900), "GearShockPuffsB": lambda: puffs(11, 1900), "GearShockRays": rays, "GearShockWind": wind,
          "GearSpaceSign": sign, "GearShakeNose": nose, "GearShakeStreaks": streaks, "GearShakeTrough": trough, "GearShakeCloud": cloud, "GearShakeCuff": cuff, "GearShakeRag": rag}

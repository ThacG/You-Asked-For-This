"""The friendly animals of the sea floor. The turtle looks to the back (+Y) and lies round its origin, because DeepController hangs it under
its rider that way. The whale looks to the front and is long from front to back."""
from seakit import *  # noqa: F403

SKIN, SKIND, SKINL = "sturt:skin", "sturtD:skin", "sturtL:skin"


def turned():
    return at((0, 0, -2.3), (0, 0, 180))                 # the top of its shell lies about 1.2 over the origin


def eye(s, x, y, z, r, turn, iris="siris:eye"):
    with at((s * x, y, z), (0, 0, s * turn)):
        dome((0, .04, 0), (r, r * .5, r * 1.08), "sbelly:eye", 14)
        dome((-s * r * .12, 0, 0), (r * .72, r * .55, r * .82), iris, 12)
        dome((-s * r * .14, -.02, 0), (r * .52, r * .62, r * .62), "seye:eye", 12)
        dome((-r * .22, -r * .5, r * .28), (r * .18, r * .14, r * .2), "sbelly:eye", 6, 2)


def seaturtle():
    with turned():
        # shell: rim, dome, raised plates
        ell = lambda a, kx, ky, z: [(kx * sin(t), -ky * cos(t) * (1 + .06 * cos(t)) + .6, z) for t in a]
        ang = [i * 2 * pi / 20 for i in range(20)]
        rows = [ell(ang, 2.75, 3.25, 1.05), ell(ang, 3.25, 3.75, 1.35), ell(ang, 3.2, 3.7, 1.65), ell(ang, 2.85, 3.3, 2.15), ell(ang, 2.1, 2.45, 2.95), ell(ang, 1.05, 1.25, 3.42)]
        grid(rows, lambda i, j: "sshellL:bone" if i == 1 else SKINL if i == 0 else "sshell:bone", 50, True)
        face(rows[-1], "sshell:bone")
        face(rows[0][::-1], SKINL)
        def over(x, y):
            t = (x / 3.2) ** 2 + ((y - .6) / 3.72) ** 2
            return 1.68 + 1.84 * max(0, 1 - t) ** .62
        def plate_(cx, cy, r, turn=0, kx=1, ky=1):
            pts = [(cx + cos(i * pi / 3 + turn) * r * kx, cy + sin(i * pi / 3 + turn) * r * ky) for i in range(6)]
            lo = [(x, y, over(x, y) + .0) for x, y in pts]
            hi = [(cx + (x - cx) * .78, cy + (y - cy) * .78, over(cx + (x - cx) * .78, cy + (y - cy) * .78) + .17) for x, y in pts]
            mid_ = (cx, cy, over(cx, cy) + .2)
            for i in range(6):
                k = (i + 1) % 6
                face([lo[i], lo[k], hi[k], hi[i]], "sshellL:bone")
                face([hi[i], hi[k], mid_], "sshellM:bone")
        for y in (-1.5, .6, 2.7):
            plate_(0, y, 1.08, 0, 1.0, 1.08)
        for s in SIDES:
            for y in (-1.5, .6, 2.6):
                plate_(s * 1.9, y, .98, pi / 6, 1.0 if y == .6 else .86, 1.05)
        # neck and head
        shape = S.join(S.limb([(0, -2.2, 1.7), (0, -3.5, 1.95), (0, -4.2, 2.3)], [1.0, .82, .8]), S.ball((0, -4.75, 2.55), (1.08, 1.18, .98)), S.ball((0, -5.45, 2.28), (.72, .62, .6)), k=.35)
        shape = S.cut(shape, S.block((0, -6.1, 2.08), (1.25, 1.3, .1), .04), k=.06)
        S.sculpt(shape, (-1.3, -6.2, .5), (1.3, -2.0, 3.7), SKIN, 620, 54, tone=lambda q: SKINL if q[2] < 1.75 and q[1] < -2.6 else "sinside:skin" if q[1] > -6.05 and q[1] < -5.3 and 2.0 < q[2] < 2.16 and abs(q[0]) < .6 else None)
        for s in SIDES:
            eye(s, .78, -5.15, 2.92, .4, 50)
            kit.ball((s * .2, -6.03, 2.48), .05, SKIND, n=5)
            for x, y, z, r in ((.55, -4.4, 3.4, .2), (.2, -4.9, 3.5, .17), (.95, -4.2, 2.9, .18)):       # freckles
                with at((s * x, y, z)):
                    n_ = Vector((s * x / 1.1, (y + 4.75) / 1.2, (z - 2.55))).normalized()
                    w_ = n_.to_track_quat('Z', 'Y')
                    face([tuple(n_ * .04 + w_ @ Vector((cos(i * pi / 3) * r, sin(i * pi / 3) * r, 0))) for i in range(6)], SKIND)
            # back flippers and tail belong to the body
            paddle([(s * 1.7, 3.2, 1.25), (s * 2.7, 4.3, 1.1), (s * 3.3, 5.5, .8)], (.75, .85, .3), .26)
        sweep([(0, 4.1, 1.25), (0, 5.0, 1.05)], [.3, .05], SKIN, 5)


def paddle(pts, wide, thick, spots=True):
    """A flipper: flat, rounded, with a lighter edge below."""
    path = curve(pts, 3)
    n = len(path) - 1
    rings = []
    for i, p in enumerate(path):
        t = i / n
        w = wide[0] + (wide[1] - wide[0]) * min(1, t * 2) if t < .5 else wide[1] + (wide[2] - wide[1]) * (t - .5) * 2
        way = (Vector(path[min(n, i + 1)]) - Vector(path[max(0, i - 1)])).normalized()
        side = way.cross(Vector((0, 0, 1))).normalized()
        up = side.cross(way).normalized()
        h = thick * (1 - .55 * t)
        rings.append([tuple(Vector(p) + side * a * w + up * b * h) for a, b in ((-1, 0), (-.55, 1), (.55, 1), (1, 0), (.55, -.8), (-.55, -.8))])
    bm = bmesh.new()
    vs = [[bm.verts.new(p) for p in r] for r in rings]
    for a, b in zip(vs, vs[1:]):
        for i in range(6):
            f = bm.faces.new((a[i], a[(i + 1) % 6], b[(i + 1) % 6], b[i]))
            f.material_index = 1 if i in (3, 4, 5) else 0
    for v in (vs[0], vs[-1]):                              # the ends are not flat, so they close round a middle
        m_ = bm.verts.new(sum((Vector(p.co) for p in v), Vector()) / len(v))
        for i in range(len(v)):
            bm.faces.new((v[i], v[(i + 1) % len(v)], m_))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, [SKIN, SKINL], 45)
    if spots:
        q = kit.random.Random(len(path))
        for i in range(1, n):
            a, b = Vector(rings[i][1]), Vector(rings[i][2])
            c, d = Vector(rings[min(n, i + 1)][1]), Vector(rings[min(n, i + 1)][2])
            up = (b - a).cross(c - a).normalized()
            up = up if up.z > 0 else -up
            for t in ((.18, .82) if i % 2 else (.5,)):
                m_ = (a.lerp(b, t) + c.lerp(d, t)) / 2
                r = .2 * (b - a).length
                e1, e2 = (b - a).normalized(), (c - a).normalized()
                ring = [tuple(m_ + up * .045 + e1 * cos(k * pi / 3) * r + e2 * sin(k * pi / 3) * r) for k in range(6)]
                nn = (Vector(ring[1]) - Vector(ring[0])).cross(Vector(ring[2]) - Vector(ring[1]))
                face(ring if nn.z > 0 else ring[::-1], SKIND)


def flipper(s):
    with turned():
        paddle([(s * 2.1, -2.0, 1.4), (s * 3.3, -2.35, 1.3), (s * 4.2, -1.35, 1.0), (s * 4.65, .3, .55)], (.6, .78, .25), .3)


def findwhale():
    # long from the chin at y -28 to the tail at y 30
    body = S.limb([(0, -21, 7.6), (0, -12, 7.6), (0, -2, 7.8), (0, 9, 8.6), (0, 19, 10.8), (0, 27, 13.6)], [5.4, 6.6, 6.5, 4.6, 2.5, 1.1])
    head = S.ball((0, -19.5, 7.0), (6.5, 9.2, 5.9))
    shape = S.join(body, head, S.ball((0, 3.5, 13.9), (.7, 2.0, 1.5), (-30, 0, 0)), k=1.6)
    # the line between the blue back and the pale belly runs up to the corner of the mouth
    line = lambda p: p[:, 2] - (6.0 + np.clip((p[:, 1] + 28) / 14, 0, 1) * 1.0 - np.clip((p[:, 1] + 11) / 16, 0, 1) * 3.6 + .0)
    def tone(q):
        return "sbelly:skin" if line(np.array([q], 'f'))[0] < 0 and q[1] < 14 else None
    S.sculpt(shape, (-7.4, -31.5, .4), (7.4, 29, 16.2), "swhale:hide", 3300, 120, tone=tone, lines=(line,))
    # pleats of the throat
    for k in range(-5, 6):
        pts = []
        for y in between(-26.0, -4.0 - abs(k) * .7, 7):
            x = k * 1.02 * math.sqrt(max(.05, 1 - ((y + 15) / 15.5) ** 2))
            p = S.touch(shape, (x, y, -3), (0, 0, 1), 14)
            if p and line(np.array([p], 'f'))[0] < -.3:
                pts.append((p[0], p[1], p[2] - .03))
        if len(pts) > 2:
            sweep(pts, .2, "sbellyD:skin", 4, caps=False, angle=70)
    # smiling mouth, eyes
    for s in SIDES:
        pts = []
        for y, z in ((-27.6, 6.3), (-25.2, 6.45), (-21.6, 6.65), (-17.8, 6.9), (-15.0, 7.1), (-13.6, 8.0)):
            p = S.touch(shape, (s * 12, y, z), (-s, 0, 0), 13)
            if p:
                pts.append((p[0] + s * .02, p[1], p[2]))
        sweep(pts, [.1, .32, .36, .36, .32, .16], "sdark:coat", 5, angle=70)
        p = S.touch(shape, (s * 12, -12.6, 9.0), (-s, 0, 0), 13)
        eye(s, abs(p[0]) - .1, p[1], p[2], 1.45, 72)
        sweep([(p[0] + s * .1, p[1] - 1.7, p[2] + 1.15), (p[0] + s * .05, p[1], p[2] + 1.95), (p[0] - s * .05, p[1] + 1.7, p[2] + 1.2)], [.18, .32, .16], "swhaleD:skin", 5)
        # flippers
        blade([(s * 5.4, -8.5, 4.8), (s * 9.6, -6.2, 2.6), (s * 12.6, -1.6, 1.0)], (3.2, 2.9, .7), .7)
        # tail
        blade([(s * .2, 26.4, 13.3), (s * 4.2, 27.8, 14.6), (s * 8.4, 31.0, 14.9)], (2.2, 2.0, .35), .45)
    q = kit.random.Random(9)
    for cx, cy in ((-2.5, -22), (2.9, -17), (-3.4, -4), (3.2, 6)):        # barnacles on the back
        for _ in range(5):
            x, y = cx + q.uniform(-1.3, 1.3), cy + q.uniform(-1.3, 1.3)
            p = S.touch(shape, (x, y, 18), (0, 0, -1), 14)
            if p:
                with at(p, (-90, 0, 0)):
                    lathe([(.5, -.05), (.3, .36), (.2, .34), (0, .2)], [BARN, BARN, "sbarnD:coat"], rot=(90, 0, 0), n=7, angle=35)
    for x in (-.5, .5):
        p = S.touch(shape, (x, -17.5, 18), (0, 0, -1), 14)
        kit.ball((p[0], p[1], p[2]), (.32, .7, .14), "swhaleD:skin", n=8)


def blade(pts, wide, thick):
    """A fin of the whale, blue above and below."""
    path = curve(pts, 4)
    n = len(path) - 1
    rings = []
    for i, p in enumerate(path):
        t = i / n
        w = wide[0] + (wide[1] - wide[0]) * t * 2 if t < .5 else wide[1] + (wide[2] - wide[1]) * (t * 2 - 1) ** 1.5
        way = (Vector(path[min(n, i + 1)]) - Vector(path[max(0, i - 1)])).normalized()
        side = way.cross(Vector((0, 0, 1))).normalized()
        up = side.cross(way).normalized()
        h = thick * (1 - .6 * t)
        rings.append([tuple(Vector(p) + side * a * w + up * b * h) for a, b in ((-1, 0), (-.6, .8), (0, 1), (.6, .8), (1, 0), (.6, -.8), (0, -1), (-.6, -.8))])
    bm = bmesh.new()
    vs = [[bm.verts.new(p) for p in r] for r in rings]
    for a, b in zip(vs, vs[1:]):
        for i in range(8):
            bm.faces.new((a[i], a[(i + 1) % 8], b[(i + 1) % 8], b[i])).material_index = int(i >= 4)
    for v in (vs[0], vs[-1]):                              # the ends are not flat, so they close round a middle
        m_ = bm.verts.new(sum((Vector(p.co) for p in v), Vector()) / len(v))
        for i in range(len(v)):
            bm.faces.new((v[i], v[(i + 1) % len(v)], m_))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, ["swhale:hide", "swhaleL:skin"], 70)


MODELS = {"SeaTurtle": seaturtle, "FlipperL": lambda: flipper(-1), "FlipperR": lambda: flipper(1), "FindWhale": findwhale}

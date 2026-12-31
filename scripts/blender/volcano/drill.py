"""The crater drill and its bit: a yellow frame on four legs over a pool of lava, engines on two banks of rock."""
import random as _random
from lavakit import *  # noqa: F403

S = (-1, 1)
PAINT, PAINTD, RUSTY = "vyel:vpaint", "vyelD:vpaint", "vrustD:vpaint"
DARK, METAL, HOSE = "vblack:coat", "vsteelD:vscrew", "vhose:rubber"
STONE, STONED, STONEL = "vrock:vglow", "vrockD:vglow", "vrockL:vglow"
LAVA = "vorange:vlava"


def rot_at(p, way):
    """Local z runs along way."""
    q = Vector(way).to_track_quat("Z", "Y").to_matrix().to_4x4()
    kit.STACK.append(kit.STACK[-1] @ Matrix.Translation(p) @ q)


def pin(p, way, r=1.2):
    """A great bolt in its washer on a plate."""
    rot_at(p, way)
    lathe([(r, -.1), (r, .22), (r * .86, .36), (0, .36)], PAINTD, n=12, angle=40)
    lathe([(r * .62, .3), (r * .62, .75), (r * .48, .9), (0, .9)], "vsteel:vscrew", n=6, angle=30)
    kit.STACK.pop()


def stub(p, way, r=.22, m="vsteelD:coat"):
    rot_at(p, way)
    lathe([(r, 0), (r * .9, r * .7), (0, r)], m, n=5, angle=70)
    kit.STACK.pop()


def housing(c, size, m, r=1., b=.4, seg=3, bseg=2):
    """A box with big round corners, by the middle of its underside."""
    kit.rbox(c, size, m, r, b, seg=seg, bseg=bseg)


def boulder(c, s, m, seed, turn=0., lean=0.):
    """A block of broken basalt that stands upright: six to seven sides, a slanted top and soft edges."""
    r = _random.Random(seed)
    n = r.choice((6, 7))
    bm = bmesh.new()
    rings = []
    for z, k in ((0, 1.06), (.62, 1.0), (.93, .8)):
        rings.append([(cos(2 * pi * (i + .5) / n + turn) * k * (.92 + .16 * _random.Random(seed * 31 + i).random()) * s[0] / 2 * 1.08,
                       sin(2 * pi * (i + .5) / n + turn) * k * (.92 + .16 * _random.Random(seed * 17 + i).random()) * s[1] / 2 * 1.08,
                       z * s[2] * (1 + (.16 * sin(i * 2 * pi / n + seed) if z else 0))) for i in range(n)])
    rows = [[bm.verts.new((x + lean * z * cos(turn), y + lean * z * sin(turn), z)) for x, y, z in ring] for ring in rings]
    for a, b in zip(rows, rows[1:]):
        for i in range(n):
            j = (i + 1) % n
            bm.faces.new((a[i], a[j], b[j], b[i]))
    top = bm.verts.new((lean * s[2] * cos(turn), lean * s[2] * sin(turn), s[2]))
    for i in range(n):
        bm.faces.new((rows[-1][i], rows[-1][(i + 1) % n], top))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    with at(c):
        emit(bm, m, 28)


def ripple(a, r):
    """Height of the lava and of the bed around it."""
    v = Vector((cos(a) * r, sin(a) * r, 0))
    lump = kit.noise.noise(v * .42 + Vector((3, 1, 7))) * .75 + kit.noise.noise(v * .95) * .3
    wave = .26 * cos(r * 1.9 - .6) * math.exp(-r * .16)
    if r < 7.2:
        return max(.25, .95 + (lump + wave) * min(1, r / 2.5) - r * .05)
    return max(.03, (.62 + lump * .8) * max(0, 1 - (r - 7.2) / 3.0))


def tongue(a, r0, out, h, w, m):
    """A thick round splash that leaps out of the pool: broad at the root, and a round drop at the tip."""
    d = Vector((cos(a), sin(a), 0))
    pts, rs = [], []
    for i in range(7):
        t = i / 6
        pts.append(tuple(d * (r0 + out * t) + Vector((0, 0, .35 + h * (1.55 * t - .62 * t * t)))))
        rs.append(w * (1.75, 1.2, .9, .72, .6, .46, .16)[i])
    sweep(pts, rs, m, 6, angle=85)
    p = Vector(pts[-1]) + d * w * .2
    ico(tuple(p), (w * .5, w * .5, w * .55), m, 1, angle=90)


def lava():
    n = 40
    radii = (0, 1.4, 2.2, 3.0, 3.8, 4.6, 5.4, 6.3, 7.2, 8.4, 10.2)
    bm = bmesh.new()
    mid = bm.verts.new((0, 0, 1.1))
    rows = []
    for r in radii[1:]:
        rows.append([bm.verts.new((cos(2 * pi * i / n) * r, sin(2 * pi * i / n) * r, ripple(2 * pi * i / n, r))) for i in range(n)])
    for i in range(n):
        bm.faces.new((mid, rows[0][i], rows[0][(i + 1) % n]))
    for a, b in zip(rows, rows[1:]):
        for i in range(n):
            j = (i + 1) % n
            bm.faces.new((a[i], b[i], b[j], a[j]))
    emit(bm, LAVA, 85)
    # the crown that the bit throws up: a ring with round lobes
    k = 32
    crown = []
    for r, z, lobe in ((1.4, .6, 0), (1.7, .95, .05), (2.4, 1.15, .3), (3.1, 1.2, .6), (3.35, 1.05, .6), (3.0, .9, .3), (2.9, .5, 0)):
        ring = []
        for i in range(k):
            a = 2 * pi * i / k
            up = max(0, cos(a * 8 + .6 * sin(a * 3))) ** .7 * (1 + .4 * sin(a * 3 + 1))
            ring.append((cos(a) * (r + .35 * up * (lobe > .5)), sin(a) * (r + .35 * up * (lobe > .5)), z + lobe * up))
        crown.append(ring)
    bm = bmesh.new()
    vs = [[bm.verts.new(p) for p in ring] for ring in crown]
    for a, b in zip(vs, vs[1:]):
        for i in range(k):
            j = (i + 1) % k
            bm.faces.new((a[i], a[j], b[j], b[i])[::-1])
    emit(bm, LAVA, 85)
    lathe([(0, 1.3), (.9, 1.24), (1.5, 1.04)], WARM, n=16, angle=85)
    for i in range(9):
        a = i * 2 * pi / 9 + .25 + .15 * sin(i * 5)
        tongue(a, 3.1 + .5 * (i % 2), 1.3 + .5 * (i * 5 % 3), 1.2 + .6 * (i * 7 % 3), .5 + .08 * (i % 3), LAVA if i % 3 else FIRE)
    for i in range(12):                                   # bubbles that swell out of the lava
        a = i * 2.399 + .4
        r = 4.0 + (i * 5 % 7) * .45
        q = .42 + .13 * (i % 3)
        ico((cos(a) * r, sin(a) * r, ripple(a, r) + .05), (q, q, q * .85), (WARM, LAVA, FIRE)[i % 3], 1, angle=90)


def rocks():
    # the broken rim of the crater, low in front and high at the back
    for i in range(19):
        a = -pi / 2 + (i + .5) * 2 * pi / 19
        back = .5 - .5 * cos((i + .5) * 2 * pi / 19)      # 0 in front, 1 behind
        r = 9.0 + .35 * (i % 2)
        h = 1.5 + 2.6 * back + .7 * (i % 3 == 1)
        boulder((cos(a) * r, sin(a) * r, 0), (3.3, 3.5 + .4 * (i % 2), h), (STONED, STONE, STONED)[i % 3], 40 + i, a, .22)
        if back > .3 and i % 2:
            boulder((cos(a + .17) * 11.0, sin(a + .17) * 11.0, 0), (3.2, 3.4, h + .9), STONE, 90 + i, a, .12)
    # banks: two terraces of upright blocks under a floor of stone
    for sx in S:
        box((sx * 14.7, 0, 1.6), (7.8, 25.6, 3.1), "vrockD:crag", .3, seg=1)
        box((sx * 14.7, 0, 3.12), (7.6, 25.4, .36), BLOCKD, .1, seg=1)
        for i in range(8):                                # outer side
            y = -11.9 + i * 3.4
            boulder((sx * 18.4, y, 0), (3.1, 3.7, 3.3 + .25 * (i % 3)), (STONE, STONED, STONEL)[i * 2 % 3], 200 + i + 20 * sx, i * .7)
        for i in range(6):                                # inner side, over the pool
            y = -11.4 + i * 4.5
            boulder((sx * 11.2, y, 0), (2.7, 4.6, 3.3 + .25 * (i % 2)), (STONED, STONE)[i % 2], 240 + i + 20 * sx, i * .9)
        for sy in S:                                      # front and back
            for i in range(3):
                boulder((sx * (12.0 + i * 2.8), sy * 13.6, 0), (3.2, 3.0, 3.25 + .3 * (i % 2)), (STONE, STONEL, STONED)[(i + (sy > 0)) % 3], 280 + i + 9 * sx + 3 * sy, i * 1.1)
        for x, y, w, d in ((17.6, -13.2, 1.9, 1.1), (18.7, -7.6, 1.0, 2.0), (18.7, 6.2, 1.0, 2.2), (14.0, -13.9, 1.6, .9), (17.4, 13.3, 1.9, 1.0)):
            ico((sx * x, y, 3.35), (w, d, .3), "vmoss:moss", 1, angle=80)
        rail([(sx * 18.6, -3.2, 3.3), (sx * 18.6, -13.5, 3.3), (sx * 10.8, -13.5, 3.3)], 1.9, 2.6, m=PAINT, w=.3, base=.2)
        rail([(sx * 18.6, 13.5, 3.3), (sx * 11.6, 13.5, 3.3)], 1.9, 2.4, m=PAINT, w=.3, base=.2)
    # a low wall of rock closes the ring behind
    for i in range(6):
        x = -8.0 + i * 3.2
        boulder((x, 15.6 - .012 * x * x, 0), (3.5, 3.2, 2.6 + .7 * (i * 2 % 3)), (STONE, STONED, STONEL)[i % 3], 320 + i, i)
    for i, (x, y, w, h) in enumerate(((-8.2, -13.6, 2.6, 1.5), (8.4, -13.2, 2.8, 1.7), (-6.4, -11.9, 1.8, 1.0), (6.3, -12.2, 1.7, .9))):
        boulder((x, y, 0), (w, w * 1.1, h), STONED if i % 2 else STONE, 350 + i, i)


def engine(sx, sy):
    """A bulky motor behind a leg: round yellow housing, dark mouth with bellows, a cage of thick pipe, exhaust and hoses."""
    y0 = sy * 4.9
    with at((sx * 16.1, y0, 3.3), (0, 0, 0 if sx > 0 else 180)):    # local x points outwards
        f = sy * sx                                                  # local y that points away from the middle
        box((0, 0, .45), (5.4, 7.0, .9), DARK, 0)
        housing((-.1, 0, .8), (4.9, 5.2, 4.3), PAINT, 1.0, .55, 2)
        housing((.2, -f * 2.3, .8), (4.2, 2.2, 3.1), PAINTD, .8, .4, 2, 1)
        # the dark mouth on the outer side
        with at((2.3, .2, 2.95), (0, 90, 0)):
            housing((0, 0, 0), (3.1, 3.9, .32), "vrustD:vpaint", .7, .12, 2, 1)
            housing((0, 0, .1), (2.4, 3.1, .3), DARK, .55, .1, 2, 1)
        for k in range(4):
            box((2.76, .2, 1.95 + k * .62), (.2, 2.7, .2), "vsteelD:coat", 0)
        # bellows and a flange towards the leg
        rot_at((-.2, f * 2.4, 2.9), (0, f, 0))
        prof = [(1.75, 0), (1.75, .35)]
        for k in range(3):
            prof += [(1.15, .47 + k * .48), (1.5, .71 + k * .48)]
        prof += [(1.1, 1.95), (.8, 2.2), (0, 2.2)]
        lathe(prof, [PAINTD, PAINTD, DARK] + ["vsteelD:coat", DARK] * 3 + ["vsteelD:coat"] * (len(prof) - 10), n=11, angle=50)
        kit.STACK.pop()
        # a cylinder head with fins lies across the top
        rot_at((-.1, -2.5, 5.7), (0, 1, 0))
        prof = [(0, 0), (.8, 0), (1.1, .25)]
        for k in range(3):
            prof += [(1.05, .6 + k * 1.35), (1.48, .72 + k * 1.35), (1.48, 1.35 + k * 1.35), (1.05, 1.47 + k * 1.35)]
        prof += [(1.1, 4.75), (.8, 5.0), (0, 5.0)]
        lathe(prof, "vrust:vpaint", n=10, angle=45)
        kit.STACK.pop()
        # the cage of thick pipe around it
        for x in (-1.7, 1.7):
            loop = soft([(x, -2.3, 4.6), (x, -2.3, 7.7), (x, 2.3, 7.7), (x, 2.3, 4.6)], 1.0, 2)
            sweep(loop, .38, RUSTY, 6, angle=70)
        for y in (-1.5, 1.5):
            rod_ = [(-1.7, y, 7.7), (1.7, y, 7.7)]
            sweep(rod_, .3, RUSTY, 5, angle=70)
        # exhaust: up from the back, bent outwards, black at the mouth
        e = -f * 2.5
        path = curve([(1.3, e, 3.6), (1.3, e, 6.4), (1.45, e, 8.0), (2.2, e - f * .3, 8.7)], 2)
        sweep(path, .42, "vsteelD:vscrew", 7, angle=70, caps=False)
        torus((1.3, e, 5.0), .46, .14, BRASS, n=8, k=4)
        rot_at(path[-1], (Vector(path[-1]) - Vector(path[-2])).normalized())
        lathe([(.42, -.1), (.58, .05), (.58, .4), (.42, .42), (0, .1)], DARK, n=8, angle=50)
        kit.STACK.pop()
        # copper pipes on the inner side and a gauge
        for k in (0,):
            sweep(curve([(-2.4, -1.4 + k * .9, 1.0), (-2.95, -1.4 + k * .9, 2.0), (-2.9, -1.4 + k * .9, 4.0), (-1.6, -1.2 + k * .9, 5.3)], 2), .26, COPPER, 5)
        rot_at((2.45, f * 1.9, 4.4), (1, 0, .35))
        lathe([(.62, -.3), (.62, .18), (.5, .26), (0, .26)], BRASS, n=9, angle=40)
        lathe([(0, .3), (.46, .3)], "vice:coat", n=9)
        kit.STACK.pop()
        for y in (-2.1, 2.1):
            for x in (-1.8, 1.6):
                stub((x, y, 5.05), (0, 0, 1), .2)


def leg(sx, sy):
    foot, top = Vector((sx * 13.0, sy * 10.4, 6.3)), Vector((sx * 8.0, sy * 5.7, 17.4))
    # its stone block and the yellow shoe with two cheeks
    box((sx * 13.1, sy * 10.5, 3.85), (6.0, 5.2, 1.5), "vrockL:sett", .3, seg=1)
    housing((sx * 13.0, sy * 10.4, 4.5), (5.0, 4.6, 1.0), PAINTD, .5, .2, 2, 1)
    for s in S:
        with at((sx * 13.0, sy * 10.4 + s * 1.75, 6.9)):
            kit.plate([(-2.2, -1.9), (2.2, -1.9), (2.2, .7), (1.2, 1.9), (-1.2, 1.9), (-2.2, .7)], .9, PAINT, (0, .45, 0), (90, 0, 0), .14, 1)
        pin((sx * 13.0, sy * 10.4 + s * 2.2, 6.95), (0, s, 0), 1.15)
        for dx in (-1.6, 1.6):
            stub((sx * 13.0 + dx, sy * 10.4 + s * 2.2, 5.5), (0, s, 0), .24)
    # the beam: a channel with raised borders on every side
    d = (top - foot).normalized()
    side = Vector((0, 1, 0)).cross(d).normalized()
    ahead = d.cross(side)
    m = Matrix((side, ahead, d)).transposed().to_4x4()
    kit.STACK.append(kit.STACK[-1] @ Matrix.Translation(foot) @ m)
    long = (top - foot).length
    box((0, 0, long / 2), (3.3, 2.7, long), PAINT, .22, seg=1)
    for x in S:
        box((x * 1.65, 0, long / 2), (.65, 3.5, long - .6), PAINT, .2, seg=1)
        for z in (.42, .7):
            stub((x * 1.97, 1.0, long * z), (x, 0, 0), .22)
            stub((x * 1.97, -1.0, long * z), (x, 0, 0), .22)
    box((0, 0, long * .3), (4.2, 3.8, .7), PAINTD, .18, seg=1)
    for y in S:
        box((0, y * 1.38, long * .56), (1.7, .25, long * .3), "vrustD:vpaint", 0)
    kit.STACK.pop()
    # the joint in the crosshead: eight sided, with a pin on both free faces
    oct_ = [(-2.6, -1.3), (-1.4, -2.5), (1.4, -2.5), (2.6, -1.3), (2.6, 1.3), (1.4, 2.5), (-1.4, 2.5), (-2.6, 1.3)]
    kit.plate(oct_, 4.4, PAINT, (sx * 8.1, sy * 5.7 + 2.2, 17.6), (90, 0, 0), .35, 1)
    pin((sx * 8.1, sy * 7.9, 17.6), (0, sy, 0), 1.5)
    pin((sx * 10.7, sy * 5.7, 17.6), (sx, 0, 0), 1.15)
    for dx, dz in ((-1.7, 1.5), (1.7, 1.5), (-1.7, -1.5), (1.7, -1.5)):
        stub((sx * 8.1 + dx, sy * 7.9, 17.6 + dz), (0, sy, 0), .26)


def head():
    for s in S:
        box((0, s * 5.9, 17.5), (12.0, 2.6, 2.9), PAINT, .3, seg=1)
        box((s * 8.1, 0, 17.5), (2.6, 7.4, 2.9), PAINTD, .3, seg=1)
        for z in (16.25, 18.75):
            box((0, s * 6.9, z), (11.6, 1.2, .45), PAINTD, 0)
        box((0, s * 7.1, 17.5), (3.0, .8, 3.0), PAINT, .25, seg=1)
        pin((0, s * 7.5, 17.4), (0, s, 0), .95)
        for x in (-4.2, -3.1, 3.1, 4.2):
            stub((x, s * 7.2, 17.5), (0, s, 0), .24)
        for x in (-4.6, 4.6):                              # rusty struts to the motor
            cylb((x * 1.25, s * 4.0, 19.3), (x * .7, s * 2.6, 20.6), .45, RUSTY, 7, .08)
    # the drum of the motor
    lathe([(0, 15.6), (5.0, 15.6), (5.2, 16.0), (5.2, 18.9), (5.0, 19.1), (5.0, 21.2), (5.35, 21.35), (5.35, 21.95), (4.9, 22.25), (2.2, 22.35), (2.2, 22.75), (1.9, 22.95), (0, 23.0)],
          [DARK, METAL, PAINTD, METAL, METAL, "vrustD:vpaint", "vrustD:vpaint", METAL, METAL, "vrustD:vpaint", "vrustD:vpaint", METAL], n=20, angle=40)
    for i in range(8):
        a = i * pi / 4 + pi / 8
        with at((0, 0, 0), (0, 0, a * 180 / pi)):
            box((5.05, 0, 20.1), (.45, .7, 2.3), "vsteel:vscrew", .1, seg=1)
            stub((4.0, 0, 22.3), (0, 0, 1), .26)
    for a in (-62, -118):
        with at((0, 0, 0), (0, 0, a)):
            sweep(soft([(5.0, 0, 19.9), (5.75, 0, 19.9), (5.75, 0, 21.2), (5.75, .9, 21.2), (5.0, .9, 21.2)], .3, 1), .2, "vyel:vpaint", 5)
    for sx in S:                                           # lamps under the front beam
        beam((sx * 5.0, -6.2, 16.2), (sx * 5.0, -6.2, 15.6), .2, IRON)
        lantern((sx * 5.0, -6.2, 15.7), 1.1)
        for sy in S:                                       # hoses from the engines to the motor
            sweep(curve([(sx * 15.6, sy * 5.6, 9.9), (sx * 15.0, sy * 6.2, 13.0), (sx * 12.2, sy * 4.6, 18.2), (sx * 8.4, sy * 2.8, 20.9), (sx * 4.8, sy * 1.6, 20.2)], 3), .42, HOSE, 6, angle=80)
            sweep(curve([(sx * 16.6, sy * 3.4, 9.6), (sx * 15.4, sy * 3.0, 14.0), (sx * 11.0, sy * 2.0, 18.0), (sx * 7.0, sy * 1.2, 19.6), (sx * 4.9, sy * .8, 19.7)], 3), .26, "vcopper:rubber", 5, angle=80)
            torus((sx * 15.6, sy * 5.6, 9.9), .46, .16, BRASS, n=8, k=4)


def craterdrill():
    lava()
    rocks()
    for sx in S:
        for sy in S:
            leg(sx, sy)
            engine(sx, sy)
    head()


def bit():
    """The screw, straight above the pool. Its own part, so that the game can turn it."""
    lathe([(0, 16.9), (4.0, 16.8), (4.0, 15.8), (4.35, 15.6), (4.35, 14.5), (3.1, 14.3)], [METAL, METAL, METAL, BRASS, METAL], n=22, angle=35)
    core = lambda z: .2 + 2.95 * max(0, (z - .9) / 13.6) ** .85
    lathe([(core(z), z) for z in (14.5, 12.5, 10.5, 8.5, 6.5, 4.5, 3.0, 1.8)] + [(0, .7)], METAL, n=18, angle=60)
    turns, per = 5.0, 24
    n = int(turns * per)
    bm = bmesh.new()
    rings = []
    for i in range(n + 1):
        t = i / n
        a = i * 2 * pi / per
        z = 14.2 - 12.6 * t ** .92
        c = core(z)
        out = c + (1.7 - .95 * t) * min(1, .35 + i / 9, .15 + (n - i) / 12)
        th = .95 - .45 * t
        pts = [(c * .9, z + th * .8), (out - .12, z + th * .28), (out, z + th * .1), (out, z - th * .2), (out - .12, z - th * .34), (c * .9, z - th * .75)]
        rings.append([bm.verts.new((cos(a) * r, sin(a) * r, h)) for r, h in pts])
    k = len(rings[0])
    for i in range(n):
        for j in range(k):
            f = bm.faces.new((rings[i][j], rings[i + 1][j], rings[i + 1][(j + 1) % k], rings[i][(j + 1) % k]))
            f.material_index = 1 if j in (1, 2, 3) else 0
    bm.faces.new(rings[0]), bm.faces.new(rings[-1][::-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, [METAL, "vsteel:vscrew"], 50)


DRILL = {"CraterDrill": craterdrill, "DrillBit": bit}

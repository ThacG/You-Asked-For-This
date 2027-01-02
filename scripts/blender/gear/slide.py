"""The emergency slide: one straight piece of five studs, its rounded end, the same piece without air, the fat roll it comes out of, and the
little case for all of it, closed for the hand, and as box and lid for the floor. Whatever lies in the world is modelled as large as it is, the
case five times too large. A piece begins at the origin and runs to -y, its lane lies at z 0. Front -Y, Z up."""
import numpy as np
from gearkit import *  # noqa: F403

TUBE, LANE, GRIPS, RIB, PATCH = "graft:raft", "graftI:raft", "graftG:raft", "graftI:raft", "graftP:raft"
SKINB, SEAM, HANDLE = "gcase:leather", "gcaseD:leather", "graftG:raft"
LONG, OFF, R, UPZ = 5.0, 2.95, .95, .34                                                 # of a piece, from the middle to a tube, how fat it is, how high


def tube_(pts, r, n=16):
    """A fat tube along a path, one radius for each point. Its seams are painted."""
    P = [Vector(p) for p in pts]
    rows = []
    for i, p in enumerate(P):
        t = (P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]).normalized()
        x = t.cross(Vector((0, 0, 1))).normalized()
        y = x.cross(t)
        rows.append([tuple(p + (x * cos(2 * pi * j / n) + y * sin(2 * pi * j / n)) * r[i]) for j in range(n)])
    return rows


def chevron(y, z=.06, k=1.):
    """A raised arrow head that says which way is down."""
    w, a, t = 1.05 * k, .62 * k, .52 * k
    pts = [(-w, y + a), (-w, y + a - t), (0, y - t), (w, y + a - t), (w, y + a), (0, y)]
    plate(pts[::1], .16, GRIPS, (0, 0, z), b=.06, seg=2)


def lane(y0, y1, nx=8, ny=6, sag=.10):
    """The ivory cloth between both tubes, hanging through a little. Seen from above, and from below."""
    def z(x, y):
        return -sag * (1 - (x / 2.5) ** 2) + .035 * sin(x * 2.3 + y * 1.9) * (abs(x) < 2.3)
    rows = [[(2.5 - 5. * i / nx, y0 + (y1 - y0) * j / ny, z(2.5 - 5. * i / nx, y0 + (y1 - y0) * j / ny)) for i in range(nx + 1)] for j in range(ny + 1)]
    grid(rows, LANE, 60)
    grid([[(x, y, zz - .14) for x, y, zz in r[::-1]] for r in rows], RIB, 60)


def ribs(ys):
    for y in ys:
        with at((0, y, -.46), (0, 90, 0)):
            lathe([(0, -2.55), (.32, -2.45), (.42, -2.1), (.44, 0), (.42, 2.1), (.32, 2.45), (0, 2.55)], RIB, n=10, angle=80)


def patch(x, y, r=.97):
    """Two strips of tape on a tube, where somebody mended it."""
    for turn, lift in ((40, .03), (-48, .06)):
        rows = []
        for j in range(3):
            row = []
            for i in range(6):
                u, v = (i / 5 - .5) * 1.5, (j / 2 - .5) * .38
                a, b = u * cos(rad(turn)) - v * sin(rad(turn)), u * sin(rad(turn)) + v * cos(rad(turn))
                if i in (0, 5):
                    b += (.05 if j % 2 else -.05)
                q = a / r + .55
                row.append((x + (r + lift) * sin(q) * (1 if x > 0 else -1), y + b, UPZ + (r + lift) * cos(q)))
            rows.append(row)
        grid(rows, PATCH, 70, inside=x < 0)


def segment():
    for s in (-1, 1):
        ys = [0, .02, .30, .34, .52, 1.3, 2.2, 2.46, 2.54, 2.8, 3.7, 4.5, 4.76, 5.0]
        rr = [.98, 1.05, 1.05, .93, .97, 1.0, .97, .90, .90, .97, 1.0, .97, .94, .92]
        rows = tube_([(s * OFF, -y, UPZ) for y in ys], [R * q for q in rr])
        grid([r_[::-1] for r_ in rows], TUBE, 70, closed=True)
        for y, face_, q in ((0, 1, .98), (-LONG, -1, .92)):
            disc_ = [(s * OFF + R * q * cos(2 * pi * j / 16), y, UPZ + R * q * sin(2 * pi * j / 16)) for j in range(16)]
            face(disc_[::-1] if face_ > 0 else disc_, RIB)
    lane(0, -LONG)
    ribs((-.62, -1.87, -3.12, -4.37))
    chevron(-1.9), chevron(-4.3)
    patch(OFF, -3.3)


def end():
    """The last piece: both tubes meet round its front, which lies flatter, so that one gets off it."""
    line, rr = [], []
    for y in (0, .02, .30, .34, .55, 1.4):
        line.append((-OFF, -y, UPZ)), rr.append({0: .98, .02: 1.05, .30: 1.05, .34: .93}.get(y, 1.) * R)
    for i in range(0, 15):
        a = pi * i / 14
        low = sin(a) ** 1.2
        line.append((-OFF * cos(a), -2.3 - 2.55 * sin(a), UPZ - .52 * low)), rr.append(R * (1 - .30 * low) * (.93 if i == 7 else 1))
    for y in (1.4, .55, .34, .30, .02, 0):
        line.append((OFF, -y, UPZ)), rr.append({0: .98, .02: 1.05, .30: 1.05, .34: .93}.get(y, 1.) * R)
    rows = tube_(line, rr)
    grid([r_[::-1] for r_ in rows], TUBE, 70, closed=True)
    for s in (-1, 1):
        face([(s * OFF + R * .98 * cos(2 * pi * j / 16), 0, UPZ + R * .98 * sin(2 * pi * j / 16)) for j in range(16)][::-1], RIB)
    nx, rows = 8, []
    for j in range(7):
        t = j / 6
        y = -4.35 * t
        half = 2.5 if y > -2.3 else max(.3, 2.5 * sqrt_(1 - ((y + 2.3) / 2.45) ** 2))
        rows.append([(half - 2 * half * i / nx, y, -.10 * (1 - (1 - 2 * i / nx) ** 2) - .22 * max(0, t - .5)) for i in range(nx + 1)])
    grid(rows, LANE, 60)
    grid([[(x, yy, zz - .14) for x, yy, zz in r_[::-1]] for r_ in rows], RIB, 60)
    ribs((-.62, -1.87))
    chevron(-1.9), chevron(-3.6, 0, .8)


def sqrt_(v):
    return math.sqrt(max(0., v))


def flat():
    """Without air: limp cloth with folds that run across, as long as a piece, and hardly higher than a hand."""
    nx, ny = 22, 14
    q = np.random.default_rng(5)
    ph = q.uniform(0, 6, 8)
    def z(u, y):
        t = abs(u) - 2.45
        fat = max(0., 1 - ((t - .95) / 1.05) ** 2) if t > -.1 else 0                          # what is left in the tubes
        fold = sin(y * 2.9 + ph[0] + u * .6) * .5 + sin(y * 5.1 + ph[1] - u * .9) * .3 + .2 * sin(u * 4 + y)
        return .09 + fat * (.34 + .20 * fold) + .07 * fold * (t <= 0)
    rows = []
    for j in range(ny + 1):
        y = -LONG * j / ny
        row = []
        for i in range(nx + 1):
            u = 4.45 - 8.9 * i / nx
            w = u * (1 + .025 * sin(y * 3.3 + ph[2]) * (abs(u) > 3.5))
            row.append((w, y, z(u, y)))
        rows.append(row)
    grid(rows, lambda i, j: TUBE if (j < 5 or j >= nx - 5) else LANE, 50)
    grid([[(x, y, max(-.02, zz - .16)) for x, y, zz in r_[::-1]] for r_ in rows[::2]], RIB, 60)
    edge = [[(x, y, max(-.02, zz - .16)) for x, y, zz in r_] for r_ in (rows[0], rows[-1])]
    grid([rows[0], edge[0]], RIB, 60), grid([edge[1], rows[-1]], RIB, 60)
    for k in (0, -1):
        a = [r_[k] for r_ in rows]
        b = [(x, y, max(-.02, zz - .16)) for x, y, zz in a]
        grid([b, a] if k == 0 else [a, b], RIB, 60)
    with at((0, 0, .06)):
        chevron(-1.9, .05), chevron(-4.3, .05)


def roll():
    """Wound up, lying on its side: outside orange, and the ivory lane shows in the spiral. Its axis is x and goes through the origin. radius 2.2."""
    turns, n, half = 3.25, 62, 3.75
    def at_(t):                                                                          # t 0 in the middle, 1 at the loose end
        a = 2 * pi * turns * t
        return .34 + 1.60 * t, -a - 1.15
    def p(t, off):
        r, a = at_(t)
        r += off * (.45 + .55 * min(1, t * 5))
        return r * cos(a), r * sin(a)
    ts = [(i / n) ** .72 for i in range(n + 1)]
    for s in (-1, 1):                                                                    # both faces: a fat orange lip, then the pale cloth
        for off, mat, m in (((.27, .20, .02, -.02), TUBE, (.0, .28, .28, .06)), ((-.02, -.07, -.21, -.25), LANE, (.06, .17, .17, -.02))):
            rows = [[(s * (half + bulge), *p(t, o)) for t in ts] for o, bulge in zip(off, m)]
            grid(rows, mat, 75, inside=s > 0)
    cyl((0, 0, 0), .30, 2 * half + .1, LANE, (0, 90, 0), b=.08, n=10)                     # or one sees through its middle
    last = [t for t in ts if at_(t)[1] <= at_(1)[1] + 2 * pi + .25]
    nx = 8
    outer = [[(-half + 2 * half * i / nx, *p(t, .27 + .05 * sin(i * 1.7 + t * 50) * (0 < i < nx))) for t in last] for i in range(nx + 1)]
    grid(outer, TUBE, 70, inside=True)
    lip_ = [[(-half + 2 * half * i / nx, *p(1, o)) for i in range(nx + 1)] for o in (.27, .02, -.25)]
    grid(lip_[:2], TUBE, 70), grid(lip_[1:], LANE, 70)
    under = [[(-half + 2 * half * i / nx, *p(t, -.25)) for t in ts[-8:]] for i in range(nx + 1)]
    grid(under, LANE, 70)
    for x in (-half * .62, half * .62):                                                  # welded seams round it
        sweep([(x, *p(t, .28)) for t in last[::1]], .07, TUBE, 4, angle=80)
    for turn, lift in ((38, .0), (-46, .04)):                                            # tape, where everybody sees it
        rows = []
        for j in range(3):
            row = []
            for i in range(6):
                u, v = (i / 5 - .5) * 1.7, (j / 2 - .5) * .44
                a, b = u * cos(rad(turn)) - v * sin(rad(turn)), u * sin(rad(turn)) + v * cos(rad(turn))
                q = 2.35 + a / 2.2
                row.append((.4 + b + (.05 if i in (0, 5) and j % 2 else 0), -(1.90 + lift) * sin(q), (1.90 + lift) * -cos(q)))
            rows.append(row)
        grid(rows, PATCH, 70, inside=True)


# The case. All in the same place, closed: 5 wide, 3.2 deep, the lid begins at 2.3 and its hinge is at the back.
W, D, H, TOPZ = 2.5, 1.6, 2.3, 3.62
HINGE = (0, D + .05, H + .03)


def shell(z0, z1, up):
    """Half of the case: four walls and its bottom, rounded, with a dark inside that is open towards the other half."""
    def ring(z, off, n=4):
        r = .32
        return [(x, y, z) for x, y in rounded(-W - off, W + off, -D - off, D + off, r, n)]
    lo = [ring(z0, -.22), ring(z0 + .09, -.05), ring(z0 + .26, 0)] if not up else [ring(z0, 0)]
    hi = [ring(z1, 0)] if not up else [ring(z1 - .26, 0), ring(z1 - .09, -.05), ring(z1, -.22)]
    grid(lo + hi, SKINB, 50, closed=True)
    cap = (lo[0][::-1] if not up else hi[-1])
    face(cap, SKINB)
    rim, floor = (z1, z0 + .3) if not up else (z0, z1 - .3)
    a, b, c = ring(rim, 0), ring(rim, -.2), ring(floor, -.24)
    grid([a, b] if not up else [b, a], SEAM, 50, closed=True)
    grid([b, c] if not up else [c, b], "gcaseI:leather", 50, closed=True)
    face(c if not up else c[::-1], "gcaseI:leather")


def corner(x, y, z, up):
    sx, sy = (1 if x > 0 else -1), (1 if y > 0 else -1)
    box((x - sx * .28, y - sy * .28, z + (.36 if not up else -.36)), (.86, .86, .86), BRASS, .16, seg=1)
    if y < 0:
        screw((x - sx * .30, y + sy * .16, z + (.38 if not up else -.38)), .13, 0, BRASS, 6, False)


def box_():
    shell(0, H, False)
    for x in (-W, W):
        for y in (-D, D):
            corner(x, y, 0, False)
    with at((0, -D - .06, H - .34)):                                                     # the lower half of the lock
        front(rounded(-.42, .42, -.30, .32, .12, 2), -.08, .06, BRASS, b=.05, seg=1)
    for s in (-1, 1):
        cyl((s * 1.35, D + .08, H), .13, .8, BRASS, (0, 90, 0), b=.03, n=8)
    # The little bottle that all of the air comes from
    with at((W + .66, 0, .1)):
        lathe([(0, 0), (.42, .02), (.56, .14), (.58, .4), (.58, 2.05), (.50, 2.38), (.28, 2.58), (.20, 2.62), (.20, 2.72)], "gsteelB:brushed", n=18, angle=55)
        cyl((0, 0, 2.86), .24, .34, BRASS, b=.05, n=10)
        cyl((0, 0, 3.14), .12, .3, BRASS, b=.03, n=8)
        cyl((.10, 0, 3.28), .15, .62, BRASS, (0, 90, 0), b=.04, n=8)
        for z in (.62, 1.7):
            torus((0, 0, z), .58, .13, SEAM, n=18, k=6)
            box((-.56, 0, z), (.5, .5, .24), SEAM, .05, seg=1)
            screw((.0, -.70, z), .12, 0, BRASS, 6, False)


def lid_():
    shell(H + .06, TOPZ, True)
    for x in (-W, W):
        for y in (-D, D):
            corner(x, y, TOPZ, True)
    with at((0, -D - .10, H + .12)):                                                     # the hasp that hangs over the lock
        front(rounded(-.34, .34, -.52, .44, .12, 2), -.12, .05, BRASS, b=.06, seg=1)
        ball((0, -.18, -.16), (.17, .12, .17), BRASS, n=8)
    for s in (-1, 1):
        torus((s * .95, 0, TOPZ + .12), .24, .08, BRASS, (90, 0, 90), n=12, k=5)
        box((s * .95, 0, TOPZ + .02), (.62, .5, .12), BRASS, .05, seg=1)
    line = [tuple(p) for p in curve([(-.95, 0, TOPZ + .22), (-.86, 0, TOPZ + .62), (-.45, 0, TOPZ + .82), (.45, 0, TOPZ + .82), (.86, 0, TOPZ + .62), (.95, 0, TOPZ + .22)], 3)]
    sweep(line, [.13 if i in (0, len(line) - 1) else .22 for i in range(len(line))], HANDLE, 8, angle=80)


def case():
    box_(), lid_()


MODELS = {"GearSlideSegment": segment, "GearSlideEnd": end, "GearSlideFlat": flat, "GearSlideRoll": roll, "GearSlideCase": case, "GearSlideBox": box_, "GearSlideLid": lid_}

"""Shared pieces of the arctic: soft snow, faceted ice, icicles, rocks, logs, lit windows. Studs, Z up, front -Y."""
import math

from town import *  # noqa: F403
import kit
import sculpt as S
import paints  # noqa: F401

kit.FAMILIES += tuple(f for f in paints.FAMILIES if f not in kit.FAMILIES)
SNOW, SNOWB = "asnow:snow", "asnowB:snow"
ICE, ICEL, ICED, ICEX = "aice:ice", "aiceL:ice", "aiceD:ice", "aiceX:ice"
WOOD, WOODD, WOODL, END = "awood:beam", "awoodD:beam", "awoodL:planks", "aend:planks"
LOG = "awood:beam"
RED, REDD, IRON, IRONL, STEEL = "ared:coat", "aredD:coat", "airon:ironwork", "aironL:ironwork", "asteel:shiny"
WHITE, GREY, CONC = "awhite:coat", "agrey:coat", "aconc:sett"
ROCK, ROCKD = "arock:crag", "arockD:crag"
pick = rnd.choice


def block(x, y, z, w, d, h, m, b=0, rot=(0, 0, 0)):
    box((x, y, z), (w, d, h), m, b if min(w, d, h) > .5 else 0, rot, seg=1)


def beam(a, b, w, m, d=None):
    bar(a, b, w, m, d)


def clip(shape, z=0.):
    """Cuts away what lies under z, so that a drift stands flat on the floor."""
    return S.cut(shape, lambda p: p[:, 2] - z, k=.02)


def snow(shape, lo, hi, tris, m=SNOW, fine=None):
    size = max(h - l for l, h in zip(lo, hi))
    S.sculpt(shape, lo, hi, m, tris, int(fine or min(110, max(28, size * 5))))


def drift(x, y, w, d, h, tris=160, seed=1, z=0., m=SNOW, lumps=3):
    """A soft heap of snow on the floor, w by d and h high."""
    g = np.random.default_rng(seed + 5)
    parts = [S.ball((x, y, z - h * .15), (w * .42, d * .42, h * 1.15))]
    for i in range(lumps):
        a = i * 2 * pi / lumps + g.uniform(-.5, .5)
        parts.append(S.ball((x + w * .25 * cos(a), y + d * .25 * sin(a), z - h * .1), (w * .25, d * .25, h * g.uniform(.6, .95))))
    f = clip(S.join(*parts, k=h * .9), z)
    snow(f, (x - w / 2 - .2, y - d / 2 - .2, z - .2), (x + w / 2 + .2, y + d / 2 + .2, z + h * 1.2 + .2), tris, m)


def pad(x, y, z, w, d, t, tris=300, seed=1, rot=(0, 0, 0), m=SNOW, lumps=None, sag=True):
    """A thick soft blanket of snow on a flat face whose top is at z. Rounded edges that hang over a little."""
    g = np.random.default_rng(seed + 11)
    r = min(t * .49, w * .4, d * .4)
    with at((x, y, z), rot):
        parts = [S.block((0, 0, t * .42), (w, d, t), r)]
        n = lumps if lumps is not None else max(2, int(w * d / 40))
        for i in range(n):
            parts.append(S.ball((g.uniform(-.34, .34) * w, g.uniform(-.34, .34) * d, t * .55), (g.uniform(.14, .26) * w, g.uniform(.14, .26) * d, t * g.uniform(.5, .75))))
        if sag:                                      # tongues of snow that creep over the rim
            per = 2 * (w + d)
            for i in range(max(3, int(per / 5))):
                s = (i + g.uniform(.15, .85)) / max(3, int(per / 5)) * per
                if s < w:
                    px, py = -w / 2 + s, -d / 2 + r * .6
                elif s < w + d:
                    px, py = w / 2 - r * .6, -d / 2 + s - w
                elif s < 2 * w + d:
                    px, py = w / 2 - (s - w - d), d / 2 - r * .6
                else:
                    px, py = -w / 2 + r * .6, d / 2 - (s - 2 * w - d)
                parts.append(S.ball((px, py, t * .1), (r * 1.05, r * 1.05, r * g.uniform(.75, 1.15))))
        low = -r * 1.3
        snow(S.join(*parts, k=t * .5), (-w / 2 - r, -d / 2 - r, low), (w / 2 + r, d / 2 + r, t * 1.35 + .1), tris, m)


def icicles(a, b, n, long=1.6, r=.22, seed=0):
    """A row of icicles that hang from the line a-b."""
    g = np.random.default_rng(seed + 3)
    a, b = Vector(a), Vector(b)
    for i in range(n):
        p = a.lerp(b, (i + g.uniform(.1, .9)) / n)
        l = long * float(g.uniform(.35, 1.2))
        k = r * float(g.uniform(.7, 1.25))
        lathe([(0, -l), (k * .55, -l * .45), (k, 0), (0, .12)], pick([ICEL, ICEL, ICE]), tuple(p), n=4, angle=30)


def shard(x, y, z0, rx, ry, h, n=6, lean=(0, 0), turn=0., peak=.22, mats=(ICED, ICE, ICEL), deep=.18, rings=3, seed=0, taper=.78, streak=False, frost=0.):
    """A faceted pillar of ice: irregular sides, a broken crown. Flat shaded, dark blue below and light on top."""
    g = np.random.default_rng(seed + 41)
    ang = [turn + i * 2 * pi / n + g.uniform(-.28, .28) for i in range(n)]
    rad_ = [g.uniform(.78, 1.12) for _ in range(n)]
    bm = bmesh.new()
    rows = []
    for k in range(rings):
        t = k / (rings - 1)
        hz = h * (1 - peak) * t
        s = 1 - (1 - taper) * t
        row = []
        for i in range(n):
            j = 1 if k == 0 else float(g.uniform(.86, 1.1))
            zz = z0 + hz + (0 if k == 0 else h * peak * float(g.uniform(-.45, .45)) * (.35 if k < rings - 1 else 1))
            row.append(bm.verts.new((x + lean[0] * t + rx * s * rad_[i] * j * cos(ang[i]), y + lean[1] * t + ry * s * rad_[i] * j * sin(ang[i]), zz)))
        rows.append(row)
    top = bm.verts.new((x + lean[0] + rx * float(g.uniform(-.3, .3)), y + lean[1] + ry * float(g.uniform(-.3, .3)), z0 + h))
    for k in range(rings - 1):
        for i in range(n):
            j = (i + 1) % n
            f = bm.faces.new((rows[k][i], rows[k][j], rows[k + 1][j], rows[k + 1][i]))
            base = min(len(mats) - 1, int((k + .5) / (rings - 1) * len(mats)))
            if streak:                                  # the colour runs up a whole side, as in a wall of glacier ice
                base = (i * 2 + seed) % len(mats) if k or streak == 2 else max(0, (i * 2 + seed) % len(mats) - 1)
            f.material_index = len(mats) if g.random() < deep else base
    for i in range(n):
        f = bm.faces.new((rows[-1][i], rows[-1][(i + 1) % n], top))
        f.material_index = len(mats) - 1 if g.random() < .75 else max(0, len(mats) - 2)
    bm.faces.new(rows[0][::-1]).material_index = 0
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.normal_update()
    for f in bm.faces:                               # snow settles on whatever looks up enough
        if f.normal.z > .25 and g.random() < frost:
            f.material_index = len(mats) + 1
    emit(bm, list(mats) + [ICEX, SNOW], 20, flat=True)


def stone(x, y, z, sx, sy, sz, m=None, turn=0, sub=1, bump=.18, seed=0):
    """A lumpy rock, flat shaded."""
    ico((x, y, z), (sx, sy, sz), m or pick([ROCK, ROCK, ROCKD]), sub, bump, .9, (u(-9, 9), u(-9, 9), turn), 30, True, seed)


def capstone(x, y, z, sx, sy, sz, m=None, cap=True, seed=0):
    """A small rock with its own hat of snow."""
    stone(x, y, z, sx, sy, sz, m, u(0, 90), seed=seed)
    if cap:
        ico((x, y, z + sz * .68), (sx * .82, sy * .82, sz * .5), SNOW, 1, .12, .8, (0, 0, u(0, 90)), 75, seed=seed + 3)


def log(a, b, r, m=WOOD, end=END, n=8, cap=True):
    """A round trunk between two points, with light end grain."""
    a, b = Vector(a), Vector(b)
    d = b - a
    q = d.to_track_quat("Z", "Y").to_matrix().to_4x4()
    STACK.append(STACK[-1] @ Matrix.Translation(a) @ q)
    long = d.length
    if cap:
        lathe([(0, 0), (r * .86, 0), (r, r * .14), (r, long - r * .14), (r * .86, long), (0, long)], [end, m, m, m, end], n=n, angle=40)
    else:
        lathe([(r, 0), (r, long)], m, n=n)
    STACK.pop()


def mound_ring(cx, cy, rx, ry, h, k=12, tris=60, seed=0):
    """Small drifts all around a building."""
    for i in range(k):
        a = i * 2 * pi / k
        drift(cx + rx * cos(a), cy + ry * sin(a), h * 3.4, h * 3.4, h * u(.7, 1.15), tris, seed + i)


def lantern(x, y, z, s=1., hang=.0):
    """An iron lantern with a warm glass, its foot at z."""
    block(x, y, z + .06 * s, .9 * s, .9 * s, .14 * s, IRON)
    block(x, y, z + .62 * s, .62 * s, .62 * s, .95 * s, "g_warm")
    for dx in (-1, 1):
        for dy in (-1, 1):
            block(x + dx * .36 * s, y + dy * .36 * s, z + .62 * s, .11 * s, .11 * s, 1.05 * s, IRON)
    lathe([(.68 * s, 0), (.5 * s, .2 * s), (.12 * s, .5 * s), (0, .5 * s)], IRON, (x, y, z + 1.1 * s), n=6)
    if hang:
        beam((x, y, z + 1.55 * s), (x, y, z + 1.55 * s + hang), .12 * s, IRON)


def window(x, z, w, h, frame=WOODD, y=0., sill=True, cross=(1, 1)):
    """A lit window on a wall that looks to -Y, the wall face at y."""
    block(x, y - .06, z + h / 2, w, .12, h, "g_warm")
    t = .34
    for s in (-1, 1):
        block(x + s * (w / 2 + t / 2), y - .2, z + h / 2, t, .42, h + 2 * t, frame)
        block(x, y - .2, z + h / 2 + s * (h / 2 + t / 2), w, .42, t, frame)
    for i in range(cross[0]):
        block(x - w / 2 + w * (i + 1) / (cross[0] + 1), y - .16, z + h / 2, .16, .14, h, frame)
    for i in range(cross[1]):
        block(x, y - .17, z + h * (i + 1) / (cross[1] + 1), w, .14, .16, frame)
    if sill:
        block(x, y - .38, z - t - .08, w + 1.1, .8, .22, frame)
        ico((x, y - .45, z - t + .06), (w * .52 + .4, .46, .3), SNOW, 1, .2, 1.0, angle=70, seed=int(x * 7 + z))


def parcel(x, y, z, w, d, h, paper="akraft:paper", ribbon="aribR:cloth", turn=0, bow=True, snowy=False):
    """A wrapped present, its foot at z."""
    with at((x, y, z), (0, 0, turn)):
        box((0, 0, h / 2), (w, d, h), paper, 0, seg=1)
        rw = max(.22, min(w, d) * .15)
        block(0, 0, h / 2 + .02, rw, d + .08, h + .06, ribbon)
        block(0, 0, h / 2 + .02, w + .08, rw, h + .06, ribbon)
        if bow:
            for s in (-1, 1):                                  # two loops of ribbon
                with at((s * rw * .95, 0, h + rw * .7), (0, s * -28, 0)):
                    loft([[(-rw * s, -rw * .45, -rw * .5), (-rw * s, rw * .45, -rw * .5), (-rw * s, rw * .45, -rw * .2), (-rw * s, -rw * .45, -rw * .2)],
                          [(rw * s, -rw * .9, -rw * .45), (rw * s, rw * .9, -rw * .45), (rw * s, rw * .9, rw * .65), (rw * s, -rw * .9, rw * .65)]], ribbon, 40)
            block(0, 0, h + rw * .3, rw, rw, rw * .6, ribbon)
        if snowy:
            ico((-w * .2, d * .12, h), (w * .3, d * .36, min(w, d) * .14), SNOW, 1, .15, 1, angle=70)

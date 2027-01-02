"""The company magnet: a horseshoe as large as whoever holds it, and the iron filings that stand up round it. Every needle is a thin pyramid.
Arch and lobe begin at a pole, at the origin, and lie across the y axis. The furrow lies on the floor and bends round a middle at +y. The tail
is what flies behind a thing that is pulled, the thing at the origin, its needles to +y. Front -Y, Z up."""
import numpy as np
from gearkit import *  # noqa: F403

LACK, BARE, PLATE, BOLT = "gmred:iron", "gmste:iron", "gbrass:polished", "gbrassD:polished"
NEEDLE, LIGHT, EMBER, BLACK = "gfil:iron", "gfilL:iron", "gfilE:iron", "gfilD:iron"


def needle(p, way, long, wide, m, q):
    """Three sides and a point. Its foot stays open, it stands in others."""
    way = Vector(way).normalized()
    a = way.cross(Vector((0, 0, 1)) if abs(way.z) < .9 else Vector((1, 0, 0))).normalized()
    b = way.cross(a)
    turn = q.uniform(0, 6.28)
    foot = [Vector(p) + (a * cos(turn + k * 2.0944) + b * sin(turn + k * 2.0944)) * wide for k in range(3)]
    tip = Vector(p) + way * long
    for k in range(3):
        face([tuple(foot[k]), tuple(foot[(k + 1) % 3]), tuple(tip)], m)


def bent(ps, n=90):
    """A smooth way through some points, evenly walked."""
    line = [Vector(p) for p in curve(ps, 12)]
    far = [0.]
    for a, b in zip(line, line[1:]):
        far.append(far[-1] + (b - a).length)
    out = []
    for s in np.linspace(0, far[-1], n):
        i = min(max(0, int(np.searchsorted(far, s)) - 1), len(line) - 2)
        k = (s - far[i]) / max(1e-6, far[i + 1] - far[i])
        out.append(line[i].lerp(line[i + 1], k))
    return out, far[-1]


def bristle(ps, count, thick, long, seed, glow=None, wide=.055, lean=.62):
    """A rope of needles that stand off it like the twigs of a fir. thick, long: functions of 0 to 1 along it. glow: the side where they are lit red."""
    q = np.random.default_rng(seed)
    line, _ = bent(ps)
    core = line[::6] + ([line[-1]] if (len(line) - 1) % 6 else [])
    sweep([tuple(p) for p in core], [max(.02, thick(i / (len(core) - 1)) * .8) for i in range(len(core))], BLACK, 5, angle=70)
    for k in range(count):
        t = (k + q.uniform(0, 1)) / count
        x = t * (len(line) - 1)
        i = min(int(x), len(line) - 2)
        p, go = line[i].lerp(line[i + 1], x - i), (line[i + 1] - line[i]).normalized()
        s = go.cross(Vector((0, 1, 0)))
        s = s.normalized() if s.length > .05 else Vector((1, 0, 0))
        u = go.cross(s)
        a = k * 2.39996 + q.uniform(-.3, .3)
        out = s * cos(a) + u * sin(a)
        warm = glow is not None and out.dot(Vector(glow)) > .35 and q.random() < .62
        m = EMBER if warm else LIGHT if q.random() < .17 else NEEDLE
        needle(p + out * thick(t) * .55, go * lean + out * (1 - lean * .45) + Vector(q.normal(0, .10, 3)), long(t) * q.uniform(.72, 1.2), wide * q.uniform(.8, 1.25) * (.55 + .45 * min(1, thick(t) * 4)), m, q)


def magnet():
    """A horseshoe with the poles up, 5.8 wide and 5.7 high."""
    sec = [(-.67, -.44), (-.61, -.60), (-.45, -.67), (.45, -.67), (.61, -.60), (.67, -.44), (.67, .44), (.61, .60), (.45, .67), (-.45, .67), (-.61, .60), (-.67, .44)]
    bow = lambda a: (2.06 * sin(rad(a)), 0, 2.72 - 2.06 * cos(rad(a)))                # 0 is the middle below
    path = [(-2.38, 0, 4.3), (-2.24, 0, 3.5)] + [bow(a) for a in range(-85, 86, 10)] + [(2.24, 0, 3.5), (2.38, 0, 4.3)]
    sweep(path, 1., LACK, section=sec, caps=True, angle=62)
    for s in (-1, 1):
        ends = [(s * 2.37, 0, 4.22), (s * 2.385, 0, 4.34), (s * 2.52, 0, 5.42), (s * 2.54, 0, 5.56)]
        sweep(ends, [1.0, 1.05, 1.07, .93], BARE, section=sec, caps=True, angle=45)
        box((s * 2.375, 0, 4.30), (1.44, 1.44, .09), "gblk:enamel", .03, (0, s * 7, 0))
        for y in (-1, 1):
            q = np.random.default_rng(4 + s + y * 2)
            for _ in range(3):                                                      # where things hit it before
                box((s * 2.45 + q.uniform(-.35, .35), y * .70, 4.95 + q.uniform(-.38, .38)), (q.uniform(.10, .28), .04, .06), "gblk:enamel", .01, (0, q.uniform(0, 180), 0))
    for y in (-1, 1):
        with at((0, y * .67, .66), (0, 0, 0 if y < 0 else 180)):
            box((0, -.05, 0), (1.55, .14, .78), PLATE, .05)
            box((0, -.115, 0), (1.25, .05, .50), BOLT, .03)
            box((0, -.14, .09), (.92, .04, .08), PLATE, .01), box((0, -.14, -.09), (.66, .04, .08), PLATE, .01)
            for x in (-.67, .67):
                for z in (-.29, .29):
                    screw((x, -.13, z), .065, 0, BOLT, 6, False)
    for s in (-1, 1):                                                               # worn grips where two hands hold it
        sweep([bow(s * a) for a in (20, 28, 36, 44)], [1.03, 1.07, 1.07, 1.03], "grub:pad", section=sec, caps=True, angle=62)


belly = lambda lo, hi: lambda t: lo + (hi - lo) * max(0, sin(pi * min(1, t * .9 + .07))) ** .8


def arch():
    """Out of the pole, over, and down to the floor ten studs lower: a fountain of needles."""
    bristle([(0, 0, 0), (.5, 0, 1.9), (2.3, 0, 3.3), (4.9, 0, 2.7), (7.0, 0, .1), (8.1, 0, -4.2), (9.2, 0, -8.6), (11.4, 0, -10.2)], 760, belly(.10, .30), belly(.45, .92), 21, (-.55, 0, -.8))


def lobe():
    """Out of the pole, round the outside and back to the middle between both: half a heart."""
    bristle([(0, 0, 0), (.9, 0, 1.3), (2.5, 0, 2.6), (3.0, 0, 4.5), (1.6, 0, 5.8), (-.6, 0, 5.3), (-2.0, 0, 3.6), (-2.5, 0, 2.2)], 760, belly(.09, .27), belly(.40, .82), 22, (-.3, 0, -.9))


def furrow():
    """A comb of needles on the floor, seven long, bent round a middle that lies 9 behind it."""
    q = np.random.default_rng(23)
    R = 9.
    spot = lambda a, r: (r * sin(a), R - r * cos(a))
    span = .42
    mound = []
    for side_ in (-1, 0, 1):
        mound.append([(*spot(span * u, R + side_ * .34 * (1 - u * u) ** .5), .22 * (1 - abs(side_)) * (1 - u * u) + .005) for u in np.linspace(-1, 1, 15)])
    grid(mound, BLACK, 60)
    for k in range(470):
        u = 2 * (k + q.random()) / 470 - 1
        w = (1 - u * u) ** .5
        r = q.normal(0, .17) * w
        x, y = spot(span * u, R + r)
        a = span * u
        go = Vector((cos(a), sin(a), 0))
        out = Vector((sin(a), -cos(a), 0)) * (r * 2.4)
        m = EMBER if q.random() < .10 else LIGHT if q.random() < .18 else NEEDLE
        needle((x, y, .02), go * .75 + out + Vector((0, 0, .95)) + Vector(q.normal(0, .12, 3)), (.34 + .72 * w) * q.uniform(.7, 1.2), .055, m, q)


def tuft():
    """What sits on a pole: needles in all directions, longest straight up."""
    q = np.random.default_rng(24)
    for k in range(230):
        z = 1 - (k + .5) / 230 * 1.12
        a = k * 2.39996
        s = max(0, 1 - z * z) ** .5
        d = Vector((s * cos(a), s * sin(a), z))
        needle((d.x * .52, d.y * .52, d.z * .18), d + Vector(q.normal(0, .08, 3)), (.55 + .75 * max(0, z)) * q.uniform(.75, 1.2), .06, EMBER if z < .25 and q.random() < .6 else LIGHT if q.random() < .2 else NEEDLE, q)


def tail():
    """Needles that fly along behind something, closer together at the front."""
    q = np.random.default_rng(25)
    for k in range(120):
        t = (k + q.random()) / 120
        y = .2 + 3.6 * t ** 1.5
        r = .46 * (1 - t) ** .7 + .05
        a = k * 2.39996
        p = (r * cos(a), y, r * sin(a))
        needle(p, (-.16 * cos(a), 1, -.16 * sin(a)), (.95 - .35 * t) * q.uniform(.7, 1.2), .05, EMBER if q.random() < .22 else LIGHT if q.random() < .2 else NEEDLE, q)


STEEL, STEELD = "gmsteL:iron", "gmsteL:iron"


def spoon():
    """A teaspoon, 2.3 long, the bowl at the top."""
    rows = [(.10, .615, .0), (.22, .58, -.07), (.34, .40, -.13), (.39, .15, -.15), (.33, -.12, -.12), (.19, -.34, -.04), (.07, -.48, .03), (.055, -.62, .05), (.055, -1.35, .02), (.10, -1.6, -.02), (.13, -1.72, -.03), (.06, -1.79, -.03)]
    for y, turn in ((-.035, 1), (.035, -1)):
        pts = [[(-w, d + y, z + .55), (-w * .5, d + y + (.06 if z > -.3 else 0), z + .55), (0, d + y + (.10 if z > -.3 else .02), z + .55), (w * .5, d + y + (.06 if z > -.3 else 0), z + .55), (w, d + y, z + .55)] for w, z, d in rows][::-1]
        grid(pts if turn > 0 else [r[::-1] for r in pts], STEEL, 70)


def fork():
    """Dessert fork, 2.3 long."""
    front([(-.06, -1.1), (.06, -1.1), (.12, -.95), (.06, -.5), (.06, .2), (.30, .42), (.32, .62), (-.32, .62), (-.30, .42), (-.06, .2), (-.06, -.5), (-.12, -.95)], -.045, .045, STEEL, .02, 1)
    for x in (-.25, 0, .25):
        front([(x - .06, .55), (x + .06, .55), (x + .03, 1.2), (x - .03, 1.2)], -.045, .045, STEEL, .015, 1)


def pan():
    """A saucepan with its lid."""
    lathe([(0, -.55), (.72, -.55), (.82, -.45), (.84, .32), (.92, .36), (.92, .42), (.80, .44)], STEEL, n=20, angle=40)
    lathe([(.86, .42), (.86, .48), (.55, .62), (0, .70)], STEELD, n=20, angle=50)
    lathe([(.07, .66), (.07, .76), (.17, .84), (.15, .95), (0, .98)], "grub:pad", n=10)
    sweep([(.82, 0, .22), (1.15, 0, .30), (1.9, 0, .42)], [.07, .10, .12], "grub:pad", 8)


def can():
    """A tin without its paper."""
    ring = []
    for i in range(9):
        z = -.55 + i * 1.1 / 8
        ring.append((.46 if i in (0, 8) else .43 if i % 2 else .455, z))
    lathe([(0, -.57), (.44, -.57)] + ring + [(.47, .60), (.42, .61), (.41, .55), (0, .55)], STEEL, n=18, angle=35)


MODELS = {"GearMagnet": magnet, "GearMagnetArch": arch, "GearMagnetLobe": lobe, "GearMagnetFurrow": furrow, "GearMagnetTuft": tuft, "GearMagnetTail": tail,
          "GearMagnetSpoon": spoon, "GearMagnetFork": fork, "GearMagnetPan": pan, "GearMagnetCan": can}

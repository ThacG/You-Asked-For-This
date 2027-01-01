"""The desk fan: the whole of it for the hand, and for the floor its body and its blades apart, because those turn. Then the wind: a burst of
drawn lines that leaves the hub, and one curl as the lines end in. Front -Y, Z up. The fan is modelled twice as large as it stands there."""
import numpy as np
from gearkit import *  # noqa: F403

HUB, R = (0, -.9, 5.85), 2.72                                          # the middle of the blades, and how wide the cage is
WIND, EDGE = "gform:stroke", "gink:pad"
WOOD = "glacqD:hide"
LIT = "gorangeL:enamel"


def on(p):
    """Inside the block the hub is the origin and z looks out of the front."""
    return at(p, (90, 0, 0))


def petals(n=4, nu=5, nv=5):
    for k in range(4):
        def surf(u, v, k=k):
            """u from its leading edge to its trailing one, v from the hub to the rim."""
            r = .55 + 1.72 * v
            wide = math.radians(80) * (.42 + .58 * sin(pi * min(1, .12 + .80 * v))) * (1 - .12 * v)
            a = math.radians(90 * k + 45) + (u - .5) * wide + .22 * v
            round_ = 1 - .16 * (abs(u * 2 - 1)) ** 2.6 * max(0, v - .5) * 2
            lean = (.5 - u) * (.62 - .22 * v)                                # its twist: one edge to the front
            return (r * round_ * sin(a), -.05 - lean + .10 * sin(pi * u), r * round_ * cos(a))
        P = [[surf(i / nu, j / nv) for i in range(nu + 1)] for j in range(nv + 1)]
        grid(P, LIT, 70)
        grid([[(x, y + .07, z) for x, y, z in r[::-1]] for r in P], ORGD, 70)
        rim = P[0] + [r[-1] for r in P[1:]] + P[-1][-2::-1] + [r[0] for r in P[-2:0:-1]]
        grid([rim + rim[:1], [(x, y + .07, z) for x, y, z in rim + rim[:1]]], ORGD, 60, inside=True)


def blades(n=16):
    """Around the origin, which is the hub."""
    petals()
    with on((0, 0, 0)):
        lathe([(.62, -.55), (.66, -.3), (.66, .28), (.56, .50), (.34, .66), (0, .72)], IV, n=n, angle=50)
        lathe([(.20, .66), (.20, .76), (0, .80)], BRASS, n=8, angle=40)


def cage(fine=True):
    k, n = (5, 30) if fine else (4, 20)
    x, y, z = HUB
    for dy in (-.62, .62):
        torus((x, y + dy, z), R, .125, BRASS, (90, 0, 0), n=n, k=k)
    torus((x, y - 1.02, z), 1.62, .07, BRASSD, (90, 0, 0), n=n - 6, k=4)
    count = 10 if fine else 7
    for s, hub, out in ((-1, .46, 1.22), (1, .8, 1.15)):
        for i in range(count):
            a, bend = 2 * pi * (i + .5) / count, .34 if s < 0 else 0
            pts = []
            for t in (0, .28, .6, .88, 1):
                r = hub + (R - hub) * t
                b = a + bend * t * (1 - t) * 1.6
                pts.append((x + r * sin(b), y + s * (out - (out - .62) * t ** 2.4), z + r * cos(b)))
            sweep(pts, .072 if fine else .08, BRASS if s < 0 else BRASSD, 4, caps=False, angle=80)
    for i in range(8):                                                # short bars from rim to rim
        a = 2 * pi * (i + .5) / 8
        p = lambda d: (x + R * sin(a), y + d, z + R * cos(a))
        sweep([p(-.62), p(.62)], .06, BRASSD, 4, caps=False)
        if fine:
            with at(p(0), (0, math.degrees(a), 0)):
                box((0, 0, .03), (.26, .34, .18), BRASS, .05, seg=1)
    with on((x, y - 1.22, z)):                                         # the badge in the middle
        lathe([(.60, -.06), (.62, .05), (.52, .15), (.34, .17), (.3, .24), (0, .30)], BRASS, n=18 if fine else 12, angle=45)


def stand(fine=True):
    x, y, z = HUB
    n = 20 if fine else 14
    # the motor behind the cage
    with at((x, y + .95, z), (-90, 0, 0)):                             # z looks to the back
        lathe([(.5, 0), (1.05, .12), (1.22, .36), (1.22, 1.72), (1.12, 2.02), (.82, 2.28), (.36, 2.4), (0, 2.42)], IV, n=n, angle=46)
        lathe([(1.24, .62), (1.30, .68), (1.30, .86), (1.24, .92)], BRASS, n=n, angle=40)
        for i in range(8 if fine else 6):                              # slits it breathes through
            a = 2 * pi * (i + .5) / (8 if fine else 6)
            with at((1.225 * cos(a), 1.225 * sin(a), 1.36), (0, 90, math.degrees(a))):
                box((0, 0, 0), (.5, .17, .05), HOLE, .0, seg=1)
    # the neck, and a joint with two brass screws
    side(soft([(-1.05, 2.1), (1.15, 2.1), (.86, 3.2), (.80, 4.9), (.35, 5.2), (-.25, 5.0), (-.42, 3.4)], .3, 2, True), -.52, .52, IV, .14, 2 if fine else 1)
    for s in SIDES:
        screw((s * .52, .2, 4.35), .34, 90 * s, BRASS, 10)
    # foot: wood below, cream above, and the switch on its slope
    rbox((0, .25, .16), (4.7, 4.3, .72), WOOD, .5, .13, seg=3, bseg=2)
    for px in SIDES:
        for py in (-1.35, 1.85):
            lathe([(.30, 0), (.34, .06), (.34, .2)], GRIP, (px * 1.75, py, 0), n=8)
            lathe([(0, 0), (.30, 0)], GRIP, (px * 1.75, py, 0), n=8, inside=True)
    slabs([(1.98, .55, .86), (1.94, .55, 1.25), (1.66, .5, 1.85), (1.22, .42, 2.25), (.92, .36, 2.5)], IV, n=4, y=.92)
    lid(.92, .36, 2.5, IV, n=4, y=.92)
    with at((0, -1.71, 1.56), (-27, 0, 0)):
        box((0, 0, 0), (1.25, .14, 1.0), BRASS, .05, seg=1)
        for sx in SIDES if fine else ():
            for sz in SIDES:
                screw((sx * .48, -.08, sz * .36), .09, 0, STLD, 6, False)
        with at((0, -.06, 0), (90, 0, 0)):
            lathe([(.24, 0), (.24, .1), (.16, .16)], STL, n=10)
    sweep([(0, -1.76, 1.58), (0, -2.12, 1.92), (0, -2.24, 2.04)], [.1, .13, .22], BRASS, 7, angle=70)
    # the cord, and the plug that nobody has plugged in
    sweep(curve([(.9, 2.3, .62), (1.3, 2.9, .28), (2.3, 3.2, .14), (3.05, 2.5, .14), (2.55, 1.9, .14), (2.2, 2.5, .26), (2.9, 3.0, .32), (3.6, 2.3, .16), (3.55, 1.1, .2)], 3 if fine else 2), .115, GRIP, 5 if fine else 4, angle=80)
    with at((3.55, .62, .26), (0, 0, 0)):
        box((0, 0, 0), (.62, .85, .46), "grub:pad", .12, seg=1)
        for sx in SIDES:
            box((sx * .16, -.65, 0), (.07, .55, .16), BRASS, .0, seg=1)


def fan():
    cage()
    stand()


def small():
    cage(False)
    stand(False)
    with at(HUB):
        petals(nu=3, nv=3)
        with on((0, 0, 0)):
            lathe([(.62, -.55), (.66, .28), (.4, .62), (0, .70)], IV, n=10, angle=50)


def stroke(path, wide, turn, dark=True):
    """A line of ink in the air: flat, thick in the middle, pointed at both ends, with its dark edge behind it. turn: the way its flat side looks."""
    n = len(path) - 1
    rows, back = [], []
    for i, p in enumerate(path):
        p = Vector(p)
        go = (Vector(path[min(n, i + 1)]) - Vector(path[max(0, i - 1)])).normalized()
        face_ = Vector(turn(p))
        side_ = go.cross(face_).normalized()
        nn = side_.cross(go).normalized()
        w = wide(i / n) / 2
        rows.append([tuple(p - side_ * w), tuple(p + nn * w * .35), tuple(p + side_ * w)])
        back.append([tuple(p + side_ * (w + .07) - nn * .07), tuple(p - side_ * (w + .07) - nn * .07)])
    grid(rows, WIND, 80)
    grid(back, EDGE if dark else WIND, 80)


def burst():
    """Nine lines from the hub to 24 studs away. Each has its own height, its own wave and its own curl at the end."""
    q = np.random.default_rng(5)
    for i in range(11):
        a = 2 * pi * (i * .382) + .4
        far = (.35 + .65 * ((i * 5) % 11) / 10)
        long = 17 + 7 * ((i * 4) % 11) / 10
        wave, ph = q.uniform(.25, .6), q.uniform(0, 6)
        pts = []
        for t in np.linspace(0, 1, 15):
            d = 1.2 + long * t
            r = .45 + far * (.5 + d * math.tan(math.radians(17))) * t ** .8
            pts.append((r * sin(a + .35 * t) + wave * sin(5.5 * t + ph) * t, -d, r * cos(a + .35 * t) * .72 + wave * .6 * cos(4.5 * t + ph) * t + .6 * t))
        if i % 3 != 2:                                                   # it rolls up at the end, outwards
            p, s = Vector(pts[-1]), 1 if sin(a) > 0 else -1
            size = q.uniform(1.0, 1.7)
            for b in np.linspace(0, 1, 13)[1:]:
                an = b * 4.6
                rr = size * (1 - .68 * b)
                pts.append((p.x + s * (size - rr * cos(an)), p.y - rr * sin(an) * 1.05, p.z + .25 * b))
            up = lambda p_: (0, 0, 1)
        else:
            up = lambda p_: (0, .25, 1)
        big = q.uniform(.62, 1.05)
        stroke(pts, lambda t, big=big: big * max(.04, sin(pi * min(1, .06 + t ** .7 * .94)) ** .8), up)


def curl():
    """One line with its curl, standing upright: it comes from behind and rolls up. About 6 long and 3 high."""
    pts = [(0, 4.2 - 6.0 * t, -.25 + .55 * sin(t * 2.4)) for t in np.linspace(0, 1, 9)]
    y0, z0 = pts[-1][1], pts[-1][2]
    for b in np.linspace(0, 1, 17)[1:]:
        an, rr = b * 6.4, 1.25 * (1 - .72 * b)
        pts.append((0, y0 - rr * sin(an) * 1.05, z0 + 1.25 - rr * cos(an)))
    stroke(pts, lambda t: .46 * max(.05, sin(pi * min(1, .04 + t ** .8 * .96)) ** .7), lambda p: (1, 0, 0), False)


MODELS = {"GearFan": fan, "GearFanBlades": blades, "GearFanHand": small, "GearFanBurst": burst, "GearFanCurl": curl}

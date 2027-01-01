"""Bubble wrap: the roll for the hand, and what somebody wears who is wrapped in it."""
from gearkit import *  # noqa: F403


def roll():
    R, H = 2.55, 4.2
    n = 30
    circle = lambda r, z: [(r * cos(2 * pi * i / n), r * sin(2 * pi * i / n), z) for i in range(n)]
    grid([circle(R, .12), circle(R + .04, .3), circle(R + .04, H - .3), circle(R, H - .12)], FOIL, 80, True)
    # its layers, seen from above and below: two soft steps, and the brush draws the rest
    for up in (True, False):
        Z = lambda d: H - d if up else d
        rows = [circle(R, Z(.12)), circle(R - .14, Z(.0)), circle(R - .3, Z(.05)), circle(1.9, Z(.06)), circle(1.75, Z(.14)), circle(1.02, Z(.2))]
        grid(rows, 'gfoil:layers', 50, True, inside=not up)
    # cardboard core
    lathe([(.72, .1), (1.02, .1), (1.04, .14), (1.04, .5)], CORE, n=16, angle=46)
    lathe([(1.04, H - .5), (1.04, H - .02), (.98, H + .05), (.76, H + .05), (.7, H - .02)], CORE, n=16, angle=46)
    lathe([(.7, .1), (.7, H - .02)], CORE, n=16, inside=True)
    # bubbles in rows, each row moved by half
    wall = lambda u, v: ((R + .05) * cos(2 * pi * u), (R + .05) * sin(2 * pi * u), H * v)
    q = kit.random.Random(4)
    count = 14
    for row in range(4):
        for i in range(count):
            u = ((i + .5 * (row % 2)) / count + q.uniform(-.006, .006)) % 1
            a = (u * 360 + 90) % 360
            v = .145 + row * .237
            if 86 - 104 * (1 - v) ** .8 + 6 < a < 99:                                                 # the loose end lies there
                continue
            bubble(wall, u, .145 + row * .237 + q.uniform(-.012, .012), q.uniform(.47, .58), n=9)
    # the loose end: its free edge runs down and forward
    def flap(u, v):
        end = 86 - 104 * (1 - v) ** .8                                    # degrees from the front to the right, at the top and at the foot
        a = 96 + (end - 96) * u
        out = R + .06 + .1 * min(1, u * 5) + 1.7 * u ** 1.9 * (1 - .5 * v)
        return (out * sin(rad(a)), -out * cos(rad(a)), H * (.0 + 1.0 * v) - .1 * u * (1 - v))
    lip = lambda u, v: flap(1 - u, v)                                     # so that the outside is the right one
    sheet(lip, 9, 5, FOIL, FOILD)
    sweep([tuple(Vector(lip(0, j / 6)) * 1.0) for j in range(7)], .05, 'gbub:film', 4)
    for v, us in ((.13, (.13, .32, .51, .7, .88)), (.37, (.17, .41, .65, .87)), (.61, (.24, .55, .84)), (.84, (.42, .8))):
        for u in us:
            bubble(lip, u, v, .5, n=9)


def worn():
    """Three open bands around an avatar, twice as large as they are: 5 studs of body, its root at z 4.9. Face, arms and legs stay free."""
    A, B, H = 2.42 * 2, 1.72 * 2, .76 * 2
    for z, tilt, lean, start, far, seed in ((6.5, 8, 2, 128, 1, 1), (4.25, -8, 4, 48, 1, 2), (1.9, 8, 4, 150, 1, 3)):
        q = kit.random.Random(seed)
        turns, tail = 372, 1.0
        long = turns / 360 * pi * (A + B)
        whole_ = long + 2.1
        def band(u, v, z=z, tilt=tilt, lean=lean, start=start, seed=seed):
            s = u * whole_
            a = min(s / long, 1) * turns
            over = max(0, s - long)
            k = 1 + .045 * (a / turns)
            t = rad(start + a)
            cx, cy = cos(t), sin(t)
            p = Vector((A * k * cx, B * k * cy, 0))
            p = p * (1 + .018 * sin(t * 5 + seed))
            if over:                                                       # the loose end flies off along the tangent
                way = Vector((-A * cx * 0 - A * sin(t), B * cos(t), 0)).normalized()
                outw = Vector((cx, cy, 0))
                p = p + way * over * .8 + outw * (.28 * over + .1 * over * over)
            h = (v - .5) * H * (1 - .05 * sin(t * 3))
            zz = z + h + p.x * math.tan(rad(tilt)) * .8 + p.y * math.tan(rad(lean)) * .8 + .1 * sin(t * 4 + seed) + (.16 * over * sin(over * 2.2))
            lean_out = 1 + (v - .5) * .05
            return (p.x * lean_out, p.y * lean_out, zz)
        sheet(band, 23, 1, 'ice', 'ice', 80, .02)
        for lo, hi in ((0, .055), (.945, 1)):                              # its two seams, easier to see than the clear film
            sheet_ = lambda u, v, lo=lo, hi=hi: tuple(Vector(band(u, lo + (hi - lo) * v)) + normal_of(band, u, .5) * .03)
            grid([[sheet_(i / 23, j) for i in range(24)] for j in (0, 1)], 'gbub:film', 80)
        count = 14
        for row in range(2):
            for i in range(count):
                u = (i + .28 + .5 * row) / count
                if u * whole_ < long - pi * (A + B) + 1.9:                # here the end lies over the beginning
                    continue
                bubble(band, u, .285 + .43 * row, q.uniform(.43, .51), n=8, h=.66)


MODELS = {"GearWrapRoll": roll, "GearWrapWorn": worn}

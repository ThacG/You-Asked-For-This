"""The fire drill: a bell as wide as two cars out of the ceiling, the pipes with their sprinklers, and umbrellas for everybody who has to go out.
Bell, strap, hammer and arc look to the front (-Y). The hammer hangs on its joint at the origin and hits towards -x, a pipe starts at z 0 and runs up
ten studs, a sprinkler hangs down from its origin, an umbrella has its cloth on z 0 and its handle below. The cardboard man runs to -Y."""
import numpy as np

from gearkit import *  # noqa: F403

LACK, PIPE, STEEL, BRAS = "gdrR:drill", "gdrQ:drill", "gdrS:drill", "gdrB:drill"
DEEP, CLOTH, CLOTHD, PAPER, WOOD = "gdrD:drill", "gdrU:drill", "gdrV:drill", "gdrP:drill", "gdrH:drill"
WATER, FOAM = "gdrW:drill", "gdrX:drill"
FRONT = (90, 0, 0)                                                            # a turned profile: its height looks to the front


def bell():
    """Twelve wide, its middle at the origin."""
    lathe([(5.25, -.62), (5.72, -.62), (5.98, -.46), (6.06, -.14), (6.0, .20), (5.80, .46), (5.46, .66), (5.30, .98), (5.0, 1.42), (4.5, 1.86), (3.8, 2.22), (3.0, 2.46), (2.1, 2.60), (1.2, 2.66)], LACK, rot=FRONT, n=56, angle=50)
    lathe([(0, -.9), (3.9, -.7), (5.25, .62)], DEEP, rot=(-90, 0, 0), n=40, angle=60, inside=True)
    lathe([(1.5, 2.50), (1.5, 2.76), (1.38, 2.88), (.9, 2.92), (.9, 2.80)], STEEL, rot=FRONT, n=28, angle=40)
    with at((0, -2.84, 0), (90, 0, 0)):
        plate([(.78 * cos(rad(60 * k + 12)), .78 * sin(rad(60 * k + 12))) for k in range(6)], .55, BRAS, b=.10, seg=2)
    lathe([(.52, 3.34), (.42, 3.52), (0, 3.56)], STEEL, rot=FRONT, n=16, angle=60)


def hammer():
    """A heavy brass head on a steel arm."""
    with at((0, 0, 0), FRONT):
        cyl((0, 0, 0), .78, .80, STEEL, b=.12, n=20)
    for y in (-1, 1):
        screw((0, y * .44, 0), .40, 0 if y < 0 else 180, BRAS, 10)
    sweep([(0, 0, .3), (.10, 0, 1.3), (.06, 0, 2.3), (-.02, 0, 3.0)], [.42, .34, .34, .40], STEEL, section=[(-.9, -.8), (-.7, -1), (.7, -1), (.9, -.8), (.9, .8), (.7, 1), (-.7, 1), (-.9, .8)], caps=True, angle=40)
    lathe([(0, -1.42), (.86, -1.42), (1.02, -1.28), (1.05, -1.0), (.92, -.86), (.80, -.72), (.80, .62), (.92, .76), (1.02, .88), (1.02, 1.12), (.86, 1.30), (0, 1.34)], BRAS, c=(0, 0, 3.55), rot=(0, 90, 0), n=28, angle=40)


def strap():
    """What the bell hangs on: a bent strap behind its upper edge, two pipes that go up into the ceiling, and the plate for the hammer."""
    arc = [(6.5 * cos(rad(a)), .25, 6.5 * sin(rad(a))) for a in range(22, 145, 7)]
    sweep(arc, 1., STEEL, section=[(-.16, -.62), (.16, -.62), (.16, .62), (-.16, .62)], caps=True, angle=40)
    for a in (30, 75, 105, 138):
        with at((6.62 * cos(rad(a)), .25, 6.62 * sin(rad(a))), (0, 90 - a, 0)):
            lathe([(.30, 0), (.27, .16), (.14, .24), (0, .25)], BRAS, n=8, angle=70)
    for a in (62, 90, 118):                                                   # arms that run back to the middle of the bell
        sweep([(6.4 * cos(rad(a)), .5, 6.4 * sin(rad(a))), (4.4 * cos(rad(a)), 1.25, 4.4 * sin(rad(a))), (1.2 * cos(rad(a)), 1.5, 1.2 * sin(rad(a)))], .22, STEEL, 6)
    with at((0, 1.3, 0), FRONT):
        cyl((0, 0, 0), 1.7, .5, STEEL, b=.1, n=20)
    # Left: out of the side of the bell, a bend, and up
    left = [(-5.7, .5, 1.9), (-7.1, .5, 1.9), (-7.85, .5, 2.2), (-8.2, .5, 3.0), (-8.2, .5, 10.5)]
    sweep(curve(left, 5), .62, PIPE, 14)
    for p, rot in (((-6.3, .5, 1.9), (0, 90, 0)), ((-8.2, .5, 4.0), (0, 0, 0)), ((-8.2, .5, 7.6), (0, 0, 0))):
        with at(p, rot):
            lathe([(.62, -.30), (.84, -.30), (.90, -.2), (.90, .2), (.84, .30), (.62, .30)], BRAS, n=18, angle=40)
    # Right: straight down to the joint of the hammer
    sweep([(7.1, .5, 3.1), (7.1, .5, 10.5)], .62, PIPE, 14)
    for z in (4.0, 7.6):
        with at((7.1, .5, z)):
            lathe([(.62, -.30), (.84, -.30), (.90, -.2), (.90, .2), (.84, .30), (.62, .30)], BRAS, n=18, angle=40)
    lathe([(.3, 2.3), (.86, 2.45), (.92, 3.1), (.62, 3.3)], BRAS, c=(7.1, .5, 0), n=18, angle=45)
    front([(6.35, 5.3), (6.0, 4.9), (6.0, 2.4), (6.3, 1.9), (7.9, 1.9), (8.2, 2.4), (8.2, 2.9), (7.0, 5.3)], .95, 1.25, STEEL, .08)
    for x, z in ((6.4, 4.7), (6.4, 2.4), (7.8, 2.4)):
        screw((x, .92, z), .24, 0, BRAS, 8)
    sweep([(7.1, .5, 2.5), (7.1, .5, .6), (7.1, .3, 0)], [.34, .34, .40], STEEL, 10)


def pipe():
    lathe([(.42, 0), (.42, 10)], PIPE, n=14, angle=60)
    for z in (.0, 5., 9.6):
        lathe([(.42, z), (.60, z), (.64, z + .08), (.64, z + .32), (.60, z + .40), (.42, z + .40)], BRAS, n=14, angle=40)


def knee():
    """Where two pipes of the ring meet and one goes down to the sprinkler."""
    ball((0, 0, 0), .66, PIPE, n=14)
    lathe([(.42, 0), (.42, -1.5)], PIPE, n=14, angle=60)
    lathe([(.42, -1.5), (.62, -1.46), (.66, -1.36), (.66, -1.1), (.60, -1.0), (.42, -1.0)], BRAS, n=14, angle=40)


def head():
    lathe([(.44, 0), (.50, -.06), (.50, -.34), (.62, -.50), (1.08, -.56), (1.14, -.64), (1.14, -.84), (1.06, -.92), (.90, -.94), (.84, -1.10), (.62, -1.28), (.30, -1.36), (0, -1.38)][::-1], BRAS, n=24, angle=40)
    for k in range(8):
        a = rad(45 * k)
        with at((1.0 * cos(a) * .93, 1.0 * sin(a) * .93, -.56)):
            lathe([(.10, 0), (.10, .08), (0, .11)], STEEL, n=6, angle=40)
    for k in range(10):                                                       # the slots that the water comes out of
        with around(36 * k, .80, -1.14, 0):
            box((0, 0, 0), (.16, .10, .20), DEEP, 0)


def umbrella():
    """Eight ribs, cloth that hangs between them. 6.4 wide."""
    R, N, M = 3.2, 8, 5
    def top(a, t):                                                            # a in ribs, t from the tip to the edge
        f = a % 1
        sag = 4 * f * (1 - f)
        r = R * t * (1 - .085 * sag * t ** 2)
        z = 1.25 * (1 - t ** 2.1) - .10 * sag * t * (1 - t) * 2 + .16 * sag * t ** 5
        w = 2 * pi * a / N
        return r * cos(w), r * sin(w), z
    steps = (.035, .25, .5, .74, .92, 1.)
    rows = [[top(k / M, t) for k in range(N * M)] for t in steps]
    grid(rows[::-1], CLOTH, 42, True)
    grid([[(x, y, z - .05) for x, y, z in r] for r in rows], CLOTHD, 42, True)
    for k in range(N):
        sweep([tuple(np.array(top(k, t)) + (0, 0, .015)) for t in (.06, .35, .65, 1.02)], [.04, .045, .045, .05], "gblk:enamel", 4)
        x, y, z = top(k, 1.03)
        ball((x, y, z), .09, STEEL, n=6)
        sweep([tuple(np.array(top(k, .55)) - (0, 0, .07)), (.06, 0, -.55)], .028, STEEL, 3)
    lathe([(.16, 1.2), (.13, 1.36), (.07, 1.42), (.05, 1.95), (0, 1.99)], STEEL, n=8, angle=50)
    lathe([(.065, -3.0), (.065, 1.2)], STEEL, n=8, angle=60)
    lathe([(.12, -3.0), (.12, -2.9), (.065, -2.84)], BRAS, n=8, angle=40)
    hook = [(0, 0, -2.95), (0, 0, -3.9), (0, -.08, -4.25), (0, -.34, -4.46), (0, -.62, -4.34), (0, -.72, -4.05)]
    sweep(curve(hook, 4), .125, WOOD, 8)


def bone(a, b, ra, rb, n=7):
    """A flat limb in the plane (y, z), round at both ends."""
    a, b = np.array(a, float), np.array(b, float)
    w = atan2(*(b - a)[::-1])
    out = [(b + rb * np.array((cos(w + t), sin(w + t)))) for t in np.linspace(-pi / 2, pi / 2, n)]
    return [tuple(p) for p in out + [(a + ra * np.array((cos(w + t), sin(w + t)))) for t in np.linspace(pi / 2, 3 * pi / 2, n)]]


def man():
    """The running man of every exit sign, cut out of cardboard, on a stick. His foot is at z 0, he is five high."""
    def leaf(pts, thick):
        side(pts, -thick / 2, thick / 2, PAPER, .025, 1)
    limbs = [((-.30, 3.55), (.12, 2.45), .44, .34, .30),                      # the body, leaning to the front (-y)
             ((.10, 2.45), (-.62, 2.12), .34, .25, .26), ((-.62, 2.12), (-.52, 1.28), .25, .20, .24), ((-.52, 1.22), (-.86, 1.16), .17, .15, .22),     # the knee that comes up
             ((.14, 2.42), (.66, 1.72), .34, .24, .28), ((.66, 1.72), (1.36, 1.84), .24, .18, .25), ((1.40, 1.90), (1.46, 1.62), .16, .14, .22),     # the leg behind
             ((-.36, 3.62), (-.98, 3.14), .22, .18, .27), ((-.98, 3.14), (-1.42, 3.52), .18, .15, .24),
             ((-.20, 3.62), (.46, 3.50), .22, .18, .25), ((.46, 3.50), (.74, 2.96), .18, .15, .23)]
    for a, b, ra, rb, thick in limbs:
        leaf(bone(a, b, ra, rb), thick)
    leaf([(-.62 + .46 * cos(t), 4.52 + .46 * sin(t)) for t in np.linspace(0, 2 * pi, 21)[:-1]], .30)
    box((.20, .10, 1.2), (.14, .26, 2.9), WOOD, .03, seg=1)
    for z in (2.35, 2.05):                                                    # tape
        box((.17, .10, z), (.27, .62, .17), "givory:enamel", .01, (6, 0, 0), seg=1)


def handbell():
    """Five times as large as in the hand. Its mouth is up, its handle below the origin."""
    lathe([(0, .30), (.42, .32), (.55, .44), (.62, .70), (.72, 1.3), (.92, 2.0), (1.28, 2.55), (1.56, 2.82), (1.62, 2.94), (1.58, 3.04), (1.46, 3.04)], BRAS, n=32, angle=46)
    lathe([(1.46, 3.04), (1.16, 2.60), (.82, 2.05), (.62, 1.4), (0, 1.1)], DEEP, n=28, angle=60, inside=True)
    lathe([(.66, .78), (.71, .84), (.71, .92), (.69, .98)], BRAS, n=32, angle=30)
    sweep([(0, 0, 1.2), (.24, 0, 2.5)], [.07, .09], STEEL, 6)
    ball((.28, 0, 2.66), .28, STEEL, n=12)
    lathe([(.34, .34), (.36, .22), (.36, .08), (.26, 0)][::-1], STEEL, n=16, angle=45)
    lathe([(0, -3.5), (.30, -3.46), (.44, -3.2), (.42, -2.9), (.31, -2.55), (.33, -1.9), (.40, -1.3), (.35, -.7), (.25, -.25), (.28, .02)], WOOD, n=20, angle=60)
    for z in (-2.6, -.42):
        lathe([(.24, z - .09), (.38, z - .07), (.40, z), (.38, z + .07), (.24, z + .09)], BRAS, n=18, angle=45)


def arc():
    """A piece of sound, cut out of thick paper: a sickle that bulges to -x, six high. Its middle is the middle of the circle, four to the right."""
    n = 15
    out = [(-4.0 * cos(a), 4.0 * sin(a)) for a in np.linspace(-.86, .86, n)]
    inn = [(-3.02 * cos(a * .985) - .02 - .62 * (abs(a) / .86) ** 2 * cos(a), 4.0 * sin(a) * .99) for a in np.linspace(.80, -.80, n - 2)]
    front(out + inn, -.13, .13, PAPER, .04, 1)


def puddle():
    """A flat lake with fingers, eleven wide, with a thick bright rim."""
    n = 64
    far = lambda a: 4.3 + .75 * sin(2 * a + .6) + .55 * sin(3 * a + 2.1) + .38 * sin(5 * a + .4) + .24 * sin(8 * a + 1.7)
    ring = lambda k, z: [(far(2 * pi * i / n) * cos(2 * pi * i / n) * k[0] + k[1] * cos(2 * pi * i / n), far(2 * pi * i / n) * sin(2 * pi * i / n) * k[0] + k[1] * sin(2 * pi * i / n), z) for i in range(n)]
    grid([ring((1, 0), .0), ring((1, .02), .05), ring((1, -.05), .10), ring((1, -.16), .105)], FOAM, 60, True)
    grid([ring((1, -.16), .105), ring((1, -.30), .07), ring((.62, 0), .065), ring((.25, 0), .065), ring((.01, 0), .065)], WATER, 60, True)
    q = np.random.default_rng(5)
    for a, r, s in ((.5, 6.0, .30), (2.3, 5.9, .22), (3.9, 5.6, .34), (5.2, 5.4, .2), (1.35, 5.7, .17)):
        dome((r * cos(a), r * sin(a), 0), (s, s * .9, .14), WATER, 10, 2)


MODELS = {"GearDrillBell": bell, "GearDrillHammer": hammer, "GearDrillStrap": strap, "GearDrillPipe": pipe, "GearDrillKnee": knee, "GearDrillHead": head, "GearDrillUmbrella": umbrella,
          "GearDrillMan": man, "GearDrillHandbell": handbell, "GearDrillArc": arc, "GearDrillPuddle": puddle}

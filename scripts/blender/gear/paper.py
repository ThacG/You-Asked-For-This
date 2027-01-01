"""The paper storm: the stack for the hand, one bird and one sheet, a piece of the dark column, a piece of the coat of loose forms over it,
a quarter of each flock, and what lies on the floor afterwards. Only the stack is modelled five times too large.
Three cores and three coats stand on top of each other, four quarters make a ring, and each turns for itself. Front -Y, Z up."""
import numpy as np
from gearkit import *  # noqa: F403

FORM, FOLD, BLUE, SOOT = "gform:form", "gfold:form", "gcarbon:carbon", "gsoot:carbon"


def paper(w, h, m, bend=.3, lift=0., twist=0., nu=2, nv=3, both=True, tear=0., q=None, thick=.03):
    """One sheet around the origin, w along x and h along z, its front looks to -y. bend: how far the middle stands out. lift: how far the
    upper right corner comes to the front. twist: the upper edge turned against the lower one."""
    off = q.normal(0, tear, (nv + 1, nu + 1)) if tear else np.zeros((nv + 1, nu + 1))

    def surf(i, j):
        u, v = i / nu * 2 - 1, j / nv * 2 - 1
        x, z = u * w / 2, v * h / 2
        if tear and i == 0:
            x += off[j][0]
        if tear and j == 0:
            z += off[0][i]
        y = -bend * (1 - u * u * .55 - v * v * .45) - lift * max(0, (u + v) / 2) ** 2
        a = twist * v
        return (x * cos(a) - y * sin(a), x * sin(a) + y * cos(a), z)
    P = [[surf(i, j) for i in range(nu + 1)] for j in range(nv + 1)]
    grid(P, m, 80)
    if both:
        grid([[(x, y + thick, z) for x, y, z in r[::-1]] for r in P], m, 80)


def bird(k=1., wing=0., m=FOLD):
    """A folded crane, 2 long and 2.3 wide, it flies to -y. wing: how far up its wings are, 0 is half way."""
    w = lambda p: tuple(k * v for v in p)

    def tri(*pts):
        face([w(p) for p in pts], m)

    def spike(a, b, c, d, tip):
        """Four sides that run to a point: a front, b right, c back, d left."""
        for p, q in ((a, b), (b, c), (c, d), (d, a)):
            tri(p, q, tip)
    top, low, nose, back = (0, .02, .34), (0, .05, -.44), (0, -.42, .02), (0, .46, .02)
    for s in (1, -1):
        r = (.20 * s, .02, .03)
        for p, q in ((nose, r), (r, back)):
            tri(*((p, q, top) if s > 0 else (q, p, top)))
            tri(*((q, p, low) if s > 0 else (p, q, low)))
    neck, beak = (0, -.80, .66), (0, -1.18, .50)
    spike((0, -.44, .0), (.10, -.30, .08), (0, -.16, .24), (-.10, -.30, .08), neck)
    for s in (1, -1):                                                               # the head is the folded tip
        a, b = (.075 * s, -.76, .56), (0, -.74, .72)
        tri(*((beak, a, b) if s > 0 else (a, beak, b)))
    tri(beak, (-.075, -.76, .56), (.075, -.76, .56))
    spike((0, .16, .24), (.09, .30, .06), (0, .48, .0), (-.09, .30, .06), (0, 1.12, .92))
    for s in (1, -1):
        root0, root1 = (.07 * s, -.30, .12), (.07 * s, .36, .12)
        mid0, mid1, tip = (.66 * s, -.26, .34 + wing * .5), (.62 * s, .34, .26 + wing * .5), (1.20 * s, .16, .30 + wing)
        for d in (.012, -.012):
            up = [tuple(v + (d if i == 2 else 0) for i, v in enumerate(p)) for p in (root0, mid0, tip, mid1, root1)]
            flip = (s > 0) == (d > 0)
            for t in ((0, 1, 3), (0, 3, 4), (1, 2, 3)):
                pts = [up[i] for i in t]
                tri(*(pts if flip else pts[::-1]))


def stack():
    q = np.random.default_rng(3)
    wide, deep = 6.0, 4.4
    for i in range(11):                                                             # a block of forms, never quite square
        t = .145
        box((q.uniform(-.09, .09), q.uniform(-.08, .08), .07 + i * .147), (wide - q.uniform(0, .1), deep - q.uniform(0, .1), t), "gcard:stock" if i % 2 else "givoryL:stock", .03, (0, 0, q.uniform(-1, 1)), seg=1)
    for i, (high, turn) in enumerate(((.15, 1.5), (.9, -1.), (1.9, .5))):              # the upper ones curl up at their right end
        with at((0, 0, 1.62 + i * .07), (0, 0, turn)):
            def surf(u, v, high=high):
                x = (u - .5) * (wide - .05)
                a = max(0, (u - .48) / .52)
                return (x - a ** 2.4 * high * .42, (v - .5) * (deep - .05), a ** 2.1 * high * (.72 + .5 * v))
            P = [[surf(a / 9, b / 3) for a in range(10)] for b in range(4)]
            grid(P, FORM, 80)
            grid([[(x, y, z - .05) for x, y, z in r[::-1]] for r in P], FORM, 80)
            grid([P[0][::-1], [(x, y, z - .05) for x, y, z in P[0][::-1]]], FORM, 80)
            grid([[r[-1] for r in P][::-1], [(x, y, z - .05) for x, y, z in [r[-1] for r in P]][::-1]], FORM, 80)
    # the clip bites the far edge: black steel with two rolled lips, and a wire ear
    with at((-.9, 1.75, 1.66), (0, 0, 0)):
        side([(-.52, 0), (.46, 0), (.50, .10), (.16, 1.22), (.02, 1.30), (-.12, 1.22), (-.56, .10)], -1.3, 1.3, "gsoot:enamel", .06, 2)
        for y in (-.52, .46):
            cyl((0, y, .08), .13, 2.66, "gsoot:enamel", (0, 90, 0), .03, 8)
        ear = [(-.62, -.62, .10), (-.60, -.60, .55), (-.50, -.42, 1.1), (-.30, -.28, 1.7), (-.36, -.16, 2.15), (-.50, -.10, 2.5), (-.38, -.04, 2.85), (0, .0, 2.98)]
        sweep(ear + [(-x, y, z) for x, y, z in ear[-2::-1]], .085, BRASSD, 6, angle=80)
        for x in (-.62, .62):
            cyl((x, -.60, .12), .17, .5, "gsoot:enamel", (0, 90, 0), .03, 8)


def one_bird():
    bird()


def one_sheet():
    paper(1.6, 2.1, FORM, .16, .95, .08, 6, 8, True, .045, np.random.default_rng(8))


HIGH = 4.9                                                                       # of one piece of the column, the next begins 3.5 higher


def core():
    """Dark sheets like the scales of a cone, each lifts off where the one before ends. They all run upwards to the right."""
    q = np.random.default_rng(11)
    lathe([(1.45, 0), (1.72, .8), (1.78, HIGH - 1), (1.5, HIGH)], SOOT, n=12)
    for row in range(5):
        z = .55 + row * .92
        for i in range(9):
            a = 40 * i + 19 * row + q.uniform(-6, 6)
            r = 1.98 + .22 * sin(row * 2.1 + i) + q.uniform(-.08, .12)
            m = FORM if (i * 2 + row * 3) % 11 == 0 else BLUE if (i + row * 2) % 5 < 2 else SOOT
            with at((r * sin(rad(a)), -r * cos(rad(a)), z), (q.uniform(4, 15), 0, a + q.uniform(8, 20))):
                with at((0, 0, 0), (0, -24 + q.uniform(-9, 9), 0)):
                    paper(2.35 * q.uniform(.85, 1.2), 1.5, m, .30, .75 * q.random() ** 2, q.uniform(-.1, .12), 3, 2, False)


def coat():
    """Forms that are blown along on the outside, one corner always in the air."""
    q = np.random.default_rng(23)
    for i in range(13):
        a, z = 137.5 * i + q.uniform(-10, 10), .5 + (HIGH - 1.1) * (0, 7, 3, 11, 5, 9, 1, 12, 4, 8, 2, 10, 6)[i] / 12
        r = 2.42 + q.uniform(0, .38)
        k = q.uniform(.72, 1.12)
        with at((r * sin(rad(a)), -r * cos(rad(a)), z), (q.uniform(0, 16), 0, a + q.uniform(10, 34))):
            with at((0, 0, 0), (0, -28 + q.uniform(-14, 14), 0)):
                paper(1.95 * k, 1.45 * k, FORM, .20, q.uniform(.2, .95), q.uniform(-.1, .2), 3, 3)
    for a, z, k in ((62, 3.9, .62), (205, 1.5, .7), (318, 3.0, .55)):                     # a few birds ride along
        with at((2.9 * sin(rad(a)), -2.9 * cos(rad(a)), z), (0, 0, a + 90)):
            bird(k, .25)


def flock(back=False):
    """A quarter of a ring. They fly against the clock seen from above, back: with it."""
    q = np.random.default_rng(31 + back)
    way = -1 if back else 1
    for i, k in enumerate((1.3, .72, 1.02, .62, .9)):
        a = (i + .5) * 18 + q.uniform(-4, 4) - 45
        r = 4.0 + q.uniform(-.35, .4)
        with at((r * sin(rad(a)), -r * cos(rad(a)), q.uniform(-.42, .42)), (0, way * q.uniform(-16, -4), a + way * 90 + q.uniform(-10, 10))):
            bird(k, (.55, -.1, .35, .6, .05)[i])


def litter():
    """Where it all came down. Flat on the floor, three high at most, a few birds on their side."""
    q = np.random.default_rng(41)
    for i in range(30):
        a, r = 137.5 * i, 4.15 * math.sqrt((i + .6) / 30)
        m = BLUE if i % 7 == 3 else SOOT if i % 7 == 5 else FORM
        with at((r * cos(rad(a)), r * sin(rad(a)), .05 + .035 * (i % 4)), (-90 + q.uniform(-3, 3), 0, q.uniform(0, 360))):
            paper(1.5 * q.uniform(.85, 1.1), 2.0 * q.uniform(.85, 1.1), m, .07, q.uniform(0, .4), 0, 2, 3, False)
    for x, y, a, s in ((1.6, -2.1, 20, 1), (-2.4, .6, 140, -1), (.3, 2.3, 250, 1), (-.9, -.9, 300, -1)):
        with at((x, y, .34), (8, 62 * s, a)):
            bird(.72, .1)


MODELS = {"GearPaperStack": stack, "GearPaperBird": one_bird, "GearPaperSheet": one_sheet, "GearPaperCore": core, "GearPaperCoat": coat,
          "GearPaperFlock": flock, "GearPaperBack": lambda: flock(True), "GearPaperLitter": litter}

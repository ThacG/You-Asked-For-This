"""What the picture of the whole hall shows and the sheet does not: the two side stairs, the round rug and the arched roof beams."""
from manorkit import *  # noqa: F403
from stairs import step, runner, newel, railing, panel


def manorstair():
    """Twelve steps up towards the back (Blender +y), on the solids of Furniture.HallStair: 9 wide, 22 deep, 12 high."""
    deep = 22 / 12
    for i in range(1, 13):                              # i counts from the floor
        y0 = -11 + (i - 1) * deep
        step(-4.2, 4.2, y0, y0 + deep, i)
        runner(-2.7, 2.7, y0, y0 + deep, i)
    for s in (-1, 1):
        up = lambda y: (y + 11) / deep + .75             # noqa: E731 the string just covers the noses
        x0, x1 = s * 4.05, s * 4.45
        pts = [(-11, 0), (11, 0), (11, 12), (10.4, 12), (-11, up(-11))]
        for x, m, flip in ((x1, WOOD, s < 0), (x0, WOODD, s > 0)):
            face([(x, y, z) for y, z in pts][::-1 if flip else 1], m)
        a, b = min(x0, x1), max(x0, x1)
        face([(a, -11, up(-11)), (b, -11, up(-11)), (b, 10.4, 12), (a, 10.4, 12)], WOODL)
        face([(a, -11, 0), (b, -11, 0), (b, -11, up(-11)), (a, -11, up(-11))], WOOD)
        sweep([(s * 4.5, -10.9, up(-10.9) - .3), (s * 4.5, 10.3, up(10.3) - .55)], .13, GOLD, 4)
        rail([(s * 4.45, -10.9, .35), (s * 4.45, 10.9, .35)], .24, WOODD)
        for k in range(4):                              # raised fields that grow with the stair
            a, b = -6.4 + k * 4.35, -2.6 + k * 4.35
            f = [(s * 4.49, a, 1.0), (s * 4.49, b, 1.0), (s * 4.49, b, up(b) - 1.3), (s * 4.49, a, up(a) - 1.3)]
            face(f if s > 0 else f[::-1], WOODL)
            sweep(f + [f[0]], .1, GOLDD, 4)
        railing((s * 4.2, -10.2, up(-10.2) - .1), (s * 4.2, 10.0, up(10.0) - .3), 11, 2.0, shoe=False)
        newel(s * 4.1, -10.9, 0, 3.7, 1.2)
        newel(s * 4.1, 10.5, 12, 2.6, .9)
        B((s * 4.4, 10.95, 6), (.3, .2, 12), WOODD, 0)
    B((0, 10.98, 6), (8.4, .05, 12), WOODD, 0)


def grandrug():
    """A round carpet of 24, purple with a gold border, a flower in the middle and a fringe."""
    def ring_(r0, r1, z, m, n=36):
        bm = bmesh.new()
        a = [[bm.verts.new((r * cos(2 * pi * i / n), r * sin(2 * pi * i / n), z)) for i in range(n)] for r in (r0, r1)]
        for i in range(n):
            j = (i + 1) % n
            bm.faces.new((a[0][i], a[1][i], a[1][j], a[0][j]))
        emit(bm, m, 30, flat=True)
    lathe([(11.4, .0), (11.4, .12), (0, .12)], PLUMD, n=36, angle=30)
    ring_(9.9, 11.0, .13, PLUM), ring_(9.5, 9.9, .135, GOLD), ring_(7.2, 7.5, .135, GOLDD), ring_(3.4, 3.7, .135, GOLD), ring_(11.0, 11.3, .135, GOLDL)
    for i in range(16):                                 # leaves in the border
        with at((0, 0, .14), (0, 0, 22.5 * i)):
            face([(8.35, -1.1, 0), (9.1, 0, 0), (8.35, 1.1, 0), (7.75, 0, 0)], GOLDD)
            face([(8.35, -.55, .005), (8.75, 0, .005), (8.35, .55, .005), (8.0, 0, .005)], PLUML)
    for i in range(12):                                 # petals round the middle
        with at((0, 0, .14), (0, 0, 30 * i)):
            face([(3.9, 0, 0), (5.2, -.75, 0), (6.8, 0, 0), (5.2, .75, 0)], PLUML)
            face([(4.5, 0, .005), (5.2, -.3, .005), (6.1, 0, .005), (5.2, .3, .005)], GOLDL)
    for i in range(8):
        with at((0, 0, .14), (0, 0, 45 * i)):
            face([(.5, 0, 0), (1.6, -.6, 0), (3.1, 0, 0), (1.6, .6, 0)], GOLD if i % 2 else PLUML)
    for i in range(60):                                 # the fringe
        with at((0, 0, .03), (0, 0, 6 * i + rnd.uniform(-1, 1))):
            face([(11.3, -.16, 0), (12.0, -.2, 0), (12.0, .2, 0), (11.3, .16, 0)], GOLDL)


def oldrib():
    """One arched beam across the hall, 79 wide, from its carved feet on the ledge at 0 up to 26, with a collar beam and braces. Hung by its ledge."""
    def arch(t):                                        # a flat pointed arch, t from 0 at the wall to 1 in the middle
        return 39.0 * (1 - t) ** 1.0, 2.0 + 23.6 * sin(t * pi / 2) ** .72
    line = [arch(k / 9) for k in range(10)]
    whole = [(-x, 0, z) for x, z in line] + [(x, 0, z) for x, z in line[-2::-1]]
    sweep(whole, 1.25, WOOD, section=[(1, .85), (-1, .85), (-1, -.85), (1, -.85)], angle=30)
    sweep([(x * .975, 0, z - 1.3) for x, _, z in whole], .34, WOODL, section=SQ, angle=30)
    for s in (-1, 1):
        # the foot, a carved bracket with a gold ball under it
        B((s * 38.9, 0, 1.6), (1.6, 2.6, 4.4), WOODD, .15)
        B((s * 38.7, 0, 3.6), (2.2, 3.0, .7), WOODL, .12)
        B((s * 38.7, 0, .1), (1.9, 2.8, .5), GOLDD, .1)
        # straps of iron where the timbers meet
        for k in (3, 6):
            x, z = arch(k / 9)
            X, Z = arch((k + .3) / 9)
            B((s * x, 0, z), (.9, 2.5, 3.0), BLACK, .06, (0, s * math.degrees(math.atan2(Z - z, x - X)), 0))
            for y in (-1.3, 1.3):
                ico((s * x, y, z), .24, GOLD, 1, angle=80)
        # the brace from the arch to the roof
        x, z = arch(3 / 9)
        rail([(s * x, 0, z + .6), (s * (x + 1.5), 0, 26.2)], .5, WOODD)
        x, z = arch(1.6 / 9)
        rail([(s * x, 0, z + .4), (s * (x + .6), 0, 26.2)], .45, WOODD)
    B((0, 0, 26.1), (79, 1.7, .9), WOODD, .1)
    ball_((0, 0, 23.6), .9, GOLD)


EXTRAS = {"ManorStair": manorstair, "GrandRug": grandrug, "OldRib": oldrib}

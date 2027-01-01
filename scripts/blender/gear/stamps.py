"""The stamp of approval: the giant one that comes down, and the small one for the hand. Both stand on their print, so the face is z 0."""
from gearkit import *  # noqa: F403


def handle(R, z0, top, n=36, dents=(), slim=False):
    """Knob, waist and foot. R: radius of the knob, from z0 to top. slim: the small one, a ring as its foot; the giant has a bell foot and a ring at its waist."""
    h = top - z0
    Z = lambda f: z0 + h * f                                          # heights as a share of the handle
    rb = h * .325
    c = top - rb
    knob = [(R * sin(rad(t)), c + rb * cos(rad(t))) for t in (0, 11, 23, 35, 47, 59, 71, 83, 95, 107, 118)][::-1]
    if slim:
        prof = [(R * .74, Z(0)), (R * .8, Z(.02)), (R * .83, Z(.055)), (R * .8, Z(.09)), (R * .7, Z(.11)), (R * .63, Z(.13)), (R * .59, Z(.18)), (R * .59, Z(.25)), (R * .64, Z(.34)), (R * .74, Z(.43))] + knob
    else:
        prof = [(R * .97, Z(0)), (R * .99, Z(.055)), (R * .97, Z(.08)), (R * .9, Z(.12)), (R * .78, Z(.165)), (R * .67, Z(.215)), (R * .6, Z(.265)), (R * .585, Z(.285)),
                (R * .6, Z(.288)), (R * .655, Z(.298)), (R * .67, Z(.315)), (R * .655, Z(.333)), (R * .6, Z(.343)), (R * .585, Z(.346)), (R * .595, Z(.375)), (R * .64, Z(.415)), (R * .73, Z(.458))] + knob
    turnery(prof, LACQ, n, dents)


def giant():
    handle(4.7, 7.3, 20, dents=((62, 16.9, .9, .28), (-118, 14.8, 1.1, .3), (150, 9.0, .9, .2)))
    # collar of brass with its rivets
    lathe([(4.5, 7.62), (4.8, 7.68), (5.02, 7.58), (5.12, 7.34), (5.1, 6.1), (5.28, 5.95), (5.3, 5.72), (5.1, 5.5)], BRASS, n=36, angle=38)
    studs([(i * 45 + 22.5, 5.08, 6.72) for i in range(8)], .48, n=10)
    # the block
    slabs([(6.55, 1.6, 2.35), (6.72, 1.7, 2.6), (6.72, 1.7, 4.75), (6.5, 1.65, 5.2), (6.05, 1.5, 5.5), (5.3, 1.3, 5.68)], LACQD, angle=50)
    lid(5.3, 1.3, 5.68, LACQD)
    # brass strip around it
    slabs([(6.5, 1.6, 1.72), (6.9, 1.75, 1.74), (7.0, 1.8, 1.86), (7.0, 1.8, 2.34), (6.9, 1.75, 2.46), (6.6, 1.65, 2.48)], BRASS, angle=38)
    # rubber
    slabs([(6.1, 1.35, .42), (6.45, 1.5, .5), (6.66, 1.6, .78), (6.66, 1.6, 1.75)], RUB, angle=50)
    lid(6.1, 1.35, .42, RUBD, up=False)
    word(11.7, 4.2, .42, 2.42, 9, 1.1, .06)
    # wet ink that gathers along the rim and hangs down
    out = 6.66
    wetrim = [(0, [(-4.4, 1.0), (-3.3, .74), (-2.3, .82)], (-3.15, -.85, .30)), (0, [(1.2, .7), (2.6, .9), (4.1, .78), (5.0, .98)], (3.5, -1.15, .36)),
              (90, [(-3.6, .74), (-2.2, .95), (-.9, .72)], (-1.7, -.7, .28)), (90, [(3.0, .9), (4.4, .74)], None),
              (180, [(-3.9, .8), (-2.2, .98), (-.4, .76)], (-1.2, -.95, .33)), (-90, [(-1.6, .78), (.3, .98), (1.9, .74)], (1.0, -.6, .28))]
    for turn, pts, drop in wetrim:
        with at((0, 0, 0), (0, 0, turn)):
            ink_run(out, pts, drop)


def ink_run(out, pts, drop, tris=330, k=1.):
    """Ink that gathered on the side of the rubber at y = -out, with one long drop. pts: (x, z)."""
    y = -out - .02 * k
    path = [(x, y, z) for x, z in pts]
    shapes = [S.path(path, [.24 * k if i % 2 else .17 * k for i in range(len(path))], .25 * k)]
    for x, z in pts[1:-1]:
        shapes.append(S.ball((x + .2 * k, y, z - .1 * k), (.42 * k, .2 * k, .3 * k)))
    lo_z = min(z for _, z in pts) - .7 * k
    if drop:
        x, z, r = drop
        at_z = min(pts, key=lambda p: abs(p[0] - x))[1]
        shapes += [S.rod((x, y - .03 * k, at_z), (x, y - .08 * k, z + r), .2 * k, .1 * k), S.ball((x, y - .09 * k, z + r), (r, r * .9, r * 1.2))]
        lo_z = z - r
    runs(S.join(*shapes, k=.22 * k), (pts[0][0] - .5 * k, y - .55 * k, lo_z - .1 * k), (pts[-1][0] + .6 * k, y + .45 * k, max(z for _, z in pts) + .45 * k), tris, fine=52)


def word(w, h, z, size, turn, r, bevel, fine=2, n=4):
    """The raised frame and the word APPROVED under a stamp, soaked with ink, and the blots between them. The lowest of it lies at z 0."""
    with at((0, 0, 0), (0, 0, turn)):
        t = h * .085
        o, i = rounded(-w / 2, w / 2, -h / 2, h / 2, r, n), rounded(-w / 2 + t, w / 2 - t, -h / 2 + t, h / 2 - t, r - t, n)
        b = t * .22
        def ring(pts, g, zz):
            cx = [(px, py) for px, py in pts]
            return [(px * (1 - g / (w / 2)), py * (1 - g / (h / 2)), zz) for px, py in cx]
        rows = [ring(o, 0, z), ring(o, 0, b), ring(o, b, 0), ring(i, -b, 0), ring(i, 0, b), ring(i, 0, z)]
        grid([row for row in rows], INKV, 40, True, inside=True)
    letters('APPROVED', (0, 0, z / 2), size, INKV, z, turn, bevel, fine)


def hand():
    handle(1.26, 2.02, 5.5, 20, ((60, 4.6, .3, .07),), True)
    lathe([(.98, 2.1), (1.1, 2.1), (1.17, 2.03), (1.17, 1.62), (1.24, 1.56), (1.24, 1.47), (1.15, 1.4)], BRASS, n=18, angle=38)
    studs([(i * 60 + 30, 1.16, 1.83) for i in range(6)], .165, n=8)
    y = .84
    slabs([(1.82, .42, .78), (1.86, .44, .84), (1.86, .44, 1.28), (1.76, .4, 1.43), (1.5, .32, 1.5)], LACQD, 4, (), 50, y)
    lid(1.5, .32, 1.5, LACQD, True, 4, (), y)
    slabs([(1.8, .4, .6), (1.92, .46, .62), (1.94, .47, .68), (1.94, .47, .76), (1.84, .42, .82)], BRASS, 4, (), 38, y)
    slabs([(1.7, .36, .14), (1.82, .42, .2), (1.84, .43, .62)], RUB, 4, (), 50, y)
    lid(1.7, .36, .14, RUBD, False, 4, (), y)
    word(3.05, 1.06, .14, .62, 7, .28, .012, 1, 3)
    for turn, out, pts, drop in ((0, 1.84 * y, [(-1.1, .3), (-.7, .22), (-.2, .28)], (-.62, -.16, .085)), (0, 1.84 * y, [(.5, .22), (.9, .32), (1.25, .2)], (1.0, -.24, .1)),
                                 (90, 1.84, [(-.7, .22), (-.1, .32), (.5, .22)], (.2, -.14, .085)), (180, 1.84 * y, [(-.8, .22), (0, .32), (.6, .22)], (-.3, -.2, .09))):
        with at((0, 0, 0), (0, 0, turn)):
            ink_run(out, pts, drop, 66, .3)


MODELS = {"GearStampGiant": giant, "GearStampHand": hand}

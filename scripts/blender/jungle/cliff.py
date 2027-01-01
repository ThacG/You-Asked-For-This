"""The cliff at the end of the gorge. The water is an effect that falls over the smooth lip in the middle, x -4.6 to 3.4, from z 29.6."""
from junglekit import *  # noqa: F403
from plants import frond

LIP = (-4.6, 3.4, -1.6, 29.6)                                   # x from, x to, y of the face, height


def waterfallcliff():
    with at((0, .5, 0), (0, 0, 0), (.88, .79, .955)):
        cliff_()


def cliff_():
    g = kit.random.Random(7)
    parts = []
    # every block of rock: x, y, width, depth, and the heights where it is broken through
    for x, y, w, d, hs in ((-16.0, .6, 7.4, 13.5, (0, 9, 20.5, 31)), (-10.4, -.6, 7.0, 13.0, (0, 12, 24, 33.8)), (-5.9, .8, 4.2, 9.5, (0, 8, 19, 31.2)),
                          (5.4, .8, 4.6, 9.5, (0, 11, 21, 30.6)), (9.6, .4, 6.4, 12.0, (0, 7.5, 18, 33.6)), (15.6, 1.2, 7.4, 12.5, (0, 9.5, 19, 26.5)),
                          (-.6, 3.6, 12.0, 7.6, (0, 10, 20, 29.7)), (-13.6, -4.6, 5.6, 6.4, (0, 7, 17, 26.6)), (12.4, -4.6, 5.4, 6.0, (0, 6, 14.5, 23)), (17.0, -3.6, 4.6, 6.0, (0, 8, 17.6)), (-17.8, -3.6, 4.2, 6.0, (0, 9, 19.5)), (-8.0, -4.8, 4.0, 4.8, (0, 6, 14.3)), (7.2, -4.2, 3.6, 4.6, (0, 7, 16.8))):
        for a, b in zip(hs, hs[1:]):
            o = lambda k: g.uniform(-k, k)
            parts.append(S.boulder((x + o(.35), y + o(.35), (a + b) / 2), (w * g.uniform(.94, 1.08), d * g.uniform(.94, 1.06), (b - a) * 1.03), 13, .22, .8, (o(2.5), o(2.5), o(9))))
    rock = S.join(*parts, k=.1)

    def smooth(p):                                            # the wall the water runs down, with shallow channels
        x, y, z = p.T
        wall = np.maximum(np.maximum(np.abs(x + .6) - 4.3, -1.5 + .22 * np.abs(np.sin(x * 1.9)) + .3 * np.sin(z * .28) * .5 - y), np.maximum(y - 6, z - LIP[3]))
        return np.minimum(rock(p), wall).astype(np.float32)
    shape = S.rough(smooth, .16, 2.2, 5)
    moss = up_moss(shape, .72, .34, 2.4, 6)
    S.sculpt(lambda p: np.maximum(shape(p), -p[:, 2]), (-20.5, -8.6, -.2), (20.5, 8.8, 35.2), CL, 4050, 150, keep=lambda m: m[2] > .05, tone=toned(moss, lambda m: CL))

    def lie(a, b, way):
        """Moves an edge with its moss to where the rock really ends."""
        W = Vector(way)
        m = (Vector(a) + Vector(b)) / 2
        hit = S.touch(shape, tuple(m + W * 6 - Z * 1.2), tuple(-W), 14)
        if hit is None:
            return a, b
        up = S.touch(shape, tuple(Vector(hit) - W * .9 + Z * (36 - hit[2])), (0, 0, -1), 37)
        d = (Vector(hit) - m) * 1
        d = W * d.dot(W)
        dz = Z * ((up[2] - m.z) if up else 0)
        return tuple(Vector(a) + d + dz), tuple(Vector(b) + d + dz)

    def cling(line, way):
        W, out = Vector(way), []
        for p in line:
            hit = S.touch(shape, tuple(Vector(p) + W * 4), tuple(-W), 9)
            out.append(tuple(Vector(hit) + W * .1) if hit else p)
        return out

    def top(p):
        hit = S.touch(shape, (p[0], p[1], 36), (0, 0, -1), 37)
        return (p[0], p[1], hit[2] - .15 if hit else p[2])
    for i, (x, y, sx, sy, sz) in enumerate(((-7.6, -7.0, 5.4, 3.2, 4.2), (-13.4, -7.2, 6.0, 2.8, 3.6), (6.4, -6.6, 4.6, 3.4, 4.8), (12.0, -7.3, 6.0, 2.8, 3.4), (-3.4, -6.2, 4.4, 3.4, 2.4), (1.4, -7.0, 4.8, 2.8, 1.9), (-.8, -4.4, 3.6, 2.8, 1.4), (17.0, -6.8, 4.0, 2.6, 2.7))):
        crag((x, y, sz * .46), (sx, sy, sz * 1.1), (CL, CLL, CLB)[i % 3], 16, 20 + i, .24, floor=0, turn=i)
        pad((x, y, sz * .95), sx * .38, sy * .38, .34, MO, n=9)
    for x0, x1, y, z, deep, drop in ((-8.1, -4.9, -6.05, 31.2, 2.4, 3.6), (-13.0, -8.2, -2.3, 33.4, 2.6, 2.2), (3.7, 7.1, -5.65, 30.5, 2.4, 4.0), (6.5, 10.7, -1.9, 33.1, 2.4, 2.6),
                                         ):
        fringe(*lie((x0, y, z), (x1, y, z), (0, -1, 0)), deep, drop, rnd.choice((MO, MO, MOL)), None, .14, (0, -1, 0))
    for x0, x1, y, z in ((-7.6, -13.4, 8.05, 31.3), (13.2, 8.2, 8.05, 28.2), (7.8, 3, 7.9, 29.8), (-13.6, -18.4, 7.9, 27.8)):
        fringe(*lie((x0, y, z), (x1, y, z), (0, 1, 0)), 2.4, 3.6, MO, 6, .14, (0, 1, 0))
    for y0, y1, x, z in ((-4, 2, 18.95, 23.2), (3.4, 7.4, 18.6, 23.8)):
        fringe(*lie((x, y0, z), (x, y1, z), (1, 0, 0)), 2.0, 3.4, MO, 6, .14, (1, 0, 0))
    fringe(*lie((-19.1, 3, 21.2), (-19.1, -4.6, 21.2), (-1, 0, 0)), 1.8, 3.4, MO, 7, .14, (-1, 0, 0))
    # green on the ledges
    for p, l, k in (((-16.9, -3.6, 21.6), 3.6, 7), ((-14.0, -5.4, 26.8), 3.4, 7), ((-10.4, -5.6, 27.8), 2.4, 6), ((-8.6, -5.8, 14.5), 2.2, 6), ((6.0, -4.4, 30.8), 2.7, 6), ((16.9, -3.8, 18.0), 3.0, 7), ((13.0, .4, 29), 2.8, 6), ((9.3, -5.6, 24.6), 2.1, 6), ((-13.0, 2.4, 33), 2.6, 6), ((9.4, 2.2, 33.2), 2.6, 6), ((15.4, 5.6, 24.2), 3.0, 6), ((-15, 6, 28.2), 3.0, 6)):
        bush(top(p), l * (1.2 if p[2] > 27 else 1.6), k, l * .7, (LF, LFD, LFL))
    for a, l in ((-60, 4.6), (-30, 5.2), (10, 5.0), (45, 4.6)):        # ferns at the foot on the left
        frond((-15.4, -6.0, 3.6), a, 62, l * 1.2, 96, 8, LFL, .42)
        frond((16.2, -6.0, 2.6), a, 62, l, 96, 7, LF, .42)
    for p, l in (((-16.8, -6.9, 0), 3.0), ((-5.2, -7.1, 0), 2.1), ((9.0, -7.3, 0), 2.2), ((14.2, -7.4, 0), 2.6), ((18.2, -5.4, 0), 2.4), ((-18.4, 1.0, 0), 2.6)):
        rosette(p, 7, l * 1.4, l * .62, (LF, LFD, LFL), (38, 68))
    for line, n in (([(-15.6, -7.5, 26.6), (-16.2, -7.5, 23), (-15.4, -7.4, 19), (-16.0, -7.3, 14.5)], 20), ([(-13.4, -7.5, 26.7), (-13.0, -7.5, 22.5), (-13.8, -7.4, 18.0)], 15), ([(5.0, -6.0, 30.6), (4.4, -6.0, 26), (5.0, -6.0, 22), (4.5, -6.0, 18.4)], 17), ([(16.4, -5.9, 17.8), (17.2, -5.9, 14.5), (16.6, -5.9, 11)], 12), ([(-7.8, -6.3, 31), (-7.4, -6.3, 27), (-8.0, -6.3, 24)], 11)):
        creeper(cling(line, (0, -1, 0)), n, 1.45, .13, out=(0, -1, .1), fine=2)
    creeper(cling([(19.0, .6, 22.6), (19.0, 1.0, 20), (19.2, 1.4, 17.4), (19.2, .9, 15), (19.2, .4, 12.6)], (1, 0, 0)), 12, 1.4, .13, out=(1, 0, .1), fine=2)
    creeper(cling([(-10, 8.3, 31), (-9.6, 8.3, 28), (-9.4, 8.35, 25), (-10, 8.3, 22), (-10.4, 8.35, 19)], (0, 1, 0)), 14, 1.4, .13, out=(0, 1, .1), fine=2)
    strands((-4.4, -2.0, 29.4), (-3.2, -2.0, 29.4), 3, 3.4, MOD, .16)


MODELS = {"WaterfallCliff": waterfallcliff}

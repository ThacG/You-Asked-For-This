"""The ground of the moon: crater rim, two rocks and the crystals."""
from moonkit import *  # noqa: F403


def pebbles(spots, seed=1, ms=(MROCK, MROCKD, MROCKL)):
    for i, (x, y, s) in enumerate(spots):
        crag((x, y, s * .3), (s * 1.15, s, s * .85), ms[i % len(ms)], 9, seed + i, .05)


def craterrim():
    """Steep towards the crater in front, gentle behind. Its steps are 2, 4 and 6 high."""
    def high(x, y):
        y = y + .55 * np.cos(x * .26) - .35 + .62 * np.abs(np.sin(x * .92 + .5)) ** .6 + .12 * np.sin(x * 2.9 + 1) - .2
        top = 5.75 - .012 * x * x + .3 * np.sin(x * .8 + 2) + .22 * np.sin(x * 2.1)
        front = np.clip((y + 2.8) / 1.0, 0, 1)
        back = np.clip((4.5 - y) / 3.7, 0, 1)
        back = back * (1.6 - .6 * back)
        foot = np.sqrt(np.clip((y + 3.9) / 1.6, 0, 1)) * (.9 + .25 * np.sin(x * 1.3)) * np.sqrt(np.clip((11.7 - np.abs(x)) / 2, 0, 1))
        ends = np.sqrt(np.clip((12.0 - np.abs(x)) / 3.6, 0, 1))
        return np.maximum(top * np.minimum(front, back) * ends, foot) - .3
    shape = lambda p: (p[:, 2] - high(p[:, 0], p[:, 1])) * .45
    shape = S.cut(shape, S.ball((-5.5, 2.6, 3.9), (1.2, 1.0, .8)), S.ball((3.4, 2.7, 3.9), (1.6, 1.3, .9)), S.ball((8.2, 1.7, 3.6), (.9, .8, .6)), k=.2)
    shape = S.rough(shape, .09, 1.5, 5)
    body = lambda p: np.maximum(shape(p), -p[:, 2] - .15)
    S.sculpt(body, (-12.1, -4.1, -.3), (12.1, 4.4, 6.6), MROCK, 985, 120, flat=1.2, keep=lambda mid: mid[2] > -.1,
             tone=lambda q: MROCKD if q[1] < .55 - .55 * np.cos(q[0] * .26) - 1.1 and q[2] > .9 else MROCKL if q[2] > 4.3 or q[1] > 2.6 else None)
    pebbles([(-10.2, -2.6, 1.3), (-6.2, -3.3, .9), (-1.8, -3.4, 1.4), (4.4, -3.4, 1.0), (9.6, -2.8, 1.4), (7.2, 3.3, 1.0), (-8.6, 3.2, 1.1)], 11)


def moonrocka():
    crag((.3, .3, 4.7), (14.6, 12.8, 13.8), MROCK, 30, 5, .32)
    crag((-4.2, -2.2, 3.0), (7.2, 8.2, 7.6), MROCKL, 18, 14, .26)
    crag((4.4, -2.9, 2.0), (6.6, 6.6, 5.2), MROCKD, 16, 16, .22)
    crag((3.6, 3.4, 3.2), (7.4, 6.6, 8.2), MROCK, 16, 18, .24)
    pebbles([(-6.9, -5.4, 1.9), (-4.0, -6.3, 1.2), (6.5, -5.4, 2.3), (7.2, 4.2, 1.6), (-6.3, 5.4, 1.8)], 31)


def moonrockb():
    crag((.1, .1, 1.9), (6.0, 5.2, 5.8), MROCKL, 24, 9, .16)
    crag((-1.7, -.9, 1.1), (3.1, 3.3, 3.0), MROCK, 14, 25, .12)
    crag((1.8, 1.0, 1.2), (2.9, 2.9, 3.2), MROCK, 12, 26, .12)
    pebbles([(-2.9, -2.1, .9), (2.6, -2.2, 1.1), (3.0, 1.9, .7)], 51)


def crystal(c, r, h, lean, turn, seed):
    """A six-sided crystal with a point, its edges bright and its foot glowing."""
    q = kit.random.Random(seed)
    with at(c, (lean, 0, turn)):
        n = 6
        rr = [r * q.uniform(.86, 1.1) for _ in range(n)]
        pt = lambda i, k, z: Vector((cos(i * 2 * pi / n + .3) * rr[i % n] * k, sin(i * 2 * pi / n + .3) * rr[i % n] * k, z))
        tops = [h * (.72 + .07 * q.random()) for _ in range(n)]
        tip = Vector((r * .12, 0, h))
        low = h * .24
        for i in range(n):
            j = (i + 1) % n
            tone_ = ("mcrys:shiny", "mcrysD:shiny", "mcrys:shiny", "mcrysL:shiny", "mcrys:shiny", "mcrysD:shiny")[i]
            face([pt(i, .84, -.3), pt(j, .84, -.3), pt(j, .92, low), pt(i, .92, low)], "g_cyan")
            face([pt(i, .92, low), pt(j, .92, low), pt(j, 1, tops[j]), pt(i, 1, tops[i])], tone_)
            face([pt(i, 1, tops[i]), pt(j, 1, tops[j]), tip], "mcrysL:shiny" if i % 2 else "mcrys:shiny")
            sweep([pt(i, .93, low * .8), pt(i, 1.0, tops[i])], .05 * r + .02, "mcrysL:shiny", 3, caps=False)
            sweep([pt(i, 1.0, tops[i]), tip], .045 * r + .02, "mcrysL:shiny", 3, caps=False)


def crystalcluster():
    crystal((0, .3, .7), 1.22, 7.4, 2, 10, 1)
    crystal((-1.35, -.1, .6), .74, 5.0, 17, -70, 2)
    crystal((1.45, .1, .6), .8, 5.1, 19, 75, 3)
    crystal((-2.1, -.75, .4), .46, 3.0, 30, -58, 4)
    crystal((2.2, -.7, .4), .5, 3.1, 30, 55, 5)
    crystal((.5, 1.7, .5), .6, 3.9, 20, 160, 6)
    crystal((-.5, -1.35, .4), .42, 2.4, 20, -12, 7)
    crag((0, -.2, .5), (4.9, 4.6, 2.5), MROCK, 18, 91, .1)
    crag((-1.9, -.9, .4), (3.0, 3.0, 1.7), MROCKD, 12, 92, .09)
    crag((1.9, -.7, .4), (3.1, 3.2, 1.8), MROCKL, 12, 93, .09)
    crag((.6, 1.9, .4), (3.4, 2.6, 1.9), MROCK, 12, 94, .09)
    pebbles([(-2.7, -2.0, 1.3), (2.5, -2.1, 1.5), (3.0, 1.0, 1.1), (-2.9, 1.5, 1.2)], 71)


MODELS = {"CraterRim": craterrim, "MoonRockA": moonrocka, "MoonRockB": moonrockb, "CrystalCluster": crystalcluster}

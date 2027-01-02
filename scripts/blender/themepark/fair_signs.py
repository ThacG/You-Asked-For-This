"""The boards that carry the words of the game, and the light that climbs to the bell. The words themselves come from RidesBuild."""
from fairkit import *  # noqa: F403


def frame(w, h, t, both, run=()):
    """A red board in a golden frame with bulbs, w wide and h high, its foot at z 0. The words hang .2 in front of the middle of its thickness.
    both: it can be seen from behind, too. run: where sockets for the bulbs wait that only burn while the ride runs (RideController puts them in)."""
    deep, back = .44, .44 if both else .2
    n = 3                                                                              # the boards in the middle
    for i in range(n):
        a = t * .8 + (h - 1.6 * t) * i / n
        box((0, 0, a + (h - 1.6 * t) / n / 2), (w - 1.4 * t, .22, (h - 1.6 * t) / n - .03), (RDD, "yrdD:ypeel", RDD)[i], 0, seg=1)
    mid, d = (back - deep) / 2, deep + back
    for z in (t / 2, h - t / 2):
        box((0, mid, z), (w - .3, d, t), RD, .07, seg=1)
    for s in SIDES:
        box((s * (w - t) / 2, mid, h / 2), (t, d, h - .3), RDB, .07, seg=1)
        for z in (t * .62, h - t * .62):                                               # brass corners with a star
            box((s * (w / 2 - t * .62), mid, z), (t * 1.24, d + .1, t * 1.24), QB, .06, seg=1)
            for way in (SIDES if both else (-1,)):
                with at((s * (w / 2 - t * .62), way * .0 + (mid + way * (d / 2 + .05)), z), (0, 0, 0 if way < 0 else 180)):
                    q = star_line(t * .46, None, 5)
                    skin([((Vector((a[0], 0, a[1])), Vector((b[0], 0, b[1])), Vector((0, -.09, 0))), Vector((0, -1, 0))) for a, b in zip(q, q[1:] + q[:1])], RDL, 5)
    for way in (SIDES if both else (-1,)):
        y = -deep if way < 0 else back
        k = t * 1.02                                                                   # a golden lip around the words, and another one outside
        for a, b in (((-w / 2 + k, k), (w / 2 - k, k)), ((-w / 2 + k, h - k), (w / 2 - k, h - k)), ((-w / 2 + k, k), (-w / 2 + k, h - k)), ((w / 2 - k, k), (w / 2 - k, h - k))):
            sweep([(a[0], way * .24, a[1]), (b[0], way * .24, b[1])], .085, GI, 5, caps=False, angle=50)
        for z in (.05, h - .05):
            sweep([(-w / 2 + t, y + way * .02, z), (w / 2 - t, y + way * .02, z)], .06, GI, 5, caps=False, angle=50)
        r = t * .36
        nx = max(4, round((w - 2.4 * t) / 1.15))
        for x in between(-w / 2 + 1.9 * t, w / 2 - 1.9 * t, nx):
            for z in (t / 2, h - t / 2):
                bulb((x, y, z), r, (0, way, 0), socket=None)
        for z in between(t * 1.9, h - t * 1.9, max(1, round((h - 3.8 * t) / 1.0))):
            for s in SIDES:
                bulb((s * (w - t) / 2, y, z), r, (0, way, 0), socket=None)
    for x in run:
        lathe([(.4, h - .04), (.4, h + .06), (.27, h + .12)], QB, (x, 0, 0), n=8, angle=40)


def ride():
    """The name of a ride, over its lever. The sockets are where RideController hangs its eight lamps."""
    frame(12, 3.1, .42, True, [-5.25 + 1.5 * i for i in range(8)])


def long_():
    frame(14, 2.45, .34, False)


def prize():
    frame(18, 3.0, .42, False)


def belllamp():
    """A lamp in a brass ring that climbs to the bell. Its middle is the pivot, the back of its plate at y .1."""
    with at((0, .1, 0), (90, 0, 0)):
        lathe([(.98, 0), (.98, .13), (.86, .2), (.7, .16), (.62, .1)], [QBD, QB, QB, QBD], n=18, angle=40)
        lathe([(.63, .12), (.63, .34), (.54, .4), (.5, .3)], [GI, GI, QBD], n=16, angle=40)
        lathe([(.52, .12), (0, .12)], QBD, n=12)
        skin([([Vector((.98 * cos(rad(20 * i)), .98 * sin(rad(20 * i)), 0)) for i in range(18)], Vector((0, 0, -1)))], QBD)
        for i in range(6):
            lathe([(.085, .17), (.07, .26), (0, .29)], QBD, (.8 * cos(rad(60 * i + 30)), .8 * sin(rad(60 * i + 30)), 0), n=5, angle=60)
        lathe([(.24, .1), (.3, .3), (.36, .5), (.34, .68), (.2, .84), (0, .88)], "g_core", n=10, angle=85)
        lathe([(.5, .3), (.6, .5), (.61, .7), (.5, .94), (.28, 1.1), (0, 1.15)], "g_shell", n=14, angle=85)


MODELS = {"SignRide": ride, "SignLong": long_, "SignPrize": prize, "BellLamp": belllamp}

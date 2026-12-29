"""Pieces only the cinematic uses: the shutter that closes a capsule's doorway, and the shop as seen from its car park on the moon."""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "../boss_desk"))
from kit import *  # noqa: F403

UP = (90, 0, 0)


def shutter():
    """Fills the lit doorway of every lobby capsule: 9 wide, 8.4 high, front face at y = 0."""
    with at((0, .5, 0), UP):
        emit(plate_bm(arch(9.1, 8.45, 1.7), .5, .06, 1), "gunmetal")
    for s in (-1, 1):
        box((s * 2.2, -.08, 3.2), (3.9, .3, 5.6), "white", .22, seg=2)
        box((s * 2.2, -.26, 1.3), (3.3, .12, .8), "yellow", .05, seg=1)
        for k in range(4):
            box((s * 2.2 - 1.2 + k * .8, -.33, 1.3), (.34, .05, 1.0), "ink", 0, (0, 28, 0))
        cyl((s * 2.2, -.2, 4.3), 1.12, .3, "charcoal", UP, .08, 20), cyl((s * 2.2, -.36, 4.3), .86, .06, "g_warm", UP, 0, 20)
        tube((s * 2.2, -.3, 4.3), .84, 1.0, .14, "brass", UP, .04, 20)
        for a in range(6):
            cyl((s * 2.2 + 1.02 * cos(a * pi / 3 + .3), -.4, 4.3 + 1.02 * sin(a * pi / 3 + .3)), .07, .1, "steel", UP, 0, 6)
        box((s * .28, -.34, 3.0), (.16, .22, 1.5), "red", .05, seg=1)
    box((0, -.22, 3.2), (.14, .1, 5.9), "g_state", 0)
    box((0, -.14, 6.9), (3.6, .2, .6), "charcoal", .08, seg=1)
    text("MIND THE UNIVERSE", (0, -.27, 6.9), .25, "yellow", depth=.02)


def shop():
    """The big shop, 116 wide, front at y = 0, standing on z = 0."""
    W, H, D = 116, 24, 54
    box((0, D / 2, H / 2), (W, D, H), "navy", .5, seg=1)
    box((0, D / 2, H + .6), (W + 2, D + 2, 1.6), "charcoal", .3, seg=1), box((0, -.7, H - 1.4), (W + 2, 1.2, .5), "g_mint", 0)
    box((0, -.5, 1.1), (W + .6, 1.2, 2.2), "gunmetal", .2, seg=1)
    for k in range(-6, 7):                                             # ribs, so the wall is not a flat box
        if abs(k) > 1:
            box((k * 8.9, -.5, 12), (1.1, 1.3, 21), "charcoal", .2, seg=1)
    # Shop windows with the lights still on, and shelves behind them.
    for k in (-5.5, -4.5, -3.5, -2.5, 2.5, 3.5, 4.5, 5.5):
        x = k * 8.9
        box((x, -.12, 7.4), (7.2, .3, 8.6), "g_warm", 0)
        for z in (4.6, 7.2, 9.8):
            box((x, -.36, z), (7.2, .2, .22), "ink", 0)
            for j in range(5):
                w, h = rnd.uniform(.5, 1.1), rnd.uniform(.8, 1.7)
                box((x - 2.8 + j * 1.35 + rnd.uniform(-.2, .2), -.36, z + .1 + h / 2), (w, .2, h), "ink", 0)
        for s in (-1, 1):
            box((x + s * 3.7, -.5, 7.4), (.3, .6, 9.2), "steel", .06, seg=1)
        box((x, -.5, 11.9), (7.7, .7, .4), "steel", .06, seg=1), box((x, -.6, 2.9), (7.9, 1, .4), "steel", .06, seg=1)
        with at((x, -.7, 13.4), (18, 0, 0)):                               # striped awnings
            for j in range(6):
                box((-3.2 + j * 1.28, -1, 0), (1.28, 3, .16), "red" if j % 2 else "ceramic", 0)
    # The way in.
    box((0, -2.2, 6.6), (19, 4.4, 13.2), "charcoal", .4, seg=1), box((0, -4.5, 5.4), (13.4, .4, 9.6), "g_warm", 0)
    for x in (-6.9, -.1, .1, 6.9):
        box((x, -4.8, 5.3), (.35, .5, 9.8), "steel", .06, seg=1)
    box((0, -4.8, 10.4), (14.2, .5, .5), "steel", .06, seg=1), box((0, -5.4, 13.4), (21, 6.6, .8), "red", .2, seg=1), box((0, -8.8, 13.4), (21, .2, .5), "g_warm", 0)
    # The sign: letters on a board that leans out a little.
    with at((0, -1.4, 18.6), (-4, 0, 0)):
        rbox_ = rbox_bm((74, 9, 1.4), 2, .3, 4, 1)
        with at((0, .7, 0), UP):
            emit(rbox_, "ink")
        for s in (-1, 1):
            box((0, -.86, s * 4.1), (71, .14, .22), "g_mint", 0)
        text("SUPERMARKET", (0, -.75, .1), 7.2, "g_warm", depth=.3)
    # On the roof: the reason for tonight's contract.
    with at((38, 12, H + 1.3), (0, 0, -18)):
        box((0, 0, 2), (9, 7, 4), "gunmetal", .3, seg=1)
        ball((0, 0, 9.2), (5.4, 6.4, 5.6), "ceramic", n=16), ball((0, -4.6, 15), (3, 3, 3.8), "ceramic", n=14)
        plate([(0, 0), (2.4, .6), (0, 1.4)], 1, "orange", (-.5, -7.2, 14.6), (90, 0, -90), b=.1, seg=1)
        for a, r in ((-4.9, 1.1), (-3.6, 1.5), (-2.2, 1.2)):
            ball((0, a, 18.9 + r * .4), (.6, r, r * 1.2), "red", n=8)
        for s in (-1, 1):
            ball((s * 2.4, -6, 15.9), .55, "ink", n=8), ball((s * 4.6, .8, 9.4), (1.2, 4, 3), "cream", n=10)
            cyl((s * 2, 0, 4.2), .5, 2, "orange", n=8)
        for a in (-40, -15, 12, 38):
            with at((0, 4.6, 11.5), (0, a, 0)):
                sweep([(0, 0, 0), (0, 3, 3.6), (0, 4.4, 7)], [1.4, 1.3, .3], "teal", 6)
    for x, y in ((-40, 20), (-26, 34), (8, 30), (-8, 16)):
        slab((x, y, H + 1.4), (8, 6, 4), "steel", .3, seg=1), cyl((x, y, H + 5.6), 2.2, .5, "charcoal", n=12)
    sweep([(-40, 20, H + 3), (-33, 20, H + 3), (-33, 34, H + 3), (-26, 34, H + 3)], .8, "steel", 8)
    sweep([(-52, 6, H), (-52, 6, H + 15)], [.4, .15], "gunmetal", 6), ball((-52, 6, H + 15.5), .7, "g_red", n=8)
    return {"reach": 5}


if __name__ == "__main__":
    run({"FilmShutter": shutter, "FilmShop": shop})

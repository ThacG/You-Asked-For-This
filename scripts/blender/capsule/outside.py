"""The capsule as the crew sees it from the shop: a docking front in its own colour, and on top the desk object it was made from.

Room coordinates, like interior.py: the floor is z 0, the front wall ends at y = -8, the doorway is 10 wide and 9 high and stays free.
The shop's own walls hide the sides from x = 20 on, and its roof steel starts at 21.
"""
import os
import sys

sys.path[:0] = [os.path.join(os.path.dirname(os.path.abspath(__file__)), "../boss_desk"), os.path.join(os.path.dirname(os.path.abspath(__file__)), "../shop")]
from kit import *  # noqa: F403
import detail  # noqa: E402

UP = (90, 0, 0)
F = -8.05                                                          # the plain front wall


def sides(paint, trim, number):
    """The tanks left and right of the room, in the colour of the capsule."""
    def build():
        for s in (-1, 1):
            # the tank beside the room
            rbox((s * 15.6, -3.6, .7), (7.8, 10.4, 11.9), paint, 1.5, .45, seg=4, bseg=2)
            rbox((s * 15.6, -3.6, 2.5), (7.95, 10.55, .5), trim, 1.55, .1, seg=4, bseg=1), rbox((s * 15.6, -3.6, 10.2), (7.95, 10.55, .5), trim, 1.55, .1, seg=4, bseg=1)
            rbox((s * 15.6, -3.8, -.1), (8.2, 10.8, 1.0), "charcoal", 1.4, .2, seg=3, bseg=1)
            with at((s * 15.6, -8.85, 0)):                          # porthole, vent, number
                tube((0, 0, 6.8), 1.15, 1.7, .5, trim, UP, .1, 20), cyl((0, .05, 6.8), 1.2, .16, "g_warm", UP, 0, 20)
                box((0, -.12, 6.8), (2.4, .16, .2), "charcoal", 0), box((0, -.12, 6.8), (.2, .16, 2.4), "charcoal", 0)
                bolts([(1.43 * cos(rad(60 * k + 30)), -.28, 6.8 + 1.43 * sin(rad(60 * k + 30))) for k in range(6)], "charcoal", .1)
                vent((0, -.02, 3.95), 4.2, 1.5, 4)
                if s > 0:
                    text(number, (0, -.06, 9.3), .95, trim, depth=.05)
                else:
                    text("NO REFUNDS", (0, -.06, 9.3), .62, trim, depth=.05)
            with at((s * 16.9, -9.3, .1)):                          # the clamp that holds on to the shop floor
                rbox((0, 0, 0), (2.4, 1.6, 1.5), "yellow", .25, .12, seg=2, bseg=1), box((0, -.95, .2), (2.8, 1.0, .4), "charcoal", .08, seg=1)
                cyl((0, -.1, 1.9), .34, 1.2, "chrome", b=.05, n=10)
        detail.hull(paint, trim)
        return {"ground": 0, "reach": 3}
    return build


def airlock():
    """What every capsule has: armour, the collar round the doorway, the board behind the name and the deck above."""
    for s in (-1, 1):
        rbox((s * 9.2, F - .1, .1), (5.4, .5, 11.2), "gunmetal", .15, .08, seg=1, bseg=1)
        for z, h in ((.6, 2.7), (3.7, 3.1), (7.2, 2.9)):
            rbox((s * 9.3, F - .42, z), (4.3, .2, h), "charcoal", .3, .06, seg=1, bseg=1)
            bolts([(s * 9.3 + dx, F - .56, z + dz) for dx in (-1.8, 1.8) for dz in (.35, h - .35)], "steel", .11)
        sweep(soft([(s * 9.9, F - .5, 4.1), (s * 9.9, F - 1.2, 4.1), (s * 9.9, F - 1.2, 6.4), (s * 9.9, F - .5, 6.4)], .25, 2), .14, "yellow", 6)   # grab rail
        # the airlock collar round the doorway
        rbox((s * 5.95, F - .75, 0), (1.5, 1.7, 10.4), "charcoal", .3, .14, seg=2, bseg=1)
        box((s * 5.16, F - .75, 4.6), (.12, .3, 8.8), "g_state", 0)
        for k in range(6):
            plate([(-.55, 0), (.55, .75), (.55, 1.35), (-.55, .6)], .05, "yellow", (s * 5.95, F - 1.61, .5 + k * 1.3), UP, b=0)
        sweep(curve([(s * 7.1, F - .6, 10.8), (s * 7.5, F - 1.1, 9.2), (s * 7.2, F - .9, 7), (s * 7.6, F - .5, 5.4)], 4), .2, "rubber", 6)   # air hoses
        rbox((s * 7.6, F - .5, 4.7), (.8, .5, .9), "darkred", .1, .06, seg=1, bseg=1)
        lathe([(.55, 0), (.55, .5), (.38, .75), (0, .8)], "g_state", (s * 9.9, F - .5, 11.6), n=12), cyl((s * 9.9, F - .5, 11.45), .75, .4, "charcoal", b=.06, n=12)
    rbox((0, F - .75, 9.1), (13.4, 1.7, 1.3), "charcoal", .3, .14, seg=2, bseg=1)
    box((0, F - .75, 9.05), (9.9, .3, .12), "g_state", 0)
    rbox((0, F - .35, 10.05), (17.6, .9, 2.6), "gunmetal", .4, .14, seg=3, bseg=1)      # behind the name plate
    bolts([(x, F - .86, z) for x in (-8.45, 8.45) for z in (10.4, 12.3)], "chrome", .16)
    plate([(-5, 0), (5, 0), (4.6, 1.3), (-4.6, 1.3)], .1, "steel", (0, F - 1.35, .0), (0, 0, 180), b=0)                 # door sill
    rbox((0, -3.8, 12.3), (39, 9.6, .7), "charcoal", 1.2, .15, seg=3, bseg=1)               # the deck the top stands on
    box((0, -8.62, 12.7), (34, .12, .16), "g_cyan", 0)
    return {"ground": 0, "reach": 3}


def stapler():
    """The arm stands open, as if it had just bitten the shop."""
    rbox((1, -3.8, 13), (35, 6.4, 1.2), "steel", .8, .25, seg=3, bseg=1), rbox((13.5, -3.8, 14.1), (5, 4.6, .5), "gunmetal", .4, .1, seg=2, bseg=1)
    with at((-15, -3.8, 14.4), (0, -7, 0)):
        rbox((15.5, 0, .2), (31, 4.6, 1.5), "chrome", .4, .15, seg=2, bseg=1)
        for k in range(26):                                        # the staples
            box((3 + k * 1.05, -2.36, 1.0), (.5, .12, .8), "gunmetal", 0)
        with at((0, 0, 1.9), (0, -2.5, 0)):
            bm = plate_bm(soft([(-2.6, 0), (32.5, 0), (33.6, 1.6), (32.6, 3.0), (24, 4.1), (6, 4.2), (-1.6, 3.4), (-3.2, 1.6)], .7, 3, True), 6.4, .5, 2)
            bmesh.ops.rotate(bm, cent=(0, 0, 0), matrix=Euler((pi / 2, 0, 0)).to_matrix(), verts=bm.verts)
            bmesh.ops.translate(bm, vec=(0, 3.2, 0), verts=bm.verts)
            emit(bm, ["red"])
            box((16, -3.26, .8), (30, .12, .3), "g_cyan", 0), rbox((13, -3.25, 1.6), (12, .16, 1.7), "darkred", .3, .05, seg=2, bseg=1)
            text("STAPLE", (13, -3.36, 2.42), 1.25, "white", depth=.06)
    cyl((-15.6, -3.8, 15.6), 2.0, 7.4, "charcoal", UP, .2, 20), cyl((-15.6, -7.6, 15.6), 1.2, .4, "chrome", UP, .1, 16)
    for k in range(6):                                             # spring
        torus((-10.6, -3.8, 14.6 + k * .32), .9, .14, "brass", n=12, k=5)
    return {"ground": 12.5, "reach": 3}


def clock():
    """Half an alarm clock, permanently five minutes late."""
    c, y = 12.6, -4
    for r, h, y0, m, b in ((8.6, 6, y + 3, "red", .6), (8.9, .8, y - 2.4, "chrome", .2), (7.9, .3, y - 3.05, "cream", .05)):
        plate([(r * cos(rad(a)), r * sin(rad(a))) for a in range(0, 181, 6)], h, m, (0, y0, c), UP, b=b, seg=2)
    f = y - 3.45
    for k in range(-5, 6):
        a, big = rad(k * 15 + .001), k % 2 == 0
        box((7.2 * sin(a), f, c + 7.2 * cos(a)), (.4 if big else .16, .14, 1 if big else .5), "ink", 0, (0, k * 15, 0))
    for s, a in (("12", 0), ("11", -30), ("1", 30), ("10", -60), ("2", 60)):
        text(s, (5.6 * sin(rad(a)), f, c + 5.4 * cos(rad(a)) - .1), 1.3, "ink")
    for a, L, w, m in ((-38, 3.6, .6, "ink"), (22, 5, .42, "ink"), (52, 5.2, .16, "g_red")):
        with at((0, f - .15, c + .5), (0, a, 0)):
            plate([(-w / 2, -.3), (w / 2, -.3), (w * .4, L * .8), (0, L), (-w * .4, L * .8)], .14, m, rot=UP, b=0)
    cyl((0, f - .2, c + .5), .6, .5, "brass", UP, .1, 14)
    for s in (-1, 1):                                              # the bells stand beside it, the roof is too low
        with at((s * 13.2, y, 13), (0, s * 14, 0)):
            cyl((0, 0, .6), .5, 1.6, "chrome", n=10)
            lathe([(3.9, 1.0), (4.05, 1.1), (4.05, 1.5), (3.8, 2.5), (3.0, 3.9), (1.7, 4.7), (.6, 5), (0, 5.05)], "brass", n=22)
            tube((0, 0, 1.4), 3.95, 4.2, .24, "g_warm", b=.03, n=22), ball((0, 0, 5.2), .5, "chrome", n=10)
        sweep(curve([(s * 13.2, y - 3, 17), (s * 10.4, y - 3.6, 18.6), (s * 8.7, y - 3, 18)], 5), .22, "chrome", 6), ball((s * 8.9, y - 3, 18), .7, "charcoal", n=10)
    return {"ground": 12.5, "reach": 3}


def lunchbox():
    """A tin lid with its handle up, and lunch on the badge."""
    rbox((0, -3.8, 13), (34, 8, .8), "chrome", 2, .2, seg=4, bseg=1), rbox((0, -3.8, 13.5), (33, 7.4, 4.6), "blue", 2, 1.1, seg=4, bseg=3)
    box((0, -7.72, 14.2), (26, .1, .2), "g_cyan", 0)
    for s in (-1, 1):
        rbox((s * 9.5, -8, 12.9), (2.6, .9, 2.4), "chrome", .3, .15, seg=2, bseg=1), box((s * 9.5, -8.5, 13.5), (1.4, .2, .5), "charcoal", .05, seg=1)
        rbox((s * 6, -3.8, 17.8), (2.2, 2.6, .8), "chrome", .4, .15, seg=2, bseg=1)
        for x in (12.4, 14.4):
            ball((s * x, -3.8 - 3.6 + (.5 if x > 14 else 0), 16.4), .3, "chrome", n=8)
    sweep(soft([(-6, -3.8, 18.4), (-6, -3.8, 20.8), (6, -3.8, 20.8), (6, -3.8, 18.4)], 1.4, 5), .5, "charcoal", 10)
    for k in range(6):
        tube((-3.25 + k * 1.3, -3.8, 20.8), .48, .78, .36, "rubber", (0, 90, 0), .05, 12)
    with at((0, -7.6, 15.6), (0, -5, 0)):
        bread = soft([(-2.6, -1.5), (2.6, -1.5), (2.6, .7), (2.9, 1.2), (2.2, 1.9), (0, 2.1), (-2.2, 1.9), (-2.9, 1.2), (-2.6, .7)], .4, 2, True)
        for k, (m, h, s) in enumerate((("white", .25, 1.16), ("crust", .5, 1), ("paper", .75, .84))):
            plate([(x * s, z * s) for x, z in bread], h, m, rot=UP, b=.08)
        for m, z, w in (("lettuce", -1.0, 5.4), ("tomato", -.62, 5), ("cheese", -.3, 5.2)):
            box((0, -.8, z), (w, .4, .34), m, .1, seg=1)
    return {"ground": 12.5, "reach": 3}


def tape():
    """The roll in its dispenser, with the loose end hanging over the name plate."""
    for s in (-1, 1):
        with at((s * 9.4 - 1.2, -3.8, 12.9), (90, 0, 90)):
            plate(soft([(-4.4, 0), (4.4, 0), (4.4, 3.4), (2.6, 7.4), (0, 8.4), (-2.6, 7.4), (-4.4, 3.4)], 1.1, 3, True), 2.4, "green", b=.4, seg=2)
        cyl((s * 10.8, -3.8, 17.4), 1.6, .4, "white", (0, 90, 0), .1, 18), cyl((s * 11.05, -3.8, 17.4), 1.05, .2, "g_cyan", (0, 90, 0), 0, 18)
        rbox((s * 14.6, -3.8, 12.9), (6, 6.4, 2.2), "darkgreen", .8, .3, seg=3, bseg=1), text("STICKY", (s * 14.6, -7.05, 14), .95, "yellow", depth=.05)
    with at((0, -3.8, 17.3), (0, 90, 0)):
        tube((0, 0, 0), 2.6, 4.3, 15.6, "paper", b=0, n=24), tube((0, 0, 0), 2.2, 2.7, 16, "crust", b=0, n=20), cyl((0, 0, 0), .9, 18, "chrome", b=.08, n=12)
    rbox((0, -7.4, 13), (16, .9, 1.2), "chrome", .2, .12, seg=2, bseg=1)
    for k in range(20):
        plate([(-.36, 0), (.36, 0), (0, .8)], .2, "chrome", (-7.4 + k * .78, -7.8, 14.1), UP, 0)
    pts = [(0, -3.8 + 4.34 * cos(rad(a)), 17.3 + 4.34 * sin(rad(a))) for a in range(110, 191, 10)] + [(0, -8.35, 15.4), (0, -8.95, 14.4), (0, -9.3, 13.2)]
    sweep(pts, 1, "cream", section=[(5, .05), (-5, .05), (-5, -.05), (5, -.05)])
    return {"ground": 12.5, "reach": 3}


def globe():
    """Half a snow globe. The weather inside is always better."""
    c, z = (0, -3.6), 13.6
    for r, z0, h, m in ((9.6, 12.9, .9, "woodD"), (9.3, 13.7, .4, "brass"), (8.7, 13.9, .3, "snow")):
        plate([(r * cos(2 * pi * k / 36), min(5, max(-4.3, r * .55 * sin(2 * pi * k / 36)))) for k in range(36)], h, m, (c[0], c[1], z0), b=.1, seg=1)
    with at((c[0], c[1], z), (0, 0, 0), (1, .5, .88)):
        lathe([(8.5 * cos(rad(a)), 8.5 * sin(rad(a))) for a in range(0, 90, 9)] + [(0, 8.5)], "glass", n=32, angle=80)
        for lo, hi, w in ((18, 60, .3), (66, 74, .24)):
            pts = [(-8.6 * cos(rad(e)) * sin(rad(50)), -8.6 * cos(rad(e)) * cos(rad(50)), 8.6 * sin(rad(e))) for e in np.linspace(lo, hi, 8)]
            sweep(pts, [w * sin(pi * (k + .4) / 7.8) for k in range(8)], "snow", 5)
    ico((0, -3.2, 14), (7.6, 3.4, 1.5), "snow", 2, .12, .7, seed=3)
    with at((1.4, -3.2, 15.1), (0, 0, 0), (.72, .72, .72)):         # the cottage
        rbox((0, 0, -.4), (5, 3.6, 3.4), "brick", .2, .1, seg=1, bseg=1), plate([(-2.4, 3), (2.4, 3), (0, 5)], 3.4, "brick", (0, 1.7, 0), UP, 0)
        for s in (-1, 1):
            box((s * 1.45, 0, 4.0), (3.8, 4.6, .45), "snow", .12, (0, s * 40, 0), seg=1), box((s * 1.4, -1.85, 1.6), (1.1, .14, 1.2), "g_warm", 0)
        rbox((0, -1.8, -.3), (1.1, .24, 2.1), "woodD", .1, .05, seg=1, bseg=1)
    for x, y, h in ((-4.6, -3.4, 5.6), (-2.6, -2.2, 6.4), (5.2, -3.2, 4.6)):
        cyl((x, y, 14.8), .22, 1.2, "bark", n=6, b=0)
        for k, (r, a, b) in enumerate(((.3, .1, .5), (.24, .34, .74), (.16, .6, 1))):
            lathe([(0, h * a + .1), (h * r, h * a), (h * .02, h * b)], "leafC" if k % 2 else "leafA", (x, y, 14.4), n=8, angle=30)
            lathe([(h * r * .55, h * a + h * (b - a) * .45), (h * .015, h * b + .1)], "snow", (x, y, 14.4), n=8)
    for s in (-1, 1):
        ico((s * 14, -4, 13), (4.6, 3.8, 1.5), "snow", 2, .15, .8, seed=5 + s)
        rbox((s * 14, -7.2, 13), (5, .8, 1.5), "woodM", .2, .1, seg=2, bseg=1), text("SNOW", (s * 14, -7.66, 13.75), .9, "white", depth=.05)
    return {"ground": 12.5, "reach": 3}


if __name__ == "__main__":
    run({"HullDoor": airlock, "HullStapler": sides("red", "steel", "01"), "HullClock": sides("teal", "brass", "02"), "HullLunchbox": sides("blue", "chrome", "03"),
         "HullTape": sides("green", "cream", "04"), "HullGlobe": sides("woodM", "brass", "05"),
         "TopStapler": stapler, "TopClock": clock, "TopLunchbox": lunchbox, "TopTape": tape, "TopGlobe": globe})

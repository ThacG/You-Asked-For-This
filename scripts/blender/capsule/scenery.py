"""What is outside the capsule's window: the shop's car park on a small moon, and the rocks that pass on the way there."""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "../boss_desk"))
from kit import *  # noqa: F403


def lamp():
    cyl((0, 0, .8), .9, 1.6, "stone", b=.15, n=12), cyl((0, 0, 12), .26, 21, "gunmetal", b=.05, n=8, r2=.18)
    for s in (-1, 1):
        sweep([(0, 0, 22), (s * 1.2, 0, 22.6), (s * 3, 0, 22.7)], .14, "gunmetal", 6)
        rbox((s * 3.9, 0, 22.4), (2.4, 1.1, .5), "gunmetal", .3, .12, seg=2)
        box((s * 3.9, 0, 22.38), (2, .8, .08), "g_warm", 0)


def car(paint, box_back):
    """A family car from about 1990, 15 studs long, driving towards -Y."""
    def build():
        side = [(-7.4, 1.5), (-7.2, 3.0), (-3.6, 3.5), (-1.5, 5.6), (3.6, 5.8), (5.2, 3.9) if not box_back else (6.6, 5.6), (7.3, 3.7), (7.4, 1.5)]
        with at((-3, 0, 0), (90, 0, 90)):
            emit(plate_bm([(y, z) for y, z in side], 6, .35, 2), paint)
        glass = [(-3.1, 3.7), (-1.35, 5.3), (3.4, 5.45), (4.6, 3.95) if not box_back else (6.2, 5.3), (4.6, 3.8) if not box_back else (6.6, 3.9)]
        with at((-3.04, 0, 0), (90, 0, 90)):
            emit(plate_bm(glass, 6.08, 0), "ink")
        with at((0, -2.47, 4.62), (-49, 0, 0)):
            box((0, 0, 0), (5.1, 2.4, .1), "ink", 0)
        for s in (-1, 1):
            box((s * 3.02, .9, 4.6), (.14, .25, 1.9), paint, 0)
            for y in (-4.7, 4.6):
                cyl((s * 2.75, y, 1.15), 1.15, .8, "rubber", (0, 90, 0), .12, 14), cyl((s * 3.1, y, 1.15), .62, .2, "chrome", (0, 90, 0), .05, 10)
            box((s * 2.2, -7.42, 2.5), (1.2, .1, .5), "ceramic", .04, seg=1), box((s * 2.3, 7.42, 2.7), (1.1, .1, .5), "g_red", 0)
        box((0, -7.45, 1.5), (6, .4, .5), "gunmetal", .1, seg=1), box((0, 7.45, 1.5), (6, .4, .5), "gunmetal", .1, seg=1)
        return {"ground": 0}
    return build


def trolleys():
    for y in (-1.7, 1.7):
        sweep([(-6, y, 0), (-6, y, 2.6), (6, y, 2.6), (6, y, 0)], .13, "steel", 6), sweep([(-6, y, 1.4), (6, y, 1.4)], .09, "steel", 6)
    box((-6, 0, 5), (.2, 3.6, 1.6), "blue", .06, seg=1), sweep([(-6, 0, 0), (-6, 0, 4.4)], .13, "steel", 6)
    for k in range(5):
        x = -3.4 + k * 1.35
        box((x, 0, 1.9), (2.1, 1.7, 1.2), "steel", .08, seg=1), box((x + 1.2, 0, 2.7), (.18, 1.9, .18), "red", .05, seg=1)
    with at((10.5, 1, 0), (0, 0, 40)):                                  # one that got away
        box((0, 0, 1.9), (2.4, 1.7, 1.2), "steel", .08, seg=1), box((1.3, 0, 2.7), (.18, 1.9, .18), "red", .05, seg=1)
        for a in (-.9, .9):
            for b in (-.65, .65):
                cyl((a, b, .25), .25, .14, "rubber", (90, 0, 0), .03, 8), box((a, b, .85), (.1, .1, 1), "steel", 0)


CRATERS = [(-62, 96, 26, 7), (74, 70, 17, 5), (18, 132, 34, 8), (-108, 60, 20, 6), (112, 128, 24, 7), (-30, 74, 8, 2.6), (44, 88, 7, 2.2), (-84, 150, 18, 5), (66, 34, 6, 1.6), (-70, 30, 7, 1.8)]


def moon():
    """Ground from the capsule outwards (+Y here), flat under the car park, with hills that fall away at the edge of the little moon."""
    bm = bmesh.new()
    xs, ys = [-170 + 340 * i / 54 for i in range(55)], [-8 + 188 * (j / 40) ** 1.15 for j in range(41)]
    grid = {}
    for i, x in enumerate(xs):
        for j, y in enumerate(ys):
            pad = max(abs(x) / 60, abs(y - 26) / 34)                       # the car park
            open_ = min(1, max(0, (pad - 1) / .45))
            z = 5.5 * noise.noise(Vector((x * .021, y * .021, 1))) + 1.5 * noise.noise(Vector((x * .075, y * .075, 5)))
            z += 9 * min(1, max(0, (y - 84) / 60)) + 7 * min(1, max(0, (abs(x) - 74) / 60))
            for cx, cy, r, deep in CRATERS:
                d = math.hypot(x - cx, y - cy) / r
                z += -deep * (1 - d * d) if d < .9 else deep * .5 * math.exp(-((d - 1.05) / .2) ** 2)
            far = max(0, math.hypot(x * .85, y) - 118)
            grid[i, j] = bm.verts.new((x, y, open_ * z - .08 - far * far * .016))
    for i in range(54):
        for j in range(40):
            f = bm.faces.new([grid[i, j], grid[i + 1, j], grid[i + 1, j + 1], grid[i, j + 1]])
            c = f.calc_center_median()
            f.material_index = 1 if min(math.hypot(c.x - a, c.y - b) / r for a, b, r, _ in CRATERS) < .85 else 2 if noise.noise(Vector((c.x * .05, c.y * .05, 9))) > .28 else 0
    emit(bm, ["stone", "stoneD", "steel"], 60)
    for k in range(16):
        x, y = rnd.uniform(-130, 130), rnd.uniform(66, 140)
        ico((x, y, 1.5), (rnd.uniform(1.2, 4), rnd.uniform(1.2, 3), rnd.uniform(1, 3)), "stone", 1, .5, seed=k, flat=True)
    return {"ground": -30, "reach": 4}


def rock(seed, long):
    def build():
        ico((0, 0, 0), (1.5 * long, 1.2, 1.1), "stone", 3, .55, .55, seed=seed, angle=35)
        for k in range(5):
            a = rnd.uniform(0, 6.28)
            ico((cos(a) * long, sin(a) * .8, rnd.uniform(-.7, .7)), rnd.uniform(.3, .55), "gunmetal", 1, .4, seed=seed + k, flat=True)
        return {"ground": -30}
    return build


def cart():
    """A lost shopping trolley, on its way to nowhere."""
    for z, w, l in ((1.1, .85, 1.25), (1.6, .95, 1.4), (2.1, 1.05, 1.55)):
        sweep([(-l, -w, z), (l, -w, z), (l, w, z), (-l, w, z), (-l, -w, z)], .05, "chrome", 5)
    for k in range(7):
        x = -1.2 + k * .4
        for s in (-1, 1):
            sweep([(x, s * .85, 1.1), (x * 1.22, s * 1.05, 2.1)], .03, "steel", 4)
        box((x, 0, 1.1), (.05, 1.7, .05), "steel", 0)
    sweep([(1.55, -1.05, 2.1), (2.1, -1.0, 2.5), (2.1, 1.0, 2.5), (1.55, 1.05, 2.1)], .07, "red", 6)
    for s in (-1, 1):
        sweep([(1.3, s * .8, 1.1), (1.2, s * .75, .4), (-1.1, s * .7, .4)], .07, "steel", 6)
        for x in (-1.1, 1.1):
            cyl((x, s * .72, .2), .2, .12, "rubber", (90, 0, 0), .03, 8)
    rbox((-.4, .1, 1.15), (.8, .6, .9), "orange", .05, .04, (0, 0, 20), 1, 1), cyl((.5, -.3, 1.5), .28, .7, "teal", b=.05, n=10)


if __name__ == "__main__":
    run({"LotLamp": lamp, "LotCarA": car("teal", False), "LotCarB": car("woodM", True), "LotTrolleys": trolleys, "LotMoon": moon, "RockA": rock(3, 1), "RockB": rock(11, 1.7), "RockC": rock(23, 1.2), "SpaceCart": cart})

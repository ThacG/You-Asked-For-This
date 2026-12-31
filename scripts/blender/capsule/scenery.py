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
    """A family car from about 1990, 15 studs long, driving towards -Y. With `box_back` it is an estate with luggage on the roof."""
    def build():
        roof = 6.9 if box_back else 4.0                                  # where the roof ends
        belly = [(-7.35, 1.25), (-7.5, 2.0), (-7.3, 2.9), (-3.5, 3.55), (5.4 if not box_back else 7.0, 3.75), (7.35, 3.5), (7.5, 2.2), (7.3, 1.25)]
        with at((-3.05, 0, 0), (90, 0, 90)):
            emit(plate_bm(belly, 6.1, .3, 2), paint)
        top = [(-3.4, 3.45), (-1.5, 5.75), (roof - .4, 5.85), (roof + (1.3 if not box_back else .35), 3.7)]
        with at((-2.72, 0, 0), (90, 0, 90)):                              # the cabin is a little narrower than the body
            emit(plate_bm(top, 5.44, .28, 2), paint)
        for s in (-1, 1):                                               # side windows between pillars, a line and door gaps, handles
            for y0, y1, lean0, lean1 in ((-2.75, .55, 1.28, 0), (.85, 3.5 if not box_back else 3.7, 0, .0 if box_back else .55)) + (((4.0, 6.35, 0, -.15),) if box_back else ()):
                with at((s * 2.74 - .05, 0, 0), (90, 0, 90)):
                    emit(plate_bm([(y0, 3.95), (y0 + lean0, 5.42), (y1 - lean1, 5.42), (y1, 3.95)], .1, .04, 1), "ink")
            for y in (-2.9, .7, 3.9):
                box((s * 3.06, y, 2.55), (.04, .07, 2.0), "ink", 0)
            for y in (.15, 3.3):
                box((s * 3.1, y, 3.15), (.12, .6, .16), "chrome", .04, seg=1)
            box((s * 3.08, 0, 2.2), (.12, 10.8, .26), "charcoal", .05, seg=1)
            box((s * 3.35, -2.35, 4.05), (.6, .3, .45), paint, .1, seg=2)
            for y in (-4.7, 4.6):                                        # wheel arch, tyre, rim with holes
                cyl((s * 2.72, y, 1.3), 1.46, .74, "ink", (0, 90, 0), .05, 18)
                cyl((s * 2.72, y, 1.15), 1.15, .86, "rubber", (0, 90, 0), .16, 20), cyl((s * 3.12, y, 1.15), .68, .16, "chrome", (0, 90, 0), .06, 14)
                for k in range(5):
                    cyl((s * 3.2, y + .4 * cos(k * 1.257), 1.15 + .4 * sin(k * 1.257)), .11, .06, "ink", (0, 90, 0), 0, 6)
            box((s * 2.2, -7.5, 2.45), (1.3, .16, .62), "ceramic", .06, seg=1), box((s * 2.95, -7.36, 2.45), (.3, .3, .5), "orange", .06, seg=1)
            box((s * 2.35, 7.45, 2.75), (1.15, .16, .8), "g_red", .04, seg=1), box((s * 1.6, 7.45, 2.75), (.32, .14, .7), "ceramic", .03, seg=1)
        with at((0, -2.47, 4.6), (50.4, 0, 0)):                            # windscreen with wipers, rear window
            box((0, .05, .02), (4.8, 2.3, .12), "ink", .04, seg=1)
            for x in (-1.2, .9):
                box((x, -.95, .12), (1.9, .07, .07), "charcoal", 0, (0, 0, 12))
        if box_back:
            box((0, 7.1, 4.8), (4.7, .12, 1.5), "ink", .04, (8, 0, 0), 1)
            for x in (-2.1, 2.1):
                box((x, 2.6, 6.05), (.14, 7.2, .14), "chrome", .04, seg=1)
            box((-.6, 1.6, 6.6), (2.6, 3.4, 1.0), "woodD", .16, seg=2), box((1.2, 4.0, 6.45), (1.6, 2.2, .8), "red", .16, seg=2), box((-.6, 1.6, 7.14), (2.7, .24, .1), "tan", 0), box((-.6, .5, 6.62), (2.7, .2, 1.08), "tan", .03, seg=1), box((-.6, 2.7, 6.62), (2.7, .2, 1.08), "tan", .03, seg=1)
        else:
            with at((0, 4.45, 4.78), (-51.7, 0, 0)):
                box((0, .05, .02), (4.6, 2.1, .12), "ink", .04, seg=1)
        for y, w in ((-7.6, 6.3), (7.6, 6.3)):                             # bumpers, plates, a grille and an exhaust
            box((0, y, 1.55), (w, .5, .7), "charcoal", .16, seg=2)
        box((0, -7.5, 2.45), (2.7, .14, .5), "ink", .04, seg=1), box((0, 7.9, 1.6), (1.7, .06, .42), "cream", 0), box((0, -7.9, 1.6), (1.7, .06, .42), "cream", 0)
        for z in (2.3, 2.45, 2.6):
            box((0, -7.6, z), (2.6, .06, .05), "chrome", 0)
        cyl((-1.9, 7.6, 1.1), .16, .7, "steel", (90, 0, 0), .02, 8)
        sweep([(2.1, -2.7, 3.6), (2.3, -2.3, 6.6)], .04, "steel", 5)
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

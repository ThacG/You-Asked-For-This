"""Warning lamp, cooling barrel, sensor mast, supply crate, ore cart, rails, ladder and heat shield."""
from lavakit import *  # noqa: F403

S = (-1, 1)


def warninglamp():
    box((0, 0, .6), (2.6, 2.6, 1.2), BLOCK, .3, seg=1)
    for sx in S:
        for sy in S:
            cyl((sx * .85, sy * .85, 1.35), .26, .4, COPPER, b=.08, n=6)
    lathe([(1.0, 1.2), (.9, 1.7), (.95, 5.4), (1.1, 5.6)], WOOD, n=10, angle=40)
    lathe([(1.1, 5.4), (1.3, 5.8), (1.5, 6.2), (1.5, 6.65), (1.2, 6.8)], "vcopper:coat", n=12, angle=30)
    lathe([(1.18, 6.75), (1.25, 9.05)], WARM, n=12, angle=40)
    for i in range(8):
        a = i * pi / 4 + .39
        beam((cos(a) * 1.27, sin(a) * 1.27, 6.7), (cos(a) * 1.33, sin(a) * 1.33, 9.1), .2, "vrust:coat")
    torus((0, 0, 7.95), 1.3, .1, "vrust:coat", n=12, k=4)
    lathe([(1.22, 9.0), (1.55, 9.15), (1.55, 9.55), (1.22, 9.75), (1.14, 10.2), (.7, 10.65), (.25, 10.75), (.28, 11.05), (0, 11.15)],
          ["vcopper:coat", "vcopper:coat", "vcopper:coat", "vrustD:coat", "vrustD:coat", "vrustD:coat", BRASS, BRASS], n=12, angle=35)


def coolingbarrel():
    lathe([(0, 0), (2.15, 0), (2.38, .22), (2.22, .5), (2.22, 1.75), (2.4, 1.95), (2.22, 2.15), (2.24, 3.7), (2.42, 3.9), (2.24, 4.1), (2.24, 5.45), (2.4, 5.7), (2.28, 5.95), (2.0, 5.82), (0, 5.82)],
          ["vblueD:rustpaint"] * 3 + ["vblue:rustpaint", "vsteel:coat", "vsteel:coat", "vblue:rustpaint", "vsteel:coat", "vsteel:coat", "vblue:rustpaint", "vblueD:rustpaint", "vblueD:rustpaint", "vblueD:rustpaint", "vblue:rustpaint"], n=14, angle=35)
    ice = "vice:coat"
    lathe([(2.22, 5.55), (2.52, 5.8), (2.34, 6.08), (1.9, 6.05), (1.75, 5.86)], ice, n=14, angle=60)
    for k, (a, z, l) in enumerate(((200, 5.7, 1.4), (222, 5.7, .8), (246, 5.7, 1.9), (268, 5.7, 1.0), (292, 5.7, 1.5), (316, 5.7, .7), (340, 5.7, 1.1), (232, 3.85, .8), (250, 3.85, 1.3), (268, 1.9, .9))):
        x, y = cos(rad(a)) * 2.4, sin(rad(a)) * 2.4
        lathe([(0, z - l), (.2, z - l * .45), (.27, z + .1)], ice, (x, y, 0), n=5, angle=60)
    for a, z in ((250, 3.95), (232, 2.0), (280, .3), (60, .3), (170, .3)):
        ico((cos(rad(a)) * 2.25, sin(rad(a)) * 2.25, z), (.7, .7, .28), ice, 1)
    cyl((.9, -.5, 5.95), .4, .3, "vsteel:coat", b=.08, n=8)


def sensormast():
    box((0, 0, .65), (4.6, 4.6, 1.3), BLOCK, .35, seg=1)
    box((0, 0, 1.7), (3.2, 3.2, .9), BLOCKD, .2, seg=1)
    for sx in S:
        for sy in S:
            cyl((sx * 1.6, sy * 1.6, 1.5), .35, .5, BRASS, b=.1, n=6)
    lathe([(1.6, 2.1), (1.6, 2.7), (1.1, 3.0), (1.05, 8.4), (1.45, 8.7), (1.45, 9.3)], ["vrust:coat", "vrust:coat", BRASS, BRASS, BRASS], n=8, angle=30)
    lathe([(1.25, 9.3), (1.3, 12.3)], WARM, n=8, angle=40)
    for i in range(4):
        a = i * pi / 2 + .78
        beam((cos(a) * 1.4, sin(a) * 1.4, 9.2), (cos(a) * 1.4, sin(a) * 1.4, 12.4), .28, BRASS)
    lathe([(1.4, 12.3), (1.6, 12.5), (1.6, 13.0), (.95, 13.4), (.85, 17.6), (1.15, 17.9), (1.15, 18.5), (0, 18.8)], [BRASS, BRASS, BRASS, "vrust:coat", BRASS, BRASS, BRASS], n=8, angle=30)
    for z in (5.0, 15.4):
        torus((0, 0, z), 1.1, .2, "vrust:coat", n=7, k=3)
    sweep(curve([(.9, -.3, 3.6), (1.9, -.4, 4.8), (1.9, -.4, 7.6), (1.0, -.3, 8.8)], 2), .22, IRON, 4)
    # the louvred box on its arm
    beam((0, 0, 13.9), (-2.1, 0, 13.9), .75, "vyelD:coat")
    box((-1.1, 0, 13.9), (1.0, 1.3, 1.2), YEL, .25, seg=1)
    cyl((-2.1, 0, 14.5), .55, 1.0, BRASS, b=.08, n=8)
    for i in range(5):
        cyl((-2.1, 0, 15.3 + i * .74), 1.55, .4, "vblock:coat", b=.1, n=8)
    cyl((-2.1, 0, 16.7), .95, 3.4, IRON, b=0, n=8)
    cyl((-2.1, 0, 18.95), 1.2, .6, BRASS, b=.25, n=8)
    # aerial and dish
    cyl((-.45, 0, 20.9), .2, 4.4, IRON, b=0, n=6)
    ico((-.45, 0, 23.3), .42, BRASS, 1)
    beam((0, 0, 18.4), (1.0, 0, 20.2), .55, "vrust:coat")
    with at((1.15, -.2, 20.4), (56, 0, 30), 1.2):
        lathe([(0, -.25), (1.3, 0), (2.25, .6), (2.4, .85)], "vblock:coat", n=10, angle=40)
        lathe([(0, -.05), (1.3, .22), (2.2, .78), (2.4, .85)], "vblockD:coat", n=10, inside=True, angle=40)
        torus((0, 0, .85), 2.37, .2, BRASS, n=10, k=4)
        for i in range(3):
            a = i * 2.094 + .5
            beam((cos(a) * 2.25, sin(a) * 2.25, .85), (0, 0, 2.0), .16, IRON)
        ico((0, 0, 2.05), .38, BRASS, 1)


def supplycrate():
    box((0, 0, 2.45), (4.3, 4.3, 4.5), "vwoodL:planks", 0)
    for sx in S:
        for sy in S:
            box((sx * 2.1, sy * 2.1, 2.5), (.75, .75, 4.9), WOOD, .14, seg=1)
            for z in (.55, 4.5):
                box((sx * 2.13, sy * 2.13, z), (.95, .95, 1.05), "vblockD:ironwork", .18, seg=1)
                if z > 2:
                    bulb((sx * 2.13, sy * 2.63, z), .2, BRASS)
    for side in range(4):
        with at((0, 0, 0), (0, 0, 90 * side)):
            for z in (.45, 4.55):
                box((0, -2.2, z), (3.6, .45, .75), WOOD, 0)
            beam((-1.7, -2.22, .9), (1.7, -2.22, 4.1), .7, WOOD, .3)
            for x in (-.75, .75):
                if x < 0 or side % 2:
                    box((x, -2.16, 2.5), (.08, .04, 3.4), WOODD, 0)


def orecart():
    for y in (-3.0, 3.0):
        cylb((-3.0, y, 1.5), (3.0, y, 1.5), .3, IRON, 8, 0)
        for s in S:
            x = s * 2.45
            cylb((x - s * .35, y, 1.5), (x + s * .4, y, 1.5), 1.5, "vrustD:rustpaint", 14, .22)
            torus((x + s * .42, y, 1.5), 1.02, .15, COPPER, (0, 90, 0), n=14, k=4)
            cylb((x + s * .2, y, 1.5), (x + s * .85, y, 1.5), .48, BRASS, 8, .14)
    box((0, 0, 2.35), (4.2, 8.6, .8), IRON, .2, seg=1)
    # the tub: narrower below
    lo, hi = [(-2.4, -4.0, 2.7), (2.4, -4.0, 2.7), (2.4, 4.0, 2.7), (-2.4, 4.0, 2.7)], [(-3.15, -4.7, 5.6), (3.15, -4.7, 5.6), (3.15, 4.7, 5.6), (-3.15, 4.7, 5.6)]
    for i in range(4):
        j = (i + 1) % 4
        face([lo[i], lo[j], hi[j], hi[i]], "vwood:planks")
        chunk(lo[i], hi[i], .55, "vrust:coat", .12)
        chunk(hi[i], hi[j], .75, "vrust:coat", .16)
        chunk(lo[i], lo[j], .6, "vrustD:coat", .12)
        mid = (Vector(lo[i]) + Vector(lo[j]) + Vector(hi[i]) + Vector(hi[j])) / 4
        out = Vector((mid.x, mid.y, 0)).normalized()
        a, b = Vector(lo[i]).lerp(Vector(hi[i]), .5), Vector(lo[j]).lerp(Vector(hi[j]), .5)
        beam(a + out * .03, b + out * .03, .16, WOODD)
        for k in range(4):
            p = Vector(hi[i]).lerp(Vector(hi[j]), k / 3)
            bulb(p + out * .42, .2, BRASS)
    face([(-3.0, -4.5, 5.1), (3.0, -4.5, 5.1), (3.0, 4.5, 5.1), (-3.0, 4.5, 5.1)], "vblack:coat")
    r = kit.random.Random(12)
    for i, (x, y, z) in enumerate(((-1.7, -3.0, 5.6), (1.4, -3.2, 5.55), (-.1, -1.7, 6.0), (-1.9, -.2, 5.6), (1.8, -.4, 5.7), (0, .9, 6.2), (-1.3, 2.2, 5.8), (1.5, 2.0, 5.7), (0, 3.4, 5.55))):
        s = r.uniform(1.9, 2.5)
        crag((x, y, z), (s, s, s * .8), ROCKD if i % 2 else ROCK, 9, 130 + i, .12, .14 if i % 3 == 0 else 0, "g_fire")
    for x, y, z in ((-.9, -2.6, 6.2), (1.0, -1.0, 6.4), (-.8, .9, 6.55), (.9, 2.6, 6.15), (-1.9, 1.9, 6.0), (2.0, -2.2, 5.9)):
        ico((x, y, z), (.5, .55, .34), "g_fire", 1)
    for y in S:
        box((0, y * 4.75, 3.0), (1.2, .7, .5), IRON, .14, seg=1)


def railpiece():
    for i in range(5):
        box((0, -4.1 + i * 2.05, .2), (6.0 - .2 * (i % 2), 1.05, .4), "vwood:planks" if i % 2 else "vwoodL:planks", .09, (0, 0, (i % 3 - 1) * 1.3), seg=1)
    for s in S:
        x = s * 2.2
        box((x, 0, .48), (.75, 10, .18), "vrustD:coat", 0)
        box((x, 0, .66), (.24, 10, .3), "vrustD:coat", 0)
        box((x, 0, .87), (.52, 10, .24), "vrust:shiny", .08, seg=1)
        for i in range(5):
            bulb((x + s * .55, -4.1 + i * 2.05, .48), .17, STEELD)


def rockladder():
    for s in S:
        chunk((s * 1.55, .15, .2), (s * 1.45, .15, 13.6), .75, YEL, .16)
        box((s * 1.6, .05, .5), (1.15, 1.5, 1.0), "vrust:coat", .18, seg=1)
        cylb((s * 1.15, .15, 13.55), (s * 1.95, .15, 13.55), .52, "vrust:coat", 8, .1)
    for i in range(8):
        cylb((-1.55, .1, 1.5 + i * 1.66), (1.55, .1, 1.5 + i * 1.66), .24, "vwood:beam", 6, 0)


def rivet(x, y, z, r=.27, m="vbrass:shiny"):
    """A domed head that looks to the front: five triangles."""
    bm = bmesh.new()
    ring = [bm.verts.new((x + cos(i * 2 * pi / 5 + 1.57) * r, y, z + sin(i * 2 * pi / 5 + 1.57) * r)) for i in range(5)]
    tip = bm.verts.new((x, y - r * .75, z))
    for i in range(5):
        bm.faces.new((ring[i], ring[(i + 1) % 5], tip))
    emit(bm, m, 80)


def heatshield():
    # a bent wall of dented plates that looks forward, hollow side to the front
    n, rows = 10, 8
    y = lambda x: .75 - 1.2 * (x / 4.1) ** 2
    r = kit.random.Random(7)
    bm = bmesh.new()
    grid = []
    for k in range(rows + 1):
        z = 1.2 + 6.9 * k / rows
        row = []
        for i in range(n + 1):
            x = -4.1 + 8.2 * i / n
            dent = r.uniform(-.13, .13) if 0 < i < n and 0 < k < rows else 0
            row.append(bm.verts.new((x, y(x) - .22 + dent, z)))
        grid.append(row)
    for k in range(rows):
        for i in range(n):
            bm.faces.new((grid[k][i], grid[k][i + 1], grid[k + 1][i + 1], grid[k + 1][i]))
    emit(bm, "vfoil:vplate", 32)
    cols = [-4.1 + 8.2 * i / 6 for i in range(7)]
    for a, b in zip(cols, cols[1:]):
        face([(a, y(a) + .22, 1.2), (a, y(a) + .22, 8.1), (b, y(b) + .22, 8.1), (b, y(b) + .22, 1.2)], "vfoil:vplate")
    for z in (1.2, 8.35):
        sweep([(x, y(x), z) for x in cols], .46, "vrustD:coat", section=SQ, angle=30)
        for i in range(7 if z > 4 else 5):
            x = -3.3 + 6.6 * i / (6 if z > 4 else 4)
            rivet(x, y(x) - .47, z)
    for s in S:
        x = s * 4.45
        box((x, -.5, 4.5), (1.1, 1.2, 9.0), "vrustD:rustpaint", .2, seg=1)
        box((x, -.45, .45), (1.4, 2.6, .9), "vrustD:coat", .2, seg=1)
        chunk((x, -1.45, .7), (x, -.8, 4.2), .6, "vrustD:coat", .12)
        chunk((x, 1.0, .7), (x, -.1, 4.2), .6, "vrustD:coat", .12)
        box((x, -.5, 9.05), (1.3, 1.4, .3), "vrustD:coat", .1, seg=1)
        for z in (2.2, 7.8):
            rivet(x, -1.12, z, .34)


THINGS = {"WarningLamp": warninglamp, "CoolingBarrel": coolingbarrel, "SensorMast": sensormast, "SupplyCrate": supplycrate, "OreCart": orecart,
          "RailPiece": railpiece, "RockLadder": rockladder, "HeatShield": heatshield}

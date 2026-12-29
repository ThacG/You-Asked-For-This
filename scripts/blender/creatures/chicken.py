"""The runaway chicken, employee of the month: a proud rooster with a medal, after concept picture C.

Eight pieces in one shared space (feet on z 0, front towards -Y), so the game can turn each piece around its joint. The lids turn too.
Joints are in src/run/shared/CreatureArt.luau. Usage: ../boss_desk/make.sh build ../creatures/chicken.py, with BOSSDESK set to the output folder.
"""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "boss_desk"))
from kit import *  # noqa: F403

SCALE = .76
LIFT = .4                    # everything above the legs
WHITE, PLUME = "ceramic", "leather"
EYE = (-.5, 4.5)             # y and z of the line both eyes sit on


def piece(build, lift=LIFT):
    def run_():
        with at((0, 0, lift * SCALE), scale=SCALE):
            build()
        return dict(ground=None, reach=1.1, grad=.1)
    return run_


def blade(points, widths, thick, m, k=6):
    """A flat plume along a path, with a sharp end."""
    sweep(points, widths, m, section=[(cos(2 * pi * i / k), sin(2 * pi * i / k) * thick) for i in range(k)], angle=30)


def body():
    lathe([(0, -1.25), (.8, -1.15), (1.34, -.72), (1.58, -.1), (1.5, .45), (1.16, 1.05), (.86, 1.5), (.74, 1.95), (0, 2.1)], WHITE, (0, .15, 2.35), (9, 0, 0), 14, angle=28, scale=(1, 1.06, 1))
    # the pride of the poultry department
    for x, turn, long, z in ((0, 0, 1.2, 2.95), (.3, -16, 1.06, 2.75), (-.3, 16, 1.06, 2.75), (.5, -30, .86, 2.35), (-.5, 30, .86, 2.35)):
        with at((x, 1.05, z), (0, 0, turn), long):
            blade([(0, 0, -.1), (0, .75, .85), (0, 1.55, 1.15), (0, 2.2, .75), (0, 2.5, .05)], [.24, .42, .52, .4, .03], .5, PLUME, 8)
            blade([(0, .6, .86), (0, 1.5, 1.3), (0, 2.16, .98)], [.08, .2, .07], .5, "leatherL", 4)
    # the ribbon and the medal
    for s in (-1, 1):
        sweep([(s * .86, .1, 3.72), (s * .98, -.62, 3.3), (s * .58, -1.34, 2.82), (0, -1.68, 2.32)], .2, "blue", section=[(-1, -.22), (1, -.22), (1, .22), (-1, .22)], angle=30)
    sweep([(-.86, .1, 3.72), (-.5, .72, 3.78), (.5, .72, 3.78), (.86, .1, 3.72)], .2, "blue", section=[(-1, -.22), (1, -.22), (1, .22), (-1, .22)], angle=30)
    with at((0, -1.8, 2.06), (82, 0, 0)):
        cyl((0, 0, 0), .5, .16, "gold", b=.04, n=14), cyl((0, 0, .08), .4, .06, "noteY", b=0, n=14)
        plate([(.31 * sin(rad(36 * i)) * (1 if i % 2 == 0 else .46), .31 * cos(rad(36 * i)) * (1 if i % 2 == 0 else .46)) for i in range(10)], .09, "yellow", (0, 0, .09), b=0)


def head():
    y = -.3
    lathe([(.86, -.75), (.84, 0), (.76, .5), (.5, .86), (0, .98)], WHITE, (0, y, 4.2), (4, 0, 0), 12, angle=30)
    # comb: three heavy lobes that fall backwards
    for dy, z, rx, sy, sz in ((-.28, 5.42, -34, .44, .62), (.42, 5.5, -58, .46, .78), (.86, 4.9, -88, .4, .74)):
        with at((0, y + dy, z), (rx, 0, 0)):
            ico((0, 0, 0), (.3, sy, sz), "red", 1, flat=True)
    ico((0, y + .3, 5.02), (.26, .72, .4), "red", 1, flat=True)
    for s in (-1, 1):
        ball((s * .42, EYE[0] - .32, EYE[1]), (.36, .32, .38), "snow", (0, 0, s * 20), 10)
        ball((s * .4, EYE[0] - .62, EYE[1] - .1), (.14, .07, .15), "ink", (0, 0, s * 14), 7)
        with at((s * .45, EYE[0] - .5, EYE[1] + .5), (10, s * 16, s * 14)):                 # brows
            box((0, 0, 0), (.68, .2, .17), "ink", .03, seg=1)
    # upper beak
    beak((0, y - .62, 4.14), .52, 1.15, .42, -8)


def beak(c, w, long, high, tilt, thick=0):
    """Half a cone with flat sides and a small hook. A negative height makes the lower half."""
    rings = []
    for f, k, drop in ((0, 1, 0), (.5, .8, 0), (.85, .42, .03), (1, .06, .1)):
        rings.append([(-w * k, -long * f, -drop), (-w * .62 * k, -long * f, high * .62 * k - drop), (0, -long * f, high * k - drop), (w * .62 * k, -long * f, high * .62 * k - drop), (w * k, -long * f, -drop)])
    with at(c, (tilt, 0, 0)):
        loft(rings, "yellow", 24)


def lids():
    """Upper eyelids, half closed. The game rolls them back when it gets a fright."""
    for s in (-1, 1):
        with at((s * .42, EYE[0] - .32, EYE[1]), (0, 0, s * 20)):
            bm = bmesh.new()
            bmesh.ops.create_uvsphere(bm, u_segments=10, v_segments=8, radius=1)
            bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.co.z < -.02], context="VERTS")
            with at((0, 0, 0), (12, 0, 0), (.4, .37, .42)):
                emit(bm, "cream", 40)
            box((0, -.35, -.06), (.62, .08, .07), "ink", 0, (12, 0, 0))


def jaw():
    y = -.3
    with at((0, y - .64, 4.06), (14, 0, 0)):
        beak((0, 0, .02), .46, .92, -.26, 0)
        ball((0, -.36, .03), (.26, .42, .07), "red", n=7)
    for s in (-1, 1):
        ico((s * .22, y - .82, 3.56), (.23, .22, .42), "red", 1, flat=True, rot=(0, s * 8, 0))


def wing(s):
    def build():
        ico((s * 1.5, .0, 3.02), (.34, .82, .72), WHITE, 2, flat=True, rot=(0, s * -12, 0))
        for k, (y1, z1, w) in enumerate(((1.75, 2.72, .36), (1.72, 2.2, .38), (1.36, 1.74, .38), (.8, 1.56, .34))):
            blade([(s * 1.52, .1, 3.0 - k * .1), (s * (1.68 - k * .02), .1 + (y1 - .1) * .55, 2.8 - k * .24), (s * (1.66 - k * .05), .1 + (y1 - .1) * .88, z1 + .1), (s * (1.62 - k * .05), y1, z1)], [w * .9, w * 1.1, w * .8, w * .3], .5, WHITE, 8)
    return build


def leg(s):
    def build():
        x = s * .72
        sweep([(x, .15, 2.1), (x, .1, 1.2), (x, .12, .4)], [.5, .38, .36], "orange", 7, angle=24)
        for k in (-1, 0, 1):
            with at((x + k * .27, -.12, 0), (0, 0, k * 11)):
                rbox((0, -.42, 0), (.38, 1.1, .46), "orange", .17, .12, seg=2, bseg=1)
        rbox((x, .42, 0), (.5, .62, .42), "orange", .18, .1, seg=2, bseg=1)
    return build


if __name__ == "__main__":
    run({"ChickenBody": piece(body), "ChickenHead": piece(head), "ChickenLids": piece(lids), "ChickenJaw": piece(jaw), "ChickenWingL": piece(wing(1)), "ChickenWingR": piece(wing(-1)),
         "ChickenLegL": piece(leg(1), 0), "ChickenLegR": piece(leg(-1), 0)})

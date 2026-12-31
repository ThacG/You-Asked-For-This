"""The cell: its front with the door (a model of its own named Door), the room behind it, the gallery rail and the stair."""
from prisonkit import *  # noqa: F403


def tbox(c, size, m, b=.15, rot=(0, 0, 0), seg=1):
    box(c, size, m, b, rot, 1)


def cellfront():
    """13 x 2 x 12. The front wall face is at y -0.6, the lintel reaches -1."""
    for s in (-1, 1):
        x = s * 4.95
        for z0, z1, m in ((.0, .7, STONED), (.7, 3.5, STONE), (3.5, 5.0, ORANGE), (5.0, 7.7, STONE), (7.7, 10.45, STONE)):
            tbox((x, 0 if m != STONED else -.15, (z0 + z1) / 2), (3.1, 2.0 if m != STONED else 2.3, z1 - z0 - .04), m, .14)
        lantern((x - s * .35, -1.0, 7.4), (0, -1), 1.5, 1)
    tbox((0, -.2, 11.2), (13, 2.4, 1.55), STONE, .3)
    tbox((0, -.25, 11.86), (13, 2.5, .28), STONED, .1)
    # lining of the opening
    for s in (-1, 1):
        tbox((s * 3.33, .1, 5.2), (.22, 1.5, 10.4), DARK, .07)
    tbox((0, .1, 10.33), (6.9, 1.5, .22), DARK, .07)
    tbox((0, -.3, .06), (6.6, 1.3, .12), DARKD, .04, seg=1)
    tbox((0, -1.5, 10.85), (3.3, .4, .7), DARKD, .1)
    tbox((0, -1.7, 10.8), (2.8, .14, .42), LAMP, .05)


def door():
    """In the pivot of CellFront: a barred orange door that stands closed in its opening."""
    y, t = .1, .55
    for s in (-1, 1):
        tbox((s * 2.82, y, 5.05), (.68, t, 9.95), ORANGE, .12)
    for z, h in ((.45, .75), (3.35, .45), (5.25, .4), (9.65, .75)):
        tbox((0, y, z), (5.0, t, h), ORANGE, .1, seg=1)
    tbox((0, y + .02, 4.3), (5.0, t * .7, 1.6), ORANGE, .08, seg=1)
    tbox((0, y - .22, 4.3), (3.9, .14, 1.0), ORANGED, .06, seg=1)
    for z0, z1 in ((.8, 3.15), (5.4, 9.3)):
        for i in range(4):
            x = -1.5 + i
            pill((x, y, z0), (x, y, z1), .2, ORANGE, 6)
    tbox((-2.55, y - .36, 5.0), (.75, .22, 1.7), DARK, .1)
    sweep([(-2.55, y - .42, 5.55), (-2.55, y - .72, 5.45), (-2.55, y - .72, 4.55), (-2.55, y - .42, 4.45)], .14, DARKD, k=6)
    for z in (1.6, 8.4):
        cyl((3.0, y - .28, z), .2, 1.0, DARK, b=.05, n=6)


def cellinside():
    """13 x 9 x 12. Open towards the front (-y). The CellFront covers y below -3.1, so what matters stands behind that."""
    tbox((0, 0, .1), (13, 9, .2), STONED, .04, seg=1)
    tbox((0, .0, 11.55), (13, 9, .9), STONE, .16)
    # back wall of tiles
    tbox((0, 4.2, 5.65), (13, .6, 10.9), STONED, .05, seg=1)
    tbox((0, 3.87, 5.65), (11.8, .1, 10.8), "ptile:ceramic", 0)
    for ix in range(1, 8):
        tbox((-6 + ix * 1.5, 3.8, 5.65), (.07, .05, 10.8), STONED, 0)
    for iz in range(1, 7):
        tbox((0, 3.8, .2 + iz * 1.36), (11.8, .05, .07), STONED, 0)
    for s in (-1, 1):
        tbox((s * 6.2, -.25, 5.65), (.6, 8.5, 10.9), STONE, .12)
        tbox((s * 6.2, -.25, 3.9), (.64, 8.54, 1.4), ORANGE, .05, seg=1)
        tbox((s * 5.6, -4.05, 5.6), (.9, .8, 10.9), STONE, .2)
        tbox((s * 5.6, -4.07, 3.9), (.94, .84, 1.4), ORANGE, .05, seg=1)
        plate([(0, 0), (s * -1.5, 0), (0, -1.5)][::s], .8, STONE, (s * 5.2, -3.65, 11.15), UPRIGHT, .1, 1)
    # bunk bed
    for x in (-5.45, -.15):
        for y in (.55, 3.55):
            tbox((x, y, 3.85), (.38, .38, 7.7), DARK, .1)
    for z in (1.55, 5.75):
        tbox((-2.8, 2.05, z), (5.6, 3.35, .4), DARK, .1)
        tbox((-2.8, 2.05, z + .55), (5.15, 3.0, .75), OCLOTH, .28)
        for x in (-1.15, -.6):
            tbox((x, 2.05, z + .56), (.3, 3.04, .79), CREAM, .1, seg=1)
        tbox((-4.45, 2.05, z + 1.12), (1.35, 2.3, .5), CREAM, .22)
    for x in (-5.45, -.15):
        tbox((x, 2.05, 7.3), (.26, 3.0, .26), DARK, .06, seg=1)
    pill((-2.8, .45, 6.85), (-.2, .45, 6.85), .13, DARK)
    # teddy on the lower bed
    fur, pale = "pbear:fur", "pbearL:fur"
    with at((-2.3, 1.0, 2.45), scale=1.15):
        ico((0, 0, .65), (.62, .5, .7), fur, 2)
        ico((0, -.05, 1.75), .6, fur, 2)
        ico((0, -.55, 1.62), (.3, .24, .23), pale, 1)
        ball_((0, -.79, 1.68), .08, BLACK)
        for s in (-1, 1):
            ball_((s * .45, 0, 2.25), .24, fur)
            ball_((s * .22, -.56, 1.92), .07, BLACK)
            ico((s * .6, -.25, .8), (.22, .24, .42), fur, 1, rot=(0, s * -30, 0))
            ico((s * .42, -.6, .2), (.28, .5, .25), fur, 1)
            ball_((s * .42, -1.05, .22), .16, pale)
    # towel shelf
    tbox((3.3, 3.35, 7.9), (3.6, 1.2, .22), DARK, .07)
    for x in (1.8, 4.8):
        plate([(0, 0), (-1.0, 0), (0, -.9)], .2, DARK, (x, 3.85, 7.8), (90, 0, 90), 0)
    for i in range(3):
        tbox((3.3, 3.3, 8.22 + i * .42), (2.3, 1.05, .4), "pwhite:cloth", .17)
    # washbasin with tap and soap
    tbox((2.7, 3.2, 2.0), (1.0, 1.0, 3.6), STONE, .2)
    tbox((2.7, 2.9, 4.1), (2.5, 1.8, .8), "pwhite:ceramic", .28)
    tbox((2.7, 2.75, 4.51), (1.7, 1.05, .08), STONED, .03, seg=1)
    sweep([(2.7, 3.7, 4.5), (2.7, 3.7, 5.25), (2.7, 3.4, 5.45), (2.7, 2.95, 5.2)], .14, DARK, k=5)
    cyl((3.6, 3.35, 4.95), .25, .8, ORANGE, b=.1, n=10)
    cyl((3.6, 3.35, 5.5), .1, .3, DARKD, b=.02, n=6)
    # toilet and paper
    lathe([(0, 0), (.62, 0), (.5, .7), (.55, 1.2), (.95, 1.75), (1.0, 2.0), (.72, 2.05), (.55, 1.7), (0, 1.6)], WHITE, (4.6, 1.3, .2), n=12, scale=(1, 1.15, 1))
    torus((4.6, 1.3, 2.3), .82, .17, WHITE, n=12, k=4)
    tbox((4.6, 2.75, 2.9), (1.8, .9, 1.7), WHITE, .28)
    tbox((4.6, 2.75, 3.85), (1.95, 1.0, .25), WHITE, .1)
    cyl((1.15, 3.45, 3.5), .46, .65, WHITE, (0, 90, 0), .1, 14)
    pill((.75, 3.45, 3.5), (1.55, 3.45, 3.5), .09, DARK)
    # rug, drain, ceiling lamp
    tbox((-1.6, -1.4, .26), (5.0, 2.6, .14), OCLOTH, .05, seg=1)
    for i in range(3):
        tbox((-3.0 + i * 1.4, -1.4, .34), (.5, 2.2, .06), CREAM, 0)
    tbox((3.4, -1.6, .23), (1.5, 1.2, .08), DARKD, .03, seg=1)
    tbox((.4, 2.9, 10.3), (3.4, 1.0, .5), DARK, .1)
    tbox((.4, 2.34, 10.3), (2.9, .14, .34), LAMP, .04, seg=1)


def catwalkrail():
    """10 x 1 x 4, at most 500 triangles. Tiles in the game, stretched up to 1.3 along x."""
    for x in (-2.5, 2.5):
        box((x, 0, .35), (4.96, 1.0, .7), STONE, .14, seg=1)
    for x in (-3.6, 0, 3.6):
        box((x, 0, -.28), (.75, .8, .6), STONED, 0)
    for x in (-4.7, 0, 4.7):
        box((x, 0, 2.15), (.46, .46, 2.9), DARK, .09, seg=1)
        ico((x, 0, 3.65), .34, YELLOW, 1)
    for x in (-2.35, 2.35):
        box((x, 0, 2.15), (.26, .26, 2.9), DARK, .05, seg=1)
    pill((-4.9, 0, 3.62), (4.9, 0, 3.62), .25, YELLOW, 6)
    pill((-4.8, 0, 2.2), (4.8, 0, 2.2), .15, DARK, 4)


def yardstair():
    """9 x 22 x 12: twelve steps up towards the back, their tops where the game's solids are."""
    run = 22 / 12
    y_of = lambda i: 11 - (i - 1) * run     # back edge of step i, i = 1 the highest
    for i in range(1, 13):
        top = 13 - i
        y = y_of(i) - run / 2
        box((0, y, top - .16), (7.9, run + .06, .32), STONE, .09, seg=1)
        box((0, y - run / 2 + .2, top - .14), (7.95, .34, .3), STONEL, .07, seg=1)
    prof = [(11, 0), (-11, 0)]
    for i in range(12, 0, -1):
        top = 13 - i - .3
        prof += [(y_of(i) - run, top), (y_of(i), top)]
    with at((-3.9, 0, 0), (90, 0, 90)):
        emit(plate_bm(prof, 7.8, 0), STONED, flat=True)
    # closed side stringers with a sunk panel, and the post at the back
    for s in (-1, 1):
        side = [(11, 0), (-11, 0), (-11, 1.15), (-9.2, 1.3), (9.2, 12), (11, 12)]
        with at((s * 4.2 - .3, 0, 0), (90, 0, 90)):
            emit(plate_bm(side, .6, .1, 1), STONE)
        panel = [(8.6, 1.1), (-6.4, 1.1), (8.6, 9.9)]
        with at((s * 4.49 - .06, 0, 0), (90, 0, 90)):
            emit(plate_bm(panel, .12, 0), STONED, flat=True)
        pill((s * 4.2, -9.2, 1.25), (s * 4.2, 9.2, 11.95), .3, DARK, 6)
        box((s * 4.15, 10.4, 6), (.7, 1.2, 12), DARK, .16)
        box((s * 4.15, 10.4, .35), (.72, 1.3, .7), DARKD, .14, seg=1)
        # handrail
        a, b = (s * 4.2, -10.4, 4.6), (s * 4.2, 9.4, 15.1)
        pill(a, b, .36, YELLOW, 8)
        pill(b, (s * 4.2, 10.7, 15.1), .3, YELLOW, 8)
        for t in (0, .34, .67, 1):
            y = a[1] + (b[1] - a[1]) * t
            foot = 1.2 + (y + 9.2) / 18.4 * 10.7 if t > 0 else 0
            z = a[2] + (b[2] - a[2]) * t
            pill((s * 4.2, y, max(foot, 0)), (s * 4.2, y, z), .24, DARK, 8)
        box((s * 4.1, -10.4, 1.9), (.9, 1.05, 3.8), STONE, .18, seg=1)
        box((s * 4.1, -10.4, .35), (1.0, 1.2, .7), STONED, .16, seg=1)
        box((s * 4.1, -10.4, 4.75), (.82, .82, .95), LAMP, .18)
        for z in (4.25, 5.3):
            box((s * 4.15, -10.4, z), (1.02, 1.02, .26), YELLOW, .07, seg=1)
        box((s * 4.2, 10.7, 13.5), (.45, .45, 3.0), DARK, .09, seg=1)


CELLS = {"CellFront": cellfront, "Door": door, "CellInside": cellinside, "CatwalkRail": catwalkrail, "YardStair": yardstair}

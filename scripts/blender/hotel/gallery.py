"""The two pieces that repeat round the hall: the gallery rail upstairs and the pilaster against the wall. Studs, Z up, front -Y."""
from hotelkit import *  # noqa: F403

STONE, STONED = "hmarble:marble", "hsand:carved"


def gallery_rail():
    """13 long, with its post at the left end only, so that pieces join in a row."""
    span(-5.6, 6.5, -.55, .55, 0, .42, STONED, .06)
    span(-5.6, 6.5, -.45, .45, .42, .62, STONE, .04)
    for i in range(12):
        x = -5.6 + 12.1 * (i + .5) / 12
        lathe([(.3, .62), (.3, .78), (.16, .94), (.36, 1.5), (.13, 2.4), (.27, 2.66), (.27, 2.86)], STONE, (x, 0, 0), n=7, angle=45)
    span(-5.6, 6.5, -.42, .42, 2.86, 3.06, STONE, .04)
    span(-5.6, 6.5, -.58, .58, 3.06, 3.48, WAL, .14)
    for y in (-.6, .6):
        B((.45, y, 3.14), (12.1, .05, .08), BRASS, 0)
    # the post
    span(-6.5, -5.55, -.6, .6, 0, .55, STONED, .07)
    span(-6.42, -5.63, -.5, .5, .55, 3.0, STONE, .06)
    B((-6.025, -.52, 1.78), (.42, .05, 1.7), "htealD:enamel", 0)
    B((-6.025, .52, 1.78), (.42, .05, 1.7), "htealD:enamel", 0)
    span(-6.5, -5.55, -.6, .6, 3.0, 3.3, STONED, .08)
    ball_((-6.025, 0, 3.45), .17, BRASSL)


def hall_column():
    """A pilaster with a flat back at +Y."""
    # marble plinth
    span(-1.5, 1.5, -1.0, 1.0, 0, .7, MARBD, .1)
    span(-1.3, 1.3, -.8, 1.0, .7, 2.4, STONE, .08)
    frame(0, 1.55, 1.9, 1.3, -.8, STONED, .14, .08)
    span(-1.45, 1.45, -.95, 1.0, 2.4, 2.75, STONED, .1)
    span(-1.25, 1.25, -.75, 1.0, 2.75, 3.15, BRASS, .12)
    # shaft: stone edges, a teal field with three flutes
    span(-1.1, 1.1, -.55, 1.0, 3.15, 14.4, STONE, .08)
    B((0, -.58, 8.75), (1.6, .08, 10.4), "hteal:enamel", 0)
    for x in (-.47, 0, .47):
        lathe([(0, 3.9), (.16, 4.15), (.16, 13.35), (0, 13.6)], STONE, (x, -.6, 0), n=6, angle=60)
    for z in (3.55, 13.95):
        B((0, -.6, z), (1.7, .12, .14), BRASS, 0)
    frame(0, 8.75, 1.76, 10.6, -.55, BRASS, .09, .1)
    # brass capital with leaves
    span(-1.22, 1.22, -.7, 1.0, 14.4, 14.7, BRASS, .08)
    span(-1.1, 1.1, -.55, 1.0, 14.7, 15.9, BRASSD, 0)
    for x in (-.75, 0, .75):
        xz([(x - .34, 14.72), (x + .34, 14.72), (x + .27, 15.45), (x, 15.85), (x - .27, 15.45)], -.55, .2, BRASSL, .05)
    for s in (-1, 1):
        cyl((s * 1.08, -.66, 15.7), .27, .3, BRASSL, (90, 0, 0), .05, 10)
    span(-1.35, 1.35, -.85, 1.0, 15.9, 16.3, BRASS, .1)
    span(-1.5, 1.5, -1.0, 1.0, 16.3, 17.0, STONE, .12)


GALLERY = {"GalleryRail": gallery_rail, "HallColumn": hall_column}

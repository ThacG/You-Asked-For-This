"""Loss prevention, night shift: a heavy T-rex in riot gear, after concept picture B.

Eleven pieces in one shared space (feet on z 0, front towards -Y), so the game can turn each piece around its joint.
The joints are repeated in src/run/shared/CreatureArt.luau. It has to stay under 12 studs tall and fit a wide doorway.
Usage: ../boss_desk/make.sh build ../creatures/dinosaur.py, with BOSSDESK set to the output folder.
"""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "boss_desk"))
from kit import *  # noqa: F403

SKIN, DARK, VEST, PLATE, RIM, CLAW = "brick", "darkred", "ink", "gunmetal", "charcoal", "cream"
FACET = 16                   # degrees: big flat planes, like the picture


def piece(build):
    def run_():
        build()
        return dict(ground=None, reach=2.6, grad=.12)
    return run_


def slice_(y, w, low, mid, top, tw, bw, lean=0):
    """Six corners of a head or jaw, seen from the front."""
    return [(bw, y, low), (w, y, mid), (tw, y + lean, top), (-tw, y + lean, top), (-w, y, mid), (-bw, y, low)]


def spike(c, h, r, rot, m=CLAW, n=5):
    lathe([(r, 0), (r * .72, h * .45), (0, h)], m, c, rot, n, angle=30)


def shell(y, z, pitch, r, long, flare=.34, arc=196, m=PLATE, bolts=(-70, 70)):
    """One armour ring over the back. Local Z runs towards the tail and falls by pitch."""
    with at((0, y, z), (-90 - pitch, 0, 0)):
        lathe([(r - .1, 0), (r + .12, 0), (r + flare, long), (r + flare - .3, long), (r - .1, 0)], m, n=6, arc=arc, start=270 - arc / 2, angle=FACET)
        lathe([(r + flare - .06, long - .16), (r + flare + .1, long - .1), (r + flare + .06, long + .06), (r + flare - .3, long + .02)], RIM, n=6, arc=arc, start=270 - arc / 2, angle=FACET)
        for a in bolts:
            with at((0, 0, long * .5), (0, 0, 270 + a)):
                cyl((r + flare * .5 + .1, 0, 0), .15, .14, "steel", (0, 90, 0), 0, 5)


def body():
    sweep([(0, 2.5, 4.95), (0, 1.3, 5.2), (0, .4, 5.7)], [1.4, 2.0, 2.2], SKIN, 9, angle=FACET), sweep([(0, -1.1, 7.15), (0, -1.75, 8.35), (0, -2.1, 9.1)], [1.95, 1.6, 1.25], SKIN, 9, angle=FACET)
    sweep([(0, 1.0, 5.3), (0, -.1, 5.95), (0, -1.0, 7.0), (0, -1.45, 7.75)], [2.12, 2.36, 2.14, 1.86], VEST, 9, angle=FACET)
    shell(-1.7, 8.55, 56, 1.86, 1.4, bolts=()), shell(-1.0, 7.75, 46, 2.42, 1.7), shell(0, 6.5, 30, 2.6, 1.6), shell(1.2, 5.55, 14, 2.24, 1.5, bolts=())
    # shoulder guards, two plates each
    for s in (-1, 1):
        for x, y, z, w, h, t in ((2.2, -1.75, 7.55, 1.5, 1.5, 24), (2.55, -1.75, 6.75, 1.3, 1.2, 12)):
            with at((s * x, y, z), (12, s * -t, 0)):
                box((0, 0, 0), (.42, w + .5, h), PLATE, .09 if t > 20 else 0, seg=1), box((s * .16, 0, -h / 2 + .06), (.34, w + .56, .2), RIM, 0)
                cyl((s * .24, 0, 0), .15, .12, "steel", (0, 90, 0), 0, 5)
    # collar, tie and badge on the chest
    with at((0, -3.2, 7.2), (14, 0, 0)):
        plate([(-.34, .4), (.34, .4), (.22, -.12), (-.22, -.12)], .3, "red", (0, 0, .3), UPRIGHT, 0)
        plate([(-.2, 0), (.2, 0), (.5, -1.5), (0, -2.1), (-.5, -1.5)], .2, "red", (0, .06, .24), UPRIGHT, 0)
        for s in (-1, 1):
            plate([(0, .5), (s * .95, .72), (s * .8, .2), (s * .2, .1)], .22, RIM, (0, .02, .3), UPRIGHT, 0)
    with at((1.25, -2.72, 6.55), (30, 0, 28)):
        plate([(0, .68), (.5, .48), (.5, -.12), (0, -.64), (-.5, -.12), (-.5, .48)], .16, "gold", (0, 0, 0), UPRIGHT, 0)
        plate([(.32 * sin(rad(36 * i)) * (1 if i % 2 == 0 else .48), .32 * cos(rad(36 * i)) * (1 if i % 2 == 0 else .48)) for i in range(10)], .08, "yellow", (0, -.14, .06), UPRIGHT, 0)
    # radio on the shoulder
    with at((-1.5, -2.95, 7.75), (16, 0, -24)):
        rbox((0, 0, -.6), (.85, .5, 1.25), RIM, .1, .06, seg=1, bseg=1), cyl((-.24, 0, 1.25), .09, 1.3, "ink", b=0, n=6), ball((-.24, 0, 1.95), .15, "ink", n=6)
        for k in range(3):
            box((.04, -.27, .3 - k * .2), (.5, .05, .09), PLATE, 0)
        box((-.46, -.02, .3), (.08, .24, .24), "red", 0)


def head():
    loft([slice_(-1.2, 1.1, 8.3, 9.2, 10, .8, .7), slice_(-2.2, 1.6, 8.4, 9.45, 10.55, 1.05, 1.0), slice_(-3.3, 1.55, 8.78, 9.4, 10.45, .95, 1.25), slice_(-4.4, 1.34, 8.84, 9.35, 10.05, .78, 1.16),
          slice_(-5.6, 1.18, 8.78, 9.2, 9.82, .66, 1.0), slice_(-6.1, .84, 8.9, 9.16, 9.5, .5, .7)], SKIN)
    box((0, -4.1, 8.72), (1.9, 3.4, .16), DARK, 0)
    for s in (-1, 1):
        ball((s * .56, -5.93, 9.52), (.17, .13, .2), "ink", (30, 0, s * 24), 5)
        for y, x, h, r in ((-5.62, .74, .95, .24), (-4.95, 1.04, .8, .22), (-4.3, 1.12, .62, .2), (-3.7, 1.16, .74, .2), (-3.1, 1.18, .5, .17)):
            spike((s * x, y, 8.95), h, r, (180 + 8, s * 6, 0), n=4)
    spike((0, -5.98, 9.0), .55, .17, (190, 0, 0), n=4)
    # old scars across the snout
    for k in range(3):
        with at((.3, -4.62 - k * .4, 9.99 - k * .08), (11, 0, 32)):
            plate([(-.66, 0), (-.1, .09), (.62, .02), (.05, -.09)], .07, "cream", b=0)
    # riot helmet with a cracked visor
    loft([slice_(-.95, 1.35, 9.0, 9.9, 10.75, .8, 1.25), slice_(-1.6, 1.82, 8.95, 10.1, 11.35, 1.0, 1.7), slice_(-2.6, 1.9, 9.3, 10.3, 11.62, 1.05, 1.8), slice_(-3.5, 1.7, 10.2, 10.6, 11.4, .95, 1.66)], RIM)
    loft([slice_(-2.9, 1.96, 9.62, 10.1, 10.68, 1.76, 1.84), slice_(-3.75, 1.62, 9.66, 10.1, 10.62, 1.46, 1.5), slice_(-4.12, .95, 9.78, 10.12, 10.52, .8, .86)], VEST)
    for y, w in ((-1.5, 1.5), (-2.4, 1.7), (-3.2, 1.4)):
        with at((0, y, 11.5 if y < -2 else 11.32), (10 if y > -2 else -2 if y > -3 else -14, 0, 0)):
            box((0, 0, .04), (w, .84, .28), PLATE, 0)
    box((0, -3.6, 10.72), (3.1, .5, .2), PLATE, 0, (-6, 0, 0))
    for s in (-1, 1):
        rbox((s * 1.98, -2.35, 9.2), (.42, 1.0, 1.25), PLATE, .14, .1, seg=1, bseg=1), box((s * 2.2, -2.35, 9.85), (.06, .26, .7), "ink", 0)
        ball((s * .62, -4.1, 10.27), (.2, .09, .13), "g_warm", (0, s * 14, 0), 6)                      # eyes behind the visor
    for a, b in (((-1.2, -3.98, 10.5), (-.75, -4.13, 10.2)), ((-.75, -4.13, 10.2), (-.86, -4.12, 9.9)), ((-.75, -4.13, 10.2), (-.3, -4.16, 10.06)), ((-.3, -4.16, 10.06), (-.16, -4.16, 9.84))):
        sweep([a, b], .025, "steel", 3)
    # the torch it searches with
    with at((.5, -3.35, 11.3), (90, 0, 0)):
        cyl((0, 0, .35), .5, .9, RIM, b=0, n=8), tube((0, 0, .85), .46, .62, .3, "steel", b=0, n=8), cyl((0, 0, .86), .47, .16, "g_torch", b=0, n=8)
        box((0, -.55, .1), (.5, .3, .6), PLATE, 0)


def jaw():
    loft([slice_(-1.8, 1.05, 7.65, 8.15, 8.62, .95, .7), slice_(-3.2, 1.12, 7.72, 8.1, 8.5, 1.0, .75), slice_(-4.7, 1.0, 7.86, 8.15, 8.46, .9, .7), slice_(-5.6, .66, 8.08, 8.24, 8.46, .56, .42)], SKIN)
    box((0, -3.6, 8.5), (1.5, 3.2, .1), DARK, 0, (1, 0, 0)), ball((0, -3.9, 8.58), (.52, 1.3, .14), "red", (3, 0, 0), 7)
    for s in (-1, 1):
        for y, x, h in ((-5.3, .5, .62), (-4.6, .8, .52), (-3.9, .88, .56), (-3.2, .92, .44)):
            spike((s * x, y, 8.4), h, .17, (-4, s * -4, 0), n=4)


def tail():
    sweep([(0, 1.9, 4.95), (0, 3.0, 4.75), (0, 4.4, 4.45)], [1.62, 1.42, 1.08], SKIN, 8, angle=FACET)
    shell(2.45, 4.9, 10, 1.54, .85, .24, 170, bolts=())
    sweep([(0, 3.72, 4.6), (0, 3.86, 4.57)], [1.28, 1.25], DARK, 8, angle=FACET)


def tail_tip():
    sweep([(0, 4.1, 4.5), (0, 5.4, 4.25), (0, 6.8, 4.35), (0, 8.2, 5.0)], [1.12, .86, .52, .06], SKIN, 8, angle=FACET)
    for y, z, r in ((4.95, 4.33, .99), (6.0, 4.3, .74)):
        sweep([(0, y, z), (0, y + .13, z)], [r, r - .03], DARK, 8, angle=FACET)


def arm(s):
    def build():
        sweep([(s * 1.45, -2.0, 6.35), (s * 1.95, -2.95, 5.85), (s * 1.7, -3.6, 5.95)], [.5, .4, .3], SKIN, 6, angle=FACET)
        ico((s * 1.68, -3.65, 5.92), (.42, .42, .34), SKIN, 1, flat=True)
        for k in (-1, 1):
            spike((s * 1.68 + k * .2, -3.9, 5.86), .62, .16, (118, k * 10, 0))
    return build


def thigh(s):
    def build():
        ico((s * 1.95, .55, 4.35), (1.3, 1.75, 1.95), SKIN, 2, .1, .5, (16, 0, 0), flat=True, seed=3)
        for z, w, t in ((5.2, 2.5, 20), (4.15, 2.1, 6)):                                    # hip guard
            with at((s * (3.0 if z > 5 else 3.2), .7, z), (10, s * -t, 0)):
                box((0, 0, 0), (.36, w, 1.3), PLATE, .09 if t > 10 else 0, seg=1), box((s * .12, 0, -.6), (.34, w + .06, .2), RIM, 0), cyl((s * .2, -w * .3, .2), .15, .12, "steel", (0, 90, 0), 0, 5)
    return build


def shin(s):
    def build():
        x = s * 2.0
        sweep([(x, .3, 3.5), (x, .75, 2.5), (x, 1.0, 1.6), (x, .75, .5)], [1.08, .95, .82, .98], SKIN, 7, angle=FACET)
        loft([[(x - .95, 1.5, 0), (x + .95, 1.5, 0), (x + .8, 1.35, 1.0), (x - .8, 1.35, 1.0)], [(x - 1.25, -.2, 0), (x + 1.25, -.2, 0), (x + 1.0, -.1, 1.15), (x - 1.0, -.1, 1.15)], [(x - 1.3, -.95, 0), (x + 1.3, -.95, 0), (x + 1.1, -.85, .7), (x - 1.1, -.85, .7)]], SKIN)
        for k in (-1, 0, 1):
            with at((x + k * .82, -1.05, 0), (0, 0, k * 14)):
                loft([[(-.46, .6, 0), (.46, .6, 0), (.3, .6, .82), (-.3, .6, .82)], [(-.5, -.1, 0), (.5, -.1, 0), (.3, -.1, .95), (-.3, -.1, .95)], [(-.36, -.62, .1), (.36, -.62, .1), (.2, -.62, .74), (-.2, -.62, .74)]], SKIN)
                lathe([(.36, 0), (.33, .4), (.2, .95), (0, 1.35)], CLAW, (0, -.36, .5), (108, 0, 0), 6, angle=30)
    return build


if __name__ == "__main__":
    D = "Dinosaur"
    run({D + "Body": piece(body), D + "Head": piece(head), D + "Jaw": piece(jaw), D + "Tail": piece(tail), D + "TailTip": piece(tail_tip),
         D + "ArmL": piece(arm(1)), D + "ArmR": piece(arm(-1)), D + "LegL": piece(thigh(1)), D + "LegR": piece(thigh(-1)),
         D + "ShinL": piece(shin(1)), D + "ShinR": piece(shin(-1))})

"""The pyramid in the desert and what is inside, built after assets/previews/Concept_Pyramid_A.png. Front -Y, the door is in the middle.
The room inside is put together from these pieces, see src/run/shared/Tomb.luau for the sizes."""
import os
import sys

sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [here, os.path.join(here, "../boss_desk")]
from desert_more import *

GOLD, BRONZE, DARKMETAL, PAINTED = "gold:metal", "brass:metal", "gunmetal:metal", "brick:plaster"
MID = 4                                                    # the steps stand a little further back than the front with the guards
LEVELS, HIGH, IN = 8, 6, 3.5                               # steps, their height, and how far each one stands back


def walker(x, z, k=1., way=1, m=PAINTED, y=0):
    """One of the first commuters: hard hat, briefcase, in a hurry."""
    def b(dx, dz, w, h, a=0):
        box((x+way*dx*k, y, z+dz*k), (w*k, .16, h*k), m, 0, (0, way*a, 0), 1)
    b(0, 3.5, .8, .8), b(.02, 4.02, 1.1, .3), b(0, 4.24, .7, .3)
    b(0, 2.35, 1.0, 1.4), b(.55, 2.35, .3, 1.3, -38), b(-.55, 2.3, .3, 1.3, 30)
    b(.36, .95, .38, 1.7, -24), b(-.4, .95, .38, 1.7, 26), b(.86, .22, .6, .24), b(-.68, .22, .6, .24)
    b(1.25, 1.5, 1.15, .8), b(1.25, 2.02, .4, .16)


def guard(x):
    """Sits beside the door and is still on the line."""
    with at((x, -29.6, 0)):
        S.sculpt(S.rough(S.masonry(S.block((0, 1.2, 2.1), (9.6, 9.4, 4.8), .3), 4.6, 2.5, .12, .2, int(x)), .05, 3, 2), (-5.1, -3.9, -.5), (5.1, 6.2, 4.7), STONE, 420, 64)
        legs = [S.block((s*1.75, -1.5, 6.3), (2.5, 2.8, 4.4), .4) for s in sides2]+[S.block((s*1.75, .8, 8), (2.7, 5.6, 2.6), .5) for s in sides2]
        feet = [S.block((s*1.75, -2.6, 4.9), (2.4, 2.6, 1.2), .3) for s in sides2]
        body = S.join(S.block((0, 2.9, 11.6), (7, 3.8, 8), .9), *legs, *feet, S.block((0, 4, 8), (8.4, 3, 7), .5), k=.25)
        arms = [S.join(S.block((s*4.1, 2.6, 12.2), (1.9, 2.7, 5), .6, (0, s*-5, 0)), S.block((s*3.4, -.2, 9.9), (1.8, 5, 1.7), .5), S.block((s*3, -2.4, 9.6), (2, 1.6, 1.3), .4), k=.3) for s in sides2]
        head = S.join(S.block((0, 2.1, 18.7), (5.4, 4.6, 5.6), 1.3), S.block((0, 2.4, 15.7), (2.6, 2.6, 1.4), .4), *[S.block((s*1.25, -.2, 19.7), (1.9, .7, .55), .2, (0, s*8, 0)) for s in sides2], S.block((0, -.35, 18.6), (.95, .9, 1.3), .3), k=.2)
        eyes = [S.ball((s*1.25, -.2, 18.9), (.5, .42, .6)) for s in sides2]
        belt = S.path([(-3, .85, 14.9), (0, .8, 12.4), (2.9, .85, 9.6)], .3, .1)
        folds = [S.path([(s*1.75, -2.95, 7.6), (s*1.75, -2.95, 5.8)], .13, .02) for s in sides2]
        kilt = [S.path([(-3, -3.05, z), (3, -3.05, z)], .11, .02) for z in (6.2, 7.1, 8)]
        shape = S.cut(S.join(body, *arms, head, belt, k=.22), *eyes, S.path([(-.9, -.35, 17.1), (.9, -.35, 17.1)], .16, .05), *folds, *kilt, S.path([(2.4, 0, 20.6), (1.8, -.2, 19.4), (2.5, 0, 18)], .1, .03), S.boulder((-4.6, 0, 14.8), (1.8, 2, 1.6), 7, .1, .5), k=.08)
        S.sculpt(S.rough(shape, .06, 2, 4), (-5.6, -4.3, 4.2), (5.6, 6, 22), STONE, 2050, 150)
        band = [(-cos(a)*3.05, 2.1, 18.9+sin(a)*3.25) for a in [i*pi/12 for i in range(13)]]
        sweep(band, 1, "ink:plastic", section=[(-.2, -.55), (.2, -.55), (.2, .55), (-.2, .55)])
        for s in sides2:
            cyl((s*3.05, 2, 18.7), 1.45, .9, "charcoal:rubber", (0, 90, 0), .16, 16)
            cyl((s*3.55, 2, 18.7), .95, .3, DARKMETAL, (0, 90, 0), .08, 14)
        sweep(curve([(-3.4, 1.2, 17.9), (-3.1, -.6, 16.7), (-1.7, -1.15, 16.5)], 4), .15, "ink:plastic", 6)
        ico((-1.4, -1.15, 16.5), (.5, .32, .32), "ink:rubber", 1)


def pyramid():
    """Eight steps of stone, a golden point, a stair nobody has cleared this with, and a door between two guards."""
    room = S.block((0, MID, 7.8), (45, 45, 18), .3)     # its top is at 16.8, so that the third step still closes it
    way = S.block((0, -26, 5.4), (8.4, 22, 11.6), .2)
    for k in range(LEVELS):
        half, z = 31-IN*k, HIGH*k
        lump = S.masonry(S.block((0, MID, z+HIGH/2-.1), (half*2, half*2, HIGH+.3), .3), 6.2-k*.2, 3, .24, .26, 11+k)
        holes = ([room] if k < 3 else [S.block((0, MID, z), (28, 28, 14), .3)] if k < 5 else [])+([way] if k < 2 else [])
        for i in range(5):                                 # corners that fell off long ago
            s, t = rnd.choice(sides2), rnd.choice(sides2)
            at_ = (s*half, MID+u(-.9, .9)*half, z+HIGH) if i % 2 else (u(-.9, .9)*half, MID+t*half, z+HIGH)
            if abs(at_[0]) > 7 or at_[1] > 0:
                holes.append(S.boulder(at_, (u(2, 5), u(2, 5), u(1.4, 3.4)) if k not in (2, 3, 4) else (u(1, 1.8), u(1, 1.8), u(.5, .9)), 8, .12, .5, (0, 0, u(0, 90))))
        shape = S.cut(lump, *holes, k=.12)
        S.sculpt(S.rough(shape, .07, 4, k), (-half-.6, MID-half-.6, z-.5 if k == 0 else z), (half+.6, MID+half+.6, z+HIGH+.25), STONE, (1850, 1350, 1100, 900, 700, 480, 340, 220)[k], 210 if k < 3 else 170)
    # the golden point
    r, z = 31-IN*LEVELS+1.4, HIGH*LEVELS
    lathe([(r*1.42, z-.2), (r*1.42, z+.5), (0, z+r*1.9)], GOLD, (0, MID, 0), (0, 0, 45), n=4, angle=10)
    # the stair over the door
    for k in range(2, LEVELS):
        half = 31-IN*k
        front = MID-half
        for i in range(4):
            plank(0, front-1.6+i*.86-(1.1 if k == 2 else 0), HIGH*k+.75+i*1.5, 6.6, 3.4, 1.5, STONE if i % 2 else "sandstoneD:cliff", .1)
        for s in sides2:
            hewn((s*4.1, front-.7, HIGH*k+3.4), (1.7, 4.6, 7), STONE, 90, 30, 2, .06, .97, (24, 0, 0), 1, low=False)
    # the gate house
    for s in sides2:
        post_ = S.cut(S.masonry(S.block((s*6.6, -29.5, 7.6), (4.6, 6.6, 16), .3), 9, 3.1, .12, .18, 3+s), S.boulder((s*8.6, -32.6, 14), (2, 2, 3), 7, .1, .5), k=.08)
        S.sculpt(S.rough(post_, .05, 3, 1), (s*6.6-2.7, -33.2, -.5), (s*6.6+2.7, -25.8, 15.9), STONE, 640, 90)
        for i in range(4):
            with at((s*6.6, -32.98, 2.6+i*3.1), (0, 0, 0), 2.1):
                glyph(0, 0, 0)
        for dx in sides2:
            plank(s*6.6+dx*1.75, -32.95, 7.4, .3, .4, 13.4, CARVED, .05)
        guard(s*15.6)
        # a bowl of fire
        with at((s*9.6, -33.2, 0)):
            hewn((0, .4, 1.3), (3.4, 3.4, 3.4), STONE, 110, 34, 2, .05, .96, chips=1)
            lathe([(.7, 3), (.9, 3.3), (1.9, 4), (2.05, 4.35), (1.8, 4.35), (1.5, 4), (0, 3.9)], [iron, iron, iron, iron, iron, "charcoal:rubber"], (0, .4, 0), n=14)
            for i in range(3):
                ico((u(-.7, .7), .4+u(-.6, .6), 4.15), (.62, .5, .4), "g_warm", 1)
    lintel = S.cut(S.masonry(S.block((0, -29.6, 14), (18.4, 7, 4), .3), 5, 2, .12, .18, 5), S.path([(3, -33.2, 16), (2.3, -33.2, 14), (3.1, -33.2, 12.4)], .16, .04), k=.08)
    S.sculpt(S.rough(lintel, .05, 3, 1), (-9.6, -33.6, 11.7), (9.6, -25.6, 16.3), STONE, 620, 110)
    lathe([(0, .5), (1, .5), (1.05, .3), (1.35, .3), (1.35, 0)], GOLD, (0, -33.1, 14.1), (90, 0, 0), n=18)
    for s in sides2:                                       # its wings
        for i in range(3):
            plate([(1.4, .5-i*.45), (6.6-i*1.1, .95-i*.5), (6-i*1.1, .5-i*.5), (1.4, .15-i*.45)] if s > 0 else [(-1.4, .15-i*.45), (-6+i*1.1, .5-i*.5), (-6.6+i*1.1, .95-i*.5), (-1.4, .5-i*.45)], .34, CARVED, (0, -33.0, 14.1), (90, 0, 0), 0)
        for z in (5.6,):
            plank(s*4.35, -28, z, .5, 9.6, 11.4, CARVED, .1)
    # what the wind and the years left lying around
    pebbles(((-23, -28.4, 3.4), (24, -27.6, 2.6), (-20.6, -31.6, 1.7), (22, -31, 1.4), (29.4, 24, 2.2), (-30.4, 14, 2.4)), STONE)
    drift([(-26, -25.8, 5), (26.4, -24.6, 4.4), (28.6, 6, 3.4), (-28.6, 22, 3.6), (10, 33, 3.6), (-8, 33, 3)])
    for x, y, h in ((-25, -30, 2.4), (20.6, -32.8, 2)):
        grass(x, y, h, 18, 1.1)


def door():
    """Bronze, with a plate that wants to know who you are."""
    with at((0, 0, 0)):
        plank(0, 0, 5.6, 8.2, 1.2, 11.2, "trunkD:metal", .1)
        for s in sides2:
            for z in (1.9, 5.6, 9.3):
                plank(s*2.05, -.66, z, 3.2, .3, 3, BRONZE, .1)
                plank(s*2.05, -.84, z, 2.5, .2, 2.3, "trunkD:metal", .06)
                if z != 5.6:
                    with at((s*2.05, -.94, z), (0, 0, 0), 1.7):
                        for dx, dz, w, h in rnd.choice((((0, .3, .5, .12), (-.22, 0, .12, .6), (.2, -.15, .12, .4), (0, 0, .4, .12)), ((-.2, 0, .1, .7), (0, .3, .4, .1), (.2, 0, .1, .7), (0, -.05, .3, .1)))):
                            box((dx, 0, dz), (w, .16, h), BRONZE, 0)
            for z in (.3, 3.75, 7.45, 10.9):
                for x in (.35, 3.8):
                    ico((s*x, -.7, z), (.17, .12, .17), BRONZE, 1)
        lathe([(0, .5), (1.75, .5), (1.8, .72), (2.15, .72), (2.25, .4), (2.25, 0)], [BRONZE, GOLD, GOLD, GOLD, GOLD], (0, -.7, 5.6), (90, 0, 0), n=28)
        with at((0, -1.28, 5.5), (0, 0, 0), 1.05):
            for i, (x, h) in enumerate(((-.48, .78), (-.17, 1), (.15, .94), (.45, .7))):
                box((x, 0, .1+h/2), (.24, .2, h), "g_yellow", .06, (0, (i-1.5)*6, 0), 1)
            box((0, 0, -.36), (1.15, .2, 1), "g_yellow", .12, seg=1)
            box((.75, 0, -.2), (.24, .2, .82), "g_yellow", .06, (0, 42, 0), 1)


def wall(kind):
    """A panel of the room, 11 wide and 17 high, its back at y .6. Three kinds of pictures."""
    def build():
        face = S.masonry(S.block((0, 0, 8.5), (11, 1.2, 17), .06), 5.5, 3.4, .1, .14, 20+kind)
        cracks = [S.path([(-4+kind*3, -.7, 15), (-3+kind*2.6, -.7, 12), (-3.7+kind*3, -.7, 9.4)], .13, .03)]
        S.sculpt(S.rough(S.cut(face, *cracks, k=.06), .03, 2, kind), (-5.5, -.8, 0), (5.5, .65, 17), STONE, 620, 110)
        for z, h, m in ((.75, 1.5, CARVED), (5.05, .5, PAINTED), (13.1, .5, PAINTED), (13.75, .3, CARVED), (16.4, 1.2, CARVED)):
            plank(0, -.62, z, 11, .34, h, m, .05)
        if kind == 0:
            walker(-2.6, 6, 1.5, 1, y=-.66), walker(2.4, 6, 1.5, 1, y=-.66)
        elif kind == 1:                                    # the boss, and whoever wants something from the boss
            plank(-3, -.66, 7, 2.6, .16, .5, PAINTED), plank(-4, -.66, 6.3, .4, .16, 1.4, PAINTED), plank(-2, -.66, 6.3, .4, .16, 1.4, PAINTED), plank(-4.1, -.66, 8.6, .4, .16, 3, PAINTED)
            plank(-3.1, -.66, 8.3, 1.3, .16, 2, PAINTED), plank(-3.1, -.66, 10, 1.1, .16, 1.1, PAINTED), plank(-1.9, -.66, 8.8, 1.7, .16, .4, PAINTED, rot=(0, 14, 0))
            lathe([(0, .2), (.8, .2), (.8, 0)], GOLD, (-3.1, -.62, 11.6), (90, 0, 0), n=14)
            walker(1.2, 6, 1.1, -1, y=-.66), walker(3.8, 6, 1.1, -1, y=-.66)
        else:
            for i in range(3):
                for j in range(2):
                    with at((-3.3+i*3.3, -.6, 7.4+j*3), (0, 0, 0), 2.6):
                        glyph(0, 0, 0)
        for i in range(6):
            with at((-4.6+i*1.84, -.62, 14.9), (0, 0, 0), 1.5):
                glyph(0, 0, 0)
    return build


def pillar():
    shaft = S.cut(S.masonry(S.block((0, 0, 8.5), (3.8, 3.8, 17), .3), 9, 3.4, .1, .16, 2), S.boulder((2, -2, 6), (1.2, 1.2, 2.4), 7, .1, .5), S.path([(-1, -2, 14), (-.5, -2, 11.6), (-1.1, -2, 9.8)], .13, .03), k=.06)
    S.sculpt(S.rough(shaft, .03, 2, 2), (-2.1, -2.1, 0), (2.1, 2.1, 17), STONE, 700, 130)
    for z, w, h, m in ((.7, 4.9, 1.4, CARVED), (1.7, 4.4, .6, STONE), (14.6, 4.3, .5, PAINTED), (15.5, 4.7, 1.1, CARVED), (16.5, 5.4, 1, STONE), (5, 4.12, .4, PAINTED)):
        plank(0, 0, z, w, w, h, m, .1)
    for a in range(0, 360, 90):
        with at(rot=(0, 0, a)):
            walker(0, 6.2, 1.02, 1, y=-1.98)
            for i in range(2):
                with at((-.75+i*1.5, -1.95, 12.4), (0, 0, 0), 1.7):
                    glyph(0, 0, 0)


def floor():
    """One piece of the floor, 9 by 9 and 2 thick."""
    for i in range(3):
        x = -4.5
        for w in ((3.6, 5.4), (5.2, 3.8), (2.8, 3.4, 2.8))[i]:
            hewn((x+w/2, -3+i*3, 1.45), (w-.1, 2.9, 1.1), STONE if (i+int(w)) % 2 else "sandstoneD:cliff", 70, 26, 2, .03, .985, chips=1, low=False)
            x += w
    plank(0, 0, .7, 8.9, 8.9, 1.3, "sandstoneD:cliff", .12)


def stone():
    """One stone of the bridge, 3 by 3 and 2 thick. Some of them are not what they seem."""
    hewn((0, 0, 1), (2.88, 2.88, 2), STONE, 150, 40, 3, .04, .97, chips=2, low=False)
    torus((0, 0, 1.93), .8, .07, CARVED, n=16, k=4)


def stair():
    for i in range(4):
        plank(0, 1.6-(3-i)*1, .4+i*.8, 7.6, 1.15, .8, STONE if i % 2 else "sandstoneD:cliff", .08)
        plank(0, 2.2-(3-i)*.5+.2, .4+i*.8, 7.4, 1.2+(3-i), .78, "sandstoneD:cliff")
    for s in sides2:
        S.sculpt(S.rough(S.both(S.block((s*4.4, 0, 1.9), (1.4, 5, 4), .2), S.block((s*4.4, 1.2, .8), (3, 8, 4.6), .2, (28, 0, 0)), .1), .03, 1, 2), (s*4.4-.9, -2.6, -.1), (s*4.4+.9, 2.6, 4), STONE, 150, 40)


def spikes():
    for i in range(3):
        for j in range(3):
            x, y = -2.7+i*2.7+u(-.5, .5), -2.7+j*2.7+u(-.5, .5)
            h = u(3.6, 5.6)
            with at((x, y, 0), (u(-6, 6), u(-6, 6), u(0, 60))):
                lathe([(.52, 0), (.46, h*.3), (.24, h*.75), (0, h)], [rust, DARKMETAL, "steel:metal"], n=7)
            ico((x, y, .05), (.95, .85, .4), "sandstoneD:cliff", 1)
    drift([(0, 0, 3), (-2.6, 2.4, 1.8)])


def sun():
    """The first company logo, over the treasure."""
    S.sculpt(S.rough(S.block((0, 0, 6), (15, 1, 12), .2), .03, 2, 2), (-7.7, -.7, -.1), (7.7, .7, 12.1), "sandstoneD:carved", 200, 60)
    lathe([(0, .7), (1.5, .7), (1.6, .45), (2.1, .45), (2.2, .75), (2.6, .75), (2.7, 0)], [GOLD, GOLD, BRONZE, GOLD, GOLD, GOLD], (0, -.4, 7.4), (90, 0, 0), n=28)
    for s in sides2:
        for i in range(5):
            a = i*13
            with at((s*2.3, -.7, 7.6-i*.42), (0, s*(a-6), 0)):
                plank(s*(2.5-i*.12), 0, 0, 4.8-i*.5, .5, .5, GOLD if i % 2 == 0 else CARVED, .06)
    for i in range(7):
        with at((-5.4+i*1.8, -.6, 1.7), (0, 0, 0), 1.7):
            glyph(0, 0, 0)
    for s in sides2:
        plank(s*7, -.6, 6, .7, .5, 11.6, PAINTED, .06)
    plank(0, -.6, 11.4, 14.6, .5, .7, PAINTED, .06), plank(0, -.6, .5, 14.6, .5, .7, PAINTED, .06)


def mirror():
    lathe([(1.5, 0), (1.5, .4), (1.1, .6), (.5, .9), (.36, 2.6), (.5, 2.8), (0, 2.9)], [STONE, STONE, BRONZE, BRONZE, BRONZE, BRONZE], n=16)
    sweep([(2.05*cos(rad(a)), 0, 4.7+2.05*sin(rad(a))) for a in range(180, 361, 15)], .2, BRONZE, 7)
    for s in sides2:
        cyl((s*2.05, 0, 4.7), .3, .5, GOLD, (0, 90, 0), .06, 10)
    with at((0, 0, 4.7), (90, 0, 0)):
        lathe([(0, .16), (1.5, .16), (1.55, .3), (1.85, .3), (1.9, .1), (1.9, -.15), (1.4, -.3), (0, -.36)], ["cream:metal", GOLD, GOLD, GOLD, GOLD, BRONZE, BRONZE], n=26)
    for s in sides2:
        sweep([(s*.45, 0, 1.9), (s*1.5, -.5, 1.9)], .12, dark, 6)


def roof():
    """The hole in the roof: a stone frame against the ceiling, and the mirror that hangs under it. Its top is at 4."""
    with at((0, 0, 4)):
        for a in range(4):
            with at(rot=(0, 0, a*90)):
                hewn((0, -3.6, -.55), (8.6, 1.5, 1.1), STONE, 170, 40, 5+a, .04, .97, chips=2, low=False)
                plank(0, -2.75, -.35, 5.6, .3, .7, "sandstoneD:carved", .06)
                plank(2.5, -3.6, -1.16, 1.2, .5, .14, PAINTED), plank(-2.5, -3.6, -1.16, 1.2, .5, .14, PAINTED)
        for s in sides2:
            sweep([(s*2.7, 0, -.6), (s*2.2, 0, -1.6), (s*1.75, 0, -2.6)], .1, dark, 6)
            cyl((s*1.75, 0, -2.6), .22, .4, GOLD, (0, 90, 0), .05, 10)
        with at((0, 0, -2.6), (0, 0, 0)):
            lathe([(0, .12), (1.3, .12), (1.35, .24), (1.6, .24), (1.65, .1), (1.65, -.12), (1.2, -.24), (0, -.28)], ["cream:metal", GOLD, GOLD, GOLD, GOLD, BRONZE, BRONZE], n=24)


def plate_():
    """Sinks when something stands on it."""
    plank(0, 0, .12, 5.6, 5.6, .24, "sandstoneD:carved", .06)
    for s in sides2:
        plank(s*2.6, 0, .3, .3, 5.5, .2, GOLD, .04), plank(0, s*2.6, .3, 5.5, .3, .2, GOLD, .04)
    plank(0, 0, .42, 4.5, 4.5, .4, STONE, .12)
    torus((0, 0, .62), 1.5, .1, PAINTED, n=20, k=5)
    for a in range(0, 360, 45):
        with at((0, 0, .62), (0, 0, a)):
            plank(1.95, 0, 0, .5, .2, .12, PAINTED)


def big_pot():
    lathe([(1, 0), (1.15, .15), (1.75, 1.4), (1.95, 2.5), (1.7, 3.5), (1.1, 4.1), (1.05, 4.35), (1.4, 4.65), (1.4, 4.85), (1.1, 4.85), (.9, 4.4), (0, 4.2)],
          ["copper:adobe", "copper:adobe", "cream:adobe", "brick:adobe", "copper:adobe", "copper:adobe", "cream:adobe", "copper:adobe", "copper:adobe", "copper:adobe", "woodD:adobe"], n=22)
    for a in range(0, 360, 30):
        with at(rot=(0, 0, a)):
            plate([(-.3, 0), (.3, 0), (0, .55)], .1, "brick:adobe", (0, -1.84, 1.5), (82, 0, 0), 0)
    for s in sides2:
        torus((s*1.6, 0, 3.5), .5, .14, "copper:adobe", (90, 0, 0), n=10, k=5)


def coins(n, spread, z=0., cx=0., cy=0.):
    for i in range(n):
        a, r = i*2.4, spread*((i+.5)/n)**.5
        cyl((cx+r*cos(a), cy+r*sin(a), z+.06), .26, .09, GOLD, (u(-14, 14), u(-14, 14), 0), 0, 7)


def heap(x, y, rx, ry, h, seed):
    S.sculpt(S.rough(S.both(S.ball((x, y, 0), (rx, ry, h)), S.block((x, y, h), (rx*3, ry*3, h*2), .1), .05), .12, .5, seed), (x-rx-.2, y-ry-.2, -.02), (x+rx+.2, y+ry+.2, h+.3), GOLD, 420, 60)
    for i in range(26):
        a, r = i*2.4, ((i+.5)/26)**.5*.92
        cyl((x+rx*r*cos(a), y+ry*r*sin(a), h*(1-r*r)**.5-.18*r), .3, .1, GOLD, (u(-30, 30), u(-30, 30), 0), 0, 7)


def hoard_chest():
    """More than anybody ever claimed as expenses."""
    heap(0, -.5, 5.2, 4.3, 1.9, 2)
    with at((0, .8, 1.1), (5, -4, 6), 1.55):
        chest(True)
    for x, y, h, m in ((-4.6, -1.4, 2.6, "copper:adobe"), (4.7, -.9, 3.2, "brick:adobe"), (-3.4, -2.9, 1.7, "cream:adobe")):
        lathe([(.3*h, 0), (.42*h, h*.45), (.24*h, h*.82), (.32*h, h), (.2*h, h), (0, h*.8)], [m, m, m, m, "woodD:adobe"], (x, y, 0), n=14)
    with at((2.6, -2.6, .2), (0, 12, 30)):
        lathe([(.7, 0), (.72, .16), (.2, .4), (.2, 1), (.7, 1.5), (.95, 2.4), (.85, 2.4), (.6, 1.6), (0, 1.5)], GOLD, n=14)
    coins(26, 5.6)


def hoard_desk():
    """The branch office of the pharaoh."""
    plank(0, 0, 2.9, 7, 3, .3, wood, .05)
    for s in sides2:
        plank(s*2.6, 0, 1.4, 1.6, 2.7, 2.8, wood, .05)
        for i in range(3):
            plank(s*2.6, -1.4, .55+i*.9, 1.36, .12, .78, dark, .04), box((s*2.6, -1.52, .55+i*.9), (.5, .1, .1), GOLD, .02, seg=1)
    box((-.9, .5, 4.2), (2.3, 1.6, 1.8), "cream:plastic", .2, seg=1)
    box((-.9, -.32, 4.26), (1.85, .1, 1.3), "g_mint", .04, seg=1)
    box((-.9, .5, 3.2), (1.3, 1.1, .3), "cream:plastic", .06, seg=1)
    box((-.8, -.95, 3.13), (2.2, .8, .16), "cream:plastic", .05, seg=1)
    lathe([(.26, 0), (.3, .6), (.24, .6), (0, .2)], "brick:ceramic", (1.4, -.6, 3.05), n=10)
    for i in range(4):
        plank(2.4+u(-.1, .1), .3+u(-.1, .1), 3.1+i*.13, 1.3, 1.7, .11, "paper:cloth", rot=(0, 0, u(-12, 12)))
    for i, x in enumerate((5.6, 7.7)):
        h = (5.6, 4.2)[i]
        box((x, .4, h/2), (1.9, 2.3, h), "steel:paint", .08, seg=1)
        for j in range(int(h//1.35)):
            box((x, -.8, .8+j*1.35), (1.66, .14, 1.2), "steel:paint", .05, seg=1), box((x, -.92, .95+j*1.35), (.6, .1, .14), DARKMETAL, .02, seg=1)
    lathe([(.4, 0), (.6, .9), (.5, .9), (0, .7)], "copper:adobe", (7.7, .4, 4.2), n=12)
    for i in range(9):
        with at((7.7, .4, 5), (0, 0, i*40)):
            blade([(0, 0, 0), (.4, 0, .9), (1.1, 0, 1.2)], [.1, .16, .02], "moss:leaf")
    cyl((-.4, -2.7, 1.1), .16, 2, DARKMETAL, n=8), box((-.4, -2.7, 2.1), (1.7, 1.6, .35), "charcoal:cloth", .12, seg=1), box((-.4, -3.4, 3.3), (1.6, .3, 1.9), "charcoal:cloth", .12, (8, 0, 0), 1)
    for i in range(5):
        with at((-.4, -2.7, .15), (0, 0, i*72)):
            plank(.5, 0, 0, 1, .16, .16, DARKMETAL)
    heap(-4.4, -.6, 2, 1.7, 1.1, 5)
    heap(4, -2.8, 1.8, 1.4, .8, 7)
    coins(18, 6, 0, 1, -1)


def bars():
    """A gate of bronze, 9 wide and 9 high."""
    for z in (.5, 4.6, 8.6):
        plank(0, 0, z, 9, .7, .6, BRONZE, .06)
    for i in range(7):
        x = -3.9+i*1.3
        cyl((x, 0, 4.6), .2, 8.6, DARKMETAL if i % 2 else BRONZE, b=0, n=8)
        lathe([(.2, 9), (.36, 9.3), (0, 10.1)], GOLD, (x, 0, 0), n=6)
        ico((x, -.36, 4.6), (.24, .16, .24), GOLD, 1)
    for s in sides2:
        plank(s*4.3, 0, 4.6, .5, .8, 9.2, BRONZE, .06)


def sconce():
    """Holds a fire on the wall."""
    plank(0, -.1, 2, .9, .3, 2.6, DARKMETAL, .08)
    sweep([(0, -.2, 1.1), (0, -1.2, 1.2), (0, -1.5, 2)], .18, DARKMETAL, 6)
    lathe([(.3, 1.9), (.85, 2.5), (.95, 3.1), (.75, 3.1), (0, 2.7)], [DARKMETAL, rust, DARKMETAL, "charcoal:rubber"], (0, -1.5, 0), n=10)
    for a in range(0, 360, 60):
        with at((0, -1.5, 0), (0, 0, a)):
            plank(.92, 0, 3, .14, .2, .9, DARKMETAL, rot=(0, 8, 0))
    ico((0, -1.5, 3), (.55, .55, .4), "g_warm", 1)


def darts():
    """What the wall thinks of trespassers. 6 wide, 6 high."""
    S.sculpt(S.rough(S.cut(S.block((0, 0, 3), (6, 1, 6), .15), *[S.pipe((-1.8+i*1.8, -.5, 1.4+j*1.7), .42, 1.6, 1) for i in range(3) for j in range(3)], k=.05), .02, 1, 1), (-3.1, -.6, -.1), (3.1, .6, 6.1), STONE, 900, 84,
             tone=lambda p: "ink:metal" if p[1] > -.3 and p[1] < .45 and abs(p[0]) < 2.4 and .8 < p[2] < 5.4 else None)
    for i, j in ((0, 1), (2, 0), (1, 2)):
        with at((-1.8+i*1.8, -.9, 1.4+j*1.7), (90, 0, 0)):
            lathe([(.12, -.6), (.12, .5), (.26, .5), (0, 1.3)], ["woodM:wood", "steel:metal", "steel:metal"], n=7)
    for s in sides2:
        plank(s*2.9, -.5, 3, .4, .3, 6, PAINTED, .04)


def base():
    """What the golden cat has been sitting on for a very long time."""
    for z, w, h, m in ((.4, 4.6, .8, STONE), (1.1, 3.9, .6, CARVED), (2.5, 3.1, 2.4, STONE), (3.8, 3.8, .4, CARVED), (4.1, 3.4, .3, GOLD)):
        plank(0, 0, z, w, w, h, m, .1)
    for a in range(0, 360, 90):
        with at((0, 0, 0), (0, 0, a)):
            with at((0, -1.52, 2.5), (0, 0, 0), 2.4):
                glyph(0, 0, 0)


PIECES = {"Pyramid": pyramid, "TombDoor": door, "TombWallA": wall(0), "TombWallB": wall(1), "TombWallC": wall(2), "TombPillar": pillar, "TombFloor": floor, "TombStone": stone, "TombRoof": roof, "TombStair": stair, "TombSpikes": spikes,
          "TombSun": sun, "TombMirror": mirror, "TombPlate": plate_, "TombPot": big_pot, "TombHoardA": hoard_chest, "TombHoardB": hoard_desk, "TombBars": bars, "TombSconce": sconce, "TombDarts": darts, "TombBase": base}

if __name__ == "__main__":
    import kit
    kit.shade = soft_shade
    kit.run(PIECES)

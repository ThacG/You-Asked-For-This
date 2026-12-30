"""The buildings of the graveyard, after assets/previews/Concept_Graveyard_Models1.png. Their solid parts stand in graveyard.json and may not move."""
import os
import sys

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bits import *

WALL, WALLD = "gstone:ashlar", "gstoneD:ashlar"
ROOF = ("gslate:roofstone", "gslateD:roofstone", "gslateB:roofstone", "gslate:roofstone")
WOOD, WOODD, WOODL = "gwood:boards", "gwoodD:boards", "gwoodL:boards"


def roof(w, d, rise, over, rows, cols, ends=.8, thick=.42):
    pitched(w, d, rise, over, lambda r, c, s: ROOF[(r*5+c*3+(c*r) % 3+(s > 0)) % 4], rows, cols, thick, ends, .06)


def bell(x, y, z, k):
    with at((x, y, z), scale=k):
        lathe([(0, 0), (.3, -.02), (.52, -.15), (.6, -.45), (.68, -1), (.86, -1.45), (1.14, -1.75), (1.12, -1.86), (.95, -1.8), (.6, -1.2), (0, -1)], "gbronze:bronzework", n=13, angle=60)
        torus((0, 0, -1.42), .87, .05, "gbronze:bronzework", n=13, k=4), torus((0, 0, -.42), .61, .04, "gbronze:bronzework", n=13, k=4)
        sweep([(0, 0, -1), (.1, 0, -1.8)], .07, IRON, 5), ico((.1, 0, -1.9), .2, IRON, 1)
        torus((0, 0, .1), .2, .07, IRON, (90, 0, 0), n=8, k=4)


def chapel():
    """Open around the clock. The bell rings when a grave has made up its mind."""
    rnd.seed(20)
    H, F = 20, -22
    # The nave: walls, a foot, buttresses, windows
    for s in sides2:
        with at((s*17, 0, 0), (0, 0, 90*s)):                                        # looks outwards along -Y, X runs along the wall
            box((3*s, 1.5, H/2), (47, 3, H), WALL, 0)
            box((3*s, -.1, .9), (47.6, 1.1, 2.4), TOMBD, .16, seg=1)
            plank(3*s, -.1, 19.6, 47, .8, .9, TOMBL, .1)
            for y in (-14.6, -1.6, 11.4, 24.4):
                box((y*s, -.7, 5.6), (2.3, 2.2, 11.6), WALL, .1, seg=1)
                loft([[(y*s-1.3, 0, z), (y*s+1.3, 0, z), (y*s+1.3, -o, z), (y*s-1.3, -o, z)] for z, o in ((11.2, 2), (11.6, 2), (14.4, .2))], TOMBL, 20)
            for y in (-8.1, 4.9, 17.9):
                leaded(y*s, -.05, 5.6, 5, 9)
                with at((y*s, 3.02, 0), (0, 0, 180)):                                  # the same light on the inside
                    arched(0, 0, 5.6, 5, 9, "g_warm", TOMBL, .5, .2, 6)
    for s in sides2:                                                                 # the back
        quoins(s*17, 28, 0, H, s, 1, high=2.5)
    with at((0, 28, 0), (0, 0, 180)):
        plate([(-17, 0), (17, 0), (17, H), (0, H+13), (-17, H)], 3, WALL, (0, 3, 0), (90, 0, 0), 0)
        leaded(0, -.05, 7, 7, 11, bars=4, n=9)
        plank(0, -.1, .9, 34.4, 1.1, 2.4, TOMBD, .14)
    with at((0, 25, 0)):
        arched(0, 0, 7, 7, 11, "g_warm", TOMBL, .5, .2, 8), plank(0, -.35, 12.4, .22, .2, 10.8, IRON), plank(0, -.35, 11, 7, .2, .22, IRON), plank(0, -.35, 14.4, 7, .2, .22, IRON)
    # The front with its gate
    gate = [(9*cos(t), 9.4+6.4*sin(t)) for t in np.linspace(0, pi, 15)]
    plate([(-17, 0), (-9, 0)]+gate[::-1]+[(9, 0), (17, 0), (17, H), (0, H+13), (-17, H)], 3, WALL, (0, -19, 0), (90, 0, 0), 0)
    arch_ring(0, 9.4, 9, 6.4, 1.7, F+.1, .8, 15)
    for s in sides2:
        for i in range(5):
            w = 1.9 if i % 2 else 1.45
            front_box(s*(9+w/2), F-.25, .95+i*1.88, w, .8, 1.8, (TOMB, TOMBL)[i % 2])
        quoins(s*17, F, 0, H, s, -1, high=2.3)
        box((s*13.4, F-.3, .8), (6, 1.2, 1.9), TOMBD, .14, seg=1)
        a = degrees(atan2(13, 17))
        with at((0, F-.35, H+13.3), (0, 0, 0), (s, 1, 1)):                             # stones along the gable
            with at(rot=(0, a, 0)):
                for i in range(7):
                    box((9.6+i*1.95, .4, -.15), (1.87, 1.7, .95), (TOMBL, TOMB)[i % 2], .1, seg=1)
        box((s*18.3, F+.2, H-.1), (2.8, 2.6, 1.5), TOMBL, .14, seg=1)
    # Doors, folded back
    for s in sides2:
        with at((s*9.3, F-.7, 0), (0, 0, -s*45), (s*.93, 1, 1)):
            for i in range(5):
                x0, x1 = i*1.62, (i+1)*1.62-.05
                top = lambda x: .3+9.1+6.1*(1-(1-min(1, x/8.3))**2)**.5
                plate([(x0, .3), (x1, .3), (x1, top(x1)), (x0, top(x0))], .5, (WOOD, WOODL, WOOD, WOODD, WOOD)[i], b=0, rot=(90, 0, 0))
            for z in (2.6, 8):
                plank(3.6, -.6, z, 7, .16, .55, IRON, .04)
                lathe([(.0, 0), (.5, 0), (.36, .14), (0, .16)], IRON, (7.2, -.52, z), (90, 0, 0), n=8)
                for x in (.7, 3, 5.4):
                    cyl((x, -.7, z), .15, .14, IRONL, (90, 0, 0), 0, 6)
            torus((7, -.72, 5.4), .5, .1, IRONL, (90, 0, 0), n=12, k=5)
    # The tower
    T = -14.9
    box((0, T, 29.6), (13.4, 15.4, 20.2), WALL, 0)
    for s in sides2:
        for t in sides2:
            quoins(s*6.7, T+t*7.7, 20 if t < 0 else 28, 39.5, s, t, .3, 2.3, 1.5, high=2.2)
    for z, k in ((39.9, 1.1), (49.5, 1.)):
        box((0, T, z), (13.4+2*k, 15.4+2*k, .9), TOMBL, .16, seg=1)
    box((0, T, 21.6), (14, 16, .7), TOMBL, .12, seg=1)
    with at((0, T-7.75, 29.6)):                                                        # the round window
        plate(arcpts(2.7, 0, 345, 23), .14, "g_warm", rot=(90, 0, 0), b=0)
        for i in range(12):
            wedge(0, 0, 2.7, 2.7, 1.1, 2*pi*i/12, 2*pi*(i+1)/12, .06, .65, (TOMBL, TOMB)[i % 2])
        for i in range(4):
            plank(0, -.2, 0, 5.4, .16, .2, IRON, 0, (0, i*45, 0))
        tube((0, -.12, 0), .75, 1, .22, IRON, (90, 0, 0), .03, 14)
    # Where the bell hangs: open to four sides
    for turn, w, off in ((0, 13.4, 7.7), (180, 13.4, 7.7), (90, 15.4, 6.7), (-90, 15.4, 6.7)):
        with at((0, T, 0), (0, 0, turn)):
            r = 4.6
            plate([(-w/2, 40.2), (-r, 40.2)]+[(-r*cos(t), 43.9+r*sin(t)) for t in np.linspace(0, pi, 11)]+[(r, 40.2), (w/2, 40.2), (w/2, 49.2), (-w/2, 49.2)], 1.7, WALL, (0, -off+1.7, 0), (90, 0, 0), 0)
            arch_ring(0, 43.9, r, r, .8, -off+.05, .4, 7)
            plank(0, -off+.7, 41.1, 9.2, .5, .4, TOMBL), [plank(x, -off+.7, 40.8, .4, .4, .9, TOMBL) for x in (-2, 0, 2)] if abs(turn) == 90 else None
    plank(0, T, 47.6, 1, 13, 1, WOODD, .08), bell(0, T, 47.2, 2.9)
    plank(0, T, 40.5, 12, 14, .3, WOODD)
    with at((0, T, 49.8)):
        roof(13.4, 15.4, 4, 1.3, 3, 6, .9, .6)
        for t in sides2:
            plate([(-6.6, 0), (6.6, 0), (0, 3.9)], .8, WALL, (0, t*7.2+.4, 0), (90, 0, 0), 0)
            gable_trim(13.4, 4, 1.3, t*8.2, TOMBL, .7, .6)
    lathe([(.75, 53.6), (.8, 54), (.4, 54.2), (.3, 54.6), (.42, 54.5), (.3, 54.6)], IRON, (0, T, 0), n=10), ico((0, T, 55.1), .92, IRON, 2)
    # The big roof
    with at((0, 4, H)):
        roof(34, 45.8, 13, 2.35, 7, 12, 1.4, .95)
    plate([(-17, 0), (17, 0), (0, 12.8)], .6, WALL, (0, -18.4, H), (90, 0, 180), 0)
    # Inside: beams, a floor of flags, a runner and lamps on the walls
    plank(0, 3, H+.15, 28, 44, .3, WOODD)
    for y in (-13, -2, 9, 20):
        plank(0, y, H-.55, 28, 1.3, 1.1, WOOD, .1)
        for s in sides2:
            beam_ = [(s*13.9, y, 15.4), (s*10.6, y, 19.2)]
            sweep(beam_, .5, WOOD, section=[(-1, -.8), (1, -.8), (1, .8), (-1, .8)], angle=30)
    plank(0, 2, .05, 28.2, 48, .12, WALLD), plank(0, 3, .13, 6, 42, .06, "gred:cloth")
    for s in sides2:
        for y in (-1.6, 11.4):
            plank(s*13.8, y, 9, .5, 1, 1.8, IRON, .06), lamp(s*13.1, y, 8.4, 1.5, 2.7, low=True)
    # What stands in front
    box((0, F-2.4, .12), (19, 4.4, .5), TOMBL, .1, seg=1), box((0, F-5, .02), (22, 3, .36), TOMB, .1, seg=1)
    for s in sides2:
        hewn((s*17.6, F-4.6, 1.8), (2.7, 2.7, 4), TOMB, 110, 40, 0, .12, 1, chips=2, seed=s+3)
        box((s*17.6, F-4.6, 3.9), (3.2, 3.2, .7), TOMBL, .14, seg=1), lamp(s*17.6, F-4.6, 4.2, 2.9, 5, low=True)
    creeper([(-15.2, F-.7, .3), (-14.2, F-.8, 7), (-12.8, F-.8, 13), (-9.8, F-1, 19), (-7.6, F-1, 25), (-5.6, F-1, 30)], 31, 1.85, wide=1.5)
    creeper([(-18, -13, .5), (-17.7, -12.5, 6), (-17.8, -11.5, 12), (-17.7, -13.4, 17)], 24, 1.4, (-1, 0, 0), 1.4)
    creeper([(17.9, 24, .5), (17.8, 23, 7), (17.8, 25, 13)], 14, 1.45, (1, 0, 0), 1.3)
    for x, y, r in ((-18.2, -18.4, 1.5), (-18.6, -14, 1.1), (18.4, -17, 1.3), (-18.4, 2, 1.2), (18.4, 9, 1.2)):
        rock(x*.985, y, r, tris=80)
    for x, y, h, n in ((-18.4, -20.6, 3.4, 12), (18.4, -20.4, 3.2, 12), (-18.6, 7, 3, 9), (18.6, 3, 3, 9), (18.6, 21, 3, 8), (-18.6, 21, 3, 8)):
        grass(x*.975, y, h*1.2, n, .9)
    heather(-18.2, -9, 4.2, 14, 1.8, k=2.2), heather(14.6, F-2.6, 3.8, 14, 2.4, k=2.4)
    fallen_leaves(((-4, F-5.6, .15), (3, F-6, .15), (8, F-4.6, .15), (-11, F-6), (1, -12, .15)), .8)


def mausoleum():
    """Reserved for middle management. Very quiet, very safe."""
    rnd.seed(21)
    H, F = 17, -14
    walls(H, WALL, WALLD)
    for x in (-9, 9):                                                                 # the slits in the back are closed on the outside
        pane(x, 19.1, 7.5, 4, 2.4, TOMBL, face=1, sill=False)
    for s in sides2:
        for y in (F, 19):
            box((s*18.9, y+(.7 if y < 0 else -.7), H/2), (3.4, 3.4, H), WALL, .14, seg=1)
            box((s*18.9, y+(.7 if y < 0 else -.7), 1.1), (4.4, 4.4, 2.4), TOMBD, .16, seg=1)
            box((s*18.9, y+(.7 if y < 0 else -.7), 15.9), (4.2, 4.2, 1.1), TOMBL, .14, seg=1)
        plank(s*19.1, 2.5, 1, 1, 27, 2.2, TOMBD, .1)
        with at((s*19, 2.5, 0), (0, 0, 90*s)):
            leaded(0, -.05, 5.4, 4.4, 7.4)
    plank(0, 19.1, 1, 34, 1, 2.2, TOMBD, .1)
    box((0, 2.5, 17.9), (40.6, 35.6, 1.9), TOMB, .16, seg=1), box((0, 2.5, 19.2), (42.4, 37.4, .8), TOMBL, .16, seg=1), box((0, 2.5, 20.2), (37, 33, 1.4), TOMBD, .16, seg=1)
    # Drum and dome, with ribs and a knob
    c = (0, 2.8, 0)
    lathe([(16.3, 20.6), (16.3, 22.9), (17, 23.1), (17, 23.8), (16.2, 24)], [WALL, TOMBL, TOMBL, TOMBL], c, n=28, angle=30)
    dome = [(16*cos(t), 23.9+8.2*sin(t)) for t in np.linspace(0, pi/2-.14, 8)]
    lathe(dome, TOMB, c, n=28, angle=50)
    for i in range(14):
        a = i*pi/7+pi/14
        sweep([(c[0]+(r+.02)*cos(a), c[1]+(r+.02)*sin(a), z) for r, z in dome[::2]+[dome[-1]]], .42, TOMBD, 4, angle=30)
    lathe([(2.9, 31.9), (3, 32.5), (1.8, 32.8), (1.1, 33), (1.3, 33.3), (.9, 33.8), (0, 34)], TOMBL, c, n=12, angle=40)
    # The porch
    for s in sides2:
        x, y = s*10.8, -18.4
        box((x, y, .8), (5.4, 5.4, 1.7), TOMBD, .16, seg=1), box((x, y, 2), (4.7, 4.7, .8), TOMBL, .14, seg=1)
        loft([[(x+a*r, y+b*r, z) for a, b in ((-1, -.8), (-.8, -1), (.8, -1), (1, -.8), (1, .8), (.8, 1), (-.8, 1), (-1, .8))] for z, r in ((2.3, 2), (6, 1.96), (11.4, 1.8))], WALL, 20)
        box((x, y, 11.7), (4.4, 4.4, .6), TOMBL, .12, seg=1), box((x, y, 12.6), (5.2, 5.2, 1.2), TOMB, .16, seg=1)
        box((s*12.2, F-.4, 6.4), (2.6, 1.4, 12.8), WALL, .1, seg=1)
        with at((s*10.8, -20.9, 0)):                                                 # lamps at the foot of the pillars
            box((0, .1, 1.2), (2.6, 2.2, 2.7), TOMB, .14, seg=1), box((0, .1, 2.7), (2.9, 2.2, .5), TOMBL, .1, seg=1), lamp(0, .1, 2.95, 2.3, 3.7, low=True)
        plank(s*10.8, -15, 14, 3.4, 3, 1.8, TOMB)
    box((0, -18.3, 14.1), (28, 6.2, 1.9), TOMB, .16, seg=1), box((0, -18.4, 15.4), (29.4, 6.8, .8), TOMBL, .14, seg=1)
    plate([(-13.6, 15.7), (13.6, 15.7), (0, 21.6)], 5.2, WALL, (0, -15.6, 0), (90, 0, 0), 0)
    a = degrees(atan2(6, 14))
    for s in sides2:
        with at((0, -18.4, 22.4), (0, 0, 0), (s, 1, 1)):
            with at(rot=(0, a, 0)):
                box((7.8, 0, -.05), (15.6, 6.9, .95), TOMBL, .14, seg=1)
    box((0, -18.4, 22.5), (1.6, 7, 1), TOMBL, .14, seg=1)
    tube((0, -20.75, 18.2), .9, 1.3, .35, TOMBL, (90, 0, 0), .06, 16), plate(arcpts(.95, 0, 340, 14), .1, "g_warm", (0, -20.75, 18.2), (90, 0, 0), 0)
    plank(0, -17, 13.05, 17, 5, .2, WALLD), lamp(0, -17.6, 10.6, 1.5, 2.5, low=True)
    # The door: bronze leaves folded back, a lit arch above it
    mint_edge(F-.15)
    r = 7.05
    arch_ring(0, 8.7, r-.4, 3.5, 1.05, F+.05, .8, 11)
    for s in sides2:
        for i in range(5):
            front_box(s*7.2, F-.35, .9+i*1.6, 1.1, .8, 1.52, (TOMBL, TOMB)[i % 2])
    plate([(-6.6, 9.1), (6.6, 9.1)]+[(6.6*cos(t), 9.1+3*sin(t)) for t in np.linspace(.12, pi-.12, 11)], .3, BRONZE, (0, F+.02, 0), (90, 0, 0), 0)
    for i in range(1, 6):
        t = pi*i/6
        sweep([(1.6*cos(t), F-.4, 9.2+.7*sin(t)), (6.4*cos(t), F-.4, 9.2+2.8*sin(t))], .12, "gbronzeG:bronzework", 5)
    plate([(1.7*cos(t), 9.1+1*sin(t)) for t in np.linspace(0, pi, 8)], .14, "g_warm", (0, F-.3, 0), (90, 0, 0), 0)
    for s in sides2:
        with at((s*3.45, F-.3, 0), (0, 0, s*9), (s, 1, 1)):
            box((1.6, -.1, 4.4), (3.1, .36, 8.5), BRONZE, .08, seg=1)
            for z, h in ((2.2, 3), (6.2, 4)):
                box((1.6, -.32, z), (2.3, .16, h), BRONZE, .06, seg=1)
            torus((2.6, -.52, 4.2), .42, .1, "brass:bronzework", (90, 0, 0), n=12, k=5), ico((2.6, -.42, 4.65), .2, "brass:bronzework", 1)
    box((0, -16.9, .1), (16.4, 6, .5), TOMBL, .1, seg=1), box((0, -20.7, .02), (17.6, 2.4, .34), TOMB, .1, seg=1)
    # Foot
    for x, y, q in ((-19.4, -16.6, 1.4), (19.6, -16.4, 1.2), (-20.4, 8, 1), (20.4, 12, 1)):
        rock(x, y, q, tris=60)
    for x, y, h, n in ((-16.4, -16.6, 3, 9), (16.6, -16.8, 3, 9), (-20.2, 3, 3, 7), (20.2, 5, 3, 7)):
        grass(x*.975, y, h*1.2, n, .9)
    heather(-16.4, -18.2, 4, 13, 2.4, k=2.4), heather(16.6, -18.2, 4, 13, 2.4, k=2.4)
    fallen_leaves(((-4, -20, .3), (5, -21, .2), (2, -17, .35), (-16, -20.4), (17.4, -19.6)), .7)


def shed():
    """The keeper leaves the light on. Nobody has met the keeper."""
    rnd.seed(22)
    H, RISE, f = 17, 8.9, -14
    walls(H, WOODD, WOODD)
    old = (WOOD, WOODD, WOOD, WOOD)
    slope = lambda x: H+.4+RISE*(1-abs(x)/19)
    clad(-19.1, -3.7, 0, 0, f, old, 1.95, top=slope), clad(-3.7, 3.7, 9.4, 0, f, old, 1.85, top=slope)
    clad(3.7, 7.6, 0, 0, f, old, 1.95, top=slope), clad(7.6, 13.6, 0, 5.4, f, old, 2), clad(7.6, 13.6, 11.2, 0, f, old, 2, top=slope), clad(13.6, 19.1, 0, 0, f, old, 1.85, top=slope)
    with at((0, 5.05, 0)):
        clad(-19, 19, 0, 0, 14.1, old, 2.3, face=1, top=slope)
    for s in sides2:
        with at((s*19.05, 2.5, 0), (0, 0, 90*s)):
            clad(-16.4, 16.4, 0, H, 0, old, 2.2)
            pane(5*s, -.5, 8.4, 4.6, 4.6, WOODD)
            plank(0, -.5, 16.2, 33, .5, .9, WOODD)
    for x in (-19, 19):
        for y in (f-.4, 19.3):
            plank(x, y, H/2, 1.1, 1.1, H, WOODD, .1)
            hewn((x, y, .5), (3, 3, 1.9), TOMBD, 70, 26, 2, .12, .8, chips=1, seed=int(x+y))
    plank(0, f-.55, H-.2, 39, .9, 1.1, WOODD, .1), plank(0, f-.5, H+RISE*.62, .9, .8, RISE*.7, WOODD, .1)
    # The door stands open, with a lit window in it
    mint_edge(f-.3)
    for s in sides2:
        plank(s*3.75, f-.55, 4.7, .8, .8, 9.6, WOODD, .08)
    plank(0, f-.55, 9.5, 8.6, .8, 1, WOODD, .08)
    pane(10.6, f-.25, 8.3, 5.6, 5.2, WOODL)
    with at((4.2, f-.8, 0), (0, 0, -16)):
        clad(0, 5.6, .3, 8.8, 0, (WOODL, WOOD), 1.4, .35)
        for z in (1.6, 4.6, 8):
            plank(2.8, -.5, z, 5.4, .2, .6, WOODD, .04)
        torus((5, -.6, 4.7), .3, .07, IRON, (90, 0, 0), n=8, k=4)
    plank(0, f-1.7, .1, 8.4, 2.6, .5, WOODL, .1)
    # Shelves, seen through the door
    for z in (4.4, 7.6):
        plank(0, 17.5, z, 9, 1, .3, WOODL)
        for i in range(3):
            x = -2.6+i*2.4+(z % 1)
            lathe([(.45, z+.15), (.7, z+1.2), (.8, z+1.25), (.8, z+1.5), (.55, z+1.5)], "gpot:ceramic", (x, 17.45, 0), n=8)
    # Roof
    with at((0, 2.5, H+.5)):
        roof(38, 34.4, RISE, 1.75, 7, 11, 1.6, .95)
    with at((0, 0, H+.5)):
        gable_trim(38, RISE, 1.75, f-2.4, WOOD, 1.1, .6), gable_trim(38, RISE, 1.75, 21.1, WOOD, 1.1, .6)
    # In front
    with at((-12, f-3, 0), (0, 0, -84), (.92, .98, 1)):
        barrow()
    with at((-15.6, f-1.9, 8.8)):
        lamp(0, 0, 0, 2.4, 4), sweep([(0, 0, 3.9), (0, 0, 4.6), (0, 1.6, 4.8)], .12, IRON, 5), plank(0, 1.2, 4.6, .8, .4, 1.8, IRON, .05)
    shovel(12.6, f-1.9, 7.6, (-9, 3, 0)), can(16.2, f-3.4, 1.35, 15)
    creeper([(18.6, f-1.3, .5), (17.6, f-1.2, 5), (18.4, f-1.2, 10), (17.4, f-1.2, 15.4)], 30, 1.35, wide=1.2)
    creeper([(19.7, -9, .5), (19.6, -7.4, 6), (19.6, -9.4, 12), (19.6, -7, 15.6)], 34, 1.4, (1, 0, 0), 1.7)
    for x, y, h, n in ((-18.6, f-2.8, 3, 9), (19, f-2.6, 3, 9), (-19.8, 4, 2.8, 6), (19.8, 8, 2.8, 6)):
        grass(x*.975, y, h*1.2, n, .9)
    rock(-18, f-3.2, 1, tris=60), rock(19.6, f-4, .9, tris=60)
    fallen_leaves(((-6, f-4), (3, f-5), (9, f-4.4), (13.8, f-5.2), (-17, f-5), (1, f-2, .4)), .75)


ALL = {"Chapel": chapel, "Mausoleum": mausoleum, "KeepersShed": shed}

if __name__ == "__main__":
    kit.shade = shade
    kit.run(ALL)

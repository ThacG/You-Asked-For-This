"""Closed rows of houses for the edge of the town, in the style of the houses of assets/previews/Concept_City_Models1.png. Nobody gets in and nobody gets past."""
import os
import sys

sys.path[:0] = [os.path.dirname(os.path.abspath(__file__))]
from town import *

D, CY = 13, .9


def house(x, w, H, m, roof, trim=STONE, sash=TIMBERD, cols=2, awn=None, ground="shop", low=0., rows=None, paint="tblue:coat", seed=1, corner=True):
    """One simple house of a row: x its middle, w its width, low where its wall begins above a tunnel."""
    rnd.seed(seed)
    with at((x, 0, 0)):
        box((0, CY, (low+H)/2-.2*(low == 0)), (w, D, H-low+.4*(low == 0)), m, 0, seg=1)
        step = 9.4
        z0 = 14.6 if not low else low+3.4
        n = rows or max(1, int((H-z0+1.4)//step))
        gap = (H-z0)/n
        for s in (0, 2):
            with wall(s, w, D, CY):
                for i in range(n):
                    for k in range(cols):
                        xx = (k-(cols-1)/2)*(w-1)/cols
                        lit = GLOW if (k*2+i*3+seed+s) % 4 else "tglass:ceramic"
                        window(xx, z0+i*gap, 3.9, 5.6, trim, sash, lit=lit, head=.8, soft=.1 if s == 0 else 0, plain=s == 2)
                        if s == 0 and lit == GLOW and (i+k+seed) % 3 == 0:
                            flower_box(xx, z0+i*gap-1.3, 4.2)
        if corner:
            corners(w-.5, D, low+.1, H, trim, CY, 2.9, 2, 1.3, .22, ((-1, -1), (1, -1)))
        if not low:
            band(w-.2, D, -.3, 1.9, .28, STONEB, CY, 0), band(w-.2, D, 12.4, .8, .36, trim, CY, .1)
            with wall(0, w, D, CY):
                if ground == "shop":                        # shut for the night, the shutter is down
                    a = w/2-2.4
                    box((0, -.3, 10.9), (2*a+.8, .9, 2), paint, .1, seg=1), box((0, -.78, 10.9), (2*a-1, .12, 1.1), "tcream:coat", 0, seg=1)
                    for xx in (-a, a-5.2, a):
                        box((xx, -.25, 5), (.7, .8, 9.8), paint, .06, seg=1)
                    for i in range(9):
                        box((-2.6, -.12, 1.4+i*.95), (2*a-5.6, .3, .88), "tironL:ironwork", 0, (-12, 0, 0), seg=1)
                    with at((a-2.6, 0, .2)):
                        panel_door(0, 0, 4.4, 9, paint)
                    if awn:
                        awning(-a-.3, a+.3, 12.2, awn, -.2, 2.2, 1.9, 9)
                else:
                    with at((-w/4+.5, 0, .5)):
                        panel_door(0, 0, 4.8, 8.6, "tblack:coat")
                        for s in sides2:
                            box((s*2.9, -.25, 4.6), (1, .9, 9.2), trim, .1, seg=1)
                        box((0, -.4, 9.7), (7.2, 1.3, 1), trim, .12, seg=1), box((0, -.8, -.1), (7, 1.6, .6), trim, .08, seg=1)
                    with at((2.9, 0, 7)):
                        wall_lamp(-w/4+1.4, 0, k=.9)
                    window(w/4, 3.6, 4.2, 5.8, trim, sash)
        if roof == "mansard":
            band(w-.4, D, H, .9, .55, trim, CY, .12)
            frustum(w, D+.6, H+.9, H+7.4, 2.2, SLATE, CY, 3)
            for xx in ((-w/4, w/4) if w > 16 else (0,)):
                dormer(xx, CY-D/2-.1, H+1, 4.4, 5.2, depth=4.4)
            chimney(-w/2+3.2, CY+2, H+5, 4, 2.8, 4.4)
        elif roof == "gable":                               # the ridge runs along the street
            band(w-.4, D, H, .8, .5, trim, CY, .1)
            top = H+7.4
            for s in sides2:
                yy = CY+s*(D/2+.7)
                a, b = [(-w/2, yy, H+.7), (w/2, yy, H+.7)], [(-w/2, CY, top), (w/2, CY, top)]
                one([a, b] if s < 0 else [a[::-1], b[::-1]], SLATE)
                with at((s*(w/2-.02), 0, 0)):
                    t = [(0, CY-D/2-.6, H+.7), (0, CY+D/2+.6, H+.7), (0, CY, top)]
                    one([[t[0], t[1]], [t[2], t[2]]] if s > 0 else [[t[1], t[0]], [t[2], t[2]]], m)
            bar((-w/2, CY, top+.05), (w/2, CY, top+.05), .5, LEAD)
            dormer(0, CY-D/2+.4, H+.8, 4.6, 5.4, depth=5)
            chimney(w/2-3, CY+1, H+3.6, 3.6, 2.8, 5.6, pots=2)
        else:                                               # flat, with a heavy cornice
            cornice(w-.6, D, H-.6, roof, CY, .6, 2.4, 2.1, sides=(0,))
            one([[(-w/2, CY-D/2, H+1.82), (w/2, CY-D/2, H+1.82)], [(-w/2, CY+D/2, H+1.82), (w/2, CY+D/2, H+1.82)]], "tironL:concrete")
            box((w/4, CY+2, H+2.7), (4, 3.4, 2), IRONL, .1, seg=1)


def row_a():
    house(-19.85, 19.7, 33, BRICK, "mansard", awn=("tred:cloth2", "tcream:cloth2"), paint=RED, seed=1)
    house(0, 20, 43.6, BRICKD, STONE, ground="door", sash="tblack:paintwood", cols=2, seed=2)
    house(19.85, 19.7, 33.6, PLASTER, "gable", awn=("tblue:cloth2", "tcream:cloth2"), paint="tblue:coat", seed=3)
    with wall(0, 20, D, CY):
        for x, z, w, h in ((13.2, 20, 2.2, 4), (26.4, 30, 2.6, 3)):
            brick_patch(x, z, w, h)


def row_b():
    """The cars come out of here. Where they go in is somebody else's department."""
    T, TH = 14, 16                                          # the tunnel, 14 wide and 16 high
    house(-20.35, 18.7, 31.6, BROWN, "tcorn:coat", trim="tbrownS:sett", ground="door", seed=4)
    house(20.35, 18.7, 34, BRICK, "mansard", awn=("taqua:cloth2", "tcream:cloth2"), paint="taquaD:coat", seed=5)
    # the house over the road
    W = 22
    house(0, W, 40.8, "tstoneL:oldplaster", "tcorn:coat", cols=3, low=TH+3.6, rows=2, seed=6, corner=False)
    y0, y1 = CY-D/2, CY+D/2
    r = 5.2                                                 # rounded shoulders of the opening
    hole = [(T/2, 0), (T/2, TH-r)]+arcpts(r, 0, 90, 5, (T/2-r, TH-r))+arcpts(r, 90, 180, 5, (-T/2+r, TH-r))+[(-T/2, TH-r), (-T/2, 0)]
    for y, f in ((y0, -1), (y1, 1)):                        # the walls around it
        for s in sides2:
            mine = [p for p in hole if p[0]*s >= 0]
            mine = mine if s > 0 else mine[::-1]            # from the ground up to the middle
            pts = [(s*W/2, 0)]+mine+[(0, TH), (0, TH+4), (s*W/2, TH+4)]
            keep = [p for i, p in enumerate(pts) if i == 0 or (Vector(p)-Vector(pts[i-1])).length > 1e-3]
            plate(keep, .6, "tstoneL:oldplaster", (0, y+(0 if f > 0 else .6), 0), (90, 0, 0), 0)
    for a, b in zip(hole, hole[1:]):
        one([[(a[0], y0, a[1]), (b[0], y0, b[1])], [(a[0], y1, a[1]), (b[0], y1, b[1])]], "tbrickD:bricks")
    for x in (-1, 1):                                       # hidden sides, so that nothing is open from above
        one([[(x*W/2, y0, 0), (x*W/2, y1, 0)], [(x*W/2, y0, TH+4), (x*W/2, y1, TH+4)]] if x > 0 else [[(x*W/2, y1, 0), (x*W/2, y0, 0)], [(x*W/2, y1, TH+4), (x*W/2, y0, TH+4)]], "tstoneL:oldplaster")
    for f in (0, 2):
        with wall(f, W, D, CY):
            for s in sides2:
                for i in range(5):
                    h = (TH-r)/5
                    box((s*(T/2+.75), -.2, (i+.5)*h), (1.5+(.5 if i % 2 else 0), 1, h-.08), (STONE, STONEB)[i % 2], .14 if f == 0 else 0, seg=1)
                for i in range(5):
                    a = 9+18*i
                    with at((s*(T/2-r+(r+.75)*cos(rad(a))), -.22, TH-r+(r+.75)*sin(rad(a))), (0, s*(90-a), 0)):
                        box((0, 0, 0), (1.75, 1.05, 1.5), (STONEB, STONE)[i % 2], .14 if f == 0 else 0, seg=1)
            for x in (-.95, .95):
                box((x, -.25, TH+.75), (1.8, 1.1, 1.5), STONE, .14 if f == 0 else 0, seg=1)
            box((0, -.35, TH+.95), (1.5, 1.5, 2.3), STONEC, .16 if f == 0 else 0, seg=1)
            for i in range(9):                              # yellow and black, so that everybody sees how high it is
                box((-4.4+i*1.1, -.32, TH+2.75), (1.04, .5, .8), ("ttaxi:coat", "tblack:coat")[i % 2], 0, seg=1)
    box((0, CY, TH+3.6), (W+.5, D+.7, .7), STONE, .1, seg=1)
    with wall(0, W, D, CY):
        for s in sides2:
            with at((s*9.3, 0, 10.5)):
                wall_lamp(0, 0, k=1.3)
            box((s*9.7, -.35, .7), (2.1, 1.3, 1.4), STONED, .14, seg=1)
    for y in (y0+3.4, y1-3.4):                              # lamps in the tunnel
        box((0, y, TH-.16), (5, .8, .3), GLOW, 0, seg=1)


MODELS = {"TownEdgeA": row_a, "TownEdgeB": row_b}

if __name__ == "__main__":
    run(MODELS)

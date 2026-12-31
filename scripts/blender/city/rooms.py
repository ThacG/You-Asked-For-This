"""The houses one can go into, and the cinema, after assets/previews/Concept_City_Models1.png."""
import os
import sys

sys.path[:0] = [os.path.dirname(os.path.abspath(__file__))]
from town import *

SEAT = "tred:leather"


def rounded(w, d, r, cy=0., n=4, out=0.):
    """A rounded rectangle that starts in the middle of the front and runs to the right."""
    w, d, r = w+2*out, d+2*out, r+out
    pts = [(0, -d/2)]
    for sx, sy, a in ((1, -1, -90), (1, 1, 0), (-1, 1, 90), (-1, -1, 180)):
        pts += arcpts(r, a, a+90, n, (sx*(w/2-r), sy*(d/2-r)))
    return [(x, y+cy) for x, y in pts]


def ribbon(pts, z0, z1, thick, m, gap=None, inner=True):
    """A band that follows the wall all around. gap: (x0, x1) stays open at the front for the door."""
    if gap:
        front = pts[0][1]
        pts = [(gap[1], front)]+[p for p in pts[1:]]+[(gap[0], front)]
        rows = pts
    else:
        rows = pts+[pts[0]]
    def lane(k):
        out = []
        for i, p in enumerate(rows):
            a, b = rows[max(i-1, 0)], rows[min(i+1, len(rows)-1)]
            if not gap and i in (0, len(rows)-1):
                a, b = rows[-2], rows[1]
            t = Vector((b[0]-a[0], b[1]-a[1])).normalized()
            out.append((p[0]-t.y*k, p[1]+t.x*k))
        return out
    o, q = lane(0), lane(thick)
    up = lambda line, z: [(x, y, z) for x, y in line]
    one([up(o, z0), up(o, z1)], m, 50)
    if inner:
        one([up(q, z1), up(q, z0)], m, 50)
    one([up(o, z1), up(q, z1)], m, 20), one([up(q, z0), up(o, z0)], m, 20)
    if gap:
        for i, s in ((0, 1), (-1, -1)):
            e = [(*o[i], z0), (*q[i], z0)], [(*o[i], z1), (*q[i], z1)]
            one([r[::-1] for r in e] if s > 0 else list(e), m)


def bench(x, y, z, w, turn, back=True):
    """A red padded bench of a booth."""
    with at((x, y, z), (0, 0, turn)):
        box((0, 0, .6), (w, 1.7, 1.2), "tcream:coat", 0, seg=1), box((0, 0, 1.5), (w, 1.9, .7), SEAT, .18, seg=1)
        for i in range(3):
            box((-w/2+(i+.5)*w/3, .8, 2.9), (w/3-.03, .6, 2.6), SEAT, .16, seg=1)


def lamp(x, y, z, top, r=.75):
    cyl((x, y, (z+top)/2), .06, top-z, IRON, b=0, n=5)
    lathe([(.2, .75), (.45, .5), (.45, .35)], CHROME, (x, y, z), n=8)
    ico((x, y, z), r, GLOW, 1)


def diner():
    """The coffee is free. Leaving is not."""
    rnd.seed(2)
    W, DD, R, cy = 32, 19.2, 4.2, 1.6
    P = rounded(W, DD, R, cy)
    ring_ = lambda out: rounded(W, DD, R, cy, 4, out)
    dx, dw = 7.6, 5
    gap = (dx-dw/2-.4, dx+dw/2+.4)
    # step and floor
    plate(ring_(.7), .45, STONEB, b=.12, seg=1)
    for i in range(8):
        for j in range(5):
            x, y = (i-3.5)*3.9, cy+(j-2)*3.9
            quad_floor(x, y, 3.9, .47, "tcream:ceramic" if (i+j) % 2 else "tred:ceramic")
    # walls from below
    ribbon(ring_(.1), .4, 2.3, .5, "tblack:ceramic", gap)
    line = ring_(.13)
    walk(line, 1.0, lambda i, x, y, a: check(i, x, y, a), gap)
    ribbon(ring_(.35), 2.3, 2.6, .8, CHROME, gap)
    ribbon(ring_(.12), 2.6, 4.2, .55, RED, gap)
    ribbon(ring_(.4), 4.2, 4.6, 1.1, CHROME, gap)
    ribbon(P, 4.6, 10.1, .16, "glass", gap, inner=False)
    ribbon(ring_(.3), 10.1, 10.6, .8, CHROME)
    ribbon(ring_(.15), 10.6, 13.2, .7, RED)
    for z, m, o in ((11.1, "g_red", .34), (11.75, GLOW, .3), (12.4, "g_red", .34)):
        ribbon(ring_(o), z, z+.24, .3, m, inner=False)
    # posts between the windows
    posts = [(x, -DD/2+cy) for x in (-12.1, -7.2, -2.4, 2.3)]+[(12.2, -DD/2+cy)]+[(s*W/2, y+cy) for s in sides2 for y in (-6, 0, 6)]+[(x, DD/2+cy) for x in (-12.1, -4, 4, 12.1)]
    for x, y in posts:
        side = abs(abs(x)-W/2) < .1
        plank(x, y, 7.35, .8 if side else .55, .55 if side else .8, 5.6, CHROME)
    for sx in sides2:
        for sy in sides2:
            plank(sx*(W/2-R*.3), cy+sy*(DD/2-R*.3), 7.35, .5, .5, 5.6, CHROME, 0, (0, 0, 45))
    # the back is closed
    box((0, cy+DD/2-.35, 7.35), (W-2*R, .5, 5.6), "tcream:tiles", 0, seg=1)
    # roof out of polished sheet, with ribs over both ends
    prof = [(.35, 13.2), (.85, 13.35), (1, 13.9), (.85, 14.5), (.3, 15), (-.3, 15.2), (-.8, 15), (-.9, 14)]
    rows = [[(x, y, z) for x, y in ring_(o)+[ring_(o)[0]]] for o, z in prof]
    one(rows, CHROME, 50)
    hole = [(-10, 5.4), (1.2, 5.4), (1.2, 10.2), (-10, 10.2)]     # the stairs come up here. It has to stay inside the floor, or the floor closes it.
    holed(ring_(-.88), hole, 14, "twoodL:planks"), holed(ring_(-.3), hole, 13.1, "tcream:coat", False)
    for (x0, a), (x1, b) in zip(hole, hole[1:]+hole[:1]):
        one([[(x0, a, 13.1), (x1, b, 13.1)], [(x0, a, 14), (x1, b, 14)]][::-1], CHROME)
    for s in sides2:
        for i, (x, r) in enumerate(((14.6, .8), (13, .95), (11.3, 1.05))):
            y0, y1 = -DD/2+cy-.75, DD/2+cy+.4
            sweep([(s*x, y0+.2, 12.9), (s*x, y0-.2, 13.6), (s*x, y0+.1, 14.6), (s*x, y0+1.4, 15.3), (s*x, y1-1.6, 15.3), (s*x, y1-.3, 14.6), (s*x, y1, 13.4)], [r*.8, r*.9, r, r, r, r, r*.8], CHROME, 7, angle=70)
    # the terrace on the roof: a rail around it and around the stairs, two tables under umbrellas, the machine in a corner
    line = ring_(-.55)
    for z in (16.3, 17.3):
        sweep([(x, y, z) for x, y in line+line[:1]], .11, CHROME, 4, caps=False)
    for i, (x, y) in enumerate(line):
        if i % 2 == 0:
            plank(x, y, 16.2, .22, .22, 2.4, CHROME)
    for x in (-7.4, 0, 7.4):
        plank(x, cy+DD/2-.55, 16.2, .22, .22, 2.4, CHROME)
    for z in (15.6, 17.2):
        bar((-8, 5.3, z), (1.3, 5.3, z), .2, CHROME), bar((1.3, 5.3, z), (1.3, 10.4, z), .2, CHROME)
    for x, y in ((-8, 5.3), (-3.4, 5.3), (1.3, 5.3)):
        plank(x, y, 15.6, .26, .26, 3.3, CHROME)
    with at((11, -3.4, 14)):
        box((0, 0, 1), (5.4, 4.2, 2), IRONL, .12, seg=1), box((0, 0, 2.05), (5.8, 4.6, .25), CHROME, 0, seg=1)
        for i in range(4):
            plank(0, -2.16, .5+i*.35, 4.6, .1, .14, IRON)
    for x, cols in ((-9.4, ("tred:cloth", "tcream:cloth")), (.6, ("taqua:cloth", "tcream:cloth"))):
        with at((x, -1.8, 14)):
            cyl((0, 0, 1.2), .2, 2.4, CHROME, b=0, n=6), cyl((0, 0, 2.5), 1.9, .25, "tcream:ceramic", b=0, n=10), cyl((0, 0, .1), 1.1, .2, CHROME, b=0, n=8)
            plank(0, 0, 5.6, .18, .18, 6.2, CHROME)
            for i in range(8):
                p, q = [(3.7*cos(rad(a_)), 3.7*sin(rad(a_)), 7.6) for a_ in (i*45, i*45+45)]
                both([[p, q], [(0, 0, 9), (0, 0, 9)]], cols[i % 2], 60, .05)
            for t in (-90, 90):
                with at((0, 0, 0), (0, 0, t)):
                    plank(0, -3, .65, .3, .3, 1.5, CHROME), cyl((0, -3, 1.45), .85, .4, SEAT, b=0, n=8)
    # the entrance with its rounded hood
    y0 = -DD/2+cy
    for s in sides2:
        box((dx+s*(dw/2+.55), y0-.5, 5.2), (1.1, 2.2, 9.5), CHROME, .16, seg=1)
        plank(dx+s*(dw/2+.55), y0-1.64, 5.4, .3, .1, 7.6, "g_red")
    hood = [(-dw/2-1.5, 0), (dw/2+1.5, 0)]+[(cos(rad(a))*(dw/2+1.5), .7+sin(rad(a))*2.1) for a in range(0, 181, 20)]
    plate(hood, 3.4, CHROME, (dx, y0+1, 9.6), (90, 0, 0), .16, 1)
    plate([(x*.8, z*.75+.3) for x, z in hood], .1, RED, (dx, y0-2.42, 9.7), (90, 0, 0), 0)
    box((dx, y0-1.2, .2), (dw+2.6, 2.8, .4), STONE, .1, seg=1)
    with at((dx+dw/2, y0+1.1, .5), (0, 0, 78)):                      # the door stands open
        with at((-dw/2, 0, 0)):
            box((0, 0, 4.4), (dw-.3, .3, 8.6), RED, .06, seg=1)
            for f in sides2:
                one([[(-f*-1.4, f*.17, 3.6), (-f*1.4, f*.17, 3.6)], [(-f*-1.4, f*.17, 7.8), (-f*1.4, f*.17, 7.8)]], "tcurtain:ceramic") if f > 0 else quad(-1.4, 1.4, 3.6, 7.8, -.17, "tcurtain:ceramic")
                plank(-1.6, f*.3, 4.4, .2, .3, 2, CHROME)
    for x in (dx-5.2, dx+6.4):
        pot_plant(x, y0-1.55, .95, 3.9, .1)
    # inside: counter, stools, booths, lamps, and the stairs to the terrace along the back
    c = 3  # its front stays behind 2.1, because the middle of the room is where the planner looks for the way in
    box((-2, c, 2.1), (18, 1.2, 3.3), RED, .08, seg=1), box((-2, c, 3.95), (18.8, 1.8, .4), "tcream:ceramic", .1, seg=1)
    for z in (1.2, 2.9):
        plank(-2, c-.66, z, 18.1, .14, .25, CHROME)
    for i in range(5):
        x = -9.6+i*3.8
        cyl((x, c-1.9, 1.3), .18, 1.7, CHROME, b=0, n=6), cyl((x, c-1.9, .55), .7, .2, CHROME, b=0, n=9), cyl((x, c-1.9, 2.3), .85, .55, SEAT, b=0, n=10)
    box((-2, 4.6, 2.1), (18.8, 1.5, 3.4), CHROME, .08, seg=1)
    for i, x in enumerate((-9, -4, 1.5)):
        if i % 2:
            box((x, 4.6, 4.8), (2.4, 1.3, 2), CHROME, .12, seg=1), quad(x-.8, x+.8, 4.6, 5.4, 3.92, "g_red")
        else:
            for k in range(3):
                lathe([(.35, 3.8), (.42, 4.4), (.2, 4.8), (.2, 5.1), (0, 5.15)], ("tcream:ceramic", "tred:ceramic", "tbreadD:ceramic")[k], (x-1+k, 4.6, 0), n=7)
    ROOMS.append((-10.1, 8.1, 5.3, 10.5, .3, 14.1))
    stairs(8, -10, 5.4, 10.2, .45, 14, 13, "tcream:ceramic", RED, CHROME)
    one([[(-10, 5.4, .45), (-10, 10.2, .45)], [(-10, 5.4, 13.1), (-10, 10.2, 13.1)]], RED)
    for t in (0, .33, .66, .93):
        plank(8-18*t, 5.5, .45+13.55*t+1.7, .22, .22, 3.4, CHROME)
    bar((8, 5.5, 3.8), (-8.8, 5.5, 16.45), .24, CHROME)
    quad(9.4, 14.4, 5.4, 9.8, cy+DD/2-.66, GLOW)
    for x in (-13.2, -7.2, -1.2):
        bench(x-.0, y0+2.9, .47, 3.8, 90), bench(x+4.4, y0+2.9, .47, 3.8, -90) if x < -2 else None
        if x < -2:
            box((x+2.2, y0+2.7, 3.1), (2.2, 3.6, .25), "tcream:ceramic", .08, seg=1), cyl((x+2.2, y0+2.7, 1.8), .2, 2.6, CHROME, b=0, n=6)
            lamp(x+2.2, y0+3, 8.7, 13.1)
    bench(13.8, .6, .47, 4.6, -90)
    for x in (-8, -1, 5):
        lamp(x, c-.4, 9, 13.1)
    for y in (cy-3.6, cy+1.6):                         # light under the ceiling
        plank(0, y, 12.95, 24, 1.6, .3, GLOW)
    box((12.6, y0+2.4, 1.7), (2, 2, 2.4), "tcream:coat", .1, seg=1)


def quad_floor(x, y, s, z, m):
    one([[(x-s/2, y-s/2, z), (x+s/2, y-s/2, z)], [(x-s/2, y+s/2, z), (x+s/2, y+s/2, z)]], m)


def walk(line, step, put, gap=None):
    """Calls put(i, x, y, angle) in even steps along a closed line."""
    pts = [Vector((x, y)) for x, y in line+[line[0]]]
    i, left = 0, step/2
    for a, b in zip(pts, pts[1:]):
        l = (b-a).length
        if l < 1e-6:
            continue
        t = left
        while t < l:
            p = a+(b-a)*(t/l)
            if not (gap and p.y < -8 and gap[0]-.3 < p.x < gap[1]+.3):
                put(i, p.x, p.y, atan2(b.y-a.y, b.x-a.x))
            i += 1
            t += step
        left = t-l


def check(i, x, y, a):
    """Two rows of white squares on the black band."""
    if y > 11:
        return
    with at((x, y, 0), (0, 0, degrees(a))):
        z = .45 if i % 2 else 1.35
        quad(-.5, .5, z, z+.9, -.03, "tcream:ceramic")


def washer(x, y, z=0., turn=0, k=1.):
    """A washing machine for a launderette, its round door looks to the front."""
    with at((x, y, z), (0, 0, turn), k):
        box((0, 0, 2.2), (3.5, 3, 4.4), "twhite:coat", .14, seg=1)
        box((0, -1.55, 3.95), (3.1, .12, .6), "taqua:coat", 0, seg=1)
        with at((0, -1.5, 2.1), (90, 0, 0)):
            lathe([(1.02, .36), (1.12, .42), (1.32, .34), (1.36, 0)], CHROME, n=10)
            lathe([(0, .16), (.62, .2), (1.04, .34)], "tglassL:ceramic", n=10)
        for i in range(2):
            ico((-1.1+i*.55, -1.64, 3.95), .14, "tred:plastic" if i else "tcream:plastic", 0)
        box((1, -1.62, 3.95), (.7, .1, .34), "tblack:ceramic", 0, seg=1)


def flat_upstairs(W, D, CY):
    """Somebody lives over the machines: a bed, a sofa, a rug, a table with a lamp. The floor is at 14, the ceiling at 22.6."""
    x, y0, y1 = W/2-.8, CY-D/2+.8, CY+D/2-.8
    ROOMS.append((-x-.05, x+.05, y0-.05, y1+.05, 13.9, 22.7))
    for s in sides2:
        box((s*(W/2-.4), CY, 18.1), (.8, D, 9.4), PLASTER, 0, seg=1)
        box((0, CY+s*(D/2-.4), 18.1), (W-1.6, .8, 9.4), PLASTER, 0, seg=1)
    m = "twarm:plaster"
    for a, b in (((-x, y1), (x, y1)), ((x, y1), (x, y0)), ((x, y0), (-x, y0)), ((-x, y0), (-x, y1))):
        a, b = Vector((*a, 0)), Vector((*b, 0))
        o = Vector((-(b-a).y, (b-a).x, 0)).normalized()*-.02
        rows = [[a+o+Vector((0, 0, z)), b+o+Vector((0, 0, z))] for z in (14, 15.2, 22.6)]
        one(rows[:2], "taquaD:coat"), one(rows[1:], m)
    one([[(-x, y1, 22.6), (x, y1, 22.6)], [(-x, y0, 22.6), (x, y0, 22.6)]], "tcream:plaster")
    for wx in (-11, 0, 11):                                 # the windows from inside, with their frames
        one([[(wx+2, y0+.05, 16.6), (wx-2, y0+.05, 16.6)], [(wx+2, y0+.05, 21.4), (wx-2, y0+.05, 21.4)]], GLOW)
        plank(wx, y0+.12, 19, .25, .2, 4.8, TIMBERD), plank(wx, y0+.12, 16.5, 4.8, .3, .3, TIMBERD), plank(wx, y0+.12, 21.5, 4.8, .3, .3, TIMBERD)
    for z in (15.6, 17.2):                                  # the rail around the stairs
        bar((-5, 5, z), (3.7, 5, z), .22, TIMBERD), bar((3.7, 5, z), (3.7, y1, z), .22, TIMBERD)
    for px in (-5, -.6, 3.7):
        plank(px, 5, 15.6, .28, .28, 3.3, TIMBERD)
    one([[(-7, -4.4, 14.04), (5, -4.4, 14.04)], [(-7, 2.6, 14.04), (5, 2.6, 14.04)]], "tred:cloth")
    with at((-13.6, -3.4, 14)):                             # the bed
        box((0, 0, .9), (4.6, 7, 1), TIMBER, 0, seg=1), box((0, .1, 1.7), (4.3, 6.6, .8), "tcream:cloth", 0, seg=1), box((0, 1.2, 1.85), (4.5, 4.6, .8), "taqua:cloth", .12, seg=1)
        plank(0, -3.4, 1.9, 4.8, .4, 3.6, TIMBERD), box((0, -2.3, 2.3), (3, 1.3, .6), "tcream:cloth", 0, seg=1)
    with at((14.4, -1.5, 14)):                              # the sofa
        box((0, 0, 1.1), (3, 7, 1.4), "tpink:cloth", 0, seg=1), box((1.2, 0, 2.4), (.9, 7, 2.6), "tpink:cloth", .12, seg=1)
        for s in sides2:
            box((0, s*3.2, 1.6), (3, .8, 2), "tpink:cloth", 0, seg=1)
    with at((13.4, 8, 14)):                                 # a chest of drawers with a lamp
        box((0, .6, 1.7), (5, 2, 3.4), TIMBER, 0, seg=1)
        for i in range(3):
            plank(0, -.42, .7+i*1, 4.4, .1, .8, TIMBERD)
        plank(-1.2, .6, 4, .3, .3, 1.4, CHROME), lathe([(0, 4.5), (1, 4.4), (.6, 5.8), (0, 5.8)], GLOW, (-1.2, .6, 0), n=6)


def launderette():
    """Everything comes out clean, also the footprints of whoever followed you."""
    import houses
    rnd.seed(6)
    W, D, CY, H = 34.4, 19, 1.7, 37.6
    y0 = CY-D/2
    trim, paint, paintd = STONE, "taquaD:coat", "taqua:coat"
    # walls around a hollow ground floor, 13 high
    box((0, CY, (22.8+H)/2), (W, D, H-22.8), PLASTER, 0, seg=1)
    flat_upstairs(W, D, CY)
    box((0, CY, .2), (W, D, .4), "ttile:tiles", 0, seg=1)
    for s in sides2:
        box((s*(W/2-.4), CY, 6.8), (.8, D, 13.2), PLASTER, 0, seg=1)
        box((s*(W/2-.84), CY, 6.8), (.1, D-.8, 13.2), "ttile:tiles", 0, seg=1)
        box((s*(W/2-1.1), y0+.5, 6.8), (2.2, 1, 13.2), PLASTER, 0, seg=1)
    box((0, CY+D/2-.4, 6.8), (W-1.6, .8, 13.2), PLASTER, 0, seg=1)
    box((0, CY+D/2-.86, 6.8), (W-1.6, .14, 13.2), "taqua:tiles", 0, seg=1)
    box((0, y0+.5, 11.6), (W-4.4, 1, 3.6), PLASTER, 0, seg=1)
    room = [(-W/2+.8, y0+.8), (W/2-.8, y0+.8), (W/2-.8, CY+D/2-.8), (-W/2+.8, CY+D/2-.8)]
    hole = [(-7, 5.1), (3.6, 5.1), (3.6, 10.4), (-7, 10.4)]
    holed(room, hole, 13.2, "tcream:plaster", False), holed(room, hole, 14, "twoodL:planks")
    for (xa, a), (xb, b) in zip(hole, hole[1:]+hole[:1]):
        one([[(xa, a, 13.2), (xb, b, 13.2)], [(xa, a, 14), (xb, b, 14)]][::-1], TIMBERD)
    band(W, D, 12.8, .8, .36, STONE, CY, .1)
    corners(W, D, .1, H, STONE, CY, 3, 2.1, 1.35, .22)
    with wall(0, W, D, CY):
        xs, dw = 14.9, 5
        box((0, -.35, 10.9), (2*xs+.6, 1, 2.2), paint, .1, seg=1), box((0, -.88, 10.9), (2*xs-1.4, .14, 1.3), paintd, .04, seg=1), box((0, -.55, 12.2), (2*xs+1.2, 1.5, .4), paintd, .1, seg=1)
        for x in (-xs, -8.8, -dw/2-.35, dw/2+.35, 8.8, xs):
            box((x, .1, 4.9), (.7 if abs(x) != 8.8 else .35, .9, 9.8), paint, .06, seg=1)
        for s in sides2:
            a, b = (dw/2+.7, xs-.3) if s > 0 else (-xs+.3, -dw/2-.7)
            box(((a+b)/2, .2, 1.1), (b-a, .7, 2.2), paint, 0, seg=1), box(((a+b)/2, -.05, 2.3), (b-a, 1.1, .3), paintd, .06, seg=1)
            for i in range(2):
                box((a+(i+.5)*(b-a)/2, -.2, 1.1), ((b-a)/2-1, .14, 1.2), paintd, .04, seg=1)
            one([[(a, .2, 2.4), (b, .2, 2.4)], [(a, .2, 9.9), (b, .2, 9.9)]], "glass")
        box((0, -.6, .2), (dw+1.6, 1.8, .4), STONE, .1, seg=1)
        with at((dw/2, 0, .4), (0, 0, 80)):                         # the open door
            with at((-dw/2, 0, 0)):
                for x in (-2.1, 2.1):
                    plank(x, 0, 4.4, .6, .3, 8.8, paint)
                for z, h in ((.9, 1.8), (8.5, .6), (4.6, .3)):
                    plank(0, 0, z, 3.8, .28, h, paint)
                plank(-1.7, 0, 4.4, .16, .8, 1.6, "tgold:metal")
        awning(-xs-.2, xs+.2, 12, ("taqua:cloth2", "tcream:cloth2"), -.6, 2.5, 2.1, 17)
        for x in (-7, 7):
            gooseneck(x, 14.6, 1.9)
        for i, z in enumerate((16.4, 23.6, 30.6)):
            for x in (-11, 0, 11):
                window(x, z, 4.2, 5.2, STONE, TIMBERD, head=.7, soft=0, blind=(None, "tcurtain:cloth", None, "tcream:cloth")[(int(x)+i) % 4])
        for x, z, w, h in ((-14.6, 20.6, 2, 5), (5.4, 29.4, 2.6, 3), (-5.4, 15, 2.6, 2), (15.2, 28, 1.4, 4)):
            brick_patch(x, z, w, h)
        pot_plant(-xs-1.4, -1.5, .9, 4.2)
    for s in (1, 3):
        with wall(s, W, D, CY):
            for i, z in enumerate((16.4, 23.6, 30.6)):
                for x in (-4.6, 4.6):
                    window(x, z, 3.6, 5, STONE, TIMBERD, lit=houses.lights(i+int(x)+s), plain=True)
            brick_patch(0, 27, 2.6, 5), brick_patch(-4.4, 7, 4, 5.4), brick_patch(6, 13, 3, 2)
    with wall(2, W, D, CY):
        for i, z in enumerate((16.4, 23.6, 30.6)):
            for k, x in enumerate((-11, 0, 11)):
                window(x, z, 3.6, 5, STONE, TIMBERD, lit=houses.lights(i*2+k), plain=True)
        brick_patch(6, 7, 6, 5)
    m = "taquaD:coat"
    cornice(W, D, H-1.3, m, CY, .5, 2.8, 2.7, sides=(0, 1, 3))
    one([[(-W/2, CY-D/2, H+1.52), (W/2, CY-D/2, H+1.52)], [(-W/2, CY+D/2, H+1.52), (W/2, CY+D/2, H+1.52)]], "tironL:concrete")
    chimney(-12, CY+2, H+1.4, 4.4, 3, 3), chimney(12.4, CY+2, H+1.4, 3.8, 3, 2.7)
    # inside: machines, a table to fold, a bench, a basket
    yb = 6.7
    for i in range(5):
        washer(-14.4+i*3.7, yb, .4)
        if i in (0, 1):
            washer(-14.4+i*3.7, yb+.1, 4.85, k=.98)
    ROOMS.append((-7.1, 11.1, 5.4, 10.5, 4.9, 14.1))
    stairs(11, -7, 5.5, 10.4, .4, 14, 13, "twoodL:planks", paintd)     # up to the flat, over the machines
    for t in (0, .33, .66, .93):
        plank(11-18*t, 5.3, .4+13.6*t+1.7, .24, .24, 3.4, paint)
    bar((11, 5.3, 3.8), (-5.8, 5.3, 16.5), .26, paint)
    for i in range(3):
        washer(-12.4+i*3.75, y0+2.8, 1.8, k=1.06)
    box((-8.7, y0+2.8, 1.1), (11.6, 3.4, 1.4), paintd, 0, seg=1)
    box((-8.7, y0+4.9, 5.2), (11.8, .4, 9.6), "twarm:plaster", 0, seg=1), quad(-14.4, -3, 5.6, 9.7, y0+4.66, GLOW), box((-8.7, y0+4.6, 5.5), (11.8, .5, .2), paintd, 0, seg=1)
    with at((7, -2, .4)):
        box((0, 0, 2.6), (8, 3, .3), "twoodL:planks", .06, seg=1)
        for x in (-3.6, 3.6):
            for y in (-1.1, 1.1):
                plank(x, y, 1.25, .3, .3, 2.5, CHROME)
        for x, w, cols in ((-2.4, 1.7, ("tcream:cloth", "tred:cloth", "taqua:cloth")), (1.2, 1.9, ("tpink:cloth", "tcream:cloth"))):
            for k, c in enumerate(cols):
                box((x, 0, 2.92+k*.34), (w, 1.7, .32), c, .1, seg=1)
    box((14.6, -2.6, 1.9), (2, 8, .4), SEAT, .12, seg=1), box((14.6, -2.6, .9), (1.5, 7, 1.6), CHROME, 0, seg=1)
    for x, y in ((2, CY-3.4),):
        lathe([(1.1, .4), (1.45, 2.1), (1.3, 2.1), (1, 1.6), (0, 1.8)], ["taqua:plastic"]*3+["tcream:cloth"], (x, y, 0), n=10)
    for x in (-8, 8):
        plank(x, CY-1, 13.2, 10, 1.4, .3, GLOW)


def cinema():
    """Tonight: a film about somebody else's working hours."""
    rnd.seed(8)
    W, F = 59, -10.4                                    # the front of the facade
    grey, stone, base = "tstoneG:sett", "tstone:sett", "tslateD:sett"
    # the hall behind
    box((0, 3.2, 15), (W-1, 22.4, 30), BRICKD, 0, seg=1)
    band(W-1, 22.4, 30, .9, .35, STONE, 3.2, .12)
    one([[(-W/2+1, -7.8, 30.95), (W/2-1, -7.8, 30.95)], [(-W/2+1, 14.2, 30.95), (W/2-1, 14.2, 30.95)]], "tironL:concrete")
    box((0, 5, 32.6), (30, 14, 4), BRICKD, 0, seg=1), box((0, 5, 34.7), (31, 15, .6), STONE, .1, seg=1)
    for x, y in ((-20, 6), (20, 3)):
        box((x, y, 32.2), (5, 4, 2.6), IRONL, .12, seg=1)
    # the stepped facade, one layer in front of the other, with rounded shoulders
    def step(x0, x1, z0, h0, h1, depth, m, r=2.):
        for s in sides2:
            pts = [(x0, z0), (x1, z0), (x1, h0)]+[(x1-r+r*cos(rad(a)) if 0 else x1-(1-cos(rad(a)))*r, h0+sin(rad(a))*(h1-h0)) for a in (30, 60, 90)]+[(x0, h1)]
            pts = [(s*x, z) for x, z in pts]
            plate(pts, depth, m, (0, F+3, 0), (90, 0, 0), .14, 1)
            rim = [(x, F+3-depth, z) for x, z in pts[2:]]+[(pts[-1][0]+s*.1, F+3-depth, pts[-1][1])]
            sweep([(rim[0][0], F+3-depth, max(z0, h0-5))]+rim, .42, stone, section=[(-.8, -.6), (.8, -.6), (.8, .6), (-.8, .6)], angle=40)
    step(22.5, 29.6, 0, 27.4, 29.4, 2.4, stone), step(15.8, 22.5, 0, 32, 34.4, 2.8, stone, 2.4), step(8.6, 15.8, 13.4, 36.6, 39, 3.1, stone, 2.6), step(0, 8.6, 13.4, 40.4, 42.6, 3.4, stone, 3)
    for s in sides2:                                    # grooves and caps, so that each step reads from far away
        for x0, x1, z, y in ((22.6, 29.7, 26.2, F+.5), (15.9, 22.6, 30.8, F+.1), (8.7, 15.9, 35.2, F-.2), (3, 8.7, 39.2, F-.5)):
            for k in (0, 1.1):
                plank(s*(x0+x1)/2, y, z-k, x1-x0-1, .5, .5, STONED)
        plate([(-2, 0), (2, 0)]+arcpts(2, 0, 180, 8, (0, 9.4)), .16, REDD, (s*26, F+.62, 13.6), (90, 0, 0), 0)
        sweep([(s*26-2.3, F+.5, 13.6), (s*26-2.3, F+.5, 23)]+[(s*26+2.3*cos(rad(a)), F+.5, 23+2.3*sin(rad(a))) for a in (150, 120, 90, 60, 30)]+[(s*26+2.3, F+.5, 23), (s*26+2.3, F+.5, 13.6)], .34, STONED, 5)
        with at((s*11.9, F-.12, 0)):
            window_arch(0, 26, 4.6, 8.4)
    # red fin with rows of light
    for w, y, z1, m in ((5.4, -1.6, 44.4, REDD), (3.7, -2.5, 45.4, RED), (1.7, -3.3, 46, RED)):
        pts = [(-w/2, 21), (w/2, 21), (w/2, z1-w/2)]+arcpts(w/2, 0, 180, 6, (0, z1-w/2))[1:-1]+[(-w/2, z1-w/2)]
        plate(pts, .9, m, (0, F+y+1.2, 0), (90, 0, 0), .1, 1)
    for x, y in ((-2.27, -1.42), (2.27, -1.42), (-1.36, -2.32), (1.36, -2.32)):
        plank(x, F+y, 33, .36, .3, 20.4, GLOW)
    # the canopy with its empty sign
    line = [(-21, F-.2), (-19.4, F-2.2), (-16.4, F-3.5), (-12.5, F-4.1), (12.5, F-4.1), (16.4, F-3.5), (19.4, F-2.2), (21, F-.2)]
    def slab_(z0, h, out, m):
        pts = [(x*(1+out/22), y-out if i not in (0, 7) else y) for i, (x, y) in enumerate(line)]
        plate(pts, h, m, (0, 0, z0), b=.08, seg=1)
    slab_(13.6, 1.3, .35, RED), slab_(14.9, 7.2, 0, "tcream:coat"), slab_(22.1, 1.5, .35, RED)
    for (a, b) in zip(line, line[1:]):                 # the glowing sheet, dark rails to hang letters on
        t = (Vector(b)-Vector(a)).normalized()
        o = Vector((t.y, -t.x))*.07
        pa, pb = Vector(a)+o+t*.12, Vector(b)+o-t*.12
        one([[(*pa, 15.2), (*pb, 15.2)], [(*pa, 21.8), (*pb, 21.8)]], GLOW)
        for z in (17.3, 19.6):
            bar((*(pa+o*.6), z), (*(pb+o*.6), z), .1, IRONL)
        bar((*(pb+o*.4+t*.12), 15), (*(pb+o*.4+t*.12), 22), .22, REDD)
    for z in (14.25, 22.85):
        far = [0]
        for a, b in zip(line, line[1:]):
            far.append(far[-1]+(Vector(b)-Vector(a)).length)
        n = 27
        for i in range(n):
            d = far[-1]*(i+.5)/n
            x, y = np.interp(d, far, [p[0] for p in line]), np.interp(d, far, [p[1] for p in line])
            ico((x*1.02, y-.42, z), .42, GLOW, 0, angle=80)
    for x in (-14, -7, 0, 7, 14):                      # lamps under the canopy
        cyl((x, F-2, 13.5), .8, .3, GLOW, b=0, n=8)
    # entrance and dark foot of the walls
    box((0, F+1.9, 6.8), (25, 3, 13.6), base, 0, seg=1)
    for s in sides2:
        box((s*21.6, F-.1, 2.4), (16, 1.6, 4.8), base, .14, seg=1), box((s*21.6, F-.2, 5), (16.4, 1.9, .5), "tironL:sett", .08, seg=1)
        with at((s*20.6, F+.3, 0)):                        # empty show cases for posters
            box((0, -.5, 9), (5.2, .9, 7), "tgold:metal", .12, seg=1), quad(-2.1, 2.1, 6, 12, -.98, GLOW)
        box((s*12.6, F-.1, 6.8), (1.6, 1.7, 13.6), base, .12, seg=1)
        for i in range(2):
            x = s*(3.1+i*5.6)
            for k in sides2:
                xx = x+k*1.27
                box((xx, F+.1, 5), (2.45, .5, 9), RED, .06, seg=1)
                quad(xx-.75, xx+.75, 4.6, 8.6, F-.18, GLOW)
                box((xx, F-.22, 2.4), (1.6, .14, 2.2), REDD, .05, seg=1)
                plank(xx-k*.95, F-.4, 5, .2, .5, 2.4, "tgold:metal")
            box((x, F, 10), (5.4, .9, 1), "tgold:metal", .08, seg=1)
        plank(s*5.9, F-.1, 5.2, .7, 1, 10.4, base)
    plank(0, F-.1, 5.2, .7, 1, 10.4, base), plank(0, F+.1, 12, 24, .6, 3.2, base)
    box((0, F-2, .25), (26, 5, .5), STONEB, .12, seg=1)
    # side walls: piers, a few small windows, an iron door
    for s in (1, 3):
        with wall(s, W-1, 22.4, 3.2):
            for x in (-10.4, -3.4, 3.6, 10.4):
                box((x, -.2, 14.8), (1.5, .8, 29.6), BRICKD, 0, seg=1)
            box((0, -.15, 1.2), (22, .5, 2.4), STONED, .08, seg=1)
            box((7, -.15, 4.5), (4.4, .4, 9), IRONL, .08, seg=1)
            for x in (-7, 0):
                window(x, 18.5, 3.6, 6, STONE, TIMBERD, plain=True)
    with wall(2, W-1, 22.4, 3.2):
        for x in (-24, -12, 0, 12, 24):
            box((x, -.2, 14.8), (1.8, .8, 29.6), BRICKD, 0, seg=1)
        for x in (-18, 18):
            window(x, 18.5, 3.6, 6, STONE, TIMBERD, lit="tglass:ceramic", plain=True)
        for x in (-7.2, -4.4):
            box((x, -.15, 4.6), (2.7, .4, 9), IRONL, .06, seg=1)


def window_arch(x, z, w, h):
    arched(x, 0, z, w, h, GLOW, STONED, .55, .45, 10)
    for k in (-.17, .17):
        plank(x+w*k, -.14, z+h*.48, .18, .2, h*.92, TIMBERD)
    for t in (.3, .6):
        plank(x, -.15, z+h*t, w, .22, .18, TIMBERD)


MODELS = {"Diner": diner, "LaunderetteHouse": launderette, "Cinema": cinema}

if __name__ == "__main__":
    run(MODELS)

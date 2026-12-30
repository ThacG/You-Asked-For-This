"""The clock tower in the middle of the round square, after assets/previews/Concept_City_Models1.png. Hands are models of their own."""
import os
import sys

sys.path[:0] = [os.path.dirname(os.path.abspath(__file__))]
from town import *

NUMERALS = ("XII", "I", "II", "III", "IIII", "V", "VI", "VII", "VIII", "IX", "X", "XI")
AXIS = 44.9                                      # height of the middle of the dials
FACE = 7.5                                      # the dials are this far from the middle


def stroke(a, b, w, y, m="tblack:ceramic"):
    a, b = Vector((a[0], 0, a[1])), Vector((b[0], 0, b[1]))
    n = Vector((b.z-a.z, 0, a.x-b.x)).normalized()*w/2
    p = [a-n, a+n, b+n, b-n]
    if (p[1]-p[0]).cross(p[2]-p[0]).y > 0:
        p = p[::-1]
    one([[(p[0].x, y, p[0].z), (p[1].x, y, p[1].z)], [(p[3].x, y, p[3].z), (p[2].x, y, p[2].z)]], m)


def dial():
    """A round face of milk glass that glows, on a wall. z 0 is its middle."""
    with at(rot=(90, 0, 0)):
        lathe([(0, .1), (4.35, .1)], GLOW, n=40)
        lathe([(4.2, 0), (4.2, .55), (4.4, .66), (4.55, .5), (4.65, .5), (4.8, .85), (5.05, .9), (5.2, .7), (5.2, -.3)], ["tbronzeD:ironwork"]*4+["tbronze:ironwork"]*4, n=40)
        lathe([(0, .5), (.42, .5), (.5, .2), (.5, .1)], "tiron:ironwork", n=12)
    for i in range(60):
        a = rad(i*6)
        s, c = sin(a), cos(a)
        stroke((3.86*s, 3.86*c), (4.12*s, 4.12*c), .3 if i % 5 == 0 else .09, -.13)
    for r in (3.8, 2.3):
        n = 26
        for i in range(n):
            a, b = 2*pi*i/n, 2*pi*(i+1)/n
            stroke((r*sin(a), r*cos(a)), (r*sin(b), r*cos(b)), .06, -.13)
    for i, word in enumerate(NUMERALS):
        a = -rad(i*30)
        wide = {"I": .36, "V": .66, "X": .66}
        x = -sum(wide[c] for c in word)/2
        def put(p, q, w):
            f = lambda v: (v[0]*cos(a)-(v[1]*1.25+3.06)*sin(a), v[0]*sin(a)+(v[1]*1.25+3.06)*cos(a))
            stroke(f(p), f(q), w, -.14)
        for c in word:
            w, m = wide[c], x+wide[c]/2
            if c == "I":
                put((m, -.48), (m, .48), .2)
            elif c == "V":
                put((m-.24, .48), (m, -.48), .23), put((m+.24, .48), (m, -.48), .12)
            else:
                put((m-.24, .48), (m+.24, -.48), .23), put((m+.24, .48), (m-.24, -.48), .12)
            x += w


def hand(long, wide, y):
    """Points up at twelve, turns around its own middle, looks to the street."""
    def build():
        with at(rot=(90, 0, 0)):
            tail = -long*.24
            pts = [(-wide*.4, tail), (wide*.4, tail), (wide*.3, 0), (wide*.5, long*.55), (wide*.95, long*.7), (0, long), (-wide*.95, long*.7), (-wide*.5, long*.55), (-wide*.3, 0)]
            plate(pts, .16, "tblack:coat", b=.03, seg=1)
            lathe([(wide*.75, 0), (wide*.75, .2), (wide*.5, .26), (0, .26)], "tblack:coat", n=12)
        return dict(ground=None)
    return build


def blocks(x, y, w, d, z0, z1, step=2.2, m=(STONE, STONE, STONEB, STONE, STONEC)):
    """A pier out of single stones with soft edges, no two the same."""
    n = round((z1-z0)/step)
    h = (z1-z0)/n
    for i in range(n):
        g = .22 if i % 2 else -.12
        box((x+u(-.04, .04), y+u(-.04, .04), z0+(i+.5)*h), (w+g+u(-.06, .06), d+g+u(-.06, .06), h-.09), m[(i*7+int(x*3+y)) % len(m)], .17, (0, 0, u(-.5, .5)), seg=2 if z0 < 20 else 1)


def clock_tower():
    """Always five minutes ahead, so that nobody is late for the company."""
    # Steps and foot
    for i, (w, z, h) in enumerate(((17.9, 0, 1.1), (17, 1.1, 1.1))):
        n = 6
        for s in range(4):
            with wall(s, w, w):
                for k in range(n-1):
                    l = w/(n-1)
                    box((-w/2+(k+.5)*l, 1.2, z+h/2-(.2 if i == 0 else 0)), (l-.07, 2.4, h+(.4 if i == 0 else 0)), (STONE, STONEB, STONE, STONEC)[(k*3+s+i) % 4], .16, seg=1)
        box((0, 0, z+h/2), (w-3, w-3, h-.05), STONED, 0, seg=1)
    # Body: brick behind, piers of stone at the corners
    B = 13.6
    box((0, 0, 19), (B-1, B-1, 36.5), BRICK, 0, seg=1)
    for sx in sides2:
        for sy in sides2:
            blocks(sx*(B/2-1.05), sy*(B/2-1.05), 2.9, 2.9, 5.6, 35.4)
            box((sx*(B/2-1.05), sy*(B/2-1.05), 3.4), (4.1, 4.1, 2.5), STONEB, .25, seg=2)
            box((sx*(B/2-1.05), sy*(B/2-1.05), 5.1), (3.6, 3.6, 1), STONE, .22, seg=1)
    for s in range(4):
        with wall(s, B-1, B-1):
            for z, h, o, m in ((2.2, 2.4, .65, STONEB), (4.6, .8, .42, STONE)):
                for x0, x1 in (() if s == 0 else ((-4, 0), (0, 4))):
                    box(((x0+x1)/2, 0, z+h/2), (x1-x0-.05, 2*o, h), m, .14, seg=1)
            # sunk panel edge, a course half way up
            for x in (-3.55, 3.55):
                plank(x, -.12, 19.4, .5, .4, 29, BRICKD)
            for i in range(6):
                box((-3.5+1.4*i, -.18, 33.6), (1.1, .75, 1.3), BRICKD, .08, seg=1)
                box((-3.5+1.4*i, -.28, 34.7), (1.22, 1, .9), STONE, .1, seg=1)
            if s:
                window_round(0, 17.4, 2.7, 8.4)
    # The door
    with wall(0, B-1, B-1):
        archway(0, 2.2, 6.4, 13, TIMBERD)
        for i, w in enumerate((9, 7.8)):
            box((0, -1.2-.9*(1-i), 1.1*i+.35), (w, 2.6, 1.0), STONE, .14, seg=1)
        for s in sides2:
            with at((s*5.15, -.7, 10.6)):
                wall_lamp(0, 0, k=1.8)
    # Belt under the clocks
    W = 15
    band(B, B, 35.4, .7, .25, STONEB, b=.14), band(B, B, 36.1, .7, .9, STONE, b=.18), band(B, B, 36.8, .9, 1.5, STONE, b=.22)
    # Clock storey
    box((0, 0, 44.6), (W-1.2, W-1.2, 14.2), BRICK, 0, seg=1)
    for sx in sides2:
        for sy in sides2:
            blocks(sx*(W/2-.95), sy*(W/2-.95), 2.3, 2.3, 37.7, 51.8, 2)
    for s in range(4):
        with wall(s, 2*FACE-.6, 2*FACE-.6):
            with at((0, -.3, AXIS)):
                dial()
            box((0, .15, 38.3), (W-4, .7, 1.2), STONE, .12, seg=1), box((0, .15, 51.3), (W-4, .7, 1), STONE, .12, seg=1)
    # Cornice with teeth
    band(W, W, 51.8, .6, .2, STONEB, b=.12), band(W, W, 53.2, .7, .85, STONE, b=.16), band(W, W, 53.9, .8, 1.35, STONE, b=.2)
    for s in range(4):
        with wall(s, W, W):
            for i in range(9):
                box(((i-4)*1.72, -.4, 52.8), (.8, .9, .9), STONE, .1, seg=1)
    # Corner posts with balls
    for sx in sides2:
        for sy in sides2:
            with at((sx*7.55, sy*7.55, 54.7)):
                box((0, 0, .9), (2, 2, 2), STONE, .16, seg=2), box((0, 0, 2.05), (2.5, 2.5, .5), STONEL, .14, seg=1)
                lathe([(.55, 2.3), (.4, 2.6), (.8, 3), (.95, 3.45), (.72, 3.95), (.3, 4.2), (.16, 4.6), (0, 4.7)], STONE, n=12)
    # Roof out of rows of slates, a little flared at the foot
    rows, top = 10, 67.6
    line = [(7.3, 54.6), (6.1, 56.6), (.45, top)]
    def half(t):
        z = 54.6+(top-54.6)*t
        return (np.interp(z, [p[1] for p in line], [p[0] for p in line]), z)
    lathe([(7.3*2**.5, 54.65), (6.1*2**.5, 56.6), (.45*2**.5, top-.2)], SLATE, n=4, start=45, angle=5)
    for s in range(4):
        with at(rot=(0, 0, 90*s)):
            for r in range(rows):
                (r0, z0), (r1, z1) = half(r/rows), half((r+1.12)/rows)
                n = max(1, round(2*r0/1.7))
                for i in range(n):
                    f = lambda t, q: -q+2*q*t
                    a, b = (i+.02)/n, (i+.98)/n
                    lift = .16+u(0, .1)
                    p = [(f(a, r0), -r0-lift, z0-u(0, .1)), (f(b, r0), -r0-lift, z0-u(0, .1)), (f(b, r1), -r1-.03, z1), (f(a, r1), -r1-.03, z1)]
                    q = [Vector(v)+Vector((0, .16, -.1)) for v in p]
                    loft([[q[0], q[1], p[1], p[0]], [q[3], q[2], p[2], p[3]]], SLATE if rnd.random() > .2 else "tslateD:slates", 30)
    for k in range(4):
        with at(rot=(0, 0, 45+90*k)):
            sweep([(7.35*2**.5, 0, 54.7), (6.2*2**.5, 0, 56.75), (.6, 0, top+.1)], .24, LEAD, 6)
    lathe([(1.2, 66.7), (.95, 67.2), (.4, 67.5), (.3, 68), (.7, 68.3), (.7, 68.7), (.25, 69), (.1, 69.2), (.06, 70), (0, 70)], LEAD, n=12)
    return {}


def window_round(x, z, w, h):
    arched(x, 0, z, w, h, GLOW, STONE, .5, .42, 10)
    plank(x, -.14, z+h/2, .2, .2, h, TIMBERD)
    for t in (.33, .64):
        plank(x, -.15, z+h*t, w, .22, .2, TIMBERD)


def archway(x, z, w, h, door):
    """An arch of single stones. With a door it gets two leaves and a lit window on top."""
    if door is None:
        return
    r = w/2+.55
    top = z+h-w/2
    for s in sides2:
        for i in range(5):
            l = (top-z)/5
            box((x+s*r, -.3, z+(i+.5)*l), (1.15+(.4 if i % 2 else 0), 1.3, l-.06), (STONE, STONEB)[i % 2], .13, seg=1)
    for i in range(9):
        a = 10+20*i
        with at((x+r*cos(rad(a)), -.34, top+r*sin(rad(a))), (0, 90-a, 0)):
            box((0, 0, .12 if i == 4 else 0), (1.12, 1.4 if i != 4 else 1.8, 1.2 if i != 4 else 1.8), (STONE, STONEB)[i % 2], .13, seg=1)
    plate([(-w/2, 0), (w/2, 0)]+arcpts(w/2, 0, 180, 10, (0, h-w/2)), .1, GLOW, (x, -.02, z), (90, 0, 0), 0)
    for s in sides2:
        box((x+s*w/4, -.18, z+(h-w/2)*.5), (w/2-.05, .34, h-w/2), door, .05, seg=1)
        for zz in (.27, .74):
            box((x+s*w/4, -.36, z+(h-w/2)*zz), (w*.33, .16, (h-w/2)*.36), "twood:paintwood", .06, seg=1)
        for zz in (.12, .5, .9):
            plank(x+s*w*.3, -.4, z+(h-w/2)*zz, w*.36, .1, .26, IRON)
        ico((x+s*.35, -.5, z+(h-w/2)*.47), .2, "tgold:metal", 1)
    plank(x, -.22, z+h-w/2, w, .5, .4, door)
    for a in (45, 90, 135):
        bar((x, -.14, z+h-w/2), (x+w*.48*cos(rad(a)), -.14, z+h-w/2+w*.48*sin(rad(a))), .16, door)


MODELS = {"ClockTower": clock_tower, "Hour": hand(2.75, .62, 0), "Minute": hand(3.75, .46, 0)}

if __name__ == "__main__":
    run(MODELS)

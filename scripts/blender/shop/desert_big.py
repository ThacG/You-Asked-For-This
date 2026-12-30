"""The big pieces of the desert, built after assets/previews/Concept_Desert_Models1.png."""
import os
import sys

sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [here, os.path.join(here, "../boss_desk")]
from nature import *
import sculpt as S

BONE, STONE, RED = "bone:bone", "sandstone:carved", "redrock:cliff"
tyre = "rubber:rubber"
wood, dark, pale = "woodM:beam", "woodD:beam", "woodL:beam"


def ribs():
    """A tunnel of seven pairs, tall enough to run through."""
    parts = []
    for i in range(7):
        y = (i-3)*4.5
        t = 1.05-i*.055          # the largest pair stands at the front
        w, h = 8.6*t, 13*t
        S.sculpt(S.rough(S.join(S.boulder((0, y, h+.1), (2.5, 3.1, 2.3), 6, .2, .8), S.boulder((0, y+.3, h+1.9), (1.5, 1.9, 2.4), 5, .15, .8), S.rod((0, y+1.2, h), (0, y+3.4, h-.5), .72), k=.3), .03, 1.2, i),
                 (-2, y-1.9, h-1.8), (2, y+3.9, h+3.4), BONE, 420, 52)
        for s in sides2:
            pts = [(s*.7, y, h), (s*w*.5, y-.2, h*.985), (s*w*.86, y-.4, h*.77), (s*w, y-.3, h*.48), (s*w*.97, y+.1, h*.22), (s*w*.84, y+.4, -.3)]
            S.sculpt(S.rough(S.limb(curve(pts, 4), np.interp(np.linspace(0, 1, len(curve(pts, 4))), np.linspace(0, 1, 6), [.92, 1, 1.05, 1, .92, .98])), .025, 3, i*2+s), (-9.8 if s < 0 else .2, y-2, -.4), (-.2 if s < 0 else 9.8, y+2, h+1.4), BONE, 640, 76)
            for a, b, r in ((.3, -.9, 1.5), (-1.1, .7, 1.15)):
                S.sculpt(S.boulder((s*(w*.86+a), y+b+.3, .1), (r*1.5, r*1.3, r*1.25), 8, .25), (s*(w*.86+a)-1.6, y+b-1.3, -.4), (s*(w*.86+a)+1.6, y+b+1.9, 1.6), STONE, 36, 16)


def at_tooth(x, y, z, up):
    return at((x, y, z), (180, 0, 0) if up else (0, 0, 0))


def skull():
    """The jaws stand open, somebody fits between them."""
    top = S.join(S.ball((0, 4.4, 9), (6.2, 5.6, 4.9)), S.ball((0, -1.6, 9), (4.9, 6, 3.7)), S.ball((0, -7.3, 8), (3.9, 3.8, 2.9)),
                 S.block((0, -2, 6.9), (8.4, 14.4, 2.6), 1.1), k=1.9)
    extra = [S.ball((s*4.1, .8, 11.9), (1.9, 2.8, 1.4), (0, s*24, 0)) for s in sides2]+[S.ball((s*5.4, 5.6, 5.7), (1.5, 2.9, 2.6)) for s in sides2]
    top = S.join(top, *extra, k=1.1)
    holes = [S.ball((s*6, 1, 9.9), (4.4, 3.05, 2.65), (0, 0, s*-12)) for s in sides2]
    holes += [S.ball((s*5.2, -4.6, 9.2), (4.2, 2.05, 1.75), (16, 0, 0)) for s in sides2]
    holes += [S.ball((s*2.15, -8.9, 9.5), (1.15, 2.3, 1.75), (30, 0, s*22)) for s in sides2]
    holes += [S.ball((s*7, 7, 9.1), (4.8, 2.3, 3.3)) for s in sides2]
    inner = S.ball((0, .6, 9), (3.7, 8.6, 2.3))
    top = S.cut(top, *holes, inner, k=.28)
    top = S.cut(top, S.ball((0, .4, 4.2), (4.4, 12, 2.7)), k=.6)
    dark_in = lambda mid, f=S.tilted(S.join(inner, *[S.ball((s*3.4, 1, 9.9), (2.2, 2.7, 2.4)) for s in sides2], *[S.ball((s*2.15, -8.9, 9.5), (.95, 2, 1.5), (30, 0, s*22)) for s in sides2], k=.2), (0, 6.4, 5), (-9, 0, 0)): "woodM:bone" if f(np.array([mid], np.float32))[0] < .12 else None
    top = S.tilted(top, (0, 6.4, 5), (-9, 0, 0))
    jaw = S.join(S.block((0, -8.4, 1.4), (6.6, 4.4, 2.9), 1.2), *[S.path([(s*3, -8.6, 1.3), (s*4.8, -2, 1.1), (s*5.7, 4.4, 1.6), (s*5.6, 6.9, 4.3)], [1.35, 1.35, 1.5, 1.25], .9) for s in sides2], k=1.2)
    jaw = S.cut(jaw, S.ball((0, -4.6, 3.1), (3.2, 6.4, 2.1)), k=.6)
    S.sculpt(S.rough(top, .05, 2.6, 4), (-9, -13, 2.6), (9, 12, 18), BONE, 6400, 170, tone=dark_in)
    S.sculpt(S.rough(jaw, .05, 2.4, 9), (-8, -12, -.4), (8, 9, 6.8), BONE, 2200, 130)
    def tooth(x, y, z, r, h, lean):
        lathe([(r*.92, 0), (r, h*.2), (r*.72, h*.58), (r*.28, h*.9), (0, h)], "cream:bone", (x, y, z), (0, lean, 0), n=9)
    def gum(shape, x, y, up):        # the middle of the bone above or below the open mouth
        ways = [S.touch(shape, (side*9, y, 6.8+(6.4-y)*.155 if up else 2.2), (-side, 0, 0)) for side in sides2]
        return ways[1 if x > 0 else 0]
    for i in range(6):
        y, big = -8.7+i*2, 1.2 if i in (1, 3) else .92
        for s in sides2:
            for up in (True, False):
                spot = gum(top if up else jaw, s, y+(0 if up else .7), up)
                x = spot[0]-s*.75
                edge = S.touch(top if up else jaw, (x, spot[1], 4.4), (0, 0, 1 if up else -1), 7)
                if edge:
                    with at_tooth(x, spot[1], edge[2], up):
                        tooth(0, 0, -.35, .56*big, (2.35 if up else 2.1)*big, -s*5 if up else s*5)
    for x in (-1.15, 1.15):
        for up in (True, False):
            shape = top if up else jaw
            lip = S.touch(shape, (x, -16, 9.6 if up else 1.9), (0, 1, 0))
            edge = S.touch(shape, (x, lip[1]+.9, 4.6), (0, 0, 1 if up else -1), 7)
            if edge:
                with at_tooth(x, lip[1]+.9, edge[2], up):
                    tooth(0, 0, -.35, .56, 2.2 if up else 1.8, 0)
    for i in range(6):
        x, y = (-7.4, -5.8, 6.3, 7.6, -8, 5)[i], (-7, -10, -9, -3, 3, 9)[i]
        S.sculpt(S.boulder((x, y, .1), (u(1.4, 2.3), u(1.3, 2), u(.9, 1.6)), 8, .25), (x-1.4, y-1.4, -.4), (x+1.4, y+1.4, 1.3), STONE, 40, 16)


def head():
    """A stone face with a headset, still waiting for somebody to answer."""
    body = S.join(S.ball((0, 1.2, 8.4), (6.9, 5.9, 8.6)), S.block((0, 1.5, 2.6), (14, 11.6, 7), 2.6), k=3.4)
    body = S.both(body, S.block((0, .6, 8.4), (15, 11.4, 17.5), 1.6, (6, 0, 0)), .9)
    face = [S.block((s*2.9, -4.35, 11.1), (4.1, 1.9, 1.15), .42, (6, s*(9 if s < 0 else -4), s*8)) for s in sides2]
    nose = S.join(S.rod((0, -4.4, 10.3), (0, -5.75, 7.6), .55, 1.02), S.ball((0, -5.6, 7.45), (1.2, .85, .72)), k=.6)
    body = S.join(body, nose, *face, k=.42)
    skin = body
    eyes = [S.ball((s*2.75, S.touch(skin, (s*2.75, -12, 9.2), (0, 1, 0))[1], 9.2), (1.1, 1.05, 1.18)) for s in sides2]
    line = [S.touch(skin, (x, -12, z), (0, 1, 0)) for x, z in ((-3, 3.9), (-2.2, 4.7), (-1, 5.2), (0, 5.3), (1, 5.2), (2.2, 4.65), (2.9, 3.8))]
    body = S.cut(body, *eyes, S.path(line, [.26, .33, .37, .38, .37, .33, .26], .15), k=.2)
    S.sculpt(S.rough(body, .08, 2.6, 3), (-8, -8, -.4), (8, 8.4, 17.6), STONE, 2500, 128)
    for s in sides2:
        y = S.touch(skin, (s*2.75, -12, 9.2), (0, 1, 0))[1]+.62
        S.sculpt(S.ball((s*2.75, y, 9.2), (1.04, .8, 1.12)), (s*2.75-1.3, y-1, 7.9), (s*2.75+1.3, y+1, 10.5), "ink:ceramic", 90, 20)
    # What is behind it has not been cut free from the rock.
    S.sculpt(S.join(S.boulder((-2.6, 5.6, 4.6), (8, 5, 10.6), 14, .5, .5, (0, 5, 8)), S.boulder((3, 5.6, 6.6), (6.6, 5.4, 14.4), 14, .5, .5, (0, -4, -6)), S.boulder((6.6, 4.9, 2.8), (5, 6, 6.6), 10, .4), k=.25), (-7.5, 1.6, -.4), (9.6, 9.6, 15), STONE, 620, 64)
    # The band lies on the head and ends in the ear cups.
    band = []
    for i in range(17):
        a = i*pi/16
        way = (-cos(a), 0, sin(a))
        hit = S.touch(skin, (way[0]*16, .2, 9+way[2]*16), (-way[0], 0, -way[2]))
        band.append((hit[0]+way[0]*.36, .2, hit[2]+way[2]*.36))
    side = {s: S.touch(skin, (s*16, -.1, 8.7), (-s, 0, 0))[0]+s*.5 for s in sides2}
    sweep(band, 1, "ink:plastic", section=[(-.42, -.95), (.42, -.95), (.5, 0), (.42, .95), (-.42, .95)])
    for s in sides2:
        with at((side[s], -.1, 8.7), (0, 90, 0)):
            lathe([(0, -1), (2, -1), (2.35, -.62), (2.35, .3), (2.05, .75), (1.5, .86), (1.4, .7), (0, .7)], ["charcoal:rubber", "charcoal:rubber", "ink:plastic", "ink:plastic", "gunmetal:metal", "ink:plastic", "ink:plastic"], scale=1, n=18) if s > 0 else \
                lathe([(0, -.7), (1.4, -.7), (1.5, -.86), (2.05, -.75), (2.35, -.3), (2.35, .62), (2, 1), (0, 1)], ["ink:plastic", "ink:plastic", "gunmetal:metal", "ink:plastic", "ink:plastic", "charcoal:rubber", "charcoal:rubber"], n=18)
    sweep(curve([(side[1]+.5, -.9, 7), (side[1]+.35, -3.4, 4.9), (5.9, -6.2, 3.7), (3.7, -7.1, 3.6)], 5), .19, "ink:plastic", 7)
    ico((3.1, -7.15, 3.6), (1.05, .62, .62), "ink:rubber", 2)
    for i in range(13):
        a = -1.1+i*.44
        r, x, y = u(1.2, 2.9), 8.4*cos(a+pi), 7.4*sin(a+pi)
        if abs(x) > 3 or y > 0 or i % 2:
            S.sculpt(S.boulder((x, y, r*.12), (r*1.2, r, r), 8, .28), (x-r, y-r, -.4), (x+r, y+r, r), STONE if i % 3 else "tan:carved", 44, 16)


SKIN, BARE, STRIPE, INSIDE, FRAME = "hull:oldhull", "hullD:oldhull", "hullred:oldhull", "woodL:rust", "woodD:rust"


def around(station, a, inset=0.):
    y, r, z = station
    return ((r-inset)*cos(rad(a)), y, z+(r-inset)*sin(rad(a)))


def hull(stations, n, colour, torn=1, gone=lambda a: -99):
    """A fuselage out of single plates, torn open where it starts. gone: up to where it is missing at an angle, 0 is the right side, 90 the top, 180 the left."""
    step = 360/n
    ends = [gone(j*step-90+step/2)+u(-.7, .9) for j in range(n)]
    def part(i, j):
        """The two ends of a plate, shortened where the tear runs through it."""
        (y0, r0, z0), (y1, r1, z1) = stations[i], stations[i+1]
        if ends[j] > y1-.7:
            return None
        if ends[j] > y0:
            t = (ends[j]-y0)/(y1-y0)
            return (ends[j], r0+(r1-r0)*t, z0+(z1-z0)*t), stations[i+1]
        return stations[i], stations[i+1]
    for i in range(len(stations)-1):
        for j in range(n):
            a = j*step-90
            if not part(i, j) or i < torn and rnd.random() < .2:
                continue
            (y0, r0, z0), (y1, r1, z1) = part(i, j)
            if i == 0:
                y0 += u(-.5, 1.7)
            lift, g = u(-.05, .09), .55
            rows = []
            for st in ((y0+.06, r0+lift, z0), (y1-.06, r1+lift+u(-.03, .05), z1)):
                rows.append([around(st, a+g), around(st, a+step/2, -.02), around(st, a+step-g), around(st, a+step-g, .26), around(st, a+g, .26)])
            first = len(TRIS)
            loft(rows, colour(i, a+step/2), 30)
            if i >= torn:       # the lining hides their inner side
                TRIS[first:] = [t for t in TRIS[first:] if (t[0][1]-t[0][0]).cross(t[0][2]-t[0][0]).normalized().dot(Vector(around(st, a+step/2))-Vector((0, st[0], st[2]))) > -r1*.8]
    # What can be seen from inside is one plain lining.
    bm = bmesh.new()
    for i in range(1 if torn else 0, len(stations)-1):
        for j in range(n):
            a = j*step-90
            if not part(i, j):
                continue
            lo, hi = part(i, j)
            q = [around(lo, a, .4), around(hi, a, .4), around(hi, a+step, .4), around(lo, a+step, .4)]
            f = bm.faces.new([bm.verts.new(v) for v in q])
            f.normal_update()
            mid = Vector((0, stations[i][0], stations[i][2]))-f.calc_center_median()
            if f.normal.dot(mid) < 0:
                f.normal_flip()
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.001)
    emit(bm, INSIDE, 40)


def hoops(rows, wide=.62, m=FRAME, end=lambda y: 233):
    for st in rows:
        sweep([around(st, a, .72) for a in range(-52, end(st[0]), 19)], 1, m, section=[(-.3, -wide/2), (.3, -wide/2), (.3, wide/2), (-.3, wide/2)], angle=30)


def deck(stations, y0, y1, z, step=1.75):
    """Floor boards, each just as wide as the hull is at that height."""
    y = y0
    while y < y1:
        at_y = y+step/2
        for (a, ra, za), (b, rb, zb) in zip(stations, stations[1:]):
            if a <= max(at_y, stations[0][0]) <= b:
                t = (at_y-a)/(b-a)
                r, zc = ra+(rb-ra)*t-.5, za+(zb-za)*t
                half = max(.4, (r*r-(zc-z)**2)**.5)
                plank(0, at_y, z-.17, half*2, step-.07, .34, rnd.choice((wood, wood, pale)), .05)
        y += step


def wheel(x, y, z, r, w):
    with at((x, y, z), (0, 90, 0)):
        lathe([(0, -w*.42), (r*.42, -w*.42), (r*.5, -w*.5), (r*.86, -w*.5), (r, -w*.26), (r, w*.26), (r*.86, w*.5), (r*.5, w*.5), (r*.42, w*.42), (0, w*.42)],
              [iron, iron, tyre, tyre, tyre, tyre, tyre, iron, iron], n=16)


def trunk_box(x, y, z, w, d, h, m, a=0):
    """A travelling trunk: corners of metal, two straps, slats and a latch."""
    with at((x, y, z), (0, 0, a)):
        box((0, 0, h/2), (w, d, h), m, .1, seg=1)
        c = min(w, d, h)*.2
        for sx in sides2:
            for sy in sides2:
                for sz in (0, 1):
                    box((sx*(w/2-c*.38), sy*(d/2-c*.38), h*sz+(c*.38 if not sz else -c*.38)), (c, c, c), iron, 0)
                box((sx*(w/2-.05), sy*(d/2-.05), h/2), (.2, .2, h-c), "trunk:beam", 0)
            box((sx*w*.2, 0, h/2), (.22, d+.12, h+.12), "trunkD:leather", 0)
            box((sx*w*.2, -d/2-.1, h*.66), (.34, .12, .3), "brass:metal", 0)
        box((0, 0, h*.72), (w+.05, d+.05, .1), "trunkD:leather", 0)
        box((0, -d/2-.06, h*.62), (.5, .14, .42), "brass:metal", .04, seg=1)


def plane_front():
    st = [(-13, 7.3, 6.6), (-9.6, 7.3, 6.6), (-6, 7.3, 6.6), (-2.4, 7.25, 6.6), (1.2, 7, 6.6), (4.8, 6.4, 6.5), (8.2, 5.5, 6.4), (11.2, 4.5, 6.3)]
    def colour(i, a):
        side = abs((a+90) % 360-180)          # 180 is straight down, 0 is up
        if side > 122 or (side < 30 and i in (4, 5)):
            return STRIPE
        return BARE if rnd.random() < .12 else SKIN
    # The left side is torn away as well, so that one sees from outside what is in it
    gone = lambda a: -14+13.5*max(0, 1-((a-166)/62)**2)**.5
    hull(st, 24, colour, gone=gone)
    hoops([(-11.8, 7.3, 6.6), (-7.8, 7.3, 6.6), (-3.8, 7.3, 6.6), (.4, 7.05, 6.6), (4.4, 6.4, 6.5)], end=lambda y: 120 if y < -9 else 112 if y < -5 else 108 if y < -1 else 233)
    for a in (-20, 8, 36, 64, 90, 144, 172, 200):
        end = max(-13, gone(a)-1)-u(-.3, 1.3)
        sweep([around((end, 7.3, 6.6), a, .5), around((1.2, 7, 6.6), a, .5)], 1, FRAME, section=[(-.14, -.14), (.14, -.14), (.14, .14), (-.14, .14)])
    deck(st, -12.6, 5.2, 1.9)
    cyl((0, 5.4, 6.5), 6, .4, "woodD:rust", (90, 0, 0), 0, 20)
    # The ramp somebody has let down
    with at((0, -12.5, 1.78), (16.2, 0, 0)):
        for s in sides2:
            plank(s*2.3, -3.4, 0, 4.2, 7, .3, pale, .06)
            for x in (.24, 4.36):
                plank(s*x, -3.4, .05, .34, 7.2, .52, iron, .04)
            for i in range(5):
                plank(s*2.3, -.7-i*1.4, .2, 3.8, .22, .2, iron)
    # Engine and propeller
    with at((0, 11, 6.3), (-90, 0, 0)):
        lathe([(4.5, -.2), (5.2, .3), (5.35, 1.4), (5.45, 1.4), (5.45, 1.9), (5.35, 1.9), (5.3, 3.2), (4.9, 4.1), (4.1, 4.35), (3.8, 3.8), (3.7, 1.2), (0, 1.1)], [SKIN, SKIN, iron, iron, iron, SKIN, BARE, BARE, iron, iron, "ink:metal"], n=26)
        for i in range(8):       # cooling flaps behind the ring
            with at(rot=(0, 0, i*45+12)):
                plank(5.05, 0, -.35, .3, 2.7, 1.5, STRIPE if i in (1, 2) else BARE, .06, (0, 14, 0))
        for i in range(9):
            a = rad(i*40)
            with at((2.25*cos(a), 2.25*sin(a), 2.1), (0, 90, i*40)):
                lathe([(0, -.9), (.62, -.9), (.62, -.5), (.5, -.5), (.5, -.2), (.62, -.2), (.62, .2), (.5, .2), (.5, .5), (.62, .5), (.55, 1.1), (0, 1.1)], iron, n=8, angle=20)
        lathe([(1.35, 1), (1.4, 3.2), (.95, 3.9), (.95, 4.9), (.6, 5.5), (0, 5.7)], [iron, BARE, iron, BARE, BARE], n=14)
        for a in (270, 30, 150):
            with at(rot=(0, 0, a)):
                loft([[(x, y*w*cos(rad(t)), 4.4+y*w*sin(rad(t))+z*.17) for y, z in ((-1, 0), (-.4, 1), (.5, .8), (1, 0), (0, -.9))]
                      for x, w, t in ((.4, .42, 48), (1.6, .78, 42), (3.8, 1.25, 32), (6.2, 1.2, 24), (7, 1.02, 21))], "charcoal:paint", 40)
                loft([[(x, y*w*cos(rad(t)), 4.4+y*w*sin(rad(t))+z*.17) for y, z in ((-1, 0), (-.4, 1), (.5, .8), (1, 0), (0, -.9))]
                      for x, w, t in ((7, 1.03, 21), (7.9, .8, 18), (8.35, .4, 16))], "yellow:paint", 40)
    for s in sides2:
        sweep([(s*2.4, 9.6, 3.2), (s*3.2, 9.8, 1.5)], .55, BARE, 10)
        sweep([(s*2.6, 9.65, 2.8), (s*3, 9.75, 1.9)], .72, iron, 10)
        sweep([(s*1.6, 7.2, 1.8), (s*3.1, 9.8, 1.5)], .26, iron, 6)
        cyl((s*3.2, 9.8, 1.4), .34, 3.2, iron, (0, 90, 0), .05, 10)
        wheel(s*2.35, 9.8, 1.4, 1.75, 1)
        wheel(s*4.05, 9.8, 1.4, 1.75, 1)
        for y in (-7.6, -2.6) if s > 0 else (3.3,):
            x = 7.1 if y < 0 else 6.6
            plank(s*x, y, 8.3, .62, 2.3, 2.5, iron, .1, (0, 0, 0 if y < 0 else 9))
            plank(s*(x+.14), y, 8.3, .5, 1.6, 1.8, "g_warm", .05, (0, 0, 0 if y < 0 else 9))
        # Where the wing was torn off
        for i in range(6 if s > 0 else 0):
            plank(s*(7.2+u(.3, .8)), -2.6+i*1.2, 5.2+u(-.05, .05), u(2.2, 3.8), 1.16, (.8, 1.3, 1.5, 1.35, 1, .55)[i], (BARE, SKIN, SKIN, BARE, STRIPE, SKIN)[i], .08, (0, s*u(4, 9), u(-3, 3)))
    # Cargo, a desk with a radio, and a lamp that still burns
    for x, y, z, w, m, a in ((3.7, -8.4, 1.9, 2.5, STRIPE, 4), (3.8, -8.4, 4, 2.1, "trunk:leather", -9), (3.9, -5.5, 1.9, 2.3, STRIPE, -4), (-4, -1.6, 1.9, 2.3, "army:leather", 5), (3.4, 2.4, 1.9, 2.6, "trunk:leather", 0), (3.3, 2.5, 4.1, 2, STRIPE, 11)):
        trunk_box(x, y, z, w, w*.86, w*.82, m, a)
    crate(-3.4, -10.4, 1.9, 2, 8)
    crate(3.6, -1.9, 1.9, 2.6, -6)
    plank(-2.4, 3.4, 4.5, 4.2, 2.3, .3, wood, .06)
    for x in (-4.1, -.7):
        plank(x, 3.4, 3.2, .35, 2, 2.6, dark)
    box((-3, 3.7, 5.5), (2.3, 1.1, 1.7), "moss:paint", .12, seg=1)
    for x in (-3.6, -3, -2.4):
        cyl((x, 3.12, 5.8), .2, .1, "brass:metal", (90, 0, 0), 0, 8)
    box((-1.1, 3.5, 5), (1, .8, .7), "g_warm", 0)
    sweep([(0, -4.6, 13.2), (0, -4.6, 11.9)], .06, iron, 4)
    lathe([(1.15, 10.9), (.95, 11.25), (.32, 11.8), (0, 11.95)], ["mint:paint", "mint:paint", iron], (0, -4.6, 0), n=12)
    lathe([(0, 11.2), (1.05, 10.96)], "snow:ceramic", (0, -4.6, 0), n=12)
    ico((0, -4.6, 10.85), .42, "g_warm", 1)
    drift([(-6.6, -3, 2.2), (6.9, 3, 2.6), (-4.6, 8, 1.7)])


def drift(spots):
    """Sand the wind has blown against it."""
    for x, y, r in spots:
        S.sculpt(S.rough(S.ball((x, y, -.7), (r*1.5, r*2, r*.8)), .1, 2, int(r*10)), (x-r*1.7, y-r*2.2, -.4), (x+r*1.7, y+r*2.2, r), "dune:sand", 90, 28)


def plane_tail():
    st = [(-14, 6.7, 6.1), (-10.4, 6.7, 6.1), (-6.8, 6.5, 6.2), (-3.2, 6, 6.5), (.6, 5.3, 6.9), (4.6, 4.4, 7.4), (8.8, 3.3, 8), (13, 2.1, 8.6), (17, .9, 9.1)]
    def colour(i, a):
        side = abs((a+90) % 360-180)
        if i == 7 or side > 150:
            return STRIPE
        return BARE if rnd.random() < .12 else SKIN
    hull(st, 22, colour)
    hoops([(-12.8, 6.7, 6.1), (-8.8, 6.6, 6.15), (-4.8, 6.25, 6.3), (-.8, 5.6, 6.8)])
    for a in (-20, 10, 40, 70, 100, 130, 160, 190, 220):
        sweep([around((-14-u(-.3, 1.4), 6.7, 6.1), a, .5), around((-3.2, 6, 6.5), a, .5)], 1, FRAME, section=[(-.14, -.14), (.14, -.14), (.14, .14), (-.14, .14)])
    deck(st, -13.4, .2, 1.9)
    cyl((0, .4, 6.9), 4.8, .4, "woodD:rust", (90, 0, 0), 0, 18)
    with at(rot=(90, 0, 90)):
        # Fin in three parts with the gaps between them, and a rudder that hangs a little to one side
        plate([(6.2, 10.6), (9.5, 15.6), (15.4, 15.6), (15.4, 9.6)], 1.15, STRIPE, b=.24, seg=1)
        plate([(9.62, 15.8), (13, 21.2), (15.4, 21.2), (15.4, 15.8)], 1.05, STRIPE, b=.24, seg=1)
        plate([(13.1, 21.4), (15.6, 26.6), (16.4, 27), (19.6, 27), (19.4, 25.6), (15.4, 25.6), (15.4, 21.4)], .95, STRIPE, b=.2, seg=1)
        for s in sides2:
            plate([(11.3, 16.5), (15, 16.5), (15, 19.5), (12.8, 19.5)], .34, "cream:paint", (0, 0, s*.5), b=.06, seg=1)
    with at((0, 15.6, 0), (0, 0, 5)):
        with at((0, -15.6, 0), (90, 0, 90)):
            plate([(15.7, 9.4), (15.7, 25.3), (19.3, 25.3), (20, 16), (19, 9.6)], .85, STRIPE, b=.2, seg=1)
    for s in sides2:
        with at((0, 0, 8.7), (0, s*4, 0), (s, 1, 1)):
            plate([(1.2, 9.6), (7, 12), (7, 16.6), (1.2, 16.8)], .7, SKIN, b=.18, seg=1)
            plate([(7.1, 12), (10.6, 13.6), (11, 16.2), (7.1, 16.6)], .66, STRIPE, b=.18, seg=1)
        for y in (-7.6, -2.2):
            wide = 6.4 if y < -5 else 5.85
            plank(s*(wide-.05), y, 7.9, .6, 2.2, 2.4, iron, .1)
            plank(s*(wide+.08), y, 7.9, .5, 1.5, 1.7, "glaze:ceramic" if s > 0 else "g_warm")
    with at((-5.3, 1.7, 7.4), (0, -90, 14)):
        lathe([(0, .1), (.9, .1), (1.15, .3), (1.7, .3), (1.8, 0)], [iron, BARE, BARE, iron], n=14)
    sweep([(0, 9.6, 5), (0, 10.4, 2.4), (0, 10.4, 1)], .34, iron, 7)
    wheel(0, 10.4, .75, 1.15, .9)
    for x, y, z, w, m, a in ((3.1, -9, 1.9, 2.4, "trunk:leather", -7), (3.2, -9.1, 3.9, 2, "army:leather", 14), (-2.6, -4.6, 1.9, 2.3, STRIPE, 5)):
        trunk_box(x, y, z, w, w*.86, w*.82, m, a)
    crate(-3.2, -8.8, 1.9, 2.4, 9)
    crate(2.5, -4.8, 1.9, 2.1, -5)
    drift([(-5.8, -6, 2.4), (5.8, 1.5, 2), (1.6, 7, 1.5)])


def wing_ramp():
    """The other wing. It lies on its tanks like a ramp."""
    with at((0, 0, 3.55), (0, 13.6, 0)):
        for i in range(10):
            for j in range(4):
                lo, hi = -14+i*2.8+(1.2 if j % 2 and i else 0), -11.2+i*2.8+(1.2 if j % 2 else 0)
                if i == 9:
                    hi += u(-1.3, .9)
                    if j == 1:
                        hi -= .9
                if i == 0:
                    lo += u(-.5, .4)
                y = (j-1.5)*2.62*(1-.03*i)
                m = STRIPE if (j == 3 and i != 4) or (j == 2 and i in (0, 1, 5)) else BARE if rnd.random() < .16 else SKIN
                box(((lo+hi)/2, y, (0, .3, .28, -.06)[j]+u(-.04, .04)), (hi-lo-.09, 2.54*(1-.03*i), .42), m, .07, (0, 0, 0) if j in (1, 2) else ((9 if j == 0 else -9), 0, 0), seg=1)
        for y in (-2.4, 2.2):
            plank(-.4, y, -.75, 26.6, .7, 1, iron, .06)
        for i in range(9):
            plank(-12.4+i*3, 0, -.62, .45, 8.4, .8, FRAME, .05)
        for x, y in ((-10, -2.4), (-4, 2.2), (2.6, -2.4)):
            plank(x, y, -1.8, 1.5, 1.5, 1.5, "woodD:rust", .12)
        for x, y, w in ((-12.8, -3.9, 1.9), (-9.8, -3.9, 1.4), (-1.6, -3.7, 1.2), (2.6, -3.4, 1.8), (5.6, -3.2, 1.2), (8.8, -3, 1.5)):
            plank(x, y, -1.05, w, 1.5, 1.5, "woodD:rust", .1)
            plank(x, y-.8, -1.05, w*.5, .3, .7, iron, .05)
    dune = S.join(S.ball((-12, 1.6, -1.6), (4.4, 4.6, 6.5)), S.ball((-7, 2.6, -1.8), (4.4, 3.6, 4.4)), k=2)
    S.sculpt(S.rough(dune, .14, 3, 4), (-17, -7, -.4), (2, 8, 5.6), "dune:sand", 900, 76)
    for x, y in ((4.4, -2.6), (4.2, 2.2)):
        plank(x, y, 1, 1, 1, 2, iron, .1, (6, 0, 0))
    # The engine is still on it, with a propeller that has met the ground
    with at((-6, -2.2, 3), (98, 0, 0)):
        lathe([(0, -4.4), (1.1, -3.8), (1.9, -2), (2.2, 0), (2.35, 2), (2.45, 2), (2.45, 2.4), (2.35, 2.4), (2.3, 3.4), (2, 4), (1.65, 4), (1.6, 2.6), (0, 2.6)], [SKIN, SKIN, SKIN, STRIPE, iron, iron, iron, SKIN, SKIN, BARE, iron, "ink:metal"], n=20)
        for i in range(7):
            a = rad(i*360/7)
            cyl((1.05*cos(a), 1.05*sin(a), 3), .3, 1, iron, b=.05, n=7)
        lathe([(.62, 2.6), (.64, 4), (.45, 4.5), (0, 4.8)], [iron, BARE, BARE], n=12)
        for a, bend in ((100, 0), (220, 1.5), (340, .7)):
            with at(rot=(0, 0, a)):
                for m, rows in (("charcoal:paint", ((.3, .2, 48), (.9, .42, 42), (2.2, .62, 32), (3.4, .55, 24))), ("yellow:paint", ((3.4, .56, 24), (3.9, .42, 20), (4.15, .2, 18)))):
                    loft([[(x-bend*.1*x, y*w*cos(rad(t)), 4.2-bend*(x/4)**2+y*w*sin(rad(t))+z*.11) for y, z in ((-1, 0), (-.4, 1), (.5, .8), (1, 0), (0, -.9))] for x, w, t in rows], m, 40)
    with at((.6, -2.7, 1.1), (0, 90, 8)):
        lathe([(0, -3), (.9, -2.5), (1.32, -1.6), (1.32, 1.4), (.86, 2.6), (0, 3.1)], [BARE, STRIPE, SKIN, SKIN, BARE], n=14)
        for z in (-1.1, .9):
            lathe([(1.34, z-.2), (1.44, z-.12), (1.44, z+.12), (1.34, z+.2)], iron, n=14)
    drift([(10.4, 3.4, 1.7), (-7, 3.4, 1.6)])


CLAY = "adobe:adobe"


def lantern(x, y, z, hook=None):
    """Hangs from its hook at z."""
    sweep([(x, y, z), (x, y, z-.4)] if not hook else [hook, (x, y, z), (x, y, z-.4)], .07, iron, 5)
    lathe([(.1, 0), (.55, -.3), (.6, -.45), (.3, -.45)], iron, (x, y, z-.3), n=8)
    ico((x, y, z-1.3), (.36, .36, .5), "g_warm", 1)
    for a in range(45, 405, 90):
        plank(x+.42*cos(rad(a)), y+.42*sin(rad(a)), z-1.25, .1, .1, 1.1, iron)
    cyl((x, y, z-1.85), .56, .18, iron, b=0, n=8)


def barrel(x, y, r, h, water=False):
    with at((x, y, 0)):
        lathe([(r*.86, -.2), (r, h*.3), (r*1.03, h*.52), (r, h*.74), (r*.87, h), (r*.72, h), (r*.72, h-.25), (0, h-.25)], [wood, wood, wood, wood, dark, dark, "glaze:ceramic" if water else dark], n=14, angle=24)
        for t in (.16, .42, .64, .88):
            q = r*(1.03-abs(t-.52)*.3)
            lathe([(q, h*t-.13), (q+.07, h*t-.1), (q+.07, h*t+.1), (q, h*t+.13)], iron, n=14)


def vase(x, y, z, r, h, m):
    """A jar. Clay ones have a painted band."""
    band = m if "metal" in m else "cream:ceramic" if m.split(":")[0] in ("brick", "copper", "teal", "glaze") else "brick:ceramic"
    with at((x, y, z)):
        lathe([(r*.5, 0), (r*.8, h*.12), (r*.95, h*.3), (r, h*.42), (r*.98, h*.5), (r*.95, h*.57), (r*.86, h*.7), (r*.5, h*.84), (r*.5, h*.92), (r*.66, h), (r*.5, h), (r*.4, h*.86), (0, h*.8)],
              [m, m, m, band, m, band, m, m, m, "woodD:ceramic", "woodD:ceramic", "woodD:ceramic"], n=14)


def trading():
    """An adobe house. The walls and the door stay where the safe rooms have them."""
    shell = S.block((0, 2.6, 5.4), (38, 32.6, 14.6), 1.25)
    parapet = S.block((0, 2.6, 14.2), (35.2, 29.6, 3), .4)       # leaves a roof between itself and the room
    room = S.block((0, 2.5, 5.2), (35.9, 30.6, 13), .3)
    holes = [S.block((0, -14, 4.1), (5.7, 6, 9), .15)]
    holes += [S.block((s*11.4, -14, 6.6), (3, 6, 3.2), .15) for s in sides2]+[S.block((x, 18.6, 7.4), (3.6, 6, 2.6), .15) for x in (-9, 9)]
    bumps = [S.block((x, y, 13.4), (w, 2.4, 2.6), .7) for x, y, w in ((-18+1.6, -12.4, 3.6), (18-1.6, -12.4, 3.6), (-7.6, -12.4, 5), (7.4, -12.5, 4.4))]
    house = S.cut(S.join(shell, *bumps, k=.8), parapet, room, *holes, k=.22)
    S.sculpt(S.rough(house, .09, 5, 2), (-19.8, -14.8, -.5), (19.8, 19.4, 15.4), CLAY, 5600, 230)
    # A second floor at the back, and what people keep on a roof
    upper = S.cut(S.join(S.block((-6.4, 10.6, 16.4), (20, 13, 9.4), 1.1), S.block((-14.6, 5, 21), (3, 2.4, 2.4), .7), S.block((1.8, 5, 21), (3, 2.4, 2.4), .7), S.block((-6.4, 4.8, 20.9), (5, 2.2, 2), .7), k=.7),
                  S.block((-6.4, 10.6, 21.6), (17.4, 10.4, 2.6), .4), *[S.block((x, 4, 16.6), (2.5, 3, 3), .15) for x in (-12, -1.4)], k=.2)
    S.sculpt(S.rough(upper, .08, 5, 3), (-17, 3, 12.2), (4.4, 17.6, 22.6), CLAY, 2600, 150)
    for x in (-14.4, -9.2, -4, 1.4):
        cyl((x, 4, 19.4), .5, 2.6, dark, (90, 0, 0), .08, 10)
    for x in (-12, -1.4):
        plank(x, 4.5, 16.6, .24, .3, 3, dark)
        plank(x, 4.5, 16.6, 2.5, .3, .24, dark)
        for z in (14.95, 18.25):
            plank(x, 4.05, z, 3.3, .6, .36, dark, .05)
    plank(-6.6, 4.5, 15.2, 3.4, .5, 5, dark, .06)
    for i in range(3):
        plank(-7.6+i, 4.2, 15.2, .9, .3, 4.5, wood, .05)
    with at((9.4, 6, 12.7)):
        lathe([(0, 0), (2.2, 0), (2.5, .5), (2.5, 3.8), (2.2, 4.2), (0, 4.5)], ["woodD:rust", "woodM:rust", "woodM:rust", "woodD:rust", "woodD:rust"], (4, 4, .4), n=16)
        crate(-1.6, 6, 0, 2.6, 12)
        crate(.9, 7.2, 0, 2, -8)
    sweep([(-2.4, -8, 12.6), (4.2, 3.6, 21.4)], .2, wood, 6)
    sweep([(-.6, -8.6, 12.6), (6, 3, 21.4)], .2, wood, 6)
    for i in range(8):
        t = (i+.6)/8.4
        sweep([(-2.4+6.6*t, -8+11.6*t, 12.6+8.8*t), (-.6+6.6*t, -8.6+11.6*t, 12.6+8.8*t)], .13, dark, 5)
    plank(0, 2.5, -.15, 37, 31.6, .5, "tan:concrete")
    # Beams go right through and look out over the door
    for x in (-15.6, -11.8, -8, -4.2, 4.2, 8, 11.8, 15.6):
        cyl((x, -14.4, 10.5), .56, 3.2, dark, (90, 0, 0), .08, 10)
        cyl((x, 2.5, 11.15), .42, 31, wood, (90, 0, 0), 0, 8)
    for s in sides2:
        for y in (-9, -4.4, .2, 4.8, 9.4, 14):
            cyl((s*18.7, y, 10.5), .52, 1.4, dark, (0, 90, 0), .08, 10)
        for t in ("l", "r"):
            x = s*11.4+(1.62 if t == "r" else -1.62)
            plank(x, -13.6, 6.6, .3, .7, 3.6, dark, .04)
        for z in (4.86, 8.34):
            plank(s*11.4, -13.7, z, 3.9, .9, .34, dark, .05)
        plank(s*11.4, -13.4, 6.6, .22, .3, 3.2, dark)
    # Door frame of old wood around the mint one
    for s in sides2:
        plank(s*3.35, -14, 4.3, .7, 1.2, 9.3, dark, .08)
    plank(0, -14, 9.25, 7.9, 1.4, .8, dark, .08)
    for s in sides2:
        plank(s*3.32, -14.75, 4.4, .42, .4, 8.8, "g_mint", .1)
    plank(0, -14.75, 8.95, 7.06, .4, .42, "g_mint", .1)
    # Shade over the counter on the right
    for x in (7.2, 17.6):
        plank(x, -18.5, 3.9, .6, .6, 8.6, wood, .07)
        sweep([(x, -18.5, 6.8), (x, -16.8, 8.3)], .2, wood, 5)
    plank(12.4, -18.5, 8.15, 12, .5, .5, wood, .07)
    with at((12.4, -14, 9.7)):
        awning(12, 4.85, .95, "hullred:canvas", canvas, 9)
    plank(12.6, -16.4, 3.1, 7.4, 2.5, .34, wood, .07)
    for x in (9.4, 15.8):
        for y in (-17.3, -15.5):
            plank(x, y, 1.4, .42, .42, 3.4, dark, .04)
    plank(12.6, -16.4, 1, 6.8, 2, .25, wood, .04)
    for x, y, r, h, m in ((10.2, -16.5, .72, 1.7, "teal:ceramic"), (11.9, -16.2, .55, 1.25, "copper:ceramic"), (13.4, -16.6, .8, 1.5, "brick:ceramic"), (15.2, -16.3, .6, 1.9, "tan:ceramic")):
        vase(x, y, 3.27, r, h, m)
    vase(6.2, -16.4, 0, 1.15, 2.8, "copper:ceramic")
    vase(13.6, -16.2, 1.1, .62, 1.3, "brick:ceramic")
    lantern(5.6, -15.9, 8.4, (5.6, -14.1, 8.8))
    lantern(-5.6, -15.9, 8.4, (-5.6, -14.1, 8.8))
    # Barrel, crates and a rug on the line at the left
    barrel(-6.7, -16, 1.35, 3.5, True)
    crate(-9.8, -16, 0, 2.8, 7)
    crate(-9.7, -15.9, 2.75, 2, -12)
    sweep([(-17.6, -15.2, 7.8), (-14.6, -15.3, 7.45), (-11.4, -15.2, 7.8)], .07, rope, 4)
    for x, w, m, h, edge in ((-16, 2.5, "hullred:cloth", 4.2, "yellow:cloth"), (-13.2, 2, "darkred:cloth", 3.2, "cream:cloth")):
        plank(x, -15.3, 7.6-h/2, w, .16, h, m)
        for z in (7.3, 7.9-h):
            plank(x, -15.4, z, w, .1, .22, edge)
        for z in (.3, .5, .7):
            plank(x, -15.4, 7.6-h*z, w*.3, .1, w*.3, edge, 0, (0, 45, 0))
        for i in range(6):
            plank(x-w/2+.2+i*(w-.4)/5, -15.3, 7.35-h, .13, .1, .5, "cream:canvas")
    vase(-12.2, -15.7, 0, 1.05, 2.5, "copper:ceramic")
    vase(-14.4, -15.6, 0, .8, 1.7, "brick:ceramic")
    trunk_box(8.2, -17.2, 0, 2.2, 1.6, 1.5, "trunk:leather", 14)
    cyl((-16, -13.6, 7.7), .14, 3.4, dark, (90, 0, 0), 0, 6)
    # Mint sign over the door
    plank(0, -14.75, 10.95, 6.4, .5, 1.5, dark, .1)
    plank(0, -15.04, 10.95, 5.6, .2, .9, "g_mint")
    for x, y, w, h in ((-14.6, 13, 4, 1.6), (12, 10, 3.4, 1.4)):
        plank(x, y, 12+h/2, w, 3, h, iron, .1)
    drift([(-17, -14.6, 1.6), (17.6, 12, 1.9)])


def lattice(x, y, base, top, h, z0=0, floors=3, leg=.9):
    """Four legs that lean together, with cross pieces."""
    def corner(sx, sy, z):
        w = base+(top-base)*(z-z0)/h
        return (x+sx*w/2, y+sy*w/2, z)
    for sx in sides2:
        for sy in sides2:
            sweep([corner(sx, sy, z0-.4), corner(sx, sy, z0+h)], leg*.5, dark, section=[(-1, -1), (1, -1), (1, 1), (-1, 1)], angle=20)
    for i in range(floors):
        a, b = z0+h*i/floors+.3, z0+h*(i+1)/floors
        for sx in sides2:
            for sy in sides2:
                q = corner(sx, sy, b)
                box((q[0], q[1], q[2]), (leg*1.34, leg*1.34, leg*1.1), iron, 0)
        for p, q in (((-1, -1), (1, -1)), ((1, -1), (1, 1)), ((1, 1), (-1, 1)), ((-1, 1), (-1, -1))):
            sweep([corner(*p, b), corner(*q, b)], .32, wood, section=[(-1, -1), (1, -1), (1, 1), (-1, 1)], angle=20)
            sweep([corner(*p, a), corner(*q, b)], .23, wood, section=[(-1, -1), (1, -1), (1, 1), (-1, 1)], angle=20)
            sweep([corner(*q, a), corner(*p, b)], .23, wood, section=[(-1, -1), (1, -1), (1, 1), (-1, 1)], angle=20)


def pump():
    """Seen from far away: the only thing that stands higher than the dunes."""
    lattice(-5.4, 0, 7, 2.2, 23, floors=4)
    plank(-5.4, 0, 23.2, 3.2, 3.2, .5, wood, .08)
    with at((-5.4, -1.2, 26), (90, 0, 0)):
        lathe([(0, -1.6), (.8, -1.6), (.95, -.8), (.95, .4), (.5, .9), (0, 1)], [iron, "brick:rust", iron, iron, iron], n=12)
        for i in range(12):
            with at(rot=(0, 0, i*30+7)):
                loft([[(r, -w, .1+t-.1), (r, w, .1-t-.1), (r, w, -.02-t), (r, -w, -.02+t)] for r, w, t in ((1.7, .5, .22), (5.4, 1.16, .5))], ("hullD:rust", "brick:rust", "stoneD:rust")[i % 3], 20)
                sweep([(.7, 0, 0), (2, 0, 0)], .1, iron, 4)
        torus((0, 0, -.1), 3.4, .1, iron, n=24, k=4)
    sweep([(-5.4, -.2, 26), (-5.4, 4.6, 26.2)], .22, iron, 6)
    with at((-5.4, 6.2, 26.3), (90, 0, 90)):
        plate([(-1.9, -.5), (1.7, -1.5), (2.1, 0), (1.7, 1.5), (-1.9, .5)], .22, STRIPE, b=.05, seg=1)
    sweep([(-5.4, 0, 23), (-5.4, 0, .4)], .15, iron, 5)
    # Tank
    lattice(5.4, 0, 6.6, 5.6, 11, floors=2, leg=1.05)
    for i in range(6):
        plank(5.4, -3.2+i*1.28, 11.25, 7.7, 1.2, .5, wood if i % 2 else pale, .06)
    with at((5.4, 0, 11.5)):
        n = 16
        for i in range(n):
            a = i*360/n
            with at(rot=(0, 0, a)):
                plank(3.12, 0, 3.3, .42, 1.26, 6.6, (wood, dark, wood, pale)[i % 4], .06)
        cyl((0, 0, 6.2), 3, .3, dark, b=0, n=16)
        for z in (.8, 3.2, 5.6):
            lathe([(3.36, z-.2), (3.47, z-.16), (3.47, z+.16), (3.36, z+.2)], iron, n=16)
        lathe([(3.75, 6.6), (3.75, 6.85), (.6, 8.4), (.5, 8.9), (0, 9)], ["woodD:wood", "brick:rust", iron, iron], n=16, angle=20)
    pts = [(8.6, 0, 13), (9.8, 0, 13), (10.1, 0, 12.7), (10.1, 0, 1.2), (10.1, -.4, .7), (10.1, -1.4, .7)]
    sweep(pts, .42, iron, 8)
    for z in (4, 8.6, 12.3):
        cyl((10.1, 0, z), .6, .4, "brick:rust", b=.05, n=10)
    box((10.1, -1.9, .7), (1, .5, 1), iron, .1, seg=1)
    for x, y, r in ((-9, -3.2, 1.5), (-1.6, 3.4, 1.3), (1.8, -3.6, 1.4), (8.8, 3.6, 1.2), (2.4, 3.3, .9)):
        S.sculpt(S.boulder((x, y, r*.2), (r*1.4, r*1.2, r), 9, .28), (x-r, y-r, -.4), (x+r, y+r, r), STONE, 50, 18)
    # Trough
    for s in sides2:
        plank(7.6, -4.6+s*1, .8, 5.4, .26, 1.6, wood, .05)
        plank(7.6+s*2.6, -4.6, .8, .26, 2, 1.6, dark, .05)
    plank(7.6, -4.6, 1, 5, 1.8, .2, "glaze:ceramic")


BIG = {"GiantRibs": ribs, "DinoSkull": skull, "StoneHead": head, "PlaneFront": plane_front, "PlaneTail": plane_tail, "PlaneWing": wing_ramp,
       "TradingPost": trading, "WindPump": pump}


def soft_shade(tris, ground, reach):
    """Shade at the corners there are. The surfaces that are baked later bring the fine shadows, so nothing is cut up for them."""
    import kit
    solid = [t for t in tris if not t[2].startswith("g_")]
    tree = kit.BVHTree.FromPolygons([tuple(v) for p, *_ in solid for v in p], [(i, i+1, i+2) for i in range(0, len(solid)*3, 3)])
    rays, cache, out = kit._rays(30), {}, []
    for p, n, m, g in tris:
        face = (p[1]-p[0]).cross(p[2]-p[0]).normalized()
        if max(v.z for v in p) <= 0 or (face.z < -.97 and (p[0].z+p[1].z+p[2].z)/3 < .1):
            continue
        ao = []
        for v, k in zip(p, n):
            key = tuple(round(c, 2) for c in v)+tuple(round(c, 1) for c in k)
            if key not in cache:
                seen = [(d.dot(k), tree.ray_cast(v+k*.15, d, reach)[0]) for d in rays if d.dot(k) > .1]
                cache[key] = 1-sum(w for w, h in seen if h is not None)/max(1e-6, sum(w for w, _ in seen))*.8
            ao.append(cache[key])
        out.append((p, n, m, g, ao))
    return out


if __name__ == "__main__":
    import kit
    kit.shade = soft_shade
    kit.run(BIG)

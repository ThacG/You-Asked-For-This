"""Four houses of the old town, after assets/previews/Concept_City_Models1.png. The front wall is at y -5, awnings and stairs reach to -8, the back is at 8."""
import os
import sys

sys.path[:0] = [os.path.dirname(os.path.abspath(__file__))]
from town import *

W, D, CY = 34.4, 12, 1                         # the walls. Corner stones and cornices bring the house to 36 x 16


def lights(i):
    """What one sees behind the windows at the sides and the back."""
    return (GLOW, "tglassL:ceramic", GLOW, "tglass:ceramic", GLOW)[i % 5]


def sides_and_back(rows, trim, sash, ground=True, w=3.8, h=5.6, door=True):
    """Windows on the other walls: one row above the other at the sides, three wide at the back."""
    for i, z in enumerate(rows):
        for s in (1, 3):
            with wall(s, W, D, CY):
                window(.6 if s == 3 else -.6, z, w, h, trim, sash, lit=GLOW if s == 3 else lights(i+1), head=.7, soft=0)
        with wall(2, W, D, CY):
            for k, x in enumerate((-11, 0, 11)):
                if i or not door or k:
                    window(x, z, w, h, trim, sash, lit=lights(i*2+k*3), plain=True)
    if door:
        with wall(2, W, D, CY):
            box((-11, -.15, 4.5), (5, .4, 9), TIMBERD, .06, seg=1)
            box((-11, -.3, 9.4), (6.4, .8, .8), trim, .1, seg=1)
            box((-11, -.4, .3), (6.4, .8, .6), STONED, .1, seg=1)


def shell(top, m, x0, x1, z1=12.4, deep=2.2):
    """The walls, with a niche from x0 to x1 for the shop window."""
    yf = CY-D/2
    box((0, CY, (z1+top)/2), (W, D, top-z1), m, 0, seg=1)
    box((0, CY+deep/2, z1/2-.2), (W, D-deep, z1+.4), m, 0, seg=1)
    for a, b in ((-W/2, x0), (x1, W/2)):
        if b-a > .05:
            box(((a+b)/2, yf+deep/2, z1/2-.2), (b-a, deep, z1+.4), m, 0, seg=1)


def shopfront(x0, x1, dx, paint, trim, dw=5, h=11.8, deep=2.2, fill=None, bars=2, back=GLOW, low=2.9):
    """The painted wooden front of a shop: window, door at dx and the board for the name on top. In the front wall."""
    a, b = (x0+.8, dx-dw/2-.5) if dx > (x0+x1)/2 else (dx+dw/2+.5, x1-.8)
    top = 8.9
    box(((x0+x1)/2, -.35, h-1.2), (x1-x0+.5, 1, 2.4), paint, .1, seg=1)
    box(((x0+x1)/2, -.6, h+.15), (x1-x0+1.1, 1.6, .5), trim, .12, seg=1)
    box(((x0+x1)/2, -.9, h-1.2), (x1-x0-2, .16, 1.5), trim, .04, seg=1)
    for x in (x0+.4, x1-.4, dx-dw/2-.25, dx+dw/2+.25):
        if x0 < x < x1:
            box((x, -.3, 4.7), (.8 if x in (x0+.4, x1-.4) else .5, .9, 9.4), paint, .08, seg=1)
            box((x, -.4, .5), (1.1, 1.1, 1), paint, .08, seg=1)
    # under the window
    box(((a+b)/2, -.2, low/2), (b-a, .7, low), paint, .06, seg=1)
    n = max(2, round((b-a)/4))
    for i in range(n):
        box((a+(i+.5)*(b-a)/n, -.58, low/2), ((b-a)/n-.7, .14, low-1.1), trim, .05, seg=1)
    box(((a+b)/2, -.4, low+.12), (b-a+.2, 1.1, .3), trim, .06, seg=1)
    quad(a, b, low, top+.4, deep-.05, "twarm:plaster")
    quad(a+.2, b-.2, top-3.6, top+.2, deep-.12, back)
    for x, s in ((a, 1), (b, -1)):
        plank(x-s*.05, deep/2, (low+top)/2, .1, deep, top-low+.6, paint)
    plank((a+b)/2, deep/2, low-.05, b-a, deep, .2, "twoodL:planks")
    plank((a+b)/2, deep/2, top+.45, b-a, deep, .1, paint)
    for i in range(1, bars):
        plank(a+(b-a)*i/bars, -.1, (low+top)/2, .3, .4, top-low+.4, paint)
    plank((a+b)/2, -.1, top+.15, b-a, .4, .5, paint)
    if fill:
        fill(a, b, low+.1, top)
    # the door and the light above it
    plank(dx, deep/2, .15, dw, deep, .3, STONED)
    with at((dx, deep-.35, .3)):
        panel_door(0, 0, dw, 8.2, paint)
        quad(-dw/2, dw/2, 8.2, 9.2, -.1, GLOW)
    box((dx, -.75, .2), (dw+1, 1.7, .4), STONED, .08, seg=1)


def loaf(x, y, z, kind, k=1.):
    m = ("tbread:food", "tbreadD:food")[rnd.random() < .35]
    if kind == 0:                                       # round
        lathe([(.62*k, 0), (.72*k, .22*k), (.5*k, .5*k), (0, .62*k)], m, (x, y, z), n=8)
    elif kind == 1:                                     # long
        with at((x, y, z+.26*k), (0, 0, 90+u(-12, 12))):
            sweep([(-.85*k, 0, 0), (-.5*k, 0, .06), (.5*k, 0, .06), (.85*k, 0, 0)], [.12*k, .32*k, .32*k, .12*k], m, 6)
    else:                                               # a bun
        lathe([(.36*k, 0), (.42*k, .16*k), (.24*k, .36*k), (0, .4*k)], m, (x, y, z), n=6)


def bread(a, b, z0, z1):
    for r, (y, z) in enumerate(((.55, z0+.05), (1.2, z0+1.9), (1.45, z0+3.7))):
        if r:
            quad(a+.2, b-.2, z-1.1, z-.2, y+.75, GLOW)
            plank((a+b)/2, y+.1, z-.1, b-a-.2, 1.3 if r < 2 else 1, .18, "twoodL:planks")
        n = (7, 8, 7)[r]
        for i in range(n):
            loaf(a+(i+.5)*(b-a)/n, y-.1, z, ((0, 1, 2)[(i//2+r) % 3]), 1.12 if r < 2 else 1)


def bakery():
    rnd.seed(3)
    H = 33.4
    x0, x1 = -9.2, 16.2
    shell(H, BRICK, x0, x1)
    band(W, D, -.4, 2.2, .3, STONEB, CY, .14)
    corners(W, D, 1.8, 12.2, STONE, CY), corners(W, D, 13.4, H, STONE, CY)
    band(W, D, 12.2, 1.2, .42, STONE, CY, .12)
    with wall(0, W, D, CY):
        shopfront(x0, x1, 13, RED, REDD, fill=bread, bars=3)
        awning(x0+.2, x1-.2, 12, ("tred:cloth2", "tcream:cloth2"), -.6, 2.4, 2.4, 13)
        for x in (-4.5, 10.5):
            gooseneck(x, 14.4, 1.9)
        for z in (15.4, 24.8):
            for i, x in enumerate((-11, 0, 11)):
                window(x, z, 4.6, 6.2, STONE, TIMBERD)
                flower_box(x, z-1.3, 4.8)
        pot_plant(x0-1.2, -1.4, 1.1, 4.8), pot_plant(x1-.3, -1.4, .95, 4.6)
    sides_and_back((3.4, 14.6, 24.4), STONE, TIMBERD)
    cornice(W, D, H, STONE, CY, .5, 1.7, 1.75)
    frustum(W+.6, D+.6, H+1.7, 42.2, 3.4, SLATE, CY, 3)
    band(W-6.4, D-6, 42.1, .5, .35, LEAD, CY, .1)
    for x in (-6.6, 7.4):
        dormer(x, -4.7, H+1.7, 5, 6)
    for x in (-13.2, 13.2):
        chimney(x, CY+1.6, 38, 4.6, 3, 6.7)


def salon(a, b, z0, z1):
    for i in range(2):
        x = a+(i+.5)*(b-a)/2
        plate(arcpts(1, 0, 360, 12)[:-1], .12, "tskyw:ceramic", (x, 2, z0+4), (90, 0, 0), 0)
        torus((x, 1.88, z0+4), 1.02, .13, "tgold:metal", (90, 0, 0), 12, 5)
        box((x, 1, z0+1.5), (1.9, 1.3, .5), "tred:leather", .14, seg=1), box((x, 1.55, z0+2.5), (1.8, .4, 1.9), "tred:leather", .14, seg=1)
        for s in sides2:
            box((x+s*1.05, 1, z0+1.95), (.3, 1.3, .3), CHROME, .06, seg=1)
        cyl((x, 1, z0+.7), .22, 1.2, CHROME, b=0, n=8), cyl((x, 1, z0+.1), .7, .2, CHROME, b=.05, n=10)
    plank((a+b)/2, 1.7, z0+4.9, b-a-.3, .7, .14, "twoodL:planks")
    for i in range(9):
        cyl((a+.6+i*(b-a-1.2)/8, 1.65, z0+5.3), .16, .7, ("taquaD:ceramic", "tcream:ceramic", "tred:ceramic")[i % 3], b=0, n=6)


def pole(x, z, h=6.4):
    """The red, white and blue pole of every barber."""
    with at((x, -1.25, z)):
        plank(0, .7, .6, .5, 1.3, .4, CHROME), plank(0, .7, h-.6, .5, 1.3, .4, CHROME)
        n, rows = 12, 9
        r = .62
        cols = ("tcream:ceramic", "tred:ceramic", "tcream:ceramic", "tblue:ceramic")
        for k in range(n):
            pts = []
            for j in range(rows+1):
                t = j/rows
                pts.append([(r*cos(rad((k+q)*30+t*300)), r*sin(rad((k+q)*30+t*300)), .9+(h-1.8)*t) for q in (0, 1)])
            one(pts, cols[(k//3) % 4], 80)
        for z0, s in ((.9, -1), (h-.9, 1)):
            lathe([(.6, 0), (.82, .06), (.82, .34), (.6, .4), (.56, .62), (.3, .86), (0, .92)] if s > 0 else [(0, -.8), (.4, -.62), (.6, -.36), (.82, -.3), (.82, .02), (.6, .06)], "tgold:metal", (0, 0, z0), n=12)
        ico((0, 0, h+.35), .42, "tgold:metal", 1)


def barber():
    rnd.seed(5)
    H = 29.6
    x0, x1 = -9, 15.2
    shell(H, PLASTER, x0, x1)
    band(W, D, -.4, 2, .3, STONEB, CY, .14)
    corners(W, D, 1.6, H, STONE, CY, 2.3, 2.2, 1.35, .22)
    band(W, D, 12.6, .8, .36, STONE, CY, .1)
    with wall(0, W, D, CY):
        shopfront(x0, x1, 11.7, "tblue:coat", "tblueD:coat", fill=salon, bars=2)
        awning(x0+.2, x1-.2, 12.2, ("tblue:cloth2", "tblueD:cloth2"), -.6, 2.4, 2.2, 13)
        pole(16.3, 4.6)
        for z in (15, 22.8):
            for x in (-11, 0, 11):
                window(x, z, 4.4, 5.6, STONE, TIMBERD, head=.7)
                flower_box(x, z-1.3, 4.6)
        pot_plant(x0-1.4, -1.4, 1.05, 4.6)
        for x, z, w, h in ((-14.6, 12.2, 2.6, 4.4), (5.6, 21, 2.4, 3.4), (-5.6, 27, 3, 2), (15.4, 20.4, 1.6, 4)):
            brick_patch(x, z, w, h)
    for s, spots in ((3, ((-4.2, 6, 2.8, 5), (4.4, 14, 2, 4), (-4, 26, 3, 4.4), (4, 27.4, 2.4, 2.4))), (1, ((4, 7, 3, 4), (-4.2, 20, 2, 5))), (2, ((-6, 8, 4, 5), (6, 21, 4, 3.4)))):
        with wall(s, W, D, CY):
            for k in spots:
                brick_patch(*k)
    sides_and_back((3.4, 13.8, 22.6), STONE, TIMBERD, w=3.6, h=5.2)
    band(W, D, H, .7, .3, STONE, CY, .1), band(W, D, H+.7, .5, .55, STONEB, CY, .1)
    # A gabled roof with its ridge along the street
    r0, ridge = H+1.1, 37.4
    for s in sides2:
        yy = CY+s*(D/2+.75)
        a, b = [(-W/2-.5, yy, r0), (W/2+.5, yy, r0)], [(-W/2-.5, CY, ridge), (W/2+.5, CY, ridge)]
        one([a, b] if s < 0 else [a[::-1], b[::-1]], SLATE)
        n = 21
        for i in range(n):                                  # the lowest row of slates stands out
            w = (W+1)/n
            box((-W/2-.5+(i+.5)*w, yy+s*.02, r0+.05), (w-.08, 1.3, .3), SLATE, 0, (s*-44, 0, 0), seg=1)
    for s in sides2:
        x = s*(W/2+.02)
        tri = [(x, CY-D/2, r0-.4), (x, CY+D/2, r0-.4), (x, CY, ridge-.35)]
        one([[tri[0], tri[1]], [tri[2], tri[2]]] if s > 0 else [[tri[1], tri[0]], [tri[2], tri[2]]], PLASTER)
        for k in sides2:
            bar((s*(W/2+.3), CY+k*(D/2+.85), r0-.05), (s*(W/2+.3), CY, ridge+.05), .55, STONE, .5)
    bar((-W/2-.6, CY, ridge+.1), (W/2+.6, CY, ridge+.1), .6, LEAD)
    dormer(1, -4.6, H+.9, 5, 5.8, depth=5.4)
    chimney(-12.4, CY+.6, 34.4, 4.6, 3, 6.2), chimney(14.4, CY+.6, 33.6, 3.6, 3, 6.4, pots=2)


def tank(x, y, z):
    """The water tank on the roof, out of old staves."""
    with at((x, y, z)):
        for sx in sides2:
            for sy in sides2:
                bar((sx*2.4, sy*2.4, 0), (sx*2, sy*2, 3.6), .4, IRON)
        for s in range(4):
            with at(rot=(0, 0, 90*s)):
                bar((-2.4, -2.35, .2), (2, -2, 3.4), .18, IRON), bar((2.4, -2.35, .2), (-2, -2, 3.4), .18, IRON)
        box((0, 0, 3.6), (5.6, 5.6, .5), TIMBERD, .06, seg=1)
        n = 18
        for i in range(n):
            a = i*360/n
            with at(rot=(0, 0, a)):
                box((0, -2.75, 6.4), (.95, .3, 5.2+u(-.1, .1)), ("ttank:planks", "twood:planks", "ttank:planks")[i % 3], 0, seg=1)
        for zz in (4.6, 6.2, 7.8):
            lathe([(2.96, zz-.12), (2.96, zz+.12)], IRON, n=18)
        lathe([(3.3, 8.8), (3.3, 9.1), (.5, 11), (.3, 11.1), (.3, 11.5), (0, 11.6)], ["ttank:planks", "tironL:ironwork"]+[IRONL]*3, n=16, angle=20)


def fire_escape():
    rnd.seed(7)
    H = 42
    box((0, CY, H/2), (W, D, H), BRICK, 0, seg=1)
    box((0, CY, 5.6), (W+.06, D+.06, 11.4), STONEB, 0, seg=1)
    band(W, D, -.4, 2.6, .3, STONEB, CY, .14)
    corners(W, D, 12.2, H-.2, STONE, CY, 2.5, sides=((-1, -1), (1, -1))), corners(W, D, 2.2, 11.4, STONE, CY, 2.3)
    band(W, D, 11.4, .8, .34, STONE, CY, .1)
    rows = (13.2, 20.6, 28, 35.2)
    with wall(0, W, D, CY):
        for i, z in enumerate(rows):
            for x in (-11.6, -2.6, 6.4, 13):
                if x == -2.6 or x == -11.6 or x > 0:
                    window(x, z, 3.7, 4.9, STONE, "tblack:paintwood", head=.7, soft=0, blind=(None, "tcurtain:cloth", "tcream:cloth")[(int(x)+i*2) % 3])
        for x, z in ((-11.6, 13.4), (-2.6, 20.8), (-11.6, 28.2), (-2.6, 35.4)):      # air conditioners
            box((x, -.95, z+.75), (2.6, 1.7, 1.5), "tstoneL:rustpaint", .1, seg=1)
            for k in range(4):
                plank(x, -1.83, z+.35+k*.27, 2.1, .08, .12, IRONL)
        for x in (-11.6, 12.4):
            window(x, 3.8, 3.9, 5.4, STONE, "tblack:paintwood", head=.7)
        # entrance with a round top
        w, top = 5.2, 8.2
        for s in sides2:
            box((s*(w/2+.6), -.3, top/2), (1.2, 1.1, top), STONE, .12, seg=1)
        for i in range(7):
            a = 90*(i+.5)/3.5
            with at(((w/2+.6)*cos(rad(a)), -.32, top+(w/2+.6)*sin(rad(a))), (0, 90-a, 0)):
                box((0, 0, 0), (1.42, 1.2 if i != 3 else 1.6, 1.25), (STONE, STONEB)[i % 2], 0, seg=1)
        plate([(-w/2, 0), (w/2, 0)]+arcpts(w/2, 0, 180, 8), .1, GLOW, (0, -.04, top), (90, 0, 0), 0)
        for a in (45, 90, 135):
            bar((0, -.2, top), (w*.47*cos(rad(a)), -.2, top+w*.47*sin(rad(a))), .16, IRON)
        for s in sides2:
            panel_door(s*w/4, .8, w/2-.06, top-.9, "tblack:coat", knob=-s)
        for i in range(2):
            box((0, -.8-.45*(1-i), .25+.45*i), (w+3-i*1.2, 1.9, .5), STONE, .1, seg=1)
        for s in sides2:
            with at((s*4.2, 0, 7.4)):
                wall_lamp(0, 0, k=.8)
            railing((s*5.4, -2.7, 0), (s*17.4, -2.7, 0), 3.2, step=2), railing((s*5.4, -2.7, 0), (s*5.4, -.4, 0), 3.2, step=1.2)
        # platforms in front of the two right windows, stairs from one to the next
        a, b, out = 3.6, 16.2, 2.75
        for i, z in enumerate(rows):
            zz = z-.75
            for y in (-.15, -out):
                plank((a+b)/2, y, zz, b-a, .22, .36, IRON)
            for k in range(5):
                plank((a+b)/2, -.5-k*.5, zz+.1, b-a, .28, .12, IRON)
            for x in (a, (a+b)/2, b):
                plank(x, -out/2, zz, .22, out, .36, IRON)
                bar((x, -.1, zz-2), (x, -out+.3, zz-.1), .2, IRON)
            for t in (1.5, 2.9):
                plank((a+b)/2, -out, zz+t, b-a+.2, .17, .17, IRON)
                for x in (a, b):
                    plank(x, -out/2, zz+t, .17, out, .17, IRON)
            for k in range(11):
                plank(a+(b-a)*k/10, -out, zz+1.5, .16 if k % 5 else .26, .16 if k % 5 else .26, 3, IRON)
            if i < 3:
                s = 1 if i % 2 else -1
                p, q = Vector(((a+b)/2+s*4.6, 0, zz+.1)), Vector(((a+b)/2-s*2.8, 0, rows[i+1]-.7))
                for y in (-1.3, -2.45):
                    bar(p+Vector((0, y, 0)), q+Vector((0, y, 0)), .2, IRON, .34)
                    bar(p+Vector((0, y, 2)), q+Vector((0, y, 2)), .14, IRON)
                    bar(p+Vector((0, y, 0)), p+Vector((0, y, 2)), .14, IRON)
                for k in range(9):
                    c = p+(q-p)*((k+.5)/9)
                    plank(c.x, -1.88, c.z, .62, 1.1, .12, IRON)
        for x in (a+1, a+2.2):                              # the ladder that hangs down
            bar((x, -out+.1, 6.6), (x, -out+.1, rows[0]-.8), .16, IRON)
        for k in range(6):
            plank(a+1.6, -out+.1, 7+k, 1.2, .13, .13, IRON)
    sides_and_back((4, 13.4, 20.8, 28.2, 35.4), STONE, "tblack:paintwood", w=3.5, h=4.7)
    cornice(W, D, H-.4, STONE, CY, .5, 1.9, 2.4, sides=(0, 3, 1))
    band(W, D, H+1.4, .7, .1, BRICKD, CY, 0), band(W, D, H+2, .45, .3, STONE, CY, .1)
    one([[(-W/2, CY-D/2, H+2.47), (W/2, CY-D/2, H+2.47)], [(-W/2, CY+D/2, H+2.47), (W/2, CY+D/2, H+2.47)]], "tironL:concrete")
    tank(7, CY+.6, H+1.9)
    for x, y, h, r in ((-13.4, 0, 3, .8), (-9.4, 1.6, 2.2, .55), (-15, 4, 2.4, .5)):
        lathe([(r, 0), (r, h), (r*1.5, h+.1), (r*1.5, h+.5), (r*.5, h+1), (0, h+1.05)], IRONL, (x, y, H+2.3), n=8)
    box((-3, 3, H+3.4), (5, 4, 2.4), BRICKD, 0, seg=1), box((-3, 3, H+4.7), (5.6, 4.6, .4), STONED, .08, seg=1)


def brownstone():
    """The front is further back than its neighbours, so that the stairs have room."""
    rnd.seed(9)
    H, d, cy = 34.4, 9.8, 2.3
    box((0, cy, H/2), (W, d, H), BROWN, 0, seg=1)
    trim, trimd = "tbrownS:sett", "tbrownD:sett"
    corners(W, d, 0, H, trim, cy, 2.4, 2, 1.3, .2)
    band(W, d, -.3, 1.3, .3, trimd, cy, .1), band(W, d, 5.2, .8, .4, trim, cy, .12), band(W, d, 16.6, .6, .3, trim, cy, .1), band(W, d, 25.4, .6, .3, trim, cy, .1)
    fl = ("tpurple:leaf", "tpink:leaf", "twhite:leaf")
    door_x = -8.6
    with wall(0, W, d, cy):
        for i, z in enumerate((7.9, 18.4, 27)):
            for x in (-11.4, 0, 11.4) if i else (2.4, 11.8):
                h = 6 if i < 2 else 5.4
                window(x, z, 4.4, h, trim, "twoodD:paintwood", head=1)
                box((x, -.5, z+h+1.15), (7, 1.3, .5), trimd, .12, seg=1)
                for s in sides2:
                    box((x+s*2.8, -.5, z+h+.5), (.6, .9, 1), trim, .08, seg=1)
                if i < 2:
                    flower_box(x, z-1.35, 4.8, fl)
        for x in (2.4, 11.8):
            window(x, 1.6, 4, 2.9, trim, "twoodD:paintwood", plain=True)
        # door at the top of the stairs
        z, w, top = 5.8, 5, 6.6
        for s in sides2:
            box((door_x+s*(w/2+.65), -.35, z+top/2+.3), (1.3, 1.3, top+.6), trim, .14, seg=1)
        for i in range(7):
            a = 90*(i+.5)/3.5
            with at((door_x+(w/2+.6)*cos(rad(a)), -.4, z+top+(w/2+.6)*sin(rad(a))), (0, 90-a, 0)):
                box((0, 0, 0), (1.4, 1.3 if i != 3 else 1.8, 1.3), (trim, trimd)[i % 2], .1, seg=1)
        plate([(-w/2, 0), (w/2, 0)]+arcpts(w/2, 0, 180, 8), .1, GLOW, (door_x, -.04, z+top), (90, 0, 0), 0)
        plank(door_x, -.2, z+top, w, .4, .35, "tblack:coat")
        for s in sides2:
            panel_door(door_x+s*w/4, z, w/2-.05, top-.1, "tblack:coat", knob=-s)
        with at((door_x-4.4, 0, z+4.4)):
            wall_lamp(0, 0, k=.95)
        # the stairs
        n, run_ = 9, 5.35
        for i in range(n):
            y = -run_+i*(run_-1.4)/(n-1)
            t = z*(i+1)/n
            box((door_x, y/2, t/2), (6.2, -y, t), trim, .06, seg=1)
        for s in sides2:
            x = door_x+s*3.5
            box((x, -run_+.35, 1), (1, .9, 2.4), trimd, .1, seg=1), box((x, -run_+.35, 2.3), (1.25, 1.1, .3), trim, .06, seg=1)
            p, q = Vector((x, -run_+.35, 2.3)), Vector((x, -.6, z+1.2))
            bar(p+Vector((0, 0, -.9)), q+Vector((0, 0, -.6)), .75, trimd, 1)
            bar(p+Vector((0, 0, 2.2)), q+Vector((0, 0, 2.2)), .28, IRON)
            for k in range(8):
                c = p+(q-p)*(k/7)
                bar(c-Vector((0, 0, .4)), c+Vector((0, 0, 2.2)), .3 if k in (0, 7) else .15, IRON)
            ico(p+Vector((0, 0, 2.7)), .34, IRON, 1)
        for x0, x1 in ((-17.5, door_x-4.2), (door_x+4.2, 17.5)):
            railing((x0, -run_+.2, 0), (x1, -run_+.2, 0), 3.4, step=1.1)
            for i in range(max(2, round((x1-x0)/2.4))):
                k = max(2, round((x1-x0)/2.4))
                x = x0+(i+.5)*(x1-x0)/k
                leaves(x, -run_+1.7, 1.1, (1.35, 1.1, 1.15), seed=i)
                for j in range(2):
                    ico((x+u(-.8, .8), -run_+.9+u(0, .8), 2.1+u(-.2, .1)), .28, fl[(i+j) % 3], 0, angle=80)
    # sides, back and roof
    for i, z in enumerate((8, 18.4, 27)):
        for s in (1, 3):
            with wall(s, W, d, cy):
                window(0, z, 3.6, 5.4, trim, "twoodD:paintwood", lit=GLOW if i != 1 else lights(s), soft=0)
        with wall(2, W, d, cy):
            for k, x in enumerate((-11, 0, 11)):
                window(x, z, 3.8, 5.4, trim, "twoodD:paintwood", lit=lights(i+2*k), plain=True)
    dark_ = "tcorn:coat"
    cornice(W, d, H-1.2, dark_, cy, .5, 2.6, 2.1, sides=(0, 1, 3))
    with wall(0, W, d, cy):
        for x in (-16.4, -5.6, 5.6, 16.4):
            box((x, -.5, H-1.4), (.9, 1.1, 2.6), dark_, .12, seg=1)
    one([[(-W/2, cy-d/2, H+1.42), (W/2, cy-d/2, H+1.42)], [(-W/2, cy+d/2, H+1.42), (W/2, cy+d/2, H+1.42)]], "tironL:concrete")
    box((9, cy+1, H+2.2), (4, 3.4, 1.7), IRONL, .1, seg=1)


MODELS = {"BakeryHouse": bakery, "BarberHouse": barber, "FireEscapeHouse": fire_escape, "BrownstoneHouse": brownstone}

if __name__ == "__main__":
    run(MODELS)

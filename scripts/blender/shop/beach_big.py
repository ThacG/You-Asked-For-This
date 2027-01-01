"""The big pieces of the beach, built after assets/previews/Concept_Beach_Models1.png."""
import os
import sys

sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [here, os.path.join(here, "../boss_desk")]
from coast import *

ROCK, ROCKD, GREEN_ = "greyrock:cliff", "greyrockD:cliff", "meadow:leaf"
CASTLE = "castle:sandblocks"
PANEL = "cream:carved"


def tiles(r, c, s):
    return rnd.choice(("hullred:adobe", "hullred:adobe", "brick:adobe", "redrock:adobe"))


def lighthouse():
    """Shines whether or not somebody is out there. The keeper has gone home at five."""
    rnd.seed(4)
    plan = [(-17, 3.4, 5.4, 6, 5.8), (-17.4, -2.6, 5, 5.6, 6.8), (-15.4, -8.4, 5.4, 5.4, 5.6), (-10.8, -11.4, 5, 5, 6.6), (-10, -14, 4.4, 3.6, 3.8), (-5.6, -12.6, 5, 5.2, 6), (-.4, -13.6, 5.2, 5, 5), (4.8, -12.8, 5, 5.2, 6.8), (5.4, -15, 4.4, 3.2, 4), (9.8, -11, 5, 5.4, 7), (14.2, -8, 5, 5.4, 6.2), (17.2, -3, 5, 5.4, 7.2), (17.6, 2.6, 4.8, 5.4, 6), (15.6, 8.4, 5.6, 5.6, 6.8),
            (10, 12.4, 6, 5.4, 6), (4, 13.6, 6, 5, 7), (-2.4, 13.4, 6, 5, 6), (-8.6, 12, 6, 5.4, 7), (-14, 8.6, 6, 6, 6.4), (-9, -4, 15, 14, 7.7), (4, -4.6, 15, 13, 7.8), (9, 4, 14, 13, 7.8), (-2, 5, 18, 14, 7.7), (-10, 4, 11, 12, 7.6)]
    parts = [S.courses(S.boulder((x, y, h/2-1), (w*1.06, d*1.06, h+2), 7, .3, .7, (u(-4, 4), u(-4, 4), u(-20, 20))), (h*u(.3, .6),), .2, .16, i) for i, (x, y, w, d, h) in enumerate(plan)]
    def cap(m):
        inside = max((h-(.5+.5*abs(sin(m[0]*1.3+m[1]*.9))) for x, y, w, d, h in plan[-5:] if abs(m[0]-x) < w*.47 and abs(m[1]-y) < d*.47), default=99)
        return GREEN_ if m[2] > inside and m[2] > 4 else ROCKD if m[2] < .9 else None
    S.sculpt(S.rough(S.join(*parts, k=.06), .11, 3, 2), (-20, -17, -.5), (20, 17, 9), ROCK, 5400, 230, tone=cap)
    for i in range(12):
        a, r = i*30+u(-9, 9), u(1, 2)
        hewn((19.4*cos(rad(a))*.93, 16*sin(rad(a))*.95, r*.4), (r*1.7, r*1.4, r*1.4), ROCK, 60, 22, 4, .08, .8, (0, 0, u(0, 90)), 1)
    # The tower, painted courses of stone
    X, Y, Z0, Z1 = 6.4, 2.2, 7, 36
    R = lambda z: 7.9-2.7*((z-Z0)/(Z1-Z0))**.8
    profile, mats, n = [], [], 18
    for i in range(n):
        a, b = Z0+(Z1-Z0)*i/n, Z0+(Z1-Z0)*(i+1)/n
        m = "hullred:carved" if (i*5//n) % 2 == 0 else PANEL
        lift = u(-.05, .06)
        profile += [(R(a)+lift, a+.05), (R(b)+lift, b-.07), (R(b)-.13, b)]
        mats += [m, "greyrockD:carved", "greyrockD:carved"]
    with at((X, Y, 0)):
        lathe(profile, mats[:len(profile)-1], n=28, angle=40)
        for z, a in ((14, -128), (14, -52), (21, -76), (21, -150), (28, -112), (28, -36), (24, 90)):
            with at((0, 0, z), (0, 0, a+90)):
                r = R(z)
                arched(0, -r+.02, -1, 1.15, 2.1, "g_warm", "greyrock:carved")
        # Balcony on brackets
        STACK.append(STACK[-1] @ Matrix.Translation((0, 0, -8.6)) @ Matrix.Diagonal((1.2, 1.2, 1.09, 1)))
        lathe([(4.4, 38.4), (4.85, 38.8), (5, 39.6), (6.7, 40.4), (6.9, 40.4), (6.9, 41.1), (0, 41.1)], ["hullred:rustpaint"]*3+["woodM:rust"]*3, n=28)
        for i in range(14):
            with at(rot=(0, 0, i*360/14)):
                box((5.5, 0, 39.4), (2.3, .34, .5), "woodD:rust", 0, (0, -38, 0), seg=1)
                plank(6.55, 0, 42.3, .2, .2, 2.5, "woodD:rust")
                ico((6.55, 0, 43.6), .24, "woodD:rust", 0)
        for z in (42.2, 43.4):
            torus((0, 0, z), 6.55, .12, "woodD:rust", n=28, k=5)
        # Lamp room, lamp and copper dome
        lathe([(4.1, 41), (4.1, 42.2), (3.95, 42.2)], "woodM:rust", n=20)
        lathe([(3.5, 42.2), (3.5, 47.8)], "g_warm", n=20)
        for i in range(10):
            with at(rot=(0, 0, i*36+9)):
                plank(3.7, 0, 45, .34, .3, 5.8, "woodD:rust", .04)
        for z in (43.9, 46):
            torus((0, 0, z), 3.68, .13, "woodD:rust", n=20, k=4)
        lathe([(3.5, 47.6), (4.7, 47.6), (4.9, 48), (4.6, 48.5), (4.3, 48.9), (3.6, 50.3), (2.3, 51.6), (1, 52.3), (.55, 52.6), (.5, 53.4), (.95, 53.9), (.95, 54.4), (.4, 55), (.13, 55.3), (.1, 57.6), (0, 57.8)], "trunk:rust", n=20, angle=36)
        for i in range(10):
            a = i*36
            sweep([(q*cos(rad(a)), q*sin(rad(a)), z) for q, z in ((4.62, 48.5), (3.75, 50.3), (2.4, 51.75), (1, 52.45))], .13, "woodD:rust", 4)
        STACK.pop()
        # A little porch with the red door, turned to the right front
        with at((0, -.9, 7.3), (0, 0, 34)):
            box((0, -7.6, 2.1), (4.2, 3.6, 5), PANEL, .12, seg=1)
            with at((0, -7.6, 4.5)):
                pitched(4.2, 3.6, 1.7, .5, tiles, 3, 4, .24, .35)
            clad(-2, 2, 4.4, 0, -9.4, (PANEL,), 1.2, .1, top=lambda x: 6-abs(x)*.8)
            plank(0, -9.5, 1.7, 2.2, .3, 3.9, "hullred:planks", .06)
            for s in sides2:
                plank(s*1.3, -9.55, 1.8, .4, .5, 4.2, "greyrock:carved", .06)
            plank(0, -9.55, 3.9, 3, .5, .4, "greyrock:carved", .06)
            ico((.75, -9.75, 1.7), .15, "brass:metal", 1)
    # The keeper's cottage
    with at((-10.2, -3, 7.2), (0, 0, 4), 1.12):
        W, D, H = 12.4, 9, 6
        box((0, 0, H/2-.4), (W, D, H+.8), PANEL, .15, seg=1)
        plank(0, 0, .1, W+.6, D+.6, 1.1, "greyrock:carved", .15)
        with at((0, 0, H), (0, 0, 90)):
            pitched(D, W, 4.2, .8, tiles, 6, 10, .28, .5)
            for face in (-1, 1):
                top = lambda x: 4.15*(1-abs(x)/(D/2))
                for i in range(6):
                    x0, x1 = -D/2+i*D/6, -D/2+(i+1)*D/6
                    with at((0, face*(W/2-.02), 0), (90, 0, 0) if face < 0 else (90, 0, 180)):
                        q = [(x0, -.1), (x1, -.1), (x1, max(0, top(x1))), (x0, max(0, top(x0)))]
                        plate(q, .2, PANEL, (0, 0, -.1), b=0)
            with at((0, -W/2-.02, 0)):
                pane(0, 0, 1.5, 1.2, 1.2, "woodM:paintwood", sill=False)
            gable_trim(D, 4.2, .8, -W/2-.4, "trunk:paintwood", .5, .3)
            gable_trim(D, 4.2, .8, W/2+.4, "trunk:paintwood", .5, .3)
        for x in (-3.6, 3.4):
            pane(x, -D/2, 3.2, 2.3, 2.3, "woodM:paintwood")
        plank(0, -D/2-.15, 2.2, 1.9, .3, 3.9, "hullred:planks", .06)
        for s in sides2:
            plank(s*1.12, -D/2-.2, 2.3, .34, .5, 4.2, "woodM:paintwood", .05)
        plank(0, -D/2-.2, 4.3, 2.6, .5, .36, "woodM:paintwood", .05)
        with at((W/2, 0, 0), (0, 0, 90)):
            pane(-1.6, 0, 3.2, 1.8, 2.2, "woodM:paintwood")
        with at((-W/2, 0, 0), (0, 0, -90)):
            pane(1, 0, 3.2, 1.8, 2.2, "woodM:paintwood")
        with at((-3.9, 1.2, H+2.6)):
            plank(0, 0, 1.2, 1.9, 1.7, 4.6, PANEL, .1)
            plank(0, 0, 3.4, 2.3, 2.1, .5, "greyrock:carved", .08)
            for s in sides2:
                cyl((s*.45, 0, 4.2), .34, 1.3, "hullred:ceramic", b=.06, n=9)
    for x, y, n, l in ((-17.6, -4, 15, 4), (-16.4, 4.4, 12, 3.6), (-1.6, -8, 12, 3), (14, -6.4, 10, 2.4)):
        broad(x, y, 6.4 if abs(x) > 12 else 7.4, n, l)
    for x, y, z in ((-15.6, -7.4, 7.2), (-14.2, -8, 6.6), (-17, -6.8, 7.8), (-15.2, -7, 8.2)):
        bloom(x, y, z, .8, rot=(62, 0, u(-25, 25)))
    for x, y in ((-4.4, -12.6), (3.4, -12), (11, -9), (-10, -10.6), (15, 2)):
        tuft(x, y, 1.8, 12, 1, ("meadow:hay", "frond:hay"), 6)


BOW, WPAINT = "hullred:paintwood", "cream:paintwood"


def ship():
    """Ran aground during a video call. One can run through where it broke."""
    rnd.seed(11)
    X0, X1 = -21, 21
    # Stations of the hull: half width, keel and deck, both as heights over the ground before it tipped over
    def form(x):
        t = (x-X0)/(X1-X0)
        half = 7.6*min(1, (t/.3))**.55*(1 if t < .72 else 1-.42*((t-.72)/.28)**2)
        keel = .2+5.4*max(0, 1-t/.2)**1.6+3.4*max(0, (t-.8)/.2)**1.5
        deck_ = 13.2+4.6*max(0, 1-t/.42)**1.5+1.2*max(0, (t-.75)/.25)
        return max(.35, half), keel, deck_
    def skin(x, f, side, inset=0.):          # f 0 keel, 1 rail
        half, keel, top = form(x)
        bulge = sin(min(1, f*1.32)*pi/2)**.62*(1+.1*f)
        return Vector((x, side*max(.05, half*bulge-inset), keel+(top-keel)*f**1.12+inset*.35*(1-f)))
    hole = Vector((4.4, 0, 4.4))
    def open_(x, z, side, more=0.):
        wave = 1+.13*sin(atan2(z-hole.z, x-hole.x)*5+side)
        return ((x-hole.x)/(7*wave+more))**2+((z-hole.z)/(8.1*wave+more))**2 < 1 or (z < 3.6 and abs(x-hole.x) < 6.6+more)
    n, long = 10, 14
    xs = [X0+(X1-X0)*i/long for i in range(long+1)]
    with at((0, 0, -.4), (0, 6, 0)), at((0, 0, 0), (-7, 0, 0)):
        for side in sides2:
            for j in range(n):
                f0, f1 = j/n, (j+1)/n
                tone = BOW if j < 4 else WPAINT if j < 6 else BOW if j < 9 else "trunk:planks"
                run = []
                fine = [X0+(X1-X0)*i/42+(u(-.35, .35) if 0 < i < 42 else 0) for i in range(43)]
                def lay(run):
                    k = 0
                    while k < len(run)-1:
                        part = run[k:k+rnd.randint(7, 11)+1]
                        if len(part) < 2:
                            break
                        lift = u(-.06, .1)
                        rows = []
                        for x in part:
                            a, b = skin(x, f0+.006, side), skin(x, f1-.006, side)
                            o = Vector((0, side, -.25)).normalized()
                            rows.append([a+o*lift, b+o*(lift+.07), b-o*.36, a-o*.36])
                        rows[0] = [v+Vector((.05, 0, 0)) for v in rows[0]]
                        m = tone if rnd.random() > .12 else rnd.choice(("woodM:planks", WPAINT, BOW))
                        loft(rows, m, 34)
                        k += len(part)-1
                for x in fine:
                    p = skin(x, (f0+f1)/2, side)
                    if open_(x, p.z, side) or (j == 7 and side < 0 and -13 < x < -10.6) or (j == 2 and side < 0 and -16 < x < -14.4):
                        lay(run)
                        run = []
                    else:
                        run.append(x)
                lay(run)
            # Rail and rubbing strake
            for f, r in ((1.0, .42), (.62, .3)):
                pts = [skin(x, f, side, -.18) for x in xs]
                if f < .9:
                    parts = [[p for p in pts if p.x < -3], [p for p in pts if p.x > 12]]
                else:
                    parts = [pts]
                for q in parts:
                    if len(q) > 1:
                        sweep(q, r, "woodD:beam", section=[(-1, -.8), (1, -.8), (1, .8), (-1, .8)], angle=30)
        # Stem, keel and stern board
        sweep([(X0-.1, 0, 18.4), (X0-.5, 0, 14), (X0-.1, 0, 9.4), (X0+1.8, 0, 5.2), (X0+5.4, 0, 1.6), (-9, 0, .2)], .62, "woodD:beam", section=[(-1, -.8), (1, -.8), (1, .8), (-1, .8)], angle=30)
        half, keel, top = form(X1)
        plate([(-half*.5, keel+.2), (half*.5, keel+.2), (half*1.02, keel+(top-keel)*.55), (half*1.05, top), (-half*1.05, top), (-half*1.02, keel+(top-keel)*.55)], .4, BOW, (X1+.05, 0, 0), (90, 0, 90), .05, seg=1)
        for z in (.66, .8):
            plank(X1+.5, 0, keel+(top-keel)*z, .2, half*1.9, .42, WPAINT, .04)
        # Round frames where it broke, and dark planks between them
        for i, y in enumerate((-6.1, -3.6, -1.2, 1.2, 3.6, 6.1)):
            k = 1+(.05 if i % 2 else 0)
            seg = [(hole.x+6.9*k*cos(rad(a)), y+u(-.1, .1), hole.z+7.6*k*sin(rad(a))) for a in np.linspace(-46+u(-6, 12), 226+u(-12, 6), 17)]
            sweep(seg, 1, "woodD:beam", section=[(-.55, -.42), (.55, -.42), (.55, .42), (-.55, .42)], angle=30)
        for a in range(-24, 208, 13):
            if rnd.random() < .8:
                y0, y1 = -6.6+u(0, 2.4), 6.6-u(0, 2.4)
                with at((hole.x+7.75*cos(rad(a)), (y0+y1)/2, hole.z+8.5*sin(rad(a))), (0, -a, 0)):
                    plank(0, 0, 0, .3, y1-y0, 1.75, rnd.choice(("woodD:planks", "trunk:planks")))
        for i in range(12):                     # torn plank ends around the hole
            a = -14+i*19
            for s in sides2:
                with at((hole.x+8.6*cos(rad(a)), s*(7.2 if a < 150 and a > 30 else 7), hole.z+9*sin(rad(a))), (0, -a+u(-26, 26), 0)):
                    plank(-.6, 0, 0, u(1.6, 3), .3, .7, rnd.choice((BOW, "woodM:planks", WPAINT)), .03)
        # Deck in three parts, and the beams that still hold them together
        def boards(a, b, step=1.5):
            x = a
            while x < b:
                h, _, t = form(x+step/2)
                plank(x+step/2, 0, t-1.7, step-.08, h*2.06, .34, rnd.choice(("woodL:planks", "trunk:planks", "woodM:planks")), 0, (0, u(-1.4, 1.4), 0))
                x += step
        boards(X0+2.4, -1.4)
        boards(-1.4, 12, 1.5)
        boards(12, X1)
        for y in (-4.8, 0, 4.8):
            plank(5, y, 10.95, 17.6, .8, .8, "woodD:beam", .08, (0, u(-1, 1), 0))
        # Wheelhouse
        with at((14.4, 0, 11.6), (0, 0, 0)):
            box((0, 0, 1.6), (9.6, 9.4, 3.2), WPAINT, .1, seg=1)
            plank(0, 0, 3.3, 10, 9.8, .4, BOW, .06)
            for sx, sy in ((-1, -1), (1, -1), (-1, 1), (1, 1)):
                plank(sx*4.4, sy*4.3, 5, .8, .8, 3.4, WPAINT, .06)
            for x in (-1.5, 1.5):
                for s in sides2:
                    plank(x, s*4.4, 5, .5, .5, 3.2, WPAINT, .04)
            for y in (-1.5, 1.5):
                for s in sides2:
                    plank(s*4.5, y, 5, .5, .5, 3.2, WPAINT, .04)
            box((0, 0, 5), (8.6, 8.2, 3.1), "screen:ceramic", 0)
            for z in (3.6, 6.5):
                for s in sides2:
                    plank(0, s*4.42, z, 9, .4, .36, WPAINT, .04)
                    plank(s*4.52, 0, z, .4, 8.6, .36, WPAINT, .04)
            box((0, 0, 7), (11.4, 11, .7), BOW, .2, seg=1)
            box((0, 0, 7.45), (10.2, 9.8, .3), "cream:rustpaint", .1, seg=1)
            lathe([(1, 7.4), (1, 8.1), (.82, 8.2), (.8, 10.4), (1, 10.5), (1, 11.1), (.7, 11.1), (.66, 10), (0, 10)], ["charcoal:rust", "charcoal:rust", "marine:rustpaint", iron, iron, iron, "ink:metal", "ink:metal"], (1.6, 1.6, 0), n=14)
            for x, y, h in ((-3.8, -3.4, 1.7), (4, 3, 1.4)):
                cyl((x, y, 7.4+h/2), .22, h, "woodD:rust", b=0, n=8)
                ico((x, y, 7.5+h), .34, "woodD:rust", 1)
            plank(-4.95, -2.6, 2.9, .3, 2.4, 5, "woodD:planks", .05)
            buoy_ring(1.2, -4.95, 1.75, .95, .26, line=False)
        # Mast with its rigging
        sweep([(-3.6, 0, 9.6), (-2.6, 0, 20), (-1.5, 0, 30.4)], [.62, .52, .34], "woodM:beam", 9)
        for z in (15, 21, 26.6):
            torus((-3.7+(z-9)*.1, 0, z), .56, .16, iron, n=10, k=5)
        sweep([(-9.2, 0, 21.6), (-2.4, 0, 22.6), (2.4, 0, 23.4)], [.26, .3, .24], "woodM:beam", 7)
        sweep([(-3.2, 0, 14.4), (-10.4, .4, 19.2)], .3, "woodM:beam", 7)
        cyl((-1.55, 0, 28.2), .85, .5, iron, b=.08, n=10)
        lines = [((-1.6, 0, 29.4), (X0+.2, 0, 18.4), .8), ((-1.6, 0, 29.4), (18, 0, 15), 1.6), ((-1.9, 0, 27), (12, -4.6, 18.6), 1), ((-9.2, 0, 21.4), (-15, -4.6, 17), .4), ((-9.2, 0, 21.4), (-1.7, 0, 28.6), .3),
                 ((-2.6, 0, 20), (-8, -7, 15.2), .3), ((-2.6, 0, 20), (-8, 7, 15.2), .3), ((-2.4, 0, 22), (2, -7, 13.6), .3), ((-2.4, 0, 22), (2, 7, 13.6), .3)]
        for a, b, d in lines:
            a, b = Vector(a), Vector(b)
            sweep([a+(b-a)*t-Vector((0, 0, d*4*t*(1-t))) for t in np.linspace(0, 1, 6)], .075, rope, 4)
        sweep([(2.4, 0, 23.2), (2.4, 0, 21.4)], .06, rope, 4)
        ico((2.4, 0, 20.9), .62, "red:plastic", 2)
        for x, h in ((-17, 2.7), (-12.4, 2.2)):
            cyl((x, -5.6 if x > -15 else -4.2, 16.6), .32, h, "woodM:beam", b=.06, n=8)
            ico((x, -5.6 if x > -15 else -4.2, 16.7+h/2), .42, "woodM:beam", 1)
        # Net over the side
        rope_net((-10.4, -7.9, 15.6), (9.6, 0, -1), (-1, -1.7, -8), 7, 7, .07, .9)
        for x, z in ((-9.8, 7.4), (-4, 8.6), (-6.6, 6.9)):
            ico((x, -9.4, z), .42, "crust:plastic", 1)
    # What hangs and lies around it
    sweep([(-9.4, -8.8, 13.4), (-9.4, -9.4, 6)], .08, rope, 4)
    ico((-9.4, -9.4, 4.9), 1.25, "lagoon:ceramic", 2)
    for a in range(0, 180, 45):
        torus((-9.4, -9.4, 4.9), 1.3, .07, rope, (90, 0, a), n=12, k=4)
    for x0, x1, y, h in ((-23.4, -20, -7.4, 13.6),):
        for s in sides2:
            sweep([(x0, y+s*.9, 0), (x1, y+s*.9+3, h)], .22, "woodM:beam", 6)
        for i in range(8):
            t = (i+.6)/8.4
            sweep([(x0+(x1-x0)*t, y-1+3*t, h*t), (x0+(x1-x0)*t, y+1+3*t, h*t)], .16, "woodD:beam", 5)
    for x, y, z, w, m, a in ((-14.4, -8.8, 0, 2.4, "trunk:leather", 7), (-11.6, -9, 0, 2.6, "yellow:leather", -6), (-5.6, -8.9, 0, 2.7, "trunk:leather", 5), (8.6+4.6, -9, 0, 2.1, "trunk:leather", -9)):
        trunk_box(x, y, z, w*1.2, w*.8, w*.72, m, a)
    crate(-6.8, -8.2, 1.9, 1.7, 14)
    crate(12.6, -8.4, 0, 2.7, 24)
    barrel(-17.2, -8, 1.2, 3, False)
    for x, y, z, a in ((-20.4, -8.2, 0, 4), (-17.6, -7.9, 3, -5), (18.8, -8.4, 0, 8)):
        cage(x, y, z, 3.4, 2.6, 2.6, a)
    for x, y, l, a, t in ((9.8, -8.6, 8, -58, 16), (15.6, -8.4, 7, -40, -28), (21.4, -7.4, 8.4, -30, 34), (22.6, 4, 7.6, -34, -60), (8, 8.2, 8, -48, 200)):
        with at((x, y, .2), (0, a, t)):
            plank(l/2-.8, 0, .1, l, .9, .34, rnd.choice((BOW, "woodM:planks", "trunk:planks")), .04)
    for x, y, w, d, h in ((-12, 1, 26, 17, 1.5), (16, 1, 17, 17, 1.7), (-14, -8.8, 15, 5, .7), (17, -8.6, 13, 4.6, .7)):
        mound(x, y, w, d, h, seed=int(x))


def cage(x, y, z, w, d, h, a=0):
    """A lobster pot: hoops, slats and a net around it."""
    with at((x, y, z), (0, 0, a)):
        plank(0, 0, .12, w, d, .24, "woodD:beam", .04)
        plank(0, 0, .3, w*.88, d*.84, .16, "woodD:planks")
        for i in range(4):
            X = -w/2+.16+(w-.32)*i/3
            sweep([(X, -d/2+.1, .1), (X, -d/2+.1, h*.5), (X, -d*.3, h*.88), (X, 0, h), (X, d*.3, h*.88), (X, d/2-.1, h*.5), (X, d/2-.1, .1)], .13, "woodM:beam", 5)
        for yy, zz in ((-d/2+.06, h*.28), (-d/2+.08, h*.58), (-d*.24, h*.93), (0, h+.06), (d*.24, h*.93), (d/2-.08, h*.58), (d/2-.06, h*.28)):
            plank(0, yy, zz, w, .18, .24, "woodL:planks")
        rope_net((-w/2+.1, -d/2, h*.62), (w-.2, 0, 0), (0, -.02, -h*.52), 6, 3, .045, .05)


def tiki():
    """Open from nine to five, like everything else."""
    rnd.seed(2)
    W, D = 17, 9
    for sx in (-1, 0, 1):
        for sy in (-1, 1):
            if sx or sy > 0:
                post(sx*W/2, sy*D/2+.6, 10.6, .5, (0, 0), "woodM:beam")
                if sx:
                    lashing(sx*W/2, sy*D/2+.6, 9.4, .62)
    # Back and side wall, shelves with bottles
    clad(-W/2, W/2, 0, 9.4, D/2+.4, ("woodM:planks", "woodD:planks", "trunk:planks"), 1.2, .3)
    with at((-W/2+.1, .6, 0), (0, 0, -90)):
        clad(-D/2, D/2, 0, 9.4, 0, ("woodM:planks", "trunk:planks"), 1.2, .3)
    for z in (4.6, 6.9):
        plank(.4, D/2-.7, z, W-3, 1.6, .26, "woodL:planks", .04)
        for i in range(15):
            x, m = -6+i*.92, ("green", "orange", "teal", "yellow", "hullred", "glazeL")[(i*5+int(z)) % 6]
            h = u(1, 1.35)
            lathe([(.27, 0), (.29, h*.1), (.29, h*.6), (.1, h*.78), (.1, h), (.13, h), (0, h+.1)], [m+":ceramic"]*4+["cream:paper"]*2, (x+u(-.08, .08), D/2-.8+u(-.2, .2), z+.12), n=8)
    # Counter
    y0 = -D/2+.2
    clad(-W/2+1.6, W/2, 0, 3.7, y0, ("woodM:planks", "woodD:planks", "woodM:planks"), 1.1, .3)
    plank(.8, y0+.4, 3.95, W-.2, 2.6, .42, "woodL:planks", .1)
    sweep([(-W/2+1, y0-1, 3.85), (W/2+.6, y0-1, 3.85)], .22, "woodM:beam", 7)
    with at((W/2, 0, 0), (0, 0, 90)):
        clad(-3.8, 2, 0, 3.7, -.1, ("woodM:planks", "woodD:planks"), 1.1, .3)
    plank(W/2-.5, .6, 3.95, 1.9, 7, .42, "woodL:planks", .1)
    # On the counter: vase, pineapple, cups
    lathe([(.4, 0), (.62, .3), (.66, .9), (.4, 1.3), (.5, 1.5), (0, 1.3)], "teal:ceramic", (2.6, y0, 4.16), n=11)
    for i in range(7):
        with at((2.6, y0, 5.4), (0, 0, i*51)):
            blade([(0, 0, 0), (.3, 0, .9), (.8, 0, 1.3)], [.05, .13, .01], "frond:leaf")
    S.sculpt(S.ball((4.8, y0+.1, 4.95), (.55, .55, .85)), (4.1, y0-.6, 4.1), (5.5, y0+.8, 5.9), "orange:straw", 120, 20)
    for i in range(9):
        with at((4.8, y0+.1, 5.6), (0, 0, i*137)):
            blade([(0, 0, 0), (.16, 0, .6), (.5, 0, u(.8, 1.1))], [.07, .12, .01], "frondD:leaf")
    for x, m in ((6.2, "hullred"), (-1.4, "cream"), (.2, "crust")):
        lathe([(.26, 0), (.36, .8), (.3, .8), (.2, .1), (0, .1)], m+":ceramic", (x, y0+.1, 4.16), n=9)
    lathe([(.16, .7), (.16, .9), (0, .9)], "yellow:food", (6.2, y0+.1, 4.1), n=8)
    # Stools
    for i in range(4):
        x = -3.9+i*3.7
        lathe([(0, 2.35), (.95, 2.35), (1.02, 2.5), (1.02, 2.7), (.9, 2.82), (0, 2.82)], "woodL:wood", (x, y0-2.7, 0), n=14)
        for a in range(45, 405, 90):
            c, s = cos(rad(a)), sin(rad(a))
            sweep([(x+1.05*c, y0-2.7+1.05*s, -.1), (x+.6*c, y0-2.7+.6*s, 2.4)], .15, "woodM:beam", 6)
        for a in range(0, 360, 90):
            c, s = cos(rad(a+45)), sin(rad(a+45))
            c2, s2 = cos(rad(a+135)), sin(rad(a+135))
            sweep([(x+.86*c, y0-2.7+.86*s, 1), (x+.86*c2, y0-2.7+.86*s2, 1)], .09, "woodD:beam", 4)
    # Roof: a soft hip under layers of straw
    def hip(t):                      # half axes and height, from the eave to the ridge
        t = max(0, t)
        return 12.1-6.6*t**1.12, 7.6-7*t**1.12, 10.2+5.9*t-.9*t*t
    def round_(t, a, out=0.):
        w, d, z = hip(t)
        c, s = cos(a), sin(a)
        return ((w+out)*math.copysign(abs(c)**.55, c), .4+(d+out)*math.copysign(abs(s)**.55, s), z)
    N = 34
    loft([[round_(t, 2*pi*i/N, -.35) for i in range(N)] for t in (0, .25, .5, .75, 1)], "trunk:hay", 60)
    for layer in range(7):
        t0, t1 = layer/7-.02, (layer+2.4)/7
        count = 122-layer*13
        rim = [Vector(round_(max(-.03, t0), 2*pi*k/720, .2)) for k in range(721)]      # evenly along the eave, not by the angle
        gone = np.cumsum([0]+[(q_-p_).length for p_, q_ in zip(rim, rim[1:])])
        turn = lambda k: 2*pi*float(np.interp((k/count) % 1*gone[-1], gone, np.arange(721)))/720
        for i in range(count):
            a = turn(i+(layer % 2)*.5+u(-.2, .2))
            p, q = Vector(round_(max(-.03, t0), a, .2)), Vector(round_(min(1, t1), a+u(-.01, .01), .06))
            side = Vector(round_(max(-.03, t0), a+.01, .2))-p
            side = side.normalized()*gone[-1]/count*u(.42, .66)
            down = (p-q).normalized()
            p = p+Vector((0, 0, -.35+u(-.4, .3) if layer == 0 else u(-.1, .05)))+down*u(-.1, .5)
            out = side.cross(q-p).normalized()
            out = -out if out.z < 0 else out
            lift, drop = u(.05, .3), u(-.25, .25)
            v = [p-side*.7+out*lift*.4, p+side*drop+down*u(.35, .9)+out*lift, p+side*.7+out*lift*.4, q+side*.45, q+out*.12, q-side*.45]
            back = [x_-out*.14 for x_ in v[:3]]
            bm = bmesh.new()
            v = [bm.verts.new(x_) for x_ in v]
            w_ = [bm.verts.new(x_) for x_ in back]
            for f in ((0, 1, 4, 5), (1, 2, 3, 4), (w_[0], w_[1], v[1], v[0]), (w_[1], w_[2], v[2], v[1])):
                f = bm.faces.new([v[k] if isinstance(k, int) else k for k in f])
                f.normal_update()
            for f in list(bm.faces)[:2]:
                if f.normal.dot(out) < 0:
                    f.normal_flip()
            for f in list(bm.faces)[2:]:
                if f.normal.dot(down) < 0:
                    f.normal_flip()
            emit(bm, ("thatch:hay", "thatch:hay", "straw:hay", "crust:hay")[rnd.randrange(4)], 40)
    sweep([(-5.6, .4, 15.25), (0, .4, 15.5), (5.6, .4, 15.25)], [.5, .55, .5], "trunk:hay", 7)
    for x in (-4, 0, 4):
        torus((x, .4, 15.4), .62, .13, rope, (0, 90, 0), n=10, k=4)
    with at((-4.4, -1.2, 15.5)):
        for i in range(14):
            frond((0, 0, 0), i*137.5, u(4.4, 5.6), (2.2, 4, 5.6)[i % 3], (3.4, 4.2, 4.6)[i % 3], 1.7, n=7)
        for dx, dy, z in ((.4, -.8, .7), (-.6, -.7, .6), (.1, -.5, 1.1)):
            ico((dx, dy, z), .4, "hullred:food", 1)
    # Lamps under the eave
    bulbs((-W/2+.4, -D/2-.9, 9.2), (W/2-.4, -D/2-.9, 9.2), 6, .3, .7)
    plank(.4, D/2-.2, 9.05, W-3.4, .3, .3, "g_warm", .1)                       # lights the bottles
    plank(.4, D/2+.05, 9.3, W-3, .9, .3, "woodD:beam", 0)
    for s in sides2:                                                                 # the cable is tied to the posts
        sweep([(s*W/2, -D/2+.6, 9.4), (s*(W/2-.4), -D/2-.9, 9.2)], .07, iron, 4)
    for x in (-W/2, W/2):
        plank(x, .5, 9.5, .5, D+1.4, .5, "woodD:beam", .06)
    plank(0, -D/2+.5, 9.5, W+1, .5, .5, "woodD:beam", .06)
    torch(-W/2-3.6, -D/2-2.6, 9.4, .44)
    torch(W/2+3.4, -D/2-2.4, 9.4, .44)
    leaning_board(-W/2-.9, -D/2-.2, 0, 7.9, 2.3, "teal:plastic", "cream:plastic", 7, -14)
    leaning_board(-W/2+.7, -D/2-1.2, 0, 7.2, 2.3, "orange:plastic", "cream:plastic", 8, 4, "flower")
    leaning_board(-W/2+2.9, -D/2-1.5, 0, 6, 1.9, "marine:plastic", "cream:plastic", 9, 10, "wave", flip=-1)
    broad(-W/2-2.4, -D/2-1.9, .2, 15, 2.6)
    for x, y, z in ((-W/2-2.9, -D/2-2.9, 1.9), (-W/2-1.7, -D/2-3.1, 1.3), (-W/2-3.3, -D/2-2.5, .9)):
        bloom(x, y, z, .75, rot=(66, 0, u(-20, 20)))
    broad(W/2+2.3, 1.2, .1, 12, 2.4)


def castle_():
    """Meets every building code but the one about rain."""
    rnd.seed(6)
    def tower(x, y, r, h, cone=0., flag_=False, base=1.16, z0=0.):
        step, prof = 1.55, [(r*base+.25, z0-.4)]
        zz = z0
        while zz < h-step*.4:
            q = r*(base+(1-base)*min(1, zz/h*1.4))
            z2 = min(h, zz+step)
            q2 = r*(base+(1-base)*min(1, z2/h*1.4))
            l = u(-.05, .05)
            prof += [(q+l, zz+.05), (q2+l-.02, z2-.05)]
            zz = z2
        prof += [(r*1.02, h), (r*1.22, h+.7), (r*1.24, h+1.7), (r*.95, h+1.7), (r*.95, h+1), (0, h+1)]
        with at((x, y, 0)):
            lathe(prof, CASTLE, n=15, angle=34)
            k = max(5, round(r*2.1))
            for i in range(k):
                a = 360*(i+.5)/k
                with at((0, 0, h+1.6), (0, 0, a)):
                    box((r*1.09, 0, .6), (r*.32, 2*pi*r*1.09/k*.56, 1.3), CASTLE, .12, seg=1)
            if cone:
                lathe([(r*.8, h+.9), (r*.82, h+1.5), (r*.4, h+1.5+cone*.52), (.16, h+1.4+cone), (0, h+1.5+cone)], "castle:sand", n=13, angle=60)
            if flag_:
                flag(0, 0, h+1.2+cone, 2.9, 2.4, "red:cloth", "woodD:beam", .11)
            for z_, a in ((z0+(h-z0)*.62, -90), (z0+(h-z0)*.62, 20 if x > 0 else 200)):
                if h-z0 > 3:
                    with at((0, 0, z_), (0, 0, a+90)):
                        arched(0, -r*1.03, -.8, .8, 1.7, "trunkD:sand", CASTLE, .3, .22, 6)
    def wall(x0, y0, x1, y1, h, t=2.2):
        a, l = degrees(atan2(y1-y0, x1-x0)), math.hypot(x1-x0, y1-y0)
        with at(((x0+x1)/2, (y0+y1)/2, 0), (0, 0, a)):
            z = 0
            while z < h-.1:
                z2 = min(h, z+1.6)
                box((0, u(-.05, .05), (z+z2)/2), (l, t, z2-z-.05), CASTLE, .12, seg=1)
                z = z2
            plank(0, 0, h+.25, l+.1, t+.5, .5, CASTLE, .1)
            k = max(2, round(l/2))
            for i in range(k):
                for s in sides2:
                    box((-l/2+(i+.5)*l/k, s*(t/2-.02), h+1.05), (l/k*.58, .5, 1.2), CASTLE, .1, seg=1)
    # The gate block with its deep arch: a person and most hunters fit through
    def gate(f0, f1, h, w=6.2, spring=5.4):
        block = S.block((3.4, (f0+f1)/2, h/2-.4), (12.4, f1-f0, h+.8), .3)
        hole = S.join(S.block((3.4, (f0+f1)/2, spring/2-.6), (w, 14, spring+1.2), .1), S.pipe((3.4, (f0+f1)/2, spring), w/2, 14, 1), k=.05)
        S.sculpt(S.rough(S.courses(S.cut(block, hole, k=.12), [1.6*i for i in range(1, 8)], .1, .1, 3), .03, 2, 1), (-3.2, f0-.4, -.4), (10, f1+.4, h+.6), CASTLE, 1500, 120)
    gate(-3.2, 3.4, 10.6)
    for face in (-3.35, 3.55):
        for i in range(11):                                         # wedge stones around the arch
            a = 180*i/10
            box((3.4+3.75*cos(rad(a)), face, 5.4+3.75*sin(rad(a))), (1.3, .7, 1.02), CASTLE, .1, (0, 90-a+90, 0), seg=1)
        for s in sides2:
            for z in (.7, 2.2, 3.7):
                box((3.4+s*3.75, face, z), (1.3, .7, 1.4), CASTLE, .1, seg=1)
    plank(3.4, .1, 10.9, 13, 7.6, .6, CASTLE, .12)
    for i in range(8):
        for y in (-3.4, 3.6):
            box((-2.4+i*1.66, y, 11.8), (.96, .6, 1.3), CASTLE, .1, seg=1)
    tower(-9.6, -4.2, 2.9, 11.4, 0)
    tower(-5, -5.4, 2.5, 9.6, 3.4)
    tower(-10.6, 3.6, 2.6, 13.2, 3.6)
    tower(-4.6, 1.2, 3.2, 16.4)
    tower(-2.6, 3.4, 2.5, 20, 3.9, True)
    tower(5.2, 2.2, 2.3, 16.4, 3.4, True, 1, 11)
    tower(1.2, 1.6, 1.9, 14.4, 0, False, 1, 11)
    tower(10.6, 3.4, 1.9, 13.6, 2.9)
    tower(11.6, -1.6, 2.6, 8.8)
    tower(-9.4, .2, 2, 9.4)
    wall(-9.6, -4.2, -5, -5.4, 7.4)
    wall(-10.4, 3.6, -9.6, -4, 8.2)
    wall(-10.4, 4.6, -3.2, 4.6, 8, 2)
    # Shell over the gate, a starfish, bucket and spade
    with at((3.4, -3.65, 9.1), (90, 0, 0)):
        for i in range(9):
            a = 20+i*17.5
            sweep([(0, -.55, .1), (.62*cos(rad(a)), -.55+1.1*sin(rad(a))*.75, .35), (1.35*cos(rad(a)), -.55+1.9*sin(rad(a)), .12)], [.1, .19, .24], "shell:ceramic", 6)
        plate(arcpts(.5, 180, 360, 5, (0, -.4)), .3, "shell:ceramic", b=.08, seg=1)
    starfish(-4.8, -8.1, 6, 1.35, (76, 0, 8))
    bucket(10.4, -5.8, 0, 1.5, 3.1)
    spade(13.4, -5.4, 0, 5.4, (-8, 7, -12))
    for x, y, w, d, h in ((0, 0, 29, 16, .9), (-8, -5.6, 12, 6, 1.1), (11, -4.6, 8, 6, .9)):
        mound(x, y, w, d, h, "beach:sand", int(w))
    # Free the way through the gate again
    keep = []
    for t in TRIS:
        mid = sum(t[0], Vector())/3
        if t[2] == "beach:sand" and .2 < mid.x < 6.6 and mid.z > .12:
            for v in t[0]:
                v.z = min(v.z, .12)
        keep.append(t)
    TRIS[:] = keep
    for x, y in ((-12.6, -6.4), (-6.4, -8.3), (-2.4, -6.4), (13.8, 1)):
        tuft(x, y, 2.4, 16, 1, z=.2)


def starfish(x, y, z, r, rot=(0, 0, 0), m="coral:carved"):
    arms = [S.path([(0, 0, 0), (r*.5*cos(rad(a)), r*.5*sin(rad(a)), .05*r), (r*.95*cos(rad(a+7)), r*.95*sin(rad(a+7)), 0)], [r*.27, r*.2, r*.09]) for a in range(90, 450, 72)]
    with at((x, y, z), rot):
        S.sculpt(S.join(*arms, k=r*.2), (-r*1.15, -r*1.15, -r*.4), (r*1.15, r*1.15, r*.4), m, 260, 46)
        for a in range(90, 450, 72):
            for t in (.3, .55, .75):
                ico((r*t*cos(rad(a+7*t)), r*t*sin(rad(a+7*t)), r*(.27-.2*t)+.02), r*.05, "warmwall:ceramic", 0)


def bucket(x, y, z, r, h, m="hullred:plastic", full=True):
    with at((x, y, z), (3, -4, 0)):
        lathe([(r*.68, 0), (r*.95, h*.84), (r*1.08, h*.86), (r*1.1, h), (r*.97, h), (r*.93, h*.86), (0, h*.88)], [m]*5+["beach:sand" if full else m], n=18)
        torus((0, 0, h*.2), r*.76, .07, m, n=18, k=4)
        for s in sides2:
            cyl((s*r*1.08, 0, h*.9), r*.17, .26, m, (0, 90, 0), .04, 9)
        sweep([(r*1.14*cos(rad(a)), -r*.62*sin(rad(a))-.05, h*.9-r*.95*sin(rad(a))) for a in np.linspace(180, 0, 10)], r*.075, rope, 6)


def spade(x, y, z, h, rot=(0, 0, 0), m="marine:plastic"):
    k = h/5.4
    with at((x, y, z), rot, k):
        plate([(-.95, 1.9), (-.95, .2), (-.6, -.5), (0, -.8), (.6, -.5), (.95, .2), (.95, 1.9), (.4, 2.15), (-.4, 2.15)], .22, m, (0, .1, 0), (90, 0, 0), .06, seg=1)
        for s in sides2:
            plank(s*.88, -.12, .9, .16, .3, 2, m, .04)
        sweep([(0, 0, 1.2), (0, 0, 4.4)], [.24, .2], m, 8)
        sweep(soft([(0, 0, 4.2), (-.55, 0, 4.75), (-.62, 0, 5.4), (.62, 0, 5.4), (.55, 0, 4.75), (0, 0, 4.2)], .16, 2), .15, m, 7)


def shack():
    """Rents boards, sells wax and never asks who is chasing you. Walls and door stay where the safe rooms have them."""
    rnd.seed(9)
    H, RISE = 12, 12
    old = ("woodM:planks", "trunk:planks", "teal:paintwood", "woodL:planks", "hullred:paintwood", "woodD:planks", "glazeL:paintwood", "woodM:planks", "cream:paintwood", "woodL:planks")
    walls(H, "woodD:planks", "woodD:planks")
    roofs = ("teal:paintwood", "glazeL:paintwood", "hullred:paintwood", "cream:paintwood", "marine:paintwood", "orange:paintwood", "teal:paintwood", "shell:paintwood", "woodM:planks")
    pick = [[rnd.choice(roofs) for _ in range(20)] for _ in range(8)]
    with at((0, 2.5, H+.5)):
        pitched(38, 32.4, RISE, 1.7, lambda r, c, s: pick[r//2][c//2+(10 if s > 0 else 0)], 7, 15, .34, 1.3, .06)
    slope = lambda x: H+.4+RISE*(1-abs(x)/19)
    # Front: boards, a wide opening with a counter on the left, the door in the middle
    f = -14
    clad(-19.1, -15.4, 0, H, f, old, 1.24), clad(-4.6, -3.7, 0, H, f, old, .9), clad(3.7, 6.2, 0, H, f, old, 1.25), clad(12.8, 19.1, 0, H, f, old, 1.26)
    clad(-15.4, -4.6, 0, 3.1, f, old, 1.35), clad(-15.4, -4.6, 9.4, H, f, old, 1.35)
    clad(-3.7, 3.7, 9.6, H, f, old, 1.24), clad(6.2, 12.8, 0, 3.6, f, old, 1.32), clad(6.2, 12.8, 8.6, H, f, old, 1.32)
    clad(-19.1, 19.1, H, 0, f, old, 1.34, top=lambda x: slope(x)-.15)
    with at((0, 5.05, 0)):
        clad(-19, 19, 0, 0, 14.1, old, 1.9, face=1, top=lambda x: slope(x)-.15)
    for s in sides2:
        with at((s*19.05, 2.5, 0), (0, 0, 90*s)):
            slats(-16.4, 16.4, 0, H, 0, old, 1.5)
            for x in (-9, 0, 9):
                pane(x, -.35, 6.4, 3.2, 3.4, "woodM:beam")
    for x in (-19.2, -15.5, -4.7, 6.1, 12.9, 19.2):
        plank(x, f-.4, H/2+.1, .8, .8, H+.3, "woodD:beam", .08)
    plank(0, f-.45, H, 39.6, .9, .9, "woodD:beam", .08)
    with at((0, 0, H+.5)):
        gable_trim(38, RISE, 1.7, f-1.2, "woodM:beam", 1, .5)
    # In the opening: a lit back, shelves, wax and cups
    plank(-10, f+.42, 6.2, 10.8, .12, 6.4, "woodM:planks")
    for z in (5.2, 7.2):
        plank(-10, f+.05, z, 10.2, .8, .22, "woodL:planks")
        for i in range(10):
            x, m = -14.6+i*1.02, ("teal", "orange", "yellow", "glazeL", "hullred", "cream")[(i*7+int(z)) % 6]
            if (i+int(z)) % 4 == 3:
                box((x, f, z+.45), (.8, .6, .7), m+":paper", .04, seg=1)
            else:
                lathe([(.26, 0), (.34, .3), (.3, .8), (.16, 1), (.2, 1.15), (0, 1.15)], m+":ceramic", (x, f, z+.12), n=8)
    plank(-10, f-.9, 3.3, 11.6, 2.2, .4, "woodL:planks", .08)
    for x in (-14.6, -5.4):
        sweep([(x, f-1.7, 3.1), (x, f-.2, 1.2)], .24, "woodD:beam", 5)
    for x, r in ((-13, .7), (-10, .82), (-7, .7)):
        sweep([(x, f-.6, 9.6), (x, f-.6, 8.9)], .06, iron, 4)
        ico((x, f-.6, 8.9-r), (r, r, r*1.05), "g_warm", 2)
        cyl((x, f-.6, 8.95), r*.4, .3, iron, b=0, n=8)
    pane(9.5, f-.1, 6.1, 5.2, 4.2, "woodD:beam")
    # The mint door of every safe house
    for s in sides2:
        plank(s*3.4, f-.4, 4.4, .8, 1, 9.4, "woodD:beam", .08)
        plank(s*3.36, f-1, 4.4, .44, .4, 8.8, "g_mint", .1)
    plank(0, f-.4, 9.35, 8, 1.1, .8, "woodD:beam", .08)
    plank(0, f-1, 8.95, 7.16, .4, .44, "g_mint", .1)
    # The sign: a board as big as a car, with a wave on it
    with at((0, f-1.5, 17.4), (4, 0, 0)):
        with at((0, 0, 0), (90, 0, 0)):
            oval = [(8.1*math.copysign(abs(cos(t))**.86, cos(t)), 3.25*math.copysign(abs(sin(t))**.9, sin(t))) for t in np.linspace(0, 2*pi, 33)[:-1]]
            plate(oval, .55, "cream:paintwood", b=.18, seg=2)
            plate([(x*1.035, y*1.06) for x, y in oval], .3, "woodL:planks", (0, 0, -.02), b=.06, seg=1)
            wave = [(-5.6, -1.5), (-3.2, -1.3), (-1.3, -.4), (-.3, 1), (.8, 1.9), (2.6, 2.1), (3.9, 1.4), (4.3, .4), (3.4, .9), (2.5, .8), (2.1, .1), (2.7, -.7), (4.2, -1.1), (5.9, -1), (4, -1.9), (0, -2.3), (-3.4, -2.1)]
            plate(wave, .12, "marine:paintwood", (0, 0, .54), b=0)
            plate([(-6.9, .1), (-3.5, .5), (-1.9, 1.5), (-2.9, 1.1), (-4.6, .75)], .12, "marine:paintwood", (0, 0, .54), b=0)
    for x in (-5, 5):
        sweep([(x, f-1.6, 20), (x*.8, f-.6, 20.8)], .1, iron, 5)
    # Stove pipe
    lathe([(1.5, 16), (1.5, 18), (1.1, 18.2), (1.1, 27), (1.35, 27.1), (1.35, 27.7), (1.8, 28), (1.8, 29), (0, 29.3)], ["gunmetal:rust", "gunmetal:rust", "trunk:rust", "gunmetal:rust", "gunmetal:rust", "gunmetal:rust", "trunk:rust", "trunk:rust"], (9, 3, 0), n=14)
    # What stands in front
    for i, (m, k, art, h) in enumerate((("glazeL:plastic", "cream:plastic", "wave", 9.4), ("orange:plastic", "yellow:plastic", "stripe", 9.8), ("cream:plastic", "hullred:plastic", "stripe", 9.6))):
        leaning_board(-18.4+i*1.35, f-2.5-i*.25, 0, h, 2.4, m, k, 12, -8+i*5, art)
    leaning_board(-13.4, f-3.7, 0, 7.4, 2.4, "yellow:plastic", "orange:plastic", 16, 9, "stripe")
    barrel(-6.4, -17.2, 1.4, 3.2)
    broad(-6.4, -17.2, 3.1, 13, 2.6)
    trunk_box(-10, -17, 0, 3.4, 2.2, 2.2, "yellow:leather", 3)
    trunk_box(-13.4+22.6, -17, 0, 2.7, 2, 1.8, "trunk:leather", -7)
    trunk_box(9.3, -16.9, 1.8, 2.1, 1.5, 1.3, "marine:leather", 8)
    lathe([(1.15, 0), (1.5, 1.7), (1.62, 2.9), (1.8, 2.95), (1.8, 3.3), (1.4, 3.3), (0, 3)], ["marine:ceramic", "marine:ceramic", "teal:ceramic", "teal:ceramic", "teal:ceramic", "soil:soil"], (5.9, -16.6, 0), n=14)
    broad(5.9, -16.6, 3.1, 13, 2.7)
    barrel(16.6, -16.6, 1.4, 3.4)
    lantern(13.8, -15.6, 8.6, (13.4, -14.3, 9))
    lantern(4.8, -15.4, 9.2, (4.8, -14.2, 9.6))
    buoy_ring(16.4, -14.75, 7.4, 1.7, .46)
    mound(-15, -16.8, 9, 5, .7), mound(13, -16.6, 11, 5, .7, seed=4)
    tuft(-18.6, -18.6, 2, 14, 1), tuft(18, -18.4, 2, 14, 1)


def guard():
    """The lifeguard has a chair on the roof. The house itself stands on the sand."""
    rnd.seed(13)
    H = 12
    walls(H, WHITE, REDP)
    f = -14
    white = ("cream:paintwood", "cream:paintwood", "shell:paintwood", "bone:paintwood")
    clad(-19.1, -3.7, .5, H, f, white, 1.7), clad(3.7, 19.1, .5, H, f, white, 1.7), clad(-3.7, 3.7, 9.6, H, f, white, 1.85)
    with at((0, 5.05, 0)):
        clad(-19, 19, .5, H, 14.1, white, 2.1, face=1)
    for s in sides2:
        with at((s*19.05, 2.5, 0), (0, 0, 90*s)):
            clad(-16.4, 16.4, .5, H, 0, white, 2.05)
            for x in (-8, 8):
                pane(x, -.4, 6.6, 4, 3.6, REDP)
        plank(s*19.3, 2.5, .45, .5, 33.4, 1, REDP, .06)
        for y in (-14.2, 19.2):
            plank(s*19.1, y, H/2, 1, 1, H, REDP, .08)
    plank(-11.4, f-.4, .45, 15.4, .5, 1, REDP, .06), plank(11.4, f-.4, .45, 15.4, .5, 1, REDP, .06)
    # The flat roof reaches out on brackets
    # A piece is missing at the back, where the stairs come up from the sand
    box((0, 1.1, H+.9), (42.6, 36.2, 1.1), REDP, .22, seg=1)
    box((0, 1.6, H+1.55), (40.6, 35.2, .4), "shell:paintwood", .1, seg=1)
    for a, b in ((-21.3, 2), (10.5, 21.3)):
        box(((a+b)/2, 20.2, H+.9), (b-a, 2.4, 1.1), REDP, .15, seg=1)
        a, b = max(a, -20.3), min(b, 20.3)
        box(((a+b)/2, 19.8, H+1.55), (b-a, 1.3, .4), "shell:paintwood", .08, seg=1)
    Y, n = 20.6, 14
    for j in range(n):
        t = (j+.5)/n
        plank(15.5-13.5*t, Y, .1+13.5*t+.42, 1.15, 2.3, .24, "woodL:planks", .03)
    for y in (Y-1.15, Y+1.15):
        sweep([(15.9, y, .1), (2, y, 13.4)], .3, "woodM:beam", section=[(-.7, -1), (.7, -1), (.7, 1), (-.7, 1)], angle=30)
    sweep([(15.5, Y+1.15, 3), (2, Y+1.15, 16.6)], .24, REDP, section=[(-.8, -1), (.8, -1), (.8, 1), (-.8, 1)], angle=30)
    for x in (15.3, 11, 6.5, 2.2):
        plank(x, Y+1.15, (15.5-x)*1.01+1.5, .44, .44, 3, REDP, .04)
    for x in (11, 6.5):                                                              # posts down to the sand
        plank(x, Y+1.05, (15.5-x)*.5-.2, .6, .6, (15.5-x)*1.01, "woodM:beam", .05)
    fence([(2.4, 19.25, H+1.7), (10.7, 19.25, H+1.7), (10.7, 21.2, H+1.7)], 2.9, REDP, REDP, 4.2, .26)
    for x in (-17, -10.4, -5, 5, 10.4, 17):
        sweep([(x, f-.3, 9.6), (x, -16.6, H+.3)], .3, REDP, section=[(-1, -1), (1, -1), (1, 1), (-1, 1)], angle=30)
    # The cross
    with at((-11.6, f-.55, 6.6), (90, 0, 0)):
        def cross(a, b):
            return [(-a, -b), (-a, -a), (-b, -a), (-b, a), (-a, a), (-a, b), (a, b), (a, a), (b, a), (b, -a), (a, -a), (a, -b)]
        q = 3.4
        plate([(-q+.9, -q), (q-.9, -q), (q, -q+.9), (q, q-.9), (q-.9, q), (-q+.9, q), (-q, q-.9), (-q, -q+.9)], .45, REDP, b=.12, seg=1)
        plate(cross(.82, 2.35), .2, "ceramic:paintwood", (0, 0, .44), b=.05, seg=1)
    pane(11.6, f-.1, 6.7, 5.4, 4.2, REDP)
    # Mint door
    for s in sides2:
        plank(s*3.4, f-.4, 4.4, .8, 1, 9.4, "woodD:beam", .08)
        plank(s*3.36, f-1, 4.4, .44, .4, 8.8, "g_mint", .1)
        # Red emergency lamps
        cyl((s*5.6, f-.9, 8.5), .62, 1.9, "hullred:paint", b=.18, n=10)
        ico((s*5.6, f-.9, 9.7), (.6, .6, .5), "g_red", 1)
        plank(s*5.6, f-.4, 8.5, .8, .7, .8, iron, .05)
    plank(0, f-.4, 9.35, 8, 1.1, .8, "woodD:beam", .08)
    plank(0, f-1, 8.95, 7.16, .4, .44, "g_mint", .1)
    # A low porch with a red railing on both sides of the way in
    for s in sides2:
        plank(s*11.6, -17, .12, 14.6, 5, .5, "woodL:planks", .06)
        for i in range(9):
            plank(s*(4.9+i*1.68), -17, .4, 1.6, 5.1, .16, rnd.choice(("woodL:planks", "woodM:planks")), 0)
        fence([(s*18.6, -14.6, .4), (s*18.6, -19.1, .4), (s*5, -19.1, .4)], 3.3, REDP, REDP, 3.3, .3)
    buoy_ring(15.4, -19.75, 2.4, 1.4, .4)
    buoy_ring(-15.6, -19.75, 2.4, 1.4, .4)
    # On the roof: the look-out on four legs with stairs, a horn and the flag
    z = H+1.7
    with at((3.6, 4, z), scale=1.5):                                                 # far enough back for its stairs to end on the roof
        for sx in sides2:
            for sy in sides2:
                sweep([(sx*7, sy*6, -.2), (sx*6.2, sy*5.4, 5)], .56, "woodM:beam", section=[(-1, -1), (1, -1), (1, 1), (-1, 1)], angle=30)
            sweep([(sx*6.9, -5.9, .4), (sx*6.2, 5.4, 4.4)], .3, "woodM:beam", 4)
            sweep([(sx*6.9, 5.9, .4), (sx*6.2, -5.4, 4.4)], .3, "woodM:beam", 4)
        for sy in sides2:
            sweep([(-6.9, sy*6, .4), (6.2, sy*5.45, 4.4)], .3, "woodM:beam", 4)
            sweep([(6.9, sy*6, .4), (-6.2, sy*5.45, 4.4)], .3, "woodM:beam", 4)
        box((0, 0, 5.2), (15.6, 14, .6), "woodL:planks", .1, seg=1)
        fence([(7.4, -6.6, 5.4), (7.4, 6.6, 5.4), (-7.4, 6.6, 5.4), (-7.4, -6.6, 5.4), (.6, -6.6, 5.4)], 2.7, REDP, REDP, 3.6, .28)
        with at((0, 1.6, 5.5)):
            w, d, h = 9.6, 7.6, 6.6
            box((0, 0, h/2), (w-.4, d-.4, h), "cream:paintwood", 0)
            clad(-w/2, w/2, 0, h, -d/2, white, 1.6, .25)
            for s in sides2:
                with at((s*w/2, 0, 0), (0, 0, 90*s)):
                    clad(-d/2, d/2, 0, h, 0, white, 1.5, .25)
                    if s > 0:
                        pane(0, -.3, 3.8, 3.2, 2.6, REDP)
                    else:                                                            # its cross, for the side one comes from
                        with at((0, -.3, 3.6), (90, 0, 0)):
                            plate(cross(.62, 1.9), .26, "hullred:paintwood", b=.05, seg=1)
            pane(-2.3, -d/2-.2, 3.9, 2.8, 2.6, REDP)
            plank(2.4, -d/2-.3, 2.8, 2.6, .3, 5.4, "hullred:planks", .05)
            for s in sides2:
                plank(2.4+s*1.5, -d/2-.35, 2.9, .4, .5, 5.8, REDP, .05)
            box((0, -.4, h+.35), (w+3.4, d+3.6, .8), REDP, .18, seg=1)
            box((0, -.4, h+.8), (w+2.4, d+2.6, .25), "shell:paintwood", .06, seg=1)
            cyl((3.4, 1.4, h+1.8), .3, 2, "woodD:rust", b=.04, n=8)
            cyl((3.4, 1.4, h+3), 1.1, .8, "hullred:rustpaint", b=.16, n=12)
            ico((3.4, 1.4, h+3.6), (.8, .8, .6), "g_red", 1)
        for i in range(8):
            plank(3.4, -7.4-i*.62, 5-i*.68, 3.2, .8, .24, "woodL:planks", .03)
        for s in sides2:
            sweep([(3.4+s*1.7, -6.9, 5.3), (3.4+s*1.7, -12.2, .1)], .3, "woodM:beam", section=[(-.7, -1), (.7, -1), (.7, 1), (-.7, 1)], angle=30)
            sweep([(3.4+s*1.7, -6.9, 7.9), (3.4+s*1.7, -12.2, 2.7)], .24, REDP, section=[(-.8, -1), (.8, -1), (.8, 1), (-.8, 1)], angle=30)
            plank(3.4+s*1.7, -12.1, 1.4, .44, .44, 2.8, REDP, .04)
        buoy_ring(-4.4, -7.1, 7, 1.15, .34)
    with at((-10.6, -6, z)):
        cyl((0, 0, 1.4), .3, 3, "woodD:rust", b=.04, n=8)
        box((0, 0, 3.2), (2.8, 2.2, 1), "hullred:rustpaint", .16, seg=1)
        cyl((0, 0, 4), .8, .8, "hullred:rustpaint", b=.14, n=12)
        with at((-1.4, -.4, 1.9), (90, 0, -30)):
            lathe([(.3, 0), (.4, 1), (.7, 1.9), (1.4, 2.7), (1.5, 2.85), (1.2, 2.7), (.3, 1.2), (0, 1.1)], "brass:rust", n=14)
    flag(-17, -13, z-.2, 21, 8.4, "red:cloth", "woodD:rust", .22)
    for x in (-15, -13):
        crate(x, 9-(x+12)*.6, z, 1.9, x*9)
    for x, y in ((-20.4, -17.6), (20.6, -12), (-20.6, 6)):
        tuft(x*.94, y, 2.2, 14, 1)
    mound(-18, -18, 6, 4, .6), mound(18.4, -13, 4, 9, .6, seed=3)
    leaning_board(18.4, -15, .4, 8.4, 2.2, "yellow:plastic", "hullred:plastic", 10, 4, "stripe")


def hut(wall, trim, door, ring_=True, seed=1):
    """A beach hut on posts. The colour is the only thing its owners could agree to differ on."""
    def build():
        rnd.seed(seed)
        W, D, Z, H = 10.6, 8.8, 3.6, 7
        tones = (wall, wall, wall, wall.split(":")[0]+":planks")
        for x in (-5.7, -.4, 5.7):
            for y in (-6.4, 0, 5.4):
                plank(x, y, Z/2-.3, .85, .85, Z+.4, "woodM:beam", .08)
                plank(x, y, .3, 1.15, 1.15, .7, "woodD:beam", .08)
        for y in (-6.6,):
            for a, b in ((-5.4, -.8), (5.4, .2)):
                sweep([(a, y, .8), (b, y, Z-.4)], .22, "woodM:beam", section=[(-1, -1), (1, -1), (1, 1), (-1, 1)], angle=30)
        for x in (-5.9, 5.9):
            sweep([(x, -6, .8), (x, 0, Z-.4)], .22, "woodM:beam", section=[(-1, -1), (1, -1), (1, 1), (-1, 1)], angle=30)
            plank(x, -.6, Z-.25, .5, 13, .7, "woodM:beam", .06)
        for i in range(9):
            plank(0, -6.6+i*1.5, Z+.1, 12.9, 1.44, .34, rnd.choice(("woodL:planks", "woodM:planks", "woodL:planks")), 0)
        top = Z+.28
        with at((0, 1.4, top)):
            box((0, 0, H/2), (W-.5, D-.5, H), wall, 0)
            slats(-W/2, W/2, 0, H, -D/2+.25, tones, 1.16, .3, holes=((-1.5, 1.7, 0, 5.8),))
            slope = lambda x: H+4.6*(1-abs(x)/(W/2))
            for face in (-1, 1):
                rows = [(H+i*1.15, H+(i+1)*1.15) for i in range(4)]
                for lo, hi in rows:
                    half = W/2*(1-(lo-H)/4.6)
                    k = W/2*(1-(hi-H)/4.6)
                    with at((0, face*(D/2-.25), 0), (90, 0, 0) if face < 0 else (90, 0, 180)):
                        plate([(-half, lo+.03), (half, lo+.03), (max(.02, k), hi-.03), (-max(.02, k), hi-.03)], .3, rnd.choice(tones), b=0)
            with at(rot=(0, 0, 180)):
                slats(-W/2, W/2, 0, H, -D/2+.25, tones, 1.16)
            for s in sides2:
                with at((s*(W/2-.25), 0, 0), (0, 0, 90*s)):
                    slats(-D/2, D/2, 0, H, 0, tones, 1.16)
                    pane(-.3, -.35, 3.9, 2.4, 2.9, trim)
                for y in sides2:
                    plank(s*(W/2), y*D/2, H/2, .7, .7, H, trim, .06)
            with at((0, 0, H)):
                pitched(W, D, 4.6, 1.3, ("gunmetal:adobe", "stoneD:adobe", "gunmetal:adobe", "greyrockD:adobe"), 6, 8, .28, 1)
                for face in (-1, 1):
                    gable_trim(W, 4.6, 1.3, face*(D/2+1), trim, .75, .34)
            pane(-3.6, -D/2, 3.7, 1.7, 2.7, trim)
            pane(0, -D/2, H+1.7, 1.5, 1.5, trim, sill=False)
            for i in range(3):
                plank(-1+i*1.07, -D/2+.1, 2.85, 1.02, .22, 5.6, door, 0)
            for s in sides2:
                plank(.1+s*1.75, -D/2-.1, 2.95, .44, .5, 5.9, trim, .05)
            plank(.1, -D/2-.1, 6, 4.2, .5, .5, trim, .05)
            ico((.9, -D/2-.2, 2.7), .17, "brass:metal", 1)
            for x in (2.7, 4.4) if ring_ else ():
                plank(x+.05, -D/2-.05, 4.2, .9, .3, 2.6, trim, .04)
        if ring_:
            buoy_ring(.1, -4, top+4.1, 1.72, .5, a="hullred:plastic")
        else:
            with at((3.9, -3.3, top+3.4)):
                plank(0, 0, 0, 2.2, .8, .7, "woodM:planks", .05)
                for i in range(5):
                    bloom(-.8+i*.4, -.2, .7+.2*(i % 2), .42, ("pink:leaf", "yellow:leaf", "hullred:leaf")[i % 3], (50, 0, 0))
        # Railing in front, stairs on the right
        fence([(-6.2, -2.9, top), (-6.2, -7, top), (1.2, -7, top)], 2.5, trim, trim, 1.9, .2)
        fence([(5.2, -7, top), (6.2, -7, top), (6.2, -2.9, top)], 2.5, trim, trim, 1.9, .2)
        for i in range(5):
            plank(3.2, -7.5-i*.78, top-.72-i*.72, 3.3, .95, .24, "woodL:planks", .03)
        for s in sides2:
            sweep([(3.2+s*1.75, -7, top-.2), (3.2+s*1.75, -11.2, .1)], .3, "woodM:beam", section=[(-.7, -1), (.7, -1), (.7, 1), (-.7, 1)], angle=30)
            sweep([(3.2+s*1.75, -7, top+2.4), (3.2+s*1.75, -10.9, 2.7)], .22, trim, section=[(-.8, -1), (.8, -1), (.8, 1), (-.8, 1)], angle=30)
            plank(3.2+s*1.75, -10.8, 1.4, .42, .42, 2.8, trim, .04)
        tuft(-6.6, -7.4, 1.8, 12, .9)
        with at((0, 0, 0)):
            mound(-4, 1, 9, 11, .5, seed=seed)
    return build


def pier():
    """The end of a pier with a wheel that turns for nobody. Stands in the sea, so its posts go deep."""
    rnd.seed(17)
    Z, W, D = 6.4, 45, 16.5
    for i in range(9):
        for y in (-7.2, 0, 7.2):
            if y == 0 and i % 2:
                continue
            x = -21+i*5.25
            lathe([(.95, -.4), (1, 1.4), (.86, 1.5), (.82, Z), (0, Z)], ["ink:rubber", "ink:rubber", "woodM:oldbark", "woodM:oldbark"], (x, y, 0), n=10)
        x = -21+i*5.25
        plank(x, 0, Z+.1, 1, D+.4, .9, "woodM:beam", .08)
        for y in (-8.5, 8.5):
            box((x, y, Z+.9), (1.3, .6, 2.6), "woodM:beam", .1, seg=1)
            ico((x, y+math.copysign(.35, y), Z+.8), .26, iron, 0)
        if i < 8:
            for y in (-7.2, 7.2):
                sweep([(x, y, 1.8), (x+5.25, y, Z-.3)] if i % 2 else [(x, y, Z-.3), (x+5.25, y, 1.8)], .24, "woodM:beam", 5)
    for i in range(26):
        plank(-W/2+(i+.5)*W/26, 0, Z+.85, W/26-.06, D, .44, rnd.choice(("woodL:planks", "woodM:planks", "woodL:planks", "trunk:planks")), 0)
    for y in (-8.3, 8.3):
        plank(0, y, Z+.6, W+.4, .5, .9, "woodM:beam", .08)
    t = Z+1.05
    fence([(-22.2, 8, t), (-22.2, -8, t), (22.2, -8, t), (22.2, 8, t), (-22.2, 8, t)], 2.9, "woodM:beam", "woodL:planks", 5.2, .34)
    # Wheel
    cx, cz, R = -4.6, t+14.4, 11.6
    for y in (-2.1, 2.1):
        for r, k in ((R, .27), (R*.66, .17)):
            torus((cx, y, cz), r, k, "coral:rustpaint" if r == R else "cream:rustpaint", (90, 0, 0), n=36, k=6)
        for i in range(12):
            a = i*30+15
            sweep([(cx+1.4*cos(rad(a)), y, cz+1.4*sin(rad(a))), (cx+R*cos(rad(a)), y, cz+R*sin(rad(a)))], .15, ("yellow", "coral", "marine", "cream")[i % 4]+":rustpaint", 5)
        for s in sides2:
            sweep([(cx+s*6.4, y*2.1, t), (cx+s*.5, y*1.35, cz)], .46, "cream:rustpaint", section=[(-1, -1), (1, -1), (1, 1), (-1, 1)], angle=30)
        plank(cx, y*1.72, t+4.6, 9.2, .5, .7, "marine:rustpaint", .06)
        cyl((cx, y*1.5, cz), 1.75, .7, "coral:rustpaint", (90, 0, 0), .15, 16)
        cyl((cx, y*1.72, cz), 1.15, .5, "g_warm", (90, 0, 0), .1, 14)
        for i in range(16):
            a = i*22.5
            ico((cx+R*1.02*cos(rad(a)), y*1.16, cz+R*1.02*sin(rad(a))), .24, "g_warm", 0)
    cyl((cx, 0, cz), .7, 6, iron, (90, 0, 0), .1, 12)
    for i in range(12):
        a = i*30
        x, z = cx+R*cos(rad(a)), cz+R*sin(rad(a))
        m = ("hullred", "yellow", "marine", "teal", "pink", "coral")[i % 6]+":paint"
        cyl((x, 0, z), .16, 4.6, iron, (90, 0, 0), 0, 6)
        with at((x, 0, z-2.9)):
            lathe([(0, -.5), (.9, -.42), (1.45, .1), (1.6, 1), (1.7, 1.05), (1.5, 1.05), (1.35, .2), (0, .1)], [m, m, m, "cream:paint", "cream:paint", "woodM:planks", "woodM:planks"], n=12)
            for q in (0, 120, 240):
                cyl((1.45*cos(rad(q)), 1.45*sin(rad(q)), 1.8), .08, 1.8, iron, b=0, n=5)
            lathe([(1.75, 2.6), (1.2, 3), (0, 3.4)], m, n=12)
            lathe([(0, 2.55), (1.75, 2.6)], m, n=12, inside=True)
    # Ice cream
    with at((13, .4, t)):
        w, d, h = 10.4, 8, 7
        box((0, 0, h/2), (w, d, h), "pink:paintwood", .15, seg=1)
        plank(0, 0, .5, w+.5, d+.5, 1, "cream:paintwood", .1)
        for x, wide in ((-2.5, 3.8), (2.6, 3.8)):
            pane(x, -d/2, 4.4, wide, 2.7, "cream:paintwood", cross=False)
        for s in sides2:
            with at((s*w/2, 0, 0), (0, 0, 90*s)):
                pane(0, 0, 4.4, 3.8, 2.7, "cream:paintwood", cross=False)
        for i in range(5):
            x = -3.6+i*1.8
            lathe([(.1, 3.1), (.32, 3.9), (0, 3.9)], "crust:food", (x, -d/2-.35, 0), n=7)
            ico((x, -d/2-.35, 4.1), .36, ("pink", "cream", "trunk")[i % 3]+":food", 1)
        n = 16
        for i in range(4):                       # striped awning on all four sides
            L = (w, d)[i % 2]+3
            with at(((0, w/2, 0, -w/2)[i], (-d/2, 0, d/2, 0)[i], h+1.7), (0, 0, i*90)):
                k = 11 if i % 2 == 0 else 9
                for j in range(k):
                    a, b = -L/2+L*j/k, -L/2+L*(j+1)/k
                    m = "pink:canvas" if j % 2 else "cream:canvas"
                    f_ = (L-3)/L
                    both([[(a*f_, .3, .1), (b*f_, .3, .1)], [(a, -1.5, -1.5), (b, -1.5, -1.5)], [(a, -1.5, -2.2), ((a+b)/2, -1.56, -2.5), (b, -1.5, -2.2)][::2]], m, 30, .06)
        box((0, 0, h+1.2), (w+.4, d+.4, 1.7), "cream:paintwood", .1, seg=1)
        with at((1, 0, h+1.6), (0, 14, 0)):
            lathe([(.4, 0), (2.3, 4.6), (2.55, 4.7), (2.55, 5.3), (0, 5.3)], "crust:sack" if False else "crust:straw", n=14)
            for a in range(0, 360, 45):
                sweep([(.5*cos(rad(a)), .5*sin(rad(a)), .1), (2.36*cos(rad(a+70)), 2.36*sin(rad(a+70)), 4.7)], .1, "woodM:straw", 4)
                sweep([(.5*cos(rad(a)), .5*sin(rad(a)), .1), (2.36*cos(rad(a-70)), 2.36*sin(rad(a-70)), 4.7)], .1, "woodM:straw", 4)
            for x, y, z, r, m in ((-1.3, -.4, 6.4, 2.1, "pink:food"), (1.35, .1, 6.3, 2, "berry:food"), (.1, .2, 8.6, 2.1, "cream:food")):
                S.sculpt(S.rough(S.join(S.ball((x, y, z), r), *[S.ball((x+r*.95*cos(q), y+r*.95*sin(q), z-r*.6), r*.36) for q in np.linspace(0, 6.28, 8)[:-1]], k=.35), .06, 1, int(z*3)), (x-r*1.5, y-r*1.5, z-r*1.2), (x+r*1.5, y+r*1.5, z+r*1.3), m, 330, 40)
            sweep([(0, .2, 10.4), (.3, .2, 11.2), (-.1, .2, 11.7)], [.8, .5, .06], "cream:food", 8)
            for i in range(14):
                a = i*137.5
                box((.1+1.95*cos(rad(a))*.7, .2+1.95*sin(rad(a))*.7, 8.7+1.5+.2*(i % 3)), (.16, .16, .55), ("hullred", "marine", "yellow", "teal")[i % 4]+":plastic", 0, (a, 40, a))
    # Lamp posts and bunting
    for x in (-20.6, 20.6):
        lathe([(.7, 0), (.7, .6), (.3, 1), (.24, 9.4), (.5, 9.6), (0, 9.7)], "woodD:rust", (x, -7, t), n=10)
        lathe([(.55, 9.7), (.95, 11.4)], "g_warm", (x, -7, t), n=8)
        for i in range(8):
            a = i*45
            sweep([(x+.6*cos(rad(a)), -7+.6*sin(rad(a)), t+9.7), (x+1.02*cos(rad(a)), -7+1.02*sin(rad(a)), t+11.4)], .08, "woodD:rust", 4)
        lathe([(1.25, 11.4), (1.1, 11.7), (.4, 12.3), (.3, 12.8), (0, 13)], "woodD:rust", (x, -7, t), n=8)
        lathe([(0, 11.4), (1.25, 11.4)], "woodD:rust", (x, -7, t), n=8, inside=True)
    a, b = Vector((-20.6, -7.2, t+9)), Vector((8, -4.6, t+8.4))
    line = lambda k: a+(b-a)*k-Vector((0, 0, 11*k*(1-k)))
    sweep([line(k) for k in np.linspace(0, 1, 11)], .07, rope, 4)
    for i in range(13):
        p, q = line((i+.15)/13), line((i+.85)/13)
        both([[tuple(p), tuple(q)], [tuple((p+q)/2+Vector((-.05, 0, -1.5))), tuple((p+q)/2+Vector((.05, 0, -1.5)))]], ("hullred", "yellow", "marine", "teal")[i % 4]+":canvas", 60, .02)


BIG = {"Lighthouse": lighthouse, "ShipWreck": ship, "TikiBar": tiki, "GiantSandcastle": castle_, "SurfShack": shack, "LifeguardStation": guard, "PierWheel": pier,
       "StiltHut": hut("marine:paintwood", WHITE, "teal:paintwood"), "StiltHutB": hut("yellow:paintwood", WHITE, "woodL:planks", False, 2),
       "StiltHutC": hut("pink:paintwood", WHITE, "cream:paintwood", False, 3), "StiltHutD": hut("teal:paintwood", WHITE, "yellow:paintwood", True, 4)}

if __name__ == "__main__":
    import kit
    kit.shade = soft_shade
    kit.run(BIG)

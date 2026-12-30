"""The things that stand around in the desert, built after assets/previews/Concept_Desert_Models2.png."""
import os
import sys

sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [here, os.path.join(here, "../boss_desk")]
from desert_big import *

SAND = "dune:sand"
GREEN, SPINE, FRUIT = "cactus:leaf", "warmwall:plastic", "berry:food"
CLOTHS = ("brick:canvas", "cream:canvas", "glaze:canvas")


def flower(x, y, z):
    for a, b in ring(6):
        ico((x+.17*a, y+.17*b, z), (.15, .15, .1), "snow:leaf", 1)
    ico((x, y, z+.07), .13, "yellow:leaf", 1)


def post(x, y, h, r=.42, lean=(0, 0), m=dark):
    """A rough beam that has been cut by hand."""
    sweep([(x, y, -.4), (x+lean[0]*.5, y+lean[1]*.5, h*.5), (x+lean[0], y+lean[1], h)], [r*1.1, r, r*.94], m,
          section=[(-1, -.7), (-.7, -1), (.7, -1), (1, -.7), (1, .7), (.7, 1), (-.7, 1), (-1, .7)], angle=26)


def lashing(x, y, z, r=.62):
    """Rope that holds two beams together."""
    for t in (-.28, 0, .28):
        torus((x, y, z+t), r, .13, rope, (0, 0, 0), n=8, k=4)
    for a in (40, -40):
        torus((x, y, z), r*1.12, .12, rope, (a, 90, 0), n=8, k=4)


def spines(shape, spots, size=.34):
    """Pairs of thorns, standing straight out of the skin."""
    for at_, way in spots:
        hit = S.touch(shape, at_, way, 8)
        if not hit:
            continue
        h = Vector(hit)
        g = np.array([[float(shape(np.array([h+Vector(e)*.05], np.float32))[0]-shape(np.array([h-Vector(e)*.05], np.float32))[0]) for e in ((1, 0, 0), (0, 1, 0), (0, 0, 1))]])[0]
        n = Vector(g.tolist()).normalized()
        q = n.to_track_quat("Z", "Y").to_euler()
        with at(tuple(h-n*.04), tuple(np.degrees(q))):
            for t in (28, -28):
                with at(rot=(t, 0, u(0, 90))):
                    lathe([(size*.16, 0), (0, size)], SPINE, n=3, angle=5)


def ribbed(shape, centre, folds, deep=.13):
    """Long folds all the way up, like a cactus has them."""
    cx, cy = centre
    return lambda p: shape(p)+deep*np.abs(np.sin(np.arctan2(p[:, 1]-cy, p[:, 0]-cx)*folds/2))


def saguaro(small=False):
    k = .56 if small else 1
    stem = lambda p: np.hypot(p[:, 0], p[:, 1])-k*(2.02-.32*np.clip(p[:, 2]/(14.4*k), 0, 1)**2)
    top_ = S.ball((0, 0, 14.4*k), (1.7*k, 1.7*k, 2*k))
    trunk_ = ribbed(lambda p: np.where(p[:, 2] > 14.4*k, top_(p), stem(p)), (0, 0), 12, .3*k)
    S.sculpt(trunk_, (-2.3*k, -2.3*k, -.4), (2.3*k, 2.3*k, 16.8*k), GREEN, 1900 if not small else 800, 170)
    size = .62 if not small else .42

    def rows(shape, x, y, z0, z1, ribs, n, r):          # thorns stand on the ridges
        for i in range(ribs):
            a = i*2*pi/ribs
            for j in range(n):
                z = z0+(z1-z0)*(j+(.5 if i % 2 else 0))/n
                spines(shape, [((x+cos(a)*r*2, y+sin(a)*r*2, z), (-cos(a), -sin(a), 0))], size)
    rows(trunk_, 0, 0, 1*k, 15.4*k, 12, 7 if not small else 4, 2.2*k)
    for s, z, out, top in ((-1, 5.4, 4.3, 10.4), (1, 4.6, 4.15, 11.8)):
        if small and s > 0:
            z, top = 3.8, 9.2
        pts = [(s*.8, 0, z), (s*(out-1.7), -.1, z+.1), (s*(out-.6), -.15, z+.75), (s*out, -.15, z+2), (s*out, -.1, top)]
        arm = S.path([tuple(v*k for v in p) for p in pts], [r*k for r in (1.2, 1.26, 1.3, 1.32, 1.22)], .3*k)
        upright = ribbed(arm, (s*out*k, -.12*k), 10, .22*k)
        cy, cz = -.12*k, (z+.2)*k
        lying = lambda p, a=arm: a(p)+.22*k*np.abs(np.sin(np.arctan2(p[:, 1]-cy, p[:, 2]-cz)*5))
        def shape(p, a=upright, b=lying, e=(z+2)*k, w=1.4*k):
            t = np.clip((p[:, 2]-e)/w+.5, 0, 1)
            return a(p)*t+b(p)*(1-t)
        S.sculpt(shape, (min(s*.6, s*5.8)*k, -1.6*k, (z-1.5)*k), (max(s*.6, s*5.8)*k, 1.4*k, (top+1.4)*k), GREEN, 1000 if not small else 420, 96)
        rows(shape, s*out*k, -.12*k, (z+1.9)*k, (top+.5)*k, 10, 4 if not small else 2, 1.5*k)
    if not small:
        for a, d in ((0, 0), (2, .7), (4.2, .62)):
            flower(cos(a)*d, sin(a)*d, 16.4-d*.4)


def pads():
    """A prickly pear with ripe fruit."""
    def leaf(c, r, rot):
        go, egg = S.turned(c, rot), S.ball(c, r, rot)
        def f(p):
            q = go(p)
            return egg(p)+.1*np.abs(np.sin(np.arctan2(q[:, 1]/r[1], q[:, 0]/r[0])*5))*np.clip(1.15-np.abs(q[:, 2])/r[2], 0, 1)
        return f
    spec = [((-.1, .45, 4.6), (1.8, 1.05, 2.4), (0, -4, 10)), ((-2.3, .1, 2.2), (1.55, 1, 2.2), (0, -34, -20)), ((1.5, -.8, 2.25), (1.85, 1.1, 2.35), (0, 22, 16)), ((-.2, .15, 1.2), (1.05, .95, 1.9), (0, 0, 0))]
    for i, (c, r, rot) in enumerate(spec):
        shape = leaf(c, r, rot)
        S.sculpt(shape, (c[0]-2.9, c[1]-2, max(-.4, c[2]-2.9)), (c[0]+2.9, c[1]+2, c[2]+2.9), GREEN, 1000 if i < 3 else 300, 84)
        if i < 3:
            m = Euler([rad(v) for v in rot]).to_matrix()
            for j in range(26):                          # all around, denser on the rim
                a, z = j*2.39996, 1-2*(j+.5)/26
                q = Vector((cos(a)*(1-z*z)**.5*r[0], sin(a)*(1-z*z)**.5*r[1], z*r[2]))
                spines(shape, [(tuple(Vector(c)+m @ q*1.6), tuple(-(m @ q)))], .42)
    for x, y, z, s, lean in ((-.35, .5, 7.25, 1.05, -8), (1.2, .4, 6.75, 1.25, 30), (-3.8, .1, 4.3, 1.1, -42), (2.95, -.95, 4.5, 1.3, 34)):
        with at((x, y, z), (0, lean, 0), s):
            S.sculpt(S.rough(S.ball((0, 0, 0), (.56, .56, .72)), .03, .5, int(x*9)), (-.7, -.7, -.8), (.7, .7, .8), FRUIT, 220, 30)
            lathe([(.24, .62), (.27, .74), (.2, .76), (0, .68)], "darkred:food", n=9)
            for j in range(7):
                a = j*2.4
                with at((cos(a)*.5, sin(a)*.5, -.35+j*.13), (0, 90, a*57.3)):
                    lathe([(.06, 0), (0, .2)], SPINE, n=3, angle=5)


def barrel_cactus():
    k = 1.55
    body = ribbed(S.ball((0, 0, 1.25), (k, k, 1.5)), (0, 0), 17, .2)
    S.sculpt(body, (-1.8, -1.8, -.4), (1.8, 1.8, 3), GREEN, 1300, 90)
    spines(body, [((cos(a)*4, sin(a)*4, z), (-cos(a), -sin(a), 0)) for i in range(17) for a in [(i+.5)*2*pi/17] for z in ((.6, 1.7) if i % 2 else (1.15, 2.2))], .46)
    for i in range(9):
        with at((0, 0, 2.62), (0, 0, i*40)):
            loft([[(x, -w, z), (x, w, z), (x, w*.6, z-.1), (x, -w*.6, z-.1)] for x, w, z in ((.1, .1, .1), (.5, .22, .34), (.86, .05, .46))], "yellow:leaf", 30)
    ico((0, 0, 2.78), (.3, .3, .2), "orange:leaf", 1)


def hewn(c, size, m, tris, fine, faces=5, k=.1, square=.92, rot=(0, 0, 0), chips=3, cracks=0, bands=(), wild=.012, low=True, seed=0):
    """Stone with real edges: flat sides, corners knocked off, now and then a crack."""
    w, d, h = size
    spin = Euler([rad(r) for r in rot]).to_matrix()
    place = lambda x, y, z: tuple(Vector(c)+spin @ Vector((x*w/2, y*d/2, z*h/2)))
    shape, less = S.boulder(c, size, faces, k, square, rot), min(size)
    away = [S.boulder(place(rnd.choice((-1, 1))*u(.92, 1.03), rnd.choice((-1, 1))*u(.92, 1.03), u(-.7, 1)), (less*u(.2, .42), less*u(.2, .42), less*u(.16, .36)), 7, .05, .3, (u(0, 90), u(0, 90), u(0, 90))) for _ in range(chips)]
    for _ in range(cracks):
        x, z, side = u(-.5, .5), 1.05, rnd.choice((-1, -1, 1))
        line = []
        while z > -.4:
            line.append(place(x, side*.97, z))
            x, z = x+u(-.32, .32), z-u(.3, .55)
        away.append(S.path(line, [less*.035]*(len(line)-1)+[.01], .01))
    if away:
        shape = S.cut(shape, *away, k=.05)
    r = Vector(size).length/2
    S.sculpt(S.rough(shape, wild*less**.5, less*.8, seed), (c[0]-r, c[1]-r, max(-.4, c[2]-r) if low else c[2]-r), (c[0]+r, c[1]+r, c[2]+r), m, tris, fine, bands)


def layered(c, size, faces, tris, fine, tilt=(0, 0, 0), bands=2, seed=0, base=True, chips=4, cracks=1, square=.72):
    """A red boulder with pale layers running through it."""
    lines, z = [], c[2]-size[2]*.26
    n = Vector((u(-.14, .14), u(-.1, .1), 1)).normalized()
    for i in range(bands):
        lines += [((c[0], c[1], z), tuple(n), "tan:cliff"), ((c[0], c[1], z+size[2]*u(.08, .12)), tuple(n), RED)]
        z += size[2]*u(.3, .4)
    hewn(c, size, RED, tris*2, int(fine*1.3), faces, .09, square, tilt, chips, cracks, lines, .03, base, seed)


def pebbles(spots, m=RED):
    for x, y, r in spots:
        hewn((x, y, r*.32), (r*1.5, r*1.25, r*1.15), m, 90, 22, 4, .05, .8, (u(-9, 9), u(-9, 9), u(0, 90)), 1)


def rock():
    layered((0, 0, 2.2), (8.6, 6.4, 6), 9, 620, 76, (0, 4, 12), 1, 1)
    layered((3.6, -1.6, 1.1), (4, 3.4, 3.4), 7, 240, 44, (0, -5, 30), 0, 2, cracks=0)
    pebbles(((-3.4, -2.9, 1.5), (-1.8, -3.4, .9), (4.8, 1.9, 1.3)))


def slab():
    layered((-1.4, .8, 2.7), (12.4, 7, 7.4), 9, 1300, 104, (0, 6, 4), 1, 5, cracks=2)
    layered((3.6, .2, 1.9), (9.6, 7.4, 5), 8, 1000, 90, (0, 4, -9), 1, 6, cracks=1)
    layered((2.2, -2.3, .9), (8.4, 4.6, 3.4), 7, 620, 76, (0, -3, 5), 1, 7, cracks=1)
    pebbles(((-6.2, -3.2, 1.7), (-3.4, -4.4, 1.1), (7.6, -3.2, 1.3), (-4.6, -4.2, .7)))


def balanced():
    """Stones on top of each other that should have fallen down long ago."""
    layered((-1.8, .3, 2.5), (8.4, 7.6, 6.6), 7, 900, 84, (0, 2, 6), 1, 11, cracks=2, square=.86)
    layered((3.2, -.6, 2), (7, 6.8, 5.4), 7, 700, 76, (0, -3, -10), 1, 15, cracks=1, square=.86)
    layered((.4, 0, 8), (5.6, 5.2, 4.8), 13, 500, 56, (0, 9, 30), 0, 12, False, cracks=1, square=.3)
    layered((.1, 0, 11.4), (10.6, 8, 3.2), 5, 900, 84, (0, -2, -8), 0, 13, False, chips=6, cracks=2, square=.96)
    layered((-.4, -.4, 13.9), (4, 3.6, 2.6), 8, 260, 40, (0, 6, 20), 0, 14, False, cracks=0)
    pebbles(((-4.9, -3.8, 1.5), (4.6, -4.3, 1.8), (6, 1.4, 1.1), (1.4, -4.9, .8)))


def arch_rock():
    # One wall of rock with a round opening through it, higher on the left where a tower stood
    wall = S.join(S.boulder((-9.8, 0, 7.4), (9.6, 8.4, 16.4), 13, .3, .55), S.boulder((9.8, 0, 6.6), (9.4, 8.6, 14.6), 13, .3, .55, (0, 0, 20)), S.boulder((0, 0, 13), (22, 6.4, 6.6), 13, .25, .5), S.boulder((-10.4, .2, 14.4), (5.6, 5.8, 7), 9, .25, .6), k=1.1)
    wall = S.join(wall, S.block((0, 0, 8), (19, 6, 13), 1.2), k=.6)
    span = S.cut(wall, S.join(S.ball((.2, 0, 4.2), (6.3, 30, 8)), S.block((.2, 0, .5), (12.4, 30, 7), 1.5), k=1), k=.7)
    ledges = S.join(span, S.boulder((-13.4, .6, 1.8), (6.4, 9, 5), 8, .12, .7), S.boulder((13.6, -.4, 2.8), (6, 9, 7), 8, .12, .7), k=.6)
    S.sculpt(S.rough(S.strata(ledges, 1.9, .4, 8), .09, 2.4, 8), (-17, -5.8, -.4), (17, 5.8, 19.2), RED, 9500, 220,
             tone=lambda mid: "brick:cliff" if int(mid[2]/1.9+.3*np.sin(mid[0]*.21+8)+.24*np.sin(mid[1]*.27+1)+8) % 3 == 1 else None)
    for x, y, r in ((-12, -3, 1.6), (-5.6, -3.4, 1.3), (5.6, 3.3, 1.5), (12, -2.9, 1.9), (1.4, -1, .8)):
        layered((x, y, r*.3), (r*1.3, r*1.2, r), 8, 40, 18, bands=0)


def dead_tree():
    """Two thick limbs that wind around each other, with bark in long furrows."""
    k = 1.22
    sc = lambda pts: [tuple(v*k for v in p) for p in pts]
    big = [([(.5, .1, -.6), (.75, .2, .9), (.1, .3, 2.3), (-.8, .1, 3.7), (-2, .2, 5.3), (-3.1, 0, 7), (-4.3, -.2, 7.9)], [1.3, .92, .8, .7, .55, .4, .26]),
           ([(-.7, -.2, -.6), (-.5, -.2, .8), (.35, -.35, 2.2), (1.1, 0, 3.7), (1.9, -.2, 5.2), (2.4, .1, 6.9), (3.3, 0, 8.4)], [1.25, .9, .8, .68, .55, .4, .26]),
           ([(.5, -.3, 1.6), (1.9, -.7, 2.7), (3.4, -.8, 2.9), (4.6, -.9, 3.7), (5.9, -1, 3.9)], [.66, .5, .4, .3, .17]),
           ([(-1.5, .1, 4.6), (-2.9, -.6, 5), (-4.4, -.5, 5.5), (-5.7, -.3, 5)], [.42, .36, .27, .15]),
           ([(-2, .2, 5.3), (-1.2, .6, 6.8), (-1.3, .5, 8.6), (-.8, .7, 10)], [.44, .37, .27, .15]),
           ([(1.9, -.2, 5.1), (3.3, -.5, 6.1), (4.8, -.4, 6.2), (5.9, -.5, 5.5)], [.42, .35, .26, .15]),
           ([(3.4, -.8, 2.9), (4.7, -1, 2.2), (5.4, -1.1, 1.1)], [.32, .23, .12])]
    for a, r in ((10, 3), (62, 2.6), (118, 2.7), (170, 3.2), (218, 2.7), (262, 2.5), (315, 2.9)):
        c, d = cos(rad(a)), sin(rad(a))
        big.append(([(c*.5, d*.4, .8), (c*r*.55, d*r*.5, .3), (c*r, d*r*.9, -.45)], [.62, .42, .18]))
    def grown(p, r):
        line = curve(sc(p), 3)
        return S.limb(line, np.interp(np.linspace(0, 1, len(line)), np.linspace(0, 1, len(r)), [v*k for v in r]), 9 if r[0] > .8 else 6, .3, 1.1)
    bark = S.join(*[grown(p, r) for p, r in big], k=.2)
    S.sculpt(bark, (-7.6, -3.9, -.4), (7.6, 3.6, 12.8), "bark:oldbark", 7000, 280)
    for tip, way, r in (((-4.3, -.2, 7.9), (-1, 0, .7), .24), ((3.3, 0, 8.4), (.5, .1, 1), .24), ((5.9, -1, 3.9), (1, 0, .1), .16), ((-5.7, -.3, 5), (-.8, 0, -.6), .14), ((-.8, .7, 10), (.3, .1, 1), .14),
                        ((5.9, -.5, 5.5), (.9, 0, -.5), .14), ((5.4, -1.1, 1.1), (.4, 0, -.9), .11), ((-3.1, 0, 7), (0, .2, 1), .2), ((2.4, .1, 6.9), (-.7, .2, .8), .2), ((-4.4, -.5, 5.5), (-.4, 0, 1), .17), ((4.8, -.4, 6.2), (.5, 0, 1), .16), ((4.6, -.9, 3.7), (.2, 0, 1), .17)):
        o, v = Vector(tip), Vector(way).normalized()
        for turn, long in ((24, 1.5), (-32, 1.15)):
            w = Matrix.Rotation(rad(turn), 3, "Y") @ v
            p1, p2 = o+w*long*.5+Vector((0, u(-.12, .12), 0)), o+(w*.86+Vector((0, u(-.2, .2), .3)))*long
            sweep(sc([tuple(o-v*.12), tuple(p1), tuple(p2)]), [r*k*.95, r*.7*k, .055], "bark:oldbark", 6)


def telegraph():
    """Leans, but the line still hums."""
    with at(rot=(0, 9, 0)):
        S.sculpt(S.limb([(0, 0, -.8), (.05, 0, 7), (0, .05, 14), (.06, 0, 20)], [.95, .86, .8, .74], 7, .1, .1), (-1.2, -1.2, -.6), (1.2, 1.2, 19.9), "woodD:oldbark", 760, 170)
        for z, w in ((18.4, 7.6), (15.2, 8)):
            with at((0, -.86, z), (0, u(-3, 3), 0)):
                plank(0, 0, 0, w, .74, 1.05, "woodD:beam", .1)
                for s in sides2:
                    plank(s*(w/2-.1), 0, .02, .26, .8, 1.12, iron, .03)
                for x in (-1.9, 0, 1.9):
                    cyl((x, -.42, 0), .22, .2, iron, (90, 0, 0), .04, 7)
                for s in sides2:
                    for x in (w/2-.7, w/2-2.1) if z > 17 else (w/2-.8,):
                        lathe([(.2, 0), (.2, .25), (.56, .32), (.62, .5), (.36, .62), (.36, .74), (.52, .82), (.56, .98), (.32, 1.1), (.32, 1.22), (.42, 1.32), (.3, 1.6), (0, 1.66)], "stoneD:ceramic", (s*x, 0, .5), n=10)
            for s in sides2:
                sweep([(s*.5, -.8, z-2.2), (s*2.3, -.9, z-.4)], .17, iron, 6)
        for i in range(5):
            plank((-.95, .95)[i % 2], -.1, 3+i*2.1, .9, .22, .22, iron, 0)
    drift([(0, .4, 1.3)])


def old_column(low=False):
    def shaft(z, h, r0, r1, seed, cracks):
        flute = lambda p: S.pipe((0, 0, z+h/2), r0, h, 2, r1)(p)+.2*np.abs(np.sin(np.arctan2(p[:, 1], p[:, 0])*7))
        away = []
        for i in range(7):
            a, y = i*2.4+seed, z+h*(.08+.84*((i*.37+.1) % 1))
            away.append(S.boulder((cos(a)*r0*1.06, sin(a)*r0*1.06, y), (u(.5, 1.1), u(.5, 1.1), u(.4, 1.1)), 7, .05, .3, (u(0, 90), 0, u(0, 90))))
        for a, y0, y1 in cracks:
            n = 7
            line = [(cos(rad(a+i*9+u(-7, 7)))*r0*.97, sin(rad(a+i*9+u(-7, 7)))*r0*.97, z+h*(y0+(y1-y0)*i/(n-1))) for i in range(n)]
            away.append(S.path(line, [.05]+[.13]*(n-2)+[.04], .02))
        return S.cut(flute, *away, k=.05)
    if low:
        with at((0, -3.4, 1.9), (-90, 0, 0)):
            S.sculpt(shaft(0, 6.8, 2.15, 2.1, 2, [(-60, .1, .8)]), (-2.4, -2.4, -.1), (2.4, 2.4, 6.9), STONE, 1300, 84)
        with at((1.1, 4.4, 1.1), (12, 24, 40)):
            S.sculpt(shaft(-1.1, 2.2, 2.1, 2.1, 7, []), (-2.4, -2.4, -1.2), (2.4, 2.4, 1.3), STONE, 700, 56)
    else:
        hewn((0, 0, .8), (6.4, 6.4, 2.6), STONE, 700, 72, 3, .08, .97, chips=5, cracks=2)
        lathe([(2.75, 2), (2.98, 2.2), (3, 2.45), (2.8, 2.7), (2.62, 2.78), (2.9, 2.95), (2.88, 3.2), (2.66, 3.4)], STONE, n=28)
        S.sculpt(shaft(3.2, 9.4, 2.66, 2.48, 3, [(-120, .95, .3), (-50, .6, .02), (60, .9, .4)]), (-3, -3, 3.1), (3, 3, 12.7), STONE, 2600, 116)
        lathe([(2.4, 12.3), (2.75, 12.45), (2.8, 12.7), (2.6, 12.95)], STONE, n=28)
        hewn((0, 0, 14), (5.8, 5.8, 2.4), STONE, 900, 72, 3, .08, .97, chips=7, cracks=2, low=False)
    pebbles(((-4, -1.6, 2.1), (-2.7, -4, 1.2), (3.4, -3, 1.7), (4.2, .6, .9), (-4.4, .9, 1)) if not low else ((-2.8, .8, 1.1), (3, -.9, .9)), STONE)


def ashlar(x, y, z, w, d, h, tris=150):
    """One squared stone with worn corners."""
    hewn((x, y, z+h/2), (w-.05, d-.05, h-.03), rnd.choice((STONE, STONE, STONE, "tan:carved")), tris, 34, 2, .06, .97, (0, 0, u(-1.5, 1.5)), rnd.choice((1, 2, 2, 3)), rnd.choice((0, 0, 1)), low=False, seed=int(u(0, 999)))


def ruin_stairs():
    """Stairs that lead nowhere any more, up to a piece of wall."""
    H = 1.55
    for j in range(4):                                          # wide steps, seen from the front
        ashlar(-2.2+u(-.1, .1), -4.4+j*1.75, j*H-.3, 7.6-j*.15, 2.5, H+.3, 330)
    for y, n in ((-3.2, 1), (-1.1, 2), (1, 3), (3.1, 4)):       # low wall on the left
        for j in range(n):
            ashlar(-7+(j % 2)*.12, y+u(-.06, .06), j*H-.3*(j == 0), 2.1, 2.1, H+.3*(j == 0))
    for x, y, n in ((2.8, -1.4, 3), (4.9, -1.4, 2), (2.8, .8, 5), (5, .8, 4), (7.1, .8, 3), (2.8, 3, 6), (5, 3, 6), (7.1, 3, 4)):
        j = 0
        while j < n:                                            # some stones stand upright and are two courses high
            two = rnd.random() < .3 and j < n-1
            ashlar(x+u(-.05, .05), y+u(-.05, .05), j*H-.3*(j == 0), 2.15, 2.2, H*(2 if two else 1)+.3*(j == 0))
            j += 2 if two else 1
    for x in (-4.8, -2.6, -.4):
        for j in range(4):
            ashlar(x, 3.1, j*H-.3*(j == 0), 2.2, 2.1, H+.3*(j == 0), 90)
    pebbles(((4.4, -4, 2.3), (2.2, -5.2, 1.7), (6.4, -2.6, 1.2), (-7.4, -5, 1.3), (-8.6, -3.7, .8), (1, -6.3, .8), (6.6, -4.4, .8)), STONE)


def ruin_wall():
    for j, n in enumerate((7, 7, 6, 4, 2)):
        for i in range(n):
            ashlar(-7+(i+.5)*2.2+(j % 2)*.55-.4, u(-.1, .1), -.4+j*1.85, 2.2, 2.9, 1.85, 104)
    pebbles(((5.8, -2.2, 1.8), (3.6, -2.6, 1.1), (6.9, .9, 1.2)), STONE)


def stone_well():
    for j in range(4):
        for i in range(10):
            a = i*36+(18 if j % 2 else 0)
            with at((0, 0, 0), (0, 0, a)):
                ashlar(2.75, 0, -.4+j*1, 1.25 if j < 3 else 1.5, 1.74, 1 if j < 3 else .8, 96)
    cyl((0, 0, .4), 2.2, .3, "glaze:ceramic", b=0, n=14)
    lathe([(2.2, 0), (2.2, 3)], "stoneD:stone", n=14, inside=True)
    for s in sides2:
        post(s*3.6, 0, 9.4, .5)
        for z in (.5, 8.9):
            box((s*3.6, 0, z), (1.24, 1.24, .5), iron, .06, seg=1)
        sweep([(s*3.6, 0, 6.6), (s*2.4, 0, 8)], .2, dark, 5)
    cyl((0, 0, 8.4), .42, 8.8, wood, (0, 90, 0), .08, 10)
    for i in range(6):
        torus((-.75+i*.3, 0, 8.4), .58, .17, rope, (0, 90, 0), n=12, k=5)
    for x in (-.12, .14):
        sweep([(x, -.5, 8.4), (x*.5, -.1, 5.6)], .1, rope, 5)
    sweep(curve([(-.72, 0, 4.6), (-.5, 0, 5.4), (0, 0, 5.75), (.5, 0, 5.4), (.72, 0, 4.6)], 2), .08, iron, 5)
    lathe([(0, 3), (.66, 3), (.88, 4.7), (.76, 4.7), (.6, 3.3), (0, 3.3)], [dark, wood, dark, dark, "glaze:ceramic"], n=12, angle=24)
    for z in (3.35, 4.35):
        r = .66+(z-3)*.13
        lathe([(r+.02, z-.1), (r+.09, z-.08), (r+.09, z+.08), (r+.02, z+.1)], iron, n=12)


def stall_red():
    for x, y, h, lean in ((-5.8, -2.6, 9.9, (.1, 0)), (5.8, -2.6, 9.5, (-.1, .1)), (-5.6, 2.9, 12, (0, .1)), (5.6, 2.9, 11.5, (.1, 0))):
        post(x, y, h, .58, lean)
    for y, z in ((-2.7, 8.2), (2.9, 10)):
        cyl((0, y, z), .3, 13, wood, (0, 90, 0), .06, 8)
        for s in sides2:
            lashing(s*5.75, y, z)
    for s in sides2:
        sweep([(s*5.7, -3.4, 8), (s*5.6, 3.5, 10.3)], .26, wood, 7)
    with at((0, 3, 10.1)):
        awning(11, 6.5, 2.05, "red:canvas", canvas, 9)
    # Counter with everything on it
    plank(0, -.9, 3.35, 9.6, 3.3, .4, wood, .08)
    for i in range(9):
        plank(-4.2+i*1.05, -2.3, 1.45, 1, .28, 3.5, (wood, dark, pale)[i % 3], .05)
    for s in sides2:
        plank(s*4.55, -.9, 1.45, .3, 2.8, 3.5, dark, .05)
    for x, y, z, r, h, m in ((-3.7, -1.5, 3.55, .7, 1.6, "copper:ceramic"), (-2.1, -.7, 3.55, .55, 1.3, "brick:ceramic"), (2, -1.4, 3.55, .66, 1.5, "copper:ceramic"), (3.4, -.6, 3.55, .82, 2.3, "glaze:ceramic"), (4.2, -1.8, 3.55, .5, 1.1, "tan:ceramic")):
        vase(x, y, z, r, h, m)
    for x, m in ((-.9, "orange:food"), (.6, "darkred:food")):
        lathe([(.5, 3.55), (.86, 4), (.78, 4), (.4, 3.8)], "woodD:wood", (x, -1.7, 0), n=10)
        for i in range(5):
            ico((x+.36*cos(i*1.3), -1.7+.36*sin(i*1.3), 4.1+(i == 4)*.2), .28, m, 1)
    vase(-3.6, -4.1, 0, .9, 2.2, "tan:ceramic")
    vase(4.8, -4, 0, 1, 2.8, "tan:ceramic")
    crate(-6.6, 1, 0, 2.6, 6)
    lantern(-5.9, -4.2, 7.9, (-5.8, -2.7, 8.4))
    lantern(5.9, -4.2, 7.7, (5.8, -2.7, 8.2))


def stall_blue():
    for x, y, h, lean in ((-5.8, -2.8, 9.7, (0, 0)), (5.8, -2.8, 9.3, (-.1, 0)), (-5.7, 2.9, 12, (.1, 0)), (5.7, 2.9, 11.2, (0, .1))):
        post(x, y, h, .58, lean)
    for y, z in ((-2.8, 8.2), (2.9, 9.9)):
        cyl((0, y, z), .3, 13, wood, (0, 90, 0), .06, 8)
        for s in sides2:
            lashing(s*5.8, y, z)
    n = 14
    def cloth(x, t):         # t from the back beam to the hanging edge
        sag, wave = 1-(x/5.9)**2, .1*sin(x*2.3+1)+.06*sin(x*5.1)
        if t <= 1:
            return (x, 3.3-6.5*t, 10.35-2*t-sag*1.05*sin(pi*t)-wave*t)
        return (x+.05*wave, -3.2-.35*(t-1)-wave*.9, 8.35-(t-1)*(1.5+.5*sin(x*1.1))-wave*.5)
    line = [i/9 for i in range(10)]+[1.15, 1.7, 2]
    for a in range(len(line)-1):
        m = "cream:canvas" if a in (1, 4, 7, 11) else "royal:canvas"
        for side in (.05, -.05):
            bm = bmesh.new()
            for i in range(n):
                q = [cloth(11.6*(k/n-.5), line[t]) for k, t in ((i, a), (i, a+1), (i+1, a+1), (i+1, a))]
                f = bm.faces.new([bm.verts.new((x, y-(side if a > 8 else 0), z+(side if a <= 8 else 0))) for x, y, z in q])
                f.normal_update()
                way = -f.normal.y if a > 8 else f.normal.z
                if (way > 0) != (side > 0):
                    f.normal_flip()
            bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.001)
            emit(bm, m, 60)
    # Rugs on a line, one of them red with a pattern
    for x, w, m, b in ((-.8, 4.8, "hullred:cloth", "yellow:cloth"), (3.7, 3.2, "darkred:cloth", "cream:cloth")):
        plank(x, 2.5, 5.7, w, .22, 6.2, m, .05)
        for z in (3, 8.4):
            plank(x, 2.36, z, w-.4, .1, .36, b)
        for s in sides2:
            plank(x+s*(w/2-.36), 2.36, 5.7, .3, .1, 5.1, b)
        for i in range(9):       # small teeth along the edge
            for s in sides2:
                plank(x+s*(w/2-.72), 2.35, 3.55+i*.54, .3, .1, .3, b, 0, (0, 45, 0))
        for z, q in ((5.7, 2.1), (3.9, 1.1), (7.5, 1.1)):
            plank(x, 2.34, z, q*.8, .1, q*.8, b, 0, (0, 45, 0))
            plank(x, 2.3, z, q*.4, .1, q*.4, m, 0, (0, 45, 0))
        for i in range(int(w*2)):
            plank(x-w/2+.25+i*.5, 2.5, 2.35, .16, .1, .5, "cream:canvas")
    plank(-.4, -.6, .06, 6.6, 4.2, .14, "darkred:cloth", 0, (0, 0, 3))
    plank(-.4, -.6, .1, 5.6, 3.2, .14, "yellow:cloth", 0, (0, 0, 3))
    plank(-.4, -.6, .14, 5, 2.6, .14, "brick:cloth", 0, (0, 0, 3))
    trunk_box(3.9, -1.2, 0, 3, 2, 1.8, STRIPE, -5)
    trunk_box(3.7, -1.1, 1.85, 2.4, 1.7, 1.5, "trunk:leather", 6)
    trunk_box(-4.3, -.2, 0, 2.4, 1.9, 2.2, "stoneD:paint", 4)
    trunk_box(1.2, -2.6, 0, 2.2, 1.6, 1.4, "trunk:leather", -8)
    plank(-1.4, 1.5, 1.5, 4.6, 1.8, .3, wood, .06)
    for x in (-3.3, .5):
        plank(x, 1.5, .7, .34, 1.4, 1.5, dark, .04)
    for x, r, h, m in ((-3, .5, 1.3, "gold:metal"), (-.2, .62, 1.6, "gold:metal"), (.5, .36, .9, "teal:ceramic")):
        vase(x, 1.4, 1.65, r, h, m)
    crate(-4.1, 1.7, 0, 2.3, -6)
    for x, y, z, r, h, m in ((-4.4, -.3, 2.3, .55, 1.6, "gold:metal"), (-1.7, .1, 0, .8, 2.1, "gold:metal"), (-2.9, -1.4, 0, .6, 1.4, "brass:metal"), (5.2, 1.4, 0, .8, 2.2, "brick:ceramic")):
        vase(x, y, z, r, h, m)
    lantern(-4.6, -3.4, 7.8, (-4.6, -2.8, 8.2))
    lantern(4.4, -3.4, 7.6, (4.4, -2.8, 8.1))


def hand_cart():
    for i in range(5):
        plank(.6, -1.8+i*.9, 2.6, 8, .86, .32, (wood, pale)[i % 2], .06)
    for s in sides2:
        plank(-.6, s*2.15, 2.3, 13, .42, .5, dark, .07)
        for x in (-3.1, .6, 4.3):
            plank(x, s*2.3, 3.9, .42, .34, 2.6, dark, .06)
        plank(.6, s*2.3, 3.6, 8, .28, .74, wood, .06)
        plank(.6, s*2.3, 4.6, 8, .28, .74, pale, .06)
        with at((.6, s*2.95, 1.95), (90, 0, 0)):
            torus((0, 0, 0), 2.05, .3, iron, n=20, k=6)
            lathe([(1.5, -.2), (1.9, -.24), (1.9, .24), (1.5, .2), (1.5, -.2)], dark, n=20)
            for a in range(0, 180, 30):
                plank(0, 0, 0, 3.3, .2, .3, wood, 0, (0, 0, a+8))
            lathe([(0, -.6), (.4, -.6), (.55, -.3), (.55, .3), (.4, .6), (0, .6)], iron, n=10)
    cyl((.6, 0, 1.95), .28, 5.8, iron, (90, 0, 0), 0, 8)
    plank(4.5, 0, 4, .3, 4.3, 1.9, wood, .06)
    plank(-6.4, 0, 2.3, .42, 5.2, .5, dark, .07)
    for x in (-5.4,):
        plank(x, 0, 1, .5, .5, 2.8, dark, .06)
    for x, y, r, h, m in ((-1.9, -.7, 1.1, 2.9, "brick:ceramic"), (.7, .5, 1.15, 3.5, "gold:ceramic"), (-1.7, 1.1, .8, 2.1, "copper:ceramic")):
        vase(x, y, 2.76, r, h, m)
    trunk_box(3.1, .2, 2.76, 2.2, 2.6, 2.4, "trunk:leather", 0)
    crate(3, .1, 5.1, 1.5, 12)
    for i in range(4):
        plank(1.2+i*.5, -2.3, 4.5, .5, .5, 1.3, ("darkred:cloth", "yellow:cloth")[i % 2], .04)


def cubicle():
    """Somebody is still expected here at nine."""
    for x, y, w, d in ((0, 3.9, 12, .5), (-5.75, .4, .5, 7.4)):
        box((x, y, 3.2), (w, d, 7.2), "felt:cloth", .1, seg=1)
        for z in (.3, 6.75):
            box((x, y, z), (w+.12, d+.14, .34), "charcoal:paint", .04, seg=1)
    for x, y in ((-5.75, -3.4), (-5.75, 3.9), (6, 3.9)):
        box((x, y, 3.3), (.7, .7, 7.6), "charcoal:paint", .08, seg=1)
    # Desk
    plank(1.1, 1.9, 3, 5.6, 3, .32, wood, .08)
    for x in (-1.5, 3.7):
        plank(x, 1.9, 1.3, .4, 2.8, 3.2, dark, .06)
    plank(1.1, 3.1, 1.9, 5, .2, 1.8, dark, .04)
    with at((1.3, 2.4, 3.16)):
        box((0, 0, .3), (1.7, 1.5, .5), "warmwall:plastic", .08, seg=1)
        box((0, .1, 1.45), (2.2, 1.7, 1.8), "warmwall:plastic", .16, seg=1)
        box((0, -.72, 1.5), (1.66, .2, 1.28), "screen:ceramic", .06, seg=1)
        box((0, -1.55, .1), (2, .7, .2), "warmwall:plastic", .04, seg=1)
        for i in range(3):
            box((0, -1.74+i*.2, .22), (1.7, .14, .1), "snow:plastic", 0)
    lathe([(.24, 3.16), (.3, 3.75), (.24, 3.75), (.22, 3.3), (0, 3.3)], "brick:ceramic", (3.1, .9, 0), n=10)
    for i in range(3):
        cyl((-.7+i*.07, 1.6, 3.6), .05, .9, "yellow:wood", (u(-9, 9), u(-9, 9), 0), 0, 5)
    lathe([(.26, 3.16), (.26, 3.7), (.2, 3.7), (.2, 3.2), (0, 3.2)], iron, (-.62, 1.6, 0), n=9)
    # Cabinets
    for x, y, h, m in ((-4.3, 2.4, 3.6, "stone:paint"), (4.7, 1.9, 3.3, "stone:paint")):
        box((x, y, h/2), (1.9, 2.3, h), m, .07, seg=1)
        for i in range(int(h/1.05)):
            z = .58+i*1.05
            box((x, y-1.18, z), (1.6, .14, .9), m, .04, seg=1)
            box((x, y-1.3, z+.14), (.6, .14, .14), iron, 0)
    for i in range(9):
        box((-3.05+u(-.06, .06), 2.8+u(-.06, .06), .35+i*.36), (1.3, 1.6, .33), "snow:paper" if i % 3 else "tan:paper", 0, (0, 0, u(-7, 7)))
    # Plant on the cabinet
    lathe([(.42, 3.6), (.6, 4.5), (.68, 4.5), (.68, 4.75), (.5, 4.75), (0, 4.6)], "brick:ceramic", (-4.4, 2.4, 0), n=11)
    for i in range(12):
        with at((-4.4, 2.4, 4.6), (0, 0, i*137)):
            blade([(0, 0, 0), (.3, 0, u(.8, 1.2)), (.85, 0, u(.9, 1.4)), (1.3, 0, u(.3, .8))], [.06, .2, .2, .01], "leafA:leaf")
    # The picture a child has painted
    plank(4.1, 3.58, 4.7, 2.3, .1, 2.7, "snow:paper")
    plank(4.1, 3.5, 3.75, 1.9, .08, .5, "leafC:paper")
    ico((4, 3.48, 5.1), (.42, .06, .42), "yellow:paper", 1)
    for i in range(8):
        plank(4+.68*cos(i*pi/4), 3.49, 5.1+.68*sin(i*pi/4), .32, .06, .1, "orange:paper", 0, (0, -i*45, 0))
    # Chair
    with at((-.2, -1.5, 0), (0, 0, 24)):
        for i in range(5):
            a = i*72+18
            sweep([(0, 0, .75), (1.15*cos(rad(a)), 1.15*sin(rad(a)), .45)], [.17, .11], iron, 6)
            ico((1.2*cos(rad(a)), 1.2*sin(rad(a)), .22), .22, "ink:rubber", 1)
        cyl((0, 0, 1.3), .16, 1.3, iron, b=0, n=8)
        rbox((0, 0, 2.1), (1.9, 1.9, .5), "ink:cloth", .5, .16, bseg=1)
        rbox((0, .96, 2.62), (1.8, .42, 2.3), "ink:cloth", .4, .15, (-7, 0, 0), bseg=1)
        plank(0, .95, 2.4, .3, .2, 1, iron)
        for s in sides2:
            sweep([(s*.8, .2, 2.1), (s*1.12, .2, 2.4), (s*1.12, .2, 3.1), (s*1.12, -.7, 3.1)], .11, "ink:plastic", 5)
    lathe([(.52, 0), (.7, 1.6), (.76, 1.6), (.66, 1.6), (.5, .1), (0, .1)], iron, (3.1, -.6, 0), n=12)
    for x, y, z, w in ((-4.3, -1.9, 0, 2), (-3.4, -2.8, 0, 1.4), (-4.3, -1.8, 1.42, 1.3)):
        box((x, y, z+w*.36), (w, w*.86, w*.72), "tan:paper", .03, (0, 0, u(-8, 8)), seg=1)
    for x, y, a in ((2.2, -2.9, 24), (-1.6, -3.3, -14)):
        plank(x, y, .08, 1, 1.3, .05, "snow:paper", 0, (0, 0, a))
    drift([(4.6, -1.6, 1.5), (-5, 4, 1.6)])


def water_cooler():
    box((0, .1, 1.9), (2.1, 1.9, 4), "hull:paint", .18, seg=2)
    box((0, -.92, 2.6), (1.5, .2, 1.1), "stoneD:plastic", .06, seg=1)
    box((0, -1, 1.98), (1.6, .5, .16), iron, .03, seg=1)
    for s in sides2:
        cyl((s*.34, -1.12, 2.86), .13, .3, "blue:plastic" if s < 0 else "red:plastic", b=.03, n=8)
        cyl((s*.34, -1.12, 2.62), .08, .24, "stoneD:plastic", b=0, n=7)
    box((0, -.9, .9), (1.6, .14, 1.3), "hull:paint", .05, seg=1)
    for i in range(4):
        box((0, -1, 1.3-i*.18), (1.1, .06, .07), "stoneD:plastic", 0)
    lathe([(.42, 3.85), (.5, 4.05), (.98, 4.3), (1.02, 4.45), (.93, 4.55), (.93, 4.95), (1.02, 5.05), (.93, 5.15), (.93, 5.5), (1.02, 5.62), (.93, 5.75), (.86, 6), (.5, 6.12), (0, 6.1)], ["water:ceramic", "water:ceramic"]+["glazeL:ceramic", "water:ceramic", "waterD:ceramic", "water:ceramic"]+["glazeL:ceramic", "waterD:ceramic", "waterD:ceramic", "glazeL:ceramic", "water:ceramic", "water:ceramic", "water:ceramic"], n=18)
    drift([(-.9, -.6, .7)])


def dig_mound():
    """A heap with a spade in it. Something is down there."""
    cone = lambda p: (np.linalg.norm((p-np.array([.1, .2, 0], np.float32))*np.array([1, 1.12, 0], np.float32), axis=1)*.6+p[:, 2]*.8-1.95+.16*np.sin(np.arctan2(p[:, 1], p[:, 0])*7+p[:, 2]))*.9
    heap = S.join(cone, S.ball((1.6, .5, -.5), (2, 1.8, 1.3)), S.ball((-1.7, -.5, -.5), (1.9, 1.8, 1.2)), k=.5)
    S.sculpt(S.rough(S.rough(heap, .1, .9, 5), .05, .34, 6), (-3.7, -3.4, -.4), (3.9, 3.4, 2.9), SAND, 1500, 90)
    with at((.75, -.95, 1.5), (13, 22, 0)):
        with at((0, 0, .1), (90, 0, 0)):
            plate([(0, -1.2), (.7, -.95), (.88, .6), (.6, .8), (-.6, .8), (-.88, .6), (-.7, -.95)], .2, iron, b=.06, seg=1)
            plank(0, -.1, .16, .3, 1.5, .12, "gunmetal:metal", .04)
        lathe([(.24, .7), (.26, 1.5), (.18, 1.8)], iron, n=9)
        cyl((0, 0, 2.5), .19, 2, wood, b=0, n=9)
        lathe([(.24, 3.3), (.25, 3.6), (.2, 3.7)], iron, n=9)
        for s in sides2:
            sweep(curve([(0, 0, 3.6), (s*.5, 0, 4), (s*.56, 0, 4.7)], 3), .15, iron, 7)
        cyl((0, 0, 4.7), .2, 1.2, wood, (0, 90, 0), .04, 9)
    for i in range(16):
        a, r = i*2.4, 3.3+u(-.3, .8)
        q = u(.16, .42)
        ico((cos(a)*r, sin(a)*r*.9, .05), (q, q*.9, q*.7), "sandstone:carved" if i % 3 else SAND, 1, .16)


def signpost():
    """Points in two directions, both of them wrong."""
    S.sculpt(S.rough(S.block((0, 0, 3.6), (1.02, 1, 8.2), .12, (0, 0, 4)), .05, .7, 2), (-.8, -.8, -.4), (.8, .8, 7.9), "woodD:beam", 200, 60)
    for z, s, a, seed in ((5.9, -1, 3, 1), (3.5, 1, -4, 5)):
        body = S.both(S.block((0, 0, 0), (5.2, .42, 1.86), .07), lambda p: np.abs(p[:, 2])*.78+(p[:, 0]-2.6)*.62, .05)       # the pointed end
        body = S.cut(body, S.block((.2, -.3, .06), (6, .26, .07), .02, (0, 1.5, 0)), S.block((-2.6, 0, .5), (.9, 1, .16), .05, (0, 18, 0)), S.block((-2.7, 0, -.34), (.6, 1, .2), .05, (0, -14, 0)),
                     S.block((1.2, -.3, -.6), (1.6, .26, .06), .02, (0, -9, 0)), k=.04)
        with at((s*.35, -.66, z), (0, a, 0), (s, 1, 1)):
            S.sculpt(S.rough(body, .035, .8, seed), (-2.8, -.4, -1.1), (2.9, .4, 1.1), "woodD:beam", 900, 130)
            for x, q in ((-.35, .5), (-.35, -.5)):
                ico((x, -.24, q), (.17, .12, .17), "gunmetal:metal", 1)
    pebbles([(-.9, -.3, .5), (.8, .5, .6), (.3, -.9, .35)], STONE)


def luggage():
    """Everything that fell out of the plane."""
    trunk_box(-1.8, -.6, 0, 3.4, 2.7, 2.4, "army:leather", 7)
    trunk_box(2.4, .5, 0, 3.1, 2.8, 3.5, STRIPE, -8)
    trunk_box(-.6, .5, 2.45, 3.1, 2.4, 2.2, "trunk:leather", -12)
    trunk_box(.9, -1.9, 0, 2.5, 1.7, 1.9, "trunk:leather", 16)
    for x, y, z, w in ((-1.8, -2.1, 1.7, .9), (.9, -2.8, 1.95, .8)):
        sweep([(x-w/2, y+.5, z), (x-w/2, y+.45, z+.35), (x+w/2, y+.45, z+.35), (x+w/2, y+.5, z)], .1, dark, 5)


SMALL = {"Saguaro": saguaro, "SaguaroSmall": lambda: saguaro(True), "PricklyPear": pads, "BarrelCactus": barrel_cactus, "DesertRock": rock, "DesertSlab": slab,
         "Hoodoo": balanced, "RockArch": arch_rock, "DeadTree": dead_tree, "TelegraphPole": telegraph, "RuinColumn": old_column, "RuinColumnLow": lambda: old_column(True),
         "RuinStairs": ruin_stairs, "RuinWall": ruin_wall, "DesertWell": stone_well, "MarketStallDesert": stall_red, "MarketStallBlue": stall_blue, "WoodCart": hand_cart,
         "SandOffice": cubicle, "SandCooler": water_cooler, "DigMound": dig_mound, "DesertSign": signpost, "LuggagePile": luggage}

if __name__ == "__main__":
    import kit
    kit.shade = soft_shade
    kit.run(SMALL)

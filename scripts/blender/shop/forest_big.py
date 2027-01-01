"""The big pieces of the forest, built after assets/previews/Concept_Forest_Models1.png."""
import os
import sys

sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [here, os.path.join(here, "../boss_desk")]
from desert_big import barrel, lantern, trunk_box, walls
from woods import *

OLD, BEAM, PLANK = "oldwood:planks", "woodD:beam", "trunk:planks"
CUBE = [(-1, -1), (1, -1), (1, 1), (-1, 1)]
LEAFY = ("fern:leaf", "leafD:leaf", "pineL:leaf")


def beam(a, b, r, m=BEAM):
    """A square timber between two points."""
    sweep([a, b], r, m, section=CUBE, angle=30)


def hipped(w, rise, over, rows, moss=.2):
    """A roof with four slopes that meet in one point. Stands on z 0."""
    half = w/2+over
    drop = over*rise/(w/2)
    a = atan2(rise, w/2)
    long = half/cos(a)
    for k in range(4):
        with at((0, 0, 0), (0, 0, 90*k)):
            plate([(-half+.2, 0), (half-.2, 0), (0, long-.2)], .2, dark, (0, -half, -drop-.16), (degrees(a), 0, 0), 0)
            for r in range(rows):
                t = (r+.5)/rows
                wide = 2*half*(1-t)
                n = max(1, round(wide/1.75))
                for i in range(n):
                    m = MOSS if rnd.random() < moss*(1.5 if r < 2 else .7) else rnd.choice(SLATE)
                    box(((i-(n-1)/2)*wide/n, -half*(1-t), -drop+(rise+drop)*t+.14), (wide/n-.05, long/rows*1.16, .3), m, 0, (degrees(a)-3.4, 0, u(-1, 1)), seg=1)
        with at((0, 0, 0), (0, 0, 90*k+45)):
            beam((0, -half*2**.5, -drop+.3), (0, 0, rise+.34), .26, SLATE[1])


def dish(x, y, z, r, turn=0, tip=50):
    """A satellite dish on its arm."""
    with at((x, y, z), (0, 0, turn)):
        cyl((0, 0, -1), .16, 2.4, iron, b=0, n=7)
        with at((0, 0, .3), (tip, 0, 0)):
            lathe([(0, -.14), (r*.45, -.06), (r*.8, r*.17), (r, r*.36), (r, r*.42), (r*.76, r*.24), (r*.42, .06), (0, 0)], ["steel:rustpaint"]*3+["shell:paint"]*4, n=16)
            for i in range(3):
                b = i*120+30
                sweep([(r*.86*cos(rad(b)), r*.86*sin(rad(b)), r*.3), (0, 0, r*.95)], .05, iron, 4)
            cyl((0, 0, r*.98), .2, .4, iron, b=0, n=7)


def mint_door(f):
    """The mint door of every safe house."""
    for s in sides2:
        plank(s*3.4, f-.4, 4.4, .8, 1, 9.4, BEAM, .08)
        plank(s*3.36, f-1, 4.4, .44, .4, 8.8, "g_mint", .1)
    plank(0, f-.4, 9.35, 8, 1.1, .8, BEAM, .08)
    plank(0, f-1, 8.95, 7.16, .4, .44, "g_mint", .1)


def pillar(x, y, w, d, top, seed, lean=.07):
    """One rib of rock with flat sides, a little wider at its foot."""
    g = np.random.default_rng(seed)
    n = 7
    turn = g.uniform(0, 1)
    sides_ = []
    for i in range(n):
        a = (i+turn+g.uniform(-.2, .2))*2*pi/n
        r = ((w/2*abs(cos(a)))**1.6+(d/2*abs(sin(a)))**1.6)**(1/1.6)*g.uniform(.9, 1.06)
        sides_.append((cos(a), sin(a), lean*g.uniform(.4, 1.5), r+lean*top*.5))
    tx, ty = g.uniform(-.24, .24), g.uniform(.05, .34)
    def f(p):
        q0, q1, z = p[:, 0]-x, p[:, 1]-y, p[:, 2]
        out = z-top+tx*q0-ty*q1
        for a, b, c, r in sides_:
            out = -S.smin(-out, -(q0*a+q1*b+z*c-r), .5)
        return out.astype(np.float32)
    return f


def grain(shape, amount, scale, seed=0, stretch=7):
    """Long furrows from top to bottom."""
    g = np.random.default_rng(seed+99)
    waves = [(g.normal(size=3).astype(np.float32)*np.array([2.2, 2.2, 2.2/stretch], np.float32)/scale, g.uniform(0, 6.28)) for _ in range(7)]
    return lambda p: shape(p)+amount*sum(1-2*np.abs(np.sin(p @ w+o)) for w, o in waves)/3


# The two landmarks ---------------------------------------------------------------------------------------------------

def tower():
    """Sees everything and reports nothing. Reports are due on Fridays."""
    rnd.seed(21)
    Z = (3, 11, 19, 27)
    R = lambda z: 8.8-3*(z-3)/24
    for x in sides2:
        for y in sides2:
            S.sculpt(S.rough(S.join(S.boulder((x*9, y*9, 1.1), (5, 5, 3.6), 5, .25, .9), S.boulder((x*8.9, y*8.9, 3), (3.4, 3.4, 1.8), 4, .2, .9), k=.1), .06, 1.4, int(x+2*y)), (x*9-3, y*9-3, -.4), (x*9+3, y*9+3, 4.2), "stone:crag", 270, 40, tone=lambda m: MOSS if m[2] < .5+.5*sin(m[0]*2+m[1]*1.4) else None)
            sweep([(x*R(3)*1.01, y*R(3)*1.01, 2.6), (x*R(28), y*R(28), 28)], [.86, .74], "trunk:beam", section=CUBE, angle=30)
            for z in Z:
                box((x*R(z), y*R(z), z+.1), (1.95, 1.95, .9), "gunmetal:rust", .05, seg=1)
    for k in range(4):
        with at(rot=(0, 0, 90*k)):
            for z in Z[:3]:
                plank(0, -R(z)-.1, z, R(z)*2+2.6, .8, 1, BEAM, .08)
            for lo, hi in zip(Z, Z[1:]):
                if k == 3 and hi == 27:                                      # the way out to the last stairs
                    continue
                for s in sides2:
                    beam((s*(R(lo)-.6), -R(lo)+.05-.32*(s > 0), lo+.7), (-s*(R(hi)-.6), -R(hi)+.05-.32*(s > 0), hi-.7), .38, "woodM:beam")
                mid = (lo+hi)/2
                cyl((0, -R(mid)-.6, mid), .34, .5, iron, (90, 0, 0), .05, 8)
    # The stairs turn back at each floor. The last ones are outside, see below
    for i, (lo, hi) in enumerate(((.2, 11), (11, 19))):
        s, y = (1 if i % 2 else -1), (-1.8 if i % 2 else 1.8)
        x0, x1, n = -s*-4.4, -s*4.4, round((hi-lo)/.95)
        for j in range(n):
            t = (j+.5)/n
            plank(x0+(x1-x0)*t, y, lo+(hi-lo)*t, 1.1, 2.9, .22, OLD, .03)
        for e in sides2:
            beam((x0, y+e*1.5, lo+.1), (x1, y+e*1.5, hi), .17, BEAM)
            sweep([(x0, y+e*1.5, lo+3), (x1, y+e*1.5, hi+2.9)], .12, "woodM:beam", 5)
            for t in (.06, .5, .94):
                plank(x0+(x1-x0)*t, y+e*1.5, lo+(hi-lo)*t+1.5, .24, .24, 3, "woodM:beam")
        if i:
            plank(x0*1.02, 0, lo-.1, 2.6, 6.6, .4, OLD, .05)
    # Out through the frame, up along the outside and through a hatch onto the gallery
    plank(-4.5, 0, 18.9, 2.6, 6.6, .4, OLD, .05), plank(-5.05, 4.65, 18.92, 3.7, 2.7, .4, PLANK, .05), plank(-8.25, 5.4, 18.92, 2.9, 2.5, .4, OLD, .05)
    fence([(-3.3, -.2, 19.1), (-3.3, 5.9, 19.1), (-5.8, 5.9, 19.1)], 2.9, BEAM, "woodM:beam", 3.2, .15, cap=False)
    fence([(-9.55, 4.3, 19.1), (-9.55, 6.55, 19.1), (-7.5, 6.55, 19.1)], 2.9, BEAM, "woodM:beam", 3.2, .15, cap=False)
    for x0, x1 in ((-9.3, -7.2), (-7.2, -7.2)):
        beam((x0, 6.3, 18.7), (x1, 6.9, 15.4), .24, BEAM), beam((x0, 4.5, 18.7), (-7, 6.4, 15.4), .24, BEAM)
    low, top = (4.2, 19.1), (-6.3, 28.4)
    along = lambda t: (low[0]+(top[0]-low[0])*t, low[1]+(top[1]-low[1])*t)
    for j in range(10):
        y, z = along((j+.5)/10)
        plank(-8.2, y, z+.35, 2.6, 1.15, .22, OLD, .03)
    for x in (-9.5, -6.9):
        beam((x, low[0], low[1]-.1), (x, top[0], top[1]-.25), .18, BEAM)
        t = .72 if x < -9 else .62                                            # the rails end under the gallery's own
        (y0, z0), (y1, z1) = along(.02), along(t)
        sweep([(x, y0, z0+2.9), (x, y1, z1+2.9)], .12, "woodM:beam", 5)
        for q in (.02, .32, t):
            y, z = along(q)
            plank(x, y, z+1.45, .24, .24, 2.9, "woodM:beam")
    beam((-6.7, -6.2, 20), (-7, -1.6, 24.1), .26, BEAM), beam((-7.1, -6.5, 20), (-9.4, -2.3, 24.6), .26, BEAM)
    # Platform
    for i in range(5):
        y, short = -7.6+i*3.8, 3.6 if i in (1, 2) else 0                       # two beams end at the hatch
        plank(short/2, y, 27.4, 20.4-short, .8, .9, BEAM, .06)
    plank(-6.55, -2, 27.4, .5, 8.6, .9, BEAM, .06)
    for i in range(13):
        x, long, m = -9.6+i*1.6, 20.4+u(-.3, .3), (OLD, PLANK, "woodM:planks")[i % 3]
        if i > 2:
            plank(x, 0, 28.15, 1.5, long, .5, m, .06)
            continue
        plank(x, (2+long/2)/2, 28.15, 1.5, long/2-2, .5, m, .06), plank(x, (-6.3-long/2)/2, 28.15, 1.5, long/2-6.3, .5, m, .06)
        if i != 1:
            plank((-9.98, 0, -6.4)[i], -2.15, 28.15, (.74, 0, .9)[i], 8.3, .5, m, .05)
    fence([(-9.6, 2.05, 28.4), (-6.8, 2.05, 28.4)], 3.4, BEAM, "woodM:beam", 3.3, .2)      # so that nobody walks into the hatch
    for k in range(4):
        with at(rot=(0, 0, 90*k)):
            plank(0, -10.1, 27.7, 20.8, .5, 1.3, BEAM, .08)
            fence([(-9.7, -9.7, 28.4), (9.7, -9.7, 28.4)], 3.4, BEAM, "woodM:beam", 3.3, .26)
            for x in (-7, 7):
                if (k, x) == (3, -7):                                        # the landing is under it
                    continue
                beam((x*.84, -6.4, 23.6), (x, -9.8, 27.3), .32, BEAM)
    # Cabin: boards below, light all around
    C = 6.3
    plank(0, 0, 32.4, C*2-.6, C*2-.6, 8, "woodD:planks")
    for k in range(4):
        with at(rot=(0, 0, 90*k)):
            slats(-C, C, 28.4, 30.3, -C+.2, (PLANK, "woodD:planks", "trunk:planks"), 1, .4)
            for x in (-3.9, 0, 3.9):
                pane(x, -C+.2, 33.05, 3, 4.2, "woodM:beam", cross=True, sill=False)
            plank(0, -C, 30.55, C*2+.8, .9, .5, BEAM, .06), plank(0, -C, 35.8, C*2+.9, .9, 1.1, BEAM, .08)
            plank(-C, -C, 32.3, 1, 1, 7.8, BEAM, .08)
            for x in (-2, 2):
                plank(x, -C-.05, 33.05, .5, .6, 4.8, BEAM, .05)
    with at((0, 0, 36.3)):
        hipped(12.6, 5, 2.9, 6, .09)
    # Roof: dish and two aerials, all of them for one bar of signal
    cyl((0, 0, 41.6), .7, 1.2, "gunmetal:rust", b=.1, n=9)
    dish(0, -.2, 44.2, 2.7, 20, 58)
    for x, y in ((-5.6, 3.4), (5.8, 3)):
        sweep([(x, y, 36), (x, y, 45.6)], [.18, .07], iron, 6)
        for z in (40.4, 43):
            torus((x, y, z), .3, .08, "hullred:paint", n=8, k=4)
    # Search light on the corner of the balcony
    with at((9.4, -6.4, 32)):
        cyl((0, 0, -.3), .22, 1.5, iron, b=0, n=7)
        with at((0, 0, 1.2), (0, 82, -18)):
            lathe([(0, -1.5), (.8, -1.3), (1.15, -.3), (1.3, 1), (1.45, 1), (1.45, 1.25), (1.15, 1.25)], "gunmetal:rust", n=14)
            lathe([(1.18, 1.12), (0, 1.3)], "g_warm", n=14)
    # At its foot
    trunk_box(3.6, 5, 0, 4.4, 3, 2.7, "army:metal", 4), trunk_box(7, 3, 0, 2.7, 2.3, 2.2, "army:metal", -10), trunk_box(3.4, 5, 2.7, 3, 2.2, 1.6, "gunmetal:metal", -7)
    for x in (-9, 9):
        plank(x, -9.2, 5, .5, .5, 2.4, BEAM, .05)
        lamp_box(x, -9.2, 6.1, 1.1)
    for x, y, n in ((-6, -9.6, 9), (6.6, -11, 7), (-11, 6, 8), (10.6, 8, 7)):
        broad(x, y, 0, n, 1.7, .36, m=LEAFY)
    fern(-9, 11.6, 0, 3, 7, 6), fern(11.4, -6, 0, 2.7, 7, 6)


def hollow_tree():
    """Somebody lives here. Somebody left in a hurry."""
    rnd.seed(22)
    ring = lambda a, r, z: (r*cos(rad(a)), 1+r*.92*sin(rad(a)), z)
    core = S.limb([(0, 1, -.6), (0, 1.3, 7), (.3, 1.6, 14), (0, 1.6, 21), (-.4, 1.5, 27)], [11, 9.4, 8.2, 7.2, 4.8], 11, .2, .16)
    wrap = []                                                                # thick strands that wind up around it
    for i, a in enumerate((-48, -14, 22, 58, 96, 134, 170, 206, 232)):
        t, r = (44 if i % 2 else -34), 1.8+.6*(i % 3)
        wrap.append(S.limb([ring(a, 12, -.6), ring(a+t*.2, 9.8, 5), ring(a+t*.5, 8.3, 12), ring(a+t*.8, 7, 19), ring(a+t, 4.8, 26)], [r*1.35, r*1.1, r, r*.85, r*.6], 6, .17, .3))
    lines = (([(-4, .6, 13), (-10.6, -2, 17), (-15.6, -2.6, 15.8), (-20.6, -2, 18.4), (-25.6, -1.4, 17.8)], 3.3), ([(-3, 1, 19), (-8.4, .4, 25), (-13.6, 1.4, 27), (-18, .6, 31.6)], 3.2),
             ([(-.6, 1.6, 24), (-4, 1, 31), (-.6, 1.4, 35.6), (-4, .6, 40.6)], 3.6), ([(1.6, 1.6, 24), (6, 2, 30), (5.4, 1, 36), (9, .6, 40)], 3.1),
             ([(3.4, 1, 19), (9.6, .6, 23.4), (13.4, 1.4, 28.6), (18.6, .4, 31)], 3.1), ([(4.4, .4, 12.6), (11, -2, 16.4), (15.4, -2.8, 20.4), (20.6, -2, 19.6), (25.6, -1.4, 23)], 3.2),
             ([(0, 5, 18), (2.6, 10.6, 24), (.6, 15, 29.6)], 2.8))
    boughs = [S.limb(l, [r*k for k in ((1, .7, .52, .36, .16) if len(l) == 5 else (1, .7, .46, .2) if len(l) == 4 else (1, .6, .25))], 7, .17, .5) for l, r in lines]
    twigs = [S.limb(l, [.95, .7, .3], 5, .15, .7) for l in ([(-10.6, -2, 17), (-12.6, -4.6, 21), (-15.4, -4.4, 23.6)], [(-13.6, 1.4, 27), (-11.6, 0, 31), (-12.4, -.6, 34)], [(11, -2, 16.6), (13.6, -4.8, 15.4), (17.6, -5, 17.4)], [(9.6, .6, 23.6), (9.4, -2, 28), (11, -2.4, 31.6)], [(-15.6, -2.6, 16), (-18, -5, 14.6), (-20.6, -5.4, 16)])]
    lips = [S.limb([(s*6.8, -10.6, -.6), (s*5.4, -9.6, 4), (s*4.9, -8.9, 8), (s*3.1, -8, 12), (s*.4, -7, 15.6)], [2.7, 2.1, 1.9, 1.9, 1.6], 5, .2, .4) for s in sides2]
    feet = roots(15, 8.8, 27, 9, 3.3, 5, 26, skip=((-90, 27),))
    shell = S.join(core, *wrap, *boughs, *twigs, *lips, *feet, k=.5)
    room_ = S.both(S.ball((0, 1, 3), (6.4, 6.6, 10.6)), lambda p: .55-p[:, 2], k=.1)
    way = S.both(S.join(S.ball((0, -8, 4.2), (3.7, 9, 8.6)), S.ball((0, -14, 0), (4.4, 6, 6)), k=1), lambda p: .55-p[:, 2], k=.1)
    inside = S.join(room_, way, k=.6)
    def tone(m):
        if inside(np.array([m], np.float32))[0] < .42 and m[1] > -8.6:
            return "woodM:oldbark" if m[2] > .9 else "trunk:planks"
        return None
    S.sculpt(S.cut(shell, inside, k=.4), (-28, -26, -.4), (28, 26, 42), BARK, 7300, 270, tone=tone)
    free = lambda m: not (abs(m[0]) < 4.4 and m[1] < 0 and m[2] < 12.6)
    S.sculpt(mossed(shell, 3, 2.4, 2, .22, 2, .2), (-26, -25, -.2), (26, 25, 9), MOSS, 900, 190, keep=free)
    S.sculpt(mossed(shell, 10, 2, 5, .24, 1.7, .4), (-26, -12, 9), (26, 12, 36), MOSS, 900, 200, keep=free)
    crowns = (((-25.4, -1.4, 20.4), (5.8, 5, 3), 34), ((-17.6, -3.4, 22.8), (5.6, 4.8, 3), 30), ((-20, .4, 33.6), (6.4, 5.4, 3.1), 38), ((-12.6, -.4, 37.4), (6, 5.2, 3.3), 34), ((-5.4, .4, 43), (7, 6, 3.6), 46), ((3.4, 1, 45.6), (6.4, 5.6, 3.3), 38), ((10.6, .4, 41.8), (6.4, 5.6, 3.3), 38),
              ((13, -1.6, 35.4), (5.6, 4.6, 3), 28), ((19.4, .4, 33.6), (6.2, 5.2, 3.1), 36), ((26, -1.4, 25.4), (5.6, 4.8, 2.8), 30), ((18.6, -3.8, 26), (5.4, 4.6, 2.9), 28), ((.4, 15.4, 32), (6.6, 5.4, 3.2), 32))
    for i, (c, r, n) in enumerate(crowns):
        crown(c, r, n, i, 2.05)
    # Inside: boxes, a window that should not be there, and bulbs on a wire
    with at((0, 6.9, 0)):
        pane(0, -.4, 6.4, 2.4, 2.6, "woodM:beam")
    for x, y, w, h, m, a in ((-3.7, 3.6, 2.6, 2.1, "crust:leather", 12), (3.8, 3.8, 2.8, 2.2, "army:leather", -9)):
        trunk_box(x, y, .5, w, 2.1, h, m, a)
    line = [(-4.2, -1, 9.2), (-2, 1, 8.7), (0, 1.6, 9), (2.2, .8, 8.6), (4.2, -1, 9.2)]
    sweep(line, .06, iron, 4)
    for x, y, z in line[1:4]:
        ico((x, y, z-.6), (.42, .42, .55), "g_warm", 1), cyl((x, y, z-.1), .18, .36, iron, b=0, n=6)
    # Mushrooms with light under their hats
    for x, y, z, h, r in ((-9.8, -12.6, 0, 3.8, 2.2), (-12.6, -11.6, 0, 2.7, 1.6), (-8, -14.4, 0, 2.1, 1.3), (-16, -8.6, .4, 3, 1.8), (10.6, -12.4, 0, 3.6, 2.1), (13, -10.8, 0, 2.6, 1.6), (8.6, -14.4, 0, 1.9, 1.2), (17.6, -6.6, 0, 2.6, 1.6)):
        toadstool(x*1.06, y*1.1, z-.3, h*1.3, r*1.3, "orange:ceramic", ("cream:ceramic", 5) if r > 1.9 else None, n=9, glow="g_fire")
    for a, z, h, r in ((-52, 13.4, 1.6, 1.8), (-42, 10.6, 1.3, 1.5), (-62, 17, 1.2, 1.2), (-132, 9.6, 1.4, 1.5)):      # shelves of them on the bark
        d = Vector((cos(rad(a)), sin(rad(a)), 0))
        hit = S.touch(shell, tuple(d*17+Vector((0, 0, z))), tuple(-d), 14)
        if hit:
            toadstool(hit[0]-d.x*.7, hit[1]-d.y*.7, z-.6, h*1.2, r*1.2, "orange:ceramic", n=8, glow="g_fire", lean=(-d.y*16, d.x*16))
    for x, y, l in ((-6.8, -15.4, 3), (7.2, -15.6, 2.8), (-20, -9, 3.2), (20.4, -9.6, 3)):
        fern(x, y, 0, l, 6, 5)
    for x, y in ((-14, -15), (14.6, -14.4), (-23, -3), (23.4, -2)):
        hewn((x, y, .7), (3, 2.5, 2.1), STONED, 90, 26, 10, .12, .2, (0, 0, u(0, 90)), 1)
        cushion(x, y, 1.6, 1.3, int(x*3))
    ivy([(-6.9, -12.8, .3), (-6.6, -12, 4), (-6, -11.2, 8), (-4.4, -10.4, 12)], 22, 1.2), ivy([(5.4, -9.4, 21), (6.6, -10.6, 16.6), (7.2, -11.4, 11), (8.2, -12.8, 5)], 24, 1.2)


# The two safe houses -------------------------------------------------------------------------------------------------

def round_log(a, b, r, m, n=7):
    """A log in a wall: straight, with a pale end on both sides."""
    a, b = Vector(a), Vector(b)
    way = (b-a).normalized()
    sweep([a, b], [r, r*u(.95, 1.05)], m, n, angle=50, caps=False)
    for p, d in ((a, -way), (b, way)):
        with at(tuple(p), tuple(degrees(v) for v in d.to_track_quat("Z", "Y").to_euler())):
            lathe([(r, 0), (r*.74, .03), (0, .04)], [m, "crust:wood"], n=n)


def log_wall(a, b, z0, z1, y, r=.82, holes=(), out=1.5, ends=(True, True)):
    """Round logs one above the other in front of a wall that looks towards -Y. holes: (x0, x1, z0, z1)."""
    n = round((z1-z0)/(r*1.86))
    step = (z1-z0)/n
    for i in range(n):
        z = z0+(i+.5)*step
        parts = [(a-(out if ends[0] else 0), b+(out if ends[1] else 0))]
        for x0, x1, lo, hi in holes:
            if lo < z < hi:
                parts = [p for s, e in parts for p in ((s, min(e, x0)), (max(s, x1), e)) if p[1]-p[0] > .3]
        for s, e in parts:
            round_log((s, y, z), (e, y, z), r*u(.96, 1.03), ("bark:oldbark", "trunk:oldbark", "woodM:oldbark")[(i*5+int(s)) % 3])


def stone_stack(w, d, z0, z1, m=("stone:crag", "mossrock:crag", "stoneD:crag", "stone:crag"), step=1.95, taper=0.):
    """A chimney out of stones, on a dark core."""
    plank(0, 0, (z0+z1)/2, w-.7, d-.7, z1-z0, "stoneD:crag")
    rows = round((z1-z0)/step)
    for i in range(rows):
        z, shift = z0+(i+.5)*(z1-z0)/rows, .5*(i % 2)
        for k in range(4):
            wide, off = (w, d/2) if k % 2 == 0 else (d, w/2)
            n = max(2, round(wide/2.5))
            with at(rot=(0, 0, 90*k)):
                for j in range(n):
                    x0, x1 = max(-wide/2, -wide/2+(j-shift*.6)*wide/n), min(wide/2, -wide/2+(j+1-shift*.6 if j < n-1 else n)*wide/n)
                    box(((x0+x1)/2, -off+.3+u(-.1, .08), z), (x1-x0-.12, .9, (z1-z0)/rows-.12), rnd.choice(m), .14, (u(-2, 2), 0, u(-2, 2)), seg=1)


def cabin():
    """No signal, no neighbours, no way of leaving a review."""
    rnd.seed(23)
    H, RISE, f = 12, 11.6, -14
    walls(H, "woodD:planks", "woodD:planks")
    front = ((-3.7, 3.7, 0, 9.4), (-11, -5.8, 3.8, 9.2), (7.4, 13.4, 3.8, 9.2))
    log_wall(-18.6, 18.6, .4, H, f-.35, holes=front)
    with at((0, 5, 0), (0, 0, 180)):
        log_wall(-18.6, 18.6, .4, H, f-.4)
    for s in sides2:
        with at((s*19.05, 2.5, 0), (0, 0, 90*s)):
            log_wall(-16.4, 16.4, 1.2, H+.8, -.2, holes=((-10.4, -5.6, 4.2, 9), (5.6, 10.4, 4.2, 9)))
            for x in (-8, 8):
                pane(x, -.5, 6.7, 4, 3.6, "woodM:beam")
    for x, w in ((-8.4, 4.4), (10.4, 5)):
        pane(x, f-.5, 6.5, w, 4.2, "woodM:beam")
    slope = lambda x: H+.4+RISE*(1-abs(x)/19)
    for y, turn in ((f+.1, 0), (19, 180)):                                  # logs in the gable
        with at((0, y, 0), (0, 0, turn)):
            for i in range(7):
                z = H+.9+i*1.55
                half = 19*(1-(z+.7-H-.4)/RISE)
                if half > 1:
                    for s, e in (((-half, -2.6), (2.6, half)) if 14.4 < z < 20 and turn == 0 and half > 3.4 else ((-half, half),)):
                        round_log((s, -.3, z), (e, -.3, z), .84, ("bark:oldbark", "trunk:oldbark")[i % 2])
            plate([(-18.6, 0), (18.6, 0), (0, RISE-.3)], .2, "woodD:planks", (0, .3, H+.3), (90, 0, 0), 0)
            if turn == 0:
                pane(0, -.7, 17.2, 3.6, 3.8, "woodM:beam")
    with at((0, 2.5, H+.6)):
        slate_roof(38, 32.8, RISE, 2.2, 7, 11, .3, 1.9)
    with at((0, 0, H+.6)):
        gable_trim(38, RISE, 2.2, f-2.4, BEAM, 1.1, .6), gable_trim(38, RISE, 2.2, 20.9, BEAM, 1.1, .6)
    a = degrees(atan2(RISE, 19))
    drips([(s*21.1, -14+i*1.5, H-.5) for s in sides2 for i in range(23) if (i*7+int(s)) % 5 > 2], long=1.9, w=.42)
    drips([(s*(20.6-i*1.7), f-2.6, H-.3+i*1.7*RISE/19) for s in sides2 for i in range(6) if i % 3 != 1], long=2.2, w=.5)
    # Chimney at the left front, of field stones
    with at((-14.9, f-1.9, 0)):
        stone_stack(6.4, 4.6, 0, 13.4, step=2.3)
        with at((0, .3, 0)):
            stone_stack(4.8, 3.8, 13.2, 27, step=2.3)
        plank(0, .3, 27.4, 6, 5, .9, "stone:crag", .16), plank(0, .3, 28.1, 4, 3, .7, "stoneD:crag", .1), plank(0, .3, 28.5, 3, 2, .1, "ink:soil")
        cushion(.6, -.9, 13.6, 2, 3), drips([(-1.6, -2.3, 13.4), (-.8, -2.35, 13.4), (1.2, -2.3, 13.3), (2.2, -2.3, 13.2)], long=2.4, w=.4)
    for x in (-19, 19):
        for y in (f-.4,):
            hewn((x, y, .8), (4, 3.6, 2.2), "stone:crag", 100, 26, 4, .12, .8, chips=2)
    mint_door(f-.8)
    plank(0, f-2.6, .1, 8.4, 3, .5, "stone:crag", .1)
    # Firewood
    for i, (x, z) in enumerate(((-9.6, .8), (-8, .8), (-6.4, .8), (-8.8, 2.15), (-7.2, 2.15), (-8, 3.5))):
        log((x, f-5, z), (x, f-1.9, z), .78, "bark:oldbark", n=9)
    log((-10.7, f-3.4, .3), (-5.2, f-3.4, .3), .28, "woodD:beam", n=6)
    barrel(15.6, f-3, 1.6, 3.9), trunk_box(8, f-2.8, 0, 3, 2.2, 2.2, "crust:leather", 6), trunk_box(11.4, f-2.9, 0, 2.4, 2, 1.7, "woodM:leather", -8)
    lantern(4.9, f-1.9, 8.6, (4.9, f-1, 9))
    for x, n in ((-17.8, 8), (18, 8)):
        broad(x, f-3.4, 0, n, 1.9, .36, m=LEAFY)
    fern(18.6, f-3.8, 0, 2.6, 6, 5)
    ivy([(17.8, f-1.4, .4), (18, f-1.5, 4), (17.4, f-1.5, 8), (17.8, f-1.5, 11.4)], 24, 1)


def ranger_hut():
    """The ranger is out. The sign has said so since 1987."""
    rnd.seed(24)
    H, RISE, f = 12, 7.4, -14
    old = ("oldwood:planks", "trunkD:planks", "oldwood:planks", "driftw:planks", "trunk:planks")
    walls(H, "woodD:planks", "woodD:planks")
    slope = lambda x: H+.5+RISE*(1-abs(x)/19)
    clad(-19.1, -16.6, 0, H, f, old, 1.4), clad(-7.4, -3.7, 0, H, f, old, 1.3), clad(3.7, 7.4, 0, H, f, old, 1.3), clad(14, 19.1, 0, H, f, old, 1.3)
    clad(7.4, 14, 0, 4, f, old, 1.35), clad(7.4, 14, 9.2, H, f, old, 1.35), clad(-3.7, 3.7, 9.6, H, f, old, 1.3)
    clad(-16.6, -7.4, 9.6, H, f, old, 1.35), clad(-16.6, -7.4, 0, .8, f, old, 1.35)
    clad(-19.1, 19.1, H, 0, f, old, 1.45, top=lambda x: slope(x)-.15)
    with at((0, 5.05, 0)):
        clad(-19, 19, 0, 0, 14.1, old, 1.9, face=1, top=lambda x: slope(x)-.15)
    for s in sides2:
        with at((s*19.05, 2.5, 0), (0, 0, 90*s)):
            clad(-16.4, 16.4, 0, H, 0, old, 1.75)
            for x in (-8.4, 8.4):
                pane(x, -.5, 6.6, 4.6, 3.8, "woodM:beam")
            plank(0, -.6, 11, 33, .5, .8, BEAM, .06)
    pane(10.7, f-.2, 6.6, 5.4, 4.2, "woodM:beam")
    for x in (-19.1, -16.7, -7.3, 7.2, 14.1, 19.1):
        plank(x, f-.4, H/2, .9, .9, H, BEAM, .08)
    plank(0, f-.5, H, 39.4, .9, 1, BEAM, .08)
    # Under the hatch on the left: a lit shelf and next winter's wood
    plank(-12, f+.42, 6, 9, .12, 7.6, "woodM:planks")
    pane(-12, f+.2, 7.5, 3.8, 2.8, "woodD:beam")
    for row, n in enumerate((6, 5, 4)):
        for i in range(n):
            x = -12+(i-(n-1)/2)*1.42
            log((x, f-2.8, .9+row*1.2), (x, f-.1, .9+row*1.2), .69, "bark:oldbark", n=8)
    plank(-12, f-1.6, 5.1, 10, 3, .4, "woodM:planks", .07)
    for x in (-16.6, -7.4):
        plank(x, f-2.9, 2.6, .6, .6, 5.2, BEAM, .06), beam((x, f-2.9, 9.6), (x, f-.2, 11.4), .26)
    lantern(-15.4, f-2, 7.6, (-15.4, f-.8, 8.6)), lantern(5, f-1.6, 8.6, (5, f-.4, 9.2))
    mint_door(f)
    plank(0, f-2.2, .1, 8.4, 3.4, .5, "stone:crag", .1)
    # Roof
    with at((0, 2.5, H+.6)):
        slate_roof(38, 32.6, RISE, 2.6, 7, 12, .0, 1.1)
    with at((0, 0, H+.6)):
        gable_trim(38, RISE, 2.6, f-2, "woodM:beam", 1.1, .6), gable_trim(38, RISE, 2.6, 20.6, "woodM:beam", 1.1, .6)
    a = degrees(atan2(RISE, 19))
    drips([(s*21.4, -13+i*1.9, H-.7) for s in sides2 for i in range(18) if (i*5+int(s)) % 4 > 1], long=1.4, w=.38)
    with at((0, f-.5, 15.6)):                                                # vent in the gable
        plank(0, 0, 0, 3.2, .5, 2.8, BEAM, .08)
        for i in range(4):
            plank(0, -.3, -.9+i*.6, 2.5, .3, .42, "gunmetal:rust", .03, (-26, 0, 0))
    lathe([(1.4, 17), (1.4, 20.6), (1.9, 20.8), (2.1, 21.4), (1.6, 22.4), (.7, 23), (.5, 23.6), (0, 23.7)], "gunmetal:rust", (-3.4, -4, 0), n=14)
    mast = 34
    sweep([(6, -4, 16), (6, -4, mast)], [.3, .16], iron, 7)
    for z, w in ((mast-1.2, 3), (mast-3.4, 3.8)):
        plank(6, -4, z, w*2, .18, .18, iron)
        for i in range(5):
            plank(6-w+i*w/2, -4, z, .16, .16, 2.3, iron)
    for x, y in ((-1, -10), (13, -10), (6, 6)):
        sweep([(6, -4, 27), (x, y, slope(x)+.4)], .05, iron, 4)
    dish(12.6, -8, 21.4, 3, 28, 62)
    beam((12.6, -8, 15), (12.6, -8, 19), .24, iron)
    # What stands in front
    trunk_box(9.8, f-2.8, 0, 5.2, 3, 3.4, "army:metal", 3), barrel(16.6, f-2.6, 1.7, 4.2)
    hewn((13.6, f-2.8, .8), (2.4, 2.2, 2), STONE, 90, 26, 10, .12, .2), hewn((-19, f-1, .8), (3.2, 3, 2.2), "stone:crag", 90, 26, 4, .12, .8), hewn((19.2, f-.8, .8), (3.2, 3, 2.2), "stone:crag", 90, 26, 4, .12, .8)
    fern(-18.6, f-3.6, 0, 2.6, 7, 6), broad(18.8, f-3.8, 0, 9, 1.9, .36, m=LEAFY), broad(5.4, f-3, 0, 6, 1.4, .36, m=LEAFY)
    ivy([(-18.8, f-1.1, .4), (-19, f-1.2, 4), (-18.4, f-1.2, 7.6)], 18, .95)


# Other things one remembers ------------------------------------------------------------------------------------------

BUS, RUSTY, RUB = "bus:rustpaint", "bus:oldhull", "charcoal:paint"


def bus():
    """The school trip of 1994. The tree was on time."""
    rnd.seed(25)
    W, Y0, Y1 = 5.5, -8.4, 18                                              # half its width, windscreen, back
    # Roof: a bow from one gutter to the other
    bow = [(W*cos(t), 10.7+2.9*sin(t)**.8) for t in np.linspace(0, pi, 11)]
    ys = np.linspace(Y0-.5, Y1, 9)
    one([[(x, y, z-(.5*((y-Y1+1.2)/1.2)**2 if y > Y1-1.2 else 0)) for x, z in bow] for y in ys], BUS, 40)
    one([[(x*.96, y, z-.25) for x, z in bow[::-1]] for y in (ys[0], ys[-1])], "trunkD:rust", 40)
    for i in range(9):                                                      # and rust that came down from the roof
        t, y = u(.5, 2.6), u(Y0+1, Y1-2)
        plate([(cos(a)*u(.6, 1.5), sin(a)*u(.5, 1.3)) for a in np.linspace(0, 2*pi, 9)[:-1]], .07, "trunk:rust", (W*cos(t)*1.004, y, 10.7+2.9*sin(t)**.8+.03), (0, 90-degrees(atan2(2.9*sin(t)/W, cos(t))), 0), 0)
    for y in ys[1:-1]:
        sweep([(x*1.012, y, z+.03) for x, z in bow], .12, RUSTY, 4)
    for y, turn in ((Y0-.5, 0), (Y1, 180)):
        with at((0, y, 0), (0, 0, turn)):
            plate([(x, z) for x, z in bow], .3, BUS, (0, .3, 0), (90, 0, 0), 0)
    # Sides: skirt, posts between broken windows, rub rails
    n, y0, y1 = 7, Y0+2.6, Y1-.6
    step = (y1-y0)/n
    for s in sides2:
        with at((s*W, 0, 0), (0, 0, 90*s)):
            f = lambda y: y*s
            for a, b in ((Y0, -4.1), (.3, 9.4), (13.8, Y1)):                     # wheel arches stay open
                plank(f((a+b)/2), 0, 3.4, b-a, .4, 3, BUS, .06)
            plank(f((Y0+Y1)/2), 0, 6, Y1-Y0, .4, 2.3, BUS, .05)
            plank(f((Y0+Y1)/2), 0, 10.6, Y1-Y0, .42, .9, BUS, .05)
            for z in (4.5, 5.6, 6.9):
                plank(f((Y0+Y1)/2), -.2, z, Y1-Y0+.1, .24, .28, RUB, .04)
            for i in range(n+1):
                plank(f(y0+i*step), -.02, 8.7, .6, .46, 3.2, BUS, .06)
            for i in range(n):                                             # teeth of glass around a dark hole
                c = f(y0+(i+.5)*step)
                for k in range(7):
                    x, up = -step/2+.3+(k+.5)*(step-.6)/7, k % 2
                    h = u(.4, 1.3)
                    plate([(-.24, 0), (.24, 0), (u(-.12, .12), h)], .05, "glazeL:ceramic", (c+x, .05, 7.16 if up else 10.2), (90, 0 if up else 180, 0), 0)
            for i in range(11):                                            # rust eats upwards from the skirt
                c = f(u(Y0+2, Y1-2))
                if not (-4.6 < c*s < .8 or 8.9 < c*s < 14.3):
                    pts = [(cos(t)*u(.7, 1.7), sin(t)*u(.4, 1)) for t in np.linspace(0, 2*pi, 9)[:-1]]
                    plate(pts, .06, "trunk:rust", (c, -.23, u(2.4, 6.4)), (90, 0, 0), 0)
            for c in (-1.9, 11.6):                                          # wheels, flat for thirty years
                with at((f(c), -.1, 1.9), (90, 0, 0), (1, .94, 1)):
                    lathe([(2.05, -.9), (2.15, -.5), (2.15, .5), (1.95, .75), (1.3, .78), (1.2, .5), (.5, .55), (.45, .8), (0, .82)], ["rubber:rubber"]*4+["gunmetal:rust"]*4, n=18)
                sweep([(f(c)+2.55*cos(t), -.2, 1.9+2.5*sin(t)) for t in np.linspace(0, pi, 9)], .22, RUSTY, 5)
    plank(0, (Y0+Y1)/2, 7, 2*W-.7, Y1-Y0-.6, 6.6, "ink:soil")
    for i in range(6):                                                       # backs of the seats behind the windows
        for s in sides2:
            box((s*(W-.42), y0+1+i*step*1.05, 7.5), (.5, 1.6, 1.4), "army:leather", .1, seg=1)
    # Bonnet, grille, lamps
    fr = -16.6
    hood = lambda y, g=0: [(x*(4.3+g), y, 3+z*(4.5+g)) for x, z in ((-1, 0), (-1, .62), (-.86, .88), (-.5, 1), (0, 1.04), (.5, 1), (.86, .88), (1, .62), (1, 0))]
    one([hood(fr, -.3)[::-1], hood(fr+.6)[::-1], hood(-12)[::-1], hood(Y0, .25)[::-1]], BUS, 40)
    plate([(x, z) for x, _, z in hood(fr, -.3)], .4, BUS, (0, fr+.4, 0), (90, 0, 0), 0)
    plank(0, fr-.1, 5.2, 5, .3, 3.4, "gunmetal:rust", .12)
    for i in range(6):
        plank(0, fr-.32, 3.9+i*.52, 4.5, .2, .24, "steel:rust", .03)
    for s in sides2:
        with at((s*3.35, fr-.1, 5.9), (90, 0, 0)):
            lathe([(.95, 0), (.95, .35), (.78, .4)], "steel:rust", n=14), lathe([(.8, .3), (0, .42)], "g_warm", n=14)
        plank(s*3.35, fr-.2, 4.5, .9, .3, .4, "orange:plastic", .06)
        with at((s*4.5, -12.6, 0)):                                       # mudguards over the front wheels
            sweep([(0, 3.1*cos(t), 1.9+2.7*sin(t)) for t in np.linspace(-.1, pi+.1, 9)], 1, RUSTY, section=[(-.9, -.16), (.9, -.16), (.9, .16), (-.9, .16)], angle=40)
            with at((s*.3, 0, 1.9), (0, 90*s, 0), (1, 1, 1)):
                lathe([(2.05, -.8), (2.15, -.5), (2.15, .4), (1.95, .65), (1.3, .68), (1.2, .4), (.5, .45), (.45, .7), (0, .72)], ["rubber:rubber"]*4+["gunmetal:rust"]*4, n=18)
        sweep([(s*4.9, Y0+.2, 7), (s*6.6, Y0-1.4, 7.4), (s*6.7, Y0-1.6, 9)], .11, iron, 5)
        plank(s*6.7, Y0-1.6, 8.6, .9, .3, 1.9, iron, .08)
    box((0, fr-.7, 2.9), (11.4, .8, 1.2), "gunmetal:rust", .16, (0, 1.4, 0), seg=1)
    # Windscreen: two holes with teeth
    plank(0, Y0-.4, 8.8, 10, .3, 3.4, "ink:soil")
    for x, w in ((-5.1, .7), (0, .6), (5.1, .7)):
        plank(x, Y0-.55, 8.9, w, .5, 3.8, BUS, .06)
    for z in (7.1, 10.7):
        plank(0, Y0-.55, z, 10.9, .5, .6, BUS, .06)
    for s in sides2:
        for k in range(8):
            x, up = s*2.55-2.2+(k+.5)*4.4/8, k % 2
            plate([(-.28, 0), (.28, 0), (u(-.2, .2), u(.5, 1.5))], .05, "glazeL:ceramic", (x, Y0-.6, 7.4 if up else 10.4), (90, 0 if up else 180, 0), 0)
    plank(0, Y0-.8, 12.2, 5, .3, 1.1, "crust:paint", .08)
    for x in (-4.1, -3.1, 3.1, 4.1):
        with at((x, Y0-.8, 11.9-.1*abs(x)+.2), (90, 0, 0)):
            lathe([(.46, 0), (.46, .3), (0, .42)], "hullred:plastic" if abs(x) > 3.5 else "orange:plastic", n=10)
    # The door on its right hangs open
    plank(-W-.05, Y0+1.6, 6, .3, 2.2, 6.6, "ink:soil")
    with at((-W-.1, Y0+.6, 0), (0, 0, 118)):
        plank(1, 0, 6.2, 2, .2, 6.6, RUSTY, .06), plank(1, -.12, 7.6, 1.3, .1, 2.6, "ink:soil")
    # Back: a door and two lamps
    plank(0, Y1+.25, 6.4, 3.4, .2, 6.6, RUSTY, .06), plank(0, Y1+.4, 8.7, 2.4, .1, 1.8, "ink:soil"), box((0, Y1+.7, 2.9), (11, .7, 1.1), "gunmetal:rust", .14, seg=1), plank(0, Y1+.1, 6, 10.6, .3, 8.6, BUS, .08)
    for s in sides2:
        with at((s*4, Y1+.25, 6), (-90, 0, 0)):
            lathe([(.55, 0), (.5, .3), (0, .36)], "hullred:plastic", n=10)
    # The tree, straight through the roof
    tree = S.join(S.limb([(-W-.6, 2.4, -.5), (-W-.3, 2.2, 4), (-W+.2, 2, 9), (-3, 1.6, 12.6), (-.6, 1, 15.4), (3, .4, 18.4), (7.4, -1, 20)], [1.7, 1.1, 1.05, 1.5, 1.5, 1, .4], 7, .2, .6), S.limb([(1.6, 3.6, 12.6), (.6, 2, 14.4), (-2, 2.6, 17.6), (-6.4, 5, 19.4), (-9, 7, 19.4)], [1.4, 1.5, 1.2, .8, .35], 6, .2, .7),
                  S.limb([(-.6, 1.6, 15), (.6, 4, 19), (1.6, 8, 21.6)], [1.1, .8, .35], 6, .2, .8), S.limb([(-2, 1.6, 13), (-4.4, -.6, 12.4), (W+.1-10, -3, 9), (-W-.4, -3.6, 5)], [.8, .6, .5, .2], 5, .2, .9), S.limb([(1, 2.6, 13), (3.6, 5.6, 12.6), (5.4, 7, 9.4), (5.8, 7.4, 5)], [.9, .7, .5, .2], 5, .2, .9), k=.4)
    S.sculpt(tree, (-10.4, -5, -.3), (8.6, 9.6, 22.6), BARK, 2500, 170)
    for i, (c, r, k) in enumerate((((8, -1.4, 21.6), (5.2, 4.8, 3), 46), ((-9, 6.6, 21.2), (5.2, 4.8, 3), 46), ((1.4, 8.4, 23.4), (5, 4.6, 3), 44), ((1.6, 1.4, 22.6), (4.6, 4, 2.6), 36))):
        crown(c, r, k, i, 1.75)
    # Green all over it
    top = lambda x, y: (x, y, 10.7+2.9*max(.02, 1-(x/W)**2)**.4+.12)
    for line, k in ((((-5.2, -4), (-3, -5), (-.4, -4), (2.4, -5), (5, -3.8)), 20), (((-5, 6), (-2.6, 7.6), (0, 6.4), (2.8, 8), (5.2, 7)), 20), (((-4.8, 13), (-2, 12), (1, 14), (3.4, 13), (5, 15)), 20), (((0, 2), (.8, 5), (-.4, 9), (.6, 12), (-.6, 16)), 24)):
        ivy([top(x, y) for x, y in line], k, 1.15, out=(0, 0, 1))
    drips([(s*(W+.18), y, 11) for s in sides2 for y in np.arange(Y0+1, Y1, 1.3) if rnd.random() < .7], long=2, w=.36)
    for s in sides2:
        for y, h in ((4.6, 10.6), (7, 9), (15.6, 7.4), (-5.4, 6)):
            ivy([(s*(W+.5), y-.6, .2), (s*(W+.45), y+.5, h*.35), (s*(W+.4), y-.4, h*.7), (s*(W+.4), y+.3, h)], int(h*2.6), .95, out=(s, 0, 0))
        for y, l in ((-14, 2.8), (-6.4, 2.6), (6.4, 3), (16.4, 3)):
            fern(s*(W+1.6), y, 0, l, 6, 5)
        for y in (2.6, 10, 14.6):
            broad(s*(W+1.3), y, 0, 7, 1.9, .36, m=LEAFY)
        hewn((s*(W+1.6), -9.6, .5), (2.4, 2, 1.6), STONED, 80, 24, 10, .12, .2)


def cliff_face(seed, ribs, hole=None, tris=2600, moss=850, wide=25, plants=1.):
    """Tall ribs of grey rock side by side, each with moss hanging from its top. ribs: (x, y, width, depth, top)."""
    rnd.seed(seed)
    forms = [pillar(x, y, w, d, top, seed*50+i) for i, (x, y, w, d, top) in enumerate(ribs)]
    rock = grain(S.join(*forms, k=.1), .13, 2.4, seed)
    dark = (lambda m: hole(np.array([m], np.float32))[0] < .3 and m[1] > -5.4) if hole else (lambda m: False)
    S.sculpt(S.cut(rock, hole, k=.4) if hole else rock, (-wide, -10.6, -.5), (wide, 8.6, 28), STONED, tris, 250, tone=lambda m: "ink:soil" if dark(m) else STONE if sin(m[0]*.8+m[1]*.5)+sin(m[2]*.24+m[0]*.3) > .5 else None)
    o = np.random.default_rng(seed).uniform(0, 6.28, (len(ribs), 2))
    def cover(p):                                                            # each cap ends in tongues of its own
        best = np.full(len(p), 9., np.float32)
        for (x, y, w, d, top), form, (a, b) in zip(ribs, forms, o):
            near = (np.abs(p[:, 0]-x) < w) & (np.abs(p[:, 1]-y) < d) & (p[:, 2] > top*.45-3)
            if near.any():
                q = p[near]
                t = q[:, 0]+q[:, 1]*.8
                hang = 1.5+top*.05+(1.1+top*.05)*(np.sin(t*2.1+a)*.6+np.sin(t*3.9+b)*.5)
                best[near] = np.minimum(best[near], np.maximum(form(q)-.3, (top-hang-q[:, 2])*.5))
        return best
    S.sculpt(cover, (-wide, -10.6, 0), (wide, 8.6, 28.6), MOSS, moss*2, 230, keep=lambda m: rock(np.array([m], np.float32))[0] > .02 and (not hole or hole(np.array([m], np.float32))[0] > -.2))
    for i, (x, y, w, d, top) in enumerate(ribs):
        if rnd.random() > plants:
            continue
        if i % 3 == 0:
            fern(x, y-d*.2, top-.1, 2.8, 6, 5)
        elif i % 3 == 1:
            broad(x, y-d*.24, top-.1, 7, 1.9, .36, m=LEAFY)
        else:
            tuft(x, y-d*.24, 1.8, 7, 1.1, ("fern:leaf", "pineL:leaf"), top-.1)
    return rock


def feet_of(seed, skip=0.):
    """What fell down, and what grows between it."""
    rnd.seed(seed)
    for i in range(10):
        x, r = -21+i*4.6+u(-1.2, 1.2), u(1, 1.9)*(1.5 if i % 4 == 1 else 1)
        if abs(x) < skip:
            continue
        hewn((x, -9.2-u(0, 1.6), r*.4), (r*1.8, r*1.5, r*1.4), STONED if i % 3 else STONE, 60, 24, 10, .12, .2, (u(-7, 7), u(-7, 7), u(0, 90)), 1)
        if i % 2:
            cushion(x, -9.6, r*.98, r*.8, i)
        if i % 3 == 0:
            fern(x+2, -11, 0, 2.7, 6, 4)
        elif i % 3 == 1:
            broad(x+1.8, -10.8, 0, 6, 1.6, .36, m=LEAFY)


def ribs_of(seed, line, front):
    """Two rows of ribs. line: (x, height) of the skyline, front: (x, height) of the steps before it."""
    g = np.random.default_rng(seed)
    high = lambda row, x: float(np.interp(x, [a for a, _ in row], [b for _, b in row]))
    out, x = [], -21.6
    while x < 22.6:
        w = g.uniform(4.6, 6.8)
        out.append((x, g.uniform(.6, 2.2), w*1.25, 9.6, high(line, x)+g.uniform(-1.3, 1.3)))
        x += w*.92
    x = -21.8
    while x < 22.4:
        w, h = g.uniform(3.8, 6), high(front, x)
        if h > 1:
            out.append((x, g.uniform(-5.6, -4), w*1.2, 5.6, h+g.uniform(-1.1, 1.1)))
        x += w*.98
    return [(max(-24.4+w/2, min(24.4-w/2, x)), y, w, d, min(26.4, t)) for x, y, w, d, t in out]


def cliff_a():
    cliff_face(31, ribs_of(31, ((-24, 13), (-12, 17), (-2, 21), (6, 26), (15, 26), (24, 19)), ((-24, 6), (-14, 10.5), (-6, 7), (2, 13.5), (10, 9), (17, 12), (24, 6))), plants=.4)
    feet_of(3)


def cliff_b():
    cliff_face(36, ribs_of(36, ((-24, 20), (-15, 25.6), (-6, 24), (4, 19), (14, 17), (24, 12)), ((-24, 8), (-15, 12.6), (-8, 8), (0, 11.4), (8, 5.6), (16, 9.6), (24, 5))), plants=.3)
    feet_of(4)


def cave():
    """Meeting room 3. Please knock."""
    hole = S.join(S.ball((0, -8, 1), (8, 13, 11.4)), S.ball((-3.4, -9, 0), (6.4, 9, 7.6)), S.ball((3.8, -9, 0), (6.4, 9, 8)), k=1.4)
    ribs = [r for r in ribs_of(43, ((-24, 14), (-14, 18), (-4, 20), (6, 25), (16, 26.4), (24, 22)), ((-24, 8), (-18, 10), (-12, 13), (-6, 0), (6, 0), (12, 14), (18, 10), (24, 6))) if not (abs(r[0]) < 9.4 and r[1] < -3)]
    arch = [(-10.6, -4.6, 5.4, 7, 13.6), (-6.8, -4.4, 5.6, 7.4, 16), (-2.4, -4.6, 5.6, 7.4, 17.6), (2.2, -4.4, 5.6, 7.4, 17.8), (6.6, -4.4, 5.6, 7.4, 16.2), (10.6, -4.6, 5.4, 7, 14)]
    cliff_face(41, ribs+arch, hole, 5200, 1900, plants=.7)
    plank(0, 5.6, 6, 18, .4, 13, "ink:soil")
    for i in range(13):                                                      # teeth of stone over the way in
        t = -1+2*i/12
        x, y = t*8, -6.8+u(-.6, .6)+1.2*abs(t)
        z = 12-4.6*abs(t)**2.4
        l = u(1.8, 4.2)*(1-.35*abs(t))
        sweep([(x, y, z+1.4), (x+u(-.1, .1), y, z-l*.4), (x+u(-.2, .2), y, z-l)], [u(.8, 1.15), .55, .04], STONE if i % 3 else STONED, 7)
    for i in range(5):
        x = (-6.4, -5, 5, 6.6, 5.8)[i]
        sweep([(x, -6+i % 2, -.2), (x, -6+i % 2, 1.4+.5*(i % 3))], [.8, .05], STONED, 6)
    for s in sides2:                                                          # they blink when nobody looks
        with at((s*1.9, 1.6, 5.4), (0, s*16, 0), 1.25):
            plate([(-1, 0), (-.3, -.42), (.5, -.36), (1, .1), (.3, .42), (-.4, .34)], .14, "g_yellow", rot=(90, 0, 0), b=0)
            plank(0, -.2, 0, .24, .1, .7, "ink:soil"), plank(0, 1.6, 0, .3, 3.1, .3, "ink:soil")
    drips([(-7.6+i*1.27, -8.5, 13.4-abs(i-6)*.6) for i in range(13)], long=2.6, w=.5)
    for x, y, h, r in ((-11, -10.4, 2, 1.2), (-12.4, -10.8, 1.4, .8), (11, -10.6, 2.2, 1.3), (12.6, -11, 1.4, .8)):
        toadstool(x, y, 0, h, r, "hullred:ceramic", ("cream:ceramic", 5), n=9)
    feet_of(5, 8.6)


def footbridge():
    """Rated for one person, or half a dinosaur. It runs along Y, its deck is flat."""
    rnd.seed(26)
    L, W, T = 9.6, 4.3, 2.2
    lift = lambda y: .55*(1-(y/L)**2)
    for s in sides2:
        pts = [(s*3.5, y, T-.72+lift(y)) for y in np.linspace(-L+.3, L-.3, 7)]
        sweep(pts, .5, BEAM, section=CUBE, angle=30)
        for y in (-L+.5, 0, L-.5):                                            # posts with a rope between them
            z = T+lift(y)
            cyl((s*(W+.05), y, z+1), .52, 5, "trunk:beam", b=.12, n=9)
            cyl((s*(W+.05), y, z+3.5), .53, .1, "crust:wood", b=0, n=9)
            for k in range(3):
                torus((s*(W+.05), y, z+2.5+k*.26), .58, .13, rope, n=9, k=4)
            with at((s*(W+.6), y, z-.4), (0, 90*s, 0)):
                cyl((0, 0, 0), .26, .3, iron, b=.05, n=7)
        for a, b in ((-L+.5, 0), (0, L-.5)):
            for h, sag in ((2.7, .9), (1.3, .5)):
                line = [(s*(W+.05), a+(b-a)*t, T+lift(a+(b-a)*t)+h-sag*4*t*(1-t)) for t in np.linspace(0, 1, 8)]
                sweep(line, .15, rope, 5)
    n = 17
    for i in range(n):
        y = -L+(i+.5)*2*L/n
        plank(u(-.12, .12), y, T-.12+lift(y), 2*W+u(-.2, .4), 2*L/n-.09, .4, (OLD, "trunk:planks", "woodM:planks", "trunkD:planks")[(i*7) % 4], .07, (0, 0, u(-1, 1)))
    for y in (-L+.3, L-.3):                                                    # piers of field stones
        for i, (x, z, w, h) in enumerate(((-3.2, .5, 3, 1.4), (0, .5, 3.2, 1.3), (3.2, .5, 3, 1.4), (-2, 1.2, 3.2, .9), (1.8, 1.2, 3.4, .9))):
            hewn((x, y, z), (w, 2, h), ("stone:crag", "mossrock:crag", "stoneD:crag")[i % 3], 70, 22, 4, .12, .8, (0, 0, u(-5, 5)), 1)
        for s in sides2:
            cushion(s*3.6, y, T+.06, 1, int(y+s*3)), broad(s*4.4, y*.98, .2, 6, 1.2, .36, m=LEAFY)
    drips([(s*(W+.22), y, T-.1+lift(y)) for s in sides2 for y in np.arange(-L+1, L, .72) if rnd.random() < .66], long=1.5, w=.36)
    for i, (x, y) in enumerate(((-3.4, -5), (3.6, -2.6), (-3.8, 3.4), (3.3, 6))):
        cushion(x, y, T+.12+lift(y), .8, i, MOSSD)


def waterfall():
    """Where the stream comes from. Its foot stands in the bed, the water leaves at the front."""
    rnd.seed(27)
    spec = [((-8.2, 2, 3), (9, 8, 8.4)), ((8.4, 2, 3.2), (9.4, 8, 8.8)), ((-7, 3.6, 8.4), (7.6, 7, 6.4)), ((7.2, 3.8, 8.8), (7.6, 7, 6.6)), ((-5, 5, 12.6), (5.8, 5.4, 5)), ((5, 5, 12.8), (5.8, 5.4, 5)), ((0, 6.4, 7.4), (9, 4, 14)), ((-.6, 7, 14.8), (5.4, 3.4, 3.6)),
            ((-10.6, -3.8, 1.6), (6, 5.6, 5.4)), ((10.8, -3.6, 1.6), (6, 5.6, 5.6)), ((-5.4, -1.6, 2.4), (4.4, 4.4, 5)), ((5.6, -1.4, 2.4), (4.4, 4.4, 5.2)), ((0, 3.4, 4), (8.6, 4, 9.4)), ((0, .6, 1.6), (9, 4, 5.4))]
    stones = [S.boulder(c, tuple(v*1.06 for v in s), 14, .22, .04, (u(-16, 16), u(-16, 16), u(-40, 40))) for c, s in spec]
    rock = S.join(*stones, k=.05)
    S.sculpt(rock, (-14, -8, -.3), (14, 8.4, 16.8), STONED, 2100, 200, tone=lambda m: STONE if sin(m[0]*1.1+m[2]*.8)+sin(m[1]*1.4) > .7 else None)
    dry = lambda m: abs(m[0]) > 3 or m[2] > 15.4
    for i in (0, 1, 2, 3, 4, 5, 7, 8, 9, 10, 11):                                # a cap of moss for every stone
        (x, y, z), (w, d, h) = spec[i]
        S.sculpt(mossed(stones[i], z+h*.2, h*.13, i, .2, 1.6, .2), (x-w*.62, y-d*.62, z-h*.2), (x+w*.62, y+d*.62, z+h*.62), MOSS, 190, 46, keep=lambda m: dry(m) and rock(np.array([m], np.float32))[0] > .04)
    def sheet(x0, x1, line, k=9, seed=0):
        """Falling water: strands of their own width, one before the other, whiter where they fall fast, frayed at both sides."""
        g = np.random.default_rng(seed)
        cut = np.cumsum(np.r_[0, g.uniform(.5, 1.5, k)])
        cut /= cut[-1]
        deep, white, last = g.uniform(-.34, .3, k), g.permutation(k)/k-.45, len(line)-1
        edge = lambda j, i: x0+(x1-x0)*cut[j]+(.16*sin(j*2.3+i*1.3+seed) if 0 < j < k else (.3*sin(i*2.1+seed)-.12*i)*(1 if j else -1)*-.5)
        for j in range(k):
            rows = []
            for i, (y, z) in enumerate(line):
                l, r = edge(j, i), edge(j+1, i)
                y -= deep[j]*min(1, i/2)
                rows.append([(l, y+.14, z), (l*.62+r*.38, y-.12, z), (l*.3+r*.7, y-.1, z), (r, y+.14, z)])
            both(rows, lambda i: "snow:ceramic" if white[j] > .1 or i >= last-1 and j % 2 else "water:ceramic", 70, .03)
    sheet(-2.5, 2.5, [(4.6, 15.2), (3.2, 15.1), (2.2, 14.4), (1.6, 12.6), (1.3, 10.6), (1.1, 9)], 9, 1)
    for a, b in ((-3.4, -.6), (.6, 3.4)):                                            # parted by a stone in the middle
        sheet(a, b, [(1.4, 9), (.2, 8.9), (-.8, 8), (-1.3, 6.4), (-1.6, 4.9)], 6, 6+int(a))
    sheet(-3.9, 3.9, [(-1.4, 4.9), (-2.4, 4.8), (-3, 4), (-3.3, 2.6), (-3.4, 1.4)], 12, 5)
    hewn((0, -.6, 9.2), (2, 1.9, 1.7), STONE, 90, 26, 10, .12, .2, (0, 0, 30), 1), hewn((.2, -2.2, 5), (1.6, 1.5, 1.4), STONED, 80, 26, 10, .12, .2, (0, 0, 70), 1)
    # The basin at its foot, level with the stream
    plate([(8.6*cos(t), -4.6+4.2*sin(t)) for t in np.linspace(0, 2*pi, 19)[:-1]], .2, "lagoon:ceramic", (0, 0, 1.22), b=0)
    for y, z, w, n in ((-3.9, 1.4, 3.8, 13), (-1.9, 5, 3.2, 8), (.9, 9.1, 2, 6)):            # foam where it lands
        for i in range(n):
            q = u(.35, .7)
            ico((-w+(i+.5)*2*w/n, y-u(-.2, .5), z), (q*1.3, q, q*.6), "snow:cloth", 1, .15)
    for i, (x, y, r) in enumerate(((-7.4, -7.2, 1.5), (-10.6, -7.4, 1.2), (7.6, -7.2, 1.4), (10.8, -7.4, 1.3), (-5.4, -5.8, .9), (5.2, -5.6, 1))):
        hewn((x, y, 1), (r*1.8, r*1.5, r*1.4), STONE if i % 2 else STONED, 74, 24, 10, .12, .2, (0, 0, u(0, 90)), 1)
    fern(-12.6, -4, 4, 3, 6, 5), fern(12.6, -3.4, 4, 3, 6, 5), fern(-10, 3, 11.2, 3, 6, 5), fern(10.2, 3.4, 11.6, 3, 6, 5)
    for x, y, z in ((-6.6, -2, 4.8), (6.8, -1.8, 5), (-12, 1.6, 6.8), (12.2, 1.6, 7)):
        broad(x, y, z, 7, 1.6, .36, m=LEAFY)


BIG = {"RangerTower": tower, "HollowTree": hollow_tree, "LogCabin": cabin, "RangerHut": ranger_hut, "OldBus": bus, "CaveMouth": cave, "FootBridge": footbridge, "Waterfall": waterfall, "ForestCliffA": cliff_a, "ForestCliffB": cliff_b}

if __name__ == "__main__":
    import kit
    kit.shade = soft_shade
    kit.run(BIG)

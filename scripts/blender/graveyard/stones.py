"""The stones of the graveyard, after assets/previews/Concept_Graveyard_Models1.png. The game writes on their fronts, so these stay smooth and empty."""
import os
import sys

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bits import *


def arc_top(w, h, foot=0., spring=.72, steps=11, wide=1.02):
    """Straight sides and a round head."""
    a, r = w/2, h*(1-spring)
    return [(-a*wide, -.4), (a*wide, -.4)]+[(a*abs(cos(t))**.72*(1 if cos(t) > 0 else -1), h*spring+r*sin(t)) for t in np.linspace(0, pi, steps)]


def stone(pts, front, back, tris, seed, bites=7, **k):
    lo, hi = np.array(pts).min(0), np.array(pts).max(0)
    shape = S.cut(slab_of(pts, front, back, seed=seed, **k), *chips(pts, front, back, bites, seed), k=.05)
    S.sculpt(shape, (lo[0]-.3, front-.3, -.4), (hi[0]+.3, back+.3, hi[1]+.3), TOMB, tris, 175)
    return shape


def round_():
    rnd.seed(3)
    stone(arc_top(4.3, 6.2), -1.3, .35, 1500, 3)
    with plants():
        rock(-1.35, -1.35, .66), rock(-2, .75, .5)
        heather(.95, -1.6, 1.9, 20, 1.1), grass(-2.2, -.3, 2.1, 13, .55), grass(2.2, -.4, 2.3, 14, .55), grass(.1, .85, 1.5, 8, .6), grass(-.4, -1.45, .6, 7, .5, GREENS)
        fallen_leaves(((-.3, -1.6), (2, -1.55), (-2.3, -1.4)), .42)


def leaning():
    rnd.seed(4)
    head = [(-1.9, -.7), (2.05, -.7), (2, 1.2), (2.08, 3.2), (1.9, 3.75), (1.55, 3.9), (1.4, 4.3), (1.45, 4.9), (1.15, 5.45), (.5, 5.7), (-.4, 5.78), (-1.3, 5.62), (-1.85, 5.2), (-2, 4.4), (-1.92, 2)]
    turn = rad(12)
    pts = [(x*cos(turn)-z*sin(turn)+.55, x*sin(turn)+z*cos(turn)) for x, z in head]
    way = lambda q: (q[0]*cos(turn)-q[1]*sin(turn)+.55, q[0]*sin(turn)+q[1]*cos(turn))
    front = -1.66
    stone(pts, front, .0, 1700, 5, 7)
    with plants():
        rock(-1.35, -1.65, .62), rock(1.35, -1.6, .8), rock(1.3, .9, .6), rock(-.6, 1, .6)
        grass(-2.1, -.8, 2, 13, .55), grass(2.3, -.5, 2.5, 15, .6), grass(.4, .7, 1.5, 9, .6), grass(0, -1.8, .6, 8, .6, GREENS)
        fallen_leaves(((.2, -2), (-2.3, -1.9), (2.3, .9), (-1.6, 1.1)), .42)


def broken():
    """A narrow stone that leans, split right across, its snapped top lying beside it."""
    rnd.seed(5)
    turn = rad(11)
    def lean(pts, dx=0.):
        return [(x*cos(turn)-z*sin(turn)-.45+dx, x*sin(turn)+z*cos(turn)) for x, z in pts]
    # two pieces with a gap between them that runs from upper right to lower left, the upper one has slid
    foot = lean([(-1.26, -.7), (1.3, -.7), (1.24, .8), (1.3, 2.14), (.3, 1.76), (-.4, 1.52), (-1.27, 1.14)])
    head = lean([(-1.27, 1.19), (-.4, 1.56), (.3, 1.8), (1.3, 2.17), (1.27, 2.95), (.55, 3.18), (.15, 3.12), (-.45, 3.55), (-.8, 3.5), (-1.28, 3.85)], .08)
    front = -1.66
    stone(foot, front, -.55, 750, 6, 3, foot=.6, rim=0)
    stone(head, front, -.6, 850, 9, 2, foot=.6, rim=0)
    with at((1.55, -1.15, .92), (-16, 108, -8)):                                 # the snapped top, fallen on its side against the foot
        top = [(-1.15, -.55), (-.7, -.95), (-.3, -.5), (.2, -.9), (.6, -.42), (1.15, -.75)]+[(1.15*abs(cos(t))**.72*(1 if cos(t) > 0 else -1), .15+.95*sin(t)) for t in np.linspace(0, pi, 10)]
        S.sculpt(S.cut(slab_of(top, -.32, .32, foot=-9, seed=8, rim=.2), *chips(top, -.32, .32, 4, 12, low=-1), k=.05), (-1.6, -.7, -1.2), (1.6, .7, 1.4), TOMB, 900, 120)
    with plants():
        rock(-1.75, -1.55, .6), rock(.25, -1.85, .5), rock(1.75, .75, .45)
        heather(-.55, -1.95, 1.0, 9, .6), grass(-1.9, -.7, 1.9, 12, .5), grass(.9, .1, 1.8, 10, .5), grass(-1.6, .4, 1.3, 8, .4), grass(.9, -1.85, .55, 7, .5, GREENS)
        fallen_leaves(((-1.1, -2.1), (1.9, -1.7), (2.0, .1)), .42)


def double():
    rnd.seed(6)
    a, h = 4, 6.2
    pts = [(-a-.05, -.4), (a+.05, -.4)]
    for c in (1, -1):
        arc = [(c*2.12+1.92*abs(cos(t))**.8*(1 if cos(t) > 0 else -1), 4.55+1.72*sin(t)) for t in np.linspace(0 if c > 0 else .32, pi-.32 if c > 0 else pi, 10)]
        pts += arc
    stone(pts, -1.4, .3, 2200, 7, 10)
    with plants():
        rock(-2.9, -1.4, .8), rock(2.8, -1.4, .74), rock(-3.6, .6, .6), rock(2.6, .7, .7)
        heather(-1, -1.65, 2, 24, 1.3), grass(-4.1, -.5, 2.2, 15, .6), grass(4.1, -.5, 2.4, 15, .6), grass(-.5, .8, 1.5, 9, .8), grass(.6, -1.5, .6, 8, .8, GREENS), grass(-2, -1.5, .6, 6, .5, GREENS)
        fallen_leaves(((-2, -1.7), (.5, -1.65), (1.7, -1.7), (4.1, -1.6), (-4.2, -1.6)), .42)


def obelisk():
    """Head office wanted something taller than the neighbours."""
    rnd.seed(7)
    def square(rows, k=.12):
        """A pillar with four sides. rows: (height, half width)."""
        z, r = np.array(rows, np.float32).T
        def f(p):
            w = np.interp(p[:, 2], z, r)
            q = np.stack([np.abs(p[:, 0])-w, np.abs(p[:, 1])-w], 1)+k
            d = np.minimum(q.max(1), 0)+np.linalg.norm(np.maximum(q, 0), axis=1)-k
            return np.maximum(d, np.maximum(p[:, 2]-z[-1], z[0]-p[:, 2])).astype(np.float32)
        return f
    bite = [S.boulder((s*u(1.4, 2), y*u(1.4, 2), z), (.7, .7, .8), 7, .04, .4, (u(0, 90), u(0, 90), 0)) for s, y, z in ((1, -1, 2.9), (-1, -1, 9.6), (-1, 1, 3.4), (1, -1, 12.3))]
    S.sculpt(S.rough(S.cut(square([(2.2, 1.68), (3.4, 1.63), (13.38, .86), (13.64, .61), (14, .71), (15, .05)]), *bite, k=.05), .02, 1.3, 2), (-2.3, -2.3, 2.1), (2.3, 2.3, 15.1), TOMB, 2700, 185)
    for z, w, h in ((.55, 4.7, 1.5), (1.75, 4.3, 1)):
        hewn((0, 0, z), (w, w, h), TOMBD if z < 1 else TOMB, 420, 80, 0, .12, 1, chips=5, cracks=1, seed=int(w*9))
    hewn((0, 0, 2.5), (4.55, 4.55, .5), TOMBL, 300, 80, 0, .12, 1, chips=3, seed=4)
    for z,w,h in [(3,3.69,.45),(13.94,1.62,.21)]:
        box((0,0,z),(w,w,h),TOMBL,.07,seg=1)
    for x,y in [(-1.66,-1.83),(1.94,1.85),(-1.8,1.35)]:
        ico((x,y,1.23),(.34,.33,.23),GREENS[1],1)
    for i in range(12):
        ico((-1.68+u(-.36,.36),-1.8+u(-.19,.18),1.31),(.29,.24,.13),GREENS[i%3],1)


def offering():
    """Lay it down, step back, see what the grave thinks of it."""
    rnd.seed(8)
    for s in sides2:
        hewn((s*2.75, -.15, 1.35), (1.5, 3.4, 3.1), TOMB, 420, 80, 0, .14, 1, chips=4, seed=s+4)
    hewn((0, .5, 1.35), (4.6, 1.7, 3), TOMBD, 160, 60, 0, .1, 1, chips=0, seed=2)
    top = S.block((0, -.05, 3.18), (7.5, 4.4, .66), .13)
    pts = [(-3.75, 2.82), (3.75, 2.86), (3.75, 3.5), (-3.75, 3.58)]
    bites = [S.boulder((x, y, z), (r*2, r*1.7, r*1.6), 7, .04, .4, (u(0, 90), u(0, 90), u(0, 90))) for x, y, z, r in ((-3.7, -2.2, 3.5, .34), (-1.6, -2.3, 2.9, .3), (.7, -2.3, 3.55, .22), (2.3, -2.3, 2.85, .3), (3.75, -.8, 3.5, .26), (3.6, 2.1, 3.5, .36), (-3.8, .9, 2.9, .28), (-.6, 2.2, 3.5, .26), (3.7, -2.2, 2.95, .24))]
    S.sculpt(S.rough(S.cut(top, *bites, k=.05), .025, 1.6, 3), (-4, -2.6, 2.6), (4, 2.5, 3.8), TOMB, 1200, 170)
    # A shallow ring of mint shows where to lay it
    tube((-1, -.15, 3.43), 1.32, 1.6, .12, TOMBL, b=.04, n=28), tube((-1, -.15, 3.43), 1.14, 1.32, .14, "g_mint", b=.03, n=28)
    # The candle
    lathe([(0, 3.45), (.86, 3.45), (.92, 3.51), (.9, 3.58), (.74, 3.56), (0, 3.56)], IRON, (1.9, -.2, 0), n=18)
    with at((1.9, -.2, 3.54)):
        lathe([(.5, 0), (.51, .08), (.5, .6), (.46, .67), (.38, .64)], "gwax:ceramic", n=18, angle=60)
        lathe([(.38, .64), (.2, .6), (0, .6)], "g_mint", n=18, angle=80)
        for a, l in ((-100, .34), (-40, .24), (150, .3), (60, .4), (-165, .2)):          # wax that ran down
            sweep([(.47*cos(rad(a)), .47*sin(rad(a)), .64), (.52*cos(rad(a)), .52*sin(rad(a)), .62-l*.5), (.5*cos(rad(a)), .5*sin(rad(a)), .62-l)], [.04, .062, .05], "gwax:ceramic", 5)
        sweep([(0, 0, .55), (.02, 0, .74)], .022, "ink:soil", 4)
        lathe([(0, .66), (.1, .73), (.125, .81), (.08, .92), (.03, 1.01), (0, 1.06)], "g_fire", n=9, angle=80)
        lathe([(0, .67), (.05, .72), (.05, .79), (0, .87)], "g_warm", (0, -.085, 0), n=6, angle=80)
    with plants():
        rock(-2.3, -2.1, .5), rock(3.5, -2, .55), rock(-3.6, 1.7, .5)
        heather(-3.3, -2.1, 2, 24, 1.2), grass(-3.8, -.9, 2.1, 12, .55), grass(3.8, -1.2, 2.1, 14, .55), grass(3.5, 1.7, 1.5, 9, .4), grass(-1.6, 1.9, 1.2, 8, .5), grass(-1.4, -2.1, .7, 8, .6, GREENS), grass(2.6, -2.2, .7, 8, .5, GREENS)
        fallen_leaves(((-1, -2.4), (.6, -2.3), (1.9, -2.5), (3.2, -2.5), (3.8, 1), (-2.8, -2.6)), .42)


def fence():
    rnd.seed(9)
    def spear(x, z, k=1.):
        lathe([(.21*k, z-.02), (.21*k, z+.1), (.11*k, z+.16), (.26*k, z+.36), (0, z+.97*k)], IRON, (x, 0, 0), n=6, angle=30)
    bow = lambda x: 5.25-.62*(x/5.8)**2
    for s in sides2:
        with at((s*6.35, 0, 0)):
            lathe([(0, -.2), (.6, -.2), (.6, .5), (.44, .66), (.42, 4.85), (.55, 4.95), (.55, 5.12), (.42, 5.2), (.42, 5.36), (.58, 5.44), (.58, 5.54), (.26, 5.64), (.62, 5.98), (.05, 6.98), (0, 7)], IRON, n=8, angle=28)
    n = 6
    for i in range(n):
        x = -4.6+i*9.2/(n-1)
        sweep([(x, 0, .55), (x, 0, bow(x)+.35)], .16, IRON, 6)
        spear(x, bow(x)+.35, 1.12)
        for z in (1.05, bow(x)):
            lathe([(.15, z-.24), (.25, z-.15), (.25, z+.15), (.15, z+.24)], IRONL, (x, 0, 0), n=6, angle=30)
    sweep([(-6.1, 0, 1.05), (6.1, 0, 1.05)], 1, IRON, section=[(-.1, -.14), (.1, -.14), (.1, .14), (-.1, .14)], angle=30)
    sweep([(x, 0, bow(x)) for x in np.linspace(-6.1, 6.1, 13)], 1, IRON, section=[(-.1, -.14), (.1, -.14), (.1, .14), (-.1, .14)], angle=30)
    with plants():
        for s in sides2:                                                           # stones around the feet of the posts
            rock(s*6, -.55, .5, tris=60)
            grass(s*5.8, .1, 2.2, 8, .55), grass(s*6.8, -.2, 1.8, 6, .4)
        heather(-5, -.4, 2.1, 7, .7), heather(5, .2, 1.8, 5, .6)
        fallen_leaves(((-3.8, -.6), (4.6, -.7)), .42)


def lantern():
    rnd.seed(10)
    hewn((0, 0, 2), (2.35, 2.35, 4.4), TOMB, 460, 90, 0, .13, 1, chips=6, cracks=1, seed=3)
    hewn((0, 0, 4.3), (2.85, 2.85, .95), TOMBL, 340, 60, 0, .13, 1, chips=6, seed=4)
    lamp(0, 0, 4.72, 2.75, 4.28)
    with plants():
        rock(-1, -1.55, .5), rock(1.35, -1.35, .52), rock(1.2, 1.3, .45)
        heather(-1.6, -.9, 1.6, 9, .7), grass(1.75, -.5, 1.8, 10, .5), grass(-1.5, .9, 1.6, 8, .5)
        fallen_leaves(((.1, -1.9), (1.6, .5), (-1.8, -1.8)), .4)


ALL = {"GraveRound": round_, "GraveLeaning": leaning, "GraveBroken": broken, "GraveDouble": double, "GraveObelisk": obelisk, "OfferingStone": offering, "GraveFence": fence, "GraveLantern": lantern}

if __name__ == "__main__":
    kit.shade = shade
    kit.run({n: fit(f, n) for n, f in ALL.items()})

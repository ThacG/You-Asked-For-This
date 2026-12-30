"""What grew in the cavern: dripstone, boulders, crystals, caps that shine, roots and the lake."""
from cave import *


def lobe(x, y, z, rx, ry, h):
    """A swollen lip of flowstone with its top at z."""
    return S.ball((x, y, z-h), (rx, ry, h))


def skirt(x, y, z, rx, ry, low, k=.8, wide=0.):
    """The stone behind the drips of a lip: runs down in folds and gets wider."""
    def f(p):
        a = np.arctan2((p[:, 1]-y)/ry, (p[:, 0]-x)/rx)
        grow = 1+wide*(z-p[:, 2])
        d = (np.hypot((p[:, 0]-x)/rx, (p[:, 1]-y)/ry)-k*grow*(1+.05*np.sin(a*11+x*3)))*min(rx, ry)*.85
        return np.maximum(d, np.maximum(low-p[:, 2], p[:, 2]-z)).astype(np.float32)
    return f


def column():
    """Two drips that met after ten thousand years. No meeting has ever been shorter in the company."""
    core = S.path([(0, 0, -.5), (.05, 0, 2.5), (.1, 0, 5.5), (0, 0, 8.8), (-.05, 0, 11), (0, 0, 13.2)], [2.3, 1.9, 1.5, 1.2, 1.3, 1.8], .5)
    parts = [fluted(core, 0, 0, 13, .2)]
    parts += [S.both(S.ball((0, 0, 13.35), (2.5, 2.5, .85)), lambda p: p[:, 2]-14.0, .2)]
    parts += fringe(0, 0, 13.0, 2.3, 2.3, 17, 1.7, .27, wild=.65) + fringe(0, 0, 12.9, 1.75, 1.75, 10, 3.1, .32, 8, 368, .4, -.25)
    for x, y, z, r, h, n, l in ((-.55, -.4, 8.4, 1.1, .85, 7, 1.9), (.7, -.85, 6.7, 1.45, 1.1, 9, 2.4), (.35, .7, 7.4, 1.2, .9, 8, 1.8), (-1.0, .4, 5.9, 1.3, 1.0, 8, 1.8), (-1.15, -1.2, 4.0, 1.55, 1.1, 9, 2.0), (1.6, .5, 4.4, 1.4, 1.0, 8, 1.8), (-.5, 1.7, 3.7, 1.4, 1.0, 8, 1.7), (1.3, -1.7, 2.4, 1.3, .9, 8, 1.2)):
        parts += [lobe(x, y, z, r, r, h), skirt(x, y, z-h, r, r, max(-.3, z-l*1.9), .74, .05)]+fringe(x, y, z-h*1.05, r*.92, r*.92, n, l, .2, wild=.5)
    g = np.random.default_rng(3)
    for i in range(12):
        a = rad(i*360/12+g.uniform(-9, 9))
        r = g.uniform(.65, .95)
        parts.append(S.ball((2.45*cos(a), 2.45*sin(a), .1), (r, r, r*g.uniform(1.2, 2.1))))
    S.sculpt(S.rough(S.join(*parts, k=.22), .04, 1.3, 2), (-3.5, -3.5, -.3), (3.5, 3.5, 14.05), DRIP, 7300, 230)


def group():
    parts = [mite(.1, .5, 7.5, 1.28, (.1, 0), 1, 9), mite(-.62, -.35, 5.9, 1.0, (.1, 0), 2, 7), mite(.75, .2, 4.9, .95, (0, 0), 3, 7), mite(-2.0, -.5, 3.9, .92, (0, 0), 4, 7), mite(2.0, .3, 4.6, .8, (.05, 0), 5, 7), mite(-1.1, 1.6, 4.2, .9, (0, 0), 6, 7), mite(1.3, 1.7, 3.1, .8, (0, 0), 7, 7), mite(1.35, -.7, 2.4, .7, (0, 0), 8, 6), mite(-.9, .75, 5.2, .8, (0, 0), 9, 6), mite(.35, -.75, 4.4, .75, (0, 0), 10, 6), mite(-.45, -1.0, 3.2, .65, (0, 0), 21, 6), mite(-2.35, .1, 2.3, .7, (0, 0), 11, 6), mite(-1.55, -.75, 2.6, .7, (0, 0), 12, 6), mite(2.4, .75, 3.0, .7, (0, 0), 14, 6)]
    S.sculpt(S.join(*parts, S.ball((0, .3, -.1), (2.7, 2.2, .6)), k=.24), (-3.1, -2.6, -.3), (3.1, 3.1, 7.6), DRIP, 2250, 140)
    foot([(-.3, -1.75, 1.1), (1.45, -1.7, .95), (2.45, -1.0, .7), (-1.85, -1.7, .6), (.65, -2.45, .42), (-2.6, .6, .5), (2.6, 1.3, .55), (.2, 2.6, .55)], tris=85)


def tall():
    parts = [mite(0, .1, 10, 1.4, (.15, 0), 11, 9), mite(-.72, -.25, 7.1, 1.05, (.12, 0), 12, 7), mite(.8, -.1, 5.2, .95, (0, 0), 13, 7), mite(.1, -.95, 3.3, .85, (0, 0), 14, 7), mite(.3, .95, 4.2, .9, (0, 0), 15, 7), mite(.55, -.6, 6.4, .8, (0, 0), 16, 6), mite(-.7, .6, 7.9, .8, (.1, 0), 17, 6), mite(-1.0, .5, 4.3, .75, (0, 0), 18, 6), mite(-.7, -.85, 4.4, .7, (0, 0), 19, 6)]
    S.sculpt(S.join(*parts, k=.24), (-2, -2, -.3), (2, 2, 10.1), DRIP, 2350, 170)
    foot([(-1.2, -1.15, .7), (.85, -1.3, .8), (1.5, .5, .42), (-1.4, .9, .5), (.2, 1.6, .4), (-.3, -1.6, .35)], tris=80)


def dripstone():
    """Hangs over whoever talks too loudly."""
    prof = lambda t: 2.0*(1-t)**.8+.1
    def cone(p):
        t = np.clip(-p[:, 2]/8.6, 0, 1)
        px, py = p[:, 0]-.12*np.sin(t*5), p[:, 1]
        a = np.arctan2(py, px)
        w = (2.02*(1-t)**.78+.16*(1-t)+.02)*(1+.11*np.abs(np.sin(a*4.5+.5*np.sin(t*9)))-.05+.035*np.sin(t*26+np.sin(a*2)))
        return np.maximum((np.hypot(px, py)-w-.17*np.clip((t-.6)*2.5, 0, 1)*np.clip((9+p[:, 2])/.4, 0, 1)**.5)*.75, -9-p[:, 2]).astype(np.float32)
    parts = [cone, S.ball((0, 0, -.35), (2.35, 2.35, .6))]+fringe(0, 0, -.5, 2.05, 2.05, 9, 1.3, .3, 15, 375, .55, .1)
    tip(-.1, 0, -8.95, 5.5)
    lines = [[(.15, -2.3, -.1), (-.15, -2.0, -1.4), (.3, -1.7, -2.6), (.05, -1.45, -3.5), (-.35, -1.15, -4.6), (0, -.85, -5.7), (-.1, -.6, -6.7)], [(.05, -1.45, -3.5), (.95, -1.15, -3.0), (1.5, -.75, -3.3)], [(.3, -1.7, -2.6), (-.7, -1.55, -2.5), (-1.45, -1.1, -1.7)], [(-.35, -1.15, -4.6), (-1.0, -.55, -4.2)],
             [(-.2, 2.3, -.1), (.3, 1.9, -1.6), (-.2, 1.6, -3), (.2, 1.2, -4.4), (0, .8, -5.8)], [(.3, 1.9, -1.6), (1.3, 1.2, -2.4), (1.6, .2, -2.2)], [(-.2, 1.6, -3), (-1.2, .9, -3.4)]]
    shape = S.join(*parts, k=.3)
    for l in lines:
        crack(on(shape, l), .06)
    flat = S.both(shape, lambda p: p[:, 2]+.0, .12)
    S.sculpt(S.rough(flat, .05, .9, 4), (-2.8, -2.8, -9.1), (2.8, 2.8, .02), DRIP, 2700, 170)


def rubble():
    """Used to be the ceiling."""
    big = lambda: hewn((-.5, .35, 1.6), (4.5, 1.75, 1.6), PALE, 560, 78, 7, .05, .9, (9, -19, 12), 3, 1, (), .035, seed=1)
    big()
    hewn((.95, -1.1, .72), (2.3, 1.5, 1.15), PALE, 300, 54, 7, .07, .85, (4, 22, -14), 2, 1, (), .035, seed=2)
    crack([(-2.0, -.75, 1.35), (-1.6, -.72, 1.1), (-1.45, -.7, .7)], .03), crack([(-.2, -.55, 2.5), (0, -.62, 2.0), (-.25, -.62, 1.5), (-.1, -.62, 1.1)], .03), crack([(-.2, -.55, 2.5), (-.1, .3, 2.75), (.1, 1.1, 2.7)], .03), crack([(.6, -1.95, 1.0), (.9, -1.9, .7), (.8, -1.9, .4)], .025)
    for i, (x, y, r) in enumerate([(1.7, .7, .85), (2.35, .2, .62), (.95, 1.35, .75), (-2.0, -.55, .62), (-2.55, .3, .55), (-.7, -1.35, .55), (2.55, -.75, .5), (-1.55, -1.5, .42), (.0, 1.8, .6), (-1.8, 1.4, .55), (-.1, -.95, .5), (1.75, -1.95, .36), (.1, -2.05, .3), (-2.3, -1.4, .26), (2.7, 1.2, .3), (-.9, -2.1, .2)]):
        boulder(x, y, r*.5, (r*1.75, r*1.5, r*1.35), (PALE, PALED, PALE)[i % 3], int(60+110*r), faces=6, chips=1, square=.75)
    plate([(2.75*cos(a)*u(.86, 1.08), 2.2*sin(a)*u(.86, 1.08)) for a in np.arange(18)*pi/9], .1, "cdust:sand", b=0)


def bank(R_, n, seed=0):
    """A ring of stones with moss between them, for what grows on top."""
    g = random.Random(seed)
    S.sculpt(S.rough(S.ball((0, 0, -.1), (R_*.86, R_*.84, 1.05)), .1, .8, seed), (-R_, -R_, -.3), (R_, R_, 1.3), "cmoss:moss", 260, 40)
    for i in range(n):
        a = rad(i*360/n+g.uniform(-6, 6))
        r = R_*g.uniform(.2, .29)
        k = R_*.8
        boulder(k*cos(a), k*sin(a), r*.5, (r*2.1, r*1.8, r*1.75), (ROCK, ROCKD, ROCKL)[i % 3], 100, faces=7, chips=1)


def mints():
    rnd.seed(8)
    bank(2.5, 10, 4)
    cap(.05, .3, .85, 3.75, 1.95, (0, 1), 20, 1, .56, 9, .24)
    for i, (x, y, h, r, z) in enumerate([(-1.35, -.45, 1.75, .85, .7), (1.6, .05, 1.75, .74, .7), (-2.0, -.95, 1.05, .5, .65), (-.45, -1.15, 1.0, .42, .75), (.8, -.75, 1.15, .46, .75), (.75, -1.85, 1.0, .48, .5), (-.6, 1.6, 1.5, .66, .6)]):
        cap(x, y, z, h, r, (u(-4, 4), u(-6, 6)), 9, i+2, gills=0)


def giant():
    """Lights the way. Nobody pays the bill."""
    rnd.seed(9)
    cap(0, 0, .3, 10.7, 3.5, (0, 1.5), 36, 1, .76, 30, .3)
    for i, (x, y, h, r) in enumerate([(-1.9, -.9, 3.2, 1.2), (1.7, -1.3, 2.1, .9), (1.6, 1.4, 2.7, 1.0), (-.4, -2.3, 1.3, .55)]):
        cap(x, y, .4, h, r, (u(-5, 5), u(-6, 6)), 14, i+3, gills=0)
    foot([(-1.0, -2.0, .8), (.55, -2.2, .75), (2.4, -.2, .9), (-2.5, .4, .85), (-1.0, 1.8, .7), (.6, 2.0, .6), (-1.75, -1.75, .45), (1.45, -2.1, .4), (2.3, 1.2, .45)], tris=110)
    S.sculpt(S.rough(S.ball((0, 0, -.15), (2.2, 2.1, .8)), .08, .8, 2), (-2.6, -2.6, -.3), (2.6, 2.6, .9), "cmoss:moss", 220, 36)


def cluster():
    rnd.seed(10)
    for i, (x, y, w, r, h) in enumerate([(.25, .4, (.06, .0, 1), 1.3, 6.0), (-1.3, .1, (-.22, -.05, 1), .95, 4.2), (1.7, .6, (.34, .0, 1), .75, 3.6), (-.1, -.85, (-.05, -.2, 1), .52, 2.4), (.5, 1.5, (.1, .3, 1), .8, 3.8), (-1.1, 1.3, (-.25, .3, 1), .65, 3.1)]):
        crystal((x, y, .5), w, r, h, i+1)
    for i, (x, y, w, r, h) in enumerate([(-.75, -1.15, (-.3, -.4, 1), .24, 1.5), (.2, -1.1, (.05, -.4, 1), .27, 1.75), (1.15, -.95, (.4, -.4, 1), .2, 1.3), (-1.75, -.55, (-.6, -.3, 1), .2, 1.3)]):
        crystal((x, y, .45), w, r, h, i+20, "g_violet", bev=0)
    spots = [(-1.1, -1.8, .7), (.3, -2.0, .75), (1.5, -1.45, 1.35), (2.35, -.3, 1.2), (1.9, 1.2, 1.0), (.3, 2.1, .9), (-1.4, 1.8, .85), (-2.35, .6, .85), (-2.3, -.8, .8), (-1.9, -1.75, .5), (1.0, -2.3, .45), (2.8, -1.4, .4)]
    for i, (x, y, r) in enumerate(spots):
        boulder(x, y, r*.45, (r*1.9, r*1.7, r*1.7), (ROCK, ROCKD, ROCKL)[i % 3], int(210*r), faces=13, chips=4, wild=.09)
    S.sculpt(S.rough(S.ball((0, 0, 0), (2.2, 1.9, 1.0)), .1, .8, 2), (-2.6, -2.6, -.3), (2.6, 2.6, 1.3), ROCKD, 240, 40)


def crystal_giant():
    """The largest one is listed as office equipment."""
    rnd.seed(11)
    for i, (x, y, w, r, h) in enumerate([(.2, .5, (.02, .0, 1), 2.2, 12.4), (-2.0, .0, (-.13, -.05, 1), 1.55, 8.0), (2.2, .1, (.2, -.02, 1), 1.35, 6.9), (-.8, 2.0, (-.12, .2, 1), 1.35, 7.4), (1.7, 2.0, (.2, .2, 1), 1.15, 5.6), (.55, -1.7, (.06, -.16, 1), .7, 3.6)]):
        crystal((x, y, .5), w, r, h, i+4, bev=.045)
    for i, (x, y, w, r, h) in enumerate([(-1.55, -1.75, (-.35, -.35, 1), .3, 2.2), (.35, -1.9, (.05, -.35, 1), .36, 2.7), (2.4, -1.4, (.5, -.3, 1), .28, 2.0), (-2.9, -.9, (-.6, -.2, 1), .26, 1.9), (2.6, 1.6, (.6, .3, 1), .28, 2.0), (-1.9, 1.9, (-.4, .4, 1), .3, 2.2)]):
        crystal((x, y, .6), w, r, h, i+30, "g_violet", bev=0)
    spots = [(-1.0, -2.2, 1.75), (.55, -2.8, .95), (1.9, -2.35, 1.2), (2.9, -1.0, 1.2), (3.0, .9, 1.15), (1.9, 2.4, 1.2), (0, 2.8, 1.15), (-1.8, 2.4, 1.1), (-3.0, 1.1, 1.1), (-3.1, -.7, 1.15), (-2.3, -2.1, 1.1), (3.3, -2.3, .6), (-3.4, -2.2, .5), (-.1, -3.2, .5)]
    for i, (x, y, r) in enumerate(spots):
        boulder(x, y, r*(.6 if i in (0, 2) else .45), (r*1.9, r*1.7, r*(2.1 if i in (0, 2) else 1.7)), (ROCK, ROCKD, ROCKL)[i % 3], int(230*r), faces=13, chips=4, wild=.09)
    S.sculpt(S.rough(S.ball((0, 0, 0), (3.1, 2.7, 1.3)), .1, .8, 2), (-3.6, -3.4, -.3), (3.6, 3.4, 1.6), ROCKD, 300, 44)


def shelf():
    """Water drew these stairs. They lead nowhere, which is where they were meant to go."""
    parts, base = [], [S.block((1.9, 1.0, 4.2), (6.6, 2.0, 8.7), .8), S.block((-.4, .8, 3), (9.6, 2.4, 6.6), .8), S.block((0, .4, 1.6), (12.4, 3, 4.0), .9)]
    #         middle, front, top, half width, depth, drop
    for x, y, z, rx, ry, l, n in ((1.9, .8, 9.0, 3.5, 1.3, 2.4, 17), (-1.9, .45, 6.9, 2.4, 1.35, 2.0, 12), (3.9, -.05, 6.0, 2.0, 1.35, 1.8, 10), (.9, -.2, 5.2, 2.2, 1.3, 1.9, 11), (-3.7, -.15, 4.5, 2.1, 1.4, 1.8, 11), (-1.5, -.8, 2.9, 2.9, 1.35, 1.7, 14), (3.0, -.85, 2.9, 2.4, 1.4, 1.7, 12)):
        parts += [lobe(x, y, z, rx, ry, .7), skirt(x, y, z-.3, rx, ry, max(-.3, z-3.4), .82, .03)]+fringe(x, y, z-.5, rx*.93, ry*.93, n, l, .24, -185, 5, .5)
    solid = S.join(*parts, k=.28)
    ripple = lambda p: solid(p)+.05*np.sin(p[:, 0]*7+np.sin(p[:, 2]*1.3))
    S.sculpt(S.both(S.join(ripple, *base, k=.25), lambda p: p[:, 1]-1.95, .15), (-6.6, -2.4, -.3), (6.6, 2.05, 9.05), DRIP, 5200, 230)
    rnd.seed(3)
    for i, (x, y, z, w, d, h) in enumerate([(-5.4, .6, 2.2, 3.0, 2.5, 5.2), (-4.3, 1.0, 5.2, 2.6, 1.8, 3.6), (5.6, .6, 2.5, 2.6, 2.6, 5.2), (5.3, .95, 5.9, 2.1, 1.9, 4.0), (-6.2, -.8, .8, 1.6, 1.7, 1.9), (6.2, -.8, .8, 1.5, 1.7, 2.0), (-5.0, -1.35, .55, 1.3, 1.2, 1.3), (5.3, -1.45, .5, 1.1, 1.0, 1.2), (-2.4, 1.2, 7.4, 1.6, 1.3, 1.6)]):
        boulder(x, y, z, (w, d, h), (ROCK, ROCKD, ROCKL)[i % 3], int(120+26*w*h), (u(-5, 5), u(-9, 9), u(-14, 14)), 13, square=.6, chips=4, wild=.09)


def big_boulder():
    """It has seen every shift."""
    rnd.seed(5)
    body = S.boulder((0, .2, 2.5), (6.6, 5.7, 5.6), 34, .01, .2, (0, 9, 14))
    lower = S.boulder((1.9, -1.0, 1.4), (3.7, 3.3, 3.3), 24, .01, .24, (0, -10, 30))
    left = S.boulder((-2.0, -1.0, 1.2), (3.0, 2.9, 2.8), 22, .01, .24, (0, 8, -20))
    mid = S.boulder((.1, -2.0, .7), (1.8, 1.5, 1.7), 12, .06, .3, (0, 8, -20))
    shape = S.join(body, lower, left, mid, S.ball((0, -.5, .3), (3.0, 2.5, 1.2)), k=.04)
    crack(on(shape, [(-2.9, -1.6, 3.0), (-2.0, -2.2, 3.4), (-1.0, -2.5, 3.6), (0, -2.6, 3.95), (1.0, -2.4, 4.4)]), .035), crack(on(shape, [(-2.4, 2, 3.2), (-.6, 2.6, 2.8), (1.6, 2.4, 3.4)]), .02)
    S.sculpt(S.rough(shape, .02, .8, 5), (-3.7, -3.4, -.3), (3.9, 3.4, 5.5), ROCKD, 5200, 190)
    foot([(-2.7, -2.2, .45), (3.1, -2.0, .4), (2.2, 1.7, .5), (-1.9, 1.8, .45)], tris=90)


def ledge():
    """Flowstone that comes out of a wall, with drips below."""
    rnd.seed(6)
    parts = [S.block((0, -.2, .35), (5.4, .5, .9), .2)]
    for x, z, rx, ry, l, n in ((-1.75, .62, 1.3, 1.25, 1.0, 10), (.35, .85, 1.45, 1.5, 1.2, 11), (2.0, .5, 1.1, 1.15, .9, 9)):
        parts += [lobe(x, 0, z, rx, ry, .42), S.ball((x, 0, z-.45), (rx*.96, ry*.96, .35))]+fringe(x, 0, z-.45, rx*.9, ry*.88, n, l, .17, -178, -2, .45)
    S.sculpt(S.both(S.join(*parts, k=.16), lambda p: p[:, 1], .04), (-3.2, -1.7, -1.5), (3.2, .02, 1.0), DRIP, 2300, 140)
    for x, z, r in ((-2.75, .3, .5), (2.8, .2, .48), (-.75, .75, .42)):
        hewn((x, -.42, z), (r*1.7, .8, r*1.6), ROCK, 110, 30, 8, .05, .6, (u(-9, 9), u(-9, 9), 0), 2, 0, (), .06, False, seed=int(x*4+20))


def hanging_roots():
    """Belong to a tree that nobody has found."""
    rnd.seed(7)
    for i in range(11):
        x, l, r = -1.9+i*.38, u(2.6, 5), u(.1, .24)
        y = u(-.75, -.22)
        pts = [(x*.7, y*.5, 2.5)]
        for k in range(1, 6):
            t = k/5
            pts.append((x*(.7+.5*t)+u(-.22, .22), min(-r, y+u(-.12, .12)), 2.5-l*t))
        sweep(curve(pts, 2), list(np.interp(np.linspace(0, 1, 11), [0, .5, 1], [r, r*.7, .02])), ("croot:rooted", "crootD:rooted")[i % 2], 5)
        for k in (2, 3, 4):
            if rnd.random() < .7:
                a, s = pts[k], rnd.choice(sides2)
                sweep([a, (a[0]+s*u(.15, .35), a[1]-.05, a[2]-u(.3, .5)), (a[0]+s*u(.2, .55), a[1]-.02, a[2]-u(.7, 1.2))], [r*.45, r*.3, .015], "croot:rooted", 3)
    for i, (x, w) in enumerate([(-1.5, 1.4), (-.35, 1.5), (.75, 1.3), (1.7, 1.1)]):
        hewn((x, -.5, 2.3+u(-.06, .06)), (w, 1.0, .8), (ROCK, ROCKL)[i % 2], 130, 30, 10, .04, .5, (0, u(-9, 9), 0), 2, 0, (), .06, False, seed=i)
    S.sculpt(S.rough(S.join(*[S.ball((x, -.48, 2.62), (w, .5, .22)) for x, w in ((-1.5, .7), (-.3, .85), (.9, .65), (1.7, .5))], *[S.rod((x, -.95, 2.6), (x+.03, -1.0, 2.6-l), .15, .05) for x, l in ((-1.7, .5), (-1.1, .3), (-.3, .6), (.2, .35), (1.0, .5), (1.7, .4))], k=.2), .05, .5, 3), (-2.4, -1.2, 1.9), (2.4, 0, 3), "cmoss:moss", 420, 70)


def lake():
    """Ankle deep. The sign said bottomless, the sign was from marketing."""
    rnd.seed(12)
    n = 44
    rim = []
    for i in range(n):
        a = 2*pi*i/n
        k = 1+.06*sin(3*a+1)+.045*sin(5*a+2)
        c, s = cos(a), sin(a)
        rim.append((8.0*k*abs(c)**.8*(1 if c > 0 else -1), 5.2*k*abs(s)**.8*(1 if s > 0 else -1)))
    ring_ = lambda k, z: [(x*k, y*k, z) for x, y in rim]
    bm = bmesh.new()                                         # the bed, light at the edge and deep in the middle
    rows = [[bm.verts.new(p) for p in ring_(k, z)] for k, z in ((1.03, .4), (.9, .4), (.72, .4), (.45, .4))]
    for r, (a, b) in enumerate(zip(rows, rows[1:])):
        for i in range(n):
            f = bm.faces.new((a[i], a[(i+1) % n], b[(i+1) % n], b[i]))
            f.material_index = 0 if r == 0 else 1
    bm.faces.new(rows[-1]).material_index = 1
    emit(bm, ["clakeL:pool", "clake:pool"], 80)
    i = 0
    while i < 58:                                            # wet stones all around, no two alike
        a = 2*pi*(i+u(-.25, .25))/58
        j = int(a/(2*pi)*n) % n
        x, y = rim[j]
        r = u(.5, .85) if i % 5 else u(1.0, 1.3)
        k = 1+u(-.03, .09)
        boulder(x*k, y*k, .14, (r*2.2, r*1.8, min(1.25, r*1.1)), (ROCK, ROCKD, "cdrip:cavestone")[i % 3], 34, faces=5, chips=0, fine=14, square=.35)
        i += 1


MODELS = {"DripColumn": column, "StalagmiteGroup": group, "StalagmiteTall": tall, "CaveDripstone": dripstone, "StoneRubble": rubble, "MintMushrooms": mints, "GiantMushroom": giant, "CrystalCluster": cluster, "CrystalGiant": crystal_giant,
          "FlowstoneShelf": shelf, "CaveBoulder": big_boulder, "RockLedge": ledge, "HangingRoots": hanging_roots, "LakeWater": lake}

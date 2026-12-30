"""The edge of the graveyard: high ground with outcrops and old stones on it, like the horizon of assets/previews/Concept_Graveyard_A.png."""
import os
import sys

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bits import *

TURF, TURFD, CRAG = "gturf:turf", "gturfD:turf", "gstoneD:tomb"


def land(humps, seed, tris):
    """Soft ground out of flat lumps. Tells how high it is at a spot."""
    shape = S.rough(S.join(*[S.ball((x, y, 0), (w, d, h)) for x, y, w, d, h in humps], k=2.2), .3, 3.4, seed)
    S.sculpt(shape, (-22.5, -10.5, -.5), (22.5, 10.5, 20), TURF, tris, 110)

    def top(x, y):
        z = np.linspace(21, -.4, 160, dtype=np.float32)
        d = shape(np.column_stack([np.full(160, x), np.full(160, y), z]).astype(np.float32))
        k = np.nonzero(d < 0)[0]
        return float(z[k[0]]) if len(k) else 0.
    return top


def marker(x, y, z, w, h, turn=0, lean=0, side=0, seed=0):
    """An old gravestone far off, blank and round at the top."""
    with at((x, y, z-.5), (lean, side, turn)):
        hewn((0, 0, .3), (w*1.35, 1.7, 1.1), TOMBD, 60, 30, 0, .12, 1, chips=0, seed=seed)
        plate([(-w/2, .4), (w/2, .4)]+[(w/2*abs(cos(t))**.8*(1 if cos(t) > 0 else -1), h-w*.36+w*.36*sin(t)) for t in np.linspace(0, pi, 8)], .85, (TOMB, TOMBL)[seed % 2], (0, .42, 0), (90, 0, 0), .14, 1)


def rail(a, b, top, n):
    """Iron fence that follows the ground."""
    pts = [(a[0]+(b[0]-a[0])*i/n, a[1]+(b[1]-a[1])*i/n) for i in range(n+1)]
    P = [(x, y, top(x, y)) for x, y in pts]
    for i, (x, y, z) in enumerate(P):
        thick = .2 if i % 3 == 0 else .1
        tall = 3.3 if i % 3 == 0 else 2.7
        sweep([(x, y, z-.5), (x, y, z+tall)], thick, IRON, 5 if thick > .15 else 4, caps=False)
        lathe([(0, 0), (thick*1.9, .12), (0, .7)], IRON, (x, y, z+tall-.05), n=4)
    for h in (.7, 2.3):
        sweep([(x, y, z+h) for x, y, z in P], .1, IRON, 4)


def snag(x, y, z, h, seed, turn=0):
    """A small bare tree on the ridge."""
    g = np.random.default_rng(seed)
    with at((x, y, z-.4), (0, 0, turn)):
        line = curve([(0, 0, 0), (-.35, 0, h*.2), (.25, .1, h*.4), (.1, 0, h*.56)], 3)
        sweep(line, [h*.075*(1-.55*i/(len(line)-1)) for i in range(len(line))], "gbark:mossbark", 7)

        def out(p, d, long, r, deep):
            d = d.normalized()
            if p.z+d.z*long > h*.97:
                d.z = .05
            a, e = p+d*long*.5+Vector(g.uniform(-.1, .1, 3))*long, p+(d+Vector((0, 0, .15))).normalized()*long
            sweep([p, a, e], [r, r*.72, r*.45 if deep else .03], "gbark:mossbark", 4 if deep else 3, caps=False)
            if deep:
                for s in sides2:
                    out(e, d+Vector((s*g.uniform(.5, .9), g.uniform(-.4, .4), .2)), long*.66, r*.5, deep-1)
                out(a, d+Vector((-d.x*1.6, g.uniform(-.5, .5), .4)), long*.5, r*.4, 0)
        for p, d, k in ((line[-1], (.5, .1, 1), 1), (line[-1], (-.7, -.1, .8), 1), (line[5], (1, -.2, .5), .9), (line[4], (-1, .2, .5), .8)):
            out(Vector(p), Vector(d), h*.2*k, h*.034, 2)


def crag(x, y, z, size, seed, turn=0):
    hewn((x, y, z), size, CRAG, 190, 44, 9, .1, .55, (u(-8, 8), u(-8, 8), turn), chips=0, seed=seed)


def hill_a():
    rnd.seed(41)
    top = land([(-13.5, 2.6, 8.4, 7, 9.5), (-2, 3.2, 10.5, 6.6, 13.2), (11, 2.8, 10.6, 7, 10), (-6, -4.2, 12, 5.4, 4.2), (9.5, -4.6, 12, 5, 3.4), (-17.5, -1.5, 4.2, 6, 4.5), (17.6, -1, 4.1, 6.6, 4.6)], 3, 1500)
    for i, (x, y, w, h, turn) in enumerate(((-15, -.8, 5.4, 4.6, 12), (-10.8, .2, 4.4, 5.6, -8), (4.4, .6, 5.6, 5.4, 6), (9, -.2, 4.6, 4, -14), (17.6, .4, 4.2, 4.6, 20), (-3.4, -5.6, 4.2, 2.6, 0), (13.4, -6.4, 3.6, 2.2, 10))):
        crag(x, y, top(x, y)-.3, (w, w*.8, h), i, turn)
    for i, (x, y, w, h, t, le, si) in enumerate(((-7.2, -3.8, 2.6, 3.9, 6, -5, 4), (-2.4, -1.8, 2.9, 4.4, -4, 3, -5), (1.8, -3.9, 2.5, 3.4, 8, -4, 6), (7.4, -4, 2.8, 4, -8, 4, -3), (13.8, -2.6, 2.6, 3.7, -12, -3, 6), (-12.6, -5, 2.5, 3.3, 14, 2, -7), (4.6, 3.2, 2.7, 3.8, 0, 0, 3), (-6.4, 3, 2.7, 3.8, 0, 0, -4))):
        marker(x, y, top(x, y), w, h, t, le, si, i)
    snag(-1.6, 3.4, top(-1.6, 3.4), 20.1-top(-1.6, 3.4), 3)
    rail((8.2, 2.4), (17.4, 1.4), top, 9), rail((-18.6, -4.6), (-9.4, -7.2), top, 9)
    with plants():
        for x, y, h, n in ((-9, -5.6, 2.6, 9), (-.4, -5.4, 2.6, 9), (5, -5.6, 2.4, 8), (10.8, -5.2, 2.6, 9), (17, -4.6, 2.4, 8), (-16, -4.4, 2.6, 9), (3, 1.6, 2.3, 8), (-5.6, .6, 2.3, 8), (11.6, 1.6, 2.2, 7), (-13.6, 2.4, 2.2, 7)):
            grass(x, y, h+.5, n, 1, z=min(top(x+q, y+w) for q, w in ((0, 0), (.4, 0), (-.4, 0), (0, .4), (0, -.4)))-.4)
        for x, y in ((-4.6, -4), (9.6, -6), (-14, -6), (15.4, -4)):
            heather(x, y, 2.7, 10, 1.4, min(top(x+q, y+w) for q, w in ((0, 0), (.7, 0), (-.7, 0), (0, .7), (0, -.7)))-.3, 1.7)


def hill_b():
    rnd.seed(42)
    top = land([(-11.5, 2.8, 9.6, 6.8, 11.6), (3.4, 3, 10, 6.8, 8.2), (13.4, 2.6, 7.6, 7, 9.6), (-7, -4.4, 12, 5, 3.8), (9, -4.4, 11.6, 5.2, 3.2), (-16.6, -1.4, 4, 6, 4.2), (16.8, -1, 3.9, 6.4, 4)], 8, 1500)
    for i, (x, y, w, h, turn) in enumerate(((-16, .4, 4.8, 5.2, -10), (-7.4, .2, 5.4, 5.8, 9), (.6, -.6, 4.4, 3.8, -16), (10.2, .2, 5, 5.4, 12), (16.6, -.6, 4.4, 4, -6), (4.8, -6, 4, 2.4, 0), (-12.6, -6.2, 3.8, 2.4, 10))):
        crag(x, y, top(x, y)-.3, (w, w*.8, h), i+20, turn)
    for i, (x, y, w, h, t, le, si) in enumerate(((-11.4, -2.8, 2.8, 4.2, 6, -4, -5), (-3.6, -3.8, 2.6, 3.7, -6, 4, 5), (4.6, -2.4, 2.9, 4.2, 5, -3, -4), (13.2, -3.6, 2.6, 3.8, -10, 3, 6), (8.4, -5, 2.4, 3.1, 8, -4, -6), (-12.4, 3.2, 2.8, 4, 0, 0, 4), (13.8, 3, 2.7, 3.8, 0, 0, -3))):
        marker(x, y, top(x, y), w, h, t, le, si, i)
    snag(3.6, 3.4, top(3.6, 3.4), 16.1-top(3.6, 3.4), 9, 20)
    rail((-7.4, 3.2), (.8, 3.4), top, 8), rail((9.4, -7.4), (18.4, -4.6), top, 9)
    with plants():
        for x, y, h, n in ((-15, -4.4, 2.6, 9), (-8, -5.2, 2.6, 9), (0, -5.4, 2.6, 9), (6, -4.6, 2.4, 8), (11, -4.2, 2.4, 8), (17, -3.4, 2.4, 8), (-3, .8, 2.3, 8), (7, 1.8, 2.3, 8), (-13.8, 1.6, 2.2, 7)):
            grass(x, y, h+.5, n, 1, z=min(top(x+q, y+w) for q, w in ((0, 0), (.4, 0), (-.4, 0), (0, .4), (0, -.4)))-.4)
        for x, y in ((-6, -5), (2.4, -4.4), (14.8, -5), (-14, -5.4)):
            heather(x, y, 2.7, 10, 1.4, min(top(x+q, y+w) for q, w in ((0, 0), (.7, 0), (-.7, 0), (0, .7), (0, -.7)))-.3, 1.7)


ALL = {"GraveHillA": hill_a, "GraveHillB": hill_b}

if __name__ == "__main__":
    kit.shade = shade
    kit.run({n: fit(f, n) for n, f in ALL.items()})

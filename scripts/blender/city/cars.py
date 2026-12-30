"""What drives through the town and does not brake, after assets/previews/Concept_City_Models1.png. The front is -Y, the wheels stand on z 0."""
import os
import sys

sys.path[:0] = [os.path.dirname(os.path.abspath(__file__))]
from town import *

BLACK, GLASS = "tblack:plastic", "tglassL:ceramic"


def section(y, hw, z0, z1, r, n=3):
    """A rounded cross-section of a body."""
    out = []
    for sx, sz, a in ((1, -1, -90), (1, 1, 0), (-1, 1, 90), (-1, -1, 180)):
        out += [(p, y, q) for p, q in arcpts(r, a, a+90, n, (sx*(hw-r), (z0+r) if sz < 0 else (z1-r)))]
    return out


def tyre(x, y, r, w=.95, hub=CHROME, n=16):
    """x is the outer side of the wheel."""
    s = 1 if x > 0 else -1
    with at((x, y, r), (0, 90*s, 0)):
        lathe([(r*.82, -w), (r*.98, -w*.85), (r, -w*.2), (r*.93, 0), (r*.66, .02), (r*.6, -.1), (r*.58, -.16), (r*.42, -.14), (r*.3, .06), (0, .1)], ["rubber:rubber"]*5+[hub]*4, n=n)
        for i in range(5):
            a = rad(i*72)
            ico((r*.47*cos(a), r*.47*sin(a), -.08), .09, IRON, 0)


def side_quad(s, x, y0, y1, z0, z1, m):
    """A flat field on the left (-1) or right (1) side."""
    p = [[(x*s, y0, z0), (x*s, y1, z0)], [(x*s, y0, z1), (x*s, y1, z1)]]
    one(p if s > 0 else [r[::-1] for r in p], m)


def arch_of(s, x, y, r, m, n=8, dark_=True):
    """The dark opening above a wheel."""
    pts = [(y+r*cos(rad(a)), .5+r*.92*sin(rad(a))+r*.45) for a in np.linspace(-20, 200, n+1)]
    a = [(s*x, p, max(.9, q)) for p, q in pts]
    bm = bmesh.new()
    f = bm.faces.new([bm.verts.new(v) for v in (a if s > 0 else a[::-1])])
    emit(bm, BLACK)
    if m:
        sweep([(s*(x+.02), p, max(.9, q)) for p, q in pts], .17, m, 5, caps=False)


def bus():
    """Line 13. Everybody gets a seat, once."""
    rnd.seed(1)
    X = 4.32
    red, dark_, cream = RED, REDD, CREAM
    loft([section(y, w, z0, z1, r) for y, w, z0, z1, r in ((-14.3, 3.5, 1.7, 13, 1), (-13.95, 4.02, 1.4, 13.6, 1.3), (-13.1, X, 1.3, 13.98, 1.5), (13.6, X, 1.3, 13.98, 1.5), (14.3, 4.05, 1.4, 13.6, 1.3), (14.6, 3.6, 1.7, 13.1, 1.1))], red, 50)
    # cream bands with a step, roof ribs
    for z, h in ((8.35, .62), (3.9, .22)):
        loft([section(y, w, z, z+h, .1, 1) for y, w in ((-14.42, 3.6), (-13.98, 4.12), (-13.1, X+.1), (13.6, X+.1), (14.36, 4.12), (14.7, 3.65))], cream, 40)
    loft([section(y, w, 12.95, 13.12, .05, 1) for y, w in ((-14.42, 3.4), (-13.98, 4.08), (-13.1, X+.06), (13.6, X+.06), (14.36, 4.08), (14.7, 3.5))], cream, 40)
    for y in (-9, -3, 3, 9):
        plank(0, y, 13.96, 5.8, .24, .12, dark_)
    door = (-1.7, 2.5)
    for s in sides2:
        for y0, z0, z1, n, l in ((-12.6, 9.6, 12.3, 7, 3.72), (-11.4, 5, 7.6, 6, 3.95)):
            for i in range(n):
                a, b = y0+i*l+.2, y0+(i+1)*l-.2
                if s > 0 and z0 < 9 and b > door[0] and a < door[1]:
                    continue
                box((s*(X+.02), (a+b)/2, (z0+z1)/2), (.16, b-a+.34, z1-z0+.34), dark_, 0, seg=1)
                side_quad(s, X+.13, a, b, z0, z1, GLOW)
                plank(s*(X+.14), (a+b)/2, z1-.7, .08, b-a, .12, dark_)
                side_quad(s, X+.138, a, b, z0, z0+.5, "twarm:cloth")      # the backs of the seats
                for c in ((a*3+b)/4, (a+3*b)/4):
                    pts = [(c-.62, z0), (c+.62, z0), (c+.62, z0+.85), (c+.4, z0+1.12), (c-.4, z0+1.12), (c-.62, z0+.85)]
                    bm = bmesh.new()
                    bm.faces.new([bm.verts.new((s*(X+.142), p, q)) for p, q in (pts if s > 0 else pts[::-1])])
                    emit(bm, "tbrick:cloth")
        for y in (-9.6, 9.2):
            arch_of(s, X+.05, y, 2.15, dark_)
            tyre(s*(X+.18), y, 1.75, 1.2, "tred:coat")
        box((s*(X+.02), 0, 2.1), (.12, 14, .16), dark_, 0, seg=1)
        # mirrors
        bar((s*3.9, -13.9, 7.6), (s*4.45, -14.5, 7.4), .12, IRON), box((s*4.36, -14.5, 6.7), (.3, .3, 1.3), BLACK, .08, seg=1)
    # folding doors
    ym = sum(door)/2
    box((X+.02, ym, 4.6), (.2, 4.4, 6.8), BLACK, .06, seg=1)
    for k in sides2:
        for j in sides2:
            side_quad(1, X+.14, ym+k*1.06+j*.5-.38, ym+k*1.06+j*.5+.38, 2.2, 7.4, GLOW if j > 0 else "tcurtain:ceramic")
    plank(X+.16, ym, 4.7, .12, .2, 6.4, IRONL)
    # the face: two decks of windows, blind, radiator between round wings
    F = -14.3
    for x0, x1, z0, z1, m in ((-3.05, -.15, 9.7, 12.2, GLOW), (.15, 3.05, 9.7, 12.2, GLOW), (-3.05, -.15, 5, 7.6, GLOW), (.15, 3.05, 5, 7.6, GLOW)):
        box(((x0+x1)/2, F, (z0+z1)/2), (x1-x0+.4, .24, z1-z0+.4), dark_, .05, seg=1)
        quad(x0, x1, z0, z1, F-.14, m)
    bar((-1.6, F-.2, 5), (-1.1, F-.2, 6.9), .09, IRON), bar((1.6, F-.2, 5), (1.1, F-.2, 6.9), .09, IRON)
    with at((0, F, 0)):
        box((0, 0, 9.0), (4.8, .4, .95), BLACK, .06, seg=1)
        plate([(-1.3, 0), (1.3, 0), (1.3, 1.9)]+arcpts(1.3, 0, 180, 6, (0, 1.9))[1:-1]+[(-1.3, 1.9)], .7, CHROME, (0, .1, 1.5), (90, 0, 0), .14, 1)
        plate([(-1.02, 0), (1.02, 0), (1.02, 1.7)]+arcpts(1.02, 0, 180, 6, (0, 1.7))[1:-1]+[(-1.02, 1.7)], .06, BLACK, (0, -.59, 1.7), (90, 0, 0), 0)
        for i in range(7):
            plank(-.84+i*.28, -.68, 2.85, .1, .1, 2.4-.5*abs(i-3)/3, CHROME)
        for s in sides2:
            with at((s*2.55, -.12, 3.05), (90, 0, 0)):
                lathe([(.78, 0), (.78, .4), (.66, .5)], CHROME, n=14), lathe([(0, .52), (.66, .46)], GLOW, n=14)
            box((s*2.75, -.1, 1.75), (1.4, .3, .4), "tamber:plastic" if 0 else "tcream:plastic", .08, seg=1)
        box((0, -.32, 1.15), (7.4, .5, .55), CHROME, .16, seg=1)
    # the back
    B = 14.6
    with at((0, B, 0), (0, 0, 180)):
        for x0, x1, z0, z1 in ((-2.6, 2.6, 9.7, 12), (-2.6, 2.6, 5, 7.4)):
            box(((x0+x1)/2, .02, (z0+z1)/2), (x1-x0+.4, .24, z1-z0+.4), dark_, .05, seg=1), quad(x0, x1, z0, z1, -.12, GLOW)
            plank(0, -.12, (z0+z1)/2, .2, .1, z1-z0, dark_)
        for s in sides2:
            quad(s*2.9-.35, s*2.9+.35, 2.5, 3.5, -.04, "g_red")
        box((0, -.1, 1.3), (7, .4, .5), CHROME, .12, seg=1)
        for i in range(4):
            plank(0, -.03, 2.3+i*.35, 3, .1, .16, dark_)
    box((0, 0, 1.2), (6.6, 26, .9), BLACK, 0, seg=1)


def glass_house(y0, y1, z0, z1, hw0, hw1, f, b, m, r=.8):
    """The upper half of a car: narrower at the top, with windows on all four sides."""
    ring4 = lambda hw, a, c, z, q: [(x, y, z) for x, y in [p for sx, sy, t in ((1, -1, -90), (1, 1, 0), (-1, 1, 90), (-1, -1, 180)) for p in arcpts(q, t, t+90, 2, (sx*(hw-q), (a+q) if sy < 0 else (c-q)))]]
    loft([ring4(hw0, y0, y1, z0, r), ring4(hw1+.06, y0+f*.94, y1-b*.94, z1-.3, r), ring4(hw1-.3, y0+f+.35, y1-b-.35, z1, r)], m, 46)


def taxi():
    """Pay at the end. There has never been an end."""
    rnd.seed(2)
    Y, D_ = "ttaxi:coat", "tgold:coat"
    loft([section(y, w, z0, z1, r) for y, w, z0, z1, r in ((-7, 2.3, 1.4, 3.3, .6), (-6.7, 2.75, 1.15, 3.75, .75), (-5.4, 2.98, 1.05, 4, .85), (-2.9, 3.08, 1, 4.15, .7), (-1, 3.12, 1, 4.2, .6), (4.3, 3.12, 1, 4.2, .6), (6.3, 2.95, 1.05, 3.95, .8), (7, 2.4, 1.3, 3.5, .8))], Y, 46)
    y0, y1, z0, z1, h0, h1, f, b = -3, 5, 4.05, 6.2, 2.72, 2.35, 1.2, .9
    glass_house(y0, y1, z0, z1, h0, h1, f, b, Y)
    side = lambda s, y, z: (s*(h0+(h1-h0)*(z-z0)/(z1-.3-z0)+.05), y, z)
    for s in sides2:
        for a0, a1, b0, b1 in ((-1.75, .25, -.95, .3), (.6, 2.35, .65, 2.2), (2.7, 3.95, 2.55, 3.35)):
            p = [side(s, a0, 4.3), side(s, a1, 4.3), side(s, b1, 5.65), side(s, b0, 5.65)]
            one([[p[0], p[1]], [p[3], p[2]]] if s > 0 else [[p[1], p[0]], [p[2], p[3]]], GLASS)
            sweep([Vector(v)+Vector((s*.02, 0, 0)) for v in p]+[p[0]], .06, CHROME, 4, caps=False)
    for sy, yy0, yy1 in ((-1, y0, y0+f), (1, y1, y1-b)):
        lean = lambda z: yy0+(yy1-yy0)*(z-z0)/(z1-.3-z0)+sy*.08
        p = [(-2.05, lean(4.25), 4.25), (2.05, lean(4.25), 4.25), (1.72, lean(5.65), 5.65), (-1.72, lean(5.65), 5.65)]
        one([[p[0], p[1]], [p[3], p[2]]] if sy < 0 else [[p[1], p[0]], [p[2], p[3]]], GLASS)
        sweep(p+[p[0]], .07, CHROME, 4, caps=False)
    # wings over the wheels, running boards
    for s in sides2:
        for y, w0, w1 in ((-4.75, -1.9, 2.3), (4.35, -1.75, 1.75)):
            pts = [(s*3.05, y+1.62*cos(rad(a)), 1.32+1.62*sin(rad(a))) for a in range(-15, 196, 30)]
            sweep(pts, [.12, .2, .24, .26, .26, .24, .2, .12], Y, 6, angle=80)
            tyre(s*3.42, y, 1.32, .85, n=14)
            arch_of(s, 3.16, y, 1.5, None)
        box((s*3.0, -.2, 1.05), (.5, 5.4, .24), CHROME, .06, seg=1)
        for i in range(17):                                  # chequered band
            side_quad(s, 3.15, -2.9+i*.46, -2.9+(i+1)*.46, 3.0+(i % 2)*.3, 3.3+(i % 2)*.3, "tblack:ceramic")
        for y in (.4, 2.4):
            plank(s*3.12, y, 2.3, .05, .06, 2, D_), plank(s*3.18, y+.45, 3.68, .12, .5, .12, CHROME)
        with at((s*2.1, -6.75, 3), (90, 0, 0)):
            lathe([(.68, -.5), (.72, .22), (.58, .34)], CHROME, n=12), lathe([(0, .4), (.58, .31)], GLOW, n=12)
        quad_back(s*1.95-.25, s*1.95+.25, 2.2, 3, 7.06, "g_red")
        bar((s*2.9, -1.9, 4.2), (s*3.2, -2, 4.6), .08, CHROME), box((s*3.24, -2, 4.7), (.36, .16, .5), CHROME, .05, seg=1)
    # radiator, bumpers, sign on the roof
    plate([(-.95, 0), (.95, 0), (1.05, 1.6), (.65, 2.1), (-.65, 2.1), (-1.05, 1.6)], .5, CHROME, (0, -6.75, 1.55), (90, 0, 0), .12, 1)
    quad(-.78, .78, 1.75, 3.2, -7.27, BLACK)
    for i in range(6):
        plank(-.6+i*.24, -7.29, 2.45, .09, .08, 1.45, CHROME)
    for y in (-7.35, 7.25):
        box((0, y, 1.25), (5.3, .4, .5), CHROME, .14, seg=1), box((0, y+(.4 if y < 0 else -.3), 1.25), (3, .7, .3), IRON, 0, seg=1)
    sweep([(0, -6.9, 3.6), (0, -5.4, 4.02), (0, -3, 4.18)], .1, CHROME, 5)
    box((0, .3, 6.25), (2.4, 1, .3), IRON, .06, seg=1), box((0, .3, 6.5), (2.1, .8, .5), GLOW, .1, seg=1)
    box((0, 0, 1.1), (4.6, 12, .6), BLACK, 0, seg=1)


def quad_back(x0, x1, z0, z1, y, m):
    one([[(x1, y, z0), (x0, y, z0)], [(x1, y, z1), (x0, y, z1)]], m)


def van():
    """Delivers in one to nine working years."""
    rnd.seed(3)
    V, G = "tvan:coat", "tironL:plastic"
    side = [(-8.05, 1.5), (-8.2, 2.6), (-8.05, 3.8), (-7.5, 4.45), (-6, 5.05), (-4, 7.65), (-3.3, 8.1), (-1.8, 8.4), (7.2, 8.4), (7.9, 8), (8.25, 4), (8.2, 1.4)]
    half = lambda z: 3.55-max(0, z-4)*.09
    c = (0, 4.4)
    def lane(s, k, inset):
        return [(s*(half(z)-k), c[0]+(y-c[0])*(1-inset/8), c[1]+(z-c[1])*(1-inset/3.6)) for y, z in side]
    loft([lane(-1, 0, .3), lane(-1, .28, 0), lane(1, .28, 0), lane(1, 0, .3)], V, 56)
    for s in sides2:
        x = lambda z: s*(half(z)+.03)
        def field(pts, m, out=0.):
            a = [(x(z)+s*out, y, z) for y, z in pts]
            bm = bmesh.new()
            bm.faces.new([bm.verts.new(v) for v in (a if s > 0 else a[::-1])])
            emit(bm, m)
        field([(-5, 4.9), (-1.65, 4.9), (-1.65, 7.3), (-3.3, 7.3)], GLASS)
        for pts in ([(-1.35, 1.6), (-1.35, 7.7)], [(-5.1, 4.45), (-5.1, 1.6)], [(3, 1.6), (3, 7.8)], [(-1.35, 7.7), (3, 7.8)], [(-1.35, 3), (7.7, 3)], [(-1.35, 5.3), (7.8, 5.3)], [(7.4, 3), (7.4, 7.6)]):
            (a, p), (b, q) = pts
            sweep([(x(p)+s*.0, a, p), (x(q)+s*.0, b, q)], .05, "tvanD:coat", 4, caps=False)
        for y in (-2, 2.4):
            plank(s*3.62, y, 4.15, .14, .7, .2, BLACK)
        box((s*3.5, .6, 1.75), (.22, 12.6, .62), G, .06, seg=1)
        for y in (-5.4, 4.9):
            arch_of(s, 3.58, y, 1.72, G)
            tyre(s*3.66, y, 1.42, .95, "tironL:shiny", 14)
        box((s*3.62, -3.9, 5.05), (.6, .3, .95), BLACK, .1, seg=1)
        quad(s*2.62-.62, s*2.62+.62, 2.75, 3.55, -8.23, GLOW)
        plank(s*2.62, -8.12, 3.15, 1.5, .16, 1, CHROME)
        plank(s*2.75, 8.2, 3.6, .55, .16, 1.7, IRON), quad_back(s*2.75-.2, s*2.75+.2, 3, 4.3, 8.3, "g_red")
        quad_back(s*1.5-1.05, s*1.5+1.05, 5, 7.2, 8.2, GLASS)
    p = [(-3.05, -5.83, 5.27), (3.05, -5.83, 5.27), (2.7, -4.15, 7.45), (-2.7, -4.15, 7.45)]
    n = Vector((0, -.83, .55))*.07
    one([[Vector(p[0])+n, Vector(p[1])+n], [Vector(p[3])+n, Vector(p[2])+n]], GLASS)
    sweep([Vector(v)+n for v in p+[p[0]]], .08, BLACK, 4, caps=False)
    for s in sides2:
        bar(Vector((s*1.6, -5.9, 5.18))+n, Vector((s*.4, -5, 6.35))+n, .08, BLACK)
    box((0, -8.12, 3.15), (3.4, .24, .95), BLACK, .06, seg=1)
    for i in range(3):
        plank(0, -8.26, 2.85+i*.3, 3.2, .08, .1, CHROME)
    box((0, -8.05, 1.75), (6.9, .8, 1), G, .2, seg=1), box((0, 8.1, 1.6), (6.7, .5, .7), G, .14, seg=1)
    quad(-.8, .8, 1.5, 2, -8.47, "tcream:ceramic")
    sweep([(-.02, -7.5, 4.46), (-.02, -6.05, 5.04)], .05, "tvanD:coat", 4)
    plank(0, 8.22, 4.6, .1, .06, 6, "tvanD:coat"), plank(.5, 8.26, 4.2, .5, .16, .2, BLACK)
    box((0, 0, 1.4), (5.8, 14.4, .8), BLACK, 0, seg=1)


MODELS = {"CityBus": bus, "CityTaxi": taxi, "CityVan": van}

if __name__ == "__main__":
    run(MODELS)

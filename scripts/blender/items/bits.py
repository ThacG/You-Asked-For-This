"""Pieces that several of the later items share: prize ribbons, prints on balls, leaves, ropes."""
from base import *

GOLD, GOLDD, STEEL, DARK = "vgold:gilt", "vgoldD:gilt", "vsteel:satin", "viron:satin"


def sp(c, r, az, el):
    """A point on a ball. az 0 is the front and grows to the right, el is the height in degrees."""
    r = (r, r, r) if isinstance(r, (int, float)) else r
    return (c[0]+r[0]*cos(rad(el))*sin(rad(az)), c[1]-r[1]*cos(rad(el))*cos(rad(az)), c[2]+r[2]*sin(rad(el)))


def onto(c, r, az, el, spin=0):
    """Stand on a ball: Z points away from it, Y up along its skin."""
    return at(sp(c, r, az, el), (90-el, 0, az))


def sphere(r, cz, lo=-88, hi=88, n=12):
    """Profile of a ball for lathe, from bottom to top."""
    return [(r*cos(rad(lo+(hi-lo)*i/n)), cz+r*sin(rad(lo+(hi-lo)*i/n))) for i in range(n+1)]


def rosette(r, m, n=14, tails=1):
    """Prize ribbon lying in XY, facing up."""
    for s in (-1, 1):
        P([(s*.05*r, -.3*r), (s*.5*r, -.45*r), (s*.78*r, -2.0*r*tails), (s*.5*r, -1.8*r*tails), (s*.22*r, -2.1*r*tails)][::s], .12*r, m+":cloth", b=0)
    P(star(n, r, r*.86), .2*r, m+":cloth", (0, 0, .06*r), b=.05*r)
    P(star(n, r*.74, r*.62, 97), .12*r, m+":cloth", (0, 0, .24*r), b=0)
    lathe([(.5*r, .3*r), (.5*r, .42*r), (.42*r, .48*r), (.36*r, .44*r), (0, .44*r)], GOLD, n=14)


def leaf(l, w, m, bend=.1, thick=.012, n=4):
    """Leaf along +X, lying in XY and hanging down at its tip."""
    rows = []
    for i in range(n+1):
        t = i/n
        q = max(.04, sin(pi*min(1, t*.92+.08))**.8)*w
        rows.append([(l*t, k*q, -bend*t*t-abs(k)*q*.25+.02) for k in (-1, 0, 1)])
    sheet(rows, m, thick, 50)


def oval(a, b, n=12, z=0, c=(0, 0)):
    return [(c[0]+a*cos(2*pi*i/n), c[1]+b*sin(2*pi*i/n), z) for i in range(n)]


def link(c, a, b, r, m, rot=(0, 0, 0), n=10, k=5):
    with at(c, rot):
        W(oval(a, b, n), r, m, k, closed=True)


def strokes(pts, r, m, h=.012, z=0, y=None, n=1):
    """A drawn line, lying in XY or, with y, standing and facing the front."""
    for a, b_ in zip(pts, pts[1:]):
        if y is None:
            P(limb(a, b_, r, r, n), h, m, (0, 0, z), b=0)
        else:
            F(limb(a, b_, r, r, n), h, m, (0, y, 0), 0)


def wound(c, r, z, m, k=.03, turns=2, n=12):
    for i in range(turns):
        T((c[0], c[1], z+i*k*1.7), r, k, m, n=n, k=5)


def spring(c, r, h, turns, k, m, n=8):
    W([(c[0]+r*cos(2*pi*i/n), c[1]+r*sin(2*pi*i/n), c[2]+h*i/(n*turns)) for i in range(n*turns+1)], k, m, 4)


def stick(shape, x, z, y=-9):
    """Where the front of a sculpted form is at x, z."""
    p = S.touch(shape, (x, y, z), (0, 1, 0), 18)
    return p or (x, 0, z)

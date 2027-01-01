"""Pieces that several of the later items share: prize ribbons, prints on balls, leaves, ropes."""
from base import *

GOLD, GOLDD, STEEL, DARK = "vgold:gilt", "vgoldD:gilt", "vsteel:satin", "viron:satin"
BRASS = "vbrassY:gilt"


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


def gem(c, r, h, rot=(0, 0, 0), ms="vice:gloss", n=6, tip=.3, foot=.8, squash=.9):
    """A crystal with a pointed end that grows along Z. ms: one colour or several, which take turns around it."""
    ms = [ms] if isinstance(ms, str) else ms
    bm = bmesh.new()
    a = [(r*cos(2*pi*i/n+.3), r*squash*sin(2*pi*i/n+.3)) for i in range(n)]
    rows = [[bm.verts.new((x*foot, y*foot, 0)) for x, y in a], [bm.verts.new((x, y, h*(1-tip)*(1+.12*sin(i*2.1)))) for i, (x, y) in enumerate(a)], [bm.verts.new((x*.22+.12*r, y*.22, h*(1+.02*(i % 2)))) for i, (x, y) in enumerate(a)]]
    for k, (p, q) in enumerate(zip(rows, rows[1:])):
        for i in range(n):
            bm.faces.new((p[i], p[(i+1) % n], q[(i+1) % n], q[i])).material_index = (i+k) % len(ms)
    bm.faces.new(rows[2]), bm.faces.new(rows[0][::-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    with at(c, rot):
        emit(bm, ms, 1)


def label(w, h, stamp="vred", worn=.012, thick=.016, m="vcream:paper"):
    """A delivery label lying in XY: a torn rim, two lines for nobody's name and a stamp."""
    pts = []
    for (x0, y0), (x1, y1) in zip([(-w/2, -h/2), (w/2, -h/2), (w/2, h/2), (-w/2, h/2)], [(w/2, -h/2), (w/2, h/2), (-w/2, h/2), (-w/2, -h/2)]):
        k = 5 if abs(x1-x0) > abs(y1-y0) else 3
        pts += [(x0+(x1-x0)*i/k+worn*sin(i*4.1+y0*9), y0+(y1-y0)*i/k+worn*sin(i*5.3+x0*7)) for i in range(k)]
    P(pts, thick, m, b=0)
    for i in range(2):
        P(rect(w*.38, h*.05, -w*.22, h*(.12-.2*i)), .004, "vtan", (0, 0, thick-.001), b=0)
    if stamp:
        P([((1+.08*(i % 2))*h*.24*cos(2*pi*i/14), (1+.08*(i % 2))*h*.24*sin(2*pi*i/14)) for i in range(14)], .02, stamp+":gloss", (w*.28, h*.08, thick-.002), b=.004)
        P(rect(h*.2, h*.14), .006, "vcrimson", (w*.28, h*.08, thick+.017), b=0)


def tag(w, h, m="vtan:paper"):
    """A parcel tag hanging from the origin down, in XZ, facing the front."""
    F([(-w*.25, 0), (w*.25, 0), (w/2, -h*.18), (w*.47, -h*.6), (w/2, -h), (-w*.46, -h*.98), (-w/2, -h*.18)], .03, m, (0, .015, .06), .006)
    T((0, -.018, 0), w*.1, w*.035, "vterra:satin", UP, 10, 4), P(disc(w*.075, 8), .004, "vink", (0, -.016, 0), UP, b=0)


def bow(c, r, m, tails=True, w=.1):
    """A ribbon bow: two loops, a knot and two tails, lying on what is under it."""
    with at(c):
        for s in (-1, 1):
            loop = curve([(0, 0, .06*r), (s*.45*r, 0, .42*r), (s*.95*r, 0, .62*r), (s*1.12*r, 0, .36*r), (s*.8*r, 0, .1*r), (s*.3*r, 0, .02*r), (0, 0, .06*r)], 3)
            W(loop, w, m, section=[(-1, -.09), (1, -.09), (1, .09), (-1, .09)], angle=35)
            if tails:
                sheet([[(s*(.05+.62*t)*r-w*.5*(1 if s > 0 else -1)*0, -(.1+.55*t)*r-w*.8, (.1-.12*t-.02*sin(t*6))*r+.02), (s*(.05+.62*t)*r+s*w*.7, -(.1+.55*t)*r+w*.5, (.1-.12*t-.02*sin(t*6))*r+.02)] for t in (0, .33, .66, 1)], m, .016)
        ico((0, 0, .12*r), (.17*r, .19*r, .15*r), m, 2)


def chunk(size, ms, cells=(4, 3, 3), wild=.05, power=9, z0=0, window=None, inner="vink", seed=1):
    """A block of broken ice or stone out of flat facets. window (w, h, middle height, depth) leaves a niche open in its front."""
    X, Y, Z = (v/2 for v in size)
    def put(x, y, z):                                                                # -1 to 1 in each direction
        k = (abs(x)**power+abs(y)**power+abs(z)**power)**(1/power)
        v = Vector((x/k*X, y/k*Y, z/k*Z))
        q = Vector((x*2.3+seed, y*2.1, z*1.9))
        d = Vector([noise.noise(q*1.7+Vector((7*i, 0, 0))) for i in range(3)])*wild
        v += d
        return (v.x, v.y, max(0, v.z+Z)+z0)
    bm = bmesh.new()
    known = {}
    def vert(*c):
        c = tuple(round(v, 4) for v in c)
        if c not in known:
            known[c] = bm.verts.new(put(*c))
        return known[c]
    for ax in range(3):
        a, b_ = [i for i in range(3) if i != ax]
        for s in (-1, 1):
            for i in range(cells[a]):
                for j in range(cells[b_]):
                    vs, mid = [], [0, 0, 0]
                    for p, q in ((i, j), (i+1, j), (i+1, j+1), (i, j+1)):
                        c = [0, 0, 0]
                        c[ax], c[a], c[b_] = s, 2*p/cells[a]-1, 2*q/cells[b_]-1
                        vs.append(c)
                        mid = [m+v/4 for m, v in zip(mid, c)]
                    if window and ax == 1 and s < 0 and abs(mid[0]*X) < window[0]/2 and abs(mid[2]*Z+Z+z0-window[2]) < window[1]/2:
                        continue
                    vs = [vert(*c) for c in vs]
                    for t in ((0, 1, 2), (0, 2, 3)) if (i+j) % 2 else ((0, 1, 3), (1, 2, 3)):
                        bm.faces.new([vs[k] for k in t]).material_index = int(abs(noise.noise(Vector((i*1.3+ax*5+s, j*1.7, t[1]+seed))))*7) % len(ms)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if sum(f.normal.dot(f.calc_center_median()-Vector((0, 0, Z+z0)))*f.calc_area() for f in bm.faces) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    emit(bm, ms, 1)
    if window:
        w, h, mz, d = window
        bm = bmesh.new()
        ring_ = lambda k, y: [bm.verts.new((x*w/2*k, y, mz+z*h/2*k)) for x, z in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        rows = [ring_(1.12, -Y+.12), ring_(1.05, -Y+d*.6), ring_(.9, -Y+d)]
        for p, q in zip(rows, rows[1:]):
            for i in range(4):
                bm.faces.new((p[i], p[(i+1) % 4], q[(i+1) % 4], q[i]))
        bm.faces.new(rows[-1])
        bm.normal_update()
        if sum(f.normal.y for f in bm.faces) > 0:
            bmesh.ops.reverse_faces(bm, faces=bm.faces)
        emit(bm, inner, 20)


def screw(p, r=.05, rot=UP, m="vsteel:bare"):
    with at(p, rot):
        lathe([(r, 0), (r, .012), (r*.6, .03), (0, .034)], m, n=9)
        for s in (0, 90):
            P(rect(r*1.2, r*.28), .006, "vink", (0, 0, .031), (0, 0, s+20), b=0)

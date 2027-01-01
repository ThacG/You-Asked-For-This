"""What the models for side jobs, locks, tools and trophies share: prints, screws, hazard stripes, ducks and the plinth of every trophy.

Everything else comes from the kit of the items. Studs, Z up, front -Y. Hand tools point away from whoever holds them, to +Y."""
import os
import sys

sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [here, *(os.path.join(here, f) for f in ("../items", "../boss_desk", "../../materials"))]
import numpy as np  # noqa: F401,E402
import depthpaint  # noqa: F401,E402
from bits import *  # noqa: F403,E402
from bits import rad, sin, cos, pi  # noqa: E402,F401

YEL, INK, IRON, IRONL, STEEL, STEELD = "xyel:chipped", "vink:satin", "xiron:chipped", "xironL:chipped", "vsteel:bare", "vsteelD:bare"
RED, IVO, JADE, BLUE, BRASS, BRASSD = "xred:chipped", "xivory:chipped", "xjade:chipped", "xblue:chipped", "vbrassY:gilt", "vbrassD:gilt"
PAPER, WHITE, WOOD, RUB = "xpaper:paper", "vwhite:gloss", "xwood:timber", "xrub:rubber"
AWAY = (0, 0, 180)


def FR(x, z, w, h, back, deep, m, r=.1, b=.03, seg=2, rot=0):
    """A box with round corners as seen from the front: x, z its middle, its back at y=back."""
    with at((x, back, z), UP):
        with at(rot=(0, 0, rot)):
            emit(rbox_bm((w, h, deep), r, b, seg, 1), m)


def pr(pts, m, x=0, z=0, y=0, s=1, rot=0):
    """A print on a front: an outline without thickness that looks to the front."""
    a = sum(pts[i][0]*pts[(i+1) % len(pts)][1]-pts[(i+1) % len(pts)][0]*pts[i][1] for i in range(len(pts)))
    pts = pts if a > 0 else pts[::-1]
    with at((x, y, z), UP, s):
        with at(rot=(0, 0, rot)):
            bm = bmesh.new()
            bm.faces.new([bm.verts.new((*p, 0)) for p in pts])
            emit(bm, m, 1)


def ring_pr(r0, r1, m, x=0, z=0, y=0, n=20):
    with at((x, y, z), UP):
        lathe([(r0, 0), (r1, 0)], m, n=n)


def line(a, b, r, m, y=0):
    """One stroke with round ends, seen from the front."""
    pr(limb(a, b, r, r, 2), m, y=y)


def scrib(pts, r, m, y=0, caps=False):
    """A drawn line as one flat ribbon."""
    P_ = [Vector(p) for p in pts]
    L, R_ = [], []
    for i, p in enumerate(P_):
        t = (P_[min(i+1, len(P_)-1)]-P_[max(i-1, 0)]).normalized()
        q = Vector((-t.y, t.x))*r
        L.append(p+q), R_.append(p-q)
    with at((0, y, 0), UP):
        bm = bmesh.new()
        a, b_ = [bm.verts.new((*p, 0)) for p in L], [bm.verts.new((*p, 0)) for p in R_]
        for i in range(len(a)-1):
            bm.faces.new((b_[i], b_[i+1], a[i+1], a[i]))
        emit(bm, m, 1)


def lines(x, z, w, n, step, m="vink", y=0, t=.012, rot=0):
    for i in range(n):
        pr(rect(w*(1 if i < n-1 else .8), t*2), m, x-(0 if i < n-1 else w*.1), z-i*step, y, rot=rot)


def hazard(x0, x1, z0, z1, y, n, m="vink", lean=1):
    """Dark stripes over something yellow, cut off where the band ends."""
    h, w = z1-z0, (x1-x0)/n
    for i in range(-int(h/w)-1, n):
        a = x0+i*w+w*.25
        pts = [(a, z0), (a+w*.5, z0), (a+w*.5+h*lean, z1), (a+h*lean, z1)]
        out = []
        for (px, pz), (qx, qz) in zip(pts, pts[1:]+pts[:1]):           # clip to x0..x1
            out.append((px, pz))
            for lim in sorted((x0, x1), key=lambda v: abs(v-px)):
                if (px-lim)*(qx-lim) < 0:
                    out.append((lim, pz+(qz-pz)*(lim-px)/(qx-px)))
        out = [(min(x1, max(x0, a_)), b_) for a_, b_ in out if x0-1e-6 <= a_ <= x1+1e-6]
        if len(out) > 2:
            pr(out, m, y=y)


def nut(x, z, y, r=.05, m=STEELD, rot=UP, n=7):
    """A round screw head that looks to the front."""
    with at((x, y, z), rot):
        lathe([(r, 0), (r*.85, r*.45), (0, r*.6)], m, n=n)


def nuts(xs, zs, y, r=.05, m=STEELD, n=7):
    for x in xs:
        for z in zs:
            nut(x, z, y, r, m, n=n)


STAR = star(5, 1, .46)
CHECK = [(-.9, .05), (-.55, .4), (-.2, .05), (.6, .9), (.95, .55), (-.2, -.65)]
CROSS = [(.25, 0), (.8, .55), (.55, .8), (0, .25), (-.55, .8), (-.8, .55), (-.25, 0), (-.8, -.55), (-.55, -.8), (0, -.25), (.55, -.8), (.8, -.55)]
BOLT = [(.25, 1), (-.55, -.12), (-.05, -.12), (-.25, -1), (.55, .2), (.06, .2)]
ARROW = [(-.3, 1), (.3, 1), (.3, 0), (.75, 0), (0, -1), (-.75, 0), (-.3, 0)]
TRI = [(-.1, .98), (.1, .98), (1.02, -.62), (.92, -.8), (-.92, -.8), (-1.02, -.62)]
MOON = [(.62*cos(rad(a))+.0, .0+.95*sin(rad(a))) for a in ()] + arcpts(1, 60, 300, 12)+arcpts(.8, 285, 75, 9, (.42, 0))
WRENCH = [(-.2, -.55), (-.2, .45), (-.48, .62), (-.48, 1.05), (-.2, 1.2), (-.2, .85), (0, .74), (.2, .85), (.2, 1.2), (.48, 1.05), (.48, .62), (.2, .45), (.2, -.55), (.48, -.72), (.48, -1.15), (.2, -1.3), (.2, -.95), (0, -.84), (-.2, -.95), (-.2, -1.3), (-.48, -1.15), (-.48, -.72)]


def sun_pr(x, z, y, s, m="xsun", rays=8):
    pr(disc(.5, 12), m, x, z, y, s)
    for k in range(rays):
        a = 360*k/rays
        pr([(.64, -.13), (1, 0), (.64, .13)], m, x, z, y, s, a)


def paw(x, z, y, s, m="vdark"):
    pr([(0, -.62), (.3, -.72), (.58, -.6), (.6, -.3), (.34, .02), (0, .14), (-.34, .02), (-.6, -.3), (-.58, -.6), (-.3, -.72)], m, x, z, y, s)
    for px, pz, a, r in ((-.68, .16, 24, .2), (-.27, .56, 8, .22), (.27, .56, -8, .22), (.68, .16, -24, .2)):
        pr([(r*.85*cos(2*pi*k/8), r*1.3*sin(2*pi*k/8)) for k in range(8)], m, x+px*s, z+pz*s, y, s, a)


def ico_warn(x, z, y, s, sign="bang", edge="vink", fill="xyel", thick=.03, ink="vink"):
    """A warning triangle with a sign, a shape one knows without its colour."""
    F([(a*s, b_*s) for a, b_ in TRI], thick, edge+":gloss", (x, y, z), thick*.3)
    pr([(a*.8, b_*.8-.02) for a, b_ in TRI], fill, x, z, y-thick-.004, s)
    if sign == "bang":
        pr([(-.11, .5), (.11, .5), (.07, -.16), (-.07, -.16)], ink, x, z, y-thick-.009, s)
        pr(disc(.11, 8), ink, x, z-.4*s, y-thick-.009, s)
    else:
        pr([(a*.5, b_*.52-.08) for a, b_ in BOLT], ink, x, z, y-thick-.009, s)


def vents(x, z, w, n, step, y, h=.05, m="vink"):
    for i in range(n):
        pr(limb((-w/2, 0), (w/2, 0), h, h, 2), m, x, z-i*step, y)


def pole(c, r, h, m, n=10, rot=(0, 0, 0)):
    """A plain upright tube, open at both ends: for what ends inside something else."""
    lathe([(r, 0), (r, h)], m, c, rot, n)


def duck_form(c, r, head, hr, tail=.9, up=.55, look=0, k=.3, tip=None):
    """Body, neck and tail of a rubber duck that looks to -Y. r: radii of the body. head: middle of its head."""
    x, y, z = c
    parts = [S.ball(c, r), S.ball(head, (hr, hr, hr*.96)), S.rod((x, y-r[1]*.35, z+r[2]*.3), head, hr*.8, hr*.7)]
    end = tip or (x, y+r[1]*1.05, z+r[2]*up)
    parts.append(S.rod((x, y+r[1]*.55, z+r[2]*.15), end, r[2]*.5, r[2]*.12))
    return S.join(*parts, k=k*r[2])


def bill(c, s, m="xbeak:gloss", open_=18, rot=(0, 0, 0), wide=1, flat=.34, n=8):
    """Upper and lower half of a duck's bill that looks to -Y."""
    with at(c, rot, s):
        for up_, mm in ((1, m), (-1, m)):
            rows = []
            for t, w, h in ((.25, .34, .34), (-.25, .4, .3), (-.7, .5, .17), (-1.0, .42, .11), (-1.14, .2, .05)):
                l = t if up_ > 0 else t*.86+.02
                rows.append([(w*wide*cos(rad(a)), l, up_*h*flat/.34*sin(rad(a))) for a in [180*i/n for i in range(n+1)]])
            with at(rot=(-open_*.35 if up_ > 0 else open_, 0, 0)):
                loft(rows if up_ < 0 else [r_[::-1] for r_ in rows], mm, 50)


def eye(p, r, out, white=None):
    """A round dark eye with a glint. out: the way it looks."""
    q = Vector(out).normalized()
    if white:
        ball(p, r*1.5, white, n=8)
        p = tuple(Vector(p)+q*r*.85)
    ball(p, r, "vink:gloss", n=8)
    g = Vector(p)+q*r*.8+Vector((r*.25, 0, r*.45))
    ico(tuple(g), r*.32, "vwhite:gloss", 1)


def plinth(r=.4, h=.24):
    """The brass base of every trophy, with a blank plaque. Gives back how high its top is."""
    lathe([(r, 0), (r, h*.3), (r*.93, h*.42), (r*.8, h*.44), (r*.77, h*.92), (r*.72, h), (0, h)], [BRASSD, BRASSD, BRASS, BRASSD, BRASS, BRASSD], n=18)
    FR(0, h*.69, r*.84, h*.36, -r*.74, r*.1, "xplate:gilt", .02, .008, 1)
    for s in (-1, 1):
        nut(s*r*.33, h*.69, -r*.84, .012, BRASSD, n=5)
    return h


TOP = (-90, 0, 0)            # inside at(rot=TOP) everything made for a front lies on its back and looks up: x stays, z becomes y, height is -y


def slab(pts, w, m, x=0, b=.02, seg=1):
    """An outline in YZ as thick as w across x, with x its middle."""
    with at((x-w/2, 0, 0), SIDE):
        P(pts, w, m, b=b, seg=seg)


def skin(shape, pts, m, lift=.006, side=0, rings=2):
    """A print on a sculpted form, put on from the front. side -1 or 1: from that side of x, then pts are (y, z). side 2: from above, pts are (x, y)."""
    way = {0: (0, 1, 0), 1: (-1, 0, 0), -1: (1, 0, 0), 2: (0, 0, -1)}[side]
    def put(a, b_):
        at_ = {0: (a, -5, b_), 1: (5, a, b_), -1: (-5, a, b_), 2: (a, b_, 5)}[side]
        p = S.touch(shape, at_, way, 10)
        return Vector(p)-Vector(way)*lift if p is not None else None
    cx, cy = (sum(p[i] for p in pts)/len(pts) for i in (0, 1))
    bm = bmesh.new()
    mid = bm.verts.new(put(cx, cy))
    rows = []
    for k in range(1, rings+1):
        row = []
        for a, b_ in pts:
            p = put(cx+(a-cx)*k/rings, cy+(b_-cy)*k/rings)
            row.append(bm.verts.new(p if p is not None else rows[-1][len(row)].co))
        rows.append(row)
    n = len(pts)
    for i in range(n):
        j = (i+1) % n
        bm.faces.new((mid, rows[0][i], rows[0][j]))
        for a, b_ in zip(rows, rows[1:]):
            bm.faces.new((a[i], b_[i], b_[j], a[j]))
    bm.normal_update()
    if sum(f.normal.dot(Vector(way))*f.calc_area() for f in bm.faces) > 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    emit(bm, m, 80)


def grain(c, r, ms, n, flat=.6, lo=.07, hi=.1):
    """A heap of crumbs on a round spot: c its middle, r how far it reaches, flat how high it stands."""
    for i in range(n):
        q = (i+.5)/n
        a, d = i*2.39996, r*math.sqrt(q)
        s = u(lo, hi)
        ico((c[0]+d*cos(a), c[1]+d*sin(a), c[2]+flat*r*(1-q)), (s, s*u(.75, 1), s*u(.6, .85)), ms[i % len(ms)], 1, rot=(u(0, 90), u(0, 90), u(0, 180)))


def see(form, x, z, r, n=8, deep=.45, glint=True):
    """Two round eyes that sit in the front of a sculpted head."""
    for s in (-1, 1):
        p = stick(form, s*x, z, -3)
        ball((p[0], p[1]+r*deep, p[2]), r, "vink:gloss", n=n)
        if glint:
            ico((p[0]+r*.3, p[1]-r*.42, p[2]+r*.42), r*.28, "vwhite:gloss", 1)


def blush(form, x, z, a, b, m="xblush"):
    for s in (-1, 1):
        skin(form, [(s*x+a*cos(2*pi*i/8), z+b*sin(2*pi*i/8)) for i in range(8)], m, .004)


def tube(pts, radii, ms, k=6, squash=1, angle=60):
    """Like a sweep, but every piece between two points may have a colour of its own. Closed at both ends."""
    P_, T_, X_ = kit.frames(pts)
    bm, rows = bmesh.new(), []
    for p, t, x, r_ in zip(P_, T_, X_, radii if isinstance(radii, (list, tuple)) else [radii]*len(P_)):
        p, t, x = Vector(p), Vector(t).normalized(), Vector(x).normalized()
        y = t.cross(x)
        rows.append([bm.verts.new(p+x*r_*cos(2*pi*i/k)+y*r_*squash*sin(2*pi*i/k)) for i in range(k)])
    for j, (a, b_) in enumerate(zip(rows, rows[1:])):
        for i in range(k):
            bm.faces.new((a[i], a[(i+1) % k], b_[(i+1) % k], b_[i])).material_index = j % len(ms)
    bm.faces.new(rows[0][::-1]).material_index = 0
    bm.faces.new(rows[-1]).material_index = (len(rows)-2) % len(ms)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, ms, angle)


def scales(f, n, rows, ms, pick, angle=70):
    """A skin of diamonds around a form. f(degrees, 0..1) gives its points, pick(i, row) the colour of a scale."""
    bm = bmesh.new()
    V = [[bm.verts.new(f(360*(i+.5*(r % 2))/n, r/rows)) for i in range(n)] for r in range(rows+1)]
    at_ = lambda i, r: V[r][i % n]
    for r in range(-1, rows):
        for i in range(n):
            o = (r % 2)                                               # the row above a shifted row begins half a step later
            l, q = (at_(i, r+1), at_(i+1, r+1)) if o else (at_(i-1, r+1), at_(i, r+1))
            vs = [v for v in ((at_(i, r) if r >= 0 else None), q, (at_(i, r+2) if r+2 <= rows else None), l) if v]
            if len(vs) > 2:
                bm.faces.new(vs).material_index = pick(i, r) % len(ms)
    bmesh.ops.triangulate(bm, faces=[g for g in bm.faces if len(g.verts) > 3])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mid = sum((v.co for v in bm.verts), Vector())/len(bm.verts)
    if sum((g.calc_center_median()-mid).dot(g.normal)*g.calc_area() for g in bm.faces) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    emit(bm, ms, angle)


def torn(w, h, amp=.02, n=5, seed=1, cut=()):
    """Outline of a worn sheet of paper around the origin."""
    out, k = [], 0
    for (x0, y0), (x1, y1) in zip([(-w/2, -h/2), (w/2, -h/2), (w/2, h/2), (-w/2, h/2)], [(w/2, -h/2), (w/2, h/2), (-w/2, h/2), (-w/2, -h/2)]):
        for i in range(n):
            k += 1
            d = amp*sin(k*2.7+seed)*(1 if i else .6)
            q = (-d, 0) if x0 == x1 else (0, d)
            out.append((x0+(x1-x0)*i/n+q[0], y0+(y1-y0)*i/n+q[1]))
    return out


def seal(x, z, y, r, m="xred:gloss", d="xredD:gloss"):
    """Sealing wax with a rim."""
    F([((1+.1*(i % 2))*r*cos(2*pi*i/14), (1+.1*(i % 2))*r*sin(2*pi*i/14)) for i in range(14)], r*.28, m, (x, y, z), r*.08)
    pr(disc(r*.6, 10), d, x, z, y-r*.28-.003)
    pr(STAR, m, x, z, y-r*.28-.007, r*.38)


def sign_(x, z, w, y, m="xred", r=.008):
    """A signature in a hurry."""
    pts = [(-.5, -.1), (-.42, .25), (-.34, .3), (-.34, -.05), (-.24, -.12), (-.14, .14), (-.1, -.1), (0, .1), (.06, -.1), (.16, .08), (.24, -.08), (.5, .02)]
    scrib([(x+q[0]*w, z+q[2]*w) for q in curve([(a, 0, b) for a, b in pts], 2)], r, m, y)


def pleats(profile, ms, shape=None, n=20, angle=40):
    """Like spun, but the colours run from bottom to top, one for each strip around: straw, ribs of wool, a striped drum."""
    bm, rows = bmesh.new(), []
    for i, (r, z) in enumerate(profile):
        q = [shape(360*k/n, i, r, z) if shape else (r, z) for k in range(n)]
        rows.append([bm.verts.new((a*cos(2*pi*k/n), a*sin(2*pi*k/n), b_)) for k, (a, b_) in enumerate(q)])
    for a, b_ in zip(rows, rows[1:]):
        for k in range(n):
            bm.faces.new((a[k], a[(k+1) % n], b_[(k+1) % n], b_[k])).material_index = k % len(ms)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.0005)
    emit(bm, ms, angle)


def film(rows, m, way=(0, -1, 0), angle=60):
    """One side of a sheet without any thickness that looks about that way."""
    bm = bmesh.new()
    V = [[bm.verts.new(p) for p in r] for r in rows]
    for a, b_ in zip(V, V[1:]):
        for i in range(len(a)-1):
            bm.faces.new((a[i], a[i+1], b_[i+1], b_[i]))
    bm.normal_update()
    if sum(f.normal.dot(Vector(way))*f.calc_area() for f in bm.faces) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    emit(bm, m, angle)


def yarn(c, r, ms, n=14, k=16, w=.05, grow=.0022):
    """String wound around a ball every way: flat bands, each one a little further out than the one before."""
    bm = bmesh.new()
    for i in range(n):
        t, p = rad(i*67.3+11), rad(i*111.2+25)
        axis = Vector((sin(t)*cos(p), sin(t)*sin(p), cos(t)))
        x = axis.orthogonal().normalized()
        y, off = axis.cross(x), .32*((i*.618) % 1-.5)*r*2
        rows = []
        for q in range(k):
            a = 2*pi*q/k
            d = x*cos(a)+y*sin(a)
            rows.append([bm.verts.new((axis*(off+s*w)+d*math.sqrt(max(.01, r*r-(off+s*w)**2))).normalized()*(r+grow*i)) for s in (-1, 1)])
        for a, b_ in zip(rows, rows[1:]+rows[:1]):
            bm.faces.new((a[0], b_[0], b_[1], a[1])).material_index = i % len(ms)
    bm.normal_update()
    for f in list(bm.faces):
        if f.normal.dot(f.calc_center_median()) < 0:
            f.normal_flip()
    with at(c):
        emit(bm, ms, 80)

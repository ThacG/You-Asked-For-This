"""What everything in the forest is made of: crowns of leaves, bark, moss, ferns, ivy, toadstools, logs."""
import os
import random
import sys

sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [here, os.path.join(here, "../boss_desk")]
from beach_small import *

BARK, BARKD = "bark:oldbark", "trunkD:oldbark"
MOSS, MOSSD = "mossy:moss", "kelpL:moss"
STONE, STONED = "mossrock:crag", "mossrockD:crag"
SLATE = ("gunmetal:slate", "stoneD:slate", "gunmetal:slate", "mossrockD:slate")
LEAVES = ("mossy:leaf", "pineL:leaf", "fern:leaf", "leafD:leaf")          # from the top of a crown to its underside


def crown(c, r, n, seed=0, leaf=1.1, tones=LEAVES, core="leafD:foliage", under=-.6):
    """A cloud of leaves: a dark lump with rosettes of folded leaves all over it. Five leaves each, ten triangles."""
    g = np.random.default_rng(seed+5)
    ico(c, tuple(v*.84 for v in r), core, 2, .16, .5, seed=seed)
    bms = {m: bmesh.new() for m in tones}
    for i in range(n):
        z = 1-(1-under)*(i+.5)/n
        a = i*2.39996+g.uniform(-.3, .3)
        d = Vector((cos(a)*(1-z*z)**.5, sin(a)*(1-z*z)**.5, z))
        p = Vector(c)+Vector((d.x*r[0], d.y*r[1], d.z*r[2]))*g.uniform(.86, 1.1)
        out = Vector((d.x/r[0], d.y/r[1], d.z/r[2])).normalized()
        out = (out+Vector((0, 0, .35))).normalized()
        x = out.cross(Vector((cos(a+1), sin(a+1), .2))).normalized()
        y = out.cross(x)
        k = d.z+g.uniform(-.38, .38)
        bm = bms[tones[0 if k > .42 else 1 if k > .02 else 2 if k > -.35 else 3]]
        start, size = g.uniform(0, 6.28), leaf*g.uniform(.8, 1.2)
        for j in range(5):
            t = start+j*2*pi/5
            way, side = x*cos(t)+y*sin(t), y*cos(t)-x*sin(t)
            q = [p, p+way*size*.55-side*size*.3+out*size*.1, p+way*size+out*size*g.uniform(-.25, .1), p+way*size*.55+side*size*.3+out*size*.1]
            f = bm.faces.new([bm.verts.new(v) for v in q])
            f.normal_update()
            if f.normal.dot(out) < 0:
                f.normal_flip()
    for m, bm in bms.items():
        if bm.faces:
            emit(bm, m, 40)
        else:
            bm.free()


def wet(shape, thick=.16):
    """Tells for a point how much the ground below it looks upwards, for moss."""
    def up(p):
        e = .25
        dx, dy, dz = (shape(p+np.array(v, np.float32))-shape(p-np.array(v, np.float32)) for v in ((e, 0, 0), (0, e, 0), (0, 0, e)))
        return dz/np.maximum((dx*dx+dy*dy+dz*dz)**.5, 1e-6)
    return up


def mossed(shape, line, wave=1., seed=0, thick=.16, scale=2.2, steep=.1):
    """A layer over a shape above a height, with tongues that hang down. line: the height where it ends."""
    up = wet(shape)
    g = np.random.default_rng(seed+3)
    o = g.uniform(0, 6.28, 6)
    def f(p):
        t = p[:, 0]/scale+p[:, 1]/scale*.8
        hang = np.sin(t*1.9+o[0])*.5+np.sin(t*3.7+o[1])*.34+np.sin((p[:, 0]-p[:, 1])/scale*2.7+o[2])*.4
        edge = line+wave*hang-p[:, 2]
        d = shape(p)-thick
        near = np.abs(d) < 1.2
        slope = np.full(len(p), -9., np.float32)
        if near.any():
            slope[near] = (steep-.25*hang[near]-up(p[near]))*1.2
        return np.maximum(np.maximum(d, edge*.55), slope).astype(np.float32)
    return f


def cushion(x, y, z, r, seed=0, m=MOSS, rot=(0, 0, 0)):
    """A flat patch of moss with a ragged edge."""
    g = np.random.default_rng(seed+70)
    n = 14
    pts = [(r*g.uniform(*((.9, 1.12), (.74, .94))[i % 2])*cos(t), r*g.uniform(*((.66, .86), (.54, .7))[i % 2])*sin(t)) for i, t in enumerate(np.arange(n)*2*pi/n)]
    with at((x, y, z), rot):
        plate(pts, .34, m, (0, 0, .02), b=.12)


def drips(spots, m=MOSS, long=1., w=.28):
    """Moss that hangs from an edge."""
    for x, y, z in spots:
        l, k = long*u(.5, 1.3), w*u(.7, 1.3)
        sweep([(x, y, z+.12), (x+u(-.06, .06), y, z-l*.5), (x+u(-.12, .12), y, z-l)], [k, k*.72, .02], m if rnd.random() < .7 else MOSSD, 4, angle=70)


def fern(x, y, z, long, n=8, pairs=8, up=1., m=("fern:leaf", "mossy:leaf", "fern:leaf"), start=0.):
    """Fronds in a circle, each with leaflets that get smaller towards its tip."""
    for i in range(n):
        a, l = start+i*360/n+u(-12, 12), long*u(.8, 1.12)
        rise = up*u(.7, 1.15)*(1.25 if i % 3 == 2 else 1)
        spot = lambda t: Vector((l*t*(1-.1*t), 0, l*(rise*t-(.16+.62*rise)*t*t)))
        with at((x, y, z), (0, 0, a)):
            sweep([spot(t) for t in (0, .35, .7, 1)], [.022*long, .02*long, .012*long, .004], "pineL:leaf", 3)
            bm = bmesh.new()
            for j in range(pairs):
                t = .14+.84*j/pairs
                p, way = spot(t), (spot(min(1, t+.05))-spot(t-.05)).normalized()
                size = l*.36*sin(pi*(.16+.84*(1-t)**.8)*.62)**1.1
                for s in sides2:
                    out = (Vector((0, s, 0))+way*.55+Vector((0, 0, -.16))).normalized()
                    half = way*(l/pairs*.44)
                    q = [p-half*.5, p+half*.7, p+out*size*.62+half*.75+Vector((0, 0, .03*l)), p+out*size, p+out*size*.55-half*.75+Vector((0, 0, .02*l))]
                    for face in (q, q[::-1]):
                        f = bm.faces.new([bm.verts.new(v+Vector((0, 0, .012 if (face is q) == (s < 0) else -.012))) for v in face])
                        f.normal_update()
            emit(bm, m[i % len(m)], 40)


def toadstool(x, y, z, h, r, cap="coral:ceramic", dots=None, lean=(0, 0), n=10, glow=None, stem="cream:ceramic"):
    """dots: colour of the warts. glow: what its gills shine with."""
    with at((x, y, z), (lean[0], lean[1], 0)):
        lathe([(r*.34, -.1), (r*.24, h*.3), (r*.19, h*.92), (0, h*.92)], stem, n=7)
        lathe([(r*.1, h*.86), (r*.8, h*.84), (r, h*.88)], glow or "cream:carved", n=n)
        lathe([(r*.98, h*.86), (r*1.03, h*.95), (r*.86, h*.95+r*.3), (r*.5, h*.95+r*.52), (0, h*.95+r*.6)], cap, n=n, angle=80)
        if dots:
            for i in range(dots[1]):
                t, k = i*2.4, ((i+.3)/dots[1])**.5*.88
                with at((r*k*cos(t), r*k*sin(t), h*.95+r*(.62-.56*k**2.3)), (degrees(-sin(t)*k*.8), degrees(cos(t)*k*.8), 0)):
                    cyl((0, 0, .02), r*u(.09, .15), r*.1, dots[0], b=0, n=6)


def log(a, b, r, m=BARK, rings="crust:wood", n=9, knots=0):
    """A sawn log. Its ends show the rings."""
    a, b = Vector(a), Vector(b)
    way = (b-a).normalized()
    pts = [a+(b-a)*t for t in (0, .02, .3, .68, .98, 1)]
    sweep(pts, [r*.94, r, r*u(.95, 1.04), r*u(.95, 1.05), r, r*.94], m, n, angle=50, caps=False)
    for p, d in ((a, -way), (b, way)):
        with at(tuple(p), tuple(degrees(v) for v in d.to_track_quat("Z", "Y").to_euler())):
            lathe([(r*.95, 0), (r*.8, .02), (r*.78, -.03), (r*.45, -.02), (r*.42, .02), (0, .03)], [m, rings, "woodL:wood", rings, rings], n=n)
    for _ in range(knots):
        p, t = a+(b-a)*u(.2, .8), u(0, 6.28)
        side = way.orthogonal().normalized()
        side = side*cos(t)+way.cross(side)*sin(t)
        sweep([p+side*r*.8, p+side*r*1.5+way*r*.2], [r*.3, r*.2], m, 5)


def ivy(line, n, size=.55, m=("fern:leaf", "leafA:leaf", "pineL:leaf"), out=(0, -1, 0)):
    """A creeper along a line, with leaves on both sides of it."""
    P = [Vector(p) for p in curve(line, 5)]
    sweep(P, .07, "leafA:leaf", 3)
    out = Vector(out).normalized()
    bms = [bmesh.new() for _ in m]
    for i in range(n):
        t = (i+.5)/n*(len(P)-1)
        k = min(int(t), len(P)-2)
        p, way = P[k].lerp(P[k+1], t-k), (P[k+1]-P[k]).normalized()
        side = way.cross(out).normalized()*(1 if i % 2 else -1)
        d, s = (side+way*u(-.3, .5)+out*u(.1, .4)+Vector((0, 0, -.35))).normalized(), size*u(.75, 1.25)
        w = d.cross(out).normalized()*s*.42
        q = [p+out*.06, p+d*s*.45-w+out*.16, p+d*s+out*.04, p+d*s*.45+w+out*.16]
        f = bms[i % len(m)].faces.new([bms[i % len(m)].verts.new(v) for v in q])
        f.normal_update()
        if f.normal.dot(out) < 0:
            f.normal_flip()
    for bm, one_ in zip(bms, m):
        emit(bm, one_, 40)


def shrub(x, y, z, r, n=26, seed=0, tones=LEAVES, leaf=.6):
    crown((x, y, z+r*.7), (r, r, r*.8), n, seed, leaf, tones, under=-.3)


def roots(n, r0, reach, seed, thick=1.5, start=0., wild=16, skip=()):
    """Roots that run out of a trunk in all directions, as shapes. skip: (angle, width) that stays free."""
    g = random.Random(seed)
    out = []
    for i in range(n):
        a = start+i*360/n+g.uniform(-wild, wild)*.5
        if any(abs((a-b+180) % 360-180) < w for b, w in skip):
            continue
        l, bend, t = reach*g.uniform(.78, 1.1), g.uniform(-wild, wild), thick*g.uniform(.8, 1.2)
        q = lambda k, h, off=0.: ((r0+(l-r0)*k)*cos(rad(a+bend*k*k+off)), (r0+(l-r0)*k)*sin(rad(a+bend*k*k+off)), h)
        out.append(S.limb([q(-.35, t*3.4), q(0, t*1.7), q(.35, t*.75), q(.7, t*.3), q(1, -.2)], [t*1.15, t, t*.72, t*.46, t*.2], 5, .16, 1))
        if i % 2:
            out.append(S.limb([q(.35, t*.7), q(.68, t*.2, 9), q(.92, -.2, 15)], [t*.55, t*.36, t*.14], 4, .16, 1))
    return out


def slate_roof(w, d, rise, over, rows, cols, moss=.2, ends=1., thick=.34, tones=SLATE):
    """Slate on both slopes, some of it under moss."""
    pick = {}
    def tone(r, c, s):
        k = (r, c, s)
        if k not in pick:
            wave = sin(c*.7+s*2)+sin(c*.33+r*.5+s)
            pick[k] = MOSS if wave*.5+rnd.random()*.5 > 1-moss*2.2-(.24 if r > rows-3 else 0) else rnd.choice(tones)
        return pick[k]
    pitched(w, d, rise, over, tone, rows, cols, thick, ends, .05)


def lamp_box(x, y, z, k=1., hook=None):
    """A lantern on a chain. z: its bottom."""
    with at((x, y, z), scale=k):
        lathe([(0, 0), (.62, 0), (.66, .14), (.5, .2)], iron, n=8)
        cyl((0, 0, .78), .4, 1.1, "g_warm", b=.1, n=8)
        for i in range(4):
            sweep([(.5*cos(i*pi/2+.4), .5*sin(i*pi/2+.4), .15), (.5*cos(i*pi/2+.4), .5*sin(i*pi/2+.4), 1.42)], .06, iron, 4)
        torus((0, 0, .8), .53, .045, iron, n=8, k=4)
        lathe([(.7, 1.4), (.62, 1.55), (.3, 1.85), (.16, 2.1), (0, 2.12)], "trunkD:rust", n=8)
        torus((0, 0, 2.24), .18, .05, iron, (90, 0, 0), n=8, k=4)
        if hook:
            sweep([(0, 0, 2.34), (0, 0, hook)], .06, iron, 4)

"""Trees and small things of the graveyard, after assets/previews/Concept_Graveyard_Models1.png and the mood picture."""
import os
import sys

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bits import *

BARK, BARKL = "gbark:mossbark", "gbarkL:mossbark"
CYP = ("gcypL:foliage", "gcyp:foliage", "gcypD:foliage")


def limb(pts, radii, *more):
    """A branch as a shape. The radii are spread over the line."""
    return S.limb(pts, np.interp(np.linspace(0, 1, len(pts)), np.linspace(0, 1, len(radii)), radii), *more)


def tree():
    """Bare, twisted, and leaning over as if it wanted to read the stones."""
    rnd.seed(31)
    trunk = [(-.7, 0, -.4), (-.9, .1, 2.2), (-1.5, .2, 5), (-1.1, 0, 7.6), (.1, -.1, 9.6), (.9, 0, 11.4)]
    limbs = [limb(curve(trunk, 4), [2.2, 1.75, 1.55, 1.5, 1.4, 1.1], 6, .12, 1)]
    P = curve(trunk, 4)
    for i in range(5):                                                               # strands that wind around the trunk
        a = i*72
        line = []
        for k, p in enumerate(P):
            t = k/(len(P)-1)
            r = 1.75*(1-t)**.35*.82+.25
            q = rad(a+t*210)
            line.append((p[0]+r*cos(q), p[1]+r*sin(q), p[2]))
        limbs.append(limb(line, [.7, .62, .56, .5, .42, .26], 5, .1, 1))
    limbs += roots(8, 1.2, 4.9, 5, 1.05, 14)
    big = [[(.1, 0, 9.4), (-1.6, .4, 11), (-3.3, .6, 11.8), (-4.7, .3, 13.4), (-5.4, .1, 15)],
           [(.2, 0, 10.4), (-1.1, .8, 13), (-2.7, 1.3, 15.2), (-3.4, 1, 18), (-4.4, .8, 19.9)],
           [(.5, 0, 10.8), (-.2, .6, 14), (.4, 1.1, 17.2), (-.4, .9, 20.2), (0, .6, 22.2)],
           [(.9, 0, 10.6), (1.6, -.8, 13.4), (2.9, -1.4, 15.8), (3.3, -1.4, 18.6), (4.3, -1.2, 20.5)],
           [(.8, -.1, 10), (2.4, -.6, 11.3), (3.9, -1, 11.9), (5, -.7, 13.6), (5.7, -.6, 14.9)],
           [(.6, .3, 10.4), (1, 2, 12.6), (.7, 3.2, 15), (1.3, 3.8, 17.4)],
           [(.5, -.3, 10.4), (-.3, -1.9, 12.8), (.4, -3.1, 15), (0, -3.7, 17)]]
    thick = lambda k, t: k*(1-.86*t**.8)
    for q, r in zip(big, (.98, .92, .98, .9, 1, .74, .74)):                          # the strong half is part of the trunk, the rest is drawn on
        P, n = curve(q, 4), 0
        n = len(P)
        m = round(n*.58)
        limbs.append(S.limb(P[:m], [thick(r, i/(n-1)) for i in range(m)], 5, .08, 1))
        sweep(P[m-2:], [thick(r, i/(n-1))*.94 for i in range(m-2, n)], BARK, 6, angle=60)
        twigs([Vector(p) for p in P], [thick(r, i/(n-1)) for i in range(n)])
    S.sculpt(S.join(*limbs, k=.16), (-6.4, -5.5, -.5), (6.6, 5.5, 17.4), BARK, 2900, 130)
    with plants():
        grass(-4.4, -2.4, 2.4, 8, .7), grass(4, -2, 2, 7, .7), grass(3, 3, 2, 6, .7), heather(-3.6, -3.2, 2.3, 12, 1.1, k=1.35)
        fallen_leaves(((-2.4, -4.4), (1.2, -4.2), (3.6, -3.6), (4.6, .8), (-4.6, 1.2)), .6)
    rock(-3.1, -2.5, .8, tris=70), rock(3.3, -2.6, .6, tris=60)


def twigs(P, R):
    """Forked twigs along the outer half of a bough, like fingers."""
    def out(p, d, long, r, deep):
        d = d.normalized()
        a = p+d*long*.5+Vector((u(-.1, .1), u(-.1, .1), u(-.06, .1)))*long
        e = a+(d+Vector((u(-.2, .2), u(-.2, .2), .25))).normalized()*long*.5
        e.x, e.y, e.z = max(-6.7, min(6.7, e.x)), max(-5.6, min(5.6, e.y)), min(e.z, 23.9)
        sweep([p, a, e], [r, r*.7, r*.42 if deep else .02], BARKL if not deep else BARK, 4 if deep else 3, angle=60, caps=False)
        if deep:
            way = (e-a).normalized()
            side = Vector((way.z, u(-.7, .7), -way.x)).normalized()
            out(e, way+side*.55, long*.62, r*.42, deep-1), out(e, way-side*.6, long*.55, r*.42, deep-1), out(a, d-side*.9, long*.5, r*.4, 0)
    n = len(P)
    for k, t in enumerate((.36, .5, .6, .7, .79, .88)):
        i = int(t*(n-1))
        way = (P[i+1]-P[i]).normalized()
        side = Vector((way.z, 0, -way.x)).normalized()*(1 if k % 2 else -1)+Vector((0, u(-1.4, 1.4), .25))
        out(P[i], way*.7+side, 2.3-.8*t, max(.07, R[i]*.42), 1)
    out(P[-1]-(P[-1]-P[-2])*.2, P[-1]-P[-2], 1.7, R[-1]*.9, 2)


def cypress():
    """A dense dark flame. Clumps that point upwards lie over each other like scales."""
    rnd.seed(32)
    g = np.random.default_rng(8)
    H, z0 = 25, 1.3
    wide = lambda t: 3.3*float(np.interp(t, (0, .06, .16, .3, .45, .62, .76, .87, .95, 1), (.66, .82, .97, 1.02, .97, .84, .66, .45, .24, .05)))
    lathe([(0, z0+.4)]+[(max(.05, wide(t)*.8), z0+(H-z0-.9)*t) for t in (.02, .1, .25, .45, .62, .78, .9, .98)]+[(0, H-1)], CYP[2], n=12, angle=80)
    rows = 22
    for r in range(rows):
        t = (r+.15)/rows
        z, R = z0+(H-z0-1.6)*t, wide(t)
        n = max(4, round(2*pi*R/1.2))
        for i in range(n):
            a = 2*pi*(i+(r % 2)*.5)/n+g.uniform(-.12, .12)
            long, w = (2.6-.7*t)*g.uniform(.85, 1.2), .8*g.uniform(.9, 1.12)*(1-.25*t)
            out = R*g.uniform(.8, .94)
            lean = 13-9*t
            tone = CYP[(0, 1, 1, 2, 1, 0, 1, 2)[int(g.integers(8))]]
            with at((out*cos(a), out*sin(a), z), (0, lean, degrees(a))):
                clump(w, long, tone)
    lathe([(0, H-3.4), (.62, H-2.6), (.45, H-1.2), (0, H)], CYP[1], n=6, angle=80)
    sweep([(0, 0, -.3), (.1, 0, 2.6)], [.85, .6], BARK, 8, angle=60)
    for i in range(5):
        a = i*1.257+.3
        sweep([(.5*cos(a), .5*sin(a), .7), (1.2*cos(a), 1.2*sin(a), .15), (1.9*cos(a), 1.9*sin(a), -.2)], [.3, .22, .08], BARK, 5, angle=60)
    with plants():
        grass(-2.6, -1.8, 2.3, 8, .7), grass(2.7, -1.6, 2.2, 8, .7), grass(.6, 2.7, 2, 7, .7), heather(-1.5, -2.7, 1.9, 11, .9, k=1.15)
        fallen_leaves(((.4, -3.3), (2.5, -3), (-3, -.6), (2.6, 1.8)), .5)
    rock(1.5, -2.5, .62, tris=60), rock(-2.8, 1, .55, tris=50)


def clump(w, long, m):
    """A tuft of scales that points upwards: a ridge in the middle and three tips."""
    bm = bmesh.new()
    tip = [bm.verts.new((.05, y*w, z*long)) for y, z in ((-.5, .66), (0, 1), (.52, .74))]
    low = [bm.verts.new((x*w, y*w, z*long)) for x, y, z in ((-.1, -.42, -.12), (.32, 0, -.2), (-.1, .42, -.12))]
    mid = [bm.verts.new((x*w, y*w, z*long)) for x, y, z in ((-.05, -.68, .3), (.42, -.34, .36), (.5, .02, .3), (.4, .36, .4), (-.05, .68, .32))]
    dip = [bm.verts.new((.2*w, y*w, z*long)) for y, z in ((-.2, .6), (.22, .64))]
    F = [(low[0], low[1], mid[1]), (low[0], mid[1], mid[0]), (low[1], mid[2], mid[1]), (low[1], mid[3], mid[2]), (low[1], low[2], mid[3]), (low[2], mid[4], mid[3]),
         (mid[0], mid[1], tip[0]), (mid[1], dip[0], tip[0]), (mid[1], mid[2], dip[0]), (mid[2], tip[1], dip[0]), (mid[2], dip[1], tip[1]), (mid[2], mid[3], dip[1]), (mid[3], tip[2], dip[1]), (mid[3], mid[4], tip[2])]
    for f in F:
        bm.faces.new(f)
    bm.normal_update()
    if sum(f.normal.x for f in bm.faces) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    emit(bm, m, 50)


def hole():
    """Six feet of overtime. The ladder is for whoever dug it."""
    rnd.seed(33)
    g = np.random.default_rng(5)
    # the dark bottom, the walls of cut earth, and a rim that is open to the front
    plank(0, -.2, .2, 7.4, 8.4, .56, "gearthD:clod")
    rim = S.join(*[S.rough(S.ball(c, r), .22, 1.1, s) for c, r, s in (
        ((-5.2, -.6, .1), (1.75, 5, 1.7), 3), ((-5.4, 2.6, .5), (1.5, 2.6, 2.2), 4), ((5.2, -.8, .1), (1.7, 5, 1.7), 5), ((5.4, 2.4, .7), (1.5, 2.8, 2.5), 6),
        ((0, 4.7, .3), (5.6, 1.35, 2.3), 7), ((2.8, 4.6, 1.9), (2.8, 1.4, 2.8), 8), ((0, -4.9, 0), (4.8, .95, .8), 11), ((-1.6, 4.7, 1.1), (2.6, 1.3, 2.1), 9))], k=.8)
    cut = S.block((0, -.35, 2.6), (7, 7.9, 6), .3)
    shape = S.rough(S.cut(rim, cut, k=.2), .16, 1.2, 4)
    S.sculpt(shape, (-7, -6, -.4), (7, 6.1, 5.2), "gearth:clod", 2500, 100)
    for i in range(34):                                                              # clods that rolled down
        a = g.uniform(0, 2*pi)
        x, y = 5.4*cos(a)+g.uniform(-1.1, 1.1), 4.7*sin(a)+g.uniform(-.8, .8)
        if abs(x) < 3.9 and y < 3.6:
            continue
        r = g.uniform(.2, .46)
        ico((x, y, max(.12, shape_top(shape, x, y)+r*.25)), r, ("gearth:clod", "gearthD:clod")[i % 2], 1, .2, .7, seed=i)
    # The ladder leans on the back
    with at((1.1, 1.2, .5), (-24, 0, 6)):
        for s in sides2:
            plank(s*.95, 0, 3.7, .36, .3, 7.6, "gwoodL:boards", .05)
        for i in range(6):
            plank(0, -.04, .9+i*1.14, 1.9, .24, .3, "gwood:boards", .04)
    with at((-4.9, -.6, 1.5)):
        shovel(0, 0, 5.2, (12, -8, 25))
    for x, y, r in ((-5.8, -4.6, .7), (5.9, -4.5, .62), (-3.9, -5.2, .5), (4, -5.3, .46), (-6.2, .9, .5)):
        rock(x, y, r, tris=50)
    with plants():
        grass(-6.1, -3, 2.4, 9, .7), grass(6.2, -2.8, 2.4, 9, .7), grass(-5.8, 4.8, 2.4, 8, .7), grass(6, 4.6, 2.4, 8, .7)
        fallen_leaves(((-2, -5.4), (1.4, -5.5), (5, -5.4), (-1, -2, .56), (2, -3, .56)), .55)


def shape_top(shape, x, y):
    z = np.linspace(5, 0, 60, dtype=np.float32)
    d = shape(np.column_stack([np.full(60, x), np.full(60, y), z]).astype(np.float32))
    k = np.nonzero(d < 0)[0]
    return float(z[k[0]]) if len(k) else 0.


def cart():
    """It squeaks. It always squeaks."""
    rnd.seed(34)
    barrow()
    ico((0, -.8, 3.5), (1.65, 1.8, .75), "gearth:clod", 2, .1, .7, seed=3)                # a load of earth and leaves
    for x, y, z in ((-.8, -1.6, 4), (.7, -.9, 4.2), (-.2, .1, 4.1), (1, .4, 3.9), (-1.1, -.3, 4)):
        maple((x, y, z), (u(-14, 14), u(-14, 14), u(0, 360)), .42, rnd.choice(AUTUMN))


def flowers():
    """From everyone in accounting."""
    rnd.seed(35)
    lathe([(0, 0), (.85, 0), (.95, .1), (1.2, 1), (1.32, 1.05), (1.32, 1.3), (1.12, 1.3), (1.05, 1.12), (0, 1.1)], "gpot:ceramic", n=14)
    heads = ("gwhite:leaf", "gheath:leaf", "gflowerY:leaf", "gheathL:leaf")
    spots = [(0, 0, 2.62)]+[(.68*cos(i*1.257+.2), .62*sin(i*1.257+.2), 2.34) for i in range(5)]+[(1.22*cos(i*.785), 1.1*sin(i*.785), 1.84) for i in range(8)]
    for i, (x, y, z) in enumerate(spots):
        sweep([(x*.4, y*.4, 1.05), (x*.85, y*.85, z-.2)], .045, "ggreen:leaf", 3, caps=False)
        with at((x, y, z), (-y*34, x*34, u(0, 70)), .44 if i else .5):
            m = heads[i % 4]
            for j in range(7):
                with at(rot=(0, 0, j*360/7)):
                    both([[(.08, -.12, .04), (.08, .12, .04)], [(.6, -.27, .2), (.6, .27, .2)], [(1, -.12, .1), (1, .12, .1)]], m, 60, .015)
            ico((0, 0, .12), (.3, .3, .2), "gflowerY:leaf" if i % 4 != 2 else "gwood:leaf", 1)
    for i in range(11):
        a = i*2.4
        with at((.55*cos(a), .5*sin(a), 1.1), (0, 0, degrees(a))):
            both([[(0, -.04, 0), (0, .04, 0)], [(.5, -.24, .45), (.5, .24, .45)], [(1.05, -.02, .3+.3*(i % 2)), (1.05, .02, .3+.3*(i % 2))]], GREENS[i % 3], 60, .012)
    with plants():
        grass(-1.2, .8, 1.3, 7, .5), grass(1.3, .6, 1.2, 6, .5)
        fallen_leaves(((-1.2, -1.2), (1.1, -1.3)), .38)


def heap():
    """Raked together with care. Something in it breathes, probably the wind."""
    rnd.seed(36)
    S.sculpt(S.rough(S.ball((0, 0, -.7), (2.45, 2.1, 2.6)), .12, .9, 6), (-3.4, -3, -.3), (3.4, 3, 2.8), "gleafD:paper", 260, 60)
    n = 138
    for i in range(n):
        t, a = (i+.5)/n, i*2.39996
        r = t**.56
        wide = 1+.09*sin(2*a+1)+.07*sin(3*a+.4)
        x, y = 3*r*wide*cos(a), 2.55*r*wide*sin(a)
        z = 2.3*max(0, 1-r*r)**.7*(1+.16*sin(x*1.5+.6)*sin(y*1.7+1))+.07
        slope = 52*r**1.3
        with at((x, y, z+.08), (-slope*sin(a)+u(-14, 14), slope*cos(a)+u(-14, 14), 0)):
            maple((0, 0, 0), (0, 0, u(0, 360)), u(.42, .62), AUTUMN[int(u(0, 3.99))])
    for i in range(20):                                                              # and what fell off again
        a = i*pi/10+u(-.1, .1)
        maple((2.95*cos(a), 2.5*sin(a), .16), (-24*sin(a), 24*cos(a), u(-20, 20)), u(.45, .6), AUTUMN[i*3 % 4])
    with plants():
        fallen_leaves(((-3, -2.4), (3, -2.3), (2.9, 2.3), (-3.1, 1.8), (.5, -2.95)), .45)


def urn():
    """Holds rainwater, one coin and a very small frog."""
    rnd.seed(37)
    box((0, 0, .3), (2.5, 2.5, .75), TOMBD, .12, seg=1), box((0, 0, .8), (2, 2, .35), TOMBL, .1, seg=1)
    lathe([(0, .9), (.86, .92), (.84, 1.08), (.5, 1.24), (.38, 1.5), (.42, 1.68), (.62, 1.74), (.6, 1.86), (.86, 2.05), (1.28, 2.5), (1.44, 3.05), (1.38, 3.52), (1.08, 3.86), (1.06, 4), (1.42, 4.18), (1.46, 4.36), (1.18, 4.4), (1.04, 4.2), (0, 4.12)],
          [TOMB]*5+[TOMBL]*2+[TOMB]*5+[TOMBL]*4+["gearthD:clod"]*2, n=20, angle=40)
    for i in range(10):                                                              # a wreath of flat ribs around the belly
        a = i*pi/5
        sweep([(r*cos(a), r*sin(a), z) for r, z in ((.8, 1.98), (1.27, 2.42), (1.45, 2.9))], [.13, .17, .06], TOMBL, 4, angle=50)
    for s in sides2:
        sweep(curve([(s*1.3, 0, 2.7), (s*1.62, 0, 3.1), (s*1.5, 0, 3.7), (s*1.05, 0, 3.8)], 3), .13, TOMBL, 6)
    with at((0, 0, 4.1)):
        for i in range(9):                                                           # what grows in it
            a = i*2.4
            q = .25+.6*((i+.5)/9)**.6
            with at((q*cos(a), q*sin(a), 0), (0, 0, degrees(a))):
                both([[(0, -.05, 0), (0, .05, 0)], [(.3, -.2, .45), (.3, .2, .45)], [(.72, -.02, .18), (.72, .02, .18)]], GREENS[i % 3], 60, .01)
        heather(0, 0, .9, 9, .9, k=.85)
    with plants():
        grass(-1.4, .5, 1.6, 7, .4), grass(1.4, .3, 1.5, 7, .4), heather(-1, -1.35, 1.2, 8, .5, k=.75)
        fallen_leaves(((.5, -1.5), (1.4, -1.1)), .38)
    rock(.95, -1.3, .32, tris=40)


def patch():
    """Heather. Purple all year, by contract."""
    rnd.seed(38)
    for x, y, h, n, w in ((-.9, -.5, 1.75, 12, 1.2), (.9, -.7, 1.5, 11, 1.1), (.1, 1.1, 1.8, 13, 1.3), (-1.5, 1.2, 1.2, 6, .8), (1.6, 1.1, 1.3, 6, .8)):
        heather(x, y, h, n, w, k=1.25)
    with plants():
        grass(-1.8, -.9, 1.4, 6, .5), grass(1.9, -.2, 1.4, 6, .5), fallen_leaves(((-.2, -1.9), (1.7, -1.7), (-2, .4)), .4)
    rock(.2, -1.4, .36, tris=40)


def litter():
    """Autumn, scattered."""
    rnd.seed(39)
    n = 15
    for i in range(n):
        a, r = i*2.39996, 2.15*((i+.5)/n)**.5
        maple((r*cos(a), r*sin(a), .07+.03*(i % 3)), (u(-9, 9), u(-9, 9), u(0, 360)), u(.36, .56), AUTUMN[i % 4])


ALL = {"BareTree": tree, "CypressTree": cypress, "DugHole": hole, "KeepersBarrow": cart, "GraveFlowers": flowers, "LeafHeap": heap, "StoneUrn": urn, "HeatherPatch": patch, "FallenLeaves": litter}

if __name__ == "__main__":
    kit.shade = shade
    kit.run({n: fit(f, n) for n, f in ALL.items()})

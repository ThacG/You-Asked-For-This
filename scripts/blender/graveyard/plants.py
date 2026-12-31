"""Trees and small things of the graveyard, after assets/previews/Concept_Graveyard_Models1.png and the mood picture."""
import os
import sys

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bits import *
import bmesh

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


def leaf(at_, rot, long, wide, m, ivy=False):
    """A leaf with a fold, seen from both sides."""
    with at(at_, rot):
        rim = [(0, 0), (.2, .55), (.02, .7), (.3, .55), (.34, 1), (.55, .5), (1, 0)] if ivy else [(0, 0), (.3, .8), (.62, .85), (1, 0)]
        rim = rim+[(x, -y) for x, y in rim[-2:0:-1]]
        for face in (1, -1):
            bm = bmesh.new()
            mid = bm.verts.new((long*.45, 0, .02*face))
            vs = [bm.verts.new((x*long, y*wide/2, abs(y)*wide*.16)) for x, y in rim]
            for p, q in zip(vs, vs[1:]+vs[:1]):
                bm.faces.new((mid, p, q) if face > 0 else (mid, q, p))
            emit(bm, m, 60)


def bell(at_, rot, s, m, inner):
    """A drooping bell of five pointed petals."""
    with at(at_, rot, s):
        for layer, mat, out in ((1., m, True), (.9, inner, False)):
            bm = bmesh.new()
            rows = [[bm.verts.new((r*layer*cos(i*pi/5), r*layer*sin(i*pi/5), z-(.2 if k == 3 and i % 2 == 0 else 0))) for i in range(10)]
                    for k, (r, z) in enumerate(((.07, 0), (.3, -.12), (.33, -.42), (.47, -.62)))]
            for p, q in zip(rows, rows[1:]):
                for i in range(10):
                    f = (p[i], q[i], q[(i+1) % 10], p[(i+1) % 10])
                    bm.faces.new(f if out else f[::-1])
            emit(bm, mat, 70)


def flowers():
    """From everyone in accounting."""
    rnd.seed(35)
    lathe([(0, 0), (.74, 0), (.77, .13), (.52, .24), (.55, .31), (.97, .55), (1.12, .9), (1.03, 1.22), (.66, 1.45), (.68, 1.53), (.84, 1.58), (.83, 1.7), (.62, 1.72), (0, 1.62)],
          [TOMBD]*3+[TOMB]*3+["gurn:tomb"]*3+["gurnL:tomb"]*3+["gearthD:clod"]*2, n=16, angle=45)
    # the ribbon: a band round the neck, a big bow and two long tails
    lathe([(.69, 1.34), (.8, 1.38), (.79, 1.5), (.68, 1.54)], "gribbon:leaf", n=16)
    flat = [(-1, -.3), (1, -.3), (1, .3), (-1, .3)]
    for side in sides2:
        sweep(curve([(0, -.86, 1.42), (.34*side, -1.02, 1.74), (.82*side, -.95, 1.7), (.86*side, -1.0, 1.38), (.45*side, -1.02, 1.3), (.05*side, -.95, 1.38)], 3), .17, "gribbon:leaf", section=flat)
        line = [(.08*side, -.98, 1.36), (.3*side, -1.2, 1.05), (.38*side, -1.24, .66), (.62*side, -1.14, .24)]
        sweep(curve(line, 3), .19, "gribbon:leaf", section=flat)
    ico((0, -1.0, 1.4), (.22, .2, .2), "gribbon:leaf", 1)
    # stems that rise, bend over and hang their heads
    blooms = [(-1.45, -.35, 2.3, "w"), (-.55, -.75, 2.95, "w"), (.25, -.5, 3.2, "v"), (.85, -.85, 2.55, "v"), (1.45, -.2, 2.4, "v"), (-1.0, .55, 2.75, "v"), (.2, .9, 2.9, "w"), (1.05, .75, 3.0, "v"), (-1.55, .2, 1.95, "w"), (.5, -1.2, 2.2, "v")]
    for i, (x, y, z, c) in enumerate(blooms):
        line = [(x*.12, y*.12, 1.55), (x*.35, y*.35, z-.45), (x*.66, y*.66, z+.12), (x, y, z)]
        sweep(curve(line, 3), .045, "golived:leaf", 3)
        turn = degrees(math.atan2(y, x))
        bell((x, y, z+.03), (0, -24, turn), .76 if c == "w" else .7, "gpetal:leaf" if c == "w" else ("gviolet:leaf", "gvioletD:leaf")[i % 2], "gvioletD:leaf" if c == "v" else "gsere:leaf")
        for k, t in enumerate((.42, .66)):
            p = curve(line, 3)[int(t*9)]
            leaf(tuple(p), (0, -28+40*k, turn+(70 if (i+k) % 2 else -70)), u(.95, 1.25), .42, ("gleafG:leaf", "golive:leaf", "gsere:leaf", "gsere:leaf")[(i+k) % 4])
    for i in range(6):
        a = i*2.4
        leaf((.45*cos(a), .45*sin(a), 1.62), (0, u(-38, -8), degrees(a)), u(1.0, 1.35), .48, ("gleafG:leaf", "golive:leaf", "gsere:leaf")[i % 3])
    # two petals that have fallen
    for x, y in ((-1.3, -1.25), (1.35, -.95)):
        leaf((x, y, .05), (0, 0, u(0, 360)), .4, .26, "gviolet:leaf")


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
    box((0, 0, .17), (2.25, 2.25, .36), "gurn:tomb", .08, seg=1)
    box((0, 0, 1.0), (1.72, 1.72, 1.36), TOMB, .06, seg=1)
    for k in range(4):                                                   # a raised frame on each side of the block
        with at((0, 0, 0), (0, 0, 90*k)):
            for x, z, w, h in ((0, 1.47, 1.34, .14), (0, .53, 1.34, .14), (-.6, 1.0, .14, .8), (.6, 1.0, .14, .8)):
                box((x, -.87, z), (w, .1, h), "gurnL:tomb", 0, seg=1)
    box((0, 0, 1.78), (2.15, 2.15, .24), "gurnL:tomb", .07, seg=1)
    lathe([(0, 1.9), (.72, 1.9), (.72, 2.02), (.36, 2.2), (.33, 2.36), (.54, 2.44), (.54, 2.52), (0, 2.52)], "gurn:tomb", n=14, angle=40)
    rings = []                                                           # the fluted belly
    for r, z, depth in ((.52, 2.5, .04), (.9, 2.68, .11), (1.12, 2.98, .13), (1.14, 3.28, .1)):
        rings.append([(r*(1+depth*(abs(cos(i*pi/4*1))-.6))*cos(i*pi/16), r*(1+depth*(abs(cos(i*pi/4))-.6))*sin(i*pi/16), z) for i in range(32)])
    loft(rings, "gurn:tomb", 30)
    for i in range(12):                                                  # gadroons, proud of the belly
        a = i*pi/6+pi/12
        ico((1.03*cos(a), 1.03*sin(a), 2.93), (.17, .2, .48), "gurnL:tomb", 1, rot=(0, 24, degrees(a)))
    lathe([(0, 3.26), (1.16, 3.26), (1.18, 3.38), (.98, 3.44), (.85, 3.7), (.86, 4.12), (1.02, 4.42), (1.28, 4.56), (1.29, 4.74), (1.08, 4.8), (.96, 4.66), (0, 4.62)],
          ["gurnL:tomb"]*3+[TOMB]*4+["gurnL:tomb"]*3+["gearthD:clod"], n=16, angle=40)
    for s in sides2:                                                     # curled handles
        sweep(curve([(s*1.0, 0, 3.22), (s*1.38, 0, 3.28), (s*1.62, 0, 3.6), (s*1.45, 0, 3.92), (s*1.38, 0, 4.22), (s*1.58, 0, 4.4), (s*1.44, 0, 4.58), (s*1.12, 0, 4.5)], 3), .13, "gurnL:tomb", 6)
        ico((s*1.6, 0, 3.6), (.18, .16, .18), "gurnL:tomb", 1)
    ivy = ("gleafG:leaf", "golive:leaf", "gleafG:leaf", "ggreen:leaf")
    for i in range(8):                                                   # the bush that fills the bowl
        a, r = i*2.4, .9*((i+.5)/8)**.5
        leaf((r*cos(a), r*sin(a), 4.68+u(0, .22)), (u(-20, 20), u(-30, 0), degrees(a)), u(.6, .8), u(.55, .7), ivy[i % 4], True)
    for line in ([(.3, -.5, 4.7), (.62, -1.22, 4.72), (.78, -1.36, 4.1), (.9, -1.28, 3.3), (.78, -1.18, 2.5), (1.02, -1.15, 1.85)],
                 [(.0, -.6, 4.7), (.12, -1.28, 4.66), (.3, -1.36, 4.0), (.42, -1.3, 3.5)],
                 [(.6, -.3, 4.7), (1.2, -.62, 4.62), (1.3, -.8, 4.0), (1.22, -.82, 3.2)]):
        pts = curve(line, 3)
        sweep(pts, .035, "golived:leaf", 3)
        for i, q in enumerate(pts[2:]):
            side = 1 if i % 2 else -1
            turn = -90+side*(42+u(-18, 18))
            leaf((q[0], q[1]-.05, q[2]), (u(52, 72), u(10, 50), turn+90), u(.46, .64), u(.44, .56), ivy[i % 4], True)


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

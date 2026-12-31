"""What everything in the graveyard is made of: worn slabs, grass, heather, fallen leaves, ivy, lanterns. Studs, Z up, front -Y."""
import json
import os
import sys

sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [here, os.path.join(here, "../shop"), os.path.join(here, "../boss_desk"), os.path.join(here, "../../materials")]
from woods import *
import kit
import skins

skins.add(kit)
OWN = os.path.dirname(os.path.abspath(__file__))
SIZES = {n: r["size"] for n, r in json.load(open(os.path.join(OWN, "graveyard.json"))).items()}
TOMB, TOMBD, TOMBL = "gstone:tomb", "gstoneD:tomb", "gstoneL:tomb"
IRON, IRONL, BRONZE = "giron:oldiron", "gironL:oldiron", "gbronze:bronzework"
GOLD = ("ggrass:hay", "ggrassD:hay", "ggrass:hay")
GREENS = ("ggreen:leaf", "ggreen:leaf", "ggrassD:leaf")
AUTUMN = ("gleaf:paper", "gleafD:paper", "gleafY:paper", "gleaf:paper")
MOSSY = "gmoss:moss"
LOBES = [(.0, -.42), (.3, -.5), (.34, -.2), (.95, -.18), (.62, .12), (.74, .55), (.34, .42), (0, 1), (-.34, .42), (-.74, .55), (-.62, .12), (-.95, -.18), (-.34, -.2), (-.3, -.5)]


GREEN = []                 # which triangles are plants, from here to there


def buried(tris):
    """Leaves out what lies inside another piece, like the backs of the stones that stick in a wall."""
    solid = [t for t in tris if ":paper" not in t[2] and ":leaf" not in t[2] and ":hay" not in t[2]]
    tree = kit.BVHTree.FromPolygons([tuple(v) for p, *_ in solid for v in p], [(i, i+1, i+2) for i in range(0, len(solid)*3, 3)])
    ways = [Vector(v).normalized() for v in ((.31, .17, .93), (-.83, .41, .37), (.62, -.71, .33))]

    def inside(p):
        for w in ways:                                  # more ways out than in means that something solid is around the point
            q, more = p, 0
            for _ in range(40):
                hit, n, _, _ = tree.ray_cast(q, w, 200)
                if hit is None:
                    break
                more += 1 if n.dot(w) > 0 else -1
                q = hit+w*.004
            if more < 1:
                return False
        return True
    out = []
    for t in tris:
        p = t[0]
        n, c = (p[1]-p[0]).cross(p[2]-p[0]).normalized(), (p[0]+p[1]+p[2])/3
        if t[2].startswith("g_") or not all(inside(q+n*.04) for q in (c, *(v*.94+c*.06 for v in p), *((p[i]+p[i-1])*.47+c*.06 for i in range(3)))):
            out.append(t)
    return islands(tris, out)


def islands(before, after):
    """Drops slivers that lost everything around them."""
    def pieces(tris):
        root, known = {}, []
        def find(k):
            while root[k] != k:
                root[k] = root[root[k]]
                k = root[k]
            return k
        for p, *_ in tris:
            ks = [tuple(round(c, 2) for c in v) for v in p]
            for k in ks:
                root.setdefault(k, k)
            a = find(ks[0])
            for k in ks[1:]:
                root[find(k)] = a
            known.append(ks[0])
        names = [find(k) for k in known]
        many = {}
        for n in names:
            many[n] = many.get(n, 0)+1
        return [many[n] for n in names]
    full = {id(t): n for t, n in zip(before, pieces(before))}
    return [t for t, n in zip(after, pieces(after)) if n > 6 or n == full[id(t)] or n > 2 and full[id(t)] < 40]


def shade(tris, ground, reach):
    return soft_shade(buried(tris), ground, reach)


class plants:
    """What grows at the foot. It may stand out a little further than the stone itself."""
    def __enter__(self):
        self.first = len(kit.TRIS)

    def __exit__(self, *_):
        GREEN.append((self.first, len(kit.TRIS)))


def fit(fn, name, skirt=.25, front=.6, side=.6):
    """Builds it and brings the solid part to the size the game expects. Plants bend back where they would stand out more than front or side."""
    def build():
        GREEN.clear()
        kit.shade = (lambda tris,ground,reach:[(*t,[1,1,1]) for t in tris]) if name in ('GraveObelisk', 'StoneUrn', 'GraveFlowers') else shade
        fn()
        want, faces = np.array(SIZES[name], float), kit.TRIS
        if name in ("GraveObelisk","GraveFlowers","StoneUrn"):
            pts=np.array([tuple(v) for p,*_ in faces for v in p])
            scale=want/np.ptp(pts,axis=0)
            origin=(pts.min(0)+pts.max(0))/2
            origin[2]=pts[:,2].min()
            for p,n,*_ in faces:
                for i in range(3):
                    p[i]=Vector((np.array(p[i])-origin)*scale)
                    n[i]=Vector(np.array(n[i])/scale).normalized()
            return dict(ground=0)
        soft = np.zeros(len(faces), bool)
        for i, j in GREEN:
            soft[i:j] = True
        pts = np.array([[tuple(v) for v in p] for p, *_ in faces])
        hard = pts[~soft] if (~soft).any() else pts
        lo, hi = hard.min((0, 1)), hard.max((0, 1))
        k = np.array([min(1, want[0]/2/max(-lo[0], hi[0])), min(1, want[1]/2/max(-lo[1], hi[1])), want[2]/hi[2]])
        print("SCALED", name, k.round(2))
        ends = [(-want[0]/2-side, want[0]/2+side), (-want[1]/2-front, want[1]/2+side)]
        for (p, n, *_), green in zip(faces, soft):
            for i in range(3):
                v = np.array(p[i])*(1 if green else k)
                if green:
                    for c, (a, b) in enumerate(ends):
                        for end in (a, b):
                            room = .3*abs(end)
                            over = (v[c]-end)*np.sign(end)+room
                            if over > 0:
                                v[c] = end-np.sign(end)*room*np.exp(-over/room)
                    v[2] = min(v[2], want[2])
                v[2] = max(v[2], -skirt)
                p[i], n[i] = Vector(v), Vector(np.array(n[i])/(1 if green else k)).normalized()
        return dict(ground=0)
    return build


def outline(pts):
    """Distance to an outline in X and Z, negative inside."""
    P = np.array(pts, np.float32)
    Q = np.roll(P, -1, 0)
    def f(x, z):
        best, inside = np.full(len(x), 1e9, np.float32), np.zeros(len(x), bool)
        for (ax, az), (bx, bz) in zip(P, Q):
            ex, ez = bx-ax, bz-az
            t = np.clip(((x-ax)*ex+(z-az)*ez)/(ex*ex+ez*ez), 0, 1)
            best = np.minimum(best, (x-ax-ex*t)**2+(z-az-ez*t)**2)
            cross = (az > z) != (bz > z)
            if cross.any() and bz != az:
                inside ^= cross & (x < (bx-ax)*(z-az)/(bz-az)+ax)
        return np.sqrt(best)*np.where(inside, -1, 1)
    return f


def slab_of(pts, front, back, r=.15, rim=.34, deep=.06, foot=1.2, seed=0, wild=.05):
    """A cut stone after an outline, with worn edges and a rim around the smooth face where the words go."""
    flat = outline(pts)
    g = np.random.default_rng(seed)
    o = g.uniform(0, 6.28, 6)
    def f(p):
        x, y, z = p.T
        d = flat(x, z)+wild*(np.sin(x*2.3+o[0]+z*1.1)*np.sin(z*2.7+o[1])+.5*np.sin(x*5.1+z*4.3+o[2]))
        up = np.clip((z-foot)*3, 0, 1)
        face = front+((deep*np.clip((-d-rim)/.09, 0, 1)+.1*np.exp(-((d+rim+.04)/.055)**2))*up if rim else 0)
        rear = back+.05*np.sin(x*2+o[3])*np.sin(z*1.7+o[4])
        q = np.maximum(face-y, y-rear)
        a, b = np.maximum(d+r, 0), np.maximum(q+r, 0)
        return (np.minimum(np.maximum(d, q)+r, 0)+np.hypot(a, b)-r).astype(np.float32)
    return f


def chips(pts, front, back, n, seed, low=.8, size=(.13, .3)):
    """Bites out of the edges of a slab."""
    g, P, out = np.random.default_rng(seed+50), np.array(pts, float), []
    long = np.linalg.norm(np.roll(P, -1, 0)-P, axis=1)
    while len(out) < n:
        i = g.choice(len(P), p=long/long.sum())
        q = P[i]+(P[(i+1) % len(P)]-P[i])*g.uniform()
        if q[1] < low:
            continue
        y, r = (front, back)[int(g.uniform() < .4)], g.uniform(*size)
        out.append(S.boulder((q[0], y, q[1]), (r*2.2, r*1.7, r*2), 7, .04, .4, tuple(g.uniform(0, 90, 3))))
    return out


def rock(x, y, r, m=TOMBD, tris=110, flat=1.):
    hewn((x, y, r*.3*flat), (r*1.9, r*1.6, r*1.35*flat), m, tris, 30, 10, .12, .2, (u(-7, 7), u(-7, 7), u(0, 90)), 1)


def grass(x, y, h, n, spread=.6, m=GOLD, z=0.):
    """Blades that rise from one spot and bow outwards."""
    for i in range(n):
        a, out = i*137.5+u(-14, 14), ((i+.5)/n)**.7
        lean, tall, w = h*(.12+.42*out)*u(.8, 1.2), h*(1.02-.34*out)*u(.8, 1.08), .034*h**.4+.012
        with at((x+spread*.35*out*cos(rad(a)), y+spread*.35*out*sin(rad(a)), z-.06), (0, 0, a)):
            pts = [(0, 0, 1.), (lean*.22, tall*.5, 1.05), (lean*.62, tall*.88, .75), (lean*1.05, tall*.98, .4), (lean*1.35, tall*u(.84, .94), .04)]
            both([[(px, -w*k, pz), (px, w*k, pz)] for px, pz, k in pts], m[i % len(m)], 60, .008)


def heather(x, y, h, n, spread=.5, z=0., k=1.):
    """Upright spikes of small purple bells over a cushion of green."""
    for i in range(n):
        a, out = i*2.4+u(-.2, .2), ((i+.5)/n)**.6
        tall, r = h*(1.05-.4*out)*u(.84, 1.1), .1*k*u(.9, 1.15)
        lean = 34*out
        with at((x+spread*.5*out*cos(a), y+spread*.5*out*sin(a), z-.05), (-lean*sin(a), lean*cos(a), degrees(a))):
            sweep([(0, 0, 0), (0, 0, tall*.4)], .025*k, "ggreen:leaf", 3, caps=False)
            low, m = tall*.3, ("gheath:paper", "gheathL:paper", "gheathD:paper", "gheath:paper")[i % 4]
            long = tall-low
            lathe([(0, low)]+[(r*q, low+long*t) for q, t in ((1.05, .12), (.55, .3), (1.1, .42), (.5, .62), (.75, .74))]+[(0, tall)], m, n=4, angle=30)
    for i in range(max(4, n//3)):
        a = i*2.4+1
        with at((x+spread*.4*cos(a), y+spread*.4*sin(a), z-.05), (0, 0, degrees(a))):
            both([[(0, -.05*k, 0), (0, .05*k, 0)], [(.2*k, -.1*k, h*.3), (.2*k, .1*k, h*.3)], [(.42*k, -.01, h*.34), (.42*k, .01, h*.34)]], "ggreen:leaf", 60, .008)


def maple(at_, rot, s, m, both_=False):
    """One maple leaf with a fold along its middle."""
    with at(at_, rot, s):
        bm = bmesh.new()
        mid = bm.verts.new((0, .1, .1))
        vs = [bm.verts.new((x, y, -.16*abs(x)+(.0 if i % 2 else .05))) for i, (x, y) in enumerate(LOBES)]
        for a, b in zip(vs, vs[1:]+vs[:1]):
            bm.faces.new((mid, a, b))
            if both_:
                pass
        bm.normal_update()
        if sum(f.normal.z for f in bm.faces) < 0:
            bmesh.ops.reverse_faces(bm, faces=bm.faces)
        emit(bm, m, 60)


def fallen_leaves(spots, s=.4):
    for x, y, *z in spots:
        maple((x, y, (z[0] if z else 0)+.07), (u(-10, 10), u(-10, 10), u(0, 360)), s*u(.8, 1.2), rnd.choice(AUTUMN))


def creeper(line, n, size=.6, out=(0, -1, 0), wide=.5, m=("gleaf:paper", "gleafD:paper", "gleaf:paper", "gleafY:paper")):
    """Red ivy that climbs a wall along a line, leaves lie over each other like tiles."""
    P = [Vector(p) for p in curve(line, 5)]
    out = Vector(out).normalized()
    side = out.cross(Vector((0, 0, 1))).normalized()
    sweep(P, .08, "gwoodD:bark", 4)
    for i in range(n):
        t = (i+.5)/n*(len(P)-1)
        k = min(int(t), len(P)-2)
        p = P[k].lerp(P[k+1], t-k)+side*u(-wide, wide)+out*u(.12, .3)
        s = size*u(.7, 1.2)
        y = (Vector((0, 0, -1))+side*u(-.7, .7)+out*u(0, .25)).normalized()
        z = (out+Vector((0, 0, u(0, .4)))).normalized()
        x = y.cross(z).normalized()
        z = x.cross(y)
        turn = Matrix((x, y, z)).transposed().to_euler()
        maple(tuple(p), tuple(degrees(v) for v in turn), s, m[i % len(m)])


def lamp(x, y, z, w, h, m=IRON, low=False):
    """A six-sided lantern: foot, warm glass behind iron bars, a pointed hood and a ball. z: its bottom, h: to the top of the ball."""
    with at((x, y, z), (0, 0, 0), (w, w, h)):
        lathe([(0, 0), (.5, 0), (.5, .05), (.36, .08), (.36, .13), (.46, .15), (.46, .19), (0, .19)] if not low else [(0, 0), (.5, 0), (.46, .17), (0, .19)], m, n=6, angle=25)
        lathe([(.3, .19), (.42, .6)], "g_warm", n=6, angle=25)
        for i in range(6):
            a, b = i*pi/3, (i+.5)*pi/3
            sweep([(.335*cos(a), .335*sin(a), .18), (.45*cos(a), .45*sin(a), .62)], .045, m, 3 if low else 4, caps=False)
            r = .365*cos(pi/6)+.03
            if not low:
                sweep([(r*cos(b), r*sin(b), .19), ((r+.08)*cos(b), (r+.08)*sin(b), .6)], .016, m, 3, caps=False)
        lathe([(0, .6), (.52, .6), (.56, .63), (.5, .67), (.22, .82), (.2, .86), (0, .86)] if not low else [(0, .6), (.55, .62), (.22, .82), (.16, .87)], m, n=6, angle=25)
        lathe([(.2, .85), (.1, .88), (.12, .92), (.09, .97), (0, 1)], m, n=6 if low else 8, angle=80)


def bench_slab(c, size, m, tris, seed, k=.12, chips_=5):
    """A thick plate of stone with broken edges."""
    hewn(c, size, m, tris, 110, 0, k, 1, chips=chips_, cracks=1, wild=.012, seed=seed)


def face_stone(pts, y, out, m, b=.09):
    """A stone that sticks in a wall: its front with softened rims, without the back nobody sees. pts run anticlockwise in X and Z."""
    P = [Vector((x, z)) for x, z in pts]
    n = len(P)
    if sum(P[i].x*P[(i+1) % n].y-P[(i+1) % n].x*P[i].y for i in range(n)) < 0:
        P.reverse()
    inner = []
    for i, p in enumerate(P):
        d0, d1 = (p-P[i-1]).normalized(), (P[(i+1) % n]-p).normalized()
        inner.append(p+(Vector((-d0.y, d0.x))+Vector((-d1.y, d1.x)))*b)
    bm = bmesh.new()
    rows = [[bm.verts.new((p.x, yy, p.y)) for p in Q] for Q, yy in ((P, y), (P, y-out+b), (inner, y-out))]
    for r, q in zip(rows, rows[1:]):
        for i in range(n):
            bm.faces.new((r[i], r[(i+1) % n], q[(i+1) % n], q[i]))
    bm.faces.new(rows[-1])
    emit(bm, m, 50)


def front_box(x, y, z, w, d, h, m):
    face_stone([(x-w/2, z-h/2), (x+w/2, z-h/2), (x+w/2, z+h/2), (x-w/2, z+h/2)], y+d/2, d, m)


def wedge(cx, cz, rx, rz, t, a, b, y, out, m, gap=.03):
    """One stone of an arch in a wall that looks towards -Y."""
    a, b = a+gap, b-gap
    face_stone([(cx+(rx+k)*cos(q), cz+(rz+k)*sin(q)) for k, q in ((0, a), (t, a), (t, b), (0, b))], y, out, m)


def arch_ring(cx, cz, rx, rz, t, y, out, n, tones=(TOMBL, TOMB), key=True):
    for i in range(n):
        middle = key and i == n//2
        wedge(cx, cz, rx, rz, t*(1.25 if middle else 1), pi*i/n, pi*(i+1)/n, y, out*(1.25 if middle else 1), tones[i % len(tones)])


def leaded(x, y, z, w, h, stones=True, bars=3, n=7):
    """A lit window with a round top and small panes. y: the wall, z: its sill."""
    r = w/2
    up = h-r
    plate([(-r, 0), (r, 0)]+arcpts(r, 0, 180, 10, (0, up)), .12, "g_warm", (x, y, z), (90, 0, 0), 0)
    for i in range(1, bars):
        q = -r+w*i/bars
        plank(x+q, y-.16, z+(up+(r*r-q*q)**.5)/2, .13, .14, up+(r*r-q*q)**.5, IRON)
    rows = max(2, round(h/1.7))
    for i in range(1, rows):
        zz = h*i/rows
        half = r if zz < up else max(0, r*r-(zz-up)**2)**.5
        plank(x, y-.16, z+zz, half*2, .14, .13, IRON)
    if stones:
        arch_ring(x, z+up, r, r, .85, y+.05, .6, n)
        k = max(1, round(up/1.6))
        for s in sides2:
            for i in range(k):
                ww = 1.15 if i % 2 else .8
                front_box(x+s*(r+ww/2), y-.25, z+(i+.5)*up/k, ww-.04, .6, up/k-.06, (TOMBL, TOMB)[i % 2])
        box((x, y-.4, z-.3), (w+2.4, 1, .55), TOMBL, .1, seg=1)


def quoins(x, y, z0, z1, sx, sy, out=.35, long=2.5, short=1.6, high=1.85, tones=(TOMBL, TOMB)):
    """Bigger stones up a corner. x, y: the corner, sx, sy: where the outside is."""
    n = round((z1-z0)/high)
    h = (z1-z0)/n
    for i in range(n):
        a, b = (long, short) if i % 2 else (short, long)
        box((x+sx*(out-a/2), y+sy*(out-b/2), z0+(i+.5)*h), (a, b, h-.08), tones[i % 2], .1, seg=1)


def mint_edge(y, w=6., h=8.6, frame=TOMBL):
    """The mint light around the door of every safe house."""
    for s in sides2:
        plank(s*(w/2+.16), y, h/2, .32, .5, h, "g_mint")
    plank(0, y, h+.16, w+.64, .5, .32, "g_mint")


def barrow(m="gred:oldiron"):
    """The wheelbarrow of the keeper, 5 wide and 8 long, its wheel in front."""
    def ringed(w0, w1, y0, y1, z):
        k = .45
        return [(-w0+k, y0, z), (w0-k, y0, z), (w0, y0+k, z), (w1, y1-k, z), (w1-k, y1, z), (-w1+k, y1, z), (-w1, y1-k, z), (-w0, y0+k, z)]
    tray = [ringed(1, 1.1, -1.6, 1, 1.75), ringed(1.75, 2.1, -3.1, 1.6, 3.6), ringed(1.95, 2.3, -3.3, 1.8, 3.72), ringed(1.9, 2.25, -3.25, 1.75, 3.9), ringed(1.6, 1.95, -2.95, 1.45, 3.72), ringed(.9, 1, -1.5, .9, 1.95)]
    loft(tray, m, 32)
    with at((0, -2.75, .95), (0, 90, 0)):
        torus((0, 0, 0), .72, .23, "rubber:rubber", n=14, k=6)
        lathe([(.2, -.3), (.24, -.1), (.52, -.07), (.52, .07), (.24, .1), (.2, .3)], m, n=8)
        cyl((0, 0, 0), .1, 1.5, IRON, b=0, n=6)
    for s in sides2:
        sweep([(s*.62, -2.75, .95), (s*.8, -1.4, 1.6), (s*1.2, 1, 2), (s*1.65, 3.1, 2.75), (s*1.75, 4, 2.95)], [.12, .13, .14, .15, .17], "gwoodL:boards", 6)
        sweep([(s*1.76, 3.4, 2.83), (s*1.78, 4.05, 2.97)], .22, "rubber:rubber", 7)
        sweep([(s*1.1, .4, 1.9), (s*1.45, .9, -.05), (s*1.45, 1.5, -.05), (s*1.3, 1.5, 2.1)], .1, IRON, 5)
        sweep([(s*.62, -2.75, .95), (s*1.2, -2.3, 2.4)], .08, IRON, 5)


def can(x, y, k=1., turn=0):
    """A zinc watering can."""
    with at((x, y, 0), (0, 0, turn), k):
        lathe([(0, 0), (1.05, 0), (1.1, .1), (1, .2), (.95, 1.1), (1, 1.16), (.95, 1.22), (.88, 1.95), (.95, 2.02), (.86, 2.1), (.78, 1.95), (0, 1.8)], "gzinc:oldiron", n=14)
        sweep([(-.8, 0, .5), (-1.7, 0, 1.3), (-2.3, 0, 2.3)], [.24, .17, .13], "gzinc:oldiron", 7)
        with at((-2.32, 0, 2.34), (0, -42, 0)):
            lathe([(0, -.1), (.14, -.1), (.4, .25), (.38, .33), (0, .38)], "gzinc:oldiron", n=10)
        sweep(curve([(.9, 0, .5), (1.6, 0, 1.2), (1.3, 0, 2.3), (.4, 0, 2.7), (-.5, 0, 2.1)], 3), .09, "gzinc:oldiron", 5)


def shovel(x, y, h, lean=(0, 0, 0)):
    with at((x, y, 0), lean):
        plate([(-.62, 1.75), (-.6, .55), (-.3, .1), (0, -.1), (.3, .1), (.6, .55), (.62, 1.75), (.2, 1.95), (-.2, 1.95)], .12, "gzinc:oldiron", (0, .06, 0), (90, 0, 0), .03, 1)
        sweep([(0, 0, 1.5), (0, 0, h-.7)], .13, "gwoodL:boards", 6)
        sweep(curve([(0, 0, h-.75), (-.36, 0, h-.35), (-.36, 0, h), (.36, 0, h), (.36, 0, h-.35), (0, 0, h-.75)], 2), .1, "gwoodD:boards", 5)

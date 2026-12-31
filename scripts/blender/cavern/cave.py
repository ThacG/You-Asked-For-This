"""What everything in the cavern is made of: dripstone, boulders, chunky timber, rope, lanterns, crates, crystals, caps. Studs, Z up, front -Y."""
import json
import os
import sys

sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [here, os.path.join(here, "../shop"), os.path.join(here, "../boss_desk"), os.path.join(here, "../../materials")]
from woods import *
import kit
import hues

hues.add(kit)
OWN = os.path.dirname(os.path.abspath(__file__))
BOOK = json.load(open(os.path.join(OWN, "sheet.json")))["models"]
DRIP, DRIPD, DRIPL = "cdrip:drip", "cdripD:drip", "cdripL:drip"
ROCK, ROCKD, ROCKL, PALE, PALED, GRIT, GRITD = "crock:cavestone", "crockD:cavestone", "crockL:cavestone", "cpale:chalk", "cpaleD:chalk", "cgrit:grit", "cgritD:grit"
WOOD, WOODD, WOODL, WOODR, BOARD = "cwood:timbers", "cwoodD:timbers", "cwoodL:timbers", "cwoodR:timbers", "cboard:timbers"
IRON, IRONL, STEEL, BRASS, BRASSD, GOLD = "ciron:ironwork", "cironL:ironwork", "csteel:ironwork", "cbrass:brasswork", "cbrassD:brasswork", "cgold:brasswork"
ROPE, GLOW, GLEAM = "crope:roped", "g_warm", "g_mint"
TIPS, CRACKS, ROPES, GLOWS, CAPS = [], [], [], [], []


def world(p):
    return STACK[-1] @ Vector(p)


def tip(x, y, z, long):
    """Light shines through this end of a dripstone."""
    TIPS.append([*world((x, y, z)), long])


def crack(pts, wide=.05):
    CRACKS.append([[*world(p), wide*(1 if i < len(pts)-1 else .2)] for i, p in enumerate(pts)])


def fit(fn, name, skirt=.12):
    """Builds it and brings it to the size the game expects. On the ground it stands on 0, on a wall its back is at y 0 and its middle at 0, from a ceiling it hangs down from 0."""
    size, way = BOOK[name]["size"], BOOK[name].get("way", "ground")
    def build():
        [l.clear() for l in (TIPS, CRACKS, ROPES, GLOWS, CAPS)]
        kit.shade = (lambda tris,ground,reach:[(*t,[1,1,1]) for t in tris]) if name in ('HangingRoots', 'CaveMapBoard') else seen
        fn()
        pts = np.array([[tuple(v) for v in p] for p, *_ in kit.TRIS])
        lo, hi = pts.min((0, 1)), pts.max((0, 1))
        if way == "ground":
            lo[2] = 0
        k = np.array(size)/(hi-lo)
        to = np.array([-size[0]/2, -size[1]/2 if way != "wall" else -size[1], {"ground": 0, "wall": -size[2]/2, "ceiling": -size[2]}[way]])
        if name in ("HangingRoots", "CaveMapBoard"):
            # Flat wall backs at +depth/2, pivot under the centre of the mesh.
            to[1:] = (-size[1]/2, 0)
        print("SCALED", name, k.round(2))
        go = lambda v: (np.array(v)-lo)*k+to
        for p, n, *_ in kit.TRIS:
            for i in range(3):
                v = go(p[i])
                if way == "ground":
                    v[2] = max(v[2], -skirt)
                p[i], n[i] = Vector(v), Vector(np.array(n[i])/k).normalized()
        if CRACKS:                                               # every crack lies on the finished surface
            tree = kit.BVHTree.FromPolygons([tuple(v) for p, *_ in kit.TRIS for v in p], [(i, i+1, i+2) for i in range(0, len(kit.TRIS)*3, 3)])
            back = lambda v: tuple((np.array(v)-to)/k+lo)
            for i, line in enumerate(CRACKS):
                spots = [[*((1-t)*np.array(a)+t*np.array(b))] for a, b in zip(line, line[1:]) for t in np.arange(0, 1, .125)]+[line[-1]]
                CRACKS[i] = [[*back(tree.find_nearest(Vector(go(q[:3])))[0]), q[3]] for q in spots]
        turn = lambda v: [round(float(c), 3) for c in (lambda q: (q[0], q[2], -q[1]))(go(v))]           # height is the second number in the baked model
        out = os.path.join(sys.argv[sys.argv.index("--")+1], "../marks")
        os.makedirs(out, exist_ok=True)
        json.dump({"tips": [turn(t[:3])+[round(t[3]*k[2], 3)] for t in TIPS], "cracks": [[turn(q[:3])+[q[3]] for q in line] for line in CRACKS],
                   "ropes": [[turn(q) for q in line]+[r] for line, r in ROPES], "glows": [turn(q[:3])+[q[3]] for q in GLOWS],
                   "caps": [turn(q[:3])+[q[3]*k[0], q[4]*k[2], float((q[5]-lo[2])*k[2]+to[2])] for q in CAPS]}, open(os.path.join(out, name+".json"), "w"))
        return dict(ground=0 if way == "ground" else None)
    return build


def seen(tris, ground, reach):
    """Leaves out what nobody can ever see, then shades like the desert does."""
    solid = [t for t in tris if t[2] != "glass"]
    tree = kit.BVHTree.FromPolygons([tuple(v) for p, *_ in solid for v in p], [(i, i+1, i+2) for i in range(0, len(solid)*3, 3)])
    rays, out = kit._rays(120), []
    for t in tris:
        p = t[0]
        f = (p[1]-p[0]).cross(p[2]-p[0]).normalized()
        c = (p[0]+p[1]+p[2])/3
        if ground is not None and (max(v.z for v in p) <= 0 or (f.z < -.97 and c.z < .1)):
            continue
        k = min(7, 2+int(max((p[1]-p[0]).length, (p[2]-p[1]).length, (p[0]-p[2]).length)/1.2))
        spots = [c]+[c*.012+(p[0]*a+p[1]*b+p[2]*(k-a-b))*(.988/k) for a in range(k+1) for b in range(k+1-a)]
        if t[2] == "glass" or any(d.dot(f) > .05 and (d.z > -.75 or ground is None) and tree.ray_cast(q+f*.006, d, 300)[0] is None for q in spots for d in rays):
            out.append(t)
    return desert_big.soft_shade(out, ground, reach) if ground is not None else [(*t, [1, 1, 1]) for t in out]


def run(models):
    kit.shade = seen
    kit.run({n: fit(f, n) for n, f in models.items()})


# --- stone ---

def fringe(cx, cy, z, rx, ry, n, long, r, a0=0., a1=360., wild=.5, out=0.):
    """Drips that hang from a rim, as shapes. Angles from +X, -90 is the front."""
    got = []
    for i in range(n):
        a = rad(a0+(a1-a0)*(i+u(.25, .75))/n)
        l, w = long*u(1-wild, 1+wild*.6), r*u(.75, 1.2)
        x, y = cx+rx*cos(a), cy+ry*sin(a)
        x2, y2 = cx+(rx+out)*cos(a), cy+(ry+out)*sin(a)
        got.append(S.rod((x, y, z), (x2, y2, z-l), w, w*.12))
        tip(x2, y2, z-l, l)
    return got


def fluted(shape, cx, cy, n, deep=.1, wave=.5):
    """Runs of stone down the outside."""
    return lambda p: shape(p)+deep*(1-np.abs(np.sin(np.arctan2(p[:, 1]-cy, p[:, 0]-cx)*n/2+wave*np.sin(p[:, 2]*.7))))


def mite(x, y, h, r, lean=(0, 0), seed=0, flutes=7, z0=-.3):
    """One stalagmite: a blunt cone out of rings that grew on top of each other."""
    g = np.random.default_rng(seed+5)
    o = g.uniform(0, 6.28, 5)
    def f(p):
        z = p[:, 2]
        t = np.clip(z/h, 0, 1)
        px, py = p[:, 0]-x-lean[0]*t, p[:, 1]-y-lean[1]*t
        a = np.arctan2(py, px)
        w = r*((1-t**3.4)**.5)*(1-.42*t)+.02
        w = w*(1+.085*np.sin(z*3.4/max(.7, r)+o[0]+.9*np.sin(a*2+o[1])+.5*np.sin(a*3+o[3]))+.15*np.abs(np.sin(a*flutes/2+o[2]+.5*np.sin(z*.8)))-.07)
        d = (np.hypot(px, py)-w)*.8
        return np.maximum(np.maximum(d, z-h), z0-z).astype(np.float32)
    return f


def boulder(x, y, z, size, m=ROCK, tris=200, rot=None, faces=9, cracks=0, fine=None, chips=2, square=.55, wild=.05):
    hewn((x, y, z), size, m, tris, fine or max(26, min(90, int(tris**.5*2.4))), faces, .05*min(size)**.5, square, rot or (u(-12, 12), u(-12, 12), u(0, 90)), chips, cracks, (), wild, seed=int(abs(x*7+y*3)*5))


def on(shape, pts, out=8., axis=(0, 0)):
    """Brings points of a crack onto the surface: each one runs straight in towards the axis."""
    got = []
    pts = [tuple(Vector(a)+(Vector(b)-Vector(a))*(i/5)) for a, b in zip(pts, pts[1:]) for i in range(5)]+[pts[-1]]
    for x, y, z in pts:
        way = Vector((x-axis[0], y-axis[1], 0)).normalized()
        hit = S.touch(shape, tuple(Vector((x, y, z))+way*out), tuple(-way), out*2)
        got.append(hit or (x, y, z))
    return got


def foot(spots, m=(ROCK, ROCKD, ROCKL), tris=90):
    """Stones around the foot of something: (x, y, radius)."""
    for i, (x, y, r) in enumerate(spots):
        boulder(x, y, r*.42, (r*2, r*1.7, r*1.5), m[i % len(m)], int(tris*max(.6, min(1.6, r))), faces=7, chips=1)


# --- timber and iron ---

def beam(a, b, w, d=None, m=WOOD, bev=.09, seg=1, spin=0.):
    """A squared timber between two points. w is its width, d its depth."""
    a, b = Vector(a), Vector(b)
    q = (b-a).to_track_quat("Z", "Y").to_matrix().to_4x4()
    STACK.append(STACK[-1] @ Matrix.Translation((a+b)/2) @ q @ Matrix.Rotation(rad(spin), 4, "Z"))
    box((0, 0, 0), (w, d or w, (b-a).length), m, bev, seg=seg)
    STACK.pop()


def timber(c, size, m=WOOD, bev=.1, rot=(0, 0, 0), wild=.035, cuts=3, seg=1):
    """A squared timber with slightly uneven sides, longest along the axis that is longest."""
    k = max(range(3), key=lambda i: size[i])
    bm = kit._box(size)
    es = [e for e in bm.edges if abs((e.verts[0].co-e.verts[1].co)[k]) > size[k]*.9]
    bmesh.ops.subdivide_edges(bm, edges=es, cuts=cuts, use_grid_fill=True)
    seen_ = {}
    for v in bm.verts:
        key = round(v.co[k], 3)
        o = seen_.setdefault(key, [u(-wild, wild), u(-wild, wild), u(1-wild, 1+wild)])
        i, j = [q for q in range(3) if q != k]
        v.co[i], v.co[j] = v.co[i]*o[2]+o[0], v.co[j]*o[2]+o[1]
    bevel(bm, min(bev, min(size)*.4), seg, 40)
    with at(c, rot):
        emit(bm, m, 30, grain=k)


def boards(x0, x1, z0, z1, y, tones=(WOOD, WOODD, WOOD), n=5, thick=.3, up=True, gap=.04, b=.05):
    """Boards next to each other in the plane of x and z, their front at y."""
    span = (x1-x0 if up else z1-z0)/n
    box(((x0+x1)/2, y+thick*.6, (z0+z1)/2), (x1-x0-.06, thick*.5, z1-z0-.06), "cblack:timbers", 0, seg=1)       # no light between them
    for i in range(n):
        o = u(-.03, .03)
        if up:
            box((x0+(i+.5)*span, y+thick/2+o, (z0+z1)/2), (span-gap, thick, z1-z0), tones[i % len(tones)], b, seg=1)
        else:
            box(((x0+x1)/2, y+thick/2+o, z0+(i+.5)*span), (x1-x0, thick, span-gap), tones[i % len(tones)], b, seg=1)


def bolt(x, y, z, r=.16, m=BRASS, rot=(90, 0, 0)):
    """The head of a nail, looking to the front."""
    with at((x, y, z), rot):
        lathe([(r, 0), (r*.8, r*.45), (0, r*.62)], m, n=7, angle=80)


def rope(pts, r=.2, m=ROPE, closed=False, k=7, gap=.5):
    """A rope. Its strands are painted on when it is baked, along the line it leaves in the marks."""
    P = [Vector(p) for p in pts]+([Vector(pts[0])] if closed else [])
    Q = [P[0]]
    for a, b in zip(P, P[1:]):
        n = max(1, round((b-a).length/gap))
        Q += [a+(b-a)*(i/n) for i in range(1, n+1)]
    if m == ROPE:
        ROPES.append(([tuple(world(q)) for q in Q], r))
    sweep(Q[:-1] if closed else Q, r*1.05, m, k, closed=closed, angle=80)


def coil(x, y, z, w, n=2, r=.2, d=None):
    """Rope that is wound around a square post."""
    d = d or w
    for i in range(n):
        a, b, q = w/2+r*.72, d/2+r*.72, .28*w
        zz = z+(i-(n-1)/2)*r*1.85
        ring_ = [(sx*(a-(q if k != j else 0)), sy*(b-(q if k == j else 0)), zz+u(-.03, .03)) for sx, sy, j in ((1, 1, 0), (-1, 1, 1), (-1, -1, 0), (1, -1, 1)) for k in (0, 1)]
        rope([(x+px, y+py, pz) for px, py, pz in ring_], r, closed=True, gap=2)


def sag(a, b, drop, n=12):
    a, b = Vector(a), Vector(b)
    return [a+(b-a)*(i/n)-Vector((0, 0, drop*4*(i/n)*(1-i/n))) for i in range(n+1)]


def lantern(x, y, z, k=1., m=BRASSD, hook=0., closed=False):
    """An old lantern that hangs from z. Its light is a body of its own."""
    with at((x, y, z), scale=k):
        if hook:
            sweep([(0, 0, hook), (0, 0, -.1)], .05, m, 4)
        torus((0, 0, -.2), .2, .05, m, (90, 0, 0), n=8, k=4)
        lathe(([(0,-.36)] if closed else [])+[(.14, -.36), (.3, -.5), (.68, -.78), (.7, -.9), (.5, -.9)]+([(0,-.9)] if closed else []), m, n=6, angle=30)
        GLOWS.append([*world((0, 0, -1.4)), 3.1*k])
        lathe(([(0,-.88)] if closed else [])+[(.42, -.88), (.36, -2.02)]+([(0,-2.02)] if closed else []), GLOW, n=6, inside=False)
        for i in range(6):
            a = rad(i*60)
            beam((.52*cos(a), .52*sin(a), -.86), (.45*cos(a), .45*sin(a), -2.04), .1, .1, m, 0)
        for zz, rr in ((-1.44, .5),):
            torus((0, 0, zz), rr, .045, m, n=6, k=4)
        lathe([(0, -2.3), (.42, -2.3), (.6, -2.16), (.6, -2.0), (.4, -2.0)]+([(0,-2)] if closed else []), m, n=6, angle=30)


def strap(x, y, z, size=.62, m=IRON, side=1, front=-1):
    """An iron corner on a crate, on two faces."""
    box((x, y, z), (size, size, size), m, .05, seg=1)
    bolt(x, y+front*size/2, z, .09, STEEL)


def crate(c, size, turn=0., tones=(WOOD, WOODD), frame=WOODL, handles=False, full=True, diag=True, iron_=True, k=.28, lean=False):
    """Boards inside a frame, with iron at the corners. full False leaves it open."""
    w, d, h = size
    with at(c, (0, 0, turn)):
        inside = .22
        if full:
            box((0, 0, h/2+.04), (w-inside, d-inside, h-inside+.08), tones[0], 0, seg=1)
        else:
            for s in sides2:
                box((s*(w/2-.2), 0, h/2), (.2, d-inside, h-.1), tones[0], 0, seg=1), box((0, s*(d/2-.2), h/2), (w-inside, .2, h-.1), tones[0], 0, seg=1)
            box((0, 0, h*.4), (w-.3, d-.3, h*.75), "cstraw:hay", 0, seg=1)
        for s in range(4):
            a, b = (w, d) if s % 2 == 0 else (d, w)
            with at(rot=(0, 0, 90*s)):
                y = -b/2
                for zz in (k/2, h-k/2):
                    box((0, y+k*.3, zz), (a-k*1.1, k*.62, k), frame, .04, seg=1)
                for i in range(1, 4) if not lean or s in (0, 1, 3) else ():                        # joints between the boards
                    kit.box((0, y+inside/2-.005, k+(h-2*k)*i/4), (a-k*2, .03, .05), "cblack:timbers", 0, seg=1)
                if diag:
                    dx, dz = a/2-k, h/2-k
                    f = 1 if s % 2 else -1
                    box((0, y+.12, h/2), ((dx*dx+dz*dz)**.5*2-.1, .1, k*.9), frame, .03, (0, degrees(math.atan2(dz, dx))*f, 0), seg=1)
                if handles and s % 2 == handles % 2 and (s == 0 or not lean):
                    rope([(-a*.2, y-.02, h*.62), (-a*.19, y-.2, h*.5), (-a*.1, y-.3, h*.4), (a*.1, y-.3, h*.4), (a*.19, y-.2, h*.5), (a*.2, y-.02, h*.62)], .09, k=5, gap=.6)
                    for sx in sides2:
                        bolt(sx*a*.2, y+.1, h*.64, .15, IRONL)
        for sx in sides2:
            for sy in sides2:
                box((sx*(w/2-k/2), sy*(d/2-k/2), h/2), (k*1.06, k*1.06, h), frame, .04, seg=1)
                if iron_:
                    for zz in (k*.62, h-k*.62):
                        box((sx*(w/2-k*.5), sy*(d/2-k*.5), zz), (k*1.22, k*1.22, k*1.15), IRON, 0 if lean else .04, seg=1)
                        bolt(sx*(w/2-k*.5), -d/2-k*.2, zz, .07, STEEL) if sy < 0 and not lean else None
        if full:
            for i in range(3):
                box((0, (i-1)*(d-2*k)/3, h-.09), (w-1.3*k, (d-2*k)/3-.04, .14), tones[i % len(tones)], .02, seg=1)
            for s in sides2:
                box((0, s*(d/2-k/2), h-.04), (w-2*k, k, .12), frame, .03, seg=1)


# --- light of its own ---

def crystal(at_, way, r, h, seed=0, m="cviolet:crystal", tip_=.27, grow=1.12, bev=.05):
    """Six uneven sides that grow a little wider, and a point that sits off the middle."""
    g = random.Random(seed)
    ring6 = [((60*i+g.uniform(-9, 9)), g.uniform(.86, 1.08)) for i in range(6)]
    q = Vector(way).normalized().to_track_quat("Z", "Y").to_matrix().to_4x4()
    STACK.append(STACK[-1] @ Matrix.Translation(at_) @ q @ Matrix.Rotation(rad(g.uniform(0, 60)), 4, "Z"))
    bm = bmesh.new()
    top = h*(1-tip_)
    lo = [bm.verts.new((r/grow*k*cos(rad(a)), r/grow*k*sin(rad(a)), 0)) for a, k in ring6]
    hi = [bm.verts.new((r*k*cos(rad(a)), r*k*sin(rad(a)), top+g.uniform(-.09, .09)*h*(.5+tip_))) for a, k in ring6]
    p = bm.verts.new((r*g.uniform(-.22, .22), r*g.uniform(-.22, .22), h))
    for i in range(6):
        j = (i+1) % 6
        bm.faces.new((lo[i], lo[j], hi[j], hi[i])), bm.faces.new((hi[i], hi[j], p))
    bm.faces.new(lo[::-1])
    if bev and m[0] == "c":
        bevel(bm, r*bev, 1, 12)
    emit(bm, m, 9)
    STACK.pop()


def cap(x, y, z, h, r, lean=(0, 0), n=18, seed=0, thick=.62, gills=16, stem=.26):
    """A mushroom that shines: the cap is painted, the light comes from below it."""
    g = random.Random(seed)
    with at((x, y, z), (lean[0], lean[1], g.uniform(0, 60))):
        s, t = r*stem, r*thick
        b = h-t
        CAPS.append([*world((0, 0, b)), r, t, world((0, 0, 0)).z])
        lathe([(s*1.75, -.15), (s*1.4, h*.07), (s*1.14, h*.2), (s*.98, h*.42), (s*.98, b*.8), (s*1.3, b+r*.08)], "cmintL:fungus", n=max(7, n//2), angle=80)
        lathe([(s*1.1, b+r*.1), (r*.62, b+r*.03), (r*.93, b-r*.05)], GLEAM, n=n, inside=True)
        for i in range(gills):
            with at(rot=(0, 0, i*360/gills)):
                q = [[(s*1.2, 0, b+r*.1), (r*.9, 0, b-r*.05)], [(s*1.2, 0, b-r*.02), (r*.9, 0, b-r*.1)]]
                one(q[::-1], "cmintD:fungus"), one([[(v[0], .01, v[2]) for v in row] for row in q], "cmintD:fungus")
        o, rows = g.uniform(0, 6), []
        for rr, zz in ((.9, -.06), (.97, -.12), (1.0, .02), (.97, .16), (.88, .4), (.71, .66), (.47, .87), (.22, .97)):
            row = []
            for i in range(n):
                a = 2*pi*i/n
                wave = 1+(.045*sin(5*a+o)+.03*sin(8*a+o*2))*max(0, rr-.4)*1.6
                row.append((r*rr*wave*cos(a), r*rr*wave*sin(a), b+(t if zz > 0 else r)*zz-r*.03*(wave-1)*10*max(0, rr-.6)))
            rows.append(row+row[:1])
        rows.append([(0, 0, b+t)]*(n+1))
        bm = bmesh.new()
        for p, q in zip(rows, rows[1:]):
            for i in range(n):
                face = [p[i], p[i+1], q[i+1], q[i]] if q is not rows[-1] else [p[i], p[i+1], q[i]]
                bm.faces.new([bm.verts.new(v) for v in face])
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
        emit(bm, "cmint:fungus", 80)


def helmet(x, y, z, k=1.):
    """A yellow helmet with its lamp, looking to the front."""
    with at((x, y, z), scale=k):
        lathe([(1, 0), (.99, .22), (.88, .55), (.66, .8), (.36, .95), (0, 1)], "cyellow:plastic", n=16, angle=80, scale=(1, 1.08, .92))
        lathe([(.95, .1), (1.2, .03), (1.24, -.04), (1.16, -.09), (.9, -.02)], "cyellow:plastic", n=16, angle=60, scale=(1, 1.12, 1))
        sweep([(0, -1.02, .3), (0, -.82, .66), (0, -.4, .92), (0, 0, .99), (0, .5, .86), (0, 1, .3)], .13, "cyellowD:plastic", 5)
        lathe([(0, -.6), (.6, -.5), (.86, -.2), (.88, .05)], "cblack:plastic", n=12, angle=80)
        with at((0, -1.02, .36), (90, 0, 0)):
            lathe([(.42, -.2), (.44, .2), (.34, .28), (.3, .2)], IRONL, n=10), lathe([(0, .21), (.32, .21)], GLOW, n=10)


def awning(x0, x1, z, m, y=0., out=2.8, drop=2.2, n=None, hang=.95):
    """Striped cloth with a scalloped edge. m is a pair of colours."""
    s = (x1-x0)/n
    for i in range(n):
        a = x0+i*s
        rows = [[(a, y, z), (a+s, y, z)], [(a, y-out*.55, z-drop*.42), (a+s, y-out*.55, z-drop*.42)], [(a, y-out, z-drop), (a+s, y-out, z-drop)]]
        both(rows[::-1], m[i % 2], 70, .04)
        e, k = z-drop, hang
        e += .05
        fall = [(a, y-out-.02, e-k*.55), (a+s*.25, y-out-.03, e-k*.92), (a+s*.5, y-out-.03, e-k), (a+s*.75, y-out-.03, e-k*.92), (a+s, y-out, e-k*.55)]
        both([fall, [(a+s*t, y-out, e) for t in (0, .25, .5, .75, 1)]], m[i % 2], 70, .04)
    for x in (x0, x1):
        pts = [(y-.02, z), (y-out*.55, z-drop*.42), (y-out, z-drop), (y-.02, z-drop)]
        both([[(x, pts[0][0], pts[0][1]), (x, pts[1][0], pts[1][1])], [(x, pts[3][0], pts[3][1]), (x, pts[2][0], pts[2][1])]], m[0], 70, .02)

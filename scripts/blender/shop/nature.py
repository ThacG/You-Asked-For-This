"""Shared outdoor geometry. Studs, Z up."""
from kit import *

wood, pale, dark = "woodM:wood", "tan:wood", "woodD:wood"
iron, rust, rope = "gunmetal:metal", "brick:rust", "tan:canvas"
bone, ochre, clay = "cream:stone", "crust:stone", "copper:stone"
ivory, red, sea = "cream:paintwood", "brick:paintwood", "teal:paintwood"
canvas, stripe = "cream:canvas", "brick:canvas"
sand = "warmwall:sand"
sides2 = (-1, 1)
u = rnd.uniform


def fitted(fn, size, *args, base=-.4, reach=.55):
    """Match the placement envelope, including a skirt below the ground."""
    def build():
        first = len(TRIS)
        fn(*args)
        faces = TRIS[first:]
        pts = np.array([[tuple(v) for v in p] for p, *_ in faces])
        lo, hi = pts.min((0, 1)), pts.max((0, 1))
        scale = (np.array(size) - (0, 0, base)) / (hi - lo)
        offset = (-size[0]/2, -size[1]/2, base) - lo*scale
        for p, n, m, _ in faces:
            for i in range(3):
                p[i] = Vector(np.array(p[i])*scale + offset)
                n[i] = Vector(np.array(n[i])/scale).normalized()
        return dict(ground=None if base < -.5 else 0, reach=reach)
    return build


def plank(x, y, z, w, d, h, m=wood, b=0, rot=(0, 0, 0)):
    box((x, y, z), (w, d, h), m, b, rot, seg=1)


def ring(n):
    return [(cos(i*2*pi/n), sin(i*2*pi/n)) for i in range(n)]


def stone(x, y, z, w, d, h, m=ochre, n=10, power=.65, wear=.17):
    outline = [(math.copysign(abs(a)**power, a)*u(1-wear, 1+wear),
                math.copysign(abs(b)**power, b)*u(1-wear, 1+wear)) for a, b in ring(n)]
    dx, dy = u(-wear, wear), u(-wear, wear)
    loft([[(x+w*(a*r+dx*t)*.5, y+d*(b*r+dy*t)*.5, z+h*(t+u(-wear, wear)*.57+dx*a*.44))
           for a, b in outline] for t, r in ((0, .84), (.23, 1), (.71, .94), (1, .68))], m, 12)


def trunk(path, radii, m="bark:bark", n=7):
    sweep(path, radii, m, n, section=[(a*u(.94, 1.05), b*u(.94, 1.05)) for a, b in ring(n)])


def blade(path, widths, m):
    loft([[(x, y-w, z), (x, y, z+w*.42), (x, y+w, z), (x, y, z+w*.18)]
          for (x, y, z), w in zip(path, widths)], m, 18)


def grass(x, y, z, h, count=9):
    for i in range(count):
        with at((x+u(-.25, .25), y+u(-.25, .25), z), (0, 0, i*137), h*u(.6, 1)):
            blade([(0, 0, 0), (.17, 0, .64), (u(.28, .72), 0, u(.65, 1.1))],
                  [.045, .058, .004], rnd.choice(("moss:leaf", "rot:leaf", "tan:straw")))


def cliff(beach, variant):
    # The two end profiles share all heights and setbacks.
    h = 24 if beach else 26
    colours = (bone, "tan:stone", bone) if beach else ("brick:stone", clay, "brick:stone")
    start = len(TRIS)
    for k, (z, top) in enumerate(zip((-.4, 5, 8, 16, 18), (5, 8, 16, 18, h))):
        rows = []
        for i in range(11):
            x = -20+i*4
            t = sin(pi*i/10)
            a = t*(1.6*sin(i*1.65+variant)+u(-.9, .9))
            f = -5+a*.87 if i not in (0,10) else -6.55+(k % 2)*.65
            b = top + (((1.74 if beach else .84) if i in (0,10) else a*.52) if k == 4 else 0)
            rows.append([(x, f+.4, z-.25), (x, f-.45, z+.42), (x, f, b-.64),
                         (x, f+.7, b+.16), (x, 5, b+.16), (x, 7, z-.25)])
        loft(rows, colours[k % 3])
    for i in range(7):
        x = -15.7+5.12*i
        stone(x, -4.6, -.4, u(3, 6), 4, u(2, 12), colours[i % 3], 8)
        if beach:
            grass(x, 0, h-.97, 3.6, 6)
    # Fixed extrema keep neighbouring modules on the same seam.
    for p, _, _, _ in TRIS[start:]:
        for v in p:
            v.x = max(-20, min(20, v.x))
            v.y = max(-7, v.y)
            v.z = max(-.65, min(h+1.9 if beach else h+1, v.z))


def awning(w, depth, drop, a=stripe, b=canvas, count=10):
    for i in range(count):
        def edge(x):
            sag = .52*(1-(2*x/w)**2)
            return [(x, 0, 0), (x, -depth*.5, -drop*.62-sag*.65),
                    (x, -depth, -drop-sag), (x, -depth-.08, -drop-sag-.49),
                    (x, -depth+.01, -drop-sag-.49), (x, -depth+.08, -drop-sag-.06),
                    (x, -depth*.5, -drop*.62-sag*.65-.08), (x, 0, -.08)]
        loft([edge(w*(j/count-.5)) for j in (i, i+1)], a if i % 2 else b)


def crate(x, y, z, size, angle=0):
    with at((x, y, z), (0, 0, angle), size):
        plank(0, 0, .49, .94, .94, .98, wood)
        for s in sides2:
            for t in sides2:
                plank(s*.43, t*.49, .5, .105, .075, 1, pale)
            plank(0, s*.49, .49, 1.22, .06, .1, pale, rot=(0, 44*s, 0))
            plank(s*.43, 0, .99, .11, 1, .06, pale)


def walls(h, m, roof):
    """Front recessed for porches. Two high slit windows in the back."""
    plank(0, 0, -.15, 38, 38, .5, "tan:concrete")
    for s in sides2:
        plank(s*18.5, 2.5, h/2, 1, 31, h, m)
        plank(s*11, -13.5, h/2, 16, 1, h, m)
        plank(s*15, 18.5, h/2, 8, 1, h, m)
    plank(0, -13.5, (h+8.6)/2, 6, 1, h-8.6, m)
    plank(0, 18.5, h/2, 14, 1, h, m)
    for x in (-9, 9):
        plank(x, 18.5, 3.25, 4, 1, 6.5, m)
        plank(x, 18.5, (h+8.5)/2, 4, 1, h-8.5, m)
        plank(x, 18.45, 6.46, 4.4, 1.1, .19, roof)
    plank(0, 0, h+.3, 38, 38, .6, roof)


def shade_fixed(tris, ground, reach):
    """Bake contact shade on the existing vertices of long thin pieces."""
    import kit
    pts = [v for p, *_ in tris for v in p]
    faces = [(i, i+1, i+2) for i in range(0, len(pts), 3)]
    tree = BVHTree.FromPolygons(pts, faces, all_triangles=True)
    rays = kit._rays(24)
    result = []
    for p, n, m, g in tris:
        normal = (p[1]-p[0]).cross(p[2]-p[0]).normalized()
        if ground is not None and max(v.z for v in p) <= ground:
            continue
        mid = sum(p, Vector()) / 3
        outward = [d for d in rays if d.dot(normal) > .06]
        if not any(tree.ray_cast(q+normal*.015, d, 120)[0] is None
                   for q in [mid]+[v.lerp(mid, .03) for v in p] for d in outward):
            continue
        ao = []
        for v, k in zip(p, n):
            hits = sum(tree.ray_cast(v+k*.11, d, 1.1)[0] is not None for d in rays if d.dot(k) > .1)
            ao.append(max(.22, 1-hits/13))
        result.append((p, n, m, g, ao))
    return result


def run_outdoors(models, buildings, fixed=()):
    """Rooms need inward faces even where exterior visibility rays cannot reach."""
    import kit
    original = kit.shade

    def interior(tris, ground, reach):
        return [(p, n, m, g, [.78]*3) for p, n, m, g in tris]

    try:
        for name, fn in models.items():
            kit.shade = interior if name in buildings else shade_fixed if name in fixed else original
            kit.run({name: fn})
    finally:
        kit.shade = original

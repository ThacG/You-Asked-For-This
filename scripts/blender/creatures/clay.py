"""What all characters are shaped with: soft bodies, bent sheets such as peel, fins, cloth and hair, and drawing on a round body.

Built on kit.py (parts with bevels) and sculpt.py (S, soft forms from distances). Studs, Z up, front -Y."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from people import *  # noqa: F403
import numpy as np
import sculpt as S

S.kit.FAMILIES += ("scales", "feathers", "sack", "velvet", "alloy", "eye", "hay")      # finishes in scripts/materials/looks.py that only creatures ask for
UPRIGHT = (90, 0, 0)
HAND, PLAIN = "C:/Windows/Fonts/comicbd.ttf", "C:/Windows/Fonts/ariblk.ttf"
LID = "greyrockD:skin"                          # heavy grey eyelids, the mark of everything that has to work here


# ---------------------------------------------------------------- forms

def inter(*shapes, k=.15):
    """What all shapes have in common, with soft edges."""
    def f(p):
        d = shapes[0](p)
        for s in shapes[1:]:
            d = -S.smin(-d, -s(p), k)
        return d
    return f


def plane(at, n):
    """Everything behind a plane: n points out of the material."""
    at, n = np.array(at, np.float32), np.array(n, np.float32)
    n = n/np.linalg.norm(n)
    return lambda p: (p-at) @ n


def clay(shape, lo, hi, m, tris, tone=None, lines=(), fine=88, bands=(), keep=None, flat=.6):
    S.sculpt(shape, lo, hi, m, tris, fine, bands, flat, keep, tone, lines)


def front(shape, x, z, y=-6):
    """Where the front of a form is, seen from the viewer."""
    hit = S.touch(shape, (x, y, z), (0, 1, 0), 14)
    return hit[1] if hit else None


def spin(rows, m, n=20, wave=None, c=(0, 0, 0), deep=1.0, angle=70, caps=True, scale=1):
    """Like a lathe, (radius, height) rows, but the rim may wave: wave(angle, row number, height) is added to the radius, or (radius, height)."""
    bm = bmesh.new()
    rings = []
    for j, (r, z) in enumerate(rows):
        ring = []
        for i in range(n):
            a = 2*pi*i/n
            w = wave(a, j, z) if wave else 0
            w, up = w if isinstance(w, tuple) else (w, 0)
            ring.append(bm.verts.new(((r+w)*sin(a), -(r+w)*cos(a)*deep, z+up)))
        rings.append(ring)
    ms = list(m) if isinstance(m, (list, tuple)) else [m]
    for j, (a, b) in enumerate(zip(rings, rings[1:])):
        for i in range(n):
            bm.faces.new((a[i], a[(i+1) % n], b[(i+1) % n], b[i])).material_index = min(j, len(ms)-1)
    if caps:
        bm.faces.new(rings[0][::-1]).material_index = 0
        bm.faces.new(rings[-1]).material_index = len(ms)-1
    with at(c, (0, 0, 0), scale):
        emit(bm, ms, angle)


def sheet(grid, thick, m, back=None, edge=None, paint=None, angle=75):
    """A bent sheet through a grid of points, [row][column], closed all around. The front is where rows cross columns by the right hand.
    paint(row, column) picks from m if m is a list."""
    P = np.array([[tuple(q) for q in row] for row in grid], float)
    a, b = np.gradient(P, axis=0), np.gradient(P, axis=1)
    N = np.cross(b, a)
    N /= np.maximum(np.linalg.norm(N, axis=2), 1e-9)[..., None]
    t = np.array(thick, float) if not np.isscalar(thick) else np.full(P.shape[:2], float(thick))
    if t.ndim == 1:
        t = np.repeat(t[:, None], P.shape[1], 1)
    ms = list(m) if isinstance(m, (list, tuple)) else [m]
    mats = ms+[back or ms[0], edge or back or ms[0]]
    bm = bmesh.new()
    F = [[bm.verts.new(P[i, j]+N[i, j]*t[i, j]/2) for j in range(P.shape[1])] for i in range(P.shape[0])]
    B = [[bm.verts.new(P[i, j]-N[i, j]*t[i, j]/2) for j in range(P.shape[1])] for i in range(P.shape[0])]
    r, c = P.shape[0]-1, P.shape[1]-1

    def face(vs, i):
        vs = list(dict.fromkeys(vs))
        if len(vs) > 2:
            bm.faces.new(vs).material_index = i
    for i in range(r):
        for j in range(c):
            face((F[i][j], F[i][j+1], F[i+1][j+1], F[i+1][j]), paint(i, j) if paint else 0)
            face((B[i][j], B[i+1][j], B[i+1][j+1], B[i][j+1]), len(ms) if back or not paint else paint(i, j))
    for i in range(r):
        face((F[i][0], F[i+1][0], B[i+1][0], B[i][0]), len(ms)+1), face((F[i][c], B[i][c], B[i+1][c], F[i+1][c]), len(ms)+1)
    for j in range(c):
        face((F[0][j], B[0][j], B[0][j+1], F[0][j+1]), len(ms)+1), face((F[r][j], F[r][j+1], B[r][j+1], B[r][j]), len(ms)+1)
    emit(bm, mats, angle)


def rope(pts, r, m, turn=1.5, k=6):
    """A twisted cord."""
    P, T, X = frames(pts)
    bm, rows, run_ = bmesh.new(), [], 0
    for i, (p, t, x) in enumerate(zip(P, T, X)):
        run_ += (p-P[i-1]).length if i else 0
        y, a0 = t.cross(x), run_/r*turn/2
        rows.append([bm.verts.new(p+(x*cos(a0+2*pi*j/k)+y*sin(a0+2*pi*j/k))*r*(1.12 if j % 2 else .8)) for j in range(k)])
    for a, b in zip(rows, rows[1:]):
        for j in range(k):
            bm.faces.new((a[j], a[(j+1) % k], b[(j+1) % k], b[j]))
    bm.faces.new(rows[0][::-1]), bm.faces.new(rows[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, m, 80)


def tuft(c, rot, long, wide, m, bend=.35, n=4, flat=.45, steps=2):
    """A lock of hair, fur or feathers: starts at c, points up before it is turned, and curls towards -Y."""
    with at(c, rot):
        rows = []
        for j in range(steps+1):
            t = j/steps
            w = wide*(1-t**1.6)*(1+.35*t) if t < 1 else 0
            rows.append(((0, -bend*long*t*t, long*t), w))
        bm, rings = bmesh.new(), []
        for (x, y, z), w in rows:
            rings.append([bm.verts.new((x+w*cos(2*pi*i/n), y+w*flat*sin(2*pi*i/n), z)) for i in range(n)] if w else [bm.verts.new((x, y, z))])
        for a, b in zip(rings, rings[1:]):
            for i in range(n):
                vs = (a[i], a[(i+1) % n], b[(i+1) % n], b[i]) if len(b) > 1 else (a[i], a[(i+1) % n], b[0])
                bm.faces.new(vs)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        emit(bm, m, 85)


def coat(shape, spots, long, wide, m, lie=62, bend=.5, inside=.08, **k):
    """Locks lying on a form. spots: (point outside, direction towards the form, turn of the lock around that direction, size)."""
    for p, way, size in spots:
        hit = S.touch(shape, p, way, 9)
        if not hit:
            continue
        q = np.array(hit, np.float32)
        e = np.eye(3, dtype=np.float32)*.05
        n = np.array([(shape((q+d)[None])-shape((q-d)[None]))[0] for d in e])
        n = Vector((n/np.linalg.norm(n)).tolist())
        down = Vector((0, 0, -1)) if abs(n.z) < .93 else Vector((0, 1, 0))
        down = (down-n*down.dot(n)).normalized()
        axis = (n*cos(rad(lie))+down*sin(rad(lie))).normalized()           # out of the skin and hanging down
        side = axis.cross(n).normalized()
        m4 = Matrix((side, axis.cross(side), axis)).transposed()               # x, y, z of the lock, curling back to the skin
        if m4.determinant() < 0:
            m4 = Matrix((-side, axis.cross(side), axis)).transposed()
        STACK.append(STACK[-1] @ Matrix.Translation(Vector(hit)-n*inside) @ m4.to_4x4())
        tuft((0, 0, 0), (0, 0, 0), long*size, wide*size, m if isinstance(m, str) else rnd.choice(m), bend*(-1 if (m4.col[1]).dot(n) < 0 else 1), **k)
        STACK.pop()


# ---------------------------------------------------------------- drawing on a form

def onto(bm, skin_, m, lift=.012, fine=.22, angle=60):
    """Lay a flat drawing (x, z) on a surface. skin_(x, z) gives y. It follows the round of it."""
    bmesh.ops.triangulate(bm, faces=bm.faces)
    for _ in range(3):
        long = [e for e in bm.edges if e.calc_length() > fine]
        if not long:
            break
        bmesh.ops.subdivide_edges(bm, edges=long, cuts=1)
        bmesh.ops.triangulate(bm, faces=bm.faces)
    for v in bm.verts:
        y = skin_(v.co.x, v.co.z)
        v.co.y = (y if y is not None else 0)-lift
    bm.normal_update()
    if sum(f.normal.y*f.calc_area() for f in bm.faces) > 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    emit(bm, m, angle)


def drawing(outline):
    """A flat outline as a mesh in x and z."""
    bm = bmesh.new()
    bm.faces.new([bm.verts.new((x, 0, z)) for x, z in outline])
    return bm


def letters(s, c, size, font=PLAIN, tilt=0, spacing=1, fine=2):
    """Flat text as a mesh in x and z, to lay on a surface."""
    cu = bpy.data.curves.new("t", "FONT")
    cu.body, cu.size, cu.resolution_u, cu.align_x, cu.align_y, cu.space_character = s, size, fine, "CENTER", "CENTER", spacing
    cu.font = bpy.data.fonts.load(font, check_existing=True)
    o = bpy.data.objects.new("t", cu)
    bpy.context.collection.objects.link(o)
    dg = bpy.context.evaluated_depsgraph_get()
    dg.update()
    bm = bmesh.new()
    bm.from_mesh(o.evaluated_get(dg).to_mesh())
    bpy.data.objects.remove(o)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.004)
    mid = (max(v.co.x for v in bm.verts)+min(v.co.x for v in bm.verts))/2, (max(v.co.y for v in bm.verts)+min(v.co.y for v in bm.verts))/2
    q = rad(tilt)
    for v in bm.verts:
        x, z = v.co.x-mid[0], v.co.y-mid[1]
        v.co = (c[0]+x*cos(q)-z*sin(q), 0, c[1]+x*sin(q)+z*cos(q))
    return bm


def write(s, c, size, m, skin_, font=PLAIN, tilt=0, spacing=1, lift=.014, fine=2):
    onto(letters(s, c, size, font, tilt, spacing, fine), skin_, m, lift, 9)


def line(pts, r, m, skin_, k=5, n=3, lift=0):
    """A painted line, for smiles, seams and cracks."""
    pts = curve([(x, 0, z) for x, z in pts], n) if n > 1 else [(x, 0, z) for x, z in pts]
    out = [(x, (skin_(x, z) or 0)-lift, z) for x, _, z in pts]
    sweep(out, [r*.45]+[r]*(len(out)-2)+[r*.45], m, k, angle=80)


def smile(c, w, skin_, bow=1.0, r=.045):
    """bow 1 smiles, -1 worries."""
    x, z = c
    line([(x-w, z+.13*bow*w/.34), (x-w*.55, z-.05*bow*w/.34), (x, z-.12*bow*w/.34), (x+w*.55, z-.05*bow*w/.34), (x+w, z+.13*bow*w/.34)], r, "ink", skin_)


def dots(skin_, spots, m, lift=.012, n=7, way=1):
    """Freckles: (x, z, radius[, stretch])."""
    for x, z, r, *q in spots:
        bm = bmesh.new()
        t = q[0] if q else 1
        hub = [(x+r*cos(2*pi*i/n)*(1+.18*sin(3*i+x*9)), z+r*t*sin(2*pi*i/n)*(1+.18*cos(2*i+z*9))) for i in range(n)]
        ys = [skin_(a, b) for a, b in hub]
        mid = skin_(x, z)
        if mid is None or None in ys:
            bm.free()
            continue
        c = bm.verts.new((x, mid-lift*way*1.6, z))
        vs = [bm.verts.new((a, y-lift*way*.4, b)) for (a, b), y in zip(hub, ys)]
        for i in range(n):
            bm.faces.new((c, vs[i], vs[(i+1) % n]))
        bm.normal_update()
        if sum(f.normal.y for f in bm.faces)*way > 0:
            bmesh.ops.reverse_faces(bm, faces=bm.faces)
        emit(bm, m, 80)


def patch(c, w, h, m, skin_, thread="cream:cloth", tilt=0, lift=.03):
    """A piece of cloth sewn on by somebody in a hurry."""
    q, n = rad(tilt), 4
    turn = lambda x, z: (c[0]+x*cos(q)-z*sin(q), c[1]+x*sin(q)+z*cos(q))
    grid = []
    for i in range(n+1):
        row = []
        for j in range(n+1):
            x, z = turn(-w/2+w*j/n, -h/2+h*i/n)
            row.append((x, (skin_(x, z) or 0)-lift, z))
        grid.append(row)
    sheet(grid, .05, m)
    for k in range(3):
        t = -.32+.32*k
        for x, z, a in ((t*w, h/2, 90), (t*w, -h/2, 90), (w/2, t*h, 0), (-w/2, t*h, 0)):
            u, v = turn(x, z)
            y = (skin_(u, v) or 0)-lift*1.7
            box((u, y, v), (.17, .035, .04), thread, 0, (0, -(a+tilt+8*(k-1)), 0))


# ---------------------------------------------------------------- faces

def bead(c, r, m="snow", rot=(0, 0, 0), n=14):
    """An eyeball, with more corners in front than behind."""
    ball(c, r, m, rot, n)


def gaze(c, r, look=(0, 0), turn=0, flat=.8, size=.46, white="snow", m="ink", n=14):
    """A round cartoon eye with a pupil that lies on it and a glint."""
    with at(c, (0, 0, turn)):
        ball((0, 0, 0), (r*.95, r*flat, r), white, n=n)
        d = Vector((look[0], -1, look[1])).normalized()
        q = Vector((d.x*r*.95, d.y*r*flat, d.z*r))
        spinz, tip = math.degrees(math.atan2(d.x, -d.y)), math.degrees(math.asin(d.z))
        with at(q*.93, (-tip, 0, spinz)):
            ball((0, 0, 0), (r*size, r*.12, r*size*1.12), m, n=11)
            ball((-r*size*.36, -r*.1, r*size*.42), (r*.13, r*.04, r*.13), "snow", n=6)


def hood(c, r, m=LID, drop=12, turn=0, flat=.8, tilt=0, n=14, big=1.1):
    """A heavy upper lid with a rolled rim. drop turns it down over the eye."""
    prof = [(.9, .06), (.93, -.04), (1.02, -.055), (1.07, .04), (1.03, .28), (.86, .6), (.52, .87), (0, 1.0)]
    with at(c, (0, 0, turn)):
        with at((0, 0, 0), (drop, tilt, 0), (r*.95*big, r*flat*big*1.06, r*big)):
            lathe(prof, m, n=n, angle=80)


def grin(shape, c, w, h, deep=.4, open_=1.0):
    """A mouth cut into a form. Gives back the new form, the test for what is inside, and the line around it."""
    y = front(shape, *c)
    hole = S.ball((c[0], y-.02, c[1]), (w, deep, h))
    upper = plane((c[0], y, c[1]+h*.42), (0, .0, 1))                           # flat on top, round below
    hole = inter(hole, upper, k=.1)
    return S.cut(shape, hole, k=.05), hole


def tongue(c, w, m="pink:skin", rot=(0, 0, 0), long=.5):
    with at(c, rot):
        ball((0, 0, 0), (w, w*long*1.6, w*.36), m, n=11)


def normal(shape, p, e=.04):
    q = np.array(p, np.float32)
    n = np.array([(shape((q+d)[None])-shape((q-d)[None]))[0] for d in np.eye(3, dtype=np.float32)*e])
    return Vector((n/max(np.linalg.norm(n), 1e-9)).tolist())


def scales(shape, spots, r, flow, colour, lift=.05, n=5):
    """Overlapping scales on a form. spots: (point outside, direction towards the form). flow: where their round ends point. colour: a material or a test of the point."""
    for p, way in spots:
        hit = S.touch(shape, p, way, 9)
        if not hit:
            continue
        up = normal(shape, hit)
        d = Vector(flow(hit) if callable(flow) else flow)
        d = (d-up*d.dot(up))
        if d.length < .1:
            continue
        d.normalize()
        side = up.cross(d)
        c = Vector(hit)
        bm = bmesh.new()
        hub = bm.verts.new(c-d*r*.55-up*.03)
        rim = [bm.verts.new(c+(d*cos(a)*1.0+side*sin(a)*.95)*r+up*(lift*(.35+.65*cos(a)))) for a in (rad(-100+200*i/n) for i in range(n+1))]
        for i in range(n):
            bm.faces.new((hub, rim[i], rim[i+1]))
        bm.normal_update()
        if sum((f.normal for f in bm.faces), Vector()).dot(up) < 0:
            bmesh.ops.reverse_faces(bm, faces=bm.faces)
        emit(bm, colour(hit) if callable(colour) else colour, 80)


def around(c, r, levels, turn=0):
    """Points on an ellipsoid shell looking inwards, brick-wise: levels of (height angle, how many, from, to) in degrees, 0 is in front."""
    out = []
    for k, (h, n, a0, a1) in enumerate(levels):
        for i in range(n):
            a = rad(a0+(a1-a0)*(i+.5*(k % 2))/max(1, n)+turn)
            d = Vector((cos(rad(h))*sin(a), -cos(rad(h))*cos(a), sin(rad(h))))
            out.append((tuple(c[i_]+d[i_]*r[i_] for i_ in range(3)), tuple(-d)))
    return out


def yell(c, w, h, skin_, teeth_=0, tongue_=True, lip="ink", bow=.14):
    """An open mouth painted on a form: flat on top, round below, with a tongue and teeth that stand out a little."""
    x, z = c
    def mouth_(g):
        top = [(x-(w+g)*cos(rad(a)), z+(h*bow)*(-sin(rad(a)))*1.0+g+h*.42) for a in range(0, 181, 36)]
        low = [(x+(w+g)*cos(rad(a)), z+h*.42-(h+g)*sin(rad(a))) for a in range(18, 163, 18)]
        return top+low
    onto(drawing(mouth_(.035)), skin_, lip, .008, .3), onto(drawing(mouth_(-.01)), skin_, "darkred:skin", .02, .3)
    if tongue_:
        y = (skin_(x, z-h*.28) or 0)
        ball((x, y-.03, z-h*.3), (w*.52, .06, h*.24), "pink:skin", n=10)
    for k in range(teeth_):
        u = x+(k-(teeth_-1)/2)*w*1.55/teeth_
        y = skin_(u, z+h*.25) or 0
        box((u, y-.035, z+h*(.26-.05*(1-abs((u-x)/w)))), (w*1.45/teeth_, .06, h*.26), "snow:ceramic", .018, seg=1)


def bar(a, b, r, m, k=6):
    """A small round-ended stick, for sprinkles and straws."""
    a, b = Vector(a), Vector(b)
    d = (b-a).normalized()*r*.6
    sweep([a, a+d, b-d, b], [r*.55, r, r, r*.55], m, k, angle=80)


def one(f, q):
    """The value of a form at a single point."""
    return float(f(np.array([q], np.float32))[0])


def tones(*pairs):
    """Colours for clay: [(form, material)], the first form a point lies in wins. Use with lines=[the same forms]."""
    return lambda q: next((m for f, m in pairs if one(f, q) < 0), None)


def ring_of(n, r, z, deep=1.0, a0=0, a1=360, c=(0, 0)):
    return [(c[0]+r*sin(rad(a0+(a1-a0)*i/n)), c[1]-r*deep*cos(rad(a0+(a1-a0)*i/n)), z) for i in range(n+1)]


def pelt(form, c, r, n, long, wide, m, skip=None, lie=50, bend=.42, k=4, seed=1, **more):
    """Locks of fur spread evenly over a form. c and r are an ellipsoid around it. skip(x, y, z) leaves places bare, m may be a function of the place."""
    rr, byc = random.Random(seed), {}
    for i in range(n):
        h = 1-2*(i+.5)/n
        a, w = i*2.399963+rr.uniform(-.25, .25), (1-h*h)**.5
        d = Vector((w*sin(a), -w*cos(a), h))
        p = tuple(c[j]+d[j]*r[j]*1.5 for j in range(3))
        hit = S.touch(form, p, tuple((Vector(c)-Vector(p)).normalized()), 9)
        if hit and not (skip and skip(*hit)):
            byc.setdefault(m(*hit) if callable(m) else m, []).append((p, tuple((Vector(c)-Vector(p)).normalized()), rr.uniform(.8, 1.25)))
    for mat, spots in byc.items():
        coat(form, spots, long, wide, mat, lie, bend, .05, n=k, **more)


def hoop(form, c, up, n=20, far=3, a0=0, a1=360):
    """Points where a plane through c with the direction up cuts a form, all around, starting in front."""
    up = Vector(up).normalized()
    fore = Vector((0, -1, 0))
    fore = (fore-up*fore.dot(up)).normalized()
    side = up.cross(fore)
    out = []
    for i in range(n+1):
        a = rad(a0+(a1-a0)*i/n)
        d = fore*cos(a)+side*sin(a)
        hit = S.touch(form, tuple(Vector(c)+d*far), tuple(-d), far)
        out.append((Vector(hit) if hit else Vector(c), d))
    return out


def belt(form, c, up, wide, m, lift=.03, thick=.06, n=20, a0=0, a1=360, paint=None):
    """A strap around a form."""
    up = Vector(up).normalized()
    rows = [[tuple(p+d*lift) for p, d in hoop(form, Vector(c)+up*w, up, n, 3, a0, a1)] for w in (wide/2, 0, -wide/2)]
    sheet(rows, thick, m, None, None, paint, 60)


def peep(eye, r, look=(.0, 0), turn=12, flat=.86, size=.5, n=11, brow=None, tilt=0, high=1.42, thick=.055):
    """A pair of eyes, with brows if wanted. tilt turns the inner ends of the brows down (angry) or up."""
    x, y, z = eye
    for s in (-1, 1):
        gaze((s*x, y, z), r, (look[0]-s*.08, look[1]), s*turn, flat, size, n=n)
        if brow:
            with at((s*x, y, z), (0, 0, s*turn)):
                t = s*tilt
                sweep([(q*r*.9, -r*.5+abs(q)*r*.25, r*(high-.34*q*q)+q*r*t) for q in (-1, -.4, .3, 1)], [thick*.6, thick, thick, thick*.5], brow, 5)


def blinks(eye, r, m, turn=12, drop=-10):
    """The lids as a piece of their own, half shut as modelled."""
    def build():
        for s in (-1, 1):
            with at((s*eye[0], eye[1], eye[2]), (0, 0, s*turn)):
                with at((0, 0, 0), (drop, 0, 0), (r*1.07, r*1.04, r*1.1)):
                    lathe([(.95, .0), (1.02, -.03), (1.06, .05), (.9, .5), (.55, .86), (0, 1.0)], m, n=12, angle=80)
    return build

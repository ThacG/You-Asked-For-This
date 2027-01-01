"""Shared pieces of the tutorial models. Studs, Z up, front -Y. +X is towards the capsule.
Most of it comes from the kits of the hospital hall and of the items. Here is only cardboard, tape, chalk and books."""
import os
import sys

sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [here, os.path.join(here, "../boss_desk"), os.path.join(here, "../city"), os.path.join(here, "../../materials"), os.path.join(here, "../hospitalhall"), os.path.join(here, "../items")]
sys.path.insert(0, here)
import paints  # noqa: E402,F401
from hospkit import *  # noqa: E402,F403
import kit  # noqa: E402
from base import sheet, limb, star, wrap  # noqa: E402,F401  this also leaves out faces nobody can see

CARD, CARDD, CARDL, FLUTE, TAPE = "ccard:card", "ccardD:card", "ccardL:card", "cflute:card", "ctape:sheet"
WHITE, GREY, GREYD, INK, GOLD, GOLDD = "cwhite:gloss", "cgrey:gloss", "cgreyD:gloss", "cink:gloss", "cgold:gilt", "cgoldD:gilt"
CHALK, RED, STEEL = "cchalk:chalk", "cred:board", "csteel:gilt"


def up(x, z, w, h, back, deep, m, r=.3, b=.1, seg=3, bseg=1):
    """A box with round corners as seen from the front, its back at y=back. x, z: its middle."""
    with at((x, back, z), (90, 0, 0)):
        emit(rbox_bm((w, h, deep), r, b, seg, bseg), m)


def drum(rows, m, c=(0, 0, 0), rot=(0, 0, 0), n=20, angle=42, **o):
    lathe(rows, m, c, rot, n, angle=angle, **o)


def front(rows, m, x, z, y=0, n=24, angle=42):
    """A round thing that looks to the front. rows: (radius, how far it stands out from y)."""
    lathe(rows, m, (x, y, z), (90, 0, 0), n, angle=angle)


def grown(pts, by):
    """The same outline, larger by this much on every side."""
    n, out = len(pts), []
    area = sum(pts[i][0]*pts[(i+1) % n][1]-pts[(i+1) % n][0]*pts[i][1] for i in range(n))
    for i in range(n):
        a, p, c = (Vector(pts[k]) for k in (i-1, i, (i+1) % n))
        d, e = (p-a).normalized(), (c-p).normalized()
        q = Vector((d.y+e.y, -d.x-e.x))
        q = q.normalized()/max(.5, math.sqrt(max(0, (1+d.dot(e))/2)))*(1 if area > 0 else -1) if q.length > 1e-6 else Vector((0, 0))
        out.append(tuple(p+q*by))
    return out


def stroke(pts, r, m, y, h=.05):
    """A line drawn by hand on something that looks to the front. Its points are (x, z)."""
    P = [Vector(p) for p in pts]
    L, R = [], []
    for i, p in enumerate(P):
        t = (P[min(i+1, len(P)-1)]-P[max(i-1, 0)]).normalized()
        q = Vector((-t.y, t.x))*r*(1+.12*math.sin(i*2.3+p.x*3))
        L.append(tuple(p+q)), R.append(tuple(p-q))
    a, b = (P[0]-P[1]).normalized()*r*.7, (P[-1]-P[-2]).normalized()*r*.7
    xz([tuple(P[0]+a)]+R+[tuple(P[-1]+b)]+L[::-1], y, h, m, 0)


def blob(x, z, w, h, lobes, deep=.16, n=40, start=0., flat=0.):
    """A cloud or a tree top: a ring with round bumps, perhaps flat below."""
    out = []
    for i in range(n):
        a = 2*pi*i/n
        r = 1-deep+deep*abs(sin(lobes*a/2+start))*1.6
        out.append((x+w/2*r*cos(a), max(z+h/2*r*sin(a), z-h/2+flat*h)))
    keep = [p for i, p in enumerate(out) if (Vector(p)-Vector(out[i-1])).length > .02]
    return keep


def flutes(a, b, wide, m=FLUTE, step=.34, lift=.02, up_=(0, 0, 1)):
    """The wavy inside of cardboard along an edge from a to b: small dark triangles. wide: how thick the board is. up_: where the edge looks to."""
    A, Z, u = Vector(a), Vector(b), Vector(up_).normalized()
    way = (Z-A).normalized()
    s = way.cross(u).normalized()*wide*.36
    n = max(2, round((Z-A).length/step))
    bm = bmesh.new()
    for i in range(n):
        p, q = A+(Z-A)*(i+.1)/n+u*lift, A+(Z-A)*(i+.9)/n+u*lift
        k = 1 if i % 2 else -1
        bm.faces.new([bm.verts.new(v) for v in ((p-s*k, q-s*k, (p+q)/2+s*k) if k < 0 else (q-s*k, p-s*k, (p+q)/2+s*k))])
    bm.normal_update()
    for f in bm.faces:
        if f.normal.dot(u) < 0:
            f.normal_flip()
    emit(bm, m, 10, flat=True)


def tape(pts, wide, m=TAPE, way=(1, 0, 0), thick=.05):
    """A strip of tape along points, for example over an edge. way: across the strip. Its ends are torn."""
    P = [Vector(p) for p in pts]
    w = Vector(way).normalized()*wide/2
    rows = []
    for i, p in enumerate(P):
        end = i in (0, len(P)-1)
        t = (P[min(i+1, len(P)-1)]-P[max(i-1, 0)]).normalized()
        rows.append([tuple(p+w*k+(t*.09*(1 if j % 2 else -1)*min(1, wide) if end else Vector())) for j, k in enumerate((-1, -.5, 0, .5, 1))])
    sheet(rows, m, thick, 30)


def side_sheet(pts, half, m, b=.04):
    """A shape cut out of board as seen from the side. pts: (y, z), half: from x to x or a function of y and z that gives half the width."""
    if not callable(half):
        yz(pts, half[0], half[1], m, b)
        return
    bm = bmesh.new()
    l, r = ([bm.verts.new((s*half(y, z), y, z)) for y, z in pts] for s in (-1, 1))
    n = len(pts)
    bm.faces.new(l), bm.faces.new(r[::-1])
    for i in range(n):
        j = (i+1) % n
        bm.faces.new((l[i], r[i], r[j], l[j]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bevel(bm, b, 1, 25)
    emit(bm, m, 30)


def book(c, long, wide, high, cover, rot=0, back=True, corner="ccardL:board", band=GOLD, layers=7):
    """A closed book that lies on its back. long runs along y, its spine is at -x. c: the middle of its underside."""
    t, o = max(.16, high*.11), wide*.045
    x0, x1, y = -wide/2, wide/2, long/2
    with at(c, (0, 0, rot)):
        for z in (0, high-t):
            rbox(((x0*.5+.0+x1)/2+x0*.25, 0, z), (wide*1.0-wide*.02, long, t), cover, .22 if min(wide, long) > 3 else .1, t*.3, seg=2, bseg=1)
        n = 8                                                    # the round back
        r = [(x0+.02*wide+wide*.1*(1-math.cos(rad(a))), high/2+high/2*math.sin(rad(a))) for a in [-90+180*i/n for i in range(n+1)]]
        ring_ = [(x0+wide*.1-(wide*.1)*math.cos(rad(-90+180*i/n)), high/2+high/2*math.sin(rad(-90+180*i/n))) for i in range(n+1)]
        inner = [(x0+wide*.13-(wide*.06)*math.cos(rad(90-180*i/n)), high/2+(high/2-t*.9)*math.sin(rad(90-180*i/n))) for i in range(n+1)]
        plate(ring_[::-1]+inner[::-1], long-.02, cover, (0, y-.01, 0), (90, 0, 0), t*.25, 1)
        for k in (-.36, -.3, .3, .36):
            s = [(x0+wide*.1-(wide*.1+.05)*math.cos(rad(-80+160*i/n)), high/2+(high/2+.01)*math.sin(rad(-80+160*i/n))) for i in range(n+1)]
            s2 = [(x+.12, z) for x, z in s[::-1]]
            plate((s+s2)[::-1], long*.018, band, (0, long*k, 0), (90, 0, 0), 0, 1)
        a, b = x0+wide*.1, x1-o*1.6                              # the pages, in thin layers
        rows = []
        for i in range(layers):
            z0, z1 = t+(high-2*t)*i/layers, t+(high-2*t)*(i+1)/layers
            rows += [(0, z0), (.035*wide/5+.02, (z0*.82+z1*.18)), (.035*wide/5+.02, (z0*.18+z1*.82))]
        rows.append((0, high-t))
        yy = y-o*1.6
        bm = bmesh.new()
        loops = [[bm.verts.new(p) for p in ((a, -yy-i, z), (b+i, -yy-i, z), (b+i, yy+i, z), (a, yy+i, z))] for i, z in rows]
        for q, (lo, hi) in enumerate(zip(loops, loops[1:])):
            for i in range(3):
                bm.faces.new((lo[i], lo[i+1], hi[i+1], hi[i])).material_index = 1 if q % 3 != 1 else 0
        emit(bm, ["cpage:sheet", "cpageD:sheet"], 12)
        m = wide*.17                                              # a frame pressed into the cover, with a mark in its middle
        for s in (-1, 1):
            B((x0*.03+x1*.06+s*(wide/2-m), 0, high+.004), (wide*.014, long-2*m, .03), band, 0), B((x0*.03+x1*.06, s*(y-m), high+.004), (wide-2*m, wide*.014, .03), band, 0)
        for k, c_ in ((.15, band), (.1, cover), (.055, band)):
            plate([(x0*.03+x1*.06+wide*k*cos(rad(90*i)), wide*k*1.5*sin(rad(90*i))) for i in range(4)], .03+(.15-k)*.1, c_, (0, 0, high-.01), b=0)
        if corner:
            k = min(long, wide)*.16
            for s in (-1, 1):
                for z, h in ((high-.02, .05), (-.0, .03)):
                    plate([(x1-wide*.01-k, s*(y-.01)), (x1-wide*.01, s*(y-k)), (x1-wide*.01, s*(y-.01))], h, corner, (0, 0, z), b=0)
                B((x1-wide*.01+.01, s*(y-k/2), high-t/2), (.04, k, t*.9), corner, 0)
                B((x1-wide*.01-k/2, s*(y+.005), high-t/2), (k, .04, t*.9), corner, 0)


def pencil(long, across, m="cpencil:gloss", md="cpencilD:gloss", tip=.16, n=6):
    """A pencil along x with its point at +x, lying on one of its six sides."""
    r = across/2
    flat_ = r*math.cos(pi/6)
    a, b = -long/2, long/2
    def hexa(k, start=0):
        return [(k*math.sin(rad(60*i+30+start)), k*math.cos(rad(60*i+30+start))) for i in range(6)]
    ferr, rub, cone = a+long*.13, a+long*.055, b-long*tip
    with at((0, 0, flat_)):
        bm = bmesh.new()
        r0, r1 = [[bm.verts.new((x, y, z)) for y, z in hexa(r)] for x in (ferr, cone)]
        for i in range(6):
            j = (i+1) % 6
            bm.faces.new((r0[i], r0[j], r1[j], r1[i])).material_index = i % 2
        bm.faces.new(r0)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        emit(bm, [m, md], 10)
        # the wood: the paint ends in a wavy line
        k = 24
        rows = []
        bm = bmesh.new()
        hexr = lambda t: flat_/math.cos(t % (pi/3)-pi/6)
        r2, r3, r4, r5 = [], [], [], []
        for i in range(k):
            t = 2*pi*i/k
            q = hexr(t)
            wave = (q-flat_)/(r-flat_)
            r2.append(bm.verts.new((cone-.002, q*math.cos(t), q*math.sin(t))))
            r3.append(bm.verts.new((cone+long*tip*(.05+.16*wave), q*.985*(1-.05-.16*wave+.02)*math.cos(t), q*.985*(1-.05-.16*wave+.02)*math.sin(t))))
            r4.append(bm.verts.new((b-long*tip*.3, r*.29*math.cos(t), r*.29*math.sin(t))))
        end = bm.verts.new((b, 0, 0))
        r5 = [bm.verts.new((b-long*tip*.03, r*.05*math.cos(2*pi*i/k), r*.05*math.sin(2*pi*i/k))) for i in range(k)]
        for i in range(k):
            j = (i+1) % k
            bm.faces.new((r2[i], r2[j], r3[j], r3[i])).material_index = 0
            bm.faces.new((r3[i], r3[j], r4[j], r4[i])).material_index = 1
            bm.faces.new((r4[i], r4[j], r5[j], r5[i])).material_index = 2
            bm.faces.new((r5[i], r5[j], end)).material_index = 2
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        emit(bm, [m, "cpencilW:crate", INK], 40)
        w = flat_*.965
        rows = [(w*.9, 0)]
        for i in range(4):                                       # the metal with its rings
            z = (ferr-rub)*(.08+.235*i)
            rows += [(w, z), (w*1.03, z+(ferr-rub)*.05), (w*1.03, z+(ferr-rub)*.1), (w*.95, z+(ferr-rub)*.15)]
        rows += [(w*1.0, ferr-rub), (w*1.0, ferr-rub+long*.006), (w*.9, ferr-rub+long*.006)]
        lathe(rows, "cferr:gilt", (rub, 0, 0), (0, 90, 0), 20, angle=30)
        l = rub-a
        lathe([(0, 0), (w*.6, 0), (w*.82, l*.12), (w*.92, l*.4), (w*.92, l+.05)], "crubber:sheet", (a, 0, 0), (0, 90, 0), 18, angle=50)

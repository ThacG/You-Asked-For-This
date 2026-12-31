"""Short words for the office hall. 1 unit is 1 stud, Z up, front -Y, like everywhere. Names of colours are in colours.py.
"t_*" materials are flat tiled surfaces with coordinates in studs, so the game can give them another picture: wall, floor, felt, planks."""
import os
import sys

sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [here, os.path.join(here, "../boss_desk"), os.path.join(here, "../../materials")]
import kit
from kit import *  # noqa: F403
import colours

colours.add()
kit.FAMILIES = kit.FAMILIES + ("felt", "board", "gilt", "pine")
TILE = {"t_wall": 8.0, "t_floor": 8.0, "t_felt": 10.0, "t_planks": 16.0, "t_cover": 10.0}
kit.TILED.update(TILE)
_slot = kit.slot
kit.slot = lambda m: "Tile_"+m[2:] if m in TILE else _slot(m)
V, VD, TE, BL, PL = "oviolet:board", "ovioletD:board", "oteal:felt", "oblue:board", "oplum:felt"
BR, BRD, PINE, PINED = "obrass:gilt", "obrassD:gilt", "opost:pine", "opostD:pine"
CLIP, DESK, DESKD = "oclip:satin", "odesk:wood", "odeskD:wood"
colours.looks.FINISH["satin"] = colours.looks.Finish("leather_white", 2, .99, (.2, .4), 0, .3, "F4ECFF", .1)
kit.FAMILIES += ("satin",)


def seen(tris, ground, reach):
    """Leaves out what nobody can ever see. The shade comes from the baked surface, so nothing is cut up for it."""
    solid = [t for t in tris if t[2] != "glass"]
    bvh = BVHTree.FromPolygons([tuple(v) for p, *_ in solid for v in p], [(3*i, 3*i+1, 3*i+2) for i in range(len(solid))])
    rays, out = kit._rays(160), []
    for p, n, m, g in tris:
        f = (p[1]-p[0]).cross(p[2]-p[0]).normalized()
        c = (p[0]+p[1]+p[2])/3
        if ground is not None and f.z < -.97 and c.z < ground+.05:
            continue
        k = min(8, 2+int(max((p[1]-p[0]).length, (p[2]-p[1]).length, (p[0]-p[2]).length)/1.2))
        spots = [c]+[c*.012+(p[0]*a+p[1]*b+p[2]*(k-a-b))*(.988/k) for a in range(k+1) for b in range(k+1-a)]
        if m in TILE or m == "glass" or any(d.dot(f) > .05 and bvh.ray_cast(q+f*.006, d, 400)[0] is None for q in spots for d in rays):
            out.append(([Vector(v) for v in p], [Vector(v) for v in n], m, g, [1, 1, 1]))
    return out


kit.shade = seen


def quad(a, b, c, d, m):
    """A flat panel, corners against the clock as seen from its front."""
    bm = bmesh.new()
    bm.faces.new([bm.verts.new(p) for p in (a, b, c, d)])
    emit(bm, m)


def B(c, size, m, b=.08, rot=(0, 0, 0), seg=1):
    box(c, size, m, b, rot, seg)


def F(pts, h, m, y=0, b=.06, seg=1, z=0, x=0):
    """An outline seen from the front, its back at y, h thick towards the viewer."""
    plate(pts, h, m, (x, y, z), (90, 0, 0), b, seg)


def rounded(w, z0, z1, r, n=4, low=0):
    """A panel seen from the front with round upper corners, and round lower ones if low is their radius."""
    x = w/2
    top = arcpts(r, 0, 90, n, (x-r, z1-r))+arcpts(r, 90, 180, n, (-x+r, z1-r))
    return top+(arcpts(low, 180, 270, n, (-x+low, z0+low))+arcpts(low, 270, 360, n, (x-low, z0+low)) if low else [(-x, z0), (x, z0)])


def holed(outer, inner, h, m, y, b=.12, seg=1):
    """An outline with an opening, h thick, its back at y."""
    bm = plate_bm(outer, h, b, seg)
    cut = plate_bm(inner, h+2)
    bmesh.ops.translate(cut, vec=(0, 0, -1), verts=cut.verts)
    with at((0, y, 0), (90, 0, 0)):
        emit(carve(bm, [(cut, 0)]), m)


def clip(long, wide, r, m=CLIP, k=6, n=5):
    """A paper clip lying in XZ around the middle, long along X. One bent wire."""
    a, b, c = wide/2, wide/2*.76, wide/2*.52
    x = long/2
    p = [(-x*.42, -c), (x-a-.12, -c)]
    p += [(x-a-.12+c*cos(rad(t)), c*sin(rad(t))) for t in range(-60, 61, 30)]
    p += [(x-a-.12, c), (-x+a, c+(b-c)*.5)]
    mid = (c+(b-c)*.5-b)/2
    q = (c+(b-c)*.5+b)/2
    p += [(-x+a+q*cos(rad(t)), mid+q*sin(rad(t))) for t in range(120, 241, 30)]
    p += [(-x+a, -b), (x-a, -a+(a-b)*.2)]
    p += [(x-a+a*.96*cos(rad(t)), a*.96*sin(rad(t))) for t in range(-60, 61, 30)]
    p += [(x-a, a*.96), (-x*.5, a*.96)]
    lift = lambda i: (0 if i < 8 else r*.0)
    sweep([(u, lift(i), v) for i, (u, v) in enumerate(p)], r, m, k, angle=80)


def screw(c, r, m=BRD, rot=(90, 0, 0)):
    with at(c, rot):
        cyl((0, 0, .05), r, .22, m, b=.05, n=12)
        B((0, 0, .17), (r*1.5, r*.26, .03), "oink", 0, (0, 0, 35))


def disc(r, n=12):
    return [(r*cos(rad(360*i/n)), r*sin(rad(360*i/n))) for i in range(n)]


def models(table):
    args = sys.argv[sys.argv.index("--")+1:]
    for name, fn in table.items():
        if len(args) > 1 and name not in args[1:]:
            continue
        rnd.seed(name)
        opts = fn() or {}
        kit.export(name, args[0], **{"ground": None, **opts})

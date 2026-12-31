"""Shared pieces of the school hall. Studs, Z up, front -Y."""
from town import *  # noqa: F403
import kit
import paints  # noqa: F401

kit.FAMILIES += tuple(k for k in ("shbrass", "shwoodf", "shgloss", "velvet", "shbeam", "shstage") if k not in kit.FAMILIES)

NAVY, NAVYD, NAVYL = "shnavy:shgloss", "shnavyD:coat", "shnavyL:shgloss"
CREAM, CREAMD, YELLOW = "shcream:shgloss", "shcreamD:coat", "shyellow:shgloss"
RED, REDD, REDL = "shred:velvet", "shredD:velvet", "shredL:velvet"
WOOD, WOODL, WOODD, OAK = "shwood:shwoodf", "shwoodL:shwoodf", "shwoodD:shwoodf", "shoak:shwoodf"
GOLD, GOLDL, GOLDD = "shgold:shbrass", "shgoldL:shbrass", "shgoldD:shbrass"
STEEL, STEELD = "shsteel:shiny", "shsteelD:shiny"
WHITE, BLACK = "shwhite:coat", "shblack:coat"


def B(c, size, m, b=.08, rot=(0, 0, 0), seg=1):
    box(c, size, m, b, rot, seg=seg)


def span(x0, x1, y0, y1, z0, z1, m, b=.08):
    box(((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), (x1 - x0, y1 - y0, z1 - z0), m, b, seg=1)


def face(pts, m, angle=30, flat=True):
    """One flat face, anticlockwise seen from the side that shows."""
    bm = bmesh.new()
    bm.faces.new([bm.verts.new(p) for p in pts])
    emit(bm, m, angle, flat=flat)


def tile(o, u, v, w, h, m, rise=.14, chamfer=.14):
    """A raised tile: o its middle on the wall, u along, v up; it stands out along u x v."""
    o, u, v = Vector(o), Vector(u).normalized(), Vector(v).normalized()
    n = u.cross(v)
    base = [o + u * (sx * w / 2) + v * (sy * h / 2) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    top = [o + n * rise + u * (sx * (w / 2 - chamfer)) + v * (sy * (h / 2 - chamfer)) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    face(top, m)
    for i in range(4):
        j = (i + 1) % 4
        face([base[i], base[j], top[j], top[i]], m)


def rod(a, b, r, m, k=6):
    sweep([a, b], r, m, k)


def grid(rows, m, flip=False, angle=55):
    """A smooth sheet through rows of points (rows go up, points go to the right: faces -Y)."""
    bm = bmesh.new()
    vs = [[bm.verts.new(p) for p in r] for r in rows]
    for a, b in zip(vs, vs[1:]):
        for i in range(len(a) - 1):
            q = [a[i], a[i + 1], b[i + 1], b[i]]
            bm.faces.new(q[::-1] if flip else q)
    emit(bm, m, angle)

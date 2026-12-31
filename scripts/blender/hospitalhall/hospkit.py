"""Shared pieces of the hospital hall. Studs, Z up, front -Y."""
from town import *  # noqa: F403
import kit
import paints  # noqa: F401

kit.FAMILIES += tuple(k for k in ("hhgloss", "hhseat", "hhbrush") if k not in kit.FAMILIES)

WHITE, CREAM, CREAMD = "hhwhite:hhgloss", "hhcream:hhgloss", "hhcreamD:hhgloss"
TEAL, TEALD, TEALL, MINT, MINTD = "hhteal:hhgloss", "hhtealD:hhgloss", "hhtealL:hhgloss", "hhmint:hhgloss", "hhmintD:hhgloss"
ORANGE, ORANGED = "hhorange:hhgloss", "hhorangeD:hhgloss"
STEEL, STEELD = "hhsteel:hhbrush", "hhsteelD:hhbrush"
RED, REDD = "hhred:hhgloss", "hhredD:hhgloss"
PANE, BLACK, DARK, YELLOW = "hhpane:hhbrush", "hhblack:rubber", "hhdark:hhgloss", "hhyellow:hhgloss"
SEAT, SEATD = "hhteal:hhseat", "hhtealD:hhseat"
GLASS, LAMP = "glass", "g_warm"
SQ = [(1, 1), (-1, 1), (-1, -1), (1, -1)]
OCT = [(1, .5), (.5, 1), (-.5, 1), (-1, .5), (-1, -.5), (-.5, -1), (.5, -1), (1, -.5)]


def B(c, size, m, b=.08, rot=(0, 0, 0), seg=1):
    box(c, size, m, b, rot, seg=seg)


def span(x0, x1, y0, y1, z0, z1, m, b=.08, seg=1):
    box(((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), (x1 - x0, y1 - y0, z1 - z0), m, b, seg=seg)


def face(pts, m, angle=30):
    """One flat face, anticlockwise seen from the side that shows."""
    bm = bmesh.new()
    bm.faces.new([bm.verts.new(p) for p in pts])
    emit(bm, m, angle, flat=True)


def xz(pts, back, thick, m, b=.06, seg=1):
    """An outline (x, z) that stands upright, its back at y=back and thick towards the front."""
    plate(pts, thick, m, (0, back, 0), (90, 0, 0), b, seg)


def yz(pts, x0, x1, m, b=.05):
    """An outline (y, z) seen from the side, from x0 to x1."""
    plate(pts, x1 - x0, m, (x0, 0, 0), (90, 0, 90), b, 1)


def rr(w, h, r, n=3, c=(0, 0)):
    """Rounded rectangle, anticlockwise."""
    out = []
    for i, (sx, sy) in enumerate(((1, 1), (-1, 1), (-1, -1), (1, -1))):
        out += arcpts(r, 90 * i, 90 * i + 90, n, (c[0] + sx * (w / 2 - r), c[1] + sy * (h / 2 - r)))
    return out


def dots(r, n, c=(0, 0)):
    return [(c[0] + r * cos(2 * pi * i / n), c[1] + r * sin(2 * pi * i / n)) for i in range(n)]


def frame_xz(outer, inner, depth, m, y=0.0, b=.1):
    """A flat frame between two outlines (x, z) with the same number of points, from y towards the front."""
    n = len(outer)
    bm = bmesh.new()
    rings = [[bm.verts.new((x, yy, z)) for x, z in pts] for pts, yy in ((outer, y), (outer, y - depth), (inner, y - depth), (inner, y))]
    for a, c in zip(rings, rings[1:] + rings[:1]):
        for i in range(n):
            j = (i + 1) % n
            bm.faces.new((a[i], a[j], c[j], c[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bevel(bm, b, 1, 40)
    emit(bm, m, 30)


def fine(pts, step):
    """The same closed outline with more points, so that it can follow a curve."""
    out = []
    for a, b in zip(pts, pts[1:] + pts[:1]):
        k = max(1, round((Vector(b) - Vector(a)).length / step))
        out += [tuple(Vector(a).lerp(Vector(b), i / k)) for i in range(k)]
    return out


def patch(pts, fn, m, lift, way, rings=3, base=-.04, mid=None, angle=60):
    """A flat outline (u, v) laid on a curved surface: fn(u, v, lift) gives the point, way is roughly where it looks."""
    mid = mid or (sum(p[0] for p in pts) / len(pts), sum(p[1] for p in pts) / len(pts))
    bm = bmesh.new()
    rows = [[bm.verts.new(fn(*p, base)) for p in pts]]
    for k in range(rings):
        s = 1 - k / rings
        rows.append([bm.verts.new(fn(mid[0] + (u - mid[0]) * s, mid[1] + (v - mid[1]) * s, lift)) for u, v in pts])
    tip = bm.verts.new(fn(*mid, lift))
    n = len(pts)
    for a, b in zip(rows, rows[1:]):
        for i in range(n):
            j = (i + 1) % n
            bm.faces.new((a[i], a[j], b[j], b[i]))
    for i in range(n):
        bm.faces.new((rows[-1][i], rows[-1][(i + 1) % n], tip))
    bm.normal_update()
    if sum((f.normal * f.calc_area() for f in list(bm.faces)[n:]), Vector()).dot(Vector(way)) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    emit(bm, m, angle)


def quarter(profile, m, n=12, c=(0, 0, 0), angle=35):
    """A closed section (radius, height) spun through a quarter turn from +X to +Y, closed at both ends."""
    lathe(list(profile) + [profile[0]], m, c, n=n, arc=90, angle=angle)
    area = sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(profile, profile[1:] + profile[:1]))
    p = profile if area > 0 else profile[::-1]
    with at(c):
        face([(r, 0, z) for r, z in p], m)
        face([(0, r, z) for r, z in p[::-1]], m)


def wheel(c, r, w, m=BLACK, n=10):
    """A castor wheel that rolls along y."""
    cyl(c, r, w, m, (0, 90, 0), .1, n)
    cyl(c, r * .5, w + .08, STEEL, (0, 90, 0), 0, 8)

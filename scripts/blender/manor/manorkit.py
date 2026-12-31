"""Shared pieces of the mansion hall. Studs, Z up, front -Y."""
from town import *  # noqa: F403
import kit
import paints  # noqa: F401

kit.FAMILIES += tuple(k for k in ("mnbrass", "mnwalnut", "velvet", "mnplate") if k not in kit.FAMILIES)

WOOD, WOODD, WOODL = "mnwood:mnwalnut", "mnwoodD:mnwalnut", "mnwoodL:mnwalnut"
GOLD, GOLDD, GOLDL = "mngold:mnbrass", "mngoldD:mnbrass", "mngoldL:mnbrass"
PLUM, PLUMD, PLUML = "mnplum:velvet", "mnplumD:velvet", "mnplumL:velvet"
STONE, STONED, STONEL = "mnstone:carved", "mnstoneD:carved", "mnstoneL:carved"
STEEL, STEELD = "mnsteel:shiny", "mnsteelD:shiny"
CREAM, WHITE, BLACK = "mncream:coat", "mnwhite:coat", "mnblack:coat"
FLAME = "g_warm"


def B(c, size, m, b=.08, rot=(0, 0, 0)):
    box(c, size, m, b, rot, seg=1)


def span(x0, x1, y0, y1, z0, z1, m, b=.08):
    """A box given by its two ends."""
    box(((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), (x1 - x0, y1 - y0, z1 - z0), m, b, seg=1)


def face(pts, m, angle=30):
    """One flat face, anticlockwise seen from the side that shows."""
    bm = bmesh.new()
    bm.faces.new([bm.verts.new(p) for p in pts])
    emit(bm, m, angle, flat=True)


def twoface(pts, m, thick=.04):
    """A sheet that is seen from both sides."""
    a = [Vector(p) for p in pts]
    n = sum(((a[i] - a[0]).cross(a[i + 1] - a[0]) for i in range(1, len(a) - 1)), Vector()).normalized()
    face([p + n * thick for p in a], m)
    face([p - n * thick for p in a][::-1], m)


def xz(pts, back, thick, m, b=.06):
    """An outline (x, z) that stands upright, its back at y=back and thick towards the front."""
    plate(pts, thick, m, (0, back, 0), (90, 0, 0), b, 1)


def disc(x, z, y, rx, rz, m, thick=.08, n=10):
    xz([(x + rx * cos(2 * pi * i / n), z + rz * sin(2 * pi * i / n)) for i in range(n)], y, thick, m, 0)


SQ = [(1, 1), (-1, 1), (-1, -1), (1, -1)]


def rail(pts, r, m=WOOD):
    """A square moulded bar along a path."""
    sweep(pts, r * 1.3, m, section=SQ, angle=30)


def rod(a, b, r, m=GOLD, n=6):
    sweep([a, b], r, m, n)


def ball_(p, r, m=GOLDL, sub=1):
    ico(p, r, m, sub, angle=80)


def baluster(x, y, z, h=2.0, m=WOODL, r=1.0, n=6):
    lathe([(.3 * r, z), (.18 * r, z + h * .12), (.38 * r, z + h * .36), (.15 * r, z + h * .74), (.28 * r, z + h)], m, (x, y, 0), n=n, angle=50)


def flame(x, y, z, k=1.0, n=5):
    """A small pointed candle flame that shines."""
    lathe([(0, z), (.2 * k, z + .24 * k), (.22 * k, z + .42 * k), (.1 * k, z + .72 * k), (0, z + 1.0 * k)], FLAME, (x, y, 0), n=n)


def candle(x, y, z, h=1.2, r=.22, k=1.0, n=6):
    """Wax on a little dish, with its flame."""
    lathe([(0, z), (r * 1.9, z + .14), (r * 1.6, z + .26), (0, z + .26)], GOLDL, (x, y, 0), n=n)
    lathe([(r, z + .24), (r, z + h), (0, z + h + .06)], CREAM, (x, y, 0), n=n, angle=50)
    flame(x, y, z + h, k, max(4, n - 1))

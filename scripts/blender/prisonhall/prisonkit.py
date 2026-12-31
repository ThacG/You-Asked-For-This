"""Shared pieces of the prison hall. Studs, Z up, front -Y."""
from town import *  # noqa: F403
import kit
import math
import paints  # noqa: F401

STONE, STONEL, STONED = "pstone:concrete", "pstoneL:concrete", "pstoneD:concrete"
DARK, DARKD = "pdark:paint", "pdarkD:paint"
ORANGE, ORANGED, OCLOTH = "porange:paint", "porangeD:paint", "porange:cloth"
YELLOW, RED, REDD = "pyellow:paint", "pred:plastic", "predD:plastic"
WHITE, CREAM, TILE, BLACK = "pwhite:ceramic", "pcream:cloth", "ptile:ceramic", "pblack:rubber"
LAMP = "g_warm"
SQ = [(1, 1), (-1, 1), (-1, -1), (1, -1)]


def pill(a, b, r, m, k=6):
    """A straight round bar."""
    sweep([a, b], r, m, k=k)


def octa(rows, m, n=8, turn=22.5):
    """A faceted body over (radius, height) points; a flat side faces the front."""
    lathe(rows, m, n=n, start=turn, angle=30)


def ball_(p, r, m, sub=1):
    ico(p, r, m, sub)


def dome(p, r, h, m, n=12):
    lathe([(r, 0), (r * .97, h * .35), (r * .82, h * .68), (r * .52, h * .9), (0, h)], m, p, n=n, angle=60)


def lantern(p, way=(0, -1), s=1.0, seg=1):
    """A caged lamp on a wall: p is on the wall, way points out of it."""
    x, y, z = p
    ox, oy = way
    cx, cy = x + ox * .32 * s, y + oy * .32 * s
    box((cx, cy, z), (.62 * s, .62 * s, .95 * s), LAMP, .1 * s, seg=seg)
    for dz in (-.6, .6):
        box((cx, cy, z + dz * s), (.82 * s, .82 * s, .26 * s), DARKD, .08 * s, seg=seg)


def frame_xz(outer, inner, depth, m, y=0.0, b=.1):
    """A flat frame in the XZ plane between two outlines with the same number of points, extruded from y towards the front."""
    n = len(outer)
    bm = bmesh.new()
    rings = []
    for pts, yy in ((outer, y), (outer, y - depth), (inner, y - depth), (inner, y)):
        rings.append([bm.verts.new((x, yy, z)) for x, z in pts])
    for a, c in zip(rings, rings[1:] + rings[:1]):
        for i in range(n):
            j = (i + 1) % n
            bm.faces.new((a[i], a[j], c[j], c[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bevel(bm, b, 1, 40)
    emit(bm, m, 30)

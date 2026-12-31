"""Shared pieces of the station hall. Studs, Z up, front -Y (Roblox reads that as +Z, the front of a piece in shared/Furniture)."""
import sys
from pathlib import Path
import bmesh
from mathutils import Vector, noise
HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE.parent / 'boss_desk'), str(HERE.parent / 'city'), str(HERE.parents[1] / 'materials')]
import kit  # noqa: E402
from kit import *  # noqa: F401,F403,E402
from kit import at, emit, cos, sin, pi, rad, rnd, bevel  # noqa: E402
import tones  # noqa: E402
import paints  # noqa: E402,F401
tones.add(kit)

METAL, METALL, METALD, DEEP = "shmetal:coat", "shmetalL:coat", "shmetalD:coat", "shdeep:ironwork"
WHITE, WHITED, ORANGE, ORANGED = "shwhite:coat", "shwhiteD:coat", "shorange:coat", "shorangeD:coat"
GOLD, GOLDD, INK = "shgold:coat", "shgoldD:coat", "shink:coat"
AMBER, MINT, CYAN, PINK, WARM = "g_yellow", "g_mint", "g_cyan", "g_pink", "g_warm"


def face(pts, m, flat=True):
    """One flat face, anticlockwise seen from the side that shows."""
    bm = bmesh.new()
    bm.faces.new([bm.verts.new(p) for p in pts])
    emit(bm, m, 30, flat=flat)


def octagon(x0, x1, z0, z1, c):
    return [(x0 + c, z0), (x1 - c, z0), (x1, z0 + c), (x1, z1 - c), (x1 - c, z1), (x0 + c, z1), (x0, z1 - c), (x0, z0 + c)]


def ring(outer, inner, front, back, m, b=.15, seg=1, mi=None):
    """A frame in the wall plane: two outlines of (x, z) with as many points each, from y = front to y = back."""
    bm = bmesh.new()
    o = [[bm.verts.new((x, y, z)) for x, z in outer] for y in (front, back)]
    i = [[bm.verts.new((x, y, z)) for x, z in inner] for y in (front, back)]
    n = len(outer)
    for k in range(n):
        j = (k + 1) % n
        bm.faces.new((o[0][k], o[0][j], i[0][j], i[0][k]))
        bm.faces.new((o[1][j], o[1][k], i[1][k], i[1][j]))
        bm.faces.new((o[0][j], o[0][k], o[1][k], o[1][j]))
        f = bm.faces.new((i[0][k], i[0][j], i[1][j], i[1][k]))
        f.material_index = 1 if mi else 0
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bevel(bm, b, seg)
    emit(bm, [m, mi] if mi else m, 30)


def slabxz(pts, front, back, m, b=.12, seg=1):
    """An outline of (x, z), standing in the wall plane, from y = front to y = back."""
    plate(pts, back - front, m, (0, back, 0), (90, 0, 0), b, seg)


def slabyz(pts, x0, x1, m, b=.1, seg=1):
    """An outline of (y, z) seen from the side, from x0 to x1."""
    plate(pts, x1 - x0, m, (x0, 0, 0), (90, 0, 90), b, seg)


def post(x, y, z0, z1, r, m=GOLD, n=6, knob=None, base=None):
    cyl((x, y, (z0 + z1) / 2), r, z1 - z0, m, b=0, n=n)
    if base:
        cyl((x, y, z0 + .15), r * 1.6, .3, base, b=0, n=n)
    if knob:
        ico((x, y, z1 + knob * .6), knob, m, 1)


def rod(a, b, r, m, k=6):
    sweep([a, b], r, m, k=k)


def bolt(p, r=.12, m=GOLD, way="-y"):
    cyl(p, r, .14, m, (90, 0, 0) if way == "-y" else (0, 0, 0), 0, 6)

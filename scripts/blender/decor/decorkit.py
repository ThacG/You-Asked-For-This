"""Shared pieces of the ten decorations. Front -Y, Z up. Modelled several times as large as in the game, go.py makes them small, see FIT."""
import sys
from pathlib import Path
HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent / 'gear')]
from gearkit import *  # noqa: F403,E402
import tints  # noqa: E402
import tones as _tones  # noqa: E402

_tones.add(kit)  # noqa: F405
kit.FAMILIES += tuple(k for k in tints.KINDS if k not in kit.FAMILIES)  # noqa: F405
CREAM, YEL, YELD, ORA, ORAD = 'dcream:dglaze', 'dyel:dglaze', 'dyelD:dglaze', 'dorange:dglaze', 'dorangeD:dglaze'
GOLD, SPRING, PURPLE = 'dgold:dshine', 'dsteel:dshine', 'dpurple:dshine'
SKIN, NOSE, HAIR, SUIT, WHITE, TIE, BLACK = 'dskin:dglaze', 'dnose:dglaze', 'dhair:dglaze', 'dsuit:dcloth', 'dwhite:dglaze', 'dred:dglaze', 'dblack:dglaze'
PLINTH, WOOD, WOODL, WOODD, CONE = 'dplinth:dgrain', 'dwood:dgrain', 'dwoodL:dgrain', 'dwoodD:dgrain', 'dcone:dgrain'
TERRA, SOIL, LEAF, STEM, PLASTER = 'dterra:dclay', 'dsoil:dearth', 'dleaf:dleafy', 'dstem:dleafy', 'dplaster:dpaper'
PAPER, FOLDER, OLIVE, OLIVED, HOLE, COFFEE = 'dpaper:dpaper', 'dfolder:dpaper', 'dolive:dcoat', 'doliveD:dcoat', 'dhole:dpaper', 'dcoffee:dglaze'


def coil(z0, z1, r, turns, k, m=SPRING, n=8):
    sweep([(r * cos(2 * pi * i / n), r * sin(2 * pi * i / n), z0 + (z1 - z0) * i / (n * turns)) for i in range(int(n * turns) + 1)], k, m, 6, angle=100)


def ringlet(c, a, b, r, m=GOLD, rot=(0, 0, 0), n=8, k=5):
    """One link of a chain, standing in XZ."""
    with at(c, rot):
        sweep([(a * cos(2 * pi * i / n), 0, b * sin(2 * pi * i / n)) for i in range(n)], r, m, k, closed=True, angle=80)


def sheet_(rows, m, thick=.08, angle=60):
    """A leaf: a grid of points with a front, a back and a rim."""
    bm = bmesh.new()
    V = [[Vector(p) for p in r] for r in rows]
    a, b = len(V), len(V[0])
    N = [[(V[min(i + 1, a - 1)][j] - V[max(i - 1, 0)][j]).cross(V[i][min(j + 1, b - 1)] - V[i][max(j - 1, 0)]).normalized() for j in range(b)] for i in range(a)]
    top, low = ([[bm.verts.new(V[i][j] + N[i][j] * s * thick / 2) for j in range(b)] for i in range(a)] for s in (1, -1))
    for i in range(a - 1):
        for j in range(b - 1):
            bm.faces.new((top[i][j], top[i + 1][j], top[i + 1][j + 1], top[i][j + 1]))
            bm.faces.new((low[i][j], low[i][j + 1], low[i + 1][j + 1], low[i + 1][j]))
    rim = [(i, 0) for i in range(a)] + [(a - 1, j) for j in range(1, b)] + [(i, b - 1) for i in range(a - 2, -1, -1)] + [(0, j) for j in range(b - 2, 0, -1)]
    for (i, j), (p, q) in zip(rim, rim[1:] + rim[:1]):
        bm.faces.new((top[i][j], low[i][j], low[p][q], top[p][q]))
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.004)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, m, angle)

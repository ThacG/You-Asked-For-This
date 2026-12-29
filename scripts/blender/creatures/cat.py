"""The office cat, assistant to nobody: a fat grey tabby on all fours with a blue tie, after concept picture A.

Ten pieces in one shared space (feet on z 0, front towards -Y), so the game can turn each piece around its joint. The lids turn too.
Stripes are faces of the mesh in a darker fur, so nothing is painted. The joints are repeated in src/run/shared/CreatureArt.luau.
Usage: ../boss_desk/make.sh build ../creatures/cat.py, with BOSSDESK set to the output folder.
"""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "boss_desk"))
from kit import *  # noqa: F403

FUR, STRIPE, CREAM = "fur", "furD", "cream"
COATS = [FUR, STRIPE, CREAM]
SMOOTH = 34


def piece(build):
    def run_():
        build()
        return dict(ground=None, reach=1.1, grad=.1)
    return run_


def coat(rings, paint, n, caps=True):
    """Skin over rings of (centre, half width, half height, tilt back). paint(ring, side) picks the fur: side is 1 on top and -1 below."""
    bm = bmesh.new()
    rows = []
    for (x, y, z), w, h, tilt in rings:
        a = rad(tilt)
        rows.append([bm.verts.new((x + w * sin(2 * pi * (i + .5) / n), y + h * cos(2 * pi * (i + .5) / n) * sin(a), z + h * cos(2 * pi * (i + .5) / n) * cos(a))) for i in range(n)])
    for j, (a, b) in enumerate(zip(rows, rows[1:])):
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i])).material_index = paint(j, cos(2 * pi * (i + 1) / n), sin(2 * pi * (i + 1) / n))
    if caps:
        bm.faces.new(rows[0][::-1]).material_index = paint(0, 0, 0)
        bm.faces.new(rows[-1]).material_index = paint(len(rows) - 2, 0, 0)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, COATS, SMOOTH)


def body():
    # rump to chest. Every second ring is a stripe over the back, the belly is cream.
    side = [(2.42, .5, .55), (2.2, .98, 1.0), (1.78, 1.3, 1.26), (1.38, 1.45, 1.36), (1.1, 1.5, 1.4), (.62, 1.52, 1.4), (.34, 1.5, 1.38), (-.14, 1.45, 1.34), (-.4, 1.41, 1.3), (-.84, 1.32, 1.24), (-1.2, 1.18, 1.14), (-1.55, .9, .94), (-1.8, .5, .6)]
    coat([((0, y, 1.9 - .08 * (y > .5) + .06 * (y < -.8)), w * 1.1, h * 1.07, -14 * (y < 1.5)) for y, w, h in side],
         lambda j, up, x: 2 if up < -.62 or (j >= 10 and up < .55) else (1 if j in (1, 3, 5, 7) and up > (-.1 if j in (3, 5) else .2) else 0), 16)
    # tie: a band, a knot, a blade that lies on the chest and a gold star
    lathe([(1.16, -.13), (1.24, 0), (1.16, .13)], "blue", (0, -1.16, 2.46), (56, 0, 0), 14, angle=30, scale=(1, .92, 1))
    with at((0, -2.16, 1.94), (-10, 0, 0)):
        plate([(-.24, .2), (.24, .2), (.16, -.2), (-.16, -.2)], .3, "blue", (0, 0, 0), (90, 0, 0), .05, 1)
        plate([(-.16, -.16), (.16, -.16), (.36, -1.0), (0, -1.36), (-.36, -1.0)], .14, "blue", (0, .04, 0), (90, 0, 0), .04, 1)
        plate([(.25 * sin(rad(36 * i)) * (1 if i % 2 == 0 else .5), -.78 + .25 * cos(rad(36 * i)) * (1 if i % 2 == 0 else .5)) for i in range(10)], .1, "yellow", (0, -.06, 0), (90, 0, 0), 0)


EYE = (.52, -2.56, 3.08)


def head():
    # a wide loaf of a face: cream cheeks below, fur above, no neck
    rows = [(-1.02, .62, .56), (-1.2, 1.02, .84), (-1.55, 1.24, .98), (-1.95, 1.27, .98), (-2.25, 1.14, .88), (-2.48, .86, .68), (-2.6, .46, .36)]
    coat([((0, y, 2.82), w * 1.09, h * 1.06, -8) for y, w, h in rows], lambda j, up, x: 2 if up < -.1 and j >= 2 or (j == 5 and abs(x) < .5 and up < .3) else (1 if j in (1, 3) and up > .8 or (j == 2 and abs(x) > .97) else 0), 16)
    for s in (-1, 1):
        ball((s * .44, -2.36, 2.5), (.54, .36, .4), CREAM, (0, 0, s * 12), 9)                       # cheeks that hang
        with at((s * .74, -1.5, 3.55), (-8, s * 22, s * -8)):                                          # ears
            loft([[(-.46, .16, -.1), (.46, .16, -.1), (.46, -.18, -.1), (-.46, -.18, -.1)], [(-.05, .06, .62), (.05, .06, .62), (.05, -.02, .62), (-.05, -.02, .62)]], FUR)
            plate([(-.27, .04), (.27, .04), (0, .46)], .06, "pink", (0, -.15, 0), (81, 0, 0), 0)
        with at(EYE if s > 0 else (-EYE[0], EYE[1], EYE[2]), (0, s * 6, s * 20)):
            ball((0, .1, 0), (.42, .16, .31), "ink", n=9)
            ball((0, .01, -.03), (.35, .15, .23), "yellow", n=9)
            ball((s * -.06, -.105, -.05), (.08, .06, .15), "ink", n=6)
        with at((s * .56, -2.46, 3.5), (-12, s * 16, s * 24)):                                            # brows, never impressed
            box((0, 0, 0), (.72, .2, .15), STRIPE, .03, seg=1)
        for a, z in ((8, 2.62), (-8, 2.46)):
            sweep([(s * .78, -2.42, z), (s * 1.3, -2.52, z + .02 + a * .012), (s * 1.78, -2.4, z - .04 + a * .022)], [.035, .03, .012], "snow", 3)
    ico((0, -2.76, 2.74), (.16, .11, .1), "pink", 1, flat=True)
    sweep([(-.36, -2.66, 2.36), (-.2, -2.73, 2.31), (0, -2.74, 2.44), (.2, -2.73, 2.31), (.36, -2.66, 2.36)], .026, "ink", 3)


def lids():
    """Upper eyelids, half closed. The game rolls them back when it gets a fright and shuts them for a nap."""
    for s in (-1, 1):
        with at((s * EYE[0], EYE[1], EYE[2]), (0, s * 6, s * 20)):
            bm = bmesh.new()
            bmesh.ops.create_uvsphere(bm, u_segments=9, v_segments=8, radius=1)
            bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.co.z < -.02], context="VERTS")
            with at((0, .06, .07), (24, 0, 0), (.42, .25, .28)):
                emit(bm, FUR, 40)
            box((0, -.165, -.03), (.68, .06, .06), "ink", 0, (24, 0, 0))


TAIL = [(0, 2.1, 2.45), (0, 2.75, 2.85), (0, 3.05, 3.55), (0, 2.95, 4.25)]
TIP = [(0, 2.95, 4.2), (0, 2.6, 4.72), (0, 2.02, 4.86), (0, 1.55, 4.55), (0, 1.42, 4.2)]


def hoop(path, sizes):
    pts = curve(path, 2)
    _, T, _ = frames(pts)
    k = (len(pts) - 1) / (len(sizes) - 1)
    out = []
    for i, p in enumerate(pts):
        f = i / k
        a = min(int(f), len(sizes) - 2)
        r = sizes[a] + (sizes[a + 1] - sizes[a]) * (f - a)
        out.append((tuple(p), r, r, math.degrees(math.atan2(-T[i].z, T[i].y))))
    return out


def tail():
    coat(hoop(TAIL, [.36, .48, .56, .6]), lambda j, up, x: j % 2, 9)


def tail_tip():
    coat(hoop(TIP, [.6, .66, .68, .62, .34]), lambda j, up, x: j % 2 if j < 6 else 1, 9)


def leg(s, front):
    def build():
        x, y = s * (.86 if front else .92), -1.02 if front else 1.42
        rows = [((x - s * .08, y + .12, 1.98), .5, .62), ((x, y + .06, 1.55), .56, .64), ((x, y + .02, 1.22), .53, .56), ((x, y, .98), .5, .5), ((x, y - .03, .7), .47, .47), ((x, y - .04, .46), .46, .46)]
        coat([(c, w, d, 90) for c, w, d in rows], lambda j, up, side: 1 if j in (1, 3) else 0, 10)
        lathe([(.44, .5), (.52, .3), (.54, .12), (.5, 0)][::-1], CREAM, (x, y - .08, 0), n=10, angle=30, scale=(1, 1.12, 1))
        for k in (-1, 0, 1):
            ball((x + k * .27, y - .56, .2), (.2, .24, .2), CREAM, n=7)
    return build


if __name__ == "__main__":
    C = "Cat"
    run({C + "Body": piece(body), C + "Head": piece(head), C + "Lids": piece(lids), C + "Tail": piece(tail), C + "TailTip": piece(tail_tip),
         C + "PawFL": piece(leg(1, True)), C + "PawFR": piece(leg(-1, True)), C + "PawBL": piece(leg(1, False)), C + "PawBR": piece(leg(-1, False))})

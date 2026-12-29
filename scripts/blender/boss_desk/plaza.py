"""The plaza: smiling mug, pool, spiral balcony and the coaster itself."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *

MR, MH = 14, 36                              # mug radius and height


def on_mug(pts, r):
    """Wrap a flat outline (x along the wall, z up) onto the front of the mug."""
    return [(r * sin(x / MR), -r * cos(x / MR), z) for x, z in pts]


def decal(outline, m, r=MR + .02, thick=.16):
    """Closed convex-ish outline laid on the mug wall as a slightly raised glossy shape."""
    cx, cz = (sum(p[i] for p in outline) / len(outline) for i in (0, 1))
    bm = bmesh.new()
    a = [bm.verts.new(p) for p in on_mug(outline, r - .1)]
    b = [bm.verts.new(p) for p in on_mug([(cx + (x - cx) * .97, cz + (z - cz) * .97) for x, z in outline], r + thick)]
    c = bm.verts.new(on_mug([(cx, cz)], r + thick + .06)[0])
    n = len(a)
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new((a[i], a[j], b[j], b[i])), bm.faces.new((b[i], b[j], c))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, m, 60)


def mug():
    wall = [(0, .3), (11.6, .3), (11.9, 0), (12.9, 0), (13.3, .5), (13.95, 1.6), (MR, 2.8), (MR, 9), (MR, 18), (MR, 27), (MR, 33.6), (MR + .1, 34.6),
            (MR + .16, 35.3), (MR - .05, 35.85), (MR - .55, 36), (MR - 1.05, 35.8), (MR - 1.25, 35.2), (MR - 1.3, 34), (MR - 1.3, 31.8)]
    lathe(wall, "ceramic", n=64, angle=60)
    lathe([(0, 32.9), (6, 32.95), (11.2, 32.9), (12.75, 32.75)], "coffee", n=48, angle=80)
    torus((0, 0, 32.85), 12.15, .5, "crema", n=48, k=6)
    for a, r, s in ((20, 6, 1.5), (75, 9, .9), (190, 8, 1.2), (250, 4.5, .8), (310, 9.6, 1.1), (140, 9.8, .7)):
        ball((r * cos(rad(a)), r * sin(rad(a)), 32.9), (s, s, .16), "crema", n=12)
    # handle towards +X with a fat rounded section
    path = curve([(12.8, 0, 28.6), (16.6, 0, 29.6), (21.6, 0, 28.4), (24, 0, 23.6), (23.4, 0, 18), (20, 0, 14.4), (16, 0, 13.2), (12.8, 0, 13.4)], 5)
    n = len(path)
    sweep(path, [1 + .22 * abs(2 * i / (n - 1) - 1) ** 3 for i in range(n)], "ceramic", section=[(1.75 * cos(2 * pi * i / 14), 1.35 * sin(2 * pi * i / 14)) for i in range(14)])
    # face
    for s in (-1, 1):
        decal([(s * 4.6 + 1.25 * cos(t), 21.6 + 2.3 * sin(t)) for t in [2 * pi * i / 20 for i in range(20)]], "ink")
        decal([(s * 4.6 + .4 + .42 * cos(t), 22.7 + .62 * sin(t)) for t in [2 * pi * i / 10 for i in range(10)]], "white", MR + .2, .06)
        decal([(s * 7.6 + 1.5 * cos(t), 18.4 + .95 * sin(t)) for t in [2 * pi * i / 14 for i in range(14)]], "pink", MR, .07)
    for k in range(12):                       # smile as short overlapping strokes with round ends
        a0, a1 = [rad(208 + 124 * (k + i) / 12) for i in (0, 1)]
        q = [(4.1 * cos(a), 19.6 + 3.6 * sin(a)) for a in (a0, a1)]
        d = Vector((q[1][0] - q[0][0], q[1][1] - q[0][1])).normalized()
        w = .52
        px, pz = -d.y * w, d.x * w
        e = .12
        decal([(q[0][0] - d.x * e + px, q[0][1] - d.y * e + pz), (q[1][0] + d.x * e + px, q[1][1] + d.y * e + pz), (q[1][0] + d.x * e - px, q[1][1] + d.y * e - pz), (q[0][0] - d.x * e - px, q[0][1] - d.y * e - pz)][::-1], "ink")
    for a in (208, 332):
        decal([(4.1 * cos(rad(a)) + .62 * cos(t), 19.6 + 3.6 * sin(rad(a)) + .62 * sin(t)) for t in [2 * pi * i / 12 for i in range(12)]], "ink")
    # tech collar near the foot and a heater ring
    tube((0, 0, 2.6), MR - .1, MR + .5, 1.5, "charcoal", n=64)
    tube((0, 0, 3.15), MR, MR + .62, .4, "g_cyan", b=.05, n=64)
    for k in range(12):
        a = 30 * k + 15
        rbox(((MR + .4) * cos(rad(a)), (MR + .4) * sin(rad(a)), 2.8), (1.1, .5, 1.1), "steel", .2, .1, (0, 0, a + 90))
    # coffee spout, front left
    a = rad(-90 - 30)
    with at((MR * cos(a), MR * sin(a), 14.2), (0, 0, -120)):
        cyl((.1, 0, 0), 2.1, .8, "chrome", (0, 90, 0), .2)
        sweep(curve([(0, 0, 0), (1.8, 0, .25), (3.1, 0, -.1), (3.5, 0, -1.2)], 5), 1.25, "chrome", 14)
        tube((3.5, 0, -1.9), .95, 1.5, .8, "charcoal", b=.1, n=16)
        cyl((3.5, 0, -1.75), .95, .2, "coffee", b=0, n=14)
    return dict(ground=0, reach=7)


def pool():
    """Glowing crescent pool in front of the mug, drawn around the mug's centre."""
    a0, a1 = -90 - 62, -90 + 40
    outer, inner = 23.2, 13.2
    n = 26
    line = arcpts(outer, a0, a1, n) + arcpts(inner, a1, a0, n)
    plate(arcpts(outer + .9, a0 - 3, a1 + 3, n) + arcpts(inner, a1 + 3, a0 - 3, n), .5, "white", b=.2)
    sector(outer + .25, outer + .5, a0 - 2, a1 + 2, .1, "g_cyan", .48, 0)
    plate(line, .1, "teal", (0, 0, .48), b=0)
    k = 0
    for a in [a0 - 4 + (a1 - a0 + 8) * i / 21 for i in range(22)]:
        r = outer + 1.3 + rnd.uniform(-.5, .5)
        s = rnd.uniform(.7, 1.7)
        if -96 < a < -78:
            s *= .5
        ico((r * cos(rad(a)), r * sin(rad(a)), s * .25), (s * rnd.uniform(.9, 1.3), s, s * .75), rnd.choice(("stone", "stone", "stoneD")), 1, .35, 1, (0, 0, rnd.uniform(0, 360)), flat=True, seed=k)
        k += 1
    for a, r in ((a0 + 6, 21), (a1 - 5, 20.4), (a0 + 20, 22.4)):
        with at((r * cos(rad(a)), r * sin(rad(a)), .4)):
            for j in range(7):
                t = rad(51 * j + rnd.uniform(-12, 12))
                L = rnd.uniform(2.2, 3.8)
                sweep([(0, 0, 0), (L * .3 * cos(t), L * .3 * sin(t), L * .7), (L * .75 * cos(t), L * .75 * sin(t), L * .85)], [.34, .3, .03], rnd.choice(("leafA", "leafB")), section=[(-1, 0), (0, .35), (1, 0), (0, -.35)])
    return dict(ground=0)


def balcony():
    """Spiral stair around the mug. Treads match the collision steps: 20 rises of one stud from 48 to 312 degrees."""
    n = 20
    R0, R1 = 14.15, 19.2
    step = 264 / (n - 1)

    def polar(r, a, z):                      # a is clockwise from the front, seen from above
        t = rad(a)
        return (r * sin(t), -r * cos(t), z)
    for k in range(n):
        a, z = -(48 + k * step), k + 1       # seen from the front the stair starts on the right
        a = 48 + k * step
        with at((0, 0, 0), (0, 0, a)):
            for j in range(3):
                q0, q1 = -90 - step * .5 + step * j / 3 + .25, -90 - step * .5 + step * (j + 1) / 3 - .25
                sector(R0, R1, q0, q1, .42, "woodM" if (j + k) % 2 else "woodL", z - .42, .06, 2)
            sector(R1 - .5, R1 + .15, -90 - step * .5, -90 - step * .5 + step, .55, "charcoal", z - 1.0, .1, 3)
            sector(R1 + .05, R1 + .22, -90 - step * .5, -90 - step * .5 + step, .14, "g_warm", z - .78, 0, 3)
            if k % 2 == 0:
                sweep([(0, -R0 + .4, z - 3.6), (0, -R1 + .5, z - .8)], .24, "charcoal", 6)
                cyl((0, -R0 + .1, z - 3.6), .55, .4, "steel", (90, 0, 0), .1, 8)
            cyl((0, -R1 + .28, z + 1.6), .17, 3.4, "white", n=8, b=.04)
            ball((0, -R1 + .28, z + 3.35), .27, "brass", n=8)
    for h, r, m in ((3.3, .2, "woodD"), (1.9, .09, "steel"), (.95, .09, "steel")):
        sweep([polar(R1 - .28, 48 + 264 * i / 60, 1 + (n - 1) * i / 60 + h) for i in range(61)], r, m, 6)
    # landing at the top
    a = 48 + 264 + step * .5
    for j in range(3):
        cyl(polar(R1 - .28, a, n + .4 + j * 1.3), .17, .1, "white", n=6, b=0)
    return dict(ground=None, reach=4)


MODELS = {"Mug": mug, "MugPool": pool, "MugBalcony": balcony}
if __name__ == "__main__":
    run(MODELS)

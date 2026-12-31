"""The three monsters of Concept_Monsters6_A.png: the octopus that juggles tools, the frog with the big cheeks and grandma.

Feet on z 0, front towards -Y, one stud per unit. The joints are in src/run/shared/CrowdArt.luau.
Usage: BOSSDESK=assets/.local/Creatures bash scripts/blender/boss_desk/make.sh build ../creatures/wave5.py [names]
Then whole.py Octopus Frog Grandma, and bake the pieces with scripts/materials/bake.py.
"""
import os
import sys
from functools import partial

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *  # noqa: F403

SIDES = (-1, 1)
B, P, R = S.ball, S.path, S.rod


def toward(c, way):
    """Everything inside is built with z along way, from c."""
    return at(tuple(c), tuple(math.degrees(a) for a in Vector(way).normalized().to_track_quat("Z", "Y").to_euler()))


def block(c, size, m, b=.04, rot=(0, 0, 0)):
    box(c, size, m, b, rot, seg=1)


def cord(pts, r, m, k=6, n=1, angle=80):
    if n > 1:
        full = curve(pts, n)
        if isinstance(r, (list, tuple)):
            r = [float(v) for v in np.interp(np.linspace(0, 1, len(full)), np.linspace(0, 1, len(r)), r)]
        pts = full
    sweep(pts, r, m, k, angle=angle)


def orb(c, r, look=(0, 0), turn=0, flat=.86, iris="trunk:eye", size=.6, pupil=.4, n=14, white="snow:eye"):
    """A cartoon eye with an iris, a pupil and a glint. look: to the side and up."""
    with at(c, (0, 0, turn)):
        ball((0, 0, 0), (r * .97, r * flat, r), white, n=n)
        d = Vector((look[0], -1, look[1])).normalized()
        q = Vector((d.x * r * .97, d.y * r * flat, d.z * r))
        dome = lambda w, h, m, k: lathe([(w, -h), (w * .97, h * .1), (w * .6, h * .8), (0, h)], m, n=k, angle=80)
        with at(q * .95, tuple(math.degrees(a) for a in d.to_track_quat("Z", "Y").to_euler())):
            if iris:
                dome(r * size, r * .11, iris, n)
            with at((0, 0, r * .07 if iris else 0)):
                dome(r * pupil, r * .1, "ink:eye", n - 1)
        with at(q * .95 + Vector((-r * pupil * .4, -r * .16, r * pupil * .5)), UPRIGHT):
            dome(r * .14, r * .05, "snow:eye", 6)


def cap(c, r, m, turn=0, flat=.9, drop=0, big=1.08, n=12, tilt=0):
    """An upper lid, as it is modelled half shut."""
    with at(c, (0, 0, turn)), at((0, 0, 0), (drop, tilt, 0), (r * big, r * flat * big, r * big)):
        lathe([(.97, -.03), (1.03, .02), (.99, .22), (.82, .58), (.46, .89), (0, 1.0)], m, n=n, angle=80)


# ---------------------------------------------------------------- the octopus

VIOLET, SPOT, CUP, TIP = "violet:skin", "lilac:skin", "bone:skin", "coral2:skin"


def feeler(pts, radii, side, cups=7, k=8, n=3, out=.45, start=.16, m=VIOLET, end=TIP, last=1):
    """A tentacle with a pale side full of suckers. side: +1 or -1, which side of the bend they are on, out: how much they look to the front."""
    path = [Vector(p) for p in curve(pts, n)]
    rr = np.interp(np.linspace(0, 1, len(path)), np.linspace(0, 1, len(radii)), radii)
    frame, rows, bm = [], [], bmesh.new()
    for i, p in enumerate(path):
        t = (path[min(i + 1, len(path) - 1)] - path[max(i - 1, 0)]).normalized()
        d = Vector((t.z, 0, -t.x)) * side + Vector((0, -out, 0))
        d = (d - t * d.dot(t)).normalized()
        frame.append((p, t, d))
        e = t.cross(d)
        rows.append([bm.verts.new(p + (d * cos(a) * .92 + e * sin(a)) * rr[i]) for a in (2 * pi * (j + .5) / k for j in range(k))])
    p, t, d = frame[-1]                                                        # a round tip
    e = t.cross(d)
    rows.append([bm.verts.new(p + t * rr[-1] * .55 + (d * cos(a) + e * sin(a)) * rr[-1] * .62) for a in (2 * pi * (j + .5) / k for j in range(k))])
    for i, (a, b) in enumerate(zip(rows, rows[1:])):
        for j in range(k):
            f = bm.faces.new((a[j], a[(j + 1) % k], b[(j + 1) % k], b[j]))
            u = i / (len(rows) - 2)
            low = cos(2 * pi * (j + 1) / k) > (.7 if u > start * .8 else .95 if u > start * .4 else 2)
            f.material_index = 1 if low or i >= len(rows) - 1 - last else 0
    bm.faces.new(rows[0][::-1])
    bm.faces.new(rows[-1]).material_index = 1
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, [m, end], 80)
    for j in range(cups):
        u = start + (.95 - start) * j / max(1, cups - 1)
        x = u * (len(path) - 1)
        i = min(int(x), len(path) - 2)
        f = x - i
        q, r = frame[i][0].lerp(frame[i + 1][0], f), float(np.interp(x, range(len(path)), rr))
        d = frame[i][2].lerp(frame[i + 1][2], f).normalized()
        with toward(q + d * r * .84, d), at((0, 0, 0), (0, 0, 0), r * .56):
            lathe([(1, .05), (.62, .46), (0, .16)], CUP, n=7, angle=45)


ARMS = {  # seen from the front, for the left side. The octopus' own left is +x.
    "high": ([(.5, .45, 1.95), (1.0, .72, 2.22), (1.75, .85, 2.7), (2.08, .85, 3.35), (1.95, .8, 4.05), (2.2, .72, 4.42), (2.62, .68, 4.42)], [.5, .47, .42, .36, .3, .26, .24]),
    "mid": ([(.4, .3, 1.7), (1.0, .52, 1.72), (1.9, .55, 1.86), (2.42, .5, 2.45), (2.5, .42, 3.1), (2.8, .38, 3.5), (3.25, .36, 3.5)], [.5, .47, .42, .37, .31, .26, .22]),
    "low": ([(.35, .1, 1.45), (.85, .0, 1.32), (1.75, -.1, 1.1), (2.4, -.2, 1.42), (2.8, -.25, 1.98), (3.2, -.28, 2.18), (3.75, -.28, 2.2)], [.48, .45, .42, .37, .31, .26, .23]),
}


def reach(s, which):
    pts, r = ARMS[which]
    feeler([(s * x, y, z) for x, y, z in pts], r, s, 7)


def stapler():
    block((0, 0, 0), (1.2, .4, .13), "red:paint", .04)
    block((-.06, 0, .1), (.95, .26, .1), "steel:metal", .02)
    with at((.5, 0, .1), (0, 14, 0)):
        block((-.5, 0, .19), (1.02, .3, .1), "chrome:metal", .02)
        sweep([(-1.12, 0, .3), (-.98, 0, .42), (-.45, 0, .46), (.06, 0, .36), (.12, 0, .2)], [.17, .21, .23, .22, .19], "red:paint", 8, angle=60)
    cyl((.5, 0, .16), .13, .46, "steel:metal", UPRIGHT, .02, 8)


def wrench():
    block((0, 0, .42), (.2, .12, .95), "steel:metal", .03)
    block((0, -.055, .42), (.09, .05, .7), "gunmetal:metal", .01)
    plate([(.33 * cos(rad(a)), 1.08 + .33 * sin(rad(a))) for a in range(-235, 56, 24)] + [(.13, 1.27), (.1, 1.03), (-.1, 1.03), (-.13, 1.27)], .15, "steel:metal", (0, .075, 0), UPRIGHT, .025, 1)


def mug():
    lathe([(0, 0), (.33, 0), (.38, .06), (.38, .66), (.35, .7), (.31, .66), (.31, .57), (0, .57)], ["cream:ceramic"] * 6 + ["coffee:ceramic"], n=14, angle=50)
    cord([(.35, 0, .55), (.56, 0, .56), (.62, 0, .36), (.54, 0, .17), (.35, 0, .16)], .055, "cream:ceramic", 6, 2)
    cord([(0, 0, .58), (.1, 0, .78), (-.08, 0, 1.0), (.09, 0, 1.22), (.0, 0, 1.42)], [.05, .06, .05, .04, .01], "snow:cloth", 4, 3)


def hammer():
    cord([(0, 0, -.1), (0, 0, .4), (0, 0, .86)], [.12, .1, .09], "woodM:wood", 8)
    block((0, 0, .95), (.26, .22, .3), "steel:metal", .04)
    cyl((-.3, 0, .97), .16, .34, "steel:metal", (0, 90, 0), .04, 9)
    for y in (-.07, .07):
        cord([(.1, y, .98), (.36, y * 1.2, 1.04), (.6, y * 1.7, .92), (.76, y * 2.1, .68)], [.11, .1, .07, .02], "steel:metal", 5)


def pencil():
    cyl((0, 0, .42), .13, .95, "yellow:paint", b=0, n=6)
    cyl((0, 0, .96), .14, .16, "steel:metal", b=.02, n=8)
    cyl((0, 0, 1.12), .13, .2, "pink:rubber", b=.05, n=8)


def drill():
    block((0, 0, .1), (.6, .34, .22), "yellow:paint", .04), block((0, 0, .24), (.5, .3, .12), "ink:rubber", .02)
    cord([(-.02, 0, .24), (-.1, 0, .62), (-.12, 0, .8)], [.15, .13, .15], "ink:rubber", 8)
    block((-.05, 0, .95), (.68, .34, .36), "yellow:paint", .07), block((-.06, -.17, .95), (.4, .03, .16), "ink:rubber", .01)
    cyl((.38, 0, .97), .16, .24, "gunmetal:metal", (0, 90, 0), .03, 10), cyl((.56, 0, .97), .11, .16, "ink:rubber", (0, 90, 0), .03, 8)
    cord([(.6, 0, .97), (.84, 0, .97), (.95, 0, .97)], [.04, .035, .01], "steel:metal", 5)


def octopus_fore(s):
    reach(s, "high"), reach(s, "mid")
    if s < 0:
        with at((-2.36, .7, 4.72), (0, 6, 0)):
            stapler()
        with at((-3.12, .36, 3.6), (0, -28, 0)):
            wrench()
    else:
        with at((2.5, .68, 4.55), (0, -14, 0)):
            hammer()
        with at((3.1, .36, 3.6), (0, 18, 0)):
            pencil()


def octopus_low(s):
    reach(s, "low")
    with at((s * 3.5, -.28, 2.4)):
        drill() if s > 0 else mug()


def octopus_curl(s):
    front_ = [(.4, -.62, 1.35), (.62, -1.1, .75), (1.05, -1.42, .4), (1.75, -1.42, .42), (2.18, -1.36, .85), (1.98, -1.36, 1.27), (1.55, -1.38, 1.24), (1.42, -1.4, .95), (1.6, -1.42, .8)]
    feeler([(s * x, y, z) for x, y, z in front_], [.5, .46, .42, .4, .36, .31, .25, .19, .13], -s, 9, 9, 2, 1.05, .26, last=0)
    with at((0, 0, 0), (0, 0, s * 62)):
        back = [(.55, -.2, 1.2), (.95, -.35, .65), (1.35, -.4, .38), (1.95, -.4, .42), (2.25, -.36, .82), (2.02, -.36, 1.16), (1.68, -.38, 1.05), (1.68, -.4, .82)]
        feeler([(s * x, y, z) for x, y, z in back], [.46, .44, .4, .38, .33, .27, .2, .13], -s, 6, 8, 2, .9, .3, last=0)


def around_at(form, c, a, h):
    """Where a form is met from outside, turn from the front and height angle in degrees."""
    d = Vector((cos(rad(h)) * sin(rad(a)), -cos(rad(h)) * cos(rad(a)), sin(rad(h))))
    return S.touch(form, tuple(Vector(c) + d * 5), tuple(-d), 6), d


def spot(form, c, a, h, size, m, wild=.1, lift=.014, n=9, flat=False):
    """A patch of colour with a soft outline that lies on a form, seen from c at a turn from the front and a height angle."""
    hit, d = around_at(form, c, a, h)
    if not hit:
        return
    up = normal(form, hit)
    side = up.cross(Vector((0, 0, 1)) if abs(up.z) < .9 else Vector((0, 1, 0))).normalized()
    top = side.cross(up)
    bm, rings_ = bmesh.new(), []
    for t in ((1,) if flat else (.58, 1)):
        ring = []
        for i in range(n):
            q = 2 * pi * i / n
            w = size * t * (1 + wild * sin(2 * q + a) + wild * .8 * sin(3 * q + h))
            p = Vector(hit) + side * w * cos(q) + top * w * sin(q)
            on = S.touch(form, tuple(p + up * .6), tuple(-up), 1.3)
            ring.append(bm.verts.new((Vector(on) if on else p) + up * lift * (1.5 if t < 1 else .3)))
        rings_.append(ring)
    hub = bm.verts.new(Vector(hit) + up * lift * 1.6)
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new((hub, rings_[0][i], rings_[0][j]))
        if not flat:
            bm.faces.new((rings_[0][i], rings_[1][i], rings_[1][j], rings_[0][j]))
    bm.normal_update()
    if sum((f.normal for f in bm.faces), Vector()).dot(up) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    emit(bm, m, 80)


OCTO_SPOTS = [(-62, 38, .22), (-20, 66, .2), (28, 58, .16), (70, 44, .24), (100, 16, .2), (-105, 12, .22), (132, 40, .27), (170, 58, .22), (205, 30, .3), (162, 14, .2), (190, -4, .17), (238, 46, .24), (225, 4, .16), (125, -8, .17), (-80, 64, .17), (150, -20, .13)]
OCTO_EYE = (.55, -1.32, 2.98)


def octopus_head():
    form = S.join(B((0, .1, 3.02), (1.56, 1.5, 1.42)), B((0, -.08, 2.15), (1.2, 1.2, .95)), k=.6)
    form = S.join(form, *[B((s * .52, -1.05, 2.92), (.5, .42, .54)) for s in SIDES], k=.2)
    mouthy, hole = grin(form, (0, 2.2), .46, .36, .34)
    inside = lambda p: hole(p) - .02
    clay(mouthy, (-1.7, -1.8, 1.2), (1.7, 1.75, 4.5), VIOLET, 690, tones((inside, "darkred:skin")), [inside], 100)
    for a, h, q in OCTO_SPOTS:
        spot(form, (0, .1, 3.0), a, h, q, SPOT)
    y = front(form, 0, 2.1)
    ball((0, y + .12, 2.02), (.27, .2, .12), "pink:skin", (-18, 0, 0), n=10)
    line([(-.52, 2.4), (-.46, 2.34), (0, 2.31), (.46, 2.34), (.52, 2.4)], .035, VIOLET, partial(front, form), 5, 2)
    x, y, z = OCTO_EYE
    for s in SIDES:
        orb((s * x, y, z), .43, (.3, .3), s * 12, .8, n=12)
        cord([(s * (x + q), -1.36 - .1 * (1 - abs(q)) + .22 * max(0, q), 3.62 + .13 * (1 - (q / .42) ** 2) + .03 * q) for q in (-.4, -.15, .15, .42)], [.05, .085, .085, .04], "ink:cloth", 6, 2)


def octopus_body():
    form = S.join(B((0, .05, 1.55), (1.16, 1.14, 1.0)), B((0, .1, .75), (1.2, 1.12, .6)), k=.4)
    form = S.join(form, *[P([(s * .35, -.5, 1.7), (s * .5, -.95, 1.0)], [.5, .45], .2) for s in SIDES], k=.18)
    clay(form, (-1.6, -1.6, .05), (1.6, 1.6, 2.6), VIOLET, 330, None, (), 64)


# ---------------------------------------------------------------- the frog

GREEN, MUD, WART, PALE, BLUSH, TOE = "kelp:skin", "coonD:skin", "trunk:skin", "bone:skin", "coral2:skin", "sandstone:skin"
FROG = S.join(B((0, .35, 1.5), (1.5, 1.5, 1.46)), B((0, -.55, 1.25), (1.35, 1.3, 1.2)), k=.6)


FROG_SPOTS = [(178, 64, 1.3), (150, 42, 1.0), (209, 40, 1.0), (180, 30, 1.2), (125, 20, 1.0), (236, 16, 1.05), (153, 8, .95), (207, 4, 1.0), (108, 44, .85), (250, 46, .85), (180, -6, .8),
              (98, 6, .7), (262, 0, .7), (140, -16, .6), (222, -20, .65), (124, 64, .7), (236, 68, .65)]


def frog_body():
    belly = lambda p: (p[:, 1] + .62 + .3 * np.maximum(p[:, 2] - 1.2, 0) + .1 * np.sin(p[:, 0] * 4))
    c = (0, .35, 1.5)
    clay(FROG, (-1.7, -2, .0), (1.7, 2.0, 3.2), GREEN, 1300, tones((belly, PALE)), [belly], 96)
    for a, h, q in FROG_SPOTS:
        spot(FROG, c, a, h, .3 * q, MUD, .09)
    for i in range(20):                                                       # freckles on the belly
        spot(FROG, c, -40 + 80 * ((i * .618) % 1), -34 + 40 * ((i * .755 + .2) % 1), .04 + .03 * (i % 3), "sandstone:skin", .1, .02, 6, True)
    for a, h, q in [(172, 70, 1), (190, 52, 1.2), (160, 50, 1), (180, 34, 1.3), (146, 30, 1), (212, 28, 1.1), (165, 14, 1.1), (196, 10, 1.2), (130, 52, 1), (228, 52, .9),
                    (120, 30, 1), (240, 28, 1), (152, -6, .9), (186, -6, 1.1), (106, 56, .9), (252, 58, .9)]:
        ico(around_at(FROG, c, a, h)[0], .1 * q, WART, 1)


FROG_EYE = (.52, -.92, 3.0)


def frog_head():
    x, y, z = FROG_EYE
    skull = S.join(B((0, -.55, 2.55), (1.28, 1.05, .58)), B((0, -1.2, 2.5), (.72, .62, .3)), *[B((s * x, y + .22, z + .04), (.5, .46, .5)) for s in SIDES], k=.22)
    mouth_ = lambda p: p[:, 2] - 2.3 - .05 * p[:, 0] ** 2
    clay(S.both(skull, lambda p: -(p[:, 2] - 2.17 - .05 * p[:, 0] ** 2), .05), (-1.5, -2, 1.9), (1.5, .7, 3.7), GREEN, 850, tones((mouth_, "darkred:skin")), [mouth_], 90)
    top = lambda p: -((p[:, 1] + .3) * .8 + (p[:, 2] - 2.55) * .75)
    for s in SIDES:
        c = (s * 1.42, -.72, 1.94)
        clay(B(c, (1.1, 1.06, 1.06)), (c[0] - 1.25, -1.95, .75), (c[0] + 1.25, .5, 3.2), BLUSH, 420, tones((top, GREEN)), [top], 64)
        for i in range(11):
            spot(B(c, (1.1, 1.06, 1.06)), c, s * (-20 + 95 * ((i * .618) % 1)), -30 + 65 * ((i * .755 + .1) % 1), .04 + .03 * (i % 3), "crust:skin", .1, .02, 7, True)
        cord([(s * .62, -1.64, 2.36), (s * 1.02, -1.62, 2.7), (s * 1.52, -1.16, 2.94), (s * 1.96, -.5, 2.82), (s * 1.86, -.02, 2.3)], [.05, .13, .16, .16, .1], GREEN, 7, 2)     # the fold over the cheek
        orb((s * x, y - .12, z), .46, (-s * .32, -.04), s * 10, .96, "trunk:eye", .52, .36)
        cap((s * x, y - .12, z), .46, GREEN, s * 10, 1.0, -30, 1.1, 12, s * 14)
        cord([(s * .1, -1.42, 2.92), (s * .32, -1.44, 3.24), (s * .68, -1.24, 3.5), (s * 1.02, -.8, 3.36), (s * .9, -.42, 2.98)], [.09, .16, .19, .17, .1], GREEN, 8, 2)        # an angry brow
        ball((s * .11, -1.79, 2.56), (.035, .03, .025), "ink:skin", n=6)
    dots(partial(front, skull), [(.0, 2.86, .07), (-.24, 2.72, .05), (.27, 2.75, .045)], MUD)


def frog_jaw():
    form = S.join(B((0, -1.1, 1.98), (.78, .72, .33)), B((0, -.75, 1.62), (1.05, .95, .5)), k=.25)
    form = S.both(form, lambda p: p[:, 2] - 2.27 - .05 * p[:, 0] ** 2, .06)
    clay(form, (-1.1, -2, 1.3), (1.1, 0, 2.4), PALE, 260, None, (), 60)
    cord([(-.72, -1.4, 2.27), (-.4, -1.72, 2.24), (0, -1.81, 2.23), (.4, -1.72, 2.24), (.72, -1.4, 2.27)], [.05, .075, .08, .075, .05], BLUSH, 6, 2)


def toes(c, spots, r, m=TOE):
    for x, y in spots:
        cord([(c[0], c[1], r * .8), (c[0] + x * .6, c[1] + y * .6, r * .95)], [r * .8, r * .72], m, 6)
        ball((c[0] + x, c[1] + y, r * .92), (r, r * 1.05, r * .92), m, n=8)


def frog_arm(s):
    form = S.join(P([(s * 1.05, -.62, 1.3), (s * 1.42, -.95, .95), (s * 1.32, -1.3, .32)], [.42, .37, .25], .15), B((s * 1.32, -1.4, .2), (.32, .32, .17)), k=.12)
    form = inter(form, plane((0, 0, .02), (0, 0, -1)), k=.03)
    clay(form, (s * 1.35 - .8, -2, -.05), (s * 1.35 + .8, 0, 1.9), GREEN, 260, None, (), 60)
    for a, h, q in ((70, 20, .17), (25, 4, .14), (110, -4, .13)):
        spot(form, (s * 1.35, -.95, .85), s * a, h, q, MUD, .08)
    toes((s * 1.32, -1.45), [(-.36, -.1), (-.13, -.32), (.14, -.33), (.38, -.08)], .15)


def frog_leg(s):
    thigh = B((s * 1.72, .72, .92), (.52, .95, .72), (24, 0, s * -14))
    form = S.join(thigh, P([(s * 1.85, 1.15, .45), (s * 1.95, .2, .3), (s * 1.95, -.1, .2)], [.38, .3, .24], .15), k=.08)
    form = inter(form, plane((0, 0, .02), (0, 0, -1)), k=.03)
    clay(form, (s * 1.75 - .8, -.7, -.05), (s * 1.75 + .8, 1.9, 2.0), GREEN, 380, None, (), 70)
    for a, h, q in ((60, 36, .2), (95, 8, .26), (135, 30, .18), (30, 62, .17), (160, -6, .16), (62, -8, .13)):
        spot(form, (s * 1.75, .72, .95), s * a, h, q, MUD, .08)
    toes((s * 1.98, -.2), [(-.32, -.14), (-.04, -.34), (.26, -.18)], .155)


# ---------------------------------------------------------------- grandma

WOOL, TWEED, FLESH, SLIP, FLEECE, BAG, BRASS = "patch:cloth", "army:cloth", "coral2:skin", "patch:velvet", "cream:fur", "trunkD:leather", "brass:metal"
GREYS = ("steel:hay", "chrome:hay", "gustL:hay")
CARD = [(1.82, 1.5, 1.2), (1.95, 1.62, 1.3), (2.12, 1.6, 1.3), (2.3, 1.62, 1.32), (2.8, 1.5, 1.22), (3.3, 1.28, 1.05), (3.7, 1.05, .86), (3.95, .82, .7), (4.1, .55, .52)]


def coat_at(a, z, lift=0):
    """A point on the cardigan. a in degrees, 0 in front."""
    zs, w, d = zip(*CARD)
    return Vector(((float(np.interp(z, zs, w)) + lift) * sin(rad(a)), -(float(np.interp(z, zs, d)) + lift) * cos(rad(a)), z))


def chest(x, z):
    """How far forward the cardigan is at x and z."""
    zs, w, d = zip(*CARD)
    return -float(np.interp(z, zs, d)) * math.sqrt(max(0, 1 - (x / float(np.interp(z, zs, w))) ** 2))


def cable(a, z0, z1, wide=.13, n=5):
    """A cable of wool: plump stitches in pairs that lean together."""
    for i in range(n):
        z, h = z0 + (z1 - z0) * (i + .5) / n, (z1 - z0) / n
        for s in SIDES:
            pts = [coat_at(a + math.degrees(s * wide * q / 1.3), z + h * u, f) for q, u, f in ((1.35, .62, -.03), (.8, .05, .05), (.12, -.62, -.01))]
            sweep(pts, [.05, .12, .05], WOOL, 4, angle=100)


def grandma_body():
    spin([(1.3, 1.12), (1.36, 1.2), (1.36, 1.5), (1.4, 2.0)], TWEED, 24, lambda a, j, z: .02 * cos(12 * a) if j < 2 else 0, deep=.82)
    sweep([(1.375 * sin(a), -1.13 * cos(a), 1.33 + (.045 if i % 2 else -.045)) for i, a in enumerate(np.linspace(0, 2 * pi, 31)[:-1])], .018, "straw:cloth", 3, closed=True)
    skin([(0, 0, z, w, d) for z, w, d in CARD], WOOL, n=18, angle=60)
    for i in range(22):                                                     # the ribbed hem
        a = i * 360 / 22 + 5
        if abs((a + 180) % 360 - 180) > 9:
            cord([coat_at(a, 1.8, -.01), coat_at(a, 2.0, .05), coat_at(a, 2.24, -.03)], [.07, .11, .05], WOOL, 4)
    for a, z0, z1 in ((38, 2.3, 3.6), (-38, 2.3, 3.6), (98, 2.3, 3.2), (-98, 2.3, 3.2), (144, 2.3, 3.7), (180, 2.3, 3.95), (216, 2.3, 3.7)):
        cable(a, z0, z1, .2 if a == 180 else .15, 5 if 140 < a < 220 else 4)
    sheet([[(w * u, chest(w * u, z) - .02, z) for u in (-1, -.5, 0, .5, 1)] for w, z in ((.03, 3.2), (.24, 3.5), (.46, 3.85), (.5, 4.08))], .06, "cream:cloth")
    for s in SIDES:                                                         # the edge of the cardigan and the collar of the blouse
        cord([(s * .62, .1, 4.14), (s * .6, -.45, 4.06), (s * .42, chest(.42, 3.75) - .06, 3.78), (s * .13, chest(.1, 3.24) - .09, 3.25), (s * .05, chest(0, 2.7) - .07, 2.7), (s * .06, chest(0, 1.95) - .07, 1.9)],
             [.1, .12, .12, .11, .1, .1], WOOL, 6, 2)
        flap_ = [(0, 0), (.42, .12), (.46, -.08), (.38, -.26), (.2, -.3), (.03, -.2)]
        plate(flap_ if s > 0 else [(-x, z) for x, z in flap_[::-1]], .07, "cream:cloth", (0, chest(0, 4.0) - .12, 4.12), (68, 0, 0), .02, 1)
    for z in (3.62, 3.4):
        ball((0, chest(0, z) - .06, z), .035, "cream:ceramic", n=6)
    for z in (2.98, 2.42):
        with at((.03, chest(0, z) - .2, z), UPRIGHT):
            lathe([(.17, -.04), (.19, .02), (.15, .06), (.1, .03), (0, .03)], "mustard:wood", n=12, angle=50)
        for d in SIDES:
            ball((.03 + d * .045, chest(0, z) - .235, z), .022, "trunkD:wood", n=5)


def grandma_head():
    face = S.join(B((0, -.12, 4.92), (.95, .84, .86)), B((0, -.25, 4.55), (.98, .78, .5)), *[B((s * .55, -.62, 4.68), (.36, .3, .28)) for s in SIDES], k=.25)
    clay(face, (-1.2, -1.3, 4.0), (1.2, .9, 5.9), FLESH, 390, None, (), 72)
    y = partial(front, face)
    ball((0, y(0, 4.92) - .1, 4.9), (.21, .2, .17), FLESH, n=9), ball((0, y(0, 4.92) - .2, 4.9), (.13, .12, .1), "coral:skin", n=7)
    for s in SIDES:
        orb((s * .35, -.86, 5.1), .245, (-s * .22, -.02), s * 8, .7, "trunk:eye", .62, .44, 9)
        lens = [(s * (.36 + .33 * cos(a) * (1 + .08 * cos(2 * a))), -1.1 + .1 * max(0, cos(a)) ** 2, 5.08 + .26 * sin(a)) for a in np.linspace(0, 2 * pi, 14)[:-1]]
        sweep(lens, .042, "trunk:plastic", 4, closed=True)
        cord([(s * .68, -1.02, 5.14), (s * .92, -.72, 5.16), (s * 1.0, -.05, 5.06)], .04, "trunk:plastic", 5)
        cord([(s * .1, -1.0, 5.3), (s * .32, -1.04, 5.46), (s * .58, -.9, 5.52)], [.05, .06, .025], "coonD:fur", 5)
        ball((s * 1.0, -.02, 4.88), (.13, .16, .22), FLESH, n=7), ball((s * 1.02, -.06, 4.6), .115, "ceramic:eye", n=7)
        hit, d = around_at(face, (0, -.12, 4.75), s * 42, -4)
        with toward(hit, normal(face, hit)):
            ball((0, 0, -.01), (.18, .18, .04), "brick:skin", n=8)
    cord([(-.05, -1.12, 5.12), (0, -1.15, 5.15), (.05, -1.12, 5.12)], .035, "trunk:plastic", 5)
    smile((0, 4.6), .46, y, .55, .032)
    # The hair: one soft mass with locks on it, and the bun with two knitting needles.
    mass = S.join(B((0, .3, 5.25), (1.2, .95, .78)), *[B((s * .92, -.05, 5.22), (.42, .55, .52)) for s in SIDES], B((0, .72, 4.72), (1.0, .6, .55)), k=.3)
    clay(S.cut(mass, B((0, -1.25, 4.95), (.86, 1.0, .72)), k=.15), (-1.5, -1.1, 4.0), (1.5, 1.6, 6.2), GREYS[0], 100, None, (), 72)
    for s in SIDES:
        for i in range(5):                                                  # from the parting over the forehead to the ear
            t = i / 4
            cord([(s * (-.03 + .04 * i), -.52 + .24 * i, 5.86 + .1 * sin(pi * t)), (s * (.5 + .08 * i), -.62 + .3 * i, 5.82 - .02 * i), (s * (1.04 + .1 * sin(pi * t)), -.42 + .3 * i, 5.42), (s * (1.18 + .06 * sin(pi * t)), -.18 + .28 * i, 4.98 - .05 * i)],
                 [.1, .2, .22, .1], GREYS[i % 3], 5)
    for i in range(7):                                                       # gathered up at the back
        a = rad(-66 + 22 * i)
        cord([(.8 * sin(a), .5 + .55 * cos(a), 4.22), (1.1 * sin(a), .5 + .92 * cos(a), 4.6), (1.0 * sin(a), .6 + .88 * cos(a), 5.05), (.62 * sin(a), .95 + .42 * cos(a), 5.4)], [.1, .25, .25, .12], GREYS[i % 2], 5)
    ball((0, .92, 5.92), (.58, .52, .54), GREYS[0], n=11)
    for i in range(9):
        a = 2 * pi * i / 9
        cord([(.2 * sin(a), .95 - .18 * cos(a), 6.44), (.52 * sin(a), .95 - .48 * cos(a), 6.18), (.56 * sin(a), .95 - .52 * cos(a), 5.8), (.4 * sin(a), .95 - .36 * cos(a), 5.5)], [.1, .2, .2, .08], GREYS[i % 3], 5)
    for s in SIDES:
        a, b = Vector((-s * .35, 1.0, 5.72)), Vector((s * .78, .55, 6.62))
        cord([a, a.lerp(b, .5), b], .045, "trunk:wood", 5), ball(b, .12, BRASS, n=7)


def grandma_jaw():
    ball((0, -.42, 4.36), (.7, .6, .3), FLESH, n=11)


def grandma_arm(s):
    pts = [Vector(q) for q in ((s * .85, .02, 3.62), (s * 1.3, .02, 3.5), (s * 1.68, 0, 3.2), (s * 1.82, -.04, 2.82))]
    form = P([tuple(q) for q in pts], [.34, .46, .48, .4], .25)
    clay(form, (s * 1.4 - 1.1, -.8, 2.2), (s * 1.4 + 1.1, .8, 4.3), WOOL, 155, None, (), 56)
    for a in (25,):                                                       # stitches down the sleeve
        for t in np.linspace(.75, 2.7, 4):
            i = int(t)
            c, way = pts[i].lerp(pts[i + 1], t - i), (pts[i + 1] - pts[i]).normalized()
            out = Vector((s * cos(rad(a)) * .7, -sin(rad(a)), cos(rad(a)) * .7))
            out = (out - way * out.dot(way)).normalized()
            hit = S.touch(form, tuple(c + out * 1.2), tuple(-out), 1.4)
            for u in SIDES if hit else ():
                across = out.cross(way) * u
                sweep([Vector(hit) + across * q - way * w + out * f for q, w, f in ((.2, .15, -.03), (.12, .0, .04), (.02, -.17, -.02))], [.05, .12, .05], WOOL, 4, angle=100)


def fist(c, rot, s, m=FLESH, r=.33):
    """A closed hand, knuckles towards -Y, thumb across."""
    with at(c, rot, (s * r, r, r)):
        ball((0, 0, 0), (1, .86, .95), m, n=12)
        for j in range(4):
            cord([(-.62 + .4 * j, -.5, .72), (-.64 + .41 * j, -.95, .3), (-.6 + .4 * j, -.8, -.3)], [.2, .25, .2], m, 6)
        cord([(.9, -.3, -.1), (.55, -1.0, -.42), (-.1, -1.08, -.42)], [.26, .25, .2], m, 6)


def grandma_fore(s):
    e = Vector((s * 1.82, -.04, 2.85))
    # On her left a fist for the young people, on her right the bag over the arm.
    w, bend = (Vector((1.72, -.62, 3.72)), Vector((.05, 0, 0))) if s > 0 else (Vector((-1.02, -1.18, 3.0)), Vector((-.08, -.12, 0)))
    clay(P([tuple(e), tuple(e.lerp(w, .55) + bend), tuple(w)], [.4, .4, .3], .2), (s * 1.5 - 1.05, -1.8, 2.2), (s * 1.5 + 1.05, .6, 4.2), WOOL, 170, None, (), 52)
    way = (w - e).normalized()
    with toward(w, way):
        for i in range(9):
            a = 2 * pi * i / 9
            cord([(.3 * sin(a), .3 * cos(a), -.18), (.31 * sin(a), .31 * cos(a), .12)], .12, WOOL, 3)
    if s > 0:
        fist(w + way * .36, (-8, 0, 12), 1)
    else:
        fist(w + way * .33 + Vector((0, 0, .02)), (-90, 0, -38), -1)
        with at((-1.66, -1.0, 1.56), (0, 0, -24), (1.3, 1.3, 1.3)):
            bag()


def bag():
    """The handbag with its strap up to her arm, around the origin."""
    body = S.join(S.block((0, 0, -.12), (1.4, .62, .72), .22), S.block((0, 0, .18), (1.05, .46, .5), .2), k=.3)
    clay(body, (-.9, -.5, -.6), (.9, .5, .6), BAG, 145, None, (), 56)
    sheet([[(w * u, (front(body, w * u, z, -3) or -.2) - .035, z) for u in (-1, -.5, 0, .5, 1)] for w, z in ((.4, -.12), (.56, .0), (.56, .2), (.5, .36))], .06, "trunk:leather")
    for s in SIDES:
        cord([(s * .62, -.33, -.4), (s * .7, -.3, -.1), (s * .52, -.24, .3)], .02, "straw:leather", 4)
        torus((s * .36, -.06, .44), .09, .025, BRASS, UPRIGHT, 10, 4)
    block((0, -.36, -.06), (.17, .06, .4), BAG, .02)
    sweep([(-.16, -.4, -.12), (.16, -.4, -.12), (.16, -.4, .13), (-.16, -.4, .13)], .032, BRASS, 5, closed=True)
    cord([(.0, -.42, .0), (.14, -.43, .0)], .022, BRASS, 4)
    cord([(-.36, -.05, .46), (-.42, .0, .9), (-.2, .04, 1.32), (.06, .05, 1.42), (.3, .03, 1.28), (.42, .0, .88), (.36, -.05, .46)], .058, "trunk:leather", 5)


def grandma_leg(s):
    skin([(s * .74, 0, z, r, r) for z, r in ((1.0, .32), (1.3, .36), (1.7, .42), (2.0, .4))], FLESH, n=11, angle=60)


def grandma_shin(s):
    x = s * .78
    skin([(x, 0, z, r, r) for z, r in ((.5, .31), (.8, .32), (1.12, .33))], FLESH, n=11, angle=60)
    skin([(x, 0, z, r, r) for z, r in ((.72, .37), (.8, .4), (.98, .4), (1.03, .35))], "cream:cloth", n=12, angle=60)
    with at((x, -.28, 0), (0, 0, s * 8)):
        skin([(0, 0, z, w, d) for z, w, d in ((0, .64, .94), (.05, .68, .98), (.13, .67, .97), (.16, .62, .92))], "crust:rubber", n=14, angle=50)
        form = S.join(B((0, -.18, .32), (.6, .74, .44)), B((0, .3, .4), (.52, .5, .44)), k=.2)
        clay(inter(form, plane((0, 0, .12), (0, 0, -1)), k=.03), (-.8, -1.1, .05), (.8, .95, 1.0), SLIP, 200, None, (), 52)
        for i in range(8):                                                    # the fleece around the ankle
            a, r = 2 * pi * i / 8, .4 + .1 * (i % 3) / 2
            ico((r * sin(a) * 1.05, .26 - r * cos(a) * 1.08, .76 - .13 * (i % 3) / 2 - .1 * max(0, cos(a))), (.27, .26, .2), FLEECE, 1, .16, seed=i)


MODELS = {
    "Octopus_Body": octopus_body, "Octopus_Head": octopus_head,
    "Frog_Body": frog_body, "Frog_Head": frog_head, "Frog_Jaw": frog_jaw,
    "Grandma_Body": grandma_body, "Grandma_Head": grandma_head, "Grandma_Jaw": grandma_jaw,
}
for s_, k_ in ((1, "L"), (-1, "R")):
    MODELS.update({f"Octopus_Fore{k_}": partial(octopus_fore, s_), f"Octopus_Arm{k_}": partial(octopus_low, s_), f"Octopus_Curl{k_}": partial(octopus_curl, s_),
                   f"Frog_Arm{k_}": partial(frog_arm, s_), f"Frog_Leg{k_}": partial(frog_leg, s_),
                   f"Grandma_Arm{k_}": partial(grandma_arm, s_), f"Grandma_Fore{k_}": partial(grandma_fore, s_), f"Grandma_Leg{k_}": partial(grandma_leg, s_), f"Grandma_Shin{k_}": partial(grandma_shin, s_)})


def build(models):
    args = sys.argv[sys.argv.index("--") + 2:]
    if args:                                                                  # a character's name stands for all of its pieces
        sys.argv.extend(k for k in models if any(k.startswith(a + "_") for a in args))
    run({name: piece(fn) for name, fn in models.items()})


if __name__ == "__main__":
    build(MODELS)

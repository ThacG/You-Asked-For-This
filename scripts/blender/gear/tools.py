"""Stapler, hook, paper clip, time card and punch clock."""
from gearkit import *  # noqa: F403


def stapler():
    """The nose looks to -y, the reel sits on the side +x."""
    # foot and base
    rbox((0, 0, 0), (3.0, 9.3, .42), "ggrip:pad", .55, .1, seg=3, bseg=1)
    side(soft([(-4.45, .36), (4.45, .36), (4.45, 2.55), (4.05, 2.95), (3.35, 2.85), (2.5, 1.75), (1.7, 1.42), (-4.2, 1.12), (-4.45, .9)], .3, 1, True), -1.3, 1.3, RED, .14, 1)
    box((0, -3.35, 1.17), (1.9, 1.75, .2), STL, .07, (2, 0, 0), seg=1)                       # the anvil with its two grooves
    for s in SIDES:
        box((s * .3, -3.35, 1.275), (.42, .3, .03), HOLE, 0, (2, 0, 0))
        screw((s * 1.3, 3.62, 2.1), .36, 90 * s, STL, 9)
    # the channel the staples lie in
    box((0, -.2, 3.2), (1.9, 7.0, 1.15), STLD, 0)
    box((.97, -.5, 3.42), (.12, 6.2, .3), STL, 0)
    box((-.97, -.5, 3.42), (.12, 6.2, .3), STL, 0)
    box((0, 3.3, 2.9), (1.7, 1.5, 3.2), STLD, 0)                                     # hinge column
    # the mouth
    for c, s in (((0, -4.15, 3.98), (2.3, 1.15, .2)), ((0, -4.15, 2.52), (2.3, 1.15, .2)), ((1.06, -4.15, 3.25), (.2, 1.15, 1.35)), ((-1.06, -4.15, 3.25), (.2, 1.15, 1.35))):
        box(c, s, STL, .05 if s[0] > 1 else 0, seg=1)
    quad(-.97, .97, 2.6, 3.9, -3.74, HOLE)
    for s in SIDES:
        box((s * 1.02, -2.85, 3.22), (.26, .95, 1.5), STL, .06, seg=1)                        # clamp with its screw
        screw((s * 1.15, -2.85, 3.62), .15, 90 * s, STLD, 6, False)
        screw((s * 1.16, -4.45, 2.72), .1, 90 * s, STLD, 5, False)
    # the staple that looks out
    with at((0, 0, 0)):
        side([(-4.0, 3.18), (-5.95, 3.18), (-6.08, 3.05), (-6.08, 1.95), (-6.38, 1.85), (-6.38, 3.3), (-6.2, 3.48), (-4.0, 3.48)], -.5, .5, STL, .05, 1)
    # the red arm, drawn through sections
    rows = []
    for y, w, lo, hi in ((-4.62, .86, 4.3, 5.1), (-4.78, 1.12, 4.1, 5.32), (-4.66, 1.32, 3.96, 5.52), (-4.2, 1.42, 3.92, 5.72), (-2.6, 1.47, 3.94, 6.1), (-.8, 1.47, 3.96, 6.28), (.6, 1.46, 4.1, 6.3),
                         (1.5, 1.45, 4.55, 6.22), (2.4, 1.42, 4.72, 6.02), (3.6, 1.36, 4.72, 5.6), (4.25, 1.22, 4.7, 5.3), (4.4, .95, 4.75, 5.1)):
        q = min(.42, (hi - lo) * .36)
        rows.append([(x, y, z) for x, z in rounded(-w, w, lo, hi, (.1, .1, q, q), 2)])
    grid(rows, RED, 48, True, inside=True)
    face(rows[0], RED), face(rows[-1][::-1], RED)
    # the handle
    path = curve([(0, -2.75, 5.6), (0, -2.72, 6.6), (0, -2.2, 7.9), (0, -1.0, 8.75), (0, .6, 9.0), (0, 2.0, 8.75), (0, 3.05, 7.9), (0, 3.42, 6.6), (0, 3.38, 5.0)], 2)
    sweep(path, .68, GRIP, 8, caps=False, angle=80)
    for y, z in ((-2.74, 6.06), (3.4, 5.72)):
        lathe([(.92, -.14), (.92, .1), (.66, .2)], STLD, (0, y, z), n=11, angle=45)
    with at((0, .6, 9.45)):
        lathe([(.8, -.1), (1.14, .1), (1.14, .24), (.84, .34), (.84, .62)], BRASS, n=16, angle=40)
        lathe([(.86, .56), (1.0, .64), (1.0, .98), (.88, 1.12), (0, 1.17)], ORG, n=14, angle=46)
    # the reel
    with at((1.3, 2.75, 3.55), (0, 90, 0)):                                                  # along z lies the axis, looking to +x
        lathe([(.95, .18), (1.53, .16), (1.53, .0), (1.3, .0)], BRASS, n=16, angle=38)
        lathe([(.95, 1.44), (1.5, 1.45), (1.55, 1.6), (1.43, 1.68), (1.2, 1.68), (1.14, 1.62), (0, 1.62)], BRASS, n=16, angle=38)
        for i in range(3):                                                                   # holes that save weight
            a = rad(i * 120 + 50)
            lathe([(0, 1.632), (.17, 1.632)], HOLE, (cos(a) * .78, sin(a) * .78, 0), n=7)
        lathe([(1.0, .14), (1.2, .22), (1.27, .36), (1.16, .5), (1.27, .64), (1.27, .8), (1.16, .94), (1.27, 1.08), (1.27, 1.24), (1.18, 1.38), (1.0, 1.48)], "gwire:chained", n=18, angle=80)      # the wound up chain, drawn on
        lathe([(.3, 1.6), (.3, 1.95), (.2, 2.02), (0, 2.03)], STLD, n=8, angle=40)
    with at((3.08, 2.75, 3.55), (-24, 0, 0)):                                                 # the crank hangs down and back
        box((0, 0, -.72), (.2, .5, 1.95), BRASS, .08, seg=1)
        cylb((.05, 0, -1.45), (.35, 0, -1.45), .17, STL, 7, 0)
        with at((.3, 0, -1.45), (0, 90, 0)):
            lathe([(0, 0), (.28, .03), (.36, .75), (.28, 1.0), (0, 1.06)], ORG, n=9, angle=50)
    # the chain on its way from the reel to the nose
    p, q = Vector((1.72, 1.55, 3.1)), Vector((1.3, -2.45, 3.0))
    n = 5
    for i in range(n):
        m_ = p.lerp(q, (i + .5) / n) - Vector((0, 0, .22 * sin(pi * (i + .5) / n)))
        chainlink(m_, q - p, (1, 0, .25) if i % 2 else (.25, 0, 1), 1.12, .5, .085, WIRE, 5)


def hook():
    """One giant staple, its legs down. The ring is where the chain holds it."""
    w, t = 2.7, .34
    o = [(-w, .12), (-w + .12, 0), (-w + .56, 0), (-w + .66, .12), (-w + .66, 3.25), (-w + .95, 3.54), (w - .95, 3.54), (w - .66, 3.25), (w - .66, .12), (w - .56, 0), (w - .12, 0), (w, .12), (w, 3.85), (w - .35, 4.2), (-w + .35, 4.2), (-w, 3.85)]
    front(o, -t, t, STL, .1, 2)
    kit.box((0, 0, 4.05), (1.7, 1.15, 1.3), ORG, .16, seg=2)
    for s in SIDES:
        for x in (-.44, .44):
            screw((x, s * .575, 4.05), .2, 0 if s < 0 else 180, STLD, 8, False)
    lathe([(.42, 4.6), (.42, 4.82), (.3, 4.9), (.26, 5.05)], STL, n=10, angle=40)
    kit.box((0, 0, 4.98), (.62, .5, .42), STL, .1, seg=1)
    torus((0, 0, 5.72), .68, .19, WIRE, (90, 0, 0), n=18, k=8)


def clip():
    """One link of the chain. Standing upright, its middle at z 2.4."""
    arc = lambda cx, cz, r, a, b, n: [(cx + r * cos(rad(a + (b - a) * i / n)), cz + r * sin(rad(a + (b - a) * i / n))) for i in range(n + 1)]
    pts = [(-.42, 2.85)] + arc(0, 1.45, .42, 180, 360, 8) + arc(-.19, 4.0, .61, 0, 180, 9) + arc(0, 1.0, .8, 180, 360, 9) + [(.8, 3.55)]
    sweep([(x, 0, z) for x, z in pts], .155, WIRE, 6, angle=89)


def card():
    """The print looks to the front and to the back. One corner is dog-eared."""
    w, h, t = 3.1, 4.75, .07
    o = [(-w / 2, .08), (-w / 2 + .08, 0), (w / 2 - .06, 0), (w / 2, .06), (w / 2, h - .34), (w / 2 - .3, h), (-w / 2 + .22, h), (-w / 2, h - .2)]
    bm = kit.plate_bm(o, t * 2, .035, 1)
    cuts = []
    for z in (1.15, 2.45, 3.45):                                       # round holes along the edge, square ones from the clock
        c = bmesh.new()
        bmesh.ops.create_cone(c, cap_ends=True, segments=12, radius1=.13, radius2=.13, depth=1, matrix=Matrix.Translation((-w / 2 + .36, z, 0)))
        cuts.append((c, 1))
    for x, z in ((.85, 1.586), (-.02, 1.586), (.85, .908)):
        c = kit._box((.24, .24, 1))
        bmesh.ops.translate(c, vec=(x, z, 0), verts=c.verts)
        cuts.append((c, 1))
    bm = kit.carve(bm, cuts)
    way = Vector((1, -1, 0)).normalized()
    fold = Vector((w / 2 - .92, 0, 0))
    for k in (0, .13, .26):
        bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=fold + way * k, plane_no=way, dist=1e-4)
    for z in (1.0, 2.1, 3.2, 4.1):
        bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=(0, z, 0), plane_no=(0, 1, 0), dist=1e-4)
    for v in bm.verts:
        d = (v.co - fold).dot(way)
        if d > 1e-4:                                                   # rolls up towards the front
            a = min(d / .2, 2.1)
            straight = max(0, d - .42)
            k = .2 * sin(a) + straight * cos(2.1)
            up = .2 * (1 - cos(a)) + straight * sin(2.1)
            z = v.co.z - t
            v.co += way * (k - d + z * -sin(a)) + Vector((0, 0, up + z * (cos(a) - 1)))
        v.co.z += .07 * sin(v.co.y * 1.15 + .4)
    with at((0, t, 0), (90, 0, 0)):
        emit(bm, [CARD, "givoryD:stock"], 40)


def clock():
    """Slot in front, dial above it, lever on its left side as seen by itself (+x)."""
    for x in SIDES:
        for y in SIDES:
            lathe([(0, 0), (.3, 0), (.36, .06), (.36, .5)], GRIP, (x * 1.6, y * 1.15, 0), n=9, angle=45)
    rbox((0, .05, .38), (4.35, 3.5, 2.75), IV, .55, .22, seg=4, bseg=2)
    hull = lambda y, i: [(x, y, z) for x, z in rounded(-1.95 + i, 1.95 - i, 2.9, 6.3 - i, (0, 0, 1.2 - i, 1.2 - i), 7)]
    rows = [hull(1.6, .24), hull(1.53, .07), hull(1.36, 0), hull(-1.21, 0), hull(-1.38, .07), hull(-1.45, .24)]
    grid(rows, IV, 50, True)
    face(rows[-1], IV), face(rows[0][::-1], IV)
    # a brass strap over the top
    arch = [(x, z) for x, z in rounded(-2.0, 2.0, 3.0, 6.35, (0, 0, 1.25, 1.25), 7)[1:]]
    grid([[(x * k, y, 4.6 + (z - 4.6) * k) for x, z in arch] for y, k in ((-.5, .97), (-.5, 1.012), (1.0, 1.012), (1.0, .97))], BRASS, 50, inside=True)
    # the dial
    front(rounded(-1.68, 1.68, 2.98, 5.98, (.3, .3, .8, .8), 4), -1.66, -1.3, BRASS, .09, 2)
    with at((0, -1.64, 4.46), (90, 0, 0)):
        lathe([(1.42, -.05), (1.42, .1), (1.34, .2), (1.24, .2), (1.16, .05)], BRASS, n=26, angle=40)
        lathe([(0, .045), (1.18, .045)], IVL, n=26)
    for i in range(12):
        a = rad(i * 30)
        r0, r1, w = (.8, 1.07, .06) if i % 3 == 0 else (.9, 1.07, .04)
        c = Vector((sin(a), 0, cos(a)))
        s_ = Vector((cos(a), 0, -sin(a))) * w
        face([tuple(Vector((0, -1.7, 4.46)) + q) for q in (c * r0 + s_, c * r1 + s_, c * r1 - s_, c * r0 - s_)], INK)
    for a, long, w, y in ((-62, .66, .1, -1.75), (52, .95, .07, -1.79)):
        with at((0, y, 4.46), (0, a, 0)):
            box((0, 0, long / 2 - .08), (w * 1.5, .05, long), INK, .015, seg=1)
    screw((0, -1.79, 4.46), .17, 0, INK, 10, False)
    for x, z in ((-1.38, 3.28), (1.38, 3.28), (-1.3, 5.6), (1.3, 5.6)):
        screw((x, -1.66, z), .15, 0, STLD, 7, False)
    # the mouth that bites the card: wide enough for it
    o, i = rounded(-1.86, 1.86, 1.2, 2.3, .2, 3), rounded(-1.64, 1.64, 1.42, 2.08, .1, 3)
    grid([[(x, -1.66, z) for x, z in o], [(x, -1.9, z) for x, z in o], [(x * .98, -1.97, 1.75 + (z - 1.75) * .95) for x, z in o], [(x * 1.015, -1.97, 1.75 + (z - 1.75) * 1.04) for x, z in i], [(x, -1.9, z) for x, z in i], [(x, -1.72, z) for x, z in i]], lambda r, c: BRASS if r < 4 else HOLE, 40, True)
    face([(x, -1.725, z) for x, z in i], HOLE)
    for k in range(6):                                                # small blunt teeth
        x = -1.15 + k * .46
        face([(x - .17, -1.86, 2.07), (x - .08, -1.84, 1.93), (x + .08, -1.84, 1.93), (x + .17, -1.86, 2.07)], IVL)
    # the lever
    with at((2.14, .15, 2.15), (0, 90, 0)):
        lathe([(.58, 0), (.58, .14), (.48, .2), (.2, .2), (.2, .34), (0, .36)], STL, n=14, angle=40)
    with at((2.42, .15, 2.15), (-7, 0, 0)):
        box((0, 0, 1.25), (.16, .42, 2.9), STL, .06, seg=1)
        kit.box((.12, 0, 3.15), (.95, 1.0, 1.05), ORG, .2, seg=2)
    # the back: a plate with its screws and a key hole
    front(rounded(-1.35, 1.35, 1.0, 5.2, .25, 2), 1.55, 1.9, IVD, .07, 1)
    for x, z in ((-1.1, 1.25), (1.1, 1.25), (-1.1, 4.95), (1.1, 4.95)):
        screw((x, 1.9, z), .13, 180, STLD, 6, False)
    with at((0, 1.9, 3.3), (-90, 0, 0)):
        lathe([(.42, -.05), (.42, .08), (.34, .12), (0, .12)], BRASS, n=12, angle=40)
    box((0, 2.03, 3.3), (.12, .02, .42), HOLE, 0)


MODELS = {"GearStapler": stapler, "GearHook": hook, "GearClip": clip, "GearCard": card, "GearClock": clock}

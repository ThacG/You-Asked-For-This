"""The capsule of the tutorial: a blue lunchbox as large as a hut, with a warm little cabin inside.
Written as if its door looked to the front, x along its 20 studs, and turned towards the entrance of the course at the end."""
from coursekit import *  # noqa: F403

BLUE, DARK, TRIM = "ccase:gloss", "ccaseD:gloss", "cgreyD:gloss"
W, H, D = 20, 12.4, 12.0                                          # the case without its handle
X, DOOR, TALL = -.9, 6.2, 8.5                                      # the door: its middle, how wide and how high


def case(grow=0., r=2.3, n=10):
    return rr(W-.5+grow*2, H-.5+grow*2, r+grow, n, (0, .45+(H-.5)/2))


def doorway(i=0., n=10):
    w, h = DOOR/2+i, TALL+i
    r = 1.25+i*.6
    return [(X-w, 1.0-i), (X+w, 1.0-i)]+arcpts(r, 0, 90, n, (X+w-r, 1+h-r-.0))+arcpts(r, 90, 180, n, (X-w+r, 1+h-r))


def capsule():
    back, face = 5.95, -5.75
    # the case, with its edges rounded in three steps, hollowed out behind the door
    bm = bmesh.new()
    steps = [(back, 1.1), (back-.25, .5), (back-.75, .12), (back-1.3, 0), (face+1.3, 0), (face+.75, .12), (face+.25, .5), (face, 1.1)]
    rings = [[bm.verts.new((x, y, z)) for x, z in rr(W-.5-2*i, H-.5-2*i, 2.3-i*.8, 10, (0, .45+(H-.5)/2))] for y, i in steps]
    for a, b in zip(rings, rings[1:]):
        for i in range(len(a)):
            j = (i+1) % len(a)
            bm.faces.new((a[i], a[j], b[j], b[i]))
    bm.faces.new(rings[0]), bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    cut = plate_bm(doorway(.02), 6.2)
    bmesh.ops.rotate(cut, cent=(0, 0, 0), matrix=Euler((pi/2, 0, 0)).to_matrix(), verts=cut.verts)
    bmesh.ops.translate(cut, vec=(0, .0, 0), verts=cut.verts)
    with at():
        emit(carve(bm, [(cut, 1)]), [BLUE, "cwall:crate"], 42)
    # where the two halves meet, and the rails around both faces
    for y, g, w, m in ((1.2, .1, .34, DARK), (.62, .13, .5, "ccase:gloss"), (4.55, .07, .22, DARK), (-4.35, .07, .22, DARK)):
        frame_xz(case(g), case(-.3), w, m, y+w/2, .05)
    # feet
    for x in (-7.4, 7.4):
        for y in (-3.6, 3.8):
            drum([(0, 0), (.85, 0), (.95, .1), (.8, .62), (0, .62)], "cink:gloss", (x, y, 0), n=16)
    # the cabin
    x0, x1, yb = X-DOOR/2, X+DOOR/2, -.02
    for k in range(6):                                           # planks at the back and under the feet
        w = DOOR/6
        B((x0+w*(k+.5), yb-.05, 1+TALL/2), (w-.07, .1, TALL-.1), ("cwall:crate", "cgold:crate")[k % 2], .02)
    for k in range(5):
        B((X, -.55-k*1.06, 1.06), (DOOR-.1, .99, .14), ("cwallD:crate", "ccrate:crate")[k % 2], .02)
    for s in (-1, 1):                                            # a bench on both sides, with a cushion
        xx = X+s*(DOOR/2-.62)
        B((xx, -2.1, 1.55), (1.2, 3.6, .9), "ccrateD:crate", .05)
        rbox((xx, -2.1, 1.98), (1.16, 3.5, .42), "cred:rug", .2, .12, seg=2, bseg=2)
        B((X+s*(DOOR/2-.1), -2.8, 5.6), (.14, 5.2, .22), "cwallD:crate", .03)
        for k in range(3):
            with at((X+s*(DOOR/2-.17), -1.0-k*1.3, 5.6), (0, 0, -90*s)):
                sweep([(0, 0, 0), (0, -.28, -.05), (0, -.32, .18)], .06, GOLD, 5)
    front([(0, .1), (1.02, .1), (1.1, .2), (1.3, .2), (1.38, .1), (1.38, 0)], ["cscreen:gloss", TRIM, TRIM, TRIM, TRIM], X, 6.1, -.1, 36)   # a round window
    for a, b, r in ((-.4, .35, .09), (.35, -.1, .06), (.1, .55, .05), (-.15, -.45, .07), (.5, .4, .04)):
        front([(0, .02), (r, .02)], "cwhite:sheet", X+a, 6.1+b, -.205, 6)
    up(X, 9.1, 3.4, .36, -1.6, 1.0, "cgrey:gloss", .16, .05, 2), B((X, -2.1, 8.9), (3.0, .7, .1), "g_warm", 0)
    for s in (-1, 1):                                            # light in the corners, so that it is warm inside from far away
        B((X+s*(DOOR/2-.12), -.22, 4.9), (.2, .2, 7.4), "g_warm", 0), B((X+s*(DOOR/2-.1), -5.0, 8.3), (.16, .5, .3), "ccaseD:gloss", 0)
    # the frame of the door
    frame_xz(doorway(1.15), doorway(-.05), .78, TRIM, face+.25, .24)
    frame_xz(doorway(.72), doorway(.1), .2, "cgrey:gloss", face-.42, .07)
    for s in (-1, 1):
        for z in (2.0, 4.6, 7.2):
            front([(0, .07), (.12, .06), (.17, 0)], "cgold:gilt", X+s*(DOOR/2+.86), z, face-.44, 8)
    B((X, face-.35, .72), (DOOR+.9, .9, .42), "cgreyD:gloss", .1)
    for k in range(7):
        B((X-2.55+k*.85, face-.4, .94), (.5, .6, .06), "cink:gloss", .02, (0, 0, 0))
    up(X, 10.2, 4.3, .86, face+.2, .68, TRIM, .36, .1, 3), up(X, 10.2, 3.7, .46, face-.4, .17, "g_pale", .2, .05, 3)
    for x in (X-DOOR/2-2.35, X+DOOR/2+2.1):                        # lights on both sides
        up(x, 5.3, 1.0, 3.5, face+.2, .5, TRIM, .46, .1, 7), up(x, 5.3, .6, 2.8, face-.24, .3, "g_warm" if x < X else "g_pale", .27, .08, 7)
    # the badge: fork and spoon
    bx, bz = 7.15, 7.1
    front([(0, .22), (1.72, .22), (1.8, .28), (1.95, .28), (2.02, .18), (2.02, 0)], ["cwhite:gloss", "cwhite:gloss", "cgrey:gloss", "cgrey:gloss", "cgrey:gloss"], bx, bz, face+.02, 48)
    with at((bx, face-.2, bz), (0, 42, 0)):
        xz([(-.13, -1.35), (.13, -1.35), (.11, .2), (-.11, .2)], 0, .1, "cred:gloss", .03)
        xz([(.42*cos(rad(a)), .72+.62*sin(rad(a))) for a in range(0, 360, 12)], -.02, .14, "cred:gloss", .05)
        xz([(.24*cos(rad(a)), .78+.36*sin(rad(a))) for a in range(0, 360, 15)], -.15, .03, "credD:gloss", 0)
    with at((bx, face-.3, bz), (0, -42, 0)):
        xz([(-.13, -1.35), (.13, -1.35), (.11, .1), (.4, .34), (.42, .66), (-.42, .66), (-.4, .34), (-.11, .1)], 0, .1, "cnavy:gloss", .03)
        for x in (-.33, 0, .33):
            xz([(x-.09, .6), (x+.09, .6), (x+.06, 1.35), (x-.06, 1.35)], 0, .1, "cnavy:gloss", .02)
    # the handle on top, on two metal feet
    top = H
    path = curve([(-4.1, 0, top-.1), (-4.05, 0, top+1.0), (-3.3, 0, top+1.8), (-1.6, 0, top+1.92), (1.6, 0, top+1.92), (3.3, 0, top+1.8), (4.05, 0, top+1.0), (4.1, 0, top-.1)], 7)
    sec = [(a*.6, b*.85) for a, b in ((1, .4), (.87, .8), (.5, 1), (-.5, 1), (-.87, .8), (-1, .4), (-1, -.4), (-.87, -.8), (-.5, -1), (.5, -1), (.87, -.8), (1, -.4))]
    sweep(path, 1, "corange:gloss", section=sec, angle=50)
    sweep([(x, y, z-.16) for x, y, z in path[12:-12]], 1, DARK, section=[(a*.9, b*.82) for a, b in sec], angle=50)
    for k in range(5):
        B((-1.6+k*.8, 0, top+2.52), (.16, 1.0, .08), "cgoldD:board", .03)
    for s in (-1, 1):
        rbox((s*4.1, 0, top-.02), (2.0, 2.4, .34), STEEL, .4, .1, seg=3, bseg=1)
        rbox((s*4.1, 0, top+.28), (1.6, 2.05, .42), TRIM, .3, .1, seg=3, bseg=1)
        for y in (-.8, .8):
            drum([(0, .1), (.13, .08), (.16, 0)], GOLD, (s*4.98, y, top+.3), n=8)
        # the clasps
        with at((s*6.9, -.3, top-.05)):
            rbox((0, 0, 0), (1.5, 1.9, .3), STEEL, .3, .08, seg=3, bseg=1)
            sweep(curve([(0, .55, .3), (0, .5, .75), (0, 0, .95), (0, -.6, .6), (0, -.95, .15)], 3), .17, STEEL, 8)
            cyl((0, .55, .38), .2, 1.0, TRIM, (0, 90, 0), .04, 10)
    # behind: hinges, and a grille
    for x in (-5.5, 0, 5.5):
        cyl((x, 1.1, .5), .3, 2.4, STEEL, (0, 90, 0), .06, 10)
    for k in range(6):
        B((0, back+.02, 4.5+k*.62), (7.5, .14, .32), DARK, .05)
    frame_xz([(-x, z) for x, z in rr(8.6, 4.6, .5, 3, (0, 6.05))], [(-x, z) for x, z in rr(7.9, 3.9, .3, 3, (0, 6.05))], .22, TRIM, back+.14, .05)
    # tape at the corners, as in the picture, and two dents that were repaired
    e, f = W/2-.25, face
    for z, w in ((10.2, 1.5), (4.1, 1.5), (7.7, 1.1)):
        for s in ((1, -1) if z == 4.1 else (1,)):
            p = [(s*(e-2.0), f-.03, z), (s*(e-1.05), f+.0, z), (s*(e-.42), f+.2, z), (s*(e-.06), f+.75, z), (s*(e+.07), f+1.5, z), (s*(e+.07), f+3.1, z)]
            if z < 10:
                tape(p if s > 0 else p[::-1], w, way=(0, .0, 1))
    tape([(5.6, f+.75, H-.0), (5.6, f+1.4, H+.05), (5.6, f+3.2, H+.06)][::-1]+[(5.6, f+.2, H-.5), (5.6, f-.02, H-1.2), (5.6, f-.04, H-2.1)], 1.5)
    tape([(-7.4, back+.04, 3.2), (-7.4, back+.06, 4.6), (-7.5, back+.04, 6.0)], 1.5)


def lunch():
    with at((.15, 0, 0), (0, 0, -90)):
        capsule()


MODELS = {"LunchCapsule": lunch}

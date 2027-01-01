"""The yard with its painted trees, everything drawn on the floor with chalk, the doors, the pad and the pencil."""
from coursekit import *  # noqa: F403

OUT = "cbanner:board"


def tree(x, top, w, h, trunk, seed):
    z = top
    crown = blob(x, z, w, h, 8, .1, 64, seed)
    xz(grown(crown, .22), -.12, .07, OUT, .02)
    t = trunk
    body = [(x-t*1.5, .55), (x-t*.9, 1.2), (x-t*.62, 2.4), (x-t*.8, z-h*.5), (x-t*2.1, z-h*.24), (x-t*1.8, z-h*.18), (x-t*.45, z-h*.36), (x-t*.3, z-h*.1), (x+t*.1, z-h*.1), (x+t*.3, z-h*.36), (x+t*1.9, z-h*.14), (x+t*2.2, z-h*.2), (x+t*.9, z-h*.48), (x+t*.62, 2.4), (x+t*.95, 1.2), (x+t*1.6, .55)]
    xz(crown, -.16, .07, "ctree:board", .02)
    xz(grown(body, .15), -.2, .06, OUT, 0)
    xz(body, -.235, .07, "ctrunk:board", .02)
    for k in range(9):                                           # dabs of lighter paint
        a = k*2.4+seed
        r = .18+.24*((k*37) % 10)/10
        px, pz = x+w*r*1.35*cos(a), z+h*(.08+r*.9*abs(sin(a)))
        stroke([(px-.3, pz-.06), (px, pz+.1), (px+.32, pz+.0)], .11, ("chill:board", "cleafL:board", "cgoldD:board")[k % 3], -.215, .04)
    for k in (-.25, .2):
        stroke([(x+t*k, 1.5), (x+t*k*.8, z-h*.5)], .045, "credD:board", -.29, .03)


def trees():
    for x in (-15, -5, 5, 15):                                    # what holds it up behind
        plate([(0, 0), (.95, 0), (.12, 9.5), (0, 9.5)], .24, CARDD, (x, .28, 0), (90, 0, 90), 0)
    B((0, .6, .15), (33, .7, .3), CARDD, .04)
    sky = [(-18, 0), (18, 0), (17.9, 12.7), (9, 12.9), (2, 12.65), (-7, 12.95), (-17.85, 12.6)]
    xz(sky, .3, .3, CARD, .04)
    xz([(-17.75, .1), (17.75, .1), (17.65, 12.42), (9, 12.62), (2, 12.38), (-7, 12.68), (-17.6, 12.33)], .0, .1, "csky:board", .03)
    for a, b in zip(sky[2:], sky[3:]):
        flutes((a[0], .15, a[1]), (b[0], .15, b[1]), .3, step=.42)
    hill = [(-17.75, .1), (17.75, .1)]+[(17.75-35.5*k/24, 4.0+.55*sin(k*.62+.6)+.3*sin(k*1.4)) for k in range(25)]
    xz(hill, -.08, .06, "chill:board", .02)
    near = [(-17.75, .1), (17.75, .1)]+[(17.75-35.5*k/24, 1.25+.3*sin(k*.9+2)) for k in range(25)]
    xz(near, -.13, .06, "ctree:board", .02)
    for x, z, w, h, n in ((-5.4, 10.6, 5.6, 2.3, 7), (15.3, 11.3, 3.2, 1.3, 6)):   # clouds
        c = blob(x, z, w, h, n, .13, 48, .5, .14)
        xz(grown(c, .14), -.08, .05, "cplum:board", 0), xz(c, -.1, .08, "ccloud:board", .02)
        stroke([(x-w*.25, z-h*.12), (x-w*.05, z+h*.08), (x+w*.12, z-h*.1)], .06, "cgrey:board", -.17, .03)
    sx, sz = 2.9, 10.1                                          # the sun
    front([(0, .1), (1.15, .1), (1.25, .05), (1.25, 0)], "cgold:board", sx, sz, -.09, 26)
    front([(.78, .12), (.86, .12)], "corange:board", sx, sz, -.09, 26)
    for k in range(10):
        a = rad(36*k+8)
        r0, r1 = 1.6, 2.35 if k % 2 else 2.05
        p = Vector((cos(a), sin(a)))
        q = Vector((-p.y, p.x))*.13
        xz([tuple(Vector((sx, sz))+p*r0-q*.8), tuple(Vector((sx, sz))+p*r1-q), tuple(Vector((sx, sz))+p*r1+q), tuple(Vector((sx, sz))+p*r0+q*.8)], -.09, .07, "cgold:board", 0)
    tree(-11.6, 6.4, 8.2, 6.0, .78, .4), tree(10.6, 6.9, 9.6, 6.8, .95, 1.7)
    for k in range(6):                                           # the fence between them, drawn by hand
        x = -6.2+k*2.3
        post_ = [(x-.24, .9), (x+.24, .9), (x+.27, 3.9+.2*sin(k*2)), (x, 4.25+.2*sin(k*2)), (x-.25, 3.85+.2*sin(k*2))]
        xz(grown(post_, .11), -.19, .05, OUT, 0), xz(post_, -.215, .09, "ctrunk:board", .02)
    for z, tilt in ((3.1, .18), (1.95, -.12)):
        rail = [(-7.3, z-.17-tilt), (6.3, z-.17+tilt), (6.3, z+.17+tilt), (-7.3, z+.17-tilt)]
        xz(grown(rail, .11), -.18, .05, OUT, 0), xz(rail, -.2, .08, "corange:board", .02)
    for k in range(15):                                          # tufts of grass
        x = -16.5+k*2.35
        if abs(x+11.6) > 1.6 and abs(x-10.2) > 1.9:
            stroke([(x-.3, 1.15), (x-.12, .55)], .07, "cleafL:board", -.19, .04), stroke([(x, 1.35), (x+.0, .55)], .07, "cleafL:board", -.2, .04), stroke([(x+.32, 1.1), (x+.14, .55)], .07, "cleafL:board", -.19, .04)
    for x, a in ((-17.1, -8), (17.1, 8)):
        tape([(x, -.1, 11.2), (x, -.14, 12.2), (x, .0, 12.75), (x, .32, 12.7), (x, .36, 12.0)], 1.5)


def wobble(pts, by, seed=0.):
    return [(x+by*sin(i*1.9+seed), y+by*cos(i*2.7+seed)) for i, (x, y) in enumerate(pts)]


def star_():
    a, b = star(5, 1.5, .7), star(5, 1.14, .5)
    a, b = wobble(a, .03), wobble(b, .03, 1)
    for i in range(10):
        j = (i+1) % 10
        plate([a[i], a[j], b[j], b[i]], .05, "cyellow:chalk", b=0)


def arrow():
    shaft = [(-2.95, -.2), (-1, -.25), (.9, -.2), (2.2, -.23), (2.2, .2), (.9, .25), (-1, .2), (-2.9, .24)]
    plate(shaft, .07, CHALK, b=0)
    head = [(1.55, 1.42), (1.3, 1.1), (2.05, .2), (2.05, -.2), (1.25, -1.15), (1.55, -1.45), (3.0, -.06), (3.0, .08)]
    plate(head, .085, CHALK, b=0)


def painted_ring():
    n = 28
    for k in range(n):
        if k % 7 == 6:
            continue
        a = 360*k/n
        w = .29+.03*sin(k*1.7)
        o = arcpts(9.66+w, a, a+360/n*.68, 4)+arcpts(9.66-w, a+360/n*.68, a, 4)
        plate(wobble(o, .025, k), .07, CHALK, b=0)
    for k in range(4):                                            # which way it drives
        a = 360*(k*7+6)/n
        with at((9.5*cos(rad(a+4)), 9.5*sin(rad(a+4)), 0), (0, 0, a+94)):
            plate([(-.95, .68), (-.5, .2), (-.95, .2), (-.95, -.2), (-.5, -.2), (-.95, -.5), (-.68, -.5), (1.05, 0), (-.68, .7)], .08, CHALK, b=0)


def flap():
    """Half of a door. Its hinge stands at 0 and it hangs along -Y."""
    def sheet_(x0, x1, m, b=.03, i=0.):
        yz([(-.04-i, .12+i), (-3.9+i, .12+i), (-3.94+i, 8.5-i), (-3.6+i, 8.92-i), (-.04-i, 8.9-i)], x0, x1, m, b)
    sheet_(-.21, -.1, CARD), sheet_(.1, .21, CARD)
    yz([(-.1, .2), (-3.84, .2), (-3.86, 8.46), (-3.56, 8.84), (-.1, 8.82)], -.11, .11, CARDD, 0)
    flutes((0, -3.86, .2), (0, -3.88, 8.4), .26, step=.3, up_=(0, -1, 0)), flutes((0, -3.5, 8.85), (0, -.1, 8.83), .26, step=.3)
    for s in (-1, 1):
        with at((s*.21, 0, 0), (0, 0, 90*s)):
            # seen from its own front: u runs along the flap
            u = lambda y: y*-s*-1
            a = [(u(-.75), .8), (u(-3.3), .8), (u(-3.3), 8.1), (u(-.75), 8.1)]
            for p, q in zip(a, a[1:]+a[:1]):
                stroke([p, ((p[0]+q[0])/2, (p[1]+q[1])/2), q], .045, CARDD, 0, .03)
            stroke([(u(-1.0), 5.9), (u(-2.0), 6.75), (u(-3.0), 5.9)], .1, CHALK, 0, .04)
            stroke([(u(-1.0), 5.2), (u(-2.0), 6.05), (u(-3.0), 5.2)], .1, CHALK, 0, .04)
            up(u(-3.2), 3.9, .62, 1.9, .0, .1, "cviolet:board", .28, .03, 3)        # where to push
            up(u(-3.2), 3.9, .36, 1.5, -.08, .05, "cvioletD:board", .17, .02, 3)
            for z, w in ((1.3, .95), (4.6, .8), (7.6, .95)):
                with at((u(-.38), 0, z), (0, 4*s, 0)):
                    tape([(-.45, .0, 0), (0, -.045, 0), (.5, -.015, 0)] if u(-1) < 0 else [(-.5, -.015, 0), (0, -.045, 0), (.45, 0, 0)], w, way=(0, 0, 1))


def pad():
    n = 48
    drum([(0, 0), (4.9, 0), (5.0, .05), (5.0, .1), (4.94, .14)], "cink:gloss", n=n)
    bm = bmesh.new()                                              # slanted stripes all around
    k = 64
    lo = [bm.verts.new((4.96*cos(2*pi*i/k), 4.96*sin(2*pi*i/k), .12)) for i in range(k)]
    hi = [bm.verts.new((4.78*cos(2*pi*(i+1.0)/k), 4.78*sin(2*pi*(i+1.0)/k), .44)) for i in range(k)]
    for i in range(k):
        j = (i+1) % k
        bm.faces.new((lo[i], lo[j], hi[j], hi[i])).material_index = i//2 % 2
    emit(bm, ["cgold:gloss", "cink:gloss"], 30)
    drum([(4.8, .42), (4.8, .5), (4.66, .56), (4.1, .56), (3.95, .5), (3.95, .4)], "cgrey:gloss", n=n)
    drum([(3.97, .46), (0, .46)], "cpad:gloss", n=n)
    for i in range(12):
        a = rad(30*i+15)
        drum([(0, .04), (.1, .04), (.13, 0)], "cgreyD:gloss", (4.38*cos(a), 4.38*sin(a), .56), n=8)
    drum([(3.8, .44), (3.8, .52), (3.62, .52), (3.62, .44)], "g_mint", n=n)
    drum([(2.75, .44), (2.75, .54), (2.2, .54), (2.2, .44)], "g_pale", n=n)
    drum([(1.45, .44), (1.45, .54), (0, .54)], "g_mint", n=36)
    drum([(3.3, .45), (3.3, .49), (3.22, .49), (3.22, .45)], "cleafL:gloss", n=n)


def rest():
    with at():
        pencil(16, 2.4)
    for x in (-3.5, 3.2):                                         # two bits of board keep it from rolling
        for s in (-1, 1):
            plate([(0, 0), (.42, 0), (.05, .8)], .9, CARDD, (x, s*.72, 0), (90, 0, 90 if s > 0 else 90), 0) if s > 0 else plate([(0, 0), (-.42, 0), (-.05, .8)], .9, CARDD, (x, s*.72, 0), (90, 0, 90), 0)
    for k in range(3):                                            # bitten a little, as pencils are
        front([(0, .02), (.13, .02), (.16, 0)], "cgoldD:board", -4.8+k*.5, 1.15+.12*(k % 2), -1.045, 8)


MODELS = {"PaintedTrees": trees, "FloorStar": star_, "FloorArrow": arrow, "PaintedRing": painted_ring, "DoorFlap": flap, "HomePad": pad, "PencilRest": rest}

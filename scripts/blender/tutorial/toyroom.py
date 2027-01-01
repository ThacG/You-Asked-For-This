"""The toy room: a dinosaur glued together from cardboard, with a key in its back and wheels, and what one hides behind.
The game turns Key around the upright line y = 1.3, each pair of wheels around its axle, and Jaw around (y -1, z 4.5). It looks to -Y."""
from coursekit import *  # noqa: F403

SPIKE, WOOD, WOODD = "cspike:board", "ccrate:crate", "ccrateD:crate"


def lerp(pairs):
    """Half the width along y, between the given points."""
    def f(y, z=0):
        for (a, u), (b, v) in zip(pairs, pairs[1:]):
            if y <= b:
                return u+(v-u)*max(0, (y-a)/(b-a))
        return pairs[-1][1]
    return f


def spikes(pts, half=.13):
    """Paper teeth along a line of (y, z, height, lean). Each is a folded triangle."""
    for y, z, h, lean in pts:
        with at((0, y, z), (lean, 0, 0)):
            yz([(-h*.52, -.16), (h*.52, -.16), (h*.3, h*.55), (h*.12, h), (-h*.22, h*.55)], -half, half, SPIKE, .03)


def tooth(x, y, z, h, w, turn=0, m="cpage:sheet"):
    with at((x, y, z), (0, 0, turn)):
        bm = bmesh.new()
        base = [bm.verts.new(p) for p in ((-w/2, -.07, 0), (w/2, -.07, 0), (w/2, .07, 0), (-w/2, .07, 0))]
        tip = bm.verts.new((0, 0, h))
        for i in range(4):
            bm.faces.new((base[i], base[(i+1) % 4], tip))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.normal_update()
        if bm.faces[0].normal.y*(bm.faces[0].calc_center_median().y) < 0:
            bmesh.ops.reverse_faces(bm, faces=bm.faces)
        emit(bm, m, 10)


def seam(pts, x, m=FLUTE, w=.05):
    """A cut edge of cardboard seen from the side x."""
    s = 1 if x > 0 else -1
    for a, b in zip(pts, pts[1:]):
        flutes((x, *a), (x, *b), .26, m, .24, .012, (s, 0, 0))


def dinosaur():
    # the head: wide at the back, narrow at the nose
    head = [(-4.42, 5.25), (-4.48, 6.1), (-4.0, 6.72), (-2.5, 7.28), (-1.5, 7.5), (-.6, 7.2), (-.42, 6.0), (-.5, 4.72), (-1.15, 4.9), (-2.6, 5.02)]
    hw = lerp([(-4.5, .95), (-3.4, 1.22), (-1.6, 1.52), (-.4, 1.42)])
    side_sheet(head, hw, CARD, .05)
    for s in (-1, 1):                                             # cheeks: a second layer of board with an open edge
        cheek = [(-2.3, 5.05), (-2.5, 6.15), (-1.9, 7.1), (-1.0, 7.18), (-.5, 6.4), (-.5, 4.72), (-1.1, 4.78)]
        bm = bmesh.new()
        lo, hi = ([bm.verts.new((s*(hw(y)+d), y, z)) for y, z in cheek] for d in (-.04, .1))
        bm.faces.new(hi)
        for i in range(len(cheek)):
            j = (i+1) % len(cheek)
            bm.faces.new((lo[i], lo[j], hi[j], hi[i]))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.normal_update()
        if [f for f in bm.faces if len(f.verts) == len(cheek)][0].normal.x*s < 0:
            bmesh.ops.reverse_faces(bm, faces=bm.faces)
        bevel(bm, .03, 1, 40)
        emit(bm, CARDL if s < 0 else CARDL, 25)
        e = hw(-1.75)+.1
        with at((s*e, -1.72, 6.33), (0, 0, 0)):                     # round black eyes
            drum([(0, .1), (.36, .1), (.42, .06), (.42, 0)], "cink:gloss", rot=(0, 90*s, 0), n=18)
            drum([(0, .03), (.11, .03), (.11, 0)], "cwhite:gloss", (s*.09, -.13, .15), (0, 90*s, 0), 8)
        with at((s*(hw(-2.0)+.1), -1.85, 6.92), (12, 0, 0)):        # brows
            B((0, 0, 0), (.16, 1.1, .16), CARDD, .03)
        for k in range(6):                                         # upper teeth along the side
            y = -4.05+k*.52
            tooth(s*(hw(y)-.1), y, 5.24-.055*k, -.5+.03*k, .36, 90)
        xz([(s*.45-.13, 6.2), (s*.45+.13, 6.2), (s*.45+.1, 6.4), (s*.45-.1, 6.4)], -4.36, .06, "cink:sheet", 0)
    for x in (-.6, -.2, .2, .6):
        tooth(x, -4.3, 5.27, -.5, .36)
    # neck and body
    neck = [(-1.55, 2.8), (-1.45, 4.3), (-1.1, 5.1), (-.55, 5.6), (.3, 5.5), (1.3, 4.9), (1.5, 2.8)]
    yz(neck, -1.12, 1.12, CARDD, .05)
    body = [(-1.75, 1.35), (-1.95, 2.5), (-1.6, 3.75), (-.7, 4.55), (.6, 4.9), (1.9, 4.65), (2.6, 3.7), (2.65, 2.2), (2.3, 1.35)]
    yz(body, -1.42, 1.42, CARD, .07)
    for s in (-1, 1):
        x0, x1 = sorted((s*1.38, s*1.56))
        yz([(-1.55, 1.5), (-1.75, 2.5), (-1.42, 3.62), (-.6, 4.36), (.65, 4.7), (1.2, 4.6), (1.15, 1.5)], x0, x1, CARDL, .03)
        x0, x1 = sorted((s*1.38, s*1.5))
        yz([(1.28, 1.5), (1.32, 4.55), (1.8, 4.46), (2.42, 3.62), (2.46, 2.25), (2.15, 1.5)], x0, x1, CARD, .03)
        seam([(1.215, 1.6), (1.255, 4.55)], s*1.43)
        # a little arm with two fingers
        with at((s*1.56, -1.2, 3.25), (18, 0, 0)):
            B((s*.2, 0, 0), (.4, .62, 1.0), CARD, .05)
            B((s*.22, -.55, -.4), (.36, 1.15, .42), CARDL, .05)
            for k in (-.11, .11):
                B((s*.22+k, -1.2, -.42), (.13, .3, .3), "cpage:sheet", .03)
    # tail, tapering and turned up at its end
    tail = [(2.4, 2.1), (2.35, 4.05), (3.2, 3.85), (4.48, 4.35), (3.6, 2.9)]
    side_sheet(tail, lerp([(2.3, 1.05), (4.5, .12)]), CARD, .04)
    for s in (-1, 1):
        flutes((s*.95, 2.72, 2.35), (s*.55, 3.55, 2.98), .2, step=.2, lift=.07, up_=(s*1, .43, -.2))
    # strips of tape, as if somebody was in a hurry
    for pts, w, way in (([(-1.60, -.2, 2.0), (-1.60, .75, 2.5)], .72, (0, -.46, .88)), ([(1.60, -.6, 3.7), (1.60, .5, 3.3)], .72, (0, .34, .94)), ([(1.60, .75, 2.4), (1.60, 1.7, 2.5)], .6, (0, 0, 1)), ([(-1.60, .8, 3.9), (-1.56, 1.9, 3.7)], .6, (0, 0, 1)),
                        ([(-1.5, .1, 4.83), (-.6, .1, 4.90), (.6, .1, 4.90), (1.5, .1, 4.83)], .7, (0, 1, .15)),
                        ([(-hw(-2.9)-.03, -2.9, 6.1), (-hw(-2.9)-.03, -2.9, 6.9), (-hw(-2.9)+.2, -2.9, 7.17), (0, -2.9, 7.18), (hw(-2.9)-.2, -2.9, 7.17), (hw(-2.9)+.03, -2.9, 6.9), (hw(-2.9)+.03, -2.9, 6.35)], .55, (0, 1, .36)),
                        ([(-1.07, 2.3, 3.4), (-.97, 2.95, 3.3)], .5, (0, 0, 1)), ([(1.07, 2.3, 2.9), (.97, 2.95, 3.1)], .5, (0, 0, 1))):
        tape(pts, w, way=way)
    for s in (-1, 1):
        tape([(s*1.64, -1.3, 4.95), (s*1.46, -.6, 4.45), (s*1.62, -.1, 4.05)], .55, way=(0, .5, .8))
    spikes([(-2.9, 7.1, .5, 20), (-2.2, 7.3, .68, 14), (-1.35, 7.42, .8, 0), (-.72, 7.1, .7, -38), (-.5, 6.3, .55, -80), (-.15, 5.5, .6, -42), (2.05, 4.45, .6, -38), (2.62, 3.95, .58, -8), (3.2, 3.84, .52, 12), (3.75, 4.02, .42, 20)])
    # the collar the key sits in, and the board everything rolls on
    drum([(.44, 4.72), (.44, 4.98), (.34, 5.06), (.2, 5.06)], GOLDD, (0, 1.3, 0), n=16)
    B((0, .3, 1.3), (2.5, 4.3, .22), CARDD, .04)
    flutes((-1.2, -1.855, 1.3), (1.2, -1.855, 1.3), .2, step=.22, up_=(0, -1, 0))
    for y in (-1.2, 1.8):
        for s in (-1, 1):
            B((s*1.1, y, 1.05), (.24, .62, .62), "cgreyD:gloss", .05)


def jaw():
    """Rests a little open. Its hinge is at y -1, z 4.5."""
    w = lerp([(-4.2, .72), (-3.0, 1.0), (-.6, 1.2)])
    with at((0, -1, 4.5), (9, 0, 0)):
        with at((0, 1, -4.5)):
            out = [(-4.0, 4.1), (-3.95, 4.52), (-2.6, 4.5), (-1.4, 4.62), (-.62, 4.72), (-.55, 4.2), (-1.2, 3.86), (-3.5, 3.72)]
            side_sheet(out, w, CARD, .05)
            side_sheet([(-3.6, 4.5), (-3.55, 4.56), (-2.5, 4.56), (-1.3, 4.66), (-1.25, 4.5)], lambda y, z: w(y)-.25, "credD:board", 0)
            side_sheet([(-3.3, 4.5), (-3.2, 4.68), (-2.2, 4.7), (-1.5, 4.7), (-1.4, 4.5)], lambda y, z: .42, "crubber:sheet", .05)
            for s in (-1, 1):
                for k in range(5):
                    y = -3.7+k*.48
                    tooth(s*(w(y)-.1), y, 4.5, .42-.03*k, .32, 90)
                flutes((s*(w(-3.4)+.012), -3.4, 3.98), (s*(w(-1.3)+.012), -1.3, 4.1), .2, step=.22, up_=(s, 0, 0))
            for x in (-.36, 0, .36):
                tooth(x, -3.85, 4.5, .42, .32)
            tape([(-.3, -3.99, 4.35), (-.3, -3.98, 3.98), (-.3, -3.55, 3.7), (-.3, -3.0, 3.72)], .5)


def key():
    with at((0, 1.3, 0)):
        drum([(.17, 4.8), (.17, 6.42), (.24, 6.46), (.24, 6.62), (.15, 6.68), (0, 6.68)], GOLD, n=14)
        up(0, 6.72, .5, .42, .13, .26, GOLD, .12, .05, 2)
        for s in (-1, 1):
            with at((s*.82, 0, 7.2), (90, 0, 0)):
                lathe([(.36, -.13), (.72, -.13), (.78, -.06), (.78, .06), (.72, .13), (.36, .13), (.3, .06), (.3, -.06), (.36, -.13)], GOLD, n=24, angle=45)
            sweep([(s*.12, 0, 6.74), (s*.42, 0, 6.88)], .15, GOLD, 8)
        drum([(.2, 5.2), (.25, 5.24), (.25, 5.36), (.2, 5.4)], GOLDD, n=14)


def wheels(y):
    def f():
        with at((0, y, .9)):
            cyl((0, 0, 0), .15, 4.4, STEEL, (0, 90, 0), 0, 10)
            for s in (-1, 1):
                with at((s*1.74, 0, 0), (0, 90*s, 0)):
                    lathe([(0, 0), (.78, 0), (.9, .1), (.9, .46), (.8, .56), (.62, .56), (.58, .5), (.34, .5), (.32, .6), (.3, .66), (.16, .7), (0, .7)], ["cred:gloss"]*8+[STEEL]*3, n=30, angle=40)
                    for k in range(4):
                        a = rad(90*k)
                        drum([(0, .04), (.09, .04), (.09, 0)], "credD:gloss", (.46*cos(a), .46*sin(a), .5), n=8)
    return f


def crate(w, h, d, planks):
    """Planks in a frame, a board across each side, and nails. Its lid is nailed on too."""
    t, p = .26, .62
    B((0, 0, h/2), (w-.75, d-.75, h-.5), "cbrown:crate", 0)
    for side, (a, off) in enumerate(((w, d), (d, w), (w, d), (d, w))):
        with at(rot=(0, 0, 90*side)):
            y = -off/2+t
            n = planks
            step = (h-.2)/n
            for i in range(n):
                B((rnd.uniform(-.02, .02), y+.06, .1+step*(i+.5)), (a-.3, t, step-.06), (WOODD, "cbrown:crate", WOODD)[(i*2+side) % 3], .035, (0, 0, 0))
            for z in (p/2, h-p/2):
                B((0, y-.13, z), (a-.02, t, p), WOOD, .05)
            for s in (-1, 1):
                B((s*(a/2-p/2-.0), y-.12, h/2), (p, t, h-2*p), WOOD, .05)
            x, z = a/2-p, h-2*p
            ang = math.degrees(math.atan2(z, 2*x))*(1 if side % 2 == 0 else -1)
            long = math.hypot(2*x, z)
            o = .3/math.cos(math.atan2(z, 2*x))
            pts = [(-x, -z/2), (-x+.42, -z/2), (x, z/2-.42*z/(2*x)), (x, z/2), (x-.42, z/2), (-x, -z/2+.42*z/(2*x))]
            if side % 2:
                pts = [(-q, r) for q, r in pts][::-1]
            xz([(q, r+h/2) for q, r in pts], y+.05, .2, WOOD, .04)
            for s in (-1, 1):
                for z in (.2, .44, h-.2, h-.44):
                    front([(0, .03), (.07, .025), (.07, 0)], "ciron:gilt", s*(a/2-.3+(.1 if z in (.2, h-.2) else -.1)), z, y-.26, 6)
    n = 5
    for i in range(n):
        B((0, (i-(n-1)/2)*(d-.5)/n, h-.16), (w-.3, (d-.5)/n-.06, .24), (WOOD, "ccardL:crate")[i % 2], .035)
    for s in (-1, 1):
        B((s*(w/2-.9), 0, h-.09), (.6, d-.3, .18), WOODD, .04)


def middle():
    crate(5, 5, 5, 5)


def side():
    crate(7, 6, 5.2, 5)


def locker():
    L, D = "clocker:board", "clockerD:board"
    rbox((0, .1, .35), (4, 3.8, 7.65), L, .16, .1, seg=2, bseg=1)
    for s in (-1, 1):
        for y in (-1.3, 1.5):
            B((s*1.65, y, .2), (.5, .5, .4), D, .04)
    frame_xz([(x, z+4.2) for x, z in rr(3.9, 7.5, .2, 2)], [(x, z+4.2) for x, z in rr(3.3, 6.9, .14, 2)], .16, L, -1.78, .04)
    xz([(x, z+4.2) for x, z in rr(3.34, 6.94, .1, 2)], -1.7, .12, D, 0)
    up(0, 4.2, 3.12, 6.72, -1.76, .16, L, .12, .05, 2)
    for k in range(3):                                            # slots to breathe through
        up(0, 6.75-k*.38, 1.6, .17, -1.9, .035, "cink:sheet", .08, 0, 2, 1)
        B((0, -1.97, 6.87-k*.38), (1.72, .1, .07), L, .02, (18, 0, 0))
    up(1.15, 4.35, .42, 1.15, -1.9, .1, STEEL, .12, .03, 2)
    sweep([(1.15, -1.98, 4.68), (1.15, -2.08, 4.5), (1.15, -2.0, 4.1)], .07, GOLDD, 6)
    front([(0, .03), (.06, .03), (.06, 0)], INK, 1.15, 3.97, -2.0, 8)
    with at((-.35, 0, 5.05), (0, -5, 0)):                          # a yellow note
        sheet([[(-.5, -1.93, .55), (.5, -1.93, .55)], [(-.5, -1.95, 0), (.5, -1.95, 0)], [(-.5, -2.0, -.5), (.5, -1.98, -.52)]], "cgold:sheet", .03, 40)
        for k in range(3):
            B((-.02, -1.985, .25-k*.2), (.66-.16*(k == 2), .02, .04), "cgoldD:sheet", 0)
    for i in range(5):
        for j in range(3):
            front([(0, .02), (.055, .02)], "cink:sheet", -.6+i*.3, 1.35+j*.26, -1.9, 6)
    for z in (1.7, 6.6):
        cyl((-1.72, -1.9, z), .09, .6, STEEL, b=.02, n=8)
    for s in (-1, 1):
        B((s*2.0, .1, 7.2), (.03, 2.6, .1), D, 0), B((s*2.0, .1, 1.1), (.03, 2.6, .1), D, 0)
    B((0, .1, 7.99), (3.0, 2.8, .03), D, 0)
    tape([(1.4, -1.96, 7.1), (1.5, -1.95, 7.9), (1.52, -1.7, 8.03), (1.56, -1.0, 8.03)], .6)


def flag():
    """Here one goes on after a mistake: mint, with a chalk tick."""
    drum([(0, 0), (.48, 0), (.5, .08), (.5, .22), (.36, .34), (.16, .4), (0, .4)], CARDD, (-.95, 0, 0), n=18)
    drum([(0, .3), (.13, .3), (.13, 6.6), (0, 6.6)], "cwhite:gloss", (-.95, 0, 0), n=10)
    for k in range(5):
        drum([(.13, 0), (.14, .02), (.14, .4), (.13, .42)], "cred:gloss", (-.95, 0, .9+k*1.05), n=10)
    ball((-.95, 0, 6.75), .24, GOLD, n=12)
    def y(x):
        return .17*sin((x+.85)*2.9)
    rows = []
    for j in range(9):
        u = j/8
        x = -.85+2.2*u
        notch = .42*max(0, u-.72)/.28
        rows.append([(x-(notch*1.0 if k == 2 else 0), y(x), 5.45+(k-2)*.53*(1-.05*u)+.05*sin(x*2)) for k in range(5)])
    sheet(rows, "cmint:board", .1, 50)
    for s in (-1, 1):
        tick = [(-.45, 5.5), (-.12, 5.12), (.55, 5.95)]
        pts = []
        for a, b in zip(tick, tick[1:]):
            pts += [(a[0]+(b[0]-a[0])*k/4, a[1]+(b[1]-a[1])*k/4) for k in range(4)]
        pts.append(tick[-1])
        rows = []
        for i, (x, z) in enumerate(pts):
            p, q = Vector(pts[max(i-1, 0)]), Vector(pts[min(i+1, len(pts)-1)])
            t = (q-p).normalized()
            rows.append([(x-t.y*.11*k, y(x-t.y*.11*k)+s*.065, z+t.x*.11*k) for k in (-1, 1)])
        sheet(rows, CHALK, .03, 50)
    for z in (4.6, 6.35):
        torus((-.95, 0, z), .16, .05, GOLDD, n=12, k=5)


def lamp():
    I = "ciron:gilt"
    drum([(2.42, .96), (2.46, 1.04), (2.4, 1.16), (2.1, 1.6), (1.55, 2.12), (.95, 2.5), (.55, 2.66), (.5, 2.75), (.46, 3.2), (.34, 3.36), (.16, 3.44), (0, 3.44)], I, n=36, angle=40)
    drum([(2.4, .98), (2.05, 1.52), (1.5, 2.02), (0, 2.3)], "cwarm:gloss", n=36, inside=True)
    torus((0, 0, 1.0), 2.42, .07, "cvioletL:gilt", n=36, k=6)
    drum([(0, 0), (.42, .08), (.78, .36), (.92, .78), (1.0, .98), (1.95, 1.0), (1.95, 1.14), (0, 1.14)], "g_warm", n=24, angle=50)
    for k in range(4):
        B((1.5*cos(pi/2*k), 1.5*sin(pi/2*k), 1.45), (.1, .1, .8), GOLDD, 0)
    drum([(.5, 2.72), (.56, 2.78), (.56, 2.9), (.5, 2.96)], GOLDD, n=18)
    drum([(.1, 3.4), (.1, 5.7), (0, 5.7)], "cink:gloss", n=8)
    torus((0, 0, 5.78), .17, .05, STEEL, (90, 0, 0), 14, 6)


MODELS = {"WindUpDinosaur": dinosaur, "WindUpDinosaur_Key": key, "WindUpDinosaur_WheelFront": wheels(-1.2), "WindUpDinosaur_WheelBack": wheels(1.8), "WindUpDinosaur_Jaw": jaw,
          "CrateMiddle": middle, "CrateSide": side, "Locker": locker, "Flag": flag, "HangingLamp": lamp}

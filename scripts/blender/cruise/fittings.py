"""What the picture of the ship shows between its rooms: the riveted cream frame of a wide opening, the brass lamps in their cages, and what a
party leaves on the carpet."""
from cruisekit import *  # noqa: F403


POT = "zwhite:zglossy"                                                      # china


def rust(p, r, way=-1):
    """A flat stain of rust under a rivet."""
    x, y, z = p
    face([(x + r * cos(rad(a)) * .7, y, z + r * sin(rad(a)) * (1.5 if a > 180 else .8)) for a in range(0, 360, 60)][::-1 if way > 0 else 1], "qrust:ziron")


def post():
    """One side of a wide opening. The origin is the foot of the wall's end, the opening lies towards +X: .85 of it is taken, 4 in the corner."""
    H = 13.0
    box((-.1, 0, .5), (1.95, 2.1, 1.0), MB, .12, seg=1)
    box((-.1, 0, 1.14), (1.84, 1.96, .28), QB, .09, seg=1)
    box((-.1, 0, 6.9), (1.66, 1.7, 11.3), CR, .13, seg=1)
    for s in SIDES:
        with at((0, 0, 0), (0, 0, 0 if s < 0 else 180)):
            k = 1 if s < 0 else -1
            for z, h in ((3.5, 3.5), (8.5, 5.5)):                            # two sunk fields between rows of rivets
                frame([(k * -.1 - .42, -.87, z - h / 2), (k * -.1 + .42, -.87, z - h / 2), (k * -.1 + .42, -.87, z + h / 2), (k * -.1 - .42, -.87, z + h / 2)], .055, CRF, 4)
            for z in between(1.75, 11.5, 9):
                for x in (-.72, .52):
                    stud(k * x, -.85, z, .085, CRS if z > 3 else QB, 5)
    for y in SIDES:                                                          # a brass edge up the opening and into the corner
        line = [(.74, y * .86, 1.25), (.74, y * .86, 9.2)] + [(.74 + 3.3 * (1 - cos(rad(a))), y * .86, 9.2 + 3.65 * sin(rad(a))) for a in (15, 30, 45, 60, 75, 90)]
        sweep(line, .1, QB, 5, caps=True, angle=70)
    arc = [(.7 + 3.34 * (1 - cos(rad(a))), 9.2 + 3.7 * sin(rad(a))) for a in (0, 15, 30, 45, 60, 75, 90)]
    for (x0, z0), (x1, z1) in zip(arc, arc[1:]):                             # the round corner, as all frames of this ship have it
        n = Vector((z1 - z0, 0, -(x1 - x0)))
        skin([(((x0, -.82, z0), (x1, -.82, z1), (x1, .82, z1), (x0, .82, z0)), n)], CRL, 50)
        for y in SIDES:
            skin([(((x0, y * .82, z0), (x1, y * .82, z1), (x1, y * .82, 13.0), (x0, y * .82, 13.0)), (0, y, 0))], CR, 20)
    for y in SIDES:
        with at((0, 0, 0), (0, 0, 0 if y < 0 else 180)):
            for x, z in ((1.05, 11.0), (1.15, 11.9), (1.75, 12.5), (2.6, 12.72)):
                stud(-y * x, -.82, z, .085, CRS, 5)
    box((.76, 0, 3.0), (.08, 1.3, 3.3), QB, .03, seg=1)                      # worn brass where the trolleys scrape along
    for z in (1.6, 4.4):
        for y in SIDES:
            with at((.8, y * .48, z), (0, 0, 90)):
                stud(0, 0, 0, .07, QBL, 5)
    box((-.1, 0, 12.3), (1.78, 1.86, .26), QB, .08, seg=1)
    box((-.1, 0, 12.74), (1.66, 1.7, .66), CR, .06, seg=1)                   # and on into the beam


def beam():
    """Over an opening of 26. The origin is the middle of its underside."""
    L = 27.8
    box((0, 0, .5), (L, 1.76, 1.0), CR, .13, seg=1)
    box((0, 0, 1.08), (L + .2, 2.06, .24), CRL, .08, seg=1)
    for s in SIDES:
        with at((0, 0, 0), (0, 0, 0 if s < 0 else 180)):
            sweep([(-L / 2 + 4.9, -.88, .06), (L / 2 - 4.9, -.88, .06)], .1, QB, 5, angle=70)
            sweep([(-L / 2, -.9, .92), (L / 2, -.9, .92)], .06, QB, 4, angle=70)
            for x in between(1.9, L / 2 - .5, 9):
                for k in SIDES:
                    stud(k * x, -.88, .5, .09, CRS, 5)
            for a, b in ((-12.6, -11), (6.3, 8.1)):
                rust(((a + b) / 2 + .4 * s, -.885, .3), .15)
            with at((0, -.9, .55)):                                          # a compass rose in the middle, as on the floor of the ballroom
                with at((0, 0, 0), (90, 0, 0)):
                    lathe([(.92, -.06), (.92, .12), (.8, .2), (.72, .1), (0, .1)], [QB, QB, QB, "qseaD:qenamel"], n=20, angle=40)
                for i in range(8):
                    a = pi * i / 4
                    R = .7 if i % 2 == 0 else .42
                    d, e = Vector((cos(a), 0, sin(a))), Vector((-sin(a), 0, cos(a)))
                    o, t = Vector((0, -.11, 0)), Vector((0, -.2, 0))
                    skin([((d * R + o, e * .13 + o, t), Vector((0, -1, 0))), ((d * R + o, -e * .13 + o, t), Vector((0, -1, 0)))], GIL, 10)


def lamp():
    """The lamp of the picture: a brass hat with a bowl of light in a cage, on a hook. It hangs from its origin."""
    lathe([(0, 0), (.62, 0), (.7, -.07), (.66, -.16), (.3, -.24), (.14, -.34), (0, -.34)], QB, n=14, angle=40)
    for s in SIDES:
        sweep(curve([(0, 0, -.3), (s * .2, 0, -.42), (s * .2, 0, -.66), (0, 0, -.78)], 2), .05, GI, 5, caps=False, angle=70)
    lathe([(0, -.72), (.2, -.74), (.26, -.84), (.24, -.94), (.5, -1.04), (1.0, -1.2), (1.32, -1.42), (1.4, -1.54), (1.34, -1.64), (1.18, -1.62), (1.05, -1.5), (0, -1.46)], [QB, QB, QB, QB, QB, QB, QBL, QB, QBD, QBD, QBD], n=20, angle=45)
    lathe([(1.02, -1.5), (1.06, -1.74), (.98, -2.06), (.76, -2.36), (.42, -2.54), (0, -2.6)], PW, n=16, angle=80)
    for i in range(6):
        d = dirv(60 * i + 30)
        sweep([d * r + Z * z for r, z in ((1.16, -1.58), (1.16, -1.82), (1.07, -2.12), (.83, -2.43), (.45, -2.63), (.1, -2.7))], .05, GI, 4, caps=False, angle=75)
    for r, z in ((1.15, -1.9), (.72, -2.52)):
        torus((0, 0, z), r, .045, GI, n=18, k=4)
    lathe([(0, -2.84), (.1, -2.8), (.14, -2.72), (.08, -2.66)], GI, n=8, angle=70)


def arm():
    """A brass arm for the wall. The lamp hangs from its end, 2.7 in front. The origin is the middle of its plate on the wall."""
    lo = [(-.62, -1.5), (.62, -1.5), (.72, -1.3), (.72, 1.1), (.45, 1.5), (0, 1.72), (-.45, 1.5), (-.72, 1.1), (-.72, -1.3)]
    with at((0, 0, 0), (90, 0, 0)):
        plate(lo, .16, MH, b=.05, seg=1)
        plate([(x * .74, z * .8) for x, z in lo], .21, QB, (0, 0, .05), b=.07, seg=1)
    for z in (-.95, 1.0):
        stud(0, -.26, z, .11, QBL, 6)
    sweep(curve([(0, -.2, .3), (0, -1.0, .62), (0, -1.9, .6), (0, -2.6, .3), (0, -2.7, .1)], 3), .13, QB, 7, angle=70)
    sweep(curve([(0, -.22, -.7), (0, -.85, -.55), (0, -1.45, 0), (0, -1.85, .56)], 3), .09, GI, 6, angle=70)
    with at((0, -.72, .1), (0, 0, 90)):                                      # a scroll between the two
        scroll((0, 0, 0), .34, GI, .07, 1, 1.25, 60, 5, 1, n=10)
    lathe([(0, .16), (.24, .12), (.3, .02), (.22, -.06), (0, -.06)], QB, (0, -2.7, 0), n=10, angle=50)


def ribbon(pts, w, m, m2, way=None):
    """A strip of paper that curls, seen from both sides."""
    P = [Vector(p) for p in pts]
    for lift, tone in ((0, m), (-1, m2)):
        quads = []
        for i, (a, b) in enumerate(zip(P, P[1:])):
            t = (b - a).normalized()
            side = (way or Vector((0, 1, 0))) * w / 2
            n = t.cross(side).normalized()
            if lift:
                n = -n
            quads.append(((a - side + n * .012, b - side + n * .012, b + side + n * .012, a + side + n * .012), n))
        skin(quads, tone, 60)


def streamer(p, a, n, r, L, m, m2, w=.2):
    """A paper streamer that somebody threw: loops that lie on the floor, and a long tail."""
    with at(p, (0, 0, a)):
        pts = []
        k = 9
        for i in range(n * k + 1):
            t = i / k
            pts.append((t * L / n - r * sin(2 * pi * t) * .9, .06 * sin(t * 2.1), r + .02 - r * cos(2 * pi * t) * (1 - .12 * t)))
        x = pts[-1][0]
        pts += [(x + .25, .1, .05), (x + .7, .12, .13), (x + 1.1, .1, .03)]
        ribbon(pts, w, m, m2)


def dish(p, r, rot=(0, 0, 0)):
    lathe([(r * .5, 0), (r * .58, .0), (r * .98, .15), (r, .19), (r * .94, .2), (r * .6, .08), (0, .07)], [POT, POT, GI, POT, POT, POT], p, rot, n=16, angle=40)


def umbrella(p, rot, m, m2, r=.62):
    """The paper umbrella of a fruit cup."""
    with at(p, rot):
        n = 8
        rim = [Vector((r * cos(2 * pi * i / n), r * sin(2 * pi * i / n), 0)) for i in range(n)]
        top = Vector((0, 0, .3))
        for i in range(n):
            a, b = rim[i], rim[(i + 1) % n]
            mid = (a + b) / 2 * .96
            o = (a + b) / 2 + Z
            skin([((a, mid, top), o), ((mid, b, top), o)], m if i % 2 else m2, 10)
            skin([((a, b, top * .9), -o)], LND, 10)
        sweep([(0, 0, .42), (0, 0, -.95)], .035, "qwdL:qcrate", 5)
        ico((0, 0, .42), .06, "qjlL:zglossy", 1)


def napkin(p, a, s, m, seed):
    """Crumpled cloth: a soft star of folds that lies flat at its corners."""
    rnd.seed(seed)
    n = 16
    with at(p, (0, 0, a)):
        def ring(k, lift):
            out = []
            for i in range(n):
                t = 2 * pi * i / n
                q = s * k * (1 / max(abs(cos(t)), abs(sin(t)))) ** .8 * rnd.uniform(.88, 1.1)
                out.append((q * cos(t), q * sin(t), max(.02, lift * (1 + .75 * (-1) ** i * rnd.uniform(.5, 1)))))
            return out
        grid([ring(1, .05), ring(.72, .15), ring(.4, .24), ring(.08, .2)], lambda i, j: m if (i + j) % 3 else LNL, 50, True)


def ticket(p, a, m="qgdL:qlinen"):
    """A ticket for the show: two notches, a printed field, stars."""
    with at(p, (0, 0, a)):
        out = [(-.62, -.3), (.62, -.3), (.62, -.1), (.54, 0), (.62, .1), (.62, .3), (-.62, .3), (-.62, .1), (-.54, 0), (-.62, -.1)]
        plate(out, .035, m, b=0)
        face([(-.4, -.2, .045), (.24, -.2, .045), (.24, .2, .045), (-.4, .2, .045)], RV)
        face([(.34, -.22, .045), (.38, -.22, .045), (.38, .22, .045), (.34, .22, .045)], RV)
        for x in (-.24, .08):
            pts = [(x + (.12 if i % 2 == 0 else .05) * sin(pi * i / 5), (.12 if i % 2 == 0 else .05) * cos(pi * i / 5), .052) for i in range(10)]
            skin([(tuple(Vector(q) for q in pts), Z)], "qgdL:qlinen", 10)


def bite(p, a, kind):
    """What fell off the plates. Something will come and eat it."""
    with at(p, (0, 0, a)):
        if kind == 0:                                                        # a cracker with cheese and a tomato
            box((0, 0, .06), (.5, .5, .1), "zgir:zglossy", .03, seg=1)
            box((.02, .01, .14), (.38, .38, .08), "zban:jwaxy", .02, (0, 0, 20), seg=1)
            ico((.02, 0, .25), .12, "qjlL:zglossy", 1)
        elif kind == 1:                                                      # a roll
            ico((0, 0, .17), (.32, .24, .19), "zgirP:zglossy", 2, angle=80)
            for x in (-.12, .02, .16):
                sweep([(x - .04, -.13, .3), (x, 0, .365), (x + .04, .13, .3)], .025, "zgirL:zglossy", 4)
        else:                                                                # half a slice of orange
            lathe([(0, 0), (.34, 0), (.34, .1), (.28, .11), (0, .1)], ["zora:zglossy", "zora:zglossy", "qlnL:qlinen", "zora:zglossy"], n=10, arc=180)


def confetti(n, R, seed):
    rnd.seed(seed)
    for i in range(n):
        a, d, t = rnd.uniform(0, 2 * pi), R * rnd.uniform(.25, 1) ** .6, rnd.uniform(0, 360)
        s = rnd.uniform(.07, .11)
        c = Vector((cos(a) * d, sin(a) * d, .02))
        skin([(tuple(c + dirv(t + 90 * k) * s + Z * (.02 if k == 1 else 0) for k in range(4)), Z)], ("qjlL:zglossy", "qgdL:qlinen", "qaqua:qlinen", "qlnL:qlinen")[i % 4], 10)


def party():
    """Under the buffet table it looked like this as well: plates, bites, a napkin, streamers."""
    dish((-.55, .35, 0), .85)
    dish((-.42, .42, .1), .82, (3, -4, 0))
    dish((1.1, -.75, .0), .78, (0, 0, 0))
    with at((1.18, .12, .0)):
        bite((0, 0, 0), 25, 0)
    bite((-.5, .4, .24), 70, 1)
    bite((1.05, -.8, .08), 200, 2)
    bite((-1.5, -.75, 0), -20, 0), bite((.15, -1.55, 0), 130, 1), bite((-.75, -1.2, 0), 80, 2)
    napkin((-1.5, .75, 0), 30, .5, RV, 5)
    streamer((-.6, 1.55, 0), -8, 3, .26, 1.5, "qaqua:qlinen", "qaquaD:qlinen")
    streamer((-.9, -.55, 0), -62, 2, .22, 1.0, "qgdL:qlinen", "qgdD:qlinen", .17)
    umbrella((1.75, .95, .37), (0, 118, 40), RV, LNL)
    confetti(22, 2.3, 9)


def shoe(p, a):
    """One deck shoe. Nobody knows where the other one is."""
    with at(p, (0, 0, a)):
        # outline of the foot from heel to toe: y, half width, bend to the side
        foot = [(-.95, .2, 0), (-.85, .31, 0), (-.5, .35, .0), (0, .31, -.02), (.45, .39, .02), (.8, .36, .07), (1.02, .22, .1)]
        def ring(g, z, e=0.):
            right = [(x + w + e, y * (1 + e * .5), z) for y, w, x in g]
            left = [(x - w - e, y * (1 + e * .5), z) for y, w, x in g]
            return right + left[::-1]
        sole = [ring(foot, 0, .04), ring(foot, .17, .05), ring(foot, .18, -.02)]
        grid(sole, lambda i, j: LNL, 40, True)
        skin([(tuple(Vector(v) for v in sole[0]), -Z)], LND, 20)
        up = [.55, .6, .5, .46, .4, .3, .22]                                 # how high the cloth is along the foot
        def cloth(k, n):
            row = []
            for side, order in ((1, range(7)), (-1, range(6, -1, -1))):
                for i in order:
                    y, w, x = foot[i]
                    q = w * (1 - .42 * k ** 1.6)
                    row.append((x + side * q, y * (1 - .05 * k), .17 + up[i] * k))
            return row
        grid([cloth(0, 7), cloth(.5, 7), cloth(1, 7)], lambda i, j: ("qseaD:qcanvas", "qseaD:qcanvas")[i], 60, True)
        c = cloth(1, 7)
        L = len(c)
        for i in range(3, 6):                                                # the top of the toes is closed, the heel is open
            skin([((Vector(c[i]), Vector(c[i + 1]), Vector(c[L - 2 - i]), Vector(c[L - 1 - i])), Z)], "qseaD:qcanvas", 60)
        inner = [(x * .92, y * .96, .2) for x, y, _ in c[:4] + c[L - 4:]]
        rim = c[:4] + c[L - 4:]
        skin([((Vector(rim[i]), Vector(rim[(i + 1) % 8]), Vector(inner[(i + 1) % 8]), Vector(inner[i])), (Vector((0, -.45, .5)) - (Vector(rim[i]) + Vector(rim[(i + 1) % 8])) / 2)) for i in range(8)], LND, 60)
        skin([(tuple(Vector(v) for v in inner), Z)], "qgdD:qlinen", 20)
        sweep([Vector(v) for v in rim], .045, LNL, 4, closed=True, angle=80)
        for i, y in enumerate((.08, .26, .44)):                              # laces
            z = .6 - .05 * i
            sweep([(-.24, y, z), (0, y + .02, z + .07), (.25, y, z)], .035, LNL, 4)
        for s in SIDES:
            sweep(curve([(0, .08, .69), (s * .2, 0, .76), (s * .36, .1, .6), (s * .42, .24, .36)], 2), .028, LNL, 4)


def deck():
    """What somebody in a hurry lost: a shoe, two tickets, a towel, the umbrella of a fruit cup, and the crackers of the whole table."""
    shoe((-.95, .15, 0), 32)
    ticket((.95, 1.15, 0), 24), ticket((1.35, .55, .0), -38)
    napkin((.85, -.9, 0), 12, .62, "qaqua:qlinen", 3)
    umbrella((-1.35, -1.35, .37), (0, 116, -60), "qor:qlinen", "qgdL:qlinen")
    streamer((-.15, 1.75, 0), 170, 3, .24, 1.4, RV, RVD)
    streamer((.1, -.25, 0), -15, 2, .2, .9, "qgdL:qlinen", "qgdD:qlinen", .17)
    bite((-.15, -1.3, 0), 15, 0), bite((.3, -1.85, 0), 75, 1), bite((1.95, -.35, 0), 160, 2), bite((-.35, -.75, 0), 50, 0), bite((-1.9, .85, 0), 110, 1)
    confetti(18, 2.3, 4)


MODELS = {"ShipDoorPost": post, "ShipDoorBeam": beam, "ShipGlobeLamp": lamp, "ShipLampArm": arm, "ShipPartyLitter": party, "ShipDeckLitter": deck}

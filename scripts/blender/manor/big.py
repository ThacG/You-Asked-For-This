"""The furniture that stands on the floor: the tall clock, the fireplace, the knight with the duster and the pipe organ."""
from manorkit import *  # noqa: F403
from walls import scroll


def turned(x, y, z0, z1, r, m=WOODL, n=8):
    h = z1 - z0
    lathe([(r * 1.3, z0), (r * 1.3, z0 + h * .08), (r * .8, z0 + h * .14), (r, z0 + h * .35), (r * .75, z0 + h * .86), (r * 1.3, z0 + h * .92), (r * 1.3, z1)], m, (x, y, 0), n=n, angle=45)


def tallclock():
    """7 x 4 x 20: plinth, a waist with the pendulum behind its door, the hood with the face, a crest."""
    span(-3.2, 3.2, -1.9, 1.9, 0, .7, WOODD, .14)
    span(-2.8, 2.8, -1.65, 1.65, .7, 4.0, WOOD, .14)
    span(-2.1, 2.1, -1.8, -1.6, 1.3, 3.4, WOODL, .08)
    for x0, x1, z0, z1 in ((-2.2, 2.2, 1.2, 1.4), (-2.2, 2.2, 3.3, 3.5), (-2.2, -2.0, 1.4, 3.3), (2.0, 2.2, 1.4, 3.3)):
        span(x0, x1, -1.9, -1.75, z0, z1, GOLDD, 0)
    span(-3.0, 3.0, -1.82, 1.82, 4.0, 4.5, WOODD, .14)
    # the waist
    span(-2.25, 2.25, -1.25, 1.35, 4.5, 11.8, WOOD, .14)
    xz([(-1.45, 5.1), (1.45, 5.1), (1.45, 10.2), (.9, 11.05), (-.9, 11.05), (-1.45, 10.2)], -1.24, .1, "mnfire:coat", 0)
    for x in (-1.6, 1.6):
        B((x, -1.45, 7.65), (.3, .35, 5.3), WOODL, .08)
    sweep([(-1.6, -1.45, 10.3), (-.95, -1.45, 11.2), (.95, -1.45, 11.2), (1.6, -1.45, 10.3)], .22, WOODL, section=SQ, angle=30)
    B((0, -1.45, 5.0), (3.5, .35, .3), WOODL, .08)
    rod((0, -1.45, 10.9), (0, -1.45, 7.2), .09, GOLD, 4)
    disc(0, 6.6, -1.38, .92, .92, GOLDL, .22, 14)
    disc(0, 6.6, -1.6, .42, .42, GOLD, .08, 10)
    for x in (-.65, .65):
        rod((x, -1.36, 11.0), (x, -1.36, 8.6), .05, GOLDD, 3)
        cyl((x, -1.36, 8.3), .22, .9, GOLD, b=.06, n=7)
    span(-2.9, 2.9, -1.7, 1.7, 11.8, 12.5, WOODD, .18)
    # the hood with its two turned columns and the face
    span(-2.4, 2.4, -1.25, 1.4, 12.5, 17.0, WOOD, .14)
    for s in (-1, 1):
        turned(s * 2.6, -1.35, 12.5, 17.0, .32)
        B((s * 2.6, -1.35, 17.15), (.7, .7, .3), GOLD, .06)
    B((0, -1.3, 14.75), (4.3, .1, 4.3), WOODD, 0)
    disc(0, 14.75, -1.35, 2.05, 2.05, GOLD, .2, 20)
    disc(0, 14.75, -1.55, 1.75, 1.75, "mncream:coat", .08, 20)
    for i in range(12):
        a = i * pi / 6
        with at((sin(a) * 1.42, -1.66, 14.75 + cos(a) * 1.42), (0, math.degrees(a), 0)):
            B((0, 0, 0), (.15, .06, .42 if i % 3 == 0 else .24), BLACK, 0)
    for a, length, w in ((-60, .95, .2), (62, 1.32, .15)):
        with at((0, -1.72, 14.75), (0, a, 0)):
            B((0, 0, length / 2 - .1), (w, .07, length + .2), BLACK, 0)
    disc(0, 14.75, -1.72, .2, .2, GOLDL, .1, 8)
    for s in (-1, 1):
        for z in (13.0, 16.5):
            ball_((s * 1.75, -1.4, z), .22)
    span(-3.1, 3.1, -1.8, 1.8, 17.0, 17.5, WOODD, .18)
    span(-3.3, 3.3, -1.95, 1.9, 17.5, 17.85, WOOD, .14)
    # the crest: two swan necks of carved wood and a gold finial
    for s in (-1, 1):
        sweep([(s * 3.0, -1.2, 17.9), (s * 2.3, -1.2, 18.1), (s * 1.5, -1.2, 18.9), (s * .85, -1.2, 19.25), (s * .55, -1.2, 18.95), (s * .8, -1.2, 18.7)], .28, WOOD, 6)
        scroll(s * 1.7, 18.25, .42, 90, -s, -1.55, .12)
        lathe([(.25, 17.8), (.3, 18.2), (.12, 18.5), (.26, 18.75), (0, 19.0)], GOLD, (s * 3.0, -1.2, 0), n=7)
    xz([(-1.4, 17.8), (1.4, 17.8), (.7, 18.7), (-.7, 18.7)], -1.0, .4, WOODL, .08)
    lathe([(.4, 18.6), (.2, 18.95), (.42, 19.3), (.15, 19.6), (.1, 19.8), (0, 20.05)], GOLDL, (0, -1.1, 0), n=8)


def bloom(x, y, z, r, k):
    """A round head of small flowers."""
    ico((x, y, z), (r, r, r * .85), "mnflower:leaf" if k % 2 else "mnflowerL:leaf", 1, .16, 2.2, (k * 31, k * 17, k * 53), 70, seed=k)


def leaf(p, a, s, m):
    d = Vector((cos(a), sin(a), 0))
    q = Vector((-d.y, d.x, 0))
    p = Vector(p)
    twoface([p, p + d * s * .5 + q * s * .32 + Vector((0, 0, .1 * s)), p + d * s - Vector((0, 0, .25 * s)), p + d * s * .5 - q * s * .32 + Vector((0, 0, .1 * s))], m, .02)


def bigfireplace():
    """16 x 5 x 16: a stone hearth with its fire, a carved mantel, an urn of purple flowers and trailing ivy."""
    span(-8, 8, -2.5, 2.5, 0, .7, STONED, .14)
    span(-5.2, 5.2, 1.4, 2.4, .7, 9.0, "mnfire:brick", 0)
    for s in (-1, 1):
        span(*sorted((s * 4.7, s * 7.6)), -1.4, 2.4, .7, 2.0, STONE, .18)
        span(*sorted((s * 4.95, s * 7.35)), -1.15, 2.4, 2.0, 8.0, STONE, .14)
        for z0, z1, m in ((2.6, 7.4, STONEL),):
            span(*sorted((s * 5.45, s * 6.85)), -1.3, -1.1, z0, z1, m, .08)
        for k in (-.38, 0, .38):
            B((s * 6.15 + k, -1.32, 5.0), (.16, .1, 4.2), STONED, 0)
        span(*sorted((s * 4.6, s * 7.8)), -1.7, 2.4, 8.0, 9.3, STONEL, .2)
        disc(s * 6.2, 8.65, -1.68, .42, .42, STONED, .14, 8)
    # the arch over the fire
    bow = [(4.7 * cos(pi * i / 10), 5.6 + 1.9 * sin(pi * i / 10)) for i in range(11)]
    for (x0, z0), (x1, z1) in zip(bow, bow[1:]):
        xz([(x1, z1), (x0, z0), (x0, 9.3), (x1, 9.3)], 2.4, 3.6, STONE, 0)
    sweep([(4.9, -1.25, .7)] + [(x * 1.04, -1.25, z + .1) for x, z in bow] + [(-4.9, -1.25, .7)], .36, STONEL, section=SQ, angle=30)
    # the carved shield and its leaves
    xz([(-1.1, 9.2), (-1.35, 8.2), (-.6, 7.0), (0, 6.7), (.6, 7.0), (1.35, 8.2), (1.1, 9.2)], -1.3, .45, STONEL, .12)
    disc(0, 8.15, -1.75, .6, .72, STONED, .16, 10)
    for s in (-1, 1):
        for x, z, r, t in ((1.85, 8.55, .55, 180), (2.95, 8.4, .42, 0), (1.55, 7.55, .36, 90)):
            scroll(s * x, z, r, t if s > 0 else 180 - t, s, -1.5, .14, STONEL)
    span(-7.8, 7.8, -2.0, 2.4, 9.3, 9.8, STONE, .2)
    span(-8.0, 8.0, -2.4, 2.4, 9.8, 10.5, STONEL, .22)
    # logs and flames
    for x0, x1, y, z in ((-3.4, 2.6, -.1, 1.15), (-2.4, 3.5, .7, 1.2), (-2.6, 2.4, .25, 1.9)):
        rod((x0, y - .2, z), (x1, y + .2, z + .15), .45, "mnwoodD:beam", 7)
    # tongues of flame that bend and taper, a yellow one before each orange one
    for i, (x, y, z, w, h) in enumerate(((-2.3, .5, 1.5, .75, 2.9), (-.9, .2, 1.8, 1.05, 4.4), (.7, .6, 1.7, .9, 3.6), (2.1, .2, 1.6, .9, 3.0), (-3.2, .2, 1.3, .5, 1.7), (3.1, .5, 1.3, .5, 1.8))):
        k = 1 if i % 2 else -1
        for m, dy, q in (("g_fire", 0, 1.0), (FLAME, -w * .75, .55)):
            pts = [(x, y + dy, z - .4), (x - .28 * k * q, y + dy, z + h * q * .22), (x + .22 * k * q, y + dy, z + h * q * .52), (x - .18 * k * q, y + dy, z + h * q * .76), (x + .25 * k * q, y + dy, z + h * q)]
            sweep(pts, [w * q * .5, w * q * .9, w * q * .55, w * q * .28, .02], m, 4, angle=80)
    # the brass fender
    for x in (-5.6, -3.4, -1.15, 1.15, 3.4, 5.6):
        lathe([(.32, .7), (.14, 1.0), (.14, 2.8), (.3, 3.3), (0, 3.65)], GOLD, (x, -2.05, 0), n=6)
    for z in (1.35, 2.55):
        rod((-5.6, -2.05, z), (5.6, -2.05, z), .13, GOLDL, 5)
    for x in (-4.5, -2.3, 0, 2.3, 4.5):
        rod((x, -2.05, 1.35), (x, -2.05, 2.55), .08, GOLD, 4)
    # the urn and its flowers
    lathe([(0, 10.5), (.9, 10.5), (.5, 10.8), (.5, 11.1), (1.5, 11.6), (1.75, 12.3), (1.55, 12.75), (1.8, 13.0), (0, 13.0)], GOLD, (0, -.2, 0), n=12)
    for k, (x, y, z, r) in enumerate(((0, -.2, 14.7, 1.3), (-1.5, -.6, 14.0, 1.0), (1.5, -.5, 14.05, 1.0), (-.7, -1.2, 13.55, .82), (.8, -1.15, 13.6, .85), (-1.9, .3, 13.5, .7), (1.95, .3, 13.45, .7), (.2, .8, 14.0, 1.0))):
        bloom(x, y, z, r, k)
    for i in range(11):
        a = i * 2.4
        leaf((cos(a) * 1.3, -.2 + sin(a) * .9, 13.1), a, 1.5, "mnleaf:leaf" if i % 2 else "mnleafD:leaf")
    # ivy in two bowls, trailing over the ends of the mantel
    for s in (-1, 1):
        lathe([(0, 10.5), (.7, 10.5), (1.05, 11.3), (0, 11.3)], STONED, (s * 6.1, -.6, 0), n=8)
        for i in range(11):
            a, r = i * 2.4, .25 + (i % 4) * .2
            leaf((s * 6.1 + cos(a) * r, -.6 + sin(a) * r * .8, 11.15 + (i % 4) * .13), a, 1.3, "mnleaf:leaf" if i % 3 else "mnleafD:leaf")
        for k, (dx, low) in enumerate(((-.9, 8.0), (.15, 6.4), (1.1, 8.6))):
            x = s * 6.1 + s * dx
            line = [(x, -1.3, 11.3), (x, -2.35, 10.7), (x + .15, -2.55, 9.6), (x - .1, -2.5 if low < 8 else -2.4, low)]
            sweep(line, .07, "mnleafD:leaf", 3)
            z = 10.4
            n = 0
            while z > low:
                y = -2.5 if z < 10 else -2.3
                leaf((x, y, z), (n % 2) * pi + (-.5 if n % 2 else .5), .92, "mnleaf:leaf" if n % 2 else "mnleafD:leaf")
                z -= .42
                n += 1


def limb(a, b, r0, r1, m="mnarm:mnplate", n=8):
    sweep([a, b], [r0, r1], m, n, angle=50)


def armourstand():
    """4 x 4 x 9: a round little knight on a plinth, one hand on his hip, the other holding a pink duster high."""
    GOLD = GOLDL = GOLDD = "mnarmG:mnplate"
    span(-1.95, 1.95, -1.7, 1.7, 0, .45, WOODD, .1)
    span(-1.75, 1.75, -1.5, 1.5, .45, .75, WOOD, .08)
    for s in (-1, 1):
        ico((s * .72, -.35, 1.05), (.55, .85, .4), "mnarm:mnplate", 2, angle=50)                  # feet
        limb((s * .7, 0, 1.1), (s * .66, 0, 2.2), .34, .48, "mnarm:mnplate")
        ico((s * .66, -.1, 2.3), (.46, .5, .38), "mnarmD:mnplate", 1, angle=50)                  # knees
        limb((s * .66, 0, 2.3), (s * .55, 0, 3.4), .42, .55, "mnarm:mnplate")
    lathe([(0, 3.0), (.95, 3.1), (1.25, 3.55), (1.05, 3.9), (0, 3.9)], "mnarmD:mnplate", n=10, angle=30)
    torus((0, 0, 3.85), 1.02, .17, "mncanvas:leather", n=12, k=4)
    B((0, -1.15, 3.85), (.5, .16, .4), GOLD, .05)
    lathe([(0, 3.9), (.95, 3.95), (1.3, 4.6), (1.38, 5.2), (1.1, 5.75), (.6, 5.95), (0, 6.0)], "mnarm:mnplate", n=14, angle=50)
    sweep([(0, -1.12, 4.1), (0, -1.38, 4.9), (0, -1.2, 5.6)], .06, GOLD, 4)
    for x, z in ((-.75, 4.55), (.75, 4.55), (-.85, 5.3), (.85, 5.3)):
        ball_((x, -1.12, z), .11, GOLDL)
    torus((0, 0, 5.85), .66, .14, GOLD, n=10, k=4)
    # head: a helmet with a visor, slits and a knob
    lathe([(0, 5.9), (.62, 5.95), (.92, 6.4), (.95, 6.95), (.72, 7.45), (.35, 7.72), (0, 7.8)], "mnarm:mnplate", n=12, angle=50)
    xz([(-.8, 6.25), (0, 6.05), (.8, 6.25), (.88, 6.95), (0, 7.1), (-.88, 6.95)], -.62, .45, "mnarm:mnplate", .14)
    B((0, -1.13, 6.78), (1.38, .1, .24), "mnblack:cloth", 0)                        # the visor slit
    for x in (-.27, .27):
        B((x, -1.13, 6.47), (.17, .1, .32), "mnblack:cloth", 0)
    for z in (6.96, 6.6):                                                           # engraved rims round the slit
        rod((-.82, -1.15, z), (.82, -1.15, z), .045, GOLD, 4)
    for s in (-1, 1):                                                               # leather straps that hold the plates
        torus((s * .57, 0, 2.95), .53, .09, "mncanvas:leather", n=10, k=3)
        torus((s * .69, 0, 1.8), .44, .09, "mncanvas:leather", n=10, k=3)
    torus((0, 0, 4.55), 1.28, .07, GOLD, n=14, k=3)
    for s in (-1, 1):
        disc(s * .92, 6.75, -.1, .17, .17, GOLD, .2, 8)
    # the crest: a thick plume of steel that rises and curls over to the back, edged with gold
    crest = [(0, -.45, 7.55), (0, -.3, 8.2), (0, .15, 8.62), (0, .72, 8.55), (0, 1.02, 8.12), (0, .86, 7.74), (0, .52, 7.76), (0, .5, 8.04)]
    sweep(crest, [.2, .27, .3, .28, .24, .19, .14, .09], "mnarm:mnplate", 8, angle=60)
    sweep([(x, y, z + w) for (x, y, z), w in zip(crest[:5], (.2, .27, .3, .27, .1))], .08, GOLD, 4)
    torus((0, 0, 6.55), .97, .08, GOLD, n=12, k=3)
    # gold edges at the knees and the wrists
    for s in (-1, 1):
        torus((s * .66, -.12, 2.3), .46, .08, GOLD, (90, 0, 0), n=10, k=3)
        torus((s * .7, 0, 1.45), .44, .08, GOLD, n=10, k=3)
    torus((-1.82, -.47, 6.85), .36, .09, GOLD, (20, 12, 0), n=10, k=3)
    torus((1.42, -.45, 4.1), .34, .09, GOLD, (0, 60, 30), n=10, k=3)
    # shoulders and arms: left hand on the hip, right one up with the duster
    for s in (-1, 1):
        ico((s * 1.38, 0, 5.5), (.68, .72, .55), "mnarm:mnplate", 2, angle=50)
        torus((s * 1.45, 0, 5.2), .5, .1, GOLDD, (0, s * 28, 0), n=10, k=3)
    limb((1.5, 0, 5.3), (1.92, -.1, 4.5), .3, .36, "mnarm:mnplate")
    ico((1.93, -.1, 4.45), .35, "mnarmD:mnplate", 1, angle=50)
    limb((1.9, -.12, 4.45), (1.25, -.55, 3.95), .34, .27, "mnarm:mnplate")
    ico((1.18, -.6, 3.95), (.34, .36, .32), "mnarm:mnplate", 1, angle=50)
    limb((-1.45, 0, 5.5), (-2.0, -.2, 6.05), .34, .32, "mnarm:mnplate")
    ico((-2.0, -.22, 6.1), .36, "mnarmD:mnplate", 1, angle=50)
    limb((-2.0, -.25, 6.1), (-1.8, -.5, 7.1), .3, .34, "mnarm:mnplate")
    ico((-1.78, -.52, 7.25), (.38, .38, .34), "mnarm:mnplate", 1, angle=50)
    limb((-2.0, -.58, 6.85), (-1.2, -.5, 8.3), .12, .12, "mnwood:beam", 6)
    ball_((-1.2, -.5, 8.3), .21, GOLD)
    # the feathers
    base = Vector((-1.17, -.5, 8.36))
    d = Vector((.8, 0, .6)).normalized()
    u_ = d.cross(Vector((0, 1, 0))).normalized()
    v_ = Vector((0, 1, 0))
    for i in range(38):
        a, t = i * 2.4, (i % 7) / 7
        out = u_ * cos(a) + v_ * sin(a)
        side = d.cross(out).normalized()
        p = base + d * t * 1.15
        tip = p + d * (.85 - .25 * t) + out * (.9 - .25 * t)
        mid = p.lerp(tip, .55) + out * .12
        twoface([p, mid + side * .27, tip, mid - side * .27], "mnpink:cloth" if i % 3 else "mnpinkL:cloth", .025)
    ico(tuple(base + d * .6), (.46, .46, .6), "mnpink:cloth", 1, .3, 1.5, angle=20)


def pipe(x, y, z0, z1, r):
    """An organ pipe: a foot, a mouth and the long body."""
    lathe([(.12, z0), (r, z0 + .9), (r, z1 - .12), (r * 1.15, z1 - .06), (r * .8, z1), (0, z1 - .2)], GOLDL if int(x * 10) % 2 else GOLD, (x, y, 0), n=8, angle=40)
    face([(x - r * .62, y - r - .02, z0 + 1.5), (x - r * .62, y - r - .02, z0 + 1.15), (x + r * .62, y - r - .02, z0 + 1.15), (x + r * .62, y - r - .02, z0 + 1.5)], BLACK)


def pipeorgan():
    """18 x 8 x 20: a walnut case with keys and a bench in front, gold pipes in three arched groups above."""
    # the lower case: two cheeks, the middle set back behind the keys
    span(-8.9, 8.9, -1.6, 4.0, 0, .6, WOODD, .14)
    span(-8.4, 8.4, -.6, 3.9, .6, 6.0, WOOD, .14)
    for s in (-1, 1):
        span(*sorted((s * 6.2, s * 9.0)), -3.2, 3.95, 0, .8, WOODD, .14)
        span(*sorted((s * 6.4, s * 8.8)), -2.9, 3.9, .8, 6.2, WOOD, .18)
        for z0, z1 in ((1.3, 3.2), (3.7, 5.6)):
            span(*sorted((s * 6.9, s * 8.3)), -3.05, -2.85, z0, z1, WOODL, .1)
            for x0, x1, a, b in ((6.8, 8.4, z0 - .1, z0 + .08), (6.8, 8.4, z1 - .08, z1 + .1), (6.8, 6.98, z0, z1), (8.22, 8.4, z0, z1)):
                span(*sorted((s * x0, s * x1)), -3.15, -3.0, a, b, GOLDD, 0)
        span(*sorted((s * 6.2, s * 9.0)), -3.2, 3.95, 6.2, 6.8, WOODD, .2)
        ball_((s * 7.6, -2.6, 7.2), .55)
        span(*sorted((s * 3.5, s * 5.9)), -.8, -.6, 1.2, 3.6, WOODL, .1)
        disc(s * 4.7, 2.4, -.82, .65, .9, GOLDD, .12, 10)
    # the keys on their shelf
    span(-6.4, 6.4, -3.0, -.6, 3.7, 4.3, WOODD, .14)
    for y0, z, n in ((-2.8, 4.3, 26), (-1.8, 5.0, 26)):
        span(-5.6, 5.6, y0 + .0, y0 + 1.1, z, z + .18, "mnmirrorL:coat", 0)
        for i in range(1, n):
            x = -5.6 + 11.2 * i / n
            span(x - .03, x + .03, y0 - .01, y0 + 1.0, z + .18, z + .2, "mnstoneD:coat", 0)
            if i % 7 not in (0, 3):
                span(x - .13, x + .13, y0 + .45, y0 + 1.1, z + .18, z + .34, BLACK, 0)
        span(-5.8, 5.8, y0 - .14, y0, z - .25, z + .2, WOODL, .05)
    for s in (-1, 1):
        span(*sorted((s * 5.6, s * 6.3)), -3.0, -.6, 4.3, 5.3, WOOD, .18)
        for i in range(3):
            ball_((s * 4.9 - s * i * .6, -.75, 5.75), .19, GOLDL)
    xz([(-2.4, 5.55), (2.4, 5.55), (2.0, 6.85), (-2.0, 6.85)], -.65, .25, GOLD, .08)
    # the bench
    span(-3.4, 3.4, -4.3, -3.0, 2.0, 2.5, WOOD, .12)
    span(-3.2, 3.2, -4.2, -3.1, 2.5, 3.0, PLUM, .24)
    for x in (-2.9, -1.0, 1.0, 2.9):
        ball_((x, -4.32, 2.25), .16)
    for x in (-3.0, 3.0):
        for y in (-4.0, -3.3):
            turned(x, y, 0, 2.0, .22, WOODL, 7)
    # the shelf between case and pipes
    span(-8.7, 8.7, -.3, 4.0, 6.0, 6.9, WOODD, .2)
    span(-8.5, 8.5, -.45, -.25, 6.3, 6.55, GOLD, 0)
    # the upper case
    span(-8.4, 8.4, 2.6, 3.9, 6.9, 15.0, "mnwoodD:planks", 0)
    for x in (-8.3, -3.5, 3.5, 8.3):
        span(x - .5, x + .5, .4, 3.4, 6.9, 15.6, WOOD, .14)
        turned(x, .25, 7.1, 15.0, .28, WOODL)
        B((x, .9, 15.8), (1.3, 2.4, .45), WOODD, .12)
        ball_((x, .5, 16.55), .48)
    # pipes: a tall middle group and two lower ones, each rising to its own middle
    for cx, hw, n, mid, low in ((0, 2.85, 9, 16.9, 13.4), (-5.9, 1.75, 6, 14.6, 12.2), (5.9, 1.75, 6, 14.6, 12.2)):
        for i in range(n):
            x = cx - hw + 2 * hw * (i + .5) / n
            k = 1 - abs(x - cx) / hw
            pipe(x, 1.5, 7.0, low + (mid - low) * k, hw / n * .92)
    # arched tops over the three groups
    for cx, hw, z0, z1 in ((0, 3.0, 15.4, 18.4), (-5.9, 1.9, 14.8, 16.4), (5.9, 1.9, 14.8, 16.4)):
        line = [(cx + hw * cos(pi * i / 8), z0 + (z1 - z0) * sin(pi * i / 8) ** .8) for i in range(9)]
        sweep([(x, 1.0, z) for x, z in line], .42, WOOD, section=SQ, angle=30)
        sweep([(x, .5, z) for x, z in line], .14, GOLD, 4)
        ball_((cx, .9, z1 + .55), .36)
    # the crest over the middle
    for s in (-1, 1):
        scroll(s * .9, 19.0, .65, 90, -s, .8, .2)
    lathe([(.45, 18.4), (.25, 18.9), (.5, 19.35), (.15, 19.7), (0, 20.05)], GOLDL, (0, 1.0, 0), n=8)


BIG = {"TallClock": tallclock, "BigFireplace": bigfireplace, "ArmourStand": armourstand, "PipeOrgan": pipeorgan}

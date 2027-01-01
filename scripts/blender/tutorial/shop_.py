"""The shop of cardboard: shelves full of tins, the mug on its stand, the till, and customers cut out of board."""
from coursekit import *  # noqa: F403


def can(x, y, z, m, r=.62, h=1.5, turn=0, mark=0):
    """A tin with a paper label: a lighter patch in front with a small sign on it."""
    with at((x, y, z), (0, 0, turn)):
        lathe([(0, 0), (r*.94, 0), (r, .05), (r*.97, .1)], STEEL, n=14, angle=50)
        lathe([(r*.97, .09), (r*.99, .14), (r*.99, h-.14), (r*.97, h-.09)], m, n=14, angle=50)
        lathe([(r*.97, h-.1), (r, h-.05), (r*.95, h), (r*.86, h), (r*.84, h-.04), (0, h-.04)], STEEL, n=14, angle=35)
        rf = lambda q: r*.99
        wrap([(34*cos(rad(a)), h/2+.4*sin(rad(a))) for a in range(0, 360, 30)], rf, "cpage:sheet", .014)
        if mark == 0:
            wrap([(16*cos(rad(a)), h/2+.2*sin(rad(a))) for a in range(0, 360, 45)], rf, m, .026, rings=1)
        elif mark == 1:
            wrap([(-18, h/2-.18), (18, h/2-.18), (0, h/2+.24)], rf, "cleafD:sheet", .028, rings=1)
        else:
            wrap([(0, h/2-.22), (20, h/2), (0, h/2+.22), (-20, h/2)], rf, "cred:sheet", .028, rings=1)


def shelf(w, m, md, ml, rows, k):
    h, d = 9, 4
    o = rr(w, h, 1.15, 5, (0, h/2))
    frame_xz(o, rr(w-1.3, h-1.3, .62, 5, (0, h/2)), 3.85, m, 2, .14)
    frame_xz(rr(w-1.0, h-1.0, .78, 5, (0, h/2)), rr(w-1.5, h-1.5, .55, 5, (0, h/2)), .16, md, -1.82, .05)
    xz(rr(w-1.1, h-1.1, .7, 4, (0, h/2)), 1.9, .2, md, 0)
    frame_xz(rr(w-.34, h-.34, 1.0, 5, (0, h/2)), rr(w-.54, h-.54, .92, 5, (0, h/2)), .1, ml, -1.8, 0)      # the edge is rubbed light
    for x, z, a, long in ((w/2-.16, h-2.1, 88, .9), (-w/2+.16, 2.2, 90, 1.1), (-w/2+.42, h-.5, 45, .8), (w/2-2.6, .16, 0, .8), (-.8, h-.16, 0, 1.2)):
        with at((x, 0, z), (0, a, 0)):
            stroke([(-long/2, 0), (0, .02), (long/2, 0)], .1, "ccardL:card", -1.84, .03)
    inside = w-1.42
    levels = (.65, 3.28, 5.9)
    for z in levels[1:]:
        B((0, .05, z-.14), (inside, 3.4, .28), WHITE, .05)
        B((0, -1.68, z-.12), (inside, .12, .44), "cgrey:gloss", .04)
    B((0, .05, .72), (inside, 3.4, .16), WHITE, .03)
    n = k
    step = (inside-.3)/n
    for j, z in enumerate((.8, 3.28, 5.9)):
        for i in range(n):
            x = (i-(n-1)/2)*step
            m1 = rows[j][i % len(rows[j])]
            can(x+rnd.uniform(-.05, .05), -.72, z, m1, min(.66, step*.43), 1.62 if j else 1.56, rnd.uniform(-14, 14), {"ccanR": 0, "ccanO": 1, "ccanY": 2, "ccanG": 0, "ccanB": 1}[m1.split(":")[0]])
        for i in range(n-1):                                      # a second row, half hidden
            lathe([(.5, 0), (.5, 1.45), (0, 1.5)], rows[j][(i+1) % len(rows[j])], ((i-(n-2)/2)*step, .75, z), n=10)
    tape([(w/2-1.9, -1.0, h+.0), (w/2-1.9, .2, h+.02), (w/2-1.9, 1.2, h+.0)], .8)


R, O, Y, G, BLU = (f"ccan{c}:sheet" for c in "ROYGB")
blue = lambda: shelf(10, "cshelfB:board", "cnavy:board", "cledB:board", ((R,), (R,), (R,)), 5)
green = lambda: shelf(10, "cshelfG:board", "cleafD:board", "cleafL:board", ((Y, Y, O, Y, BLU), (BLU, BLU, Y, O, Y), (G, Y, G, Y, G)), 5)
purple = lambda: shelf(8, "cshelfP:board", "cplum:board", "cledP:board", ((Y, R, O, R), (O, O, R, O), (O, R, O, Y)), 4)


def stand():
    n = 40
    drum([(0, 0), (1.92, 0), (1.98, .06), (1.98, .16), (1.9, .2)], "cvioletD:board", n=n)
    drum([(1.88, .18), (1.96, .2), (1.96, .6), (1.88, .62)], "g_warm", n=n)
    drum([(1.84, .58), (1.9, .62), (1.9, 2.1), (1.84, 2.14)], "cstand:board", n=n)
    drum([(1.84, 2.1), (1.84, 2.2)], "cvioletD:board", n=n)
    drum([(1.84, 2.18), (1.97, 2.22), (2.0, 2.3), (2.0, 2.82), (1.94, 2.94), (1.82, 3.0), (1.6, 3.0), (1.56, 2.97), (0, 2.97)], "cstand:board", n=n)
    drum([(1.28, 2.985), (1.36, 2.985)], "cvioletL:board", n=n)
    for k in range(8):
        with at(rot=(0, 0, k*45+22)):
            front([(0, .05), (.1, .04), (.13, 0)], GOLD, 0, 1.95, -1.88, 8)
    tape([(.5, -1.96, 2.35), (.5, -2.0, 2.75), (.5, -1.8, 3.02), (.5, -1.2, 3.01)], .6)


def checkout():
    for s in (-1, 1):
        rbox((s*4.35, 0, 0), (1.0, 3.3, 3.2), "cgrey:board", .2, .06, seg=2, bseg=1)
    B((0, .1, .3), (7.9, 2.8, .6), "ciron:board", .04)
    B((0, .1, 1.75), (7.9, 2.9, 2.5), "cgreyD:board", .04)
    up(0, 1.68, 7.4, 2.0, -1.3, .18, "credD:board", .12, .04, 2)
    up(0, 1.68, 7.1, 1.72, -1.36, .2, "cred:board", .1, .06, 2)
    B((0, -1.35, 2.87), (7.7, .16, .16), "ciron:gloss", .03)
    frame = rr(10, 4, .55, 4)
    rbox((0, 0, 3.1), (9.7, 3.75, .2), "cgreyD:gloss", .5, .04, seg=4, bseg=1)
    rbox((0, 0, 3.25), (10, 4, .72), "cwhite:gloss", .6, .16, seg=5, bseg=2)
    plate(rr(6.2, 2.5, .3, 3, (-1.2, 0)), .035, "ciron:gloss", (0, 0, 3.96), b=0)
    plate(rr(5.8, 2.16, .1, 2, (-1.2, 0)), .045, "cink:sheet", (0, 0, 3.96), b=0)
    for k in range(7):                                            # the ribs of the belt
        B((-3.7+k*.84, 0, 4.0), (.07, 2.1, .03), "cgreyD:sheet", 0)
    plate(rr(1.5, 1.7, .15, 2, (3.05, -.55)), .04, "cgrey:gloss", (0, 0, 3.96), b=0)      # the scanner
    for a in (-35, 35):
        with at((3.05, -.55, 3.99), (0, 0, a)):
            B((0, 0, 0), (1.3, .05, .03), "g_mint", 0)
    with at((2.9, .85, 3.97)):                                    # the screen
        drum([(.5, 0), (.5, .1), (.2, .2), (.17, 1.0), (0, 1.0)], "ciron:gloss", n=14)
        with at((0, 0, 1.75), (-8, 0, 0)):
            up(0, 0, 2.3, 1.75, .22, .44, "cgrey:gloss", .28, .1, 3)
            frame_xz(rr(2.1, 1.55, .22, 3), rr(1.74, 1.18, .12, 3), .07, WHITE, -.2, .03)
            xz(rr(1.76, 1.2, .12, 3), -.2, .03, "cscreen:gloss", 0)
            for i, l in enumerate((.9, 1.2, .6)):
                B((-.6+l/2, -.24, .3-i*.28), (l, .02, .09), "g_cyan", 0)
            up(0, 0, 1.5, 1.0, .3, .1, "cgreyD:gloss", .1, .03, 2)
    with at((4.35, .8, 3.95)):                                    # the lamp that says it is open
        drum([(.3, 0), (.3, .08), (.15, .14), (.13, 1.15), (.26, 1.2), (.3, 1.3), (0, 1.3)], "ciron:gloss", n=12)
        drum([(0, 1.28), (.24, 1.28), (.27, 1.4), (.27, 2.1), (.2, 2.3), (.08, 2.38), (0, 2.4)], "g_mint", n=14)
        for k in range(4):
            a = rad(45+90*k)
            B((.28*cos(a), .28*sin(a), 1.75), (.05, .05, .9), "cleafD:gloss", 0, (0, 0, 45+90*k))
    tape([(-3.6, -1.55, 3.95), (-3.6, -2.03, 3.8), (-3.6, -2.04, 3.3), (-3.6, -1.9, 3.2)], .75)


def awning():
    n, w = 9, 30/9
    prof = [(1.95, 3.9), (1.2, 3.62), (.3, 3.05), (-.6, 2.35), (-1.35, 1.75), (-1.72, 1.45)]
    for k in range(n):
        m = "cred:rug" if k % 2 == 0 else "cwhite:rug"
        x0, x1 = -15+k*w, -15+(k+1)*w
        sheet([[(x0+.0+(x1-x0)*j/2, y, z+(-.05 if j == 1 else 0)) for j in range(3)] for y, z in prof], m, .14, 40)
        sc = [(x0+.02, 1.5)]+[(x0+w/2-(w/2-.02)*cos(rad(180*i/10)), .72-.72*sin(rad(180*i/10))) for i in range(11)]+[(x1-.02, 1.5)]
        xz(sc[::-1], -1.66, .16, m, .03)
    B((0, -1.78, 1.5), (30, .1, .12), "credD:rug", .02)
    for x in (-14.6, -5, 5, 14.6):                               # what holds it
        sweep([(x, 1.9, 3.55), (x, -1.45, 1.35)], .1, "ccardD:board", 6)
        sweep([(x, 1.9, .9), (x, -1.35, 1.3)], .1, "ccardD:board", 6)
        B((x, 1.9, 2.2), (.5, .2, 3.2), "ccardD:board", .04)
    cyl((0, 1.8, 3.8), .2, 29.8, "ccardL:board", (0, 90, 0), .05, 10)


def eyes(x, z, y, gap, smile=.34, m="cink:sheet", look=0):
    for s in (-1, 1):
        xz([(x+look+s*gap+.1*cos(rad(a)), z+.15*sin(rad(a))) for a in range(0, 360, 45)], y, .05, m, 0)
    stroke([(x+look+smile*cos(rad(a)), z-.38+smile*.75*sin(rad(a))) for a in range(205, 336, 26)], .055, m, y, .05)


def oval(x, z, w, h, n=18):
    return [(x+w/2*cos(2*pi*i/n), z+h/2*sin(2*pi*i/n)) for i in range(n)]


def torso(x, w, top, skew=0):
    """Shoulders and everything below, down to the floor."""
    a = w/2
    return [(x-a*.8, 0), (x+a*.8, 0), (x+a, top*.45), (x+a*.97, top*.8), (x+a*.68, top*.96), (x+a*.25, top), (x-a*.25, top), (x-a*.68, top*.96), (x-a*.97, top*.8), (x-a, top*.45)]


def figure(x, w, top, head, skin, coat, hair, y, kind):
    """One customer: cream board behind, then coat, neck, face and hair, each a bit further in front."""
    hx, hz, hw, hh = head
    L = [0]
    def lay(pts, m, h=.07):
        L[0] += 1
        xz(pts, y+.05-.05*L[0], h, m, .012)
    back = hair[1] if isinstance(hair, tuple) else []
    for i, pts in enumerate((torso(x, w, top), back or oval(hx, hz, hw, hh))):
        xz([(a, max(0, b)) for a, b in grown(pts, .26)], y+.22-i*.012, .2, "cbanner:board", .03)
    xz(grown([(x-.4, top-.5), (x+.4, top-.5), (x+.4, hz-hh*.3), (x-.4, hz-hh*.3)], .12), y+.215, .15, "cbanner:board", 0)
    if back:
        lay(back, hair[0])
    lay(torso(x, w, top), coat)
    lay([(x-.38, top-.3), (x+.38, top-.3), (x+.3, top+.55), (x-.3, top+.55)], skin)
    for s in (-1, 1):
        lay(oval(hx+s*hw*.5, hz-.08, .42, .55, 10), skin)
    lay(oval(hx, hz, hw, hh, 22), skin)
    f = y+.05-.05*L[0]
    return f


def crowd():
    # She has curls, he wears a cap, then a grey gentleman and somebody with round glasses.
    x = -4.25
    curls = blob(x, 5.75, 3.0, 2.7, 9, .1, 54)
    f = figure(x, 2.9, 4.1, (x, 5.55, 1.85, 2.0), "cskinA:board", "cnavy:board", ("chair:board", curls), .0, 0)
    xz(blob(x, 6.42, 2.15, .62, 7, .12, 36), f, .07, "chair:board", .01)
    eyes(x, 5.6, f-.055, .36)
    xz([(x-.5, 4.15), (x, 3.55), (x+.5, 4.15), (x, 3.95)], f, .06, "cwhite:board", 0), xz(oval(x, 3.72, .3, .3, 8), f-.03, .06, "corange:board", 0)
    x = -1.35
    f = figure(x, 2.9, 4.9, (x, 6.25, 1.9, 1.95), "cskinB:board", "cplum:board", "chair:board", -.04, 1)
    for s in (-1, 1):
        xz(oval(x+s*.86, 6.5, .34, .8, 10), f, .06, "chair:board", 0)
    cap = [(x-1.0, 6.75)]+[(x-1.0*cos(rad(a)), 6.75+1.05*sin(rad(a))) for a in range(0, 181, 15)]+[(x+1.0, 6.75)]
    xz(cap[::-1][1:-1], f-.02, .08, "cnavy:board", .015)
    xz([(x-1.65, 6.62), (x-1.5, 6.5), (x+.6, 6.62), (x+.6, 6.95), (x-1.0, 6.95), (x-1.55, 6.8)], f-.08, .08, "cvioletD:board", .015)
    xz(star(5, .26, .12) and [(x+a, 7.25+b) for a, b in star(5, .26, .12)], f-.09, .05, "corange:board", 0)
    eyes(x, 6.2, f-.055, .36, look=-.1)
    xz([(x-.55, 4.9), (x, 4.3), (x+.55, 4.9), (x, 4.72)], f, .06, "cvioletL:board", 0)
    x = 1.7
    f = figure(x, 3.0, 4.9, (x, 6.3, 1.9, 2.0), "cskinB:board", "cvioletD:board", ("chairG:board", blob(x, 6.62, 2.3, 2.0, 7, .06, 42)), .0, 2)
    xz([(x-.95, 6.55), (x-.7, 6.75), (x+.7, 6.75), (x+.95, 6.55)]+[(x+.95*cos(rad(a)), 6.75+.78*sin(rad(a))) for a in range(15, 166, 15)], f, .07, "chairG:board", .01)
    for s in (-1, 1):
        stroke([(x+s*.4+.27*cos(rad(a)), 6.3+.24*sin(rad(a))) for a in range(0, 361, 36)], .04, "cink:sheet", f-.055)
        stroke([(x+s*.4-.14, 6.28), (x+s*.4, 6.36), (x+s*.4+.14, 6.28)], .04, "cink:sheet", f-.055)
    xz([(x-.5, 5.72), (x-.25, 5.95), (x, 5.86), (x+.25, 5.95), (x+.5, 5.72), (x, 5.78)][::-1], f-.02, .08, "chairG:board", 0)
    stroke([(x-.25, 5.6), (x, 5.5), (x+.25, 5.6)], .05, "cink:sheet", f-.055)
    xz([(x-.5, 4.9), (x, 4.2), (x+.5, 4.9), (x, 4.72)], f, .06, "cwhite:board", 0), xz([(x-.35, 4.42), (x, 4.52), (x+.35, 4.42), (x+.35, 4.72), (x, 4.62), (x-.35, 4.72)], f-.04, .07, "cred:board", 0)
    x = 4.4
    f = figure(x, 2.85, 4.1, (x, 5.45, 1.9, 2.0), "cskinC:board", "cbrown:board", "chair:board", -.04, 3)
    xz([(x-1.0, 5.3), (x-.78, 5.55), (x-.55, 6.0), (x+.2, 5.95), (x+.78, 5.6), (x+1.0, 5.3)]+[(x+1.04*cos(rad(a)), 5.6+1.15*sin(rad(a))) for a in range(0, 181, 15)], f, .08, "chair:board", .012)
    for s in (-1, 1):
        xz(oval(x+s*.42, 5.4, .62, .62, 14), f-.02, .05, "cwhite:board", 0)
        stroke([(x+s*.42+.31*cos(rad(a)), 5.4+.31*sin(rad(a))) for a in range(0, 361, 30)], .045, "cred:sheet", f-.06)
        xz(oval(x+s*.42+.04, 5.4, .18, .26, 8), f-.06, .05, "cink:sheet", 0)
    stroke([(x-.12, 5.42), (x+.12, 5.42)], .04, "cred:sheet", f-.06)
    stroke([(x+.32*cos(rad(a)), 4.98+.22*sin(rad(a))) for a in range(200, 341, 28)], .055, "cink:sheet", f-.055)
    xz([(x-.5, 4.1), (x, 3.5), (x+.5, 4.1), (x, 3.92)], f, .06, "cgold:board", 0)
    for x in (-4.25, -1.35, 1.7, 4.4):                          # a foot of board behind each of them
        plate([(0, 0), (.62, 0), (.1, 2.8), (0, 2.8)], .14, CARDD, (x-.07, .15, 0), (90, 0, 90), 0)
    B((0, .02, .2), (11.6, .46, .4), CARD, .05)
    flutes((-5.8, .02, .4), (5.8, .02, .4), .4, step=.3)


def mug():
    r, h = .375, .9
    with at((-.1, 0, 0)):
        drum([(0, .015), (r*.8, .015), (r*.84, 0), (r*.9, 0), (r*.97, .03), (r, .09), (r, h-.03), (r-.015, h-.006), (r-.03, h), (r-.05, h-.006), (r-.062, h-.03), (r-.062, .12), (r-.12, .07), (0, .07)], WHITE, n=36, angle=50)
        sweep(curve([(r-.03, 0, .7), (r+.15, 0, .735), (r+.255, 0, .6), (r+.25, 0, .38), (r+.13, 0, .24), (r-.03, 0, .25)], 4), .058, WHITE, 10)
        for s in (-1, 1):
            wrap([(s*19+5.5*cos(rad(a)), .53+.062*sin(rad(a))) for a in range(0, 360, 30)], lambda z: r, INK, .004, rings=1)
            wrap([(s*19+1.6+1.7*cos(rad(a)), .555+.017*sin(rad(a))) for a in range(0, 360, 60)], lambda z: r, "cwhite:sheet", .007, rings=1)
            wrap([(s*33+5*cos(rad(a)), .44+.028*sin(rad(a))) for a in range(0, 360, 45)], lambda z: r, "crubber:sheet", .004, rings=1)
        t = [(14*cos(rad(a)), .44+.085*sin(rad(a))) for a in range(190, 351, 16)]
        i = [(14*.72*cos(rad(a)), .445+.085*.66*sin(rad(a))) for a in range(350, 189, -16)]
        for k in range(len(t)-1):
            q = len(i)-1
            wrap([t[k], t[k+1], i[q-k-1], i[q-k]], lambda z: r, INK, .004, rings=1)


MODELS = {"ShelfBlue": blue, "ShelfGreen": green, "ShelfPurple": purple, "MugStand": stand, "Checkout": checkout, "Awning": awning, "CardboardCrowd": crowd, "Mug": mug}

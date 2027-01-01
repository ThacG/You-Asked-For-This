"""The library: books to jump over, a ruler as a bridge, and a board that shows how."""
from coursekit import *  # noqa: F403


def row():
    for i, (cover, long, x) in enumerate((("cbookL:board", 11.5, 0), ("cbookR:board", 11.3, -.06), ("cbookT:board", 11.5, .04))):
        book((x, (i-1)*11.72, 0), long, 4.86, 3.0, cover, 0, corner=("ccardL:board", GOLD, "ccardL:board")[i], band=(GOLD, "cpage:sheet", GOLD)[i])
    plate([(1.9, .2), (2.0, -.25), (3.0, -.3), (3.1, 0), (3.0, .25)][::-1], .06, "cgold:rug", (-.75, -12.6, 1.2), b=0)


def high():
    y = -17.5
    for long, parts in ((8.9, (("cbookR:board", 4.5, 0),)), (8.5, (("cbookB:board", 2.5, .1), ("cgold:board", 2.0, -.1))), (8.9, (("cbookL:board", 4.5, 0),)), (8.5, (("cbookT:board", 1.9, -.08), ("cbookR:board", 2.6, .06)))):
        z = 0
        for cover, h, x in parts:
            book((x, y+long/2, z), long-.1, 5.8, h, cover, 0, corner="ccardL:board" if cover != "cgold:board" else "cbookR:board", band=GOLD if cover != "cgold:board" else "cbookR:board", layers=8 if h > 4 else 5)
            z += h
        y += long+.06


def ruler():
    plate(rr(9, 3, .22, 3), .5, "cruler:board", b=.08, seg=1)
    B((0, 1.36, .5), (8.7, .16, .1), "csteel:gilt", .03)
    for k in range(33):
        x = -4+k*.25
        long = .95 if k % 8 == 0 else .68 if k % 4 == 0 else .42
        plate([(x-.035, 1.24-long), (x+.035, 1.24-long), (x+.035, 1.24), (x-.035, 1.24)], .04, INK, (0, 0, .5), b=0)
    for k in range(5):                                            # one dot more for every stretch, instead of numbers
        x = -4+k*2+.0
        for i in range(k+1 if k < 4 else 0):
            drum([(0, .04), (.11, .04), (.11, 0)], INK, (x+.42+i*.32, -.12, .5), n=10)
    for x in (-3.9, 3.9):
        drum([(.3, .07), (.36, .05), (.36, 0)], GOLDD, (x, -.95, .5), n=14)
        drum([(0, .02), (.3, .02)], INK, (x, -.95, .5), n=14)
    for x, y, w in ((-1.5, -.9, 1.6), (1.1, -.75, .9), (2.2, -1.1, 1.1)):
        plate([(x, y), (x+w, y+.06), (x+w, y+.1), (x, y+.05)], .025, "cgoldD:board", (0, 0, .5), b=0)


def dashes(c, r, a0, a1, n, y, m=CHALK, w=.09):
    step = (a1-a0)/(n-.4)
    for i in range(n):
        a = a0+i*step
        stroke([(c[0]+r[0]*cos(rad(a+step*.62*k/3)), c[1]+r[1]*sin(rad(a+step*.62*k/3))) for k in range(4)], w, m, y)


def arrow_head(x, z, a, long, y, m=CHALK, w=.1):
    for s in (-1, 1):
        stroke([(x, z), (x-long*.5*cos(rad(a+s*36)), z-long*.5*sin(rad(a+s*36))), (x-long*cos(rad(a+s*33)), z-long*sin(rad(a+s*33)))], w, m, y-.004*s)


def board():
    for x in (-4, 4):
        B((x, .5, 4), (.9, .62, 7.2), CARDD, .05)                   # keeps it off the wall
    xz([(-5.9, .15), (5.75, 0), (6, 7.75), (-5.8, 8)], .28, .28, CARD, .05)
    flutes((-5.75, .14, 8.0), (5.9, .14, 7.76), .3, step=.36)
    xz([(-5.55, .45), (5.45, .35), (5.65, 7.4), (-5.5, 7.6)], .02, .14, "cboard:board", .04)
    y = -.11
    o = [(.35+.62*cos(rad(20*k)), 6.45+.62*sin(rad(20*k))) for k in range(19)]
    stroke(o, .11, CHALK, y)                                      # somebody who runs
    for pts, w in (([(.15, 5.7), (-.15, 5.1), (-.5, 4.35)], .36), ([(.1, 5.55), (.8, 5.2), (1.25, 5.0), (1.75, 5.55)], .12), ([(.0, 5.6), (-.9, 5.55), (-1.25, 5.0), (-1.7, 4.6)], .12),
                   ([(-.4, 4.45), (.3, 4.1), (.85, 3.95), (.7, 3.2), (1.05, 3.05)], .17), ([(-.55, 4.4), (-.95, 3.5), (-1.75, 3.3), (-2.3, 2.85), (-2.45, 3.1)], .17)):
        y -= .006
        stroke(pts, w, CHALK, y)
    for c in (-2.5, 1.9):
        dashes((c, 1.15), (1.75, 1.75), 172, 20, 7, -.12)
    arrow_head(-.72, 1.05, -75, .8, -.125), arrow_head(3.72, 1.35, -62, .8, -.125), arrow_head(-4.3, 1.0, -105, .8, -.125)
    stroke([(-4.9, .75), (-1.5, .68), (1.5, .78), (5.0, .7)], .05, CHALK, -.12)
    for x, z, a in ((4.5, 6.3, 20), (-4.4, 4.4, -12)):             # wiped away
        with at((x, 0, z), (0, a, 0)):
            stroke([(-.5, 0), (0, .05), (.45, 0)], .14, "cvioletL:chalk", -.118, .012)
    for x, z, a in ((-5.35, 7.4, -42), (5.35, 7.1, 42), (5.25, .55, -42)):
        with at((x, -.17, z), (0, a, 0)):
            tape([(-.62, .0, 0), (0, -.03, .03), (.62, .0, 0)], .7, way=(0, 0, 1))
    up(3.2, .42, 1.5, .26, -.1, .3, CARDL, .05, .03, 2)
    cyl((3.0, -.26, .62), .09, .8, CHALK, (0, 90, 0), .02, 8)


def roll(r, core, high, m, mc, edge, tail=True, rings=4):
    """A roll of tape that lies on its side."""
    w = r-core
    prof = [(core, high*.03), (core+w*.06, 0), (r-.1*w, 0), (r, high*.03)]
    prof += [(r, high*.97), (r-.1*w, high)]
    for k in range(rings):                                       # the layers on top
        q = r-.1*w-(w*.72)*(k+.5)/rings
        prof += [(q+w*.025, high), (q, high-high*.015), (q-w*.025, high)]
    prof += [(core+w*.06, high), (core, high*.97), (core, high*.03)]
    lathe(prof, m, n=44, angle=35)
    c = core+.012*r
    lathe([(c, high*.02), (c, high*.98), (c-w*.14, high*1.0), (c-w*.2, high*.98), (c-w*.2, high*.02), (c-w*.14, 0), (c, high*.02)], mc, n=36, angle=40)
    if tail:
        a0 = -142
        pts = []
        for i in range(9):
            a = rad(a0-i*5)
            q = r+.012*r+(.0 if i < 3 else (i-2)**1.6*.0125*r)
            pts.append((q*cos(a), q*sin(a), high/2))
        rows = []
        for i, p in enumerate(pts):
            end = i == len(pts)-1
            rows.append([(p[0]*(1+(.035 if end and j % 2 else 0)), p[1]*(1+(.035 if end and j % 2 else 0)), high*(.03+.94*j/14)) for j in range(15)])
        sheet(rows, edge, .02*r, 40)


def tape_roll():
    with at((.06, 0, 0)):
        roll(2.36, 1.45, 3.0, "cgrey:sheet", CARDD, "cwhite:sheet")


MODELS = {"BookRow": row, "BookRowHigh": high, "Ruler": ruler, "JumpBoard": board, "TapeRoll": tape_roll}

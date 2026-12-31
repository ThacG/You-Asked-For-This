"""School, hospital, prison and station."""
from flightkit import *  # noqa: F403

# --- school: cream tiles, indigo strings with a yellow line, gold rails ------------------------------------------------
NAVY, NAVYD, NAVYL = "fsnavy:flgloss", "fsnavyD:coat", "fsnavyL:flgloss"
CREAM, CREAML, CREAMM, CREAMD, YELLOW = "fscream:flgloss", "fscreamL:flgloss", "fscreamM:flgloss", "fscreamD:coat", "fsyellow:flgloss"
GOLD, GOLDL = "fsgold:flbrass", "fsgoldL:flbrass"
WARM = "g_warm"


def school():
    n, w = 6, 2 * IN / 6
    for i, y0, y1, z in steps():
        front(-IN, IN, z - 1, z - .3, y0 + .14, CREAMD)
        for k in range(1, n):                                                 # joints of the riser
            front(-IN + k * w - .035, -IN + k * w + .035, z - 1, z - .3, y0 + .13, NAVYD)
        flat(-IN, IN, y0 + .5, y1 + .16, z - .07, CREAMD)
        for k in range(n):
            tile(-IN + k * w + .03, -IN + (k + 1) * w - .03, y0 + .56, y1 + .12, z - .02, rnd.choice((CREAM, CREAM, CREAML, CREAMM)), .07, .05)
        span(-IN, IN, y0 + .02, y0 + .54, z - .34, z - .02, NAVY, .1)                     # the edge, with two strips to grip
        for a in (.16, .32):
            flat(-IN + .3, IN - .3, y0 + a, y0 + a + .07, z, NAVYL)
        if i % 2:                                                             # keep to your side
            flat(-.16, .16, y0 + .6, y1 + .1, z, YELLOW)
        front(-.16, .16, z - .27, z - .09, y0, YELLOW)
    string(NAVY, NAVYL, .34)
    closed(CREAM, NAVY)
    top = at_nose(HIGH - 2.95)
    for s in sides:
        x = s * MID
        yz([(-15.9, 0), (-14.6, 0), (-14.6, 2.7), (-15.9, 2.7)], s * (IN - .02), s * OUT, NAVY, .1)
        yz([(-15.96, 2.6), (-14.52, 2.6), (-14.52, 2.95), (-15.96, 2.95)], s * (IN - .02), s * OUT, NAVYL, .08)
        yz([(-14.5, nose(-14.5) - .12), (at_nose(17.72), 17.7), (at_nose(17.72), 17.52), (-14.5, nose(-14.5) - .3)], s * 7.8, s * IN, YELLOW, 0)
        ys = [-15.2] + [-15.2 + (top + 15.2) * k / 6 for k in range(1, 7)]
        for k, y in enumerate(ys):
            foot = 2.9 if k == 0 else nose(y) + .3
            rod((x, y, foot), (x, y, nose(y) + 2.55), .19 if k in (0, 6) else .14, GOLDL, 8)
            lathe([(.3, 0), (.28, .14), (0, .2)], GOLD, (x, y, foot - .02), n=8)
            if k in (0, 6):
                ball((x, y, nose(y) + 2.66), (.28, .28, .28), GOLDL, n=10)
        for h, r in ((2.5, .24), (1.5, .1), (.95, .1)):
            a = {2.5: ys[0], 1.5: ys[0] + .5, .95: ys[1]}[h]
            rod((x, a, nose(a) + h), (x, top, nose(top) + h), r, GOLDL if h > 2 else GOLD, 8 if h > 2 else 6)
    # below: indigo beams, cream fields and two flat lamps
    for s in sides:
        along(s * 7.2, -11.5, 15.2, 1.1, .5, NAVY)
        along(s * 6.35, -11, 14.6, .22, .3, YELLOW, .03)
    for y in (-8.6, -2.6, 3.4, 9.4, 14.7):
        rib(y, 1.0, .7, NAVY, .1)
    lamps((.4, 6.4, 12.1), NAVYD, 5.4, 1.5)
    for y in (-5.6, .4, 6.4, 12.1):
        for s in sides:
            with under(y):
                B((s * 4.6, 0, -.03), (2.2, 3.4, .2), CREAMM, .08)


# --- hospital: white, teal treads, glass and brushed steel ---------------------------------------------------------------
HWHITE, HCREAM, TEAL, TEALD, TEALL, MINT = "fhwhite:flgloss", "fhcream:flgloss", "fhteal:flgloss", "fhtealD:flgloss", "fhtealL:flgloss", "fhmint:flgloss"
ORANGE, STEEL, STEELD = "fhorange:flgloss", "fhsteel:flbrush", "fhsteelD:flbrush"


def panes(x, y0, y1, lo, hi, thick=.09):
    """A sheet of glass that follows the steps."""
    yz([(y0, nose(y0) + lo), (y1, nose(y1) + lo), (y1, nose(y1) + hi), (y0, nose(y0) + hi)], x - thick / 2, x + thick / 2, "glass", 0)


def hospital():
    for i, y0, y1, z in steps():
        span(-IN, IN, y0 + .02, y0 + .7, z - .34, z - .04, HWHITE, .12)
        flat(-IN, IN, y0 + .6, y1 + .16, z - .05, HWHITE)
        front(-IN, IN, z - 1, z - .28, y0 + .14, HCREAM)
        flat(-6.9, 6.9, y0 + .34, y1 + .12, z - .02, TEAL)
        flat(-6.9, 6.9, y0 + .34, y0 + .52, z, MINT)
        flat(-6.9, 6.9, y0 + .6, y0 + .68, z, TEALD)
        front(-6.9, 6.9, z - .28, z - .14, y0, TEALL)
        front(-6.9, 6.9, z - .98, z - .44, y0 + .11, TEAL)
    string(HWHITE, MINT, .34)
    closed(HWHITE, HWHITE)
    top = at_nose(HIGH - 2.75)
    for s in sides:
        x = s * MID
        yz([(-14.6, nose(-14.6) - .08), (at_nose(17.78), 17.7), (at_nose(17.78), 17.48), (-14.6, nose(-14.6) - .3)], s * 7.8, s * IN, ORANGE, 0)
        yz([(-15.98, 0), (-14.7, 0), (-14.7, 2.4), (-15.98, 1.75)], s * (IN - .02), s * OUT, MINT, .12)
        ys = [-15.3 + (top + 15.3) * k / 6 for k in range(7)]
        for k, y in enumerate(ys):
            z = nose(y) + (.3 if k else .1)
            rod((x, y, z), (x, y, nose(y) + 2.45), .14, STEEL, 8)
            cyl((x, y, z + .14), .25, .28, STEELD, b=.04, n=8)
            for h in (.75, 2.0):
                B((x, y, nose(y) + h), (.32, .44, .22), STEELD, .04)
        for a, b in zip(ys, ys[1:]):
            panes(x, a + .22, b - .22, .5, 2.2)
        rail = [(x, -15.75, .9), (x, -15.75, 2.9), (x, ys[0], nose(ys[0]) + 2.5), (x, top, nose(top) + 2.5), (x, top + .5, nose(top) + 2.5), (x, top + .5, nose(top) + .55)]
        sweep(soft(rail, .4, 3), .21, STEEL, 10)
    # below: white fields, teal beams with an orange line, long lamps
    for s in sides:
        along(s * 7.1, -11.6, 15.2, 1.3, .45, TEAL)
        along(s * 6.2, -11.0, 15.0, .2, .25, ORANGE, .03)
    for y in (-8.4, -.6, 7.2, 14.7):
        rib(y, .9, .6, MINT, .1)
    for y, d in ((-4.5, 5.6), (3.3, 5.6), (10.95, 5.4)):
        with under(y):
            for x in (-3.4, 3.4):
                B((x, 0, -.04), (4.4, d + .9, .22), HCREAM, .08)
    for y in (3.3, 10.95):
        with under(y):
            B((0, 0, -.12), (1.5, 6.6, .36), HWHITE, .1)
            B((0, 0, -.32), (1.0, 6.0, .14), WARM, 0)


# --- prison: worn concrete, dark steel, yellow pipes ---------------------------------------------------------------------
PST, PSTL, PSTD, PSTM = "fpstone:concrete", "fpstoneL:concrete", "fpstoneD:concrete", "fpstoneM:concrete"
PDARK, PDARKD, PORANGE, PYELLOW = "fpdark:paint", "fpdarkD:paint", "fporange:paint", "fpyellow:paint"


def bolt_(x, y, z, r=.12, m=PDARK):
    lathe([(r, 0), (r * .8, .06), (0, .07)], m, (x, y, z), n=6)


def prison():
    for i, y0, y1, z in steps():
        cuts = [-IN, -2.6 + rnd.uniform(-.8, .8), 2.6 + rnd.uniform(-.8, .8), IN]
        for a, b in zip(cuts, cuts[1:]):                                      # three slabs with a joint between them
            span(a + .02, b - .02, y0 + .36, y1 + .14, z - .36, z - .02, rnd.choice((PST, PST, PSTL, PSTM)), .07)
        span(-IN, IN, y0 + .02, y0 + .4, z - .4, z - .02, PDARK, .07)                     # steel on the edge
        for k in range(4):                                                    # its grip
            x = -5.85 + 3.9 * k
            flat(x - 1.6, x + 1.6, y0 + .15, y0 + .25, z, PDARKD)
        front(-IN, IN, z - 1, z - .34, y0 + .16, PSTD)
        for x in (-7.7, -3.9, 0, 3.9, 7.7):
            bolt_(x, y0 + .2, z - .06, .09, PST)
        if i in (1, N):                                                       # first and last step carry the warning
            for k in range(8):
                x = -7.3 + k * 2.0
                face([(x, y0, z - .36), (x + .6, y0, z - .36), (x + 1.0, y0, z - .04), (x + .4, y0, z - .04)], PYELLOW)
                face([(x + .1, y0 + .45, z), (x + .7, y0 + .45, z), (x + 1.3, y0 + 1.1, z), (x + .7, y0 + 1.1, z)], PYELLOW)
    string(PST, PSTL, .34)
    closed(PSTD, PST)
    top = at_nose(HIGH - 2.95)
    for s in sides:
        x = s * MID
        yz([(-14.4, nose(-14.4) - .04), (at_nose(17.72), 17.68), (at_nose(17.72), 17.4), (-14.4, nose(-14.4) - .32)], s * 7.8, s * IN, PORANGE, 0)
        span(s * (IN - .02), s * OUT, -15.98, -14.9, 0, 3.0, PST, .12) if s > 0 else span(-OUT, -IN + .02, -15.98, -14.9, 0, 3.0, PST, .12)
        for (a, b, c, d, e, f, m, q) in ((IN - .02, OUT, -15.98, -14.8, 0, .6, PSTD, .1), (IN + .04, OUT - .04, -15.75, -15.05, 3.05, 3.75, WARM, .06),
                                         (IN - .02, OUT, -15.92, -14.88, 2.9, 3.12, PYELLOW, .06), (IN - .02, OUT, -15.92, -14.88, 3.7, 3.95, PYELLOW, .06)):
            span(*sorted((s * a, s * b)), c, d, e, f, m, q)
        ys = [-14.1 + (top + 14.1) * k / 5 for k in range(6)]
        for y in ys:
            rod((x, y, nose(y) + .2), (x, y, nose(y) + 2.5), .2, PDARK, 8)
            B((x, y, nose(y) + .42), (.6, .7, .24), PDARKD, .05)
        a = -14.95
        rod((x, a, nose(a) + 2.5), (x, top + .1, nose(top + .1) + 2.5), .32, PYELLOW, 10)
        rod((x, top + .1, nose(top + .1) + 2.5), (x, top + .1, nose(top) + .3), .24, PYELLOW, 8)
        ball_((x, top + .1, nose(top + .1) + 2.5), .28, PYELLOW)
        rod((x, -14.9, nose(-14.9) + 1.4), (x, top, nose(top) + 1.4), .15, PDARK, 6)
    # below: heavy concrete beams, the orange pipe of the hall and caged lamps
    for s in sides:
        along(s * 7.0, -11.4, 15.2, 1.6, .6, PST, .1)
    for y in (-8.2, -.5, 7.2, 14.6):
        rib(y, 1.3, .9, PSTL, .12)
    a, b = -10.5, 15.2
    drop = lambda y: soffit(y) - .95                                          # noqa: E731
    rod((4.4, a, drop(a)), (4.4, b, drop(b)), .5, PORANGE, 10)
    rod((3.3, a, drop(a) + .2), (3.3, b, drop(b) + .2), .2, PDARK, 6)
    for y in (-8.2, -.5, 7.2, 14.6):
        with under(y):
            B((4.0, 0, -1.0), (2.6, .5, 1.5), PDARKD, .08)
    for y in (3.35, 10.9):
        with under(y):
            B((-1.6, 0, -.25), (4.6, 1.5, .6), PDARK, .12)
            B((-1.6, 0, -.6), (4.0, 1.0, .2), WARM, 0)
            for x in (-3.0, -1.6, -.2):
                B((x, 0, -.68), (.14, 1.3, .16), PDARKD, 0)


# --- station: orange treads, lilac metal, glass, gold and small lights ---------------------------------------------------
TM, TML, TMD, DEEPM = "ftmetal:coat", "ftmetalL:coat", "ftmetalD:coat", "ftdeep:ironwork"
TWHITE, TOR, TORD, TGOLD, TGOLDD = "ftwhite:coat", "ftorange:coat", "ftorangeD:coat", "ftgold:coat", "ftgoldD:coat"
AMBER, GREEN = "g_yellow", "g_mint"


def station():
    for i, y0, y1, z in steps():
        for a, b in ((-IN, -2.63), (-2.57, 2.57), (2.63, IN)):                # three plates
            span(a, b, y0, y1 + .12, z - .3, z - .025, TOR, .09)
        flat(-IN, IN, y0 + .3, y1 + .2, z - .1, TMD)
        for q in (.36, .62, .88):                                             # ridges against slipping
            for a, b in ((-7.3, -3.1), (-2.1, 2.1), (3.1, 7.3)):
                flat(a, b, y0 + q, y0 + q + .11, z, TORD)
        front(-IN, IN, z - 1, z - .28, y0 + .2, TMD)
        for a, b in ((-7.1, -3.1), (-2.1, 2.1), (3.1, 7.1)):
            B(((a + b) / 2, y0 + .19, z - .66), (b - a, .08, .42), TM, 0)
        for s in sides:                                                       # a light at both ends of a step, seen from above and from below
            B((s * 7.6, y0 + .3, z - .025), (.26, .5, .05), AMBER, 0)
        for x in (-5.1, 0, 5.1):
            B((x, y0 + .15, z - .38), (2.4, .1, .1), AMBER, 0)
    string(TM, TML, .36)
    closed(TMD, TM)
    top = at_nose(HIGH - 3.0)
    for s in sides:
        x = s * MID
        for a, b in ((-15.98, -14.75), (top - .45, top + .6)):
            h, y = nose((a + b) / 2), (a + b) / 2
            low = 0 if a < -15 else h - .4
            span(*sorted((s * (IN - .02), s * OUT)), a, b, low, h + .95, TML, .14)
            B((s * (IN + .01), y, h + .25), (.1, .55, .8), AMBER, 0)
            rod((x, y, h + .9), (x, y, h + 2.6), .24, TGOLD, 8)
            lathe([(.33, 0), (.33, .22), (.22, .32)], TGOLDD, (x, y, h + .88), n=8)
            ball((x, y, h + 2.6), (.33, .33, .33), TGOLD, n=10)
        ya, yb = -15.37, top + .08
        rod((x, ya, nose(ya) + 2.55), (x, yb, nose(yb) + 2.55), .32, TGOLD, 10)
        rod((x, -14.6, nose(-14.6) + .42), (x, top - .4, nose(top - .4) + .42), .1, TGOLDD, 5)
        ys = [-14.55 + (top + 14.0) * k / 4 for k in range(5)]
        for k, (a, b) in enumerate(zip(ys, ys[1:])):
            panes(x, a + .1, b - .1, .4, 2.35)
            if k:
                rod((x, a, nose(a) + .3), (x, a, nose(a) + 2.5), .13, TGOLD, 6)
        yz([(-14.4, nose(-14.4) - .05), (at_nose(17.7), 17.65), (at_nose(17.7), 17.5), (-14.4, nose(-14.4) - .2)], s * 7.8, s * IN, TORD, 0)
    # below: plates with ribs, two pipes and mint lights
    for s in sides:
        along(s * 7.0, -11.4, 15.2, 1.5, .55, TML, .12)
    for y in (-8.4, -2.7, 3.0, 8.7, 14.6):
        rib(y, .9, .75, TM, .12)
        with under(y):
            for x in (-5.6, 5.6):
                B((x, 0, -.76), (.9, .6, .12), TOR, .04)
    a, b = -10.6, 15.3
    for x, r, m in ((-2.9, .55, TWHITE), (-4.3, .3, DEEPM)):
        rod((x, a, soffit(a) - 1.0), (x, b, soffit(b) - 1.0), r, m, 12 if r > .5 else 8)
    for y in (-5.5, .2, 5.9, 11.7):
        rod((-2.9, y - .7, soffit(y - .7) - 1.0), (-2.9, y + .7, soffit(y + .7) - 1.0), .6, TOR, 12)
        with under(y):
            B((2.7, 0, -.1), (5.4, 3.4, .3), TM, .12)
            B((2.7, 0, -.26), (4.2, .7, .14), GREEN, 0)
            for x in (.5, 4.9):
                for d in (-1.3, 1.3):
                    B((x, d, -.27), (.24, .24, .1), TGOLD, 0)


PUBLIC = {"FlightSchool": school, "FlightHospital": hospital, "FlightPrison": prison, "FlightStation": station}

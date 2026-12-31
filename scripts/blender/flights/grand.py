"""Mansion, hotel and museum: carpet, turned balusters, a carved underside."""
from flightkit import *  # noqa: F403


def turned(x, y, z, h, m, r=.28, n=6):
    """A baluster with a belly."""
    lathe([(r * .85, z), (r * .55, z + h * .1), (r, z + h * .34), (r * .42, z + h * .72), (r * .8, z + h)], m, (x, y, 0), n=n, angle=50)


def coffers(ys, m, field, line, hang=None):
    """Raised fields between the beams of the underside, each with a moulding."""
    for a, b in zip(ys, ys[1:]):
        y, d = (a + b) / 2, (b - a) / cos(rad(SLOPE)) - 2.0
        with under(y):
            for x in (-4.35, 0, 4.35):
                B((x, 0, -.06), (3.5, d, .3), line, .06)
                B((x, 0, -.2), (3.0, d - .5, .2), field, .1)
        for x in (-2.17, 2.17):
            along(x, a, b, .5, .55, m, .08)
        if hang:
            with under(y):
                lathe([(.0, -.62), (.3, -.5), (.55, -.32), (.62, -.2)], hang, n=10, angle=50)


def ladder(s, y0, y1, n, foot, h, m, r=.28, k=6):
    for i in range(n):
        y = y0 + (y1 - y0) * (i + .5) / n
        turned(s * MID, y, nose(y) + foot, h, m, r, k)


# --- mansion -------------------------------------------------------------------------------------------------------------
WOOD, WOODD, WOODL = "fmwood:flwalnut", "fmwoodD:flwalnut", "fmwoodL:flwalnut"
GOLD, GOLDD, GOLDL = "fmgold:flbrass", "fmgoldD:flbrass", "fmgoldL:flbrass"
PLUM, PLUMD, PLUML = "fmplum:flvelvet", "fmplumD:flvelvet", "fmplumL:flvelvet"


def newel(x, y, z, h, w, body, base, orb):
    """A square post that leaves the steps free: narrow across, deeper along the flight."""
    B((x, y, z + h / 2), (OUT - IN, w, h), body, .07)
    for zz, k, hh in ((.3, 1.16, .6), (h - .1, 1.2, .3)):
        B((x, y, z + zz), (OUT - IN + .02, w * k, hh), base, .07)
    B((x - math.copysign((OUT - IN) / 2, x), y, z + h * .52), (.06, w * .55, h * .5), orb, 0)
    lathe([(.2, 0), (.16, .16), (.3, .3), (.34, .5), (.24, .72), (0, .8)], orb, (x, y, z + h + .03), n=8, angle=70)


def mansion():
    for i, y0, y1, z in steps():
        span(-IN, IN, y0 + .1, y1 + .22, z - .3, z - .08, WOODL, .08)
        front(-IN, IN, z - 1.05, z - .25, y0 + .22, WOODD)
        for s in sides:                                                       # a small carved field beside the carpet
            B((s * 6.55, y0 + .21, z - .66), (1.7, .08, .4), WOOD, 0)
    runner(5.2, PLUM, PLUMD, GOLD, GOLDL, PLUML, GOLDD)
    string(WOOD, WOODL, .34)
    closed(WOODD, WOOD)
    end = at_nose(HIGH - 3.6)
    for s in sides:
        x = s * MID
        yz([(-14.6, nose(-14.6) - .1), (at_nose(17.75), 17.65), (at_nose(17.75), 17.52), (-14.6, nose(-14.6) - .23)], s * 7.8, s * IN, GOLD, 0)
        newel(x, -15.37, 0, 3.7, 1.0, WOOD, WOODD, GOLDL)
        newel(x, end + .5, nose(end) - .1, 2.75, .85, WOOD, WOODD, GOLDL)
        ladder(s, -14.5, end - .1, 14, .28, 2.0, WOODL, .29)
        a = -14.9
        bar([(x, a, nose(a) + 2.4), (x, end + .2, nose(end + .2) + 2.4)], .25, WOOD)
        rod((x, a, nose(a) + 2.72), (x, end + .2, nose(end + .2) + 2.72), .13, GOLD, 5)
    ys = (-10.0, -3.9, 2.2, 8.3, 14.6)
    for s in sides:
        along(s * 7.05, -11.4, 15.2, 1.5, .7, WOOD, .12)
        along(s * 6.24, -11, 15.0, .16, .6, GOLDD, 0)
    for y in ys:
        rib(y, .95, .85, WOOD, .12)
        rib(y, .3, 1.0, GOLDD, .05, long=11)
    coffers(ys, WOOD, WOODL, GOLDD, GOLD)


# --- hotel ---------------------------------------------------------------------------------------------------------------
MARB, MARBD, SAND = "fomarble:flmarble", "fomarbleD:flmarble", "fosand:carved"
RED, REDD, REDW = "fored:flvelvet", "foredD:flvelvet", "foredW:flvelvet"
BRASS, BRASSD, BRASSL = "fobrass:flbrass", "fobrassD:flbrass", "fobrassL:flbrass"
WAL, WALD, HTEAL = "fowal:flwalnut", "fowalD:flwalnut", "foteal:coat"


def hotel():
    for i, y0, y1, z in steps():
        cut = rnd.uniform(-1.5, 1.5)
        for a, b in ((-IN, cut), (cut, IN)):
            span(a, b, y0 + .1, y1 + .22, z - .34, z - .08, MARB, .1)
        front(-IN, IN, z - 1.05, z - .28, y0 + .24, MARBD)
    runner(5.0, RED, REDD, BRASSD, BRASSL, REDD, BRASSD)
    for i, y0, y1, z in steps():                                              # the second, thin line of the old pattern
        for s in sides:
            x0, x1 = sorted((s * 4.12, s * 4.0))
            flat(x0, x1, y0 + .05, y1 + .12, z - .012, REDD)
    string(SAND, MARB, .36, caph=.3)
    closed(SAND, MARB)
    end = at_nose(HIGH - 3.3)
    for s in sides:
        x = s * MID
        for y, z, h, w in ((-15.3, 0, 3.75, 1.3), (end + .5, nose(end) - .1, 2.75, 1.0)):
            B((x, y, z + h / 2), (OUT - IN, w, h), MARB, .08)
            B((x, y, z + .3), (OUT - IN + .02, w * 1.06, .6), SAND, .08)
            B((x, y, z + h - .06), (OUT - IN + .02, w * 1.06, .34), SAND, .08)
            B((x - s * .34, y, z + h * .52), (.06, w * .5, h * .42), HTEAL, 0)
            if z == 0:                                                        # a brass urn on the first post
                lathe([(.26, 0), (.12, .14), (.3, .4), (.33, .6), (.2, .7), (.24, .78), (0, .82)], BRASSL, (x, y, z + h + .1), n=10, angle=60)
            else:
                ball((x, y, z + h + .22), (.24, .24, .24), BRASSL, n=8)
        ladder(s, -14.5, end - .1, 13, .3, 2.0, MARB, .31, 7)
        a = -14.7
        bar([(x, a, nose(a) + 2.42), (x, end + .2, nose(end + .2) + 2.42)], .24, MARB)
        bar([(x, a, nose(a) + 2.72), (x, end + .2, nose(end + .2) + 2.72)], .19, WAL)
        yz([(-14.5, nose(-14.5) - .06), (at_nose(17.75), 17.69), (at_nose(17.75), 17.58), (-14.5, nose(-14.5) - .17)], s * 7.8, s * IN, BRASS, 0)
    ys = (-10.0, -1.9, 6.2, 14.5)
    for s in sides:
        along(s * 7.0, -11.4, 15.2, 1.6, .7, MARB, .14)
    for y in ys:
        rib(y, 1.1, .9, MARB, .14)
        rib(y, .24, 1.0, BRASSD, .04, long=11)
    coffers(ys, MARB, HTEAL, BRASSD, BRASS)


# --- museum --------------------------------------------------------------------------------------------------------------
WHITE, WHITED, GREY = "fuwhite:flpolish", "fuwhiteD:flpolish", "fugrey:flpolish"
URED, UREDD = "fured:flvelvet", "furedD:flvelvet"
UG, UGD, UGL = "fugold:flbrass", "fugoldD:flbrass", "fugoldL:flbrass"


def museum():
    for i, y0, y1, z in steps():
        span(-IN, IN, y0 + .1, y1 + .22, z - .36, z - .08, WHITE, .11)
        front(-IN, IN, z - 1.05, z - .3, y0 + .25, WHITED)
        for s in sides:
            front(*sorted((s * 5.7, s * 7.5)), z - .84, z - .48, y0 + .23, GREY)
    runner(5.3, URED, UREDD, UGL, UGL)
    string(WHITE, WHITE, .36, caph=.3)
    closed(WHITE, WHITE)
    end = at_nose(HIGH - 3.45)
    for s in sides:
        x = s * MID
        for y, z, h, w in ((-15.3, 0, 3.7, 1.3), (end + .5, nose(end) - .1, 2.6, 1.05)):
            B((x, y, z + h / 2), (OUT - IN, w, h), WHITE, .09)
            B((x, y, z + .2), (OUT - IN + .02, w * 1.07, .4), UG, .07)
            B((x, y, z + h - .05), (OUT - IN + .02, w * 1.07, .3), UG, .07)
            B((x - s * .33, y, z + h * .52), (.06, w * .55, h * .45), WHITED, 0)
            ball((x, y, z + h + .38), (.34, .42, .42), UGL, n=12)
        ladder(s, -14.5, end - .1, 15, .3, 2.05, UG, .24)
        a = -14.7
        rod((x, a, nose(a) + 2.5), (x, end + .2, nose(end + .2) + 2.5), .29, UGL, 9)
        yz([(-14.5, nose(-14.5) + .02), (at_nose(17.8), 17.82), (at_nose(17.8), 17.62), (-14.5, nose(-14.5) - .18)], s * 7.8, s * IN, UG, 0)
    ys = (-10.0, -3.9, 2.2, 8.3, 14.5)
    for s in sides:
        along(s * 7.0, -11.4, 15.2, 1.6, .6, WHITE, .14)
        along(s * 6.13, -11, 15.0, .16, .5, UGD, 0)
    for y in ys:
        rib(y, 1.0, .8, WHITE, .14)
    for a, b in zip(ys, ys[1:]):
        y, d = (a + b) / 2, (b - a) / cos(rad(SLOPE)) - 1.9
        with under(y):
            for x in (-3.05, 3.05):
                B((x, 0, -.05), (5.0, d, .28), UGD, .05)
                B((x, 0, -.18), (4.5, d - .5, .2), GREY, .1)
            lathe([(.0, -.75), (.35, -.62), (.6, -.4), (.95, -.3), (1.0, -.05)], UG, n=12, angle=50)


GRAND = {"FlightMansion": mansion, "FlightHotel": hotel, "FlightMuseum": museum}

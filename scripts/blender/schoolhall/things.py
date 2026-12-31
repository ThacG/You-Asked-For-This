"""Score board, trophy case, lockers and the ball cart."""
from gymkit import *  # noqa: F403


def scoreboard():
    rbox_xz = lambda w, h, z, y0, y1, r, b, m: plate(rounded(w, h, r), y1 - y0, m, (0, y1, z), (90, 0, 0), b, 1)
    rbox_xz(12, 7, 3.5, -.55, 1.0, 1.0, .28, "shsteelD:shiny")
    rbox_xz(11.3, 6.3, 3.5, -.78, -.4, .78, .12, "shsteel:shiny")
    rbox_xz(10.5, 5.5, 3.5, -.86, -.7, .55, .03, "shboard:plastic")
    for i in range(5):
        x = -3.9 + i * 1.95
        for z, m in ((4.85, "shredL:shgloss"), (2.15, "shyellow:shgloss")):
            torus((x, -.88, z), .66, .09, "shsteelD:shiny", (90, 0, 0), n=8, k=3)
            lathe([(.64, 0), (.6, .2), (.4, .34), (0, .4)], m, (x, -.86, z), (90, 0, 0), n=8)


def rounded(w, h, r, n=4):
    pts = []
    for cx, cy, a0 in ((w / 2 - r, h / 2 - r, 0), (-w / 2 + r, h / 2 - r, 90), (-w / 2 + r, -h / 2 + r, 180), (w / 2 - r, -h / 2 + r, 270)):
        pts += [(cx + r * cos(rad(a0 + 90 * i / n)), cy + r * sin(rad(a0 + 90 * i / n))) for i in range(n + 1)]
    return pts


def cup(x, y, z, k, n=10):
    """A golden cup with two ears on a dark foot."""
    B((x, y, z + .09 * k), (.78 * k, .6 * k, .18 * k), "shcaseD:shwoodf", .04)
    prof = [(.34, .18), (.3, .28), (.11, .36), (.09, .6), (.2, .68), (.38, .82), (.5, 1.14), (.55, 1.5), (.46, 1.5), (.3, 1.22), (0, 1.12)]
    lathe([(r * k, z + h * k) for r, h in prof], "shgoldL:shgloss", (x, y, 0), n=n, angle=50)
    for s in (-1, 1):
        sweep([(x + s * .48 * k, y, z + 1.4 * k), (x + s * .78 * k, y, z + 1.36 * k), (x + s * .74 * k, y, z + 1.04 * k), (x + s * .42 * k, y, z + .88 * k)], .08 * k, "shgoldL:shgloss", 4)


def trophycase():
    # plinth, sides, back, two floors and the head
    span(-2.5, 2.5, -2.0, 2.0, 0, .55, "shcaseD:shwoodf", .14)
    span(-2.38, 2.38, -1.85, 1.9, .5, 1.45, "shcase:shwoodf", .1)
    tile((0, -1.85, .98), (1, 0, 0), (0, 0, 1), 3.9, .5, "shcaseD:shwoodf", .08, .1)
    span(-2.46, 2.46, -1.96, 1.96, 1.4, 1.7, "shcaseL:shwoodf", .12)
    for s in (-1, 1):
        span(s * 2.4 - .22, s * 2.4 + .22, -1.82, 1.8, 1.65, 6.35, "shcase:shwoodf", .12)
        span(s * 2.14 - .06, s * 2.14 + .06, -1.88, -1.66, 1.7, 6.3, "shcaseL:shwoodf", .04)
    span(-2.2, 2.2, 1.35, 1.75, 1.65, 6.3, "shcaseL:shwoodf", .02)
    tile((0, 1.75, 4.0), (-1, 0, 0), (0, 0, 1), 4.0, 4.4, "shcaseD:shwoodf", .1, .2)
    span(-2.12, 2.12, -1.55, 1.4, 3.75, 4.0, "shcaseL:shwoodf", .06)
    span(-2.38, 2.38, -1.86, 1.9, 6.2, 6.6, "shcase:shwoodf", .1)
    span(-2.5, 2.5, -2.0, 2.0, 6.55, 7.0, "shcaseL:shwoodf", .16)
    B((0, -1.35, 6.14), (2.6, .5, .14), "g_warm", .02)
    cup(0, -.5, 3.98, 1.35, 12)
    for s in (-1, 1):
        cup(s * 1.42, -.5, 3.98, .85)
    for x in (-1.3, 0, 1.3):
        cup(x, -.55, 1.68, .82)


def gymlocker():
    for i, m in enumerate(("shlred:shgloss", "shlyel:shgloss", "shlblue:shgloss")):
        x = -3.0 + 3.0 * i
        span(x - 1.48, x + 1.48, -1.25, 1.5, .2, 10.0, m, .16)
        lit = m.replace(":", "L:")
        span(x - 1.18, x + 1.18, -1.45, -1.2, .85, 9.65, m, .09)
        for z0 in (8.55, 2.0):
            for k in range(3):
                z = z0 - k * .42
                tile((x + .05, -1.45, z - .14), (1, 0, 0), (0, 0, 1), 1.36, .12, "shblack:coat", .03, .01)
                tile((x + .05, -1.45, z + .02), (1, 0, 0), (0, 0, 1), 1.36, .2, lit, .13, .05)
        tile((x - .55, -1.45, 5.3), (1, 0, 0), (0, 0, 1), .56, 1.4, "shsteel:shiny", .14, .08)
        tile((x - .55, -1.59, 5.05), (1, 0, 0), (0, 0, 1), .26, .6, "shsteelD:shiny", .09, .04)
        for z in (2.9, 7.6):
            rod((x + 1.27, -1.38, z - .35), (x + 1.27, -1.38, z + .35), .11, "shsteel:shiny", 5)
    span(-4.4, 4.4, -1.1, 1.35, 0, .25, "shsteelD:shiny", .05)


def ball_(p, r, seams=False, turn=0):
    ico(p, r, "shball:shgloss", 2, angle=80)
    if seams:
        for rot in ((90, 0, turn), (90, 0, turn + 90)):
            torus(p, r * .985, .075, "shblack:coat", rot, n=8, k=3)


def ballcart():
    chrome = "shsteel:shgloss"
    x, y, z0, z1 = 2.2, 2.2, 1.05, 3.82
    for z, r in ((z0, .2), (z1, .24)):
        sweep([(-x, -y, z), (x, -y, z), (x, y, z), (-x, y, z)], r, chrome, 4, closed=True, angle=60)
    for sx in (-1, 1):
        for sy in (-1, 1):
            rod((sx * x, sy * y, z0 - .1), (sx * x, sy * y, z1), .22, chrome, 5)
            ball((sx * x, sy * y, z1), (.3, .3, .18), chrome, n=6)
            B((sx * x, sy * y, .72), (.3, .5, .6), "shsteelD:shiny", 0)
            cyl((sx * x, sy * y, .42), .42, .38, "shblack:plastic", (0, 90, 0), 0, 8)
    for a in (-1.1, 0, 1.1):
        for s in (-1, 1):
            rod((a, s * y, z0), (a, s * y, z1), .11, chrome, 4)
            rod((s * x, a, z0), (s * x, a, z1), .11, chrome, 4)
    for s in (-1, 1):
        rod((-x, s * y, 2.45), (x, s * y, 2.45), .11, chrome, 4)
        rod((s * x, -y, 2.45), (s * x, y, 2.45), .11, chrome, 4)
    span(-2.1, 2.1, -2.1, 2.1, .98, 1.14, "shsteelD:shiny", .02)
    r = .92
    for k, (bx, by) in enumerate(((-1.0, -1.05), (.95, -1.0), (.0, .95))):
        ball_((bx, by, 2.0), r)
    for k, (bx, by, bz) in enumerate(((-1.05, -.2, 3.05), (.75, -.95, 3.1), (1.0, .9, 3.05), (-.6, 1.05, 2.95))):
        ball_((bx, by, bz), r, k < 2, 20 + k * 37)


THINGS = {"ScoreBoard": scoreboard, "TrophyCase": trophycase, "GymLocker": gymlocker, "BallCart": ballcart}


# the side stairs -------------------------------------------------------------------------------------------------

STEP = 22 / 12


def side(x, pts, s, m):
    """A flat piece on a side of the stair: pts are (y, z) anticlockwise seen from the right."""
    q = [(x, y, z) for y, z in pts]
    face(q if s > 0 else q[::-1], m)


def gymstair():
    """9 wide, 22 deep, 12 steps of 1 up to the back, on the solids of HallStair."""
    line = lambda y: (y + 11) * 12 / 22 + 1.0                      # through the noses of the steps
    for k in range(1, 13):
        y0, y1 = -11 + (k - 1) * STEP, -11 + k * STEP
        face([(-4.15, y0, k - 1), (4.15, y0, k - 1), (4.15, y0, k - .28), (-4.15, y0, k - .28)], "shcreamD:shgloss")
        span(-4.15, 4.15, y0 - .14, y1 + (0 if k == 12 else .02), k - .3, k, "shcream:shgloss", .09)
    face([(4.32, 11, 0), (-4.32, 11, 0), (-4.32, 11, 11.7), (4.32, 11, 11.7)], NAVYD)
    band = 1.9                                                       # the height of the string
    top = lambda y: line(y) + .25
    y_low = -11 + (band - .25 - 1.0) * 22 / 12                       # where its underside meets the floor
    for s in (-1, 1):
        x0, x1 = s * 4.15, s * 4.55
        # the closed wall under the string, with tiles
        side(s * 4.3, [(y_low, 0), (11, 0), (11, top(11) - band)], s, NAVYD)
        for row in range(5):
            z = 1.05 + row * 2.05
            for c in range(10):
                y = 9.95 - c * 2.1
                if z + 1.0 < top(y - 1.02) - band:
                    tile((s * 4.3, y, z), (0, s, 0), (0, 0, 1), 2.02, 1.97, NAVY if (row + c) % 4 else NAVYL, .08, .12)
        # the string: a broad sloping board, its cap and a yellow line
        ya, yb = -10.6, 11.0
        side(x1, [(ya, 0), (y_low, 0), (yb, top(yb) - band), (yb, top(yb)), (ya, top(ya))], s, NAVYL)
        side(x0, [(ya, 0), (y_low, 0), (yb, top(yb) - band), (yb, top(yb)), (ya, top(ya))], -s, NAVY)
        for (a, b), m in zip((((ya, top(ya)), (yb, top(yb))), ((yb, top(yb)), (yb, top(yb) - band)), ((yb, top(yb) - band), (y_low, 0))), (NAVY, NAVY, NAVYD)):
            q = [(x1, *a), (x1, *b), (x0, *b), (x0, *a)]
            face(q if s > 0 else q[::-1], m)
        rod((s * 4.4, ya, top(ya)), (s * 4.4, yb, top(yb)), .22, NAVYL, 6)
        rod((s * 4.56, y_low + .5, .5), (s * 4.56, yb, top(yb) - band + .25), .1, YELLOW, 4)
        # the block at the foot
        span(s * 4.45 - .55, s * 4.45 + .55, -11.0, -9.5, 0, 2.3, NAVY, .2)
        span(s * 4.45 - .62, s * 4.45 + .62, -11.1, -9.4, 2.2, 2.62, NAVYL, .16)
        # posts and the two rails, gold
        x = s * 4.35
        rail = lambda y: line(y) + 2.3
        for i, y in enumerate((-10.25, -6.6, -2.9, .8, 4.5, 8.2, 10.75)):
            foot = 2.6 if i == 0 else top(y)
            rod((x, y, foot), (x, y, rail(y)), .2 if i in (0, 6) else .15, GOLDL, 8)
            lathe([(.34, 0), (.3, .14), (0, .2)], GOLD, (x, y, foot - .02), n=8)
            if i in (0, 6):
                ball((x, y, rail(y) + .22), (.32, .32, .32), GOLDL, n=10)
        rod((x, -10.25, rail(-10.25)), (x, 10.75, rail(10.75)), .22, GOLDL, 8)
        rod((x, -10.25, rail(-10.25) - 1.25), (x, 10.75, rail(10.75) - 1.25), .1, GOLD, 6)


THINGS["GymStair"] = gymstair

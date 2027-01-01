"""Check-in and security: the desk with its scale, the flap board, the metal arch, the scanner and the seats."""
from airkit import *  # noqa: F403


def checkindesk():
    # the counter: walnut between a steel foot and a steel top
    kit.rbox((-2.2, 0, 0), (8.3, 5.0, .7), STLD, .5, .06, seg=2, bseg=1)
    kit.rbox((-2.2, 0, .66), (8.5, 5.3, 3.06), WALN, .7, .0, seg=3, bseg=1)
    kit.rbox((-2.2, 0, 3.7), (8.9, 5.8, .46), STL, .8, .12, seg=3, bseg=1)
    for x in (-5.6, -3.33, -1.07, 1.2):
        for f in (-1, 1):
            plank((x, f * 2.66, 2.2), (.1, .07, 2.9), WALNL, 0)
    for z in (.82, 3.58):
        for f in (-1, 1):
            plank((-2.2, f * 2.67, z), (7.1, .08, .14), BRSD, 0)
    with side(-6.45):
        plank((0, 0, 2.2), (.1, .08, 2.9), WALNL, 0)
    # the scale: platform, neck and a big round dial
    with at((-4.3, -.2, 4.16)):
        box((0, -.25, .3), (3.0, 2.7, .36), STL, .08, seg=1)
        box((0, -.25, .08), (2.5, 2.2, .16), IRN, 0, seg=1)
        plank((0, -.25, .5), (2.7, 2.4, .06), STLL, 0)
        xz([(-.38, .4), (.38, .4), (.26, 1.35), (-.26, 1.35)], 1.1, .34, STL, .05)
        out = [(-.5, 1.12), (.5, 1.12), (1.2, 2.3), (1.22, 2.62), (.9, 2.84), (-.9, 2.84), (-1.22, 2.62), (-1.2, 2.3)]
        xz(out, 1.25, .66, STL, .1)
        xz([(x * .82, 1.98 + (z - 1.98) * .8) for x, z in out], .6, .05, FACE_, 0)
        for i in range(9):
            a = rad(30 + i * 15)
            bar((cos(a) * .78, .53, 1.72 + sin(a) * .78), (cos(a) * .9, .53, 1.72 + sin(a) * .9), .045, INKM)
        bar((0, .5, 1.62), (-.34, .5, 2.44), .06, "ared:coat")
        disc((0, .49, 1.62), .1, BRSD, 8)
    # the terminal and a bell
    with at((1.05, .2, 4.16), (0, 0, 12)):
        box((0, .4, .08), (1.5, 1.2, .16), IRN, .04, seg=1)
        with at((0, .2, .12), (-24, 0, 0)):
            box((0, 0, .9), (2.1, .3, 1.6), STLD, .07, seg=1)
            plank((0, -.16, .92), (1.8, .05, 1.3), INKM, 0)
            face([(-.75, -.19, .45), (.2, -.19, .45), (.75, -.19, 1.45), (-.2, -.19, 1.45)], "apaneD:pane")
        plank((0, -.75, .07), (1.7, .6, .1), IRN, 0, (4, 0, 0))
    lathe([(.52, 4.16), (.52, 4.26), (.42, 4.3), (.4, 4.44), (.28, 4.6), (.08, 4.66), (.08, 4.76), (0, 4.78)], [IRN, IRN, BRSL, BRSL, BRSL, BRSD, BRSD], (-.9, -1.7, 0), n=12, angle=60)
    for x, y, t in ((-1.9, -1.5, 8), (-2.0, -1.45, -6)):      # labels for cases
        plank((x, y, 4.2 + .03 * (t > 0)), (.5, 1.1, .03), "apaper:paper", 0, (0, 0, t))
    # the belt beside it takes the cases away: it climbs to the back
    low, high = 1.35, 2.3
    for s in (0, 1):
        x = 2.5 + s * 3.56
        yz([(-2.95, 0), (2.3, 0), (2.3, 3.3), (1.7, 3.3), (-2.3, 2.15), (-2.95, 1.9)], x, .44, STL, .08)
        with at((x + .44 * s, 0, 0), (0, 0, 90 if s else -90)):
            k = 1 if s else -1
            plank((k * -.3, -.02, .85), (4.2, .08, .9), STLD, 0)
            studs([(k * -2.6, 1.6), (k * -2.6, .35), (k * 2.0, .35), (k * 2.0, 2.9)], 0, .1)
    span(2.9, 6.1, -2.75, 2.3, 0, 1.0, STLD, 0)
    with at((4.5, -.3, (low + high) / 2), (degrees(math.atan2(high - low, 4.9)), 0, 0)):
        slats(-1.56, 1.56, -2.45, 2.5, .2, 9)
    with at((4.5, -2.62, 1.18), (0, 90, 0)):
        lathe([(.36, -1.56), (.36, 1.56)], RUBD, n=10, angle=70)
    xz(rounded(4.1, 4.5, .5, 3, 4.5, 0), 2.85, .6, STL, .1)
    xz(rounded(2.9, 1.6, .2, 1, 4.5, 2.55), 2.28, .06, INKM, 0)
    for i in range(4):
        plank((3.48 + i * .68, 2.2, 3.35), (.64, .05, 1.5 - .1 * (i % 2)), RUB if i % 2 else RUBD, 0, (3, 0, 0))


def flapboard():
    """Flaps in four rows of eight. Their front lies in one plane at y -0.86, from x -12 to 12 and z 0.9 to 8.7, for the picture of the game."""
    w, h = 26, 9.6
    ringplate(rounded(w, h, 1.1, 3), rounded(w - 1.5, h - 1.5, .5, 3, 0, .75), 1.1, 2.3, STL, .16)
    ringplate(rounded(w - 1.4, h - 1.4, .55, 3, 0, .7), rounded(w - 1.9, h - 1.9, .3, 3, 0, .95), -.5, .5, IRN, .05)
    xz(rounded(w - 1.2, h - 1.2, .5, 2, 0, .6), 1.0, 1.3, INKM, 0)
    nx, nz = 8, 4
    cw, ch = 24.0 / nx, 7.75 / nz
    for i in range(nx):
        for k in range(nz):
            x, z = -12 + (i + .5) * cw, .93 + (k + .5) * ch
            tilt = (0, 0, 0) if (i * 3 + k * 5) % 11 else (-9, 0, 0)          # some never fell shut
            plank((x, -.76, z + ch * .235), (cw - .24, .16, ch * .41), "ablackf:coat", 0)
            plank((x, -.76 - (.05 if tilt[0] else 0), z - ch * .235), (cw - .24, .16, ch * .41), "ablackf:coat", 0, tilt)
            for s in SIDES:
                face([(x + s * (cw / 2 - .19) - .1, -.87, z - .12), (x + s * (cw / 2 - .19) + .1, -.87, z - .12), (x + s * (cw / 2 - .19) + .1, -.87, z + .12), (x + s * (cw / 2 - .19) - .1, -.87, z + .12)], STLD)
    for s in SIDES:                                          # pipes up to the ceiling
        cylb((s * 8.2, 0, 9.5), (s * 8.2, 0, 11.75), .26, STLD, 10, 0)
        lathe([(.62, 9.55), (.62, 9.8), (.3, 10.0)], STL, (s * 8.2, 0, 0), n=10, angle=35)
        lathe([(.3, 11.35), (1.0, 11.6), (1.1, 11.75), (1.1, 12.0), (0, 12.0)], [STL, STL, STLD, STLD], (s * 8.2, 0, 0), n=12, angle=35)
        bar((s * 8.2, .1, 10.6), (s * 10.3, .1, 9.55), .16, STLD)
        bar((s * 8.2, .1, 10.6), (s * 6.1, .1, 9.55), .16, STLD)
    studs([(s * 12.62, z) for s in SIDES for z in (1.6, 4.8, 8.0)] + [(x, z) for x in (-9, -3, 3, 9) for z in (.38, 9.22)], -1.2, .13)
    with at((0, 1.1, 0), (0, 0, 180)):                       # the back: ribs and a door for the mechanic
        for x in (-8, 0, 8):
            plank((x, 0, 4.8), (.5, .2, 8.2), STLD, 0)
        for x in (-4, 4):
            plank((x, .0, 4.8), (5.6, .12, 5.6), BLUG, 0)
            studs([(x + a, b) for a in (-2.5, 2.5) for b in (2.3, 7.3)], -.06, .12)
            plank((x + 1.8, -.1, 4.8), (.3, .12, 1.0), STLL, 0)


def metalarch():
    """The way through is 6.4 wide and 9 high."""
    top = 10.0
    r = 1.0
    arc = lambda s: [(s * (4.5 - r + r * cos(rad(a))), top - r + r * sin(rad(a))) for a in (0, 22, 45, 68, 90)]
    out = [(3.24, .0), (4.5, 0)] + arc(1) + arc(-1)[::-1] + [(-4.5, 0), (-3.24, 0), (-3.24, 9.06), (3.24, 9.06)]
    xz(out, 1.3, 2.6, STL, .14)
    for s in SIDES:
        x = s * 3.86
        span(*sorted((s * 3.21, s * 4.62)), -1.5, 1.5, 0, 1.15, IRN, .1)      # shoes
        for f in (0, 180):
            with at((x, 0, 0), (0, 0, f)):
                plank((0, -1.3, 1.45), (1.2, .1, .28), STLD, 0)
                xz(rounded(.5, 2.5, .24, 2, 0, 4.9), -1.28, .08, STLD, 0)    # the long eye in every post
                xz(rounded(.3, 2.2, .14, 2, 0, 5.05), -1.35, .03, INKM, 0)
                studs([(a, z) for a in (-.45, .45) for z in (1.9, 8.6)], -1.3, .09)
                plank((0, -1.3, 8.15), (1.2, .06, .1), STLD, 0)
                plank((0, -1.3, 3.6), (1.2, .06, .1), STLD, 0)
        with side(s * 4.5):
            plank((0, .0, 5.2), (1.6, .1, 6.2), STLD, 0)
            studs([(a, z) for a in (-.62, .62) for z in (2.5, 7.9)], -.05, .1)
        with at((s * 3.24, 0, 0), (0, 0, -90 * s)):
            plank((0, .03, 5.2), (1.5, .1, 6.4), STLD, 0)
            for z in (3.2, 5.2, 7.2):
                plank((0, -.0, z), (1.1, .07, .5), INKM, 0)
    for f in (0, 180):
        with at((0, 0, 0), (0, 0, f)):
            box((0, -1.34, 9.55), (1.5, .18, .5), BRSD, .05, seg=1)
            plank((-.3, -1.44, 9.55), (.5, .05, .26), INKM, 0)
            with at((.38, -1.44, 9.55), (90, 0, 0)):
                lathe([(.13, 0), (.1, .07), (0, .09)], "g_mint", n=8, angle=60)
            studs([(s * x, 9.55) for s in SIDES for x in (1.3, 2.9)], -1.3, .1)
    lathe([(.85, 9.98), (.85, 10.06), (.7, 10.1), (0, 10.1)], STLD, n=12, angle=35)


def archlamp():
    """Stands on the arch, its foot at the origin."""
    cage((0, 0, 0), .42, .94, "g_warm", IRN, STLD, 5, 9)


def scannertunnel():
    # the table with rollers at the front
    for s in SIDES:
        yz([(-7.5, 1.9), (-7.3, 1.6), (-2.6, 1.6), (-2.6, 2.95), (-7.3, 2.95), (-7.5, 2.7)], s * 3.35 - .25, .5, STLL, .1)
        for y in (-6.6, -3.8):
            plank((s * 3.2, y, .9), (.5, .5, 1.6), STLD, 0)
            plank((s * 3.2, y, .1), (.9, .9, .2), IRN, 0)
        bar((s * 3.2, -6.6, .6), (s * 3.2, -3.8, .6), .26, STLD)
    sweep([(-3.3, -7.25, 2.35), (3.3, -7.25, 2.35)], .42, STLL, 8)
    bar((-3.2, -6.6, .6), (3.2, -6.6, .6), .26, STLD)
    span(-3.2, 3.2, -7.0, -2.6, 1.75, 2.05, IRN, 0)
    for i in range(7):
        cylb((-3.12, -6.5 + i * .62, 2.46), (3.12, -6.5 + i * .62, 2.46), .27, STL, 8, 0)
    # the big housing: a real tunnel with a dark inside
    outer, inner = rounded(8.8, 7.0, 1.0, 3), rounded(5.9, 4.0, .35, 3, 0, 2.3)
    ringplate(outer, inner, -1.5, 1.4, CRM, .2)
    ringplate(rounded(6.7, 4.8, .5, 3, 0, 1.9), rounded(5.9, 4.0, .3, 3, 0, 2.3), -2.8, .18, STLL, .05)
    side_ = rounded(8.5, 6.85, .95, 3)
    xz(side_, 4.4, 5.9, BLUG, .1)
    face([(-3, -1.9, 2.3), (3, -1.9, 2.3), (3, -1.9, 6.35), (-3, -1.9, 6.35)], INKM)
    for i in range(7):
        plank((-2.5 + i * .84, -2.05 - .07 * (i % 2), 4.3 + .12 * (i % 3)), (.88, .07, 4.0 - .2 * (i % 3)), STRIP if i % 2 else STRIPM, 0, (2 + i % 3, 0, (i % 3 - 1) * 3))
    for s in SIDES:
        with side(s * 4.27):
            k = 1 if s > 0 else -1
            plank((k * 1.45, 0, 3.4), (.16, .1, 5.0), STLD, 0)
            plank((k * 1.45, 0, .55), (5.6, .16, 1.0), STLD, 0)
            plank((k * 3.0, -.05, 2.7), (1.7, .12, 1.7), STLD, 0)
            for i in range(5):
                plank((k * 3.0, -.14, 2.15 + i * .28), (1.4, .1, .12), IRN, 0, (-25, 0, 0))
            studs([(k * y, z) for y in (-1.1, 1.1, 1.8, 4.0) for z in (1.35, 5.5)], 0, .1)
            if s > 0:
                plank((-.1, -.06, 4.3), (1.5, .14, 1.2), STLD, 0)                # a small desk of switches
                studs([(-.55 + i * .3, 4.55) for i in range(4)], -.13, .09, BRSL)
                plank((-.1, -.15, 4.0), (1.0, .05, .3), INKM, 0)
    # the lower end at the back
    ringplate(rounded(7.4, 5.7, .7, 3), rounded(5.2, 3.3, .3, 3, 0, 2.1), 7.45, 3.1, CRMD, .14)
    face([(2.7, 6.6, 2.0), (-2.7, 6.6, 2.0), (-2.7, 6.6, 5.5), (2.7, 6.6, 5.5)], INKM)
    for i in range(6):
        plank((-2.2 + i * .88, 6.85 + .07 * (i % 2), 3.8), (.9, .07, 3.3), STRIP if i % 2 else STRIPM, 0, (-3, 0, 0))
    span(-3.75, 3.75, 4.4, 7.5, 0, .5, STLD, .05)
    for s in SIDES:
        with side(s * 3.7, 0):
            k = 1 if s > 0 else -1
            studs([(k * y, z) for y in (4.9, 7.0) for z in (1.0, 4.6)], 0, .1)
    studs([(x, z) for x in (-4.0, 4.0) for z in (1.0, 3.4, 5.6)], -2.9, .12)
    plank((0, -2.2, 7.0), (1.8, 1.3, .14), STLD, 0)
    cage((0, -2.2, 7.04), .42, .94, "g_warm", IRN, STLD, 6, 10)


def gateseats():
    step = 3.02
    for i in range(4):
        x = (i - 1.5) * step
        with at((x, -.35, 1.62), (5, 0, 0)):
            kit.rbox((0, 0, 0), (2.72, 2.7, .62), NAV, .4, .2, seg=2, bseg=1)
            plank((0, -1.33, .3), (1.9, .07, .07), NAVL, 0)
        with at((x, 1.0, 2.15), (-13, 0, 0)):
            with at((0, .3, 0), (90, 0, 0)):
                kit.rbox((0, 1.45, 0), (2.72, 2.8, .6), NAV, .45, .2, seg=2, bseg=1)
            for z in (.95, 1.9):
                plank((0, -.3, z), (2.0, .06, .07), NAVD, 0)
            for s in SIDES:
                bar((s * .8, .42, -.5), (s * .8, .42, 2.3), .2, STLD)
    bar((-6.0, .25, 1.38), (6.0, .25, 1.38), .42, STLD)
    for s in SIDES:
        x = s * 4.5
        plank((x, .2, .72), (.5, .6, 1.2), STL, 0)
        yz([(-1.75, 0), (1.95, 0), (1.95, .22), (.7, .5), (-.3, .5), (-1.75, .22)], x - .36, .72, STL, 0)
        for y in (-1.45, 1.65):
            plank((x, y, .05), (.9, .5, .1), IRN, 0)
        sweep(soft([(s * 6.12, 1.0, 1.5), (s * 6.12, 1.15, 3.2), (s * 6.12, -1.5, 3.15), (s * 6.12, -1.55, 1.7), (s * 5.9, -1.0, 1.45)], .5, 2), .14, STLL, 5)
        plank((s * 6.12, -.2, 3.3), (.38, 1.8, .14), IRN, 0)


import math
from math import degrees
MODELS = {"CheckInDesk": checkindesk, "FlapBoard": flapboard, "MetalArch": metalarch, "ArchLamp": archlamp, "ScannerTunnel": scannertunnel, "GateSeats": gateseats}

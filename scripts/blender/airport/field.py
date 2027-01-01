"""What drives on the apron: the tug, its cart and the truck with the stairs."""
from airkit import *  # noqa: F403


def lampeye(x, y, z, r=.42):
    """A round headlamp that looks to the front."""
    with at((x, y, z), (90, 0, 0)):
        lathe([(r * 1.3, -.1), (r * 1.3, .14), (r * 1.08, .26), (r * .96, .2)], STLL, n=12, angle=40)
        lathe([(r * .98, .16), (r * .7, .27), (0, .32)], "g_warm", n=12, angle=70)


def baggagetug():
    for sx in SIDES:
        for y, r in ((-3.15, 1.15), (2.95, 1.25)):
            wheel(sx * 2.85, y, r, 1.0, TIRE, YEL, 14, sx)
    span(-2.3, 2.3, -4.6, 4.9, .9, 1.6, IRN, 0)
    # the bonnet with its grille
    kit.rbox((0, -3.25, 1.45), (4.9, 3.9, 2.25), YEL, .7, .25, seg=3, bseg=1)
    plank((0, -3.2, 3.72), (1.1, 3.0, .1), YELL, 0)
    for s in SIDES:
        for i in range(3):
            plank((s * 1.45, -3.9 + i * .5, 3.7), (.9, .22, .1), IRN, 0)
        lampeye(s * 1.55, -5.2, 2.85, .5)
        with side(s * 2.45, -2.6):
            for i in range(4):
                plank((-.6 * s + s * i * .38, 0, 2.7), (.18, .1, .9), IRN, 0)
    plank((0, -5.2, 2.6), (1.5, .1, 1.5), IRN, 0)
    for i in range(5):
        plank((-.56 + i * .28, -5.26, 2.6), (.12, .1, 1.4), YELD, 0)
    box((0, -5.1, 1.1), (6.2, .75, .9), IRN, .14, seg=1)
    for s in SIDES:
        plank((s * 2.1, -5.5, 1.1), (.7, .12, .55), YELD, 0)
        # fenders
        for y, r in ((-3.15, 1.5), (2.95, 1.62)):
            arc = [(y + r * cos(rad(a)), 1.2 + r * sin(rad(a))) for a in (0, 30, 60, 90, 120, 150, 180)]
            inn = [(y + (r - .22) * cos(rad(a)), 1.2 + (r - .22) * sin(rad(a))) for a in (180, 150, 120, 90, 60, 30, 0)]
            yz(arc + inn, *((s * 2.3, 1.1) if s > 0 else (-3.4, 1.1)), YEL, 0)
    # floor, dashboard, wheel, seat, rear body
    span(-2.5, 2.5, -1.4, 1.2, 1.35, 1.7, STLD, .05)
    for s in SIDES:
        plank((s * 2.75, -.1, 1.15), (.9, 2.4, .2), STLD, 0)
    yz([(-1.5, 1.6), (-.95, 1.6), (-.75, 3.5), (-1.1, 4.1), (-1.6, 4.0)], -2.3, 4.6, YEL, .1)
    for x in (-1.1, -.5, .9):
        with at((x, -.86, 3.45), (80, 0, 0)):
            lathe([(.24, -.05), (.24, .08), (0, .1)], [BRSD, FACE_], n=8)
    cylb((0, -1.15, 3.6), (0, -.1, 4.75), .13, IRN, 7, 0)
    with at((0, -.06, 4.8), (-42, 0, 0)):
        torus((0, 0, 0), .92, .11, IRN, n=14, k=5)
        for a in (90, 210, 330):
            bar((0, 0, -.05), (cos(rad(a)) * .9, sin(rad(a)) * .9, 0), .13, STLD)
        cyl((0, 0, 0), .24, .18, IRN, b=.04, n=8)
    span(-2.35, 2.35, 1.1, 4.9, 1.5, 3.0, YEL, .2)
    span(-2.0, 2.0, 3.4, 4.7, 2.95, 3.12, STLD, .03)
    kit.rbox((0, 2.05, 2.95), (2.9, 2.5, .7), "amouseL:hide", .5, .22, seg=3, bseg=1)
    with at((0, 3.1, 3.5), (-12, 0, 0)):
        with at((0, .3, 0), (90, 0, 0)):
            kit.rbox((0, 1.45, 0), (2.9, 2.75, .65), "amouseL:hide", .6, .22, seg=3, bseg=1)
        for s in SIDES:
            plank((s * .75, -.33, 1.45), (.07, .05, 1.9), IRN, 0)
    for s in SIDES:
        sweep(soft([(s * 1.62, 3.1, 3.1), (s * 1.62, 3.1, 4.5), (s * 1.62, 1.3, 4.45), (s * 1.62, 1.2, 4.2)], .4, 2), .12, STLL, 5)
        with at((s * 1.8, 4.95, 2.4), (0, 0, 180)):
            lathe([(.24, 0), (.2, .12), (0, .14)], "g_red", (0, 0, 0), (90, 0, 0), n=8, angle=70)
        with side(s * 2.35, 3):
            studs([(a, 2.7) for a in (-1.5, 1.5)], 0, .1, STLD)
    with at((0, 4.9, 1.9)):                                  # the coupling
        plank((0, .2, 0), (1.2, .5, .7), IRN, .05)
        cylb((0, .35, -.5), (0, .35, .55), .13, STLL, 7, 0)


def baggagecart():
    for sx in SIDES:
        for y in (-2.7, 3.2):
            wheel(sx * 2.45, y, .82, .7, TIRE, STL, 12, sx)
    for y in (-2.7, 3.2):
        cylb((-2.3, y, .82), (2.3, y, .82), .16, IRN, 6, 0)
        plank((0, y, 1.25), (3.6, .5, .7), IRN, 0)
    # deck of boards in a yellow frame
    for s in SIDES:
        span(*sorted((s * 2.55, s * 3.0)), -4.2, 4.7, 1.55, 2.2, YEL, .08)
        span(-2.6, 2.6, *sorted((.25 + s * 4.45, .25 + s * 4.0)), 1.55, 2.2, YEL, .08)
    for i in range(6):
        plank((-2.13 + i * .852, .25, 2.02), (.8, 8.1, .2), ("aplank:planks", "aplankD:planks")[i % 3 == 1], 0)
    span(-2.5, 2.5, -3.9, 4.4, 1.6, 1.85, IRN, 0)
    # the railing
    top = 4.85
    for sx in SIDES:
        for y in (-4.0, -1.17, 1.67, 4.5):
            bar((sx * 2.78, y, 2.1), (sx * 2.78, y, top), .2, YEL)
        sweep([(sx * 2.78, -4.05, top), (sx * 2.78, 4.55, top)], .16, YELL, 6)
        for z in (3.05, 3.95):
            bar((sx * 2.78, -4.0, z), (sx * 2.78, 4.5, z), .13, YEL)
        with side(sx * 3.0):
            for y in (-3.4, .25, 3.9):
                studs([(sx * y, 1.88)], 0, .12, STLD)
            plank((sx * .25, -.03, 1.88), (1.6, .08, .36), YELD, 0)
    for y in (-4.0, 4.5):
        sweep([(-2.78, y, top), (2.78, y, top)], .16, YELL, 6)
        for x in (-.93, .93):
            bar((x, y, 2.1), (x, y, top), .16, YEL)
        for z in (3.05, 3.95):
            bar((-2.78, y, z), (2.78, y, z), .13, YEL)
        for s in SIDES:
            ball((s * 2.78, y, top), .2, YELL, n=6)
    for s in SIDES:                                          # the towbar
        bar((s * 1.2, -4.0, 1.3), (0, -4.9, .95), .2, STLD)
    torus((0, -4.98, .95), .2, .08, STLD, n=8, k=4)
    plank((0, 4.75, 1.3), (.8, .3, .4), IRN, 0)


def stairtruck():
    """The stairs climb one stud a step from the back to a platform 10 high over the cab, 4.6 wide."""
    for sx in SIDES:
        for y in (-7.1, 3.6):
            wheel(sx * 3.1, y, 1.3, 1.1, TIRE, STL, 11, sx)
    span(-2.9, 2.9, -9.0, 8.6, 1.2, 2.0, IRN, 0)
    # the cab
    cab = [(-9.6, 1.5), (-5.0, 1.5), (-5.0, 6.0), (-5.35, 6.35), (-8.1, 6.35), (-8.55, 6.1), (-9.1, 4.2), (-9.6, 3.9)]
    yz(cab, -3.35, 6.7, CRM, .22)
    with at((0, -8.87, 5.18), (-16, 0, 0)):                  # windscreen
        for s in SIDES:
            plank((s * 1.45, 0, 0), (2.5, .1, 1.5), "apaneD:pane", 0)
            face([(s * 1.45 - .7, -.06, -.7), (s * 1.45 - .2, -.06, -.7), (s * 1.45 + .7, -.06, .7), (s * 1.45 + .2, -.06, .7)], "apane:pane")
            bar((s * .5, -.1, -.75), (s * 1.3, -.1, .3), .07, INKM)
    plank((0, -9.64, 2.95), (3.4, .12, .9), IRN, 0)
    for i in range(4):
        plank((0, -9.72, 2.62 + i * .22), (3.2, .08, .09), STLD, 0)
    for s in SIDES:
        lampeye(s * 2.45, -9.62, 2.95, .42)
        with side(s * 3.38, 0):
            k = s
            xz([(k * -8.15, 4.05), (k * -5.75, 4.05), (k * -5.75, 5.8), (k * -7.75, 5.8)], .03, .09, "apaneD:pane", 0)
            for x in (-8.3, -5.5):
                plank((k * x, 0, 3.3), (.07, .07, 3.2), CRMD, 0)
            plank((k * -6.0, -.06, 3.5), (.6, .1, .16), STLL, 0)
            plank((k * -7.0, -.03, 1.62), (3.0, .16, .3), STLD, 0)
        bar((s * 3.35, -8.3, 4.6), (s * 3.8, -8.5, 4.9), .1, IRN)
        plank((s * 3.8, -8.5, 5.0), (.3, .12, .9), IRN, 0)
        arc = [(-7.1 + 1.62 * cos(rad(a)), 1.35 + 1.62 * sin(rad(a))) for a in (0, 30, 60, 90, 120, 150, 180)]
        inn = [(-7.1 + 1.42 * cos(rad(a)), 1.35 + 1.42 * sin(rad(a))) for a in (180, 150, 120, 90, 60, 30, 0)]
        yz(arc + inn, *((3.2, .5) if s > 0 else (-3.7, .5)), CRMD, 0)
    box((0, -9.75, 1.35), (7.2, .5, .7), STLD, .1, seg=1)
    # the flat body behind it with boxes for tools
    span(-3.3, 3.3, -4.9, 8.4, 1.95, 2.6, CRMD, .1)
    for s in SIDES:
        span(*sorted((s * 2.45, s * 3.35)), -3.6, 1.2, .95, 2.0, CRM, 0)
        with side(s * 3.35):
            studs([(s * y, z) for y in (-3.2, .8) for z in (1.2, 1.75)], 0, .09, STLD)
            plank((s * -1.2, -.03, 1.5), (.7, .1, .14), STLD, 0)
            plank((s * 6.9, -.02, 2.28), (2.6, .08, .4), YELD, 0)
            for i in range(3):
                xz([(s * 6.9 - 1.0 + i * .8, 2.08), (s * 6.9 - .65 + i * .8, 2.08), (s * 6.9 - .35 + i * .8, 2.48), (s * 6.9 - .7 + i * .8, 2.48)], -.05, .04, INKM, 0)
    # the stairs
    w = 2.3
    for i in range(10):
        y = 9.3 - i * 1.4
        plank((0, y, i + .9), (2 * w, 1.5, .2), STLD, 0)
        plank((0, y - .68, i + .5 + .05), (2 * w, .1, .9), CRMD, 0)
        plank((0, y + .68, i + .97), (2 * w, .16, .12), YEL, 0)
    for s in SIDES:
        yz([(10.0, .1), (10.0, 1.0), (-3.9, 10.95), (-4.6, 10.95), (-4.6, 9.3), (-3.0, 8.2), (8.6, .1)], s * (w + .18) - .16, .32, CRM, .06)
        # handrails
        a, b = (s * (w + .18), 9.7, 4.0), (s * (w + .18), -4.1, 13.9)
        sweep([(a[0], 9.7, .9), a, b, (b[0], -9.6, 13.9)], .15, CRML, 5)
        bar((a[0], 9.7, 2.5), (b[0], -4.1, 12.4), .14, CRML)
        for t in (.25, .5, .75, 1):
            q = Vector(a).lerp(Vector(b), t)
            bar((q.x, q.y, q.z - 3.0), q, .18, CRML)
        # posts from the truck up to the stairs and the platform
        bar((s * 2.2, -4.5, 2.4), (s * 2.2, -4.5, 9.5), .5, CRMD)
        bar((s * 2.2, 1.0, 2.4), (s * 2.2, 1.0, 5.9), .4, CRMD)
        bar((s * 2.2, -4.5, 4.0), (s * 2.2, 1.0, 5.4), .26, CRMD)
        bar((s * 2.2, -4.5, 7.2), (s * 2.2, -8.4, 9.4), .36, CRMD)
        # the side of the platform
        span(*sorted((s * 2.34, s * 2.6)), -9.7, -4.2, 9.9, 12.6, CRM, 0)
        for y in (-9.55, -6.9):
            bar((s * 2.48, y, 12.4), (s * 2.48, y, 13.9), .18, CRML)
        with side(s * 2.6):
            studs([(s * y, z) for y in (-9.3, -6.9, -4.6) for z in (10.2, 12.3)], 0, .1, STLD)
        # feet that hold it while people climb
        plank((s * 3.35, 8.1, 2.1), (1.0, .5, .5), YEL, 0)
        cylb((s * 3.65, 8.1, .2), (s * 3.65, 8.1, 2.9), .16, STLL, 7, 0)
        lathe([(.5, 0), (.5, .14), (.2, .3)], YELD, (s * 3.65, 8.1, 0), n=8, angle=35)
        with at((s * 2.6, 8.62, 2.25), (0, 0, 180)):
            lathe([(.22, 0), (.18, .1), (0, .12)], "g_red", (0, 0, 0), (90, 0, 0), n=8, angle=70)
    span(-2.6, 2.6, -9.8, -4.0, 9.5, 10.0, STLD, 0)
    span(-2.5, 2.5, -9.8, -9.55, 9.9, 12.6, CRM, 0)
    sweep([(-2.48, -9.6, 13.9), (2.48, -9.6, 13.9)], .15, CRML, 5)
    for s in SIDES:
        ball((s * 2.48, -9.6, 13.9), .2, CRML, n=6)
    lathe([(.42, 6.3), (.42, 6.5), (.3, 6.55), (.3, 6.95), (0, 7.15)], [STLD, STLD, "g_warm", "g_warm"], (1.7, -5.6, 0), n=8, angle=50)


MODELS = {"BaggageTug": baggagetug, "BaggageCart": baggagecart, "StairTruck": stairtruck}

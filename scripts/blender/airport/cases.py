"""Single pieces of luggage that ride on the belts, and the one that rings. After the lower row of assets/previews/Concept_Items_Airport.png.
Front -Y with the handle, so they can lie any way round on a belt."""
import math
from airkit import *  # noqa: F403

RED, TEAL, YELC, CREAMC, NAVC = "acaseR:case", "acaseT:case", "acaseY:case", "acaseC:skin", "acaseN:case"
STRAP, BOW, WHITE, VIOL = "acaseB:skin", "acaseN:skin", "acreamL:paper", "acaseV:skin"
METAL = "asteelL:tube"


def cap(x, y, z, sx, sy, sz, k=.34, m=METAL, seg=2):
    """A metal corner, hugging the case from outside. s points away from its middle."""
    box((x - sx * (k / 2 - .02), y - sy * (k / 2 - .02), z - sz * (k / 2 - .02)), (k, k, k), m, .13 if seg > 1 else .1, seg=seg)


def latch(x, y, z, m=METAL):
    plank((x, y - .03, z), (.3, .1, .3), m, .03)
    plank((x, y - .1, z + .04), (.16, .07, .2), STLD, .02)


def grip(y, z, w=.5, out=.26, m=STRAP, drop=.0):
    for s in SIDES:
        plank((s * w, y - .05, z), (.18, .16, .2), STLL, .03)
    sweep([(-w, y - .05, z), (-w * .9, y - out, z - drop), (-w * .5, y - out - .05, z - drop), (w * .5, y - out - .05, z - drop), (w * .9, y - out, z - drop), (w, y - .05, z)], .085, m, 6, caps=False)


def redcase():
    w, d, h = 3.0, 2.0, 1.1
    for z, k in ((.0, .53), (.57, .53)):                       # two shells that close on each other
        box((0, 0, z + k / 2), (w, d, k), RED, .16, seg=2)
    plank((0, 0, h / 2), (w - .04, d - .04, .1), STLD, 0)
    for i in range(5):                                         # ribs pressed into the lid
        rbox((0, -.64 + .32 * i, h - .005), (w - .5, .15, .1), RED, .07, .035, seg=2, bseg=1)
    for sx in SIDES:
        for sy in SIDES:
            for z, s in ((0, -1), (h, 1)):
                cap(sx * w / 2, sy * d / 2, z, sx, sy, s, .32)
    for s in SIDES:
        latch(s * .98, -d / 2, h * .56)
    grip(-d / 2, h * .42)


def tealcase():
    """It stands, handle up."""
    w, d, h = 2.9, 1.05, 2.1
    box((0, 0, h / 2), (w, d, h), TEAL, .15, seg=2)
    plank((0, 0, h / 2), (w + .03, .1, h + .03), STRAP, 0)
    for y in SIDES:                                            # a cream stripe goes around
        plank((.0, y * (d / 2 + .005), h / 2), (.5, .03, h - .22), CREAMC, 0)
    plank((0, 0, h + .005), (.5, d - .22, .03), CREAMC, 0)
    for sx in SIDES:
        for sy in SIDES:
            for z, s in ((0, -1), (h, 1)):
                cap(sx * w / 2, sy * d / 2, z, sx, sy, s, .36)
    with at((0, 0, h), (-90, 0, 0)):
        for s in SIDES:
            latch(s * .82, 0, 0)
        grip(0, 0, .42, .3)
    y = -d / 2 - .012
    with at((-.82, y, 1.32), (0, -8, 0)):                      # where it has been: mountains, a beach, an island
        xz([(-.42, -.28), (.42, -.28), (.42, .28), (-.42, .28)], .0, .03, WHITE, 0), xz([(-.36, -.22), (.36, -.22), (.36, .22), (-.36, .22)], -.025, .02, "asky:paper", 0)
        xz([(-.36, -.2), (-.12, .1), (0, -.06), (.14, .13), (.36, -.2)], -.045, .015, "ablueD:paper", 0), xz([(-.2, .0), (-.12, .1), (-.06, .02)], -.06, .01, WHITE, 0), xz([(.05, .01), (.14, .13), (.22, .01)], -.06, .01, WHITE, 0)
    ring = lambda r, k=1., n=14: [(r * math.cos(2 * math.pi * i / n), r * k * math.sin(2 * math.pi * i / n)) for i in range(n)]
    with at((-.62, y, .56)):
        xz(ring(.32), 0, .03, WHITE, 0), xz(ring(.27), -.025, .02, "aorange:paper", 0), xz([p for p in ring(.27) if p[1] < .02], -.045, .015, "acaseT:paper", 0), xz(ring(.1), -.045, .012, "alemon:paper", 0)
    with at((.82, y, .98), (0, 6, 0)):
        xz(ring(.33, 1.35), 0, .03, WHITE, 0), xz(ring(.275, 1.35), -.025, .02, "alemon:paper", 0)
        xz([(-.2, -.24), (.2, -.24), (.1, -.14), (-.1, -.14)], -.045, .015, "acaseT:paper", 0), xz([(-.03, -.16), (.03, -.16), (.05, .12), (.0, .12)], -.05, .015, STRAP, 0)
        for a in (20, 80, 145, 200, -20):
            c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
            xz([(.02 - s * .03, .12 - c * .03 * -1), (.02 + c * .13 - s * .06, .12 + s * .13 + c * .05), (.02 + c * .22, .12 + s * .2 - .05), (.02 + c * .11 + s * .03, .12 + s * .1 - .03)], -.06, .012, "agreenD:paper", 0)


def hatbox():
    r, h = 1.08, 1.7
    lathe([(0, 0), (r - .06, 0), (r - .03, .03), (r - .02, .1), (r - .03, .14), (r - .03, 1.12), (r, 1.13), (r + .03, 1.16), (r + .03, 1.22), (r, 1.25), (r, 1.56), (r + .04, 1.59), (r + .04, 1.65), (r - .04, h), (0, h)],
          [NAVC, NAVC, NAVC, NAVC, CREAMC, NAVC, CREAMC, CREAMC, CREAMC, NAVC, CREAMC, CREAMC, CREAMC, NAVC], n=26, angle=40)
    for s in SIDES:                                            # its ribbon with a flat bow
        xz([(s * .04, 1.32), (s * .46, 1.47), (s * .5, 1.24), (s * .46, 1.07), (s * .04, 1.22)][::s], -r - .02, .12, BOW, .03)
    plank((0, -r - .1, 1.27), (.2, .14, .22), BOW, .03)
    for s in SIDES:
        xz([(s * .02, 1.2), (s * .17, 1.16), (s * .2, .2), (s * .1, .3), (s * .0, .2)][::s], -r + .02, .07, BOW, 0)


def violin():
    """A case shaped like what sleeps in it, lying on its back."""
    half = [(-1.98, 0), (-1.95, .24), (-1.78, .36), (-1.4, .4), (-1.05, .52), (-.7, .7), (-.35, .72), (0, .6), (.25, .56), (.55, .68), (.9, .86), (1.3, .88), (1.68, .7), (1.9, .38), (1.96, 0)]
    out = half + [(x, -y) for x, y in half[-2:0:-1]]
    grow = lambda k: [(x + k * x / 2, y * (1 + k * 1.4)) for x, y in out]
    plate(out, .42, VIOL, (0, 0, 0), b=.05, seg=1)
    plate(grow(.02), .07, BRSD, (0, 0, .4), b=0)
    plate(out, .36, VIOL, (0, 0, .46), b=.09, seg=1)
    sweep([(x * .99, y * .97, .46 + .28) for x, y in out], .018, "ahideT:paper", 3, closed=True)
    for x, y in ((-1.2, -.46), (1.1, -.87)):
        plank((x, y - .03, .44), (.24, .08, .36), BRS, .03), plank((x, y - .08, .5), (.12, .06, .16), BRSD, .02)
    with at((.1, -.56, .4)):
        for s in SIDES:
            plank((s * .42, -.06, 0), (.13, .2, .14), BRS, .02)
        sweep([(-.42, -.1, 0), (-.38, -.36, 0), (-.2, -.43, 0), (.2, -.43, 0), (.38, -.36, 0), (.42, -.1, 0)], .075, STRAP, 6, caps=False)


def ringingcase():
    """Open, and on the shirts sits what has been ringing for years."""
    w, d, h, t = 3.1, 2.0, .85, .09
    box((0, 0, .1), (w, d, .2), YELC, .08, seg=1)
    for s in SIDES:
        box((s * (w / 2 - t / 2), 0, h / 2 + .05), (t, d, h - .1), YELC, .03, seg=1), box((0, s * (d / 2 - t / 2), h / 2 + .05), (w, t, h - .1), YELC, .03, seg=1)
        plank((s * (w / 2 - t / 2), 0, h), (t + .05, d + .04, .07), STLL, 0), plank((0, s * (d / 2 - t / 2), h), (w + .04, t + .05, .07), STLL, 0)
    with at((0, d / 2 - .02, h + .02), (-14, 0, 0)):           # its lid leans back
        box((0, .33, 1.0), (w, .1, 2.0), YELC, .04, seg=1)
        for s in SIDES:
            box((s * (w / 2 - t / 2), .17, 1.0), (t, .4, 2.0), YELC, .03, seg=1)
        for z in (.05, 1.95):
            box((0, .17, z), (w, .4, t), YELC, .03, seg=1)
        plank((0, .26, 1.0), (w - .2, .05, 1.82), "ahideC:skin", 0)
        rows = [[(-1.42 + 2.84 * i / 14, .2 - .07 * abs(math.sin(i * 1.35)), z) for i in range(15)] for z in (.12, .74)]      # a gathered pocket
        bm = bmesh.new()
        v = [[bm.verts.new(p) for p in r] for r in rows]
        for i in range(14):
            bm.faces.new((v[0][i], v[0][i + 1], v[1][i + 1], v[1][i]))
        bm.normal_update()
        if sum(f.normal.y for f in bm.faces) > 0:
            bmesh.ops.reverse_faces(bm, faces=bm.faces)
        emit(bm, "ahideT:skin", 30)
        plank((0, .13, .78), (2.86, .07, .09), STRAP, 0)
        for sx in SIDES:
            cap(sx * w / 2, .38, 2.02, sx, 1, 1, .3, STRAP, 1)
            plank((sx * .9, .17, 2.01), (.32, .3, .12), STLL, .03)
    for sx in SIDES:
        for sy in SIDES:
            cap(sx * w / 2, sy * d / 2, 0, sx, sy, -1, .34, STRAP, 1)
        latch(sx * 1.0, -d / 2, h * .72), plank((sx * .9, d / 2 + .02, h), (.3, .12, .24), STLL, .03)
    grip(-d / 2, h * .6, .46)
    for z, m, k in ((.3, "agreenD:cloth", 0), (.52, "ahideC:cloth", .03), (.72, "acaseC:cloth", -.02)):                      # folded shirts
        rbox((.72 + k, -.02, z), (1.3, 1.62, .24), m, .12, .07, seg=2, bseg=1)
    for z, m in ((.3, "ashirtD:cloth"), (.52, "ashirt:cloth"), (.74, "ashirt:cloth")):
        rbox((-.74, -.02, z), (1.3, 1.62, .25), m, .12, .07, seg=2, bseg=1)
    for s in SIDES:                                            # a collar and its buttons
        plate([(0, -.1), (s * .3, .08), (s * .34, .26), (s * .05, .2)][::s], .07, "ashirt:cloth", (-.74, .2, .85), b=.02, seg=1)
    for i in range(3):
        stud(-.74, 0, 0, .001, WHITE) if False else cyl((-.74, .02 - .26 * i, .875), .04, .03, WHITE, b=0, n=6)
    with at((.1, .0, 1.62), (4, 0, 0)):                        # the alarm clock
        with at(rot=(90, 0, 0)):
            lathe([(0, -.26), (.6, -.26), (.72, -.18), (.74, 0), (.74, .18), (.7, .27), (.62, .28), (.6, .22)], "abell:skin", n=20, angle=40)
            lathe([(.62, .2), (0, .2)], CREAMC, n=20, angle=30)
            for i in range(12):
                a = math.pi * i / 6
                with at((0, 0, .205), (0, 0, math.degrees(a))):
                    plank((0, .5, 0), (.05 if i % 3 else .07, .12 if i % 3 else .17, .012), INKM, 0)
            for a, l, k in ((-58, .32, .06), (52, .46, .05)):
                with at((0, 0, .225), (0, 0, a)):
                    plank((0, l / 2 - .04, 0), (k, l, .02), INKM, 0)
            cyl((0, 0, .225), .06, .05, "abell:skin", b=.01, n=8)
        for s in SIDES:                                        # two bells, a hammer and a handle
            with at((s * .44, 0, .78), (0, s * 32, 0)):
                lathe([(.34, 0), (.35, .05), (.31, .18), (.2, .28), (.07, .32), (0, .33)], "abell:skin", n=12, angle=60), lathe([(0, .02), (.34, .0)], "aredD:skin", n=14), cyl((0, 0, .36), .05, .1, STLL, b=.01, n=7)
            bar((s * .42, 0, -.55), (s * .56, 0, -.82), .09, STLL)
        sweep([(-.5, 0, 1.05), (-.36, 0, 1.3), (0, 0, 1.4), (.36, 0, 1.3), (.5, 0, 1.05)], .045, STLL, 6, caps=False)
        bar((0, 0, .7), (0, 0, 1.02), .04, STLL), box((0, 0, 1.06), (.2, .12, .12), STLL, .03, seg=1)


MODELS = {"BeltCase1": redcase, "BeltCase2": tealcase, "BeltCase3": hatbox, "BeltCase4": violin, "RingingCase": ringingcase}

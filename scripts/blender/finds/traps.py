"""The attention tests that lie around in hard places, from Concept_Traps_Models1. Front -Y, built by pieces.py."""
from clay import *
import bmesh

STEEL, DARK, BRASS, YELLOW, FOAM = "steel:metal", "gunmetal:metal", "brass:metal", "yellow:paint", "awning:rubber"
KRAFT, TAPE = "sandstoneD:paper", "yellow:paint"
S2 = (-1, 1)


def b(x, y, z, w, d, h, m, e=.05, r=(0, 0, 0)):
    box((x, y, z), (w, d, h), m, e, r, 1)


def disc(x, y, z, r, h, m, n=16, rot=(0, 0, 0), e=.03, r2=None):
    cyl((x, y, z), r, h, m, rot, b=e, n=n, **({"r2": r2} if r2 else {}))


def skin(faces, m, angle=50):
    """Single faces, joined where they touch."""
    bm = bmesh.new()
    for f in faces:
        bm.faces.new([bm.verts.new(tuple(p)) for p in f])
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
    emit(bm, m, angle)


def bolt(x, y, z, r=.11):
    disc(x, y, z, r, .08, STEEL, 8, e=.015)


def clip():
    b(0, .05, .22, 4.4, 3.3, .24, DARK, .07)                                     # the lower blade
    b(0, 1.35, .42, 4.4, .55, .5, DARK, .1)
    for x in (-1.55, 0, 1.55):
        cyl((x, 1.6, .6), .34, 1.38, DARK, (0, 90, 0), b=.05, n=12)              # the hinge
    for x in (-.78, .78):
        cyl((x, 1.6, .6), .27, .2, STEEL, (0, 90, 0), b=.02, n=12)
    b(0, -1.72, .52, 4.5, .74, .62, FOAM, .13)                                   # padded lip
    b(0, -1.5, .3, 4.44, .5, .2, DARK, .05)
    for x, d in ((-1.3, .05), (.5, .03), (1.5, .05)):
        b(x, -1.93, .82, .3, .2, .06, "pine:rubber", .02, (0, 0, 20 * d))
    disc(0, -.18, .4, 1.12, .12, DARK, 22)
    disc(0, -.18, .5, 1.0, .16, YELLOW, 22, e=.05)
    for i in range(6):
        a = 2 * pi * i / 6 + .3
        bolt(.74 * cos(a), -.18 + .74 * sin(a), .6, .09)
    for s in S2:
        bolt(s * 1.85, .75, .37)
        bolt(s * 1.85, -1.1, .37)
        # The wire handle, folded out to the side.
        loop = [(s * 1.7, 1.85, .4), (s * 2.0, 2.2, .3), (s * 2.35, 2.1, .2), (s * 2.42, 1.3, .16), (s * 2.42, .2, .16),
                (s * 2.4, -.8, .16), (s * 2.28, -1.15, .2), (s * 2.05, -.95, .26), (s * 2.0, -.2, .3), (s * 2.0, .9, .34), (s * 1.72, 1.4, .42)]
        sweep(loop, .1, STEEL, 7)


def jaw():
    b(0, 0, 1.4, 4.3, .24, 2.7, DARK, .07)
    b(0, .16, .55, 4.3, .4, .9, DARK, .12)
    for x in (-.78, .78):
        cyl((x, 0, .12), .3, .2, DARK, (0, 90, 0), b=.03, n=12)
    b(0, .1, 2.72, 4.36, .4, .24, DARK, .06)
    b(0, -.24, 2.62, 4.4, .52, .72, FOAM, .13)
    for x, z in ((-1.5, 2.3), (.7, 2.93), (1.7, 2.3)):
        b(x, -.48, z, .3, .06, .14, "pine:rubber", .02)
    for s in S2:
        b(s * 1.5, .16, 1.8, .16, .1, 1.3, STEEL, .03)
        bolt_at(s * 1.85, -.14, .7), bolt_at(s * 1.85, -.14, 1.9)
    b(-.4, -.13, 1.5, 1.3, .03, .05, STEEL, 0, (0, 24, 0)), b(.9, -.13, 1.1, .8, .03, .04, STEEL, 0, (0, -14, 0))   # scratches


def bolt_at(x, y, z):
    cyl((x, y, z), .11, .08, STEEL, UPRIGHT, b=.015, n=8)


def bell():
    lathe([(1.7, 0), (1.98, 0), (2, .1), (1.95, .66), (1.86, .76), (1.68, .76), (1.6, .66), (1.58, .3), (0, .3)], DARK, n=32)
    for i in range(12):                                                          # hazard stripes, leaning
        a = 2 * pi * i / 12
        rows = []
        for z in (.13, .29, .45, .62):
            r, lean = 2.035 - .055 * (z - .1) / .56, (z - .13) * .34
            rows.append([(r * cos(a + lean + t * .075), r * sin(a + lean + t * .075), z) for t in range(5)])
        sheet(rows[::-1], .03, YELLOW)
    for i in range(6):
        a = 2 * pi * i / 6 + .06
        disc(1.77 * cos(a), 1.77 * sin(a), .78, .1, .07, STEEL, 8, e=.015)
    lathe([(1.5, .52), (1.56, .56), (1.56, .66), (1.47, .72), (1.44, .9), (1.32, 1.22), (1.08, 1.5), (.74, 1.7), (.42, 1.78), (.42, 1.86), (.34, 1.9), (.34, 2), (0, 2)], BRASS, n=30)


def button():
    lathe([(0, 0), (.2, 0), (.2, .32), (.3, .38), (.3, .46), (.56, .5), (.65, .56), (.65, .7), (.58, .78), (.3, .8), (0, .8)], BRASS, n=20)


def dryer():
    b(0, 0, .14, 5, 5, .28, DARK, .07)
    # An eight-sided ring around the opening, the bars and what is below.
    for i in range(8):
        a = pi / 4 * i
        with at((2.02 * cos(a), 2.02 * sin(a), .34), (0, 0, math.degrees(a))):
            b(0, 0, 0, .26, 1.72, .2, STEEL, .04)
    disc(0, 0, .29, 1.86, .03, "ink:paint", 24, e=0)
    for i in range(-3, 4):
        w = 2 * math.sqrt(max(.1, 1.93 ** 2 - (i * .5) ** 2))
        b(i * .5, 0, .62, .1, w, .12, DARK, .02), b(0, i * .5, .6, w, .1, .1, DARK, .02)
    for i in range(8):
        a = pi / 4 * i + pi / 8
        b(1.95 * cos(a), 1.95 * sin(a), .48, .2, .2, .34, DARK, .03)
    for s in S2:
        for t in S2:                                                             # yellow corners with a dark stripe
            pts = [(s * 2.42, t * 2.42), (s * 2.42, t * 1.3), (s * 1.3, t * 2.42)]
            plate(pts if s * t < 0 else pts[::-1], .05, YELLOW, (0, 0, .27), b=.01)
            line_ = [(s * 2.42, t * 1.72), (s * 2.42, t * 1.5), (s * 1.5, t * 2.42), (s * 1.72, t * 2.42)]
            plate(line_ if s * t < 0 else line_[::-1], .025, DARK, (0, 0, .315), b=0)
            bolt(s * 2.2, t * 2.2, .36, .13)
    # The chrome nozzle lies over the back of the grille.
    rows = []
    for y, w, h in ((-.75, 1.06, .92), (-.35, 1.2, 1.12), (.3, 1.26, 1.2), (1.0, 1.22, 1.12), (1.6, 1.0, .86), (1.95, .6, .5)):
        rows.append([(w * cos(pi * k / 12), y, .6 + h * abs(sin(pi * k / 12)) ** .7) for k in range(13)])
    skin([[p[k], q[k], q[k + 1], p[k + 1]] for p, q in zip(rows, rows[1:]) for k in range(12)] + [rows[-1][::-1]], STEEL)
    skin([rows[0]], "ink:paint")
    sweep(rows[0], .07, STEEL, 6)
    for z in (.78, .98, 1.18, 1.36):
        b(0, -.79, z, 1.86 - .75 * (z - .78), .06, .06, STEEL, .01)
    disc(.86, -.1, 1.58, .3, .14, DARK, 14, (0, 38, 0))
    ball((.92, -.1, 1.67), (.24, .24, .2), "g_warm", (0, 0, 0), 12)


def blades():
    disc(0, 0, .15, .34, .28, STEEL, 14, e=.05)
    for i in range(6):
        with at((0, 0, .15), (0, 0, 60 * i)):
            pts = [(.26, -.16), (.9, -.42), (1.45, -.36), (1.6, .02), (1.4, .24), (.26, .16)]
            with at((0, 0, 0), (12, 0, 0)):
                plate(pts, .06, STEEL if i % 2 else DARK, (0, 0, -.03), b=.015)


def parcel():
    b(0, 0, 2, 3.86, 3.86, 3.92, KRAFT, .07)
    for angle in (0, 90):                                                        # wide tape, once around each way
        with at(rot=(0, 0, angle)):
            for s in S2:
                b(0, s * 1.94, 2, .78, .05, 3.96, TAPE, .015)
            b(0, 0, 3.955 + .0002 * angle, .78, 3.9, .05, TAPE, .015)
    for s in S2:
        b(s * 1.965, 0, 1.9, .05, 3.96, .72, TAPE, .015), b(0, s * 1.965, 1.9, 3.96, .05, .72, TAPE, .015)
    for sx in S2:
        for sy in S2:
            for z in (.32, 3.68):                                                # metal corners
                b(sx * 1.68, sy * 1.965, z, .74, .09, .74, STEEL, .04), b(sx * 1.965, sy * 1.68, z, .09, .74, .74, STEEL, .04)
                cyl((sx * 1.62, sy * 2.0, z), .09, .05, DARK, UPRIGHT, b=.01, n=7)
                if z > 1:
                    b(sx * 1.68, sy * 1.68, 3.985, .64, .64, .06, STEEL, .03)
    for x, w, h, turn in ((-.95, .9, .72, 8), (-.55, .7, .46, -14), (.82, 1.0, .64, -6), (.45, .6, .4, 12)):    # the dented lower edge
        with at((x, -1.96, .16), (-14, turn, 0)):
            plate([(-w / 2, 0), (w / 2, 0), (w * .3, h), (0, h * .7), (-w * .32, h * .92)], .05, "driftw:paper", (0, 0, 0), UPRIGHT, .01)


def chute():
    n = 16
    rows = []
    for k in range(6):
        t = k / 5
        r, z = 3 * sin(t * 1.32) / sin(1.32), 2.65 + 1.95 * cos(t * 1.36)
        rows.append([(r * (1 + (.035 if i % 2 else -.035) * t) * cos(2 * pi * i / n), r * (1 + (.035 if i % 2 else -.035) * t) * sin(2 * pi * i / n),
                      z + (.34 if i % 2 == 0 else -.08) * t ** 3) for i in range(n)])
    for m, odd in (("yellow:cloth", 1), ("cream:cloth", 0)):
        out = [[rows[k][i], rows[k + 1][i], rows[k + 1][(i + 1) % n], rows[k][(i + 1) % n]] if k else [rows[0][0], rows[1][i], rows[1][(i + 1) % n]]
               for k in range(5) for i in range(n) if (i // 2) % 2 == odd and not (k == 3 and i in (4, 9))]        # with a tear
        skin(out, m), skin([[Vector(p) - Vector((0, 0, .05)) for p in f][::-1] for f in out], m)
    disc(0, 0, 4.6, .3, .1, BRASS, 12)
    for i in range(0, n, 2):
        sweep([rows[5][i], (0, 0, .75)], .035, "straw:canvas", 4)
    ball((0, 0, .72), (.2, .2, .2), "straw:canvas", (0, 0, 0), 8)
    torus((0, 0, .36), .3, .075, STEEL, UPRIGHT, 14, 6)
    b(0, 0, .05, .7, .4, .1, STEEL, .03)


MODELS = {"TrapClip": clip, "TrapClipJaw": jaw, "TrapBell": bell, "TrapBellButton": button, "TrapDryer": dryer, "TrapDryerFan": blades, "TrapCrate": parcel, "TrapChute": chute}

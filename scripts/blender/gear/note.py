"""The sticky note: the block for the hand, one note as it hangs on a wall, a piece of the torn streak that runs to it, one of the folded
leaves that close round whoever goes and open round whoever arrives, and the paper figure that stays behind, in two halves. Only the block is
modelled five times too large. Front -Y, Z up."""
import numpy as np
from gearkit import *  # noqa: F403
from swap import strip

YEL, DEEP, PALE, MAN, MIST, PEN = "gnot:note", "gnotD:note", "gnotL:note", "gman:note", "gmanD:note", "gpen:note"
GLYPH = {  # letters in a field of 2 wide and 3 high, by hand
    "B": [[(0, 0), (0, 3), (1.5, 2.7), (1.3, 1.7), (0, 1.5), (1.8, 1.2), (1.6, .1), (0, 0)]], "A": [[(0, 0), (.9, 3), (1.8, 0)], [(.4, 1.1), (1.5, 1.1)]],
    "C": [[(1.7, 2.5), (.9, 3), (.1, 1.9), (.2, .6), (1, 0), (1.8, .5)]], "K": [[(0, 0), (.1, 3)], [(1.7, 3), (.1, 1.4), (1.8, 0)]], "I": [[(1, 3), (.9, 0)], [(.3, 3), (1.7, 2.9)], [(.2, .1), (1.6, 0)]],
    "N": [[(0, 0), (.1, 3), (1.6, 0), (1.8, 3)]], "1": [[(.3, 2.2), (1.1, 3), (1, 0)]], "M": [[(0, 0), (.1, 3), (1, 1.2), (1.9, 3), (2, 0)]],
}


def creased(pts, tris, m, y, back=True, thick=.02):
    """Flat paper with folds: points (x, z), how far each stands to the front, and the facets between them. A facet may have its own colour."""
    P = [(x, -d, z) for (x, z), d in zip(pts, y)]
    for t in tris:
        *t, mat = t if isinstance(t[-1], str) else (*t, m)
        a, b, c = (P[i] for i in t)
        if (b[0] - a[0]) * (c[2] - a[2]) - (b[2] - a[2]) * (c[0] - a[0]) < 0:
            b, c = c, b
        face([a, b, c], mat)
        if back:
            face([(p[0], p[1] + thick, p[2]) for p in (a, c, b)], mat)


def hanging(u, v):
    """The note: u across, v from its foot to the glued edge at the origin. The lower right corner comes up."""
    x, z = (u - .5) * 3, (v - 1) * 3
    k = max(0, (u * .75 + (1 - v) - .78)) / .97
    y = -.03 - .30 * (1 - v) ** 2 - 1.5 * k ** 1.7
    return (x - .55 * k ** 2, y, z + .75 * k ** 1.8)


def write(text, x, z, size, w, surf=hanging, wide=3.):
    """By pen, on a sheet. x, z: the lower left corner of the first letter, in studs on the sheet from its lower left corner."""
    def on(px, pz):
        u, v = min(1, max(0, px / wide)), min(1, max(0, pz / wide))
        return Vector(surf(u, v)) + normal_of(surf, u, v) * .025
    for ch in text:
        for line in GLYPH.get(ch, ()):
            pts = [(x + a * size, z + b * size) for a, b in line]
            for (ax, az), (bx, bz) in zip(pts, pts[1:]):
                long = math.hypot(bx - ax, bz - az)
                dx, dz = (bx - ax) / long * w * .5, (bz - az) / long * w * .5
                q = [(ax - dx - dz, az - dz + dx), (ax - dx + dz, az - dz - dx), (bx + dx + dz, bz + dz - dx), (bx + dx - dz, bz + dz + dx)]
                face([tuple(on(*p)) for p in q], PEN)
        x += (2.35 if ch in "I1" else 2.75) * size if ch != " " else 1.6 * size


def note():
    P = [[hanging(i / 9, j / 9) for i in range(10)] for j in range(10)]
    grid(P, YEL, 75)
    grid([[(x, y + .05, z) for x, y, z in r[::-1]] for r in P], DEEP, 75)
    write("BACK", .35, 1.75, .21, .11)
    write("IN 1 MIN", .32, .98, .137, .085)
    for a, b in (((.38, .66), (1.5, .62)), ((1.5, .62), (1.05, .46)), ((1.05, .46), (1.7, .50))):   # underlined in a hurry
        dx = .05
        q = [(a[0], a[1] - dx), (b[0], b[1] - dx), (b[0], b[1] + dx), (a[0], a[1] + dx)]
        face([tuple(Vector(hanging(x / 3, z / 3)) + normal_of(hanging, x / 3, z / 3) * .025) for x, z in q], PEN)


def pad():
    """A thick block, its glued edge at the back, the upper sheets curling up at the front. It lies in the hand like a stack of cards."""
    q = np.random.default_rng(4)
    for i in range(9):
        box((q.uniform(-.06, .06), q.uniform(-.06, .06), .12 + i * .2), (5.2, 5.2, .2), (YEL, DEEP, PALE)[(i * 2) % 3 if i % 4 else 0], .03, (0, 0, q.uniform(-1.2, 1.2)), seg=1)
    for i, high in enumerate((.35, .9, 1.7)):
        def surf(u, v, high=high, i=i):
            k = max(0, (u * .6 + (1 - v) - .5)) / 1.1
            return ((u - .5) * 5.2 - .7 * k * k, (v - .5) * 5.2, 1.9 + .06 * i + high * 1.6 * k ** 1.8)
        P = [[surf(a / 8, b / 8) for a in range(9)] for b in range(9)]
        grid(P, YEL if i != 1 else DEEP, 75)
        grid([[(x, y, z - .05) for x, y, z in r[::-1]] for r in P], DEEP, 75)
    write("BACK", .7, 2.9, .36, .2, surf, 5.2)
    write("IN 1 MIN", .7, 1.55, .24, .15, surf, 5.2)


def streak():
    """Eight studs of it, from the origin to -y: a band of torn paper that is folded to and fro, and a narrow one that runs round it."""
    q = np.random.default_rng(12)
    path, side = [], []
    for i in range(11):
        t = i / 10
        path.append((.42 * (1 if i % 2 else -1) * (.6 + .4 * sin(pi * t)), -8 * t, .22 * (1 if i % 2 else -1) + .18 * sin(t * 9)))
        side.append((.34 * (1 if i % 4 < 2 else -1), 0, .94))
    strip(path, side, lambda t: 1.55 + .5 * sin(pi * t), YEL, q, .22, 12)
    path, side = [], []
    for i in range(13):
        t = i / 12
        a = .6 + t * 5.2
        path.append((.95 * cos(a), -8 * t, .95 * sin(a)))
        side.append((-sin(a), 0, cos(a)))
    strip(path, side, lambda t: .34 + .22 * sin(pi * t), DEEP, q, .25, 20)
    for i in range(7):                                                                # torn tongues
        t = .08 + .13 * i
        root = np.array((.35 * (-1) ** i, -8 * t, (1.0 if i % 2 else -1.0) * .9))
        out = np.array((.3 * (-1) ** i, -1.1, .55 if i % 2 else -.55))
        strip([root + out * u for u in (0, .5, 1)], [(.8, .0, .6)] * 3, lambda u: .42 * (1 - u) + .02, PALE if i % 3 == 0 else YEL, q, .1, 12)


def leaf():
    """One of six that stand round a body, 2.2 wide and 5.4 high, folded like a crane. Its foot is the hinge."""
    pts = [(-1.0, 0), (.95, .05), (-1.15, 1.5), (.1, 1.25), (1.1, 1.75), (-.9, 3.0), (.3, 2.75), (1.05, 3.3), (-.75, 4.2), (.15, 4.0), (.8, 4.35), (-.1, 5.4)]
    y = [0, 0, .25, .78, .22, .34, .92, .30, .18, .62, .12, -.25]
    tris = [(0, 1, 3), (0, 3, 2, DEEP), (1, 4, 3, DEEP), (2, 3, 5), (3, 6, 5, DEEP), (3, 4, 6), (4, 7, 6, DEEP), (5, 6, 8), (6, 9, 8, DEEP), (6, 7, 9), (7, 10, 9, DEEP), (8, 9, 11), (9, 10, 11, DEEP)]
    creased(pts, tris, YEL, y)
    rim = [0, 2, 5, 8, 11, 10, 7, 4, 1]                                               # white where it was torn
    for a, b in zip(rim, rim[1:]):
        (ax, az), (bx, bz) = pts[a], pts[b]
        long = math.hypot(bx - ax, bz - az)
        nx, nz = -(bz - az) / long * .09, (bx - ax) / long * .09
        mid = ((ax + bx) / 2 + nx * 1.5, (az + bz) / 2 + nz * 1.5)
        creased([(ax, az), (bx, bz), mid], [(0, 1, 2)], PALE, [y[a] - .01, y[b] - .01, (y[a] + y[b]) / 2], True)


def man(top):
    """What stays behind: 5.2 high with a helmet, as if cut out of a form and folded. Both halves have their hinge at the waist, in the origin."""
    if top:
        pts = [(-1.0, 0), (0, -.02), (1.0, 0), (-1.12, .95), (.05, 1.0), (1.1, .92), (-1.0, 1.95), (-.3, 2.05), (.35, 2.05), (1.0, 1.95),
               (-2.15, -.05), (-1.3, -.15), (-2.35, 1.0), (-1.9, 1.9), (2.2, -.1), (1.35, -.12), (2.3, 1.05), (1.9, 1.92),
               (-.74, 1.92), (.74, 1.92), (-.78, 2.8), (0, 2.65), (.78, 2.8)]
        y = [0, .30, 0, .10, .42, .08, 0, .25, .22, 0, .05, 0, .28, 0, .02, 0, .30, 0, .16, .16, .14, .40, .14]
        tris = [(0, 1, 4), (0, 4, 3, MIST), (1, 2, 4, MIST), (2, 5, 4), (3, 4, 7), (3, 7, 6, MIST), (4, 8, 7, MIST), (4, 5, 8), (5, 9, 8, MIST),
                (10, 11, 12), (11, 3, 12, MIST), (12, 3, 13), (3, 6, 13, MIST), (14, 15, 16, MIST), (15, 5, 16), (16, 5, 17, MIST), (5, 9, 17),
                (18, 19, 21), (18, 21, 20, MIST), (19, 22, 21, MIST)]
        creased(pts, tris, MAN, y)
        dome = [(-.95, 2.72), (.95, 2.72), (-.80, 3.15), (-.42, 3.42), (0, 3.5), (.42, 3.42), (.80, 3.15), (0, 2.95)]
        creased(dome, [(0, 1, 7), (0, 7, 2), (2, 7, 3), (3, 7, 4), (4, 7, 5), (5, 7, 6), (6, 7, 1)], "gmanH:note", [.16, .16, .12, .12, .12, .12, .12, .5])
        line = lambda a, b, w, d: creased([(a[0] - w * (b[1] - a[1]) / math.dist(a, b), a[1] + w * (b[0] - a[0]) / math.dist(a, b)), (a[0] + w * (b[1] - a[1]) / math.dist(a, b), a[1] - w * (b[0] - a[0]) / math.dist(a, b)),
                                           (b[0] + w * (b[1] - a[1]) / math.dist(a, b), b[1] - w * (b[0] - a[0]) / math.dist(a, b)), (b[0] - w * (b[1] - a[1]) / math.dist(a, b), b[1] + w * (b[0] - a[0]) / math.dist(a, b))],
                                          [(0, 1, 2), (0, 2, 3)], PEN, [d] * 4, False)
        creased([(-.16, 1.95), (.18, 1.95), (.0, 1.75), (-.2, 1.1), (.02, .75), (.24, 1.1)], [(0, 1, 2), (2, 5, 3), (3, 5, 4)], PEN, [.46] * 6, False)          # tie
        line((-.38, 2.52), (-.16, 2.50), .045, .41), line((.16, 2.50), (.38, 2.52), .045, .41)                                                                  # eyes shut, mouth
        line((-.16, 2.28), (.16, 2.28), .03, .36)
        line((-.3, 2.02), (-.62, 1.2), .03, .36), line((.35, 2.02), (.66, 1.2), .03, .36)
    else:
        pts = [(-1.0, 0), (0, -.02), (1.0, 0), (-1.12, -1.0), (-.1, -.8), (1.1, -.95), (-1.05, -1.98), (-.16, -2.0), (.18, -2.0), (1.08, -1.95), (0, -.55)]
        y = [0, .30, 0, .24, .02, .22, .0, .04, .04, .0, .2]
        tris = [(0, 1, 10), (1, 2, 10, MIST), (0, 10, 3, MIST), (10, 4, 3), (2, 5, 10), (10, 5, 4, MIST), (3, 4, 7), (3, 7, 6, MIST), (4, 5, 8, MIST), (5, 9, 8)]
        creased(pts, tris, MAN, y)
        creased([(-1.0, -.02), (1.0, -.02), (1.0, -.2), (-1.0, -.2), (0, -.04), (0, -.22)], [(0, 4, 5), (0, 5, 3), (4, 1, 2), (4, 2, 5)], PEN, [.05, .05, .05, .05, .34, .30], False)
        for x in (-1.05, .18):
            creased([(x, -1.98), (x + .88, -1.98), (x + .88, -1.72), (x, -1.72)], [(0, 1, 2), (0, 2, 3)], "gmanH:note", [.09] * 4)


MODELS = {"GearNote": note, "GearNotePad": pad, "GearNoteStreak": streak, "GearNoteLeaf": leaf, "GearNoteTop": lambda: man(True), "GearNoteLegs": lambda: man(False)}

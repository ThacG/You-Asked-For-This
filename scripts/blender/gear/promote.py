"""The promotion: a star of brass, a tie in pieces that hang on each other, two clouds of torn paper, a button that pops off and the letter.
One piece of the tie is 1 wide and 1 long and hangs from its upper edge; the stripes go on in the next one. Front -Y, Z up."""
from math import sqrt

from gearkit import *  # noqa: F403

GOLD, GOLDD, TIE, PAPER, PAPERD, RIB, WAX, LINE = (f"{n}:promo" for n in ("gprG", "gprD", "gprT", "gprP", "gprQ", "gprR", "gprW", "gprL"))


def star(n, R, r, z=0., turn=0.):
    return [(sin(rad(turn + 180 * i / n)) * (R if i % 2 == 0 else r), z + cos(rad(turn + 180 * i / n)) * (R if i % 2 == 0 else r)) for i in range(2 * n)]


def badge():
    """Every point of the star is a roof with two sides, so that it catches the light from everywhere."""
    front(star(5, 1.16, .60), -.02, .20, GOLDD, .05, 2)
    pts = star(5, 1.06, .50)
    bm = bmesh.new()
    top = bm.verts.new((0, -.50, 0))
    low = [bm.verts.new((x, -.06 if i % 2 == 0 else -.14, z)) for i, (x, z) in enumerate(pts)]
    for i in range(10):
        bm.faces.new((top, low[(i + 1) % 10], low[i]))
    base = [bm.verts.new((x, .04, z)) for x, z in pts]
    for i in range(10):
        j = (i + 1) % 10
        bm.faces.new((low[i], low[j], base[j], base[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bmesh.ops.bevel(bm, geom=[e for e in bm.edges if top in e.verts], offset=.035, segments=2, affect='EDGES', profile=.6)
    emit(bm, GOLD, 24)
    box((0, .26, 0), (1.1, .10, .22), GOLDD, .04)


def piece():
    box((0, 0, -.5), (1., .15, 1.08), TIE, .06, seg=2)


def tip():
    front([(-.5, .03), (.5, .03), (.5, -.52), (0, -1.06), (-.5, -.52)], -.075, .075, TIE, .05, 2)


def knot():
    front([(-.62, .42), (.62, .42), (.70, .22), (.36, -.52), (-.36, -.52), (-.70, .22)], -.30, .24, TIE, .13, 3)
    front([(-.30, -.36), (.30, -.36), (.46, -.84), (-.46, -.84)], -.17, .12, TIE, .05, 2)
    for s in (-1, 1):                                                                  # the band round the neck
        box((s * .98, .16, .34), (.9, .16, .30), TIE, .05, rot=(0, -s * 14, 0))


def cloud(seed, w, h, lumps):
    """Three sheets one behind the other, each torn along lumps like a drawn cloud, flat underneath."""
    for k, (y, grow, m) in enumerate(((-.34, .80, PAPER), (0., 1., PAPERD), (.36, .88, PAPER))):
        R = random.Random(seed * 7 + k)
        half = w * .5 * grow
        balls = []
        for i in range(lumps):
            x = (-1 + 2 * (i + .5) / lumps) * half * .92
            r = half / lumps * (1.35 + .5 * R.random()) * (1 - .5 * (x / half) ** 2)
            balls.append((x, min(h * grow - r, h * grow * (1 - 1.25 * abs(x / half) ** 1.6) * (.45 + .45 * R.random())), r))
        top = []
        for i in range(37):
            x = -half * 1.04 + 2.08 * half * i / 36
            z = max([.10] + [cz + sqrt(r * r - (x - cx) ** 2) for cx, cz, r in balls if abs(x - cx) < r])
            top.append((x, z + R.uniform(-.04, .04)))
        foot = [(half * u, .02 + .10 * R.random()) for u in (1.0, .6, .2, -.2, -.6, -1.0)]
        front(top + foot, y - .05, y + .05, m, .025, 1)


def button():
    cyl((0, 0, 0), .60, .16, GOLD, b=.05, n=22)
    torus((0, 0, .06), .53, .10, GOLD, n=22, k=6)
    for i in range(4):
        a = rad(45 + 90 * i)
        cyl((cos(a) * .19, sin(a) * .19, .085), .075, .03, LINE, b=.008, n=8)


def letter():
    """Folded twice, with a ribbon and a seal."""
    box((0, 0, 0), (1.56, .05, .70), PAPER, .012)
    box((0, -.09, .66), (1.56, .05, .70), PAPER, .012, rot=(-14, 0, 0))
    box((0, -.11, -.66), (1.56, .05, .70), PAPER, .012, rot=(18, 0, 0))
    turnery_ = [(0, -.03), (.25, -.03), (.26, .04), (.20, .09), (0, .09)]
    with at((.42, -.20, -.62), (90, 0, 0)):
        turnery(turnery_, WAX, 14)
    for s in (-1, 1):
        front([(.42 + s * .02, -.70), (.42 + s * .24, -.72), (.42 + s * .32, -1.24), (.42 + s * .20, -1.14), (.42 + s * .08, -1.24)], -.25, -.21, RIB, .012, 1)


MODELS = {'GearPromotionBadge': badge, 'GearPromotionTie': piece, 'GearPromotionTip': tip, 'GearPromotionKnot': knot,
          'GearPromotionCloudA': lambda: cloud(3, 11., 3.8, 6), 'GearPromotionCloudB': lambda: cloud(8, 8., 3.2, 5), 'GearPromotionButton': button, 'GearPromotionLetter': letter}

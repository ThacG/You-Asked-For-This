"""The things that stand around in the desert, built after assets/previews/Concept_Desert_Models2.png."""
import os
import sys

sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [here, os.path.join(here, "../boss_desk")]
from desert_big import *

GREEN, SPINE, FRUIT = "moss:leaf", "tan:straw", "pink:leaf"
CLOTHS = ("brick:canvas", "cream:canvas", "glaze:canvas")


def flower(x, y, z):
    for a, b in ring(6):
        ico((x+.17*a, y+.17*b, z), (.15, .15, .1), "snow:leaf", 1)
    ico((x, y, z+.07), .13, "yellow:leaf", 1)


def post(x, y, h, r=.42, lean=(0, 0), m=dark):
    """A rough beam that has been cut by hand."""
    sweep([(x, y, -.4), (x+lean[0]*.5, y+lean[1]*.5, h*.5), (x+lean[0], y+lean[1], h)], [r*1.1, r, r*.94], m,
          section=[(-1, -.7), (-.7, -1), (.7, -1), (1, -.7), (1, .7), (.7, 1), (-.7, 1), (-1, .7)], angle=26)


def lashing(x, y, z, r=.62):
    """Rope that holds two beams together."""
    for t in (-.28, 0, .28):
        torus((x, y, z+t), r, .13, rope, (0, 0, 0), n=8, k=4)
    for a in (40, -40):
        torus((x, y, z), r*1.12, .12, rope, (a, 90, 0), n=8, k=4)


def spines(shape, spots, size=.34):
    """Pairs of thorns, standing straight out of the skin."""
    for at_, way in spots:
        hit = S.touch(shape, at_, way, 8)
        if not hit:
            continue
        h = Vector(hit)
        g = np.array([[float(shape(np.array([h+Vector(e)*.05], np.float32))[0]-shape(np.array([h-Vector(e)*.05], np.float32))[0]) for e in ((1, 0, 0), (0, 1, 0), (0, 0, 1))]])[0]
        n = Vector(g.tolist()).normalized()
        q = n.to_track_quat("Z", "Y").to_euler()
        with at(tuple(h-n*.04), tuple(np.degrees(q))):
            for t in (28, -28):
                with at(rot=(t, 0, u(0, 90))):
                    lathe([(size*.16, 0), (0, size)], SPINE, n=3, angle=5)


def ribbed(shape, centre, folds, deep=.13):
    """Long folds all the way up, like a cactus has them."""
    cx, cy = centre
    return lambda p: shape(p)+deep*np.abs(np.sin(np.arctan2(p[:, 1]-cy, p[:, 0]-cx)*folds/2))


def saguaro(small=False):
    k = .56 if small else 1
    stem = lambda p: np.hypot(p[:, 0], p[:, 1])-k*(1.62-.35*np.clip(p[:, 2]/(15*k), 0, 1)**2)
    top_ = S.ball((0, 0, 14.9*k), (1.27*k, 1.27*k, 1.5*k))
    trunk_ = ribbed(lambda p: np.where(p[:, 2] > 14.9*k, top_(p), stem(p)), (0, 0), 12, .24*k)
    S.sculpt(trunk_, (-2*k, -2*k, -.4), (2*k, 2*k, 16.8*k), GREEN, 860 if not small else 420, 150)
    spots = []
    def ringed(shape, x, y, z0, z1, n, r):
        for i in range(n):
            z = z0+(z1-z0)*i/max(1, n-1)
            a = i*2.4
            spots.append((shape, ((x+cos(a)*4*k, y+sin(a)*4*k, z), (-cos(a), -sin(a), 0))))
    ringed(trunk_, 0, 0, 1.4*k, 14.6*k, 40 if not small else 18, 1.3)
    for s, z, out, top in ((-1, 5.6, 3.6, 11.2), (1, 4.2, 3.55, 12.6)):
        if small and s > 0:
            z, top = 3.8, 9.4
        pts = [(s*.5, 0, z), (s*(out-1.1), -.1, z+.1), (s*(out-.35), -.15, z+.65), (s*out, -.15, z+1.6), (s*out, -.1, top)]
        arm = S.path([tuple(v*k for v in p) for p in pts], [r*k for r in (1, 1.06, 1.08, 1.08, .98)], .25*k)
        arm_ = ribbed(arm, (s*out*k, -.12*k), 10, .17*k)
        shape = lambda p, a=arm, b=arm_, e=(z+1.3)*k: np.where(p[:, 2] > e, b(p), a(p)+.06*k)
        S.sculpt(shape, (min(s*.4, s*4.9)*k, -1.5*k, (z-1.4)*k), (max(s*.4, s*4.9)*k, 1.3*k, (top+1.2)*k), GREEN, 440 if not small else 240, 84)
        ringed(shape, s*out*k, -.12*k, (z+1.4)*k, (top-.1)*k, 13 if not small else 8, .9)
    for shape, (a, b) in spots:
        spines(shape, [(a, b)], .74 if not small else .5)
    if not small:
        for a, d in ((0, 0), (2, .55), (4.2, .5)):
            flower(.12+cos(a)*d, sin(a)*d, 16.45-d*.5)


def pads():
    """A prickly pear with ripe fruit."""
    spec = [((-.1, .35, 4.5), (1.75, .95, 2.35), (0, -4, 10)), ((-2.3, .1, 2.1), (1.5, .9, 2.15), (0, -36, -20)), ((1.55, -.75, 2.15), (1.75, .95, 2.25), (0, 24, 16)), ((-.2, .15, 1.2), (1.05, .9, 1.9), (0, 0, 0))]
    for i, (c, r, rot) in enumerate(spec):
        shape = S.ball(c, r, rot)
        S.sculpt(shape, (c[0]-2.9, c[1]-1.9, max(-.4, c[2]-2.9)), (c[0]+2.9, c[1]+1.9, c[2]+2.9), GREEN, 260 if i < 3 else 80, 60)
        if i < 3:
            spines(shape, [((c[0]+x*r[0]*.75+(z*.5 if rot[1] > 0 else -z*.5 if rot[1] < 0 else 0), side*6, c[2]+z*r[2]*.75), (0, -side, 0)) for side in (-1, 1) for x in (-.7, -.05, .6) for z in (-.65, 0, .65)], .62)
    for x, y, z, s, lean in ((-.5, .35, 7.05, 1.05, -8), (1.05, .4, 6.5, 1.15, 30), (-3.75, .1, 4.05, 1.1, -42), (2.95, -.8, 4.2, 1.2, 34), (-1.55, .3, 6.1, .8, -34)):
        with at((x, y, z), (0, lean, 0), s):
            ico((0, 0, 0), (.46, .46, .62), FRUIT, 2)
            cyl((0, 0, .58), .26, .1, "darkred:leaf", b=0, n=8)


def barrel_cactus():
    k = 1.55
    body = ribbed(S.ball((0, 0, 1.25), (k, k, 1.5)), (0, 0), 17, .2)
    S.sculpt(body, (-1.8, -1.8, -.4), (1.8, 1.8, 3), GREEN, 760, 80)
    spines(body, [((cos(a)*4, sin(a)*4, z), (-cos(a), -sin(a), 0)) for i in range(17) for a in [(i+.5)*2*pi/17] for z in ((.6, 1.7) if i % 2 else (1.15, 2.2))], .46)
    for i in range(9):
        with at((0, 0, 2.62), (0, 0, i*40)):
            loft([[(x, -w, z), (x, w, z), (x, w*.6, z-.1), (x, -w*.6, z-.1)] for x, w, z in ((.1, .1, .1), (.5, .22, .34), (.86, .05, .46))], "yellow:leaf", 30)
    ico((0, 0, 2.78), (.3, .3, .2), "orange:leaf", 1)


def layered(c, size, faces, tris, fine, tilt=(0, 0, 0), bands=2, seed=0, base=True):
    """A red boulder with pale layers running through it."""
    shape = S.rough(S.boulder(c, size, faces, .55, .72, tilt), .07, 2.2, seed)
    lo = (c[0]-size[0]*.62, c[1]-size[1]*.62, max(-.4, c[2]-size[2]*.6) if base else c[2]-size[2]*.6)
    hi = (c[0]+size[0]*.62, c[1]+size[1]*.62, c[2]+size[2]*.62)
    lines, z = [], c[2]-size[2]*.28
    n = Vector((u(-.16, .16), u(-.1, .1), 1)).normalized()
    for i in range(bands):
        lines += [((c[0], c[1], z), tuple(n), "tan:stone"), ((c[0], c[1], z+size[2]*u(.08, .12)), tuple(n), RED)]
        z += size[2]*u(.3, .4)
    S.sculpt(shape, lo, hi, RED, tris, fine, lines)


def rock():
    layered((0, 0, 2.2), (8.6, 6.4, 6), 12, 420, 70, (0, 4, 12), 1, 1)
    layered((3.6, -1.6, 1.1), (4, 3.4, 3.4), 10, 150, 40, (0, -5, 30), 0, 2)
    for x, y, r in ((-3.4, -2.9, 1.5), (-1.8, -3.4, .9), (4.8, 1.9, 1.3)):
        layered((x, y, r*.3), (r*1.3, r*1.2, r), 8, 40, 18, bands=0)


def slab():
    layered((-.6, .3, 2.6), (13.4, 7.2, 7), 14, 620, 100, (0, 5, 4), 2, 5)
    layered((3.4, -1.4, 1.6), (8, 5.4, 4.8), 12, 260, 60, (0, -4, -9), 1, 6)
    for x, y, r in ((-5.6, -3.3, 1.7), (-3.4, -3.8, 1), (6.6, -3.2, 1.2)):
        layered((x, y, r*.3), (r*1.3, r*1.2, r), 8, 40, 18, bands=0)


def balanced():
    """Stones on top of each other that should have fallen down long ago."""
    layered((0, 0, 2.6), (8, 7.2, 7.4), 13, 460, 74, (0, 3, 10), 1, 11)
    layered((.3, 0, 7.9), (4.6, 4.4, 4.7), 14, 220, 44, (0, -8, 30), 0, 12, False)
    layered((-.2, 0, 12.1), (8.2, 6.6, 4.4), 13, 360, 70, (0, -5, -8), 1, 13, False)
    layered((.5, 0, 15.9), (3.8, 3.4, 3.8), 12, 150, 40, (0, 9, 20), 0, 14, False)
    for x, y, r in ((-3.9, -3, 1.5), (3.6, -3.4, 1.9), (4.4, .8, 1.1)):
        layered((x, y, r*.3), (r*1.3, r*1.2, r), 8, 40, 18, bands=0)


def arch_rock():
    span = S.join(S.boulder((-9, 0, 5.4), (6.6, 7, 13), 13, .6, .7), S.boulder((9, 0, 5), (7, 7.2, 12.4), 13, .6, .7, (0, 0, 20)),
                  S.path([(-9, 0, 10), (-6, 0, 13.6), (0, 0, 15), (6, 0, 13.4), (9, 0, 9.6)], [3.1, 2.7, 2.35, 2.6, 3.1], 1.5), k=1.4)
    S.sculpt(S.rough(span, .16, 3, 8), (-13.4, -4.6, -.4), (13.6, 4.6, 18.4), RED, 1700, 116,
             [((0, 0, 4), (.05, 0, 1), "tan:stone"), ((0, 0, 5), (.05, 0, 1), RED), ((0, 0, 13.2), (.03, 0, 1), "tan:stone"), ((0, 0, 14.1), (.03, 0, 1), RED)])
    for x, y, r in ((-12, -3, 1.6), (-5.6, -3.4, 1.3), (5.6, 3.3, 1.5), (12, -2.9, 1.9), (1.4, -1, .8)):
        layered((x, y, r*.3), (r*1.3, r*1.2, r), 8, 40, 18, bands=0)


def dead_tree():
    limbs = [([(0, 0, -.5), (.55, .1, 1.7), (-.35, .2, 3.5), (.3, 0, 5.3)], [1.35, .95, .82, .7]),
             ([(.5, .3, -.4), (-.45, .3, 2), (.65, -.1, 3.9), (-.4, .1, 5.5)], [.95, .66, .6, .52])]
    for a, r in ((15, 2.7), (80, 2.3), (140, 2.6), (205, 2.4), (270, 2.7), (325, 2.2)):
        limbs.append(([(0, 0, .9), (cos(rad(a))*r*.5, sin(rad(a))*r*.5, .25), (cos(rad(a))*r, sin(rad(a))*r, -.45)], [.6, .42, .2]))
    main = [((.2, 0, 5.2), (2.2, .3, 7.4), (3.6, -.2, 8.6), (4.4, .2, 11), .5), ((-.2, 0, 5.2), (-1.8, -.3, 7.2), (-3.6, .3, 8), (-4.4, 0, 10.4), .5), ((0, 0, 5), (.3, .7, 8), (-.4, 1.1, 10.4), (.4, 1, 13), .42), ((.3, 0, 3.2), (2.4, -.8, 3.7), (3.6, -1.1, 4.7), (4.4, -1, 5.8), .34)]
    for a, b, c, d, r in main:
        limbs.append(([a, b, c, d], [r, r*.78, r*.52, r*.2]))
    shape = S.join(*[S.path(p, r, .4) for p, r in limbs], k=.45)
    S.sculpt(S.rough(shape, .05, .9, 3), (-4, -3.2, -.4), (4, 3.2, 9.4), "bark:bark", 1150, 130)
    for a, b, c, d, r in main:
        sweep(curve([a, b, c, d], 3), [(r-(r*.8)*i/9)*.94 for i in range(10)], "bark:bark", 7)
        for p, q, s in ((b, c, .55), (c, d, .45)):
            for side in sides2:
                v = (Vector(q)-Vector(p)).normalized()
                w = v.cross(Vector((0, 1, .3))).normalized()*side
                o = Vector(p).lerp(Vector(q), .55)
                t1 = o+v*.5+w*.8
                t2 = t1+v*1.1+w*.35+Vector((0, u(-.4, .4), .5))
                sweep([tuple(o), tuple(t1), tuple(t2)], [r*s, r*s*.62, .03], "bark:bark", 5)


def telegraph():
    """Leans, but the line still hums."""
    with at(rot=(0, 9, 0)):
        post(0, 0, 21.4, .52, (.1, 0))
        for z, w in ((19.6, 6.4), (17.2, 6.8)):
            plank(0, -.55, z, w, .5, .62, wood, .07, (0, u(-2, 2), 0))
            cyl((0, -.86, z), .2, .16, iron, (90, 0, 0), .03, 8)
            for s in sides2:
                sweep([(s*.3, -.5, z-1.7), (s*1.9, -.6, z-.2)], .13, iron, 5)
                lathe([(.16, 0), (.16, .3), (.42, .34), (.42, .5), (.24, .6), (.4, .74), (.4, .9), (.22, 1), (.3, 1.12), (.2, 1.4), (0, 1.45)], "ink:ceramic", (s*(w/2-.55), -.55, z+.3), n=10)
        for i in range(3):
            plank((-.5, .5, -.5)[i], -.1, 4+i*2.6, .9, .18, .18, iron, 0)
    drift([(0, .4, 1)])


def old_column(low=False):
    def drum(z, h, r, seed):
        flutes = lambda p: S.pipe((0, 0, z+h/2), r, h-.16)(p)+.1*np.abs(np.sin(np.arctan2(p[:, 1], p[:, 0])*9))
        chips = [S.boulder((cos(a)*r, sin(a)*r, z+u(.1, .9)*h), (u(.6, 1.2), u(.6, 1.2), u(.4, 1)), 8, .15) for a in (u(0, 6), u(0, 6))]
        return S.rough(S.cut(flutes, *chips, k=.1), .035, 1, seed)
    if low:
        with at((0, -3.2, 1.7), (-90, 0, 0)):
            for i in range(2):
                S.sculpt(drum(i*3.3, 3.3, 1.75, i), (-2.1, -2.1, i*3.3-.1), (2.1, 2.1, i*3.3+3.4), STONE, 380, 52)
        with at((.9, 3.2, .9), (12, 24, 40)):
            S.sculpt(drum(-1, 2.2, 1.75, 7), (-2.1, -2.1, -1.2), (2.1, 2.1, 1.4), STONE, 260, 44)
    else:
        S.sculpt(S.rough(S.cut(S.block((0, 0, .6), (6, 6, 2), .22), S.boulder((2.9, -2.9, 1.4), (1.6, 1.6, 1.4), 8, .2), k=.12), .04, 1.4, 1), (-3.2, -3.2, -.4), (3.2, 3.2, 1.8), STONE, 220, 48)
        lathe([(2.65, 1.5), (2.86, 1.74), (2.86, 2.04), (2.55, 2.36), (2.3, 2.46)], STONE, n=18)
        for i in range(3):
            S.sculpt(drum(2.3+i*3.6, 3.6, 2.3-i*.05, i+3), (-2.7, -2.7, 2.2+i*3.6), (2.7, 2.7, 6+i*3.6), STONE, 440, 56)
        lathe([(2.15, 12.9), (2.55, 13.05), (2.55, 13.4), (2.2, 13.6)], STONE, n=18)
        S.sculpt(S.rough(S.cut(S.block((0, 0, 14.6), (5.5, 5.5, 2.3), .25), S.boulder((2.3, -2, 15.7), (3.1, 2.9, 1.9), 9, .2, .5, (0, 20, 0)), k=.1), .05, 1.2, 9), (-3, -3, 13.3), (3, 3, 16), STONE, 280, 48)
    for x, y, r in ((-3.6, -1.6, 1.5), (-2.3, -3.6, .9), (3.4, -2.3, 1.3), (3.7, .6, .7)) if not low else ((-2.4, .8, .9), (2.6, -.9, .7)):
        S.sculpt(S.boulder((x, y, r*.25), (r*1.35, r*1.2, r), 8, .2), (x-r, y-r, -.4), (x+r, y+r, r), STONE, 44, 16)


def ashlar(x, y, z, w, d, h, tris=64):
    """One squared stone with worn corners."""
    S.sculpt(S.boulder((x, y, z+h/2), (w-.06, d-.06, h-.05), 4, .16, .94), (x-w/2-.05, y-d/2-.05, z-.02), (x+w/2+.05, y+d/2+.05, z+h+.05), rnd.choice((STONE, STONE, "tan:stone")), tris, 26)


def ruin_stairs():
    """Stairs that lead nowhere any more, up to a piece of wall."""
    for j in range(4):                              # each course reaches back to the wall, its first stone is the step
        x, n = -4.6+j*2.05, (3, 2, 2, 1)[j]
        rest = (3.4-x-2.6)/max(1, n-1) if n > 1 else 0
        ashlar(x+1.3, -1.3+u(-.06, .06), -.4 if j == 0 else j*1.5, 2.6, 5.6-j*.12, 1.9 if j == 0 else 1.5, 110)
        for i in range(n-1):
            ashlar(x+2.6+(i+.5)*rest, -1.45, -.4 if j == 0 else j*1.5, rest, 5.2, 1.9 if j == 0 else 1.5, 60)
    for j in range(5):
        n = (3, 3, 3, 2, 1)[j]
        for i in range(n):
            ashlar(4.5+(3-n)*1+(i+.5)*2.1-1+(.4 if j % 2 else 0), -.2, -.4+j*1.95, 2.1, 3.8, 1.95)
    for j in range(4):
        n = (6, 5, 3, 2)[j]
        for i in range(n):
            ashlar(5.5-i*2.05+(j % 2)*.5, 2.8, -.4+j*1.95, 2.05, 1.9, 1.95, 50)
    for x, y, r in ((-6, -2.6, 1.2), (-5.2, .9, .8), (.8, -4.2, 1), (3.4, -3.5, 1.5), (5.4, -3.2, .9), (-2, -4.3, .7)):
        S.sculpt(S.boulder((x, y, r*.3), (r*1.4, r*1.2, r*1.05), 8, .2, .8), (x-r, y-r, -.4), (x+r, y+r, r), STONE, 44, 16)


def ruin_wall():
    for j, n in enumerate((7, 7, 6, 4, 2)):
        for i in range(n):
            ashlar(-7+(i+.5)*2.2+(j % 2)*.55-.4, u(-.1, .1), -.4+j*1.85, 2.2, 2.9, 1.85, 60)
    for x, y, r in ((5.8, -1.8, 1.3), (3.6, -2.2, .8), (6.9, .9, .9)):
        S.sculpt(S.boulder((x, y, r*.3), (r*1.4, r*1.2, r*1.05), 8, .2, .8), (x-r, y-r, -.4), (x+r, y+r, r), STONE, 44, 16)


def stone_well():
    for j in range(4):
        for i in range(10):
            a = i*36+(18 if j % 2 else 0)
            with at((0, 0, 0), (0, 0, a)):
                ashlar(2.75, 0, -.4+j*1, 1.25 if j < 3 else 1.5, 1.74, 1 if j < 3 else .8, 40)
    cyl((0, 0, .4), 2.2, .3, "glaze:ceramic", b=0, n=14)
    lathe([(2.2, 0), (2.2, 3)], "stoneD:stone", n=14, inside=True)
    for s in sides2:
        post(s*3.6, 0, 9.4, .5)
        for z in (.5, 8.9):
            box((s*3.6, 0, z), (1.24, 1.24, .5), iron, .06, seg=1)
        sweep([(s*3.6, 0, 6.6), (s*2.4, 0, 8)], .2, dark, 5)
    cyl((0, 0, 8.4), .42, 8.8, wood, (0, 90, 0), .08, 10)
    for i in range(6):
        torus((-.75+i*.3, 0, 8.4), .58, .17, rope, (0, 90, 0), n=12, k=5)
    for x in (-.12, .14):
        sweep([(x, -.5, 8.4), (x*.5, -.1, 5.6)], .1, rope, 5)
    sweep(curve([(-.72, 0, 4.6), (-.5, 0, 5.4), (0, 0, 5.75), (.5, 0, 5.4), (.72, 0, 4.6)], 2), .08, iron, 5)
    lathe([(0, 3), (.66, 3), (.88, 4.7), (.76, 4.7), (.6, 3.3), (0, 3.3)], [dark, wood, dark, dark, "glaze:ceramic"], n=12, angle=24)
    for z in (3.35, 4.35):
        r = .66+(z-3)*.13
        lathe([(r+.02, z-.1), (r+.09, z-.08), (r+.09, z+.08), (r+.02, z+.1)], iron, n=12)


def stall_red():
    for x, y, h, lean in ((-5.8, -2.6, 9.4, (.1, 0)), (5.8, -2.6, 9, (-.1, .1)), (-5.6, 2.9, 11, (0, .1)), (5.6, 2.9, 10.6, (.1, 0))):
        post(x, y, h, .46, lean)
    for y, z in ((-2.7, 8.2), (2.9, 10)):
        cyl((0, y, z), .3, 13, wood, (0, 90, 0), .06, 8)
        for s in sides2:
            lashing(s*5.75, y, z)
    for s in sides2:
        sweep([(s*5.7, -3.4, 8), (s*5.6, 3.5, 10.3)], .26, wood, 7)
    with at((0, 3, 10.1)):
        awning(11, 6.5, 2.05, stripe, canvas, 9)
    # Counter with everything on it
    plank(0, -.9, 3.35, 9.6, 3.3, .4, wood, .08)
    for i in range(9):
        plank(-4.2+i*1.05, -2.3, 1.45, 1, .28, 3.5, (wood, dark, pale)[i % 3], .05)
    for s in sides2:
        plank(s*4.55, -.9, 1.45, .3, 2.8, 3.5, dark, .05)
    for x, y, z, r, h, m in ((-3.7, -1.5, 3.55, .7, 1.6, "copper:ceramic"), (-2.1, -.7, 3.55, .55, 1.3, "brick:ceramic"), (2, -1.4, 3.55, .66, 1.5, "copper:ceramic"), (3.4, -.6, 3.55, .82, 2.3, "glaze:ceramic"), (4.2, -1.8, 3.55, .5, 1.1, "tan:ceramic")):
        vase(x, y, z, r, h, m)
    for x, m in ((-.9, "orange:food"), (.6, "darkred:food")):
        lathe([(.5, 3.55), (.86, 4), (.78, 4), (.4, 3.8)], "woodD:wood", (x, -1.7, 0), n=10)
        for i in range(5):
            ico((x+.36*cos(i*1.3), -1.7+.36*sin(i*1.3), 4.1+(i == 4)*.2), .28, m, 1)
    vase(-3.6, -4.1, 0, .9, 2.2, "tan:ceramic")
    vase(4.8, -4, 0, 1, 2.8, "tan:ceramic")
    crate(-6.6, 1, 0, 2.6, 6)
    lantern(-5.9, -4.2, 7.9, (-5.8, -2.7, 8.4))
    lantern(5.9, -4.2, 7.7, (5.8, -2.7, 8.2))


def stall_blue():
    for x, y, h, lean in ((-5.8, -2.8, 9.2, (0, 0)), (5.8, -2.8, 8.8, (-.1, 0)), (-5.7, 2.9, 11.2, (.1, 0)), (5.7, 2.9, 10.2, (0, .1))):
        post(x, y, h, .46, lean)
    for y, z in ((-2.8, 8.2), (2.9, 9.9)):
        cyl((0, y, z), .3, 13, wood, (0, 90, 0), .06, 8)
        for s in sides2:
            lashing(s*5.8, y, z)
    n = 11
    for i in range(n):
        def edge(x):
            sag = .75*(1-(x/5.5)**2)
            return [(x, 3.1, 10.1), (x, .2, 9-sag), (x, -2.9, 8.5-sag*.4), (x, -3.2, 7.9-sag*.4), (x, -3.1, 7.9-sag*.4), (x, -2.8, 8.4-sag*.4), (x, .2, 8.9-sag), (x, 3.1, 10)]
        loft([edge(11*(j/n-.5)) for j in (i, i+1)], ("navy:canvas", "navy:canvas", "glaze:canvas", "cream:canvas")[(i*3) % 4])
        for x in (.25, .75):
            q = 11*((i+x)/n-.5)
            plank(q, -3.16, 7.6-.3*(1-(q/5.5)**2), .1, .1, .6, "cream:canvas")
    # Rugs on a line, one of them red with a pattern
    for x, w, m, b in ((-.6, 4.4, "darkred:cloth", "yellow:cloth"), (3.5, 3, "brick:cloth", "navy:cloth")):
        plank(x, 2.5, 5.7, w, .22, 6.2, m, .05)
        for z in (3, 8.4):
            plank(x, 2.36, z, w-.4, .1, .36, b)
        for s in sides2:
            plank(x+s*(w/2-.36), 2.36, 5.7, .3, .1, 5.1, b)
        for z, q in ((5.7, 1.5), (4.1, .8), (7.3, .8)):
            plank(x, 2.34, z, q*.8, .1, q*.8, b, 0, (0, 45, 0))
            plank(x, 2.3, z, q*.4, .1, q*.4, m, 0, (0, 45, 0))
        for i in range(int(w*2)):
            plank(x-w/2+.25+i*.5, 2.5, 2.35, .16, .1, .5, "cream:canvas")
    plank(-.4, -.6, .06, 6.6, 4.2, .14, "darkred:cloth", 0, (0, 0, 3))
    plank(-.4, -.6, .1, 5.6, 3.2, .14, "yellow:cloth", 0, (0, 0, 3))
    plank(-.4, -.6, .14, 5, 2.6, .14, "brick:cloth", 0, (0, 0, 3))
    trunk_box(3.9, -1.2, 0, 3, 2, 1.8, STRIPE, -5)
    trunk_box(3.7, -1.1, 1.85, 2.4, 1.7, 1.5, "copper:leather", 6)
    trunk_box(-4.3, -.2, 0, 2.4, 1.9, 2.2, "stoneD:paint", 4)
    crate(-4.1, 1.7, 0, 2.3, -6)
    for x, y, z, r, h, m in ((-4.4, -.3, 2.3, .55, 1.6, "gold:metal"), (-2.2, 1.3, 0, .8, 1.9, "gold:metal"), (.6, 1.4, 0, .7, 1.5, "brass:metal"), (5.2, 1.4, 0, .8, 2.2, "brick:ceramic")):
        vase(x, y, z, r, h, m)
    lantern(-4.6, -3.4, 7.8, (-4.6, -2.8, 8.2))
    lantern(4.4, -3.4, 7.6, (4.4, -2.8, 8.1))


def hand_cart():
    for i in range(5):
        plank(.6, -1.8+i*.9, 2.6, 8, .86, .32, (wood, pale)[i % 2], .06)
    for s in sides2:
        plank(-.6, s*2.15, 2.3, 13, .42, .5, dark, .07)
        for x in (-3.1, .6, 4.3):
            plank(x, s*2.3, 3.9, .42, .34, 2.6, dark, .06)
        plank(.6, s*2.3, 3.6, 8, .28, .74, wood, .06)
        plank(.6, s*2.3, 4.6, 8, .28, .74, pale, .06)
        with at((.6, s*2.95, 1.95), (90, 0, 0)):
            torus((0, 0, 0), 2.05, .3, iron, n=20, k=6)
            lathe([(1.5, -.2), (1.9, -.24), (1.9, .24), (1.5, .2), (1.5, -.2)], dark, n=20)
            for a in range(0, 180, 30):
                plank(0, 0, 0, 3.3, .2, .3, wood, 0, (0, 0, a+8))
            lathe([(0, -.6), (.4, -.6), (.55, -.3), (.55, .3), (.4, .6), (0, .6)], iron, n=10)
    cyl((.6, 0, 1.95), .28, 5.8, iron, (90, 0, 0), 0, 8)
    plank(4.5, 0, 4, .3, 4.3, 1.9, wood, .06)
    plank(-6.4, 0, 2.3, .42, 5.2, .5, dark, .07)
    for x in (-5.4,):
        plank(x, 0, 1, .5, .5, 2.8, dark, .06)
    for x, y, r, h, m in ((-1.9, -.7, 1.1, 2.9, "brick:ceramic"), (.7, .5, 1.15, 3.5, "gold:ceramic"), (-1.7, 1.1, .8, 2.1, "copper:ceramic")):
        vase(x, y, 2.76, r, h, m)
    trunk_box(3.1, .2, 2.76, 2.2, 2.6, 2.4, "copper:leather", 0)
    crate(3, .1, 5.1, 1.5, 12)
    for i in range(4):
        plank(1.2+i*.5, -2.3, 4.5, .5, .5, 1.3, ("darkred:cloth", "yellow:cloth")[i % 2], .04)


def cubicle():
    """Somebody is still expected here at nine."""
    for x, y, w, d in ((0, 3.9, 12, .5), (-5.75, .4, .5, 7.4)):
        box((x, y, 3.2), (w, d, 7.2), "stoneD:cloth", .1, seg=1)
        for z in (.3, 6.75):
            box((x, y, z), (w+.12, d+.14, .34), "charcoal:paint", .04, seg=1)
    for x, y in ((-5.75, -3.4), (-5.75, 3.9), (6, 3.9)):
        box((x, y, 3.3), (.7, .7, 7.6), "charcoal:paint", .08, seg=1)
    # Desk
    plank(1.1, 1.9, 3, 5.6, 3, .32, wood, .08)
    for x in (-1.5, 3.7):
        plank(x, 1.9, 1.3, .4, 2.8, 3.2, dark, .06)
    plank(1.1, 3.1, 1.9, 5, .2, 1.8, dark, .04)
    with at((1.3, 2.4, 3.16)):
        box((0, 0, .3), (1.7, 1.5, .5), "warmwall:plastic", .08, seg=1)
        box((0, .1, 1.45), (2.2, 1.7, 1.8), "warmwall:plastic", .16, seg=1)
        box((0, -.72, 1.5), (1.66, .2, 1.28), "screen:ceramic", .06, seg=1)
        box((0, -1.55, .1), (2, .7, .2), "warmwall:plastic", .04, seg=1)
        for i in range(3):
            box((0, -1.74+i*.2, .22), (1.7, .14, .1), "snow:plastic", 0)
    lathe([(.24, 3.16), (.3, 3.75), (.24, 3.75), (.22, 3.3), (0, 3.3)], "brick:ceramic", (3.1, .9, 0), n=10)
    for i in range(3):
        cyl((-.7+i*.07, 1.6, 3.6), .05, .9, "yellow:wood", (u(-9, 9), u(-9, 9), 0), 0, 5)
    lathe([(.26, 3.16), (.26, 3.7), (.2, 3.7), (.2, 3.2), (0, 3.2)], iron, (-.62, 1.6, 0), n=9)
    # Cabinets
    for x, y, h, m in ((-4.3, 2.4, 3.6, "stone:paint"), (4.7, 1.9, 3.3, "stone:paint")):
        box((x, y, h/2), (1.9, 2.3, h), m, .07, seg=1)
        for i in range(int(h/1.05)):
            z = .58+i*1.05
            box((x, y-1.18, z), (1.6, .14, .9), m, .04, seg=1)
            box((x, y-1.3, z+.14), (.6, .14, .14), iron, 0)
    for i in range(9):
        box((-3.05+u(-.06, .06), 2.8+u(-.06, .06), .35+i*.36), (1.3, 1.6, .33), "snow:paper" if i % 3 else "tan:paper", 0, (0, 0, u(-7, 7)))
    # Plant on the cabinet
    lathe([(.42, 3.6), (.6, 4.5), (.68, 4.5), (.68, 4.75), (.5, 4.75), (0, 4.6)], "brick:ceramic", (-4.4, 2.4, 0), n=11)
    for i in range(12):
        with at((-4.4, 2.4, 4.6), (0, 0, i*137)):
            blade([(0, 0, 0), (.3, 0, u(.8, 1.2)), (.85, 0, u(.9, 1.4)), (1.3, 0, u(.3, .8))], [.06, .2, .2, .01], "leafA:leaf")
    # The picture a child has painted
    plank(4.1, 3.58, 4.7, 2.3, .1, 2.7, "snow:paper")
    plank(4.1, 3.5, 3.75, 1.9, .08, .5, "leafC:paper")
    ico((4, 3.48, 5.1), (.42, .06, .42), "yellow:paper", 1)
    for i in range(8):
        plank(4+.68*cos(i*pi/4), 3.49, 5.1+.68*sin(i*pi/4), .32, .06, .1, "orange:paper", 0, (0, -i*45, 0))
    # Chair
    with at((-.2, -1.5, 0), (0, 0, 24)):
        for i in range(5):
            a = i*72+18
            sweep([(0, 0, .75), (1.15*cos(rad(a)), 1.15*sin(rad(a)), .45)], [.17, .11], iron, 6)
            ico((1.2*cos(rad(a)), 1.2*sin(rad(a)), .22), .22, "ink:rubber", 1)
        cyl((0, 0, 1.3), .16, 1.3, iron, b=0, n=8)
        rbox((0, 0, 2.1), (1.9, 1.9, .5), "ink:cloth", .5, .16, bseg=1)
        rbox((0, .96, 3.8), (1.8, .42, 2.3), "ink:cloth", .4, .15, (-7, 0, 0), bseg=1)
        plank(0, .95, 2.4, .3, .2, 1, iron)
        for s in sides2:
            sweep([(s*.8, .2, 2.1), (s*1.12, .2, 2.4), (s*1.12, .2, 3.1), (s*1.12, -.7, 3.1)], .11, "ink:plastic", 5)
    lathe([(.52, 0), (.7, 1.6), (.76, 1.6), (.66, 1.6), (.5, .1), (0, .1)], iron, (3.1, -.6, 0), n=12)
    for x, y, z, w in ((-4.3, -1.9, 0, 2), (-3.4, -2.8, 0, 1.4), (-4.3, -1.8, 1.42, 1.3)):
        box((x, y, z+w*.36), (w, w*.86, w*.72), "tan:paper", .03, (0, 0, u(-8, 8)), seg=1)
    for x, y, a in ((2.2, -2.9, 24), (-1.6, -3.3, -14)):
        plank(x, y, .08, 1, 1.3, .05, "snow:paper", 0, (0, 0, a))
    drift([(4.6, -1.6, 1.5), (-5, 4, 1.6)])


def water_cooler():
    box((0, .1, 1.9), (2.1, 1.9, 4), "snow:plastic", .18, seg=2)
    box((0, -.92, 2.6), (1.5, .2, 1.1), "stoneD:plastic", .06, seg=1)
    box((0, -1, 1.98), (1.6, .5, .16), iron, .03, seg=1)
    for s in sides2:
        cyl((s*.34, -1.12, 2.86), .13, .3, "blue:plastic" if s < 0 else "red:plastic", b=.03, n=8)
        cyl((s*.34, -1.12, 2.62), .08, .24, "stoneD:plastic", b=0, n=7)
    box((0, -.9, .9), (1.6, .14, 1.3), "snow:plastic", .05, seg=1)
    lathe([(.42, 3.85), (.5, 4.05), (.98, 4.3), (1.02, 4.45), (.93, 4.55), (.93, 4.95), (1.02, 5.05), (.93, 5.15), (.93, 5.5), (1.02, 5.62), (.93, 5.75), (.86, 6), (.5, 6.12), (0, 6.1)], "blue:ceramic", n=16)
    drift([(-.9, -.6, .7)])


def dig_mound():
    heap = S.join(S.ball((0, 0, -.6), (3.1, 2.8, 2.7)), S.ball((1.1, .5, -.4), (1.9, 1.7, 1.5)), S.ball((-1.2, -.4, -.4), (1.7, 1.9, 1.35)), k=1)
    S.sculpt(S.rough(heap, .12, .9, 5), (-3.3, -3, -.4), (3.4, 3, 2.4), "crust:sand", 620, 60)
    with at((.6, -.35, 1.5), (14, 24, 0)):
        with at((0, 0, .2), (90, 0, 0)):
            plate([(0, -1.3), (.6, -.8), (.78, .5), (.5, .7), (-.5, .7), (-.78, .5), (-.6, -.8)], .16, iron, b=.05, seg=1)
        lathe([(.18, .8), (.2, 1.5), (.13, 1.7)], iron, n=8)
        cyl((0, 0, 2.3), .14, 2.6, wood, b=0, n=8)
        sweep(curve([(0, 0, 3.5), (-.46, 0, 4), (-.46, 0, 4.4), (.46, 0, 4.4), (.46, 0, 4), (0, 0, 3.5)], 2), .12, iron, 6)
    for i in range(12):
        a = i*2.4
        r = 2.9+u(-.3, .5)
        ico((cos(a)*r, sin(a)*r*.86, .05), u(.12, .3), "crust:sand" if i % 3 else STONE, 1, .1)


def signpost():
    """Points in two directions, both of them wrong."""
    post(0, 0, 7.4, .4)
    for z, s, a in ((5.7, -1, 2), (3.5, 1, -3)):
        with at((s*.3, -.5, z), (0, a, 0), (s, 1, 1)):
            plate([(-1.9, -.72), (1.7, -.78), (2.7, 0), (1.7, .74), (-1.9, .8), (-1.7, .1)], .34, wood, rot=(90, 0, 0), b=.07, seg=1)
            for x in (-.9, .3):
                cyl((x, -.2, .1), .13, .16, iron, (90, 0, 0), .02, 7)


def luggage():
    """Everything that fell out of the plane."""
    trunk_box(-1.8, -.6, 0, 3.4, 2.7, 2.4, "moss:leather", 7)
    trunk_box(2.4, .5, 0, 3.1, 2.8, 3.5, STRIPE, -8)
    trunk_box(-.6, .5, 2.45, 3.1, 2.4, 2.2, "copper:leather", -12)
    trunk_box(.9, -1.9, 0, 2.5, 1.7, 1.9, "copper:leather", 16)
    for x, y, z, w in ((-1.8, -2.1, 1.7, .9), (.9, -2.8, 1.95, .8)):
        sweep([(x-w/2, y+.5, z), (x-w/2, y+.45, z+.35), (x+w/2, y+.45, z+.35), (x+w/2, y+.5, z)], .1, dark, 5)


SMALL = {"Saguaro": saguaro, "SaguaroSmall": lambda: saguaro(True), "PricklyPear": pads, "BarrelCactus": barrel_cactus, "DesertRock": rock, "DesertSlab": slab,
         "Hoodoo": balanced, "RockArch": arch_rock, "DeadTree": dead_tree, "TelegraphPole": telegraph, "RuinColumn": old_column, "RuinColumnLow": lambda: old_column(True),
         "RuinStairs": ruin_stairs, "RuinWall": ruin_wall, "DesertWell": stone_well, "MarketStallDesert": stall_red, "MarketStallBlue": stall_blue, "WoodCart": hand_cart,
         "SandOffice": cubicle, "SandCooler": water_cooler, "DigMound": dig_mound, "DesertSign": signpost, "LuggagePile": luggage}

if __name__ == "__main__":
    import kit
    kit.shade = soft_shade
    kit.run(SMALL)

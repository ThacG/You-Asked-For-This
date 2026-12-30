"""What stands and lies around on the beach, built after assets/previews/Concept_Beach_Models2.png."""
import os
import sys

sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [here, os.path.join(here, "../boss_desk")]
from beach_big import *

WETROCK = "greyrockD:cliff"


def parasol(x, y, R, top, lean=(0, 0), drop=1.9, n=10):
    """A striped umbrella with a scalloped edge."""
    base, tip = Vector((x, y, -.3)), Vector((x+lean[0], y+lean[1], top))
    sweep([base, tip+Vector((0, 0, .5))], .24, "woodM:beam", 8)
    way = (tip-base).normalized()
    rot = tuple(degrees(a) for a in Vector((0, 0, 1)).rotation_difference(way).to_euler())
    with at(tip, rot):
        ico((0, 0, .55), .3, "woodM:beam", 1)
        spot = lambda r, a: (R*r*cos(a), R*r*sin(a), .15-drop*r**1.75)
        for i in range(n):
            m = "hullred:canvas" if i % 2 else "cream:canvas"
            a0, a1 = 2*pi*i/n, 2*pi*(i+1)/n
            rows = []
            for r in (.03, .35, .68, 1):
                row = []
                for k in range(4):
                    a = a0+(a1-a0)*k/3
                    px, py, pz = spot(r*(1-.035*sin(pi*k/3)*r), a)
                    row.append((px, py, pz-.16*sin(pi*k/3)*r*0+.1*sin(pi*k/3)*r))
                rows.append(row)
            both(rows, m, 60, .03)
            edge = rows[-1]
            both([edge, [(px*1.012, py*1.012, pz-.42-.2*sin(pi*k/3)) for k, (px, py, pz) in enumerate(edge)]], m, 60, .03)
            sweep([(0, 0, -.1), tuple(Vector(spot(.5, a0))-Vector((0, 0, .1))), tuple(Vector(spot(.97, a0))-Vector((0, 0, .06)))], .06, "woodD:beam", 4)


def deck_chair(x, y, turn, m):
    with at((x, y, 0), (0, 0, turn)):
        for s in sides2:
            q = [(-1, -.8), (1, -.8), (1, .8), (-1, .8)]
            sweep([(s*1.25, -2.4, .15), (s*1.25, 2, 4.5)], .17, "woodM:beam", section=q, angle=30)
            sweep([(s*1.45, 1.9, .1), (s*1.45, -1.4, 2.5)], .17, "woodM:beam", section=q, angle=30)
            sweep([(s*1.45, -1.9, 2.6), (s*1.45, 1.3, 2.9)], .15, "woodL:beam", section=[(-1.5, -.7), (1.5, -.7), (1.5, .7), (-1.5, .7)], angle=30)
            sweep([(s*1.45, -2, .15), (s*1.45, 2.1, .2)], .15, "woodM:beam", section=q, angle=30)
        for y_, z in ((-2.3, .3), (1.95, 4.4), (1.9, .2), (-1.4, 2.4)):
            sweep([(-1.5, y_, z), (1.5, y_, z)], .15, "woodM:beam", 6)
        line = [(-1.5, 2.35), (-1.05, 1.65), (-.3, 1.3), (.5, 1.75), (1.2, 2.95), (1.92, 4.4)]
        for i in range(7):
            a, b = -1.05+i*.3, -1.05+(i+1)*.3
            both([[(a, y_, z), (b, y_, z)] for y_, z in line], m if i % 2 == 0 else "cream:canvas", 60, .03)


def office():
    """His status says he is on a call."""
    rnd.seed(3)
    parasol(-2.4, 2.4, 6, 10.2, (.5, -.8), 2.1)
    for (x, y, w, turn, h) in ((-.6, 3.6, 9.4, 0, 4.6), (-5.4, .8, 5.6, 86, 4.4)):
        with at((x, y, 0), (-3 if turn == 0 else 0, 0, turn)):
            box((0, 0, h/2), (w, .36, h+.6), "tan:cloth", .05, seg=1)
            plank(0, 0, h+.32, w+.1, .5, .22, "stone:paint", .04)
            for s in sides2:
                plank(s*w/2, 0, h/2, .3, .5, h+.8, "stone:paint", .05)
    for x, z, m in ((-4, 3.7, "noteY"), (-2.9, 3.9, "noteY"), (1.7, 3.8, "noteY"), (2.6, 4, "noteY"), (3.3, 3.6, "noteP")):
        plank(x, 3.28, z, .74, .06, .74, m+":paper", 0, (0, u(-9, 9), 0))
    # Desk with drawers
    plank(-.9, 1.6, 2.9, 7.6, 3, .32, "woodL:wood", .08)
    for x, n in ((-3.8, 2), (1.8, 2)):
        plank(x, 1.7, 1.3, 1.7, 2.5, 3, "woodM:wood", .06)
        for i in range(n):
            plank(x, .4, .75+i*1.25, 1.5, .16, 1.1, "woodL:wood", .05)
            plank(x, .26, .85+i*1.25, .6, .14, .14, iron)
    plank(-1, 2.9, 1.9, 5, .2, 1.6, "woodM:wood", .04)
    with at((-1.1, 2.1, 3.06)):
        plank(0, .1, .12, 1.3, .9, .16, "gunmetal:plastic", .05)
        plank(0, .3, .5, .3, .2, .8, "gunmetal:plastic")
        rbox((0, .22, .72), (2.9, .3, 1.9), "gunmetal:plastic", .1, .05, seg=2, bseg=1)
        plank(0, .05, 1.7, 2.6, .06, 1.55, "screen:ceramic")
        box((0, -1.2, .1), (2, .72, .14), "ceramic:plastic", .04, seg=1)
        for i in range(4):
            plank(0, -1.42+i*.15, .19, 1.8, .11, .06, "stone:plastic")
        ico((1.5, -1.1, .12), (.2, .3, .12), "ceramic:plastic", 1)
    lathe([(.26, 0), (.34, .06), (.35, .8), (.3, .8), (.28, .1), (0, .1)], "cream:ceramic", (1.1, 1.3, 3.06), n=11)
    torus((1.5, 1.3, 3.48), .2, .05, "cream:ceramic", (90, 0, 0), n=8, k=4)
    for x, y, m in ((2.2, 2, "gunmetal"), (-3.9, 2, "trunk")):
        lathe([(.3, 0), (.34, .9), (.28, .9), (0, .7)], m+":plastic", (x, y, 3.06), n=9)
        for i in range(4):
            cyl((x+u(-.14, .14), y+u(-.14, .14), 4), .05, 1, ("yellow", "hullred", "marine", "teal")[i]+":wood", (u(-12, 12), u(-12, 12), 0), 0, 5)
    # Filing cabinet with a plant that has taken over
    box((4.4, 2.5, 3), (2.6, 2.6, 6.4), "stone:paint", .1, (0, 1.5, 0), seg=1)
    for i in range(3):
        box((4.4+i*.05, 1.14, 1.35+i*1.85), (2.2, .16, 1.6), "stone:paint", .06, (0, 1.5, 0), seg=1)
        plank(4.4+i*.05, .98, 1.6+i*1.85, .9, .2, .2, iron, .03)
        plank(4.4+i*.05, 1, 2+i*1.85, .7, .1, .34, "cream:paper")
    lathe([(.7, 0), (1, 1.1), (1.15, 1.1), (1.15, 1.45), (.95, 1.45), (0, 1.3)], ["brick:ceramic"]*4+["soil:soil"], (4.5, 2.5, 6.25), n=13)
    broad(4.5, 2.5, 7.5, 17, 2, .34, up=1.4)
    for a, n in ((-60, 7), (-20, 5), (-100, 4)):
        c, s = cos(rad(a)), sin(rad(a))
        pts = [(4.5+c*(1.1+.7*min(1, t*2)), 2.5+s*(1.1+.7*min(1, t*2)), 7.6-t*n*.9) for t in np.linspace(0, 1, 5)]
        sweep(pts, .06, "leafA:leaf", 4)
        for i in range(n*2):
            t = (i+.5)/(n*2)
            p = [np.interp(t, np.linspace(0, 1, 5), [q[k] for q in pts]) for k in range(3)]
            with at(p, (0, 0, a+(60 if i % 2 else -60))):
                both([[(0, -.05, 0), (0, .05, 0)], [(.35, -.3, -.12), (.35, .3, -.12)], [(.75, -.03, -.45), (.75, .03, -.45)]], FROND if i % 3 else "leafA:leaf", 60, .01)
    chair(-2.7, -1.6, 150)
    mound(-5, -1.4, 4.6, 5, .9, seed=2), mound(4, -1.8, 6.4, 3.6, .9, seed=5), mound(0, 1, 13, 9, .5, seed=8), mound(5.6, 2.8, 3.4, 5, 1, seed=3)
    # The sign from the picture of the whole place
    with at((-6.2, -3.4, 0), (0, 0, -8)):
        for x in (-1.1, 1.1):
            plank(x, .1, 1.5, .3, .3, 3.6, "woodM:beam", .05, (0, x*2, 0))
        plank(0, -.12, 2.7, 3.6, .24, 1.9, "woodL:planks", .06)
        text("OUT OF", (0, -.26, 3.1), .72, "woodD:paint", depth=.03), text("OFFICE", (0, -.26, 2.35), .72, "woodD:paint", depth=.03)


def chair(x, y, turn):
    with at((x, y, 0), (0, 0, turn)):
        for i in range(5):
            a = i*72+18
            sweep([(0, 0, .75), (1.15*cos(rad(a)), 1.15*sin(rad(a)), .45)], [.17, .11], "ink:plastic", 6)
            ico((1.2*cos(rad(a)), 1.2*sin(rad(a)), .22), .22, "ink:rubber", 1)
        cyl((0, 0, 1.3), .16, 1.3, iron, b=0, n=8)
        rbox((0, 0, 2.1), (2, 2, .5), "charcoal:cloth", .5, .16, bseg=1)
        rbox((0, 1, 2.7), (1.9, .42, 2.5), "charcoal:cloth", .4, .15, (-7, 0, 0), bseg=1)
        plank(0, 1.05, 2.5, .3, .2, 1, iron)
        for s in sides2:
            sweep([(s*.8, .2, 2.1), (s*1.15, .2, 2.4), (s*1.15, .2, 3.1), (s*1.15, -.8, 3.1)], .12, "ink:plastic", 5)


def palm_foot(x, y, seed):
    mound(x, y, 7, 6, .5, seed=seed)
    hewn((x+.9, y-1.8, .6), (2.1, 1.6, 1.7), "greyrock:cliff", 110, 26, 4, .1, .8, chips=1)
    hewn((x-.9, y-2, .3), (1.1, .9, .9), "greyrock:cliff", 50, 18, 3, .1, .8, chips=0)
    for dx, dy, n in ((-2.2, -.4, 12), (2.4, -.3, 14)):
        for i in range(n):
            with at((x+dx, y+dy, 0), (0, 0, i*137.5)):
                l = u(1.5, 2.4)
                both([[(0, -.1, 0), (0, .1, 0)], [(l*.35, -.16, l*.75), (l*.35, .16, l*.75)], [(l*.95, -.02, l*u(.6, .95)), (l*.95, .02, l*.8)]], (FROND, FRONDD)[i % 2], 60, .015)


def palm_tall():
    """Leans towards the water, like everybody at half past four."""
    rnd.seed(5)
    palm([(-3.6, 0, -.4), (-3.2, 0, 5), (-1.6, 0, 11), (1.6, 0, 16.4)], 1.32, .74, 14, 13, 8.4, 2.5, 4, 20)
    palm_foot(-3.2, 0, 2)


def palm_twin():
    rnd.seed(8)
    palm([(1.2, .5, -.4), (.2, .5, 4.4), (-2, .4, 9), (-4.8, .3, 12.4)], 1.2, .7, 11, 11, 7, 2.2, 3, 5)
    palm([(-1.2, -.5, -.4), (.2, -.5, 4.6), (2.6, -.4, 9.4), (5.4, -.3, 13.4)], 1.2, .7, 11, 11, 7, 2.2, 3, 60)
    palm_foot(0, -.4, 6)


def lounge():
    """Reserved with a towel since six in the morning."""
    rnd.seed(4)
    parasol(0, .8, 6.2, 9.4, (.2, 0), 2)
    deck_chair(-4.3, -.6, 24, "hullred:canvas"), deck_chair(4.3, -.6, -24, "marine:canvas")
    lathe([(0, 2.7), (1.35, 2.7), (1.45, 2.85), (1.45, 3), (1.35, 3.1), (0, 3.1)], "woodL:wood", (0, -.8, 0), n=16)
    for a in range(30, 390, 120):
        c, s = cos(rad(a)), sin(rad(a))
        sweep([(1.35*c, -.8+1.35*s, -.1), (.55*c, -.8+.55*s, 2.75)], .19, "woodM:beam", 6)
        sweep([(1*c, -.8+1*s, 1.1), (1*cos(rad(a+120)), -.8+1*sin(rad(a+120)), 1.1)], .1, "woodM:beam", 4)
    lathe([(.3, 3.1), (.42, 4.1), (.36, 4.1), (.35, 3.95), (0, 3.95)], ["orange:ceramic", "cream:ceramic", "cream:ceramic", "yellow:food"], (-.1, -.9, 0), n=11)
    cyl((.05, -.9, 4.4), .05, 1.2, "hullred:plastic", (0, 16, 0), 0, 5)
    cyl((-.42, -.9, 4.2), .3, .08, "yellow:food", (90, 20, 0), .02, 9)


def net():
    """The score has been nil to nil since spring."""
    rnd.seed(1)
    W, H, LO, HI = 10, 9.2, 4.3, 8.1
    for s in sides2:
        post(s*W, 0, H, .56, (0, 0), "woodM:beam")
        lathe([(.62, H-.1), (.5, H+.15), (0, H+.2)], "woodL:beam", (s*W, 0, 0), n=10)
        for z in (LO, HI):
            torus((s*W, 0, z), .64, .2, "marine:canvas", n=10, k=5)
            sweep([(s*(W-.5), 0, z), (s*(W-1), 0, z+(.05 if z == HI else -.05))], .1, "marine:canvas", 5)
        plank(s*(W-1.02), 0, (LO+HI)/2, .22, .16, HI-LO+.1, "marine:canvas", .04)
    sag = lambda x: .5*(1-(x/9)**2)
    for k in range(7):
        z = LO+(HI-LO)*k/6
        sweep([(x, .05*sin(x), z-sag(x)*(1 if k else 1.15)) for x in np.linspace(-9, 9, 11)], .16 if k in (0, 6) else .055, "cream:canvas" if k in (0, 6) else "tan:canvas", 6 if k in (0, 6) else 4)
    for i in range(23):
        x = -8.5+i*17/22
        sweep([(x, 0, LO-sag(x)*1.15), (x, .03, (LO+HI)/2-sag(x)), (x, 0, HI-sag(x))], .055, "tan:canvas", 4)
    # The ball is still there
    with at((3.4, -2.2, 1.05), (20, 30, 0)):
        ball((0, 0, 0), 1.05, "cream:plastic", n=16)
        for r in ((0, 0, 0), (90, 0, 0), (0, 90, 0)):
            torus((0, 0, 0), 1.03, .07, "marine:plastic", r, n=18, k=4)
        torus((0, 0, .55), .88, .06, "yellow:plastic", n=16, k=4)
    for s in sides2:
        mound(s*W, 0, 4, 3, .5, seed=int(s*2+4))


def boards():
    """Take one. The sea is coming."""
    rnd.seed(2)
    leaning_board(-3, .3, .1, 8.6, 2.9, "teal:plastic", "cream:plastic", 5, 6, "wave", -4)
    leaning_board(.1, -.3, .1, 9.8, 3.1, "orange:plastic", "cream:plastic", 5, 0, "flower", 1)
    leaning_board(3.1, .2, .1, 8.2, 2.8, "marine:plastic", "cream:plastic", 5, -6, "wave", 4, -1)
    mound(0, 0, 11, 6, 1.1, seed=4, tris=300)
    for x, y, r in ((-4.4, -1.6, .4), (3.7, -1.9, .5), (1.4, -2.4, .3)):
        ico((x, y, r*.6), (r, r*.8, r*.6), "greyrock:stone", 1, .1)


def kelp(line, m="kelp:leaf", w=.6, fine=3):
    """Seaweed that hangs over the stone: a stalk with fat drops lying close to it."""
    P = curve(line, fine)
    sweep(P, .13, m, 3)
    for i, p in enumerate(P[:-1]):
        a = (Vector(P[i+1])-Vector(p)).normalized()
        side = a.cross(Vector((0, 0, 1)))
        side = side.normalized() if side.length > .3 else Vector((1, 0, 0))
        for s in sides2:
            way = (a+side*s*u(.45, .75)).normalized()
            q, long = Vector(p)+a*(.2*s), w*u(1.7, 2.3)
            sweep([tuple(q+way*long*t+Vector((0, 0, .16*sin(pi*t)))) for t in (0, .4, .75, 1)], [.07, w*.34, w*.5, .1], rnd.choice((m, m, "kelpL:leaf")), 4)


def snail(x, y, z, r, turn=0):
    with at((x, y, z), (70, 0, turn), r):
        ico((0, 0, 0), (1, .92, .78), "shell:ceramic", 2)
        sweep([(cos(t)*(.92-.1*t), sin(t)*(.88-.1*t), .3+.1*t) for t in np.linspace(0, 7.4, 20)], [.26-.03*t for t in np.linspace(0, 7.4, 20)], "bone:ceramic", 5)


def on_stone(shape, x, y, top=12):
    hit = S.touch(shape, (x, y, top), (0, 0, -1), top)
    return hit[2] if hit else 0


def weed_rock():
    rnd.seed(6)
    parts = [S.boulder((-.8, .2, 2.2), (10, 8, 8.4), 12, .4, .5, (0, 0, 8)), S.boulder((3.9, -.4, 1.1), (5.6, 6, 5.6), 10, .35, .5, (0, 6, -10)), S.boulder((-4.6, -1.2, 1), (4.6, 5, 5), 10, .35, .5), S.boulder((1.6, -3, .5), (4.4, 3, 3), 9, .3, .5)]
    shape = S.rough(S.join(*parts, k=.3), .16, 2.4, 3)
    S.sculpt(shape, (-7.4, -5.6, -.4), (7.4, 5.2, 7.4), WETROCK, 1900, 110, tone=lambda m: "greyrock:cliff" if sin(m[0]*1.7+m[2])*sin(m[1]*1.9+1) > .55 else None)
    drape = lambda pts: [(x, y, max(.15, on_stone(shape, x, y)+.1)) for x, y in pts]
    for pts in (((.6, 1.4), (-1.6, .2), (-3.4, -1.2), (-4.8, -2.8), (-5.2, -4)), ((.2, .6), (-1.9, -.8), (-3.4, -2.6), (-3.9, -4)), ((-.6, 1.6), (-3.2, .8), (-5.4, -.4), (-6.7, -1.6)), ((-1.2, .6), (-4, -.4), (-5.6, -2)),
                ((1.2, 1.2), (3.2, .2), (4.6, -1.4), (5.6, -2.9)), ((.8, .4), (2.8, -1), (3.6, -2.9)), ((1.4, 2), (4, 1.4), (6, .2))):
        kelp(drape(pts))
    for x, y, r in ((2.4, -4.3, 1), (3.7, -4.1, .75), (1, -4.5, .62), (3, -4.9, .5), (5.8, -2.9, .7), (6.2, -1.9, .55), (4.6, -4, .5)):
        snail(x, y, r*.8+(.9 if x > 5 else .1), r, u(-40, 40))


def tide_pool():
    """Everything in here has a better view than the office."""
    rnd.seed(7)
    shapes = []
    for i in range(13):
        a = 360*i/13+u(-6, 6)
        r = u(.92, 1.06)
        w, h = u(3, 4.4), u(2, 3.6)*(1.25 if 40 < a < 140 else .8)
        x, y = 6.5*r*cos(rad(a)), 5.1*r*sin(rad(a))
        shapes.append(S.boulder((x, y, h*.28), (w, w*.86, h), 9, .28, .55, (0, 0, a)))
    shape = S.rough(S.join(*shapes, k=.25), .12, 1.8, 5)
    S.sculpt(shape, (-9, -7.6, -.4), (9, 7.6, 4), WETROCK, 2300, 140, tone=lambda m: "greyrock:cliff" if sin(m[0]*1.9+m[1])*sin(m[1]*1.7+1+m[2]) > .5 else None)
    plate([(6.6*cos(t), 5.2*sin(t)) for t in np.linspace(0, 2*pi, 25)[:-1]], .55, "lagoon:ceramic", b=0)
    for x, y, r, a in ((-1.2, .6, 1.25, 10), (2.4, -1.4, .95, 40)):
        starfish(x, y, .72, r, (0, 0, a))
    for i in range(16):
        a, r = u(0, 360), u(1, 4.4)
        ico((r*cos(rad(a))*1.1, r*sin(rad(a))*.85, .55), (u(.25, .6), u(.2, .5), .16), rnd.choice(("greyrock:stone", "searock:stone", "greyrockD:stone")), 1, .1)
    for a, spread in ((150, 3), (205, 2.4), (330, 3), (75, 3), (265, 2.6)):
        x, y = 6.4*cos(rad(a)), 5*sin(rad(a))
        way = Vector((-sin(rad(a)), cos(rad(a)), 0))
        for k in range(2):
            pts = [(x*(.86+.09*t+.1*k)+way.x*spread*(t/3-.5), y*(.86+.09*t+.1*k)+way.y*spread*(t/3-.5)) for t in range(4)]
            kelp([(px, py, max(.62, on_stone(shape, px, py, 6)+.1)) for px, py in pts], w=.5, fine=2)
    for x, y, r in ((5.6, -4.6, .5), (6.3, -4.2, .4), (-7.4, -2.8, .5)):
        snail(x, y, on_stone(shape, x, y, 6)+r*.6, r)


def driftwood():
    rnd.seed(3)
    m, ends = "driftw:oldbark", "bone:wood"
    S.sculpt(S.rough(S.join(S.limb([(-6.6, -.6, .9), (-3, -.2, 1.5), (1, 0, 2), (4.4, .4, 3.2), (7, .5, 4.6)], [1.05, 1.15, 1.2, .95, .72], 9, .2, .8), S.limb([(1.8, 0, 2.2), (4, -.8, 2.2), (6.6, -1.6, 2.1)], [.9, .72, .56], 7, .2, .9),
                            S.limb([(-3.6, -.1, 1.6), (-4.2, .3, 3.2), (-4.6, .4, 4.3)], [.75, .55, .42], 6, .18, 1), S.limb([(3, .2, 2.7), (3.9, .9, 4.4), (4.7, 1.3, 6)], [.8, .6, .48], 7, .18, 1), S.limb([(-6.4, .9, .5), (-1, .9, .9), (2.4, .7, 1.2)], [.55, .75, .5], 6, .2, .8), k=.35), .05, 1.4, 2),
             (-7.8, -2.6, -.4), (7.8, 2.4, 6.8), m, 2600, 150)
    for p, way, r in (((7.02, .5, 4.62), (0, 60, 5), .62), ((6.7, -1.62, 2.1), (0, 90, -14), .48), ((-4.62, .4, 4.36), (0, -14, 0), .36), ((4.74, 1.32, 6.08), (-14, 24, 0), .42), ((-6.75, -.62, .88), (0, -96, 0), .85)):
        with at(p, way):
            lathe([(r, -.1), (r*.94, .06), (r*.6, .1), (r*.55, .04), (r*.3, .08), (0, .06)], ends, n=11)
    with at((1.2, -1.12, 2.1), (90, 0, 0)):
        lathe([(.5, -.1), (.42, .2), (.26, .2), (.2, .02), (0, .02)], [m, m, "woodD:beam", "woodD:beam"], n=10)
    mound(-3, 0, 8, 4, .5, seed=2)


def rowboat():
    """The paddles are from another boat."""
    rnd.seed(12)
    L, n = 12.6, 6
    def form(t):                    # t 0 stern, 1 bow
        w = 2.75*min(1, (.62+t*1.35))*(1 if t < .45 else (1-((t-.45)/.55)**2.1)**.8 if t < 1 else 0)
        return max(.06, w), .25+1.1*max(0, (t-.62)/.38)**2, 3.1+1.5*max(0, (t-.3)/.7)**1.8+.3*(1-t)
    def skin(t, f, s, inset=0):
        w, k, top = form(t)
        return Vector((-L/2+L*t, s*max(.02, w*sin(min(1, f*1.16+.18)*pi/2)**.7-inset), k+(top-k)*f+inset*(1-f)))
    ts = np.linspace(0, 1, 11)
    with at((0, 0, .1), (8, -3, 0)):
        for s in sides2:
            for j in range(n):
                f0, f1 = j/n, (j+1)/n
                rows = []
                for t in ts:
                    a, b = skin(t, f0, s), skin(t, f1, s)
                    o = Vector((0, s, -.4)).normalized()
                    rows.append([a+o*.1, b+o*.02, b-o*.2, a-o*.2])
                loft(rows, "marine:paintwood" if j in (3, 5) else "cream:paintwood" if j in (2, 4) else "woodM:paintwood", 34)
            sweep([skin(t, 1.03, s, -.1) for t in ts], .24, "hullred:paintwood", section=[(-1, -.7), (1, -.7), (1, .7), (-1, .7)], angle=30)
            sweep([skin(t, .52, s, -.12) for t in ts[:-1]], .13, "marine:paintwood", section=[(-1, -.7), (1, -.7), (1, .7), (-1, .7)], angle=30)
            for t in (.2, .42, .64, .8):
                sweep([skin(t, f, s, .3) for f in (.04, .3, .6, .95)], .14, "woodM:beam", 4)
        w, k, top = form(0)
        plate([(-w*.55, k), (w*.55, k), (w, top-.5), (w, top+.25), (-w, top+.25), (-w, top-.5)], .34, "hullred:paintwood", (-L/2-.2, 0, 0), (90, 0, 90), .06, seg=1)
        sweep([(L/2+.1, 0, 4.9), (L/2+.05, 0, 3.4), (L/2-.7, 0, 1.6), (L/2-3, 0, .3), (-L/2, 0, .1)], .26, "woodD:beam", section=[(-1, -.8), (1, -.8), (1, .8), (-1, .8)], angle=30)
        for i in range(5):
            plank(-1.4+0*i, -1.2+i*.6, .72, 8.4, .56, .16, "woodM:planks", 0)
        for t in (.16, .45, .72):
            w = form(t)[0]
            plank(-L/2+L*t, 0, 2.5+.4*(t > .6), 1.4, w*1.9, .26, "woodL:planks", .06)
        torus((L/2+.35, 0, 3.6), .42, .11, iron, (90, 0, 0), n=12, k=5)
    for i, (x, a) in enumerate(((-.8, 30), (.7, 24))):
        with at((x, -3.3, .1), (-20, a, 0)):
            sweep([(0, 0, 1.6), (0, 0, 8)], [.17, .14], "woodL:beam", 7)
            plate([(-.18, 2.4), (-.5, 1.6), (-.55, .1), (0, -.3), (.55, .1), (.5, 1.6), (.18, 2.4)], .18, "woodL:paintwood", (0, .09, 0), (90, 0, 0), .05, seg=1)
            plate([(-.56, .85), (-.57, .1), (0, -.32), (.57, .1), (.56, .85)], .24, "marine:paintwood", (0, .12, 0), (90, 0, 0), .05, seg=1)
            cyl((0, 0, 8), .24, .9, "woodL:beam", b=.05, n=8)
    mound(-2, .4, 9, 4.6, .6, seed=3), mound(3.6, 1, 6, 4, .5, seed=6)


def fishing():
    rnd.seed(5)
    trunk_box(-2.6, -.6, 0, 3.9, 2.8, 2.3, "glazeL:leather", 2)
    trunk_box(-2.7, -.5, 2.3, 2.5, 2, 1.4, "yellow:leather", -4)
    crate(2.4, .5, 0, 3.4, 4)
    with at((0, 0, 0)):
        cage(.7, .8, 3.45, 5.4, 3, 2.9, 3)
        plank(-.9, 1, 1.7, 2.8, 2.6, 3.4, "woodM:planks", .08)
    with at((.6, -1.9, 1.45)):
        ico((0, 0, 0), 1.35, "teal:ceramic", 3)
        for a in range(0, 180, 36):
            torus((0, 0, 0), 1.4, .08, rope, (90, 0, a), n=14, k=4)
        torus((0, 0, 0), 1.4, .08, rope, n=14, k=4)
        for z in (.75, -.75):
            torus((0, 0, z), 1.18, .07, rope, n=12, k=4)
        for a in range(0, 360, 60):
            sweep([(.75*cos(rad(a)), .75*sin(rad(a)), 1.15), (.1*cos(rad(a)), .1*sin(rad(a)), 2.9)], .07, rope, 4)
        sweep([(0, 0, 2.8), (.1, .5, 4)], .1, rope, 5)
        torus((0, 0, 2.7), .2, .1, rope, n=8, k=4)
    sweep(curve([(2.4, -1.6, .15), (3.4, -2.3, .15), (4.3, -1.6, .15), (3.4, -1.2, .2), (2.8, -1.9, .3), (3.8, -2.1, .3)], 4), .14, rope, 6)


def sand_bucket():
    rnd.seed(2)
    bucket(-.9, 0, .3, 1.35, 2.9)
    spade(1.5, .2, .5, 5, (-10, 14, -14))
    mound(0, 0, 7, 5, 1, seed=3, tris=300)
    for x, y in ((-2.2, -1.5), (.5, -1.9), (2.4, -1.2), (1, -1.6)):
        ico((x, y, .3), (.22, .17, .13), "greyrock:stone", 1)


def tiki_flame():
    rnd.seed(2)
    torch(0, 0, 7.4, .42)


def cool_box():
    """Drinks for all, once somebody opens a contract in here."""
    rnd.seed(3)
    with at((.9, .3, 0), (0, 0, 6)):
        rbox((0, 0, 0), (4.6, 3.4, 2.6), "hullred:plastic", .4, .16, bseg=1)
        for z, h in ((2.45, .8),):
            for x, y, w, d in ((0, -1.62, 4.9, .42), (0, 1.62, 4.9, .42), (-2.24, 0, .42, 3.6), (2.24, 0, .42, 3.6)):
                box((x, y, z+h/2), (w, d, h), "ceramic:plastic", .1, seg=1)
        box((0, 0, 2.7), (4.3, 3, .3), "glazeL:ceramic", 0)
        for i in range(22):
            box((u(-1.9, 1.9), u(-1.2, 1.2), 3+u(-.05, .15)), (.62, .6, .5), rnd.choice(("noteB:ceramic", "snow:ceramic")), .08, (u(0, 90), u(0, 90), u(0, 90)), seg=1)
        for x, y, m, a in ((-1.3, .2, "green", -8), (.2, -.2, "orange", 3), (1.4, .3, "hullred", 12)):
            with at((x, y, 2.6), (0, a, 0)):
                lathe([(.42, 0), (.42, 1.2), (.17, 1.75), (.15, 2.2), (.2, 2.22), (.2, 2.4), (0, 2.42)], [m+":ceramic"]*4+["cream:metal"]*2, n=11)
        for s in sides2:
            sweep([(s*2.4, -1, 2.1), (s*2.66, -1, 2), (s*2.66, -.6, 1.3), (s*2.66, .6, 1.3), (s*2.66, 1, 2), (s*2.4, 1, 2.1)], .1, "steel:metal", 6)
        plank(0, -1.74, 2.6, 1, .16, .6, "steel:metal", .04)
    with at((-2.2, -1.5, 0), (0, 0, -12)):       # towel, folded with care
        n = 11
        for i in range(n):
            a, b = -1.7+3.4*i/n, -1.7+3.4*(i+1)/n
            m = "marine:cloth" if (i//2) % 2 else "ceramic:cloth"
            sec = [(-1.1, .05), (.9, .05), (1.12, .3), (1.16, .62), (.95, .9), (-.9, .98), (-1.12, .74), (-1.05, .56), (-.6, .5), (-1.05, .44)]
            loft([[(x, y, z) for y, z in sec] for x in (a, b)], m, 60)


def dune_grass():
    rnd.seed(4)
    n = 84
    for i in range(n):                                             # a fountain, the outer blades hang over
        out = ((i+.5)/n)**.62
        a, tall, far, w = i*137.5+u(-16, 16), u(3.7, 5)*(1-.5*out**2.2), (.5+3.1*out)*u(.8, 1.15), u(.07, .1)
        with at((.75*out*cos(rad(a)), .6*out*sin(rad(a)), 0), (0, 0, a)):
            both([[(far*x, -w*k, tall*z), (far*x, w*k, tall*z)] for x, z, k in ((0, 0, .8), (.16, .46, 1.2), (.44, .84, 1), (.76, .97-.12*out, .7), (1.08, .93-.42*out, .05))], ("sedge:hay", "meadow:hay", "sedge:hay", "frond:hay", "yellow:hay")[i % 5], 60, .008)
    mound(0, 0, 5, 4.6, .5, seed=2, tris=120)
    for x, y in ((1.5, -1.3), (-1.4, -1.4)):
        ico((x, y, .18), (.3, .24, .18), "greyrock:stone", 1)


def life_ring():
    rnd.seed(4)
    post(0, .1, 7.4, .56, (0, 0), "woodM:beam")
    lathe([(.6, 7.2), (.5, 7.55), (0, 7.6)], "woodL:beam", (0, .1, 0), n=9)
    torus((0, .1, 6.9), .6, .14, iron, n=9, k=5)
    buoy_ring(0, -.75, 4.5, 1.62, .5)
    sweep([(-.5, -.5, 6.2), (0, -.6, 6.95), (.5, -.5, 6.2)], .1, rope, 5)
    mound(0, 0, 3.4, 3, .4, seed=3, tris=70)


def shells():
    rnd.seed(3)
    with at((-.3, .4, .15), (62, 0, 0)):
        for i in range(11):
            a = 14+i*15.2
            sweep([(0, -.05, .05), (.6*cos(rad(a)), .62*sin(rad(a)), .3), (1.15*cos(rad(a)), 1.4*sin(rad(a)), .06)], [.07, .2, .27], "shell:ceramic" if i % 2 else "coral2:ceramic", 6)
        plate([(.2, 0), *[(1.12*cos(rad(a)), 1.36*sin(rad(a))) for a in range(12, 171, 16)], (-.2, 0)], .1, "shell:ceramic", (0, 0, -.02), b=0)
        plate([(-.45, -.25), (.45, -.25), (.3, .2), (-.3, .2)], .22, "shell:ceramic", b=.05, seg=1)
    snail(1.3, .2, .6, .72, 20)
    starfish(.7, -1, .22, .95, (6, 0, 12))
    for x, y, r, m in ((-1.4, -.6, .5, "gunmetal:ceramic"), (-.6, -1, .32, "searock:stone"), (-1.7, .1, .34, "greyrock:stone"), (1.8, -.5, .36, "searock:stone"), (1.9, .5, .26, "greyrock:stone"), (-.1, -1.4, .2, "bone:stone")):
        ico((x, y, r*.5), (r*1.15, r*.8, r*.62), m, 1, .08)


def sea_cliff(seed, steps):
    """Broad steps of jointed rock, each with one lawn that hangs over its edge. A step is (height, columns)."""
    rnd.seed(seed)
    parts, lawns, n = [], [], 0
    for h, columns in steps:
        level = [h*f+u(-.3, .3) for f in ((.27, .52, .76) if h > 14 else (.52,))]        # the joints run right through a step
        for x, y, w, d in columns:
            n += 1
            top = h+u(-.35, .35)
            pillar = S.boulder((x, y+(-1)**n*.75, top/2-1), (w*.97, d, top+2), 7, .55, .74, (0, 0, u(-11, 11)))
            parts.append(S.courses(pillar, [z+u(-.5, .5) for z in level], .34, .26, seed*7+n))
        if h > 7:
            green = [S.ball((x, y+.1, h-.35), (w*.6, d*.56, 1.25+u(-.1, .5)), (0, 0, u(-9, 9))) for x, y, w, d in columns]
            for x, y, w, d in columns:                                               # tongues down the front
                for _ in range(1):
                    green.append(S.ball((x+u(-.4, .4)*w, y-d*.46, h-.4), (u(1, 1.9), .6, u(.7, 1.2))))
            lawns.append((S.rough(S.join(*green, k=.9), .1, 1.6, seed+n), h, columns))
    S.sculpt(S.rough(S.join(*parts, k=.05), .1, 3, seed), (-25, -10.6, -.6), (25, 8.6, 27), "searock:cliff", 3560, 230, tone=lambda m: "greyrock:cliff" if m[2] < 1.2 else None)
    for lawn, h, columns in lawns:
        lo, hi = min(c[0]-c[2] for c in columns), max(c[0]+c[2] for c in columns)
        front, back = min(c[1]-c[3] for c in columns), max(c[1]+c[3] for c in columns)
        S.sculpt(lawn, (lo, front, h-3), (hi, back, h+3), "meadow:leaf", int(150+22*(hi-lo)), 110)
        for k, (x, y, w, d) in enumerate(columns):
            if k % 2 == seed % 2 or len(columns) == 1:                               # bushes in clumps
                for j in range(4):
                    r = u(.8, 1.7)*(1 if h > 14 else .8)
                    ico((x+u(-.3, .3)*w, y+u(-.2, .2)*d, h+.7+r*.35), (r*1.2, r, r*.9), rnd.choice(("leafA:foliage", "moss:foliage", "meadow:foliage")), 1, .22, 1.6, seed=int(r*99)+j)
            else:
                tuft(x+u(-.3, .3)*w, y-d*.3, 1.8, 9, 1.1, z=h+.5)
    for i in range(15):
        x, r = -21+i*3+u(-.9, .9), u(1, 2)*(1.5 if i % 4 == 1 else 1)
        hewn((x, -9.2-u(0, 1.8), r*.4), (r*1.7, r*1.4, r*1.35), "searock:cliff" if i % 3 else "greyrock:cliff", 66, 24, 4, .08, .84, (u(-7, 7), u(-7, 7), u(0, 90)), 1)
    sand = S.join(*[S.ball((x, -7, -1.4), (8, 5.4, r), (0, 0, u(-9, 9))) for x, r in ((-17, 2.8), (-5.6, 2.5), (6, 3), (17, 2.6))], k=1.2)
    S.sculpt(S.rough(sand, .12, 2.5, seed), (-25, -12.6, -.5), (25, 0, 3), BEACH, 380, 100)


def cliff_one():
    sea_cliff(3, ((25, ((1.2, 1.6, 8, 11.4), (8.8, 1, 8.4, 12), (16.2, 1.6, 7.6, 10.6))),
                  (18.6, ((-17.6, 1.6, 7.6, 10.4), (-10.6, .6, 8, 11.6), (-3.8, -.4, 7.6, 11))),
                  (11, ((-8.6, -5.4, 6.6, 5.6), (-2.2, -6, 6.8, 5.4))),
                  (9.4, ((19.6, -3.8, 6.4, 6), (13.4, -5.2, 6.2, 5))),
                  (6, ((-20.4, -4.8, 6.6, 6), (-14.6, -6, 6, 5), (4.2, -6.4, 6.4, 4.8), (22, 1.6, 4.6, 7)))))


def cliff_two():
    sea_cliff(8, ((25.4, ((-15.4, 1.4, 8, 10.8), (-8, 1, 8, 11.8))),
                  (20, ((-.8, 1.4, 7.8, 10.8), (6.4, .6, 7.8, 11.6), (13.6, 1, 7.8, 10.8))),
                  (12.6, ((8.8, -5.4, 6.6, 5.6), (15, -5, 6.6, 5.8), (20.2, 1, 5.8, 8))),
                  (9, ((-20.6, -2.6, 6.2, 8), (-15.2, -5.4, 6.4, 5.4))),
                  (5.8, ((-8.8, -6, 6.8, 5.2), (-2.4, -6.4, 6.4, 5), (3, -6.2, 5.6, 4.8), (21.4, -4.6, 5.2, 5)))))


SMALL = {"BeachOffice": office, "PalmTall": palm_tall, "PalmTwin": palm_twin, "LoungeSet": lounge, "VolleyballNet": net, "BoardStand": boards, "SeaweedRock": weed_rock, "TidePool": tide_pool, "Driftwood": driftwood,
         "OldRowboat": rowboat, "FishingGear": fishing, "SandBucket": sand_bucket, "TikiFlame": tiki_flame, "CoolBox": cool_box, "DuneGrass": dune_grass, "LifeRing": life_ring, "ShellHeap": shells, "SeaCliffA": cliff_one, "SeaCliffB": cliff_two}

if __name__ == "__main__":
    import kit
    kit.shade = soft_shade
    kit.run(SMALL)

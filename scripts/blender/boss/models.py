"""The boss, in 15 pieces that move: a round shaggy monster who runs the company. After assets/previews/Concept_Boss_A.png.
Usage: python scripts/blender/boss/go.py. Joints and poses are in joints.py."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bosskit import *  # noqa: F403
import joints as J

FUR, FURL, FURD, SKIN = "bfur:felt", "bfurL:felt", "bfurD:felt", "bskin:felt"
VEST, VESTD, HORN = "bvest:denim", "bvestD:denim", "bhorn:satin"
BODY = S.join(S.ball((0, 0, 3.05), (2.3, 2.0, 1.9)), S.ball((0, .12, 4.4), (1.85, 1.6, 1.12)), k=.8)
HEAD = S.ball((0, .1, 6.78), (1.95, 1.75, 1.7))
MOUTH = S.ball((0, -1.35, 5.84), (1.05, 1.0, .5))
inside = lambda f, q, e=.05: float(f(np.array([q], np.float32))[0]) < e


def joint(n):
    x, h, f = J.JOINTS[n][1]
    return Vector((x, -f, h))


def tone():
    return rnd.choice((FUR, FUR, FUR, FURL))


def coat(form, rows, c=(0, 0), skip=None, lift=.1, flick=.16, free=None):
    """Rows of locks from the bottom up: (height, how many, length, width, turned by half a lock)."""
    for z, n, long, wide, off in rows:
        for i in range(n):
            a = (360*(i+.5*off)/n+rnd.uniform(-3, 3)+180) % 360-180
            if skip and skip(a, z):
                continue
            p, out = hit(form, a, z+rnd.uniform(-.05, .05), c=c)
            if p and free is not None:                                       # hangs straight down, free outwards by this much
                o = Vector((out.x, out.y, 0)).normalized()
                leaf(p-o*.08, o+Vector((0, 0, free)), Vector((0, 0, -1))+o*free, long*rnd.uniform(.94, 1.1), wide, tone(), None, .08, flick*rnd.uniform(.6, 1.3), turn=rnd.uniform(-6, 6))
            elif p:
                leaf(p, out, (0, 0, -1), long*rnd.uniform(.92, 1.12), wide*rnd.uniform(.95, 1.08), tone(), form, lift, flick*rnd.uniform(.6, 1.3), turn=rnd.uniform(-7, 7))


def body():
    S.sculpt(BODY, (-2.7, -2.4, 1), (2.7, 2.4, 6), FURD, 300, 60)
    coat(BODY, ((1.95, 11, .95, 1.15, 0), (2.5, 13, 1.3, 1.24, 1)), free=.04, flick=.12)      # the hem, like a skirt
    coat(BODY, ((3.2, 12, 1.4, 1.36, 0), (3.95, 12, 1.35, 1.3, 1), (4.7, 11, 1.25, 1.1, 0)), lift=.16, flick=.3,
         skip=lambda a, z: z > 4.15 and abs(a) > 26 or z > 4.5 and abs(a) < 12)                         # nothing grows through the cloth
    # the vest, open in front, too small for him
    n = 17
    low = lambda a: 3.98+.1*cos(rad(a*3))-.32*max(0, 1-abs(abs(a)-46)/16)
    A = [(28+304*i/(n-1)+180) % 360-180 for i in range(n)]
    wrap(BODY, [[(a, 5.12, .08) for a in A], [(a, 4.7, .15) for a in A], [(a, low(a), .24) for a in A]], VEST, .1)
    for s in (1, -1):                                                        # lapels
        v = []
        for a, z, d in ((s*27, 5.08, .26), (s*46, 5.08, .24), (s*50, 4.86, .28), (s*37, 4.72, .32)):
            p, o = hit(BODY, a, z)
            v.append(p+Vector((o.x, o.y, 0)).normalized()*d)
        quilt([[v[0], v[1]], [v[3], v[2]]], .1, VESTD)
    for a, z in ((38, 4.45), (40, 4.12)):
        p, o = hit(BODY, a, z)
        with at(tuple(p+Vector((o.x, o.y, 0)).normalized()*.33), (90, 0, a)):
            lathe([(.16, 0), (.15, .06), (.09, .09), (0, .09)], "bbutton:satin", n=10)
    p, _ = hit(BODY, 180, 4.32)                                              # the strap at the back
    box(tuple(p+Vector((0, .33, 0))), (1.5, .1, .2), VESTD, .03, seg=1)
    with at(tuple(p+Vector((0, .36, 0))), (-90, 0, 0)):
        lathe([(.17, 0), (.16, .07), (.09, .1), (0, .1)], "bbutton:satin", n=10)


def head():
    form = S.cut(HEAD, MOUTH, k=.08)
    S.sculpt(form, (-2.3, -2.1, 4.8), (2.3, 2.3, 8.8), FURD, 420, 64, tone=lambda q: "bmouth:satin" if inside(MOUTH, q, .06) else None)
    for s in (-1, 1):
        x, h, f = s*J.EYE[0], J.EYE[1], J.EYE[2]
        ball((x, -f, h), .8, "bwhite:eye", n=18)
        sweep([(x+.91*sin(rad(t)), -f-.24, h-.91*cos(rad(t))) for t in range(-96, 97, 24)], .062, "bglass:satin", 5, angle=80)      # half-moon glasses
        sweep(curve([(x+s*.9, -f-.24, h+.13), (s*2.02, -f+.1, h+.15), (s*2.16, -.7, h+.1), (s*2.1, 0, h-.05)], 2), .06, "bglass:satin", 4, angle=80)
        pts = curve([(s*1.25, .1, 7.75), (s*1.75, .05, 8.0), (s*2.12, 0, 8.4), (s*2.1, -.05, 8.86), (s*1.86, -.1, 9.26)], 3)        # horns
        k = len(pts)-1
        sweep(pts, [.5*(1-(i/k)**1.6)+.03 for i in range(k+1)], HORN, 9, angle=80)
    sweep([(-.1, -1.92, 6.95), (0, -1.96, 7.01), (.1, -1.92, 6.95)], .06, "bglass:satin", 5)
    for k in range(4):                                                       # small blunt teeth, seen only when he shouts
        x = (k-1.5)*.27
        box((x, -1.5+abs(x)*.16, 6.1), (.24, .14, .24), "bwhite:satin", .06, seg=1)
    eyes = lambda a, z: abs(a) < 64 and z > 6.05
    coat(HEAD, ((6.45, 11, 1.35, 1.25, 1), (7.15, 11, 1.3, 1.2, 0)), skip=lambda a, z: eyes(a, z) or (z < 5.95 and abs(a) < 66), lift=.15, flick=.32)
    for i in range(12):                                                      # the lowest ones hang over the vest
        a = i*30-165
        if abs(a) > 60:
            p, o = hit(HEAD, a+rnd.uniform(-3, 3), 6.05)
            o = Vector((o.x, o.y, 0)).normalized()
            leaf(p-o*.12, o+Vector((0, 0, .27)), Vector((0, 0, -1))+o*.27, 1.75*rnd.uniform(.92, 1.1), 1.22, tone(), None, .1, .16, turn=rnd.uniform(-5, 5))
    for a, z, t, long in ((-60, 6.5, 2, 1.3), (60, 6.5, -2, 1.3), (-42, 6.3, 14, 1.0), (42, 6.3, -14, 1.0)):      # cheeks
        p, o = hit(HEAD, a, z)
        leaf(p, o, (0, 0, -1), long, .95, tone(), HEAD, .2, .2, .14, turn=t)
    p, o = hit(HEAD, 0, 6.78)                                                # the bridge of his nose
    leaf(p, o, (0, 0, -1), .72, .8, FUR, HEAD, .3, .1, .16)
    lip = S.join(*(S.path([(x*.3, -1.9, 6.1), (x*.72, -1.8, 6.12), (x*1.22, -1.45, 6.34)], [.33, .3, .17], k=.2) for x in (-1, 1)), k=.06)      # the soft upper lip
    S.sculpt(lip, (-1.6, -2.4, 5.6), (1.6, -1.1, 6.8), FUR, 155, 56)
    for z, n, long, wide, off in ((7.75, 10, 1.15, 1.15, 0), (8.22, 9, 1.05, 1.05, 1)):        # his hair, falling to all sides from the top
        for i in range(n):
            a = 360*(i+.5*off)/n+rnd.uniform(-5, 5)
            p, o = hit(HEAD, a, z)
            leaf(p, o, (0, 0, -1), long*(.8 if min(a, 360-a) < 50 else 1), wide, tone(), HEAD, .12, .3)
    for a, long, up in ((0, 1.25, 48), (48, 1.4, 26), (-48, 1.4, 26), (105, 1.35, 16), (-105, 1.35, 16), (180, 1.3, 20), (24, 1.1, 66), (-140, 1.1, 50)):
        d = Vector((sin(rad(a)), -cos(rad(a)), 0))
        way, o = d*cos(rad(up))+Vector((0, 0, sin(rad(up)))), Vector((0, 0, cos(rad(up))))-d*sin(rad(up))
        leaf(Vector((0, .1, 8.34))+d*.1, o, way, long, .85, FURL if up > 45 else tone(), None, .02, -.45, .16)


def jaw():
    """The lower half of his face with the tongue. It hangs under the moustache."""
    bowl, hole = S.ball((0, -1.16, 5.45), (1.36, 1.14, .78)), S.ball((0, -1.26, 5.97), (1.04, .92, .62))
    form = lambda p: np.maximum(np.maximum(bowl(p), p[:, 2]-5.84), -hole(p))
    S.sculpt(form, (-1.5, -2.4, 4.5), (1.5, .3, 6.0), FURD, 260, 48, tone=lambda q: "bmouth:satin" if inside(hole, q) else None)
    with at((0, -1.5, 5.5), (14, 0, 0)):
        ball((0, 0, 0), (.6, .66, .2), "btongue:satin", n=9)
    for z, spots, long, wide in ((5.08, (-66, -34, 0, 34, 66), .9, .95), (5.42, (-84, -51, -17, 17, 51, 84), .95, .98), (5.74, (-90, -68, -34, 0, 34, 68, 90), .9, .96)):
        for a in spots:
            p, o = hit(bowl, a, z, c=(0, -1.05))
            if p:
                leaf(p, o, (0, 0, -1), long*rnd.uniform(.95, 1.1), wide, tone(), bowl, .17, .42, turn=-a*.1)


def lid(s):
    x, h, f = s*J.EYE[0], J.EYE[1], J.EYE[2]
    with at((x, -f, h)):
        lathe([(.79, -.05), (.85, -.06), (.866, .012), (.85, .16), (.74, .43), (.57, .645), (.33, .79), (0, .86)], ["bink:satin"]*2+["blid:skin"]*5, n=20, angle=80)


def pupil(s):
    x, h, f = s*J.EYE[0], J.EYE[1], J.EYE[2]
    cap = lambda r, e: [(r*sin(rad(q)), r*cos(rad(q))) for q in (e, e*.7, e*.36, 0)]
    with at((x, -f, h), (90, 0, 0)):                                         # a cap that lies on the ball
        lathe(cap(.822, 21), "bink:shine", n=14, angle=80)
        with at((0, 0, 0), (-9, -9, 0)):
            lathe(cap(.836, 5), "bwhite:eye", n=7, angle=80)


def arm(s):
    a, b = joint("ArmL"), joint("ForeL")
    with at((0, 0, 0), (0, 0, 0), (s, 1, 1)):
        S.sculpt(S.rod(tuple(a), tuple(b), .52, .44), (1.2, -.8, 2.9), (3.6, .8, 5.5), SKIN, 130, 40)
        for t, turn in ((-55, 10), (0, 0), (55, -10), (180, 0)):              # shaggy at the shoulder, so that no seam shows
            d = Vector((sin(rad(t))*.35+.1, -cos(rad(t))*.45, .2))
            leaf(a+d+Vector((.12, 0, .12)), d.normalized()+Vector((.35, 0, .35)), b-a, 1.0, .8, FUR, None, .1, .06, turn=turn)


def fore(s):
    b, w, h = joint("ForeL"), Vector((3.42, -.12, 2.55)), Vector((3.5, -.2, 2.02))
    at_ = lambda *d: tuple(h+Vector(d))
    fingers = [S.path([at_(.02, y, -.12), at_(.1, y*1.12, -.52), at_(-.14, y*1.05, -.72)], [.27, .26, .22], k=.05) for y in (-.37, 0, .37)]
    palm = S.join(S.rod(tuple(b), tuple(w), .45, .4), S.ball(tuple(h), (.52, .68, .54)), S.path([at_(-.1, -.42, .12), at_(-.3, -.7, -.1), at_(-.36, -.66, -.34)], [.27, .25, .21], k=.1), k=.3)
    with at((0, 0, 0), (0, 0, 0), (s, 1, 1)):
        S.sculpt(S.join(palm, *fingers, k=.07), (2.3, -1.3, .9), (4.4, .8, 4.2), SKIN, 345, 84)


def leg(s):
    x = .95
    with at((0, 0, 0), (0, 0, 0), (s, 1, 1)):
        lathe([(.4, .56), (.46, .62), (.43, .9), (.42, 1.75)], "bleg:denim", (x, .05, 0), n=12)
        shoe = S.join(S.ball((x+.04, -.62, .45), (.58, .62, .42)), S.ball((x, .1, .48), (.46, .56, .42)), k=.3)
        shoe = S.both(shoe, lambda p: .16-p[:, 2], k=.05)
        S.sculpt(shoe, (.2, -1.5, .1), (1.8, .9, 1.1), "bshoe:shine", 190, 44)
        outline = [(x+.04+.63*sin(rad(t)), -.62-.66*cos(rad(t))) for t in range(-90, 91, 30)]+[(x+.5*sin(rad(t)), .12-.6*cos(rad(t))) for t in range(108, 261, 36)]
        plate(outline, .19, "bsole:satin", (0, 0, 0), b=.04, seg=1)
        for k in range(2):
            y = -.34-.2*k
            z = max((h for h in np.arange(.4, 1.2, .01) if inside(shoe, (x+.03, y, h), 0)), default=.8)
            sweep([(x-.22, y, z-.05), (x+.02, y-.02, z+.035), (x+.26, y, z-.05)], .035, "bleg:satin", 4)


def tie():
    y = lambda z: -2.1-.3*max(0, min(1, (4.6-z)/1.2))-.12*max(0, (3.4-z)*.2)
    quilt([[(x*w, y(z)-.13-.05*(1-abs(x)), z) for x in (-1, -.4, .4, 1)] for z, w in ((4.9, .34), (4.72, .36), (4.44, .2))], .24, "btie:cloth")
    quilt([[(x*w, y(z)-.1*(1-abs(x)*.8), z) for x in (-1, -.5, 0, .5, 1)] for z, w in ((4.5, .19), (4.0, .33), (3.3, .47), (2.62, .6), (2.1, .01))], .11, "btie:cloth", 40)
    front = lambda x, z: y(z)-.1*(1-abs(x)/.52*.8)-.022
    c, r = (.05, 3.02), .25                                                  # where the mug stood
    ring = [[(c[0]+q*sin(rad(t)), front(c[0]+q*sin(rad(t)), c[1]+q*cos(rad(t))), c[1]+q*cos(rad(t))) for t in range(-150, 131, 28)] for q in (r+.035, r-.04)]
    quilt(ring, .015, "btieD:cloth")
    for a, b, q in ((.3, 2.72, .06), (-.2, 2.66, .045), (-.32, 3.3, .04), (.2, 2.58, .035)):
        quilt([[(a+q*u*g, front(a, b), b+q*v) for u in (-1, 1)] for v, g in ((1, .5), (0, 1), (-1, .5))], .015, "btieD:cloth")


def phone():
    """A red receiver on a curly cord, wedged against his right cheek."""
    a, b = Vector((-2.2, -.62, 6.72)), Vector((-1.76, -2.02, 5.5))
    mid, along = (a+b)/2, (b-a).normalized()
    out = Vector((-1, -.55, .1))
    out = (out-along*out.dot(along)).normalized()
    pts = curve([a+out*.12, a+out*.36+along*.3, mid+out*.42, b+out*.36-along*.3, b+out*.12], 3)
    sweep(pts, [.17+.08*abs(2*i/(len(pts)-1)-1)**2 for i in range(len(pts))], "bphone:satin", 7, angle=80)
    for p in (a, b):
        kit.STACK.append(kit.STACK[-1] @ Matrix.Translation(p) @ Vector((0, 0, 1)).rotation_difference(out).to_matrix().to_4x4())
        lathe([(0, -.2), (.3, -.2), (.4, -.12), (.4, .06), (.3, .24), (0, .3)], ["bphoneD:satin"]*2+["bphone:satin"]*3, n=11)
        kit.STACK.pop()
    way = curve([b+out*.1+Vector((0, 0, -.2)), (-1.88, -2.14, 4.9), (-1.96, -2.06, 4.42), (-1.92, -1.7, 4.12)], 6)
    P, T, X = frames(way)
    coil, turns, n = [], 5, len(way)*2-1
    for i in range(n):
        k = min(i//2, len(P)-1)
        q = P[k].lerp(P[min(k+1, len(P)-1)], .5*(i % 2))
        g = 2*pi*turns*i/(n-1)
        coil.append(q+(X[k]*cos(g)+T[k].cross(X[k])*sin(g))*.115)
    sweep(coil, .045, "bphone:satin", 3, angle=80)


MODELS = {"Body": body, "Head": head, "Jaw": jaw, "Tie": tie, "Phone": phone}
for _n, _s in (("L", 1), ("R", -1)):
    for _k, _f in (("Lid", lid), ("Pupil", pupil), ("Arm", arm), ("Fore", fore), ("Leg", leg)):
        MODELS[_k+_n] = lambda f=_f, s=_s: f(s)

if __name__ == "__main__":
    models({"Boss"+k: f for k, f in MODELS.items()})

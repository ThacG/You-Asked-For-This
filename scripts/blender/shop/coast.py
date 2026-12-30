"""What the beach and the forest have in common: leaves, palms, plank walls, roofs, railings, flags, grass."""
import os
import sys

sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [here, os.path.join(here, "../boss_desk")]
from math import atan2, degrees

import desert_big
import desert_small
from desert_small import *

BEACH = "beach:sand"
FROND, FRONDD = "frond:leaf", "frondD:leaf"
WHITE, REDP, BLUEP = "cream:paintwood", "hullred:paintwood", "glazeL:paintwood"


def both(rows, m, angle=60, thin=.03):
    """A cloth or a leaf: a grid of points, seen from both sides. m may depend on the row."""
    for side in (0, 1):
        for i in range(len(rows)-1):
            a, b = rows[i], rows[i+1]
            bm = bmesh.new()
            for j in range(len(a)-1):
                q = []
                for v in (a[j], a[j+1], b[j+1], b[j]):
                    if not any((Vector(v)-Vector(w)).length < 1e-4 for w in q):
                        q.append(v)
                if len(q) < 3:
                    continue
                f = bm.faces.new([bm.verts.new(v) for v in (q if side else q[::-1])])
                f.normal_update()
                for v in f.verts:
                    v.co += f.normal*thin
            bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=thin*2.4)
            emit(bm, m(i) if callable(m) else m, angle)


def one(rows, m, angle=70):
    """The same from one side only. The points run anticlockwise as seen from outside."""
    bm = bmesh.new()
    vs = [[bm.verts.new(p) for p in r] for r in rows]
    for a, b in zip(vs, vs[1:]):
        for j in range(len(a)-1):
            bm.faces.new((a[j], a[j+1], b[j+1], b[j]))
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
    emit(bm, m, angle)


def frond(at_, a, long, up, down, wide, m=FROND, n=9, rib="frondD:leaf"):
    """One palm leaf: a rib in a bow, with folded leaflets that overlap and hang."""
    spot = lambda t: Vector((long*t*(1-.16*t), 0, up*t-down*t*t))
    with at(at_, (0, 0, a)):
        sweep([spot(t) for t in (0, .25, .5, .75, 1)], [.17*wide/2, .15*wide/2, .11*wide/2, .08*wide/2, .02], rib, 4)
        for s in sides2:
            for i in range(n):
                t = .1+.88*(i+.5)/n
                p, q = spot(t), spot(min(1, t+.03))
                way = (q-p).normalized()
                size = wide*(.62+.9*sin(pi*min(1, t*.86+.1))**.8)*(1-.42*t)*u(.9, 1.08)
                out = (Vector((0, s, 0))+way*(.62+.5*t)+Vector((0, 0, -.42-.25*t))).normalized()
                half = way*(long/n*.6)
                tip = p+out*size+Vector((0, 0, -.12*size))
                mid = p+out*size*.52+Vector((0, 0, .1*size))
                rows = [[p-half*.55, p+half*.75], [mid-half*.95, mid+half*.85], [tip-half*.12, tip+half*.3]]
                both([[tuple(v) for v in r] for r in (rows if s > 0 else [r[::-1] for r in rows])], m if (i+s) % 5 else FRONDD, 50, .02)


def palm(pts, r0, r1, joints, leaves, long, wide, nuts=3, start=0.):
    """A ringed trunk along a line and a crown on top of it."""
    line = curve(pts, 8)
    P = [Vector(p) for p in line]
    far = np.cumsum([0]+[(b-a).length for a, b in zip(P, P[1:])])
    where = lambda t: tuple(np.array([np.interp(t*far[-1], far, [p[k] for p in P]) for k in range(3)]))
    path, radii = [], []
    for i in range(joints):
        r = r0+(r1-r0)*(i/joints)**.6
        path += [where((i+.03)/joints), where((i+.9)/joints), where((i+.99)/joints)]
        radii += [r*.92, r*1.04, r*u(1.1, 1.17)]
    sweep(path, radii, "bark:palm", 10, angle=26)
    top = Vector(where(1))
    with at(top):
        S.sculpt(S.ball((0, 0, .1), (r1*1.7, r1*1.7, r1*1.6)), (-r1*2, -r1*2, -r1*2), (r1*2, r1*2, r1*2), "frondD:straw", 90, 18)
        for i in range(nuts):
            a = 360*i/nuts+40+start
            ico((r1*2*cos(rad(a)), r1*2*sin(rad(a)), -r1*1.25), r1*1.2, "woodM:bark", 2, .06)
        for i in range(leaves):
            ring_ = i % 3
            frond((0, 0, r1*(.5+.4*ring_)), start+i*137.5, long*(1, .94, .72)[ring_]*u(.94, 1.05), long*(.34, .62, .9)[ring_], long*(.92, .96, .8)[ring_], wide, ("frond:leaf", "meadow:leaf", "sedge:leaf")[(i*2+i//3) % 3], rib="sedge:leaf")


def broad(x, y, z, n, long, wide=.36, m=("frond:leaf", "leafA:leaf", "frondD:leaf"), up=1.):
    """A bush out of big leaves."""
    for i in range(n):
        t = (i+.5)/n
        a, l, rise = i*137.5+u(-9, 9), long*u(.8, 1.1), up*(1.25-1.05*t)
        with at((x, y, z), (0, 0, a)):
            c = [(l*k*(.55+.6*t), l*(rise*k-(.62+.35*t)*k*k)) for k in (0, .3, .62, 1)]
            both([[(px, -w*l*wide, pz+.3*w*l*wide), (px, 0, pz), (px, w*l*wide, pz+.3*w*l*wide)] for (px, pz), w in zip(c, (.12, .8, .85, .03))], m[i % len(m)], 50, .02)


def bloom(x, y, z, r, m="pink:leaf", rot=(60, 0, 0)):
    """A hibiscus flower."""
    with at((x, y, z), rot, r):
        for i in range(5):
            with at(rot=(0, 0, i*72)):
                both([[(.05, -.1, .02), (.05, .1, .02)], [(.62, -.42, .22), (.62, .42, .22)], [(1, -.24, .12), (1, .24, .12)]], m, 60, .015)
        sweep([(0, 0, 0), (.1, 0, .75)], [.09, .06], "yellow:leaf", 5)
        ico((0, 0, .06), .2, "berry:leaf", 1)


def tuft(x, y, h, n, spread=.8, m=("meadow:hay", "frond:hay", "sedge:hay"), z=0., fan=1.):
    """Grass that falls outwards, single folded blades."""
    for i in range(n):
        a, out = i*137.5+u(-14, 14), ((i+.5)/n)**.7
        lean, tall, w = out*spread*fan*u(.8, 1.2), h*(1.04-.46*out*out)*u(.78, 1.08), .05*h**.5
        with at((x+.16*spread*out*cos(rad(a)), y+.16*spread*out*sin(rad(a)), z-.06), (0, 0, a)):
            pts = [(0, 0, 1.), (lean*.3, tall*.5, 1.15), (lean*.74, tall*.86, .8), (lean*1.3, tall*u(.8, .98), .05)]
            both([[(px, -w*k, pz), (px, w*k, pz)] for px, pz, k in pts], m[i % len(m)], 60, .008)


def mound(x, y, w, d, h, m=BEACH, seed=1, tris=160):
    """Sand or earth it stands in."""
    S.sculpt(S.rough(S.ball((x, y, -h*.45), (w/2, d/2, h*1.45)), .1*h**.5, max(w, d)*.35, seed), (x-w/2-.4, y-d/2-.4, -.4), (x+w/2+.4, y+d/2+.4, h*1.3+.3), m, tris, 64)


def clad(a, b, z0, z1, y, tones, step=1.7, thick=.3, face=-1, top=None):
    """Upright boards from a to b in front of a wall. top: gives the height at x, for a gable."""
    n = max(1, round((b-a)/step))
    w = (b-a)/n
    for i in range(n):
        x = a+(i+.5)*w
        lift = u(-.05, .07)
        if top:
            l, r = top(x-w/2+.03), top(x+w/2-.03)
            if max(l, r) <= z0+.05:
                continue
            l, r = max(l, z0+.02), max(r, z0+.02)
        else:
            l = r = z1
        pts = [(-w/2+.035, z0), (w/2-.035, z0), (w/2-.035, r), (-w/2+.035, l)]
        with at((x, y+(face*lift if face else 0), 0), (90, 0, 0) if face < 0 else (90, 0, 180)):
            plate(pts if face < 0 else [(-px, pz) for px, pz in pts][::-1], thick, tones(i, x) if callable(tones) else rnd.choice(tones), b=0)


def slats(a, b, z0, z1, y, tones, step=1.5, thick=.3, holes=()):
    """Boards on their side, one above the other. holes: (x0, x1, z0, z1) stay open."""
    n = max(1, round((z1-z0)/step))
    h = (z1-z0)/n
    for i in range(n):
        lo, hi = z0+i*h, z0+(i+1)*h
        parts = [(a, b)]
        for x0, x1, lo_, hi_ in holes:
            if lo+h*.3 < hi_ and hi-h*.3 > lo_:
                parts = [p for s, e in parts for p in ((s, min(e, x0)), (max(s, x1), e)) if p[1]-p[0] > .15]
        for s, e in parts:
            box(((s+e)/2, y-thick/2+u(-.05, .05), (lo+hi)/2), (e-s-.04, thick, h-.07), tones(i) if callable(tones) else rnd.choice(tones), .05, seg=1)


def pitched(w, d, rise, over, tones, rows, cols, thick=.32, ends=.6, wild=.04):
    """A roof with its ridge along Y, laid with rows of boards or tiles that overlap. Stands on z 0, the eaves hang over by over."""
    a = atan2(rise, w/2)
    long = (w/2+over)/cos(a)
    for s in sides2:
        with at((0, 0, rise), (0, 0, 0), (s, 1, 1)):
            with at(rot=(0, degrees(a), 0)):
                plank(long/2, 0, -.12, long, d+ends*1.4, .22, dark)
                for r in range(rows):
                    step = long/rows
                    for c in range(cols):
                        cw = (d+ends*2)/cols
                        x, y = (r+.5)*step+.06, -d/2-ends+(c+.5)*cw+(cw*.25 if r % 2 and cols > 6 else 0)*(1 if c < cols-1 else 0)
                        box((x+u(-wild, wild)*2, y, .12+u(0, wild)), (step*1.14, cw-.05, thick), tones(r, c, s) if callable(tones) else rnd.choice(tones), 0 if rows*cols > 30 else .05, (0, 3.4, u(-1, 1)*wild*20), seg=1)
    plank(0, 0, rise+.26, .85, d+ends*2+.1, .34, tones(0, 0, 1) if callable(tones) else tones[0], .08)


def gable_trim(w, rise, over, y, m, wide=.75, thick=.45):
    """The boards along the slope of a gable."""
    a = atan2(rise, w/2)
    long = (w/2+over)/cos(a)
    for s in sides2:
        with at((0, y, rise), (0, 0, 0), (s, 1, 1)):
            with at(rot=(0, degrees(a), 0)):
                plank(long/2+.05, 0, -.3, long+.1, thick, wide, m, .06)


def pane(x, y, z, w, h, frame, glow="g_warm", cross=True, face=-1, sill=True):
    """A lit window with a frame, in a wall that looks towards -Y (face -1) or +Y."""
    f = face
    plank(x, y+f*.08, z, w, .16, h, glow)
    t = min(.34, w*.14)
    for s in sides2:
        plank(x+s*(w/2+t/2-.02), y+f*.16, z, t, .5, h+2*t, frame, .04)
        plank(x, y+f*.16, z+s*(h/2+t/2-.02), w, .5, t, frame, .04)
    if cross:
        plank(x, y+f*.2, z, t*.5, .26, h, frame)
        plank(x, y+f*.2, z, w, .26, t*.5, frame)
    if sill:
        plank(x, y+f*.32, z-h/2-t*1.1, w+t*3.4, .95, t*.8, frame, .05)


def arched(x, y, z, w, h, inside, frame, t=.34, out=.3, n=8):
    """A window with a round top in a wall that looks towards -Y, with one frame of stone around it."""
    r = w/2
    plate([(-r, 0), (r, 0)]+arcpts(r, 0, 180, n-2, (0, h-r)), .12, inside, (x, y, z), (90, 0, 0), 0)
    line = [(x+r+t/2, y-.05, z-.1)]+[(x+(r+t/2)*cos(rad(a)), y-.05, z+h-r+(r+t/2)*sin(rad(a))) for a in np.linspace(0, 180, n-1)]+[(x-r-t/2, y-.05, z-.1)]
    sweep(line, 1, frame, section=[(-out, -t/2), (out, -t/2), (out, t/2), (-out, t/2)], angle=30)
    plank(x, y-.16, z-.2, w+t*3.2, .8, .34, frame, .05)


def fence(pts, h, post_m, rail_m, step=2.4, r=.26, rails=(1., .55), cap=True):
    """Posts and rails along a line on the floor."""
    for (a, b) in zip(pts, pts[1:]):
        a, b = Vector(a), Vector(b)
        n = max(1, round((b-a).length/step))
        turn = degrees(atan2(b.y-a.y, b.x-a.x))
        for i in range(n+1):
            p = a+(b-a)*(i/n)
            plank(p.x, p.y, p.z+h/2, r*2, r*2, h, post_m, .05, (0, 0, turn))
            if cap:
                plank(p.x, p.y, p.z+h+.08, r*2.7, r*2.7, .2, rail_m, .03, (0, 0, turn))
        mid, long = (a+b)/2, (b-a).length
        for t in rails:
            plank(mid.x, mid.y, mid.z+h*t-(.12 if t == 1. else 0), long, r*1.2, .36, rail_m, .05, (0, 0, turn))


def flag(x, y, z, h, w, m="red:cloth", pole="woodD:beam", r=.16):
    """A flag in the wind, on its pole."""
    cyl((x, y, z+h/2), r, h, pole, b=.04, n=8)
    ico((x, y, z+h+r), r*1.8, pole, 1)
    tall = w*.62
    rows = [[(x+r+w*t, y+.16*w*sin(t*6.5)*t**.5, z+h-.15-tall*.12*t-tall*k*(1-.12*t)) for t in np.linspace(0, 1, 7)] for k in (0, .5, 1)]
    both(rows, m, 60, .03)


def buoy_ring(x, y, z, R, r, rot=(90, 0, 0), a="hullred:plastic", b="cream:plastic", line=True):
    """A lifebuoy with its four bands and the rope around it."""
    with at((x, y, z), rot):
        for i in range(8):
            wide = 58 if i % 2 == 0 else 32
            torus((0, 0, 0), R, r, a if i % 2 == 0 else b, n=5 if i % 2 == 0 else 3, k=8, arc=wide, start=(i//2)*90+(0 if i % 2 == 0 else 58))
        if line:
            for i in range(4):
                c = i*90+74
                pts = [((R+r*(1.12+.5*sin(pi*t)))*cos(rad(c+90*t)), (R+r*(1.12+.5*sin(pi*t)))*sin(rad(c+90*t)), .1) for t in np.linspace(0, 1, 6)]
                sweep(pts, r*.17, rope, 5)


def leaning_board(x, y, z, h, w, base, mark, lean=8, turn=0, art="wave", rot=0, flip=1):
    """A surfboard with a painted sign on it."""
    with at((x, y, z), (-lean, rot, turn)):
        outline = [(w/2*max(0, sin(pi*t))**.62*(1-.1*t), h*t) for t in np.linspace(0, 1, 13)]
        outline = [(0 if i in (0, 12) else px, pz) for i, (px, pz) in enumerate(outline)]
        pts = outline+[(-px, pz) for px, pz in outline[-2:0:-1]]
        with at(rot=(90, 0, 0)):
            plate([(px*1.07, h*-.008+pz*1.016) for px, pz in pts], .24, "yellow:plastic" if "yellow" not in base else "hullred:plastic", (0, 0, .02), b=.08, seg=1)
            plate(pts, .34, base, b=.11, seg=2)
            inner = [(px*.86, h*.035+pz*.93) for px, pz in pts]
            if art == "stripe":
                for s in sides2:
                    plate([(s*w*.12-.06*w, h*.05), (s*w*.12+.06*w, h*.05), (s*w*.12+.06*w, h*.94), (s*w*.12-.06*w, h*.94)], .06, mark, (0, 0, .33), b=0)
            else:
                plate([(px*.1, pz) for px, pz in inner[:7]]+[(px*.02, h*.93) for px in (1, -1)]+[(-.05*w, h*.1)], .05, mark, (0, 0, .33), b=0)
            if art == "flower":
                for cx, cz, k in ((0, h*.62, .3*w), (.1*w, h*.32, .19*w), (-.16*w, h*.41, .14*w)):
                    for i in range(5):
                        t = rad(i*72+18)
                        plate([(cx+k*(.18*cos(t+dt)+r_*cos(t+dt)), cz+k*(.18*sin(t+dt)+r_*sin(t+dt))) for r_, dt in ((.1, 0), (.72, -.42), (.98, -.18), (.98, .18), (.72, .42))], .06, mark, (0, 0, .34), b=0)
                    plate(arcpts(k*.2, 0, 330, 8, (cx, cz)), .09, "yellow:plastic", (0, 0, .34), b=0)
            elif art == "wave":
                def brush(line, wide, up):                         # a painted stroke that gets thinner at both ends
                    line = [Vector(p) for p in curve([(x_, z_, 0) for x_, z_ in line], 4)]
                    left, right = [], []
                    for i, p in enumerate(line):
                        way = (line[min(i+1, len(line)-1)]-line[max(i-1, 0)]).normalized()
                        k = np.interp(i/(len(line)-1), np.linspace(0, 1, len(wide)), wide)/2
                        left.append((flip*w*(p.x-way.y*k), h*up+w*(p.y+way.x*k)))
                        right.append((flip*w*(p.x+way.y*k), h*up+w*(p.y-way.x*k)))
                    plate(left+right[::-1], .07, mark, (0, 0, .34), b=0)
                brush([(-.3, -.75), (-.3, -.35), (-.2, .02), (.02, .25), (.24, .2), (.29, .02), (.17, -.1), (.07, -.02)], (.02, .2, .26, .26, .2, .13, .08, .03), .5)
                brush([(-.1, -.95), (.02, -.62), (.2, -.42), (.36, -.36)], (.02, .13, .12, .02), .5)


def bulbs(a, b, n, drop=.7, size=.3, wire=iron, lamp="g_warm"):
    """Lamps on a line that hangs between two points."""
    a, b = Vector(a), Vector(b)
    spot = lambda t: a+(b-a)*t-Vector((0, 0, drop*4*t*(1-t)))
    sweep([spot(t) for t in np.linspace(0, 1, 9)], .05, wire, 4)
    for i in range(n):
        p = spot((i+.5)/n)
        cyl((p.x, p.y, p.z-.2), size*.42, .34, wire, b=0, n=6)
        ico((p.x, p.y, p.z-.36-size), (size, size, size*1.12), lamp, 1)


def torch(x, y, h, r=.3, z=0., fire=True):
    """Bamboo, a basket on top and a flame in it."""
    with at((x, y, z)):
        pts, radii = [], []
        for i in range(4):
            pts += [(0, 0, -.3+(h+.3)*i/4), (0, 0, -.3+(h+.3)*(i+.94)/4)]
            radii += [r*.98, r*.92]
        sweep(pts, radii, wood, 9, angle=30)
        for t in (.28, .54):
            torus((0, 0, h*t), r*1.05, r*.26, rope, n=9, k=5)
        with at((0, 0, h)):
            for i in range(8):
                a = i*pi/4
                sweep([(r*1.1*cos(a), r*1.1*sin(a), -r*2.4), (r*1.9*cos(a), r*1.9*sin(a), r*1.9)], r*.27, dark, 4)
            for k, q in ((-1.7, 1.26), (0, 1.58), (1.5, 1.86)):
                torus((0, 0, r*k), r*q, r*.2, iron, n=12, k=5)
            lathe([(0, r*.6), (r*1.5, r*.8)], "charcoal:soil", n=9)
            if fire:
                for dx, dy, q, tall, m in ((0, .1, 1.5, 6.4, "g_fire"), (.85, .1, .8, 3.9, "g_fire"), (-.9, 0, .85, 4.5, "g_fire"), (.05, -.75, .95, 3.5, "g_warm"), (.05, .85, .9, 3.4, "g_warm")):
                    bend = .5 if dx <= 0 else -.4            # licking tongues, not cones
                    sweep([((dx+k*bend)*r, dy*r, (.7+tall*t)*r) for k, t in ((0, 0), (.35, .22), (-.35, .52), (.5, .8), (1.1, 1))], [q*r*.55, q*r, q*r*.72, q*r*.3, .01], m, 8, angle=80)


def rope_net(corner, right, down, n, m, r=.05, sag=.4, m_="tan:canvas"):
    """Knotted rope, crossing at an angle."""
    c, a, b = Vector(corner), Vector(right), Vector(down)
    out = a.cross(b).normalized()
    p = lambda s, t: c+a*s+b*t+out*(sag*sin(pi*min(1, max(0, s)))*sin(pi*min(1, max(0, t))*.7))
    for k in range(-m+1, n):
        for way in (1, -1):
            line = []
            for j in range(m+1):
                s = (k+j)/n if way > 0 else (n-k-j)/n
                if -.001 <= s <= 1.001:
                    line.append(tuple(p(s, j/m)))
            if len(line) > 1:
                sweep(line, r, m_, 4, caps=False)

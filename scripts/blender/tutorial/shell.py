"""The cardboard box around the tutorial: walls, floors, dividers, the printed front, and the window of the office behind it. Looks only: the server
builds what is solid, see Course.walls, and everything here lies a hair over it.

    python scripts/blender/tutorial/shell.py      writes the models and their two sheets beside the others. go.py --look and stage.py do the rest.

Measured in studs the way the game has it: x towards the capsule, y up, z to the open front. No Blender is needed, the shapes are flat."""
import json
import math
import pathlib
import re
import sys

import numpy as np

sys.dont_write_bytecode = True
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from shell_paint import CELL, PAIR, ROOT, SIZE  # noqa: E402

OUT = ROOT/"assets/.local/CapsuleRun/Tutorial"
COURSE = (ROOT/"src/tutorial/shared/Course.luau").read_text(encoding="utf-8")
LONG = [float(v) for v in re.findall(r'id = "\w+", long = (\d+)', COURSE)]
START = [sum(LONG[:i]) for i in range(7)]
ALL = START[-1]
sin, cos, pi = math.sin, math.cos, math.pi


class Face:
    """A flat side to draw on. a runs to its right, b up, c out of it, as seen by somebody who looks at it."""
    def __init__(self, o, a, b):
        self.o, self.a, self.b = (np.array(v, "f8") for v in (o, a, b))
        self.c = np.cross(self.a, self.b)

    def __call__(self, a, b, c=0.):
        return self.o+self.a*a+self.b*b+self.c*c


X, Y, Z = (1, 0, 0), (0, 1, 0), (0, 0, 1)
minus = lambda v: tuple(-k for k in v)


class Mesh:
    def __init__(self, sheet):
        self.sheet, self.tris, self.glow, self.rnd = sheet, [], {}, np.random.default_rng(3)

    def add(self, pts, uvs, glow=None):
        """One flat piece with its corners against the clock."""
        P = [np.asarray(p, "f8") for p in pts]
        n = sum((np.cross(P[i]-P[0], P[i+1]-P[0]) for i in range(1, len(P)-1)), np.zeros(3))
        l = np.linalg.norm(n)
        if l < 1e-9:
            return
        n = n/l
        t = P[1]-P[0]
        t = t/max(np.linalg.norm(t), 1e-9)
        to = self.glow.setdefault(glow, []) if glow else self.tris
        for i in range(1, len(P)-1):
            order = (0, i, i+1) if np.cross(P[i]-P[0], P[i+1]-P[0]) @ n >= 0 else (0, i+1, i)      # a line folds where it turns sharply
            for k in order:
                to.append([*P[k], *n, *(uvs[k] if uvs else (.5, .5)), *t])

    def spot(self, cell, u, v):
        name, x, y, w, h = CELL[cell]
        assert name == self.sheet, (cell, name)
        return (x+.5+(w-1)*u)/SIZE, (y+.5+(h-1)*(1-v))/SIZE

    def quad(self, pts, cell, part=(0, 0, 1, 1), flip=0, glow=None):
        """Corners: below left, below right, above right, above left. part: which piece of the cell. flip: 1 sideways, 2 upside down, 4 on its side."""
        u0, v0, u1, v1 = part
        c = [(u0, v0), (u1, v0), (u1, v1), (u0, v1)]
        if flip & 1:
            c = [c[1], c[0], c[3], c[2]]
        if flip & 2:
            c = [c[3], c[2], c[1], c[0]]
        if flip & 4:
            c = c[1:]+c[:1]
        self.add(pts, [self.spot(cell, *k) for k in c], glow)

    def rect(self, f, a0, b0, a1, b1, cell, c=0., **more):
        self.quad([f(a0, b0, c), f(a1, b0, c), f(a1, b1, c), f(a0, b1, c)], cell, **more)

    def cover(self, f, a0, b0, a1, b1, cell, size, c=0., turn=True):
        """A large side in cells of about this size. Neighbours are mirrored, so that no seam shows."""
        n, m = max(1, round((a1-a0)/size[0])), max(1, round((b1-b0)/size[1]))
        for i in range(n):
            for j in range(m):
                self.rect(f, a0+(a1-a0)*i/n, b0+(b1-b0)*j/m, a0+(a1-a0)*(i+1)/n, b0+(b1-b0)*(j+1)/m, cell, c, flip=(i % 2)+(2*(j % 2) if turn else 0))

    def crop(self, f, a0, b0, a1, b1, cell, c=0., scale=20.):
        """A piece of its own out of a large cell, at this many pixels for a stud."""
        _, _, _, w, h = CELL[cell]
        u, v = min(1, (a1-a0)*scale/w), min(1, (b1-b0)*scale/h)
        u0, v0 = self.rnd.uniform(0, 1-u), self.rnd.uniform(0, 1-v)
        self.rect(f, a0, b0, a1, b1, cell, c, part=(u0, v0, u0+u, v0+v), flip=int(self.rnd.integers(0, 4)))

    def shape(self, f, pts, cell, c=0., thick=0., rim=None, scale=None):
        """A shape cut out of paper or board. thick: how far it stands out, with its sides in the colour rim."""
        P = [np.array(p, "f8") for p in pts]
        area = sum(P[i-1][0]*P[i][1]-P[i][0]*P[i-1][1] for i in range(len(P)))
        P = P if area > 0 else P[::-1]
        lo, hi = np.min(P, 0), np.max(P, 0)
        size = np.maximum(hi-lo, 1e-6) if scale is None else np.maximum(hi-lo, scale)
        uv = [self.spot(cell, *((p-lo)/size*.96+.02)) for p in P]
        for t in ears(P):
            self.add([f(*P[k], c+thick) for k in t], [uv[k] for k in t])
        if thick:
            for i in range(len(P)):
                p, q = P[i-1], P[i]
                self.quad([f(*p, c), f(*q, c), f(*q, c+thick), f(*p, c+thick)], rim or cell, part=(.1, .1, .9, .9))

    def line(self, f, pts, r, cell, c=0., close=False, ends=True):
        """A line drawn by hand, a little thicker here and thinner there."""
        P = [np.array(p, "f8") for p in pts]
        n = len(P)
        L, R = [], []
        for i in range(n):
            a = P[i]-P[i-1] if i or close else P[1]-P[0]
            b = P[(i+1) % n]-P[i] if i < n-1 or close else P[i]-P[i-1]
            a, b = (v/max(np.linalg.norm(v), 1e-9) for v in (a, b))
            q = np.array([-(a+b)[1], (a+b)[0]])
            l = np.linalg.norm(q)
            q = q/l if l > 1e-6 else np.array([-a[1], a[0]])
            k = r*(1+.14*sin(i*2.1+P[i][0]*1.7))/max(.45, abs(q @ np.array([-a[1], a[0]])))
            L.append(P[i]+q*k), R.append(P[i]-q*k)
        for i in range(n if close else n-1):
            j = (i+1) % n
            self.quad([f(*R[i], c), f(*R[j], c), f(*L[j], c), f(*L[i], c)], cell, part=(.1+.1*(i % 7), .1, .2+.1*(i % 7), .9))
        if ends and not close:                                      # round ends
            for p, q in ((P[0], P[0]-P[1]), (P[-1], P[-1]-P[-2])):
                g = math.atan2(q[1], q[0])
                self.shape(f, [p+r*np.array([cos(g+a), sin(g+a)]) for a in (pi/2, pi/4, 0, -pi/4, -pi/2)], cell, c)

    def dashes(self, f, pts, r, cell, c=0., on=.9, off=.55):
        P = [np.array(p, "f8") for p in pts]
        run = [0.]
        for p, q in zip(P, P[1:]):
            run.append(run[-1]+float(np.linalg.norm(q-p)))
        at = lambda s: np.array([np.interp(s, run, [p[k] for p in P]) for k in (0, 1)])
        n = max(1, round(run[-1]/(on+off)))
        for i in range(n):
            s, e = run[-1]*i/n, run[-1]*(i+on/(on+off))/n
            self.line(f, [at(s), at((s+e)/2), at(e)], r, cell, c, ends=False)

    def box(self, lo, hi, cell, skip="", **more):
        (x0, y0, z0), (x1, y1, z1) = lo, hi
        mid = ((x0+x1)/2, (y0+y1)/2, (z0+z1)/2)
        w, h, d = (x1-x0)/2, (y1-y0)/2, (z1-z0)/2
        for name, a, b, da, db, dc in (("front", X, Y, w, h, d), ("back", minus(X), Y, w, h, d), ("right", minus(Z), Y, d, h, w), ("left", Z, Y, d, h, w), ("top", X, minus(Z), w, d, h), ("below", X, Z, w, d, h)):
            if name not in skip.split():
                f = Face(mid, a, b)
                self.rect(f, -da, -db, da, db, cell, dc, **more)

    def tape(self, pts, wide, way, cell, lift=.035):
        """Tape along points in space. way: across it. Both ends are torn."""
        P, w = [np.array(p, "f8") for p in pts], np.array(way, "f8")
        run = [0.]
        for p, q in zip(P, P[1:]):
            run.append(run[-1]+float(np.linalg.norm(q-p)))
        skew = [wide*(.5+.03*sin(i*2.7)) for i in range(len(P))]
        u = self.rnd.uniform(0, .3)
        scale = .65/max(run[-1], 5)
        for i in range(len(P)-1):
            n = np.cross(P[i+1]-P[i], w)
            n = n/np.linalg.norm(n)*lift
            flat = [P[i]-w*skew[i]+n, P[i+1]-w*skew[i+1]+n, P[i+1]+w*skew[i+1]+n, P[i]+w*skew[i]+n]
            self.quad(flat, cell, part=(u+run[i]*scale, 0, u+run[i+1]*scale, 1))
        for k, j in ((0, 1), (-1, -2)):                               # teeth
            d = P[k]-P[j]
            n = np.cross(d if k else -d, w)
            n, d = n/np.linalg.norm(n)*lift, d/np.linalg.norm(d)
            m = max(3, round(wide/.32))
            for i in range(m):
                a, b = (P[k]+w*skew[k]*(2*(i+s)/m-1)+n for s in (0, 1))
                tip = (a+b)/2+d*(.16+.05*sin(i*5+k))
                self.add([a, b, tip] if k else [b, a, tip], [self.spot(cell, .3+.04*i, .2), self.spot(cell, .33+.04*i, .2), self.spot(cell, .32+.04*i, .4)])

    def edge(self, f, a0, a1, wide=1., high=.16, seed=1., step=4., cells=("wave", "light"), ends=.09, sides=(.5, .5)):
        """The open edge of cardboard: two sheets of paper and the wave between them. a runs along it, b across, c out of it.
        sides: how far the paper reaches down on both sides, high: how uneven it is."""
        wave_, light = cells
        n = max(1, round((a1-a0)/step))
        per = 1014/CELL[wave_][4]*wide*.8                              # studs that one picture of the wave covers
        rise = lambda i: ends if i in (0, n) else high*(.5+.5*sin(seed*3.1+i*1.7)*cos(i*.9+seed))+.09
        h, t = wide/2, wide*.1
        for i in range(n):
            a, b = a0+(a1-a0)*i/n, a0+(a1-a0)*(i+1)/n
            p, q = rise(i), rise(i+1)
            w = min(1, (b-a)/per)
            u = .5*(i % 2) if w <= .5 else 0
            self.quad([f(a, -h+t, p-.06), f(b, -h+t, q-.06), f(b, h-t, q-.06), f(a, h-t, p-.06)], wave_, part=(u, 0, u+w, 1))
            for s, down in ((-1, sides[0]), (1, sides[1])):
                o, m = s*h, s*(h-t)
                top = [f(a, min(o, m), p), f(b, min(o, m), q), f(b, max(o, m), q), f(a, max(o, m), p)]
                self.quad(top, light, part=(.1, .1, .9, .9))
                inner, outer = [f(a, m, p-.06), f(a, m, p), f(b, m, q), f(b, m, q-.06)], [f(a, o, p), f(a, o, -down), f(b, o, -down), f(b, o, q)]
                if s > 0:
                    inner, outer = inner[::-1], outer[::-1]
                self.quad(inner[::-1], light, part=(.1, .1, .9, .3))
                if down:
                    self.quad(outer[::-1], light, part=(.1, .1, .9, .9))

    def save(self, name):
        parts, blob = {}, {}
        for surface, rows in [("Body", self.tris), *(("Glow_"+k, v) for k, v in self.glow.items())]:
            v = np.array(rows, "f4")
            lo, hi = v[:, :3].min(0), v[:, :3].max(0)
            mid = (lo+hi)/2
            v[:, :3] -= mid
            blob[surface], parts[surface] = v, {"tris": len(v)//3, "centre": [round(float(k), 5) for k in mid], "size": [round(float(k), 5) for k in hi-lo]}
        p = np.concatenate([blob[s][:, :3]+parts[s]["centre"] for s in blob])
        lo, hi = p.min(0), p.max(0)
        head = {"parts": parts, "sheet": self.sheet, "raw": sum(k["tris"] for k in parts.values()), "centre": [round(float(k), 5) for k in (lo+hi)/2], "size": [round(float(k), 5) for k in hi-lo]}
        for folder in ("models", "baked/models"):
            np.savez_compressed(OUT/folder/f"{name}.npz", **blob)
            (OUT/folder/f"{name}.json").write_text(json.dumps(head))
        return head["raw"], [round(float(k), 2) for k in lo], [round(float(k), 2) for k in hi]


def ears(P):
    """Cuts any outline, given against the clock, into triangles."""
    left, out = list(range(len(P))), []
    cross = lambda a, b, c: (b[0]-a[0])*(c[1]-a[1])-(b[1]-a[1])*(c[0]-a[0])
    while len(left) > 3:
        best = None
        for i in range(len(left)):
            a, b, c = left[i-1], left[i], left[(i+1) % len(left)]
            s = cross(P[a], P[b], P[c])
            if s <= 1e-9:
                if s > -1e-9:
                    best = (9, i, None)
                    break
                continue
            if any(k not in (a, b, c) and min(cross(P[a], P[b], P[k]), cross(P[b], P[c], P[k]), cross(P[c], P[a], P[k])) > -1e-9 for k in left):
                continue
            e = s/max(np.sum((P[a]-P[c])**2), 1e-9)
            if best is None or e > best[0]:
                best = (e, i, (a, b, c))
        if best is None:
            raise ValueError("this outline crosses itself")
        if best[2]:
            out.append(best[2])
        left.pop(best[1])
    return out+[tuple(left)]


def circle(x, y, r, n=14, a=0., b=360., flat=1.):
    full, n = abs(b-a) >= 359, round(n*1.7)
    return [(x+r*cos(math.radians(a+(b-a)*i/(n if full else n-1))), y+r*flat*sin(math.radians(a+(b-a)*i/(n if full else n-1)))) for i in range(n)]


def bent(pts, n=6):
    """A soft line through these points."""
    P = [np.array(p, "f8") for p in pts]
    P = [2*P[0]-P[1], *P, 2*P[-1]-P[-2]]
    out = []
    for a, b, c, d in zip(P, P[1:], P[2:], P[3:]):
        for i in range(n):
            t = i/n
            out.append(.5*(2*b+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3))
    return [tuple(p) for p in out+[P[-2]]]


def star(x, y, r, turn=90., inner=.45):
    return [(x+r*(1 if i % 2 == 0 else inner)*cos(math.radians(turn+36*i)), y+r*(1 if i % 2 == 0 else inner)*sin(math.radians(turn+36*i))) for i in range(10)]


class Pen:
    """Draws on one side of something, larger or smaller, and in one colour."""
    def __init__(self, mesh, face, cell, r, x=0., y=0., k=1., c=.03):
        self.m, self.f, self.cell, self.r, self.x, self.y, self.k, self.c = mesh, face, cell, r, x, y, k, c

    def at(self, pts):
        return [(self.x+p[0]*self.k, self.y+p[1]*self.k) for p in pts]

    def line(self, pts, close=False, r=1.):
        self.m.line(self.f, self.at(pts), self.r*r, self.cell, self.c, close)

    def fill(self, pts):
        self.m.shape(self.f, self.at(pts), self.cell, self.c)

    def dash(self, pts, on=.9, off=.55):
        self.m.dashes(self.f, self.at(pts), self.r, self.cell, self.c, on, off)

    def arrow(self, x0, x1, y=0., head=.9):
        self.line([(x0, y+.05), ((x0+x1)/2, y-.06), (x1, y)])
        self.line([(x1-head, y+head*.75), (x1+.1, y), (x1-head, y-head*.75)])


# The printed pictures of the front, each about 8 studs high around 0, 0.
def bell(p):
    p.line(bent([(-3.0, -2.3), (-2.5, -1.3), (-2.35, 1.0), (-1.4, 2.6), (0, 3.05), (1.4, 2.6), (2.35, 1.0), (2.5, -1.3), (3.0, -2.3)]))
    p.line([(-3.6, -2.4), (3.6, -2.4), (3.5, -3.3), (-3.5, -3.3)], True)
    p.line(circle(0, 3.75, .6, 10), True), p.fill(circle(0, -3.95, .75, 9, 180, 360))
    for s in (-1, 1):
        for r in (1.3, 2.2):
            p.line([(s*(2.2+r*cos(math.radians(a))), 2.3+r*sin(math.radians(a))) for a in (8, 30, 52, 74)])


def books_(p):
    p.line([(-7.2, -1.2), (-3.0, .6), (1.2, -.9), (-3.0, -2.9)], True)
    p.line([(-7.2, -1.2), (-7.4, -2.4), (-3.1, -4.2), (1.0, -2.1), (1.2, -.9)]), p.line([(-3.0, -2.9), (-3.1, -4.2)])
    p.line([(-6.9, -1.95), (-3.05, -3.6), (1.0, -1.5)], r=.6)
    p.dash(bent([(-3.0, .9), (-2.0, 2.9), (.4, 3.9), (3.0, 3.4), (4.6, 1.5)]), 1.0, .6)
    p.line([(3.6, 1.9), (4.8, 1.1), (5.3, 2.5)])
    p.line([(4.1, -1.7), (6.6, -.2), (7.5, -1.3), (5.1, -2.9)], True), p.line(circle(4.55, -2.3, .72, 9), True, .8)


def cart(p):
    p.line([(-4.4, 3.3), (-3.3, 3.3), (-2.0, -1.7), (3.0, -1.7)]), p.line([(-3.0, 2.3), (3.9, 2.3), (3.1, -.5), (-2.3, -.5)])
    for x in (-1.1, .6, 2.3):
        p.line([(x, 2.2), (x*.86+.1, -.45)], r=.75)
    p.line([(-2.65, .9), (3.5, .9)], r=.75), p.line([(-2.0, -1.7), (-2.3, -2.6), (3.1, -2.6)])
    for x in (-1.6, 2.5):
        p.line(circle(x, -3.45, .62, 10), True)


def toy(p):
    p.line(bent([(-7.0, -3.2), (-4.6, -2.0), (-3.4, .2), (-.6, 1.6), (1.6, 1.7)], 6)+bent([(2.0, 2.3), (5.4, 2.4), (6.4, 1.6), (6.5, -.2)], 6))
    teeth = [(6.5, -.2), (5.9, -1.1), (5.4, -.3), (4.7, -1.2), (4.2, -.4), (3.5, -1.2), (3.0, -.5), (2.0, -1.0)]
    p.line(teeth), p.line([(2.0, -1.0), (2.7, -2.4), (3.3, -1.7), (3.9, -2.5), (4.4, -1.8), (4.8, -2.9), (2.2, -3.4)])
    p.line([(2.2, -3.4), (.6, -3.1), (.4, -4.1), (-1.0, -4.1), (-1.2, -3.2), (-4.0, -3.4), (-7.0, -3.2)])
    p.fill(circle(3.5, 1.2, .42, 8)), p.fill(circle(5.7, 1.3, .2, 6))
    for x, y in ((-5.2, -1.9), (-4.1, -.5), (-2.9, .8), (-1.5, 1.5)):
        p.line([(x-.25, y+.1), (x-.2, y+1.3), (x+.9, y+.75)])
    p.line([(.6, 1.9), (.6, 3.0)])
    for s in (-1, 1):
        p.line(circle(.6+s*1.25, 3.7, 1.15, 12), True), p.line(circle(.6+s*1.25, 3.7, .4, 7), True, .7)


def hen(p):
    p.line(bent([(-3.9, 1.6), (-3.3, -.6), (-1.9, -2.3), (.3, -2.7), (2.2, -1.7), (2.8, .2), (2.6, 1.9), (1.7, 2.8), (.6, 2.3), (.1, 1.0), (-1.2, .3), (-2.5, .6), (-3.9, 1.6)], 6))
    p.line([(2.7, 1.6), (3.6, 1.1), (2.75, .7)]), p.fill(circle(1.7, 1.6, .28, 7)), p.line(bent([(.8, 2.7), (.9, 3.6), (1.5, 3.1), (1.9, 3.8), (2.3, 2.7)], 2))
    p.line(bent([(-1.6, -.5), (-.6, -1.4), (.6, -.7)], 3), r=.8)
    for x in (-.7, .9):
        p.line([(x, -2.7), (x+.1, -3.7), (x+.8, -3.7)]), p.line([(x+.1, -3.7), (x-.5, -3.9)])
    for y, x in ((-1.6, -6.6), (-2.5, -7.2), (-3.4, -6.4)):
        p.line([(x, y), (x+2.3, y)], r=.8)
    for a in (35, 62, 89):
        q = math.radians(a)
        p.line([(3.0+1.3*cos(q), 2.5+1.3*sin(q)), (3.0+2.8*cos(q), 2.5+2.8*sin(q))])


def lunch(p):
    p.line([(-4.2, 1.5), (-3.8, 2.0), (3.8, 2.0), (4.2, 1.5), (4.2, -3.1), (3.8, -3.6), (-3.8, -3.6), (-4.2, -3.1)], True)
    p.line([(-4.1, .5), (-2.9, .5)]), p.line([(-1.5, .5), (4.1, .5)]), p.line(circle(-2.2, .45, .62, 10), True)
    p.line([(-2.2, 2.1), (-1.9, 3.4), (1.9, 3.4), (2.2, 2.1)]), p.line([(-1.4, 2.1), (-1.2, 2.6), (1.2, 2.6), (1.4, 2.1)])


def this_way(p, r=1.):
    """Two arrows in a frame: this side up."""
    p.line([(-4.6, -4.3), (4.6, -4.3), (4.6, 4.5), (-4.6, 4.5)], True, r)
    for x in (-2, 2):
        p.fill([(x-.55, -1.9), (x+.55, -1.9), (x+.55, 1.0), (x+1.6, 1.0), (x, 3.3), (x-1.6, 1.0), (x-.55, 1.0)])
    p.fill([(-3.5, -3.2), (3.5, -3.2), (3.5, -2.55), (-3.5, -2.55)])


def umbrella(p):
    p.line(bent([(-3.4, .2), (-2.6, 2.2), (0, 3.2), (2.6, 2.2), (3.4, .2)])+bent([(3.4, .2), (2.3, .75), (1.15, .2), (0, .8), (-1.15, .2), (-2.3, .75), (-3.4, .2)], 2)[1:-1], True)
    p.line(bent([(0, .7), (0, -2.4), (.5, -3.1), (1.2, -2.9), (1.4, -2.2)], 3))
    for x, y in ((-2.6, 4.4), (-.4, 4.9), (1.9, 4.5)):
        p.line([(x, y), (x-.5, y-1.0)], r=.8)


def glass(p):
    p.line([(-1.9, 3.4), (1.9, 3.4), (1.6, .8), (.3, -.5), (.3, -2.6), (1.5, -3.2), (-1.5, -3.2), (-.3, -2.6), (-.3, -.5), (-1.6, .8)], True)
    p.line([(.4, 3.3), (-.2, 2.1), (.6, 1.6), (0, .5)], r=.8)


def round_again(p):
    for k in range(3):
        g = math.radians(120*k)
        turn = lambda q: (q[0]*cos(g)-q[1]*sin(g), q[0]*sin(g)+q[1]*cos(g))
        p.line([turn(q) for q in ((-1.0, 2.9), (.9, 2.9), (2.2, .7))]), p.line([turn(q) for q in ((1.1, 1.0), (2.35, .45), (2.95, 1.75))])


# ---------------------------------------------------------------------------------------------------------------------------------------------------
WALL, HIGH = Face((0, 0, 0), X, Y), 18                                 # local: 0 is the surface of the server's wall, and the middle of the room


def raw(m, half, top0, top1, cell="card1"):
    """The bare cardboard of the box above what is painted."""
    low = min(top0, top1)-.5
    m.cover(WALL, -half, low, half, HIGH, cell, (11, 2.2), .05)


def panel_edge(m, half, top0, top1, out, light="light1", dark="dark1"):
    """The upper edge of the painted board: rubbed light, with its thickness, and a shadow on the cardboard behind it."""
    n = max(2, round(half/3))
    y = lambda a: top0+(top1-top0)*(a+half)/(2*half)+.05*sin(a*1.3+top0)
    for i in range(n):
        a, b = -half+2*half*i/n, -half+2*half*(i+1)/n
        m.quad([WALL(a, y(a)-.24, out+.02), WALL(b, y(b)-.24, out+.02), WALL(b, y(b), out+.02), WALL(a, y(a), out+.02)], light)
        m.quad([WALL(a, y(a), out+.02), WALL(b, y(b), out+.02), WALL(b, y(b), .05), WALL(a, y(a), .05)], light)
        m.quad([WALL(a, y(a)-.29, out+.015), WALL(b, y(b)-.29, out+.015), WALL(b, y(b)-.2, out+.015), WALL(a, y(a)-.2, out+.015)], dark)


def planks(kind, half, top0, top1, wide=2.5):
    m = Mesh("Shell_1")
    raw(m, half, top0, top1)
    n = round(2*half/wide)
    order = [0, 1, 2, 3, 1, 0, 3, 2]
    for i in range(n):
        a, b = -half+2*half*i/n, -half+2*half*(i+1)/n
        t = [top0+(top1-top0)*(k+half)/(2*half)-.1 for k in (a, b)]
        out = .14+.025*(i*7 % 3)
        m.quad([WALL(a, 0, out), WALL(b, 0, out), WALL(b, t[1], out), WALL(a, t[0], out)], f"{kind}{order[i % 8]}", flip=i//8 % 2)
        for s, k, y in ((-1, a, t[0]), (1, b, t[1])):                   # where one stands out further than the next
            side = [WALL(k, 0, .1), WALL(k, 0, out), WALL(k, y, out), WALL(k, y, .1)]
            m.quad(side if s > 0 else side[::-1], "dark1")
    panel_edge(m, half, top0, top1, .19)
    return m


def corner_tape(m, half, top0, top1, where=((-1, .9), (1, .9)), cell="tape1"):
    """Strips that hold the painted board on the box."""
    for s, x in where:
        a = s*(half-x) if x < half else 0
        y = top0+(top1-top0)*(a+half)/(2*half)
        k = .09*s
        m.tape([WALL(a+k*6, y+1.15, .05), WALL(a+k, y+.1, .2), WALL(a-k*3, y-1.3, .21)], 1.5, (1, 0, 0), cell)


def wall_reception():
    m = planks("violet", 20, 16.3, 15.7)
    corner_tape(m, 20, 16.3, 15.7), corner_tape(m, 20, 16.3, 15.7, ((1, 9.),))
    f = Face(WALL(18.2, 6.4, .2), (cos(.06), sin(.06), 0), (-sin(.06), cos(.06), 0))              # the yellow note beside the lamp
    m.rect(f, -.8, -.8, .8, .8, "note", .03)
    for k in (.35, 0, -.35):
        m.line(f, [(-.5, k), (.1, k+.03), (.45, k-.02)], .045, "dark1", .05)
    return m


def wall_books():
    half, t0, t1 = 26, 15.5, 16.2
    m = Mesh("Shell_1")
    raw(m, half, t0, t1)
    for i in range(5):
        a, b = -half+2*half*i/5, -half+2*half*(i+1)/5
        t = [t0+(t1-t0)*(k+half)/(2*half)-.1 for k in (a, b)]
        m.quad([WALL(a, 0, .16), WALL(b, 0, .16), WALL(b, t[1], .16), WALL(a, t[0], .16)], "night", flip=i % 2)
    for a in (-11.5, 9.5):                                            # where two boards meet
        m.line(WALL, [(a, 0), (a+.05, 8), (a-.03, 15.3)], .05, "dark1", .17, ends=False), m.line(WALL, [(a+.11, 0), (a+.15, 8), (a+.07, 15.3)], .035, "blue", .17, ends=False)
    panel_edge(m, half, t0, t1, .18)
    corner_tape(m, half, t0, t1, ((1, .9), (-1, 14.5), (1, 16.5)))
    p = lambda x, y, k=1., r=.1: Pen(m, WALL, "chalk", r, x, y, k, .18)
    q = p(-20.3, 11.6, .62)                                            # an open book with stars over it
    q.line(bent([(0, -1.6), (-1.8, -1.0), (-4, -1.6)], 4)+[(-4, 1.3)]+bent([(-4, 1.3), (-1.8, 1.9), (0, 1.3)], 4)), q.line(bent([(0, -1.6), (1.8, -1.0), (4, -1.6)], 4)+[(4, 1.3)]+bent([(4, 1.3), (1.8, 1.9), (0, 1.3)], 4)), q.line([(0, 1.3), (0, -1.6)])
    for y in (.5, -.2):
        q.line([(-3.3, y-.1), (-1.8, y+.25), (-.7, y)], r=.7), q.line([(3.3, y-.1), (1.8, y+.25), (.7, y)], r=.7)
    p(-22.6, 13.9).line(star(0, 0, .75, 80), True), p(-18.2, 14.0, .8).line(star(0, 0, .75, 100), True)
    q = p(-9.2, 11.4)                                                 # how to get from book to book
    q.line([(-3.2, -3.0), (3.0, -3.0)]), q.line([(-3.0, -2.9), (-3.0, -1.7), (-1.2, -1.7), (-1.2, -2.9)]), q.line([(.9, -2.9), (.9, -.9), (2.7, -.9), (2.7, -2.9)])
    q.dash(bent([(-2.1, -1.4), (-1.4, .9), (.2, 1.5), (1.5, .8), (1.8, -.4)]), .5, .35), q.line([(1.3, .1), (1.82, -.55), (2.3, .15)])
    q = p(10.6, 11.7)                                                  # a lamp: a good idea
    q.line(bent([(-.5, -1.1), (-.65, -.3), (-1.3, .6), (-.95, 1.8), (0, 2.25), (.95, 1.8), (1.3, .6), (.65, -.3), (.5, -1.1)], 3)), q.line([(-.5, -1.1), (.5, -1.1)]), q.line([(-.4, -1.55), (.4, -1.55)])
    for a in (20, 55, 90, 125, 160):
        q.line([(2.0*cos(math.radians(a)), .8+2.0*sin(math.radians(a))), (2.7*cos(math.radians(a)), .8+2.7*sin(math.radians(a)))])
    q = p(19.4, 11.9)                                                  # a paper plane and its way
    q.line([(3.6, 1.9), (-.4, .9), (1.0, .1)], True), q.line([(1.0, .1), (1.3, -1.0), (1.9, .55)]), q.line([(3.6, 1.9), (1.0, .1)])
    q.dash(bent([(-.6, .4), (-2.4, -.9), (-3.6, .3), (-2.5, 1.3), (-1.7, -.2), (-3.2, -2.3), (-5.4, -2.6)]), .5, .4)
    q = p(20.5, 6.0)                                                   # so many are done
    for k in range(4):
        q.line([(k*.6, 0), (k*.6+.1, 1.7)])
    q.line([(-.4, .3), (2.3, 1.4)])
    q = p(-20.8, 5.2)
    q.line([(0, 0), (.6, -.7), (2.0, 1.2)]), p(-16.4, 5.4).line(circle(0, 0, .8, 12), True)
    return m


def house(m, x, y, w, h, out, kind, windows, roof=0., tall=1.5):
    """One of the painted town houses: a cut-out board in front of the sky."""
    body = [(x, y), (x+w, y), (x+w, y+h)]+([(x+w/2, y+h+roof)] if roof else [])+[(x, y+h)]
    grow = [(x-.18, y), (x+w+.18, y), (x+w+.18, y+h+.16)]+([(x+w/2, y+h+roof+.24)] if roof else [])+[(x-.18, y+h+.16)]
    m.shape(WALL, grow, "light1", out-.05, .03), m.shape(WALL, body, kind, out, .05, "light1")
    c = out+.065
    cols, rows = windows
    for i in range(cols):
        for j in range(rows):
            a, b = x+w*(i+.5)/cols, y+h-1.5-(tall+1.0)*j
            if b-tall < y+.3:
                continue
            m.rect(WALL, a-.62, b-tall, a+.62, b, "blue", c)
            m.rect(WALL, a-.05, b-tall, a+.05, b, kind, c+.01), m.rect(WALL, a-.62, b-tall*.5-.05, a+.62, b-tall*.5+.05, kind, c+.01)
    if not roof:
        m.rect(WALL, x-.3, y+h-.32, x+w+.3, y+h+.12, "ochre" if kind == "yellow" else "yellow", c+.02)


def cloud(m, x, y, k, kind="cloud"):
    pts = bent([(-2.6, 0), (-2.9, .8), (-1.9, 1.3), (-1.3, 2.1), (0, 2.2), (.8, 1.6), (1.9, 1.7), (2.3, .9), (2.9, .6), (2.6, 0)], 3)
    m.shape(WALL, [(x+a*k, y+b*k) for a, b in pts], kind, .1, .04, "light1")


def wall_shop():
    half, t0, t1 = 28, 16.5, 16.0
    m = Mesh("Shell_1")
    raw(m, half, t0, t1)
    for i in range(10):
        a, b = -half+5.6*i, -half+5.6*(i+1)
        t = [t0+(t1-t0)*(k+half)/(2*half)-.1 for k in (a, b)]
        m.quad([WALL(a, 0, .1), WALL(b, 0, .1), WALL(b, t[1], .1), WALL(a, t[0], .1)], "town", flip=i % 2)
    panel_edge(m, half, t0, t1, .13)
    for x, y, k, c in ((-24.5, 13.2, .75, "cloud"), (-17.5, 12.4, .5, "pink"), (18.2, 13.1, .8, "cloud"), (24.6, 11.7, .65, "pink"), (5.5, 10.4, .6, "cloud"), (-6.5, 10.6, .5, "pink")):
        cloud(m, x, y, k, c)
    for x, w, h, kind, win, roof in ((-20.6, 5.4, 9.6, "ochre", (2, 3), 0), (-9.2, 5.0, 8.4, "ochre", (2, 3), 1.6), (1.2, 5.6, 9.3, "ochre", (2, 3), 0), (13.6, 5.2, 8.6, "ochre", (2, 3), 1.5), (22.2, 4.6, 9.4, "ochre", (2, 3), 0)):
        house(m, x, 0, w, h, .13, kind, win, roof)
    for x, w, h, kind, win, roof in ((-27.6, 7.6, 11.4, "yellow", (3, 4), 0), (-15.6, 6.6, 7.0, "yellow", (3, 2), 2.0), (-4.6, 6.2, 11.0, "yellow", (2, 4), 0), (6.4, 7.6, 7.2, "yellow", (3, 2), 0), (18.4, 4.4, 7.0, "yellow", (2, 2), 1.7), (25.0, 2.8, 8.2, "yellow", (1, 3), 0)):
        house(m, x, 0, w, h, .2, kind, win, roof)
    corner_tape(m, half, t0, t1)
    return m


def wall_toys():
    m = planks("dusk", 26, 15.8, 16.4)
    corner_tape(m, 26, 15.8, 16.4, ((1, .9), (1, 18.)))
    q = Pen(m, WALL, "chalk", .09, 13.5, 8.6, .55, .215)                       # somebody drew how the toy works
    for s in (-1, 1):
        q.line(circle(s*1.6, 3.2, 1.5, 14), True), q.line(circle(s*1.6, 3.2, .55, 8), True)
    q.line([(-.35, 2.0), (-.35, -3.4), (.35, -3.4), (.35, -2.9), (1.5, -2.9), (1.5, -2.2), (.35, -2.2), (.35, -1.6), (1.2, -1.6), (1.2, -.9), (.35, -.9), (.35, 2.0)])
    q.line([(3.9*cos(math.radians(a)), 2.6+3.9*sin(math.radians(a))) for a in range(150, 29, -12)]), q.line([(2.3, 5.1), (3.45, 4.5), (3.7, 5.9)])   # which way it is wound
    toy(Pen(m, WALL, "chalk", .09, -11.5, 9.6, .62, .215))
    for x, y in ((21.2, 5.4),):                                            # a repaired spot
        m.tape([WALL(x-1.5, y-.5, .2), WALL(x+1.5, y+.3, .2)], 1.3, (-.18, .98, 0), "tape1"), m.tape([WALL(x-1.2, y+1.0, .215), WALL(x+1.4, y-1.1, .215)], 1.14, (.6, .8, 0), "tape1")
    return m


def wall_yard():
    half, t0, t1 = 22, 16.2, 15.6
    m = Mesh("Shell_1")
    raw(m, half, t0, t1)
    for i in range(7):
        a, b = -half+2*half*i/7, -half+2*half*(i+1)/7
        t = [t0+(t1-t0)*(k+half)/(2*half)-.1 for k in (a, b)]
        m.quad([WALL(a, 0, .1), WALL(b, 0, .1), WALL(b, t[1], .1), WALL(a, t[0], .1)], "sky", flip=i % 2)
    panel_edge(m, half, t0, t1, .13), corner_tape(m, half, t0, t1)
    for x, y, k, c in ((-13.5, 13.5, .62, "cloud"), (1.5, 13.7, .5, "cloud"), (15.0, 13.3, .62, "cloud"), (-20.2, 8.3, .42, "cloud"), (20.2, 9.6, .4, "cloud")):
        cloud(m, x, y, k, c)
    for x, y, k in ((-6.5, 14.4, .7), (-4.6, 13.9, .5), (8.2, 14.5, .6)):       # birds
        Pen(m, WALL, "dark1", .07, x, y, k, .13).line(bent([(-1.2, .5), (-.5, .6), (0, 0), (.5, .6), (1.2, .5)], 3))
    return m


def wall_capsule():
    half = 24
    m = Mesh("Shell_2")
    for i in range(4):
        a = -half+12*i
        m.crop(WALL, a, 0, a+12, HIGH, "card", .05, 22.)
    for a in (-12, 0, 12):                                                # folds
        m.line(WALL, [(a, 0), (a+.04, 9), (a-.02, 17.9)], .05, "ink", .06, ends=False), m.line(WALL, [(a+.1, 0), (a+.14, 9), (a+.08, 17.9)], .04, "light", .06, ends=False)
    this_way(Pen(m, WALL, "red", .2, 16.6, 11.6, .75, .07)), umbrella(Pen(m, WALL, "ink", .15, -17.8, 11.4, .8, .07)), glass(Pen(m, WALL, "ink", .15, -10.6, 11.8, .8, .07))
    q = Pen(m, WALL, "ink", .15, 2.4, 11.6, 1., .07)                          # where the box is going
    q.line(bent([(0, 3.0), (1.3, 1.3), (1.4, -1.2), (.8, -2.0), (-.8, -2.0), (-1.4, -1.2), (-1.3, 1.3), (0, 3.0)], 4)), q.line(circle(0, .5, .55, 10), True)
    q.line([(1.4, -.6), (2.4, -2.2), (1.0, -1.9)]), q.line([(-1.4, -.6), (-2.4, -2.2), (-1.0, -1.9)])
    for x in (-.5, 0, .5):
        q.line([(x, -2.5), (x*1.2, -3.4-.5*(x == 0))])
    Pen(m, WALL, "ink", .13, 6.4, 13.4, 1., .07).line(star(0, 0, .9, 80), True), Pen(m, WALL, "ink", .13, -2.2, 14.2, 1., .07).line(star(0, 0, .7, 100), True), Pen(m, WALL, "ink", .13, 6.2, 9.2, .8, .07).line(star(0, 0, .8, 60), True)
    m.tape([WALL(-23.2, 15.2, .07), WALL(-20.9, 14.2, .07)], 1.5, (.4, .92, 0), "tape"), m.tape([WALL(23.4, 6.4, .07), WALL(20.9, 7.2, .07)], 1.4, (.3, -.95, 0), "tape2")
    return m


FLOOR, MID = Face((0, 0, 0), X, minus(Z)), 18                               # local: 0 is the floor of the server


def rim(m, half, cell):
    """A hair of height, because Studio cannot scale a mesh that has none."""
    for o, a, l in (((0, 0, MID), X, half), ((0, 0, -MID), minus(X), half), ((half, 0, 0), minus(Z), MID), ((-half, 0, 0), Z, MID)):
        m.rect(Face(o, a, Y), -l, 0, l, .03, cell, 0, part=(0, 0, 1, .05))
    return m


def floor(cell, half):
    m = Mesh("Shell_1")
    m.cover(FLOOR, -half, -MID, half, MID, cell, (13, 12), .03)
    return rim(m, half, cell)


def floor_boards():
    m = Mesh("Shell_1")
    rows = 14
    for j in range(rows):
        b0, b1 = -MID+2*MID*j/rows, -MID+2*MID*(j+1)/rows
        cuts = [-26]+[-26+v+(j*5 % 11)-4 for v in (13, 27, 41)]+[26]
        for i, (a0, a1) in enumerate(zip(cuts, cuts[1:])):
            m.rect(FLOOR, a0, b0, a1, b1, f"board{(j*2+i*3) % 5}", .03, flip=(i+j) % 2)
    return rim(m, 26, "board0")


def floor_tiles():
    m = Mesh("Shell_1")
    for i in range(14):
        for j in range(9):
            m.rect(FLOOR, -28+4*i, -18+4*j, -24+4*i, -14+4*j, f"tile{(i+j) % 2*2+(i*3+j*5)//2 % 2}", .03, flip=(i*5+j*3) % 8)
    return rim(m, 28, "tile0")


def divider(kind):
    """The wall beside a door, 14 long and 12 high. It can be turned around, both of its ends are the same."""
    m = Mesh("Shell_2")
    m.rnd = np.random.default_rng(20+kind)
    out, high, half = .55, 12, 7
    left, right = Face((-out, 0, 0), Z, Y), Face((out, 0, 0), minus(Z), Y)
    for f in (left, right):
        m.crop(f, -half, 0, half, high, "card", 0, 24.)
        m.line(f, [(-half, 2.6+kind*.5), (0, 2.66+kind*.5), (half, 2.58+kind*.5)], .035, "ink", .01, ends=False), m.line(f, [(-half, 2.7+kind*.5), (0, 2.76+kind*.5), (half, 2.68+kind*.5)], .03, "light", .01, ends=False)   # a fold
    m.edge(Face((0, high, 0), minus(Z), minus(X)), -half, half, 1.14, .2, kind*2.2+1, 3.5, sides=(.35, .35))
    for s in (-1, 1):
        m.edge(Face((0, 0, s*half), (0, -1, 0) if s > 0 else Y, X), *((-high, 0) if s > 0 else (0, high)), 1.14, 0, 1, 12, sides=(.25, .25))
    draw = lambda f, x, y, k, cell="ink", r=.13: Pen(m, f, cell, r, x, y, k, .02)
    if kind:
        umbrella(draw(left, -2.4, 7.6, .6)), round_again(draw(left, 3.4, 7.3, .62)), this_way(draw(right, .2, 7.2, .58, "red", .16))
        for z in (-4.2, 3.0):
            m.tape([(-out, 10.9, z), (-out, 12.0, z+.1), (out, 12.2, z+.15), (out, 10.6, z+.3)], 1.5, (0, 0, -1), "tape", .12)
    else:
        glass(draw(left, -3.2, 7.4, .62)), draw(left, 2.9, 7.4, 1.).line(star(0, 0, 1.6, 80), True), round_again(draw(right, 2.6, 7.3, .66)), umbrella(draw(right, -3.2, 7.3, .58))
        m.tape([(-out, 10.4, .6), (-out, 12.0, .5), (out, 12.2, .4), (out, 11.0, .2)], 1.6, (0, 0, -1), "tape2", .12)
        m.tape([(-out, 4.0, -5.6), (-out, 5.6, -4.6)], 1.2, (0, .5, .86), "tape", .03)
    return m


def lintel():
    """Over a door. 0 is its lower edge, 9 studs over the floor."""
    m = Mesh("Shell_2")
    out, half, high = .55, 4, 3
    for f in (Face((-out, 0, 0), Z, Y), Face((out, 0, 0), minus(Z), Y)):
        m.crop(f, -half, 0, half, high, "card", 0, 24.)
        q = Pen(m, f, "ink", .12, 0, 1.45, .8, .02)
        if f.a[2] > 0:                                              # from this side one goes on through the door, as on its flaps
            for b in (-.75, .25):
                q.line([(-1.5, b-.35), (0, b+.55), (1.5, b-.35)])
        else:
            q.line(star(0, .1, 1.1, 85), True)
    m.rect(Face((0, 0, 0), X, Z), -out, -half, out, half, "light", 0)
    m.edge(Face((0, high, 0), minus(Z), minus(X)), -half, half, 1.14, .2, 5, 4, sides=(.35, .35))
    for z in (-half, half):
        for s in (-1, 1):
            p = [(s*out, .6, z-.9), (s*out, .75, z+.9)]
            m.tape(p, 1.0, (0, -s, 0), "tape2", .03)
        m.tape([(-out, 2.0, z), (-out, 3.02, z), (out, 3.02, z), (out, 1.8, z+.1)], 1.5, (0, 0, -1), "tape", .15)
    return m


def box_front():
    """The long outside with the printed pictures. 0 is the table, the floor of the rooms is 9 higher."""
    m = Mesh("Shell_2")
    half, top = ALL/2, 13
    f, inside, up = Face((0, 0, .55), X, Y), Face((0, 0, -.55), minus(X), Y), Face((0, top, 0), X, minus(Z))
    m.cover(f, -half, 0, half, top, "front", (29.2, 13), 0, False)
    n = 20
    for i in range(n):
        a = -half+ALL*i/n
        m.crop(inside, a, 9, a+ALL/n, top, "card", 0, 22.)
    m.edge(up, -half, half, 1.14, .3, 2, 4, sides=(.35, .45))
    for i in range(1, 10):                                                # folds
        a = -half+29.2*i+2*sin(i*2)
        if i in (3, 7):
            m.line(f, [(a, 0), (a+.05, 6), (a, 12.6)], .05, "ink", .03, ends=False), m.line(f, [(a+.12, 0), (a+.17, 6), (a+.12, 12.6)], .05, "light", .03, ends=False)
    at = lambda px: (px-45)/1190*ALL-half                                  # from where it is in the concept picture
    y, k = 6.9, 1.02
    pen = lambda x, r=.2, cell="ink", size=k: Pen(m, f, cell, r, x, y, size, .05)
    spots = [(282, bell), (418, books_), (556, cart), (690, toy), (826, hen), (948, lunch)]
    for px, draw in spots:
        draw(pen(at(px)))
    for px in (346, 492, 622, 766, 884):
        Pen(m, f, "ink", .22, at(px), y, 1., .05).arrow(-3.4, 3.2, 0, 1.3)
    pen(at(184), .2).line([(a, b) for a, b in star(0, 0, 3.3, 80)], True), pen(at(1079), .2).line(star(0, 0, 3.0, 100), True)
    this_way(Pen(m, f, "red", .26, at(1190), y+.1, 1.12, .05))
    x0, x1 = at(925), at(1062)                                              # hazard tape along the bottom
    m.rect(f, x0, .15, x1, 2.55, "black", .04)
    for i in range(9):
        a = x0+(x1-x0)*i/9
        m.quad([f(a+.1, .15, .06), f(a+1.9, .15, .06), f(min(x1, a+3.7), 2.55, .06), f(a+1.9, 2.55, .06)], "hazard")
    for (px, s, w) in ((170, .15, 3.4), (625, -.1, 4.6), (900, .1, 3.2)):           # tape over the edge, and below
        a = at(px)
        m.tape([(a-s, 11.9, -.56), (a, 13.25, -.58), (a, 13.25, .58), (a+s, 11.6, .56), (a+s*2, 10.3, .57)], w, (1, 0, 0), "tape", .2)
    m.tape([(at(590)-2.8, 1.0, .56), (at(590)+2.8, 1.35, .56)], 1.8, (0, 1, 0), "tape2", .04), m.tape([(at(76), 9.6, .56), (at(76)+.1, 6.6, .56)], 2.4, (1, 0, 0), "tape2", .04)
    for s in (-1, 1):                                                        # around the corners
        for b, w in ((10.2, 2.0), (3.2, 2.4)):
            m.tape([f(v, b+.12*s*i, .1) for i, v in enumerate(sorted((s*(half+1.0), s*(half-1.2), s*(half-3.4))))], w, (0, 1, 0), "tape2", .04)
    for (a, b, c, d) in ((at(66), 9.2, at(80), 5.4), (at(68), 3.7, at(94), 4.5)):        # two staples
        q, r = np.array([a, b]), np.array([c, d])
        m.line(f, [tuple(q), tuple((q+r)/2), tuple(r)], .2, "steel", .1), m.line(f, [(a+.1, b-.25), (c+.1, d-.25)], .2, "black", .07)
    return m


def box_end(side):
    """One short end of the box, from the table to its upper edge, which rises towards the back. side: -1 at the entrance, 1 behind the capsule."""
    m = Mesh("Shell_2")
    m.rnd = np.random.default_rng(40+side)
    out, half, top, high, bend = .55, 19, 21, 27.2, -7.
    f = Face((side*out, 0, 0), Z if side < 0 else minus(Z), Y)
    g = Face((-side*out, 0, 0), minus(Z) if side < 0 else Z, Y)
    for i in range(3):
        a = -half+2*half*i/3
        for j, b in enumerate((0, 10.5)):
            m.crop(f, a, b, a+2*half/3, b+10.5, "card", 0, 22.)
        m.crop(g, a, 9, a+2*half/3, top, "card", 0, 22.)
    for s, face in ((side, f), (-side, g)):
        z = lambda v: v if face.a[2] > 0 else -v
        m.shape(face, [(z(-half), top), (z(bend), top), (z(-half), high)], "card", 0)
    up, l = np.array([0, high-top, -half-bend]), math.hypot(high-top, half+bend)
    m.edge(Face((0, top, bend), up/l, minus(X)), 0, l, 1.14, .12, 3, 3.4, sides=(.35, .35))
    m.edge(Face((0, top, 0), minus(Z), minus(X)), -half, -bend, 1.14, .22, 4, 4, sides=(.35, .35))
    m.edge(Face((0, 0, half), (0, -1, 0), X), -top, 0, 1.14, 0, 1, 7, sides=(.3, .3))
    p = lambda x, y, k, cell="ink", r=.24: Pen(m, f, cell, r, x, y, k, .04)
    if side < 0:
        round_again(p(-4, 10.5, 1.5)), umbrella(p(8.5, 10.5, 1.2))
    else:
        glass(p(5, 10.5, 1.3)), this_way(p(-8, 10.6, 1.14, "red", .28))
    b = lambda v: top if v > bend else top+(bend-v)*(high-top)/(bend+half)
    for v in (-12., 8.):
        m.tape([(-out, b(v)-2.0, v+.3), (-out, b(v)+.1, v), (out, b(v)+.1, v), (out, b(v)-2.3, v-.2)], 2.4, (0, 0, -1), "tape", .2)
    return m


def box_top():
    """The edge of the box behind the rooms, where the boss walks. 0 is 16 studs over the floor, the edge is at 2."""
    m = Mesh("Shell_2")
    half = ALL/2
    flat = Face((0, 2, 0), X, minus(Z))
    for i in range(20):
        a = -half+ALL*i/20
        m.crop(flat, a, -2.25, a+ALL/20, 3.3, "card", .03, 22.)                        # z from 2.25 to -3.3: the plate behind the wall
    m.edge(Face((0, 2, 2.75), X, minus(Z)), -half, half, 1.16, .22, 6, 4, sides=(.45, 0))
    f, n = Face((0, 0, 3.35), X, Y), 36                                      # the plate is cardboard as well: its open side looks to the front
    for i in range(n):
        a, b = -half+ALL*i/n, -half+ALL*(i+1)/n
        m.rect(f, a, 1.28, b, 2.02, "wave", 0, part=(0, 0, 1, 1), flip=i % 2)
        m.rect(f, a, 1.16, b, 1.3, "light", .03), m.quad([f(a, 1.16, .03), f(a, 1.16, 0), f(b, 1.16, 0), f(b, 1.16, .03)], "light")
    for a, w in ((-122, 3.), (-62, 3.6), (4, 3.), (64, 3.4), (128, 3.)):
        m.tape([(a+.4, 2.03, -.4), (a, 2.34, 2.2), (a-.1, 2.34, 3.4), (a-.2, 1.0, 3.42), (a-.4, .25, 3.4)], w, (1, 0, 0), "tape", .1)
    return m


def window(wide, posts):
    """The large window of the office. 0 is the floor of the office, the table top is at 137."""
    m = Mesh("Shell_2")
    sill, high = 126, 420
    m.box((-wide/2, 0, -2), (wide/2, sill, 2), "wall", "below back")
    m.box((-wide/2, sill, -6), (wide/2, sill+7, 9), "frame", "back")
    m.box((-wide/2, sill-3, 2), (wide/2, sill, 5), "wall", "back top")
    m.box((-wide/2, high-26, -5), (wide/2, high, 5), "frame", "back top")
    for x, w in posts:
        y0, y1 = sill+7, high-26
        m.box((x-w/2, y0, -5), (x+w/2, y1, 4), "frame", "back top below")
        m.box((x-w*.3, y0, 4), (x+w*.3, y1, 6.5), "wall", "back top below")
        for s in (-1, 1):                                                   # thin light along the post
            a = x+s*(w/2+1.1)
            for p in (((a-.8, y0, -1), (a+.8, y1, 4.5)),):
                (ax, ay, az), (bx, by, bz) = p
                for q in ([(ax, ay, bz), (bx, ay, bz), (bx, by, bz), (ax, by, bz)], [(bx, ay, bz), (bx, ay, az), (bx, by, az), (bx, by, bz)], [(ax, ay, az), (ax, ay, bz), (ax, by, bz), (ax, by, az)]):
                    m.add(q, None, "violet")
    a, b = -wide/2, wide/2
    m.add([(a, sill+7.2, 9.1), (b, sill+7.2, 9.1), (b, sill+8.4, 8.4), (a, sill+8.4, 8.4)], None, "violet")
    return m


SHELL = {
    "WallReception": wall_reception, "WallBooks": wall_books, "WallShop": wall_shop, "WallToys": wall_toys, "WallYard": wall_yard, "WallCapsule": wall_capsule,
    "FloorReception": lambda: floor("floorA", 20), "FloorBooks": floor_boards, "FloorShop": floor_tiles, "FloorToys": lambda: floor("asphalt", 26), "FloorYard": lambda: floor("asphalt", 22), "FloorCapsule": lambda: floor("floorA", 24),
    "DividerA": lambda: divider(0), "DividerB": lambda: divider(1), "DoorTop": lintel, "BoxFront": box_front, "BoxEndLeft": lambda: box_end(-1), "BoxEndRight": lambda: box_end(1), "BoxTop": box_top,
    "OfficeWindow": lambda: window(840, ((-413, 14), (-150, 18), (130, 14), (413, 14))), "OfficeWindowSide": lambda: window(520, ((-253, 14), (-60, 18), (120, 14), (253, 14))),
}

if __name__ == "__main__":
    for s in PAIR:
        s.save(OUT/"baked/textures")
    total = 0
    for name, make in SHELL.items():
        mesh = make()
        tris, lo, hi = mesh.save(name)
        total += tris
        print(f"{name:<18}{tris:>6}  from {lo} to {hi}")
    print(total, "triangles")

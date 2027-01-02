"""Pictures of the letter opener. Run `flare bake vfx/GearOpener`.

OpenSeam is the floor as it opens, its length down the picture, and it can be laid end to end. OpenCut is the one clean line in a wall, along
a beam. OpenSliver are four torn slivers of paper. OpenSwing is the stroke of the blade round whoever swings it, seen from above. OpenLetter
are four small envelopes that have been opened, for the many far behind it."""
import math
import pathlib
import runpy

import numpy as np
from PIL import Image, ImageDraw

from flare.bake import output_dir

out = output_dir()
ink = runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1]/"GearStamp/ink.py"))
globals().update({k: v for k, v in ink.items() if not k.startswith("__")})


def grain(h, w, sy, sx, seed, wrap=False):
    small = np.random.default_rng(seed).random((sy, sx)).astype(np.float32)
    if wrap:
        big = np.asarray(Image.fromarray(np.vstack([small]*3)).resize((w, h*3), Image.BICUBIC))
        return big[h:2*h]
    return np.asarray(Image.fromarray(small).resize((w, h), Image.BICUBIC))


def px(c, k=255):
    return tuple(int(v*255) for v in rgb(c))+(k,)


def solid(c, h, w):
    return np.broadcast_to(rgb(c), (h, w, 3)).copy()


# The seam in the floor: light in the crack, a torn pale lip on both sides, a dark line, and its light on the tiles
w, h = 768, 1536
yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
middle = w/2+13*(grain(h, w, 5, 2, 3, True)-.5)+10*(grain(h, w, 17, 2, 4, True)-.5)
x = xx-middle
left, right = (20+34*grain(h, w, 23, 2, s, True)+16*grain(h, w, 71, 2, s+1, True) for s in (7, 11))
lip = np.where(x < 0, left, right)
d_ = np.abs(x)
crack = 9+7*grain(h, w, 31, 2, 15, True)
glow = np.exp(-(d_/w*2/.34)**1.4)*.62
c, k = solid("#ffdc96", h, w), glow
def lay(c, k, tone, m):
    return c*(1-m[..., None])+rgb(tone)*m[..., None], np.maximum(k, m)
c, k = lay(c, k, "#5d452c", smooth(d_, lip+13, lip+6)*.85)
c, k = lay(c, k, "#f3d9a6", smooth(d_, lip+3, lip-3))
c, k = lay(c, k, "#fff3d6", smooth(d_, lip*.72, lip*.5))
c, k = lay(c, k, "#c98a3e", smooth(d_, crack+9, crack+3)*.8)
c, k = lay(c, k, "#fffdf4", smooth(d_, crack+2, crack-2))
save(np.dstack([c, k]), out/"OpenSeam.png", (256, 512))

# One clean line, its length down the picture
w, h = 256, 1536
yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
t = yy/h
wide = np.sin(np.pi*np.clip(t, 0, 1))**.42
d_ = np.abs(xx-w/2)
core, halo = smooth(d_, 15*wide+1, 9*wide), np.exp(-(d_/(46*wide+1))**1.5)*.55
c = solid("#ffcf80", h, w)*(1-core[..., None])+rgb("#fffaf0")*core[..., None]
save(np.dstack([c, np.maximum(core, halo)*smooth(wide, .05, .3)]), out/"OpenCut.png", (64, 384))

# Slivers
n, cells = 512, []
for k_ in range(4):
    im = blank(n, n)
    d = ImageDraw.Draw(im)
    rng = np.random.default_rng(40+k_)
    bend, fat = (.18, -.12, .28, -.24)[k_], (.10, .15, .08, .12)[k_]
    up, low = [], []
    for s in np.linspace(0, 1, 26):
        x0, y0 = n*(.06+.88*s), n*(.5+bend*(4*s*(1-s)-.6))
        r = n*fat*math.sin(math.pi*s)**.8
        up.append((x0, y0-r*rng.uniform(.75, 1.1)))
        low.append((x0, y0+r*rng.uniform(.5, 1.25)))
    d.polygon(up+low[::-1], fill=255)
    cells.append(toon(im, line=9, soft=22, dark="#c79a5c" if k_ != 3 else "#4f2599", mid="#f6e2b8" if k_ != 3 else "#8b46e0", light="#fff6de" if k_ != 3 else "#b98aff", gleam="#ffffff", out="#5b4026" if k_ != 3 else "#231040", shine=.3))
save(np.vstack([np.hstack(cells[:2]), np.hstack(cells[2:])]), out/"OpenSliver.png", (256, 256))

# The stroke round whoever swings: from behind the right shoulder past the front to the left. Up in the picture is the front
n = 1536
yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)/n*2-1
far, turn = np.hypot(xx, yy), np.degrees(np.arctan2(xx, -yy))                          # 0 in front, 90 to the right
along = np.clip((125-turn)/250, 0, 1)                                                  # 0 where it began, 1 where the blade is now
inside_ = (turn < 125) & (turn > -125)
fibre = grain(n, n, 220, 220, 5)
ray = np.random.default_rng(8).random(64).astype(np.float32)
def band(v):                                                                          # bristles that run with the stroke
    i = np.clip(v*63, 0, 62.99)
    a_ = i.astype(int)
    return ray[a_]*(1-(i-a_))+ray[a_+1]*(i-a_)
outer, inner = .95-.02*np.cos(np.radians(turn)*2), .95-.42*along**.7
v = (far-inner)/np.maximum(outer-inner, 1e-3)
m = smooth(v, .0, .05)*smooth(v, 1.0, .985)*inside_
dry = smooth(band(np.clip(v, 0, 1))+along*1.15-.18+.25*(fibre-.5), .46, .56)             # dry at its beginning
k = m*dry*smooth(along, .0, .12)*smooth(along, 1.0, .985)
c = solid("#9a52f0", n, n)
c = c*(1-smooth(v, .30, .36)[..., None])+rgb("#c99bff")*smooth(v, .30, .36)[..., None]
c = c*(1-smooth(v, .55, .60)[..., None])+rgb("#fff3d6")*smooth(v, .55, .60)[..., None]
dark = smooth(v, .12, .06)
c = c*(1-dark[..., None])+rgb("#241a36")*dark[..., None]
save(np.dstack([c, k]), out/"OpenSwing.png", (768, 768))

# Small envelopes
n, cells = 512, []
for k_ in range(4):
    im = Image.new("RGBA", (n, n))
    d = ImageDraw.Draw(im)
    a_ = (-.28, .2, .9, -1.1)[k_]
    squash = (1, .8, .62, .9)[k_]
    def at(x, y):
        y *= squash
        return n*.5+n*(x*math.cos(a_)-y*math.sin(a_)), n*.53+n*(x*math.sin(a_)+y*math.cos(a_))
    rng = np.random.default_rng(20+k_)
    def shape(pts, tone, edge=12):
        p = [at(*q) for q in pts]
        d.polygon(p, fill=px(tone))
        d.line(p+p[:2], fill=px("#3a2418"), width=edge, joint="curve")
    torn = [(-.31, -.16)]+[(-.31+.62*i/9, -.16-.20*math.sin(math.pi*i/9)+rng.uniform(-.025, .025)) for i in range(1, 9)]+[(.31, -.16)]
    shape(torn, "#e9cf9f")
    shape([(-.31, -.16), (.31, -.16), (0, .10)], "#8b46e0")
    shape([(-.31, -.17), (0, .07), (.31, -.17), (.31, .24), (-.31, .24)], "#fae7c0")
    d.line([at(-.30, .23), at(-.06, .03)], fill=px("#b78d55"), width=9)
    d.line([at(.30, .23), at(.06, .03)], fill=px("#b78d55"), width=9)
    cells.append(np.asarray(im, np.float32)/255)
save(np.vstack([np.hstack(cells[:2]), np.hstack(cells[2:])]), out/"OpenLetter.png", (256, 256))

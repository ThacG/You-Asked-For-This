"""Pictures of the swap shift. Run `flare bake vfx/GearSwap`.

SwapStrip is a long strip of violet paper with torn edges, its length down the picture and both ends in tatters, SwapStripDark the same in
black. SwapMarks are the four blue corners that somebody gets who is about to be moved. SwapDent is the dust round somebody who has just
appeared, seen from above, with two soles in it, SwapPaws the same with two paws. SwapPunch are four bits: what a punch leaves, and torn
corners. SwapWipe is the sheet that is pulled through the own view."""
import math
import pathlib
import runpy

import numpy as np
from PIL import Image, ImageDraw

from flare.bake import output_dir

out = output_dir()
ink = runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1]/"GearStamp/ink.py"))
globals().update({k: v for k, v in ink.items() if not k.startswith("__")})
FIBRE, EDGE = "#fff1d4", "#d9bd8e"
VIOLET_, DARK_ = ("#9048ec", "#6a33c6", "#b98aff"), ("#2e2938", "#191620", "#4c445c")


def grain(h, w, sy, sx, seed):
    small = np.random.default_rng(seed).random((sy, sx)).astype(np.float32)
    return np.asarray(Image.fromarray(small).resize((w, h), Image.BICUBIC))


def flat(c, h, w):
    return np.broadcast_to(rgb(c), (h, w, 3)).copy()


def paper(inside, along, seed, tones, rim=26, line=7):
    """Coloured paper with a pale torn rim. inside: how many pixels from its edge, above 0 is paper. along: fibre noise, 0 to 1."""
    h, w = inside.shape
    c = flat(tones[0], h, w)
    for k, t in ((smooth(along, .46, .30), tones[1]), (smooth(along, .60, .74), tones[2])):
        c = c*(1-k[..., None]*.8)+rgb(t)*k[..., None]*.8
    wide = rim*(.45+1.25*grain(h, w, max(4, h//46), max(4, w//46), seed))
    k = smooth(inside, wide+3, wide-3)[..., None]
    fibre = rgb(FIBRE)*(1-.5*smooth(grain(h, w, h//9, w//9, seed+1), .6, .8)[..., None])+rgb(EDGE)*(.5*smooth(grain(h, w, h//9, w//9, seed+1), .6, .8)[..., None])
    c = c*(1-k)+fibre*k
    shade = smooth(inside, wide+16, wide)*smooth(inside, wide-2, wide+2)*.45           # the rim throws a small shadow on the colour
    c = c*(1-shade[..., None])
    k = smooth(inside, line, 0)[..., None]*.55
    return np.dstack([c*(1-k)+rgb("#3a2a33")*k, smooth(inside, -1, 2)])


# The strip
w, h = 512, 2048
yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
for name, tones, seed in (("SwapStrip", VIOLET_, 4), ("SwapStripDark", DARK_, 9)):
    rough = 46*(grain(h, w, 60, 2, seed)-.5)+20*(grain(h, w, 230, 3, seed+5)-.5)
    t = yy/h
    half = w*.36*np.clip(np.sin(np.clip(t, 0, 1)*math.pi), 0, 1)**.38
    inside = half-np.abs(xx-w/2-26*np.sin(t*7))+rough
    for k in range(5):                                                               # tears that run in from both ends
        x0 = w*(.24+.13*k)
        for end, long in ((t, .10+.05*(k*3 % 4)), (1-t, .09+.05*((k+2)*3 % 4))):
            inside = np.minimum(inside, np.abs(xx-x0)*.9+(end-long)*700+18*grain(h, w, 40, 6, seed+k))
    im = paper(inside, .55*grain(h, w, 26, 90, seed+20)+.45*grain(h, w, 9, 24, seed+21), seed+30, tones)
    save(im, out/f"{name}.png", (128, 512))

# Four corners
n = 1024
im = blank(n, n)
d = ImageDraw.Draw(im)
m, long, wide = 70, 230, 62
for sx in (0, 1):
    for sy in (0, 1):
        f = lambda x, y: ((n-x if sx else x), (n-y if sy else y))
        d.polygon([f(m, m), f(m+long, m), f(m+long, m+wide), f(m+wide, m+wide), f(m+wide, m+long), f(m, m+long)], fill=255)
save(toon(im, line=11, soft=16, dark="#1467c4", mid="#2a92f4", light="#6fbcff", gleam="#d8eeff", out="#0c2340"), out/"SwapMarks.png", (256, 256))

# Dust round a landing. Paper that is pushed away leaves the floor bare, and two soles
n = 1536
yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)/n*2-1
far, turn = np.hypot(xx, yy), np.arctan2(yy, xx)
for name in ("SwapDent", "SwapPaws"):
    im = blank(n, n)
    d = ImageDraw.Draw(im)
    rng = np.random.default_rng(21)
    for i in range(46):
        a_ = math.tau*i/46
        r, k = n*(.335+.035*((i*3) % 4)/4), n*rng.uniform(.045, .085)
        x, y = n/2+r*math.cos(a_), n/2+r*math.sin(a_)
        d.ellipse([x-k, y-k, x+k, y+k], fill=255)
    for i in range(26):
        a_ = rng.uniform(0, math.tau)
        x, y, k = n/2+n*.455*math.cos(a_), n/2+n*.455*math.sin(a_), n*rng.uniform(.006, .016)
        d.ellipse([x-k, y-k, x+k, y+k], fill=255)
    ring = toon(round_off(im, 9), line=9, soft=40, dark="#b3946a", mid="#dcc49a", light="#efdcb4", gleam="#fbefd2", out="#7c6242", shine=.5)
    prints = blank(n, n)
    d = ImageDraw.Draw(prints)
    for s in (-1, 1):
        cx = n*(.5+.085*s)
        if name == "SwapDent":
            d.rounded_rectangle([cx-n*.052, n*.38, cx+n*.052, n*.545], n*.03, fill=255)
            d.rounded_rectangle([cx-n*.046, n*.565, cx+n*.046, n*.63], n*.02, fill=255)
        else:
            cx = n*(.5+.11*s)
            d.ellipse([cx-n*.062, n*.49, cx+n*.062, n*.60], fill=255)
            for k in (-1, 0, 1):
                d.polygon([(cx+n*(.052*k-.022), n*.50), (cx+n*(.052*k+.022), n*.50), (cx+n*.07*k, n*(.37 if k == 0 else .40))], fill=255)
    p = a(round_off(prints, 5))
    glow = smooth(far, .66, .30)*.20
    base = np.dstack([flat("#4a3826", n, n), np.maximum(p*.62, glow)])
    save(over(base, ring), out/f"{name}.png", (512, 512))

# What flies about
n, cells = 512, []
yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)
for k, tones in enumerate((VIOLET_, ("#fff1d4", "#e5cda1", "#fffaf0"), VIOLET_, DARK_)):
    if k < 2:                                                                         # round, from a punch
        inside = n*.34-np.hypot(xx-n/2, yy-n/2)
    else:                                                                             # a torn corner
        a_, x, y = .5+k, xx-n/2, yy-n/2
        inside = np.minimum.reduce([n*.20-(x*math.cos(a_+b)+y*math.sin(a_+b)) for b in (0, 2.3, 4.0)])+40*(grain(n, n, 12, 12, k)-.5)
    cells.append(paper(inside, grain(n, n, 9, 30, 50+k), 60+k, tones, rim=10 if k < 2 else 40, line=14))
save(np.vstack([np.hstack(cells[:2]), np.hstack(cells[2:])]), out/"SwapPunch.png", (256, 256))

# The sheet that goes through the view from left to right, torn on both sides
w, h = 1536, 1024
yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
rough = lambda s: 170*(grain(h, w, 7, 2, s)-.5)+60*(grain(h, w, 40, 3, s+1)-.5)
inside = np.minimum(xx-w*.12+rough(3), w*.88-xx+rough(7))
im = paper(inside, .6*grain(h, w, 60, 9, 11)+.4*grain(h, w, 22, 6, 12), 13, VIOLET_, rim=70, line=8)
save(im, out/"SwapWipe.png", (768, 512))

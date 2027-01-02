"""Pictures of the sticky note. Run `flare bake vfx/GearNote`.

NoteStrip is a long strip of yellow paper with torn edges, its length down the picture and both ends in tatters. NoteWipe is the sheet that
folds away in the own view when somebody arrives. NoteMark is the little note that shows its owner where one hangs, also through walls.
NoteScrap are four bits that fly off: two small notes, two torn corners."""
import math
import pathlib
import runpy

import numpy as np
from PIL import Image, ImageDraw

from flare.bake import output_dir

out = output_dir()
ink = runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1]/"GearStamp/ink.py"))
globals().update({k: v for k, v in ink.items() if not k.startswith("__")})
YELLOW = ("#ffd21f", "#eda90c", "#fff08a")


def grain(h, w, sy, sx, seed):
    small = np.random.default_rng(seed).random((sy, sx)).astype(np.float32)
    return np.asarray(Image.fromarray(small).resize((w, h), Image.BICUBIC))


def facets(h, w, count, seed):
    """Folded paper: every point belongs to the fold it lies next to, and each facet has its own light. Gives the light and how near a fold is."""
    rng = np.random.default_rng(seed)
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    light, fold = np.full((h, w), .5, np.float32), np.full((h, w), 1e3, np.float32)
    for _ in range(count):
        a_ = rng.uniform(0, math.pi)
        d = (xx-rng.uniform(0, w))*math.cos(a_)+(yy-rng.uniform(0, h))*math.sin(a_)
        light += np.where(d > 0, 1, -1)*rng.uniform(.05, .16)
        fold = np.minimum(fold, np.abs(d))
    return np.clip(light, 0, 1), fold


def paper(inside, light, fold, seed, rim=26, line=7):
    h, w = inside.shape
    c = np.broadcast_to(rgb(YELLOW[0]), (h, w, 3)).copy()
    for k, t in ((smooth(light, .5, .1), YELLOW[1]), (smooth(light, .55, .95), YELLOW[2])):
        c = c*(1-k[..., None]*.85)+rgb(t)*k[..., None]*.85
    k = smooth(fold, 7, 1)[..., None]*.55
    c = c*(1-k)+rgb("#fff6c4")*k
    wide = rim*(.45+1.25*grain(h, w, max(4, h//46), max(4, w//46), seed))
    k = smooth(inside, wide+3, wide-3)[..., None]
    c = c*(1-k)+rgb("#fff8e0")*k
    shade = smooth(inside, wide+16, wide)*smooth(inside, wide-2, wide+2)*.3
    c = c*(1-shade[..., None])
    k = smooth(inside, line, 0)[..., None]*.6
    return np.dstack([c*(1-k)+rgb("#4a3312")*k, smooth(inside, -1, 2)])


# The strip
w, h = 512, 2048
yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
t = yy/h
rough = 60*(grain(h, w, 50, 2, 4)-.5)+24*(grain(h, w, 210, 3, 9)-.5)
zig = np.abs((t*7) % 2-1)*2-1                                                         # it goes to and fro like a saw
inside = w*.30*np.clip(np.sin(np.clip(t, 0, 1)*math.pi), 0, 1)**.4-np.abs(xx-w/2-52*zig)+rough
for k in range(5):
    for end, long in ((t, .08+.05*(k*3 % 4)), (1-t, .08+.05*((k+2)*3 % 4))):
        inside = np.minimum(inside, np.abs(xx-w*(.24+.13*k))*.9+(end-long)*700+18*grain(h, w, 40, 6, k))
light, fold = facets(h, w, 4, 3)
light = np.clip(light+np.where((t*7) % 2 > 1, .22, -.16), 0, 1)
fold = np.minimum(fold, np.abs((t*7) % 1-.0)*h/7)
save(paper(inside, light, fold, 30, rim=34), out/"NoteStrip.png", (128, 512))

# The sheet in the own view: a whole note, folded, torn along its left side
w, h = 1536, 1024
yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
inside = np.minimum.reduce([xx-w*.10+150*(grain(h, w, 9, 2, 3)-.5)+50*(grain(h, w, 50, 3, 5)-.5), w*.97-xx+12*(grain(h, w, 30, 2, 8)-.5)])
light, fold = facets(h, w, 7, 21)
save(paper(inside, light, fold, 13, rim=64, line=9), out/"NoteWipe.png", (768, 512))

# The mark: a note with one corner up and three lines on it, a dark edge so that it can be read on anything
n = 512
im = Image.new("RGBA", (n, n))
d = ImageDraw.Draw(im)
d.polygon([(70, 74), (440, 52), (452, 330), (344, 452), (84, 446)], fill="#2a1c0c", outline="#2a1c0c")
d.line([(70, 74), (440, 52), (452, 330), (344, 452), (84, 446), (70, 74), (440, 52)], fill="#2a1c0c", width=44, joint="curve")
d.polygon([(76, 80), (434, 58), (446, 328), (342, 446), (90, 440)], fill="#ffd21f")
d.polygon([(76, 80), (434, 58), (436, 108), (78, 130)], fill="#eda90c")
d.polygon([(446, 328), (342, 446), (330, 336)], fill="#fff4c0")
d.line([(446, 328), (330, 336), (342, 446)], fill="#2a1c0c", width=12, joint="curve")
for y, x in ((190, 380), (254, 360), (318, 270)):
    d.line([(132, y+6), (x, y-6)], fill="#2a1c0c", width=24)
im.resize((128, 128), Image.LANCZOS).save(out/"NoteMark.png")

# What flies off
n, cells = 512, []
yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)
for k in range(4):
    a_, x, y = (.3, 1.1, .5, 2.2)[k], xx-n/2, yy-n/2
    u, v = x*math.cos(a_)+y*math.sin(a_), -x*math.sin(a_)+y*math.cos(a_)
    if k < 2:
        inside = n*.27-np.maximum(np.abs(u), np.abs(v)*(1.0 if k == 0 else 1.9))      # one from the front, one nearly from its edge
    else:
        inside = np.minimum.reduce([n*.19-(x*math.cos(a_+b)+y*math.sin(a_+b)) for b in (0, 2.3, 4.0)])+40*(grain(n, n, 12, 12, k)-.5)
    light, fold = facets(n, n, 2, 40+k)
    cells.append(paper(inside, light, fold, 60+k, rim=6 if k < 2 else 40, line=14))
save(np.vstack([np.hstack(cells[:2]), np.hstack(cells[2:])]), out/"NoteScrap.png", (256, 256))

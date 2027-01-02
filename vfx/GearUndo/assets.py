"""Pictures of Ctrl+Z. Run `flare bake vfx/GearUndo`.

UndoPath is the light that runs back along the way: a bright seam with two thin ones beside it and little arrows that point back, its length
down the picture, above and below fit together. UndoWipe is the printed sheet that is pulled through the own view. UndoRing is the sign on the
floor where somebody arrives: an arrow that goes once round."""
import math
import pathlib
import runpy

import numpy as np
from PIL import Image

from flare.bake import output_dir

out = output_dir()
ink = runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1]/"GearStamp/ink.py"))
globals().update({k: v for k, v in ink.items() if not k.startswith("__")})


def grain(h, w, sy, sx, seed):
    small = np.random.default_rng(seed).random((sy, sx)).astype(np.float32)
    return np.asarray(Image.fromarray(small).resize((w, h), Image.BICUBIC))


def mixed(c, tone, k):
    return c*(1-k[..., None])+rgb(tone)*k[..., None]


# The way back
w, h = 512, 1024
yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
t = yy/h
x = xx-w/2
wave = 16*np.sin(t*2*math.pi)+7*np.sin(t*6*math.pi+1)
seam = np.abs(x-wave*.3)
side = np.minimum(np.abs(x-150-wave), np.abs(x+150+wave*.8))
thin = 4+3.5*np.sin(t*4*math.pi+.6)
alpha = np.maximum.reduce([smooth(seam, 17, 12), np.exp(-(seam/52)**2)*.42, smooth(side, thin+2, thin-2)*.9, np.exp(-(side/24)**2)*.30])
v = np.mod(yy+np.abs(x)*.9, h/4)                                                    # arrows, two and two
arrow = np.minimum.reduce([v-26, 72-v, 100-np.abs(x), np.abs(x)-32])
arrow = np.maximum(arrow, np.minimum.reduce([v-96, 142-v, 88-np.abs(x), np.abs(x)-32]))
alpha = np.maximum(alpha, smooth(arrow, -2, 3)*.85)
c = np.broadcast_to(rgb("#2f86f2"), (h, w, 3)).copy()
c = mixed(c, "#8fd2ff", np.maximum(smooth(seam, 24, 10), smooth(arrow, 0, 9)))
c = mixed(c, "#ffffff", smooth(seam, 11, 4))
c = mixed(c, "#c9ecff", smooth(side, thin, thin-3))
save(np.dstack([c, alpha]), out/"UndoPath.png", (256, 512))

# The sheet in the own view
w, h = 1536, 1024
yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
left = xx-w*.12+110*(grain(h, w, 11, 2, 3)-.5)+44*(grain(h, w, 60, 3, 5)-.5)
inside = np.minimum(left, w*.96-xx+12*(grain(h, w, 30, 2, 8)-.5))
u, v = (xx+yy)/44, (xx-yy)/44
d = np.hypot(np.mod(u, 1)-.5, np.mod(v, 1)-.5)
shade = np.clip(.12+.42*xx/w+.16*(grain(h, w, 5, 7, 4)-.5), .08, .62)
c = np.broadcast_to(rgb("#bfdcfb"), (h, w, 3)).copy()
c = mixed(c, "#3f86e0", smooth(d, shade+.045, shade-.045))
for k in range(3):                                                                # two arrows back, large and white
    px = w*(.34+.2*k)
    tri = np.minimum(xx-px-np.abs(yy-h/2)*.92, px+w*.16-xx)
    c = mixed(c, "#f7fbff", smooth(tri, -3, 3)*(1 if k < 2 else 0))
    c = mixed(c, "#1d2b58", smooth(np.abs(tri), 9, 5)*(1 if k < 2 else 0))
c = mixed(c, "#f7fbff", smooth(inside, 62+34*(grain(h, w, 40, 8, 9)-.5), 50))
c = mixed(c, "#1d2b58", smooth(inside, 8, 0)*.7)
save(np.dstack([c, smooth(inside, -1, 2)]), out/"UndoWipe.png", (768, 512))

# Once round
n = 1024
yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)
dx, dy = xx-n/2, yy-n/2
r, a_ = np.hypot(dx, dy), np.mod(np.arctan2(dy, dx)+math.pi*.5, 2*math.pi)          # 0 above, clockwise
ring = np.minimum(40-np.abs(r-380), np.minimum(a_-.62, 2*math.pi-.10-a_)*380)
px, py = dx-380*math.sin(.62), dy+380*math.cos(.62)                                 # its head, at the beginning: it goes the other way round
ca, sa = math.cos(.62), math.sin(.62)
along, across = -(px*ca+py*sa), -px*sa+py*ca
head = np.minimum(along+20, (150-along)*.62-np.abs(across))
shape = np.maximum(ring, head)
thin = 7-np.abs(r-290)
dash = np.minimum(thin, 12-np.abs(np.mod(a_*290, 62)-31)+7)
c = np.broadcast_to(rgb("#5fe0bd"), (n, n, 3)).copy()
c = mixed(c, "#d6fff2", smooth(shape, 14, 26))
c = mixed(c, "#1f8f78", smooth(shape, 7, 0)*(shape > -6))
alpha = np.maximum.reduce([smooth(shape, -2, 2), smooth(dash, -1, 2)*.9, np.exp(-((r-380)/56)**2)*.30])
save(np.dstack([c, alpha]), out/"UndoRing.png", (512, 512))

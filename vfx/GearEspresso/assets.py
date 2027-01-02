"""Pictures of the triple espresso. Run `flare bake vfx/GearEspresso`.

EspFlow is a long stroke of liquid coffee that twists round whoever runs, its length down the picture: nearly black, with threads of amber and
foam at its torn edges. EspStain is the ring that a cup leaves, as large as a person, on the place where it was drunk."""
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


def coffee(inside, v, foam, line=6):
    """inside: how many pixels from the edge. v: the threads, one for each whole number. foam: how wide it is at the edge."""
    h, w = inside.shape
    c = np.broadcast_to(rgb("#40200e"), (h, w, 3)).copy()
    thick = .55+.9*grain(h, w, 14, 5, 31)
    d = np.abs(np.mod(v, 1)-.5)/thick
    for tone, lo, hi in (("#8e4512", .36, .20), ("#e8952c", .19, .12), ("#ffe0a0", .07, .035)):
        k = smooth(d, lo, hi)[..., None]
        c = c*(1-k)+rgb(tone)*k
    for tone, a_, b_ in (("#c87a2a", foam+16, foam+6), ("#fbe6bd", foam+3, foam-3)):
        k = smooth(inside, a_, b_)[..., None]
        c = c*(1-k)+rgb(tone)*k
    k = smooth(inside, line, 0)[..., None]*.75
    return np.dstack([c*(1-k)+rgb("#2a120a")*k, smooth(inside, -1, 2)])


# The stroke
w, h = 512, 2048
yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
t = yy/h
mid = w/2+46*np.sin(t*9.5+.4)+22*np.sin(t*23+1)
body = 150*np.clip(np.minimum(t/.05, (1-t)/.34), 0, 1)**.6*(.78+.35*grain(h, w, 12, 2, 5))
torn = 70*(grain(h, w, 60, 4, 7)-.5)+26*(grain(h, w, 190, 6, 9)-.5)
side = xx-mid
inside = body-np.abs(side)+torn*np.clip(body/90, 0, 1)
hole = (.80-grain(h, w, 22, 5, 11))*900+600*(1-smooth(t, .35, .75))                 # it comes apart towards its end
inside = np.minimum(inside, hole)
v = side/118+.55*np.sin(t*16)+.35*np.sin(t*31+side/60)+1.3*(grain(h, w, 16, 3, 13)-.5)
pic = coffee(inside, v, 9+26*grain(h, w, 40, 4, 15))
save(pic, out/"EspFlow.png", (256, 1024))


# What a cup leaves behind
n = 1024
yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)
dx, dy = xx-n/2, yy-n/2
r, a_ = np.hypot(dx, dy), np.arctan2(dy, dx)
rim = np.asarray(Image.fromarray(np.tile(np.random.default_rng(3).random((1, 40)).astype(np.float32), (2, 1))).resize((4096, 2), Image.BICUBIC))[0]
wob = rim[np.int32((a_/(2*math.pi)+.5)*4095)]
wide = 30*(.45+1.1*wob)*(1-.97*smooth(np.cos(a_-2.2), .86, .99))                     # open at one place
ring = wide-np.abs(r-372-10*np.sin(a_*3))
second = 7*(.3+wob)*smooth(np.cos(a_+.6), .1, .5)-np.abs(r-318-6*np.sin(a_*2))
inside = np.maximum(ring, second)
rng = np.random.default_rng(8)
for i in range(30):                                                               # spatter outside, more of it on one side
    b = rng.normal(-.7, .9) if i % 3 else rng.uniform(0, 2*math.pi)
    far, s = rng.uniform(412, 488), rng.uniform(4, 17)
    q = np.hypot((dx-far*math.cos(b))*math.cos(b)+(dy-far*math.sin(b))*math.sin(b), 1.6*(-(dx-far*math.cos(b))*math.sin(b)+(dy-far*math.sin(b))*math.cos(b)))
    inside = np.maximum(inside, s-q)
c = np.broadcast_to(rgb("#4a230e"), (n, n, 3)).copy()
k = smooth(inside, 7, 16)[..., None]
c = c*(1-k)+rgb("#8b4a18")*k
k = (smooth(inside, 14, 22)*smooth(grain(n, n, 60, 60, 5), .5, .7))[..., None]
c = c*(1-k)+rgb("#b96f2a")*k
alpha = smooth(inside, -1, 2)*(.80+.2*smooth(inside, 8, 0))
save(np.dstack([c, alpha]), out/"EspStain.png", (512, 512))

"""Pictures of the Final deadline. Run `flare bake vfx/GearDeadline`. Everything long fits together at its upper and lower edge.

LateGlow is the light round the beam, in streaks that run with it. LateChar is the burnt furrow on the floor and LateHot what still glows in
it. LateLane is the warning on the floor before it goes. LateStrip is the paper that is pulled in. LateBurst is the flash at the hands, and
LateStamp the one word that is left behind."""
import math
import pathlib
import runpy

import numpy as np
from PIL import Image, ImageDraw, ImageFont

from flare.bake import output_dir

out = output_dir()
ink = runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1]/"GearStamp/ink.py"))
globals().update({k: v for k, v in ink.items() if not k.startswith("__")})


def grain(h, w, sy, sx, seed):
    """Soft noise that goes on at the lower edge where it began at the upper one."""
    small = np.vstack([np.random.default_rng(seed).random((sy, sx)).astype(np.float32)]*3)
    return np.asarray(Image.fromarray(small).resize((w, h*3), Image.BICUBIC))[h:2*h]


def mixed(c, tone, k):
    return c*(1-k[..., None])+rgb(tone)*k[..., None]


def flat(tone, h, w):
    return np.broadcast_to(rgb(tone), (h, w, 3)).copy()


w, h = 512, 1024
yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
x = (xx-w/2)/(w/2)
t = yy/h*2*math.pi

# The light round it: dense in the middle, torn into streaks at the sides
streak = .6*grain(h, w, 4, 60, 1)+.4*grain(h, w, 9, 130, 2)
body = np.exp(-(x/.34)**2)
alpha = np.clip(body*.95+smooth(streak, .52, .72)*np.exp(-(x/.55)**2)*.8, 0, 1)*smooth(np.abs(x), .98, .70)
c = mixed(flat("#7a3df0", h, w), "#c79bff", smooth(body, .35, .8))
c = mixed(c, "#fff4da", smooth(body, .80, .98))
save(np.dstack([c, alpha*.9]), out/"LateGlow.png", (256, 512))

# The furrow
n1, n2 = grain(h, w, 22, 11, 3), grain(h, w, 60, 30, 4)
edge = .62+.14*(n1-.5)*2+.10*(n2-.5)*2
field = edge-np.abs(x)
alpha = smooth(field, -.02, .10)
c = mixed(flat("#2b211d", h, w), "#120e0e", smooth(field, .10, .40))
c = mixed(c, "#5b4a3f", smooth(n2, .60, .78)*.5)
splash = smooth(grain(h, w, 40, 90, 5), .70, .80)*smooth(np.abs(x), .98, .60)*.8          # soot that flew to the sides
save(np.dstack([c, np.maximum(alpha*.96, splash*.8)]), out/"LateChar.png", (256, 512))

# What glows in it: cracks, widest in the middle
rng = np.random.default_rng(6)
pts = np.column_stack([rng.uniform(-1.1, 1.1, 90), rng.uniform(0, 2, 90)])
pts = np.vstack([pts, pts+[0, 2], pts-[0, 2]])
d1, d2 = np.full((h, w), 9., np.float32), np.full((h, w), 9., np.float32)
Y = yy/h*2
bend = .05*(n2-.5)
for px, py in pts:
    d = np.hypot(x+bend*3-px, Y+bend-py)
    d2 = np.minimum(d2, np.maximum(d, d1))
    d1 = np.minimum(d1, d)
crack = d2-d1
wide = .036*np.clip(1.15-np.abs(x)/.72, 0, 1)+.022*np.exp(-(x/.22)**2)
core = smooth(crack, wide, wide*.35)
halo = np.exp(-np.maximum(crack-wide*.4, 0)/.035)*np.clip(1-np.abs(x)/.80, 0, 1)
c = mixed(flat("#ff5a14", h, w), "#ffb33a", core)
c = mixed(c, "#fff1b8", smooth(crack, wide*.55, wide*.1)*np.exp(-(x/.4)**2))
save(np.dstack([c, np.clip(core+halo*.55, 0, 1)*smooth(np.abs(x)+.34*(grain(h, w, 14, 5, 31)-.5), .66, .34)]), out/"LateHot.png", (256, 512))

# The warning: two drawn rails and arrows that point the way it will go (up in the picture)
big = blank(w*2, h*2)
pen = ImageDraw.Draw(big)
W, H = w*2, h*2
for s in (-1, 1):
    for k in range(4):
        y0 = H*(k+.08)/4
        pen.polygon([(W/2+s*W*.455+rng.uniform(-5, 5), y0), (W/2+s*W*.395+rng.uniform(-5, 5), y0+rng.uniform(-8, 8)), (W/2+s*W*.40+rng.uniform(-5, 5), y0+H*.205), (W/2+s*W*.46, y0+H*.21)], fill=255)
for k in range(2):
    y0 = H*(k+.22)/2
    pen.polygon([(W*.5, y0), (W*.74, y0+H*.13), (W*.74, y0+H*.20), (W*.5, y0+H*.075), (W*.26, y0+H*.20), (W*.26, y0+H*.13)], fill=255)
m = a(round_off(big, 7).resize((w, h), Image.LANCZOS))
worn = smooth(grain(h, w, 70, 40, 7), .30, .44)
c = mixed(flat("#e0322a", h, w), "#ff7a5a", smooth(grain(h, w, 30, 20, 8), .5, .8)*.6)
save(np.dstack([c, np.maximum(m*(.55+.45*worn), .16*smooth(np.abs(x), .84, .74))]), out/"LateLane.png", (256, 512))

# Paper that is pulled in: torn sides, lines of writing, lit violet on one side
pw = 256
px = (np.mgrid[0:h, 0:pw][1].astype(np.float32)-pw/2)/(pw/2)
e = .78+.16*(grain(h, pw, 40, 1, 9)-.5)*2+.05*(grain(h, pw, 120, 2, 10)-.5)
alpha = smooth(np.minimum(e-np.abs(px), .1), -.02, .03)
c = mixed(flat("#f6ecd4", h, pw), "#cbb4f2", smooth(px, .1, .8)*.55)
c = mixed(c, "#fffdf4", smooth(e-np.abs(px), .10, .02)*.9)
lines = blank(pw*2, h*2)
pen = ImageDraw.Draw(lines)
for k in range(32):
    y0 = (k+.5)*h*2/32
    last, x0 = None, pw*2*.24
    while x0 < pw*2*(.70-.16*((k*7) % 3)/2):
        q = (x0, y0+5*math.sin(x0*.35+k))
        if last:
            pen.line([last, q], fill=255, width=6)
        last, x0 = q, x0+6
c = mixed(c, "#3f3850", a(lines.resize((pw, h), Image.LANCZOS))*.85)
save(np.dstack([c, alpha]), out/"LateStrip.png", (128, 512))

# The flash at the hands
n = 1024
yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)
dx, dy = (xx-n/2)/(n/2), (yy-n/2)/(n/2)
r, turn = np.hypot(dx, dy), np.arctan2(dy, dx)
spikes = np.full_like(r, -9.)
for k in range(22):
    at, far, fat = k/22*2*math.pi+rng.uniform(-.1, .1), rng.uniform(.5, .98), rng.uniform(.035, .09)
    off = np.abs((turn-at+math.pi) % (2*math.pi)-math.pi)
    spikes = np.maximum(spikes, np.where(r < far, fat*(1-r/far)-off*np.maximum(r, .12), -1)*9)
field = np.maximum(spikes, (.30-r)*4)
alpha = smooth(field, -.02, .06)
c = mixed(flat("#5b2bd0", n, n), "#b98aff", smooth(field, .05, .16))
c = mixed(c, "#fff6e0", smooth(field, .18, .30))
save(np.dstack([c, alpha]), out/"LateBurst.png", (512, 512))

# The stamp
big = blank(n, n//2)
pen = ImageDraw.Draw(big)
pen.rounded_rectangle((60, 60, n-60, n//2-60), 46, outline=255, width=26)
pen.rounded_rectangle((104, 104, n-104, n//2-104), 26, outline=255, width=8)
font = ImageFont.truetype("C:/Windows/Fonts/ariblk.ttf", 250)
box = pen.textbbox((0, 0), "LATE", font=font)
pen.text((n/2-(box[0]+box[2])/2, n/4-(box[1]+box[3])/2), "LATE", font=font, fill=255)
m = a(big.rotate(0))
g = np.random.default_rng(12)
blot = np.asarray(Image.fromarray(g.random((64, 128)).astype(np.float32)).resize((n, n//2), Image.BICUBIC))
fine = np.asarray(Image.fromarray(g.random((256, 512)).astype(np.float32)).resize((n, n//2), Image.BICUBIC))
alpha = m*(1-smooth(blot*.6+fine*.4, .56, .68)*.75)
c = mixed(flat("#5a2fc9", n//2, n), "#2c1470", smooth(blot, .5, .8)*.7)
save(np.dstack([c, alpha*.96]), out/"LateStamp.png", (512, 256))

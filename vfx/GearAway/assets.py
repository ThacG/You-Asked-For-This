"""Pictures of Out of office, see BRIEF.md.

AwaySwirl is bent space: bands of light on a logarithmic spiral, open in the middle, because the layers behind it are smaller copies. AwayFlow is
only the brightest bands, for a layer that turns faster. AwayHole is the end of it. AwayRing is the ripple where a body of light goes through
something, AwayEdge the border of the own view, AwayTail a strip that is pulled long, AwayHuh what a monster thinks about it,
AwaySpark a splinter of light."""
import pathlib
import runpy

import numpy as np
from PIL import Image, ImageDraw, ImageFont

from flare.bake import output_dir

out = output_dir()
ink = runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1]/"GearStamp/ink.py"))
globals().update({k: v for k, v in ink.items() if not k.startswith("__")})
S = 1536
yy, xx = np.mgrid[0:S, 0:S].astype(np.float32)
x, y = (xx+.5-S/2)/(S/2), (yy+.5-S/2)/(S/2)
RAMP = [(0., "#070419"), (.22, "#1a0f5c"), (.42, "#3a22c4"), (.60, "#2f6fff"), (.78, "#63ccff"), (.92, "#d6f6ff"), (1., "#ffffff")]


def ramp(v):
    v = np.clip(v, 0, 1)
    c = np.zeros((*v.shape, 3), np.float32)
    for (a_, p), (b_, q) in zip(RAMP, RAMP[1:]):
        k = np.clip((v-a_)/(b_-a_), 0, 1)
        c = np.where((v >= a_)[..., None], rgb(p)*(1-k[..., None])+rgb(q)*k[..., None], c)
    return c


def bands(r, a_, seed, count, turn, thin=1.):
    """Long threads that run into the middle. Each has its own width, brightness, and a beginning and an end."""
    q = np.random.default_rng(seed)
    lr = np.log(np.maximum(r, .02))
    v = np.zeros_like(r)
    for _ in range(count):
        at = q.uniform(0, 2*np.pi)
        w = q.uniform(.02, .16)*thin
        curl = turn+q.uniform(-.12, .12)
        d = np.angle(np.exp(1j*(a_+curl*lr-at+.10*np.sin(lr*q.uniform(2, 5)+q.uniform(0, 6)))))
        begin, end = q.uniform(.10, .45), q.uniform(.55, 1.05)
        life = smooth(r, begin*.6, begin)*(1-smooth(r, end, end+.22))
        core = np.exp(-(d/w)**2)
        side = np.exp(-np.maximum(d, 0)/(w*3.2))*(d > 0)                              # light on one side, a hard edge on the other
        v += (core*.55+side*.45)*life*q.uniform(.35, 1.)
    return v


r, an = np.hypot(x, y), np.arctan2(y, x)
deep = bands(r, an, 3, 70, 1.9)
fine = bands(r, an, 5, 110, 1.9, .28)
v = .16+.50*deep/np.percentile(deep, 97)+.42*fine/np.percentile(fine, 98)
v *= .55+.45*smooth(r, .98, .30)
ragged = .74+.16*np.clip(deep/np.percentile(deep, 92), 0, 1)
m = (1-smooth(r, ragged-.22, ragged+.10))*smooth(r, .20, .34)
save(np.dstack([ramp(v), m*(.62+.38*np.clip(v*1.5, 0, 1))]), out/"AwaySwirl.png", (768, 768))

flow = bands(r, an, 11, 34, 1.7, .5)
v = np.clip(flow/np.percentile(flow, 98.5), 0, 1)
m = v**1.2*(1-smooth(r, .70, .99))*smooth(r, .10, .2)
save(np.dstack([ramp(.55+.45*v), m]), out/"AwayFlow.png", (768, 768))

hole = smooth(r, .60, .56)
glow = np.exp(-np.abs(r-.60)/.045)+.55*np.exp(-np.maximum(r-.60, 0)/.13)*(r > .58)
rim = bands(r, an, 21, 24, 1.2, .8)
glow *= .7+.5*np.clip(rim, 0, 1)
c = ramp(.45+.55*np.clip(glow, 0, 1))*(1-hole[..., None]*(1-np.exp(-np.abs(r-.60)/.02))[..., None])
save(np.dstack([c, np.clip(np.maximum(hole, glow)*(1-smooth(r, .86, .99)), 0, 1)]), out/"AwayHole.png", (384, 384))

ring = sum(h*np.exp(-((r-at)/w)**2) for at, w, h in ((.80, .020, 1.), (.80, .07, .35), (.60, .015, .55), (.43, .012, .30)))
wob = .85+.15*np.sin(an*7+r*9)
save(np.dstack([ramp(.55+.45*np.clip(ring, 0, 1)), np.clip(ring*wob, 0, 1)]), out/"AwayRing.png", (384, 384))

# The border of the own view: it is drawn wide on the screen, so the spiral lives in the same square
e = (np.abs(x)**2.6+np.abs(y)**2.6)**(1/2.6)
b = bands(np.maximum(e, .05), an, 31, 90, 1.5, .55)
v = np.clip(b/np.percentile(b, 97), 0, 1)
m = smooth(e, .70, 1.06)*(.20+.80*v)+.45*smooth(e, .92, 1.10)
save(np.dstack([ramp(.30+.65*v), np.clip(m, 0, 1)*.85]), out/"AwayEdge.png", (768, 768))

T = 512
q = np.random.default_rng(4)
v = np.zeros(T, np.float32)
u = np.linspace(-1, 1, T)
for _ in range(16):
    v += q.uniform(-.14, .14)*np.exp(-((u-q.uniform(-1, 1))/q.uniform(.05, .18))**2)
line = np.clip(.86+v, 0, 1)*(1-.45*np.abs(u)**4)
c = np.repeat(np.broadcast_to(line[None, :, None], (T, T, 1)), 3, 2)
save(np.dstack([c, np.broadcast_to((1-smooth(np.abs(u), .93, 1.))[None], (T, T))]), out/"AwayTail.png", (128, 128))

G = 1024
im = blank(G, G)
d = ImageDraw.Draw(im)
font = ImageFont.truetype("C:/Windows/Fonts/ariblk.ttf", 860)
box = d.textbbox((0, 0), "?", font=font)
d.text((G/2-(box[0]+box[2])/2, G/2-(box[1]+box[3])/2), "?", fill=255, font=font)
t = toon(round_off(im, 16), line=26, soft=34, dark="#2f6fff", mid="#8fdcff", light="#d6f6ff", gleam="#ffffff", out="#0b0826")
save(t, out/"AwayHuh.png", (256, 256))

# A splinter of light, pointed at both ends
n = 256
yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)
x, y = (xx+.5-n/2)/(n/2), (yy+.5-n/2)/(n/2)
w = .075*np.clip(1-np.abs(x)/.96, 0, 1)**1.3+1e-4
core = np.exp(-(y/w)**2)*(np.abs(x) < .96)
halo = np.exp(-(y/(w*3.2))**2)*(np.abs(x) < .96)*.5
save(np.dstack([ramp(np.clip(.62+core*.5, 0, 1)), np.clip(core+halo, 0, 1)]), out/"AwaySpark.png", (128, 128))

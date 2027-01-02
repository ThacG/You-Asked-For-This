"""Pictures of the promotion, see BRIEF.md.

PromoSole is the print a giant boot leaves in the ground, PromoWarn the same print as a red warning where the next step will land, PromoCrack
the cracks that run out from the place where somebody has grown. All three lie flat, the toes point up in the picture."""
import math
import pathlib
import runpy

import numpy as np
from PIL import Image, ImageDraw

from flare.bake import output_dir

out = output_dir()
ink = runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1]/"GearStamp/ink.py"))
globals().update({k: v for k, v in ink.items() if not k.startswith("__")})

H, W = 1024, 512
yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
u, v = (xx-W/2)/(W/2), (H/2-yy)/(H/2)          # v goes up to the toes


def noise(h, w, sy, sx, seed):
    small = np.random.default_rng(seed).random((sy, sx)).astype(np.float32)
    return np.asarray(Image.fromarray(small).resize((w, h), Image.BICUBIC))


def half(v):
    """How wide the sole of a left boot is at this height, from the middle line outwards to both sides."""
    at = [-.95, -.90, -.78, -.60, -.40, -.18, .10, .36, .58, .76, .88, .95]
    lo = [-.10, -.36, -.50, -.53, -.47, -.42, -.52, -.66, -.68, -.56, -.36, -.06]
    hi = [.14, .40, .52, .53, .46, .40, .46, .56, .58, .50, .34, .10]
    return np.interp(v, at, lo), np.interp(v, at, hi)


def blurred(x, r):
    k = np.exp(-(np.arange(-3*r, 3*r+1)/r)**2/2)
    k /= k.sum()
    x = np.apply_along_axis(lambda q: np.convolve(np.pad(q, 3*r, mode="edge"), k, "valid"), 0, x)
    return np.apply_along_axis(lambda q: np.convolve(np.pad(q, 3*r, mode="edge"), k, "valid"), 1, x).astype(np.float32)


lo, hi = half(v)
rim = np.minimum(u-lo, hi-u)
rim = np.where(np.abs(v) > .95, -1, rim)
rim = blurred(rim.astype(np.float32), 7)
heel = np.abs(v+.27)                            # the gap between heel and sole

# Blocks of rubber: bars across the sole, a bar round the edge
bars = np.abs(np.mod(v*7.2+np.abs(u+.05)*.9, 1)-.5)
blocks = smooth(bars, .17, .22)*smooth(rim, .17, .20)+smooth(rim, .03, .06)*smooth(rim, .15, .12)
blocks = np.clip(blocks, 0, 1)*smooth(heel, .035, .06)

n1, n2 = noise(H, W, 40, 20, 3), noise(H, W, 130, 66, 4)
deep = smooth(rim+.05*(n1-.5), .0, .05)
c = np.broadcast_to(rgb("#2a221e"), (H, W, 3)).copy()
mixin = lambda c, tone, k: c*(1-k[..., None])+rgb(tone)*k[..., None]
c = mixin(c, "#120e0d", blocks*.9)
c = mixin(c, "#6a5a4c", smooth(n2, .62, .80)*(1-blocks)*.6)
crumb = smooth(np.abs(rim+.03+.05*(n2-.5)), .035, .012)*smooth(n2, .35, .6)      # a broken edge, lit
c = mixin(c, "#a89684", crumb*.8)
save(np.dstack([c, np.clip(deep*(.62+.34*blocks)+crumb*.8, 0, 1)]), out/"PromoSole.png", (256, 512))

line = smooth(np.abs(rim-.035), .034, .022)
stripes = smooth(np.abs(np.mod((u*.5+v)*5, 1)-.5), .25, .22)*smooth(rim, .09, .11)
m = np.maximum(line, stripes*.34)
m = np.maximum(m, smooth(rim, 0, .05)*.14)
glow = np.exp(-np.abs(rim-.03)/.045)*.35*(rim < .03)
c = mixin(np.broadcast_to(rgb("#e0322a"), (H, W, 3)).copy(), "#ff8a6a", line*smooth(n1, .45, .7)*.7)
save(np.dstack([c, np.clip(np.maximum(m, glow), 0, 1)]), out/"PromoWarn.png", (256, 512))

# Cracks: crooked branches, wide at the start, each with a light edge on one side
S = 1024
rng = np.random.default_rng(12)
dark, light = Image.new("L", (S*2, S*2), 0), Image.new("L", (S*2, S*2), 0)
pd, pl = ImageDraw.Draw(dark), ImageDraw.Draw(light)


def run(x, y, heads, wide, left, depth):
    """One crack: straight pieces that jump to the left and to the right of where it is heading."""
    side, whole = rng.choice([-1, 1]), left
    while left > 0 and wide > 1.4:
        step = rng.uniform(46, 120)
        a = heads+side*rng.uniform(.18, .62)
        side = -side
        x2, y2 = x+math.cos(a)*step, y+math.sin(a)*step
        w2 = wide*rng.uniform(.74, .92)
        nx, ny = -math.sin(a), math.cos(a)
        for pen, off in ((pl, 8), (pd, 0)):
            pen.polygon([(x+nx*wide+off, y+ny*wide+off), (x2+nx*w2+off, y2+ny*w2+off), (x2-nx*w2+off, y2-ny*w2+off), (x-nx*wide+off, y-ny*wide+off)], fill=255)
            pen.regular_polygon((x2+off, y2+off, w2*1.15), 5, rotation=int(rng.uniform(0, 72)), fill=255)
        x, y, wide, left = x2, y2, w2, left-step
        if depth < 1 and left < whole*.85 and rng.random() < .5:
            run(x, y, heads+side*rng.uniform(.6, 1.1), wide*.6, left*rng.uniform(.4, .8), depth+1)


for i in range(11):
    a = 2*math.pi*(i+rng.uniform(-.3, .3))/11
    run(S+math.cos(a)*60, S+math.sin(a)*60, a, rng.uniform(20, 34), rng.uniform(620, 980), 0)
d = np.asarray(dark.resize((S, S), Image.LANCZOS), np.float32)/255
li = np.asarray(light.resize((S, S), Image.LANCZOS), np.float32)/255
y2, x2 = np.mgrid[0:S, 0:S].astype(np.float32)
r = np.hypot(x2-S/2, y2-S/2)/(S/2)
fade = smooth(r, .98, .80)
c = np.broadcast_to(rgb("#c9b8a4"), (S, S, 3)).copy()
c = c*(1-d[..., None])+rgb("#15100e")*d[..., None]
save(np.dstack([c, np.clip(np.maximum(d*.96, li*.5), 0, 1)*fade]), out/"PromoCrack.png", (512, 512))

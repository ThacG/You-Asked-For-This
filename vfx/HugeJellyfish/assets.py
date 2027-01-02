"""Pictures of the jellyfish of the sky. HugeBolt the spark that runs down a ribbon, for beams, its front is at the top. HugeCrown four moments of
the blunt crown where it arrives. HugeHalo a ring round the bulb that is broken in two places, lying flat. HugeGlint a spark that only sits there. HugeScorch what it
leaves on the ground. Smoke rings, embers, dust and earth it borrows from HugeHouse, HugePlant and HugeWorm. Nothing in here is white. Run `flare bake vfx/HugeJellyfish`."""
import math
import pathlib
import runpy

import numpy as np
from PIL import Image, ImageDraw

from flare.bake import output_dir

out = output_dir()
globals().update({k: v for k, v in runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1]/"GearStamp/ink.py")).items() if not k.startswith("__")})
LINE, AMBER, HONEY, PALE = "#5a2f12", "#f2a324", "#ffcf4a", "#ffe9a0"


def bands(mask, line, deep, core):
    """Flat bands from the edge inwards: outline, amber, honey, and a pale heart where it is thick."""
    inner, mid, heart = shrink(mask, line)[..., None], smooth(blur(mask, deep), .62, .68)[..., None], smooth(blur(mask, core), .80, .86)[..., None]
    c = rgb(AMBER)*(1-mid)+rgb(HONEY)*mid
    c = c*(1-heart)+rgb(PALE)*heart
    return np.dstack([rgb(LINE)*(1-inner)+c*inner, a(mask)])


# The bolt: crooked, fat in front, and thin where it has been ---------------------------------------------------------------------------------------------
W, H = 1024, 2048
im = blank(W, H)
d = ImageDraw.Draw(im)
path = [(520, 70), (300, 420), (640, 560), (380, 930), (680, 1060), (440, 1400), (600, 1500), (500, 1960)]
left, right = [], []
for k, (x, y) in enumerate(path):
    w = (60, 150, 150, 118, 112, 76, 62, 8)[k]
    left.append((x-w, y+w*.28))
    right.append((x+w, y-w*.28))
d.polygon(left+right[::-1], fill=255)
d.ellipse([360, 70, 690, 400], fill=255)
for spark in ([(820, 300), (900, 250), (880, 430), (810, 420)], [(150, 760), (225, 720), (210, 900), (150, 880)], [(850, 1180), (910, 1150), (890, 1300), (845, 1290)]):
    d.polygon(spark, fill=255)
save(bands(round_off(im, 12), 17, 34, 46), out/"HugeBolt.png", (256, 512))

# The crown: it jumps up, stands, sinks, and breaks up. Half a star of crooked rays out of one point, with straight edges, so that nobody takes it for fire
n = 1024
cells = []
RAYS = [(-83, .58), (-64, .86), (-43, .60), (-22, .94), (1, 1.0), (24, .66), (43, .92), (66, .60), (84, .74)]
for k, (long, fat, low) in enumerate(((.66, 1.15, 0), (1.0, 1.0, 0), (.92, .62, .16), (1.0, .46, .55))):
    im = blank(n, n)
    d = ImageDraw.Draw(im)
    base = 880
    for i, (deg, h) in enumerate(RAYS):
        t, far = math.radians(deg), 455*h*long*(1.5 if abs(deg) < 50 else 1)
        up, side = (math.sin(t), -math.cos(t)), (math.cos(t), math.sin(t))
        flip = 1 if i % 2 else -1

        def at(f, s_):
            return n/2+up[0]*far*f+side[0]*s_*fat, base+up[1]*far*f+side[1]*s_*fat
        kink = 46*flip
        row = [(low, -62), (low+(1-low)*.52, -44+kink), (low+(1-low)*.46, -78+kink), (1, -13-kink*.3), (1, 13-kink*.3), (low+(1-low)*.60, 46+kink*.6), (low+(1-low)*.66, 20+kink*.6), (low, 62)]
        d.polygon([at(f, s_) for f, s_ in row], fill=255)
    if k < 2:
        d.pieslice([n/2-190*fat, base-170*fat, n/2+190*fat, base+170*fat], 180, 360, fill=255)
        d.rounded_rectangle([n/2-190*fat, base-34, n/2+190*fat, base+34], 30, fill=255)
    cells.append(bands(round_off(im, 7), 22, 34, 54))
save(np.vstack([np.hstack(cells[:2]), np.hstack(cells[2:])]), out/"HugeCrown.png", (1024, 1024))

# The ring round the bulb: flat, with a clear edge, and two gaps in it -----------------------------------------------------------------------------------------
yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)
far, turn = np.hypot(xx-n/2, yy-n/2)/(n/2), np.arctan2(yy-n/2, xx-n/2)
im = blank(n, n)
d = ImageDraw.Draw(im)
for first, last in ((-2.75, -.55), (-.15, 2.35)):
    for t in np.linspace(first, last, 260):
        r = 42*min(1, .35+5*min(t-first, last-t))
        x, y = n/2+math.cos(t)*430, n/2+math.sin(t)*430
        d.ellipse([x-r, y-r, x+r, y+r], fill=255)
ring = bands(round_off(im, 4), 13, 20, 24)
glow = np.dstack([np.broadcast_to(rgb(AMBER), (n, n, 3)), .20*smooth(far, .72, .84)*smooth(far, 1.0, .97)])
save(over(glow, ring), out/"HugeHalo.png", (512, 512))

# A spark that sits on the ribbon and waits: four fat points, two long and two short -----------------------------------------------------------------------------
im = blank(n, n)
pts = []
for k in range(8):
    r = (450, 128, 330, 128, 450, 128, 330, 128)[k]
    pts.append((n/2+math.sin(k*math.pi/4)*r, n/2-math.cos(k*math.pi/4)*r))
ImageDraw.Draw(im).polygon(pts, fill=255)
save(bands(round_off(im, 20), 34, 48, 60), out/"HugeGlint.png", (128, 128))

# What it leaves: a crooked star in the ground, still warm in its cracks -----------------------------------------------------------------------------------------
rng = np.random.default_rng(23)
im, hot = blank(n, n), blank(n, n)
d, h = ImageDraw.Draw(im), ImageDraw.Draw(hot)
for k in range(9):
    t = k/9*math.tau+rng.uniform(-.12, .12)
    long = (470, 300, 420, 340, 480, 290, 400, 350, 445)[k]
    pts = []
    for j in range(5):
        f = long*j/4
        w = t+(0 if j in (0, 4) else (.20 if j % 2 else -.16))*(1 if k % 2 else -1)*(1.15-j*.16)
        pts.append((n/2+math.cos(w)*f, n/2+math.sin(w)*f))
    for (x0, y0), (x1, y1), w0 in zip(pts, pts[1:], (74, 62, 46, 30)):
        side = math.atan2(y1-y0, x1-x0)+math.pi/2
        for layer, k_ in ((d, 1), (h, .42)):
            a0, a1 = w0*k_/2, (w0-18)*k_/2
            layer.polygon([(x0+math.cos(side)*a0, y0+math.sin(side)*a0), (x1+math.cos(side)*a1, y1+math.sin(side)*a1), (x1-math.cos(side)*a1, y1-math.sin(side)*a1), (x0-math.cos(side)*a0, y0-math.sin(side)*a0)], fill=255)
d.ellipse([n/2-120, n/2-120, n/2+120, n/2+120], fill=255)
h.ellipse([n/2-64, n/2-64, n/2+64, n/2+64], fill=255)
im, hot = round_off(im, 7), a(round_off(hot, 5))[..., None]
save(np.dstack([rgb("#4a2c1c")*(1-hot)+rgb(AMBER)*hot, a(im)*.92]), out/"HugeScorch.png", (512, 512))

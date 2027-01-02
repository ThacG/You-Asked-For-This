"""Pictures of the sky whale. HugeWind one swoosh of air, thin at both ends, pale, the game tints it, for beams. HugeAchoo the sneeze
from the side, a cloud like a cone, for beams, and HugePoof the same for whoever looks straight at it. HugeHic a bubble of steam. Cloud, curl, ring, clods,
leaves, dust and impact lines it borrows. Run `flare bake vfx/HugeWhale`."""
import math
import pathlib
import runpy

import numpy as np
from PIL import Image, ImageDraw

from flare.bake import output_dir

out = output_dir()
globals().update({k: v for k, v in runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1]/"GearStamp/ink.py")).items() if not k.startswith("__")})
LINE = "#35283a"


def heads(w, h, lumps, pen=24, edge=34, back=None):
    """A comic cloud of many heads, the later ones in front: a pen line, a lilac shade, cream, and a lit side."""
    im = blank(w, h)
    d = ImageDraw.Draw(im)
    if back:
        d.polygon(back, fill=255)
    for x, y, r in lumps:
        d.ellipse([x-r, y-r, x+r, y+r], fill=255)
    im = round_off(im, 12)
    x = np.dstack([np.broadcast_to(rgb("#efe4d3"), (h, w, 3)).copy(), a(im)])
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    for cx, cy, r in lumps:
        far = np.hypot(xx-cx, yy-cy)
        low, lit = np.hypot(xx-cx+r*.16, yy-cy+r*.2), np.hypot(xx-cx+r*.30, yy-cy+r*.38)
        body = smooth(far, r-pen*.8, r-pen*.8-5)
        for where, tone in ((smooth(far, r+2, r-3), "#a598b4"), (body, "#cbbfd2"), (smooth(low, r*.93, r*.91)*body, "#f3e9da"), (smooth(lit, r*.60, r*.58), "#fff8ea")):
            x[..., :3] = x[..., :3]*(1-where[..., None])+rgb(tone)*where[..., None]
    keep = shrink(im, edge)[..., None]
    x[..., :3] = rgb(LINE)*(1-keep)+x[..., :3]*keep
    return x


# A swoosh, lying down: thin where it begins on top, broad, and it ends in two points, with a thin line of air beside it ----------------------------------------------
W, H = 512, 2048
im, band = blank(W, H), blank(W, H)
d, b = ImageDraw.Draw(im), ImageDraw.Draw(band)


def blade(d, y0, y1, wide, mid, bend, peak=.55):
    """A long leaf: how broad, where its middle line runs, and how much that bends."""
    L, R = [], []
    for t in np.linspace(0, 1, 160):
        w = wide*(math.sin(t/peak*math.pi/2) if t < peak else math.cos((t-peak)/(1-peak)*math.pi/2)**.8)**1.1
        x = mid+bend*math.sin(t*math.pi)
        L.append((x-w, y0+(y1-y0)*t))
        R.append((x+w, y0+(y1-y0)*t))
    d.polygon(L+R[::-1], fill=255)


blade(d, 30, 1800, 128, 300, -46)
blade(d, 900, 2020, 62, 196, -40, .35)                                 # the second point
blade(d, 250, 1350, 30, 62, 14)                                        # the thin line beside it
blade(b, 20, 1560, 84, 332, -46)
im = round_off(im, 5)
c = np.broadcast_to(rgb("#ffffff"), (H, W, 3)).copy()
k = smooth(blur(band, 5), .4, .6)[..., None]
c = c*k+rgb("#bfc0da")*(1-k)
inner = shrink(im, 13)[..., None]
save(np.dstack([rgb(LINE)*(1-inner)+c*inner, a(im)]), out/"HugeWind.png", (128, 512))

# The sneeze from the side: narrow at its mouth (on top), a wall of heads at its end ------------------------------------------------------------------------------
W, H = 1536, 2048
rng = np.random.default_rng(5)
lumps = []
for t in (.10, .20, .31, .43, .56, .70, .84):
    half, count = 70+560*t**1.15, 1+int(round(4.6*t))
    for i in range(count):
        q = (i+.5)/count*2-1
        r = (78+205*t)*rng.uniform(.82, 1.12)
        y = 2048*(.05+.80*t)-90*t*(q*q)*1.6+rng.uniform(-30, 30)
        lumps.append((W/2+q*half*.86, min(y, H-r-12), r))
lumps = [(min(max(x, r+12), W-r-12), y, r) for x, y, r in lumps]
pic = heads(W, H, lumps, back=[(W/2-46, 10), (W/2+46, 10), (W/2+260, 900), (W/2-260, 900)])
streak = blank(W, H)                                                    # drawn speed: three strokes that come out of its mouth
d = ImageDraw.Draw(streak)
for x0, x1, y1, w in ((-14, -92, 720, 15), (6, 10, 860, 17), (24, 120, 660, 14)):
    for t in np.linspace(.06, 1, 200):
        r = w*(1-t*.75)
        d.ellipse([W/2+x0+(x1-x0)*t-r, 30+y1*t-r, W/2+x0+(x1-x0)*t+r, 30+y1*t+r], fill=255)
k = (a(streak)*pic[..., 3]*.85)[..., None]
pic[..., :3] = pic[..., :3]*(1-k)+rgb("#a598b4")*k
save(pic, out/"HugeAchoo.png", (768, 1024))

# The same, head-on ------------------------------------------------------------------------------------------------------------------------------------------------
n = 1536
lumps = []
for ring, count, r0 in ((.66, 11, 215), (.36, 7, 235), (0, 1, 260)):
    for i in range(count):
        t = i/count*math.tau+ring*3
        r = r0*rng.uniform(.84, 1.12)
        lumps.append((n/2+math.cos(t)*ring*780, n/2+math.sin(t)*ring*780, r))
save(heads(n, n, lumps), out/"HugePoof.png", (768, 768))

# Hic -----------------------------------------------------------------------------------------------------------------------------------------------------------------
n = 1024
im, shine = blank(n, n), blank(n, n)
ImageDraw.Draw(im).ellipse([90, 120, 934, 904], fill=255)
d = ImageDraw.Draw(shine)
for t in np.linspace(2.75, 4.0, 80):
    r = 40*math.sin((t-2.75)/1.25*math.pi)**.6+6
    x, y = n/2+math.cos(t)*300, n/2+math.sin(t)*272
    d.ellipse([x-r, y-r, x+r, y+r], fill=255)
d.ellipse([300, 690, 350, 735], fill=255)
x = toon(im, line=36, soft=90, dark="#7f93cc", mid="#a9bbe6", light="#c6d4f4", gleam="#dbe5fb", out="#2c3560")
k = a(shine)[..., None]
x[..., :3] = x[..., :3]*(1-k)+rgb("#f6f9ff")*k
save(x, out/"HugeHic.png", (256, 256))

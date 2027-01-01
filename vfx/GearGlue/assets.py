"""Pictures of the glue bottle. Run `flare bake vfx/GearGlue`.

GlueString is one strand, its length down the picture, thick at both ends. GlueTorn is half of one that has snapped, its tip at the bottom.
GlueDrops are four drops, GlueRing a ripple, GlueShine the light of a window on something wet, GluePrint a pale shoe print, and GlueEdge what
somebody who is stuck sees at the lower edge of their own view."""
import math
import pathlib
import runpy

import numpy as np
from PIL import Image, ImageDraw

from flare.bake import output_dir

out = output_dir()
ink = runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1]/"GearStamp/ink.py"))
globals().update({k: v for k, v in ink.items() if not k.startswith("__")})
GLUE = dict(dark="#cf8a35", mid="#f5c97c", light="#ffe2a3", gleam="#fffdf4", out="#7c4414")


def strand(w, h, size, wave=0., seed=0):
    """A line of glue down the picture. size(t): how wide it is there, as a share of the picture."""
    im = blank(w, h)
    d = ImageDraw.Draw(im)
    for y in range(-w//4, h+w//4, 3):
        t = min(1, max(0, y/h))
        r = size(t)*w/2
        x = w/2+wave*w*math.sin(t*math.tau+seed)*math.sin(math.pi*t)
        d.ellipse([x-r, y-r*.4, x+r, y+r*.4], fill=255)
    return im


# A strand between two things: it clings with a wide foot, gets thin in the middle and carries a bead there
w, h = 512, 2048
body = strand(w, h, lambda t: .21+.70*(1-min(1, t/.20))**2.1+.44*(1-min(1, (1-t)/.20))**2.1+.10*math.exp(-((t-.43)/.035)**2), .05, .6)
d = ImageDraw.Draw(body)
for side, a0, a1, y0 in ((-1, .33, .10, .97), (1, .31, .10, .965)):          # a web beside the foot, with a hole between it and the strand
    for t in np.linspace(0, 1, 90):
        x, y = w/2+side*w*(a0*(1-t)**1.4+.10*t), h*(y0-.30*t)
        r = w*(.055*(1-t)+.022)
        d.ellipse([x-r, y-r, x+r, y+r], fill=255)
im = toon(round_off(body, 9), line=17, soft=46, **GLUE, sun=(-.9, -.4), shine=.9)
im[..., 3] *= smooth(np.linspace(1, 0, h), 0, .045)[:, None]                  # it melts into the puddle, without an edge
save(im, out/"GlueString.png", (128, 512))

# Half of one that has let go: it curls and ends in a fat bead
w, h = 768, 1024
torn = blank(w, h)
d = ImageDraw.Draw(torn)
for t in np.linspace(0, 1, 260):
    x = w*(.5+.20*math.sin(t*4.4)*t)
    y = h*(.84*t)
    r = w*(.24*(1-t)**2.4+.05+.10*math.exp(-((t-.98)/.06)**2))
    d.ellipse([x-r, y-r*.9, x+r, y+r*.9], fill=255)
im = toon(round_off(torn, 8), line=17, soft=42, **GLUE, shine=.9)
im[..., 3] *= smooth(np.linspace(0, 1, h), 0, .07)[:, None]
save(im, out/"GlueTorn.png", (192, 256))

# Drops: a round one, a flying one, two that hang together, a small flat one
n, cells = 1024, []
for k in range(4):
    im = blank(n, n)
    d = ImageDraw.Draw(im)
    if k == 0:
        drop(d, n*.56, n*.54, n*.24, math.pi*.28, 1.9)
    elif k == 1:
        drop(d, n*.66, n*.52, n*.21, math.pi*.03, 2.6)
    elif k == 2:
        drop(d, n*.64, n*.42, n*.20, math.pi*-.18, .9)
        d.ellipse([n*.20, n*.52, n*.44, n*.75], fill=255)
        d.line([(n*.36, n*.60), (n*.58, n*.48)], fill=255, width=int(n*.075))
    else:
        d.ellipse([n*.28, n*.34, n*.74, n*.72], fill=255)
    cells.append(toon(round_off(im, 7), line=24, soft=70, **GLUE, shine=.9))
save(np.vstack([np.hstack(cells[:2]), np.hstack(cells[2:])]), out/"GlueDrops.png", (512, 512))

# A ripple, drawn: a light lip, a dark trough behind it, broken where the light does not reach
n = 1536
yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)/n*2-1
far, turn = np.hypot(xx, yy), np.arctan2(yy, xx)
at = .78+.018*np.sin(turn*5+1)+.012*np.sin(turn*11)
wide = .060*(.60+.40*np.sin(turn*2+.7))
lip = smooth(np.abs(far-at), wide, wide-.014)
trough = smooth(np.abs(far-at+.085), wide*.9, wide*.9-.02)*.55
c = rgb("#fff3cf")*lip[..., None]+rgb("#b06f22")*(1-lip)[..., None]
save(np.dstack([c, np.maximum(lip, trough)]), out/"GlueRing.png", (256, 256))

# The window in the shine: four panes, bent round the rim
n = 1024
yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)/n*2-1
u, v = xx, yy+.34*xx*xx-.10
pane = smooth(np.abs(u), .80, .77)*smooth(np.abs(v), .40, .37)*smooth(np.abs(u+.06), .035, .055)*smooth(np.abs(v), .028, .048)
save(np.dstack([np.broadcast_to(rgb("#fffdf4"), (n, n, 3)), pane*(.95-.25*smooth(xx, -.2, .9))]), out/"GlueShine.png", (128, 128))

# The shade under it: dark close by, soft outside, and nowhere square
n = 512
yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)/n*2-1
far, turn = np.hypot(xx, yy), np.arctan2(yy, xx)
save(np.dstack([np.ones((n, n, 3)), smooth(far*(1+.05*np.sin(turn*5+1)+.03*np.sin(turn*8)), .97, .55)]), out/"GlueShade.png", (128, 128))

# A shoe print: sole and heel, with its profile left out, darker at the edge as glue dries
n = 1024
im = blank(n, n)
d = ImageDraw.Draw(im)
d.ellipse([n*.30, n*.06, n*.70, n*.62], fill=255)
d.rounded_rectangle([n*.35, n*.66, n*.65, n*.93], int(n*.10), fill=255)
for k in range(5):
    d.line([(n*.24, n*(.18+.085*k)), (n*.50, n*(.145+.085*k)), (n*.76, n*(.18+.085*k))], fill=0, width=int(n*.022))
m = a(round_off(im, 6))
rim = m-shrink(m, 22)
save(np.dstack([rgb("#ffe9bd")*(1-rim[..., None])+rgb("#d99a48")*rim[..., None], m*(.62+.30*rim)]), out/"GluePrint.png", (128, 128))

# The lower edge of the own view: thick strings from below, left and right, the middle stays free
w, h = 3072, 1024
rng = np.random.default_rng(4)
im = blank(w, h)
d = ImageDraw.Draw(im)
for x0, x1, top, wide in ((.02, .11, .16, 150), (.12, .17, .44, 96), (.21, .25, .62, 78), (.30, .315, .80, 60), (.98, .90, .10, 158), (.875, .835, .40, 92), (.79, .755, .58, 84), (.70, .69, .78, 58)):
    for t in np.linspace(0, 1, 240):
        y = h*(1.05-(1.05-top)*t)
        x = w*(x0+(x1-x0)*t**1.5)
        r = wide*((1-t)**2.2+.20+.30*math.exp(-((t-.97)/.05)**2))
        d.ellipse([x-r, y-r, x+r, y+r], fill=255)
for x in np.linspace(0, w, 400):                                              # the pool they come out of, lower in the middle
    r = h*(.05+.16*abs(x/w*2-1)**2.2+.016*math.sin(x/w*23))
    d.rectangle([x-8, h-r, x+8, h], fill=255)
save(toon(round_off(im, 14), line=15, soft=60, **GLUE, shine=.9), out/"GlueEdge.png", (1024, 342))

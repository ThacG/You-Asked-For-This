"""Pictures of the inflatable boss. Run `flare bake vfx/GearBoss`.

BossWords are four bubbles full of scribbles, which is what the monsters have to say. BossJet is the thin air from a seam, along a beam.
BossRing is the dust that his air has swept aside, seen from above. BossBang is the rag of light in the moment he bursts, two steps.
BossPuff are four small puffs with a curl, from the raspberry."""
import math
import pathlib
import runpy

import numpy as np
from PIL import Image, ImageDraw

from flare.bake import output_dir

out = output_dir()
ink = runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1]/"GearStamp/ink.py"))
globals().update({k: v for k, v in ink.items() if not k.startswith("__")})
LINE = "#2a1d1a"


def grain(h, w, sy, sx, seed):
    small = np.random.default_rng(seed).random((sy, sx)).astype(np.float32)
    return np.asarray(Image.fromarray(small).resize((w, h), Image.BICUBIC))


def px(c, k=255):
    return tuple(int(v*255) for v in rgb(c))+(k,)


def brush(d, pts, wide, fill):
    """A line that is thick in the middle and thin at both ends."""
    pts = np.array(pts, float)
    t = np.linspace(0, 1, len(pts))
    for (x, y), k in zip(pts, t):
        r = wide*(.35+.65*math.sin(math.pi*min(1, max(0, k)))**.6)/2
        d.ellipse([x-r, y-r, x+r, y+r], fill=fill)


def line(f, n=300):
    return [f(t) for t in np.linspace(0, 1, n)]


# What they have to say
n, cells = 768, []
TONES = ("#fff4dc", "#ffe3bd", "#fff4dc", "#ffd0a0")
for k in range(4):
    im = blank(n, n)
    d = ImageDraw.Draw(im)
    rng = np.random.default_rng(30+k)
    if k in (1, 3):                                                                   # shouted: a bubble with spikes
        pts = []
        for i in range(26):
            a_ = math.tau*i/26
            r = n*(.37 if i % 2 else .275)*(1+rng.uniform(-.06, .06))
            pts.append((n*.5+r*1.1*math.cos(a_), n*.45+r*.86*math.sin(a_)))
        d.polygon(pts, fill=255)
    else:
        d.ellipse([n*.10, n*.14, n*.90, n*.72], fill=255)
    d.polygon([(n*.28, n*.62), (n*.46, n*.66), (n*.20, n*.92)], fill=255)
    x = toon(round_off(im, 7), line=15, soft=30, dark="#cfa36c", mid=TONES[k], light=TONES[k], gleam="#ffffff", out=LINE, shine=.2)
    im = Image.new("RGBA", (n, n))
    d = ImageDraw.Draw(im)
    tone, cx, cy = px(("#3a2b28", "#c4371f", "#3a2b28", "#3a2b28")[k]), n*.5, n*.43
    if k == 0:                                                                        # round and round
        brush(d, line(lambda t: (cx+n*(.04+.17*t)*math.cos(t*18)*1.25, cy+n*(.03+.135*t)*math.sin(t*18))), 24, tone)
    elif k == 1:                                                                      # and another thing!
        for s in (-1, 0, 1):
            d.polygon([(cx+n*(.13*s-.045), cy-n*.17), (cx+n*(.13*s+.045), cy-n*.17), (cx+n*(.13*s+.016), cy+n*.05), (cx+n*(.13*s-.016), cy+n*.05)], fill=tone)
            d.ellipse([cx+n*(.13*s-.032), cy+n*.085, cx+n*(.13*s+.032), cy+n*.149], fill=tone)
    elif k == 2:                                                                      # lines that nobody can read
        for j in range(3):
            brush(d, line(lambda t: (cx-n*.25+n*(.5-.1*(j == 2))*t, cy-n*.13+n*.13*j+n*.032*math.sin(t*(30+6*j)+j))), 20, tone)
    else:                                                                             # a knot with a cloud of anger
        brush(d, line(lambda t: (cx+n*.20*math.sin(t*17)*math.cos(t*3), cy+n*.13*math.cos(t*23+1)), 700), 20, tone)
    top = np.asarray(im, np.float32)/255
    cells.append(over(x, top))
save(np.vstack([np.hstack(cells[:2]), np.hstack(cells[2:])]), out/"BossWords.png", (512, 512))

# Air through a seam, its length down the picture: five strokes that fan out
w, h = 512, 1536
im = blank(w, h)
d = ImageDraw.Draw(im)
for i, (x1, top_, wide) in enumerate(((-.40, .22, 13), (-.20, .06, 20), (.0, .0, 27), (.21, .10, 19), (.38, .30, 12))):
    f = lambda t, x1=x1, top_=top_: (w*(.5+x1*(1-t)**1.3+.035*math.sin(t*9+x1*20)), h*(top_+(1-top_)*t))
    for t in np.linspace(0, 1, 900):
        x, y = f(t)
        r = wide*min(1, t*3.2)*min(1, (1-t)*5+.35)/2*1.35
        d.ellipse([x-r, y-r, x+r, y+r], fill=255)
m = np.asarray(im, np.float32)/255
rim = blur(im, 5)
yy = (np.mgrid[0:h, 0:w][0]/h).astype(np.float32)
c = np.broadcast_to(rgb("#fff6e2"), (h, w, 3))*m[..., None]+rgb("#a98a62")*(1-m[..., None])
save(np.dstack([c, np.maximum(m, rim*.55)*smooth(yy, .0, .22)]), out/"BossJet.png", (128, 384))

# The clean floor round his feet, and the dust at its edge
n = 1536
yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)/n*2-1
far, turn = np.hypot(xx, yy), np.arctan2(yy, xx)
im = blank(n, n)
d = ImageDraw.Draw(im)
rng = np.random.default_rng(12)
for i in range(84):
    a_ = math.tau*i/84
    r, k = n*(.392+.020*math.sin(i*2.4)), n*rng.uniform(.022, .046)
    d.ellipse([n/2+r*math.cos(a_)-k, n/2+r*math.sin(a_)-k, n/2+r*math.cos(a_)+k, n/2+r*math.sin(a_)+k], fill=255)
for i in range(60):                                                                   # crumbs that roll ahead of it
    a_ = rng.uniform(0, math.tau)
    r, k = n*rng.uniform(.445, .49), n*rng.uniform(.003, .010)
    d.ellipse([n/2+r*math.cos(a_)-k, n/2+r*math.sin(a_)-k, n/2+r*math.cos(a_)+k, n/2+r*math.sin(a_)+k], fill=255)
dust = toon(round_off(im, 7), line=7, soft=26, dark="#b4925f", mid="#e6cb97", light="#f7e5bd", gleam="#fff6de", out="#8a6a42", shine=.5)
stroke = np.zeros((n, n), np.float32)
for i in range(40):                                                                   # strokes of the broom that air is
    a_ = math.tau*(i+rng.uniform(-.3, .3))/40
    e = np.abs((turn-a_+math.pi) % math.tau-math.pi)*far
    lo, hi = rng.uniform(.42, .52), rng.uniform(.62, .72)
    stroke = np.maximum(stroke, smooth(e, .010, .003)*smooth(far, lo, lo+.06)*smooth(far, hi, hi-.05))
shade = smooth(far, .56, .18)*.46                                                      # his shadow
base = np.dstack([np.broadcast_to(rgb("#2c2019"), (n, n, 3))*(1-stroke[..., None])+rgb("#fff0cc")*stroke[..., None], np.maximum(shade, stroke*.8)])
glow = np.dstack([np.broadcast_to(rgb("#ffe6b4"), (n, n, 3)), smooth(far, .30, .62)*smooth(far, .80, .70)*.30])
save(over(over(glow, base), dust), out/"BossRing.png", (768, 768))

# Bang: a torn star of air with rags of rubber in it. Left the first step, right the second
n, cells = 1024, []
for k in range(2):
    rng = np.random.default_rng(70+k)
    def star(r0, r1, m, seed):
        q = np.random.default_rng(seed)
        pts = []
        for i in range(m*2):
            a_ = math.tau*i/(m*2)+q.uniform(-.05, .05)
            r = n*(r1*q.uniform(.78, 1.0) if i % 2 else r0*q.uniform(.9, 1.08))
            pts.append((n/2+r*math.cos(a_), n/2+r*math.sin(a_)))
        return pts
    im = blank(n, n)
    d = ImageDraw.Draw(im)
    d.polygon(star(.30 if k == 0 else .36, .49, 17, 5+k), fill=255)
    if k:                                                                             # the second one is already hollow
        d.polygon(star(.20, .33, 15, 9), fill=0)
    x = toon(im, line=13, soft=46, dark="#f0b45e", mid="#ffe7b0", light="#fff6dc", gleam="#ffffff", out=LINE, shine=.3)
    im = blank(n, n)
    d = ImageDraw.Draw(im)
    for i in range(13):
        a_ = math.tau*i/13+.2
        r, s = n*(.20 if k == 0 else .37)*rng.uniform(.8, 1.15), n*rng.uniform(.018, .045)
        d.polygon([(n/2+r*math.cos(a_)+s*math.cos(a_+b), n/2+r*math.sin(a_)+s*math.sin(a_+b)*.8) for b in (0, 1.7, 2.9, 4.4)], fill=255)
    rag = toon(im, line=5, soft=14, dark="#27232c", mid="#4b4147", light="#756772", gleam="#d8c8c0", out="#120f14", shine=.5)
    cells.append(over(x, rag))
empty = np.zeros_like(cells[0])
cells[1:] = [cells[1], cells[1]*np.array([1, 1, 1, .5]), empty]
save(np.vstack([np.hstack(cells[:2]), np.hstack(cells[2:])]), out/"BossBang.png", (1024, 1024))

# Small puffs with a curl in them
n, cells = 512, []
for k in range(4):
    rng = np.random.default_rng(90+k)
    im = blank(n, n)
    d = ImageDraw.Draw(im)
    for i in range(7):
        a_ = math.tau*i/7+k
        r, s = n*.16*rng.uniform(.8, 1.2), n*rng.uniform(.11, .17)
        d.ellipse([n/2+r*math.cos(a_)-s, n/2+r*math.sin(a_)-s, n/2+r*math.cos(a_)+s, n/2+r*math.sin(a_)+s], fill=255)
    d.ellipse([n*.34, n*.34, n*.66, n*.66], fill=255)
    x = toon(round_off(im, 6), line=12, soft=34, dark="#c9a777", mid="#f2dcb2", light="#fff2d4", gleam="#ffffff", out="#6e5238", shine=.5)
    im = Image.new("RGBA", (n, n))
    brush(ImageDraw.Draw(im), line(lambda t: (n*.5+n*.13*(1-t)*math.cos(t*8+k), n*.5+n*.12*(1-t)*math.sin(t*8+k))), 15, px("#8f6e48"))
    cells.append(over(x, np.asarray(im, np.float32)/255))
save(np.vstack([np.hstack(cells[:2]), np.hstack(cells[2:])]), out/"BossPuff.png", (256, 256))

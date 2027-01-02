"""Pictures of the hydra. HugeScrawl what it says while it quarrels, as comics draw bad words: four scribbles. HugeRain one small cloud that hangs over
a head that sulks. HugeDrop a fat tear. HugeSnort steam out of a nose, four puffs with a hot rim. HugeBurst the sleep bubble as it goes: its skin in pieces.
Star, feathers, dust and earth it borrows from HugeCyclops, HugePlant and HugeWorm. Run `flare bake vfx/HugeHydra`."""
import math
import pathlib
import runpy

import numpy as np
from PIL import Image, ImageDraw

from flare.bake import output_dir

out = output_dir()
globals().update({k: v for k, v in runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1]/"GearStamp/ink.py")).items() if not k.startswith("__")})
LINE = "#2a2029"
n = 1024


def line(d, points, wide, fill=255):
    """A pen line with round ends, as thick all the way."""
    for (x0, y0), (x1, y1) in zip(points, points[1:]):
        steps = max(1, int(math.hypot(x1-x0, y1-y0)/6))
        for k in range(steps+1):
            x, y = x0+(x1-x0)*k/steps, y0+(y1-y0)*k/steps
            d.ellipse([x-wide/2, y-wide/2, x+wide/2, y+wide/2], fill=fill)


# The scribbles: a knot of wire, a coil with a bolt, a storm with crosses, a cloud of hooks. Dark ink with a pale edge, so that they stand out from any sky
def knot(seed, a_, b_, turns, size):
    r = np.random.default_rng(seed)
    p = r.uniform(0, math.tau, 4)
    return [(size*(math.sin(a_*t+p[0])*.72+math.sin(b_*t+p[1])*.34), size*(math.cos((a_+1)*t+p[2])*.62+math.cos(b_*t+p[3])*.34)) for t in np.linspace(0, math.tau*turns, 260)]


def zig(x, y, way, long, wide=52, teeth=5):
    c, s = math.cos(way), math.sin(way)
    return [(x+c*long*k/teeth-s*(wide if k % 2 else -wide), y+s*long*k/teeth+c*(wide if k % 2 else -wide)) for k in range(teeth+1)]


cells = []
for k in range(4):
    im = blank(n, n)
    d = ImageDraw.Draw(im)
    if k in (0, 2):
        for seed, size in ((4+k*3, 250), (9+k*5, 225)):
            line(d, [(n/2+x, n/2+y*1.12) for x, y in knot(seed, 3, 5, 1, size)], 25)
    else:                                                            # a coil that somebody pressed hard
        pts = [(n/2+(70+215*t)*math.cos(t*math.tau*3.2+k), n/2+(70+185*t)*math.sin(t*math.tau*3.2+k)) for t in np.linspace(0, 1, 260)]
        line(d, pts, 33)
    for turn, far in (((-2.62, 330), (-.52, 330), (1.25, 300)), ((-2.2, 330), (-.25, 345), (2.2, 320)), ((-2.9, 340), (-.95, 320), (.75, 330)), ((-1.57, 320), (.35, 340), (2.75, 340)))[k]:
        line(d, zig(n/2+math.cos(turn)*far*.93, n/2+math.sin(turn)*far*.93, turn, 165, 40, 3), 40)
    ink = a(im)
    halo = smooth(blur(im, 15), .16, .30)
    c = rgb("#fff3dc")*(1-ink[..., None])+rgb(LINE)*ink[..., None]
    cells.append(np.dstack([c, np.maximum(ink, halo)]))
save(np.vstack([np.hstack(cells[:2]), np.hstack(cells[2:])]), out/"HugeScrawl.png", (1024, 1024))

# The small cloud that is offended along with it -----------------------------------------------------------------------------------------------------------
im, curls = blank(n, n), blank(n, n)
d, s = ImageDraw.Draw(im), ImageDraw.Draw(curls)
LUMPS = [(300, 560, 150), (470, 440, 200), (670, 470, 165), (800, 590, 125), (190, 620, 95), (520, 600, 150)]
for x, y, r in LUMPS:
    d.ellipse([x-r, y-r, x+r, y+r], fill=255)
d.rounded_rectangle([110, 560, 910, 715], 78, fill=255)
for x, y, r, f, t in ((470, 440, 160, 25, 100), (300, 560, 112, 200, 290), (670, 470, 128, 300, 20), (620, 640, 90, 20, 120)):
    s.arc([x-r, y-r, x+r, y+r], f, t, fill=255, width=16)
save(toon(round_off(im, 10), line=27, soft=62, dark="#5f5782", mid="#8b82ab", light="#b3aace", gleam="#cfc8e2", out=LINE, strokes=curls), out/"HugeRain.png", (512, 512))

# A tear as fat as a bucket: round below, a tail on top -----------------------------------------------------------------------------------------------------
im, shine = blank(n, n), blank(n, n)
d = ImageDraw.Draw(im)
for t in np.linspace(0, 1, 160):
    r = 12+238*math.sin(t*math.pi/2)**1.7
    y = 90+600*t
    d.ellipse([n/2-r, y-r, n/2+r, y+r], fill=255)
ImageDraw.Draw(shine).ellipse([370, 590, 450, 760], fill=255)
x = toon(round_off(im, 8), line=40, soft=60, dark="#3d7fc4", mid="#63b2ea", light="#a3dbf8", gleam="#a3dbf8", out="#1c3557")
k = a(shine.rotate(-18, center=(410, 680)))[..., None]
x[..., :3] = x[..., :3]*(1-k)+rgb("#f2fbff")*k
save(x, out/"HugeDrop.png", (256, 256))

# Steam: short, angry, hot at its rim ------------------------------------------------------------------------------------------------------------------------
cells = []
for k in range(4):
    im, back = blank(n, n), blank(n, n)
    d, b = ImageDraw.Draw(im), ImageDraw.Draw(back)
    rows = [[(390, 400, 190), (640, 400, 180), (520, 290, 150), (510, 560, 150), (516, 720, 84), (520, 830, 48)], [(430, 360, 205), (650, 470, 165), (350, 540, 120), (520, 620, 130), (560, 760, 74), (580, 850, 44)],
            [(560, 350, 200), (370, 450, 165), (680, 530, 120), (500, 620, 125), (470, 760, 74), (455, 850, 44)], [(500, 330, 170), (350, 460, 150), (660, 440, 170), (510, 580, 140), (500, 740, 80), (495, 845, 46)]][k]
    for x, y, r in rows:
        d.ellipse([x-r, y-r, x+r, y+r], fill=255)
        b.ellipse([x-r*.74-10, y-r*.74-16, x+r*.74-10, y+r*.74-16], fill=255)
    im = round_off(im, 12)
    inner = shrink(im, 27)[..., None]
    hot = smooth(blur(back, 16), .35, .55)[..., None]
    warm = smooth(blur(back, 40), .12, .30)[..., None]
    c = rgb("#ee8a2c")*(1-warm)+rgb("#ffc46a")*warm
    c = c*(1-hot)+rgb("#fff3dc")*hot
    cells.append(np.dstack([rgb(LINE)*(1-inner)+c*inner, a(im)]))
save(np.vstack([np.hstack(cells[:2]), np.hstack(cells[2:])]), out/"HugeSnort.png", (512, 512))

# The bubble bursts: its skin in bent pieces, and drops between them -----------------------------------------------------------------------------------------
im = blank(n, n)
d = ImageDraw.Draw(im)
rng = np.random.default_rng(3)
for k in range(7):
    t = k/7*math.tau+rng.uniform(-.1, .1)
    half, far = rng.uniform(.17, .27), 330
    for q in np.linspace(-1, 1, 40):
        w, r = t+q*half, 30*(1-.55*abs(q)**2)
        x, y = n/2+math.cos(w)*(far+36*q*q), n/2+math.sin(w)*(far+36*q*q)
        d.ellipse([x-r, y-r, x+r, y+r], fill=255)
    w, r = t+math.pi/7, rng.uniform(26, 42)
    for q in np.linspace(0, 1, 20):
        x, y, rr = n/2+math.cos(w)*(330+110*q), n/2+math.sin(w)*(330+110*q), r*(.35+.65*q)
        d.ellipse([x-rr, y-rr, x+rr, y+rr], fill=255)
save(toon(round_off(im, 4), line=15, soft=16, dark="#6fb4d8", mid="#bfe6f2", light="#eafaff", gleam="#ffffff", out="#2b4a66"), out/"HugeBurst.png", (512, 512))

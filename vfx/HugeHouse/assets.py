"""Pictures of the haunted house: HugeLeaf a leaf that tumbles, four by four pictures that repeat, in greys so that the game makes it rust or
amber. HugeRing the smoke ring of its burp. HugeHit the lines of a blow, for behind a foot. Everything else it borrows from HugeWorm, GearStamp and CapsuleRun. Run `flare bake vfx/HugeHouse`."""
import math
import pathlib
import runpy

import numpy as np
from PIL import Image, ImageChops, ImageDraw

from flare.bake import output_dir

out = output_dir()
globals().update({k: v for k, v in runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1]/"GearStamp/ink.py")).items() if not k.startswith("__")})
LINE = "#2a2029"

# A leaf with five points and a stem, as a flat thing that turns over while it rocks ---------------------------------------------------------------
n = 1024
HALF = [(0, -440), (70, -290), (150, -330), (165, -170), (400, -215), (330, -95), (420, -20), (215, 65), (250, 190), (40, 150)]   # its right half, from the tip
LEAF = HALF+[(-x, y) for x, y in HALF[::-1][:-1]]
VEINS = [[(0, 430), (0, -330)], [(0, 130), (300, -140)], [(0, 130), (-300, -140)], [(0, 140), (180, 130)], [(0, 140), (-180, 130)]]
cells = []
for k in range(16):
    t = k/16*math.tau
    over, rock = math.cos(t), .35*math.sin(t)                         # how far it has turned over, and how it rocks
    wide = math.copysign(max(.16, abs(over)), over)

    def put(p):
        x, y = p[0]*wide+p[1]*.16*math.sin(t), p[1]*(.93+.07*math.cos(2*t))
        return (n/2+x*math.cos(rock)-y*math.sin(rock), n/2+x*math.sin(rock)+y*math.cos(rock))
    im, one, veins = blank(n, n), blank(n, n), blank(n, n)
    d = ImageDraw.Draw(im)
    d.polygon([put(p) for p in LEAF], fill=255)
    d.line([put((0, 130)), put((18, 300)), put((-6, 440))], fill=255, width=44, joint="curve")
    im = round_off(im, 9)
    ImageDraw.Draw(one).polygon([put(p) for p in HALF]+[put((0, 440))], fill=255)
    for row in VEINS:
        ImageDraw.Draw(veins).line([put(p) for p in row], fill=255, width=17)
    front, back = ("#ffffff", "#c9bfbb") if over > 0 else ("#aaa09e", "#8c8280")
    c = np.zeros((n, n, 3))+rgb(front)
    half = a(one)[..., None]
    c = c*(1-half)+rgb(back)*half
    v = a(veins)[..., None]*.6
    c = c*(1-v)+rgb("#6c5f5f")*v
    inner = shrink(im, 27)[..., None]
    cells.append(np.dstack([rgb(LINE)*(1-inner)+c*inner, a(im)]))
save(np.vstack([np.hstack(cells[i:i+4]) for i in range(0, 16, 4)]), out/"HugeLeaf.png", (1024, 1024))

# A ring of smoke, seen from a little below -----------------------------------------------------------------------------------------------------------
n = 2048
rng = np.random.default_rng(5)
yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)
c, alpha = np.zeros((n, n, 3), np.float32), np.zeros((n, n), np.float32)
many = 13
for k in sorted(range(many), key=lambda k: math.sin(k/many*math.tau)):   # the far ones first
    t = k/many*math.tau+rng.uniform(-.06, .06)
    r = rng.uniform(205, 275)*(1+.14*math.sin(t))
    px, py = n/2+math.cos(t)*640, n/2+math.sin(t)*430
    dist = np.hypot(xx-px, yy-py)
    m, line = smooth(dist, r+2, r-2), smooth(dist, r-36, r-30)
    lit = np.hypot(xx-px+.30*r, yy-py+.44*r)/r
    tone = (np.where(lit < .9, 1.0, np.where(lit < 1.22, .87, .74))*(1-line)+.22*line)[..., None]
    c = c*(1-m[..., None])+tone*m[..., None]
    alpha = np.maximum(alpha, m)
save(np.dstack([c, alpha]), out/"HugeRing.png", (512, 512))

# Four fat clouds, each a few lumps melted together ---------------------------------------------------------------------------------------------------------
n = 1024
GREYS = dict(dark="#b3a9ad", mid="#e2dcdd", light="#ffffff", gleam="#ffffff", out=LINE)
SHAPES = [
    [(512, 560, 250), (300, 600, 170), (720, 610, 185), (430, 360, 190), (640, 350, 165), (210, 480, 95), (830, 470, 100)],
    [(500, 540, 265), (290, 480, 175), (690, 440, 200), (420, 720, 165), (660, 690, 175), (540, 270, 120)],
    [(540, 500, 255), (330, 560, 205), (740, 590, 170), (500, 300, 160), (700, 350, 130), (480, 740, 150), (190, 640, 80)],
    [(470, 520, 260), (700, 560, 200), (270, 430, 150), (560, 320, 180), (330, 690, 155), (620, 750, 120), (850, 440, 85)],
]
cells = []
for k, lumps in enumerate(SHAPES):
    im, curls = blank(n, n), blank(n, n)
    d, s = ImageDraw.Draw(im), ImageDraw.Draw(curls)
    for x, y, r in lumps:
        d.ellipse([x-r, y-r, x+r, y+r], fill=255)
    for i, (x, y, r) in enumerate(lumps[:5]):                         # a few pen strokes that say where one lump is in front of the next
        q = r*.80
        s.arc([x-q, y-q, x+q, y+q], 20+50*i+30*k, 105+50*i+30*k, fill=255, width=15)
    cells.append(toon(round_off(im, 10), line=30, soft=60, strokes=curls, **GREYS))
save(np.vstack([np.hstack(cells[:2]), np.hstack(cells[2:])]), out/"HugeCloud.png", (1024, 1024))

# A breath of somebody who sleeps: smoke that rolls up like a snail ----------------------------------------------------------------------------------------
im = blank(n, n)
d = ImageDraw.Draw(im)
for i in range(420):
    t = i/419
    if t < .34:                                                      # the tail that comes up out of the chimney
        u = t/.34
        x, y, r = 330+150*u+70*math.sin(u*math.pi), 950-170*u, 26+52*u
    else:                                                            # and the roll
        u = (t-.34)/.66
        w = math.pi/2-u*math.tau*1.45
        f = 300*(1-u)**.75+46
        x, y, r = 500+f*math.cos(w), 440+f*math.sin(w), 78-40*u
    d.ellipse([x-r, y-r, x+r, y+r], fill=255)
save(toon(round_off(im, 6), line=24, soft=34, **GREYS), out/"HugeCurl.png", (512, 512))

# The lines of a blow: long and short wedges that fly up and out, with nothing in the middle, where the foot is ---------------------------------------------
n = 2048
rng = np.random.default_rng(19)
im = blank(n, n)
d = ImageDraw.Draw(im)
turns = [-172, -152, -131, -112, -95, -76, -57, -38, -20, -6]
for i, deg in enumerate(turns):
    t = math.radians(deg+rng.uniform(-4, 4))
    near, far, w = 430*rng.uniform(.94, 1.08), (960, 700, 900, 640, 980, 760, 930, 660, 880, 690)[i], (.075, .05, .066, .045, .08, .055, .07, .046, .064, .05)[i]
    at = lambda a_, f: (n/2+math.cos(a_)*f, n*.56+math.sin(a_)*f)
    d.polygon([at(t, near*.86), at(t-w, near*1.25), at(t, far), at(t+w*.8, near*1.18)], fill=255)
im = round_off(im, 4)
inner = shrink(im, 15)[..., None]
side = a(ImageChops.offset(im, 14, 16))[..., None]
save(np.dstack([rgb(LINE)*(1-inner)+(rgb("#ffffff")*side+rgb("#d9c9a4")*(1-side))*inner, a(im)]), out/"HugeHit.png", (512, 512))

"""Pictures of the bubble wrap and of the stapler's chain. Run `flare bake vfx/GearWrap`.

GearFoil is one sheet of foil with torn edges, GearPop four drawn pop stars, GearChain paper clips hooked into each other, its length down the
picture."""
import math
import pathlib
import runpy

import numpy as np
from PIL import Image, ImageDraw

from flare.bake import output_dir

out = output_dir()
ink = runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1]/"GearStamp/ink.py"))
globals().update({k: v for k, v in ink.items() if not k.startswith("__")})

# Foil: clear between the bubbles, every bubble a small dome with a shade, a rim and a window in it -------------------------------------------
n = 2048
rng = np.random.default_rng(9)
sheet = blank(n, n)
edge = [(rng.uniform(30, 75), y) for y in np.linspace(40, n-40, 15)]
edge += [(x, n-rng.uniform(30, 90)) for x in np.linspace(90, n-90, 13)]
edge += [(n-rng.uniform(30, 75), y) for y in np.linspace(n-40, 40, 15)]
edge += [(x, rng.uniform(30, 90)) for x in np.linspace(n-90, 90, 13)]
ImageDraw.Draw(sheet).polygon(edge, fill=255)
sheet = round_off(sheet, 9)
m = a(sheet)
yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)
c = np.broadcast_to(rgb("#a9d4f2"), (n, n, 3)).copy()
fold = np.sin(xx*.0042+yy*.0019)+.6*np.sin(xx*.0021-yy*.0051+1)
alpha = .40+.16*smooth(fold, .9, 1.02)+.10*smooth(-fold, .9, 1.0)
c = c+(rgb("#eef8ff")-c)*(smooth(fold, .9, 1.02)*.8)[..., None]
step, R = 420, 190
for row in range(6):
    for col in range(6):
        px, py = 60+col*step+(step/2 if row % 2 else 0), 250+row*step*.87
        if not (190 < px < n-190 and 190 < py < n-190):
            continue
        r = R*rng.uniform(.93, 1.05)
        x0, x1, y0, y1 = int(px-r*1.3), int(px+r*1.3), int(py-r*1.3), int(py+r*1.3)
        u, v = (xx[y0:y1, x0:x1]-px)/r, (yy[y0:y1, x0:x1]-py)/r
        far = np.hypot(u, v)
        k = smooth(far, 1.0, .985)
        tone = np.broadcast_to(rgb("#9cccf0"), (*far.shape, 3)).copy()
        shade = smooth(np.hypot(u+.20, v+.24), .86, .90)
        lit = smooth(np.hypot(u+.30, v+.34), .50, .46)
        tone += (rgb("#5f93c4")-tone)*shade[..., None]
        tone += (rgb("#d3ecff")-tone)*lit[..., None]
        win = smooth(np.maximum(np.abs(u+.36+.2*v), np.abs(v+.42)*1.2), .20, .175)*smooth(np.abs(u+.36+.2*v), .018, .034)*smooth(np.abs(v+.42), .016, .032)
        tone += (1-tone)*win[..., None]
        bounce = smooth(np.abs(np.hypot(u, v)-.80), .07, .04)*smooth(u+v, .75, .95)
        tone += (rgb("#e6f5ff")-tone)*bounce[..., None]
        ring = smooth(far, .90, .93)
        tone += (rgb("#33567c")-tone)*(ring*.85)[..., None]
        part = c[y0:y1, x0:x1]
        part += (tone-part)*k[..., None]
        al = alpha[y0:y1, x0:x1]
        al += (np.maximum(np.maximum(.74, .97*win), np.maximum(.80*ring, .74*shade))-al)*k
inner = shrink(sheet, 11)
c = rgb("#33567c")*(1-inner[..., None])+c*inner[..., None]
alpha = np.where(inner < .5, .85, alpha)*m
save(np.dstack([c, alpha]), out/"GearFoil.png", (512, 512))

# Pop stars: ivory, torn, with a hole in the middle where the bubble was ----------------------------------------------------------------------
n, cells = 1024, []
for k in range(4):
    rng = np.random.default_rng(70+k)
    im = blank(n, n)
    d = ImageDraw.Draw(im)
    teeth = rng.integers(7, 10)
    p = []
    for i in range(teeth):
        t = (i+rng.uniform(-.2, .2))/teeth*math.tau+k
        far = rng.choice((300, 390, 480), p=(.35, .35, .3))
        p += [(n/2+far*math.cos(t), n/2+far*math.sin(t)), (n/2+rng.uniform(150, 195)*math.cos(t+math.pi/teeth), n/2+rng.uniform(150, 195)*math.sin(t+math.pi/teeth))]
    d.polygon(p, fill=255)
    if k != 2:
        d.ellipse([n/2-72, n/2-66, n/2+72, n/2+66], fill=0)
    for _ in range(3):                                               # short strokes that fly off
        t, r0 = rng.uniform(0, math.tau), rng.uniform(395, 420)
        d.line([(n/2+r0*math.cos(t), n/2+r0*math.sin(t)), (n/2+(r0+66)*math.cos(t), n/2+(r0+66)*math.sin(t))], fill=255, width=34)
    cells.append(toon(im, line=20, soft=34, dark="#e9c98b", mid="#fff1cf", light="#fffdf3", gleam="#ffffff"))
save(np.vstack([np.hstack(cells[:2]), np.hstack(cells[2:])]), out/"GearPop.png", (512, 512))

# The chain: three clips for each length, every one goes through the last loop of the one before ------------------------------------------------
W, H = 2048, 512
clip_w = W/3
line = np.zeros((H, W*3, 4), np.float32)


def clip(x0, up):
    im = blank(W*3, H)
    d = ImageDraw.Draw(im)
    y, w = H/2, 50

    def lane(points):
        d.line(points, fill=255, width=w, joint="curve")
        for q in (points[0], points[-1]):
            d.ellipse([q[0]-w/2, q[1]-w/2, q[0]+w/2, q[1]+w/2], fill=255)

    def turn(cx, r, side):                                            # half a circle
        return [(cx+side*r*math.cos(t), y+r*math.sin(t)) for t in np.linspace(-math.pi/2, math.pi/2, 15)]
    s, long = (1 if up else -1), clip_w+118
    outer, mid, small = 128, 92, 58
    path = [(x0+long*.72, y-s*outer)]
    left = [(x0+outer-outer*math.cos(t), y-s*outer*math.sin(t)) for t in np.linspace(math.pi/2, -math.pi/2, 15)]
    right = [(x0+long-mid+mid*math.cos(t), y+s*(outer-mid)+s*mid*math.sin(t)) for t in np.linspace(math.pi/2, -math.pi/2, 15)]
    back = [(x0+220+small-small*math.cos(t), y+s*(outer-2*mid+small)-s*small*math.sin(t)) for t in np.linspace(math.pi/2, -math.pi/2, 15)]
    lane(path+left+right+back+[(x0+long*.66, y+s*(outer-2*mid+2*small))])
    return toon(round_off(im, 3), line=8, soft=11, dark="#5f6672", mid="#9aa2ae", light="#d4dae1", gleam="#ffffff", shine=2)


for k in range(2, 8):
    line = over(line, clip(k*clip_w-60, k % 2 == 0))
# one length, whose both ends are taken from copies, so it repeats: two clips up and down need an even count, so the picture holds them twice as fine
chain = line[:, int(2*clip_w+clip_w):int(2*clip_w+clip_w+2*clip_w)]
save(chain.transpose(1, 0, 2), out/"GearChain.png", (128, 512))

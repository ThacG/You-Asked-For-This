"""Pictures of the cyclops: HugeStreak the torn streak behind what he throws and behind the stars, for beams, its wide end is the front.
HugeOuch the jagged star that bursts behind his head. HugeStar one of those that go round it. Run `flare bake vfx/HugeCyclops`."""
import math
import pathlib
import runpy

import numpy as np
from PIL import Image, ImageDraw

from flare.bake import output_dir

out = output_dir()
globals().update({k: v for k, v in runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1]/"GearStamp/ink.py")).items() if not k.startswith("__")})
LINE, CREAM, SHADE, YELLOW, GOLD = "#2a2029", "#fff3dc", "#e9cf9f", "#ffd23c", "#f0a524"


def flat(mask, line, tones):
    """mask: L. tones: [(where 0..1, colour)], later ones on top of the first colour. Outline inside the shape."""
    inner = shrink(mask, line)[..., None]
    c = np.broadcast_to(rgb(tones[0][1]), (*a(mask).shape, 3)).copy()
    for where, tone in tones[1:]:
        c = c*(1-where[..., None])+rgb(tone)*where[..., None]
    return np.dstack([rgb(LINE)*(1-inner)+c*inner, a(mask)])


# The streak: blunt and wide in front, torn into tongues behind -------------------------------------------------------------------------------
W, H = 1024, 2048
im, mid = blank(W, H), blank(W, H)
d, m = ImageDraw.Draw(im), ImageDraw.Draw(mid)
left = [(150, 60), (95, 260), (175, 420), (120, 640), (235, 760), (190, 1010), (330, 1120), (300, 1420), (420, 1500), (455, 1990)]
right = [(560, 1560), (600, 1760), (665, 1330), (640, 1180), (790, 1480), (815, 1010), (760, 900), (900, 1090), (905, 620), (850, 540), (930, 300), (880, 60)]
d.polygon([(500, 20), *left, *right], fill=255)
for slit in ([(330, 330), (400, 1180), (372, 1270), (300, 700)], [(700, 240), (745, 800), (700, 1010), (640, 560)], [(520, 620), (548, 1330), (512, 1440), (480, 900)]):
    d.polygon(slit, fill=0)
for tick in ([(70, 900), (105, 880), (190, 1290), (165, 1300)], [(905, 1290), (935, 1280), (880, 1620), (862, 1600)], [(660, 1650), (690, 1640), (655, 1930), (640, 1920)]):
    d.polygon(tick, fill=255)
m.polygon([(560, 60), (620, 700), (590, 1500), (480, 1900), (500, 1200), (440, 500)], fill=255)
im = round_off(im, 5)
yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
low = smooth(np.sin(xx*.021+yy*.0016)+.3*np.sin(yy*.006), .72, .80)*(1-a(mid))
save(flat(im, 15, [(None, CREAM), (low, SHADE)]), out/"HugeStreak.png", (256, 512))

# The burst: long and short rays, no two alike, yellow on the sides that are turned away -----------------------------------------------------------
n = 2048
rng = np.random.default_rng(7)
im, back = blank(n, n), blank(n, n)
d, b = ImageDraw.Draw(im), ImageDraw.Draw(back)
rays, ring = 15, []
for k in range(rays):
    t = (k+rng.uniform(-.22, .22))/rays*math.tau
    far = (950, 640, 820, 560, 900, 700)[k % 6]*rng.uniform(.9, 1.04)
    near, gap = 400*rng.uniform(.9, 1.1), math.pi/rays*rng.uniform(.9, 1.06)
    tip = (n/2+math.cos(t)*far, n/2+math.sin(t)*far)
    low_ = (n/2+math.cos(t+gap)*near, n/2+math.sin(t+gap)*near)
    ring += [tip, low_]
    b.polygon([(n/2, n/2), tip, low_], fill=255)
d.polygon(ring, fill=255)
for k in range(9):                                                   # loose sparks outside it
    t = (k+.5+rng.uniform(-.2, .2))/9*math.tau
    f, l, w = 850*rng.uniform(.95, 1.02), rng.uniform(70, 130), rng.uniform(.018, .030)
    d.polygon([(n/2+math.cos(t-w)*f, n/2+math.sin(t-w)*f), (n/2+math.cos(t+w)*f, n/2+math.sin(t+w)*f), (n/2+math.cos(t+w*.5)*(f+l), n/2+math.sin(t+w*.5)*(f+l)), (n/2+math.cos(t-w*.5)*(f+l), n/2+math.sin(t-w*.5)*(f+l))], fill=255)
y, x = np.mgrid[0:n, 0:n].astype(np.float32)-n/2
far = np.hypot(x, y)
heart = smooth(far+30*np.sin(np.arctan2(y, x)*15), 460, 440)
save(flat(im, 17, [(None, YELLOW), (a(back), GOLD), (heart, CREAM)]), out/"HugeOuch.png", (1024, 1024))

# A star that is fat enough to hurt ------------------------------------------------------------------------------------------------------------------
n = 1024
im, shade, shine = blank(n, n), blank(n, n), blank(n, n)
pts = [(n/2+math.sin(k*math.pi/5)*(440 if k % 2 == 0 else 225), n/2+26-math.cos(k*math.pi/5)*(440 if k % 2 == 0 else 225)) for k in range(10)]
ImageDraw.Draw(im).polygon(pts, fill=255)
im = round_off(im, 26)
s = ImageDraw.Draw(shade)
for k in range(0, 10, 2):
    s.polygon([(n/2, n/2+26), pts[k], pts[(k+1) % 10]], fill=255)
ImageDraw.Draw(shine).ellipse([395, 270, 470, 420], fill=255)
save(flat(im, 32, [(None, YELLOW), (a(shade), GOLD), (a(shine.rotate(-24, center=(430, 345))), CREAM)]), out/"HugeStar.png", (256, 256))

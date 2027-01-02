"""Pictures of the walking volcano. HugeLava and HugeLavaL a thick crooked tongue of lava, its tip bent to the right or to the left and ending in a fat drop,
for beams. HugeErupt the big cloud over its crater, lit from below. HugeGlob a mouthful that flies. HugeSplash what happens where it lands, in four
pictures. HugeEmber a drop of it. Smoke, curls, star, dust and streak it borrows. Run `flare bake vfx/HugeVolcano`."""
import math
import pathlib
import runpy

import numpy as np
from PIL import Image, ImageDraw

from flare.bake import output_dir

out = output_dir()
globals().update({k: v for k, v in runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1]/"GearStamp/ink.py")).items() if not k.startswith("__")})
LINE, RIM, ORANGE_, HONEY, PALE = "#3b1712", "#d9460f", "#ff7d1a", "#ffc23a", "#ffe78c"


def arm(d, points, sizes):
    """A round brush along a curve through the points, its size changes on the way."""
    p = np.array(points, float)
    t = np.linspace(0, len(p)-1, 420)
    k = np.clip(t.astype(int), 0, len(p)-2)
    f = t-k
    p0, p1, p2, p3 = p[np.maximum(k-1, 0)], p[k], p[k+1], p[np.minimum(k+2, len(p)-1)]
    f = f[:, None]
    q = .5*(2*p1+(p2-p0)*f+(2*p0-5*p1+4*p2-p3)*f**2+(3*p1-p0-3*p2+p3)*f**3)
    s = np.interp(np.linspace(0, 1, 420), np.linspace(0, 1, len(sizes)), sizes)
    for (x, y), r in zip(q, s):
        d.ellipse([x-r, y-r, x+r, y+r], fill=255)


def lava(mask, core, line=20, edge=22):
    """Red orange at its edge, orange, and a honey river in the middle that somebody drew in."""
    inner, body = shrink(mask, line)[..., None], shrink(mask, line+edge)[..., None]
    heart, hot = (smooth(blur(core, 5), .4, .6)*shrink(mask, line+edge*1.3))[..., None], (shrink(core, 15)*shrink(mask, line+edge*2))[..., None]
    c = np.broadcast_to(rgb(RIM), (*a(mask).shape, 3)).copy()
    for where, tone in ((body, ORANGE_), (heart, HONEY), (hot, PALE)):
        c = c*(1-where)+rgb(tone)*where
    return np.dstack([rgb(LINE)*(1-inner)+c*inner, a(mask)])


# A tongue, its root below ------------------------------------------------------------------------------------------------------------------------------------
W, H = 1024, 2048
im, core = blank(W, H), blank(W, H)
d, c = ImageDraw.Draw(im), ImageDraw.Draw(core)
SPINE = [(390, 2080), (400, 1800), (300, 1480), (330, 1160), (450, 860), (430, 560), (520, 330), (700, 250), (830, 360), (850, 520)]
SIZE = [300, 225, 178, 166, 158, 146, 140, 128, 104, 76]
arm(d, SPINE, SIZE)
arm(d, [(850, 520), (858, 640), (852, 735)], [70, 24, 74])            # a drop that is about to let go
d.ellipse([768, 660, 936, 850], fill=255)
d.ellipse([835, 905, 905, 990], fill=255)
for x, y, r in ((150, 1290, 44), (655, 1010, 36), (200, 800, 26)):      # and some that did
    d.ellipse([x-r, y-r*1.25, x+r, y+r*1.25], fill=255)
arm(d, [(560, 1720), (700, 1560), (740, 1400)], [100, 76, 44])         # a small one beside it
arm(c, [(x+18, y) for x, y in SPINE[:-1]], [150, 96, 70, 66, 62, 58, 54, 46, 30])
arm(c, [(200+440, 1660), (705, 1540)], [34, 22])
c.ellipse([805, 715, 870, 800], fill=255)
im = round_off(im, 9)
pic = lava(im, core, 21, 26)
pic[..., 3] *= smooth(1-np.mgrid[0:H, 0:W][0]/H, 0, .03)
for name, x in (("HugeLava", pic), ("HugeLavaL", pic[:, ::-1])):
    save(x[::-1], out/f"{name}.png", (256, 512))                       # beams begin at the top of their picture

# The cloud: a cauliflower on a short neck, its belly glows ---------------------------------------------------------------------------------------------------------
n = 2048
im = blank(n, n)
d = ImageDraw.Draw(im)
LUMPS = [(330, 1030, 235), (560, 760, 290), (900, 560, 340), (1290, 600, 330), (1600, 820, 275), (1750, 1080, 215), (1050, 950, 420), (700, 1130, 270), (1400, 1130, 265), (190, 1150, 120), (1880, 1190, 110), (1050, 1270, 215), (1030, 1500, 150)]
for x, y, r in LUMPS:
    d.ellipse([x-r, y-r, x+r, y+r], fill=255)
im = round_off(im, 14)
x = np.dstack([np.broadcast_to(rgb("#8f8799"), (n, n, 3)).copy(), a(im)])
yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)
for cx, cy, r in LUMPS:                                                # every head of it by itself: a pen line, its shade, its lit side
    far = np.hypot(xx-cx, yy-cy)
    low, lit = np.hypot(xx-cx+r*.16, yy-cy+r*.2), np.hypot(xx-cx+r*.34, yy-cy+r*.42)
    for where, tone in ((smooth(far, r+2, r-3), LINE), (smooth(far, r-19, r-24), "#6f677c"), (smooth(low, r*.92, r*.90)*smooth(far, r-19, r-24), "#9a92a5"), (smooth(lit, r*.56, r*.54), "#bdb6c6")):
        x[..., :3] = x[..., :3]*(1-where[..., None])+rgb(tone)*where[..., None]
    if cy > 900:                                                       # those in the lower half are lit from below
        under, full = np.hypot(xx-cx, yy-cy+r*.9), max(0, min(1, (cy-880)/260))
        for reach, tone in ((1.62-.5*full, "#c9724a"), (1.74-.5*full, "#ff8f35"), (1.94-.5*full, "#ffc550")):
            where = (smooth(under, r*reach, r*(reach+.02))*smooth(far, r-19, r-24))[..., None]
            x[..., :3] = x[..., :3]*(1-where)+rgb(tone)*where
edge = shrink(im, 34)[..., None]
x[..., :3] = rgb(LINE)*(1-edge)+x[..., :3]*edge
save(x, out/"HugeErupt.png", (1024, 1024))

# A mouthful ------------------------------------------------------------------------------------------------------------------------------------------------------
n = 1024
im, core = blank(n, n), blank(n, n)
d, c = ImageDraw.Draw(im), ImageDraw.Draw(core)
for x, y, r in ((512, 512, 350), (400, 330, 170), (720, 560, 210), (560, 740, 170), (290, 560, 150)):
    d.ellipse([x-r, y-r, x+r, y+r], fill=255)
for x, y, r in ((880, 230, 82), (150, 860, 70)):
    d.ellipse([x-r, y-r, x+r, y+r], fill=255)
arm(c, [(330, 620), (400, 450), (560, 400), (690, 470), (660, 620)], [60, 84, 70, 84, 40])
c.ellipse([400, 700, 500, 780], fill=255)
save(lava(round_off(im, 10), core, 36, 34), out/"HugeGlob.png", (256, 256))

# Where it lands: up, a crown, down again, drops ----------------------------------------------------------------------------------------------------------------------
cells = []
for k, (high, wide, loose) in enumerate(((.45, .74, 0), (1, 1, .35), (.62, 1.12, .8), (.16, 1.2, 1.15))):
    im, core = blank(n, n), blank(n, n)
    d, c = ImageDraw.Draw(im), ImageDraw.Draw(core)
    d.ellipse([n/2-370*wide*.9, 790, n/2+370*wide*.9, 960], fill=255)
    c.ellipse([n/2-250*wide*.9, 840, n/2+250*wide*.9, 915], fill=255)
    for i, (x, tall, lean) in enumerate(((-300, .5, -.5), (-165, .86, -.24), (-20, .66, .05), (130, 1, .2), (285, .6, .5))):
        x *= wide*.9
        y1 = 850-560*tall*high
        x1 = x+lean*190*high*1.2
        if high > .2:
            arm(d, [(n/2+x, 890), (n/2+x+lean*40, 850-260*tall*high), (n/2+x1, y1)], [92, 56*(1.15-.3*high), 34])
            d.ellipse([n/2+x1-46, y1-48, n/2+x1+46, y1+48], fill=255)
            arm(c, [(n/2+x, 880), (n/2+x+lean*36, 850-210*tall*high)], [36, 17])
        if loose:
            r = 40-4*i % 3*5
            xx, yy = n/2+x1+lean*150*loose+(i-2)*26*loose, y1-(150*loose if k < 2 else 60-90*loose)
            xx = min(max(xx, 80), n-80)
            d.ellipse([xx-r, yy-r*1.2, xx+r, yy+r*1.2], fill=255)
    cells.append(lava(round_off(im, 8), core, 24, 24))
save(np.vstack([np.hstack(cells[:2]), np.hstack(cells[2:])]), out/"HugeSplash.png", (1024, 1024))

# A drop of it ------------------------------------------------------------------------------------------------------------------------------------------------------
im, core = blank(n, n), blank(n, n)
d = ImageDraw.Draw(im)
for t in np.linspace(0, 1, 120):
    r, y = 40+250*math.sin(t*math.pi/2)**1.5, 150+480*t
    d.ellipse([n/2-r, y-r, n/2+r, y+r], fill=255)
ImageDraw.Draw(core).ellipse([390, 520, 620, 790], fill=255)
save(lava(round_off(im, 8), core, 58, 50), out/"HugeEmber.png", (128, 128))

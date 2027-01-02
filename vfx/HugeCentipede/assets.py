"""Pictures of the giant centipede. HugeShoes the strip it leaves behind: prints of four pairs, pressed into the ground, grey, because the ground tints them. HugeShoeBox what flies out when
it falls: a shoe box, a sneaker, a slipper and a sock. HugeWink the small yellow star that says here, and HugeTied the strokes round a lace that holds.
Star, dust, drops, clouds and petals it borrows. Run `flare bake vfx/HugeCentipede`."""
import math
import pathlib
import runpy

import numpy as np
from PIL import Image, ImageChops, ImageDraw

from flare.bake import output_dir

out = output_dir()
globals().update({k: v for k, v in runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1]/"GearStamp/ink.py")).items() if not k.startswith("__")})
LINE = "#2a2029"
n = 1024


def flat(shapes, line=18):
    """Flat colours one over the other, each with its own pen line. shapes: (mask, colour, shade colour or None)."""
    x = np.zeros((n, n, 4))
    for mask, color, shade in shapes:
        layer = toon(mask, line=line, soft=46, dark=shade or color, mid=color, light=color, gleam=color, out=LINE)
        x = over(x, layer)
    return x


def poly(points, r=10):
    im = blank(n, n)
    ImageDraw.Draw(im).polygon(points, fill=255)
    return round_off(im, r)


def strokes(x, lines, color, wide):
    """Pen strokes on top, only where something is."""
    im = blank(n, n)
    d = ImageDraw.Draw(im)
    for row in lines:
        d.line(row, fill=255, width=wide, joint="curve")
        for p in (row[0], row[-1]):
            d.ellipse([p[0]-wide/2, p[1]-wide/2, p[0]+wide/2, p[1]+wide/2], fill=255)
    k = (a(im)*x[..., 3])[..., None]
    x[..., :3] = x[..., :3]*(1-k)+rgb(color)*k
    return x


# The prints, seen from above, two rows, toes to the top. The ground is pressed in: a dark floor, a darker rim on the side of the sun, crumbs around it -------
def sole(d, holes, x, y, w, h, kind):
    d.ellipse([x-w*.5, y-h*.5, x+w*.5, y+h*.12], fill=255)            # ball
    d.ellipse([x-w*.38, y+h*.02, x+w*.38, y+h*.5], fill=255)          # heel
    d.rectangle([x-w*.34, y-h*.18, x+w*.34, y+h*.26], fill=255)
    if kind == 0:                                                    # boot: bars
        for k in range(5):
            holes.line([(x-w*.28, y-h*.34+k*h*.16), (x+w*.28, y-h*.34+k*h*.16)], fill=255, width=17)
    elif kind == 1:                                                  # sneaker: waves
        for k in range(4):
            yy = y-h*.32+k*h*.2
            holes.line([(x-w*.3+w*.1*i, yy+(13 if i % 2 else -13)) for i in range(7)], fill=255, width=14)
    elif kind == 2:                                                  # clog: dots
        for i in range(3):
            for k in range(5):
                xx, yy = x+(i-1)*w*.24, y-h*.34+k*h*.165
                holes.ellipse([xx-13, yy-13, xx+13, yy+13], fill=255)
    else:                                                            # bunny slipper: a heart and two ears in front
        for s in (-1, 1):
            d.ellipse([x+s*w*.22-24, y-h*.72, x+s*w*.22+24, y-h*.36], fill=255)
        holes.ellipse([x-38, y-h*.3, x+2, y-h*.3+44], fill=255)
        holes.ellipse([x-2, y-h*.3, x+38, y-h*.3+44], fill=255)
        holes.polygon([(x-36, y-h*.3+30), (x+36, y-h*.3+30), (x, y-h*.3+84)], fill=255)


im, hole, crumb = blank(n, n), blank(n, n), blank(n, n)
d, h, c = ImageDraw.Draw(im), ImageDraw.Draw(hole), ImageDraw.Draw(crumb)
rng = np.random.default_rng(8)
for x, y, w, hh, kind in ((205, 260, 190, 330, 0), (215, 770, 180, 300, 2), (815, 255, 185, 290, 3), (812, 760, 172, 330, 1)):
    sole(d, h, x, y, w, hh, kind)
    for _ in range(11):
        t, r = rng.uniform(0, math.tau), rng.uniform(5, 12)
        xx, yy = x+math.cos(t)*w*.68, y+math.sin(t)*hh*.62
        c.ellipse([xx-r, yy-r, xx+r, yy+r], fill=255)
im = round_off(im, 7)
m = a(im)
rim = np.clip(m-a(ImageChops.offset(im, 9, 12))*m, 0, 1)[..., None]   # the wall of the print that lies in the shade
tread = (a(hole)*m)[..., None]
col = np.broadcast_to(rgb("#a8a8a8"), (n, n, 3)).copy()
col = col*(1-tread)+rgb("#f2f2f2")*tread
col = col*(1-rim)+rgb("#5c5c5c")*rim
halo = smooth(blur(im, 13), .10, .30)
col = np.where(m[..., None] > .5, col, rgb("#ffffff"))
save(np.dstack([col, np.maximum(np.maximum(m*.92, halo*.5), a(crumb)*.85)]), out/"HugeShoes.png", (512, 512))

# What it kept in its shoes ---------------------------------------------------------------------------------------------------------------------------------
cells = []
# a box with its lid half off
x = flat([(poly([(150, 560), (560, 690), (560, 900), (150, 760)], 6), "#d9a45e", None), (poly([(560, 690), (880, 520), (880, 720), (560, 900)], 6), "#b9803f", None),
          (poly([(150, 560), (470, 420), (880, 520), (560, 690)], 6), "#5a3a24", None), (poly([(130, 420), (420, 170), (900, 300), (880, 500), (470, 395)], 8), "#cf4b43", "#a63a36"), (poly([(420, 170), (900, 300), (905, 350), (425, 232), (150, 462), (130, 420)], 5), "#e8746a", None)])
cells.append(strokes(x, [[(300, 680), (400, 712)], [(300, 740), (430, 781)]], LINE, 14))
# a sneaker from the side
body = poly([(250, 300), (470, 250), (560, 480), (800, 570), (880, 690), (860, 760), (170, 760), (190, 560)], 22)
x = flat([(body, "#4a6fb5", "#36538e"), (poly([(560, 560), (700, 545), (850, 600), (895, 720), (860, 770), (620, 770)], 20), "#f6f1e2", "#d8cdb6"), (poly([(150, 735), (890, 735), (905, 800), (870, 850), (180, 850), (145, 800)], 14), "#f6f1e2", "#d8cdb6")])
cells.append(strokes(x, [[(400, 350), (540, 320)], [(430, 430), (580, 395)], [(470, 510), (630, 470)], [(200, 800), (860, 800)]], "#f6f1e2", 26))
cells[-1] = strokes(cells[-1], [[(190, 802), (865, 802)]], "#cf4b43", 18)
# a checked slipper
body = poly([(140, 690), (260, 640), (420, 640), (560, 400), (760, 380), (890, 520), (900, 700), (860, 790), (170, 790)], 24)
x = flat([(poly([(140, 690), (180, 600), (470, 600), (560, 700), (200, 740)], 16), "#f3e7cc", "#d6c5a0"), (poly([(420, 760), (470, 560), (600, 400), (770, 380), (890, 520), (905, 720), (860, 790)], 24), "#3e9a8a", "#2f7468"), (poly([(140, 740), (890, 740), (900, 800), (860, 850), (170, 850), (135, 800)], 14), "#7a4a2c", "#5d3720")])
k = blank(n, n)
q = ImageDraw.Draw(k)
for t in (560, 680, 800):
    q.line([(t, 400), (t-60, 730)], fill=255, width=20)
for t in (500, 610):
    q.line([(450, t), (880, t+30)], fill=255, width=20)
inside = a(k)*a(poly([(450, 720), (490, 570), (610, 425), (765, 405), (868, 530), (880, 715)], 20))
x[..., :3] = x[..., :3]*(1-inside[..., None])+rgb("#8fd6c4")*inside[..., None]
cells.append(x)
# a sock with stripes and a hole at its toe
body = poly([(360, 130), (640, 130), (650, 520), (860, 680), (880, 800), (790, 880), (640, 870), (370, 690)], 34)
x = flat([(body, "#ffd35c", "#dfa935")])
b = a(body)
for y0, y1, tone in ((130, 240, "#f6f1e2"), (330, 405, "#8a5bc4"), (480, 550, "#8a5bc4")):
    s = blank(n, n)
    ImageDraw.Draw(s).rectangle([300, y0, 720, y1], fill=255)
    k = (a(s)*shrink(body, 18))[..., None]
    x[..., :3] = x[..., :3]*(1-k)+rgb(tone)*k
s = blank(n, n)
ImageDraw.Draw(s).ellipse([740, 740, 820, 810], fill=255)
k = a(s)[..., None]
x[..., :3] = x[..., :3]*(1-k)+rgb(LINE)*k
cells.append(strokes(x, [[(372, 242), (632, 242)]], LINE, 12))
save(np.vstack([np.hstack(cells[:2]), np.hstack(cells[2:])]), out/"HugeShoeBox.png", (512, 512))

# Here: a fat star with four points, and a little one that belongs to it ------------------------------------------------------------------------------------------
im = blank(n, n)
d = ImageDraw.Draw(im)
for x, y, r in ((450, 560, 385), (800, 205, 165)):
    pts = []
    for k in range(64):
        t = k/64*math.tau
        rr = r/((abs(math.cos(t))**.62+abs(math.sin(t))**.62)**(1/.62))
        pts.append((x+math.cos(t)*rr*(.86), y+math.sin(t)*rr))
    d.polygon(pts, fill=255)
im = image(np.clip(smooth(blur(im, 26), .10, .18), 0, 1))
save(toon(im, line=34, soft=50, dark="#f0a92a", mid="#ffd23f", light="#ffe98a", gleam="#fff6cf", out="#5a3510"), out/"HugeWink.png", (256, 256))

# It holds: short fat strokes in two lengths, mint, with a dark edge --------------------------------------------------------------------------------------------
im = blank(n, n)
d = ImageDraw.Draw(im)
for k in range(9):
    t = k/9*math.tau-.2
    lo, hi, w = (275, 470, 34) if k % 2 == 0 else (300, 405, 26)
    for q in np.linspace(0, 1, 30):
        r, rr = lo+(hi-lo)*q, w*(.45+.55*q)
        x, y = n/2+math.cos(t)*r, n/2+math.sin(t)*r
        d.ellipse([x-rr, y-rr, x+rr, y+rr], fill=255)
save(toon(im, line=13, soft=18, dark="#4fc79a", mid="#8ff0c4", light="#c9fbe2", gleam="#f2fff8", out="#1f4a3c"), out/"HugeTied.png", (512, 512))

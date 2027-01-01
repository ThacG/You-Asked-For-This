"""Pictures of the desk fan. Run `flare bake vfx/GearFan`.

FanLine are two strokes of wind, the long way down the picture, which scrolls along a beam. FanBlur are the blades when nobody can count them
any more. FanSweep is the floor it has blown clean, seen from above, the fan at the lower edge: pale and streaked inside, a bank of dust along
its borders. FanLeaf are four small things that are carried along: a leaf, a scrap of a form, a receipt and a crumpled ball."""
import math
import pathlib
import runpy

import numpy as np
from PIL import Image, ImageDraw

from flare.bake import output_dir

out = output_dir()
ink = runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1]/"GearStamp/ink.py"))
globals().update({k: v for k, v in ink.items() if not k.startswith("__")})


def grain(h, w, sy, sx, seed):
    """Smooth noise, sy by sx cells."""
    small = np.random.default_rng(seed).random((sy, sx)).astype(np.float32)
    return np.asarray(Image.fromarray(small).resize((w, h), Image.BICUBIC))


def flat(c, h, w):
    return np.broadcast_to(rgb(c), (h, w, 3)).copy()


# Two strokes, thick in front of their middle and gone at both ends
w, h = 512, 2048
yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
im = np.zeros((h, w, 4), np.float32)
dry = grain(h, w, 30, 60, 3)
for x0, a0, b0, wide, bow in ((.36, .03, .74, .125, .10), (.70, .40, .97, .075, -.07)):
    t = (yy/h-a0)/(b0-a0)
    here, t = (t > 0) & (t < 1), np.clip(t, 0, 1)
    k = np.where(here, np.maximum(np.sin(t**.75*math.pi), 0)**.75, 0)
    d, r = np.abs(xx-w*(x0+bow*np.sin(t*math.pi*1.6))), w*wide*k
    white = smooth(d, r, r-5)*here*smooth(k+.35*(dry-.5), .05, .22)
    dark = smooth(d, r+w*.03, r+w*.03-6)*here*smooth(k, .03, .16)
    im = over(im, np.dstack([rgb("#fff4d8")*white[..., None]+rgb("#4a3826")*(1-white)[..., None], np.maximum(white, dark*.85)]))
save(im, out/"FanLine.png", (128, 512))

# The turning blades: four soft fields of orange with drawn arcs of light in them
n = 1024
yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)/n*2-1
far, turn = np.hypot(xx, yy), np.arctan2(yy, xx)
field = .5+.5*np.cos(turn*4+far*1.4)
tone = rgb("#f2741f")*(.72+.40*field)[..., None]+rgb("#ffb56a")*(.25*smooth(field, .7, 1.))[..., None]
im = np.dstack([np.clip(tone, 0, 1), smooth(far, .97, .90)*smooth(far, .14, .24)*(.34+.42*smooth(field, .1, .9))])
rng = np.random.default_rng(8)
for i in range(13):
    r, a0, long = .28+.62*((i*5) % 13)/13, rng.uniform(0, math.tau), rng.uniform(.5, 1.5)
    t = ((turn-a0) % math.tau)/long
    wide = .012*np.maximum(np.sin(np.clip(t, 0, 1)*math.pi), 0)**.7
    im = over(im, np.dstack([flat("#ffe9c4", n, n), smooth(np.abs(far-r), wide, wide-.006)*(t < 1)*.9]))
save(im, out/"FanBlur.png", (512, 512))

# The clean floor, 27 studs wide and 28 long, the fan below
W, L, n = 27., 28., 1536
v, u = np.mgrid[0:n, 0:n].astype(np.float32)/n
d, x = (1-v)*L, (u-.5)*W                                                             # studs from the fan, and to the side
half = 2+d*math.tan(math.radians(20))
rough = (grain(n, n, 22, 22, 5)-.5)*1.1+(grain(n, n, 70, 70, 6)-.5)*.5
inside = np.minimum(half-np.abs(x)+rough*(.35+d*.045), L-1.9-d+rough*1.3-1.6*(x/12)**2)   # above 0 where it is clean
streak = np.asarray(Image.fromarray(np.random.default_rng(7).random((1, 110)).astype(np.float32)).resize((2048, 1), Image.BICUBIC))[0]
run = streak[np.clip((x/np.maximum(half, 1)*.5+.5)*2047, 0, 2047).astype(int)]
clean = smooth(inside, 0, .9)*smooth(d, .6, 3)*(.34+.36*smooth(run*.7+grain(n, n, 9, 40, 9)*.5, .55, .85))*(1-.35*d/L)
im = np.dstack([flat("#fff0cf", n, n), clean])
bank = np.exp(-((inside+.25)/.55)**2)*smooth(d, 1.2, 4)*(.55+.45*smooth(grain(n, n, 40, 40, 11), .35, .6))
im = over(im, np.dstack([np.clip(rgb("#b99566")*(.78+.34*grain(n, n, 90, 90, 12))[..., None], 0, 1), np.clip(bank, 0, 1)*.92]))
im = over(im, np.dstack([flat("#4b3524", n, n), np.exp(-((inside-.55)/.22)**2)*smooth(d, 1.2, 4)*.34]))
dots = Image.new("RGBA", (n, n))
draw = ImageDraw.Draw(dots)
rng = np.random.default_rng(14)
for i in range(190):                                                                 # crumbs on the bank
    dd, s = rng.uniform(3, L-1.6), 1 if rng.random() < .5 else -1
    xs = s*(2+dd*math.tan(math.radians(20))+rng.normal(.25, .5))
    if i % 4 == 0:
        xs, dd = rng.uniform(-9, 9), L-2.7+rng.normal(0, .5)
    px_, py, r = (xs/W+.5)*n, (1-dd/L)*n, rng.uniform(2.5, 8)
    draw.ellipse([px_-r-2, py-r*.8-2, px_+r+2, py+r*.8+2], fill=(58, 42, 30, 230))
    draw.ellipse([px_-r, py-r*.8, px_+r, py+r*.8], fill=(216, 185, 138, 255))
im = over(im, np.asarray(dots, np.float32)/255)
im[..., 3] *= smooth(np.minimum(u, 1-u), 0, .01)*smooth(v, 0, .01)
save(im, out/"FanSweep.png", (1024, 1024))

# What flies along
n, cells, line = 768, [], (38, 29, 24, 255)
for k in range(4):
    c = Image.new("RGBA", (n, n))
    dr = ImageDraw.Draw(c)
    if k == 0:                                                                       # a leaf from the desk plant
        pts = [(n*(.5+.40*math.cos(t)), n*(.5+.20*math.sin(t)*(1+.35*math.cos(t)))) for t in np.linspace(0, math.tau, 60)]
        dr.polygon(pts, fill=(196, 158, 58, 255))
        dr.polygon([p for p in pts if p[1] > n*.5]+[(n*.1, n*.5)], fill=(158, 118, 38, 255))
        dr.line([(n*.04, n*.55), (n*.86, n*.49)], fill=line, width=16)
        for i in range(4):
            for y_ in (.40, .62):
                dr.line([(n*(.3+.13*i), n*.52), (n*(.39+.13*i), n*y_)], fill=line, width=9)
    elif k == 1:                                                                     # a corner of a form
        pts = [(n*.16, n*.24), (n*.74, n*.14), (n*.86, n*.66), (n*.62, n*.72), (n*.52, n*.82), (n*.24, n*.80)]
        dr.polygon(pts, fill=(246, 231, 200, 255))
        for i in range(4):
            dr.line([(n*.24, n*(.36+.1*i)), (n*.76, n*(.27+.1*i))], fill=(105, 155, 196, 255), width=12)
        dr.polygon([(n*.62, n*.72), (n*.86, n*.66), (n*.64, n*.56)], fill=(214, 186, 138, 255))
    elif k == 2:                                                                     # a receipt that curls
        top = [(n*(.12+.76*t), n*(.42-.16*math.sin(t*5.2))) for t in np.linspace(0, 1, 40)]
        pts = top+[(x_, y_+n*.24) for x_, y_ in top][::-1]
        dr.polygon(pts, fill=(252, 244, 224, 255))
        for i in range(7):
            q = top[4+i*5]
            dr.line([(q[0], q[1]+n*.05), (q[0], q[1]+n*(.19 if i % 2 else .14))], fill=(120, 110, 104, 255), width=11)
    else:                                                                            # a crumpled ball
        rr = np.random.default_rng(3)
        pts = [(n*(.5+rr.uniform(.25, .34)*math.cos(t)), n*(.5+rr.uniform(.25, .34)*math.sin(t))) for t in np.linspace(0, math.tau, 13)[:-1]]
        dr.polygon(pts, fill=(240, 222, 188, 255))
        for i in range(0, 12, 2):
            dr.polygon([pts[i], pts[(i+1) % 12], (n*(.5+rr.uniform(-.1, .1)), n*(.5+rr.uniform(-.1, .1)))], fill=(206, 176, 128, 255) if i % 4 else (255, 243, 217, 255))
    dr.line(pts+pts[:2], fill=line, width=24, joint="curve")
    cells.append(np.asarray(c, np.float32)/255)
save(np.vstack([np.hstack(cells[:2]), np.hstack(cells[2:])]), out/"FanLeaf.png", (512, 512))

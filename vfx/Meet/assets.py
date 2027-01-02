"""Pictures for places and problems that clash. MeetNet the bright net of light on shallow water, tiles both ways. MeetFall water that falls, tiles both
ways. MeetSteam four clouds of steam, lit from below by lava. MeetFlow a ribbon of current, tiles along its length. MeetBall a bubble,
its rim and shine. MeetFoam the
same clouds as foam. MeetGrass a leaf the current carries. Run `flare bake vfx/Meet`."""
import pathlib
import runpy

import numpy as np
from PIL import ImageDraw

from flare.bake import output_dir

out = output_dir()
globals().update({k: v for k, v in runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1]/"GearStamp/ink.py")).items() if not k.startswith("__")})
TAU = 2*np.pi


def ripple(n, m, seed, parts=5, top=4):
    """Soft noise that tiles both ways, -1 to 1."""
    r = np.random.default_rng(seed)
    y, x = np.mgrid[0:n, 0:m].astype(np.float32)
    s = np.zeros((n, m), np.float32)
    for _ in range(parts*2):
        i, j = r.integers(-top, top+1), r.integers(-top, top+1)
        s += r.uniform(.4, 1)*np.sin(TAU*(i*x/m+j*y/n)+r.uniform(0, TAU))
    return s/np.abs(s).max()


def cells(n, m, count, seed, warp, stretch=1.):
    """Nearest and second nearest of some points, tiling both ways."""
    r = np.random.default_rng(seed)
    k = int(np.ceil(np.sqrt(count)))
    pts = np.array([((i+r.uniform(.12, .88))*m/k, (j+r.uniform(.12, .88))*n/k) for i in range(k) for j in range(k)], np.float32)
    y, x = np.mgrid[0:n, 0:m].astype(np.float32)
    x, y = x+ripple(n, m, seed+1)*warp, y+ripple(n, m, seed+2)*warp
    one, two = np.full((n, m), 1e9, np.float32), np.full((n, m), 1e9, np.float32)
    for px, py in pts:
        dx, dy = (x-px+m/2) % m-m/2, (y-py+n/2) % n-n/2
        d = np.hypot(dx, dy*stretch)
        two = np.where(d < one, one, np.minimum(two, d))
        one = np.minimum(one, d)
    return one, two


# The net: thick where several cells meet, thin and sometimes torn between them ---------------------------------------------------------------------
n = 1024
one, two = cells(n, n, 36, 3, 34)
wide = 9+9*(.5+.5*ripple(n, n, 8, 4, 3))
line = 1-smooth(two-one, wide*.72, wide)
knot = smooth(one, 92, 118)*(1-smooth(two-one, wide*1.9, wide*2.3))
torn = smooth(ripple(n, n, 21, 6, 6), -.72, -.6)
net = np.maximum(line*torn, knot)
save(np.dstack([np.ones((n, n, 3)), net]), out/"MeetNet.png", (512, 512))

# Falling water: long lit strands with round heads over a body that lets a little through --------------------------------------------------------------
H, W = 1024, 512
r = np.random.default_rng(4)
y, x = np.mgrid[0:H, 0:W].astype(np.float32)
x = x+ripple(H, W, 5, 4, 2)*7
white, pale, dark = (np.zeros((H, W), np.float32) for _ in range(3))
for layer, count, lo, hi in ((dark, 9, 12, 26), (pale, 15, 10, 24), (white, 15, 5, 14)):
    for i in range(count):
        cx, cy, half, long = (i+r.uniform(.1, .9))*W/count, r.uniform(0, H), r.uniform(lo, hi), r.uniform(190, 430)
        dx, dy = np.abs((x-cx+W/2) % W-W/2), (y-cy+H/2) % H-H/2
        t = np.clip(np.abs(dy)/long, 0, 1)
        layer[:] = np.maximum(layer, (1-smooth(dx-half*np.sqrt(1-t**2), -1.5, 1.5))*(t < 1))
c = np.broadcast_to(rgb("#63c9d6"), (H, W, 3)).copy()
alpha = np.full((H, W), .74, np.float32)
for where, tone, k in ((dark, "#3ba3b8", .80), (pale, "#a9ecef", .88), (white, "#f6ffff", 1.)):
    c = c*(1-where[..., None])+rgb(tone)*where[..., None]
    alpha = alpha*(1-where)+k*where
save(np.dstack([c, alpha]), out/"MeetFall.png", (256, 512))

# Steam: a cauliflower of heads, warm where the lava shines at it --------------------------------------------------------------------------------------
n = 1024
sheet, plain = np.zeros((2*n, 2*n, 4), np.float32), np.zeros((2*n, 2*n, 4), np.float32)
for k in range(4):
    r = np.random.default_rng(30+k)
    lumps = [(n/2+r.uniform(-40, 40), n/2+30, 290)]
    for i in range(9):
        t = TAU*i/9+r.uniform(-.2, .2)
        lumps.append((n/2+np.cos(t)*r.uniform(215, 290), n/2+20+np.sin(t)*r.uniform(190, 260), r.uniform(135, 200)))
    lumps.sort(key=lambda p: p[1])
    im = blank(n, n)
    d = ImageDraw.Draw(im)
    for px, py, s in lumps:
        d.ellipse([px-s, py-s, px+s, py+s], fill=255)
    im = round_off(im, 12)
    yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)
    for into, hot, shade, light in ((sheet, 1, "#aebac6", "#dfe6ea"), (plain, 0, "#8fdbe4", "#dff8fa")):
        c = np.broadcast_to(rgb(light), (n, n, 3)).copy()
        for px, py, s in lumps:
            far = np.hypot(xx-px, yy-py)
            inside = smooth(far, s+2, s-3)
            high = np.hypot(xx-px+s*.20, yy-py+s*.26)
            lit = np.hypot(xx-px+s*.34, yy-py+s*.42)
            warm = np.hypot(xx-px, yy-py+s*.95)
            low = hot*np.clip((py-n*.42)/(n*.25), 0, 1)
            for where, tone in ((inside, shade), (inside*smooth(high, s*.95, s*.92), light), (inside*smooth(lit, s*.56, s*.53), "#ffffff"),
                                (inside*low*smooth(warm, s*1.50, s*1.54), "#f3b184"), (inside*low*smooth(warm, s*1.72, s*1.76), "#ffc98a")):
                c = c*(1-where[..., None])+rgb(tone)*where[..., None]
        into[(k//2)*n:(k//2+1)*n, (k % 2)*n:(k % 2+1)*n] = np.dstack([c, a(im)])
save(plain, out/"MeetFoam.png", (512, 512))
save(sheet, out/"MeetSteam.png", (512, 512))

# A ribbon of current -----------------------------------------------------------------------------------------------------------------------------------
H, W = 2048, 512
y, x = np.mgrid[0:H, 0:W].astype(np.float32)
alpha = np.zeros((H, W), np.float32)
r = np.random.default_rng(12)
for cx, half, strong, low, high in ((256, 62, .55, 0, 2), (150, 22, .9, .05, .62), (368, 26, .85, .35, .97), (256, 11, 1, .5, 1.1), (80, 9, .8, .55, .95), (440, 8, .8, .1, .45)):
    mid = cx+26*np.sin(TAU*y/H+r.uniform(0, 1))+9*np.sin(TAU*2*y/H+r.uniform(0, 6))
    t = ((y/H-low) % 1)/(high-low) if high-low < 1 else np.full_like(y, .5)
    s = half*np.sqrt(np.clip(1-(2*t-1)**2, 0, 1))
    alpha = np.maximum(alpha, strong*(1-smooth(np.abs(x-mid)-s, -2, 2))*(s > .5))
save(np.dstack([np.ones((H, W, 3)), alpha]), out/"MeetFlow.png", (128, 512))

# The rim and the shine of a drop that hangs in the air -----------------------------------------------------------------------------------------------------
n = 1024
yy, xx = (np.mgrid[0:n, 0:n].astype(np.float32)-n/2)/(n/2*.94)
far = np.hypot(xx, yy)
body = smooth(far, 1, .992)
rim = smooth(far, .86, .90)*body
shade = smooth(np.hypot(xx+.16, yy+.20), .96, 1.0)*body
c = np.broadcast_to(rgb("#d9fbff"), (n, n, 3)).copy()
c = c*(1-shade[..., None])+rgb("#1f7f95")*shade[..., None]
alpha = np.maximum(rim*.62, shade*.78)
t = np.arctan2(yy, xx)
shine = smooth(np.abs(far-.72), .075, .068)*smooth(np.abs(t+2.35), .48, .46)
dot = smooth(np.hypot(xx+.24, yy+.72), .066, .058)
low = smooth(np.abs(far-.76), .034, .028)*smooth(np.abs(t-.85), .38, .36)
for where in (shine, dot, low):
    c = c*(1-where[..., None])+where[..., None]
    alpha = np.maximum(alpha, where)
save(np.dstack([c, alpha*body]), out/"MeetBall.png", (256, 256))

# A torn leaf of sea grass -------------------------------------------------------------------------------------------------------------------------------------------
n = 1024
im, vein = blank(n, n), blank(n, n)
d, v = ImageDraw.Draw(im), ImageDraw.Draw(vein)
t = np.linspace(0, 1, 60)
mid = np.stack([90+844*t, 560-230*np.sin(t*np.pi*.95)+120*t], 1)
half = 118*np.sin(np.pi*np.clip(t*.94+.03, 0, 1))**.75*(1-.25*t)
side = np.gradient(mid, axis=0)
side = np.stack([-side[:, 1], side[:, 0]], 1)/np.linalg.norm(side, axis=1)[:, None]
up = [tuple(m-s*h*(1-.42*(k % 9 == 5))) for k, (m, s, h) in enumerate(zip(mid, side, half))]
low = [tuple(m+s*h*(1-.5*(k % 11 == 7))) for k, (m, s, h) in enumerate(zip(mid, side, half))]
d.polygon(up+low[::-1], fill=255)
v.line([tuple(m) for m in mid[2:-6]], fill=255, width=13)
save(toon(round_off(im, 7), 16, 34, "#1f6b2c", "#46a63c", "#7fd24e", "#d5f58a", "#12351c", strokes=vein), out/"MeetGrass.png", (128, 128))

"""Pictures of the fire drill. Run `flare bake vfx/GearDrill`.

DrillJet is the water of a sprinkler, its length down the picture, and repeats at its ends: bright threads with a thin blue skin between them.
DrillRain is one falling streak. DrillRipple is the double ring on a wet floor."""
import pathlib
import runpy

import numpy as np

from flare.bake import output_dir

out = output_dir()
ink = runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1]/"GearStamp/ink.py"))
globals().update({k: v for k, v in ink.items() if not k.startswith("__")})

# The jet
w, h = 512, 1024
yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
t = yy/h*2*np.pi
q = np.random.default_rng(3)
white, blue = np.zeros((h, w), np.float32), np.zeros((h, w), np.float32)
for i in range(30):
    x0 = 256+235*np.clip(q.normal(0, .48), -1, 1)
    wide = q.uniform(2.0, 9)*(1.25-abs(x0-256)/260)
    p1, p2, p3 = q.uniform(0, 6.28, 3)
    line = x0+5*np.sin(t+p1)+2.5*np.sin(3*t+p2)
    k1, k2 = q.integers(1, 4), q.integers(3, 8)
    there = .5+.5*np.sin(k1*t+p3)
    there = smooth(there+.35*np.sin(k2*t+p2), .15, .75)
    fat = wide*(.45+.75*there)
    d = np.abs(xx-line)
    white = np.maximum(white, smooth(d, fat, fat*.35)*(.35+.65*there))
    blue = np.maximum(blue, smooth(d, fat*3.2+5, fat*.6)*(.45+.4*there))
for i in range(46):                                                       # drops that run ahead of it
    x0, y0 = 256+240*np.clip(q.normal(0, .5), -1, 1), q.uniform(0, h)
    dy = (yy-y0+h/2) % h-h/2
    r = q.uniform(3, 7)
    white = np.maximum(white, smooth(np.hypot((xx-x0), dy/2.6), r, r*.5))
side = smooth(np.abs(xx-256), 250, 150)
skin = .20*side
a = np.clip(np.maximum(white, np.maximum(blue*.62, skin)), 0, 1)*smooth(np.abs(xx-256), 254, 225)
c = rgb("#5aa2e6")*(1-blue[..., None])+rgb("#a8d6ff")*blue[..., None]
c = c*(1-white[..., None])+rgb("#ffffff")*white[..., None]
save(np.dstack([c, a]), out/"DrillJet.png", (256, 512))

# A streak of rain
w, h = 64, 512
yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
t = yy/h
fat = 2+13*t**1.4*smooth(t, 1., .93)
d = np.abs(xx-w/2)
core = smooth(d, fat*.75, fat*.25)
a = smooth(d, fat+2, fat*.5)*smooth(t, 0, .55)*smooth(t, 1, .97)
c = rgb("#8cc4f8")*(1-core[..., None])+rgb("#f6fbff")*core[..., None]
save(np.dstack([c, a*.95]), out/"DrillRain.png", (32, 256))

# What a drop leaves on the water
n = 512
yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)
dx, dy = xx-n/2, yy-n/2
r, w_ = np.hypot(dx, dy), np.arctan2(dy, dx)
wob = 4*np.sin(3*w_+1)+3*np.sin(5*w_)
big = smooth(np.abs(r-218-wob), 17, 6)
small = smooth(np.abs(r-128+wob), 11, 4)*(.55+.45*np.sin(2*w_+.7))
dark = smooth(np.abs(r-196-wob), 20, 4)*.35
a = np.clip(big+small*.8, 0, 1)
c = rgb("#f2f9ff")*a[..., None]+rgb("#3d78c0")*(1-a[..., None])
save(np.dstack([c, np.maximum(a, dark)]), out/"DrillRipple.png", (256, 256))

# The small crown a jet beats out of the floor: up, full, breaking, drops
n = 512
yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)


def limb(a, b, ra, rb):
    ax, ay = a
    bx, by = b
    k = np.clip(((xx-ax)*(bx-ax)+(yy-ay)*(by-ay))/((bx-ax)**2+(by-ay)**2), 0, 1)
    return np.hypot(xx-ax-(bx-ax)*k, yy-ay-(by-ay)*k)-(ra+(rb-ra)*k)


def crown(tips, wide, rim, drops, seed):
    q = np.random.default_rng(seed)
    d = np.full((n, n), 99., np.float32)
    if wide:
        d = np.minimum(d, (np.hypot((xx-256)/wide, (yy-430)/(wide*.20))-1)*wide*.2)
        d = np.maximum(d, -(np.hypot((xx-256)/(wide*.80), (yy-424)/(wide*.12))-1)*wide*.12)
    for x, high, fat in tips:
        foot = (256+x*wide*.8, 424)
        mid = (256+x*wide*1.02, 424-high*.55)
        tip = (256+x*wide*1.38, 424-high)
        d = np.minimum(d, limb(foot, mid, fat*rim, fat*.62))
        d = np.minimum(d, limb(mid, tip, fat*.62, fat*.16))
    for x, y, r in drops:
        d = np.minimum(d, np.hypot(xx-x, (yy-y)*.85)-r)
    a = smooth(d, 2, -2)
    deep = smooth(d, -3, -15)
    c = rgb("#3f86d0")*(1-deep[..., None])+rgb("#eaf6ff")*deep[..., None]
    low = smooth(yy, 330, 440)*.38
    c = c*(1-low[..., None])+rgb("#8cc2f2")*low[..., None]
    return np.dstack([c, a])


full = [(-1., 250, 20), (-.62, 170, 18), (-.25, 300, 21), (.18, 200, 18), (.55, 330, 22), (.95, 210, 20)]
cells = [crown([(x*.8, h*.42, f) for x, h, f in full], 105, 1.9, [], 1),
         crown(full, 128, 1.7, [(70, 130, 13), (196, 84, 11), (366, 54, 14), (452, 168, 11), (300, 150, 8)], 2),
         crown([(x*1.15, h*.55, f*.8) for x, h, f in full], 150, 1.2, [(52, 190, 13), (150, 100, 11), (262, 70, 12), (388, 96, 13), (470, 230, 11), (210, 190, 9), (330, 200, 9)], 3),
         crown([], 168, 1, [(44, 300, 11), (130, 230, 10), (230, 250, 9), (340, 220, 11), (440, 290, 10), (474, 380, 8), (90, 390, 8)], 4)]
save(np.vstack([np.hstack(cells[:2]), np.hstack(cells[2:])]), out/"DrillCrown.png", (512, 512))

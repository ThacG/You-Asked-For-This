"""Pictures of the immortality clause, see BRIEF.md.

ClauseRing is the line of embers that runs outwards over the floor when the wings open, ClauseAsh four scraps of paper that are still burning
at one side (a sheet of two by two)."""
import pathlib
import runpy

import numpy as np
from PIL import Image

from flare.bake import output_dir

out = output_dir()
ink = runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1]/"GearStamp/ink.py"))
globals().update({k: v for k, v in ink.items() if not k.startswith("__")})


def noise(h, w, sy, sx, seed):
    small = np.random.default_rng(seed).random((sy, sx)).astype(np.float32)
    return np.asarray(Image.fromarray(small).resize((w, h), Image.BICUBIC))


def mixin(c, tone, k):
    return c*(1-k[..., None])+rgb(tone)*k[..., None]


N = 1024
yy, xx = np.mgrid[0:N, 0:N].astype(np.float32)
x, y = (xx-N/2+.5)/(N/2), (yy-N/2+.5)/(N/2)
r, a = np.hypot(x, y), np.arctan2(y, x)
wob = sum(np.sin(a*k+s)*w for k, s, w in ((3, 1., .006), (7, 2., .005), (13, .4, .004), (29, 3., .003)))
n1, n2 = noise(N, N, 60, 60, 1), noise(N, N, 170, 170, 2)
d = r-(.86+wob)
strong = .55+.45*np.sin(a*5+1)*np.sin(a*3)+.35*(n1-.5)
core = smooth(np.abs(d), .010+.006*strong, .003)
hot = smooth(np.abs(d), .024, .006)*smooth(n2, .30, .55)
glow = np.exp(-np.abs(d)/np.where(d > 0, .028, .075))*.55*(r < .99)
ash = smooth(d, -.16, -.01)*(d < 0)*smooth(n2, .52, .70)*.5
c = np.broadcast_to(rgb("#ff7a18"), (N, N, 3)).copy()
c = mixin(c, "#ffb640", hot)
c = mixin(c, "#fff2c0", core)
c = mixin(c, "#3a1a0c", ash*(1-hot)*.9)
m = np.clip(np.maximum.reduce([core, hot*.95, glow*(.6+.6*strong), ash]), 0, 1)*smooth(r, .995, .97)
save(np.dstack([c, m]), out/"ClauseRing.png", (512, 512))

S = 512
yy, xx = np.mgrid[0:S, 0:S].astype(np.float32)
tiles = []
for i in range(4):
    x, y = (xx-S/2)/(S/2), (yy-S/2)/(S/2)
    t = i*1.7+.4
    u, v = x*np.cos(t)-y*np.sin(t), x*np.sin(t)+y*np.cos(t)
    n1, n2 = noise(S, S, 7, 7, 10+i), noise(S, S, 26, 26, 20+i)
    u = u+.10*np.sin(v*3+i)
    box = np.minimum(.52-np.abs(u), .40-np.abs(v)+.10*np.sin(u*4+i))
    burnt = box+(n1-.5)*.16+(n2-.5)*.07
    eat = (.30-u)+(n1-.5)*.42+(n2-.5)*.12            # the side where the fire is
    k = np.minimum(burnt, eat)
    c = np.broadcast_to(rgb("#f4deb0"), (S, S, 3)).copy()
    c = mixin(c, "#cfa468", smooth(n1, .45, .75)*.6)
    c = mixin(c, "#5a3a22", smooth(np.abs(np.mod(v*9, 1)-.5), .22, .14)*smooth(noise(S, S, 20, 9, 30+i), .38, .46)*.7)
    c = mixin(c, "#7a3a12", smooth(eat, .20, .08))
    c = mixin(c, "#1e0d06", smooth(eat, .10, .04))
    c = mixin(c, "#ff7a18", smooth(eat, .045, .02)*(burnt > 0))
    c = mixin(c, "#ffe08a", smooth(eat, .018, .0)*smooth(n2, .35, .6))
    tiles.append(np.dstack([c, smooth(k, -.004, .006)]))
save(np.vstack([np.hstack(tiles[:2]), np.hstack(tiles[2:])]), out/"ClauseAsh.png", (512, 512))

# The signature. The pen in the game follows the same points, see SIGN in GearFxClause: from -1 to 1 across, and as high as it is there
SIGN = [(-.92, -.16), (-.78, .10), (-.58, .34), (-.50, .22), (-.64, -.08), (-.70, -.24), (-.48, -.04), (-.34, .07), (-.36, -.12), (-.20, .05), (-.10, .08), (-.14, -.10), (.02, .05), (.12, .06), (.08, -.12), (.26, .0), (.44, .06), (.62, .0), (.94, .14)]
W, H = 1024, 448
pts = np.array(SIGN, float)
pts = np.vstack([2*pts[0]-pts[1], pts, 2*pts[-1]-pts[-2]])
line = []
for i in range(1, len(pts)-2):
    for t in np.linspace(0, 1, 200, endpoint=False):
        p0, p1, p2, p3 = pts[i-1:i+3]
        line.append(.5*((2*p1)+(-p0+p2)*t+(2*p0-5*p1+4*p2-p3)*t*t+(-p0+3*p1-3*p2+p3)*t**3))
line = np.array(line)
go = np.gradient(line, axis=0)
turn = np.abs(go[:, 0]*.75-go[:, 1]*.66)/np.maximum(1e-6, np.hypot(go[:, 0], go[:, 1]))
u = np.linspace(0, 1, len(line))
wide = (4.5+9*turn)*np.clip(np.minimum(u*14, (1-u)*7), .15, 1)
yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
near = np.full((H, W), 1e9, np.float32)
for (px, py), w in zip(line[::2], wide[::2]):
    cx, cy = (px*.5+.5)*W, H/2-py*W/2
    x0, x1, y0, y1 = int(max(0, cx-70)), int(min(W, cx+70)), int(max(0, cy-70)), int(min(H, cy+70))
    near[y0:y1, x0:x1] = np.minimum(near[y0:y1, x0:x1], np.hypot(xx[y0:y1, x0:x1]-cx, yy[y0:y1, x0:x1]-cy)-w)
core = smooth(near, 1.5, -1.5)
c = np.broadcast_to(rgb("#ff8a1e"), (H, W, 3)).copy()
c = mixin(c, "#ffd76a", smooth(near, 5, 0))
c = mixin(c, "#fff8dc", smooth(near, -1, -6))
save(np.dstack([c, np.clip(core+np.exp(-np.maximum(near, 0)/11)*.6*smooth(near, 68, 40), 0, 1)]), out/"ClauseSign.png", (512, 224))

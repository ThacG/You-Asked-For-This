"""Pictures of the immortality clause, see BRIEF.md.

ClauseRing is the golden circle on the floor under the wings, ClauseDown four white feathers (a sheet of two by two), ClauseSign the signature."""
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


def line(d, w):
    return smooth(np.abs(d), w+.0028, w-.0012)


def petals(n, turn=0.):                                                              # -1 to 1 within one of n parts of the circle
    return np.mod((a+turn)/(2*np.pi)*n, 1)*2-1


gold = np.maximum.reduce([line(r-.955, .0045), line(r-.925, .0016), line(r-.70, .0032), line(r-.675, .0014)])
t = petals(24)
gold = np.maximum(gold, line(r-(.8125+.085*np.cos(t*np.pi)), .0028)*.95)               # two waves between the lines, woven into each other
gold = np.maximum(gold, line(r-(.8125-.085*np.cos(t*np.pi)), .0028)*.95)
for k, turn in ((24, 0.), (24, np.pi/24)):                                           # a leaf in every loop
    t = petals(k, turn)*np.pi/k*.8125
    leaf = np.hypot(t/.020, (r-.8125)/.038)
    gold = np.maximum(gold, smooth(np.abs(leaf-1), .16, .04))
    gold = np.maximum(gold, smooth(np.abs(t), .0022, .0008)*smooth(np.abs(r-.8125), .030, .026)*.9)
t = petals(120)
gold = np.maximum(gold, smooth(np.abs(t), .16, .08)*smooth(np.abs(r-.645), .016, .012)*.9) # the lines of a clock
t = petals(12, np.pi/12)
gold = np.maximum(gold, smooth(np.abs(t), .07, .03)*smooth(np.abs(r-.625), .036, .030))
star = petals(8, np.pi/8)*np.pi/8                                                   # eight rays that grow out of the circle
ray = np.abs(star)*r-.030*np.clip((r-.20)/.2, 0, 1)*np.clip((.60-r)/.25, 0, 1)
gold = np.maximum(gold, smooth(np.abs(ray), .0042, .0015)*(r > .20)*(r < .60)*.8)
gold = np.maximum(gold, line(r-.585, .0016)*.8)
near = np.asarray(Image.fromarray((gold*255).astype(np.uint8)).resize((128, 128), Image.BOX).resize((N, N), Image.BICUBIC)).astype(np.float32)/255
c = np.broadcast_to(rgb("#f0a83a"), (N, N, 3)).copy()
c = mixin(c, "#ffdf8c", smooth(gold, .35, .8))
c = mixin(c, "#fff7dc", smooth(gold, .8, 1.))
m = np.clip(np.maximum(gold, near*.62)+.10*smooth(r, .97, .90)*smooth(r, .1, .8), 0, 1)*smooth(r, .995, .97)
save(np.dstack([c, m]), out/"ClauseRing.png", (1024, 1024))

S = 512
yy, xx = np.mgrid[0:S, 0:S].astype(np.float32)
tiles = []
for i, (turn, bend, wide) in enumerate(((.9, .55, .25), (-.7, -.5, .20), (2.3, .8, .29), (-2.2, .35, .15))): # four feathers of down, each bent its own way
    x, y = (xx-S/2)/(S/2), (yy-S/2)/(S/2)
    u, v = x*np.cos(turn)-y*np.sin(turn), x*np.sin(turn)+y*np.cos(turn)
    q = (v+.80)/1.6                                                                 # from the quill to the tip
    u = u-bend*((q-.5)**2-.12)
    w = wide*np.interp(q, (0, .16, .2, .45, .8, .95, 1), (.05, .05, .5, 1, .78, .34, .03))
    n = noise(S, S, 46, 7, 40+i)
    split = smooth(np.abs(np.mod(q*3+i*.37+np.abs(u)*1.4, 1)-.5), .05, .02)*smooth(np.abs(u), wide*.4, wide*.75)
    edge = w*(1+.10*(n-.5))-np.abs(u)-split*.07
    c = np.broadcast_to(rgb("#f6f3fc"), (S, S, 3)).copy()
    c = mixin(c, "#b3aedb", smooth(u/np.maximum(w, .01), .0, .9)*.7)
    c = mixin(c, "#a49fd2", smooth(np.abs(np.mod(q*26-np.abs(u)*16, 1)-.5), .22, .08)*.28*smooth(np.abs(u), .01, .05))
    c = mixin(c, "#ffffff", smooth(-u/np.maximum(w, .01), .2, .9)*.8)
    c = mixin(c, "#ffe6ac", smooth(np.abs(u), .016, .008))
    tiles.append(np.dstack([c, smooth(edge, -.003, .007)*(q > 0)*(q < 1)]))
save(np.vstack([np.hstack(tiles[:2]), np.hstack(tiles[2:])]), out/"ClauseDown.png", (512, 512))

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
c = np.broadcast_to(rgb("#f2a42c"), (H, W, 3)).copy()
c = mixin(c, "#ffdd80", smooth(near, 5, 0))
c = mixin(c, "#fff8dc", smooth(near, -1, -6))
save(np.dstack([c, np.clip(core+np.exp(-np.maximum(near, 0)/11)*.6*smooth(near, 68, 40), 0, 1)]), out/"ClauseSign.png", (512, 224))

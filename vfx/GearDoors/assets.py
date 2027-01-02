"""Pictures of the revolving doors. Run `flare bake vfx/GearDoors`.

DoorsSpin is what fast glass looks like, seen from the front: bands of pale strokes round a middle that stays free. DoorsDizzy is the curl
that turns over the head of a monster that has just come out. Strokes and dust are those of the emergency slide."""
import math
import pathlib
import runpy

import numpy as np
from PIL import ImageDraw

from flare.bake import output_dir

out = output_dir()
ink = runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1]/"GearStamp/ink.py"))
globals().update({k: v for k, v in ink.items() if not k.startswith("__")})

# Blurred glass
n = 1024
core = blank(n, n)
d = ImageDraw.Draw(core)
q = np.random.default_rng(77)
for i in range(30):
    r, start, long = n*(.27+.20*q.random()**.7), q.uniform(0, math.tau), q.uniform(.35, 1.15)
    wide = n*q.uniform(.004, .017)
    for t in np.linspace(0, 1, 500):
        a_, w = start+long*t, wide*math.sin(math.pi*t**1.5)
        x, y = n/2+(r+n*.02*t)*math.cos(a_), n/2+(r+n*.02*t)*math.sin(a_)
        d.ellipse([x-w, y-w, x+w, y+w], fill=255)
c = np.maximum(a(core), blur(core, 7)*.55)
far = np.hypot(*(np.mgrid[0:n, 0:n].astype(np.float32)/n*2-1))
save(np.dstack([np.broadcast_to(rgb("#f4ecff"), (n, n, 3)), c*.85*smooth(far, .99, .90)]), out/"DoorsSpin.png", (512, 512))

# Dizzy
n = 768
core, edge = blank(n, n), blank(n, n)
for t in np.linspace(0, 1, 1600):
    a_, r = t*math.tau*2.15, n*(.06+.34*t)
    x, y, w = n/2+r*math.cos(a_), n/2+r*math.sin(a_)*.94, n*(.010+.020*math.sin(math.pi*min(1, t*1.05))**.7)
    for im, more in ((core, 0), (edge, 8)):
        ImageDraw.Draw(im).ellipse([x-w-more, y-w-more, x+w+more, y+w+more], fill=255)
for a_, r, s in ((.6, .43, .060), (3.5, .42, .05), (5.1, .44, .04)):                   # three stars that go with it
    x, y = n/2+n*r*math.cos(a_), n/2+n*r*math.sin(a_)
    for im, more in ((core, 0), (edge, 9)):
        ImageDraw.Draw(im).polygon([(x+(n*s*(1 if i % 2 == 0 else .48)+more)*math.cos(math.pi*i/5), y+(n*s*(1 if i % 2 == 0 else .48)+more)*math.sin(math.pi*i/5)) for i in range(10)], fill=255)
e, c = a(edge), a(core)[..., None]
save(np.dstack([rgb("#3a2a22")*(1-c)+rgb("#fff1d2")*c, e]), out/"DoorsDizzy.png", (256, 256))

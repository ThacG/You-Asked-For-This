"""Pictures of the emergency slide. Run `flare bake vfx/GearSlide`.

SlidePuff are four clouds of dust with many heads, as they jump up beside a piece of rubber that slaps down. SlideStroke are two cream strokes
with an ink edge that run along with something quick, SlideBend two that go round a bend, and SlideOh the marks over somebody who is surprised.
The revolving doors use them too."""
import math
import pathlib
import runpy

import numpy as np
from PIL import Image, ImageDraw

from flare.bake import output_dir

out = output_dir()
ink = runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1]/"GearStamp/ink.py"))
globals().update({k: v for k, v in ink.items() if not k.startswith("__")})

# Dust with heads
n, cells = 768, []
for k in range(4):
    q = np.random.default_rng(210+k)
    im = blank(n, n)
    d = ImageDraw.Draw(im)
    big = ((.42, .47, .235), (.56, .50, .225), (.38, .55, .20), (.60, .44, .215))[k]   # one large head, and small ones that lean on it
    lobes = [tuple(n*v for v in big)]
    for i in range(7):
        t = (i+.5)/7
        r = n*q.uniform(.065, .145)*(1.15 if i % 3 == 0 else 1)
        lobes.append((n*(.12+.76*t), n*(.66+.05*math.sin(i*2.3+k)), r))
    for i in range(3):
        a_ = q.uniform(-2.9, -.3)
        lobes.append((lobes[0][0]+big[2]*n*math.cos(a_), lobes[0][1]+big[2]*n*.9*math.sin(a_), n*q.uniform(.06, .11)))
    heads = len(lobes)
    for x, y, r in lobes:
        d.ellipse([x-r, y-r, x+r, y+r], fill=255)
    for i in range(2+k % 2):                                                          # crumbs of it
        x, y, r = n*(q.uniform(.08, .2) if q.random() < .5 else q.uniform(.8, .92)), n*q.uniform(.22, .5), n*q.uniform(.018, .034)
        d.ellipse([x-r, y-r*1.1, x+r, y+r*.9], fill=255)
    curls = Image.new("L", (n, n))
    c = ImageDraw.Draw(curls)
    for x, y, r in lobes[:heads]:                                                     # each head has a line of its own
        for j in range(60):
            a_ = -3.3+3.6*j/59                                                       # curled in
            w, r_ = n*.0065*math.sin(math.pi*(j+1)/61), r*(.66-.30*j/59)
            px, py = x+r_*math.cos(a_)+r*.08, y+r_*math.sin(a_)+r*.1
            c.ellipse([px-w, py-w, px+w, py+w], fill=125)
    cells.append(toon(round_off(im, 6), line=11, soft=34, dark="#cfae7d", mid="#efdcb2", light="#fff3d6", gleam="#fffaf0", out="#4a3222", strokes=curls, shine=.5))
save(np.vstack([np.hstack(cells[:2]), np.hstack(cells[2:])]), out/"SlidePuff.png", (768, 768))


def stroke(d, f, wide, more=0.):
    """A line that swells and ends in a point at both sides."""
    for t in np.linspace(0, 1, 700):
        x, y = f(t)
        r = wide*max(0., math.sin(math.pi*t**.8))**.8/2+more
        d.ellipse([x-r, y-r, x+r, y+r], fill=255)


# Strokes. They go to the right, because that is where a particle flies that lies along its way
RAYS = [(math.sin(math.radians(v)), math.cos(math.radians(v))) for v in (-38, 0, 38)]
for name, lines in {
    "SlideStroke": [(lambda t: (n*(.40+.07*math.sin(t*2.6)), n*(.92-.84*t)), 30), (lambda t: (n*(.60+.05*math.sin(t*2.6)), n*(.78-.52*t)), 22)],
    "SlideBend": [(lambda t: (n*(.14+.72*math.sin(t*1.5)), n*(.90-.74*(1-math.cos(t*1.5)))), 30), (lambda t: (n*(.34+.50*math.sin(t*1.5)), n*(.96-.50*(1-math.cos(t*1.5)))), 20)],
    "SlideOh": [(lambda t, s=s, c=c: (n*(.5+s*(.20+.27*t)), n*(.82-c*(.20+.34*t))), 62) for s, c in RAYS],
}.items():
    core, edge = blank(n, n), blank(n, n)
    for f, wide in lines:
        stroke(ImageDraw.Draw(edge), f, wide*1.15, 7), stroke(ImageDraw.Draw(core), f, wide)
    c = a(core)[..., None]
    x = np.dstack([rgb("#3a2a22")*(1-c)+rgb("#fff1d2")*c, a(edge)])
    save(x if name == "SlideOh" else np.rot90(x, -1), out/f"{name}.png", (256, 256))

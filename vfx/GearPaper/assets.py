"""Pictures of the paper storm. Run `flare bake vfx/GearPaper`.

PaperTurn is one form that tumbles, sixteen steps. PaperPuff are four puffs of floor dust. PaperWind are the drawn lines of the wind round a
foot, PaperOrbit the strokes along the way the birds fly, PaperShadow the shadows of a ring of birds, both seen from above. PaperDoodle is what somebody drew on the last form. PaperEdge is what
whoever is inside sees at the left border of the view."""
import math
import pathlib
import runpy

import numpy as np
from PIL import Image, ImageDraw

from flare.bake import output_dir

out = output_dir()
ink = runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1]/"GearStamp/ink.py"))
globals().update({k: v for k, v in ink.items() if not k.startswith("__")})
LINE, FORM, SHADE, LIT, BACK = "#1d1a22", "#f3e2c0", "#cfae7c", "#fff4da", "#dcc193"
BLUE = "#5f93bd"


def px(c, k=255):
    return tuple(int(v*255) for v in rgb(c))+(k,)


def mix(a_, b_, t):
    return tuple(int(255*v) for v in rgb(a_)*(1-t)+rgb(b_)*t)+(255,)


def sheet(im, place, wide=1., high=1.34, lines=7, edge=14, tone=FORM, shade=SHADE, lit=.5, head=True, blue=BLUE):
    """One form drawn through place(u, v) -> x, y, which bends and turns it. u and v run from -1 to 1."""
    d = ImageDraw.Draw(im)
    t = np.linspace(-1, 1, 26)
    rim = [place(u, -1) for u in t]+[place(1, v) for v in t]+[place(u, 1) for u in t[::-1]]+[place(-1, v) for v in t[::-1]]
    d.polygon(rim, fill=mix(shade, tone, lit))
    for v0 in np.linspace(-1, 1, 14)[:-1]:                                          # a soft fold of light across it
        k = .5+.5*math.sin(v0*2.2+1)
        d.polygon([place(u, v0) for u in t]+[place(u, v0+2/13) for u in t[::-1]], fill=mix(shade, LIT if lit > .55 else tone, min(1, lit*(.75+.45*k))))
    thin = max(2, edge//4)
    if blue:
        for i in range(lines+1):
            v = -.82+1.64*i/lines
            d.line([place(u*.84, v) for u in t], fill=px(blue), width=thin*(2 if i == 1 and head else 1))
        for u in (-.84, .84, -.3, .35):
            d.line([place(u, v*.82) for v in np.linspace(-1 if abs(u) > .5 else -.72, 1, 20)], fill=px(blue), width=thin)
    d.line(rim+rim[:2], fill=px(LINE), width=edge, joint="curve")
    for p in rim[::26]:
        d.ellipse([p[0]-edge/2, p[1]-edge/2, p[0]+edge/2, p[1]+edge/2], fill=px(LINE))


def arr(im):
    return np.asarray(im, np.float32)/255


# The tumbling form: it turns over its own short way, and sways
n, cells = 1024, []
for k in range(16):
    a_ = math.tau*k/16
    im = Image.new("RGBA", (n, n))

    def place(u, v, a_=a_):
        curl = .22*(u*u-.4)*math.cos(a_)+.16*math.sin(v*1.7+a_)
        x, y, z = u*.52, v*.70, curl
        y, z = y*math.cos(a_)-z*math.sin(a_), y*math.sin(a_)+z*math.cos(a_)          # over
        b = .45*math.sin(a_*1+.6)
        x, y = x*math.cos(b)-y*math.sin(b), x*math.sin(b)+y*math.cos(b)
        q = 1/(1.9-z*.55)
        return n*(.5+x*q*1.05), n*(.5+y*q*1.05)
    front = math.cos(a_) > 0
    sheet(im, place, edge=30, lit=.25+.75*abs(math.cos(a_-.5)), tone=FORM if front else BACK, blue=BLUE if front else None)
    cells.append(arr(im))
save(np.vstack([np.hstack(cells[i*4:i*4+4]) for i in range(4)]), out/"PaperTurn.png", (1024, 1024))

# Dust from the floor, drawn as round puffs
n, cells = 1024, []
for k in range(4):
    rng = np.random.default_rng(60+k)
    im = blank(n, n)
    d = ImageDraw.Draw(im)
    for i in range(9):
        t = i/8*2-1
        r = n*(.17-.07*abs(t)**1.6)*rng.uniform(.8, 1.15)
        x, y = n*(.5+.30*t), n*(.60-.13*(1-t*t)*rng.uniform(.4, 1.5))
        d.ellipse([x-r, y-r, x+r, y+r], fill=255)
    cells.append(toon(round_off(im, 9), line=11, soft=54, dark="#b3946a", mid="#dcc49a", light="#efdcb4", gleam="#fbefd2", out="#7c6242", shine=.5))
save(np.vstack([np.hstack(cells[:2]), np.hstack(cells[2:])]), out/"PaperPuff.png", (512, 512))

# The wind round the foot: long arcs, thick in the middle and gone at their ends, ivory with a dark line beside them
n = 2048
im = np.zeros((n, n, 4), np.float32)
yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)/n*2-1
far, turn = np.hypot(xx, yy), np.arctan2(yy, xx)
rng = np.random.default_rng(4)
for i in range(13):
    r, a0, long = .50+.46*((i*7) % 13)/13, rng.uniform(0, math.tau), rng.uniform(1.3, 2.9)
    t = ((turn-a0) % math.tau)/long
    wide = (.008+.014*rng.random())*np.maximum(np.sin(np.clip(t, 0, 1)*math.pi), 0)**.8
    d = far-(r+.035*(t-.5))                                                         # each opens outwards a little
    here = (t < 1)
    white, dark = smooth(np.abs(d), wide, wide-.004)*here, smooth(np.abs(d+wide*1.25), wide*.95, wide*.95-.004)*here
    tone = rgb("#fff0cd")*white[..., None]+rgb("#4b3a2a")*(1-white)[..., None]
    im = over(im, np.dstack([tone, np.maximum(white, dark)]))
save(im, out/"PaperWind.png", (1024, 1024))

# The way the birds fly: two thin strokes that run round and end in points, drawn where the birds are not
n = 2048
im = np.zeros((n, n, 4), np.float32)
for r, a0, long, wide0 in ((.93, .2, 2.5, .009), (.93, 3.35, 2.3, .010), (.875, 1.3, 1.5, .006), (.875, 4.5, 1.7, .006), (.975, 2.4, 1.2, .005), (.975, 5.6, 1.1, .005)):
    t = ((turn-a0) % math.tau)/long
    wide = wide0*np.maximum(np.sin(np.clip(t, 0, 1)*math.pi), 0)**.7
    d, here = far-r, t < 1
    white, dark = smooth(np.abs(d), wide, wide-.003)*here, smooth(np.abs(d), wide+.004, wide+.001)*here*(wide > .0012)
    im = over(im, np.dstack([rgb("#fff3d6")*white[..., None]+rgb("#3a2d24")*(1-white)[..., None], np.maximum(white, dark*.8)]))
save(im, out/"PaperOrbit.png", (1024, 1024))

# Shadows of birds that circle, from above: soft, in the colour of the floor's own shade
n = 1536
im = blank(n, n)
d = ImageDraw.Draw(im)
for i in range(11):
    a_ = math.tau*i/11+rng.uniform(-.12, .12)
    r, k = n*(.37+.06*((i*5) % 3-1)), n*.085*rng.uniform(.75, 1.25)
    cx, cy = n/2+r*math.cos(a_), n/2+r*math.sin(a_)
    fx, fy = -math.sin(a_), math.cos(a_)                                            # where it flies
    at = lambda f, s: (cx+k*(fx*f-fy*s), cy+k*(fy*f+fx*s))
    d.polygon([at(1.25, 0), at(.35, .16), at(.25, 1.25), at(-.15, .9), at(-.3, .2), at(-1.15, .05), at(-1.15, -.05), at(-.3, -.2), at(-.15, -.9), at(.25, -1.25), at(.35, -.16)], fill=255)
m = blur(im, 7)
save(np.dstack([np.broadcast_to(rgb("#2a1f1a"), (n, n, 3)), m*.62]), out/"PaperShadow.png", (512, 512))

# The last form. Somebody had time to draw: the monster, looking the wrong way
w, h = 1200, 1600
im = Image.new("RGBA", (w, h))
sheet(im, lambda u, v: (w*(.5+.455*u+.01*math.sin(v*3)), h*(.5+.465*v+.008*math.sin(u*4))), edge=26, lines=9, lit=.95)
d = ImageDraw.Draw(im)
pen, rough = px("#2b2a52"), np.random.default_rng(9)


def scribble(points, width=17, close=False):
    """A line drawn by hand, twice, never quite the same."""
    points = points+points[:1] if close else points
    for k in range(2):
        line = []
        for (x0, y0), (x1, y1) in zip(points, points[1:]):
            for t in np.linspace(0, 1, 9):
                line.append((x0+(x1-x0)*t+rough.normal(0, 2.6), y0+(y1-y0)*t+rough.normal(0, 2.6)))
        d.line(line, fill=pen, width=width-5*k, joint="curve")


def ring(x, y, rx, ry, a0=0., a1=math.tau, width=17):
    scribble([(x+rx*math.cos(t), y+ry*math.sin(t)) for t in np.linspace(a0, a1, 26)], width)


ring(600, 900, 300, 330)                                                             # the body
ring(505, 760, 78, 86), ring(675, 755, 78, 86)                                        # both eyes look to the left
for x in (462, 632):
    d.ellipse([x-27, 735, x+27, 789], fill=pen)
scribble([(470, 985), (540, 950), (610, 990), (690, 955), (760, 985)])
scribble([(560, 962), (575, 1010), (600, 985)]), scribble([(655, 972), (672, 1016), (697, 962)])
scribble([(400, 655), (330, 540), (455, 610)]), scribble([(745, 610), (865, 530), (800, 660)])      # horns
scribble([(315, 960), (215, 1060), (235, 1120)]), scribble([(885, 900), (1000, 780), (985, 690), (930, 650)])     # one arm scratches the head
scribble([(480, 1215), (470, 1330), (410, 1345)]), scribble([(710, 1215), (725, 1330), (790, 1340)])
ring(1005, 480, 62, 70, -2.9, 1.3, 20), scribble([(1020, 545), (1010, 610)], 20)            # the question mark
d.ellipse([995, 640, 1027, 672], fill=pen)
save(arr(im), out/"PaperDoodle.png", (384, 512))

# What you see of it from inside: forms and dark sheets that reach in from the left, none as far as the next
w, h = 1000, 2000
im = Image.new("RGBA", (w, h))
rng = np.random.default_rng(12)
for i in range(19):
    layer = i/18
    y = h*((i*7) % 19)/18
    reach = w*(.16+.40*rng.random()**1.5)*(1.25-.5*layer)*(.55+.45*abs(y/h*2-1))
    dark = i % 5 in (0, 3) and i < 15
    a_, size = rng.uniform(-.9, .9), w*rng.uniform(.26, .36)
    cx, cy = reach-size*.7, y

    def place(u, v, a_=a_, size=size, cx=cx, cy=cy, k=rng.uniform(-.2, .2)):
        x, yv = u*size*.78, v*size+k*size*u*u
        return cx+x*math.cos(a_)-yv*math.sin(a_), cy+x*math.sin(a_)+yv*math.cos(a_)
    if dark:
        sheet(im, place, edge=14, tone="#33457f" if i % 2 else "#403d47", shade="#211f29", lit=.75, blue=None)
    else:
        sheet(im, place, edge=14, lit=.45+.5*layer)
x = arr(im)
x[..., 3] *= smooth(np.linspace(1, 0, w), 0, .25)[None]
save(x, out/"PaperEdge.png", (256, 512))

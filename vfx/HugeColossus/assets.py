"""Pictures of the stone colossus, all in greys or with one colour of their own, so that the game tints them. HugeBird and HugeBirdL a bird
that flaps, to the right and to the left, two by two pictures that repeat. HugeMoss four scraps of hanging moss. HugeFlower a flower from above. HugeShine the soft light over an eye, in
bands. HugeFly a firefly. Everything else it borrows from HugeWorm, HugeHouse and CapsuleRun. Run `flare bake vfx/HugeColossus`."""
import math
import pathlib
import runpy

import numpy as np
from PIL import ImageDraw

from flare.bake import output_dir

out = output_dir()
globals().update({k: v for k, v in runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1]/"GearStamp/ink.py")).items() if not k.startswith("__")})
LINE = "#2a2029"
GREY = dict(dark="#9a908e", mid="#d6d0cd", light="#ffffff", gleam="#ffffff")

# A bird, from the side and a little below. Its wings go up, out, down and out again ----------------------------------------------------------------
n = 1024


def curve(points, many=24):
    """A closed outline that goes softly through the points."""
    p = np.array(points, float)
    t = np.linspace(0, 1, many, endpoint=False)[:, None]
    out_ = []
    for i in range(len(p)):
        a0, a1, a2, a3 = p[i-1], p[i], p[(i+1) % len(p)], p[(i+2) % len(p)]
        out_ += list(.5*(2*a1+(a2-a0)*t+(2*a0-5*a1+4*a2-a3)*t**2+(3*a1-a0-3*a2+a3)*t**3))
    return [tuple(v) for v in out_]


cells = []
TONES = dict(**GREY, out=LINE)
for lift in (1.0, .42, -.62, .42):
    cx, cy = n/2+10, n*.57-36*lift

    def wing(back, side):
        """From the shoulder out to a round tip with two notches, up, out or down."""
        im, up = blank(n, n), lift*side
        d = ImageDraw.Draw(im)
        for k, (long, late) in enumerate(((430, 0), (375, .30), (300, .58))):     # three fat feathers
            turn = math.radians(-112 if up > .8 else -152 if up > 0 else 118)+(late*(-.62 if up > 0 else .62))
            for t in np.linspace(0, 1, 40):
                r = 78*(1-.55*t)*math.sin(math.pi*min(1, .42+t*.58))**.4+8
                x, y = cx+40+back-k*52+math.cos(turn)*long*t, cy-30+math.sin(turn)*long*t
                d.ellipse([x-r, y-r, x+r, y+r], fill=255)
        return toon(round_off(im, 7), line=19, soft=30, **TONES)
    im = blank(n, n)
    d = ImageDraw.Draw(im)
    d.polygon(curve([(cx-190, cy-30), (cx-60, cy-105), (cx+120, cy-100), (cx+225, cy-60), (cx+190, cy+50), (cx+20, cy+120), (cx-130, cy+65)]), fill=255)     # its round body
    d.ellipse([cx+120, cy-185, cx+310, cy+5], fill=255)                                                                                                     # its head
    d.polygon([(cx+290, cy-120), (cx+400, cy-72), (cx+285, cy-35)], fill=255)                                                                                # its beak
    d.polygon([(cx-150, cy-50), (cx-400, cy-85), (cx-350, cy-5), (cx-395, cy+55), (cx-140, cy+50)], fill=255)                                                 # its tail
    bird = over(wing(70, .96), toon(round_off(im, 7), line=19, soft=34, **TONES))
    eye = blank(n, n)
    ImageDraw.Draw(eye).ellipse([cx+208, cy-130, cx+252, cy-86], fill=255)
    k = a(eye)[..., None]
    bird[..., :3] = bird[..., :3]*(1-k)+rgb(LINE)*k
    cells.append(over(bird, wing(-20, 1)))
save(np.vstack([np.hstack(cells[:2]), np.hstack(cells[2:])]), out/"HugeBird.png", (512, 512))
cells = [c[:, ::-1] for c in cells]                                     # a cloud cannot be turned over, so there is one for each way
save(np.vstack([np.hstack(cells[:2]), np.hstack(cells[2:])]), out/"HugeBirdL.png", (512, 512))

# Moss that has come off: a cushion on top, and locks of it that hang down --------------------------------------------------------------------------------
cells = []
for seed, locks in ((2, 7), (5, 5), (9, 8), (13, 4)):
    rng = np.random.default_rng(seed)
    im, deep = blank(n, n), blank(n, n)
    d, dd = ImageDraw.Draw(im), ImageDraw.Draw(deep)
    wide = 82*locks**.5
    for i in range(locks*2):
        x, y, r = n/2+wide*rng.uniform(-1, 1)*1.25, n*.34+rng.uniform(-45, 45), rng.uniform(75, 120)
        d.ellipse([x-r, y-r*.8, x+r, y+r*.8], fill=255)
    for i in range(locks):
        x = n/2+(i-(locks-1)/2)/locks*wide*3
        long, sway = rng.uniform(190, 430)*(1-.35*abs(i-(locks-1)/2)/locks*2), rng.uniform(-60, 60)
        for t in np.linspace(0, 1, 60):
            r = 74*(1-t)**.55+10
            px, py = x+sway*t**1.5+12*math.sin(t*13+i), n*.36+long*t
            d.ellipse([px-r, py-r, px+r, py+r], fill=255)
            if i % 2 and t > .12:
                dd.ellipse([px-r*.5, py-r*.5, px+r*.5, py+r*.5], fill=255)
    im = round_off(im, 9)
    strokes = blank(n, n)
    for i in range(locks*3):                                            # short strokes, as somebody draws leaves
        x, y = n/2+wide*rng.uniform(-1, 1)*1.1, n*.36+rng.uniform(-40, 190)
        ImageDraw.Draw(strokes).arc([x-34, y-26, x+34, y+26], 20, 160, fill=255, width=11)
    strokes = image(a(strokes)*.55*a(im))
    moss = toon(im, line=20, soft=30, **GREY, out=LINE, strokes=strokes)
    cells.append(moss)
save(np.vstack([np.hstack(cells[:2]), np.hstack(cells[2:])]), out/"HugeMoss.png", (512, 512))

# A flower from above: two leaves, five fat petals, a yellow middle -------------------------------------------------------------------------------------------
n = 1536
leaf, petals, line = blank(n, n), blank(n, n), blank(n, n)
for turn in (.5, 2.5, 4.5):
    at = [n/2+math.cos(turn)*470, n/2+math.sin(turn)*470]
    for t in np.linspace(-1, 1, 60):
        r = 125*(1-abs(t)**2.2)+4
        px, py = at[0]+math.cos(turn)*t*210, at[1]+math.sin(turn)*t*210
        ImageDraw.Draw(leaf).ellipse([px-r, py-r, px+r, py+r], fill=255)
green = toon(leaf, line=26, soft=40, dark="#4f7a33", mid="#6f9c3c", light="#93bf4e", gleam="#b6d86a", out=LINE)
whole = green
for k in range(5):
    turn = k/5*math.tau-math.pi/2+.08
    one = blank(n, n)
    for t in np.linspace(0, 1, 50):
        r = 95+105*math.sin(t*math.pi*.62)
        px, py = n/2+math.cos(turn)*(120+250*t), n/2+math.sin(turn)*(120+250*t)
        ImageDraw.Draw(one).ellipse([px-r, py-r, px+r, py+r], fill=255)
    strokes = blank(n, n)
    for off in (-.16, .0, .16):
        ImageDraw.Draw(strokes).line([(n/2+math.cos(turn+off)*210, n/2+math.sin(turn+off)*210), (n/2+math.cos(turn+off*.9)*(360-abs(off)*300), n/2+math.sin(turn+off*.9)*(360-abs(off)*300))], fill=130, width=15)
    whole = over(whole, toon(one, line=26, soft=46, dark="#cfc4cf", mid="#f4eef2", light="#ffffff", gleam="#ffffff", out=LINE, strokes=strokes))
middle = blank(n, n)
ImageDraw.Draw(middle).ellipse([n/2-165, n/2-165, n/2+165, n/2+165], fill=255)
dots = blank(n, n)
for i in range(7):
    x, y = n/2+math.cos(i*2.4)*32*i**.6, n/2+math.sin(i*2.4)*32*i**.6
    ImageDraw.Draw(dots).ellipse([x-14, y-14, x+14, y+14], fill=150)
whole = over(whole, toon(middle, line=26, soft=46, dark="#d98a24", mid="#f7bd34", light="#ffdc5e", gleam="#fff0a0", out=LINE, strokes=dots))
save(whole, out/"HugeFlower.png", (256, 256))

# The shine of an eye: a bright middle and two bands that get thinner. Every edge is soft only as far as a pencil would be -----------------------------
n = 1024
yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)
far, turn = np.hypot(xx-n/2, yy-n/2)/(n/2), np.arctan2(yy-n/2, xx-n/2)
edge = .03*np.sin(turn*7+1)+.015*np.sin(turn*13)
light = .55*smooth(far+edge, .44, .40)+.28*smooth(far+edge, .70, .65)+.14*smooth(far+edge, .96, .90)
save(np.dstack([np.ones((n, n, 3)), light]), out/"HugeShine.png", (256, 256))

# A firefly: a drop of light with two small wings ---------------------------------------------------------------------------------------------------------------
wing, body = blank(n, n), blank(n, n)
for side in (-1, 1):
    for t in np.linspace(0, 1, 40):
        r = 30+66*math.sin(t*math.pi*.75)
        px, py = n/2+side*(40+190*t), n/2-60-150*t
        ImageDraw.Draw(wing).ellipse([px-r, py-r, px+r, py+r], fill=255)
ImageDraw.Draw(body).ellipse([n/2-115, n/2-130, n/2+115, n/2+170], fill=255)
halo = .5*smooth(far, .52, .46)+.22*smooth(far, .92, .84)
fly = np.dstack([np.broadcast_to(rgb("#ffd75a"), (n, n, 3)), halo])
fly = over(fly, toon(wing, line=0, soft=30, dark="#fff2c0", mid="#fff8dc", light="#ffffff", gleam="#ffffff", out="#b98324"))
fly = over(fly, toon(body, line=0, soft=46, dark="#ffd24a", mid="#ffe98a", light="#fffbe0", gleam="#ffffff", out="#b98324"))
save(fly, out/"HugeFly.png", (128, 128))

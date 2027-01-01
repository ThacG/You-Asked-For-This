"""How everything of the items and abilities is drawn: a shape, a dark outline, flat bands and a few pen strokes. Used by assets.py of every
Gear folder through runpy. Shapes are painted white on black at four times their size, toon() makes ink, paper or foil of them."""
import math

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter

OUT, DEEP, VIOLET, LIGHT, GLEAM = "#171024", "#4a269f", "#6b3fd4", "#8f68ee", "#e9e0ff"   # outline, shade, ink, lit side, shine
IVORY, PAPER, FOLD, CHAR, ASH, ORANGE = "#fff4da", "#f1e4c4", "#cdbb95", "#1c1a20", "#8d8893", "#ff8a3c"


def rgb(c):
    return np.array([int(c[i:i+2], 16) for i in (1, 3, 5)], float)/255


def blank(w, h):
    return Image.new("L", (w, h))


def a(im):
    return np.asarray(im, np.float32)/255


def image(x):
    return Image.fromarray(np.uint8(np.clip(x, 0, 1)*255))


def blur(x, r):
    return a((x if isinstance(x, Image.Image) else image(x)).filter(ImageFilter.GaussianBlur(r)))


def smooth(x, lo, hi):
    t = np.clip((x-lo)/(hi-lo), 0, 1)
    return t*t*(3-2*t)


def round_off(mask, r):
    """Melts a rough drawing into something liquid: corners get round, close drops run together."""
    return image(smooth(blur(mask, r), .46, .54))


def shrink(mask, r):
    return smooth(blur(mask, r*.62), .80, .90)


def toon(mask, line=10, soft=22, dark=DEEP, mid=VIOLET, light=LIGHT, gleam=GLEAM, out=OUT, sun=(-.62, -.78), strokes=None, shine=.72):
    """mask: L image, large. Gives RGBA in the same size: outline, shade away from the sun, ink, lit rim, one hard shine."""
    m = a(mask)
    inner = shrink(mask, line) if line else m
    high = blur(mask, soft)*.55+blur(mask, soft*.45)*.45
    gy, gx = np.gradient(high)
    steep = np.hypot(gx, gy)*soft
    slope = -(gx*sun[0]+gy*sun[1])*soft                              # over 0 looks into the light
    c = np.broadcast_to(rgb(mid), (*m.shape, 3)).copy()
    for where, tone in ((smooth(-slope, .10, .13), dark), (smooth(slope, .13, .16), light), (smooth(slope, .30, .32)*(steep < shine), gleam)):
        c = c*(1-where[..., None])+rgb(tone)*where[..., None]
    if strokes is not None:
        s = a(strokes)[..., None]
        c = c*(1-s)+rgb(out)*s
    c = rgb(out)*(1-inner[..., None])+c*inner[..., None]
    return np.dstack([c, m])


def over(below, above):
    k = above[..., 3:]
    alpha = k+below[..., 3:]*(1-k)
    c = (above[..., :3]*k+below[..., :3]*below[..., 3:]*(1-k))/np.maximum(alpha, 1e-6)
    return np.dstack([c, alpha])


def save(x, path, size):
    """Shrinks with the colour weighted by what is there, and lets the colour run on where nothing is, or every edge gets a dark seam."""
    k = np.clip(x[..., 3], 0, 1).astype(np.float32)
    parts = [Image.fromarray((np.clip(x[..., i], 0, 1)*k).astype(np.float32)).resize(size, Image.BOX) for i in range(3)]
    alpha = np.asarray(Image.fromarray(k).resize(size, Image.BOX))
    c = np.stack([np.asarray(p) for p in parts], -1)
    gap = alpha < 1/255
    full = np.where(gap[..., None], 1, c/np.maximum(alpha, 1e-6)[..., None])
    for r in (40, 14, 5, 2):                                         # the widest first, so that the nearest colour wins
        many = blur(alpha, r)
        near = np.stack([blur(c[..., i], r) for i in range(3)], -1)/np.maximum(many, 1/255)[..., None]
        full = np.where((gap & (many > 4/255))[..., None], near, full)
    Image.fromarray(np.uint8(np.clip(np.dstack([full, alpha]), 0, 1)*255+.5), "RGBA").save(path)


def tongue(d, rng, points, wide, tail, heads=(1.0,), rough=.12):
    """One arm of liquid along the points: thick at the root, thin in the middle, a fat head at its end."""
    p = np.array(points, float)
    n = 90
    t = np.linspace(0, 1, n)
    at = np.array([(1-t)**3, 3*(1-t)**2*t, 3*(1-t)*t**2, t**3]).T@p if len(p) == 4 else np.stack([np.interp(t, np.linspace(0, 1, len(p)), p[:, i]) for i in (0, 1)], -1)
    wob = sum(rng.uniform(.4, 1)*np.sin(t*rng.uniform(4, 17)+rng.uniform(0, 6)) for _ in range(4))*rough*.5
    size = wide*((1-t)**1.3*(1-tail)+tail)*(1+wob)
    for head in heads:
        size += wide*.55*head*np.exp(-((t-1+.05*head)/.07)**2)*tail*2.2
    for (x, y), s in zip(at, size):
        d.ellipse([x-s, y-s, x+s, y+s], fill=255)
    return at, size


def drop(d, x, y, s, turn, long):
    """A drop that flies: round in front, pointed at the back."""
    for t in np.linspace(0, 1, 30):
        r = s*(1-t)**.8*(1 if t else 1)
        px, py = x-math.cos(turn)*long*s*t, y-math.sin(turn)*long*s*t
        d.ellipse([px-r, py-r, px+r, py+r], fill=255)

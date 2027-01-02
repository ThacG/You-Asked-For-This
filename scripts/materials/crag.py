"""Painted finishes of the walking volcano: layered rock that glows around its cracks, hewn stone, a sick blush, logs, firs, snow and smoke.

Like hides.py, which makes them known to the bake. The shape of the mountain and where its cracks run stand here, because the model and its picture need both.
Points are in the space of the model, half as big as the game."""
import numpy as np

import hides
from hides import C, blend

VERSION = 3
NAMES = ("scarp", "hewn", "claw", "blush", "logwall", "fir", "drift", "soot")
WANTED = {
    "basalt": ("6E4A40", "brick"), "basaltD": ("58392F", "brick"), "clawT": ("B98E6E", "tan"), "flush": ("BE5745", "brick"), "logs": ("A8662E", "woodM"), "logsD": ("7C4A22", "woodM"),
    "fir": ("2F6B45", "darkgreen"), "drift": ("E6E4F2", "snow"), "soot": ("8B8594", "stone"), "ironG": ("6E6A70", "stoneD"), "chair": ("C43A30", "red"), "magma": ("FF8A1E", "orange"), "maw2": ("5A1E18", "darkred")}
DEEP = .92                                                                           # it is less deep than wide
PROFILE = ((10, 1.5), (10.8, 13), (12.8, 20.4), (14.8, 23.5), (16.4, 24.1), (20, 22.7), (26, 19.5), (32, 16.1), (38, 13.1), (44, 10.3), (51, 7.9))     # height, radius in studs
# Where it is cracked: from and to in degrees around it (0 is its front, 90 its left), the heights along it, and how wide.
CRACKS = ((-41, 46, (25.6, 28.2, 28.4, 26.6, 25.2), .5), (-24, 30, (20.6, 22.0, 22.4, 24.0), .46), (-58, 40, (16.4, 16.6, 18.2, 18.6, 17.0), .55), (-138, -76, (19.6, 21.6, 20.2), .5), (-122, -70, (16.8, 18.2, 17.4), .5),
          (62, 106, (23.6, 21.4, 22.2), .48), (58, 130, (17.4, 18.6, 16.9, 17.6), .5), (150, 236, (20.0, 22.6, 25.0, 27.4), .55), (138, 226, (17.2, 18.6, 18.8, 16.8), .5), (40, 66, (32.5, 31.2), .34), (-62, -40, (30.2, 31.6), .3))


def radius(y, a):
    """How far the rock is from the axis at a height, at an angle in radians. With its ridges."""
    import pastry
    y, a = np.asarray(y, "f"), np.asarray(a, "f")
    at, out = zip(*PROFILE)
    r = np.interp(y, at, out)
    u = (a/(2*np.pi) % 1)
    ridge = pastry.noise(u*34+y*.05, y*.09, 51, 34)-.5
    step = pastry.noise(u*12, y*.33, 52, 12)-.5
    return r+(ridge*1.5+step*.9)*np.clip((r-3)/15, 0, 1)*np.clip((y-10.5)/3, .2, 1)


def crack(one, t):
    """Where it runs: t from 0 to 1. Gives the angle in degrees and the height."""
    import pastry
    a, b, heights, _ = one
    t = np.asarray(t, "f")
    y = np.interp(t, np.linspace(0, 1, len(heights)), heights)
    long = abs(b-a)/9
    return a+(b-a)*t, y+(pastry.noise(t*long*1.7, t*0+a, 61)-.5)*1.5+(pastry.noise(t*long*5, t*0+a, 62)-.5)*.6


def heat(x, y, z):
    """How far a point of the mountain is from the next crack, in studs."""
    a = np.degrees(np.arctan2(x, z/DEEP))
    r = np.hypot(x, z/DEEP)
    out = np.full(len(x), 99., "f")
    for one in CRACKS:
        lo, hi, _, wide = one
        for turn in (0, 360):
            b = a+turn
            t = (b-lo)/(hi-lo)
            _, h = crack(one, np.clip(t, 0, 1))
            side = np.maximum(0, np.maximum(-t, t-1))*abs(hi-lo)*np.pi/180*r
            out = np.minimum(out, np.hypot(y-h, side*1.3)/(wide/.5))
    return out


def cells(pos, size, seed):
    """Chipped sides: for each point how bright its side is, and how far it is from the edge to the next one."""
    import pastry
    p = pos/size
    base = np.floor(p).astype(int)
    first, second, tone = np.full(len(p), 9., "f"), np.full(len(p), 9., "f"), np.zeros(len(p), "f")
    for i in (-1, 0, 1):
        for j in (-1, 0, 1):
            for k in (-1, 0, 1):
                c = base+[i, j, k]
                h = [pastry.noise(c[:, 0]*1.0+c[:, 2]*57, c[:, 1]*1.0, seed+n) for n in range(4)]
                d = np.sqrt((((c+np.stack(h[:3], 1))-p)**2).sum(1))
                near = d < first
                second = np.where(near, first, np.minimum(second, d))
                tone = np.where(near, h[3], tone)
                first = np.where(near, d, first)
    return tone, (second-first)*size


def stone(colour, pos, size, seed, edge="A8674E", much=.4):
    import pastry
    x, y, z = pos.T
    tone, gap = cells(pos*[1, .8, 1], size, seed)
    colour *= (.74+.46*tone)[:, None]
    colour *= (.86+.28*pastry.noise(x*1.9+z, y*1.9-z*.7, seed+7))[:, None]
    fine = pastry.noise(x*7+z*3, y*7-z*5, seed+8)
    colour *= (.9+.2*fine)[:, None]
    blend(colour, edge, much*np.exp(-(gap/.11)**2)*(.5+.5*pastry.noise(x*1.1, y*1.1+z, seed+9)))


def paint(colour, pos, family):
    import pastry
    studs = pos*2
    x, y, z = studs.T
    if family == "scarp":
        a = np.arctan2(x, z/DEEP)
        u = a/(2*np.pi) % 1
        rib = pastry.noise(u*68+y*.09, y*.12, 71, 68)
        colour *= (.72+.5*rib)[:, None]
        stone(colour, studs, 3.4, 72, "94553F", .3)
        layer = y+1.1*pastry.noise(u*9, y*.1, 73, 9)
        colour *= (1-.16*np.exp(-(((layer % 5.2)-2.6)/.22)**2))[:, None]
        d = heat(x, y, z)
        low = np.clip((18-y)/7, 0, 1)
        blend(colour, "8E3A1C", .3*low)                                              # its feet are warm
        blend(colour, "B23A10", .75*np.exp(-(d/1.15)**2))
        blend(colour, "F0661A", .95*np.exp(-(d/.48)**2))
        blend(colour, "FFC648", np.clip((.2-d)/.1, 0, 1))
        if y.max() > 48:                                                             # inside the crater
            r = np.hypot(x, z/DEEP)
            blend(colour, "E8561A", .8*np.clip((7.0-r)/1.2, 0, 1)*(y > 45))
            blend(colour, "A9401C", .5*np.exp(-((y-51)/1.2)**2))
    elif family == "hewn":
        stone(colour, studs, 3.0, 81, "B87556", .6)
    elif family == "claw":
        stone(colour, studs, 2.2, 82, "D2AE8C", .25)
        colour *= (.78+.24*np.clip(y/2.6, 0, 1))[:, None]
    elif family == "blush":
        colour *= (.9+.18*pastry.noise(x*1.4+z, y*1.4, 83))[:, None]
        colour *= (.93+.14*pastry.noise(x*6+z*3, y*6-z*2, 84))[:, None]
        colour += (255-colour)*(.1*np.clip((y-33.5)/3, 0, 1))[:, None]
    elif family == "logwall":
        t = (y/.62) % 1
        colour *= (.66+.5*np.sin(t*np.pi))[:, None]
        colour *= (.86+.28*pastry.noise(x*1.1+z*1.1, np.floor(y/.62)*3+y*4, 85))[:, None]
    elif family == "fir":
        colour *= (.74+.5*pastry.noise(x*5+z*3, y*2.2-z*5, 86))[:, None]
    elif family == "drift":
        colour *= (.95+.07*pastry.noise(x*.8+z*.5, y*.8-z*.4, 87))[:, None]
    elif family == "soot":
        colour *= (.84+.28*pastry.noise(x*.5+z*.4, y*.5-z*.4, 88))[:, None]
        blend(colour, "E8702A", .55*np.clip((56.5-y)/3, 0, 1)*np.clip(1-np.hypot(x, z)/8, 0, 1))


def add():
    hides.register(WANTED, NAMES, paint, VERSION, {"scarp": (.7, .9), "hewn": (.7, .9), "drift": (.4, .6), "fir": (.7, .9), "soot": (.8, .95), "logwall": (.6, .8)})

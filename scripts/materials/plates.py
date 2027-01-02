"""Painted finishes of the giant centipede: lacquered shells with scratches, golden plates with rivets, and eight different shoes.

Like hides.py, which makes them known to the bake. Points are in the space of the model, half as big as the game."""
import numpy as np

import hides
from hides import C, blend

VERSION = 6
BIG = 1.18                                                                         # how much the shoes have grown, see huge_centipede.py
NAMES = ("lacquer", "plate", "mask", "shoe", "tread", "fluff")
WANTED = {
    "shellM": ("8C2338", "darkred"), "shellD": ("571522", "darkred"), "gilt": ("EBA420", "yellow"), "giltD": ("C07F18", "yellow"), "iron": ("9A9690", "stone"),
    "tartan": ("4568AE", "blue"), "gum": ("2C2E36", "charcoal"), "gumR": ("C4303A", "red"), "olive": ("71793F", "green"), "oliveO": ("E27B28", "orange"), "bunny": ("F4A2BA", "pink"),
    "bunnyL": ("F7BFD0", "pink"), "cocoa": ("7B4327", "brick"), "cocoaD": ("45291C", "brick"), "clogW": ("EEE7DA", "cream"), "buckle": ("6C45AC", "violet"), "canvas": ("C93331", "red"),
    "lace": ("F0E4C8", "cream"), "felt": ("D9CBB4", "cream")}


def flecks(colour, pos, hexa, many=.5, size=1.0):
    """Chips in the paint, and fine scratches."""
    import pastry
    x, y, z = pos.T*size*1.9
    a = pastry.noise(x*3.1+y*2.3, z*3.3-y*1.7, 21)*.6+pastry.noise(x*9+z*4, y*9-z*5, 22)*.4
    blend(colour, hexa, np.clip((a-.84+.05*many)*26, 0, 1)*.85)
    for k, (u, v) in enumerate(((x*.5+z*1.1, y+z*.4), (z*.8-x*.7, y*1.1-x*.5))):       # long thin scratches
        s = pastry.noise(u*1.3+k*9, v*17, 30+k)*.55+pastry.noise(u*.8, v*9+k*5, 40+k)*.45
        blend(colour, "F1B98E", np.clip((s-.815)*30, 0, 1)*.4*many)


def rivet(colour, d, r=.17):
    """A round head of iron, d studs from its middle."""
    colour *= (1-.45*np.exp(-((d-r*1.15)/(r*.35))**2))[:, None]
    blend(colour, "8F8C88", np.clip((r-d)/.03, 0, 1))
    blend(colour, "E8E6E0", np.clip((r*.45-d)/.04, 0, 1)*.8)


def paint(colour, pos, family):
    import pastry
    x, y, z = pos.T*2                                                               # in studs
    if family == "mask":                                                            # its head: lacquer above, gold below
        h, f = y-8, z
        line = -1.55-.27*f-.06*np.maximum(0, f)**1.5
        gold = (line-h)
        mouth = (x/3.3)**2+((h+2.5)/2.05)**2
        gold = np.minimum(gold, (np.sqrt(mouth)-1)*1.9+9*(f < 2))
        other = np.tile(np.array(C("EBA420")), (len(colour), 1))*1.0
        paint(other, pos, "plate*")
        paint(colour, pos, "lacquer")
        k = np.clip(.5+gold/.05, 0, 1)[:, None]
        colour[:] = colour*(1-k)+other*k
        colour *= (1-.5*np.exp(-(gold/.1)**2))[:, None]
        for at in (-4.0, -1.4, 1.1, 3.3):                                           # iron rivets along its gold
            low = -2.4-.27*at-.06*max(0, at)**1.5
            side = 6.6*np.sqrt(max(0, 1-((at+.3)/6.1)**2-(low/6.2)**2))
            rivet(colour, np.sqrt((np.abs(x)-side)**2+(h-low)**2+(f-at)**2), .27)
    elif family == "lacquer":
        cloud = pastry.noise(x*.35+y*.2, z*.35-y*.3, 11)
        colour *= (.86+.26*cloud)[:, None]
        flecks(colour, pos, "E8862E", 1)
        colour += (255-colour)*(.10*np.clip(pastry.noise(x*.5, z*.5+y*.5, 15)*2-1.1, 0, 1))[:, None]
    elif family.startswith("plate"):
        colour *= (.9+.17*pastry.noise(x*.5+y, z*.5, 12))[:, None]
        flecks(colour, pos, "8A6A4A", .9, 1.15)
        if family == "plate" and len(z) and -14 < z.mean() < -6:                       # a shell: rivets along its skirt and around its ring
            f, h = z+9, y-7
            skirt = f > -2.35
            d = np.hypot((f+1.55) % 1.75-.875, h+1.45)
            rivet(colour, np.where(skirt & (np.abs(x) > 3), d, 9))
            turn = np.arctan2(h, x)/np.radians(24)
            d = np.hypot((turn-np.round(turn))*np.radians(24)*5.7, f+3.15)
            rivet(colour, np.where(~skirt & (h > -2.5), d, 9))
    elif family == "tread":
        colour *= (.84+.24*pastry.noise(x*1.5, z*1.5+y*3, 13))[:, None]
    elif family == "fluff":
        t = pastry.noise(x*6+z*2, y*6-z*3, 14)*.6+pastry.noise(x*13, z*13+y*7, 16)*.4
        colour *= (.8+.34*t)[:, None]
        a, f, y = np.abs(x+5.0)/BIG, (z+9)/BIG, y/BIG                                                    # the first right foot is a bunny: eyes, nose, smile and ears
        for d, r, hexa in ((np.hypot(a-.72, y-1.55), .25, "1E1B22"), (np.hypot(a-.66, y-1.64), .08, "FFFFFF"), (np.hypot(a*.75, y-1.18), .17, "B4475E"), (np.abs(np.hypot(a-.24, y-.98)-.24)+9*(y > .98), .05, "6E3040")):
            blend(colour, hexa, np.clip((r-d)/.03, 0, 1)*((f > 1.8) & (f < 4) & (a < 2)))
        up = y-2.95
        d = np.hypot((a-.55-.21*up)/.26, (up-.1)/1.05)
        blend(colour, "FFD9E2", np.clip((1-d)*6, 0, 1)*((f > 1.55-.32*up) & (f < 4) & (a < 2) & (y > 2.2)))
    elif family == "shoe" and len(z):                                                # which one it is depends on where it stands
        k = int(np.round((-z.mean()+.7-9)/7))+1
        f, u, y = (z+2+7*k)/BIG, (np.abs(x)-5.0)/BIG, y/BIG
        colour *= (.9+.18*pastry.noise(u*1.2+f, y*1.4, 17))[:, None]
        seam = lambda d, w=.05, deep=.45: np.multiply(colour, (1-deep*np.exp(-(d/w)**2))[:, None], out=colour)
        stitch = lambda d, along, hexa="F2E6CC": blend(colour, hexa, (np.abs(d) < .035)*(np.sin(along*22) > -.2)*.8)
        which = (k, x.mean() > 0)
        if which == (4, True):                                                       # a slipper, tartan
            for gap, wide, hexa, much in ((1.1, .2, "27406F", .65), (1.1, .045, "DDE6F4", .85)):
                shift = 0 if wide > .1 else .55
                for c in (f+shift, u+y*.9+shift):
                    d = np.abs((c/gap)-np.round(c/gap))*gap
                    blend(colour, hexa, np.clip((wide-d)/.03, 0, 1)*much)
        elif which == (4, False):                                                    # a rubber boot
            flecks(colour, pos, "E8A23A", .9)
            seam(y-.95), seam(f+.9, .04, .25)
        elif which == (1, True):                                                     # a hiking shoe
            seam(f-1.75+.3*u*u), stitch(f-1.6+.3*u*u, u), seam(y-1.0), stitch(f+.55, y)
        elif which == (2, True):                                                     # a leather shoe
            seam(f-1.55+.35*u*u), stitch(f-1.4+.35*u*u, u), stitch(y-.72, f), seam(f+.5-.3*y)
            blend(colour, "4E2814", .5*np.clip((f-2.2)/1, 0, 1))
        elif which == (2, False):                                                    # a clog with holes
            a, b = (u/.68-np.round(u/.68))*.68, (f/.72-np.round(f/.72))*.72
            d = np.where((y > 1.25) & (f > .1), np.hypot(a, b), 9)
            blend(colour, "3B3230", np.clip((.2-d)/.04, 0, 1)*.95)
            colour += (255-colour)*(.5*np.exp(-((d-.25)/.04)**2))[:, None]
            seam(y-.95)
        elif which == (3, True):                                                     # a boot with buckles
            for h in (1.75, 2.75, 3.75):
                d = y-h-.1*f
                colour *= (1-.22*(np.abs(d) < .3))[:, None]
                seam(d-.32, .04), seam(d+.32, .04)
        elif which == (3, False):                                                    # a sneaker
            cap = f-1.75+.35*u*u
            blend(colour, "F2EAD8", np.clip(cap/.04, 0, 1)*(y < 2.1))
            seam(cap), stitch(f+.35-.2*y, y), stitch(cap+.2, u)
            d = np.hypot(f+.35, y-2.6)
            blend(colour, "F2EAD8", np.clip((.42-d)/.04, 0, 1)*(np.abs(u) > .6)), seam(d-.42, .035)
        elif which == (1, False):
            paint(colour, pos, "fluff")


def add():
    hides.register(WANTED, NAMES, paint, VERSION, {"lacquer": (.16, .32), "mask": (.16, .32), "plate": (.24, .4), "shoe": (.32, .5)})

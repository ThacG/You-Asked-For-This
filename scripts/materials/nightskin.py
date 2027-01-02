"""Painted finishes of the whale of the sky: a back like the night with stars on it, a pleated cream belly, a moustache like a broom, and the chimney on its back.

Like hides.py, which makes them known to the bake. The shape of the whale stands here too, because its model and its picture need the same lines: where the night
ends and the cream begins, and where its windows are. Points are in the space of the model, half as big as the game, with the floor of the room at 44 studs."""
import numpy as np

import hides
from hides import C, blend

VERSION = 7
NAMES = ("nightback", "pleats", "bristle", "shell", "bricks", "rugR", "tufted", "door")
WANTED = {
    "skyB": ("3B3A86", "blue"), "creamB": ("EFD9C0", "cream"), "broom": ("EBD69C", "cream"), "barn": ("CDBFAC", "stone"), "chim": ("9A4A3C", "brick"), "holeW": ("5C4A3E", "woodD"), "brassW": ("D9A441", "yellow"), "gumW": ("B4625A", "pink"),
    "sofa": ("D95A56", "red"), "rugC": ("CF524C", "red"), "ribW": ("DDA067", "woodM"), "plankW": ("F0BC82", "woodM"), "darkW": ("B67E50", "woodD"), "dusk": ("8C7BE0", "blue"), "enamel": ("E9E2CE", "cream"), "leafP": ("5C9A3A", "green")}
ROOM = 44
# Along it, from the tail to the nose: z, half its width, its top and its bottom above the floor of the room.
Z = np.array((-41, -37, -33, -28, -23, -18, -13, -7, -1, 5, 10, 14, 18, 21.5, 24.5, 27, 28.6, 29.4), "f")
WIDE = np.array((1.5, 1.9, 2.7, 4.3, 6.5, 9.0, 11.3, 13.3, 14.5, 15.0, 15.0, 14.7, 13.8, 12.3, 10.2, 7.3, 4.2, 1.6), "f")
TOP = np.array((20.6, 16.4, 13.7, 12.2, 12.0, 12.6, 13.4, 14.4, 15.0, 15.3, 15.3, 15.0, 14.2, 12.9, 11.3, 9.3, 7.2, 5.2), "f")
LOW = np.array((16.4, 11.7, 8.3, 4.6, 1.4, -2.0, -5.0, -7.8, -9.3, -9.9, -9.8, -9.3, -8.2, -6.9, -5.3, -3.4, -1.5, -.2), "f")
EDGE = np.array((17.2, 12.9, 9.8, 6.2, 3.2, .9, -.4, -1.0, -.3, 1.6, 5.2, 5.2, 4.7, 4.3, 4.0, 3.8, 3.7, 3.6), "f")      # its upper lip, and behind it
NIGHT = np.array((17.2, 12.9, 9.8, 6.2, 3.2, .9, -.4, -1.0, -1.3, -1.2, -.6, -.3, -.3, -.3, -.3, -.3, -.3, -.3), "f")      # where the night ends
WINDOWS = ((3.4, 6.2, 2.35), (-3.6, 5.9, 2.1), (-10.0, 5.5, 1.8), (-15.6, 5.6, 1.45), (-20.2, 6.0, 1.15), (-24.0, 6.7, .9), (-27.6, 7.7, .7), (-30.9, 9.0, .5))      # z, height, how big


def along(z, row):
    """A smooth line through the numbers above."""
    z = np.clip(np.asarray(z, "f"), Z[0], Z[-1])
    i = np.clip(np.searchsorted(Z, z)-1, 0, len(Z)-2)
    h = Z[i+1]-Z[i]
    t = (z-Z[i])/h
    slope = np.gradient(row, Z)
    a, b, m, n = row[i], row[i+1], slope[i]*h, slope[i+1]*h
    return (2*t**3-3*t*t+1)*a+(t**3-2*t*t+t)*m+(-2*t**3+3*t*t)*b+(t**3-t*t)*n


def star(d, e, size, turn):
    """A star with five points, 1 inside."""
    r, a = np.hypot(d, e), np.arctan2(d, e)+turn
    tri = np.abs((a*5/(2*np.pi)) % 1-.5)*2                                         # 1 at a point
    return np.clip((size*(.34+.66*tri**1.7)-r)/.07, 0, 1)


def stars(colour, u, v, size=3.5, seed=5, much=.85):
    """Strewn over a surface that is unrolled to u and v, in studs."""
    import pastry
    a, b = np.floor(u/size), np.floor(v/size)
    n = [pastry.noise(a*1.0, b*1.0, seed+k) for k in range(5)]
    x, y = (a+.25+.5*n[0])*size, (b+.25+.5*n[1])*size
    big = .3+.45*n[2]**1.6
    on = star(u-x, v-y, big, n[4]*6)*(n[3] < much)
    glow = np.exp(-((np.hypot(u-x, v-y)/(big*1.5))**2))*(n[3] < much)
    blend(colour, "8C93E0", glow*.35)
    blend(colour, "FFF0BE", on)
    a, b = np.floor(u/1.9), np.floor(v/1.9)                                         # and the small ones between them
    n = [pastry.noise(a*1.0, b*1.0, seed+k+9) for k in range(3)]
    d = np.hypot(u-(a+.2+.6*n[0])*1.9, v-(b+.2+.6*n[1])*1.9)
    blend(colour, "F3EBD0", np.clip((.1-d)/.05, 0, 1)*(n[2] < .5)*.9)


def night(colour, pos, u, v):
    import pastry
    x, y, z = pos.T
    cloud = pastry.noise(x*.16+z*.13, y*.2-z*.1, 31)*.6+pastry.noise(x*.5+y*.4, z*.5-y*.3, 32)*.4
    colour *= (.74+.52*cloud)[:, None]
    blend(colour, "6A58B8", .55*np.clip(pastry.noise(x*.21-z*.17, y*.25+z*.12, 33)*2-1, 0, 1))
    grain = pastry.noise(u*3.3, v*3.3, 34)*.5+pastry.noise(u*8, v*8, 35)*.5
    colour *= (.88+.24*grain)[:, None]
    stars(colour, u, v)


def worn(colour, d, u, v, hexa="D9C6B4"):
    """Chips in the night, close to an edge: d studs from it."""
    import pastry
    a = pastry.noise(u*1.1, v*1.1, 41)*.55+pastry.noise(u*3.7, v*3.7, 42)*.45
    blend(colour, hexa, np.clip((a-.56-.11*d)*16, 0, 1)*.8)


def cream(colour, pos, fold, gap=1.0):
    """fold: counts the pleats, 0 and 1 are creases."""
    import pastry
    x, y, z = pos.T
    f = fold % 1
    d = np.minimum(f, 1-f)*gap
    colour *= (1-np.array([.3, .38, .46])*np.exp(-(d/.13)**2)[:, None])
    colour *= (.9+.13*np.sin(np.pi*f))[:, None]
    colour *= (.91+.17*pastry.noise(x*.7+z*.5, y*.9-z*.3, 43))[:, None]
    fine = pastry.noise(x*4+z*2, y*4-z*3, 44)
    blend(colour, "B99C82", np.clip((fine-.74)*5, 0, 1)*.3)


def around(z, x, y):
    """The angle around it: 0 on its back, pi under its belly."""
    w, t, b = along(z, WIDE), along(z, TOP), along(z, LOW)
    return np.arctan2(np.abs(x)/w, (y-(t+b)/2)/((t-b)/2))


def paint(colour, pos, family):
    import pastry
    s = pos*2-np.array([0, ROOM, 0], "f")
    x, y, z = s.T
    if family in ("nightback", "pleats") and np.abs(x).max() < 15.6 and z.min() > -42.5:            # its body, its head and its tail
        a = around(z, x, y)
        w = along(np.floor(z/4.2)*4.2+2.1, WIDE)
        u, v = np.sign(x)*a*w+40, z+80
        edge = along(z, NIGHT)
        if family == "nightback":
            night(colour, s, u, v)
            other = np.tile(C("E9DAC4"), (len(colour), 1))*1.0
            cream(other, s, a/np.pi*11, 2.2)
            k = np.clip(.5+(edge-y)/.1, 0, 1)*(z < 13.2)
            worn(colour, np.abs(y-edge)*.9, u, v)
            colour[:] = colour*(1-k)[:, None]+other*k[:, None]
            colour *= (1-.4*np.exp(-((y-edge)/.16)**2)*(z < 13.2))[:, None]
            for at, high, r in WINDOWS:                                            # green below each window
                down = high-y
                drip = pastry.noise(z*2.6, np.full(len(z), at), 45)
                blend(colour, "5E7B3C", np.clip((r*.95-np.abs(z-at))/.4, 0, 1)*np.clip((r*(1.05+1.7*drip)-down)/.5, 0, 1)*(down > 0)*.95*(edge < y))
        else:
            cream(colour, s, a/np.pi*11, 2.2)
            colour *= (.84+.16*np.clip((y+11)/7, 0, 1))[:, None]
            colour *= (1-.5*np.exp(-((z-12.95)/.22)**2)*(y < 1))[:, None]             # where its jaw begins
    elif family == "nightback":
        u, v = x+60, (z+y*.9 if z.mean() > -41 else y*1.05)+60
        night(colour, s, u, v)
        if np.abs(x).min() > 8 or True:
            worn(colour, np.clip((34-np.abs(x))*.3, 0, 9)+1.4 if z.mean() > -20 else np.full(len(x), 4.5), u, v)
    elif family == "pleats":                                                      # under its wings
        cream(colour, s, (np.abs(x)+.25*z)/2.9 if z.mean() > -20 else (np.abs(x)*.8-y*.6)/2.2, 2.6)
    elif family == "bristle":
        t = np.where(z > 20, x*1.0, z*1.0)+(x+z)*.3
        strand = pastry.noise(t*11, y*.06, 46)*.65+pastry.noise(t*25, y*.12, 47)*.35
        colour *= (.56+.72*strand)[:, None]
        colour *= (.72+.3*np.clip((along(z, EDGE)-y)/2.4, 0, 1))[:, None]
        blend(colour, "9C7A3C", .5*np.clip((pastry.noise(t*5, y*.04, 48)-.62)*5, 0, 1))
    elif family == "shell":
        colour *= (.72+.42*pastry.noise(x*3+z*2, y*3-z*2, 49))[:, None]
    elif family == "bricks":
        h = y-13.2
        row = np.floor(h/.82)
        a = np.arctan2(x, z-3)*3.3/1.75+.5*(row % 2)
        d = np.minimum(np.minimum(h/.82 % 1, 1-h/.82 % 1)*.82, np.minimum(a % 1, 1-a % 1)*1.75)
        colour *= (.72+.5*pastry.noise(row*3.1, np.floor(a)*1.7+20, 50))[:, None]
        blend(colour, "CBB9A4", np.clip((.085-d)/.04, 0, 1)*.85)
        colour *= (.9+.2*pastry.noise(a*6, h*6, 51))[:, None]


def paint_room(colour, pos, family):
    """Its room is a model of its own: the floor is at 0."""
    import pastry
    x, y, z = pos.T*2
    if family == "rugR":                                                            # a round carpet
        r, a = np.hypot(x/1.0, (z+1)/1.15), np.arctan2(x, z+1)
        for at, wide, hexa in ((6.9, .22, "E6CF9A"), (6.3, .12, "3C2A4A"), (5.0, .14, "E6CF9A"), (2.9, .16, "E6CF9A"), (2.5, .08, "3C2A4A")):
            blend(colour, hexa, np.clip((wide-np.abs(r-at))/.05, 0, 1)*.85)
        for at, n, big, hexa in ((5.65, 30, .3, "E6CF9A"), (3.95, 16, .62, "E0A64E"), (3.95, 16, .3, "3C5A78"), (1.3, 8, .55, "E0A64E")):
            k = a/(2*np.pi)*n
            d = np.hypot((k-np.round(k))*2*np.pi/n*at, r-at)
            tri = np.abs((np.arctan2((k-np.round(k)), r-at)*4/(2*np.pi)) % 1-.5)*2
            blend(colour, hexa, np.clip((big*(.5+.5*tri)-d)/.05, 0, 1)*.85)
        colour *= (.86+.24*pastry.noise(x*9, z*9, 52))[:, None]
    elif family == "tufted":                                                        # the buttons of an armchair
        colour *= (.84+.28*pastry.noise(x*.9+z*.6, y*.9-z*.5, 53))[:, None]
        colour *= (.94+.1*pastry.noise(x*9+z*4, y*9-z*6, 54))[:, None]
    elif family == "door":
        colour *= (.95+.07*pastry.noise(x*.7, y*.7+z, 55))[:, None]


def both(colour, pos, family):
    (paint if pos[:, 1].mean() > 14 else paint_room)(colour, pos, family)


def add():
    hides.register(WANTED, NAMES, both, VERSION, {"nightback": (.38, .55), "pleats": (.45, .62), "bristle": (.7, .9), "bricks": (.7, .9), "shell": (.6, .8), "rugR": (.85, .98), "tufted": (.4, .55), "door": (.2, .35)})

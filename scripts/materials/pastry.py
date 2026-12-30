"""Baked dough for the brainrot: bands that wind around a body from horn to horn, pale where they come out from under each other and
dark with glaze where they bulge. The bands of the picture lie exactly on the bands of the model, so both read them from here.

Points are in the space of the game: x to the side, y up, z to the front."""
import numpy as np

MIDDLE = (0, 3.42, -.03)                                            # of the belly
TURNS, SLANT = 6, 41.0                                              # bands around the belly, and degrees towards the arms for each one
HORN = 5                                                            # bands along an arm
ARM = np.array([(.75, 3.62, -.1), (1.15, 3.6, -.05), (1.6, 3.66, .06), (1.98, 3.86, .26), (2.24, 4.16, .48), (2.24, 4.5, .66)], "f")     # its middle line
VERSION = 4



def smooth(points, steps):
    """A soft line through the points."""
    p = np.vstack((2*points[0]-points[1], points, 2*points[-1]-points[-2]))
    out = [.5*((2*p[i+1])+(p[i+2]-p[i])*t+(2*p[i]-5*p[i+1]+4*p[i+2]-p[i+3])*t*t+(3*p[i+1]-p[i]-3*p[i+2]+p[i+3])*t**3)
           for i in range(len(points)-1) for t in np.arange(steps)/steps]
    return np.array(out+[points[-1]], "f")


CURVE = smooth(ARM, 3)
PALE, GOLD, AMBER, GLAZE, BURNT = [np.array(c, "f") for c in ((247, 209, 138), (232, 160, 72), (203, 106, 32), (158, 66, 18), (104, 40, 12))]


def belly(x, y, z):
    """Which band a point of the belly lies on (whole numbers are seams), and how far it is towards the arms in degrees."""
    y, z = y-MIDDLE[1], z-MIDDLE[2]
    around, side = np.arctan2(y, z), np.degrees(np.arctan2(x, np.hypot(y, z)))
    return TURNS*around/(2*np.pi)+side/SLANT, side


def horn(p):
    """The same for an arm: how far along it a point is, and the way around it."""
    q = p.copy()
    q[:, 0] = np.abs(q[:, 0])
    a, b = CURVE[:-1], CURVE[1:]
    d = b-a
    t = np.clip(np.einsum("pij,ij->pi", q[:, None]-a[None], d)/(d*d).sum(1), 0, 1)
    off = q[:, None]-(a[None]+t[..., None]*d[None])
    k = np.argmin((off**2).sum(2), 1)
    long = (k+t[np.arange(len(q)), k])/len(d)
    away = off[np.arange(len(q)), k]
    round_ = np.arctan2(away[:, 1], away[:, 2])
    return HORN*long+.28*np.sin(round_+.6)*np.clip(1-long, 0, 1), long, round_


def noise(u, v, seed, wrap=0):
    """Soft noise from 0 to 1. wrap: after how many steps u repeats."""
    iu, iv = np.floor(u).astype(np.int64), np.floor(v).astype(np.int64)
    fu, fv = u-iu, v-iv
    fu, fv = fu*fu*(3-2*fu), fv*fv*(3-2*fv)

    def n(a, b):
        a = a % wrap if wrap else a
        h = (a*73856093) ^ (b*19349663) ^ (seed*83492791)
        h = (h ^ (h >> 13))*1274126177 & 0x7fffffff
        return ((h ^ (h >> 16)) & 0xffff)/65535
    return ((n(iu, iv)*(1-fu)+n(iu+1, iv)*fu)*(1-fv)+(n(iu, iv+1)*(1-fu)+n(iu+1, iv+1)*fu)*fv).astype("f")


def ramp(t, stops):
    at = [s[0] for s in stops]
    return np.column_stack([np.interp(t, at, [s[1][i] for s in stops]) for i in range(3)])


def bands(s, along, wrap, dark):
    """The colour across a band. along: studs along it. dark: more glaze, 0 to 1."""
    f = s % 1
    slow = noise(s*3, along*1.1, 3, wrap*3)-.5
    patch = noise(s*2, along*2.4, 4, wrap*2)*.6+noise(s*6, along*5.5, 7, wrap*6)*.4
    f2 = np.clip(f+slow*.34, 0, 1)
    colour = ramp(f2, ((0, AMBER), (.04, GOLD), (.1, PALE), (.19, GOLD), (.34, AMBER), (.5, GLAZE), (.78, GLAZE), (.88, AMBER), (.95, GOLD), (1, PALE)))
    colour += (GLAZE-colour)*np.clip(dark+slow*.5, 0, 1)[:, None]
    colour += (AMBER*1.08-colour)*(np.clip(patch*4-2.2, 0, 1)*.75)[:, None]             # where the glaze is thin
    colour += (BURNT-colour)*(np.clip(1.25-patch*4, 0, 1)*.5)[:, None]
    # Layers thin as paper: light and dark lines that run along the band, strongest beside the seams.
    line = noise(s*26, along*1.7, 5, wrap*26)*.65+noise(s*52, along*3.1, 6, wrap*52)*.35
    near = .5+.65*np.clip(np.abs(f-.55)*2.4-.25, 0, 1)
    colour += (PALE-colour)*(np.clip(line*3-1.95, 0, 1)*near*.95)[:, None]
    colour += (BURNT-colour)*(np.clip(1-line*3.6, 0, 1)*near*.55)[:, None]
    # Blisters in the glaze, and flakes that came loose.
    spot = noise(s*9, along*5, 8, wrap*9)
    colour += (BURNT-colour)*(np.clip(spot*5-3.9, 0, 1)*.42)[:, None]
    flake = noise(s*7, along*2.6, 11, wrap*7)*.7+noise(s*21, along*8, 12, wrap*21)*.3
    colour += (PALE-colour)*(np.clip(flake*9-6.7, 0, 1)*.85)[:, None]
    seam = np.minimum(f, 1-f)
    return colour*(1-.42*np.exp(-(seam/.022)**2))[:, None]


def fluff(p):
    """The head: soft crumb in short strokes that hang down, and a baked crown."""
    turn = np.arctan2(p[:, 0], p[:, 2])
    stroke = noise(turn*9+np.sin(p[:, 1]*5)*.5, p[:, 1]*2.6, 21)*.6+noise(turn*21, p[:, 1]*5, 22)*.4
    high = np.clip((p[:, 1]-5.75-p[:, 2]*.35+(stroke-.5)*.9)*1.5, 0, 1)
    colour = ramp(np.clip(stroke*1.35-.18, 0, 1), ((0, AMBER), (.3, GOLD), (.7, PALE), (1, PALE)))
    return colour+(ramp(stroke, ((0, BURNT), (.4, GLAZE), (.8, AMBER), (1, GOLD)))-colour)*high[:, None]*.85


def add():
    """Makes the three doughs known to the bake."""
    import looks
    import surface
    for name in ("pastry", "horn", "crumb"):
        looks.FINISH[name] = looks.Finish("white_plaster_02", 2, .98, (.17, .42) if name != "crumb" else (.42, .7), 0, 0, "FFE2A8", .16)
        looks.WEAR[name] = (0, 0, 1, 0, f"{VERSION}")               # the bake looks at these numbers to see whether something changed
    if getattr(surface.weather, "dough", False):
        return
    plain = surface.weather

    def weather(colour, pos, family):
        if family == "pastry":
            s, side = belly(*pos.T)
            colour[:] = bands(s, side*.027, TURNS, np.clip(np.abs(side)/90-.62, 0, 1)*.6)
        elif family == "horn":
            s, long, round_ = horn(pos)
            colour[:] = bands(s, round_*.55, 99, np.clip(long*2.6-1.75, 0, 1))
        elif family == "crumb":
            colour[:] = fluff(pos)
        else:
            plain(colour, pos, family)
    weather.dough = True
    surface.weather = weather

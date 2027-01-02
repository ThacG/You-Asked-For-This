"""Painted skins of the hydra and the jellyfish of the sky: pebbled scales, a folded belly, a lit lamp shade, pleats, woven ribbon and yarn.

They are finishes of their own, made known to the bake by add(), like the dough in pastry.py. Nothing in the shared files changes. Points are in the space of the
model, which is half as big as the game: x to the side, y up, z to the front."""
import numpy as np

VERSION = 20
NAMES = ("hide", "face", "rear", "paw", "belly", "throat", "muzzle", "quill", "shade", "frill", "ribbon", "plait", "yarn", "bulb")
WANTED = {  # as in petals.py: what it should look like, and the field of the plain palette it borrows
    "sea": ("4A9492", "teal"), "seaD": ("3B7F80", "teal"), "buff": ("E6CDA2", "cream"), "buffD": ("CDAE80", "tan"), "maw": ("8E2F38", "darkred"), "lick": ("DB7078", "pink"),
    "combR": ("C9413B", "red"), "combO": ("EA7D22", "orange"), "combY": ("F1BE22", "yellow"), "combB": ("2F66C4", "blue"), "combP": ("8443B6", "violet"),
    "night": ("5577CC", "blue"), "wool": ("DCE2F0", "snow"), "pane": ("2B2434", "charcoal"), "rimgold": ("DDAA3C", "yellow"), "air": ("CFE9F4", "snow"),
    "lampP": ("F08FA8", "pink"), "lampO": ("F7A56A", "orange"), "lilac2": ("B48AD0", "lilac"), "brassL": ("F2BE50", "yellow"), "braid": ("EDB235", "yellow"), "greyglass": ("A7A3AB", "stone"), "grip": ("8A4A32", "brick"), "sleep": ("4A2430", "darkred")}
# Where the hydra is cream, in studs: its snout around the joint of a head (drawn at BIG), the underside of its tail, and its toes. The pieces are cut from the same numbers.
BIG, HEAD = 1.2, (9, 36, 12)
SNOUT = [((0, .35, 5.4), (2.75, 1.95, 3.1)), *[((s*1.75, -.1, 3.9), (1.9, 1.75, 2.6)) for s in (-1, 1)], *[((s*.95, 1.35, 7.2), (.85, .75, .95)) for s in (-1, 1)]]
TOES = {}                                                                            # left side: front and back
for who, z, big in (("F", 6, 1), ("B", -7, 1.1)):
    TOES[who] = [((11.8+3.5*big*np.sin(np.radians(-40+36*k)), 1.15, z+1.6+4*big*np.cos(np.radians(-40+36*k))), (1.25, 1.4, 1.4)) for k in range(4)]
TOP, LOW, LOBES = 30.8, 23.3, 12                                                     # the shade of the lamp, in units of the model


ROPE = .62                                                                           # how thick its braid is


def lobe(a):
    """1 in the middle of a lobe, 0 at the seam to the next."""
    return np.abs(np.cos(np.asarray(a)*LOBES/2))**.62


def edge(a):
    """The edge of the shade at this angle from the front, in studs: how far out, and how high."""
    s = lobe(a)
    return 17.4*(.925+.075*s), 49-2.4*s


def C(hexa):
    return np.array([int(hexa[i:i+2], 16) for i in (0, 2, 4)], "f")


def blend(colour, other, much):
    colour += (C(other)-colour)*np.asarray(much)[:, None]


def ramp(t, *stops):
    at = [s[0] for s in stops]
    return np.column_stack([np.interp(t, at, [C(s[1])[i] for s in stops]) for i in range(3)])


def soft(t):
    t = np.clip(t, 0, 1)
    return t*t*(3-2*t)


def folds(colour, along, gap, wide, deep=.34):
    """Soft rolls: a dark line in every crease, light on the roll beside it."""
    f = along/gap
    d = (f-np.round(f))*gap
    colour *= 1-deep*np.exp(-(d/wide)**2)[:, None]*np.array([.8, 1, 1.15])
    colour += (255-colour)*(.16*np.exp(-((d-gap*.3)/(gap*.22))**2))[:, None]
    colour *= 1-.1*np.exp(-((d+gap*.22)/(gap*.2))**2)[:, None]


def under(z):
    """How high the cream of the tail reaches, in studs."""
    return np.interp(z, [-34, -31, -28, -24, -20, -14, -8], [7.4, 5.3, 3.9, 3.1, 3.0, 3.5, 3.9])


def egg(p, middle, size):
    """Distance from an egg, good enough near its skin."""
    return (np.linalg.norm((p-np.array(middle))/np.array(size), axis=1)-1)*min(size)


def cream(colour, pos, inside, edge=.1):
    """Cream with a soft fold around it, where inside is below nothing."""
    plain = C(WANTED["buff"][0])
    other = np.tile(np.clip((plain-.2*plain.mean())/.8, 0, 255), (len(colour), 1))      # as add() stores it
    paint(other, pos, "muzzle")
    k = np.clip(.5-inside/edge, 0, 1)[:, None]
    colour[:] = colour*(1-k)+other*k
    colour *= (1-.3*np.exp(-(inside/.13)**2))[:, None]


def paint(colour, pos, family):
    import pastry
    import surface
    x, y, z = pos.T
    a = np.arctan2(x, z)
    if family in ("face", "rear", "paw"):
        paint(colour, pos, "hide")
        p = pos*2
        if family == "face":
            p = (p-np.column_stack([np.round(p[:, 0].mean()/HEAD[0])*HEAD[0]*np.ones(len(p)), np.full(len(p), HEAD[1]), np.full(len(p), HEAD[2])]))/BIG
            snout = np.min([egg(p, *e) for e in SNOUT], 0)-.5
            throat = np.maximum(p[:, 1]+.75, -.9-p[:, 2])+.16*np.abs(p[:, 0])
            cream(colour, pos, np.minimum(snout, throat))
        elif family == "rear":
            cream(colour, pos, p[:, 1]-under(p[:, 2])-.12*np.sin(p[:, 2]*1.3))
        else:
            p[:, 0] = np.abs(p[:, 0])
            cream(colour, pos, np.min([egg(p, *e) for e in TOES["F" if p[:, 2].mean() > 0 else "B"]], 0)-.38)
        return
    if family == "hide":
        bend = np.column_stack([np.sin(y*2.1+z), np.sin(z*1.9+x), np.sin(x*2.3+y)])*.07
        one, two, who = surface.cells(pos+bend, .36, 11)
        line = np.clip(1-(two-one)/.065, 0, 1)
        colour *= (.9+.2*who)[:, None]
        colour += (255-colour)*(.13*np.clip(1-one/.16, 0, 1))[:, None]
        colour *= 1-.27*line[:, None]*np.array([1.1, .95, .95])
        blend(colour, "C9A65E", (who > .93)*line*.5)
        tall = pastry.noise(x*.9+5, y*.9+z*.7, 5)
        colour *= (.93+.14*tall)[:, None]
    elif family in ("belly", "throat", "muzzle"):
        one, _, who = surface.cells(pos, .16, 4)
        colour *= (1-.1*np.clip(1-one/.05, 0, 1)*(who < .4))[:, None]
        colour *= (.96+.08*pastry.noise(x*1.3, y*1.3+z, 9))[:, None]
        if family == "belly":
            folds(colour, y+.035*x*x-.35, 1.2, .065, .32)
        elif family == "throat":
            folds(colour, z-4-.2, .7333, .05, .25)
            colour *= 1.07
    elif family == "quill":
        r = np.hypot(y, z)
        t = pastry.noise(np.arctan2(y, z)*26+x*7, r*1.3, 3)*.6+pastry.noise(y*9+x*15, z*9, 4)*.4
        colour *= (.84+.3*t)[:, None]
    elif family == "shade":                                                          # light inside, shine outside
        t = np.clip((y-LOW)/(TOP-LOW), 0, 1)
        u = (a/(2*np.pi)*LOBES+.5) % 1-.5                                            # 0 in the middle of a lobe
        side = np.abs(u)*2
        colour[:] = ramp(t, (0, "FFA26A"), (.18, "FFAC7C"), (.4, "FF9690"), (.62, "F47FB2"), (.82, "DF70CE"), (1, "C868DA"))
        blend(colour, "FFDDA4", .5*np.exp(-((u/.27)**2+((t-.2)/.17)**2)))               # the lamp shines through
        blend(colour, "D9558F", .42*soft((side-.72)/.28)*np.clip(1.15-t, 0, 1))           # seams
        blend(colour, "FFD9C4", .3*np.exp(-((side-.9)/.05)**2)*np.clip(1.1-t, 0, 1))
        turn = np.cos(a-.6)*.5+.5
        blend(colour, "B98CF2", .45*np.exp(-(((u+.3)/.16)**2+((t-.72)/.16)**2)))          # a shimmer, as on a soap bubble
        blend(colour, "FFFFFF", (.45+.4*turn)*np.exp(-(((u-.2-.3*(t-.6))/.045)**2+((t-.58)/.15)**2)**1.4))
        blend(colour, "FFFFFF", .6*np.exp(-(((u+.26)/.035)**2+((t-.36)/.055)**2)**1.3))
        spark = pastry.noise(x*11, y*11+z*13, 2)
        blend(colour, "FFF4DA", np.clip(spark*9-7.6, 0, 1)*.35)
    elif family == "frill":                                                          # its petticoats, seen from below: brightest beside the lamp
        r = np.hypot(x, z)
        t = np.clip(r/8.7, 0, 1)
        colour[:] = ramp(t, (0, "FFE39A"), (.25, "FFCB78"), (.5, "FFAE62"), (.75, "FB9468"), (1, "F5868A"))
        pleat = pastry.noise(a*26/np.pi*3, r*.35, 6, 0)*.6+pastry.noise(a*60/np.pi*3, r*.5, 7, 0)*.4
        colour *= (.86+.27*pleat)[:, None]
        wave = .2*np.abs(np.sin(6*a))
        for lip, wide in ((6.35+2*wave, .5), (4.4+1.5*wave, .45), (2.4, .3)):                          # the shadow under every petticoat
            colour *= (1-.3*np.exp(-((r-lip)/wide)**2)*(r > lip-.06))[:, None]
            colour += (255-colour)*(.35*np.exp(-((r-lip+.16)/.1)**2)*(r < lip))[:, None]
    elif family == "ribbon":
        weave = np.sin(x*62)*np.sin(z*62)
        colour *= (1+.075*weave)[:, None]
        side = np.abs(np.abs(x)-.44)
        stitch = (side < .03)*(np.sin(z*16) > -.35)
        blend(colour, "EBDCF6", stitch*.85)
        colour *= 1-.2*((side < .09) & ~(stitch > 0))[:, None]
    elif family == "yarn":
        k = np.round(a/np.radians(15))*np.radians(15)                                # 24 tassels, each with its own threads
        out, high = edge(k)
        x, z, y = x-out/2*np.sin(k), z-out/2*np.cos(k), y-high/2
        turn = np.arctan2(x, z)
        t = .65*pastry.noise(np.cos(turn)*9+k*7, np.sin(turn)*9+y*.35, 8)+.35*pastry.noise(np.cos(turn)*17, np.sin(turn)*17+k*5, 3)
        colour *= (.74+.5*t)[:, None]
        colour *= (1-.35*np.exp(-((y+.8)/.07)**2))[:, None]
    elif family == "plait":                                                          # strands that cross, drawn along the edge
        out, high = edge(a)
        up = np.arctan2(y-high/2, np.hypot(x, z)-out/2)
        f = a*75/(2*np.pi)+.45*np.abs(up)/np.pi*2
        d = np.abs(f-np.round(f))
        colour *= (1-.42*np.exp(-(d/.09)**2))[:, None]
        colour += (255-colour)*(.16*np.exp(-((d-.33)/.12)**2))[:, None]
        colour *= (.9+.2*pastry.noise(f*9, up*2, 5))[:, None]
    elif family == "bulb":
        d = np.column_stack([x, y-y.mean(), z])
        d /= np.maximum(np.linalg.norm(d, axis=1), 1e-6)[:, None]
        for c, w, much in (((-.5, .62, .6), .07, .9), ((.5, .5, .7), .03, .6), ((-.55, .6, -.58), .07, .8)):
            c = np.array(c)/np.linalg.norm(c)
            colour += (255-colour)*(much*np.clip(1.6-(1-(d*c).sum(1))/w, 0, 1))[:, None]


def add():
    register(WANTED, NAMES, paint, VERSION)


def register(wanted, names, painter, version, rough={}):
    """Makes colours and painted finishes known, for every module like this one."""
    import palette
    for name, (hexa, like) in wanted.items():
        c = [int(hexa[i:i+2], 16) for i in (0, 2, 4)]
        mean = sum(c)/3
        strong = "".join(f"{round(max(0, min(255, (v-.2*mean)/.8))):02X}" for v in c)
        palette.MORE[name] = (strong, like)
        palette.SWATCHES[name] = (strong, *palette.SWATCHES[like][1:])
    try:
        import looks
        import surface
    except ImportError:                                                              # Blender only needs the colours
        return
    if names[0] in looks.FINISH:
        return
    for name in names:
        looks.FINISH[name] = looks.Finish("leather_white", 2, .98, rough.get(name, (.45, .65)), 0, 0, "FFFFFF", .12)
        looks.WEAR[name] = (0, 0, 1, 0, f"{version}")                               # the bake looks at these numbers to see whether something changed
    plain = surface.weather

    def weather(colour, pos, family):
        if family in names:
            painter(colour, pos.astype("f"), family)
            np.clip(colour, 0, 255, out=colour)
        else:
            plain(colour, pos, family)
    weather.dough = True
    surface.weather = weather

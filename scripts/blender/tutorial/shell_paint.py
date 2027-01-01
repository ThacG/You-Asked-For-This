"""The two sheets of the cardboard box itself, after assets/previews/Concept_Tutorial_A.png. Walls and floors are far too large for a picture of
their own, so they are laid out in cells that use the same piece of a sheet again and again, see shell.py.
Shell_1: walls and floors of the rooms. Shell_2: raw cardboard, print and the window. CELL says where each piece is: sheet, x, y, width, height."""
import pathlib

import cv2
import numpy as np

ROOT = pathlib.Path(__file__).resolve().parents[3]
SOURCE = ROOT/"assets/.local/Materials"
SIZE = 1024
CELL = {}
RND = np.random.default_rng(7)


def rgb(hexa):
    return np.array([int(hexa[i:i+2], 16) for i in (4, 2, 0)], "f")      # BGR, as cv2 wants it


def noise(h, w, size, seed):
    """Soft spots of about this many pixels, from -1 to 1."""
    r = np.random.default_rng(seed)
    out, k, total = np.zeros((h, w), "f"), 1., 0.
    while size >= 1.5 and k > .1:
        g = r.normal(0, 1, (int(h/size)+3, int(w/size)+3)).astype("f")
        big = cv2.resize(g, None, fx=size, fy=size, interpolation=cv2.INTER_CUBIC)
        out += big[int(size/2):int(size/2)+h, int(size/2):int(size/2)+w]*k
        total, k, size = total+k, k*.55, size/2.2
    return np.clip(out/total/1.6, -1, 1)


def photo(name, h, w, zoom=1., turn=False):
    """How light a real surface is compared with its average, as a factor."""
    im = cv2.imread(str(SOURCE/f"{name}_diff.jpg"), 0).astype("f")
    if turn:
        im = im.T
    n = int(1024*zoom)
    im = cv2.resize(im, (n, n), interpolation=cv2.INTER_AREA)
    im = np.tile(im, (h//n+1, w//n+1))[:h, :w]
    return im/np.maximum(cv2.GaussianBlur(im, (0, 0), 60), 1)


def lay(base, light):
    return base*light[..., None]


def mixed(a, b, share):
    share = np.clip(share, 0, 1)[..., None]
    return a*(1-share)+b*share


def soft(x, a, b):
    t = np.clip((x-a)/(b-a), 0, 1)
    return t*t*(3-2*t)


def card(h, w, colour="C8925E", seed=1, wear=1.):
    """Raw cardboard: fibres, the faint lines of the wave inside it, rubbed spots and a few creases."""
    y = np.arange(h)[:, None]
    light = 1+.045*noise(h, w, 70, seed)+.03*noise(h, w, 9, seed+1)+.012*np.sin(y*2*np.pi/7.)+.5*(photo("white_plaster_02", h, w, .7)-1)
    im = lay(np.broadcast_to(rgb(colour), (h, w, 3)).copy(), light)
    im = mixed(im, rgb("E3B988"), .42/max(1, wear)**3*soft(noise(h, w, 46, seed+2), .32, .8))
    im = mixed(im, rgb("99653C"), .36/max(1, wear)**3*soft(noise(h, w, 60, seed+3), .34, .85))
    r = np.random.default_rng(seed+4)
    marks = np.zeros((h, w), "f")
    for _ in range(int(h*w/9000)):                                # short fibres
        x, y_, a, l = r.uniform(0, w), r.uniform(0, h), r.uniform(-.5, .5), r.uniform(3, 9)
        cv2.line(marks, (int(x), int(y_)), (int(x+l*np.cos(a)), int(y_+l*np.sin(a))), float(r.uniform(-1, 1)), 1, cv2.LINE_AA)
    for _ in range(int(4*wear)):                                    # creases
        x, y_, a, l = r.uniform(0, w), r.uniform(0, h), r.uniform(-.9, .9), r.uniform(30, 90)
        p, q = (int(x), int(y_)), (int(x+l*np.cos(a)), int(y_+l*np.sin(a)))
        cv2.line(marks, p, q, -.9, 1, cv2.LINE_AA), cv2.line(marks, (p[0], p[1]+1), (q[0], q[1]+1), .9, 1, cv2.LINE_AA)
    return im*(1+.1*marks[..., None])


def worn(im, seed, much=1., under="C8925E", size=26):
    """Paint that has come off in small spots, so that the cardboard shows."""
    h, w = im.shape[:2]
    n = noise(h, w, size, seed)*.65+noise(h, w, 5, seed+1)*.55
    return mixed(im, lay(np.broadcast_to(rgb(under), (h, w, 3)).copy(), 1+.1*noise(h, w, 6, seed+2)), much*soft(n, .62, .74))


def plank(h, w, colour, seed):
    """One painted plank, upright. Its edges are dark, its ends rubbed."""
    x, y = np.arange(w)[None]/(w-1), np.arange(h)[:, None]/(h-1)
    light = photo("oak_veneer_01", h, w*3, .8, seed % 2 == 0)[:, seed*7 % w:seed*7 % w+w]
    light = 1+(light-1)*.5+.07*noise(h, w, 50, seed)+.045*np.random.default_rng(seed).uniform(-1, 1)
    for k in range(3):                                            # the grain as it is painted in the picture
        c, a = .2+.3*k+.08*np.sin(seed+k), .015+.02*((seed*3+k) % 3)
        light = light-.075*np.exp(-((x-c-a*np.sin(y*9+seed+k))/.018)**2)*(.5+.5*noise(h, w, 60, seed+k+9))
    im = lay(np.broadcast_to(rgb(colour), (h, w, 3)).copy(), light*(1.1-.26*y)*(.86+.14*soft(y, 1., .9)))
    im = worn(im, seed+20, .7, "B98158")
    edge = np.minimum(x, 1-x)*w
    im = mixed(im, im*1.24+8, .55*np.exp(-((edge-3.2)/1.3)**2)*(.5+.7*noise(h, w, 30, seed+5)))
    im = mixed(im, rgb("2A1D3E"), .85*(1-soft(edge, .2, 2.6)))
    if seed % 2:                                                # nails
        for v in (.06, .93):
            cv2.circle(im, (w//2, int(h*v)), 3, tuple(float(c)*.45 for c in rgb(colour)), -1, cv2.LINE_AA)
            cv2.circle(im, (w//2-1, int(h*v)-1), 1, tuple(float(c)*1.3 for c in rgb(colour)), -1, cv2.LINE_AA)
    return im


def paper(h, w, colour, seed, top=1.06, low=.86, wear=.5):
    y = np.arange(h)[:, None]/(h-1)
    light = (top+(low-top)*y)*(1+.05*noise(h, w, 80, seed)+.025*noise(h, w, 7, seed+1)+.55*(photo("white_plaster_02", h, w, .6)-1))
    im = lay(np.broadcast_to(rgb(colour), (h, w, 3)).copy(), light)
    x = np.arange(w)[None]
    n = noise(h, w, 12, seed+3)
    strokes = np.sin((x+n*6)*.5)*noise(h, w, 30, seed+4)             # a wide brush
    return worn(im*(1+.03*strokes[..., None]), seed+8, wear)


def ground(h, w, colour, seed, wear=.45, grit=0.):
    light = 1+.06*noise(h, w, 90, seed)+.035*noise(h, w, 10, seed+1)+.6*(photo("white_plaster_02", h, w, .8)-1)
    im = lay(np.broadcast_to(rgb(colour), (h, w, 3)).copy(), light)
    r = np.random.default_rng(seed+2)
    if grit:
        g = cv2.GaussianBlur(r.normal(0, 1, (h, w)).astype("f"), (0, 0), .8)
        im = im*(1+grit*g[..., None])
    im = mixed(im, im*1.22+6, .5*soft(noise(h, w, 70, seed+5), .2, .9))         # where most people walk
    scuff = np.zeros((h, w), "f")
    for _ in range(26):
        x, y, a, l = r.uniform(0, w), r.uniform(0, h), r.uniform(-.5, .5), r.uniform(6, 26)
        cv2.line(scuff, (int(x), int(y)), (int(x+l*np.cos(a)), int(y+l*np.sin(a))), float(r.choice([-1, 1, 1])), 1, cv2.LINE_AA)
    return worn(im*(1+.07*scuff[..., None]), seed+6, wear, "B88A74", 18)


def board(h, w, colour, seed):
    """A floor board that lies, with a dark gap around it."""
    im = np.transpose(plank(w, h, colour, seed), (1, 0, 2))[:, ::-1]/np.linspace(1.1, .84, w)[None, :, None]*.97
    x = np.arange(w)[None]
    return mixed(im, rgb("2E2142"), .8*(1-soft(np.minimum(x, w-1-x), .3, 3)))


def tile(h, w, colour, seed):
    im = ground(h, w, colour, seed, .22)
    y, x = np.mgrid[:h, :w].astype("f")
    e = np.minimum(np.minimum(x, w-1-x), np.minimum(y, h-1-y))
    im = mixed(im, np.minimum(im*1.1+6, 255), np.exp(-((e-4)/1.5)**2))
    return mixed(im, rgb("8E7A93"), .8*(1-soft(e, .6, 3)))


def wave(h, w, count):
    """What one sees of cardboard from the side: the wave between two sheets of paper."""
    k = 4
    im = np.zeros((h*k, w*k, 3), "f")+rgb("3F2517")
    im *= (1+.15*noise(h*k, w*k, 40, 3))[..., None]
    x = np.arange(0, w*k+8, 2)
    t = (x/(w*k)*count) % 1
    y = (np.abs(t*2-1)*.5+(.5+.5*np.cos(2*np.pi*t))*.5)*(h*k*.8)+h*k*.1
    pts = np.stack([x, y], 1).astype(np.int32)
    cv2.polylines(im, [pts+np.array([0, 7])], False, (20, 28, 48), 16, cv2.LINE_AA)
    cv2.polylines(im, [pts], False, tuple(map(float, rgb("D9A66E"))), 15, cv2.LINE_AA)
    cv2.polylines(im, [pts-np.array([0, 4])], False, tuple(map(float, rgb("F0CB98"))), 5, cv2.LINE_AA)
    im = cv2.resize(im, (w, h), interpolation=cv2.INTER_AREA)
    return im*(1+.07*noise(h, w, 8, 5)[..., None])


def strip(h, w, colour, seed):
    """Masking tape: see-through paper with fine wrinkles across."""
    x = np.arange(w)[None]
    light = 1+.05*noise(h, w, 30, seed)+.05*np.sin(x*.9+4*noise(h, w, 20, seed+1))*noise(h, w, 24, seed+2)
    return lay(np.broadcast_to(rgb(colour), (h, w, 3)).copy(), light)


def swatch(h, w, colour, seed, rough=.05):
    return lay(np.broadcast_to(rgb(colour), (h, w, 3)).copy(), 1+rough*noise(h, w, 12, seed)+rough*.6*noise(h, w, 4, seed+1))


class Sheet:
    def __init__(self, name):
        self.name, self.im = name, np.zeros((SIZE, SIZE, 3), "f")+rgb("8A6A55")
        self.x = self.y = self.row = 0

    def put(self, name, im, gap=5):
        """The next free place. Every piece gets its own edge once more around it, so that nothing bleeds in from next door."""
        h, w = im.shape[:2]
        if self.x+w+2*gap > SIZE:
            self.x, self.y, self.row = 0, self.y+self.row, 0
        assert self.y+h+2*gap <= SIZE and w+2*gap <= SIZE, (self.name, name, self.y+h)
        self.im[self.y:self.y+h+2*gap, self.x:self.x+w+2*gap] = cv2.copyMakeBorder(np.clip(im, 0, 255), gap, gap, gap, gap, cv2.BORDER_REPLICATE)
        CELL[name] = (self.name, self.x+gap, self.y+gap, w, h)
        self.x, self.row = self.x+w+2*gap, max(self.row, h+2*gap)

    def save(self, folder):
        cv2.imwrite(str(folder/f"{self.name}_color.png"), np.clip(self.im, 0, 255).astype("uint8"))
        for kind, value in (("normal", (255, 128, 128)), ("rough", (215,)*3), ("metal", (0,)*3)):         # only for the previews
            cv2.imwrite(str(folder/f"{self.name}_{kind}.png"), np.full((8, 8, 3), value, "uint8"))


def sheets():
    a = Sheet("Shell_1")
    for i in range(4):
        a.put(f"violet{i}", plank(410, 60, ("7A60AE", "7157A4", "8068B4", "75599F")[i], 11+i))
    for i in range(4):
        a.put(f"dusk{i}", plank(410, 60, ("564A80", "4D4275", "5D5088", "524576")[i], 31+i))
    a.put("night", paper(410, 200, "434A82", 51))
    a.put("sky", paper(410, 120, "67B3CC", 61, .88, 1.16, .35))
    a.put("town", paper(410, 110, "7488CC", 65, .95, 1.1, .35))
    a.put("floorA", ground(290, 290, "6E599A", 71))
    for i in range(5):
        a.put(f"board{i}", board(48, 290, ("7C64A0", "725A96", "866CA8", "77609C", "6C5590")[i], 81+i), 4)
        a.x, a.y = CELL["board0"][1]-4, a.y+56                       # one below the other
    a.x, a.y = CELL["board0"][1]+290+4, CELL["floorA"][2]-5
    a.put("asphalt", ground(290, 290, "4D4864", 91, .3, .05))
    a.x, a.y, a.row = 0, CELL["floorA"][2]+295, 0
    for i in range(4):
        a.put(f"tile{i}", tile(112, 112, ("CFB8B8", "C7AFB2", "A48FB8", "9B86AE")[i], 101+i))
    a.put("card1", card(112, 240, seed=111))
    a.put("tape1", strip(112, 40, "E2BC84", 115))
    for k, c in (("chalk", "EEE6F2"), ("yellow", "F3B93E"), ("ochre", "D9952F"), ("blue", "44549C"), ("roof", "B4532F")):
        a.put(k, swatch(50, 24, c, len(CELL)))
    a.x, a.y = CELL["chalk"][1]-5, a.y+60
    for k, c in (("cloud", "F2D9E6"), ("pink", "D9A3C4"), ("light1", "EBC595"), ("dark1", "3A2A46"), ("note", "F7C64A")):
        a.put(k, swatch(50, 24, c, len(CELL)))
    a.x, a.y, a.row = 0, CELL["tile0"][2]+117, 0
    a.put("wave1", wave(84, 1014, 18))

    b = Sheet("Shell_2")
    b.put("front", card(270, 600, "C68E59", 201, 1.3))
    y = np.arange(270)[:, None]
    _, x0, y0, w, h = CELL["front"]                                # dirt and damp along the bottom
    b.im[y0:y0+h, x0:x0+w] = mixed(b.im[y0:y0+h, x0:x0+w], b.im[y0:y0+h, x0:x0+w]*.74, .85*soft(y/270+.05*noise(270, 600, 50, 9)+.02*noise(270, 600, 8, 10), .8, .9))
    b.put("card", card(400, 400, "C8925E", 211))
    b.x, b.y = 0, 280
    b.put("dull", card(300, 300, "A97C58", 221))
    b.x, b.y = 310, 280
    b.put("tape", strip(70, 150, "E2BC84", 231)), b.put("tape2", strip(70, 130, "D8AE74", 235))
    b.x, b.y = 310, 360
    for k, c in (("ink", "6B4330"), ("red", "B8332B"), ("black", "3A2C3C"), ("hazard", "F0A828"), ("light", "EBC595"), ("steel", "8F8CA0")):
        b.put(k, swatch(50, 34, c, len(CELL), .09))
    frame = swatch(150, 120, "2B2348", 241)
    b.x, b.y = 310, 425
    b.put("frame", frame), b.put("wall", swatch(150, 120, "211A38", 245))
    b.x, b.y, b.row = 0, 590, 0
    b.put("wave", wave(100, 1014, 16))
    return a, b


PAIR = sheets()

if __name__ == "__main__":
    import sys
    to = pathlib.Path(sys.argv[1])
    for s in PAIR:
        s.save(to)

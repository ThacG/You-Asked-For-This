"""Pictures of the stamp of approval, and the ones that other items and abilities share with it. Run `flare bake vfx/GearStamp`.

GearPrint wet and GearPrintDry old, GearFrame and GearShade on the floor before the hit, GearCracks after it, GearJet for the beams of ink,
GearDrops for flying ink, GearToner for dust and smoke in flat bands, GearShock for the one inked frame, GearMarks with four by four cells:
a splash (0,0 two wide and high), a staple in a cracked wall (2,0 two wide and high), a sole (0,2), a skid mark (1,2 three wide), a tick (0,3)."""
import math
import pathlib
import runpy

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFont, ImageFilter

from flare.bake import output_dir

out = output_dir()
ink = runpy.run_path(str(pathlib.Path(__file__).resolve().parent/"ink.py"))
globals().update({k: v for k, v in ink.items() if not k.startswith("__")})


def noise(n, cells, seed):
    r = np.random.default_rng(seed)
    total, amp = np.zeros((n, n), np.float32), 1
    for o in range(4):
        k = cells*2**o
        total += amp*np.asarray(Image.fromarray(r.random((k, k)).astype(np.float32)).resize((n, n), Image.BICUBIC))
        amp *= .5
    return total/1.875


# The print: a square seal with a slanted band, as an old office stamp leaves it ------------------------------------------------------------
N = 2048


def seal():
    im = blank(N, N)
    d = ImageDraw.Draw(im)
    m = N*.055
    d.rounded_rectangle([m, m, N-m, N-m], N*.11, outline=255, width=int(N*.034))
    d.rounded_rectangle([m*1.95, m*1.95, N-m*1.95, N-m*1.95], N*.075, outline=255, width=int(N*.011))
    small = ImageFont.truetype("C:/Windows/Fonts/ROCKEB.TTF", int(N*.072))
    d.text((N/2, N*.215), "HEAD OFFICE", 255, small, anchor="mm")
    d.text((N/2, N*.79), "NO REFUNDS", 255, small, anchor="mm")
    for x in (.155, .845):
        for y in (.215, .79):
            p = [(N*x+N*.031*(1 if k % 2 == 0 else .44)*math.sin(k*math.pi/5), N*y-N*.031*(1 if k % 2 == 0 else .44)*math.cos(k*math.pi/5)) for k in range(10)]
            d.polygon(p, fill=255)
    band = blank(N, N)
    b = ImageDraw.Draw(band)
    font = ImageFont.truetype("C:/Windows/Fonts/ROCKEB.TTF", int(N*.128))
    b.rounded_rectangle([N*.035, N*.365, N*.965, N*.635], N*.03, fill=255)
    band_in = blank(N, N)
    bi = ImageDraw.Draw(band_in)
    bi.rounded_rectangle([N*.055, N*.385, N*.945, N*.615], N*.02, fill=255)
    bi.rounded_rectangle([N*.066, N*.396, N*.934, N*.604], N*.014, fill=0)
    bi.text((N/2, N*.503), "APPROVED", 255, font, anchor="mm")
    turn = 9
    gap = blank(N, N)
    ImageDraw.Draw(gap).rounded_rectangle([N*.02, N*.345, N*.98, N*.655], N*.03, fill=255)
    im = ImageChops.subtract(im, gap.rotate(turn, Image.BICUBIC))
    im = ImageChops.lighter(im, ImageChops.subtract(band, band_in).rotate(turn, Image.BICUBIC))
    return im


plain = seal()
rng = np.random.default_rng(5)
# wet: ink runs a little over every edge, drops beside it, pools are darker at their rim and shine
wet = ImageChops.lighter(plain, blank(N, N))
d = ImageDraw.Draw(wet)
for _ in range(46):
    side, t = rng.integers(4), rng.uniform(.08, .92)
    x, y = [(t, .045), (t, .955), (.045, t), (.955, t)][side]
    s = rng.choice([5, 9, 16, 26], p=[.4, .3, .2, .1])
    x, y = x+rng.normal(0, .012), y+rng.normal(0, .012)
    d.ellipse([N*x-s, N*y-s, N*x+s, N*y+s], fill=255)
for x, y, s in ((.12, .93, 62), (.9, .075, 48), (.63, .955, 44), (.955, .58, 38)):
    d.ellipse([N*x-s, N*y-s*.8, N*x+s, N*y+s*.8], fill=255)
wet = round_off(wet, 7)
save(toon(wet, line=7, soft=17, shine=.9), out/"GearPrint.png", (1024, 1024))
old = a(round_off(plain, 4))
worn = noise(N, 9, 3)*.6+noise(N, 70, 4)*.4
keep = smooth(worn, .395, .425)
c = rgb("#3b2a63")*(.82+.36*noise(N, 40, 8))[..., None]
rim = smooth(blur(image(old*keep), 9), .55, .95)[..., None]
save(np.dstack([c*(.62+.38*rim), old*keep*.96]), out/"GearPrintDry.png", (512, 512))

# The red frame: dashes drawn by hand, with crop marks at the corners. Painted white, the game gives it its red --------------------------
im = blank(N, N)
d = ImageDraw.Draw(im)
lo, hi, w = N*.05, N*.95, N*.021
for side in range(4):
    t = 0.0
    while t < .97:
        long = rng.uniform(.055, .085)
        if .1 < t < .87:
            p, q = lo+(hi-lo)*t, lo+(hi-lo)*min(t+long, .9)
            j = rng.uniform(-5, 5)
            box = [(p, lo+j, q, lo+w+j), (p, hi-w+j, q, hi+j), (lo+j, p, lo+w+j, q), (hi-w+j, p, hi+j, q)][side]
            d.rounded_rectangle(box, w*.35, fill=255)
        t += long+.038
for cx, sx in ((lo, 1), (hi, -1)):
    for cy, sy in ((lo, 1), (hi, -1)):
        k = N*.095
        d.line([(cx+sx*k, cy+sy*w*.5), (cx+sx*w*.5, cy+sy*w*.5), (cx+sx*w*.5, cy+sy*k)], fill=255, width=int(w*1.45), joint="curve")
m = a(round_off(im, 3))
line = a(im.filter(ImageFilter.MaxFilter(13)))
save(np.dstack([np.ones((N, N, 3))*(.12+.88*m[..., None]), np.maximum(m, line*.75)]), out/"GearFrame.png", (512, 512))

# The shadow: darkest along its ragged rim, a little lighter in the middle, with pen strokes that run inwards -----------------------------
y, x = np.mgrid[0:N, 0:N]/(N-1)*2-1
box = np.maximum(np.abs(x), np.abs(y))*.5+(np.abs(x)**6+np.abs(y)**6)**(1/6)*.5
edge = box+(noise(N, 24, 6)-.5)*.05
body = smooth(edge, .94, .89)
pen = blank(N, N)
d = ImageDraw.Draw(pen)
for _ in range(430):
    t, side, long = rng.uniform(-.9, .9), rng.integers(4), rng.uniform(.05, .32)**1.15
    p0, p1 = (t, -.93), (t*(1-long*.6), -.93+long)
    if side == 1:
        p0, p1 = (p0[0], -p0[1]), (p1[0], -p1[1])
    elif side == 2:
        p0, p1 = p0[::-1], p1[::-1]
    elif side == 3:
        p0, p1 = (-p0[1], p0[0]), (-p1[1], p1[0])
    q = [(N*(v+1)/2) for v in (*p0, *p1)]
    nx, ny = -(q[3]-q[1]), q[2]-q[0]
    k = 5.5/max(1, math.hypot(nx, ny))
    d.polygon([(q[0]+nx*k, q[1]+ny*k), (q[0]-nx*k, q[1]-ny*k), (q[2], q[3])], fill=255)
inside = .58+.42*smooth(edge, .25, .95)
alpha = body*np.maximum(inside, a(pen)*.97)
save(np.dstack([np.ones((N, N, 3))*rgb("#140c22"), alpha]), out/"GearShade.png", (512, 512))

# Cracks: they begin under the slabs and run out, unevenly, longest to one side. Each has a pale broken lip ------------------------------
im, lip = blank(N, N), blank(N, N)
d, l = ImageDraw.Draw(im), ImageDraw.Draw(lip)


def crack(px, py, ang, size, left):
    while left > 0 and size > 2:
        step = N*rng.uniform(.016, .044)
        qx, qy = px+step*math.cos(ang), py+step*math.sin(ang)
        nx, ny = -math.sin(ang)*size/2, math.cos(ang)*size/2
        thin = size*.86
        d.polygon([(px+nx, py+ny), (px-nx, py-ny), (qx-nx*.86, qy-ny*.86), (qx+nx*.86, qy+ny*.86)], fill=255)
        l.line([(px+nx+3, py+ny+5), (qx+nx*.86+3, qy+ny*.86+5)], fill=255, width=max(3, int(size*.34)))
        if rng.random() < .30:
            crack(qx, qy, ang+rng.choice((-1, 1))*rng.uniform(.5, 1.1), size*.55, left*.45)
        px, py, ang, size, left = qx, qy, ang+rng.uniform(-.48, .48), thin, left-step


for k in range(17):
    t = k/17*math.tau+rng.uniform(-.14, .14)
    far = 1+.5*max(0, math.cos(t-.35))
    r0 = N*.225*min(1.28, 1/max(abs(math.cos(t)), abs(math.sin(t))))
    crack(N/2+r0*math.cos(t), N/2+r0*math.sin(t), t, N*rng.uniform(.009, .019), N*rng.uniform(.10, .19)*far)
hole = smooth(np.maximum(np.abs(x), np.abs(y))+(noise(N, 18, 9)-.5)*.08, .50, .455)
inner = smooth(np.maximum(np.abs(x+.035), np.abs(y+.045))+(noise(N, 14, 19)-.5)*.10, .30, .47)     # the wall of the dent throws its shadow inwards
dark = np.maximum(a(im), hole*(.30+.62*inner))
pale = a(lip)*(1-dark)
c = rgb("#120d18")*(1-pale[..., None])+rgb("#e8dcc2")*pale[..., None]
save(np.dstack([c, np.maximum(dark, pale*.75)]), out/"GearCracks.png", (1024, 1024))

# A jet of ink, seen from the side. It lies along x here and is turned for the beam, whose length runs down the picture --------------------
W, H = 2048, 1024
im, pen = blank(W, H), blank(W, H)
d, p = ImageDraw.Draw(im), ImageDraw.Draw(pen)
rng = np.random.default_rng(21)
main, size = tongue(d, rng, [(-60, 560), (640, 600), (1180, 400), (1830, 170)], 190, .17, (.5,), rough=.2)
low, size2 = tongue(d, rng, [(60, 640), (720, 690), (1050, 560), (1660, 660)], 128, .2, (.45,), rough=.24)
tongue(d, rng, [(-60, 420), (380, 400), (700, 320), (980, 90)], 92, .12, (.3,), rough=.2)


def hook(px, py, turn, s, bend):
    """A torn lip of ink that curls over and ends in a point."""
    for t in np.linspace(0, 1, 46):
        r = s*(1-t)**.75+2
        d.ellipse([px-r, py-r, px+r, py+r], fill=255)
        px, py, turn = px+math.cos(turn)*s*.105, py+math.sin(turn)*s*.105, turn+bend/46


for px, py, turn, s, bend in ((760, 430, -.9, 74, 1.9), (1040, 400, -1.0, 58, 2.2), (1330, 330, -.9, 52, 2.0), (1560, 270, .9, 46, -1.9), (1200, 470, .7, 54, -1.6), (560, 760, .9, 70, -1.9), (880, 690, .9, 60, -2.1), (1180, 640, 1.0, 46, -2.0),
                              (1420, 640, -.7, 40, 1.9), (420, 380, -.8, 62, 1.6), (700, 300, -1.1, 40, 2.1), (980, 560, .2, 50, .9), (1830, 180, -.5, 50, 1.6), (1650, 660, .3, 46, -1.5)):
    hook(px, py, turn, s, bend)
for qx, qy, s, turn, long in ((1965, 105, 38, -.3, 2.8), (1800, 420, 46, -.1, 2.9), (1880, 720, 34, .15, 2.8), (1320, 130, 42, -.45, 2.9), (1560, 90, 25, -.35, 2.4), (1210, 870, 38, .4, 2.6), (1500, 830, 24, .25, 2.4), (1960, 560, 20, 0, 1.8),
                              (1120, 60, 18, -.5, 2), (1680, 900, 15, .4, 1.6), (940, 930, 26, .6, 2), (1990, 300, 14, -.1, 1.6), (1400, 480, 22, .05, 2.2)):
    drop(d, qx, qy, s, turn, long)
im = round_off(im, 6)
for path, wide in ((main, size), (low, size2)):                     # pen strokes that follow the stream
    for k in range(13):
        i, n = int(rng.uniform(4, 60)), int(rng.uniform(14, 30))
        off = rng.uniform(-.62, .62)
        seg = np.array([(path[j][0], path[j][1]+off*wide[j]) for j in range(i, min(i+n, len(path)))])
        for j in range(len(seg)-1):
            t = j/(len(seg)-1)
            p.line([tuple(seg[j]), tuple(seg[j+1])], fill=255, width=max(1, int(9*math.sin(t*math.pi))))
jet = toon(im, line=11, soft=30, strokes=ImageChops.multiply(pen, im))
jet[..., 3] *= smooth(np.linspace(0, 1, W)[None, :], 0, .015)
save(jet.transpose(1, 0, 2), out/"GearJet.png", (256, 512))

# Flying drops, four kinds. They fly to the right: Studio lays the width of a picture along the flight -----------------------
n = 1024
cells = []
for k in range(4):
    im = blank(n, n)
    d = ImageDraw.Draw(im)
    if k == 0:
        drop(d, 512, 330, 150, -math.pi/2, 3.2)
    elif k == 1:
        drop(d, 430, 380, 120, -1.9, 3.4), drop(d, 690, 640, 70, -1.3, 2.4)
    elif k == 2:
        tongue(d, rng, [(560, 900), (420, 700), (620, 500), (500, 250)], 74, .6, (1.4,)), drop(d, 740, 250, 46, -1.3, 1.8)
    else:
        drop(d, 512, 430, 185, -1.57, 1.5), drop(d, 260, 680, 46, -1.9, 2), drop(d, 760, 740, 34, -1.3, 1.6)
    cells.append(toon(round_off(im.rotate(-90), 8), line=17, soft=36))
save(np.vstack([np.hstack(cells[:2]), np.hstack(cells[2:])]), out/"GearDrops.png", (512, 512))

# Dust, toner and smoke as a drawn cloud: lumps swell, roll apart and are eaten from behind until only crescents are left. Painted in greys,
# the game gives it its colour ---------------------------------------------------------------------------------------------------------------
n, big = 1024, []
rng = np.random.default_rng(14)
yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)
hatch = smooth(np.sin((xx*.5-yy*.86)*.19), .35, .7)
lumps = []
for k in range(19):
    t = k*2.4+rng.uniform(-.5, .5)
    lumps.append(dict(way=(math.cos(t), math.sin(t)*.8), far=rng.uniform(170, 300)*(.42 if k > 11 else 1), size=rng.choice((74, 108, 150), p=(.35, .4, .25))*rng.uniform(.9, 1.1), late=rng.uniform(0, .22), eat=rng.uniform(.34, .62), turn=rng.uniform(-.5, .5)))
lumps.sort(key=lambda q: -q["far"])
cells = []
for frame in range(16):
    t = .07+.93*frame/15
    c, alpha = np.zeros((n, n, 3), np.float32), np.zeros((n, n), np.float32)
    for q in lumps:
        age = (t-q["late"]*.4)/(1-q["late"]*.4)
        if age < 0:
            continue
        go, grow = 1-(1-age)**2.6, .45+.75*(1-(1-age)**2.2)
        px, py, r = n/2+q["way"][0]*q["far"]*(.35+1.1*go), n/2+q["way"][1]*q["far"]*(.35+1.05*go)-70*age**1.5, q["size"]*grow
        x0, x1, y0, y1 = (int(max(0, min(n, q_))) for q_ in (px-r-9, px+r+9, py-r-9, py+r+9))
        at = (slice(y0, y1), slice(x0, x1))
        gx, gy = xx[at], yy[at]
        if not gx.size:
            continue
        far = np.hypot(gx-px, gy-py)+4*np.sin(np.arctan2(gy-py, gx-px)*3+q["turn"]*9)*age
        bite = smooth(age, q["eat"], 1.02)                            # a second circle comes in from the lower side and eats the lump
        ex, ey = px+math.sin(q["turn"])*r*1.15*(1.5-1.25*bite), py+math.cos(q["turn"])*r*1.15*(1.5-1.25*bite)
        eaten = r*1.06-np.hypot(gx-ex, gy-ey) if bite > 0 else np.full(gx.shape, -999., np.float32)
        inside = np.maximum(far-r, eaten)
        m = smooth(inside, 1.5, -1.5)
        line = smooth(inside, -13, -10)
        lit, half = np.hypot(gx-px+.34*r, gy-py+.40*r)/r, np.hypot(gx-px+.16*r, gy-py+.20*r)/r   # light from the upper left
        tone = np.where(lit < .62, 1.0, np.where(half < .88, .83, .60-.20*hatch[at]))
        tone = tone*(1-line)+.15*line
        c[at] = c[at]*(1-m[..., None])+tone[..., None]*m[..., None]
        alpha[at] = np.maximum(alpha[at], m)
    cells.append(np.dstack([c, alpha]))
save(np.vstack([np.hstack(cells[i:i+4]) for i in range(0, 16, 4)]), out/"GearToner.png", (1024, 1024))

# The one inked frame: wedges from every side that point at the hit, with a torn hole in the middle ---------------------------------------
n = 2048
im = blank(n, n)
d = ImageDraw.Draw(im)
rng = np.random.default_rng(8)
t = 0.0
while t < math.tau:
    wide, deep = rng.uniform(.012, .075), rng.choice((.50, .62, .80), p=(.3, .4, .3))*rng.uniform(.92, 1.08)
    d.polygon([(n/2+n*math.cos(t+s)*.95, n/2+n*math.sin(t+s)*.95) for s in (-wide, wide)]+[(n/2+n/2*deep*math.cos(t), n/2+n/2*deep*math.sin(t))], fill=255)
    t += wide*rng.uniform(.9, 2.3)
im = round_off(im, 2)
save(np.dstack([np.ones((n, n, 3))*rgb(OUT), a(im)]), out/"GearShock.png", (1024, 1024))

# The sheet of marks ------------------------------------------------------------------------------------------------------------------------
C = 1024                                                            # one cell, four times as large as in the picture
sheet = np.zeros((C*4, C*4, 4), np.float32)
rng = np.random.default_rng(31)
im = blank(C*2, C*2)                                                # the splash, with runs below
d = ImageDraw.Draw(im)
mid = C
d.ellipse([mid-330, mid-400, mid+330, mid+240], fill=255)
for k in range(15):
    t = k/15*math.tau+rng.uniform(-.16, .16)
    far = rng.choice((430, 560, 780), p=(.4, .35, .25))*rng.uniform(.9, 1.1)
    c0, e = (mid+230*math.cos(t), mid-80+230*math.sin(t)), (mid+far*math.cos(t), mid-80+far*math.sin(t))
    tongue(d, rng, [c0, ((c0[0]+e[0])/2+rng.uniform(-40, 40), (c0[1]+e[1])/2), e], rng.uniform(70, 120), .3, (rng.uniform(.7, 1.5),))
    if far > 500:
        drop(d, mid+(far+110)*math.cos(t), mid-80+(far+110)*math.sin(t), rng.uniform(16, 38), t, 2)
for qx, long in ((-210, 560), (-60, 760), (120, 480), (250, 620)):
    tongue(d, rng, [(mid+qx, mid), (mid+qx+6, mid+long*.5), (mid+qx-4, mid+long)], 48, .42, (1.1,))
sheet[:C*2, :C*2] = toon(round_off(im, 10), line=12, soft=34)

im, steel = blank(C*2, C*2), blank(C*2, C*2)                        # a staple that sits in the wall
d = ImageDraw.Draw(im)
for k in range(9):
    t = k/9*math.tau+rng.uniform(-.2, .2)
    px, py = C+300*math.cos(t)*1.4, C+190*math.sin(t)
    size, ang, left = rng.uniform(20, 34), t, rng.uniform(260, 520)
    while left > 0 and size > 3:
        step = rng.uniform(50, 100)
        qx, qy = px+step*math.cos(ang), py+step*math.sin(ang)
        d.line([(px, py), (qx, qy)], fill=255, width=int(size))
        px, py, ang, size, left = qx, qy, ang+rng.uniform(-.55, .55), size*.84, left-step
chips = [(C+rng.uniform(.75, 1.15)*430*math.cos(t), C+rng.uniform(.75, 1.15)*270*math.sin(t)) for t in np.sort(rng.uniform(0, math.tau, 26))]
pale = blank(C*2, C*2)
ImageDraw.Draw(pale).polygon(chips, fill=255)
base = np.dstack([np.ones((C*2, C*2, 3))*rgb("#d9cdb8"), a(pale)*.95])
base = over(base, np.dstack([np.ones((C*2, C*2, 3))*rgb("#17121c"), a(im)]))
s = ImageDraw.Draw(steel)
s.rounded_rectangle([C-360, C-74, C+360, C+74], 66, fill=255)
base = over(base, np.dstack([np.ones((C*2, C*2, 3))*rgb("#17121c"), np.roll(blur(steel, 14), 46, 0)*.75]))
sheet[:C*2, C*2:] = over(base, toon(steel, line=15, soft=40, dark="#6f7683", mid="#aab1bb", light="#dfe4ea", gleam="#ffffff"))

im = blank(C, C)                                                    # a sole of toner
d = ImageDraw.Draw(im)
d.rounded_rectangle([330, 90, 700, 640], 175, fill=255), d.rounded_rectangle([360, 700, 670, 940], 110, fill=255)
for k in range(5):
    d.line([(320, 190+k*96), (710, 160+k*96)], fill=0, width=32)
d.line([(350, 820), (690, 805)], fill=0, width=30)
m = a(round_off(im, 6))*smooth(noise(C, 26, 2)*.7+noise(C, 90, 3)*.3, .30, .47)
sheet[C*2:C*3, :C] = np.dstack([np.ones((C, C, 3))*rgb(CHAR), m*.92])

w = C*3                                                             # a skid mark: two rough stripes, thick where it began
yy, xx = np.mgrid[0:C, 0:w].astype(np.float32)
xx /= w
grain = np.asarray(Image.fromarray(np.random.default_rng(4).random((120, 14)).astype(np.float32)).resize((w, C), Image.BICUBIC))
m = np.zeros((C, w), np.float32)
for mid_, wide in ((330, 128), (700, 100)):
    off = np.abs(yy-mid_-22*np.sin(xx*7+mid_))/(wide*(1-.45*xx))
    m = np.maximum(m, smooth(off, 1, .82)*smooth(grain, .05+.72*xx, .22+.80*xx)*smooth(xx, .004, .02)*smooth(xx, .99, .8))
sheet[C*2:C*3, C:] = np.dstack([np.ones((C, w, 3))*rgb(CHAR), m*.92])

im = blank(C, C)                                                    # a tick with a good mood
d = ImageDraw.Draw(im)
path = [(190, 560), (420, 800), (850, 210)]
d.line(path, fill=255, width=190, joint="curve")
for q in path:
    d.ellipse([q[0]-95, q[1]-95, q[0]+95, q[1]+95], fill=255)
sheet[C*3:, :C] = toon(round_off(im, 14), line=26, soft=46, dark="#2fa57c", mid="#4fd6a0", light="#8ef0c6", gleam="#f2fff9")
save(sheet, out/"GearMarks.png", (1024, 1024))

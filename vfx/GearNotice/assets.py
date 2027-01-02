"""Pictures of the notice of termination, see BRIEF.md.

NoticePark is what lies behind the door nobody has seen before: outside, and the sun is out. NoticeWave are the lines beside a hand that waves,
NoticeInk four drops of wet violet ink (a sheet of two by two), NoticeSpot the light on the floor round whoever has to go."""
import pathlib
import runpy

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

from flare.bake import output_dir

out = output_dir()
ink = runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1]/"GearStamp/ink.py"))
globals().update({k: v for k, v in ink.items() if not k.startswith("__")})
Q = np.random.default_rng(7)

# The park --------------------------------------------------------------------------------------------------------------------------------
N = 2048
t = np.linspace(0, 1, N, dtype=np.float32)[:, None, None]
sky = rgb("#6fc4f2")*(1-t)**1.5+rgb("#fff0c4")*(1-(1-t)**1.5)
im = Image.fromarray((np.broadcast_to(sky, (N, N, 3))*255).clip(0, 255).astype(np.uint8)).convert("RGB")
d = ImageDraw.Draw(im)
H = int(N*.60)                                                                        # the horizon, about the height of the eyes


def blobs(cx, cy, w, h, tone, n, seed, lo=.30, hi=.5):
    q = np.random.default_rng(seed)
    for k in range(n):
        a = k/n*6.283
        r = q.uniform(lo, hi)*h
        x, y = cx+np.cos(a)*w*.42, cy+np.sin(a)*h*.36
        d.ellipse((x-r, y-r, x+r, y+r), fill=tone)
    d.ellipse((cx-w*.42, cy-h*.40, cx+w*.42, cy+h*.40), fill=tone)


for cx, cy, w, s in ((520, 330, 620, 3), (1480, 560, 480, 4), (1250, 210, 300, 5)):
    blobs(cx, cy+18, w, w*.24, "#dfe9ee", 9, s)
    blobs(cx, cy, w, w*.23, "#ffffff", 9, s)
for x, w, h, tone in ((120, 190, 330, "#b9cdd9"), (330, 150, 470, "#a9c1d1"), (500, 210, 280, "#bccfda"), (1290, 170, 420, "#afc6d4"), (1480, 230, 300, "#bccfda"), (1730, 160, 520, "#a9c1d1"), (1910, 200, 340, "#b9cdd9")):
    d.rectangle((x, H-h, x+w, H+40), fill=tone)
    for r in range(int(h/58)-1):
        for c in range(int(w/48)-1):
            if Q.random() < .75:
                d.rectangle((x+26+c*48, H-h+30+r*58, x+48+c*48, H-h+62+r*58), fill="#e9efe6")
for k in range(16):
    blobs(k*140-20, H+6, 190, 120+40*(k % 3), "#5fae57" if k % 2 else "#6dbb5e", 7, 20+k)
d.rectangle((0, H+20, N, N), fill="#86cc5c")
g = np.asarray(im).astype(np.float32)/255
yy, xx = np.mgrid[0:N, 0:N].astype(np.float32)
deep = ((yy-H-20)/(N-H-20)).clip(0, 1)
lawn = (yy > H+20)
stripes = np.sin(np.sqrt(deep+.02)*40)*.5+.5
g = np.where(lawn[..., None], g*(1-.07*(stripes > .5)[..., None])+rgb("#fff2a0")*(.22*(1-deep))[..., None]*lawn[..., None], g)
mid = N*(.5+.10*np.sin(deep*2.6)*(1-deep))
half = N*(.03+.36*deep**1.15)
way = lawn & (np.abs(xx-mid) < half)
edge = lawn & (np.abs(xx-mid) < half*1.08+6)
g[edge] = rgb("#d9b778")
g[way] = rgb("#f7e3b4")
im = Image.fromarray((g.clip(0, 1)*255).astype(np.uint8))
d = ImageDraw.Draw(im)
for cx, base, s, seed in ((300, H+330, 1.25, 1), (1760, H+250, 1.05, 2), (1420, H+120, .55, 3), (690, H+110, .5, 4)):
    d.ellipse((cx-300*s, base-36*s, cx+360*s, base+46*s), fill="#5fa545")
    d.polygon([(cx-38*s, base), (cx+38*s, base), (cx+24*s, base-420*s), (cx-24*s, base-420*s)], fill="#8a5a34")
    d.polygon([(cx+6*s, base), (cx+38*s, base), (cx+24*s, base-420*s), (cx+4*s, base-420*s)], fill="#a8713f")
    for tone, dx, dy, w in (("#2f8a47", 0, 0, 1.), ("#46a950", 26, -40, .84), ("#78cc5b", 66, -96, .52)):
        blobs(cx+dx*s, base-(560-dy)*s, 560*s*w, 470*s*w, tone, 11, seed, .24, .34)
bx, by = 1290, H+330                                                                  # a bench. Somebody has time now
for k in range(3):
    d.rounded_rectangle((bx, by-150+k*44, bx+360, by-120+k*44), 8, fill="#b06a34")
d.rounded_rectangle((bx-14, by, bx+374, by+30), 8, fill="#c67c3e")
for x in (bx+30, bx+310):
    d.rectangle((x, by+30, x+20, by+118), fill="#3a3f46")
    d.rectangle((x, by-160, x+14, by+10), fill="#3a3f46")
g = np.asarray(im).astype(np.float32)/255
sun = np.exp(-(((xx-N*.80)/(N*.34))**2+((yy-N*.05)/(N*.34))**2))
haze = np.exp(-((yy-H)/(N*.10))**2)*.35
g = g+(1-g)*(.85*sun)[..., None]*rgb("#fff3c0")+(1-g)*haze[..., None]*rgb("#ffeab4")
g = (g*1.04+.02).clip(0, 1)
Image.fromarray((g*255).astype(np.uint8)).resize((512, 512), Image.LANCZOS).save(out/"NoticePark.png")

# The lines beside a hand -----------------------------------------------------------------------------------------------------------------
S = 1024
im = Image.new("L", (S, S), 0)
d = ImageDraw.Draw(im)
back = Image.new("L", (S, S), 0)
e = ImageDraw.Draw(back)
for k, (rad, spread) in enumerate(((330, .34), (500, .42), (670, .48))):
    for i in range(160):
        u = i/159*2-1
        a = -np.pi/4+u*spread
        w = (1-abs(u)**2.2)*30+5
        x, y = 190+rad*np.cos(a), S-190+rad*np.sin(a)
        d.ellipse((x-w, y-w, x+w, y+w), fill=255)
        e.ellipse((x-w-16, y-w-16, x+w+16, y+w+16), fill=255)
m, b = np.asarray(im).astype(np.float32)/255, np.asarray(back).astype(np.float32)/255
c = rgb("#1b1026")*(1-m[..., None])+rgb("#fff6e0")*m[..., None]
save(np.dstack([c, b]), out/"NoticeWave.png", (256, 256))

# Four drops of ink -------------------------------------------------------------------------------------------------------------------------
S = 512
yy, xx = np.mgrid[0:S, 0:S].astype(np.float32)
tiles = []
for i in range(4):
    x, y = (xx-S/2)/(S/2), (yy-S/2)/(S/2)
    q = np.random.default_rng(40+i)
    if i < 2:                                                                          # one that falls
        r = .30+.05*i
        top = -.78+.14*i
        u = ((y-top)/(.36-top)).clip(0, 1)
        k = np.maximum(r-np.hypot(x, y-.36), np.where((y > top) & (y < .40), r*.97*np.sin(u*np.pi/2)**2.1-np.abs(x), -1))
        hx, hy = -.10, .30
    else:                                                                              # and one that has burst
        a = np.arctan2(y, x)
        R = .34+sum(q.uniform(.02, .07)*np.sin(a*n+q.uniform(0, 6)) for n in (2, 3, 5, 7))
        k = R-np.hypot(x, y)
        for _ in range(7):
            b, far, s = q.uniform(0, 6.28), q.uniform(.55, .82), q.uniform(.04, .09)
            k = np.maximum(k, s-np.hypot(x-np.cos(b)*far, y-np.sin(b)*far))
        hx, hy = -.14, -.16
    c = np.broadcast_to(rgb("#5a1fd0"), (S, S, 3)).copy()
    c = c*(1-smooth(k, .09, .0)[..., None])+rgb("#34108a")*smooth(k, .09, .0)[..., None]
    low = smooth((x-hx)*.5+(y-hy), -.05, .35)*.0+smooth(k, .07, .16)*smooth(-(x+y), -.25, .25)
    c = c*(1-.6*low[..., None])+rgb("#8f5cff")*.6*low[..., None]
    g = smooth(np.hypot((x-hx)*1.0, (y-hy)*1.5), .085, .05)
    c = c*(1-g[..., None])+rgb("#efe4ff")*g[..., None]
    tiles.append(np.dstack([c, smooth(k, -.006, .008)]))
save(np.vstack([np.hstack(tiles[:2]), np.hstack(tiles[2:])]), out/"NoticeInk.png", (512, 512))

# The light on the floor ----------------------------------------------------------------------------------------------------------------------
x, y = (xx-S/2)/(S/2), (yy-S/2)/(S/2)
r, a = np.hypot(x, y), np.arctan2(y, x)
m = smooth(r, .93, .80)*(.72+.28*smooth(r, .2, .8))
c = np.broadcast_to(rgb("#d9c6ff"), (S, S, 3)).copy()
c = c*(1-smooth(r, .70, .84)[..., None])+rgb("#a980ff")*smooth(r, .70, .84)[..., None]
save(np.dstack([c, m*.8]), out/"NoticeSpot.png", (256, 256))

# The light behind the clock, with two curls of steam from the wet ink -----------------------------------------------------------------------
S = 1024
yy, xx = np.mgrid[0:S, 0:S].astype(np.float32)
x, y = (xx-S/2)/(S/2), (yy-S/2)/(S/2)
r = np.hypot(x, y)
R = .50                                                                                # where the rim of the clock lies
glow = np.exp(-np.maximum(r-R, 0)/.13)*(r > R)*.75+(r <= R)*(.50+.26*smooth(r, .10, R))
glow *= smooth(r, 1., .80)
c = rgb("#efe6ff")*(1-smooth(r, .30, R+.03)[..., None])+rgb("#9d6bff")*smooth(r, .30, R+.03)[..., None]
m = glow
curl = Image.new("L", (S, S), 0)
d = ImageDraw.Draw(curl)
for side, (sx, sy, tall, turn) in ((1, (.46, -.22, .70, 1.)), (-1, (-.48, .18, .62, .8)), (1, (.30, -.42, .46, .7))):
    for i in range(420):
        u = i/419
        a_ = u*2.1*np.pi*turn
        px = sx+side*(.10*np.sin(a_*1.1)+.20*u)
        py = sy-tall*u*.92
        if u > .62:                                                                    # the end rolls itself up
            k = (u-.62)/.38
            b = k*1.75*np.pi
            q = .15*(1-k*.72)
            ox, oy = sx+side*(.10*np.sin(.62*2.1*np.pi*turn*1.1)+.20*.62), sy-tall*.62*.92
            px, py = ox+side*(q*np.sin(b)), oy-.15+q*np.cos(b)
        w = (.052*np.sin(np.pi*min(1, u*1.12+.04))**.7+.006)*S/2
        X, Y = S/2+px*S/2, S/2+py*S/2
        d.ellipse((X-w, Y-w, X+w, Y+w), fill=255)
w = smooth(blur(curl, 7), .30, .62)*.62
lit = smooth(blur(curl, 7)-np.roll(blur(curl, 12), (6, 8), (0, 1)), .0, .25)
tone = rgb("#8a55f0")*(1-lit[..., None])+rgb("#d9c2ff")*lit[..., None]
c = c*(1-w[..., None])+tone*w[..., None]
m = np.maximum(m, w)
save(np.dstack([c, m]), out/"NoticeHalo.png", (512, 512))

# The cone of light under it, top to bottom --------------------------------------------------------------------------------------------------
x = (xx/S-.5)*2
v = yy/S
q = np.random.default_rng(9)
ray = sum(q.uniform(.3, 1)*np.cos(x*n+q.uniform(0, 6)) for n in (5, 9, 14, 23))
ray = (ray-ray.min())/(ray.max()-ray.min())
m = smooth(np.abs(x), 1., .55)*(.45+.55*ray)*((1-v)**.8*.85+.15)*smooth(v, 0, .05)
save(np.dstack([np.broadcast_to(rgb("#e2d2ff"), (S, S, 3)), m*.8]), out/"NoticeShaft.png", (256, 256))

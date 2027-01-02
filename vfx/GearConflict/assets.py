"""Pictures of Conflict of interest, see BRIEF.md.

ConflictBall is the ball as it is seen from any side: two arms, one of fire and one of ice, that wind round each other on a dark sphere.
ConflictThreads are only its brightest lines, for a layer that turns at another speed. ConflictRim is the edge where it eats the room, with
threads that got away. ConflictOrb is what gathers in a hand, without a colour of its own. ConflictTrack is the floor behind the ball,
ConflictArc a ring that stays in the air where it was."""
import pathlib
import runpy

import numpy as np

from flare.bake import output_dir

out = output_dir()
ink = runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1]/"GearStamp/ink.py"))
globals().update({k: v for k, v in ink.items() if not k.startswith("__")})
S = 1536
yy, xx = np.mgrid[0:S, 0:S].astype(np.float32)
x, y = (xx+.5-S/2)/(S/2), (yy+.5-S/2)/(S/2)
r, an = np.hypot(x, y), np.arctan2(y, x)
FIRE = [(0., "#1a0210"), (.25, "#7a1206"), (.5, "#ff5a0a"), (.75, "#ffb13c"), (1., "#fff6d8")]
ICE = [(0., "#060426"), (.25, "#1b1a9a"), (.5, "#1f78ff"), (.75, "#5fd2ff"), (1., "#eafcff")]
LILAC = [(0., "#0c0322"), (.3, "#4a12b0"), (.6, "#a03cff"), (.85, "#f0b0ff"), (1., "#ffffff")]


def ramp(v, table):
    v = np.clip(v, 0, 1)
    c = np.zeros((*v.shape, 3), np.float32)
    for (a_, p), (b_, q) in zip(table, table[1:]):
        k = np.clip((v-a_)/(b_-a_), 0, 1)
        c = np.where((v >= a_)[..., None], rgb(p)*(1-k[..., None])+rgb(q)*k[..., None], c)
    return c


def wrap(v):
    return np.angle(np.exp(1j*v))


BALL = .80                                                                                     # its edge in the picture
s = np.clip(r/BALL, 0, 1)
lat = np.arcsin(s)/(np.pi/2)                                                                   # on a sphere, lines crowd at the edge
turn = an+3.9*lat-1.5*lat**2


def arm(middle, seed, count, thin=1.):
    """Threads of one of the two arms. They lie close in the middle of the ball and fan out towards the edge."""
    q = np.random.default_rng(seed)
    v = np.zeros_like(r)
    for _ in range(count):
        off = q.normal(0, .60)
        w = q.uniform(.012, .065)*thin
        d = wrap(turn-middle-off*(.55+.45*lat)-.13*np.sin(lat*q.uniform(3, 7)+q.uniform(0, 6)))
        a_, b_ = q.uniform(-.05, .25), q.uniform(.75, 1.15)
        life = smooth(lat, a_, a_+.15)*(1-smooth(lat, b_, b_+.15))
        v += (np.exp(-(d/w)**2)+.35*np.exp(-np.maximum(d, 0)/(w*3))*(d > 0))*life*q.uniform(.3, 1)*np.exp(-(off/1.0)**2)
    return v


fire, ice = arm(0, 3, 84), arm(np.pi, 4, 84)
fire, ice = fire/np.percentile(fire, 99.4), ice/np.percentile(ice, 99.4)
body = lambda m: np.exp(-(wrap(turn-m)/.62)**2)
wf, wi = body(0), body(np.pi)
vf, vi = .06+.27*wf+.70*np.clip(fire, 0, 1.1)**.85, .06+.27*wi+.70*np.clip(ice, 0, 1.1)**.85
k = smooth(wf-wi, -.22, .22)[..., None]
c = ramp(vi*(.55+.45*wi), ICE)*(1-k)+ramp(vf*(.55+.45*wf), FIRE)*k
seam = np.exp(-((wf-wi)/.16)**2)*smooth(lat, .1, .5)                                           # where the two meet
c = c*(1-.30*seam[..., None])+rgb("#5a18c8")*.30*seam[..., None]
edge = smooth(lat, .70, 1.)[..., None]**2
c = c*(1-.75*edge)+ramp(.30+.45*np.clip(fire+ice, 0, 1), LILAC)*.75*edge
save(np.dstack([np.clip(c, 0, 1), 1-smooth(r, BALL-.012, BALL+.004)]), out/"ConflictBall.png", (768, 768))

f2, i2 = arm(.15, 13, 22, .5), arm(np.pi+.15, 14, 22, .5)
f2, i2 = np.clip(f2/np.percentile(f2, 99.3), 0, 1), np.clip(i2/np.percentile(i2, 99.3), 0, 1)
t = f2+i2+1e-4
c = (ramp(.5+.5*f2, FIRE)*f2[..., None]+ramp(.5+.5*i2, ICE)*i2[..., None])/t[..., None]
save(np.dstack([np.clip(c, 0, 1), np.clip(np.maximum(f2, i2), 0, 1)**1.1*(1-smooth(r, BALL-.06, BALL-.005))]), out/"ConflictThreads.png", (768, 768))

q = np.random.default_rng(8)
wob = sum(q.uniform(.2, 1)*np.sin(an*n_+q.uniform(0, 6)) for n_ in (2, 3, 5, 7, 11))/3
core = np.exp(-((r-BALL)/.011)**2)
glow = .75*np.exp(-np.maximum(r-BALL, 0)/np.clip(.045+.022*wob, .015, .09))*(r >= BALL)+.55*np.exp(-np.maximum(BALL-r, 0)/.055)*(r < BALL)
away = np.zeros_like(r)
hue = np.zeros_like(r)
for n_ in range(26):                                                                           # threads that got away, in flat curves round it
    at, long, lift = q.uniform(0, 2*np.pi), q.uniform(.5, 1.7), q.uniform(.03, .17)
    d = wrap(an-at)
    u = d/long
    path = BALL+.01+lift*(np.clip(1-u**2, 0, 1))**1.0
    w = q.uniform(.0035, .008)
    one = np.exp(-((r-path)/w)**2)*(np.abs(u) < 1)*np.clip(1-np.abs(u), 0, 1)**.5*q.uniform(.5, 1)
    hue = np.where(one > away, q.uniform(-1, 1), hue)
    away = np.maximum(away, one)
v = np.clip(core+glow, 0, 1)
c = ramp(.42+.58*np.clip(core+.55*glow, 0, 1), LILAC)
line = np.where((hue > .35)[..., None], rgb("#ff9a3c"), np.where((hue < -.35)[..., None], rgb("#59b8ff"), rgb("#d48cff")))
m = np.clip(np.maximum(v, away), 0, 1)
c = np.where((away > v)[..., None], line*.7+.3*rgb("#ffffff"), c)
save(np.dstack([np.clip(c, 0, 1), m*(1-smooth(r, .97, 1.))]), out/"ConflictRim.png", (768, 768))

# What gathers in a hand: a bright heart and threads that run into it
q = np.random.default_rng(5)
v = np.zeros_like(r)
lr = np.log(np.maximum(r, .03))
for _ in range(60):
    d = wrap(an+1.5*lr-q.uniform(0, 2*np.pi)+.15*np.sin(lr*4+q.uniform(0, 6)))
    b_ = q.uniform(.45, .95)
    v += np.exp(-(d/q.uniform(.03, .11))**2)*q.uniform(.3, 1)*(1-smooth(r, b_*.6, b_))
v = np.clip(v/np.percentile(v, 99), 0, 1)
heart = np.exp(-(r/.20)**2)+.6*np.exp(-(r/.38)**2)
m = np.clip(heart+.75*v*(1-smooth(r, .55, .97)), 0, 1)
g = np.clip(.62+.5*heart+.25*v, 0, 1)
save(np.dstack([np.repeat(g[..., None], 3, 2), m]), out/"ConflictOrb.png", (384, 384))

ring = np.exp(-((r-.86)/.012)**2)+.55*np.exp(-np.maximum(r-.86, 0)/.03)*(r >= .86)+.42*np.exp(-np.maximum(.86-r, 0)/.085)*(r < .86)
c = ramp(.45+.55*np.clip(ring, 0, 1)**1.4, LILAC)
save(np.dstack([c, np.clip(ring*(.8+.2*wob), 0, 1)*(1-smooth(r, .96, 1.))]), out/"ConflictArc.png", (512, 512))

# The floor behind it: u runs along the way and repeats, v across it
q = np.random.default_rng(6)
H, W = 512, 1024
v_, u_ = np.mgrid[0:H, 0:W].astype(np.float32)
u_, v_ = u_/W*2*np.pi, (v_+.5)/H*2-1
def wave(seed):
    w_ = np.random.default_rng(seed)
    return sum(w_.uniform(.3, 1)/n_*np.sin(u_*n_+w_.uniform(0, 6)) for n_ in (1, 2, 3, 5, 8, 13))
lip = .74+.030*np.where(v_ > 0, wave(1), wave(2))
a = np.abs(v_)
hot = np.exp(-((a-lip)/.022)**2)+.5*np.exp(-np.maximum(lip-a, 0)/.10)*(a < lip)+.35*np.exp(-np.maximum(a-lip, 0)/.05)*(a >= lip)
veins = np.zeros_like(a)
for _ in range(26):
    at, w, n_ = q.uniform(-.68, .68), q.uniform(.004, .014), q.integers(1, 4)
    d = v_-at-.05*np.sin(u_*n_+q.uniform(0, 6))
    veins += np.exp(-(d/w)**2)*q.uniform(.15, .6)*(.5+.5*np.sin(u_*q.integers(1, 3)+q.uniform(0, 6)))
dark = .72*(1-smooth(a, lip-.06, lip+.02))
v = np.clip(hot+.45*veins*(a < lip), 0, 1)
track = np.dstack([ramp(.05+.95*v, LILAC), np.clip(np.maximum(dark, v), 0, 1)*(1-smooth(a, .92, 1.))])
save(np.rot90(track).copy(), out/"ConflictTrack.png", (256, 512))                              # a Beam runs along the height of its picture

# Mist, two kinds: soft, without an outline, brighter on top. Its colour comes from the floor and the light of the ball
def field(px, py, seed, parts=5):
    w_, v_ = np.random.default_rng(seed), np.zeros_like(px)
    for o in range(parts):
        for _ in range(7):
            a_, f_ = w_.uniform(0, 2*np.pi), 2.1*1.9**o*w_.uniform(.75, 1.3)
            v_ += np.sin((px*np.cos(a_)+py*np.sin(a_))*f_+w_.uniform(0, 6))/1.75**o
    return v_/6
n = 640
yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)
X, Y = (xx+.5-n/2)/(n/2), (yy+.5-n/2)/(n/2)
for name, seed in (("ConflictMist", 21), ("ConflictMistB", 33)):
    wx, wy = field(X, Y, seed)*.30, field(X, Y, seed+1)*.30
    d = field(X*1.3+wx*1.5, Y*1.7+wy*1.5, seed+2)
    low = field(X*1.3+wx*1.5, Y*1.7+wy*1.5, seed+2, 3)
    up = field(X*1.3+wx*1.5, (Y+.12)*1.7+wy*1.5, seed+2, 3)
    m = np.clip(1-(np.hypot(X+wx*.55, (Y+wy*.55)*1.25)/.86)**2, 0, 1)**1.25*np.clip(.72+.55*d, 0, 1)
    m *= 1-smooth(np.hypot(X, Y), .78, .98)
    g = np.clip(.80+.55*(low-up)-.16*Y, .42, 1)
    save(np.dstack([np.repeat(g[..., None], 3, 2), np.clip(m*1.25, 0, 1)]), out/f"{name}.png", (320, 320))

# A splinter without a colour of its own, pointed at both ends
n = 256
yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)
x, y = (xx+.5-n/2)/(n/2), (yy+.5-n/2)/(n/2)
w = .08*np.clip(1-np.abs(x)/.96, 0, 1)**1.3+1e-4
m = np.clip(np.exp(-(y/w)**2)+.5*np.exp(-(y/(w*3.2))**2), 0, 1)*(np.abs(x) < .96)
save(np.dstack([np.repeat((.8+.2*np.exp(-(y/w)**2))[..., None], 3, 2), m]), out/"ConflictSpark.png", (128, 128))

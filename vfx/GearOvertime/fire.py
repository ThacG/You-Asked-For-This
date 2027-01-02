"""The fire of Overtime, used by assets.py. All of it is without a colour of its own: the Beam gives it one.

OverLockA, B and C are one lock of flame each, from its root (top of the picture, where a Beam begins) to its tips: slim tongues, every one with
its own bend, length and shade, a lit edge and a dark one. OverTrack is the burnt way behind, uneven strips with dark gaps, and repeats.
OverWisp is the smoke of a wick, which repeats too."""
import numpy as np


def smooth(x, lo, hi):
    t = np.clip((x-lo)/(hi-lo), 0, 1)
    return t*t*(3-2*t)


def lock(seed, count, W=512, H=1536):
    """Brightness and cover of one lock."""
    q = np.random.default_rng(seed)
    v, u = np.mgrid[0:H, 0:W].astype(np.float32)
    v, u = (v+.5)/H, (u+.5)/W*2-1
    shade, cover = np.full_like(v, .62), np.zeros_like(v)
    order = np.linspace(-1, 1, count)
    q.shuffle(order)
    for k, side in enumerate(order):                                  # the later ones lie on top: outside first, short and bright ones last
        late = k/(count-1)
        long = (1-.34*abs(side)**1.3)*q.uniform(.68, .98)*(1-.20*late)
        begin = q.uniform(0, .05) if k < count*.6 else q.uniform(.05, .34)
        t = np.clip((v-begin)/(long-begin), 0, 1)
        swing, turn = q.uniform(.07, .17), q.uniform(0, 6.3)
        root = side*.26
        line = root+(side*.60-root)*t**1.1+swing*np.sin(t*q.uniform(4.5, 7.5)+turn)*t**.9-swing*np.sin(turn)*t*(1-t)
        body = q.uniform(.115, .215)*(1-.30*late)
        wide = body*np.clip(t/.16+.10, 0, 1)**.7*np.clip(1-t, 0, 1)**1.05*(1+.22*np.sin(t*q.uniform(7, 12)+turn*2))*1.25+1e-5    # a belly low down, and a long thin tip
        x = (u-line)/wide
        on = (v >= begin)*(v <= long)
        a = (1-smooth(np.abs(x), .70, 1.06))*on*smooth(v, begin-.001, begin+.015+.06*late)
        s = .50+.20*late+.20*np.clip(-x*np.sign(side+.01), -1, 1)+.20*np.exp(-(x/.34)**2)   # lit towards the middle of the lock, and a soft ridge
        s = s*(1-.22*t)+.10*(1-t)**3
        shade = shade*(1-a)+s*a
        cover = np.maximum(cover, a)
    glow = np.exp(-(u/(.20+.22*v))**2)*(1-smooth(v, .30, .74))*.40                          # thin haze between the tongues near the root
    a = np.maximum(cover, glow)
    shade = np.where(cover > .02, shade, .62)
    edge = 1-smooth(np.abs(u), .88, .99)
    return np.clip(shade, .12, 1), a*edge*smooth(v, 0, .03)


def track(W=512, H=1024):
    """Strips that run along the height. Everything is made of whole waves, so it repeats."""
    q = np.random.default_rng(4)
    v, u = np.mgrid[0:H, 0:W].astype(np.float32)
    v, u = (v+.5)/H*2*np.pi, (u+.5)/W*2-1
    shade, cover = np.full_like(v, .62), np.zeros_like(v)
    for side in np.linspace(-.80, .80, 15):
        side += q.uniform(-.04, .04)
        line = side+.035*np.sin(v*q.integers(1, 4)+q.uniform(0, 6))+.018*np.sin(v*q.integers(4, 8)+q.uniform(0, 6))
        beat = .5+.5*np.sin(v*q.integers(1, 4)+q.uniform(0, 6))
        life = smooth(beat+.25*np.sin(v*q.integers(5, 9)+q.uniform(0, 6)), q.uniform(.02, .42), .75)
        x = (u-line)/(q.uniform(.030, .085)*life+1e-4)
        a = (1-smooth(np.abs(x), .55, 1.05))*smooth(life, .02, .4)
        s = .55+.28*np.exp(-(x/.45)**2)+.14*x
        shade = np.where(a > cover, s, shade)
        cover = np.maximum(cover, a)
    haze = .30*np.exp(-(u/.50)**2)*(.75+.25*np.sin(v*3+u*4))
    return np.clip(np.where(cover > .03, shade, .45), .1, 1), np.maximum(cover, haze)*(1-smooth(np.abs(u), .84, .98))


def wisp(W=256, H=1024):
    """Two threads of smoke that wind round each other."""
    v, u = np.mgrid[0:H, 0:W].astype(np.float32)
    v, u = (v+.5)/H*2*np.pi, (u+.5)/W*2-1
    shade, cover = np.full_like(v, .62), np.zeros_like(v)
    for turn, size, dim in ((0, .44, 1.), (2.3, .36, .8), (4.1, .52, .5)):
        line = size*np.sin(v+turn)+.12*np.sin(v*3+turn*2)
        wide = .085+.055*np.sin(v*2+turn)
        x = (u-line)/wide
        a = np.exp(-x*x*.8)*dim*(.72+.28*np.sin(v*2+turn*3))
        veil = .34*np.exp(-np.abs(x)/3.2)*dim
        shade = shade*(1-a)+(.80+.16*np.clip(x, -1, 1))*a
        cover = 1-(1-cover)*(1-np.clip(np.maximum(a, veil), 0, 1))
    return np.clip(shade, .6, 1), cover*(1-smooth(np.abs(u), .80, .98))

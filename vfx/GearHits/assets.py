"""Pictures of the Hundred-hit shift. Run `flare bake vfx/GearHits`.

HitsPath is the stroke on the floor that shows which way somebody went: wet ink, its length down the picture, above and below fit together, with
dry hairs at its sides and a thin violet rim. HitsSplat is what one of the large strokes leaves on the floor."""
import math
import pathlib
import runpy

import numpy as np
from PIL import Image

from flare.bake import output_dir

out = output_dir()
ink = runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1]/"GearStamp/ink.py"))
globals().update({k: v for k, v in ink.items() if not k.startswith("__")})


def grain(h, w, sy, sx, seed, round_=False):
    """Soft noise. round_: it goes on at the lower edge where it began at the upper one."""
    small = np.random.default_rng(seed).random((sy, sx)).astype(np.float32)
    if round_:
        small = np.vstack([small]*3)
        return np.asarray(Image.fromarray(small).resize((w, h*3), Image.BICUBIC))[h:2*h]
    return np.asarray(Image.fromarray(small).resize((w, h), Image.BICUBIC))


def mixed(c, tone, k):
    return c*(1-k[..., None])+rgb(tone)*k[..., None]


# The way, 512 wide
w, h = 512, 1024
yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
t = yy/h*2*math.pi
x = (xx-w/2+14*np.sin(t)+6*np.sin(3*t+1))/(w/2)
hair = grain(h, w, 5, 120, 11, True)                                                # long hairs of the brush
body = .60-np.abs(x)+(grain(h, w, 9, 3, 12, True)-.5)*.10
dry = .93-np.abs(x)+(hair-.5)*1.5-.30*smooth(np.abs(x), .55, .9)
alpha = np.maximum(smooth(body, -.02, .03), smooth(dry, .42, .50)*smooth(np.abs(x), .96, .80))
alpha = alpha*(1-smooth(hair, .74, .84)*smooth(np.abs(x), .28, .45)*.9)               # gaps between them
c = np.broadcast_to(rgb("#14121b"), (h, w, 3)).copy()
c = mixed(c, "#3b2a63", smooth(hair, .50, .80)*.55)
c = mixed(c, "#8f83b8", smooth(grain(h, w, 7, 46, 13, True), .70, .86)*smooth(np.abs(x-.18), .30, .05)*.8)       # the light of the room in it
rim = np.exp(-((x+.585)/.022)**2)
c = mixed(c, "#a878ff", np.minimum(1, rim))
alpha = np.maximum(alpha, rim*.9)
save(np.dstack([c, np.clip(alpha, 0, 1)]), out/"HitsPath.png", (256, 512))

# The splat
n = 1024
rng = np.random.default_rng(29)
yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)
dx, dy = (xx-n/2)/(n/2), (yy-n/2)/(n/2)
r, a_ = np.hypot(dx, dy), np.arctan2(dy, dx)
edge = .44+.035*np.sin(3*a_+1)+.022*np.sin(7*a_+2)+.012*np.sin(13*a_)
field = edge-r
for k in range(19):                                                                 # arms that end in a drop, and drops that flew on
    turn, far, fat = rng.uniform(0, 2*math.pi), rng.uniform(.52, .88)**1.1, rng.uniform(.008, .026)
    cx, cy = math.cos(turn), math.sin(turn)
    along, off = dx*cx+dy*cy, np.abs(-dx*cy+dy*cx)
    u = np.clip(along/far, 0, 1)
    arm = fat*(1.5-1.25*u)+.05*np.exp(-((along-.38)/.10)**2)-off
    arm = np.where((along > .2) & (along < far), arm, -1)
    field = np.maximum(field, arm)
    field = np.maximum(field, fat*1.05-np.hypot((along-far)*.45, off))
    if k % 2:
        field = np.maximum(field, fat*rng.uniform(.5, 1.0)-np.hypot(along-far-rng.uniform(.06, .13), off+rng.uniform(-.01, .01)))
alpha = smooth(field, -.004, .004)
c = np.broadcast_to(rgb("#14121b"), (n, n, 3)).copy()
c = mixed(c, "#4b3a78", smooth(field, .035, .008)*smooth(dx+dy, .2, -.5)*.9)          # a raised rim that catches the light
streak = np.exp(-((np.hypot(dx+.02, dy+.02)-.33-.02*np.sin(a_*6))/.014)**2)*smooth(np.cos(a_+2.35), .80, .93)
c = mixed(c, "#b9a8e6", np.minimum(1, streak)*.85)
save(np.dstack([c, alpha]), out/"HitsSplat.png", (512, 512))

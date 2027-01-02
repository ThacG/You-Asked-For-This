"""The pictures of the staff entrance. Run `flare bake vfx/GearStaff`.

StaffHome and StaffHall are what somebody sees through the two doors: home.jpg and hall.jpg, two captures of our own game with a view of 90
degrees, in warm and in cold light. StaffLight is the light that falls out of an open door, seen from above, the door at its upper edge."""
import pathlib
import runpy

import numpy as np
from PIL import Image, ImageFilter

from flare.bake import output_dir

here, out = pathlib.Path(__file__).resolve().parent, output_dir()
globals().update({k: v for k, v in runpy.run_path(str(here.parents[0]/"GearStamp/ink.py")).items() if not k.startswith("__")})


def view(name, size, soft=0.):
    im = Image.open(here/name).convert("RGB").resize((size, size), Image.LANCZOS)
    im = im.filter(ImageFilter.GaussianBlur(soft) if soft else ImageFilter.UnsharpMask(2.2, 90, 2))
    y, x = np.mgrid[0:size, 0:size].astype(np.float32)/size-.5
    return np.asarray(im, np.float32)/255, x, y


c, x, y = view("home.jpg", 1024)
sign = (1-smooth(y, -.415, -.39))[..., None]                 # above its door stands the name of one capsule, and there are many
c = c*(1-sign)+rgb("#14161c")*sign
c = np.clip(c, 0, 1)**.72                                    # brighter, and warm from the room inside outwards
room = np.exp(-((x/.20)**4+((y-.0)/.24)**4))[..., None]
far = np.exp(-(x**2+(y-.02)**2)/.12)[..., None]
grey = c.mean(2, keepdims=True)
c = grey+(c-grey)*1.15
warm = c*rgb("#ffe2ae")*1.28+rgb("#ffb54a")*.13
c = c*(1-room*.85)+warm*room*.85
c = c*(1-far*.35)+(c*rgb("#ffd9a0")*1.15+rgb("#ff9a3a")*.05)*far*.35
c *= (1-.55*smooth(np.hypot(x, y), .34, .68))[..., None]
save(np.dstack([np.clip(c, 0, 1), np.ones_like(x)]), out/"StaffHome.png", (1024, 1024))

c, x, y = view("hall.jpg", 512, 1.1)
grey = c.mean(2, keepdims=True)
c = (grey*.75+c*.25)*rgb("#6f9de0")*1.15+rgb("#0a1330")*.55
c *= (1-.6*smooth(np.hypot(x, y+.02), .22, .62))[..., None]
save(np.dstack([np.clip(c, 0, 1), np.ones_like(x)]), out/"StaffHall.png", (512, 512))

H, W = 1024, 1024                                            # 20 studs wide and 20 long
v, u = np.mgrid[0:H, 0:W].astype(np.float32)
v, u = v/H, (u/W-.5)*20
half = 2.15+v*20*.27
edge = .05+v*.9
light = (1-smooth(np.abs(u), half-edge, half+edge*.6))*(1-v)**1.25
light *= smooth(v, .0, .012)
ray = .5+.5*np.sin(u/half*17+3*np.sin(u/half*5))             # not every pane of light is equally clean
light *= .88+.12*ray
c = rgb("#ffab45")*(1-(1-v)[..., None]**2)+rgb("#ffdc92")*(1-v)[..., None]**2
save(np.dstack([c, np.clip(light, 0, 1)*.85]), out/"StaffLight.png", (512, 512))

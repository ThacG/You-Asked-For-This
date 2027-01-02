"""The one picture of the lift. Run `flare bake vfx/GearLift`.

LiftLight is what the lamp in the cabin throws on the floor: the crossing bars of its gates, drawn by following every ray from the lamp through
the lattice, so that the diamonds get longer and softer the farther away they land. Seen from above, the cabin in the middle, 44 studs wide."""
import pathlib
import runpy

import numpy as np

from flare.bake import output_dir

out = output_dir()
globals().update({k: v for k, v in runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1]/"GearStamp/ink.py")).items() if not k.startswith("__")})

N, WIDE, LAMP = 2048, 44., 6.3
GATE, SIDE = 3.0, 3.3                                       # how far the lattice is from the lamp, in front and at the side
y, x = np.mgrid[0:N, 0:N].astype(np.float32)
x, y = (x/N-.5)*WIDE, (y/N-.5)*WIDE
light = np.zeros((N, N), np.float32)
for along, across, far, low, high, half, dx, dz in ((np.abs(y), x, GATE, .5, 5.5, 2.55, 1.0, 1.75), (np.abs(x), y, SIDE, 2.9, 6.1, 2.3, .78, 1.24)):
    d = np.maximum(along, far*1.02)
    u, v = across*far/d, LAMP*(1-far/d)                     # where the ray went through the lattice
    soft = .035+.011*d/far                                  # the lamp is a globe, so far away the edges get soft
    def bar(k):
        f = np.abs((k+.5) % 1-.5)
        return 1-smooth(f, .085-soft/2, .085+soft/2)
    open_ = (1-bar(u/dx+v/dz))*(1-bar(u/dx-v/dz))
    frame = smooth(v, low-soft, low+soft)*(1-smooth(v, high-soft, high+soft))*(1-smooth(np.abs(u), half-soft, half+soft))
    shine = open_*frame*(along > far)*np.clip(1.25-d/19., 0, 1)**1.1
    light = np.maximum(light, shine)
r = np.hypot(x, y)
light *= 1-smooth(r, 15., 21.5)
warm = np.clip(1-r/20, 0, 1)[..., None]
c = rgb("#ff9a3a")*(1-warm)+rgb("#ffe0a0")*warm
save(np.dstack([c, np.clip(light*.95, 0, 1)]), out/"LiftLight.png", (1024, 1024))

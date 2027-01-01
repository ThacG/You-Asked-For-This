"""Pictures of the hungry plant. HugePollen one warm speck with a soft ring, which means that it is in a good mood. HugePetal a petal that turns
over as it falls, two by two pictures that repeat, in greys so that the game makes it violet. Leaves, lines, clouds and earth it borrows from
HugeHouse, HugeCyclops and HugeWorm. Run `flare bake vfx/HugePlant`."""
import math
import pathlib
import runpy

import numpy as np
from PIL import ImageDraw

from flare.bake import output_dir

out = output_dir()
globals().update({k: v for k, v in runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1]/"GearStamp/ink.py")).items() if not k.startswith("__")})
LINE = "#2a2029"
n = 1024

# A speck of pollen: a fat round ball and two flat bands of light round it --------------------------------------------------------
yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)
far, turn = np.hypot(xx-n/2, yy-n/2)/(n/2), np.arctan2(yy-n/2, xx-n/2)
edge = .008*np.sin(turn*5+1)
halo = .34*smooth(far+edge, .74, .69)+.16*smooth(far+edge, .97, .91)
speck = np.dstack([np.broadcast_to(rgb("#ffd04a"), (n, n, 3)), halo])
ball = blank(n, n)
d = ImageDraw.Draw(ball)
d.ellipse([n/2-205, n/2-205, n/2+205, n/2+205], fill=255)
save(over(speck, toon(round_off(ball, 8), line=20, soft=60, dark="#eda02c", mid="#ffc93f", light="#ffe680", gleam="#fffbe0", out="#8a4f16")), out/"HugePollen.png", (128, 128))

# A petal. Broad, on its side, from behind, on its other side ------------------------------------------------------------------------------------------
cells = []
for wide, lean, back in ((1.0, -.35, False), (.42, .1, False), (.9, .5, True), (.34, -.1, True)):
    im, strokes = blank(n, n), blank(n, n)
    d, s = ImageDraw.Draw(im), ImageDraw.Draw(strokes)

    def put(x, y):
        x = x*wide+(1-wide)*130*math.sin((y+380)/760*math.pi)               # what is on its side is bent like a spoon
        return n/2+x*math.cos(lean)-y*math.sin(lean), n/2+x*math.sin(lean)+y*math.cos(lean)
    for t in np.linspace(0, 1, 90):                                        # thin where it grew, broad and round at its end
        r = 30+235*math.sin((.04+.93*t**1.35)*math.pi)**.85
        for side in np.linspace(-1, 1, 9):
            x, y = put(side*r*.62, 360-620*t)
            k = max(16, r*.38*(.35+.65*wide))
            d.ellipse([x-k, y-k, x+k, y+k], fill=255)
    for side in (-.55, 0, .55):
        s.line([put(side*(60+150*t), 300-500*t) for t in np.linspace(0, 1-.18*abs(side), 30)], fill=150, width=17, joint="curve")
    tone = dict(dark="#7f7781", mid="#b6adb8", light="#d9d2da", gleam="#d9d2da") if back else dict(dark="#a79dab", mid="#e6dfe8", light="#ffffff", gleam="#ffffff")
    cells.append(toon(round_off(im, 9), line=28, soft=46, out=LINE, strokes=strokes, **tone))
save(np.vstack([np.hstack(cells[:2]), np.hstack(cells[2:])]), out/"HugePetal.png", (512, 512))

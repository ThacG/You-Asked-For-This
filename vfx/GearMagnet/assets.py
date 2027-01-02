"""Pictures of the company magnet. Run `flare bake vfx/GearMagnet`.

MagnetField is the school experiment from above: thousands of iron filings on the floor that lie along the lines between two poles, which are
left and right of the middle. Close to the poles they are thickest and lit red."""
import math
import pathlib
import runpy

import numpy as np
from PIL import Image, ImageDraw

from flare.bake import output_dir

out = output_dir()
ink = runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1]/"GearStamp/ink.py"))
globals().update({k: v for k, v in ink.items() if not k.startswith("__")})
q = np.random.default_rng(31)


def field(p, pole):
    a, b = p-np.array([pole, 0.]), p+np.array([pole, 0.])
    f = a/(a@a+.01)-b/(b@b+.01)
    return f/(np.hypot(*f)+1e-9)


# The floor. One unit is 1, the picture shows -16 to 16
n = 2048
img = Image.new("RGBA", (n, n), (20, 19, 25, 0))
pen = ImageDraw.Draw(img)
at = lambda p: (n/2+p[0]*n/33, n/2+p[1]*n/33)
tones = [(22, 21, 27), (22, 21, 27), (38, 38, 46), (62, 64, 74), (150, 156, 168)]
for line in range(150):                                                             # along lines, so that furrows and bare floor take turns
    angle = (line+q.uniform(-.25, .25))/150*2*math.pi
    for side in (-1, 1):
        p = np.array([side*2.45, 0.])+.75*np.array([math.cos(angle), math.sin(angle)])
        for _ in range(420):
            d = field(p, 2.45)*side
            p = p+d*.16
            far = np.hypot(*p)
            if far > 16.4 or np.hypot(p[0]+side*2.45, p[1]) < .7:
                break
            thin = max(0., 1-max(0., far-5)/11.2)
            for _ in range(2):
                if q.random() > .25+.75*thin:
                    continue
                e = p+q.normal(0, .07+.011*far, 2)
                turn = math.atan2(d[1], d[0])+q.normal(0, .2)
                long = q.uniform(.16, .42)
                v = np.array([math.cos(turn), math.sin(turn)])*long
                near = min(np.hypot(e[0]-2.45, e[1]), np.hypot(e[0]+2.45, e[1]))
                tone = (226, 76, 30) if q.random() < .55*math.exp(-near/2.2)+.05 else tones[q.integers(len(tones))]
                pen.line([at(e-v), at(e+v)], fill=(*tone, 255), width=int(q.integers(3, 7)))
img = img.resize((1024, 1024), Image.LANCZOS)
x = np.asarray(img).astype(np.float32)/255
x[..., :3] = np.where(x[..., 3:] > .02, x[..., :3], np.array([22, 21, 27])/255)
save(x, out/"MagnetField.png", (1024, 1024))

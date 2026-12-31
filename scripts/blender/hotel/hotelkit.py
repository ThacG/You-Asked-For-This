"""Shared pieces of the hotel. Studs, Z up, front -Y."""
from town import *  # noqa: F403
import kit
import tones
import paints  # noqa: F401

kit.FAMILIES += tuple(k for k in ("brass", "enamel", "marble", "walnut", "velvet") if k not in kit.FAMILIES)

WAL, WALD, WALL = "hwal:walnut", "hwalD:walnut", "hwalL:walnut"
BRASS, BRASSD, BRASSL = "hbrass:brass", "hbrassD:brass", "hbrassL:brass"
TEAL, TEALD, TEALL = "hteal:enamel", "htealD:enamel", "htealL:enamel"
RED, REDD = "hred:velvet", "hredD:velvet"
MARB, MARBD, MARBP = "hmarble:marble", "hmarbleD:marble", "hmarbleP:marble"
CREAM, LINEN, SAND = "hcream:cloth", "hlinen:cloth", "hsand:cloth"
BLACK, IVORY = "hblack:ceramic", "hivory:ceramic"
SILVER, CRYSTAL = "hsilver:shiny", "hcrystal:shiny"
MARBL, MARBDK = MARB, MARBD
GLOW, FIRE = "g_warm", "g_fire"
SOFT = "g_yellow"      # a darker neon, for wide lit cloth


def B(c, size, m, b=.08, rot=(0, 0, 0)):
    box(c, size, m, b, rot, seg=1)


def span(x0, x1, y0, y1, z0, z1, m, b=.08):
    """A box given by its two ends."""
    box(((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), (x1 - x0, y1 - y0, z1 - z0), m, b, seg=1)


def face(pts, m, angle=30):
    bm = bmesh.new()
    bm.faces.new([bm.verts.new(p) for p in pts])
    emit(bm, m, angle, flat=True)


def xz(pts, y, h, m, b=.06):
    """An outline (x, z) that stands upright, its back at y and h thick towards the front."""
    plate(pts, h, m, (0, y, 0), (90, 0, 0), b, 1)


def frame(x, z, w, h, y, m=BRASS, t=.14, d=.14):
    """A moulding around a panel on a wall that shows towards -y."""
    for s in (-1, 1):
        B((x + s * (w / 2 - t / 2), y - d / 2, z), (t, d, h), m, 0)
        B((x, y - d / 2, z + s * (h / 2 - t / 2)), (w - 2 * t, d, t), m, 0)


def arched(w, z0, zs, rise, n=8):
    """Outline (x, z) with straight sides and an arched top."""
    return [(-w / 2, z0), (w / 2, z0)] + [(w / 2 * cos(pi * i / n), zs + rise * sin(pi * i / n)) for i in range(n + 1)]


def ball_(p, r, m, sub=1):
    ico(p, r, m, sub, angle=80)


def rod(a, b, r, m=BRASS, n=6):
    sweep([a, b], r, m, n)


def turned(x, y, z0, z1, r, m=WAL, n=8):
    """A turned leg or baluster."""
    h = z1 - z0
    lathe([(0, z0), (r * .6, z0), (r, z0 + h * .22), (r * .45, z0 + h * .48), (r * .7, z0 + h * .8), (r, z0 + h * .9), (r, z1), (0, z1)], m, (x, y, 0), n=n, angle=50)

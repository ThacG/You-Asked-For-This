"""What is painted by hand over the baked surface of small things: chipped lacquer, light on metal and on glaze, paper that got old.

The game only shows the colour picture, so gloss has to be in it. Places are in the space of the model, x right, y back, z up.
A painter gets a dictionary: c colour (changed in place), p place, n normal, edge 0 to 1, key and kind of the surface."""
import sys
from pathlib import Path
import numpy as np

HERE = Path(__file__).resolve().parent
for folder in ('city', 'gear'):
    if str(HERE.parent / folder) not in sys.path:
        sys.path.append(str(HERE.parent / folder))
from gearpaint import fbm, mix, noise, rgb, sheen, spot, step  # noqa: E402,F401


def over(model, out, y, x, painter, surface, wide=.2):
    """Goes over every pixel of a baked model with painter. wide: how far a worn edge reaches."""
    px, py, ids, w = surface.pixels(model)
    keen, high = surface.edges(model)
    turn = np.where(keen > 0, keen * 34 + 14, 0)
    keen = np.clip((turn - 24) / 20, 0, 1).astype('f')                     # not the sides between the facets of something round
    centre = np.array(model.meta['parts']['Body']['centre'])
    full = lambda v: np.column_stack([v[:, 0], -v[:, 2], v[:, 1]])
    labels = np.array([a for a, _ in model.labels])[ids]
    kinds = np.array([b for _, b in model.labels])[ids]
    for key, kind in sorted(set(zip(labels, kinds))):
        pick = np.flatnonzero((labels == key) & (kinds == kind))
        for begin in range(0, len(pick), 200000):
            i = pick[begin:begin + 200000]
            tri = ids[i]
            put = lambda a: np.einsum('ij,ijk->ik', w[i], a[tri].astype('f'))
            n = put(model.normals)
            d = {'c': out[y[i], x[i], :3].astype('f'), 'p': full(put(model.points) + centre).astype('f'), 'key': key, 'kind': kind,
                 'n': full(n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-6)).astype('f'),
                 'edge': (keen[tri] * np.clip(1 - w[i] * high[tri] / wide, 0, 1)).max(1)}
            painter(d)
            out[y[i], x[i], :3] = d['c'].round().clip(0, 255).astype('uint8')
    return y, x


def chips(d, chip, under, much=1., k=1., rims=(), reach=.16, place=.42):
    """Paint that came off along edges and along rims. rims: arrays with the distance to a rim, in the units of the model."""
    c, p = d['c'], d['p'] * k
    rough = fbm(p * 2.1, 33, 4)
    stay = step(place, place + .2, fbm(p * .55, 34, 2))
    e = d['edge'] * (.55 + .45 * stay)
    for r in rims:
        e = np.maximum(e, np.clip(1 - np.abs(r) / reach, 0, 1) * (.55 + .45 * stay))
    e = e + (rough - .6) * 1.35
    mix(c, under, step(.24, .46, e) * .75 * much)
    mix(c, chip, step(.46, .62, e) * .95 * much)
    line = np.abs(noise(np.column_stack([p[:, 0] * .8 + p[:, 2] * .5, p[:, 1] * .7, p[:, 2] * 3.2]), 37) - .5)
    mix(c, chip, step(.01, .002, line) * step(.6, .75, noise(p * .6, 39)) * .4 * much)


def old(d, dark, much=.35, k=1.):
    """Uneven colour, and dirt in slow clouds."""
    c, p = d['c'], d['p'] * k
    c *= (.86 + .28 * fbm(p * .9, 31))[:, None]
    mix(c, dark, step(.5, .78, fbm(p * .55, 35, 3)) * much)


def shine(d, tone, much=.4, lit=.7, k=1., sharp=42):
    """Light from above all around, and a window in front and behind."""
    c, p, n = d['c'], d['p'], d['n']
    sheen(c, p, n, tone, much, k)
    spots = spot(n, (-.5, -.62, .62), sharp) + .8 * spot(n, (.55, .6, .6), sharp)
    mix(c, 'FFF6EA', spots * (.6 + .4 * step(.35, .6, fbm(p * k * 1.1, 19, 2))) * lit)


def metal(d, light='D8CEC3', deep='443D3A', k=1., bright=.6, top='FFFCF2'):
    """Bands of light that follow the way a side looks, a darker floor, light edges, dark spots."""
    c, p, n = d['c'], d['p'] * k, d['n']
    c *= (.84 + .3 * fbm(p * 1.4, 21))[:, None]
    way = n @ np.array([-.42, -.62, .66], 'f') + (noise(p * .5, 43) - .5) * .2
    back = n @ np.array([.55, .7, .45], 'f')
    mix(c, deep, step(.1, -.7, way) * .6)
    mix(c, deep, np.exp(-((way - .3) / .14) ** 2) * .4 + step(.62, .8, fbm(p * 2.2, 23, 3)) * .45)
    mix(c, light, np.exp(-((way - .66) / .17) ** 2) * bright + np.exp(-((back - .7) / .18) ** 2) * bright * .8)
    mix(c, light, step(.15, 1, d['edge']) * (.4 + .5 * fbm(p * 1.2, 25, 3)))
    mix(c, top, step(.86, .98, way) * .8 + step(.9, .99, back) * .6)


def paper(d, stain='A9783F', k=1., rims=()):
    c, p = d['c'], d['p'] * k
    c *= (.9 + .18 * fbm(p * 1.3, 61))[:, None]
    mix(c, stain, step(.52, .78, fbm(p * .8, 63)) * .42)
    e = d['edge'] * .7
    for r in rims:
        e = np.maximum(e, np.clip(1 - np.abs(r) / .22, 0, 1))
    mix(c, '8A5A2C', step(.5, .95, e + (fbm(p * 2, 65) - .55) * .9) * .6)


def line(x, y, a, b):
    """Distance from a place to the line between a and b."""
    a, b = np.array(a, 'f'), np.array(b, 'f')
    v = b - a
    t = np.clip(((x - a[0]) * v[0] + (y - a[1]) * v[1]) / max(v @ v, 1e-9), 0, 1)
    return np.hypot(x - a[0] - t * v[0], y - a[1] - t * v[1])


def lines(x, y, pts):
    return np.min([line(x, y, a, b) for a, b in zip(pts, pts[1:])], 0)


def red_pen(d):
    """ToolPen, four times as large as in the game. The axis runs along y, .86 above the ground, and the tip is at the far end."""
    c, p, n, key = d['c'], d['p'], d['n'], d['key']
    x, y, z = p[:, 0], p[:, 1], p[:, 2] - .86
    a = np.degrees(np.arctan2(x, z))                                               # 0 is the upper side
    band = lambda at, wide: np.exp(-(((a - at + 180) % 360 - 180) / wide) ** 2)
    if key == 'vredP':
        old(d, '5A0C0A', .5, 1.3)
        streak = fbm(np.column_stack([np.sin(np.radians(a)) * 5, np.cos(np.radians(a)) * 5, y * .5]), 47, 3)
        mix(c, '6E100C', step(.5, .8, streak) * .35)
        rims = [y + 1.62, y + 3.02, y - .76, y + .8, y + 1.38]
        chips(d, 'E2BC92', '4E0D0A', 1., 3.2, rims, .2, .4)
        gloss = (band(-52, 9) + .8 * band(-30, 4) + .9 * band(58, 9)) * step(.35, .62, fbm(np.column_stack([x, y * .7, z]), 49, 2) + .12)
        mix(c, 'FFB0A0', gloss * .72 * (np.abs(n[:, 1]) < .5))
    elif key == 'vcream':
        paper(d, 'B98A4E', 1.3, [y + .8, y - .305])
        for at in (-56, 124):                                                       # the seal of the company: a paper clip in a ring
            u, v = np.radians((a - at + 180) % 360 - 180) * .76, y + .25
            ring = np.abs(np.hypot(u, v) - .42)
            q, s = np.cos(.5), np.sin(.5)
            u, v = (u * q - v * s) * (1 if at < 0 else -1), (u * s + v * q)
            clip = lines(u, v, [(-.13, -.12), (-.13, .2), (-.06, .27), (.06, .27), (.13, .2), (.13, -.2), (.06, -.28), (-.02, -.28), (-.05, -.2), (-.05, .1), (0, .15), (.05, .1), (.05, -.14)])
            inked = np.maximum(step(.055, .035, ring), step(.036, .02, clip)) * (np.abs(u) < 1)
            mix(c, 'A01A1C', inked * (.7 + .3 * step(.3, .55, fbm(p * 5, 67))))
        mix(c, 'FFFFFF', (band(-46, 10) + band(58, 10)) * .12)
    elif key == 'vgunm':
        c *= .72
        metal(d, 'D6CABD', '2E2825', 2.2, .7)
    elif key == 'viron':
        r = np.hypot(x, z)
        c[:] = rgb('35302E') * (.8 + .4 * fbm(p * 2, 51))[:, None]
        mix(c, '171416', np.clip(-n[:, 2], 0, 1) * .5)
        side = np.abs(n[:, 1])
        rib = np.exp(-((side - .45) / .2) ** 2)
        mix(c, 'A98662', step(.5, .8, rib * .7 + (fbm(p * 3, 53, 3) - .5) * 1.4) * .55)
        mix(c, '8C8179', (band(-48, 13) + .8 * band(55, 13)) * .6 * (side < .8))
        mix(c, '0F0D0E', step(.1, .0, r - .3) * .5)
    elif key == 'vblood':
        c[:] = rgb('C0120F')
        mix(c, '6E0506', step(.2, -.7, n[:, 2]) * .7)
        mix(c, 'F0392C', np.exp(-((n[:, 2] - .5) / .25) ** 2) * .5)
        wave = np.abs(fbm(p * np.array([2.2, 1.4, 1.4]), 71, 2) - .52)
        mix(c, 'F4604E', step(.1, .01, wave) * step(.25, .6, n[:, 2]) * step(.42, .6, fbm(p * 2.3, 75, 2)) * .9)
        mix(c, 'FFD2C8', step(.016, .003, wave) * step(.25, .6, n[:, 2]) * step(.5, .62, fbm(p * 2.3, 75, 2)))
        mix(c, 'FFF4EE', (spot(n, (-.75, -.1, .5), 26) + spot(n, (.75, .1, .5), 26) + spot(n, (-.9, .2, .1), 60)) * .8)
    elif key == 'vcrimson':
        c *= (.75 + .5 * fbm(p * 4, 73))[:, None]

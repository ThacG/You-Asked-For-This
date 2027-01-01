"""The brush of each decoration. Places are those of the large model: x right, y back, z up. See brush.py for what a painter gets."""
from functools import lru_cache
import numpy as np
import plant
from brush import chips, fbm, line, lines, metal, mix, noise, old, paper, rgb, shine, spot, step

CHIP, UNDER = 'E3BC8C', '6A3E1E'


def shape(x, y, pts):
    """Distance to the outline of a figure, below 0 inside."""
    pts = [tuple(p) for p in pts]
    inside = np.zeros(len(x), bool)
    for (x0, y0), (x1, y1) in zip(pts, pts[1:] + pts[:1]):
        if y0 != y1:
            inside ^= ((y0 > y) != (y1 > y)) & (x < (x1 - x0) * (y - y0) / (y1 - y0) + x0)
    d = lines(x, y, pts + pts[:1])
    return np.where(inside, -d, d)


def gold(d):
    metal(d, 'ECB450', '5A3208', 1.1, .7, 'FFEBB4')


def wood(d, chip='D99A5A', along=2, much=1., place=.42):
    """Lacquered wood with its grain along x, y or z (0, 1, 2)."""
    c, p = d['c'], d['p']
    run = np.array([3.4, 3.4, 3.4], 'f')
    if np.ndim(along):
        q = p * run * np.where(np.eye(3, dtype='f')[along] > 0, .1, 1)
    else:
        run[along] *= .1
        q = p * run
    fine = fbm(q, 3)
    c *= (.7 + .58 * fine)[:, None]
    mix(c, '22100A', step(.56, .74, fine) * .5)
    chips(d, chip, '2A130A', much, 1.1, place=place)
    shine(d, 'F0B890', .18, .25)


def glazed(d, tone, rims=(), chip=CHIP, much=1., lit=.75, dark='8A4A1E'):
    old(d, dark, .2)
    vein = np.abs(fbm(d['p'] * 1.1, 91, 3) - .5)                                    # fine cracks in the glaze
    mix(d['c'], dark, step(.012, .002, vein) * step(.45, .65, noise(d['p'] * .6, 93)) * .35)
    chips(d, chip, UNDER, much, 1.5, rims, .2, .4)
    shine(d, tone, .35, lit, 1., 30)


def mug(d, boss):
    c, p, n, key = d['c'], d['p'], d['n'], d['key']
    x, y, z = p.T
    r, a = np.hypot(x, y), np.arctan2(x, -y)
    cup = r < 2.05
    d['edge'] = d['edge'] * cup                                                     # the handle is round, whatever its facets say
    if key == 'dcoffee':
        mix(c, '2A130A', step(1.5, .4, r) * .5)
        one, two, who = cells(p, .2, 5)
        ring = step(1.12, 1.4, r + (fbm(p * 1.4, 7) - .5) * .7)
        mix(c, 'B07A4A', ring * .9)
        mix(c, 'E6C493', ring * step(.05, .0, np.abs(one - .06 - .05 * who)) * .8)
        mix(c, '5A3018', ring * step(.05, .03, one) * .8)
        mix(c, 'C99A70', np.exp(-(((x + .5) * .7 + (y - .3)) / .12) ** 2) * (r < 1.1) * .35)
        return
    if key == 'dwhite' or key == 'dblack':
        return eye(d)
    if key in ('dorange', 'dorangeD'):
        return bill(d, (0, -2.2, 1.95), 1.32)
    if boss:
        glazed(d, 'FFF8EA', (), 'C99A62', .9, .6, 'B98A58')
        u = a * 1.95
        crown = shape(u, z, [(-1.1, 1.2), (-1.32, 2.69), (-.63, 1.99), (0, 3.02), (.63, 1.99), (1.29, 2.69), (1.08, 1.2)])
        for bx, bz in ((-1.32, 2.76), (0, 3.12), (1.29, 2.76)):
            crown = np.minimum(crown, np.hypot(u - bx, z - bz) - .25)
        worn = step(.68, .74, fbm(p * 2.2, 95))
        mix(c, 'EFA81E', step(.025, -.025, crown) * cup * (1 - worn * .7))
        wave = (fbm(p * 1.7, 97) - .5) * .5
        rim = np.maximum(step(4.62, 4.72, z + wave), step(.42, .3, z + wave)) * cup * (r > 1.55)
        g = {**d, 'c': np.tile(rgb('BC7C26'), (len(c), 1)).astype('f')}
        metal(g, 'ECB450', '5A3208', 1.1, .6, 'FFEBB4')
        c += (g['c'] - c) * (rim * .95)[:, None]
        gap = np.abs(u + 1.05) * 1.0 + 4.2 - z + (fbm(p * 3, 99) - .5) * .25              # a piece came off the rim
        mix(c, '8A5A34', step(.08, .0, gap) * cup * (z < 4.97))
        mix(c, 'CFA070', step(-.1, -.2, gap) * cup * (.5 + .5 * step(.4, .6, fbm(p * 4, 98))))
    else:
        glazed(d, 'FFE08A', (np.where(cup, z - 4.8, 9), np.where(cup, z - .12, 9)), 'F6E6C2', .8, .8, 'B06A10')
    inner = (r < 1.66) & (n[:, 2] < .6)
    mix(c, '3A2210', inner * step(4.9, 2.2, z) * .6)
    mix(c, 'FFFAF0', (np.exp(-((np.degrees(a) + 46) / 5) ** 2) + .6 * np.exp(-((np.degrees(a) - 62) / 4) ** 2)) * cup * (r > 1.9) * step(.3, .6, fbm(p * np.array([1, 1, .6]), 96, 2)) * .45)


def cells(p, size, seed):
    from surface import cells as near
    return near(p, size, seed)


def eye(d):
    c, n = d['c'], d['n']
    if d['key'] == 'dwhite':
        mix(c, 'B9A48C', step(.3, -.8, n[:, 2]) * .5)
        mix(c, 'B9A48C', step(.66, .8, fbm(d['p'] * 2.4, 51)) * .25)
    mix(c, 'FFFFFF', (spot(n, (-.45, -.75, .55), 60) + .5 * spot(n, (.4, -.8, .4), 90)) * .95)


def bill(d, at, w):
    c, p, n = d['c'], d['p'], d['n']
    old(d, '8A2A08', .3)
    chips(d, 'F8B070', '8A2A08', .5, 1.6)
    mix(c, '8E2C0A', step(.0, -.8, n[:, 2]) * .55)
    for s in (-1, 1):
        hole = np.linalg.norm((p - np.array([at[0] + s * w * .2, at[1] - w * .12, at[2] + w * .42], 'f')) * [1, .6, .5], axis=1)
        mix(c, '5A1A06', step(.09, .05, hole) * .9)
    shine(d, 'FFB070', .5, .85, 1., 26)


def boss(d):
    c, p, n, key = d['c'], d['p'], d['n'], d['key']
    x, y, z = p.T
    if key == 'dskin':
        old(d, 'B0643C', .25)
        blush = sum(np.exp(-np.linalg.norm((p - np.array([s * 1.35, -1.3, 4.85], 'f')) * [1, 1, 1.2], axis=1) ** 2 / .22) for s in (-1, 1))
        mix(c, 'DE7A5A', blush * .45)
        mix(c, 'A85C3C', step(4.5, 3.9, z) * .45)
        mix(c, 'B4684A', step(.62, .3, np.hypot(np.abs(x) - 2.2, (z - 5.05) * .8) * 2) * (y < -.1) * (np.abs(x) > 1.95) * .7)      # inside the ears
        one, _, who = cells(p, .42, 9)
        mix(c, 'B8764E', step(.07, .04, one) * (who > .6) * .5)
        chips(d, 'F6D2B0', 'A86A44', .4, 1.6)
        shine(d, 'FFE2C8', .35, .9, 1., 26)
    elif key == 'dhair':
        strand = noise(np.column_stack([x * 5 + np.sin(z * 2) * .6, y * 5, z * 1.1]), 11) if z.mean() > 5.3 else noise(np.column_stack([x * 2, y * 3, z * 9 + np.abs(x) * 6]), 11)
        mix(c, '2A140C', step(.45, .2, strand) * .7)
        mix(c, '9A6242', step(.6, .85, strand) * .55)
        shine(d, 'B98058', .35, .55)
    elif key == 'dsuit':
        old(d, '1C1A1E', .3)
        ax, front = np.abs(x), (y < -.2) & (n[:, 1] < -.1)
        shirt = (ax - (z - 1.1) * .4) * front + 9 * ~front
        lapel = np.minimum((ax - (z - .75) * .68) * .85, 9) * front + 9 * ~front
        notch = np.abs(z - 2.05 - (ax - .6) * .5)
        mix(c, '5A5458', step(.03, -.03, lapel) * .55)
        mix(c, '121014', step(.06, .02, np.abs(lapel)) * .9 + step(.05, .02, notch) * (lapel < 0) * (ax > .55) * .9)
        mix(c, 'F0E6D4', step(.03, -.03, shirt) * (z > 1.1))
        mix(c, '8A7C6C', step(.07, .02, np.abs(shirt)) * (z > 1.1) * .6)
        pocket = np.abs(line(x, z, (.95, 1.62), (1.4, 1.7)))
        mix(c, '121014', step(.06, .03, pocket) * front * .9)
        chips(d, 'B98A5A', '1A1618', .6, 1.4)
        shine(d, '8A8288', .35, .35)
    elif key == 'dred':
        old(d, '5A0C0A', .4)
        stripe = np.abs((z * 1.2 + x * .9) % .62 - .31)
        mix(c, 'E2564A', step(.05, .02, stripe) * .6)
        shine(d, 'F08070', .4, .7)
    elif key == 'dnose':
        shine(d, 'F8A888', .5, 1.)
    else:
        rest(d)


def duck(d):
    c, p, n, key = d['c'], d['p'], d['n'], d['key']
    x, y, z = p.T
    if key in ('dyel', 'dyelD'):
        glazed(d, 'FFE28C', (), 'F8E2A8', .5 if key == 'dyel' else .25, .9, 'A8620E')
        mix(c, 'A86A12', step(.1, -.9, n[:, 2]) * .45)
        if key == 'dyelD' and z.mean() < 3.5:                                       # three feathers on a wing
            for k in range(3):
                q = np.abs(z - (2.0 + .2 * k + .22 * (y - .5)))
                mix(c, '9A5E0E', step(.05, .015, q) * step(.3, .6, y) * .8)
    elif key in ('dorange', 'dorangeD'):
        bill(d, (0, -1.95, 5.3), 1.1)
    else:
        rest(d)


def rest(d):
    key = d['key']
    if key == 'dplinth':
        wood(d, 'D0904E', 0)
    elif key == 'dgold':
        gold(d)
    elif key == 'dsteel':
        d['edge'] = d['edge'] * 0
        metal(d, 'A8A19A', '231F1E', .6, .5, 'D8D2CA')
    elif key in ('dwhite', 'dblack'):
        eye(d)


def lamp(d):
    c, p, n, key = d['c'], d['p'], d['n'], d['key']
    if key == 'dpurple':
        a = np.degrees(np.arctan2(n[:, 0], -n[:, 1]))
        band = lambda at, w: np.exp(-(((a - at + 180) % 360 - 180) / w) ** 2)
        old(d, '2E0E3C', .3)
        side = np.abs(n[:, 2]) < .95
        mix(c, '35104A', (band(-5, 16) + band(62, 18) + band(150, 25) + band(-110, 20)) * side * .55)
        mix(c, 'B86AD6', (band(-38, 13) + .7 * band(28, 9) + band(100, 15) + band(-160, 16) + .6 * band(-75, 7)) * side * .75)
        mix(c, 'F2D2FF', (band(-38, 5) + .7 * band(100, 5)) * side * .7)
        z = p[:, 2]
        chips(d, 'D9A868', '24092E', 1., 1.6, (z - .36, z - 3.05, z - 8.34), .1, .5)
    else:
        rest(d)


@lru_cache(1)
def leaves():
    """The line in the middle of every leaf, and its width along it."""
    return [(np.array([r[0] for r in plant.rows(f, 25, (0,))], 'f'), np.array([plant.width(i / 24, f[4]) for i in range(25)], 'f')) for f in plant.LEAVES]


def pot(d):
    c, p, n, key = d['c'], d['p'], d['n'], d['key']
    x, y, z = p.T
    if key == 'dleaf':
        best, t, half = np.full(len(p), 99, 'f'), np.zeros(len(p), 'f'), np.ones(len(p), 'f')
        for mid, wide in leaves():
            far = np.linalg.norm(p[:, None] - mid[None], axis=2)
            i = far.argmin(1)
            way = mid[np.minimum(i + 1, 24)] - mid[np.maximum(i - 1, 0)]
            on = ((p - mid[i]) * way).sum(1) / (way ** 2).sum(1)
            near = np.sqrt(np.maximum(far[np.arange(len(p)), i] ** 2 - on ** 2 * (way ** 2).sum(1), 0)) / wide[i].clip(.1)
            place = (i + on * np.where((i > 0) & (i < 24), 2, 1)) / 24
            take = near < best
            best, t, half = np.where(take, near, best), np.where(take, place, t), np.where(take, wide[i], half)
        # the distance across, taken from the nearest point of the middle line
        old(d, '1E4A12', .3, 1.2)
        mix(c, '2C6A1A', step(.2, .75, best) * .35)
        side = np.abs((t * 7 - best * 1.3) % 1 - .5)
        mix(c, '8DB43E', step(.09, .02, side) * step(1, .75, best) * .38)
        mix(c, '27601A', step(.12, .2, side) * step(.3, .2, side) * .35)
        mix(c, '9CC653', step(.07, .02, best) * .8)
        mix(c, 'D2C860', step(.86, .98, best + (fbm(p * 3, 21) - .5) * .12) * .55)
        mix(c, 'D8F0B0', step(.55, .7, fbm(p * np.array([.8, .8, 1.6]), 23, 2)) * step(.35, .8, np.abs(n[:, 2])) * .22)
        shine(d, 'C4E88A', .2, .5)
    elif key == 'dstem':
        old(d, '2E5A16', .4)
        mix(c, 'B4D868', step(.1, .8, -n[:, 1]) * .35)
    elif key == 'dsoil':
        one, _, who = cells(p, .34, 3)
        c *= (.75 + .5 * who)[:, None]
        mix(c, '1C0E08', step(.1, .2, one) * .4)
    else:
        a = np.arctan2(x, -y)
        u = a * np.hypot(x, y)
        old(d, '7A3014', .45)
        mix(c, 'E8A074', step(.55, .75, fbm(p * np.array([1, 1, 2.4]), 25)) * .45)
        chips(d, 'F0C49A', '6A2A12', 1., 1.3, (z - 3.9, z - 2.86, z - .1), .2, .4)
        crack = lines(u, z, [(-.3, 2.72), (-.02, 2.3), (-.3, 1.95), (.0, 1.4), (-.12, 1.1), (.28, .72), (.12, .42), (.42, .05)])
        crack = np.minimum(crack, lines(u, z, [(.28, .72), (.62, .5)]))
        mix(c, '3A140A', step(.07, .02, crack + (fbm(p * 4, 27) - .5) * .06) * (z < 2.75))
        mix(c, 'F0B48A', step(.05, .0, np.abs(crack - .11)) * (z < 2.75) * .5)
        q, s = np.cos(np.radians(28)), np.sin(np.radians(28))
        b, v = (u - .2) * q + (z - 1.46) * s, -(u - .2) * s + (z - 1.46) * q           # the plaster, along and across
        box = np.hypot(np.maximum(np.abs(b) - .58, 0), np.maximum(np.abs(v) - .02, 0)) - .3
        mix(c, '4A1C0E', step(.14, .0, box - .05) * .6)
        on = step(.02, -.02, box)
        mix(c, 'E6BC92', on)
        mix(c, 'C4906A', on * step(.03, .01, np.abs(np.abs(b) - .32)) * .9)
        dots = np.hypot((b * 5 + .5) % 1 - .5, (v * 5 + .5) % 1 - .5)
        mix(c, 'A8744E', on * step(.2, .12, dots) * (np.abs(b) > .4) * .8)
        mix(c, 'FFE6C8', on * step(.08, .02, np.abs(box + .07)) * (v > 0) * .7)
        shine(d, 'F8C8A0', .22, .35)


@lru_cache(4)
def art(root):
    import cv2
    return cv2.imread(str(root / 'assets/previews/Concept_Decor_Models1.png'))[:, :, ::-1].astype('f')


def framed(d, root, calm):
    """The print comes from the approved picture itself, straightened."""
    import cv2
    c, p, n, key = d['c'], d['p'], d['n'], d['key']
    x, z = p[:, 0], p[:, 2]
    if key == 'dpaper':
        corners = [(-4.2, 11.9), (4.2, 11.9), (4.2, 1.3), (-4.2, 1.3)]
        px = [(858 + 117 / 2.817, 640 + 129 / 2.815), (858 + 850 / 2.817, 640 + 129 / 2.815), (858 + 848 / 2.817, 640 + 1010 / 2.815), (858 + 112 / 2.817, 640 + 988 / 2.815)] if calm else \
            [(460 + 138 / 2.817, 640 + 146 / 2.815), (460 + 818 / 2.817, 640 + 144 / 2.815), (460 + 818 / 2.817, 640 + 1012 / 2.815), (460 + 134 / 2.817, 640 + 986 / 2.815)]
        h = cv2.getPerspectiveTransform(np.array(corners, 'f'), np.array(px, 'f'))
        q = np.column_stack([x, z, np.ones(len(x))]) @ h.T
        u, v = (q[:, :2] / q[:, 2:]).T.astype('f')
        pad = -len(u) % 512
        u, v = (np.pad(a, (0, pad)).reshape(-1, 512) for a in (u, v))
        c[:] = cv2.remap(art(root), u, v, cv2.INTER_CUBIC, borderMode=cv2.BORDER_REPLICATE).reshape(-1, 3)[:len(x)]
    elif key == 'dhole':
        c[:] = rgb('6A4A30') * (.7 + .6 * fbm(p * np.array([1, 1, 3.]), 5))[:, None]
    else:
        flat = (6.6 - np.abs(z - 6.6)) < (5.5 - np.abs(x))                          # the members above and below
        wood(d, 'E6AC6C' if not calm else 'DDA462', np.where(flat, 0, 2), 1., .34)
        mitre = np.abs((6.6 - np.abs(z - 6.6)) - (5.5 - np.abs(x)))
        mix(c, '1A0C08', step(.07, .02, mitre) * (n[:, 1] < -.5) * .9)
        inner = np.maximum(np.abs(x) - 4.2, np.abs(z - 6.6) - 5.3)
        mix(c, '1E0F0A', step(.25, .0, inner) * .5)


def clock(d):
    c, p, n, key = d['c'], d['p'], d['n'], d['key']
    x, y, z = p.T
    if key == 'dwood':
        roof = z > 9.2 - np.abs(x) * .9 + .15
        wood(d, 'D99C5E', np.where(roof, np.where(np.abs(n[:, 1]) > .7, 0, 1), 2), 1., .42)
        plank = np.abs((x / 1.37 + .5) % 1 - .5) * 1.37
        face = ~roof & (np.abs(n[:, 1]) > .7) & (z > .5)
        mix(c, '1C0C06', step(.07, .02, plank) * face * .9)
        mix(c, 'C88A5C', step(.05, .0, np.abs(plank - .11)) * face * .35)
        plank = np.abs((y / 1.33 + .5) % 1 - .5) * 1.33
        mix(c, '1C0C06', step(.07, .02, plank) * (~roof & (np.abs(n[:, 0]) > .7) & (z > .5)) * .9)
        mix(c, '241008', step(1.5, .1, 9.2 - np.abs(x) * .9 - z) * ~roof * (np.abs(n[:, 1]) > .5) * .4)            # the shade under the roof
    elif key == 'dwoodL':
        wood(d, 'F2C088', 2, .8)
    elif key == 'dcone':
        a = np.arctan2(y + .6, np.abs(x) - 2.3) / (2 * np.pi) * 9
        row = (-z - 1.85) / .42
        u = (a + .5 * np.floor(row)) % 1 - .5
        v = row % 1
        edge = np.abs(u) * 1.0 + np.abs(v - .25) * .55
        old(d, '3E1E10', .4, 1.4)
        mix(c, '2E140A', step(.36, .5, edge) * .9)
        mix(c, 'C88A5E', step(.14, .0, np.abs(edge - .27)) * (v > .3) * .7)
        shine(d, 'D9A070', .2, .35)
    elif key == 'dpaper':
        paper(d, 'B98A4E', 1.)
        q, w = x / .93, (z - 2.3) / .93
        r, a = np.hypot(q, w), np.degrees(np.arctan2(q, w)) % 30
        off = np.radians(np.minimum(a, 30 - a)) * r
        mix(c, '2A2224', step(.085, .05, off) * step(1.42, 1.46, r) * step(1.84, 1.8, r))
        mix(c, '6A4A28', step(1.85, 2.15, r) * .6)
        mix(c, '6A4A30', step(.2, .0, lines(q, w + .1, [(0, 0), (1.2, .87)])) * .18 + step(.2, .0, lines(q, w + .1, [(0, 0), (-.8, .58)])) * .18)
    elif key == 'dleaf':
        u, v = np.abs(x) - 3.1, z - 1.6
        old(d, '1C4410', .35, 1.2)
        a = np.radians(20)
        for turn, ln in ((0, 1.6), (48, 1.45), (-48, 1.45), (104, 1.1), (-104, 1.1)):
            tip = (ln * np.cos(a + np.radians(turn)), ln * np.sin(a + np.radians(turn)))
            f = line(u, v, (-.15, -.05), tip)
            mix(c, 'B4D868', step(.055, .015, f) * .85)
            mix(c, '235216', step(.06, .0, np.abs(f - .1)) * .4)
        chips(d, 'C8D070', '235216', .8, 1.6)
        shine(d, 'C4E88A', .3, .45)
    elif key in ('dyel', 'dyelD'):
        glazed(d, 'FFE28C', (), 'F8E2A8', .4, .9, 'A8620E')
    elif key == 'dorange':
        shine(d, 'FFB070', .4, .8)
    elif key == 'dhole':
        c[:] = rgb('20100A')
    else:
        rest(d)


def cabinet(d):
    c, p, n, key = d['c'], d['p'], d['n'], d['key']
    x, y, z = p.T
    if key in ('dolive', 'doliveD'):
        old(d, '2E3218', .45)
        mix(c, '9A8F58', step(.52, .72, fbm(p * np.array([.8, .8, 1.8]), 31)) * .3)
        chips(d, 'D2A468', '33280F', .9, 1.7, place=.44)
        line_ = np.abs(noise(np.column_stack([x * 1.1 + z * .7, y * .9, z * 2.6]), 33) - .5)
        mix(c, 'B9A878', step(.008, .001, line_) * step(.55, .7, noise(p * .7, 35)) * .6)
        shine(d, 'B8C088', .22, .4)
    elif key == 'dpaper':
        paper(d, 'A9783F', 1.4)
    elif key == 'dfolder':
        paper(d, 'B98A4E', 1.3)
        mix(c, '9A6E3A', step(.5, 1, d['edge']) * .5)
        mix(c, '5A3A1C', step(7.2, 4.6, z) * .55)
    elif key == 'dhole':
        c[:] = rgb('1A1810')
    elif key == 'dblack':
        metal(d, '7A7670', '141214', 1.4, .5)
    else:
        rest(d)


def painter(name, root):
    kind = name.removeprefix('Decor')
    if kind.startswith('Mug'):
        return lambda d: mug(d, kind == 'MugBoss')
    if kind.startswith('Poster'):
        return lambda d: framed(d, root, kind == 'PosterCalm')
    return {'BobbleB': boss, 'BobbleD': duck, 'LavaLam': lamp, 'DeskPla': pot, 'CuckooC': clock, 'CuckooB': clock, 'CuckooP': clock, 'FilingC': cabinet}[kind[:7]]

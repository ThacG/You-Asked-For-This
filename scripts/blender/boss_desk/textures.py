"""Paint the tiled surfaces (wood, cork, desk planks) and the dusk sky.

Every tile is built from noise filtered in frequency space, so it repeats without a seam.
Usage: python textures.py <output folder> [cork]   (needs NumPy and Pillow)
"""
import pathlib
import sys

import numpy as np
from PIL import Image

out = pathlib.Path(sys.argv[1])
rng = np.random.default_rng(11)


def noise(n, fx, fy, power=1.6):
    """Repeating noise. fx and fy are the coarsest detail across and along the tile."""
    f = np.fft.fft2(rng.standard_normal((n, n)))
    ky, kx = np.meshgrid(np.fft.fftfreq(n) * n, np.fft.fftfreq(n) * n, indexing="ij")
    k = np.sqrt((kx / fx) ** 2 + (ky / fy) ** 2)
    a = np.where(k > 0, 1 / (1 + k ** 2) ** power, 0)
    r = np.fft.ifft2(f * a).real
    return (r - r.mean()) / r.std()


def rgb(h):
    return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], float)


def mix(a, b, t):
    return a + (b - a) * np.clip(t, 0, 1)[..., None]


def save(name, colour, rough, height, depth):
    dx = (np.roll(height, -1, 1) - np.roll(height, 1, 1)) * depth
    dy = (np.roll(height, -1, 0) - np.roll(height, 1, 0)) * depth
    nz = 1 / np.sqrt(dx * dx + dy * dy + 1)
    nrm = np.stack([(-dx * nz + 1) / 2, (dy * nz + 1) / 2, (nz + 1) / 2], -1) * 255
    for suffix, a in (("", colour), ("Rough", rough * 255), ("Normal", nrm)):
        Image.fromarray(np.clip(a, 0, 255).astype("uint8")).save(out / f"{name}{suffix}.png")


def grain(n, rings, wander=1.0):
    """Long fibres along the vertical axis with soft growth rings."""
    x = np.arange(n)[None, :] / n
    warp = noise(n, 1.6, .5) * .10 * wander + noise(n, 5, 1.2) * .02
    ring = .5 + .5 * np.sin(2 * np.pi * (rings * x + warp * rings))
    fibre = noise(n, 90, 2.2, 1.1)
    pores = np.clip(noise(n, 150, 7, 1.0) - 1.35, 0, 1)
    return ring ** 1.6, fibre, pores


def wood(name, dark, mid, light, n=512, rings=5, rough=.42):
    ring, fibre, pores = grain(n, rings)
    broad = noise(n, 1.5, .8)
    t = .5 + .2 * broad + .11 * fibre - .3 * (ring - .4)
    c = mix(mix(rgb(dark), rgb(mid), t * 2), rgb(light), t * 2 - 1) * (1 - .3 * pores)[..., None]
    save(name, c, np.clip(rough + .05 * fibre + .12 * ring + .2 * pores, .1, 1), fibre * .10 - ring * .25 - pores, 1.1)


def desk(n=1024, planks=4):
    """Four polished planks per tile, each with its own grain and tone."""
    ring, fibre, pores = grain(n, 9, 1.4)
    broad = noise(n, 2, .8)
    col, rough, height = np.zeros((n, n, 3)), np.zeros((n, n)), np.zeros((n, n))
    w = n // planks
    x = (np.arange(w) + .5) / w
    edge = np.clip(np.minimum(x, 1 - x) * w / 5.0, 0, 1)
    for k in range(planks):
        s = slice(k * w, (k + 1) * w)
        roll = int(rng.integers(0, n))
        r, f, p, b = (np.roll(np.roll(a, roll, 0), int(rng.integers(0, n)), 1)[:, s] for a in (ring, fibre, pores, broad))
        tone = (.03, -.09, .10, -.03)[k % 4]
        t = .5 + tone + .17 * b + .10 * f - .30 * (r - .4)
        c = mix(mix(rgb("55301C"), rgb("965C35"), t * 2), rgb("CB8B53"), t * 2 - 1) * (1 - .28 * p)[..., None]
        joint = (np.abs(((np.arange(n) - roll) % n) - n / 2) / 2.2).clip(0, 1)[:, None]        # one end joint per plank
        e = np.minimum(edge[None, :], joint)
        col[:, s] = c * (.30 + .70 * e)[..., None]
        rough[:, s] = np.clip(.27 + .04 * f + .10 * r + .2 * p + .4 * (1 - e), .1, 1)
        height[:, s] = f * .08 - r * .22 - p * .8 + e * 5
    save("Desk", col, rough, height, .55)


def grains(n, cells, seed):
    """Irregular pressed granules that repeat without a seam: which one each point belongs to, and how near its edge is."""
    r = np.random.default_rng(seed)
    px, py = r.uniform(0, 1, (cells, cells)), r.uniform(0, 1, (cells, cells))
    wide = r.uniform(.72, 1.35, (cells, cells))
    wob = noise(n, 60, 60, 2) * .12, noise(n, 60, 60, 2) * .12
    y, x = np.meshgrid(np.arange(n) / n * cells, np.arange(n) / n * cells, indexing="ij")
    x, y = x + wob[0], y + wob[1]
    cx, cy = np.floor(x).astype(int), np.floor(y).astype(int)
    best, second, who = np.full((n, n), 9.), np.full((n, n), 9.), np.zeros((n, n), int)
    for j in range(-2, 3):
        for i in range(-2, 3):
            gx, gy = (cx + i) % cells, (cy + j) % cells
            d = np.hypot(cx + i + px[gy, gx] - x, cy + j + py[gy, gx] - y) / wide[gy, gx]
            near = d < best
            second = np.where(near, best, np.minimum(second, d))
            best, who = np.where(near, d, best), np.where(near, gy * cells + gx, who)
    return who, second - best


def cork(n=1024):
    """Pressed cork as on the concept: warm orange-brown granules of many tones, dark gaps and a few dark flakes.
    The published lobby shows the colour alone, so the relief is painted into it."""
    r = np.random.default_rng(5)
    c, h = np.zeros((n, n, 3)), np.zeros((n, n))
    tones = np.array([rgb(k) for k in ("7E4A2B", "965B34", "A6683E", "B07247", "BB7F55", "C79068")])
    big, small = grains(n, 38, 1), grains(n, 84, 2)
    for (who, edge), share in ((big, 1), (small, .5)):
        tone = tones[r.choice(6, who.max() + 1, p=(.1, .2, .26, .22, .15, .07))][who] * (1 + r.normal(0, .045, who.max() + 1))[who][..., None]
        c = c * (1 - share) + tone * share
        h += np.clip(edge / .22, 0, 1) * share
    flake = r.random(small[0].max() + 1)[small[0]]
    c = np.where((flake < .045)[..., None], rgb("6A3C22"), c)                       # bark
    fine = noise(n, 200, 200, 1.4)
    light = (np.roll(h, 2, 0) - np.roll(h, -2, 0)) + (np.roll(h, 2, 1) - np.roll(h, -2, 1))
    c = c * (.80 + .20 * np.clip(h / 1.5, 0, 1) - .10 * np.clip(light, -1, 1) + .03 * fine + .03 * noise(n, 5, 5, 2))[..., None]
    save("Cork", c, np.clip(.88 + .04 * fine, 0, 1), h * 1.6 + fine * .06, .28)


def sky(n=512):
    """Violet dusk with a warm horizon. Mostly seen as reflections, because windows surround the desk."""
    stops = [(-90, "1A1330"), (-12, "2A1C44"), (-2, "6B3A63"), (2, "E08A62"), (9, "A8527E"), (24, "57367F"), (48, "2C2358"), (90, "17143A")]

    def ramp(e):
        return np.stack([np.interp(e, [s[0] for s in stops], [rgb(s[1])[c] for s in stops]) for c in range(3)], -1)
    a = (np.arange(n) + .5) / n * 2 - 1
    x, y = np.meshgrid(a, -a)
    e = np.degrees(np.arctan(y / np.sqrt(1 + x * x)))
    side = ramp(e)
    az = np.degrees(np.arctan(np.abs(x)))
    for at, top, w in ((4, 10, 3), (12, 16, 4), (21, 8, 4), (30, 20, 3.4), (38, 11, 4), (45, 14, 3)):
        m = np.clip((w - np.abs(az - at)) * 2, 0, 1) * np.clip((top - e) * 2, 0, 1) * (e > -14)
        lit = (np.sin(az * 9) > .3) & (np.sin(e * 11) > .2)
        side = side * (1 - m[..., None]) + np.where(lit[..., None], rgb("F3B46A"), rgb("2A1F4C")) * m[..., None]
    X, Y = np.meshgrid(a, a)
    up = np.degrees(np.arctan(1 / np.sqrt(np.maximum(X * X + Y * Y, 1e-9))))
    for name, img in (("SkySide", side), ("SkyUp", ramp(up)), ("SkyDown", ramp(-up))):
        img = img + (rng.random(img.shape) - .5) * 2
        Image.fromarray(np.clip(img, 0, 255).astype("uint8")).save(out / f"{name}.png")


def city(name, seed, w=1024, h=384):
    """Out-of-focus skyline at dusk for the office windows, drawn at twice the size."""
    from PIL import ImageDraw, ImageFilter
    r = np.random.default_rng(seed)
    W, H = w * 2, h * 2
    y = np.arange(H)[:, None] / H
    stops = [(0, "1B1640"), (.28, "3A2A6E"), (.5, "7A3F86"), (.66, "D8697A"), (.76, "FFB072"), (1, "FFCB8A")]
    img = Image.fromarray(np.repeat(np.stack([np.interp(y, [t for t, _ in stops], [rgb(c)[i] for _, c in stops]) for i in range(3)], -1), W, 1).astype("uint8"))
    for depth, (body, base, lo, hi, lit, blur) in enumerate((("8A4E86", .30, .28, .58, .10, 5), ("55386F", .16, .34, .70, .28, 3.4), ("2C2150", .0, .30, .86, .42, 2.4), ("171232", -.1, .16, .60, .5, 2.0))):
        layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        d = ImageDraw.Draw(layer)
        x = -40
        while x < W:
            bw = int(r.integers(60, 170))
            top = int(H * (1 - r.uniform(lo, hi) ** 1.15 - .02))
            c = tuple(int(v) for v in rgb(body) * r.uniform(.86, 1.12))
            d.rectangle((x, top, x + bw, H), fill=c + (255,))
            if r.random() < .35:
                d.rectangle((x + bw * .3, top - 26, x + bw * .7, top), fill=c + (255,)), d.line((x + bw // 2, top - 70, x + bw // 2, top), fill=c + (255,), width=3)
                d.ellipse((x + bw // 2 - 4, top - 76, x + bw // 2 + 4, top - 68), fill=(255, 80, 90, 255))
            cw, ch = 9 + depth * 3, 12 + depth * 3
            for wx in range(x + 7, x + bw - cw, cw + 6):
                for wy in range(top + 10, H, ch + 8):
                    if r.random() < lit * (1.2 if (wy // 60) % 3 else .5):
                        g = ((255, 206, 128), (255, 178, 96), (255, 232, 190), (150, 214, 255), (255, 140, 190))[r.choice(5, p=(.42, .26, .16, .1, .06))]
                        d.rectangle((wx, wy, wx + cw * .7, wy + ch * .62), fill=g + (int(r.integers(120, 245)),))
            x += bw + int(r.integers(-14, 26))
        img.paste(layer.filter(ImageFilter.GaussianBlur(blur)), (0, 0), layer.filter(ImageFilter.GaussianBlur(blur)))
        haze = Image.new("RGBA", (W, H), (255, 150, 120, 26 - depth * 6))
        img.paste(haze, (0, 0), haze)
    glow = Image.new("RGB", (W, H))
    d = ImageDraw.Draw(glow)
    for _ in range(170):                       # street and traffic lights as soft discs
        cx, cy, q = r.uniform(0, W), H - abs(r.normal(0, H * .16)), r.uniform(7, 20)
        c = np.array(((255, 170, 84), (255, 214, 150), (255, 96, 96), (120, 220, 255))[r.choice(4, p=(.5, .25, .15, .1))]) * r.uniform(.25, .7)
        d.ellipse((cx - q, cy - q, cx + q, cy + q), fill=tuple(int(v) for v in c))
    a = np.asarray(img, float) + np.asarray(glow.filter(ImageFilter.GaussianBlur(1.6)), float)
    Image.fromarray(np.clip(a, 0, 255).astype("uint8")).resize((w, h), Image.LANCZOS).save(out / f"{name}.png")


if __name__ == "__main__":
    out.mkdir(parents=True, exist_ok=True)
    if len(sys.argv) > 2:                      # only one of them, by name
        globals()[sys.argv[2]](), sys.exit()
    city("CityA", 5), city("CityB", 21)
    wood("Wood", "7A4A2A", "B9793F", "E3AC6C")
    wood("WoodDark", "3A2116", "6B4028", "95603C", rings=6, rough=.38)
    desk(), cork(), sky()
    print("textures painted in", out)

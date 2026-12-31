"""The skin of the lava, for the volcano: python scripts/materials/lava.py <folder>
PlaceSurfaceLava.png tiles both ways and lies over glowing orange parts. Where it is clear the glow comes through: these are the bright currents.
The rest is a red skin and plates of dark crust with a hot edge."""
import sys

import cv2
import numpy as np

SIZE = 512


def noise(rng, waves, power):
    """Smooth noise that tiles, from the low waves of a random picture."""
    spectrum = np.fft.fft2(rng.standard_normal((SIZE, SIZE)))
    f = np.hypot(np.fft.fftfreq(SIZE)[:, None], np.fft.fftfreq(SIZE)[None]) * SIZE
    keep = np.where(f > 0, np.maximum(f, 1) ** -power, 0) * np.exp(-(f / waves) ** 2)
    out = np.fft.ifft2(spectrum * keep).real
    return (out - out.mean()) / out.std()


def warp(picture, dx, dy):
    y, x = np.mgrid[0:SIZE, 0:SIZE].astype("f")
    return cv2.remap(picture.astype("f"), (x + dx.astype("f")) % SIZE, (y + dy.astype("f")) % SIZE, cv2.INTER_LINEAR, borderMode=cv2.BORDER_WRAP)


def step(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def skin():
    rng = np.random.default_rng(7)
    bend, sway = noise(rng, 5, 1.2) * 26, noise(rng, 5, 1.2) * 26
    veins = 1 - np.clip(np.abs(warp(noise(rng, 7, 0.8), bend, sway)) / 0.95, 0, 1)  # thin where two seas meet
    small = 1 - np.clip(np.abs(warp(noise(rng, 16, 0.8), sway, bend)) / 0.4, 0, 1)
    heat = np.clip(veins * 0.85 + small * 0.4 * step(0.05, 0.6, veins) + 0.1 * noise(rng, 40, 0.6), 0, 1)
    crust = 1 - step(0.08, 0.34, heat)
    grain = 1 + 0.16 * noise(rng, 70, 0.5)[..., None]
    red, dark = np.array([226, 52, 8.0]), np.array([58, 24, 18.0])
    color = (red * (1 - crust[..., None]) + dark * crust[..., None]) * grain
    alpha = np.maximum(crust * 0.96, 0.85 * (1 - step(0.4, 0.85, heat)))
    return np.dstack([np.clip(color, 0, 255), alpha * 255]).astype("u1")


if __name__ == "__main__":
    out = skin()
    cv2.imwrite(sys.argv[1] + "/PlaceSurfaceLava.png", cv2.cvtColor(out, cv2.COLOR_RGBA2BGRA))

"""A lamp lying in a wet street: a soft column of light, broken up by the ripples.
    python scripts/materials/gleam.py assets/.local/CapsuleRun/Foam
FxGleam.png is stretched along a Beam, which runs from the bottom of the picture, where the lamp stands, to its top."""
import sys

import numpy as np

from foam import png

W, H = 128, 256

if __name__ == "__main__":
    r = np.random.default_rng(3)
    y, x = np.mgrid[0:H, 0:W]
    along, across = 1 - y / (H - 1), (x / (W - 1) - .5) * 2  # along: 0 at the lamp, 1 at the far end
    rows = np.zeros(H)
    for k in range(9, 40):  # ripples get closer together the further they are from whoever looks, so near the lamp
        rows += r.uniform(.3, 1) * np.sin(2 * np.pi * k * np.linspace(0, 1, H) ** 1.5 + r.uniform(0, 6.28)) / 6
    drift = np.convolve(r.normal(size=H + 16), np.ones(17) / 17, "valid")[:H, None] * .35  # each ripple shifts the light a little
    width = (.34 + .22 * along) * (1 + .3 * rows[:, None])
    glow = np.exp(-((across - drift) / width) ** 2 * 1.6)
    fade = np.clip(along / .06, 0, 1) * np.clip((1 - along) / .7, 0, 1) ** 1.2
    out = np.clip(glow * fade * (.72 + .28 * rows[:, None]), 0, 1) * np.clip((1 - np.abs(across)) / .15, 0, 1)
    rgba = np.full((H, W, 4), 255, np.uint8)
    rgba[..., 3] = (out * 255).astype(np.uint8)
    png(sys.argv[1] + "/FxGleam.png", rgba)

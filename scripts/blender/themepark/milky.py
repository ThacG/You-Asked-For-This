"""How the lamps of the park look in the proofs: orange around a pale core, and milky glass that lets its core shine through, as in the game."""
import numpy as np

GLOWS = {'Glow_warm': (52, 143, 238), 'Glow_core': (150, 220, 255), 'Glow_shell': (82, 174, 255), 'Glow_fire': (40, 140, 255), 'Glow_violet': (220, 110, 130), 'Glow_mint': (110, 210, 120),
         'Puddle': (84, 62, 50), 'Damp': (120, 122, 128)}


def milky(r):
    """Teaches the renderer r (moon/review.py) to draw Glow_shell half transparent."""
    r.GLOWS.update(GLOWS)
    plain = r.render

    def render(parts, *a, **k):
        solid = plain(parts, *a, **k)
        if not any(p == 'Glow_shell' for _, _, p in parts):
            return solid
        bare = []
        for data, tex, part in parts:
            if part == 'Glow_shell':                    # its corners stay, so that the picture keeps its size, its faces shrink to nothing
                data = data.copy()
                t = data[:, :3].reshape(-1, 3, 3)
                t[:, 1] = t[:, 2] = t[:, 0]
                data[:, :3] = t.reshape(-1, 3)
            bare.append((data, tex, part))
        return (solid * .5 + plain(bare, *a, **k) * .5).astype(np.uint8)
    r.render = render

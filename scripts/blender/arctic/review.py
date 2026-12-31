"""Proofs of the exported meshes beside their crop, with the castle's renderer: review/<Name>.jpg.
python scripts/blender/arctic/review.py cut <name> ...   looks into a hollow model with its front taken off."""
import json, sys, importlib.util
from pathlib import Path
import cv2
import numpy as np

sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
spec = importlib.util.spec_from_file_location('castle_review', HERE.parent / 'castle/review.py')
R = importlib.util.module_from_spec(spec)
spec.loader.exec_module(R)
R.BOOK = json.loads((HERE / 'sheet.json').read_text())
R.HERE = HERE
GLOWS = {'Glow_warm': (110, 200, 255), 'Glow_red': (60, 60, 240), 'Glow_yellow': (60, 210, 255), 'Ice': (240, 214, 178)}
ice_parts = []


def load(out, name, quick):
    path = out / ('models' if quick else 'baked/models') / name
    meta = json.loads(path.with_suffix('.json').read_text())
    z = np.load(path.with_suffix('.npz'))
    if quick:
        sys.path[:0] = [str(HERE), str(HERE.parent / 'boss_desk'), str(HERE.parent / 'city'), str(ROOT / 'scripts/materials')]
        import palette, paints  # noqa: F401
    parts = []
    for part in z.files:
        data = z[part].copy()
        data[:, :3] += meta['parts'][part]['centre']
        if part != 'Body':
            data[:, 6:8] = .5
            tex = np.full((4, 4, 3), GLOWS.get(part, (110, 200, 255)), np.uint8)
        elif quick:
            made = meta['made']
            colors = np.array([list(bytes.fromhex(palette.SWATCHES[t.split(':')[0]][0]))[::-1] for t in made['names']], np.uint8)
            data[:, 6] = np.repeat(made['faces'], 3) / len(colors) + .0001
            data[:, 7] = 0
            tex = np.tile(colors, (len(colors), 1, 1))
        else:
            tex = cv2.imread(str(out / 'baked/textures' / (meta['sheet'] + '_color.png')))
        parts.append((data, tex))
    if name == 'MammothBlock':
        parts += load(out, 'Mammoth', quick)
        ice_parts[:] = [i for i, part in enumerate(z.files) if part == 'Ice']
    return parts


_render = R.render


def render(parts, turn, elev, size=420, want=None):
    card = _render(parts, turn, elev, size)
    if ice_parts:                                   # the ice is drawn half transparent, as in the game
        holder = [(d.copy(), t) for d, t in parts]
        for i in ice_parts:                         # the frame stays, the faces of the ice shrink to nothing
            pts = holder[i][0][:, :3].reshape(-1, 3, 3)
            pts[:, 1] = pts[:, 0]
            pts[:, 2] = pts[:, 0]
        card = cv2.addWeighted(card, .4, _render(holder, turn, elev, size), .6, 0)
    return card


R.load, R.render = load, render


def compare(names, out, quick=False):
    for n in names:
        ice_parts.clear()
        R.compare([n], out, quick)


def cut(names, out, quick=False, size=560):
    for n in names:
        ice_parts.clear()
        parts = load(out, n, quick)
        front = max(float(d[:, 2].max()) for d, t in parts)           # Roblox +Z is the front
        low = []
        for d, t in parts:
            tri = d.reshape(-1, 3, d.shape[1])
            keep = ~((tri[:, :, 2].mean(1) > front * .25) & (tri[:, :, 1].mean(1) < 17))
            low.append((tri[keep].reshape(-1, d.shape[1]), t))
        card = np.hstack([_render(low, 0, 8, size), _render(low, 25, 32, size)])
        (out / 'review').mkdir(exist_ok=True)
        cv2.imwrite(str(out / 'review' / (n + '_inside.jpg')), card, [cv2.IMWRITE_JPEG_QUALITY, 92])


if __name__ == '__main__':
    from go import OUT
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    cut(args[1:], OUT, '--quick' in sys.argv)

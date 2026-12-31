"""Orthographic contact sheets of built models: python scripts/blender/shop/review.py <out.jpg> [--quick] [--from <folder>] Set:Name ...

Sizes are compared with --from too: a model that grew or moved is printed.
"""
import json
import sys
from pathlib import Path

import cv2
import numpy as np

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.dont_write_bytecode = True
sys.path[:0] = [str(HERE.parent / 'boss_desk')]
import palette  # noqa: E402


def load(folder, name, quick):
    path = folder / name
    meta = json.loads(path.with_suffix('.json').read_text())
    z = np.load(path.with_suffix('.npz'))
    parts = []
    for part in z.files:
        data = z[part].copy()
        data[:, :3] += meta['parts'][part]['centre']
        if part.startswith('Glow'):
            tone = {'mint': (190, 245, 101), 'red': (80, 80, 255), 'yellow': (60, 200, 255), 'cyan': (250, 220, 120), 'pink': (190, 140, 255), 'warm': (150, 210, 255)}
            tex = np.full((4, 4, 3), tone.get(part[5:], (255, 220, 160)), np.uint8)
            data[:, 6:8] = .5
        elif part == 'Glass':
            continue
        elif quick:
            made = meta['made']
            colors = np.array([list(bytes.fromhex(palette.SWATCHES[t.split(':')[0]][0]))[::-1] for t in made['names']], np.uint8)
            data[:, 6] = (np.repeat(made['faces'], 3) + .5) / len(colors)
            data[:, 7] = 0
            tex = colors[None]
        else:
            tex = cv2.imread(str(folder.parent / 'textures' / (meta['sheet'] + '_color.png')))
        parts.append((data, tex, part.startswith('Glow')))
    return parts


def render(parts, turn, elev, size):
    a, b = np.radians([turn, elev])
    front = np.array([np.sin(a) * np.cos(b), np.sin(b), np.cos(a) * np.cos(b)])
    right = np.array([np.cos(a), 0, -np.sin(a)])
    matrix = np.array([right, -np.cross(front, right), front]).T
    q = np.concatenate([d[:, :3] for d, t, g in parts]) @ matrix
    scale = .94 * size / max(np.ptp(q[:, :2], axis=0))
    center = (q.max(0) + q.min(0)) / 2
    canvas = np.full((size, size, 3), 70, np.uint8)
    depth = np.full((size, size), -1e8)
    light = front * .5 + np.cross(front, right) * .7 - right * .45
    for data, tex, glows in parts:
        tris = ((data[:, :3] @ matrix - center) * scale + size / 2).reshape(-1, 3, 3)
        shade = np.ones(len(data)) if glows else .55 + .6 * np.maximum(data[:, 3:6] @ light, 0)
        low = np.floor(tris.min(1)).astype(int).clip(0, size)
        high = np.ceil(tris.max(1)).astype(int).clip(0, size)
        for i, (v, e, f) in enumerate(tris):
            e, f = e - v, f - v
            det = e[0] * f[1] - e[1] * f[0]
            if det >= -1e-6:
                continue
            x, y, _ = low[i]
            X, Y, _ = high[i]
            dx = np.arange(x, X) - v[0]
            dy = np.arange(y, Y)[:, None] - v[1]
            u = (dx * f[1] - dy * f[0]) / det
            w = (dy * e[0] - dx * e[1]) / det
            z = v[2] + u * e[2] + w * f[2]
            buf = depth[y:Y, x:X]
            mask = (u >= -1e-6) & (w >= -1e-6) & (u + w <= 1.000001) & (z > buf)
            if not mask.any():
                continue
            buf[mask] = z[mask]
            weights = np.stack([1 - u[mask] - w[mask], u[mask], w[mask]], axis=1)
            uv = weights @ data[3 * i:3 * i + 3, 6:8]
            px = (uv * [tex.shape[1], tex.shape[0]]).astype(int)
            px = px.clip(0, [tex.shape[1] - 1, tex.shape[0] - 1])
            canvas[y:Y, x:X][mask] = (tex[px[:, 1], px[:, 0]] * (weights @ shade[3 * i:3 * i + 3])[:, None]).clip(0, 255)
    return canvas


def main():
    args = sys.argv[1:]
    out = Path(args.pop(0))
    quick = '--quick' in args
    if quick:
        args.remove('--quick')
    old = None
    if '--from' in args:
        i = args.index('--from')
        old = Path(args[i + 1])
        del args[i:i + 2]
    size, cards = 400, []
    for item in args:
        kind, name = item.split(':')
        base = ROOT / 'assets/.local/CapsuleRun' / kind
        folder = base / 'models' if quick else base / 'baked/models'
        if old and '--old' not in name:
            a = json.loads((old / kind / 'models' / (name + '.json')).read_text())
            b = json.loads((folder / (name + '.json')).read_text())
            gap = max(abs(x - y) for key in ('size', 'centre') for x, y in zip(a[key], b[key]))
            print(name, a['tris'], '->', b['tris'], 'MOVED %.2f %s %s / %s %s' % (gap, a['size'], a['centre'], b['size'], b['centre']) if gap > .02 else '')
        parts = load(folder, name, quick)
        # the game's front is +Z here
        pair = np.hstack([render(parts, 28, 20, size), render(parts, 212, 20, size)])
        cv2.putText(pair, name, (8, 22), 0, .65, (255, 255, 255), 1, cv2.LINE_AA)
        cards.append(pair)
    cols = 2
    while len(cards) % cols:
        cards.append(np.full_like(cards[0], 70))
    cv2.imwrite(str(out), np.vstack([np.hstack(cards[i:i + cols]) for i in range(0, len(cards), cols)]), [cv2.IMWRITE_JPEG_QUALITY, 90])


if __name__ == '__main__':
    main()

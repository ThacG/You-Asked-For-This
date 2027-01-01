"""Pictures of the exported meshes beside their crop: review/<Name>.jpg shows the picture, then the model from the front right, the back
left, the front, the side and above, and cut open for models one can walk into. See go.py."""
import json
import sys
from pathlib import Path
import cv2
import numpy as np

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
GLOWS = {'Glow_warm': (120, 205, 255), 'Glow_red': (50, 50, 235), 'Glow_yellow': (60, 200, 255), 'Glow_cyan': (240, 200, 90), 'Glow_mint': (170, 220, 120), 'Glow_pink': (180, 130, 240)}
CUT = {'BaseDome': 0, 'SeaDome': 0, 'SunkenShip': None, 'ShipStern': None}   # y where the front is taken away; None: only from above


def load(out, name, quick):
    path = out / ('models' if quick else 'baked/models') / name
    meta = json.loads(path.with_suffix('.json').read_text())
    z = np.load(path.with_suffix('.npz'))
    parts = []
    for part in z.files:
        data = z[part].copy()
        data[:, :3] += meta['parts'][part]['centre']
        if part != 'Body':
            tex = np.full((4, 4, 3), GLOWS.get(part, (235, 225, 205)), np.uint8)
            data[:, 6:8] = .5
        elif quick:
            sys.path[:0] = [str(HERE.parent / 'boss_desk')]
            import palette
            made = meta['made']
            colours = np.array([list(bytes.fromhex(palette.SWATCHES[t.split(':')[0]][0]))[::-1] for t in made['names']], np.uint8)
            data[:, 6] = (np.repeat(made['faces'], 3) + .5) / len(colours)
            data[:, 7] = 0
            tex = np.tile(colours, (len(colours), 1, 1))
        else:
            tex = cv2.imread(str(out / 'baked/textures' / (meta['sheet'] + '_color.png')))
        parts.append((data, tex, part))
    return parts


def render(parts, turn, elev, size=640, zoom=1.):
    a, b = np.radians([turn, elev])
    front = np.array([np.sin(a) * np.cos(b), np.sin(b), np.cos(a) * np.cos(b)])
    right = np.array([np.cos(a), 0, -np.sin(a)])
    up = np.cross(front, right)
    matrix = np.array([right, -up, front]).T
    q = np.concatenate([d[:, :3] for d, *_ in parts]) @ matrix
    scale = .92 * zoom * size / max(np.ptp(q[:, :2], axis=0))
    centre = (q.max(0) + q.min(0)) / 2
    canvas = np.full((size, size, 3), 205, np.uint8)
    depth = np.full((size, size), -1e8)
    light = front * .49 + up * .74 - right * .47
    for data, tex, part in sorted(parts, key=lambda p: p[2] == 'Glass'):
        clear = part == 'Glass'
        pts = (data[:, :3] @ matrix - centre) * scale + size / 2
        shade = np.ones(len(data)) if part.startswith('Glow') else .62 + .6 * np.maximum(data[:, 3:6] @ light, 0)
        tris = pts.reshape(-1, 3, 3)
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
            weights = np.stack([1 - u[mask] - w[mask], u[mask], w[mask]], axis=1)
            if clear:
                canvas[y:Y, x:X][mask] = (canvas[y:Y, x:X][mask] * .72 + np.array([255, 240, 215]) * .28 * (weights @ shade[3 * i:3 * i + 3])[:, None]).clip(0, 255)
                continue
            buf[mask] = z[mask]
            uv = (weights @ data[3 * i:3 * i + 3, 6:8] * [tex.shape[1], tex.shape[0]]).astype(int)
            rgb = tex[uv[:, 1].clip(0, tex.shape[0] - 1), uv[:, 0].clip(0, tex.shape[1] - 1)] * (weights @ shade[3 * i:3 * i + 3])[:, None]
            canvas[y:Y, x:X][mask] = rgb.clip(0, 255)
    return canvas


def crop(book, name, size=640):
    row = book['models'][name]
    x, y, X, Y = row['px']
    ref = cv2.imread(str(ROOT / 'assets/previews' / row.get('picture', book['picture'])))[y:Y, x:X]
    k = .95 * size / max(ref.shape[:2])
    ref = cv2.resize(ref, None, fx=k, fy=k, interpolation=cv2.INTER_CUBIC)
    card = np.full((size, size, 3), 205, np.uint8)
    h, w = ref.shape[:2]
    card[(size - h) // 2:(size - h) // 2 + h, (size - w) // 2:(size - w) // 2 + w] = ref
    return card


def whole(layout, out, n, quick):
    """A model with its moving parts where the game puts them."""
    parts = load(out, n, quick)
    for item in layout.get(n, {}).get('moving', []):
        if (out / ('models' if quick else 'baked/models') / (item['name'] + '.npz')).exists():
            x, y, z = item['at']
            for data, tex, part in load(out, item['name'], quick):
                data[:, :3] += [x, z, -y]
                parts.append((data, tex, part))
    return parts


def compare(place, names, quick=False, size=640):
    home = HERE.parent / place.lower()
    out = ROOT / 'assets/.local/CapsuleRun' / place
    book = json.loads((home / 'sheet.json').read_text())
    layout = json.loads((home / f'{place.lower()}.json').read_text())
    (out / 'review').mkdir(parents=True, exist_ok=True)
    for n in names:
        parts = whole(layout, out, n, quick)
        p = np.concatenate([d[:, :3] for d, *_ in parts])
        turn = book['models'][n].get('turn', 28)
        cards = [crop(book, n, size)] + [render(parts, t, h, size) for t, h in ((turn, 16), (turn + 180, 18), (0, 3), (90, 3), (20, 70))]
        if n in CUT:
            for t, h in ((0, 14), (180, 14)) if CUT[n] is not None else ((90, 35), (-60, 40)):
                inside = []
                for data, tex, part in parts:
                    y = -data[:, 2].reshape(-1, 3).mean(1)
                    keep = np.ones(len(y), bool) if CUT[n] is None else (y > CUT[n] if t == 0 else y < CUT[n])
                    if keep.any():
                        inside.append((data.reshape(-1, 3, data.shape[1])[keep].reshape(-1, data.shape[1]), tex, part))
                cards.append(render(inside, t, h, size))
        while len(cards) % 3:
            cards.append(np.full((size, size, 3), 205, np.uint8))
        card = np.vstack([np.hstack(cards[i:i + 3]) for i in range(0, len(cards), 3)])
        cv2.putText(card, n, (8, 22), cv2.FONT_HERSHEY_SIMPLEX, .7, (20, 20, 20), 2, cv2.LINE_AA)
        cv2.imwrite(str(out / 'review' / (n + '.jpg')), card, [cv2.IMWRITE_JPEG_QUALITY, 92])
        print(n, sum(len(d) for d, *_ in parts) // 3, 'size x,y,z', np.round(np.ptp(p, axis=0)[[0, 2, 1]], 1).tolist(), 'x', np.round([p[:, 0].min(), p[:, 0].max()], 1).tolist(),
              'y', np.round([-p[:, 2].max(), -p[:, 2].min()], 1).tolist(), 'z', np.round([p[:, 1].min(), p[:, 1].max()], 1).tolist(), flush=True)

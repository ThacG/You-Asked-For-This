"""Orthographic proofs of the exported meshes beside their crop: review/<Name>.jpg, and review/all.jpg with one row a model."""
import json, sys
from pathlib import Path
import cv2
import numpy as np

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
BOOK = json.loads((HERE / 'sheet.json').read_text())
GLOW = {"warm": "FFD79A", "mint": "5FE0AE", "cyan": "46B4E8", "pink": "E86AB0", "yellow": "F5B838"}   # about as bright as Neon makes them


def bgr(hexa):
    return np.array(list(bytes.fromhex(hexa))[::-1], np.uint8)


def load(out, name, quick):
    path = out / ('models' if quick else 'baked/models') / name
    meta = json.loads(path.with_suffix('.json').read_text())
    z = np.load(path.with_suffix('.npz'))
    parts = []
    for part in z.files:
        data = z[part].copy()
        data[:, :3] += meta['parts'][part]['centre']
        lit = 0
        if part.startswith('Glow') or part == 'Glass':
            tex = np.full((4, 4, 3), bgr(GLOW[part[5:]] if part != 'Glass' else 'CFEFFF'), np.uint8)
            data[:, 6:8] = .5
            lit = part.startswith('Glow')
        elif quick:
            sys.path[:0] = [str(HERE.parent / 'boss_desk'), str(HERE.parent / 'city'), str(ROOT / 'scripts/materials'), str(HERE)]
            import palette, paints  # noqa: F401
            made = meta['made']
            colors = np.array([bgr(palette.SWATCHES[t.split(':')[0]][0]) for t in made['names']])
            data[:, 6] = np.repeat(made['faces'], 3) / len(colors) + .0001
            data[:, 7] = 0
            tex = np.tile(colors, (len(colors), 1, 1))
        else:
            tex = cv2.imread(str(out / 'baked/textures' / (meta['sheet'] + '_color.png')))
        parts.append((data, tex, lit, part == 'Glass'))
    return parts


def render(parts, turn, elev, size=640):
    a, b = np.radians([turn, elev])
    front = np.array([np.sin(a) * np.cos(b), np.sin(b), np.cos(a) * np.cos(b)])
    right = np.array([np.cos(a), 0, -np.sin(a)])
    up = np.cross(front, right)
    matrix = np.array([right, -up, front]).T
    q = np.concatenate([p[0][:, :3] for p in parts]) @ matrix
    scale = .92 * size / max(np.ptp(q[:, :2], axis=0))
    center = (q.max(0) + q.min(0)) / 2
    canvas = np.full((size, size, 3), 205, np.uint8)
    depth = np.full((size, size), -1e8)
    light = front * .49 + up * .74 - right * .47
    for data, tex, lit, clear in sorted(parts, key=lambda p: p[3]):
        pts = (data[:, :3] @ matrix - center) * scale + size / 2
        shade = np.ones(len(data)) if lit else .67 + .55 * np.maximum(data[:, 3:6] @ light, 0)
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
            if not clear:
                buf[mask] = z[mask]
            weights = np.stack([1 - u[mask] - w[mask], u[mask], w[mask]], axis=1)
            uv = (weights @ data[3 * i:3 * i + 3, 6:8] * len(tex)).astype(int).clip(0, len(tex) - 1)
            rgb = tex[uv[:, 1], uv[:, 0]] * (weights @ shade[3 * i:3 * i + 3])[:, None]
            if clear:
                rgb = rgb * .3 + canvas[y:Y, x:X][mask] * .7
            canvas[y:Y, x:X][mask] = rgb.clip(0, 255)
    return canvas


def crop(name, size=640):
    x, y, X, Y = BOOK['models'][name]['px']
    ref = cv2.imread(str(ROOT / 'assets/previews' / BOOK['picture']))[y:Y, x:X]
    k = .93 * size / max(ref.shape[:2])
    ref = cv2.resize(ref, None, fx=k, fy=k, interpolation=cv2.INTER_CUBIC)
    card = np.full((size, size, 3), 205, np.uint8)
    h, w = ref.shape[:2]
    card[(size - h) // 2:(size - h) // 2 + h, (size - w) // 2:(size - w) // 2 + w] = ref
    return card


def compare(names, out, quick=False, size=480):
    (out / 'review').mkdir(parents=True, exist_ok=True)
    rows = []
    for n in names:
        parts = load(out, n, quick)
        p = np.concatenate([part[0][:, :3] for part in parts])
        turn = BOOK['models'][n].get('turn', 28)
        cards = [crop(n, size)] + [render(parts, t, h, size) for t, h in ((turn, 16), (0, 4), (90, 6), (208, 25))]
        card = np.hstack(cards)
        cv2.putText(card, n, (8, 22), cv2.FONT_HERSHEY_SIMPLEX, .7, (20, 20, 20), 2, cv2.LINE_AA)
        cv2.imwrite(str(out / 'review' / (n + '.jpg')), card, [cv2.IMWRITE_JPEG_QUALITY, 92])
        rows.append(cv2.resize(card, (1600, 320), interpolation=cv2.INTER_AREA))
        print(n, len(p) // 3, 'x', np.round([p[:, 0].min(), p[:, 0].max()], 1).tolist(), 'front..back', np.round([-p[:, 2].max(), -p[:, 2].min()], 1).tolist(),
              'z', np.round([p[:, 1].min(), p[:, 1].max()], 1).tolist(), flush=True)
    for i in range(0, len(rows), 5):
        cv2.imwrite(str(out / 'review' / f'all{i // 5}.jpg'), np.vstack(rows[i:i + 5]), [cv2.IMWRITE_JPEG_QUALITY, 90])

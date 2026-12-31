"""Orthographic proofs of Candyland of the exported meshes beside their crop: review/<Name>.jpg (picture, front right, back left, front, above, inside)."""
import json, sys
from pathlib import Path
import cv2
import numpy as np

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
BOOK = json.loads((HERE / 'sheet.json').read_text())
LAYOUT = json.loads((HERE / 'candy.json').read_text())
CUT = {'SweetFactory': -6, 'GingerHouse': -4}


def load(out, name, quick):
    path = out / ('models' if quick else 'baked/models') / name
    meta = json.loads(path.with_suffix('.json').read_text())
    z = np.load(path.with_suffix('.npz'))
    parts = []
    for part in z.files:
        data = z[part].copy()
        data[:, :3] += meta['parts'][part]['centre']
        if part == 'Glass':
            tex = np.full((4, 4, 3), (240, 225, 200), np.uint8)
            data[:, 6:8] = .25
        elif part.startswith('Glow'):
            tex = np.full((4, 4, 3), (60, 175, 250) if part == 'Glow_yellow' else (130, 215, 255), np.uint8)
            data[:, 6:8] = .5
        elif quick:
            sys.path[:0] = [str(HERE.parent / 'boss_desk'), str(HERE.parent / 'city'), str(ROOT / 'scripts/materials')]
            import palette, paints  # noqa: F401
            made = meta['made']
            colors = np.array([list(bytes.fromhex(palette.SWATCHES[t.split(':')[0]][0]))[::-1] for t in made['names']], np.uint8)
            data[:, 6] = np.repeat(made['faces'], 3) / len(colors) + .0001
            data[:, 7] = 0
            tex = np.tile(colors, (len(colors), 1, 1))
        else:
            tex = cv2.imread(str(out / 'baked/textures' / (meta['sheet'] + '_color.png')))
        parts.append((data, tex))
    return parts


def render(parts, turn, elev, size=640, want=None):
    a, b = np.radians([turn, elev])
    front = np.array([np.sin(a) * np.cos(b), np.sin(b), np.cos(a) * np.cos(b)])
    right = np.array([np.cos(a), 0, -np.sin(a)])
    up = np.cross(front, right)
    matrix = np.array([right, -up, front]).T
    q = np.concatenate([d[:, :3] for d, t in parts]) @ matrix
    scale = .92 * size / max(np.ptp(q[:, :2], axis=0))
    center = (q.max(0) + q.min(0)) / 2
    canvas = np.full((size, size, 3), 205, np.uint8)
    depth = np.full((size, size), -1e8)
    light = front * .49 + up * .74 - right * .47
    for data, tex in sorted(parts, key=lambda p: (p[0][:, 6] == .25).all()):
        glass = bool((data[:, 6] == .25).all() and (data[:, 7] == .25).all())
        pts = (data[:, :3] @ matrix - center) * scale + size / 2
        shade = .67 + .55 * np.maximum(data[:, 3:6] @ light, 0)
        if (data[:, 6] == .5).all():
            shade = np.ones(len(data))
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
            if not glass:
                buf[mask] = z[mask]
            weights = np.stack([1 - u[mask] - w[mask], u[mask], w[mask]], axis=1)
            uv = (weights @ data[3 * i:3 * i + 3, 6:8] * len(tex)).astype(int).clip(0, len(tex) - 1)
            rgb = tex[uv[:, 1], uv[:, 0]] * (weights @ shade[3 * i:3 * i + 3])[:, None]
            canvas[y:Y, x:X][mask] = (rgb.clip(0, 255) * .22 + canvas[y:Y, x:X][mask] * .78) if glass else rgb.clip(0, 255)
    return canvas


def crop(name, size=640):
    row = BOOK['models'][name]
    x, y, X, Y = row['px']
    ref = cv2.imread(str(ROOT / 'assets/previews' / BOOK['picture']))[y:Y, x:X]
    k = .93 * size / max(ref.shape[:2])
    ref = cv2.resize(ref, None, fx=k, fy=k, interpolation=cv2.INTER_CUBIC)
    card = np.full((size, size, 3), 205, np.uint8)
    h, w = ref.shape[:2]
    card[(size - h) // 2:(size - h) // 2 + h, (size - w) // 2:(size - w) // 2 + w] = ref
    return card


def compare(names, out, quick=False, size=520, views=((28, 16), (210, 18), (0, 3), (20, 70))):
    (out / 'review').mkdir(parents=True, exist_ok=True)
    for n in names:
        parts = load(out, n, quick)
        p = np.concatenate([d[:, :3] for d, t in parts])
        cards = [crop(n, size)] + [render(parts, t, h, size) for t, h in views]
        if n in CUT:
            inside = []
            for data, tex in parts:
                keep = -data[:, 2].reshape(-1, 3).mean(1) > CUT[n]
                if keep.any():
                    inside.append((data.reshape(-1, 3, data.shape[1])[keep].reshape(-1, data.shape[1]), tex))
            cards.append(render(inside, 0, 16, size))
        while len(cards) % 3:
            cards.append(np.full((size, size, 3), 205, np.uint8))
        card = np.vstack([np.hstack(cards[i:i + 3]) for i in range(0, len(cards), 3)])
        cv2.putText(card, n, (8, 22), cv2.FONT_HERSHEY_SIMPLEX, .7, (20, 20, 20), 2, cv2.LINE_AA)
        cv2.imwrite(str(out / 'review' / (n + '.jpg')), card, [cv2.IMWRITE_JPEG_QUALITY, 92])
        print(n, len(p) // 3, 'size x,y,z', np.round(np.ptp(p, axis=0)[[0, 2, 1]], 1).tolist(),
              'x', np.round([p[:, 0].min(), p[:, 0].max()], 1).tolist(), 'y', np.round([-p[:, 2].max(), -p[:, 2].min()], 1).tolist(), 'z0', round(float(p[:, 1].min()), 2), flush=True)


def sheet(names, out, name, size=330, wide=3):
    """Crop beside the three-quarter view, several models on one picture."""
    rows = []
    for n in names:
        card = np.hstack([crop(n, size), render(load(out, n, not (out / 'baked/models' / (n + '.json')).exists()), 28, 16, size)])
        cv2.putText(card, n, (6, 20), cv2.FONT_HERSHEY_SIMPLEX, .6, (20, 20, 20), 2, cv2.LINE_AA)
        rows.append(card)
    while len(rows) % wide:
        rows.append(np.full_like(rows[0], 205))
    cv2.imwrite(str(out / 'review' / (name + '.jpg')), np.vstack([np.hstack(rows[i:i + wide]) for i in range(0, len(rows), wide)]), [cv2.IMWRITE_JPEG_QUALITY, 90])


if __name__ == '__main__':
    from go import OUT
    args = sys.argv[1:]
    sheet(args[1:], OUT, args[0])

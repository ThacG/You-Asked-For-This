"""Orthographic proofs of the exported meshes beside their crop: review/<Name>.jpg (picture, front right, front, down from the top, the underside, above)."""
import json, sys
from pathlib import Path
import cv2
import numpy as np

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
BOOK = json.loads((HERE / 'sheet.json').read_text())
LAYOUT, CUT = {}, {}


def load(out, name, quick):
    path = out / ('models' if quick else 'baked/models') / name
    meta = json.loads(path.with_suffix('.json').read_text())
    z = np.load(path.with_suffix('.npz'))
    parts = []
    for part in z.files:
        data = z[part].copy()
        data[:, :3] += meta['parts'][part]['centre']
        if part.startswith('Glass'):
            tex = np.full((4, 4, 3), (236, 214, 190), np.uint8)
            data[:, 6:8] = .25
        elif part.startswith('Glow'):
            tex = np.full((4, 4, 3), (130, 215, 255), np.uint8)
            data[:, 6:8] = .5
        elif quick:
            sys.path[:0] = [str(HERE.parent / 'boss_desk'), str(HERE.parent / 'city'), str(ROOT / 'scripts/materials')]
            import palette, paints  # noqa: F401
            sys.path.insert(1, str(HERE.parent / 'cavern'))
            import hues
            hues.add()
            made = meta['made']
            colors = np.array([list(bytes.fromhex(palette.SWATCHES[t.split(':')[0]][0]))[::-1] for t in made['names']], np.uint8)
            data[:, 6] = np.repeat(made['faces'], 3) / len(colors) + .0001
            data[:, 7] = 0
            tex = np.tile(colors, (len(colors), 1, 1))
        else:
            tex = cv2.imread(str(out / 'baked/textures' / (meta['sheet'] + '_color.png')))
        parts.append((data, tex))
    return parts


def render(parts, turn, elev, size=640, frame=False):
    wide, size = size if frame else (size, size)
    a, b = np.radians([turn, elev])
    front = np.array([np.sin(a) * np.cos(b), np.sin(b), np.cos(a) * np.cos(b)])
    right = np.array([np.cos(a), 0, -np.sin(a)])
    up = np.cross(front, right)
    matrix = np.array([right, -up, front]).T
    q = np.concatenate([d[:, :3] for d, t in parts]) @ matrix
    scale = .92 * size / max(np.ptp(q[:, :2], axis=0))
    center = (q.max(0) + q.min(0)) / 2
    middle = np.array([size / 2, size / 2, 0])
    if frame:
        scale, center, middle = 1, 0, np.array([wide / 2, size / 2, 0])
    canvas = np.full((size, wide, 3), 205, np.uint8)
    depth = np.full((size, wide), -1e8)
    light = front * .49 + up * .74 - right * .47
    for data, tex in parts:
        pts = (data[:, :3] @ matrix - center) * scale + middle
        shade = .67 + .55 * np.maximum(data[:, 3:6] @ light, 0)
        if (data[:, 6] == .5).all():
            shade = np.ones(len(data))
        tris = pts.reshape(-1, 3, 3)
        low = np.floor(tris.min(1)).astype(int).clip(0, [wide, size, 10**6])
        high = np.ceil(tris.max(1)).astype(int).clip(0, [wide, size, 10**6])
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
            uv = (weights @ data[3 * i:3 * i + 3, 6:8] * len(tex)).astype(int).clip(0, len(tex) - 1)
            rgb = tex[uv[:, 1], uv[:, 0]] * (weights @ shade[3 * i:3 * i + 3])[:, None]
            if (data[3 * i, 6:8] == .25).all():                  # glass: what is behind it shows
                rgb = rgb * .3 + canvas[y:Y, x:X][mask] * .7
            canvas[y:Y, x:X][mask] = rgb.clip(0, 255)
    return canvas


def eye(parts, at, look, size=(960, 600), field=70):
    """What a player sees: the flight between its two walls, with somebody 5.5 tall on it."""
    grey = []

    def quad(a, b, c, d, tone):
        p = np.array([a, b, c, a, c, d], float)
        n = np.cross(p[1] - p[0], p[2] - p[0])
        q = np.concatenate([p, np.tile(n / np.linalg.norm(n), (6, 1)), np.full((6, 2), .1)], 1)
        grey.append((q, np.full((4, 4, 3), tone, np.uint8)))
    for z in range(-24, 20, 4):                               # the walls, in pieces so that none lies behind the eye as a whole
        for y in range(-1, 30, 4):
            quad((-8.51, y, z + 4), (-8.51, y, z), (-8.51, y + 4, z), (-8.51, y + 4, z + 4), 150)
            quad((8.51, y, z), (8.51, y, z + 4), (8.51, y + 4, z + 4), (8.51, y + 4, z), 150)
    for x, i in ((2.5, 6), (-3, 13)):                         # two people as boxes: legs, body, head
        z = 16 - (i - .4) * 32 / 18
        for w, d, y0, y1, tone in ((2, 1, 0, 2, (60, 90, 40)), (2, 1, 2, 4, (30, 120, 240)), (4, .9, 2.1, 4, (30, 120, 240)), (1.2, 1.2, 4, 5.3, (60, 200, 250))):
            c = np.array([[sx * w / 2 + x, i + yy, z + sz * d / 2] for yy in (y0, y1) for sx, sz in ((-1, 1), (1, 1), (1, -1), (-1, -1))])
            for q in ((0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7), (4, 5, 6, 7)):
                quad(*[c[k] for k in q], tone)
    at, look = np.array(at, float), np.array(look, float)
    back = (at - look) / np.linalg.norm(at - look)
    right = np.cross((0, 1, 0), back)
    right /= np.linalg.norm(right)
    up = np.cross(back, right)
    w, h = size
    f = w / 2 / np.tan(np.radians(field) / 2)
    out = []
    for data, tex in grey + parts:
        tris = data.reshape(-1, 3, data.shape[1])
        v = (tris[:, :, :3] - at) @ np.array([right, up, back]).T
        ok = (v[:, :, 2] < -.6).all(1)
        tris, v = tris[ok].copy(), v[ok]
        if not len(tris):
            continue
        far = -v[:, :, 2]
        tris[:, :, :3] = np.stack([v[:, :, 0] / far * f, v[:, :, 1] / far * f, 1000 / far], 2)
        out.append((tris.reshape(-1, data.shape[1]), tex))
    return render(out, 0, 0, size, frame=True)


def crop(name, size=640):
    row = BOOK['models'][name]
    x, y, X, Y = row['px']
    ref = cv2.imread(str(ROOT / 'assets/previews' / row['picture']))[y:Y, x:X]
    k = .93 * size / max(ref.shape[:2])
    ref = cv2.resize(ref, None, fx=k, fy=k, interpolation=cv2.INTER_CUBIC)
    card = np.full((size, size, 3), 205, np.uint8)
    h, w = ref.shape[:2]
    card[(size - h) // 2:(size - h) // 2 + h, (size - w) // 2:(size - w) // 2 + w] = ref
    return card


def whole(out, n, quick):
    """A model with its moving parts where the game puts them."""
    parts = load(out, n, quick)
    where = 'baked/models' if not quick else 'models'
    for item in LAYOUT.get(n, {}).get('moving', []):
        if (out / where / (item['name'] + '.npz')).exists():
            x, y, z = item['at']
            for data, tex in load(out, item['name'], quick):
                data[:, :3] += [x, z, -y]
                parts.append((data, tex))
    return parts


def compare(names, out, quick=False, size=640, views=((28, 22), (0, 24), (180, 48), (205, -14), (0, 80))):
    (out / 'review').mkdir(parents=True, exist_ok=True)
    for n in names:
        parts = whole(out, n, quick)
        p = np.concatenate([d[:, :3] for d, t in parts])
        turned = list(views)
        cards = [crop(n, size)] + [render(parts, t, h, size) for t, h in turned]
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
        for tag, a, b in (('up', (0, 5.2, 21), (0, 11, 0)), ('down', (0, 22.8, -18.5), (0, 8, 4))):
            cv2.imwrite(str(out / 'review' / f'{n}_{tag}.jpg'), eye(parts, a, b), [cv2.IMWRITE_JPEG_QUALITY, 90])
        cv2.imwrite(str(out / 'review' / (n + '.jpg')), card, [cv2.IMWRITE_JPEG_QUALITY, 92])
        print(n, len(p) // 3, 'size x,y,z', np.round(np.ptp(p, axis=0)[[0, 2, 1]], 1).tolist(),
              'x', np.round([p[:, 0].min(), p[:, 0].max()], 1).tolist(), 'y', np.round([-p[:, 2].max(), -p[:, 2].min()], 1).tolist(), 'z0', round(float(p[:, 1].min()), 2), flush=True)

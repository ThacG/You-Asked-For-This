"""review/<Name>.jpg: the picture, then the model as in the picture, from behind, the front, both sides, above and below, all of it with its baked surface."""
import json
import sys
from pathlib import Path
import cv2
import numpy as np

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / 'moon'))
import review as moon  # noqa: E402

VIEWS = ((None, 14), (180, 16), (0, 2), (90, 2), (-90, 2), (20, 72), (25, -50))
SMOOTH = '''uv = weights @ data[3 * i:3 * i + 3, 6:8] * [tex.shape[1], tex.shape[0]] - .5
            xy = np.pad(uv, ((0, -len(uv) % 64), (0, 0))).reshape(-1, 64, 2).astype('f')
            rgb = cv2.remap(tex, xy, None, cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE).reshape(-1, 3)[:len(uv)].astype('f') * (weights @ shade[3 * i:3 * i + 3])[:, None]'''
MORE = {'GearStampGiant': ((25, -62), (20, -24)), 'GearStampHand': ((25, -62), (20, -24)), 'GearStapler': ((118, 20), (-60, 20))}
TURNED = {'GearStapler', 'GearHook', 'GearClip'}


def load(out, name, quick):
    """As it was modelled, upright and from the front, whatever FIT did with it."""
    parts = moon.load(out, name, quick)
    back = {'GearStapler': np.diag([-1., 1, -1]), 'GearHook': np.array([[1., 0, 0], [0, 0, 1], [0, -1, 0]]), 'GearClip': np.array([[1., 0, 0], [0, 0, 1], [0, -1, 0]])}
    done = []
    for data, tex, part in parts:
        if name in back and not quick:
            data[:, :3], data[:, 3:6] = data[:, :3] @ back[name].T, data[:, 3:6] @ back[name].T
        done.append((data, tex, 'Glass' if part == 'Ice' else part))
    return done


def block(c, s, tone=(168, 166, 164)):
    """A grey box of an avatar, to see how something sits."""
    c, s, out = np.array(c, 'f'), np.array(s, 'f') / 2, []
    for ax in range(3):
        for d in (-1, 1):
            n = np.zeros(3)
            n[ax] = d
            u, v = np.roll(n, 1), np.roll(n, 2)
            if np.cross(u, v) @ n < 0:
                u, v = v, u
            q = [c + (n + a * u + b * v) * s for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
            out += [np.r_[q[i], n, .5, .5, 0, 0, 0] for i in (0, 1, 2, 0, 2, 3)]
    return np.array(out, 'f'), np.full((4, 4, 3), tone, np.uint8), 'Body'


def avatar(k=1.):
    """R15 in studs around its root. k: larger."""
    rows = [((0, 0, 0), (2, 2, 1)), ((0, 1.65, 0), (1.2, 1.2, 1.2))] + [((s * 1.5, 0, 0), (1, 2, 1)) for s in (-1, 1)] + [((s * .5, -2, 0), (.96, 2, 1)) for s in (-1, 1)]
    return [block(np.array(c) * k, np.array(s) * k) for c, s in rows]


def compare(out, book, names, quick=False, size=620):
    (out / 'review').mkdir(parents=True, exist_ok=True)
    import inspect
    code = inspect.getsource(moon.render)
    a, b = code.index('uv = (weights'), code.index('            canvas[y:Y, x:X][mask] = rgb')
    code = code[:a] + SMOOTH + '\n' + code[b:]                                # pixels flow into each other, as they do in Roblox
    exec(code.replace('* .72 + np.array([255, 240, 215]) * .28', '* .45 + np.array([230, 208, 159]) * .55'), moon.__dict__)      # the film is as clear as stage.py makes it
    for n in names:
        parts = load(out, n, quick)
        p = np.concatenate([d[:, :3] for d, *_ in parts])
        cards = [moon.crop(book, n, size)]
        extra = []
        if n == 'GearWrapWorn':
            k = 2 if quick else 1
            extra = avatar(k)
            if quick:
                for d, *_ in extra:
                    d[:, 1] += 4.9
        for t, h in VIEWS + MORE.get(n, ()):
            cards.append(moon.render(parts + extra, book['models'][n].get('turn', 28) if t is None else t, h, size))
        while len(cards) % 3:
            cards.append(moon.render(parts, -35, 25, size))
        card = np.vstack([np.hstack(cards[i:i + 3]) for i in range(0, len(cards), 3)])
        cv2.putText(card, n, (8, 22), cv2.FONT_HERSHEY_SIMPLEX, .7, (20, 20, 20), 2, cv2.LINE_AA)
        cv2.imwrite(str(out / 'review' / (n + '.jpg')), card, [cv2.IMWRITE_JPEG_QUALITY, 93])
        print(n, sum(len(d) for d, *_ in parts) // 3, 'x,y,z', np.round(np.ptp(p, axis=0)[[0, 2, 1]], 2).tolist(), flush=True)

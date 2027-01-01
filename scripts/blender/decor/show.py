"""review/<Name>.jpg: the picture, then the model as in the picture and from every side, with what moves put in its place."""
import inspect
import sys
from pathlib import Path
import cv2
import numpy as np

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE.parent / 'moon'), str(HERE.parent / 'gear')]
import importlib.util  # noqa: E402
spec = importlib.util.spec_from_file_location('gearshow', HERE.parent / 'gear/show.py')      # the other show.py
gear = importlib.util.module_from_spec(spec)
spec.loader.exec_module(gear)
moon = gear.moon
VIEWS = ((None, 12), (180, 14), (0, 2), (90, 2), (-90, 2), (20, 60), (25, -45), (-40, 20))
BLOBS = ((0, 5.9, .9, 0), (-.75, 4.6, .62, .2), (.8, 5.0, .55, -.1), (-.1, 5.35, .36, .5), (-.55, 6.6, .36, 0))      # x, height, size, depth, large model


def load(out, book, name, quick, fit):
    """The model and what moves on it, all in the size they were modelled in."""
    parts = []
    for n in [name] + book['models'][name].get('with', []):
        k = 1 if quick else fit[n]
        for data, tex, part in moon.load(out, n, quick):
            data = data.copy()
            data[:, :3] *= k
            if n == 'DecorLavaBlob' and name != n:
                for x, z, s, y in BLOBS:
                    more = data.copy()
                    more[:, :3] = (data[:, :3] - [0, .5, 0]) * s * 1.5 + [x, z, y]
                    parts.append((more, tex, part))
                continue
            parts.append((data, tex, part))
    return parts


def compare(out, book, names, quick, fit, size=560):
    (out / 'review').mkdir(parents=True, exist_ok=True)
    code = inspect.getsource(moon.render)
    a, b = code.index('uv = (weights'), code.index('            canvas[y:Y, x:X][mask] = rgb')
    code = (code[:a] + gear.SMOOTH + '\n' + code[b:]).replace('* .72 + np.array([255, 240, 215]) * .28', '* .5 + np.array([8, 66, 250]) * .5')      # the game colours the glass orange
    exec(code, moon.__dict__)
    for n in names:
        parts = load(out, book, n, quick, fit)
        cards = [moon.crop(book, n, size)] + [moon.render(parts, book['models'][n]['turn'] if t is None else t, h, size) for t, h in VIEWS]
        card = np.vstack([np.hstack(cards[i:i + 3]) for i in range(0, 9, 3)])
        cv2.putText(card, n, (8, 22), cv2.FONT_HERSHEY_SIMPLEX, .7, (20, 20, 20), 2, cv2.LINE_AA)
        cv2.imwrite(str(out / 'review' / (n + '.jpg')), card, [cv2.IMWRITE_JPEG_QUALITY, 92])
        print(n, sum(len(d) for d, *_ in parts) // 3, 'triangles with what moves on it', flush=True)


def page(out, names, file='all.jpg', size=480):
    """All of them on one page: the picture on the left and the model on the right."""
    rows = []
    for n in names:
        im = cv2.imread(str(out / 'review' / (n + '.jpg')))
        rows.append(cv2.resize(im[:560, :1120], (size * 2, size)))
    while len(rows) % 2:
        rows.append(np.full_like(rows[0], 200))
    cv2.imwrite(str(out / 'review' / file), np.vstack([np.hstack(rows[i:i + 2]) for i in range(0, len(rows), 2)]))

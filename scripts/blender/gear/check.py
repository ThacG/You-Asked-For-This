"""Triangle limits, faces that look the wrong way, pieces turned inside out, loose pieces, and that the baked model is the same form
in its real size. See go.py --audit."""
import json
import sys
from pathlib import Path
import numpy as np

HERE = Path(__file__).resolve().parent
sys.path.append(str(HERE.parents[1] / 'quality'))
sys.path.insert(0, str(HERE.parent / 'moon'))
import gate  # noqa: E402
from audit import inverted  # noqa: E402


def run(out, book, names, sizes):
    ok = True
    wanted = json.loads((HERE / 'gear.json').read_text())
    for n in names:
        p, r = gate.points('Gear', n)
        flat = p.reshape(-1, 3, 3)
        face = np.cross(flat[:, 1] - flat[:, 0], flat[:, 2] - flat[:, 0])
        wrong = int(((face * r[:, :3].reshape(-1, 3, 3).sum(1)).sum(1) < 0).sum())
        row, bad = book['models'][n], []
        if len(flat) > row['most']:
            bad.append(('triangles', len(flat), row['most']))
        if wrong:
            bad.append(('wrong faces', wrong))
        turned = [t for t in inverted(flat[:, :, [0, 2, 1]] * [1, -1, 1])]
        loose = [] if row.get('hangs') else gate.floating(p)
        if loose:
            bad.append(('loose', len(loose), loose[:5]))
        meta = json.loads((out / f'baked/models/{n}.json').read_text())
        small = np.array(meta['size'])
        large = np.ptp(p, axis=0) / sizes[n][0]
        if sizes[n][2] == 'down':
            large = large[[0, 2, 1]]
        if np.abs(small - large).max() > .02 * max(1, large.max()):
            bad.append(('size', small.tolist(), large.round(2).tolist()))
        x, y, z = small
        if np.abs(np.array([x, z, y]) - wanted[n]['size']).max() > .15 * max(wanted[n]['size']) and sizes[n][2] != 'down':
            bad.append(('not as large as gear.json says', small.tolist(), wanted[n]['size']))
        ok &= not bad
        print(n, len(flat), 'of', row['most'], 'size', small.round(3).tolist(), 'centre', np.round(meta['centre'], 3).tolist(), 'sheet', meta['sheet'], 'inside out?', turned or '-', bad or 'ok', flush=True)
    return ok

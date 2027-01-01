"""python scripts/blender/decor/go.py [names] [--build|--bake|--look|--quick|--audit|--check]

Builds, bakes and shows the ten old decorations of the shop (set DecorPieces), after assets/previews/Concept_Decor_Models1.png. Without a flag
it builds, bakes and looks. --quick shows them without the bake. They are modelled several times too large, FIT says how many times, and what
moves on a thing has the same number as the thing and keeps its place on it."""
import json
import os
import shutil
import subprocess
import sys
from pathlib import Path
sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
PLACE = 'Decor'
sys.path[:0] = [str(HERE), str(HERE.parent / 'city'), str(ROOT / 'scripts/materials'), str(ROOT / 'scripts/quality')]
import numpy as np  # noqa: E402
import bake, gate, surface  # noqa: E401,E402
import tints  # noqa: E402,F401
import decorpaint, brush  # noqa: E401,E402
OUT = gate.LOCAL / 'CapsuleRun' / PLACE
exe = 'C:/Program Files/Blender Foundation/Blender 5.2/blender.exe'
os.environ.update(BLENDER=exe, PYTHONDONTWRITEBYTECODE='1')
BOOK = json.loads((HERE / 'sheet.json').read_text())
SIZES = {'DecorMug': 6.5, 'DecorBobble': 5., 'DecorLava': 5., 'DecorDeskPlant': 6.4, 'DecorPoster': 4.3, 'DecorCuckoo': 5.6, 'DecorFiling': 7.}
FIT = {n: next(k for s, k in SIZES.items() if n.startswith(s)) for n in BOOK['models']}
original, local_blender = surface.paint, bake.blender


def blender(tmp, review=False, cpu=False):
    old, bake.LOCAL = bake.LOCAL, OUT
    try:
        return local_blender(tmp, review, cpu)
    finally:
        bake.LOCAL = old


def paint(model, baked, out):
    y, x = original(model, baked, out)
    return brush.over(model, out, y, x, decorpaint.painter(model.name, ROOT), surface)


bake.LOCAL = gate.LOCAL                                                # the main folder, also from a worktree
bake.blender, surface.paint = blender, paint


def enter(names):
    """Writes the models into the book of the quality gate, with the piece of the picture they are built after."""
    path = gate.BOOK / f'{PLACE}.json'
    data = json.loads(path.read_text(encoding='utf-8')) if path.exists() else {'models': {}}
    for name in names:
        row = {'picture': BOOK['picture'], **BOOK['models'][name]}
        row.pop('with', None)
        row['box'] = [round(p / d, 5) for p, d in zip(row.pop('px'), BOOK['pixels'][row['picture']] * 2)]
        data['models'].setdefault(name, {}).update(row)
    path.write_text(json.dumps(data, indent=1), encoding='utf-8', newline='\n')


def fit():
    """Makes the baked models as large as they are in the game."""
    for file in sorted((OUT / 'baked/models').glob('*.json')):
        meta = json.loads(file.read_text())
        if meta.get('fit'):
            continue
        k = FIT[file.stem]
        with np.load(file.with_suffix('.npz')) as z:
            blob = {s: a.copy() for s, a in z.items()}
        for a in blob.values():
            a[:, :3] /= k
        for row in [meta, *meta['parts'].values()]:
            row['centre'], row['size'] = ([round(v / k, 5) for v in row[key]] for key in ('centre', 'size'))
        meta['fit'] = k
        np.savez_compressed(file.with_suffix('.npz'), **blob)
        file.write_text(json.dumps(meta))


def audit(names):
    """Triangles, faces that look the wrong way, loose pieces, and the size in the game."""
    sys.path.insert(0, str(HERE.parent / 'moon'))
    from audit import inverted
    wanted, ok = json.loads((HERE / 'decor.json').read_text()), True
    for n in names:
        p, r = gate.points(PLACE, n)
        flat = p.reshape(-1, 3, 3)
        face = np.cross(flat[:, 1] - flat[:, 0], flat[:, 2] - flat[:, 0])
        bad, row = [], BOOK['models'][n]
        wrong = int(((face * r[:, :3].reshape(-1, 3, 3).sum(1)).sum(1) < 0).sum())
        if len(flat) > row['most']:
            bad.append(('triangles', len(flat), row['most']))
        if wrong:
            bad.append(('wrong faces', wrong))
        loose = [] if row.get('hangs') or n.endswith(('Head', 'Bird')) else gate.floating(p)
        if loose:
            bad.append(('loose', len(loose), loose[:4]))
        size = json.loads((OUT / f'baked/models/{n}.json').read_text())['size']
        if np.abs(np.array(size)[[0, 2, 1]] - wanted[n]['size']).max() > .12:
            bad.append(('not as large as decor.json says', size))
        ok &= not bad
        print(n, len(flat), 'size', np.round(size, 2).tolist(), 'inside out?', list(inverted(flat[:, :, [0, 2, 1]] * [1, -1, 1])) or '-', bad or 'ok', flush=True)
    return ok


if __name__ == '__main__':
    flags = {a for a in sys.argv[1:] if a.startswith('--')}
    names = [n for n in sys.argv[1:] if not n.startswith('--')] or list(BOOK['models'])
    (OUT / 'models').mkdir(parents=True, exist_ok=True)
    if not flags or '--build' in flags:
        done = subprocess.run([exe, '-b', '--factory-startup', '-t', '5', '--python-exit-code', '1', '-P', str(HERE / 'models.py'), '--', str(OUT / 'models'), *names], capture_output=True, text=True)
        print('\n'.join(r[:150] for r in done.stdout.splitlines() if r.startswith('MODEL')) if not done.returncode else done.stdout[-3000:] + done.stderr[-3000:], flush=True)
        if done.returncode:
            sys.exit(1)
        enter(names)
    if not flags or '--bake' in flags:
        sys.path.append(str(HERE.parent / 'farm'))
        from local import inherited
        shutil.rmtree(OUT / 'baked', ignore_errors=True)                 # the brush is not part of what bake.py remembers, so all of it again
        with inherited(OUT):
            bake.run(PLACE, [])
        fit()
    if flags & {'--look', '--quick'} or not flags:
        import show
        show.compare(OUT, BOOK, names, '--quick' in flags, FIT)
        show.page(OUT, [n for n in names if not n.endswith(('Head', 'Blob', 'Bird', 'Pendulum'))])
    if '--audit' in flags:
        sys.exit(not audit(names))
    if '--check' in flags:
        sys.exit(bool(gate.check(PLACE)))

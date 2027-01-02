"""python scripts/blender/themepark/go.py [names] [--build|--bake|--quick|--look|--audit|--check]
python scripts/blender/themepark/go.py rate Name recognise match detail surface clean "fault" ["fault"]

Builds and bakes the models of the theme park. Without a flag it builds, bakes and looks. review/<Name>.jpg shows the picture beside the model from
all sides. --audit measures sizes, limits, loose pieces and the free openings. Without names: the models of ride_sheet.py and stall_sheet.py.
In the main folder everything lands in assets/.local/CapsuleRun/ThemePark, where stage.py looks. A worktree that has a copy of that folder uses the copy, any other one writes to its own assets/.cache/CapsuleRun/ThemePark,
with sheets numbered from FIRST on, so that the outputs of two helpers can be copied together."""
import json
import os
import subprocess
import sys
from pathlib import Path
sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
MAIN = Path(subprocess.run(['git', 'rev-parse', '--path-format=absolute', '--git-common-dir'], cwd=ROOT, capture_output=True, text=True, check=True).stdout.strip()).parent
HOME = ROOT / ('assets/.local' if MAIN.resolve() == ROOT.resolve() or (ROOT / 'assets/.local/CapsuleRun/ThemePark').exists() else 'assets/.cache')
OUT = HOME / 'CapsuleRun/ThemePark'
OUT.mkdir(parents=True, exist_ok=True)
os.environ.update(QUALITY_PREVIEWS=str(ROOT / 'assets/previews'), QUALITY_MODELS=str(OUT))
FIRST = int(os.environ.get('PARK_SHEETS', 1))
args, sys.argv[1:] = sys.argv[1:], ['--place=ThemePark']
sys.path.insert(0, str(HERE.parent / 'moon'))
import go as moon  # noqa: E402  (the moon's, because this file runs as __main__)
sys.path[:0] = [str(HERE), str(HERE.parent / 'cruise'), str(HERE.parent / 'zoo'), str(HERE.parent / 'pool'), str(HERE.parent / 'jungle')]
import parkpaint  # noqa: E402,F401
import solids  # noqa: E402

bake, gate, BOOK = moon.bake, moon.gate, moon.BOOK
moon.OUT, bake.LOCAL = OUT, HOME
bake.surface.PHOTOS = MAIN / 'assets/.local/Materials'
gate.LOCAL, gate.KNOWN, gate.HELD = HOME, OUT / 'checks', OUT / 'Unfinished.luau'
MINE = [n for n, r in BOOK['models'].items() if 'px' in r]


def enter(names):
    """Like the moon, but the gate turns the model and review.py the camera, so the gate gets the other sign."""
    moon.enter(names)
    path = gate.BOOK / 'ThemePark.json'
    data = json.loads(path.read_text(encoding='utf-8'))
    for name in names:
        data['models'][name]['turn'] = -BOOK['models'][name]['turn']
    path.write_text(json.dumps(data, indent=1), encoding='utf-8', newline='\n')


def review(names, quick, size=640):
    """The picture, from where the picture was taken, from behind, the front, the side, above."""
    import cv2
    import numpy as np
    import review as r
    from milky import milky
    r.ROOT = ROOT
    milky(r)
    (OUT / 'review').mkdir(exist_ok=True)
    for n in names:
        parts = r.load(OUT, n, quick)
        turn = BOOK['models'][n]['turn']
        cards = [r.crop(BOOK, n, size)] + [r.render(parts, t, h, size) for t, h in ((turn, 16), (turn + 180, 18), (0, 3), (90, 3), (20, 62))]
        card = np.vstack([np.hstack(cards[:3]), np.hstack(cards[3:])])
        cv2.putText(card, n, (8, 22), cv2.FONT_HERSHEY_SIMPLEX, .7, (20, 20, 20), 2, cv2.LINE_AA)
        cv2.imwrite(str(OUT / 'review' / f'{n}.jpg'), card, [cv2.IMWRITE_JPEG_QUALITY, 92])
        p = np.concatenate([d[:, :3] for d, *_ in parts])
        print(n, len(p) // 3, 'x', np.round([p[:, 0].min(), p[:, 0].max()], 1).tolist(), 'y', np.round([-p[:, 2].max(), -p[:, 2].min()], 1).tolist(), 'z', np.round([p[:, 1].min(), p[:, 1].max()], 1).tolist(), flush=True)


if __name__ == '__main__':
    if args[:1] == ['rate']:
        name, *marks = args[1:7]
        gate.rate('ThemePark', name, *[f'{k}={v}' for k, v in zip(gate.MODEL, marks)], *[f'fault={f}' for f in args[7:]])
        sys.exit()
    flags = {a for a in args if a.startswith('--')}
    names = [n for n in args if not n.startswith('--')] or MINE
    if not flags or '--build' in flags:
        subprocess.run([moon.exe, '-b', '--factory-startup', '-t', '4', '--python-exit-code', '1', '-P', str(HERE / 'models.py'), '--', str(OUT / 'models'), *names], check=True)
        enter(names)
    if not flags or '--bake' in flags:
        (OUT / 'baked').mkdir(exist_ok=True)
        (HOME / 'optix').mkdir(exist_ok=True)
        state = OUT / 'baked/sheets.json'
        if FIRST > 1 and not state.exists():                 # keeps the numbers below FIRST for somebody else
            state.write_text(json.dumps({f'ThemePark_{i}': {'names': []} for i in range(1, FIRST)}))
        from local import inherited
        with inherited(OUT):
            bake.run('ThemePark', names)
    if flags & {'--look', '--quick'} or not flags:
        review(names, '--quick' in flags)
    if '--audit' in flags:
        import audit
        audit.ZONES.update(getattr(solids, 'FREE', {}))
        sys.exit(not audit.run('ThemePark', names))
    if '--check' in flags:
        sys.exit(bool(gate.check('ThemePark')))

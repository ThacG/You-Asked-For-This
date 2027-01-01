"""python scripts/blender/pool/go.py [names] [--build|--bake|--quick|--look|--check|--audit]

Builds and bakes the models of the swimming pool. Without a flag it builds, bakes and looks. review/<Name>.jpg shows the picture beside the
model from all sides, with its moving parts where the game puts them. --audit measures sizes, limits, loose pieces and the free openings.
The steps are those of the moon and the airport. In a worktree the pictures, photos and finished models are those of the main folder."""
import json
import subprocess
import sys
from pathlib import Path
sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.argv.append('--place=Pool')
sys.path.insert(0, str(HERE.parent / 'moon'))
import go as moon  # noqa: E402  (the moon's, because this file runs as __main__)
sys.argv.remove('--place=Pool')
import poolpaint  # noqa: E402,F401

MAIN = Path(subprocess.run(['git', 'rev-parse', '--path-format=absolute', '--git-common-dir'], cwd=ROOT, capture_output=True, text=True, check=True).stdout.strip()).parent
LOCAL = MAIN / 'assets/.local'                             # not in Git, so a worktree has none
bake, gate, BOOK = moon.bake, moon.gate, moon.BOOK
OUT = moon.OUT = LOCAL / 'CapsuleRun/Pool'
OUT.mkdir(parents=True, exist_ok=True)
bake.LOCAL = gate.LOCAL = LOCAL
bake.surface.PHOTOS = LOCAL / 'Materials'
gate.PREVIEWS, gate.KNOWN, gate.HELD = MAIN / 'assets/previews', OUT / 'checks', OUT / 'Unfinished.luau'
SLIDES = {'SlideCurve': 'E8B930', 'SlideStraight': 'E07060'}     # what the game paints them with, here only for the pictures


def enter(names):
    """Like the moon, but the gate turns the model and review.py the camera, so the gate gets the other sign."""
    moon.enter(names)
    path = gate.BOOK / 'Pool.json'
    data = json.loads(path.read_text(encoding='utf-8'))
    for name in names:
        data['models'][name]['turn'] = -BOOK['models'][name]['turn']
    path.write_text(json.dumps(data, indent=1), encoding='utf-8', newline='\n')


def split(names):
    """The trough of a slide becomes a surface of its own, which the game paints yellow, coral or mint. Both use the same picture."""
    import numpy as np
    for name in set(names) & set(SLIDES):
        file = OUT / 'baked/models' / name
        meta = json.loads(file.with_suffix('.json').read_text())
        made = json.loads((OUT / 'models' / f'{name}.json').read_text())['made']
        if 'Slide' in meta['parts']:
            continue
        with np.load(file.with_suffix('.npz')) as src:
            body = src['Body'].copy()
        assert len(body) == 3 * len(made['faces'])
        body[:, :3] += meta['parts']['Body']['centre']
        mine = np.repeat([made['names'][i].startswith('pslide') for i in made['faces']], 3)
        blob = {}
        for part, rows in (('Body', body[~mine]), ('Slide', body[mine])):
            a, b = rows[:, :3].min(0), rows[:, :3].max(0)
            rows[:, :3] -= (a + b) / 2
            blob[part] = rows.astype('f')
            meta['parts'][part] = {'tris': len(rows) // 3, 'centre': [round(float(v), 4) for v in (a + b) / 2], 'size': [round(float(v), 4) for v in b - a]}
        np.savez_compressed(file.with_suffix('.npz'), **blob)
        file.with_suffix('.json').write_text(json.dumps(meta))


def load(out, name, quick):
    """Like the moon's, with the slides in their colour and the ladder as long as the game pulls it."""
    import cv2
    import numpy as np
    parts = []
    for data, tex, part in moon_load(out, name, quick):
        if part == 'Slide':
            meta = json.loads((out / 'baked/models' / f'{name}.json').read_text())
            whole = np.load(out / 'baked/models' / f'{name}.npz')['Slide']
            data[:, 6:8] = whole[:, 6:8]
            tex = cv2.imread(str(out / 'baked/textures' / (meta['sheet'] + '_color.png')))
            tex = (tex * (np.array(list(bytes.fromhex(SLIDES[name]))[::-1]) / 255)).astype(np.uint8)
        if name == 'PoolLadder':
            data[:, 1] *= 2
            data[:, 4] /= 2
            data[:, 3:6] /= np.linalg.norm(data[:, 3:6], axis=1, keepdims=True)
        parts.append((data, tex, part))
    return parts


def review(names, quick):
    import review as r
    r.ROOT = MAIN
    r.load = load
    r.CUT = {}
    r.GLOWS['Glow_fire'] = (40, 140, 255)
    r.compare('Pool', names, quick)


import review as _r  # noqa: E402
moon_load = _r.load
if __name__ == '__main__':
    flags = {a for a in sys.argv[1:] if a.startswith('--')}
    names = [n for n in sys.argv[1:] if not n.startswith('--')] or list(BOOK['models'])
    if not flags or '--build' in flags:
        subprocess.run([moon.exe, '-b', '--factory-startup', '-t', '5', '--python-exit-code', '1', '-P', str(HERE / 'models.py'), '--', str(OUT / 'models'), *names], check=True)
        enter(names)
    if not flags or '--bake' in flags:
        from local import inherited
        with inherited(OUT):
            bake.run('Pool', names)
        split(names)
    if flags & {'--look', '--quick'} or not flags:
        review(names, '--quick' in flags)
    if '--audit' in flags:
        import audit
        import solids
        audit.ZONES.update(solids.FREE)
        sys.exit(not audit.run('Pool', names))
    if '--check' in flags:
        sys.exit(bool(gate.check('Pool')))

"""python scripts/blender/zoo/go.py [names] [--build|--bake|--quick|--look|--check|--audit]

Builds and bakes the models of the zoo. Without a flag it builds, bakes and looks. review/<Name>.jpg shows the picture beside the model from
all sides, with its moving parts where ZooController puts them. --audit measures sizes, limits, loose pieces and the free openings.
The steps are those of the moon and the airport. In a worktree the pictures, photos and finished models are those of the main folder."""
import json
import subprocess
import sys
from pathlib import Path
sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.argv.append('--place=Zoo')
sys.path.insert(0, str(HERE.parent / 'moon'))
import go as moon  # noqa: E402  (the moon's, because this file runs as __main__)
sys.path[:0] = [str(HERE), str(HERE.parent / 'pool'), str(HERE.parent / 'jungle')]
sys.argv.remove('--place=Zoo')
import zoopaint  # noqa: E402,F401

MAIN = Path(subprocess.run(['git', 'rev-parse', '--path-format=absolute', '--git-common-dir'], cwd=ROOT, capture_output=True, text=True, check=True).stdout.strip()).parent
LOCAL = MAIN / 'assets/.local'                             # not in Git, so a worktree has none
bake, gate, BOOK = moon.bake, moon.gate, moon.BOOK
OUT = moon.OUT = LOCAL / 'CapsuleRun/Zoo'
OUT.mkdir(parents=True, exist_ok=True)
bake.LOCAL = gate.LOCAL = LOCAL
bake.surface.PHOTOS = LOCAL / 'Materials'
gate.PREVIEWS, gate.KNOWN, gate.HELD = MAIN / 'assets/previews', OUT / 'checks', OUT / 'Unfinished.luau'
import solids  # noqa: E402
from review import load  # noqa: E402


def enter(names):
    """Like the moon, but the gate turns the model and review.py the camera, so the gate gets the other sign."""
    moon.enter(names)
    path = gate.BOOK / 'Zoo.json'
    data = json.loads(path.read_text(encoding='utf-8'))
    for name in names:
        data['models'][name]['turn'] = -BOOK['models'][name]['turn']
    path.write_text(json.dumps(data, indent=1), encoding='utf-8', newline='\n')


def whole(layout, out, n, quick):
    """A model with its moving parts where the game puts them."""
    import numpy as np
    parts = load(out, n, quick)
    for part, (on, hinge, turn, way) in solids.HINGES.items():
        if on == n and (out / ('models' if quick else 'baked/models') / (part + '.npz')).exists():
            c, s = np.cos(turn), np.sin(turn)
            M = np.array([[1, 0, 0], [0, c, -s], [0, s, c]])
            for data, tex, surface in load(out, part, quick):
                data = data.astype('f8')
                data[:, :3] = (data[:, :3] + way) @ M.T + hinge
                data[:, 3:6] = data[:, 3:6] @ M.T
                parts.append((data, tex, surface))
    return parts


def review(names, quick):
    import review as r
    r.ROOT, r.whole = MAIN, whole
    r.CUT = {'ZooAviary': 0, 'ReptileHouse': -2, 'LookoutTower': 0}
    r.GLOWS.update({'Glow_fire': (40, 140, 255), 'Glow_green': (90, 220, 130)})
    r.compare('Zoo', names, quick)


if __name__ == '__main__':
    flags = {a for a in sys.argv[1:] if a.startswith('--')}
    names = [n for n in sys.argv[1:] if not n.startswith('--')] or list(BOOK['models'])
    if not flags or '--build' in flags:
        subprocess.run([moon.exe, '-b', '--factory-startup', '-t', '5', '--python-exit-code', '1', '-P', str(HERE / 'models.py'), '--', str(OUT / 'models'), *names], check=True)
        enter(names)
    if not flags or '--bake' in flags:
        from local import inherited
        with inherited(OUT):
            bake.run('Zoo', names)
    if flags & {'--look', '--quick'} or not flags:
        review(names, '--quick' in flags)
    if '--audit' in flags:
        import audit
        audit.ZONES.update(solids.FREE)
        sys.exit(not audit.run('Zoo', names))
    if '--check' in flags:
        sys.exit(bool(gate.check('Zoo')))

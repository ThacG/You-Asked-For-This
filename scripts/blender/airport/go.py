"""python scripts/blender/airport/go.py [names] [--build|--bake|--quick|--look|--check|--audit]

Builds and bakes the models of the airport. Without a flag it builds, bakes and looks. review/<Name>.jpg shows the picture beside the
model from all sides. --audit measures sizes, limits, loose pieces and the free openings. The steps are those of the moon."""
import json
import subprocess
import sys
from pathlib import Path
sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
sys.argv.append('--place=Airport')
sys.path.insert(0, str(HERE.parent / 'moon'))
import go as moon  # noqa: E402  (the moon's, because this file runs as __main__)
sys.argv.remove('--place=Airport')
import airpaint  # noqa: E402,F401
import rubber  # noqa: E402

bake, gate, OUT, BOOK = moon.bake, moon.gate, moon.OUT, moon.BOOK
bake.looks.OUTSIDE.discard('Airport')
RUBBER = [n for n in BOOK['models'] if n.endswith('Rubber')]


def enter(names):
    """Like the moon, but the gate turns the model and review.py the camera, so the gate gets the other sign."""
    moon.enter(names)
    path = gate.BOOK / 'Airport.json'
    data = json.loads(path.read_text(encoding='utf-8'))
    for name in names:
        data['models'][name]['turn'] = -BOOK['models'][name]['turn']
    path.write_text(json.dumps(data, indent=1), encoding='utf-8', newline='\n')


def review(names, quick):
    import review as r
    import numpy as np
    load = r.load

    def wrapped(out, name, quick_):
        if name not in RUBBER:
            return load(out, name, quick_)
        parts = []
        for data, tex, part in load(out, name, False):     # its picture repeats, so it is laid out as often as the belt is long
            lo = np.floor(data[:, 7].min())
            n = int(np.ceil(data[:, 7].max()) - lo)
            data[:, 7] = (data[:, 7] - lo) / n
            parts.append((data, np.tile(tex, (n, 1, 1)), part))
        return parts
    def whole(layout, out, n, quick_):
        parts = r.load(out, n, quick_)
        for item in layout.get(n, {}).get('moving', []):
            if (out / ('models' if quick_ else 'baked/models') / (item['name'] + '.npz')).exists():
                x, y, z = item['at']
                a = np.radians(item['turn'])
                turn = np.array([[np.cos(a), 0, -np.sin(a)], [0, 1, 0], [np.sin(a), 0, np.cos(a)]])
                for data, tex, part in r.load(out, item['name'], quick_):
                    data[:, :3], data[:, 3:6] = data[:, :3] @ turn + [x, z, -y], data[:, 3:6] @ turn
                    parts.append((data, tex, part))
        return parts
    r.load, r.whole = wrapped, whole
    r.CUT = {}
    r.compare('Airport', names, quick)


if __name__ == '__main__':
    flags = {a for a in sys.argv[1:] if a.startswith('--')}
    names = [n for n in sys.argv[1:] if not n.startswith('--')] or list(BOOK['models'])
    soft = [n for n in names if n in RUBBER]
    hard = [n for n in names if n not in RUBBER]
    if not flags or '--build' in flags:
        subprocess.run([moon.exe, '-b', '--factory-startup', '-t', '5', '--python-exit-code', '1', '-P', str(HERE / 'models.py'), '--', str(OUT / 'models'), *names], check=True)
        enter(names)
    if soft and (not flags or flags & {'--build', '--bake'}):
        rubber.publish(OUT, soft)
    if hard and (not flags or '--bake' in flags):
        from local import inherited
        with inherited(OUT):
            bake.run('Airport', hard)
    if flags & {'--look', '--quick'} or not flags:
        review(names, '--quick' in flags)
    if '--audit' in flags:
        import audit
        audit.ZONES.update({
            'MetalArch': [((-3.18, 3.18), (-2, 2), (.1, 8.95))], 'BeltHatch': [((-3.98, 3.98), (-2, 2), (.02, 7.7))],
            'GateDoor': [((-3, 3), (-2, 2), (.15, 8.4))]})
        sys.exit(not audit.run('Airport', names))
    if '--check' in flags:
        sys.exit(bool(gate.check('Airport')))

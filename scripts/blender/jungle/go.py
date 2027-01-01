"""python scripts/blender/jungle/go.py [names] [--build|--bake|--quick|--look|--check|--audit]

Builds and bakes the models of the jungle. Without a flag it builds, bakes and looks. review/<Name>.jpg shows the picture beside the
model from all sides, with its moving parts where the game puts them. review/SnapPlantOpen.jpg shows the plant with its mouth open.
--audit measures sizes, limits, loose pieces and the free openings. The steps are those of the moon and the airport."""
import json
import subprocess
import sys
from pathlib import Path
sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
sys.argv.append('--place=Jungle')
sys.path.insert(0, str(HERE.parent / 'moon'))
import go as moon  # noqa: E402  (the moon's, because this file runs as __main__)
sys.argv.remove('--place=Jungle')
import junglepaint  # noqa: E402,F401

bake, gate, OUT, BOOK = moon.bake, moon.gate, moon.OUT, moon.BOOK
OPEN = 52                                                  # degrees the upper jaw is turned in the picture of the open plant


def enter(names):
    """Like the moon, but the gate turns the model and review.py the camera, so the gate gets the other sign."""
    moon.enter(names)
    path = gate.BOOK / 'Jungle.json'
    data = json.loads(path.read_text(encoding='utf-8'))
    for name in names:
        data['models'][name]['turn'] = -BOOK['models'][name]['turn']
    path.write_text(json.dumps(data, indent=1), encoding='utf-8', newline='\n')


def review(names, quick):
    import cv2
    import numpy as np
    import review as r
    pose = {}

    def whole(layout, out, n, quick_):
        parts = r.load(out, n, quick_)
        for item in layout.get(n, {}).get('moving', []):
            if (out / ('models' if quick_ else 'baked/models') / (item['name'] + '.npz')).exists():
                x, y, z = item['at']
                a, b = np.radians(item['turn']), np.radians(pose.get(item['name'], 0))
                turn = np.array([[np.cos(a), 0, -np.sin(a)], [0, 1, 0], [np.sin(a), 0, np.cos(a)]])
                tip = np.array([[1, 0, 0], [0, np.cos(b), -np.sin(b)], [0, np.sin(b), np.cos(b)]])
                for data, tex, part in r.load(out, item['name'], quick_):
                    data[:, :3], data[:, 3:6] = data[:, :3] @ tip @ turn + [x, z, -y], data[:, 3:6] @ tip @ turn
                    parts.append((data, tex, part))
        return parts
    r.whole = whole
    r.CUT = {'SlothTemple': -7, 'JungleTrunk': 0}
    r.GLOWS['Glow_fire'] = (40, 140, 255)
    r.compare('Jungle', names, quick)
    if {'SnapPlant', 'SnapJawTop', 'SnapJawLow'} & set(names):
        pose['SnapJawTop'] = OPEN
        layout = json.loads((HERE / 'jungle.json').read_text())
        parts = whole(layout, OUT, 'SnapPlant', quick)
        book = {**BOOK, 'models': {'SnapPlantOpen': {'px': [298, 200, 520, 372]}}}
        cards = [r.crop(book, 'SnapPlantOpen')] + [r.render(parts, t, h) for t, h in ((-52, 14), (0, 8), (-90, 4), (150, 18), (-20, 60))]
        cv2.imwrite(str(OUT / 'review/SnapPlantOpen.jpg'), np.vstack([np.hstack(cards[:3]), np.hstack(cards[3:])]), [1, 92])


if __name__ == '__main__':
    flags = {a for a in sys.argv[1:] if a.startswith('--')}
    names = [n for n in sys.argv[1:] if not n.startswith('--')] or list(BOOK['models'])
    if not flags or '--build' in flags:
        subprocess.run([moon.exe, '-b', '--factory-startup', '-t', '5', '--python-exit-code', '1', '-P', str(HERE / 'models.py'), '--', str(OUT / 'models'), *names], check=True)
        enter(names)
    if not flags or '--bake' in flags:
        from local import inherited
        with inherited(OUT):
            bake.run('Jungle', names)
    if flags & {'--look', '--quick'} or not flags:
        review(names, '--quick' in flags)
    if '--audit' in flags:
        import audit
        import solids
        audit.ZONES.update(solids.FREE)
        sys.exit(not audit.run('Jungle', names))
    if '--check' in flags:
        sys.exit(bool(gate.check('Jungle')))

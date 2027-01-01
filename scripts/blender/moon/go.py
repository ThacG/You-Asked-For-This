"""python scripts/blender/moon/go.py [names] [--place=Underwater] [--build|--bake|--quick|--look|--check|--audit]

Builds and bakes the models of the moon, or of the sea floor with --place. Without a flag it builds, bakes and looks.
review/<Name>.jpg shows the picture beside the model from all sides. --audit measures sizes, limits, loose pieces and the free openings."""
import json
import os
import subprocess
import sys
from pathlib import Path
sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
flags = {a for a in sys.argv[1:] if a.startswith('--')}
PLACE = next((f.split('=')[1] for f in flags if f.startswith('--place=')), 'Moon')
flags = {f for f in flags if '=' not in f}
HOME = HERE.parent / PLACE.lower()
OUT = ROOT / 'assets/.local/CapsuleRun' / PLACE
sys.path[:0] = [str(HOME), str(HERE), str(HERE.parent / 'city'), str(ROOT / 'scripts/materials'), str(ROOT / 'scripts/quality')]
import bake, gate  # noqa: E401,E402
import moonpaint  # noqa: E402,F401
if PLACE == 'Underwater':
    import seapaint  # noqa: E402,F401
sys.path.append(str(HERE.parent / 'farm'))
bake.looks.OUTSIDE.add(PLACE)
bake.atlas.BLURRED = 15
gate.KNOWN = OUT / 'checks'
gate.HELD = OUT / 'Unfinished.luau'
exe = 'C:/Program Files/Blender Foundation/Blender 5.2/blender.exe'
os.environ.update(BLENDER=exe, PYTHONDONTWRITEBYTECODE='1')
BOOK = json.loads((HOME / 'sheet.json').read_text())
original = bake.blender


def local_cycles(tmp, review=False, cpu=False):
    old = bake.LOCAL
    try:
        bake.LOCAL = OUT                # keeps the OptiX cache beside the models
        return original(tmp, review, cpu)
    finally:
        bake.LOCAL = old


bake.blender = local_cycles


def enter(names):
    """Writes the models into the book of the quality gate, with the piece of the picture they are built after."""
    path = gate.BOOK / f'{PLACE}.json'
    data = json.loads(path.read_text(encoding='utf-8')) if path.exists() else {'models': {}}
    for name in names:
        row = {**{'picture': BOOK['picture']}, **BOOK['models'][name]}
        wide, high = BOOK['pixels'][row['picture']]
        row['box'] = [round(p / d, 5) for p, d in zip(row.pop('px'), [wide, high] * 2)]
        data['models'].setdefault(name, {}).update(row)
    path.write_text(json.dumps(data, indent=1), encoding='utf-8', newline='\n')


if __name__ == '__main__':
    names = [n for n in sys.argv[1:] if not n.startswith('--')] or list(BOOK['models'])
    if not flags or '--build' in flags:
        subprocess.run([exe, '-b', '--factory-startup', '-t', '5', '--python-exit-code', '1', '-P', str(HOME / 'models.py'), '--', str(OUT / 'models'), *names], check=True)
        enter(names)
    if not flags or '--bake' in flags:
        from local import inherited
        with inherited(OUT):
            bake.run(PLACE, names)
    if flags & {'--look', '--quick'} or not flags:
        import review
        review.compare(PLACE, names, '--quick' in flags)
    if '--audit' in flags:
        import audit
        sys.exit(not audit.run(PLACE, names))
    if '--check' in flags:
        sys.exit(bool(gate.check(PLACE)))

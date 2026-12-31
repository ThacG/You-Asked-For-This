"""python scripts/blender/castle/go.py [names] [--build|--bake|--look|--quick|--check]"""
import sys, os, subprocess, json
from pathlib import Path
sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
OUT = ROOT / 'assets/.local/CapsuleRun/Keep'
sys.path[:0] = [str(HERE.parent / 'city'), str(ROOT / 'scripts/materials'), str(ROOT / 'scripts/quality')]
import bake, gate, tones  # noqa: E401,E402
sys.path.insert(0, str(HERE))
import paints  # noqa: E402,F401
sys.path.insert(1, str(HERE.parent / 'farm'))
paints.patches.install()
bake.looks.OUTSIDE.add('Keep')
bake.atlas.BLURRED = 15
gate.KNOWN = OUT / 'checks'
gate.HELD = OUT / 'Unfinished.luau'
exe = 'C:/Program Files/Blender Foundation/Blender 5.2/blender.exe'
os.environ.update(BLENDER=exe, PYTHONDONTWRITEBYTECODE='1')
book = json.loads((HERE / 'sheet.json').read_text())
original = bake.blender


def local_cycles(tmp, review=False, cpu=False):
    old = bake.LOCAL
    try:
        bake.LOCAL = OUT          # keeps the OptiX cache under Keep
        return original(tmp, review, cpu)
    finally:
        bake.LOCAL = old


bake.blender = local_cycles


def enter(names):
    path = gate.BOOK / 'Keep.json'
    data = json.loads(path.read_text()) if path.exists() else {'models': {}}
    for name in names:
        row = dict(book['models'][name])
        row.setdefault('picture', book['picture'])
        row['box'] = [round(p / d, 5) for p, d in zip(row.pop('px'), [1280, 720] * 2)]
        data['models'].setdefault(name, {}).update(row)
    path.write_text(json.dumps(data, indent=1) + '\n')


if __name__ == '__main__':
    names = [n for n in sys.argv[1:] if not n.startswith('--')] or list(book['models'])
    flags = set(sys.argv[1:]) - set(names)
    if not flags or '--build' in flags:
        subprocess.run([exe, '-b', '--factory-startup', '-t', '5', '--python-exit-code', '1', '-P', str(HERE / 'models.py'), '--', str(OUT / 'models'), *names], check=True)
        enter(names)
    if not flags or '--bake' in flags:
        from local import inherited
        with inherited(OUT):
            bake.run('Keep', names)
    if flags & {'--look', '--quick'} or not flags:
        from review import compare
        compare(names, OUT, '--quick' in flags)
    if '--check' in flags:
        sys.exit(bool(gate.check('Keep')))

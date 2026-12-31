"""python scripts/blender/manor/go.py [names] [--build|--bake|--look|--quick|--check]"""
import sys, os, subprocess, json
from pathlib import Path
sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
OUT = ROOT / 'assets/.local/CapsuleRun/Manor'
sys.path[:0] = [str(HERE.parent / 'city'), str(ROOT / 'scripts/materials'), str(ROOT / 'scripts/quality')]
import bake, gate, tones  # noqa: E401,E402
sys.path.insert(0, str(HERE))
import paints  # noqa: E402,F401
sys.path.insert(1, str(HERE.parent / 'farm'))
bake.atlas.BLURRED = 15
gate.KNOWN = OUT / 'checks'
gate.HELD = OUT / 'Unfinished.luau'
exe = 'C:/Program Files/Blender Foundation/Blender 5.2/blender.exe'
os.environ.update(BLENDER=exe, PYTHONDONTWRITEBYTECODE='1')
book = json.loads((HERE / 'sheet.json').read_text())


def blender(tmp, review=False, cpu=False):
    """Like bake.blender, with five threads and the OptiX cache under Manor."""
    cmd = [exe, "-b", "--factory-startup", "-t", "5", "--python-exit-code", "1", "-P", str(ROOT / "scripts/materials/cycles_bake.py"), "--", str(tmp)]
    cmd += ["--look"] * review + ["--cpu"] * cpu
    (OUT / "optix").mkdir(exist_ok=True)
    return subprocess.Popen(cmd, env=dict(os.environ, OPTIX_CACHE_PATH=str(OUT / "optix"), PYTHONDONTWRITEBYTECODE="1"),
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, errors="replace")


bake.blender = blender
plain = bake.surface.weather


def weather(colour, pos, family):
    """Plate armour gets its polish painted on; it needs the direction every point looks, which the painter has at hand."""
    if family == 'mnplate':
        paints.shine(colour, pos, sys._getframe(1).f_locals['normal'])
    else:
        plain(colour, pos, family)


bake.surface.weather = weather
looks_ = __import__('looks')
looks_.WEAR['mnplate'] = (0, 0, 5, -1, None, 'shine 1')


def enter(names):
    path = gate.BOOK / 'Manor.json'
    data = json.loads(path.read_text()) if path.exists() else {'models': {}}
    for name in names:
        row = dict(book['models'][name])
        row.setdefault('picture', book['picture'])
        wide = [1672, 941] if row['picture'].endswith('_B.png') else [1659, 948]
        row['box'] = [round(p / d, 5) for p, d in zip(row.pop('px'), wide * 2)]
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
            bake.run('Manor', names)
    if flags & {'--look', '--quick'} or not flags:
        from review import compare
        compare(names, OUT, '--quick' in flags)
    if '--check' in flags:
        sys.exit(bool(gate.check('Manor')))

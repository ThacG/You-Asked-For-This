"""python scripts/blender/flights/go.py [names] [--build|--bake|--look|--quick|--check]"""
import sys, os, subprocess, json
import cv2
from pathlib import Path
sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
OUT = ROOT / 'assets/.local/CapsuleRun/Flights'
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
MINE = ['FlightMine']                                         # baked with the surfaces of the cavern, on a sheet of its own
book = json.loads((HERE / 'sheet.json').read_text())


def blender(tmp, review=False, cpu=False):
    """Like bake.blender, with five threads and the OptiX cache under Flights."""
    cmd = [exe, "-b", "--factory-startup", "-t", "5", "--python-exit-code", "1", "-P", str(ROOT / "scripts/materials/cycles_bake.py"), "--", str(tmp)]
    cmd += ["--look"] * review + ["--cpu"] * cpu
    (OUT / "optix").mkdir(exist_ok=True)
    return subprocess.Popen(cmd, env=dict(os.environ, OPTIX_CACHE_PATH=str(OUT / "optix"), PYTHONDONTWRITEBYTECODE="1"),
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, errors="replace")


bake.blender = blender


def enter(names):
    path = gate.BOOK / 'Flights.json'
    data = json.loads(path.read_text()) if path.exists() else {'models': {}}
    for name in names:
        row = dict(book['models'][name])
        high, wide = cv2.imread(str(ROOT / 'assets/previews' / row['picture'])).shape[:2]
        row['box'] = [round(p / d, 5) for p, d in zip(row.pop('px'), [wide, high] * 2)]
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
            own = [n for n in names if n not in MINE]
            if own:
                bake.run('Flights', own)
            if set(names) & set(MINE):                          # last, because the surfaces of the cavern change how everything is painted
                import palette
                sys.path.insert(1, str(HERE.parent / 'cavern'))
                import hues
                import surface
                hues.add()
                hues.paint_on(surface, OUT / 'marks', {'FlightMine': {'moss': .25}})
                bake.run('Flights', MINE)
    if flags & {'--look', '--quick'} or not flags:
        from review import compare
        compare(names, OUT, '--quick' in flags)
    if '--check' in flags:
        sys.exit(bool(gate.check('Flights')))

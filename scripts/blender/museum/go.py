"""python scripts/blender/museum/go.py [names] [--build|--bake|--look|--check]"""
import sys,os,subprocess,json
from pathlib import Path
sys.dont_write_bytecode=True
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[2]
OUT=ROOT/'assets/.local/CapsuleRun/Museum'
sys.path[:0]=[str(HERE.parent/'city'),str(ROOT/'scripts/materials'),str(ROOT/'scripts/quality')]
import bake,gate,tones
tones.add()
sys.path.insert(0,str(HERE))
from solids import museum
sys.path.insert(1,str(HERE.parent/'farm'))
bake.atlas.BLURRED=15
gate.KNOWN=OUT/'checks'
gate.HELD=OUT/'Unfinished.luau'
exe='C:/Program Files/Blender Foundation/Blender 5.2/blender.exe'
os.environ.update(BLENDER=exe,PYTHONDONTWRITEBYTECODE='1')
book=json.loads((HERE/'sheet.json').read_text())
# Keep even the OptiX scratch cache under Museum.
original=bake.blender
def local_cycles(tmp,review=False,cpu=False):
    old=bake.LOCAL
    try:
        bake.LOCAL=OUT
        return original(tmp,review,cpu)
    finally:
        bake.LOCAL=old
bake.blender=local_cycles

def enter(names):
    path=gate.BOOK/'Museum.json'
    data=json.loads(path.read_text()) if path.exists() else {'models':{}}
    for name in names:
        row=book['models'][name].copy()
        row.setdefault('picture',book['picture'])
        row['box']=[round(p/d,5) for p,d in zip(row.pop('px'),[1280,720]*2)]
        data['models'].setdefault(name,{}).update(row)
    path.write_text(json.dumps(data,indent=1)+'\n')

if __name__=='__main__':
    names=[n for n in sys.argv[1:] if not n.startswith('--')] or list(book['models'])
    names=list(dict.fromkeys(names+[a['name'] for n in names for a in museum.get(n,{}).get('moving',[])]))
    flags=set(sys.argv[1:])-set(names)
    if not flags or '--build' in flags:
        subprocess.run([exe,'-b','--factory-startup','-t','5','--python-exit-code','1','-P',str(HERE/'models.py'),'--',str(OUT/'models'),*names],check=True)
        enter(names)
    if not flags or '--bake' in flags:
        from local import inherited
        with inherited(OUT): bake.run('Museum',names)
    if not flags or flags.intersection(('--look','--quick')):
        from review import compare
        compare(names,OUT,book,museum,ROOT,'--quick' in flags)
    if '--check' in flags:
        sys.exit(bool(gate.check('Museum')))


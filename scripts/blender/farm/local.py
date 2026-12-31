"""Run local reviews and publish by copying into files inheriting the output ACL."""
import sys,os,json,shutil
from pathlib import Path
from contextlib import contextmanager
@contextmanager
def inherited(out):
    original=Path.replace
    def publish(src,dst):
        if Path(dst).is_relative_to(out/'baked'):
            dst=Path(dst)
            fresh=dst.with_suffix(dst.suffix+'.new')
            shutil.copyfile(src,fresh)
            return original(fresh,dst)
        return original(src,dst)
    Path.replace=publish
    try: yield
    finally: Path.replace=original

if __name__=='__main__':
    sys.dont_write_bytecode=True
    place,task,*names=sys.argv[1:]
    here=Path(__file__).resolve().parent
    sys.path.insert(0,str(here.parent/place.lower()))
    import go
    sys.path.insert(0,str(here))
    from review import compare
    out=go.OUT
    g=go.gate
    g.KNOWN=out/'checks'
    g.HELD=out/'Unfinished.luau'
    book=json.loads((out.parents[3]/'scripts/blender'/place.lower()/'sheet.json').read_text())
    if task=='rate':
        n,marks,fault=names
        g.rate(place,n,*[f'{k}={v}' for k,v in zip(('recognise','match','detail','surface','clean'),marks.split(','))],'by=Codex','fault='+fault)
    elif task=='check': g.check(place)
    else:
        if task=='bake':
            data=g.book(place)
            for name in names:
                r=book['models'][name]
                data['models'].setdefault(name,{}).update({'class':r['class'],'picture':r['picture'],'box':[v/d for v,d in zip(r['px'],[1280,720]*2)],'hangs':r.get('hangs',False)})
            (g.BOOK/(place+'.json')).write_text(json.dumps(data,indent=1)+'\n')
            with inherited(out): go.bake.run(place,names)
        compare(names,out,book,{},go.ROOT,task=='quick')


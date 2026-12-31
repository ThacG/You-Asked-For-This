"""Check assembled limits, unwelded boundaries, normals and ground contact."""
from go import OUT,gate,museum,book,sys
import numpy as np
from collections import Counter
def overlaps(poly,low,high):
    """Clip each triangle to the open clearance box, including sloped eaves."""
    for axis in range(3):
        for sign,bound in ((1,low[axis]),(-1,high[axis])):
            out=[]
            for a,b in zip(poly,poly[1:]+poly[:1]):
                u,v=sign*(a[axis]-bound),sign*(b[axis]-bound)
                if u>=0: out.append(a)
                if (u>=0)!=(v>=0): out.append(a+u/(u-v)*(b-a))
            poly=out
    return bool(poly)

def clear(name,tri):
    zones=[]
    if name=='GrandStairs': zones=[((-4.5,-14,0),(4.5,14,10))]
    for a,b in zones:
        low,high=np.array(a)+.001,np.array(b)-.001
        t=tri[:,:,[0,2,1]]*[1,-1,1]
        mask=((t.min(1)<high)&(t.max(1)>low)).all(1)
        for face in t[mask]:
            if overlaps(list(face),low,high):
                print('Obstruction',name,face)
                return False
        for box in museum[name]['solid']:
            c,d=np.array(box[:3]),np.array(box[3:])/2
            if ((c-d<high)&(c+d>low)).all(): return False
    return True

def audit(name):
    p,r=gate.points('Museum',name)
    pts=[p]
    for item in museum.get(name,{}).get('moving',[]):
        q=gate.points('Museum',item['name'])[0]
        if item['turn']: q[:,[0,2]]*=-1
        x,y,z=item['at']
        pts.append(q+[x,z,-y])
    full=np.concatenate(pts)
    size=np.ptp(p,axis=0)[[0,2,1]]
    limit=book['models'][name].get('most',3000)
    tri=p.reshape(-1,3,3)
    face=np.cross(tri[:,1]-tri[:,0],tri[:,2]-tri[:,0])
    wrong=((face*r[:,:3].reshape(-1,3,3).sum(1)).sum(1)<0).sum()
    _,ids=np.unique(p,axis=0,return_inverse=True)
    ids=ids.reshape(-1,3)
    edges=Counter(zip(ids.ravel(),np.roll(ids,1,1).ravel()))
    holes=sum(abs(k-edges[b,a]) for (a,b),k in edges.items())
    loose=gate.floating(full.astype('f')) if name in museum and name!='Ropes' else []
    print(name,len(full)//3,'OVER' if len(full)//3>limit else '',np.round(size,3),'edges',holes,'wrong',wrong,'loose',loose[:5],flush=True)
    return clear(name,tri) and not (len(full)//3>limit or holes or wrong or loose or name in museum and max(abs(size-museum[name]['size']))>.5)
if __name__=='__main__':
    sys.exit(not all([audit(n) for n in sys.argv[1:] or book['models']]))

"""Additional contact diagnostic. Test surface intersections on exported triangles."""
import sys,json
from pathlib import Path
import numpy as np
from mathutils.bvhtree import BVHTree
ROOT=Path(__file__).resolve().parents[3]
def check(place,n):
    path=ROOT/'assets/.local/CapsuleRun'/place/'models'
    data=json.loads((ROOT/'scripts/blender'/place.lower()/(place.lower()+'.json')).read_text())
    pts=[]
    for part in [dict(name=n,at=[0,0,0])]+data.get(n,{}).get('moving',[]):
        name=part['name']
        meta=json.loads((path/(name+'.json')).read_text())
        with np.load(path/(name+'.npz')) as blob:
            for k in blob.files:
                t=blob[k][:,:3]+np.array(meta['parts'][k]['centre'])
                if part.get('turn'): t[:,[0,2]]*=-1
                x,y,z=part['at']
                pts.append(t+[x,z,-y])
    p=np.concatenate(pts)
    verts,idx=np.unique(np.round(p,5),axis=0,return_inverse=True)
    tri=idx.reshape(-1,3)
    tree=BVHTree.FromPolygons(verts.tolist(),tri.tolist(),all_triangles=True,epsilon=.0001)
    root=list(range(len(tri)))
    def find(i):
        while i!=root[i]:
            root[i]=root[root[i]]
            i=root[i]
        return i
    def join(i,j):
        x,y=find(i),find(j)
        if x!=y: root[y]=x
    seen={}
    for i,t in enumerate(tri):
        for k in t: join(i,seen.setdefault(k,i))
    for a,b in tree.overlap(tree): join(a,b)
    groups={}
    for i,t in enumerate(tri): groups.setdefault(find(i),[]).append(t)
    groups=sorted(groups.values(),key=len,reverse=True)
    # A closed solid hidden entirely within a larger one also has no crossing.
    print('CONTACT',n,len(groups)-1,[(len(g),verts[g].mean((0,1))[[0,2,1]].round(2).tolist()) for g in groups[1:6]],flush=True)
for place in sys.argv[sys.argv.index('--')+1:]:
    name,*names=place.split(',')
    for n in names or json.loads((ROOT/'scripts/blender'/name.lower()/(name.lower()+'.json')).read_text()):
        if n!='Ropes': check(name,n)

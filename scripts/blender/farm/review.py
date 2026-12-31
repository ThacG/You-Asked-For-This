"""Orthographic Z-buffer proofs of the exported meshes with their actual baked albedo."""
import json, cv2, numpy as np
from functools import lru_cache

@lru_cache(4)
def texture(path):
    return cv2.imread(str(path))

def compare(names,out,book,farm,root,quick=False):
    directory=out/'review'
    directory.mkdir(exist_ok=True)
    for n in names:
        row=book['models'][n]
        im=cv2.imread(str(root/'assets/previews'/row.get('picture',book.get('picture'))))
        x,y,X,Y=row['px']
        ref=im[y:Y,x:X]
        parts=[]
        for part in [dict(name=n,at=[0,0,0],turn=0)]+farm.get(n,{}).get('moving',[]):
            path=out/('models' if quick else 'baked/models')/part['name']
            meta=json.loads(path.with_suffix('.json').read_text())
            data=np.load(path.with_suffix('.npz'))['Body']
            data[:,:3]+=meta['parts']['Body']['centre']
            if part['turn']==180: data[:,[0,2,3,5]]*=-1
            a,b,c=part['at']
            data[:,:3]+=[a,c,-b]
            if quick:
                import palette
                made=meta['made']
                colors=np.array([list(bytes.fromhex(palette.SWATCHES[tag.split(':')[0]][0]))[::-1] for tag in made['names']],np.uint8)
                data[:,6]=np.repeat(made['faces'],3)/len(colors)+.0001
                data[:,7]=0
                parts.append((data,np.tile(colors,(len(colors),1,1))))
            else: parts.append((data,texture(out/'baked/textures'/(meta['sheet']+'_color.png'))))
        p=np.concatenate([a[:,:3] for a,t in parts])
        print(n,len(p)//3,'assembled',np.round(np.ptp(p,axis=0)[[0,2,1]],2),flush=True)
        size=420
        canvas=np.full((size,size,3),198,np.uint8)
        crop=cv2.resize(ref,None,fx=390/max(ref.shape),fy=390/max(ref.shape))
        h,w=crop.shape[:2]
        canvas[(size-h)//2:(size-h)//2+h,(size-w)//2:(size-w)//2+w]=crop
        views=[canvas]+[render(parts,p,t,h,size) for t,h in [(row['turn'],row['height']),(row['turn']+180,17),(0,83)]]
        cv2.imwrite(str(directory/(n+'.jpg')),np.hstack(views),[cv2.IMWRITE_JPEG_QUALITY,94])

def render(parts,p,turn,elev,size):
    a,b=np.radians([turn,elev])
    front=np.array([np.sin(a)*np.cos(b),np.sin(b),np.cos(a)*np.cos(b)])
    right=np.array([np.cos(a),0,-np.sin(a)])
    up=np.cross(front,right)
    matrix=np.array([right,-up,front]).T
    q=p@matrix
    scale=.92*size/max(np.ptp(q[:,:2],axis=0))
    center=(q.max(0)+q.min(0))/2
    canvas=np.full((size,size,3),200,np.uint8)
    depth=np.full((size,size),-1e8)
    light=front*.49+up*.74-right*.47
    for data,tex in parts:
        pts=(data[:,:3]@matrix-center)*scale+size/2
        shade=.67+.55*np.maximum(data[:,3:6]@light,0)
        tris=pts.reshape(-1,3,3)
        low=np.floor(tris.min(1)).astype(int)
        high=np.ceil(tris.max(1)).astype(int)
        for i,(v,e,f) in enumerate(tris):
            e,f=e-v,f-v
            det=e[0]*f[1]-e[1]*f[0]
            if det>=-1e-6: continue
            x,y,_=low[i]
            X,Y,_=high[i]
            dx=np.arange(x,X)-v[0]
            dy=np.arange(y,Y)[:,None]-v[1]
            u=(dx*f[1]-dy*f[0])/det
            w=(dy*e[0]-dx*e[1])/det
            z=v[2]+u*e[2]+w*f[2]
            buf=depth[y:Y,x:X]
            mask=(u>=-1e-6)&(w>=-1e-6)&(u+w<=1.000001)&(z>buf)
            if not mask.any(): continue
            buf[mask]=z[mask]
            weights=np.stack([1-u[mask]-w[mask],u[mask],w[mask]],axis=1)
            uv=(weights@data[3*i:3*i+3,6:8]*len(tex)).astype(int).clip(0,len(tex)-1)
            rgb=tex[uv[:,1],uv[:,0]]*(weights@shade[3*i:3*i+3])[:,None]
            canvas[y:Y,x:X][mask]=rgb.clip(0,255)
    return canvas

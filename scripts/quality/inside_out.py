"""Which models show the inside of a face where the outside should be: python scripts/quality/inside_out.py <folder with .npz and .json> ... Leaves have one side only and are always on the list."""
import numpy as np, json, glob, sys, os
for d in sys.argv[1:]:
    for f in sorted(glob.glob(d+'/*.npz')):
        z=np.load(f); m=json.load(open(f[:-4]+'.json')); T=[]
        for k in z.files:
            if k in m['parts']: T.append((z[k][:,:3]+np.array(m['parts'][k]['centre'])).reshape(-1,3,3))
        T=np.concatenate(T); lo,hi=T.min((0,1)),T.max((0,1)); bad=tot=0
        N=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0])
        for ax in range(3):
            u,v=[i for i in range(3) if i!=ax]
            R=96; W=np.full((R,R),-np.inf); S=np.zeros((R,R)); W2=np.full((R,R),np.inf); S2=np.zeros((R,R))
            P=np.stack([(T[...,u]-lo[u])/(hi[u]-lo[u]+1e-6)*R,(T[...,v]-lo[v])/(hi[v]-lo[v]+1e-6)*R],-1)
            for t,p,n in zip(T,P,N):
                x0,y0=np.maximum(np.floor(p.min(0)).astype(int),0); x1,y1=np.minimum(np.ceil(p.max(0)).astype(int),R)
                if x1<=x0 or y1<=y0: continue
                X,Y=np.meshgrid(np.arange(x0,x1)+.5,np.arange(y0,y1)+.5,indexing='ij')
                a,b,c=p; D=(b[0]-a[0])*(c[1]-a[1])-(c[0]-a[0])*(b[1]-a[1])
                if abs(D)<1e-9: continue
                w1=((X-a[0])*(c[1]-a[1])-(c[0]-a[0])*(Y-a[1]))/D; w2=((b[0]-a[0])*(Y-a[1])-(X-a[0])*(b[1]-a[1]))/D
                q=(w1>=0)&(w2>=0)&(w1+w2<=1); h=t[0,ax]+w1*(t[1,ax]-t[0,ax])+w2*(t[2,ax]-t[0,ax]); s=np.sign(n[ax])
                A=W[x0:x1,y0:y1]; B=S[x0:x1,y0:y1]; g=q&(h>A); A[g]=h[g]; B[g]=s
                A=W2[x0:x1,y0:y1]; B=S2[x0:x1,y0:y1]; g=q&(h<A); A[g]=h[g]; B[g]=s
            bad+=(S<0).sum(); tot+=(S!=0).sum()
            if ax!=1: bad+=(S2>0).sum(); tot+=(S2!=0).sum()
        r=bad/tot
        if r>.04: print(os.path.basename(f)[:-4],f'{r:.0%}',end=' | ')
    print('--',d)

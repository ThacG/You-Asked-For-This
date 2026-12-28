# Painted finish: brush-like smoothing, ink lines, glow, colour grade and paper grain.
import cv2,sys,numpy as np
d,n,o=sys.argv[1:4]; rd=lambda s:cv2.imread(f'{d}/{n}{s}.png')[:,:,:3]
a=rd('').astype(np.float32)/255; h,w=a.shape[:2]; k=w/1536
def kuwahara(a,r):
    n=2*r+1; g=a.mean(2); best=None
    for sx in (-1,1):
        for sy in (-1,1):
            an=(r if sx<0 else 0,r if sy<0 else 0); m=cv2.blur(a,(r+1,r+1),anchor=an); v=cv2.blur(g*g,(r+1,r+1),anchor=an)-cv2.blur(g,(r+1,r+1),anchor=an)**2
            best=(m,v) if best is None else (np.where((v<best[1])[...,None],m,best[0]),np.minimum(v,best[1]))
    return cv2.GaussianBlur(best[0],(0,0),.6)
p=kuwahara(a,max(2,int(4*k))); a=a*.4+p*.6
i=rd('_id').astype(np.int32); nr=rd('_n').astype(np.float32)/255; z=rd('_z')[:,:,0].astype(np.float32)/255
def df(x,f): return np.maximum(f(x-np.roll(x,1,0)),f(x-np.roll(x,1,1)))
e=(df(i,lambda q:np.abs(q).max(2))>3).astype(np.float32); c=np.clip((df(nr,lambda q:np.abs(q).max(2))-.22)*3,0,1)*.6
zz=np.minimum(z,np.minimum(np.roll(z,1,0),np.roll(z,1,1))); near=np.clip(1.15-zz*300/150,.12,1)
sil=(df(z,np.abs)>.03).astype(np.float32); sil=cv2.dilate(sil,np.ones((max(2,int(4*k)),)*2)); L=np.maximum(np.maximum(cv2.dilate(e,np.ones((2,2)))*.62,c)*near,sil*np.clip(near*1.1,.25,1)*.92)
L[:6]=0; L[:,:6]=0; L=cv2.resize(L,(w,h),interpolation=cv2.INTER_AREA); lum=a.max(2); L*=np.clip(1.45-lum*.75,.35,1)
ink=np.array([.20,.09,.10],np.float32); a=a*(1-L[...,None]*.85)+a*ink*L[...,None]*.85
b=np.clip(a-.74,0,1)*2.2; g=sum(cv2.GaussianBlur(b,(0,0),s*k)*q for s,q in((5,.2),(18,.2),(60,.16))); a=1-(1-np.clip(a,0,1))*(1-np.clip(g,0,1))
m=a.mean(2,keepdims=True); a=m+(a-m)*1.16; a=np.clip(a,0,1); a=a*.75+(a*a*(3-2*a))*.25
y,x=np.mgrid[0:h,0:w]; v=1-.3*np.clip(((x/w-.5)**2+(y/h-.5)**2)*2.2-.2,0,1)[...,None]
r=np.random.default_rng(2); t=cv2.GaussianBlur(r.normal(0,1,(h,w)).astype(np.float32),(0,0),1.1)[...,None]*.02+1
cv2.imwrite(o,(np.clip(a*v*t,0,1)*255).astype(np.uint8))

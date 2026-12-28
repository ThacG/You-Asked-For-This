import cv2,sys,numpy as np
i,o=sys.argv[1:3]; a=cv2.imread(i)[:,:,:3].astype(np.float32)/255; h,w=a.shape[:2]
p=cv2.edgePreservingFilter((a*255).astype(np.uint8),flags=1,sigma_s=9,sigma_r=.12).astype(np.float32)/255; a=a*.6+p*.4
b=np.clip(a-.72,0,1)*2.2; g=sum(cv2.GaussianBlur(b,(0,0),s*w/1536)*k for s,k in((6,.18),(18,.14),(48,.1))); a=1-(1-np.clip(a,0,1))*(1-np.clip(g,0,1))
m=a.mean(2,keepdims=True); a=m+(a-m)*1.08; y,x=np.mgrid[0:h,0:w]; v=1-.2*np.clip(((x/w-.5)**2+(y/h-.5)**2)*2.2-.25,0,1)[...,None]
cv2.imwrite(o,(np.clip(a*v,0,1)*255).astype(np.uint8))

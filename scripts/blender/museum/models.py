"""Museum mesh sources. Build via go.py."""
import sys,math
from pathlib import Path
sys.dont_write_bytecode=True
HERE=Path(__file__).resolve().parent
sys.path[:0]=[str(HERE),str(HERE.parent/'city')]
from town import *
import sculpt as S
sys.path.insert(0,str(HERE))
from solids import museum,steps
B='tstoneL:bone'
I='tcream:bone'
G='tgold:metal'
D='tbronze:metal'
W='twoodD:beam'
C='tplaster:carved'
N='tblack:paint'
L='twarmL:shiny'
R='tredD:cloth'
U='tblueD:skin'
F='twhite:ceramic'
A='tstone:bone'
sides=(-1,1)
def b(x,y,z,w,d,h,m,e=0,r=(0,0,0)):
    box((x,y,z),(w,d,h),m,e,r,seg=1)
def disk(x,y,z,r,h,m,n=12,t=None,e=0):
    cyl((x,y,z),r,h,m,b=e,n=n,r2=t)
def orb(p,r,m=G,n=8):
    ball(p,r,m,n=n)
def line(p,q,r,m=G,k=6):
    sweep([p,q],r,m,k)
def arc(points,r,m=G,k=6,count=3):
    sweep(curve(points,count),r,m,k)
def plinth(w,d,h=1):
    for i,(z,f,v,m) in enumerate([(.13,1,.26,W),(.3,.98,.09,G),(.6,.94,.55,W),(.93,.98,.14,D)]):
        b(0,0,z*h,w*f,d*f,v*h,m,.035)
    b(0,-d*.474,.61*h,w*.52,.08,.32*h,G,.025)
def build(name):
    rnd.seed(name)
    models[name]()
    pts=np.array([tuple(v) for p,*_ in kit.TRIS for v in p])
    lo,hi=pts.min(0),pts.max(0)
    origin=(lo+hi)*.5
    origin[2]=lo[2]
    scale=np.array(museum[name]['size'])/(hi-lo)
    if name in ('GrandStairs','LaserPost','LaserPostLow','FuseBox'):   # the code counts on their own origin
        origin[:]=0
        scale[:]=1
    for p,ns,*_ in kit.TRIS:
        for j in range(3):
            p[j]=Vector((np.array(p[j])-origin)*scale)
            ns[j]=Vector(np.array(ns[j])/scale).normalized()
    kit.export(name,sys.argv[sys.argv.index('--')+1])
models={}
for file in ['landmarks','whale','hall','exhibits','fittings','gallery','service']:
    path=HERE/(file+'.py')
    if path.exists(): exec(compile(path.read_text(),str(path),'exec'))
kit.shade=lambda tris,ground,reach:[(*t,[1,1,1]) for t in tris]
for name in sys.argv[sys.argv.index('--')+2:]: build(name)


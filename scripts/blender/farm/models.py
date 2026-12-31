"""Blender entry point. Closed solids, including the undersides. Moving parts use axle origins."""
import sys
from pathlib import Path
sys.dont_write_bytecode=True
HERE=Path(__file__).resolve().parent
sys.path[:0]=[str(HERE),str(HERE.parent/'city')]
from town import *
import math
sys.path.insert(0,str(HERE))
from solids import farm
import paints

W='twoodL:beam'
D='twoodD:beam'
O='ttank:timber'
R='tred:paintwood'
C='tcream:paintwood'
H='tbread:straw'
Y='ttaxi:hay'
M='trust:rust'
B='tblack:rubber'
G='tbin:paint'
A='tamber:food'
K='tglass:ceramic'
S=[STONE,STONED,STONEB,STONEC]
wood=[W,O,'tbrownS:beam','tbronze:beam']
reds=[R,'tredD:paintwood','tbrick:paintwood',R]
roof=['tcorn:slate','tironL:slate','tcorn:slate','tironL:slate','tslateD:slate']
pick=rnd.choice
def block(x,y,z,w,d,h,m,b=0,rot=(0,0,0)):
    box((x,y,z),(w,d,h),m,b,rot,seg=1)

def pitch(points,depth,cols,rows,trim=C,tiles=None,odd=.065,patches=()):
    # patches: wide boards nailed over a hole. side, which slope, along it -.5 to .5, y, length, width, turn
    for s in (-1,1):
        for ((x,z),(xx,zz)),count in zip(zip(points,points[1:]),rows):
            length=math.hypot(xx-x,zz-z)
            with at((s*(x+xx)/2,0,(zz+z)/2),(0,s*degrees(atan2(z-zz,xx-x)),0)):
                block(0,0,-.23,length+.32,depth-.32,.52,D)
                for j in range(count):
                    div=cols+j%2
                    step=depth/div
                    for i in range(div):
                        block(s*((j+.5)/count-.5)*length,(i+.5-div/2)*step,.08+u(-.03,.03),
                              length/count+.19,step-.045,.21,pick(tiles or (roof if rnd.random()>odd else wood)),0,(0,s*4,0))
                for side,slope,along,y,long,wide,turn in patches:
                    if side==s and points[slope]==(x,z):
                        with at((s*along*length,y,.33),(0,s*4,turn)):
                            for i in range(3):
                                block(s*u(-.25,.25),(i-1)*wide/3,u(0,.06),long,wide/3-.06,.3,wood[i%2],0)
                                for t in (-1,1): block(t*(long/2-.5),(i-1)*wide/3,.2,.24,.24,.12,IRON)
                for t in (-1,1):
                    block(0,t*(depth/2-.09),-.22,length+.38,.29,.7,trim,.055)
    block(0,0,points[0][1]+.18,.88,depth,.52,IRONL,.1)

def sash(x,z,w,h,light=K,bevel=True):
    block(x,-.12,z,w,.26,h,light)
    for s in (-1,1):
        block(x+s*w/2,-.25,z,.33,.42,h+.45,C,.05 if bevel else 0)
        block(x,-.29,z+s*h/2,w+.84,.6,.37,C,.05 if bevel else 0)
    block(x,-.31,z,.15,.23,h,C)
    block(x,-.33,z+.3,w,.24,.17,C)

def barn():
    block(0,0,-.05,52,38,.1,'twoodD:planks')
    for s in (-1,1):
        block(s*25.73,0,10.5,.56,38,21,'tbrownD:planks')
        for z in (4.1,14.5):
            block(s*25.31,0,z,.39,38,.51,O)
        for y in (-17,-8,1,10,17):
            block(s*25.35,y,10,.83,1.44,20,W,.08)
    pts=[(0,41),(15,34.5),(28.75,19.6)]
    pitch(pts,44,13,[5,6],odd=.02,patches=[(1,1,-.28,-9,8.4,5.4,0),(1,0,.1,-14.5,6.6,5,4),(1,0,.2,6,5.6,3.6,-5),(-1,1,-.1,9,7.4,5,0),(-1,0,.15,-6,6.4,4.4,5)])
    for side in range(4):
        with wall(side,54,40):
            g=[7,0,4.5,0][side]
            width=27 if g else 20
            # Each board follows the broken pitch of the gambrel.
            for s in (-1,1):
                for left,right,base in ([(0,g,14),(g,15,0),(15,27,0)] if g else [(0,20,0)]):
                    count=round((right-left)/1.34)
                    for i in range(count):
                        a=left+i*(right-left)/count
                        b=a+(right-left)/count
                        def top(v):
                            return (41-v*6.5/15 if v<=15 else 34.5-(v-15)*14.9/13.75) if g else 21.52
                        plate([(s*a,base),(s*b,base),(s*b,top(b)),(s*a,top(a))],1,pick(reds),(0,1,0),(90,0,0),.042 if side==0 else 0,1)
                for i in range(2):
                    step=(width-g)/6
                    for j in range(6):
                        block(s*(g+step*(j+.5)),-.1,.78+1.56*i,step-.025,.84,1.56,pick(S),.18 if i==0 or g else 0)
                block(s*(width-.5),-.13,11.85,1,.55,17.6,C,.07)
                for v in ([20.9] if g else [6,15]):
                    sash(v*s,9.2,3.45,4.95,'g_warm',side==0)
                if g:
                    # Doors parked on their tracks, two heavy diagonal braces per leaf.
                    for i in range(6):
                        block(s*(g+(i+.5)*g/6),-.61,7.05,g/6,.68,13.9,pick(reds),.055)
                    for x in [g+.44,2*g-.44]:
                        block(s*x,-.96,7,.88,.36,14,C,.07)
                        for z in [1,6.9,13]:
                            cyl((s*x,-1.19,z),.14,.17,IRON,(90,0,0),0,6)
                    for z in [.55,7,13.46]:
                        block(s*g*1.5,-.97,z,g,.4,.93,C,.055)
                    for z in [.6,13.5]:
                        bar((s*(g+.55),-.97,z),(s*(2*g-.55),-.97,7),.38,C,.88)
                    block(s*(g+.56),.98,7.5,1.12,1.1,15,W,.08)
            if g:
                block(0,-.36,14.79,4*g+1.8,1.32,1.58,C,.1)
                for s in (-1,1):
                    for z in (2.2,11.8):
                        block(s*(2*g-1),-1.23,z,1.9,.23,.37,IRON)
                        cyl((s*(2*g-.51),-1.28,z),.23,.88,M,b=0,n=6)
                    block(s*(g+.45),-1.26,6,.19,.29,1.43,IRON)
                block(0,-.5,15.68,4*g+2,.72,.28,IRON)
                if side==0: gooseneck(0,18.2,2.3)
                block(0,-.2,24,9,.51,9,'tredD:paintwood')
                for s in (-1,1):
                    block(4.56*s,-.5,24,.78,.62,9.6,C,.06)
                    block(0,-.54,24+s*4.5,10,.64,.76,C,.06)
                    bar((-4*s,-.57,20),(4*s,-.57,28),.39,C,.84)
                for j in range(7):
                    block(0,-.23,31+j*.58,4.8-j*.28,.53,.38,D)
            else:
                for z in [3,15,20]:
                    block(0,1.28,z,39,.78,.87,O)
    for s in (-1,1):
        for y in (-15,-5,5,15):
            block(s*26.91,y,10.7,.37,.34,21.4,'tbrickD:paintwood')
    for y in (-17,-8,1,10,17):
        block(0,y,20,52.6,.92,1.2,W,.08)
        for s in (-1,1):
            block(s*25.3,y,19.72,1.5,1.7,1.63,D)
            bar((25.6*s,y,14),(19*s,y,20),.85,O)
            for (x,z),(xx,zz) in zip(pts,pts[1:]):
                bar((x*s,y,z-.8),(xx*s,y,zz-.8),1,W)
            bar((0,y,20),(s*14.9,y,34),.81,W)
    for i in range(7):
        x,y,z=-15+(i%2)*5.1,-13+(i//2%2)*4.2,1.7+3.4*(i//4)
        block(x,y,z,5,4,3.4,Y,.32)
        for s in (-1,1): block(x+s*1.5,y,z,.24,4.08,3.46,O)
    for i in range(37):
        block(u(-7,7),u(-21.5,-13),.034,u(.4,1.6),.11,.068,pick([H,Y]),0,(0,0,u(0,180)))
    with at((0,5,0)):
        block(0,0,41,6,6,6,R,.15)
        for i in range(4):
            with wall(i,6,6):
                for j in range(5): block(0,-.08,41+j*.56,4.6,.35,.37,D,0,(15,0,0))
                block(2.8,-.11,42,.55,.32,4,C)
        pitch([(0,45.55),(3.75,43.78)],7.6,4,[2])

def blade(x,y,z,a,l,h,w,m):
    # Triangular midrib section, taper to a tip. Both faces have thickness.
    with at((x,y,z),(0,0,a)):
        loft([[(p,-q,r),(p,q,r),(p,0,r+.14*q+.03)] for p,q,r in
              [(0,.08,0),(.38*l,w,.71*h),(.77*l,w*.74,.65*h),(l,.024,-.063*h)]],m,65)

def corn(stub=False):
    ripe=(LEAF[1],LEAF[1],LEAF[0],LEAF[1],LEAF[0],"twarmL:straw")  # harvest time: light green, some leaves already dry
    for i in range(4):
        for j in range(4):
            x,y=(i-1.5)*2.25+u(-.28,.28),(j-1.5)*2.25+u(-.28,.28)
            h=u(.52,1) if stub else u(6.45,7.83)
            cyl((x,y,h/2),.18,h,pick([H,Y] if stub else LEAF),b=0,n=3,r2=.115)
            if stub:
                sweep([(x,y,.14),(x+u(-.86,.86),y+u(-.73,.73),u(.23,.49))],[.14,.027],pick(LEAF),3)
                continue
            a=u(0,360)
            for k in range(3):
                blade(x,y,1.16+k*2.09,a+k*151,2.42,3.04,.66,pick(ripe))
            if (i+j)%2==0:
                with at((x,y-.3,h*.56),(15,0,0)): lathe([(0,0),(.47,.95),(0,2.5)],Y,(0,0,0),n=6)
            for s in ((-1,1) if i+j else (1,)): sweep([(x,y,h-.2),(x+.36*s,y+.2*s,h+1.05+.12*s)], [.22,.04],Y if s>0 else H,3)

def cornfar():
    """What a block looks like from far away: sixteen plants, each a pointed bundle of leaves with a golden tip."""
    for i in range(4):
        for j in range(4):
            x,y=(i-1.5)*2.45+u(-.3,.3),(j-1.5)*2.45+u(-.3,.3)
            h=u(6.7,7.9)
            lean=(u(-5,5),u(-5,5),u(0,90))
            with at((x,y,0),lean):
                lathe([(0,0),(.45,0),(1.45,h*.55),(.5,h*.93),(0,h+1.15)],[pick(LEAF),pick(LEAF),pick((LEAF[1],LEAF[0])),pick((Y,H))],(0,0,0),n=4)

def wheel(back):
    r,w=(3.4,1.94) if back else (1.95,1.15)
    with at(rot=(0,90,0)):
        lathe([(0,-w*.44),(.77*r,-w*.44),(.94*r,-w*.34),(.955*r,w*.32),(.85*r,w*.5),(.62*r,w*.5),(.58*r,w*.41),(.54*r,w*.33),(.34*r,w*.33),(.24*r,w*.48),(0,w*.48)], [B]*5+[M,R,REDD,R,M],n=20)
        for i in range(16 if back else 0):
            with at(rot=(0,0,i*22.5)):
                for s in (-1,1):
                    block(r*.954,0,s*w*.166,.089*r,.088*r,w*.365,'tcorn:rubber',0,(s*23,0,0))
        if not back:
            for s in (-1,1):
                torus((0,0,s*.2),1.83,.12,'tcorn:rubber',n=20,k=4)
        for i in range(6):
            a=i*pi/3
            cyl((r*.32*cos(a),r*.32*sin(a),w*.42),.104,.3,IRONL,b=0,n=6)
        cyl((0,0,w*.5),r*.19,.28,M,b=.055,n=12)

def tractor():
    block(0,-.15,2.63,3.45,13.5,1.13,G,.26)
    for y,r in [(-5.2,1.95),(4.1,3.4)]:
        cyl((0,y,r),.43,7,IRON,(0,90,0),.05,12)
    box((0,-3.9,5.38),(4.1,7.1,4.83),G,.83,seg=3)
    cyl((0,-7.39,7.02),.27,.2,CHROME,(90,0,0),.04,12)
    block(0,-7.42,5.34,2.94,.16,3.2,B,.07)
    for j in range(7): block(0,-7.52,4+j*.45,3.08,.21,.145,'tbronze:ironwork',.05)
    for s in (-1,1):
        for j in range(4):
            block(s*1.787,-5.95+j*1.51,7.535,.064,u(.39,1.23),.048,pick([M,IRONL]),0,(0,s*44,0))
        x=s*2.12
        cyl((x,-6.57,6.08),.66,1.22,G,(90,0,0),.15,16)
        cyl((x,-7.2,6.08),.55,.21,'twarmL:shiny',(90,0,0),.065,16)
        torus((x,-7.33,6.08),.49,.09,CHROME,(90,0,0),16,4)
        block(x,-3.28,4.43,.23,4.8,2.34,IRON,.09)
        for j in range(5):
            cyl((x*1.09,-5+j*.84,4.31),.29,1.73,M,b=.071,n=8)
        sweep([(x,-5.5,5.4),(x*1.17,-5,5),(x*1.17,-1.95,5),(x,-1.4,4.3)],.17,IRONL,7)
        block(x,-3.9,6.37,.12,6.12,.15,'tgold:metal')
        block(s*2.14,.85,2.83,1.51,2.72,.35,G,.09)
        with at((s*3.34,4.1,3.4)):
            loft([[(v,r*cos(a),r*sin(a)) for v,r in [(-1.16,3.58),(1.16,3.58),(1.16,3.8),(-1.16,3.8)]] for a in np.linspace(.29,2.87,15)],G,42)
            block(-s*1.26,0,1.49,.45,4,3.9,G,.16)
    cyl((-.86,-4.87,8.95),.42,2.65,M,b=.1,n=14)
    sweep([(-.86,-4.87,10),(-.86,-4.87,10.53),(-.86,-4.68,10.87),(-.86,-4.19,10.87)],.216,IRON,10)
    cyl((0,4,4.17),.57,2.78,IRON,b=.08,n=12)
    for y,z,d,h,tilt in [(4,5.7,2.82,.86,0),(5.22,6.89,.79,2.93,-16)]:
        box((0,y,z),(3.23,d,h),'tbrownD:leather',.38,(tilt,0,0),2)
    sweep([(0,0,3.1),(0,1.65,7.74)],.16,IRON,8)
    with at((0,1.65,7.74),(-23,0,0)):
        torus((0,0,0),1.2,.115,B,n=18,k=6)
        for i in range(3): bar((0,0,0),(1.2*cos(i*2*pi/3),1.2*sin(i*2*pi/3),0),.1,IRON)
    block(0,6.69,2.12,1.11,1.4,.58,M,.1)

models=dict(RedBarn=barn,CornBlock=corn,CornFar=cornfar,FarmTractor=tractor,WheelFront=lambda:wheel(False),WheelBack=lambda:wheel(True))
if (HERE/'yard.py').exists():
    exec((HERE/'yard.py').read_text())
    exec((HERE/'feed.py').read_text())

def fit(name,fn):
    rnd.seed(name)
    fn()
    if name in farm and name not in ('FarmTractor','WindMill','RedBarn','FarmHouse','FeedStore','FarmTrailer'):
        points=np.array([tuple(v) for p,*_ in kit.TRIS for v in p])
        lo,hi=points.min(0),points.max(0)
        scale=Vector(np.array(farm[name]['size'])/(hi-lo))
        origin=Vector(((lo[0]+hi[0])/2,(lo[1]+hi[1])/2,lo[2]))
        for p,ns,*_ in kit.TRIS:
            p[:]=[Vector([(v[i]-origin[i])*scale[i] for i in range(3)]) for v in p]
            for v in ns: v[:]=Vector([v[i]/scale[i] for i in range(3)]).normalized()
    kit.export(name,sys.argv[sys.argv.index('--')+1])

kit.shade=lambda tris,ground,reach:[(*t,[1,1,1]) for t in tris]
for name in sys.argv[sys.argv.index('--')+2:]:
    fit(name,models[name])

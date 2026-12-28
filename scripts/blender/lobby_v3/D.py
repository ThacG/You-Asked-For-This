import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from kit3 import *
F1=c_('d1','3B4A63',.15); F2=c_('d2','47587A',.18); MU=[mat('mu%d'%i,h,.5,0,.7) for i,h in enumerate(('38E0C0','B36BFF','FF6FB0','5FB8FF'))]; STEM=c_('stem','E9DFF7',.6)
q=random.Random(4)
for x in range(-110,110,11):
    for y in range(-90,90,11): box((x+(y//11%2)*5.5,y,-.6+q.uniform(-.08,.08)),(10.8,10.8,1.2),(F1,F2)[q.random()<.5],.35)
box((0,0,-1.6),(260,260,1),BLK,0)
def shroom(c,s=1,k=0,tilt=.1):
    with at(c,rot=(tilt,-tilt,k)): horn([(0,0,0),(.6,0,3),(0,0,6.4)],1.1,.7,STEM); lathe([(0,.4),(2,0),(4.2,-.6),(4.6,0),(3.6,2),(2,3.2),(0,3.6)],MU[k%4],(0,0,6.4)) if s else 0; [ball((2.6*math.cos(a),2.6*math.sin(a),8.7),(.6,.6,.35),LWS) for a in (0,1.5,3,4.4)]
def shr(c,s,k=0):
    with at(c,sc_=s): shroom((0,0,0),1,k)
def snail():
    ball((0,2,3),(6.4,15,3),LIME); horn([(0,-10,3),(0,-14,7),(0,-13.6,12)],3.4,2.6,LIME); ball((0,-14,12.6),(3.9,3.4,3.2),LIME); ball((0,-15,12.2),(3,2.9,1.9),LIME)
    horn([(-1.8,-17.0,11.4),(0,-17.8,10.6),(1.8,-17.0,11.4)],.22,.22,BLK); [(horn([(s*1.6,-14,14.6),(s*3,-14.4,19)],.55,.4,LIME),eye((s*3.1,-14.8,20.2),1.9,(-s*.4,-.2),LIME),ball((s*2.9,-16.2,12),(.8,.5,.5),PNK)) for s in (-1,1)]
    with at((3.6,4,5.4)):
        torus((0,0,8.4),8.4,1.5,ORG,(0,pi/2,0)) if 0 else None
def snailpod():
    with at((0,0,0),.75):
        snail()
        with at((0,5,12)):
            ball((0,0,0),(6.6,9.6,9.6),ORG)
            for s in (-1,1):
                pts=[];
                for k in range(34): a=k*.38; r=9.4*(1-k/36); pts.append((s*(5.2+k*.075),r*math.cos(a),r*math.sin(a)))
                horn(pts,1.5,.6,(YE if s<0 else YE))
            torus((0,0,0),9.6,.9,RED,(0,pi/2,0)); [box((0,10.0*math.cos(a),10.0*math.sin(a)),(4,.8,2.2),INT,.2,(a,0,0)) for a in (.7,1.3,1.9,2.5)]
    with at((-7.6,1,1.4),.1): door((0,0,0),6.4,8,3,seat=PUR,fr=RED); box((0,1.4,4.6),(8,4,9),ORG,1.5)
    cyl((2,5,24),1.1,5,CH); torus((2,5,26.4),1.1,.35,YE); [ball((2+k,5,28+k*2),(1.2+k*.4,)*3,SMK) for k in range(3)]
def angler():
    with at((0,1,8.4)):
        ball((0,1,0),(9.4,11,8.4),NAVY); ball((0,.4,-1.6),(8.6,10.8,6.6),TEAL); [plate([(0,0),(s*6,3.6),(s*7.4,1),(s*7,-2),(s*5,-4),(0,-2.4)],.9,PUR,(s*8.6,1,0),b=.3) for s in (-1,1)]; plate([(-5,0),(4,0),(3,5),(0,3.4),(-2,6),(-5,4)],.8,PUR,(0,3,7.4),(0,0,pi/2),.3); plate([(0,0),(-6,7),(-7.4,3),(-6,0),(-7.4,-3),(-6,-7)],.9,PUR,(0,11,0),(0,0,-pi/2),.3)
        for s in (-1,1): eye((s*5.6,-7.4,4.4),2.1,(-s*.5,.2),PUR)
        door((0,-8.6,-7),9,8.8,2.6,seat=ORG,fr=PUR)
        for k in range(8): t=pi*(k+.5)/8; cone((4.7*math.cos(t),-11.5,-2.7+4.7*math.sin(t)),.62,2.3 if k%2 else 1.6,WH,(0,-pi/2-t,0))
        for x in (-3.6,3.6): cone((x,-11.6,-6.6),.6,1.9,WH)
        horn([(0,-3,8),(0,-6,16),(0,-14,18),(0,-17,13.6)],.8,.35,PUR); ball((0,-17,12),(1.6,1.6,1.6),mat('lure','7DFFC4',1,0,2.4)); point((0,-18.5,12),3500,(.5,1,.8),1.6)
        for k in range(12): a=k*2.4; ball((9.0*math.cos(a)*.9,1+9*math.sin(a)*.9,3.6),(.5,.5,.5),CYE)
def crab():
    for s in (-1,1):
        for k in range(3): horn([(s*7,-2+k*4,5),(s*13,-4+k*5.4,8),(s*15,-5+k*6,.4)],1,.4,RED)
        horn([(s*7,-4,6),(s*13,-8,9),(s*12,-9,17),(s*9,-7,20)],1.6,1.3,RED); ball((s*9.6,-7,21.4),(3.4,2.4,3),RED); [horn([(s*(9.6-j*1.4),-7,22.8),(s*(9.6-j*3.6),-7,25.6),(s*(9.6-j*1.4) if 0 else s*(9.6-j*2.2),-7,28)],1.4,.3,CRM if j>0 else RED) for j in (-1,1)]
        horn([(s*2.4,-8,9),(s*2.8,-9.4,12.6)],.5,.4,RED); eye((s*2.8,-9.8,13.6),1.6,(-s*.4,.2),RED)
    ball((0,0,6),(9.6,8.4,4.8),RED); ball((0,-1,4.6),(8.8,8,3.8),CRM); horn([(-2.4,-8.7,5.8),(0,-9.1,4.8),(2.4,-8.7,5.8)],.3,.3,BLK)
    with at((0,1,10)): box((0,0,8),(14,11,15),TEAL,1.6); lathe([(11,0),(9,2.4),(0,5)],YE,(0,0,15.4),n=4,rot=(0,0,pi/4)); door((0,-5.4,2.6),6.4,8,2.2,seat=YE,sill=False,fr=NAVY); [cyl((s*5.4,-5.6,8),1.2,.5,CYE,X90) for s in (-1,1)]; box((0,-6,13.4),(8,.7,2),NAVY,.2); text('EXPRESS',(0,-6.5,13.4),1.3,BULB); stairs((0,-14.6,-9),5,1) if 0 else None; [box((x,-10.4,-3),(.4,.4,13),YE,.1,(-.3,0,0)) for x in (-1.6,1.6)]; [box((0,-12.2+k*.6,-8.4+k*1.9),(3.2,.4,.4),YE,.1) for k in range(7)]
def chickbot():
    for s in (-1,1): horn([(s*4,0,9),(s*5.4,1,5),(s*4.6,0,1)],1,.8,STL); ball((s*5.2,1,5),(1.3,1.3,1.3),ORG); [box((s*4.6+k*1.3,-1.8,.5),(1,4,.9),ORG,.3,(0,0,-k*.4)) for k in (-1,0,1)]
    with at((0,0,6.6)):
        ball((0,1,7),(9,9,8.2),WH); [torus((0,1,z),r,.3,STL) for z,r in ((3,8),(11.4,7.8))]; door((0,-6.6,.2),6.8,8.4,3,seat=RED,sill=False,fr=ORG); ball((0,-1.6,17.6),(5,4.8,4.8),WH); lathe([(4.9,0),(5,1.2)],CH,(0,-1.6,17.6)); [eye((s*2.2,-5.6,18.8),1.5,(0,.1),STL) for s in (-1,1)]; cone((0,-6,16.6),1.4,3.2,ORG,X90); [ball((0,-3.6+k*2.2,22.6-abs(k-1)*.5),(.8,1.5,1.9),mat('muc','FF4A4A',.4,0,1.2)) for k in range(3)]
        for s in (-1,1): plate([(0,0),(s*5,2),(s*7,-1),(s*5.6,-2),(s*6,-4),(s*4,-4.4),(0,-5)],1.3,STL,(s*8.4,1,9),b=.4); ball((s*8.6,1,8),(1.6,1.6,1.6),ORG)
        box((0,-11.6,-3.6),(5,6.4,.5),STL,.15,(.95,0,0)); booster((-5,8.4,2),1.9,9,RED); booster((5,8.4,2),1.9,9,RED)
def frog():
    ball((0,1,7),(9.6,9,7),GRS); ball((0,-1,5.2),(8.8,8.2,5.6),CRM); ball((0,-2,10.4),(9,7.4,4.4),GRS); [eye((s*5,-4,15),2.7,(-s*.2,.4),GRS) for s in (-1,1)]
    with at((0,-6.8,3.4)): ball((0,.4,3.4),(6.4,3,3.6),BLK); ball((0,-.3,3.4),(5.6,2.7,3),INT); [crew((x,-3,1.6),0,(2.7,2.8),s=.62) for x in (-2.6,0,2.6)]; ball((0,-2.4,1),(4,3,.7),PNK)
    for s in (-1,1): horn([(s*7,4,4),(s*14,7,0),(s*10,8,-8),(s*13,9,-16)],3,1.1,GRS); [horn([(s*13,9,-16),(s*13+k*2.2,7,-19)],.8,.5,GRS) for k in (-1,0,1)]; [ball((s*13+k*2.2,7,-19.4),(1,1,1),LIME) for k in (-1,0,1)]; horn([(s*7,-3,5),(s*13,-6,9),(s*16,-7,14)],1.8,.9,GRS); [ball((s*16+k*1.5,-7.4,15+(1-abs(k))),(.9,.9,.9),LIME) for k in (-1,0,1)]; ball((s*4,2,13),(1.6,1.6,.8),LIME)
    dome((0,2,14),3.6,YE); cyl((0,2,14),4.3,.4,YE)
put((-33,-20,0),.05,1,snailpod,2,1,12,33); put((38,-21,0),-.42,5,angler,0,0,11,31); put((-27,24,0),.2,2,crab,4,1,12.5,34); put((27,24,0),-.25,4,chickbot,3,1,11,34)
with at((0,54,0)): pad(3,13,ring=CYE); [torus((0,0,1.5+k*1.2),12-k*2.6,.5,ME) for k in range(4)]; point((0,-4,8),14000,(.4,1,.8),4)
# portal
with at((0,92,50)):
    q=random.Random(8)
    for k in range(30): a=2*pi*k/30; rock((30*math.cos(a),q.uniform(-2,2),30*math.sin(a)),(5,5,5),(ROCK,ROCK2)[k%2],k%5,2)
    cyl((0,2,0),29,.5,mat('pd','0E5C5A',1,0,.8),X90,0,64)
    for j in range(5):
        pts=[]
        for k in range(26): t=k/25; a=j*2*pi/5+t*4.4; r=27.5*(1-t)**.8+.4; pts.append((r*math.cos(a),1-t*1.5,r*math.sin(a)))
        horn(pts,2.6,.5,(ME,CYE,MES)[j%3])
    torus((0,.6,0),27,.8,ME,X90); ball((0,0,0),(5,2,5),mat('pc','E9FFF6',1,0,7)); point((0,-14,0),70000,(.45,1,.8),8)
with at((-2,62,40),rot=(-.18,.2,.12)): frog()
for k in range(26): t=k/25; ball((q.uniform(-7,7)*(1-t*.3),56+q.uniform(-4,4),4+t*30),(.5,.5,q.uniform(.7,1.9)),(ME,CYE)[k%2])
sign((25,58,45),6,3,1.35)
# cavern
q=random.Random(2)
for k in range(34):
    a=pi*(-.08+1.16*k/33); d=q.uniform(116,134);
    if abs(k-16.5)<4: d+=22
    s=q.uniform(20,32); rock((d*math.cos(a)*.86,d*math.sin(a),q.uniform(6,20)),(s,s,s*1.5),(ROCK,ROCK2)[k%2],k%7); rock((d*math.cos(a)*.92,d*math.sin(a)*1.06,q.uniform(62,84)),(s*1.1,s*1.1,s*1.4),(ROCK,ROCK2)[k%2],k%6)
for k in range(46): x=q.uniform(-100,100); y=q.uniform(-20,96); L=q.uniform(14,34);
for k in range(30):
    x=q.uniform(24,100)*(1 if k%2 else -1); y=q.uniform(0,96); L=q.uniform(16,38); cone((x,y,92),q.uniform(4,8),L,(ROCK,ROCK2)[k%2],(pi,0,0),n=7)
for i,(x,y,s) in enumerate(((-62,8,2.4),(-70,22,3.4),(-54,46,2.6),(66,10,2.6),(72,28,3.6),(54,48,2.4),(-84,50,4.6),(86,56,4.4),(-60,-20,1.3),(62,-24,1.3),(-16,74,1.8),(17,76,1.6),(-56,-32,.9),(57,-34,1),(-48,60,1.6),(46,66,1.8))): shr((x,y,0),s,i); point((x,y-3*s,5.6*s),900*s*s,((.4,1,.85),(.7,.45,1),(1,.5,.7),(.4,.7,1))[i%4],s)
# upper walk and shops
for s in (-1,1):
    box((s*70,64,19),(44,16,2.4),WD,.4); rail((s*48,56.4,20),(s*92,56.4,20),3.4,False); [cyl((x,60,9),1.2,18,CRUST) for x in (s*52,s*70,s*88)]; stall((s*72,66,20),-s*.45,'BUG BAR' if s<0 else 'HATS',(PUR,TEAL)[s>0],CRM,int(s>0),15); [crew((s*(54+k*4),60,20.2),-s*.5,(2.6,.3)) for k in range(2)]
stall((-63,-6,0),1.05,'GOO-DLES',LIME,CRM,0,13); stall((63,-4,0),-1.05,'PET CARE',PNK,CRM,1,13)
for p,q2 in (((-78,-6,40),(-30,44,46)),((78,-6,40),(30,44,46)),((-60,-26,54),(0,-20,49)),((0,-20,49),(60,-26,54))): bulbs(p,q2,5,15)
q=random.Random(6)
for k in range(70): s=q.uniform(.16,.38); ball((q.uniform(-60,60),q.uniform(-40,70),q.uniform(4,46)),(s,s,s),(BULB,ME,CYE,PKE)[k%4])
for x,y,a,b in ((-12,-48,9,3.6),(14,-33,7,2.6),(-8,-6,8,3),(12,2,7,3)): add(mesh('pud',lambda bm:bmesh.ops.create_circle(bm,cap_ends=True,segments=40,radius=1),mat('puddle','20304F',.02),False),(x,y,.16),(0,0,.2),(a,b,1))
console((-20.5,-35,0),.35,4,1.05); crew((-19,-41,0),pi+.25,(1.5,.2),shirt=RED,hat=True); crew((-25,-39,0),2.6,(2.8,2.8),shirt=TEAL); crew((-30,-39,0),2.9,(.6,-.6),shirt=PNK); console((21.5,-35,0),-.35,6,.95)
crew((9,-44,0),pi-.7,(2.9,.2),shirt=PUR); crew((13.4,-47,0),pi-.4,(.3,1.6),shirt=ORG,hat=False); crew((2,-22,0),pi,(2.8,2.8),shirt=BL); crew((-5,-17,0),2.4,(2.9,.1),shirt=YE); crew((7,-12,0),pi-.1,(.1,2.8),shirt=RED); crew((-9,0,0),2.9,(2.7,2.9)); crew((10,8,0),3.4,(2.8,.2)); crew((0,28,0),3.1,(2.7,2.7)); crew((-5,32,0),3,(.2,2.7)); chicken((3,-37,0),1.2,.95); robot((14,-24,0),.4,1.1,.9); drone((-12,-10,28),.4,'WORMS',.95,.15)
guide([(0,-78),(0,-14)],1.0,MES); [arrow((0,y,.2),1.5) for y in (-62,-50,-28)]
key(1.3,(.6,.65,1),(45,0,-40)); area((0,-72,50),50,22000,(1,.84,.7),(0,0,8)); area((-60,20,70),30,22000,(.75,.5,1),(-10,10,0)); area((60,20,70),30,22000,(1,.55,.6),(10,10,0)); point((0,20,44),20000,(.5,1,.85),6)
finish3('D',(0,-84,26),(0,6,23),21.3,[(0,'2A2458'),(.5,'151238'),(1,'0A0A20')],.55,.25,('4B3F9A',90,300,.55))

import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from kit import *
floor(-56,56,-56,48,8,FD,mat('fd2','323B44',.3))
guide([(-4,-54),(0,-20),(0,10)],1.2); 
for y in (-34,-22,-10): arrow((-1.5 if y<-30 else 0,y,.12),1.3)
box((0,48,28),(112,1.2,60),CH2,.1); box((-56,-4,28),(1.2,104,60),CH2,.1); box((56,-4,28),(1.2,104,60),CH2,.1)
for x in range(-48,49,16): box((x,47,28),(2.2,2,58),GR,.4); 
for x in (-40,40): windows(x-7,x+7,31,11,47,n=2)
# machine body around lift
with at((0,18,0),0,1.2): lift(3.9)
board((0,14.6,23),24)
for s in (-1,1):
    box((s*22,24,13),(17,16,26),CH,1.2); box((s*22,15.6,13),(14,1,21),GR,.5); box((s*22,15,21.5),(11,.6,3.2),CH2,.3)
    for k in range(4): cyl((s*22-4.2+k*2.8,14.6,21.5),1.05,.4,IV,(pi/2,0,0)); box((s*22-4.2+k*2.8,14.35,21.8),(.16,.1,1.1),RD,0,(0,.7-k*.5,0))
    box((s*38,28,9),(15,16,18),GR,1); box((s*38,19.8,10),(11,.5,9),AM if False else LWS,.4)
    for k in range(5): box((s*38-4+k*2,19.4,10),(.35,.4,9),CH,.05)
    cyl((s*38,27,23),6,10,BR,b=.5); torus((s*38,27,21),6.1,.35,CH); torus((s*38,27,26),6.1,.35,CH); cyl((s*38,27,30.5),6,5,BR,b=.2,r2=2.2)
    cyl((s*24,25,31),4,10,IV,b=.4); cyl((s*24,25,38.5),4,5,YE,b=.3,r2=8.5); torus((s*24,25,41),8.5,.4,CH)
    for z in (27.4,30.5,33.5): torus((s*24,25,z),4.1,.22,BES)
    for k in range(9): a=k*.7; capsule((s*24+math.cos(a)*(2+k*.4),25+math.sin(a)*(2+k*.4),42+(k%3)*.6),(math.cos(a),math.sin(a),.4),1.7)
gear((-19,13.6,11),6,BR,1.2,18,hub=CH); gear((-27.3,13.8,6.2),3.4,YE,1.2,12); gear((-25.5,13.4,16.2),3,GR2,1,12)
gear((19.5,13.6,11.5),5.4,GR2,1.2,16); gear((27.2,13.8,8),3.6,BR,1.2,12,hub=CH); gear((24.6,13.4,16.6),2.8,YE,1,12)
box((0,24,37),(26,14,12),CH,1.2); box((0,16.6,37.5),(19,.6,7),GR,.4)
gear((-5,15.6,37.5),4,BR,1,16,hub=CH); gear((2.8,15.6,36.6),3.2,YE,1,12); gear((8.2,15.6,38.6),2.4,GR2,1,12)
cyl((0,24,46),5,8,IV,b=.4); torus((0,24,45),5.2,.5,ME); torus((0,24,47.5),5.2,.5,ME)
# hall shell
box((0,-4,59.5),(112,104,1),CH2,.1)
for y in range(-46,44,15): truss((-55,y,56),(55,y,56),2.6); [box((x,y+6,57.6),(15,2.2,.5),LW,.1) for x in (-34,0,34)]
for s in (-1,1):
    for y in range(-50,45,12):
        box((s*54.8,y,28),(1.6,1.8,58),GR,.3); box((s*55.1,y+6,9),(.6,9.6,15),mat('pn%d%d'%(s,y),'56636E',.5),.3); box((s*55.1,y+6,24),(.5,9.6,.5),AM,.1)
        box((s*55.1,y+6,40),(.6,8,11),LWS if y%24 else BES,.3); box((s*54.7,y+6,40),(.4,.35,11),CH,0)
# tubes
for k in range(7):
    for s in (-1,1):
        x=s*(9+k*5.6); z=38+((k*5)%4)*3.2; y=12-k*2.6
        tube([(s*54,-14-k*4,8+k*4),(s*(50-k*2),-14-k*4,z+6),(x,y-9,z+6),(x,y,z-3) if k<4 else (x,y+4,z),(s*24 if k<4 else s*38,24,43 if k<4 else 33)],1.05,4,R=6,col=8)
# conveyors
def conveyor(p,q,w=5,n=7):
    p,q=Vector(p),Vector(q); d=q-p; L=d.length
    with at(p,rot=tuple(d.to_track_quat('X','Z').to_euler())):
        box((L/2,0,-.35),(L,w,.5),BLK,.1)
        for s in (-1,1): box((L/2,s*w/2,-.2),(L,.5,1.3),YE,.15); box((L/2,s*(w/2+.28),-.2),(L,.08,.25),BES,0)
        for k in range(int(L//1.6)): box((.8+k*1.6,0,-.06),(.2,w-.6,.1),GR,0)
        for k in range(n): capsule((L*(k+.5)/n,random.uniform(-1.2,1.2),.75),(1,random.uniform(-.9,.9),0),1.7)
    for t in (.15,.5,.85): c=p+d*t; box((c.x,c.y,c.z/2-.4),(.8,w*.8,max(.4,c.z-.8)),CH2,.15)
conveyor((-48,-8,7),(-22,12,9.5),6,7); conveyor((-54,-4,17),(-31,16,20),5,5); conveyor((53,-2,16),(31,16,19),5,5); conveyor((24,12,8),(37,-13,5),6,7)
avatar((41,-1,0),0) if False else None
with at((-36,1.5,9.4),.95): 
    with at(rot=(-pi/2,0,0)): avatar((0,0,-2),0,OR,(2.8,2.4),skin=SK2)
# stampers
for k,x in enumerate((-41,-33)):
    y=-4+k*6.5; box((x-4.4,y+4,10),(1.6,1.6,20),GR,.3); box((x-1.2,y+1,19.5),(8,1.8,1.8),YE,.3); cyl((x,y,16.5-k),.5,6,GR2); box((x,y,13.2-k),(4,4,1.6),RD if False else CH,.3); box((x,y,12.3-k),(3.6,3.6,.3),MES,.1)
# heap
hx,hy=37,-24
for k in range(230):
    r=9.5*math.sqrt(random.random()); a=random.random()*2*pi; capsule((hx+r*math.cos(a),hy+r*math.sin(a),.8+max(0,(9.5-r))*.62*random.uniform(.75,1)),(random.gauss(0,1),random.gauss(0,1),random.gauss(0,.5)),1.7)
avatar((36,-26,4.2),-.4,GN,(2.9,2.7)); robot((23,-27,0),.9,1.3,1.4)
# gantry
for s in (-1,1):
    box((s*42,2,28) if False else (s*30,11,27.2),(38,5,.7),GR2,.1); rail((s*12,8.6,27.5),(s*49,8.6,27.5),3.2,False); avatar((s*20,10.4,27.5),0,(BL,YE)[s>0],(.9,2.2)); avatar((s*35,10.2,27.5),s*.4,(GN,BL)[s>0],.7,skin=SK2)
stairs((-49,-30,0),9,17,0,1,1.4)
box((-49,0,16.6),(10,16,.8),GR,.1)
counter((-23.5,-22,0),.62)
for i in range(5):
    x,y=-21+i*3.6,-37+i*1.2; cyl((x,y,1.7),.22,3.4,BR); ball((x,y,3.5),(.4,.4,.4),BR); cyl((x,y,.15),.8,.3,CH)
    if i<4: tube([(x,y,3.1),(x+1.85,y+.7,2.3),(x+3.7,y+1.5,3.1)],.13,0,BL,R=1.6)
avatar((-23,-33,0),2.4,BL,.9); avatar((-19,-36,0),2.3,OR,.1,skin=SK2); avatar((-14,-34,0),2.2,GN,.2)
shutter((49,-34,0) if False else (54.5,-22,0),14,12,-pi/2,'BAY 2: SOON')
holo((-9,-3,14),6.6,4.8,['QUEUE: 9,041','MOOD: BRISK','HAMSTERS: OK'],.35); holo((13,0,13),6.4,4.2,['LIFT READY','WEAR A HAT'],-.3,HOM,ME)
drone((8,-20,22),.5,'EGGS?',1.3,.2); drone((-16,-14,29),-.5,None,1.2); drone((24,-8,33),.8,None,1.1)
avatar((-3,-17,0),pi,YE,.2,look=-.35); avatar((4,-1,0),pi*.9,BL,(0,2.7),look=-.3)
for s in (-1,1):
    for y in (-34,-10): cyl((s*22,y,47),2.4,1,CH); cyl((s*22,y,46.3),2,.5,LW); point((s*22,y,44),9000,(1,.72,.42),1.6)
area((0,-52,40),34,42000,(1,.84,.66),(0,16,14)); area((-50,-30,30),20,14000,(1,.75,.5),(-20,-20,0)); area((50,-34,30),20,14000,(1,.78,.55),(30,-20,0)); area((0,8,50),30,14000,(.75,.88,1),(0,16,10))
point((-22,11,14),1800); point((22,11,14),1800); point((0,9,12),1800,(.5,1,.85),2)
finish('B',(-6,-66,17),(1,14,16),20.5,'A08A70',.55,.25)

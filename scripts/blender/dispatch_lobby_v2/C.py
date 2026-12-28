import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from kit import *
F1=mat('fc','4B5761',.32); F2=mat('fc2','5D6A74',.32)
R0,R1=25,50
for k in range(36):
    if k*10 in (): continue
    arc(R0,R1-.05,-1.4,0,k*10,k*10+9.8,F1 if k%2 else F2,.05,4)
arc(R0-.6,R0+.4,-2.4,.25,0,360,YE,0); arc(R0-.75,R0-.6,-1.6,-1.1,0,360,ME,0); arc(R0+2.2,R0+2.6,0,.07,0,360,BES,0); arc(41,41.4,0,.07,0,360,MES,0)
arcrail(R0+.4,0,-81,261)
# wall
for k in range(24):
    a=k*15
    if 218<=a<=300: continue
    arc(R1,R1+1.2,-70,78,a+.4,a+14.6,CH2,0,3); arc(R1-.4,R1,3,14,a+1.5,a+13.5,GR if k%3 else IV2,0,3)
    if 218<=a<=304: continue
    with at(rz=math.radians(a)): box((R1-.6,0,4),(1.6,1.8,148),GR,.3); box((R1-1.5,0,8),(.15,.5,13),MES if k%2 else BES,0)
# upper rings
for z,r in ((20,36),(39,34),(58,32)):
    arc(r,R1,z-1.6,z,20 if z==20 else 0,160 if z==20 else 360,IV2,0); 
    if z!=20: pass
    arc(r-.3,r+.1,z-1.2,z-.7,20 if z==20 else 0,160 if z==20 else 360,(BE,ME,BE)[(z-20)//19],0); arcrail(r+.4,z,20 if z==20 else 0,160 if z==20 else 359)
    for a in range(30,151,20):
        with at(rz=math.radians(a)-pi/2):
            box((0,43,z-1.8),(5,2,.4),LW,.1); box((0,49.2,z+8),(13,.6,11),IV,.3); box((0,48.8,z+8),(10.5,.3,7.5),LWS if a%40 else BES,.2)
            for x in (-2.6,0,2.6): box((x,48.6,z+8),(.25,.3,7.5),CH,0)
for z,r in ((-20,30),(-40,30),(-60,30)):
    arc(r,R1,z-1.6,z,0,360,CH2,0); arc(r-.3,r,z-1,z-.4,0,360,(ME if z==-40 else BE),0); arcrail(r+.4,z,20,160)
    for a in range(20,161,20):
        with at(rz=math.radians(a)-pi/2): box((0,49.4,z+7),(9,.4,6),LWS,.2)
cyl((0,0,-72),50,1,MES,b=0)
# lift core
for k in range(8):
    a=pi/8+k*pi/4; box((10.6*math.cos(a),10.6*math.sin(a),6),(1.2,1.2,156),GR2,.3,(0,0,a)); box((11.3*math.cos(a),11.3*math.sin(a),6),(.14,.4,150),MES,0,(0,0,a))
cyl((0,0,48),9.9,60,GLB,b=0); cyl((0,0,-40),9.9,60,GLB,b=0)
for z in (-60,-42,-22,21,38,57): torus((0,0,z),11.4,.9,CH); torus((0,0,z),12.2,.2,ME)
for k in range(5): a=k*1.256; cyl((4*math.cos(a),4*math.sin(a),50),.25,60,BR,b=0)
box((0,2,39),(9,8,11),IV,1); box((0,-2.2,39.5),(6.5,.4,6.5),LWS,.3); box((0,-2.4,35.2),(8,.4,1),YE,.1)
gear((-6,-9.6,27.5),3.6,BR,1,14,hub=CH); gear((.6,-10,28.6),2.8,YE,1,12); gear((6.2,-9.8,27),3.2,GR2,1,14)
with at((0,-12.5,0),0,1.12): lift(3.7)
board((0,-15.2,21.6),23)
arc(9,17,-3,-.1,150,390,CH,0)
# bridge
box((0,-23,-.6),(16,20,1.6),CH,.3); box((0,-23,.22),(14.6,19.6,.1),GR2,0)
for s in (-1,1): box((s*7.6,-23,.45),(.4,20,.5),ME,.05); rail((s*8,-32.5,0),(s*8,-16,0)); truss((s*7,-32,-2.5),(s*7,-12,-2.5),2)
for y in (-28,-21): arrow((0,y,.3),1.3)
guide([(0,-50),(0,-33)],1.2)
# tubes
for k in range(6):
    a=math.radians((28,42,56,124,138,152)[k]); r=30+k%3*2; x,y=r*math.cos(a),r*math.sin(a)
    tube([(x,y,-68),(x,y,24+k*2),(x*.5,-12,30+(k%3)*2.4),((-1 if k>2 else 1)*(2.5+k%3*3),-13.4,26)],1.1,7,R=7,col=9)
# curiosities
with at((-34,-19,0),.55):
    for (x,y,sx,sy,a) in ((0,-1,2.4,2.2,0),(0,2.4,.8,2,0),(-2.3,1.7,.75,1.8,.5),(2.3,1.7,.75,1.8,-.5)): ball((x,y,.02),(sx,sy,.09),BLK,(0,0,a))
    for k in range(9): a=k*.7; box((math.cos(a)*4.3,math.sin(a)*4.3,.15),(1.6,.9,.3),(F1,GR2)[k%2],.08,(random.uniform(-.25,.25),.2,a))
    for a in (0,pi/2,pi,3*pi/2):
        x,y=5.8*math.cos(a+.78),5.8*math.sin(a+.78); cyl((x,y,.9),.75,1.8,YE,b=.05,r2=.12); cyl((x,y,.8),.52,.4,WH)
crate((27,-31,0),6,'DO NOT\nFEED',-.4); box((24.6,-34.4,4.2),(1,.5,1),BLK,.1,(0,0,-.4)); 
crate((33.5,-27,0),4.4,None,.3); crate((28,-30,6),3.4,'STILL\nMOVING',-.1)
for e in (-.24,.24): ball((24.45+e*.92,-34.6-e*.4,4.3),(.13,.08,.17),AM)
with at((-46.5,9,9),-1.9,1.5):   # trolley in wall
    with at(rot=(.45,.2,0)):
        for x in (-1.6,-.8,0,.8,1.6): box((x,0,1),(.12,5,.12),GR2,0); box((x,-2.5,2.2),(.12,.12,2.6),GR2,0)
        for z in (1,1.9,2.8,3.5):
            for s in (-1,1): box((s*1.6,0,z),(.12,5,.12),GR2,0)
            box((0,-2.5,z),(3.2,.12,.12),GR2,0)
        box((0,-3.1,3.7),(3.4,.35,.35),RD,.1)
        for s in (-1,1): cyl((s*1.3,-2,.2),.45,.25,BLK,(0,pi/2,0))
    for k in range(8): a=k*.8; box((math.cos(a)*3.4,1.6,1.8+math.sin(a)*3),(1.5,.5,1.1),IV2,.1,(0,a,.3))
with at(rz=math.radians(26)-pi/2):
    for k in range(4): box((-2.4+k*1.6,48.9,9),(.5,.25,9-k%2*1.5),BLK,.05,(0,.28,0))
    for z in (6.5,10.5): box((0,48.7,z),(9,.2,1.1),YE,0,(0,.12 if z>8 else -.15,0))
with at(rz=math.radians(148)-pi/2): 
    with at((0,42,20.2)): box((0,0,2),(15,7,4),CH,.8); arc(7,7.3,4,10,200,340,GLB,0,c=(0,2,0)); [box((x,-3.7,2.6),(3.6,.3,2),BE if False else BES,.1) for x in (-5,0,5)]; avatar((-3,.5,1.4),0,BL,1.2); avatar((3,.5,1.4),0,OR,1.2); box((0,1,11),(16,8,1),CH,.4); text('DISPATCH CONTROL',(0,-3.1,11),1.15,AM)
with at(rz=math.radians(34)-pi/2):
    with at((0,42,20)):
        for x in range(-6,7,3): box((x,3,3.4),(2.8,2,6.8),(BL,YE)[(x//3)%2],.2); box((x+.8,1.95,3.6),(.2,.2,1),CH,.03)
counter((38,-6,0),-1.75); shutter((-40.5,-1,0) if False else (43.5,14,0),14,12,-1.25)
shop((-42,8,0) if False else (-43,-5,0),1.45,17)
holo((-13,-27,11),6.6,4.8,['DEPTH: YES','FLOORS: MANY','EXITS: 1'],.3); holo((13,-26,10.5),6.4,4.2,['LIFT READY','MIND THE GAP'],-.3,HOM,ME)
drone((20,-20,25),.6,'LUNCH?',1.3,.2); drone((-24,-10,33),-.4,None,1.4); drone((-9,-26,-8),.2,None,1.2)
robot((16,-37,0),-.5,1.25,1.3); avatar((-9,-37,0),pi*.95,BL,.2,look=-.35); avatar((3.5,-24,.3),pi*1.05,GN,(0,2.7),look=-.3); avatar((-3,-19,.3),pi*.9,OR,.4,skin=SK2)
avatar((-28,-27,0),pi*.7,YE,(.2,1.9),skin=SK2); avatar((-15,-29,0),pi*.85,BL,.9,look=.45); avatar((22,-35,0),-1,OR,(2.7,2.7))
plant((-20,-38,0),1.3); plant((38,-18,0),1.2)
for a in (205,235,305,335):
    x,y=39*math.cos(math.radians(a)),39*math.sin(math.radians(a)); cyl((x,y,17),.3,8,CH,b=0); cyl((x,y,12.6),2.3,1.3,YE,r2=.8); ball((x,y,12),(1.1,1.1,.6),LW); point((x,y,10.8),5200,(1,.76,.46),1.2)
for a in (40,90,140): 
    for z in (12,31,50): point((42*math.cos(math.radians(a)),42*math.sin(math.radians(a)),z),3200,(1,.78,.5),1.5)
area((0,0,-66),40,26000,(.35,.8,1),(0,0,0)); area((0,-46,34),30,17000,(1,.88,.74),(0,-8,8)); area((0,0,76),40,26000,(.7,.86,1),(0,0,0)); area((0,-28,30),12,3500,(1,.9,.78),(0,-15,16))
finish('C',(-11,-59,28),(1,0,11),19.5,'5F7C99',.4,.3)

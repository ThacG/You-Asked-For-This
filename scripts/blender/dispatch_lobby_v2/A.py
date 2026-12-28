import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from kit import *
floor(-56,56,-64,48,8,mat('a1','A9A290',.3),mat('a2','8F8A7D',.3))
guide([(0,-60),(0,18)],1.1); guide([(-6,-60),(-6,-14),(-30,4)],.4,BES); guide([(6,-60),(6,-10),(34,8)],.4,BES)
for y in (-40,-22,-4,12): arrow((0,y,.12),1.3)
arc(13,14,0,.08,0,360,MES,0,c=(0,20,0)); arc(16,16.4,0,.08,0,360,BES,0,c=(0,20,0))
# storeys
for s in (-1,1):
    box((s*56,-8,30),(1.2,112,62),IV,.2)
    for z in (17,34):
        box((s*46,-8,z),(20,112,1.6),IV2,.3); box((s*36,-8,z-.1),(.4,112,.5),BE if z==17 else MES,.05); rail((s*36.3,-62,z+.8),(s*36.3,47,z+.8))
    for z in (18.5,35.5):
        with at((s*55.2,-8,0),-s*pi/2): windows(-54,54,z+1,11,0,n=11)
    for y in (-52,-28,-4,20,42): box((s*37,y,24),(2.4,2.4,48),GR,.4); box((s*35.7,y,24),(.2,.7,44),MES if y%8==0 else BES,0)
    for y in (-44,-20,4,28): cyl((s*45,y,15.8),2.2,.6,LW,b=.1); 
box((0,48,30),(112,1.2,62),IV,.2)
for z in (17,34):
    for s in (-1,1): box((s*31,42,z),(30,12,1.6),IV2,.3); rail((s*17,36.2,z+.8),(s*46,36.2,z+.8)); box((s*31,35.9,z),(30,.4,.5),BE,.05); windows(17,46,z+2,11,0,0 if s>0 else pi,(0,47,0) if s>0 else (0,47,0)) if s>0 else windows(-46,-17,z+2,11,47)
# lift tower
with at((0,28,0),0,1.25): lift(3.9)
board((0,24.6,24.6),24)
for s in (-1,1):
    box((s*12.5,33,45),(2.2,2.2,54),CH,.4); box((s*12.5,31.7,45),(.4,.3,52),ME,.05)
    for k in range(3): cyl((s*(2+k*2),36,46),.16,54,GR2,b=0)
box((0,31.6,48),(23,.2,34),GL,0)
gear((-6,33,56),5.5,GR2,1.2,18); gear((5.2,33.4,51.5),4.2,BR,1.2,14,hub=CH); gear((1,33,60.5),3,YE,1,12)
with at((0,34.5,33.5)): box((0,0,5),(13,5,9),IV,.8); box((0,-2.6,5),(9,.3,6.5),LWS,.3); box((0,-2.7,.6),(12,.3,.7),YE,.1); avatar((-2,-1.6,1.2),0,BL,.2); avatar((2,-1.6,1.2),.2,GN,(0,2.6))
# skylight
for y in range(-60,48,18): truss((-55,y,60),(55,y,60),2.4)
for x in range(-45,46,18): box((x,-8,62),(16,108,.4),SKY,0)
# areas
shop((-46,14,0),pi/2,24); counter((47,-2,0),-pi/2)
box((47,28,8),(18,.6,15),IV,.1); shutter((37.5,24,0),16,13,-pi/2,'COMING SOON-ISH')
for k,(y,h,x) in enumerate(((-6.5,40,7),(-8.7,43,3.5),(-10.9,46,0))): tube([(49.5,y,4.3),(49.5,y,15.5),(33-k*1.6,y,15.5),(33-k*1.6,y,h-6),(33-k*1.6,21,h-6),(x,21,h-6),(x,24.5,28.6)],.85,5,R=5)
desk((-17,-6,0),.35); 
stairs((-29,22,0),12,17,0,1,1.0)
# chicken portrait
with at((21,-3,0),-.35) if False else at((-35.4,-14,26),pi/2-.0):
    box((0,.4,0),(15,.8,17),BR,.4); box((0,-.05,.6),(12.6,.3,13.4),BL,.1); chicken((0,-.4,-5),0,2.6); box((0,-.8,-7.4),(12.5,.5,1.6),CH,.2); text('EMPLOYEE OF THE MONTH',(0,-1.15,-7.4),.78,YE)
banner((35.2,-20,36),'ON TIME\nMOSTLY',BL,7,15,-pi/2); banner((35.2,8,37),'SAFETY\nPROBABLY',GN,7,14,-pi/2)
holo((-6,8,9.5),6.5,4.6,['JOB 0042','LIVE POULTRY','RISK: FINE'],.25); holo((15,4,11),6.2,4,['LIFT READY','6 SEATS'],-.3,HOM,ME)
drone((13,-22,19),.6,'DO NOT\nFEED',1.25,.18); drone((-19,-8,31),-.4,None,1.1); drone((25,14,41),.2,None,1.2)
robot((12,-22,0),-.7,1.25,1.1); robot((-30,-26,0),.6,1.1)
avatar((-5,-31,0),pi*.96,BL,.2,look=-.3); avatar((3,-6,0),pi*1.05,GN,(0,2.7),look=-.3); avatar((10,10,0),pi*.8,OR,.3,skin=SK2); avatar((28,-6,0),-pi/2+pi,BL,.9); avatar((-3,14,0),pi,YE,.1,skin=SK2)
avatar((40,-30,17.8),-pi/2,OR,.4); avatar((-40,20,17.8),pi/2,BL,(2.6,0)); avatar((24,40,34.8),0,GN,.4)
for p in ((-24,-34),(31,-34),(-31,-2),(31,16),(-12,24)): plant((*p,0),1.3)
crate((27,-22,0),4,'FRAGILE\nEGO',.3); crate((31,-24,0),3,None,-.2); crate((27.4,-21.8,4),2.6,None,.1)
area((0,-10,59),50,22000,(1,.96,.9),(0,0,0)); area((0,-62,34),40,5000,(1,.93,.84),(0,20,14))
for s in (-1,1): area((s*46,-6,15.4),14,1300,(1,.86,.66),s2=80); area((s*46,-6,32),14,1300,(1,.86,.66),s2=80)
d=bpy.data.lights.new('sun','SUN'); d.energy=2.6; d.color=(1,.93,.8); d.angle=.03; o=bpy.data.objects.new('sun',d); COL.objects.link(o); o.rotation_euler=(.5,.42,0)
finish('A',(-13,-61,9),(3,26,20),21,'BFD9F2',.25,-.35)

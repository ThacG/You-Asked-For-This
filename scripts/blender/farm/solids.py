"""Binding dimensions and collider centres in Blender coordinates."""
import json
from pathlib import Path

HERE = Path(__file__).parent
rows = """
RedBarn 58 44 46 20000 Fixed Wood A63427 31 0 366 195
GrainSilo 18 18 48 8000 Fixed Metal 968982 425 0 590 198
FarmHouse 44 42 30 8000 Fixed Wood DCC6A6 643 0 946 195
FeedStore 42 41 26 8000 Fixed Wood A83522 0 60 690 655
ChickenCoop 11 9 9 3000 Firm Wood A84627 1030 8 1244 198
FarmTractor 9 15 11 8000 Firm Metal 547339 48 201 324 382
FarmTrailer 9 14 6 3000 Firm Wood A16B38 371 224 616 383
WindMill 13 13 36 8000 Fixed Metal 8C644A 733 195 877 384
WaterTank 12 12 24 3000 Fixed Wood 955F36 1036 195 1185 382
CornBlock 10 10 9 1500 Light Wood 819136 39 388 304 549
CornFar 10 10 9 400 Light Wood 819136 39 388 304 549
CornStubble 10 10 1 400 Light Wood A18F46 39 510 304 549
BigHayBale 9 8 8.5 1500 Firm Wood DCA24A 367 390 600 552
StoneWell 9 9 11 3000 Fixed Stone 988977 689 384 874 553
AppleTree 19 19 16 8000 Fixed Wood 667A2C 984 386 1227 556
StrawScarecrow 8 3 11 3000 Tall Wood 796350 67 548 268 720
PumpkinPatch 7 6 3.4 3000 Light Wood D8751A 334 562 578 718
RailFence 13.8 1.6 5 800 Tall Wood 926336 613 564 860 710
RailFenceLantern 13.8 1.6 5 800 Tall Wood 926336 613 555 905 710
PigTrough 11 7 4 3000 Firm Wood B37D55 970 565 1248 720
FarmHillA 44 20 18 3000 Fixed Stone 788338 210 70 443 152
FarmHillB 44 20 18 3000 Fixed Stone 898739 1003 77 1279 208
"""
farm = {}
book = {}
for line in rows.strip().splitlines():
    n,x,y,z,t,w,m,c,*crop = line.split()
    x,y,z = map(float,(x,y,z))
    size = [x,y,z]
    boxes = [[0,0,z*.45,x*.9,y*.9,z*.9]]
    if n in ('FarmHouse','FeedStore','RedBarn'):
        barn = n=='RedBarn'
        a,b,h = (26,19,20) if barn else (18,18,17)
        boxes = [[s*(a+.5),0,h/2,1,2*b,h] for s in (-1,1)]
        boxes += [[0,0,h+.4,2*a+2,2*b+2,.8]]
        boxes.append([0,0,-.1,2*a,2*b,.2])
        if barn:
            boxes.extend([[-12.5,-11,3.4,10,8,6.8]]+[[s*25.5,0,10,1,38,20] for s in (-1,1)])
        else:
            boxes.extend([[s*x,-21.19,5.84,.72,.74,10.6] for x in ((7,17) if n=="FarmHouse" else (17,)) for s in (-1,1)])
        for sign,g in ((-1,14 if barn else 6),(1,9 if barn else 0)):
            cy = sign*(b+.5)
            if not g:
                boxes.append([0,cy,h/2,38,1,h])
                continue
            d = 14 if barn else 8.5
            boxes.extend([[s*(a+1+g/2)/2,cy,h/2,a+1-g/2,1,h] for s in (-1,1)])
            boxes.append([0,cy,(h+d)/2,g,1,h-d])
    if n.startswith('Corn'): boxes=[]
    if n=='FarmTrailer': boxes=[[0,1,2.8,9,12,.8],[0,-4.74,4.6,8,.5,2.8],[0,6.74,4.6,8,.5,2.8]]+[[s*4.25,1,4.6,.5,12,2.8] for s in (-1,1)]
    if n=='FarmTractor': boxes=[[0,0,3,8,14,4],[0,-3.7,6,4,7,2]]
    if n=='AppleTree': boxes=[[0,0,4.5,3,3,9],[0,0,11.5,15,15,6]]
    if n.startswith('FarmHill'): boxes=[[i*8,0,h/2,8,16,h] for i,h in enumerate([7,12,16,13,7],-2)]
    farm[n]=dict(size=size,solid=boxes,weight=w,material=m,colour=c,hides=n in ('RedBarn','FarmHouse','FeedStore','CornBlock'))
    kind = 'hero' if int(t)==20000 else 'normal' if int(t)==8000 else 'small'
    book[n]={'class':kind,'most':int(t),'px':list(map(int,crop)),'turn':32,'height':14}
    if n.startswith('FarmHill'): book[n]['picture']='Concept_Farm_A.png'
    if n in ('RailFence','RailFenceLantern','BigHayBale','WindMill','GrainSilo'): book[n]['turn']=16
# The chassis is carried by four separate wheel instances. audit.py checks the full assembly.
book['FeedStore']['picture']='Concept_Farm_FeedStore.png'
book['FarmTractor']['hangs']=True
farm['FarmTractor']['moving']=[dict(name=n,at=[s*x,y,r],turn=0 if s==1 else 180)
    for n,x,y,r in [('WheelFront',3.35,-5.2,1.95),('WheelBack',3.38,4.1,3.4)] for s in (-1,1)]
farm['WindMill']['moving']=[dict(name='Fan',at=[0,-5.55,29.5],turn=0)]
for n,crop in [('WheelFront',[135,306,204,383]),('WheelBack',[219,256,324,381]),('Fan',[741,195,834,285])]:
    book[n]={'class':'small','hangs':True,'px':crop,'turn':55 if n!='Fan' else 18,'height':12}
if __name__=='__main__':
    for name, data in [('farm',farm),('sheet',dict(picture='Concept_Farm_Models1.png',models=book))]:
        (HERE/(name+'.json')).write_text(json.dumps(data,indent=2 if name=="farm" else 1)+'\n')

"""Foot-centred dimensions and collision in studs. Generate both manifests together."""
import json, math
LIGHT=('RopeBarrier','PalmPot','CoatRack','PostcardRack','MarbleBust','ArtCrates')      # a bump knocks them over
TALL=('GoldCoffin','PlateKnight','RocketExhibit','ToyShelf','GemCaseBlue','GemCaseRed')
from pathlib import Path
rows="""
RexSkeleton 34 14 26 20000 0 25 265 270 23
HangingWhale 22 38 13 8000 260 12 573 250 55
Ropes 3.94 19.94 8 1500 300 12 476 131 55
GrandStairs 44 26 16 8000 532 54 865 265 12
HallRoof 80 20 16 8000 977 26 1278 253 52
MarbleColumn 5 5 17 1500 880 14 969 260 15
PillarTall 7.5 7.5 44 3000 880 14 969 260 15
GalleryRail 10 1 4 500 616 57 747 114 12
ReceptionDesk 16 9 6 5000 2 313 237 489 14
GoldCoffin 5 4 12 7000 241 283 333 492 22
JackalStatue 6 6 11 4000 336 288 452 494 -35
PlateKnight 6 5 12 3000 471 275 575 493 22
RocketExhibit 6 5 11 3000 592 281 708 491 15
GemCluster 7 5 8 3000 717 314 851 486 20
RingedGlobe 7 5 8 3000 1111 295 1279 490 13
GiantAmmonite 6 3 8 3000 887 546 975 687 25
TuskStand 7 3 7 3000 979 551 1076 683 20
GemCaseBlue 5 4 7 1500 861 331 984 492 24
GemCaseRed 5 4 7 1500 987 331 1111 492 24
PaintingLarge 9 .8 7 2000 5 537 149 681 15
PaintingSmall 5 .7 6 2000 152 564 229 668 16
LeatherBench 8 3 3 1500 229 601 342 676 26
RopeBarrier 7 1 4 1500 338 583 434 675 14
PalmPot 6 6 8 3000 405 527 517 680 18
BrassWallLamp 3 3 3 1500 507 560 572 641 48
CoatRack 7 2 8 1500 573 541 675 684 16
PostcardRack 3 3 7 1500 682 524 747 684 18
ToyShelf 7 3 9 1500 753 522 889 688 20
MarbleBust 3 2.6 7.4 3000 1080 530 1136 684 23
ArtCrates 6 5 6 3000 12 400 312 692 -28
LaserPost 1.3 1.2 9.3 1500 360 335 474 694 -28
LaserPostLow 1.3 1.2 2.7 1500 524 484 646 694 -28
FuseBox 3.3 2.4 3.3 1500 696 380 986 680 -24
LaserFrame 14 3 13 3000 1142 520 1279 688 14
"""
def steps():
    for s in (-1,1):
        for j in range(12):
            yield s*(11+5.55*math.sin(math.pi*j/11)), -12.25+j*1.5, j+1
museum={}
book={}
for line in rows.strip().splitlines():
    n,x,y,z,t,*px,turn=line.split()
    x,y,z=map(float,(x,y,z))
    t=int(t)
    boxes=[[0,0,z*.46,x*.86,y*.84,z*.92]]
    if n=='GrandStairs':
        boxes=[[a,b,h/2,11,1.5,h] for a,b,h in steps()]+[[0,9,11,33,8,2]]+[[s*10.5,9,5,12,8,10] for s in (-1,1)]
    if n=='LaserFrame': boxes=[[s*6.4,0,6,1.2,3,12] for s in (-1,1)]+[[0,0,12.4,14,3,1.2]]
    if n=='HallRoof': boxes=[[0,0,15,80,20,2]]
    if n=='RexSkeleton': boxes=[[0,0,1.35,33,13,2.7],[0,0,10,7,6,16]]
    if n in ('Ropes','BrassWallLamp','LaserPost','LaserPostLow','FuseBox'): boxes=[]
    if n=='HangingWhale': boxes=[[0,-4,5,9,28,8]]
    stone=n in 'GrandStairs MarbleColumn PillarTall MarbleBust RexSkeleton GemCluster GiantAmmonite'.split()
    wood=n in 'ReceptionDesk CoatRack ToyShelf PaintingLarge PaintingSmall LeatherBench ArtCrates'.split()
    museum[n]=dict(size=[x,y,z],solid=boxes,weight='Fixed' if t>=8000 or 'Column' in n or n=='PillarTall' else 'Light' if n in LIGHT else 'Tall' if n in TALL else 'Firm',material='Stone' if stone else 'Wood' if wood else 'Metal',colour='DCCAB2' if stone else '663727' if wood else 'B68A47',hides=False)
    book[n]=dict(px=list(map(int,px)),turn=int(turn),height=12,most=t)
    book[n]['class']='hero' if t==20000 else 'normal' if t>=8000 or n in ('GoldCoffin','JackalStatue','PlateKnight','RocketExhibit','ReceptionDesk','LaserFrame') else 'small'
    if n in ('Ropes','HangingWhale','HallRoof','BrassWallLamp','FuseBox'): book[n]['hangs']=True
    if n in ('ArtCrates','LaserPost','LaserPostLow','FuseBox'): book[n]['picture']='Concept_Props_Extra.png'
book['HallRoof']['height']=-17
museum['HangingWhale']['moving']=[dict(name='Ropes',at=[0,-.5,10.15],turn=0)]
if __name__=='__main__':
    for stem,obj in [('museum',museum),('sheet',dict(picture='Concept_Museum_Models1.png',models=book))]:
        Path(__file__).with_name(stem+'.json').write_text(json.dumps(obj,indent=1)+'\n')

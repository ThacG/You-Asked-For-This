"""The feed store after Concept_Farm_FeedStore.png. Loaded by models.py after yard.py.
A hollow safe house: the walls, the door gap, the posts and the size are those of solids.py.
Deck and steps stay under .6 so that one walks over them."""
FEED=['feed:paintwood','feed:paintwood','feedD:paintwood','feed:paintwood','feedL:paintwood']
CLAP=['feed:paintwood','feed:paintwood','feedD:paintwood']
SHINGLE=['tslateD:slate','tslateD:slate','tcorn:slate','tironL:slate','tslateD:slate','tcorn:slate']
TRIM='tcream:paintwood'
BACK='twoodD:planks'
SHUT='tbin:paintwood'
APPLE=['tred:food','tred:food','tredD:food','tamber:food']

def boards(a,b,z0,z1,top=None,step=2.62):
    """Upright boards on a wall, from x a to b. top(x) lets them follow a gable."""
    n=max(1,round((b-a)/step))
    w=(b-a)/n
    for i in range(n):
        x=a+(i+.5)*w
        m=pick(FEED)
        if top:
            l,r=x-w/2+.04,x+w/2-.04
            plate([(l,z0),(r,z0),(r,top(r)),(l,top(l))],.18,m,(0,.01,0),(90,0,0),0)
        else:
            block(x,-.08-u(0,.04),(z0+z1)/2,w-.09,.18,z1-z0,m)

def sack(x,y,z,w,d,h,rot=(0,0,0),mark=True):
    """A filled burlap sack with a tied neck."""
    m=pick(['burlap:cloth2','burlap:cloth2','burlapD:cloth2'])
    with at((x,y,z),rot):
        rings=[]
        for rz,k,j in [(0,.8,0),(.2,1.02,.06),(.56,1,.09),(.78,.55,.05),(.87,.24,0),(1,.52,.14)]:
            ring=[]
            for i in range(8):
                a=i*pi/4+pi/8
                c,q=cos(a),k*(1+u(-j,j))
                e=sin(a)
                ring.append((q*w*.54*abs(c)**.72*(1 if c>0 else -1),q*d*.54*abs(e)**.72*(1 if e>0 else -1),rz*h+(u(-.16,.16) if j else 0)))
            rings.append(ring)
        loft(rings,m,35)
        block(0,0,h*.87,w*.3,d*.3,h*.06,'twine:straw')
        if mark:
            f=-d*.54
            block(0,f,h*.4,.15,.16,h*.34,'tgreenD:paint')
            for s in (-1,1): block(s*.36,f,h*.45,.7,.14,.34,'tgreenD:paint',0,(0,-s*40,0))

def barrel(x,y,r,h):
    lathe([(0,0),(r*.86,0),(r,h*.14),(r,h*.3),(r,h*.7),(r,h*.84),(r*.86,h),(0,h)],['twood:paintwood',IRONL,'twoodL:paintwood','twood:paintwood','twoodL:paintwood',IRONL,'twoodD:planks'],(x,y,0),n=10,angle=40)

def crate(x,y,z,w,d,h,fill=True,rot=0):
    with at((x,y,z),(0,0,rot)):
        for s in (-1,1): block(s*(w/2-.17),-(d/2-.12),h/2,.34,.3,h,D)
        for j in range(2):
            q=(j+.5)*h/2
            block(0,0,q,w-.1,d,h/2-.24,pick(['twoodL:paintwood','twood:paintwood']))
        if fill:
            n=int(w/1.05)
            for i in range(n):
                for j in (-1,1):
                    ico(((i+.5)/n*(w-.3)-(w-.3)/2+u(-.1,.1),j*d*.22,h+u(-.05,.2)),.5,pick(APPLE),1)

def shuttered(x,z,w=4.4,h=5.6):
    block(x,-.2,z,w,.24,h,'g_warm')
    for s in (-1,1):
        block(x+s*w/2,-.34,z,.4,.4,h+.4,C)
        block(x,-.34,z+s*h/2,w+.9,.5,.42,C)
        c=x+s*(w/2+1.5)
        block(c,-.3,z,2.2,.3,h+.2,SHUT)
        for t in (-1,1): block(c,-.48,z+t*h*.32,2.1,.14,.5,'tgreenD:paint')
    block(x,-.34,z,.18,.2,h,C)
    block(x,-.34,z+.3,w,.2,.18,C)

def door(s):
    """One leaf, swung right round against the front wall."""
    c=s*5.15
    block(c,-19.3,4.55,2.9,.34,7.9,'twoodL:paintwood')
    for z in (1.0,4.55,8.1): block(c,-19.52,z,2.95,.18,.6,TRIM)
    for z in (2.8,6.35): bar((c-1.2,-19.52,z-1.4),(c+1.2,-19.52,z+1.4),.45,TRIM,.16)
    for t in (-1.28,1.28): block(c+t,-19.52,4.55,.42,.18,7.9,TRIM)
    block(c-s*.85,-19.72,4.55,.2,.24,1.3,IRON)

def porch():
    # deck, with a notch in front of the door for two steps
    for i in range(12):
        x=-20.9+i*3.483+1.742
        front=-20.55 if abs(x)<4.8 else -21.45
        block(x,(front-19)/2,.38,3.4,-19-front,.34,pick(['twood:paintwood','twoodL:paintwood','tbronze:beam']))
    for s in (-1,1):
        for i in range(5):
            ico((s*(5.8+i*3.4),-21.1,.02),(u(1.2,1.4),.36,u(.32,.4)),pick(S),1,.12,seed=i)
    for y,z in [(-20.9,.37),(-21.26,.18)]:
        block(0,y,z-.09,9.4,.42,.18,D)
        block(0,y-.02,z+.03,9.6,.44,.1,TRIM)
    # posts and the striped awning
    for s in (-1,1):
        block(s*17,-21.19,5.84,.72,.72,10.6,W)
        bar((s*17,-21.19,8.0),(s*14.7,-21.19,10.6),.5,W)
        bar((s*17,-21.19,8.0),(s*17,-19.2,10.4),.5,W)
        block(s*17,-20.2,11.2,.62,2.5,.62,D)
    block(0,-21.19,11.1,35.4,.6,.6,W)
    n=13
    for i in range(n):
        x=(i-(n-1)/2)*3.0
        m='awning:cloth' if i%2==0 else 'tcream:cloth'
        with at((x,-20.2,12.15),(33,0,0)): block(0,0,0,3.0,3.05,.26,m)
        plate([(-1.5,.45),(-1.5,0),(-.8,-.66),(0,-.85),(.8,-.66),(1.5,0),(1.5,.45)],.2,m,(x,-21.32,11.0),(90,0,0),0)

def cob(x,y,z,tilt):
    with at((x,y,z),(0,tilt,0),(1.22,1,1.45)):
        ico((0,0,0),(4.3,.62,1.4),'tgold:food',2)
        for j,(a,k) in enumerate([(-34,.82),(26,.93)]):
            for i in range(6):
                t=-.72+i*.29+(.11 if j%2 else 0)
                r=(1-t*t)**.5
                ico((t*4.3,-.6*r*cos(rad(a)),1.4*r*sin(rad(a))),(.62,.3,.5),'ttaxi:food' if (i+j)%3 else 'tamber:food',1)
        for s,m in [(1,'tbin:leaf'),(-1,'tleaf:leaf')]:
            plate([(-5.3,-.1*s),(-3.4,1.6*s),(-.4,1.75*s),(2.9,1.2*s),(-1.2,.95*s),(-3,.25*s)][::int(s)],.3,m,(0,-.4,0),(90,0,0),0)

def front():
    """The false front with its stepped cream edge and the hanging sign."""
    steps=[(-19,-12.5,20.4),(-12.5,-9,22.2),(-9,9,25.1),(9,12.5,22.2),(12.5,19,20.4)]
    for a,b,h in steps:
        block((a+b)/2,-19.15,(17+h)/2,b-a,.55,h-17,'feedD:paintwood')
        with at((0,-19.45,0)): boards(a,b,17,h)
        block((a+b)/2,-19.45,h+.4,b-a+.9,1.15,.8,TRIM)
    for x,a,b in [(-19,17,20.4),(19,17,20.4),(-12.5,20.4,22.2),(12.5,20.4,22.2),(-9,22.2,25.1),(9,22.2,25.1)]:
        block(x,-19.5,(a+b)/2,.72,1,b-a+.2,TRIM)
    block(0,-19.55,16.9,39.4,1.05,.75,TRIM)
    # sign: oval board on an iron arm
    oval=lambda rx,rz:[(rx*cos(a),rz*sin(a)) for a in np.arange(16)*pi/8]
    plate(oval(7.4,3.3),.5,'twoodL:paintwood',(0,-19.75,19.4),(90,0,0),0)
    plate(oval(6.5,2.6),.14,'twood:paintwood',(0,-20.24,19.4),(90,0,0),0)
    cob(.5,-20.65,19.5,-13)
    block(-9.2,-19.95,24.1,.75,.6,2.6,IRON)
    block(-2.1,-20.3,24.1,14.6,.6,.62,IRON)
    bar((-9.1,-20.2,22.9),(-5.4,-20.3,24.0),.42,IRON)
    for x in (-4.4,4.4):
        for k in range(3):
            block(x,-20.2,23.62-k*.52,.2 if k%2 else .5,.24,.6,IRON)

def rear():
    """The loft hatch with its lowered flap, hoist and rope."""
    with wall(2,38,38):
        boards(-19,-4.4,1.45,17)
        boards(4.4,19,1.45,17)
        boards(-4.4,4.4,1.45,8.9)
        boards(-4.4,4.4,15.4,17)
        boards(-19,19,17,0,lambda x:25.2-abs(x)*(8/19),3.2)
        for x in (-19,19): block(x,-.2,9.2,.9,.55,15.6,TRIM)
        block(0,-.3,17.15,38.6,.45,.6,TRIM)
        block(0,.86,12.1,8.8,.14,6.4,'tblack:paint')
        sack(-2,.45,9.1,3.2,.7,3.8,mark=False)
        sack(1.6,.45,9.1,3,.7,4.3,mark=False)
        for s in (-1,1): block(s*4.45,-.22,12.15,.6,.6,6.9,TRIM)
        block(0,-.3,15.6,10,.7,.65,TRIM)
        block(0,-.35,8.85,9.8,.8,.55,TRIM)
        # flap, held out by two ropes
        with at((0,-.33,7.15),(-8,0,0)):
            for i in range(4): block((i-1.5)*2.04,0,0,1.96,.3,3.6,pick(['twood:paintwood','twoodL:paintwood','tbronze:beam']))
            for s in (-1,1): block(s*3.4,-.2,0,.55,.16,3.7,D)
        block(0,-.4,19.0,.9,.9,.8,W)
        block(0,-.45,17.9,.55,.6,2.0,IRON)
        torus((0,-.3,18.25),.45,.16,IRON,(0,90,0),8,3)
        for s in (-1,1):
            sweep([(0,-.6,17.8),(s*3.4,-.7,8.9),(s*3.4,-.65,6.0)],.1,'twine:straw',3)
        shuttered(-11.5,8.2,4,5)

def feedstore():
    block(0,0,-.05,36,36,.1,'twoodL:planks')
    block(0,0,17.5,37,37,1.0,'twoodD:planks')
    # cores of the walls, the front one open for the door
    for side in range(4):
        with wall(side,38,38):
            for x,w,z,h in ([(-11,16,0,17),(11,16,0,17),(0,6,8.5,8.5)] if side==0 else [(-11.7,14.6,0,17),(11.7,14.6,0,17),(0,8.8,0,8.9),(0,8.8,15.3,1.7)] if side==2 else [(0,36,0,17)]):
                block(x,.55,z+h/2,w,.9,h,BACK)
    with wall(0,38,38):
        boards(-19,-3,1.45,17)
        boards(3,19,1.45,17)
        boards(-3,3,8.5,17)
    for side in (1,3):
        with wall(side,38,38):
            boards(-19,19,1.45,17)
            shuttered(1 if side==1 else -1,8.8,5.4,6.8)
            block(0,-.3,16.65,37.8,.45,.6,TRIM)
    for side in range(1,4):
        with wall(side,38,38):
            n=8
            for i in range(n):
                x=-17.3+i*34.6/(n-1)
                ico((x,-.05,.72),(u(2.3,2.5),.72,u(.82,.98)),pick(S),1,.13,seed=i+side*20)
            block(0,-.2,1.68,38.4,.55,.42,TRIM)
    for s in (-1,1):
        for t in (-1,1):
            block(s*18.95,t*18.95,9.3,.95,.95,15.6,TRIM)
    for s in (-1,1):
        block(s*3.4,-19.25,4.6,.62,.62,9.2,TRIM)
        door(s)
        block(s*5.5,-19.65,10.15,.2,1.2,.2,IRON)
        lathe([(0,0),(.95,-.55),(0,-.5)],'tgreen:paint',(s*5.5,-20.2,10.35),n=8)
        ico((s*5.5,-20.2,9.72),.34,'g_warm',1)
    block(0,-19.3,9.05,7.6,.75,.7,TRIM)
    porch()
    # sacks on the left of the door
    for x,y,z,w,d,h,a in [(-15.1,-19.95,.55,3.7,1.5,4.2,4),(-11.3,-19.95,.55,3.6,1.5,3.8,-5),(-13.2,-19.85,4.0,3.5,1.45,3.8,7),(-8.7,-20.15,.55,3.2,1.8,4.8,-8),(-12.8,-20.85,.55,3.3,1.1,3.3,3)]:
        sack(x,y,z,w,d,h,(0,0,a))
    # apples and the scale on the right
    crate(9.3,-20.45,.55,4,1.9,2.0)
    crate(9.7,-20.2,2.95,3.5,1.7,1.5)
    for s in (-1,1): block(13.9+s*1.55,-20.5,1.95,.36,.36,2.8,D)
    block(13.9,-20.3,3.5,4,1.9,.34,W)
    crate(13.9,-20.35,.55,2.9,1.5,1.4)
    box((13.9,-20.3,5.1),(2.5,1.5,2.8),'tgreen:paint',.45,seg=1)
    cyl((13.9,-21.12,5.05),1.08,.18,'tcream:paint',(90,0,0),0,10)
    bar((13.9,-21.27,5.05),(14.4,-21.27,5.65),.16,B)
    block(13.9,-20.3,6.75,.4,.4,.7,IRON)
    lathe([(0,7.0),(.8,7.05),(1.25,7.65),(.75,7.3),(0,7.25)],IRONL,(13.9,-20.3,0),n=8)
    # barrels, tools and crates against the sides, towards the back
    barrel(19.95,13.2,1.0,4.3)
    barrel(20.1,10.9,.85,3.1)
    crate(-19.95,9.6,0,1.9,3.0,2.0,False)
    for y,fork in [(15.4,True),(16.9,False)]:
        bar((19.95,y,.9),(19.3,y,6.9),.26,'twoodL:beam')
        if fork:
            block(19.97,y,1.05,.2,1.3,.22,IRON)
            for t in (-1,0,1): bar((19.97,y+t*.55,1.0),(20.2,y+t*.55,.05),.15,IRONL)
        else:
            block(20.08,y,.75,.22,1.15,1.5,IRONL,0,(0,-6,0))
        block(19.32,y,6.95,.24,.8,.24,D)
    front()
    rear()
    # roof
    pitch([(0,25.3),(20.68,17.4)],38.84,7,[5],tiles=SHINGLE,patches=[])
    for s in (-1,1):
        for i in range(5):
            block(s*19.8,-16+i*8,17.15,1.7,.6,.6,TRIM)
    # stove pipe
    cyl((9.5,5,22.9),.7,4.6,IRONL,b=0,n=8)
    torus((9.5,5,23.7),.74,.12,IRON,n=8,k=3)
    for t in (-1,1): block(9.5+t*.5,5,25.3,.16,.16,.6,IRON)
    cyl((9.5,5,25.7),1.35,.6,IRON,b=0,n=8,r2=.14)

models['FeedStore']=feedstore

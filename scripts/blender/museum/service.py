"""What stands behind the scenes: art crates, the posts of the light barriers and the fuse box. Picture: Concept_Props_Extra.png, lower row."""
PALE='twoodL:planks'
FRAME='twood:beam'
YELLOW='ttaxi:paint'

def crate(x,y,z,w,d,h,turn,lid=True,mark=False):
    with at((x,y,z),(0,0,turn)):
        t=.27
        if lid:
            b(0,0,h/2,w-.16,d-.16,h-.12,PALE)
            b(0,0,h-.04,w-.02,d-.02,.2,PALE)
        else:                                                     # open: four walls and a floor
            b(0,0,.2,w-.2,d-.2,.2,PALE)
            for s in sides:
                b(s*(w/2-.13),0,h/2,.14,d-.2,h-.1,PALE)
                b(0,s*(d/2-.13),h/2,w-.2,.14,h-.1,PALE)
        for s in sides:
            for r in sides:
                b(s*(w/2-t/2),r*(d/2-t/2),h/2,t,t,h,FRAME)
                for g in (.02,h-.02):                              # steel on every corner
                    e=.02 if g<1 else -.02
                    b(s*(w/2-.17),r*(d/2+.012),g+(.2 if g<1 else -.2),.42,.05,.42,IRONL)
                    b(s*(w/2+.012),r*(d/2-.17),g+(.2 if g<1 else -.2),.05,.42,.42,IRONL)
            for g in (t/2,h-t/2):
                b(0,s*(d/2-t/2+.01),g,w-2*t+.04,t,t,FRAME)
                b(s*(w/2-t/2+.01),0,g,t,d-2*t+.04,t,FRAME)
        for f,wide in ((0,w),(1,d)):                              # one slanted board on each side one sees
            if f==0 and mark: continue
            with at(rot=(0,0,0 if f==0 else 90)):
                bar((-(wide/2-t),-((d if f==0 else w)/2-.07),t),((wide/2-t),-((d if f==0 else w)/2-.07),h-t),.27,FRAME,.12)

def glass_sign(x,y,z,k):
    """The red glass that means fragile, cut from flat pieces."""
    m='tred:paint'
    plate([(x-.42*k,z+.62*k),(x-.33*k,z+.2*k),(x-.1*k,z),(x+.1*k,z),(x+.33*k,z+.2*k),(x+.42*k,z+.62*k)],.05,m,(0,y,0),(90,0,0),0,1)
    b(x,y,z-.24*k,.1*k,.05,.5*k,m)
    b(x,y,z-.5*k,.5*k,.05,.09*k,m)

def art_crates():
    crate(-1.25,-.55,0,2.9,3.1,2.5,0,lid=False,mark=True)
    glass_sign(-1.25,-2.06,1.3,1.15)
    crate(1.35,.95,0,2.75,2.7,3.3,3)
    crate(1.75,-1.45,0,2,1.85,1.75,-6)
    for i in range(36):                                           # straw in the open one and a little in front
        a=u(0,360)
        inside=i<28
        x,y,z=(-1.25+u(-1.15,1.15),-.55+u(-1.25,1.25),2.36+u(0,.2)) if inside else (u(-2.7,.6),u(-2.45,-2.16),.05)
        with at((x,y,z),(u(-22,22) if inside else 0,u(-22,22) if inside else 0,a)):
            b(0,0,0,u(.7,1.3),.09,.06,pick2(['tbread:straw','twarmL:straw','ttaxi:hay']))
    b(-1.25,-.55,2.2,2.5,2.7,.22,'tbread:straw')
    with at((-1.15,-.5,1.95),(0,-7,38),.66):                     # somebody important looks out
        lathe([(0,0),(.78,0),(.66,.32),(.46,.55),(.42,1.0),(0,1.05)],C,(0,0,0),n=10)
        head=S.join(S.ball((0,0,1.9),(.76,.74,.96)),S.ball((0,-.3,1.52),(.56,.5,.62)),S.ball((0,-.8,1.78),(.13,.25,.27)))
        head=S.cut(head,*[S.ball((s*.29,-.79,1.98),(.2,.13,.09)) for s in sides],k=.05)
        S.sculpt(head,(-1,-1.2,.6),(1,1,3),C,420,82)
        for i in range(16):                                       # curls all over the back of the head
            a=pi*(i%8)/7-.12
            row=i//8
            ico((.72*cos(a),.05+.62*sin(a),(2.55,2.05)[row]+.1*cos(i*2)),(.3,.3,.29),C,0,.1,seed=i)
        for i in range(5): ico((.3*(i-2),-.42+.1*abs(i-2),2.68),(.26,.28,.24),C,0,.1,seed=i+20)
        ico((0,.1,2.72),(.62,.6,.3),C,1,.08,seed=3)
    with at((-1.25,1.02,2.5),(78,0,0)):                           # its lid stands open behind it
        b(0,1.55,0,2.8,3,.16,PALE)
        for s in sides:
            b(s*1.27,1.55,.02,.3,3.1,.26,FRAME)
            b(0,1.55+s*1.42,.02,2.3,.28,.26,FRAME)
            for r in sides: b(s*1.27,1.55+r*1.42,.03,.42,.42,.3,IRONL)

def post(high,eyes):
    b(0,0,.09,1.3,1.2,.18,N,.05)
    for s in sides:
        for r in sides: cyl((s*.5,r*.45,.23),.12,.12,IRONL,b=0,n=6)
    b(0,0,high/2,.74,.68,high-.2,N,.07)
    b(0,0,.42,.84,.78,.46,N,.05)
    for z in (.72,high-.34): b(0,0,z,.8,.74,.1,IRONL)
    for s in sides:
        for r in (.95,high-.6): ico((s*.28,-.35,r),.05,IRONL,0)
    b(0,0,high-.02,.88,.82,.2,N,.05)
    lathe([(0,high+.08),(.36,high+.08),(.36,high+.24),(.28,high+.44),(.12,high+.54),(0,high+.55)],'tred:paint',(0,0,0),n=10)
    for i in range(6):
        a=i*pi/3
        b(.355*cos(a),.355*sin(a),high+.2,.05,.05,.2,'tredD:paint')
    for z in eyes:
        cyl((0,-.38,z),.27,.16,IRONL,(90,0,0),.03,10)
        cyl((0,-.46,z),.2,.08,'tred:paint',(90,0,0),.02,10)
        cyl((0,-.51,z),.12,.05,'g_red',(90,0,0),0,8)

def fuse_box():
    """Hangs on a wall: y 0 is the wall, z 0 its middle. The door stands open to the right."""
    w,h,d=2.1,3.0,.72
    b(0,-.05,0,w,.1,h,YELLOW)
    for s in sides:
        b(s*(w/2-.07),-d/2,0,.14,d,h,YELLOW)
        b(0,-d/2,s*(h/2-.07),w,d,.14,YELLOW)
        b(s*(w/2-.11),-d+.02,0,.17,.1,h-.05,YELLOW,.03)
        b(0,-d+.02,s*(h/2-.11),w-.05,.1,.17,YELLOW,.03)
        b(s*.6,-.1,h/2+.12,.3,.16,.36,IRONL)
        cyl((s*.6,-.2,h/2+.16),.09,.06,N,(90,0,0),0,8)
    b(0,-.12,0,w-.3,.06,h-.3,N)
    for i in (-1,0,1):
        cyl((i*.44,-.22,.9),.2,.16,IRONL,(90,0,0),0,8)
        cyl((i*.44,-.33,.9),.15,.1,'g_yellow',(90,0,0),0,8)
    for j,x in enumerate((-.72,-.5)):                             # copper cables, held by two clamps
        sweep(curve([(x,-.26,.62),(x,-.26,-.5),(x+.1,-.27,-1.06),(.1-j*.22,-.27,-1.12+j*.2),(.22-j*.06,-.27,-.6)],3),.075,'tclay:metal',5)
    for z in (.2,-.62): b(-.61,-.3,z,.54,.12,.2,IRONL)
    b(.26,-.24,.12,.92,.2,1.02,IRONL,.05)
    for s in sides:
        for r in sides: b(.26+s*.36,-.36,.12+r*.4,.09,.05,.09,D)
        b(.26+s*.2,-.42,.2,.12,.26,.56,IRON)
    cyl((.26,-.5,.26),.13,.62,IRONL,(0,90,0),0,8)
    sweep([(.26,-.5,.26),(.26,-.86,-.02),(.26,-1.06,-.42)],[.09,.1,.1],IRONL,6)
    sweep([(.26,-.94,-.18),(.26,-1.14,-.62),(.26,-1.18,-.72)],[.17,.17,.1],'tred:paint',8)
    for z in (.85,-.85): cyl((w/2+.03,-d+.05,z),.09,.46,IRONL,b=0,n=6)
    with at((w/2+.05,-d,0),(0,0,-58)):
        b(.98,0,0,1.9,.1,h-.1,YELLOW,.04)
        for s in sides:
            bar((-s*.7+.98,-.03,-1.2),(s*.7+.98,-.03,1.2),.12,YELLOW,.12)
            b(.98+s*.87,.0,0,.16,.17,h-.12,YELLOW)
            b(.98,.0,s*(h/2-.13),1.9,.17,.16,YELLOW)
        b(1.78,.1,0,.14,.16,.42,IRONL,.03)

def pick2(row): return row[int(u(0,len(row)-.001))]

models.update(ArtCrates=art_crates,LaserPost=lambda:post(8.7,(1,2.8,4.6,6.4,8.2)),LaserPostLow=lambda:post(2.1,(.75,1.6)),FuseBox=fuse_box)

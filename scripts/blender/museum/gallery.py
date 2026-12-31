"""Second round for the bust, the frames, the palm and the tall pillar. Loaded last, so these replace the first ones."""
def marble_bust():
    # A fluted pillar with a gold ring, and on it somebody important who is not known to anybody.
    lathe([(0,0),(1.24,0),(1.24,.3),(1.08,.42),(1.12,.6),(.94,.78),(0,.78)],[C,C,C,C,C,C],n=16)
    disk(0,0,.86,.99,.14,G,16)
    def flutes(r,z): return [(r*(1 if i%2 else .87)*cos(i*pi/14),r*(1 if i%2 else .87)*sin(i*pi/14),z) for i in range(28)]
    loft([flutes(.86,.9),flutes(.8,3.02)],C,40)
    disk(0,0,3.06,.92,.13,G,16)
    lathe([(0,3.1),(.9,3.1),(1.16,3.32),(1.16,3.52),(0,3.52)],C,n=16)
    disk(0,.05,3.62,.5,.2,G,14,.42)
    J=S.join
    skull=J(S.ball((0,.1,6.36),(.76,.88,.8)),S.ball((0,-.27,5.72),(.53,.52,.56)),k=.3)
    skull=J(skull,S.ball((0,-.66,5.31),(.21,.17,.16)),*[S.ball((s*.37,-.47,5.86),(.21,.2,.2)) for s in sides],k=.16)
    skull=S.cut(skull,*[S.ball((s*.3,-.83,6.12),(.2,.2,.12)) for s in sides],k=.09)
    brow=[S.rod((s*.09,-.79,6.26),(s*.5,-.62,6.3),.075,.05) for s in sides]
    nose=[S.rod((0,-.79,6.22),(0,-1.05,5.83),.075,.105),S.ball((0,-.98,5.8),(.16,.11,.085))]
    face=J(skull,*brow,*nose,k=.07)
    face=J(face,*[S.ball((s*.29,-.68,6.11),(.15,.11,.085)) for s in sides],k=.025)
    face=J(face,S.ball((0,-.78,5.62),(.2,.08,.05)),S.ball((0,-.77,5.52),(.16,.08,.05)),k=.03)
    face=S.cut(face,S.rod((-.19,-.9,5.57),(.19,-.9,5.57),.035),k=.02)
    ears=[S.ball((s*.76,.05,6.0),(.09,.17,.25),(0,0,s*-14)) for s in sides]
    neck=S.rod((0,.12,4.3),(0,.06,5.7),.47,.4)
    chest=S.join(S.ball((0,.05,4.42),(1.3,.62,.42)),S.ball((0,.08,4.05),(.72,.45,.5)),neck,k=.28)
    chest=S.cut(chest,S.ball((1.5,-.1,3.7),(.75,1.2,.55)),S.ball((-1.5,-.1,3.7),(.75,1.2,.55)),k=.12)
    head=J(face,*ears,k=.06)
    curls=[]
    for ring,(z,r,count) in enumerate([(7.1,.24,5),(6.93,.5,9),(6.68,.68,12),(6.4,.77,9),(6.1,.76,8),(5.82,.66,6)]):
        for i in range(count):
            a=2*pi*(i+.5*(ring%2))/count
            x,y=r*sin(a),-r*cos(a)*1.14+.1
            if z<6.6 and y<-.3: continue
            if z<6.2 and y<.2: continue
            curls.append(S.ball((x,y,z+.05*sin(i*2.3)),(.2+.03*sin(i*1.7),.2,.17)))
    head=J(head,S.join(*curls,k=.05),k=.04)
    S.sculpt(J(chest,head,k=.12),(-1.5,-1.3,3.55),(1.5,1.3,7.45),C,2150,120)

def gilded(small):
    # One swept gold moulding with scrolls and shells. The canvas is plain, the game hangs a painting over it.
    w,h=(5,6) if small else (9,7)
    out,up=w/2-.3,h/2-.3
    def ring(o,y): return [(-out+o,y,h/2-up+o),(out-o,y,h/2-up+o),(out-o,y,h/2+up-o),(-out+o,y,h/2+up-o)]
    loft([ring(0,.28),ring(-.04,.02),ring(.06,-.2),ring(.18,-.24),ring(.24,-.13),ring(.38,-.16),ring(.52,-.02),ring(.57,-.07),ring(.63,-.04),ring(.66,.06)],G,30)
    b(0,.0,h/2,(out-.62)*2,.06,(up-.62)*2,'tblueD:paint')
    def leafy(x,z,k,turn,spread=26):
        # A shell of overlapping lobes, longest in the middle, on a round boss.
        with at((x,-.2,z),(0,turn,0)):
            for i,(long,wide) in enumerate([(.4,.15),(.52,.17),(.6,.19),(.52,.17),(.4,.15)]):
                a=math.radians((i-2)*spread)
                ico((sin(a)*long*.52*k,-.02-.03*(i%2),cos(a)*long*.52*k),(wide*k,.11,long*.56*k),G,1,rot=(0,math.degrees(a),0))
            ico((0,-.1,0),(.17*k,.12,.17*k),G,1)
    def curl(x,z,along,inward,k):
        # A volute that runs along the moulding and rolls in at its end.
        pts=[(0,0),(.42,.1),(.8,.05),(1.05,-.06),(1.12,.12),(.98,.2),(.9,.1)]
        place=[(x+(along[0]*u+inward[0]*v)*k,-.2-.012*i,z+(along[1]*u+inward[1]*v)*k) for i,(u,v) in enumerate(pts)]
        sweep(place,[.06*k,.1*k,.11*k,.1*k,.085*k,.075*k,.06*k],G,5)
    for sx in sides:
        for sz in sides:
            x,z=sx*(out-.24),h/2+sz*(up-.24)
            leafy(x,z,1.12,math.degrees(math.atan2(sx,sz)))
            curl(x-sx*.3,z,(-sx,0),(0,-sz),.92)
            curl(x,z-sz*.3,(0,-sz),(-sx,0),.92)
    for sz in sides: leafy(0,h/2+sz*(up-.2),1,0 if sz>0 else 180,32)
    for sx in sides: leafy(sx*(out-.2),h/2,.8,sx*90,32)

def full_palm():
    # Round gold pot with gadroons, and arching fronds cut into many leaflets.
    lathe([(0,0),(.92,0),(.95,.16),(.62,.36),(.7,.52),(0,.52)],G,n=16)
    def belly(r,z,k): return [(r*(1+k*(i%2))*cos(i*pi/14),r*(1+k*(i%2))*sin(i*pi/14),z) for i in range(28)]
    loft([belly(.66,.5,0),belly(1.06,.95,.09),belly(1.24,1.5,.09),belly(1.14,1.98,.05),belly(1.1,2.1,0)],G,40)
    lathe([(0,2.06),(1.12,2.06),(1.34,2.2),(1.36,2.34),(1.24,2.4),(1.12,2.26),(0,2.24)],[G,G,G,G,G,W],n=18)
    for i in range(5): disk(0,0,2.45+.26*i,.3-.02*i,.3,W,7,.2)
    def frond(turn,reach,rise,droop,m):
        cell=__import__("bmesh").new()
        spine=[]
        for j in range(12):
            t=j/11
            spine.append(Vector((reach*t,0,rise*sin(t*2.1)-droop*t**2.4)))
        def leaf(p,q,r): cell.faces.new([cell.verts.new(v) for v in (p,q,r)])
        for j in range(1,12):
            t=j/11
            long=.98*(sin(pi*(.16+.8*t))**.8)*reach/3.2
            p,q=spine[j-1],spine[j]
            way=(q-p).normalized()
            for s in sides:
                tip=q+Vector((way.x*long*.62,s*long*.86,way.z*long*.62-.3*long))
                back=p.lerp(q,.1)
                leaf(back,q,tip)
                low=Vector((0,0,-.012))
                leaf(q+low,back+low,tip+low)
        with at((0,0,3.62),(0,0,turn)):
            emit(cell,m,30)
            sweep(spine[::2]+[spine[-1]],[.085,.075,.065,.055,.045,.03,.02],'tgreenS:paint',4)
    for i in range(6): frond(i*60+8,3.1+.2*(i%2),1.5,1.5,LEAF[0])
    for i in range(6): frond(i*60+37,2.6+.2*(i%3),2.5,1.1,LEAF[1])
    for i in range(4): frond(i*90+20,1.7,3.1,.35,LEAF[2])

def tall_pillar():
    # The same order as the short one, at one and a half times its girth.
    h=44/1.5
    pillar_short=pillar
    lathe([(0,0),(2.3,0),(2.36,.2),(2.3,.62),(2.02,.78),(1.9,1.2),(2.1,1.36),(2.1,1.62),(1.78,1.78),(0,1.78)],G,n=18)
    disk(0,0,h/2-.1,1.72,h-3.6,C,20,1.5,.05)
    disk(0,0,h-2.0,1.62,.24,G,18)
    lathe([(0,h-1.95),(1.5,h-1.95),(1.7,h-1.2),(2.05,h-.62),(0,h-.4)],G,n=18)
    b(0,0,h-.22,4.6,4.6,.44,G,.08)
    for i in range(8):
        with at(rot=(0,0,45*i)): sweep([(0,-1.52,h-1.9),(0,-1.84,h-1.32),(0,-2.16,h-.98)],[.26,.33,.13],G,6)
    for sx in sides:
        for sy in sides:
            for turn in (0,90):
                with at((sx*1.78,sy*1.78,h-.92),(0,0,turn)):
                    cyl((0,0,0),.52,.44,G,(90,0,0),.05,12)
                    cyl((0,0,0),.24,.56,D,(90,0,0),.04,8)
                    cyl((0,0,0),.11,.62,G,(90,0,0),0,6)
def pharaoh():
    # Sleeping employee of the month. Striped headdress all the way round, crossed arms, bands down the front.
    plinth(4.9,3.8,1.48)
    blue='tblue:skin'
    def ring(z,w,d,n=18): return [(w*sin(i*2*pi/n),-d*cos(i*2*pi/n),z) for i in range(n)]
    loft([ring(1.4,1.25,1.12),ring(1.75,1.4,1.3),ring(2.1,1.3,1.18),ring(2.6,1.16,1.0),ring(4.6,1.5,1.18),ring(6.6,1.86,1.34),ring(7.7,2.08,1.3),ring(8.5,2.0,1.2),ring(9.0,1.5,1.05)],G,50)
    # bands around the legs, each its own colour, and a written strip down the middle
    for i,(z,w,d) in enumerate([(2.75,1.2,1.03),(3.45,1.31,1.09),(4.15,1.42,1.14),(4.85,1.54,1.2),(5.55,1.67,1.26),(6.25,1.8,1.32)]):
        loft([ring(z-.1,w+.02,d+.02),ring(z-.08,w+.09,d+.09),ring(z+.08,w+.11,d+.11),ring(z+.1,w+.04,d+.04)],blue if i%2==0 else R,50)
    for i in range(7):
        z=2.5+i*.62
        y=-1.04-.052*i
        b(0,y-.06,z,.62,.2,.5,D,.04)
        b(0,y-.15,z,.4,.12,.32,(blue,R)[i%2],.03)
    # wide collar
    for j,(z,w,d,m) in enumerate([(8.62,1.92,1.17,blue),(8.4,2.02,1.24,G),(8.18,2.1,1.3,R),(7.96,2.13,1.34,G)]):
        loft([ring(z-.1,w,d),ring(z-.08,w+.07,d+.07),ring(z+.08,w+.05,d+.05),ring(z+.1,w-.03,d-.03)],m,50)
    for s in sides:
        sweep([(1.95*s,-.35,7.75),(1.62*s,-1.12,6.95),(.5*s,-1.56,7.25),(-.5*s,-1.66,7.6)],[.46,.43,.36,.31],G,9)
        for t in (.0,.17): 
            with at((1.02*s-.22*s*t*4,-1.42-.1*t,7.1+.1*t*3),(0,0,0)): cyl((0,0,0),.47,.12,blue,(0,90,14*s),.02,10)
        orb((-.62*s,-1.68,7.66),(.36,.3,.33),G,9)
        # the crook and the flail
        line((-.62*s,-1.82,7.1),(-1.12*s,-1.52,8.85),.1,blue if s>0 else G,6)
    arc([(-1.12,-1.52,8.85),(-1.25,-1.5,9.25),(-1.0,-1.55,9.42),(-.85,-1.6,9.22)],.1,G,6,3)
    # headdress: thirteen rings that take turns in gold and blue
    J=S.join
    rows=[]
    for i in range(14):
        z=8.35+i*.262
        t=i/13
        w=1.86-.12*t if t<.5 else 1.8*math.sqrt(max(.03,1-((t-.5)/.54)**2.4))
        d=1.2 if t<.5 else 1.2*math.sqrt(max(.05,1-((t-.5)/.54)**2.4))
        rows.append((z,w,d))
    for i,((z,w,d),(z2,w2,d2)) in enumerate(zip(rows,rows[1:])):
        out=.05 if i%2 else 0
        loft([ring(z,w+out,d+out),ring(z2,w2+out,d2+out)],blue if i%2 else G,40)
    # the face stands out of it
    face=J(S.ball((0,-.75,10.15),(.98,.75,1.12)),S.ball((0,-1.0,9.5),(.62,.55,.5)),k=.3)
    face=J(face,S.ball((0,-1.42,9.2),(.24,.18,.17)),*[S.ball((s*.48,-1.18,9.85),(.3,.24,.28)) for s in sides],k=.2)
    face=S.cut(face,*[S.ball((s*.42,-1.55,10.24),(.27,.2,.13)) for s in sides],k=.1)
    face=J(face,S.rod((0,-1.44,10.4),(0,-1.72,9.88),.1,.14),S.ball((0,-1.64,9.85),(.2,.13,.1)),k=.08)
    face=J(face,S.ball((0,-1.5,9.6),(.27,.1,.065)),S.ball((0,-1.48,9.48),(.21,.1,.065)),k=.04)
    S.sculpt(face,(-1.1,-1.95,8.9),(1.1,.1,11.4),G,900,80)
    for s in sides:
        ico((s*.41,-1.4,10.25),(.23,.1,.1),F,1)
        ico((s*.41,-1.49,10.25),(.1,.05,.09),N,1)
        sweep([(s*.16,-1.47,10.24),(s*.4,-1.51,10.37),(s*.66,-1.36,10.27),(s*.98,-1.08,10.2)],[.03,.05,.05,.03],N,4)
        sweep([(s*.16,-1.5,10.5),(s*.44,-1.5,10.66),(s*.8,-1.25,10.56)],[.05,.07,.04],N,4)
        orb((s*1.0,-.85,10.05),(.14,.2,.32),G,7)
    b(0,-1.12,11.05,1.75,.5,.26,D,.05)
    sweep([(0,-1.3,11.05),(0,-1.62,11.35),(0,-1.42,11.72),(0,-1.62,11.98)],[.13,.13,.17,.09],blue,6)
    disk(0,-1.5,8.72,.15,.95,D,8,.21)
    for i in range(3): disk(0,-1.5,8.45+.27*i,.21,.07,blue,8)
models.update(GoldCoffin=pharaoh,MarbleBust=marble_bust,PaintingLarge=lambda:gilded(False),PaintingSmall=lambda:gilded(True),PalmPot=full_palm,PillarTall=tall_pillar)
def onyx_jackal():
    # Sits like in the picture: long neck, long snout, tall gold ears. One smooth piece.
    plinth(6,5.9,2.1)
    b(0,0,2.14,5.2,5.1,.18,I,.04)
    J=S.join
    body=J(S.ball((0,.85,3.55),(1.4,1.55,1.35)),S.ball((0,.25,4.9),(1.12,1.05,1.5)),k=.8)
    body=J(body,S.rod((0,.05,5.4),(0,-.35,7.5),.88,.62),k=.6)
    body=J(body,*[S.ball((s*1.12,.75,3.05),(.62,1.25,.95)) for s in sides],k=.35)
    body=J(body,*[S.rod((s*.62,-.45,4.9),(s*.66,-1.05,2.5),.46,.34) for s in sides],k=.3)
    body=J(body,*[S.ball((s*.66,-1.4,2.42),(.42,.66,.25)) for s in sides],*[S.ball((s*1.25,-.45,2.42),(.42,.72,.25)) for s in sides],k=.12)
    head=J(S.ball((0,-.55,8.05),(.78,.88,.74)),S.rod((0,-1.1,7.95),(0,-2.55,7.62),.46,.23),k=.35)
    head=J(head,S.ball((0,-2.62,7.72),(.2,.16,.14)),k=.05)
    head=J(head,*[S.ball((s*.4,-1.12,8.2),(.2,.2,.14)) for s in sides],k=.12)
    tail=S.rod((0,2.1,3.0),(1.7,1.7,2.4),.26,.2)
    S.sculpt(J(J(body,head,k=.3),tail,k=.2),(-2.3,-3,2.2),(2.3,2.8,9.1),'tblack:skin',2300,120)
    for s in sides:
        with at((s*.5,-.25,8.45),(-6,s*9,0)):
            loft([[(-.42,.0,0),(0,-.16,0),(.42,.0,0),(0,.2,0)],[(-.46,.0,1.1),(0,-.1,1.1),(.46,.0,1.1),(0,.2,1.1)],[(-.05,.02,3.0),(0,-.01,3.0),(.05,.02,3.0),(0,.05,3.0)]],'tblack:skin',50)
            plate([(-.28,.1),(.28,.1),(.3,1.1),(0,2.6),(-.3,1.1)],.06,G,(0,-.17,0),(90,0,0),0)
        ico((s*.52,-1.2,8.24),(.1,.15,.09),G,1)
        ico((s*.55,-1.3,8.24),(.05,.06,.05),N,1)
    # collar in three rows with a drop
    for i,(z,r,m) in enumerate([(5.75,1.16,G),(5.98,1.06,U),(6.2,.98,G)]): disk(0,.02-.05*i,z,r,.21,m,20,r-.07,.05)
    plate([(-.42,0),(.42,0),(.26,-1.15),(0,-1.4),(-.26,-1.15)],.14,G,(0,-1.02,5.75),(82,0,0),.03)
    plate([(-.2,-.2),(.2,-.2),(.1,-.95),(-.1,-.95)],.1,U,(0,-1.13,5.75),(82,0,0),.02)

def coiled():
    # A real ammonite: the shell grows as it winds and its ribs follow the coil.
    plinth(5.8,2.8,1.9)
    turns=2.6
    shade='tbread:bone'
    count=66
    pts,rad_=[],[]
    for i in range(count):
        t=i/(count-1)
        grow=math.exp(1.62*(t-1))
        a=-math.pi*.5-2*math.pi*turns*(1-t)+.35
        far=2.02*grow
        pts.append((far*cos(a),0,4.85+far*sin(a)))
        rad_.append(1.02*grow*(1 if i%2 else .84))
    sweep(pts,rad_,shade,9)
    for i in range(25,count-2,2):      # a darker band on every rib
        p=Vector(pts[i]); q=(Vector(pts[i+1])-Vector(pts[i-1])).normalized()*.05*rad_[i]
        sweep([tuple(p-q),tuple(p+q)],[rad_[i]*1.02]*2,'tbreadD:bone',9)
    ico((0,0,4.85),(.26,.5,.26),shade,1)
    end=Vector(pts[-1]); way=(end-Vector(pts[-3])).normalized()
    sweep([tuple(end),tuple(end+way*.1)],[.98,1.08],W,10)
    for s in sides: sweep([(s*1.1,0,1.8),(s*1.35,-.1,2.3),(s*1.12,-.2,2.75)],[.2,.17,.12],D,6)

def grand_desk():
    reception(False)
    # A buttoned club chair, half seen behind the counter.
    J=S.join
    back=J(S.block((0,2.0,4.9),(3.5,.75,2.5),.45),S.ball((0,2.05,6.0),(1.45,.5,.72)),k=.35)
    back=J(back,*[S.rod((x*1.75,1.75,3.6),(x*1.8,1.85,5.9),.34,.3) for x in sides],k=.12)
    dots=[(x,z) for z,row in [(4.45,(-1,0,1)),(5.1,(-.5,.5)),(5.75,(-1,0,1))] for x in row]
    back=S.cut(back,*[S.ball((x,1.58,z),(.17,.16,.17)) for x,z in dots],k=.2)
    S.sculpt(back,(-2.3,1,3.5),(2.3,2.8,6.9),'tredD:leather',900,80)
    for x,z in dots: ico((x,1.66,z),(.1,.07,.1),D,1)
def wall_light():
    # Brass plate with a rosette, swan neck and a ribbed milk glass shade that is open below.
    with at((0,0,1.75),(90,0,0)):
        lathe([(0,0),(.82,0),(.86,.1),(.68,.2),(.5,.24),(.42,.4),(0,.42)],[D,G,G,D,G,G],n=16)
    for i in range(8):
        a=i*pi/4
        ico((.69*cos(a),-.17,1.75+.69*sin(a)),(.12,.09,.12),G,1)
    sweep(curve([(0,-.35,1.75),(0,-.85,1.9),(0,-1.05,2.6),(0,-1.45,3.1),(0,-1.95,2.95),(0,-2.05,2.45)],4),.12,G,8)
    lathe([(0,2.5),(.16,2.5),(.2,2.4),(.42,2.28),(.46,2.1),(0,2.1)],G,(0,-2.05,0),n=14)
    def bell(r,z): return [(r*(1+.05*(i%2))*cos(i*pi/12),-2.05+r*(1+.05*(i%2))*sin(i*pi/12),z) for i in range(24)]
    loft([bell(.36,2.14),bell(.62,1.98),bell(.86,1.62),bell(.95,1.15),bell(1.03,1.02),bell(.93,1.04),bell(.8,1.45),bell(.4,1.95)],F,40)
    torus((0,-2.05,1.02),1.03,.05,G,n=24,k=5)
    orb((0,-2.05,1.35),(.32,.32,.42),L,8)
models.update(ReceptionDesk=grand_desk,JackalStatue=onyx_jackal,GiantAmmonite=coiled,BrassWallLamp=wall_light)

# Shared concept kit for the Dispatch HQ lobby takes. 1 unit = 1 stud, Z up, scenes face -Y.
import bpy, bmesh, math, random, sys, os
from mathutils import Vector, Matrix, Euler
pi=math.pi
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene; COL=sc.collection; random.seed(7)
FONT=bpy.data.fonts.load(r'C:\Windows\Fonts\arialbd.ttf')
def lin(h): return [(lambda x:x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4)(int(h[i:i+2],16)/255) for i in (0,2,4)]+[1]
def mat(n,h,rough=.55,metal=0,emit=0,alpha=1):
    m=bpy.data.materials.new(n); m.use_nodes=True; t=m.node_tree; b=t.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value=lin(h); b.inputs['Roughness'].default_value=rough; b.inputs['Metallic'].default_value=metal
    if emit: b.inputs['Emission Color'].default_value=lin(h); b.inputs['Emission Strength'].default_value=emit
    if alpha<1:
        g=t.nodes.new('ShaderNodeBsdfTransparent'); x=t.nodes.new('ShaderNodeMixShader'); x.inputs[0].default_value=alpha
        t.links.new(g.outputs[0],x.inputs[1]); t.links.new(b.outputs[0],x.inputs[2]); t.links.new(x.outputs[0],t.nodes['Material Output'].inputs[0])
    return m
CH=mat('charcoal','20262D',.45); CH2=mat('charcoal2','303A44',.5); GR=mat('grey','64717C',.45); GR2=mat('greyl','95A1AB',.4); BLK=mat('black','0D1114',.4)
IV=mat('ivory','EFE6D2',.5); IV2=mat('ivory2','D8CCB2',.6); YE=mat('yellow','FFCA38',.4); BL=mat('blue','398AFF',.4); GN=mat('leaf','4FA05F'); OR=mat('orange','E88A3C')
WD=mat('wood','A8744A',.6); CB=mat('card','C79A66',.8); SK=mat('skin','F2C79B',.6); SK2=mat('skin2','9A6443',.6); WH=mat('white','FFFDF6',.6); RD=mat('comb','E5533D'); BR=mat('brass','D0A04A',.28,.85)
FA=mat('floorA','B9B4A6',.3); FB=mat('floorB','A39F93',.3); FD=mat('floorD','3A444E',.28)
ME=mat('mintE','65F5BE',.4,0,5); MES=mat('mintS','65F5BE',.4,0,1.2); BE=mat('blueE','398AFF',.4,0,4); BES=mat('blueS','4C9BFF',.4,0,1.4); LW=mat('warmE','FFE3B0',.4,0,6); LWS=mat('warmS','FFD9A0',.4,0,1.6); SKY=mat('sky','CFE8FF',.4,0,3.2); RE=mat('redE','FF4949',.4,0,4); AM=mat('amberE','FFB347',.4,0,5)
GL=mat('glass','B9DDF0',.05,0,.08,.27); GLB=mat('glassb','8CC4FF',.05,0,.1,.22); HO=mat('holo','164A9E',.4,0,.5,.72); HOL=mat('hololine','B9DCFF',.4,0,3); HOM=mat('holom','0F5A45',.4,0,.5,.72)
M=[Matrix.Identity(4)]
class at:
    def __init__(s,loc=(0,0,0),rz=0,sc_=1,rot=None): s.m=Matrix.Translation(loc)@(Euler(rot).to_matrix().to_4x4() if rot else Matrix.Rotation(rz,4,'Z'))@Matrix.Scale(sc_,4)
    def __enter__(s): M.append(M[-1]@s.m)
    def __exit__(s,*a): M.pop()
MC={}
def add(me,c=(0,0,0),rot=(0,0,0),scale=(1,1,1),bev=0,seg=2):
    o=bpy.data.objects.new(me.name,me); COL.objects.link(o)
    o.matrix_world=M[-1]@Matrix.LocRotScale(Vector(c),rot if not isinstance(rot,tuple) else Euler(rot),Vector(scale))
    if bev:
        d=o.modifiers.new('b','BEVEL'); d.width=bev; d.segments=seg; d.limit_method='ANGLE'; o.modifiers.new('w','WEIGHTED_NORMAL')
    return o
def mesh(key,build,m,smooth=True):
    k=(key,m.name)
    if k not in MC:
        me=bpy.data.meshes.new(str(key)[:30]); b=bmesh.new(); build(b); b.to_mesh(me); b.free(); me.materials.append(m)
        if smooth: me.polygons.foreach_set('use_smooth',[True]*len(me.polygons))
        MC[k]=me
    return MC[k]
def box(c,s,m,b=.12,rot=(0,0,0)):
    s=tuple(round(abs(x),3) for x in s)
    def f(bm): bmesh.ops.create_cube(bm,size=1); bmesh.ops.scale(bm,vec=s,verts=bm.verts)
    return add(mesh(('box',s),f,m,b>0),c,rot,bev=min(b,min(s)*.45))
def cyl(c,r,h,m,rot=(0,0,0),b=.05,v=32,r2=None):
    r2=r if r2 is None else r2
    def f(bm): bmesh.ops.create_cone(bm,cap_ends=True,segments=v,radius1=r,radius2=max(r2,.001),depth=h)
    return add(mesh(('cyl',round(r,3),round(r2,3),round(h,3),v),f,m),c,rot,bev=b)
def ball(c,s,m,rot=(0,0,0)):
    def f(bm): bmesh.ops.create_uvsphere(bm,u_segments=28,v_segments=16,radius=1)
    return add(mesh('ball',f,m),c,rot,s)
def torus(c,R,r,m,rot=(0,0,0),n=64):
    def f(bm):
        g=[[bm.verts.new(((R+r*math.cos(b))*math.cos(a),(R+r*math.cos(b))*math.sin(a),r*math.sin(b))) for b in [2*pi*j/12 for j in range(12)]] for a in [2*pi*i/n for i in range(n)]]
        for i in range(n):
            for j in range(12): bm.faces.new((g[i][j],g[(i+1)%n][j],g[(i+1)%n][(j+1)%12],g[i][(j+1)%12]))
    return add(mesh(('tor',R,r,n),f,m),c,rot)
def arc(r0,r1,z0,z1,a0,a1,m,b=.1,n=None,c=(0,0,0)):
    a0,a1=math.radians(a0),math.radians(a1); n=n or max(4,int((a1-a0)*14)); full=abs(a1-a0-2*pi)<1e-4
    def f(bm):
        R=[[bm.verts.new((r*math.cos(a),r*math.sin(a),z)) for r,z in ((r0,z0),(r1,z0),(r1,z1),(r0,z1))] for a in [a0+(a1-a0)*i/n for i in range(n if full else n+1)]]
        for i in range(n):
            p,q=R[i],R[(i+1)%len(R)]
            for j in range(4): bm.faces.new((p[j],q[j],q[(j+1)%4],p[(j+1)%4]))
        if not full: bm.faces.new(R[0][::-1]); bm.faces.new(R[-1])
        bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    return add(mesh(('arc',r0,r1,z0,z1,a0,a1,n),f,m,False),c,bev=b)
def text(t,c,size,m,rz=0,up=False,al='CENTER'):
    d=bpy.data.curves.new('t','FONT'); d.body=t; d.font=FONT; d.size=size; d.extrude=.03; d.align_x=al; d.align_y='CENTER'; d.materials.append(m)
    o=bpy.data.objects.new('t',d); COL.objects.link(o); o.matrix_world=M[-1]@Matrix.Translation(c)@Matrix.Rotation(rz,4,'Z')@(Matrix.Identity(4) if up else Matrix.Rotation(pi/2,4,'X')); return o
def area(c,s,e,col=(1,.95,.88),to=None,s2=None):
    d=bpy.data.lights.new('a','AREA'); d.energy=e; d.size=s; d.color=col
    if s2: d.shape='RECTANGLE'; d.size_y=s2
    o=bpy.data.objects.new('a',d); COL.objects.link(o); q=(Vector(to)-Vector(c)).to_track_quat('-Z','Y').to_matrix().to_4x4() if to else Matrix.Identity(4); o.matrix_world=M[-1]@Matrix.Translation(c)@q
def point(c,e,col=(1,.85,.6),r=.6):
    d=bpy.data.lights.new('p','POINT'); d.energy=e; d.color=col; d.shadow_soft_size=r; o=bpy.data.objects.new('p',d); COL.objects.link(o); o.matrix_world=M[-1]@Matrix.Translation(c)
def capsule(c,d=(0,0,1),s=1):
    q=Vector(d).to_track_quat('Z','Y')
    if 'caps' not in MC:
        me=bpy.data.meshes.new('caps'); b=bmesh.new(); bmesh.ops.create_uvsphere(b,u_segments=16,v_segments=12,radius=.46)
        for v in b.verts: v.co.z+= .5 if v.co.z>.01 else (-.5 if v.co.z<-.01 else 0)
        for f in b.faces: f.material_index=0
        for z in (-.36,.36):
            g=bmesh.ops.create_cone(b,cap_ends=True,segments=16,radius1=.5,radius2=.5,depth=.2,matrix=Matrix.Translation((0,0,z)))
            for f in {f for v in g['verts'] for f in v.link_faces}: f.material_index=1
        b.to_mesh(me); b.free(); me.materials.append(YE); me.materials.append(CH); me.polygons.foreach_set('use_smooth',[True]*len(me.polygons)); MC['caps']=me
    return add(MC['caps'],c,q,(s,s,s))
def tube(pts,r=.7,caps=2,m=None,col=9,R=3):
    P=[Vector(p) for p in pts]; path=[P[0]]; segs=[]; start=P[0]
    for i in range(1,len(P)-1):
        u=(P[i-1]-P[i]); w=(P[i+1]-P[i]); k=min(R,u.length*.45,w.length*.45); a=P[i]+u.normalized()*k; b=P[i]+w.normalized()*k
        segs.append((start,a)); start=b
        path+=[(1-t)**2*a+2*t*(1-t)*P[i]+t*t*b for t in [j/10 for j in range(11)]]
    segs.append((start,P[-1])); path.append(P[-1])
    cu=bpy.data.curves.new('tube','CURVE'); cu.dimensions='3D'; cu.bevel_depth=r; cu.bevel_resolution=5; s=cu.splines.new('POLY'); s.points.add(len(path)-1)
    for p,v in zip(s.points,path): p.co=(*v,1)
    s.use_smooth=True; cu.materials.append(m or GL); o=bpy.data.objects.new('tube',cu); COL.objects.link(o); o.matrix_world=M[-1]
    if not m:
        for a,b in segs:
            d=b-a; L=d.length
            if L<.8: continue
            q=d.to_track_quat('Z','Y'); n=max(1,int(L//col))
            for k in range(n+1): cyl(a+d*k/n,r*1.2,.45,BR,q,.04,20)
        big=[s_ for s_ in segs if (s_[1]-s_[0]).length>4]
        for k in range(caps):
            if big: a,b=big[k%len(big)]; t=random.uniform(.15,.85); capsule(a+(b-a)*t,b-a,r/.62)
def gear(c,r,m,t=.8,teeth=14,rot=(pi/2,0,0),hub=BR):
    with at(c,rot=rot):
        cyl((0,0,0),r,t,m,b=.1); torus((0,0,t/2),round(r*.68,2),.12,CH); cyl((0,0,.1),r*.3,t+.4,hub,b=.1)
        for k in range(teeth): a=2*pi*k/teeth; box((math.cos(a)*r*1.05,math.sin(a)*r*1.05,0),(r*.24,r*.2,t*.9),m,.06,(0,0,a))
        for k in range(5): a=2*pi*k/5; cyl((math.cos(a)*r*.5,math.sin(a)*r*.5,t/2),r*.1,.12,CH)
def avatar(c,rz=0,shirt=BL,arms=0,hat=True,look=0,skin=SK,sit=False):
    with at(c,rz):
        for s in (-1,1):
            if sit: box((s*.5,-.9,.95),(.95,2,.95),CH2,.15)
            else: box((s*.5,0,1),(.95,.95,2),CH2,.15)
        z=0 if not sit else -.6
        box((0,0,3+z),(2,1,2),shirt,.2); box((0,-.52,2.8+z),(1.1,.1,1.1),CH2,.04); box((0,.7,3.1+z),(1.3,.5,1.3),CH,.15)
        for s in (-1,1):
            a=arms if isinstance(arms,(int,float)) else arms[0 if s<0 else 1]
            with at((s*1.48,0,3.8+z),rot=(-a,0,0)): box((0,0,-.8),(.88,.92,2),shirt,.16); box((0,0,-1.75),(.9,.94,.35),skin,.1)
        with at((0,0,4.65+z),rot=(look,0,0)):
            box((0,0,0),(1.25,1.25,1.25),skin,.3)
            for e in (-.26,.26): box((e,-.63,.1),(.15,.06,.32),BLK,.02)
            box((0,-.63,-.25),(.4,.05,.08),BLK,0)
            if hat: ball((0,0,.5),(.78,.8,.5),YE); cyl((0,-.1,.5),.96,.1,YE); box((0,-.02,.92),(.25,1.2,.18),YE,.05)
def robot(c,rz=0,s=1,arms=.3):
    with at(c,rz,s):
        cyl((0,0,.45),1.15,.7,CH,b=.2); torus((0,0,.2),1.1,.1,ME if False else BE)
        ball((0,0,2.2),(1.45,1.3,1.6),IV); box((0,-1.1,1.9),(1,.5,.7),YE,.15); ball((0,0,4.2),(1.15,1.0,.9),IV); ball((0,-.38,4.2),(.92,.72,.62),BLK)
        for e in (-.35,.35): ball((e,-1.06,4.28),(.15,.08,.24),BE)
        cyl((0,0,5.3),.05,.7,GR); ball((0,0,5.7),(.16,.16,.16),AM)
        for k in (-1,1):
            with at((k*1.45,0,2.9),rot=(-arms*2,0,0)): cyl((0,0,-.7),.22,1.5,GR2); ball((0,0,-1.55),(.36,.36,.36),CH); ball((0,0,0),(.4,.4,.4),YE)
def crate(c,s=3,t=None,rz=0,m=None):
    with at(c,rz):
        box((0,0,s/2),(s,s,s),m or CB,.12); box((0,0,s/2),(s*1.02,s*.2,s*1.02),YE,.02)
        if t: box((0,-s/2-.05,s*.55),(s*.86,.1,s*.5),IV,.03); text(t,(0,-s/2-.13,s*.55),s*.165,CH)
def drone(c,rz=0,cargo=None,s=1,tilt=0):
    with at(c,rz,s):
        with at(rot=(0,tilt,0)):
            box((0,0,0),(2,2.2,.8),IV,.35); ball((0,-1,-.05),(.55,.4,.35),BLK); ball((0,-1.33,-.05),(.2,.1,.2),BE)
            for x in (-1,1):
                for y in (-1,1):
                    box((x*1.3,y*1.2,.15),(1.6,.25,.2),GR,.06,(0,0,x*y*.75)); torus((x*1.9,y*1.8,.35),.95,.09,YE); cyl((x*1.9,y*1.8,.35),.85,.03,GLB,b=0); cyl((x*1.9,y*1.8,.3),.2,.4,CH)
        if cargo:
            for x in (-.8,.8): cyl((x,0,-1.4),.05,2.4,GR,b=0)
            crate((0,0,-5.0),2.8,cargo)
def holo(c,w,h,lines,rz=0,m=None,tm=None,sz=None):
    with at(c,rz):
        box((0,0,0),(w,.06,h),m or HO,0)
        for z in (-h/2,h/2): box((0,-.02,z),(w+.15,.09,.09),HOL,0)
        for x in (-w/2,w/2): box((x,-.02,0),(.09,.09,h+.15),HOL,0)
        n=len(lines)
        for i,l in enumerate(lines): text(l,(0,-.12,h/2-h*(i+.75)/(n+.5)),sz or h/(n+1)*.62,tm or HOL)
def arrow(c,s=1,rz=0,m=None):
    with at(c,rz,s):
        for k in (-1,1): box((k*.75,0,0),(2.2,.75,.06),m or MES,0,(0,0,-k*.75))
def chicken(c,rz=0,s=1,smug=True):
    with at(c,rz,s):
        ball((0,.1,1.5),(1.15,1.4,1.1),WH); ball((0,-.85,2.7),(.68,.68,.8),WH); ball((0,1.45,2.1),(.35,.6,.75),WH,(-.6,0,0))
        cyl((0,-1.62,2.62),.24,.6,OR,(pi/2,0,0),0,12,.03)
        for k in range(3): ball((0,-1.15+k*.35,3.5-abs(k-1)*.08),(.16,.24,.32),RD)
        ball((0,-1.4,2.18),(.14,.14,.26),RD)
        for x in (-1,1):
            ball((x*.42,-1.38,2.85),(.13,.08,.17),BLK); box((x*.42,-1.42,3.06),(.42,.12,.1),IV2 if False else CH,.02,(0,x*.35,0)); ball((x*1.1,.2,1.6),(.25,.9,.65),IV)
            cyl((x*.4,0,.3),.09,.7,OR,b=0); box((x*.4,-.2,.04),(.5,.7,.08),OR,.02)
def plant(c,s=1):
    with at(c,random.random()*6,s):
        cyl((0,0,1),1.3,2,CH2,b=.2,r2=1.6)
        for k in range(9): a=k*2.4; ball((math.cos(a)*1.1,math.sin(a)*1.1,3.7+(k%3)*.9),(.6,.16,1.9),GN,(math.sin(a)*-.6,math.cos(a)*.6,a))
def rail(p,q,h=3.2,glass=True):
    p,q=Vector(p),Vector(q); d=q-p; L=d.length; rz=math.atan2(d.y,d.x); n=max(1,int(L//6))
    with at(p,rz):
        box((L/2,0,h),(L,.35,.3),YE,.1)
        if glass: box((L/2,0,h/2),(L,.1,h-.5),GLB,0)
        for k in range(n+1): box((L*k/n,0,h/2),(.3,.3,h),CH,.06)
def arcrail(r,z,a0,a1,h=3.2):
    arc(r-.17,r+.17,z+h-.15,z+h+.15,a0,a1,YE,.06); arc(r-.05,r+.05,z+.2,z+h-.2,a0,a1,GLB,0)
    n=max(2,int((a1-a0)*r*pi/180/6))
    for k in range(n+1): a=math.radians(a0+(a1-a0)*k/n); box((r*math.cos(a),r*math.sin(a),z+h/2),(.3,.3,h),CH,.05,(0,0,a))
def stairs(c,w,n,rz=0,rise=1,run=1.4,m=None):
    with at(c,rz):
        for k in range(n): box((0,k*run+run/2,(k+1)*rise/2),(w,run,(k+1)*rise),m or GR,.06); box((0,k*run+.12,(k+1)*rise+.02),(w,.22,.08),LWS if k%3==0 else YE,0)
        for s in (-1,1):
            a=math.atan2(rise,run); L=n*math.hypot(rise,run); box((s*w/2,n*run/2,n*rise/2+3),(.35,L,.3),YE,.1,(a,0,0))
            for k in range(0,n,4): box((s*w/2,k*run+.7,(k+1)*rise+1.4),(.25,.25,3),CH,.05)
def flaps(rows,w,h):
    n=max(map(len,rows)); cw=w/n; ch=h/len(rows)
    for r,t in enumerate(rows):
        for i,c in enumerate(t.center(n)):
            x=-w/2+cw*(i+.5); z=h/2-ch*(r+.5)
            for k in (-1,1): box((x,0,z+k*ch*.225),(cw*.91,.35,ch*.42),IV,.07)
            if c!=' ': text(c,(x,-.24,z),ch*.74,CH)
def board(c,w=22,rz=0,rows=('CATCH THE','CHICKEN!')):
    h=w*.3
    with at(c,rz):
        box((0,1.1,0),(w+1.8,2.2,h+1.4),CH,.45); flaps(rows,w,h); box((0,-.2,h/2+1.1),(w*.5,.7,.95),CH2,.2); text("TODAY'S CONTRACT",(0,-.6,h/2+1.1),.6,AM)
        for s in (-1,1): box((s*(w/2+1.25),.2,0),(.5,1.2,h+.2),BR,.2); box((s*(w/2+.75),-.12,0),(.16,.2,h+.6),BES,0)
def lift(op=3.6,w=14,h=12,scars=True):
    for s in (-1,1):
        box((s*(w/2+2.3),0,h/2+.8),(4.2,4.4,h+1.6),CH,.6); box((s*(w/2+2.3),-2.3,h/2+1),(2.4,.5,h-1.4),CH2,.25); box((s*(w/2+.05),-2.25,h/2+.2),(.4,.35,h),ME,.1)
        box((s*(w/2+2.3),-2.5,1.1),(3,.5,1.5),YE,.2); box((s*(w/2+2.3),-2.62,h/2+1),(.22,.1,h-3),MES,0)
        cyl((s*(w/2+5.1),-.4,h/2+1),.6,h+.6,GR2); 
        for z in (1.4,h+.6): cyl((s*(w/2+5.1),-.4,z),.95,1,YE)
        box((s*w/4+s*op,.4,h/2),(w/2-.05,1,h),GR,.3)
        for z in (.18,.5,.82): box((s*w/4+s*op,-.15,h*z),(w/2-1.3,.3,h*.25),GR2,.25)
        box((s*w/4+s*op-s*(w/4-.35),-.2,h/2),(.45,.5,h-.4),YE,.12)
    if scars:
        for k in range(3): box((w/4+op+.2+k*.75,-.36,h*.6),(.18,.08,5-k*.5),BLK,0,(0,.35,0))
    box((0,0,h+1.3),(w+8.8,4.6,2.6),CH,.6); box((0,-2.25,h+.15),(w+.5,.35,.4),ME,.1)
    box((0,8,-.2),(w+2,14,.4),GR,.05); box((0,15,h/2),(w+2,.6,h+1),mat('cab%d'%len(MC),'BFEBDD',.4,0,.5),.1); box((0,14.4,3.4),(w,.4,.5),BR,.12); area((0,8,h-.3),8,1500,(.6,1,.87))
    for s in (-1,1): box((s*(w/2+1),8,h/2),(.6,14,h+1),IV,.1); 
    for x in (-w*.3,0,w*.3): box((x,14.6,h/2),(.3,.3,h),MES,.05)
    for k in range(int(w)+1): box((-w/2+k*1.0,-3.1,.05),(.55,1.5,.1),YE if k%2 else BLK,0,(0,0,.5))
def shutter(c,w,h,rz=0,label='COMING SOON-ISH'):
    with at(c,rz):
        n=int(h//1.2)
        for k in range(n): box((0,0,h*(k+.5)/n),(w,.5,h/n*.94),YE if k%2 else CH,.12)
        for s in (-1,1): box((s*(w/2+.6),0,h/2+.5),(1.4,1.6,h+1),GR,.25)
        box((0,0,h+1.1),(w+2.6,2,2),CH,.35); text(label,(0,-1.1,h+1.1),.95,YE)
def counter(c,rz=0):
    with at(c,rz):
        box((0,0,1.9),(16,4.4,3.8),CH2,.5); box((0,0,4),(16.8,5,.5),IV,.22); box((0,-2.25,1.9),(12.5,.3,2),IV2,.12); box((0,-2.3,.3),(16,.2,.25),BE,0)
        box((-3.4,2.6,9),(9.4,1.2,7),IV2,.4); box((-3.4,1.9,11.2),(8.6,.3,1.9),BL,.15); text('REQUESTS',(-3.4,1.7,11.2),1.5,WH); box((-3.4,1.9,8.4),(6.2,.4,1.8),CH,.2); box((-3.4,1.65,8.4),(4.6,.25,.4),MES,.05); text('ASK NICELY',(-3.4,1.9,6.7),.85,CH)
        for x in (5,3.4,-6.5): capsule((x,-1,4.75),(1,.3*x,0))
def shop(c,rz=0,w=20):
    with at(c,rz):
        box((0,5,6.5),(w,.6,13),IV,.2); box((0,-1,12.6),(w+1,1,2.2),BL,.3); text('STAFF SHOP',(0,-1.6,12.6),1.5,WH)
        for z in (3,6,9): box((0,3.8,z),(w-2,2.2,.3),WD,.1); box((0,2.75,z+.05),(w-2,.1,.12),LW,0)
        for i in range(6):
            x=-w/2+2.6+i*(w-5)/5
            for z,mm in ((3.2,YE),(6.2,(BL,YE,GN,OR,IV,BL)[i]),(9.2,(OR,GN,YE,BL,YE,GN)[i])):
                if z>9: box((x,3.8,z+.9),(1.7,1,1.6),mm,.25)
                else: ball((x,3.8,z+.1),(.85,.9,.75),mm); cyl((x,3.7,z+.1),1.05,.12,mm)
        for x,sh in ((-w*.28,OR),(w*.28,GN)):
            cyl((x,-1.2,.3),1.6,.6,CH,b=.15); torus((x,-1.2,.62),1.4,.07,BE)
            with at((0,0,.6)): avatar((x,-1.2,0),.2,sh,.15)
def desk(c,rz=0):
    with at(c,rz):
        arc(6,9,0,3.2,200,340,CH2,.35); arc(5.7,9.5,3.2,3.75,198,342,IV,.2); arc(9.0,9.12,.4,.65,202,338,BE,0); arc(8.95,9.15,1.2,2.5,235,305,IV2,.05)
        box((-2.2,-7,4.9),(2.8,.4,2),BLK,.15,(-.15,0,-.2)); box((-2.2,-6.76,4.9),(2.4,.1,1.6),BES,0,(-.15,0,-.2)); ball((1.4,-7.8,3.85),(.55,.55,.5),BR); cyl((1.4,-7.8,3.8),.7,.15,CH)
        avatar((0,-4.2,0),0,YE,.6)
def windows(x0,x1,z,h,y,rz=0,c=(0,0,0),n=5):
    with at(c,rz):
        W=(x1-x0)/n
        for k in range(n):
            x=x0+W*(k+.5); box((x,y,z+h/2),(W*.8,.3,h*.72),LWS if k%4!=2 else BES,.1); box((x,y-.1,z+h/2),(W*.88,.2,h*.8),CH,.1) if False else None
            box((x,y-.15,z+h/2),(.15,.3,h*.72),CH,0)
            if k%2==0: box((x-W*.15,y-.25,z+h*.32),(1.4,.2,1.6),CH2,.2); ball((x-W*.15,y-.3,z+h*.32+1.4),(.5,.15,.5),CH2)
def finish(name,cam,to,lens,world='8FA6BD',ws=.35,exp=.2,size=(1536,1024)):
    out,k=sys.argv[sys.argv.index('--')+1],float(sys.argv[sys.argv.index('--')+2])
    w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; bg=w.node_tree.nodes['Background']; bg.inputs[0].default_value=lin(world); bg.inputs[1].default_value=ws
    sc.render.engine='CYCLES'; pr=bpy.context.preferences.addons['cycles'].preferences; pr.compute_device_type='OPTIX'; pr.get_devices()
    for d in pr.devices: d.use=d.type=='OPTIX'
    sc.cycles.device='GPU'; sc.cycles.samples=160 if k>=1 else 40; sc.cycles.use_adaptive_sampling=True; sc.cycles.use_denoising=True; sc.cycles.transparent_max_bounces=32; sc.cycles.max_bounces=6; sc.cycles.sample_clamp_indirect=4
    sc.view_settings.view_transform='Khronos PBR Neutral'; sc.view_settings.exposure=exp
    c=bpy.data.objects.new('cam',bpy.data.cameras.new('cam')); COL.objects.link(c); c.location=cam; c.rotation_euler=(Vector(to)-Vector(cam)).to_track_quat('-Z','Y').to_euler(); c.data.lens=lens; c.data.clip_end=1000; sc.camera=c
    sc.render.resolution_x=int(size[0]*k); sc.render.resolution_y=int(size[1]*k); sc.render.filepath=os.path.join(out,name+'.png'); print('OBJ',len(bpy.data.objects)); bpy.ops.render.render(write_still=True)
    if k>=1: bpy.ops.wm.save_as_mainfile(filepath=os.path.join(out,name+'.blend'),compress=True)
def floor(x0,x1,y0,y1,s=8,a=None,b=None):
    i=0
    for x in range(x0,x1,s):
        for y in range(y0,y1,s): box((x+s/2,y+s/2,-.25),(s-.06,s-.06,.5),(a or FA) if ((x-x0)//s+(y-y0)//s)%2 else (b or FB),.05)
    box(((x0+x1)/2,(y0+y1)/2,-.8),(x1-x0,y1-y0,.6),CH,0)
def guide(pts,w=.5,m=None):
    for p,q in zip(pts,pts[1:]):
        d=Vector((*q,0))-Vector((*p,0)); box(((p[0]+q[0])/2,(p[1]+q[1])/2,.03),(d.length+w,w,.07),m or MES,0,(0,0,math.atan2(d.y,d.x)))
def banner(c,t,m,w=6,h=14,rz=0):
    with at(c,rz):
        box((0,0,0),(w,.2,h),m,.05); box((0,0,h/2),(w+1,.5,.5),BR,.15); box((0,0,-h/2),(w+1,.5,.4),BR,.12); text(t,(0,-.2,0),1.15,WH)
def truss(p,q,s=1.6,m=None):
    p,q=Vector(p),Vector(q); d=q-p; L=d.length; r=d.to_track_quat('X','Z')
    with at(p,rot=tuple(r.to_euler())):
        for y in (-s/2,s/2):
            for z in (-s/2,s/2): box((L/2,y,z),(L,.3,.3),m or GR,.05)
        n=max(1,int(L/s/1.3))
        for k in range(n):
            for y in (-s/2,s/2): box((L*(k+.5)/n,y,0),(math.hypot(L/n,s),.18,.18),m or GR,0,(0,(1 if k%2 else -1)*math.atan2(s,L/n),0))

# Dispatch HQ lobby concept massing. 1 unit = 1 stud. Blender Y = -(Roblox Z).
import bpy, math, sys, os
from mathutils import Vector
OUT, SCALE = sys.argv[sys.argv.index('--')+1], float(sys.argv[sys.argv.index('--')+2])
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene
FONT=bpy.data.fonts.load(r'C:\Windows\Fonts\arialbd.ttf')
def lin(h):
    c=[int(h[i:i+2],16)/255 for i in (0,2,4)]
    return [x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4 for x in c]+[1]
def mat(n,h,rough=.6,metal=0,emit=0,trans=0):
    m=bpy.data.materials.new(n); m.use_nodes=True; b=m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value=lin(h); b.inputs['Roughness'].default_value=rough; b.inputs['Metallic'].default_value=metal
    if emit: b.inputs['Emission Color'].default_value=lin(h); b.inputs['Emission Strength'].default_value=emit
    if trans:
        t=m.node_tree; g=t.nodes.new('ShaderNodeBsdfTransparent'); mix=t.nodes.new('ShaderNodeMixShader'); mix.inputs[0].default_value=trans
        t.links.new(b.outputs[0],mix.inputs[2]); t.links.new(g.outputs[0],mix.inputs[1]); t.links.new(mix.outputs[0],t.nodes['Material Output'].inputs[0])
    return m
CH=mat('charcoal','20262D'); CH2=mat('charcoal2','2E3740'); GR=mat('grey','64717C'); GR2=mat('greylight','8F9AA3',.5)
IV=mat('ivory','EFE6D2',.75); IV2=mat('ivory2','DCD0B6',.8); YE=mat('yellow','FFCA38',.5); BL=mat('blue','398AFF',.5); BLE=mat('blueE','398AFF',.5,0,1.6)
MI=mat('mintE','65F5BE',.4,0,3.0); LAMP=mat('lamp','FFF1D6',.5,0,5); CAB=mat('cab','B9E9DC',.5,0,.55); BR=mat('brass','C99A45',.3,.8)
GL=mat('glass','CFE9F2',.08,0,0,.24); WD=mat('wood','A8744A',.7); GN=mat('leaf','4FA05F',.7); CB=mat('card','C79A66',.85); SK=mat('skin','F2C79B',.7); FL=mat('floorA','C9BFA8',.55); FL2=mat('floorB','B7AC94',.55); BLK=mat('black','12161A',.6)
def fin(o,m,b=0,seg=3):
    o.data.materials.clear(); o.data.materials.append(m)
    if b:
        d=o.modifiers.new('b','BEVEL'); d.width=b; d.segments=seg; d.limit_method='ANGLE'
        for p in o.data.polygons: p.use_smooth=True
        o.modifiers.new('w','WEIGHTED_NORMAL')
    return o
def box(c,s,m,b=.12,rot=(0,0,0),n='box'):
    bpy.ops.mesh.primitive_cube_add(size=1,location=c,rotation=rot); o=bpy.context.object; o.name=n; o.scale=s
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True); return fin(o,m,min(b,min(s)*.45) if b else 0)
def cyl(c,r,h,m,rot=(0,0,0),b=.06,v=32,n='cyl'):
    bpy.ops.mesh.primitive_cylinder_add(radius=r,depth=h,location=c,rotation=rot,vertices=v); o=bpy.context.object; o.name=n; return fin(o,m,b,2)
def ball(c,s,m,n='ball'):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=1,location=c,segments=32,ring_count=16); o=bpy.context.object; o.name=n; o.scale=s; fin(o,m)
    for p in o.data.polygons: p.use_smooth=True
    return o
def text(t,c,size,m,face='S',al='CENTER',n='text'):
    d=bpy.data.curves.new(n,'FONT'); d.body=t; d.font=FONT; d.size=size; d.extrude=.03; d.align_x=al; d.align_y='CENTER'; d.materials.append(m)
    o=bpy.data.objects.new(n,d); sc.collection.objects.link(o); o.location=c
    o.rotation_euler={'S':(math.pi/2,0,0),'W':(math.pi/2,0,-math.pi/2),'E':(math.pi/2,0,math.pi/2),'UP':(0,0,0)}[face]; return o
ceil=[];south=[]
# floor
for i in range(8):
    for j in range(7): box((-28+i*8,-24+j*8,-.25),(7.94,7.94,.5),FL if (i+j)%2 else FL2,.05,n='floor')
box((0,0,-.7),(66,58,.5),CH,0)
box((0,-20,.06),(9,6,.14),BL,.06,n='spawn mat'); text('WELCOME',(0,-20,.16),1.5,IV,'UP')
for y in (-12.5,9,13.5):
    for sx in (-1,1): box((sx*1.0,y,.03),(3.0,.8,.06),BL,0,(0,0,-sx*math.radians(38)),'arrow')
# walls
def wall(axis,pos,L,skip=None):
    n=int(L//8)
    for k in range(n):
        u=-L/2+4+k*8
        if skip and skip(u): continue
        f=(lambda d,z:(u,pos-d if pos>0 else pos+d,z)) if axis=='x' else (lambda d,z:(pos-d if pos>0 else pos+d,u,z))
        sz=(lambda a,t,h:(a,t,h)) if axis=='x' else (lambda a,t,h:(t,a,h))
        r=[box(f(0,2.4),sz(7.9,1,4.8),CH2,.15),box(f(0,12),sz(7.9,.8,14),IV,.2),box(f(0,21.6),sz(7.9,1,4.8),GR,.15),box(f(.5,5),sz(8,.5,.5),YE if False else GR2,.1)]
        if pos<0 and axis=='x': south.extend(r)
    for k in range(n//2+1):
        u=-L/2+k*16
        if skip and skip(u): continue
        f=(u,pos-.5 if pos>0 else pos+.5,12) if axis=='x' else (pos-.5 if pos>0 else pos+.5,u,12)
        o=box(f,(1.8,1.6,24) if axis=='x' else (1.6,1.8,24),GR,.25)
        if pos<0 and axis=='x': south.append(o)
wall('x',28.5,64,lambda u:abs(u)<11); wall('x',-28.5,64); wall('y',32.5,56); wall('y',-32.5,56)
box((0,28.6,21.8),(24,1,4.6),GR,.15)
# ceiling
ceil.append(box((0,0,24.4),(66,58,.6),IV2,0))
for y in (-21,-7,7,21): ceil.append(box((0,y,23.4),(64,1.6,1.6),GR,.2))
for x in (-20,0,20):
    for y in (-14,0,14):
        ceil.append(box((x,y,23.2),(9,3.6,1),CH,.3)); ceil.append(box((x,y,22.65),(8,2.7,.3),LAMP,.12))
# lift
for s in (-1,1):
    box((s*9.3,27,6.8),(4.2,4.4,13.6),CH,.5,n='lift frame'); box((s*9.3,24.7,7),(2.4,.5,10.5),CH2,.25)
    box((s*7.05,24.75,6.2),(.38,.3,12),MI,.1,n='mint'); box((s*9.3,24.5,1.1),(3,.5,1.4),YE,.2)
    cyl((s*12.1,26.6,7),.55,12.6,GR2); 
    for z in (1.4,12.6): cyl((s*12.1,26.6,z),.85,.9,YE)
    for z in (3.4,6.6,9.8): cyl((s*9.3,24.4,z),.28,.25,GR2,(math.pi/2,0,0))
box((0,27,13.1),(22.8,4.6,2.4),CH,.5,n='lintel'); box((0,24.75,12.05),(14.4,.3,.38),MI,.1)
doors=[]
for s in (-1,1):
    X=s*3.5
    d=[box((X,27.4,6),(6.95,1,12),GR,.3,n='door')]
    for z in (2.2,6,9.8): d.append(box((X,26.85,z),(5.7,.3,3),GR2,.25))
    d.append(box((X-s*3.15,26.8,6),(.45,.5,11.6),YE,.12))
    if s>0:
        for k in range(3): d.append(box((X+.1+k*.75,26.66,7.2),(.17,.09,5-k*.5),CH,0,(0,math.radians(20),0),'scratch'))
    else: d.append(ball((X-.4,26.76,3.0),(1.3,.12,.95),GR,'dent'))
    doors.append((s,d))
box((0,35,-.2),(16,14,.4),GR,.05); box((0,41.8,6),(16,.6,13),CAB,.1); box((-8,35,6),(.6,14,13),CAB,.1); box((8,35,6),(.6,14,13),CAB,.1); box((0,35,12.7),(16,14,.6),CAB,.1)
for x in (-5,0,5): box((x,41.3,6),(.3,.3,11),GR2,.08)
box((0,41.2,3.4),(15,.4,.5),BR,.15); box((0,35,12.2),(8,6,.3),LAMP,.1)
for k in range(15): box((-7.2+k*1.03,24.2,.05),(.6,1.6,.1),YE if k%2 else BLK,0,(0,0,math.radians(28)),'stripe')
box((14.6,27.3,4.8),(1.8,.8,3.6),CH,.25); 
for z,m in ((5.6,MI),(4.1,BLE)): cyl((14.6,26.8,z),.48,.35,m,(math.pi/2,0,0))
# board
box((0,26.6,17),(21.6,2.4,7),CH,.45,n='board'); box((0,25.4,20.05),(9,.5,1),CH2,.2); text("TODAY'S CONTRACT",(0,25.08,20.03),.72,YE)
for r,t in enumerate((' CATCH  THE ','  CHICKEN!  ')):
    for i,c in enumerate(t):
        x=-9.05+i*1.645; z=18.15-r*2.75
        box((x,25.35,z+.62),(1.5,.35,1.2),IV,.1); box((x,25.35,z-.62),(1.5,.35,1.2),IV,.1)
        if c!=' ': text(c,(x,25.12,z),2.05,CH)
for s in (-1,1): cyl((s*10.9,25.5,17),.45,5.6,BR)
# reception island
box((0,-2,1.55),(12,4.6,3.1),CH2,.9,n='reception'); box((0,-2,3.3),(12.8,5.3,.5),IV,.22); box((0,-4.4,1.5),(9.5,.3,1.7),IV2,.12); text('RECEPTION',(0,-4.6,1.5),1.15,CH)
box((0,-4.35,.25),(11.6,.4,.3),YE,.1)
box((-2.6,-1.6,4.7),(2.6,1.9,2.1),IV2,.35); box((-2.6,-2.62,4.75),(1.95,.15,1.4),BLE,.12); box((-2.6,-3.3,3.68),(2.3,1,.25),GR,.1)
cyl((1.3,-3,3.7),.62,.2,CH); ball((1.3,-3,3.8),(.52,.52,.46),BR); cyl((1.3,-3,4.3),.09,.2,BR)
ball((4,-2.3,3.75),(1.05,1.25,.85),YE); cyl((4,-2.3,3.72),1.45,.14,YE); box((3.75,-2.75,4.55),(.9,.7,.14),CH2,.05,(.5,.3,.2),'dent')
# request counter and tubes
box((29,-1.5,1.9),(5,14.4,3.8),CH2,.5,n='counter'); box((28.8,-1.5,4),(5.6,15,.5),IV,.22); box((26.4,-2,1.9),(.3,11,2),IV2,.12)
box((31.2,-4.7,9.2),(1.2,8.8,6.6),IV2,.35); box((30.5,-4.7,11.1),(.3,8.2,1.8),BL,.15); text('REQUESTS',(30.3,-4.7,11.1),1.45,IV,'W')
box((30.5,-4.7,8.4),(.4,5.6,1.7),CH,.2); box((30.25,-4.7,8.4),(.25,4.4,.42),BLK,.05); text('ASK NICELY',(30.5,-4.7,6.9),.8,CH,'W')
def capsule(c,d,scale=1):
    e=Vector(d).to_track_quat('Z','Y').to_euler(); r=.46*scale
    cyl(c,r,1.15*scale,YE,e,.02); 
    for s in (-1,1): p=Vector(c)+Vector(d)*s*.62*scale; ball(p,(r,r,r),YE); cyl(Vector(c)+Vector(d)*s*.38*scale,r*1.1,.18*scale,CH,e,.02)
def tube(pts,r=.72):
    cu=bpy.data.curves.new('tube','CURVE'); cu.dimensions='3D'; cu.bevel_depth=r; cu.bevel_resolution=6; cu.resolution_u=12
    P=[Vector(p) for p in pts]; seq=[P[0]]; R=2.4
    sp=cu.splines.new('BEZIER'); K=[(P[0],None,None)]
    for i in range(1,len(P)-1):
        a=(P[i-1]-P[i]).normalized(); b=(P[i+1]-P[i]).normalized(); K+= [(P[i]+a*R,None,P[i]+a*R*.45),(P[i]+b*R,P[i]+b*R*.45,None)]
    K.append((P[-1],None,None)); sp.bezier_points.add(len(K)-1)
    for i,(bp,(co,hl,hr)) in enumerate(zip(sp.bezier_points,K)):
        bp.co=co; bp.handle_left_type=bp.handle_right_type='FREE'
        prv=K[i-1][0] if i else co; nxt=K[i+1][0] if i+1<len(K) else co
        bp.handle_left=hl or co+(prv-co)*.33; bp.handle_right=hr or co+(nxt-co)*.33
    o=bpy.data.objects.new('tube',cu); sc.collection.objects.link(o); cu.materials.append(GL)
    for i in range(len(P)-1):
        a,b=P[i],P[i+1]; d=(b-a); L=d.length; d.normalize(); e=d.to_track_quat('Z','Y').to_euler(); n=max(1,int(L//8))
        lo=0 if i==0 else R; hi=L if i==len(P)-2 else L-R
        for k in range(n+1):
            t=lo+(hi-lo)*k/n; cyl(a+d*t,r+.16,.42,BR,e,.05)
    return P
for k,(y0,xe,h) in enumerate(((1.2,1,20.6),(3.3,3.6,20.6),(5.4,6.2,20.6))):
    P=tube([(29.6,y0,4.2),(29.6,y0,h),(xe,y0 if False else 19-k*2.2,h)] if False else [(29.6,y0,4.2),(29.6,y0,h),(xe+1.5,y0,h),(xe+1.5,26.4,h),(xe+1.5,26.4,h)][:4])
    d=cyl((xe+1.5,26.5,(h+20.5)/2),.95,abs(h-20.5)+1.6,BR)
    capsule((29.6,y0,7.2 if k!=1 else 15.5),(0,0,1)); capsule((20-k*5,y0,h),(1,0,0)); capsule((xe+1.5,12+k*4,h),(0,1,0))
capsule((27.6,-5.6,4.72),(0,1,0)); capsule((27.4,2.3,4.72),(.6,.8,0))
# west wall
box((-29,-9,1.5),(3.4,13,.8),WD,.25); box((-30.7,-9,3.4),(.7,13,2.4),WD,.25)
for y in (-14,-4): box((-29,y,.6),(2.8,.7,1.2),CH,.15)
box((-31.9,8,11),(.6,15,8.4),CH,.3); box((-31.5,8,11),(.3,14.2,7.6),IV,.15); text('DAYS WITHOUT\nAN INCIDENT',(-31.3,10.9,11),1.02,CH,'E'); 
bpy.context.view_layer.update()
box((-31.25,3.4,11),(.35,4,5.4),CH,.2); text('0',(-31.0,3.4,11),4.6,YE,'E')
for i,(y,c) in enumerate(((-17,BL),(-12.5,GN),(-8,YE),(-3.5,GR))):
    z=11+(i%2)*.5; box((-31.9,y,z),(.5,3.4,4.4),BR,.15); box((-31.6,y,z),(.3,2.8,3.8),IV2,.05)
    if i<3: box((-31.4,y,z-1.1),(.3,1.9,1.4),c,.15); box((-31.35,y,z+.45),(.35,1.25,1.25),SK,.15)
    else: text('?',(-31.4,y,z),2.6,CH,'E')
box((-31.7,-10.2,8.0),(.3,8,.9),YE,.1); text('STAFF, MOSTLY PRESENT',(-31.5,-10.2,8.0),.55,CH,'E')
cyl((-28.6,20,1.3),1.7,2.6,CH2,b=.25); cyl((-28.6,20,2.5),1.45,.4,WD)
for k in range(7):
    a=k*.9; o=ball((-28.6+math.cos(a)*1.5,20+math.sin(a)*1.5,5+(k%3)*.9),(.75,.2,2.1),GN,'leaf'); o.rotation_euler=(math.sin(a)*-.6,math.cos(a)*.6,a)
def crate(c,s,t=None,m=CB,r=0):
    box(c,(s,s,s),m,.15,(0,0,r)); box((c[0],c[1],c[2]),(s*1.02,s*.18,s*1.02),YE,.02,(0,0,r))
    if t:text(t,(c[0],c[1]-s/2-.12,c[2]+.2),.62,CH)
crate((22,24.3,2),4,'DO NOT\nFEED'); crate((26.6,24.5,1.6),3.2); crate((22.6,24.6,5.3),2.6,None,CB,.3)
box((-22,25,3.2),(7,2.6,6.4),BL,.3); 
for x in (-24.2,-22,-19.8): box((x,23.6,3.3),(1.95,.3,5.7),GR2,.12); box((x+.6,23.4,3.4),(.2,.2,.9),CH,.05)
box((-22,26.7,10.6),(7.4,.4,1.6),CH,.2); text('STAFF ONLY-ISH',(-22,26.4,10.6),.72,IV)
# avatars, 5 studs tall
def avatar(x,y,rot,shirt,look=0,arm=0,hat=True):
    e=bpy.data.objects.new('av',None); e['av']=1; sc.collection.objects.link(e); s=len(bpy.data.objects); L=[]
    for sx in (-1,1): L.append(box((sx*.5,0,1),(.95,.95,2),CH2,.16)); 
    L.append(box((0,0,3),(2,1,2),shirt,.2)); L.append(box((0,-.53,2.75),(1.1,.1,1.1),CH2,.05))
    L.append(box((-1.5,0,3),(.9,.95,2),SK,.18)); 
    L.append(box((1.5,-.75 if arm else 0,3.55 if arm else 3),(.9,2,.9) if arm else (.9,.95,2),SK,.18))
    h=box((0,0,4.65),(1.25,1.25,1.25),SK,.3); h.rotation_euler=(look,0,0); L.append(h)
    for ex in (-.25,.25): L.append(box((ex,-.64,4.75),(.14,.05,.3),BLK,.02))
    if hat: L.append(ball((0,0,5.15),(.78,.8,.5),YE)); L.append(cyl((0,-.1,5.15),.95,.1,YE))
    for o in L: o.parent=e
    e.location=(x,y,0); e.rotation_euler=(0,0,rot)
avatar(-8.5,-6,math.pi*.95,BL,-.3); avatar(6.5,11,math.pi*1.1,GN,-.35,1); avatar(-5.5,14,math.pi*.8,YE,0,0,False); avatar(23.5,-3,math.pi*.5,BL,0,1)
# lights
def area(c,s,e,col,rot=(0,0,0)):
    d=bpy.data.lights.new('a','AREA'); d.energy=e; d.size=s; d.color=col; o=bpy.data.objects.new('a',d); sc.collection.objects.link(o); o.location=c; o.rotation_euler=rot
for x in (-20,0,20):
    for y in (-14,0,14): area((x,y,22.2),6,1500,(1,.96,.89))
area((0,35,11.8),7,2200,(.72,1,.92)); area((0,-26,13),16,1500,(1,.93,.84),(math.radians(80),0,0))
w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=lin('B9C4D0'); w.node_tree.nodes['Background'].inputs[1].default_value=.35
# render
sc.render.engine='CYCLES'; pr=bpy.context.preferences.addons['cycles'].preferences
try: pr.compute_device_type='OPTIX'; pr.get_devices(); [setattr(d,'use',d.type=='OPTIX') for d in pr.devices]; sc.cycles.device='GPU'
except Exception as ex: print('CPU',ex)
sc.cycles.samples=128 if SCALE>=1 else 32; sc.cycles.use_denoising=True; sc.cycles.transparent_max_bounces=24; sc.cycles.sample_clamp_indirect=4
try: sc.view_settings.view_transform='Khronos PBR Neutral'
except Exception: sc.view_settings.view_transform='Standard'
sc.view_settings.exposure=.3
cam=bpy.data.objects.new('cam',bpy.data.cameras.new('cam')); sc.collection.objects.link(cam); sc.camera=cam
def shot(n,p,t,lens,w,h):
    cam.location=p; cam.rotation_euler=(Vector(t)-Vector(p)).to_track_quat('-Z','Y').to_euler(); cam.data.lens=lens
    sc.render.resolution_x=int(w*SCALE); sc.render.resolution_y=int(h*SCALE); sc.render.filepath=os.path.join(OUT,n+'.png'); bpy.ops.render.render(write_still=True)
def slide(k):
    for s,d in doors:
        for o in d: o.location.x+=s*k
for o in south: o.hide_render=True
slide(3.6); shot('main',(-3,-37,11),(1.5,20,9.6),21.5,1920,900)
shot('request',(7,-15,9),(30,-1,10.2),27,632,470)
slide(-3.6); AV=[c for o in bpy.data.objects if o.get('av') for c in o.children]
for o in AV: o.hide_render=True
shot('lift',(-8,-4,9.5),(0,27,10.4),31,632,470)
for o in ceil: o.hide_render=True
for o in AV: o.hide_render=False
slide(3.6); shot('plan',(-6,-72,84),(0,3,2),50,632,470)
if SCALE>=1: bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT,'DispatchLobby_Concept.blend'),compress=True)

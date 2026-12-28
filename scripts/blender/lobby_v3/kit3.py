# Extra helpers for the version 3 room-capsule lobbies. Builds on the version 2 kit.
import sys,os
sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','dispatch_lobby_v2'))
from kit import *
import kit
R=random.Random(11); CAM=Vector((0,-78,20)); X90=(pi/2,0,0)
def c_(n,h,r=.42,**k): return mat(n,h,r,**k)
RED=c_('red','F0483E',.32); TEAL=c_('teal','1FA7A0',.35); PUR=c_('purple','7A4FD0',.4); PNK=c_('pink','FF7FA8',.4); ORG=c_('orange2','FF8A2A',.35); LIME=c_('lime','86D13C',.4); NAVY=c_('navy','23356B',.4); CRM=c_('cream','FFF1D6',.45); RST=c_('rust','A4552E',.75); STL=c_('steel','B9C4CC',.25,metal=.7); GOLD=c_('gold','F2B632',.25,metal=.6); TOAST=c_('toast','D98E43',.8); CRUST=c_('crust','8C4E22',.8); ROCK=c_('rock','55506B',.9); ROCK2=c_('rock2','6E6785',.9); GRS=c_('grass','63B44A',.9); DIRT=c_('dirt','8A5C3C',.95)
FL1=mat('fl1','FFF6C8',1,0,14); FL2=mat('fl2','FFB02E',1,0,7,.75); FL3=mat('fl3','FF5A1F',1,0,4,.4); SMK=mat('smoke','FFF3E4',1,0,.12); SMK2=mat('smoke2','E8C7B4',1,0,.08); CLD=mat('cloud','E4EEFF',1,0,.04); WIN=mat('window','FFC866',.6,0,1.3); BULB=mat('bulb','FFD27A',1,0,12); PKE=mat('pinkE','FF6FB0',1,0,5); PUE=mat('purE','9B6CFF',1,0,4); CYE=mat('cyanE','5FE3FF',1,0,4); INT=mat('interior','FFD796',.6,0,1.1); GLS=mat('glass3','CFF1FF',.03,0,.1,.2)
def fin(o,a=35): o.data.set_sharp_from_angle(angle=math.radians(a)); return o
def lathe(pr,m,c=(0,0,0),rot=(0,0,0),scale=(1,1,1),n=40,a=35):
    def f(bm):
        g=[[bm.verts.new((r*math.cos(2*pi*i/n),r*math.sin(2*pi*i/n),z)) for r,z in [(max(r,.001),z) for r,z in pr]] for i in range(n)]
        for i in range(n):
            for j in range(len(pr)-1): bm.faces.new((g[i][j],g[(i+1)%n][j],g[(i+1)%n][j+1],g[i][j+1]))
        bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=.0005); bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    return fin(add(mesh(('lathe',tuple(pr),n),f,m),c,rot,scale),a)
def sph(r,a0=-90,a1=90,n=14): return [(round(r*math.cos(t),3),round(r*math.sin(t),3)) for t in [math.radians(a0+(a1-a0)*i/n) for i in range(n+1)]]
def dome(c,r,m,rot=(0,0,0),scale=(1,1,1),a0=0,a1=90): return lathe(sph(r,a0,a1),m,c,rot,scale)
def cone(c,r,h,m,rot=(0,0,0),r2=0,n=24): return fin(add(mesh(('cone',r,r2,h,n),lambda b:bmesh.ops.create_cone(b,cap_ends=True,segments=n,radius1=r,radius2=max(r2,.001),depth=h,matrix=Matrix.Translation((0,0,h/2))),m),c,rot))
def plate(pts,t,m,c=(0,0,0),rot=(0,0,0),b=.1):
    def f(bm):
        v=[bm.verts.new((x,-t/2,z)) for x,z in pts]; fc=bm.faces.new(v); e=bmesh.ops.extrude_face_region(bm,geom=[fc]); bmesh.ops.translate(bm,vec=(0,t,0),verts=[q for q in e['geom'] if isinstance(q,bmesh.types.BMVert)]); bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    return add(mesh(('plate',tuple(pts),t),f,m,False),c,rot,bev=b)
def horn(pts,r0,r1,m,n=12):
    cu=bpy.data.curves.new('horn','CURVE'); cu.dimensions='3D'; cu.bevel_depth=1; cu.bevel_resolution=5; cu.use_fill_caps=True; s=cu.splines.new('NURBS'); s.points.add(len(pts)-1); s.use_endpoint_u=True; s.order_u=min(4,len(pts)); s.resolution_u=8
    for i,(p,v) in enumerate(zip(s.points,pts)): p.co=(*v,1); p.radius=r0+(r1-r0)*i/(len(pts)-1)
    cu.materials.append(m); o=bpy.data.objects.new('horn',cu); COL.objects.link(o); o.matrix_world=M[-1]; return o
def eye(c,r=1.2,look=(0,0),lid=None,rot=(0,0,0),iris=BLK):
    with at(c,rot=rot):
        ball((0,0,0),(r,r*.8,r),WH); ball((look[0]*r*.35,-r*.55,look[1]*r*.35),(r*.52,r*.36,r*.58),iris); ball((look[0]*r*.35+r*.18,-r*.88,look[1]*r*.35+r*.24),(r*.15,r*.08,r*.17),LWS)
        if lid: dome((0,-.03,0),r*1.08,lid,(-.25,0,0),(1,.85,1),a0=18)
def flame(c,r,L,rot=(0,0,0)):
    with at(c,rot=rot):
        for k,(m,a,b) in enumerate(((FL1,.5,.6),(FL2,.8,.85),(FL3,1.12,1.1))): lathe([(r*a*.8,0),(r*a*1.1,-L*b*.18),(r*a*.8,-L*b*.5),(r*a*.3,-L*b*.82),(0,-L*b)],m,n=20)
        point((0,0,-L*.4),L*260,(1,.6,.25),r)
def nozzle(c,r,rot=(0,0,0),fire=0,m=CH):
    with at(c,rot=rot):
        lathe([(0,r*.6),(r*.55,r*.6),(r*.6,0),(r*1.05,-r*1.3),(r*.85,-r*1.3),(r*.45,-.1),(0,-.1)],m); torus((0,0,-.05),r*.68,r*.12,BR); torus((0,0,-r*1.3),r*.95,r*.1,ORG)
        if fire: flame((0,0,-r*1.1),r*.9,fire)
def booster(c,r,h,m,rot=(0,0,0),fire=0,tip=RED):
    with at(c,rot=rot):
        cyl((0,0,h/2),r,h,m,b=.15); lathe([(r,0),(r*.92,r*.7),(r*.55,r*1.5),(0,r*1.9)],tip,(0,0,h))
        for z in (.14,.5,.86): cyl((0,0,h*z),r*1.08,h*.05,CH,b=.05)
        cyl((0,0,h*.68),r*1.02,h*.1,CRM,b=0); nozzle((0,0,-.3),r*.95,fire=fire)
def smoke(c,n,R0,s0,s1,m=SMK,flat=.6):
    for _ in range(n):
        a=R.random()*2*pi; d=R0*math.sqrt(R.random()); s=R.uniform(s0,s1)*(1.15-.5*d/max(R0,.1)); ball((c[0]+d*math.cos(a),c[1]+d*math.sin(a),c[2]+s*R.uniform(.1,.9)*flat),(s,s,s*.9),m if R.random()<.7 else SMK2)
def cloud(c,s=1,w=6,m=CLD):
    with at(c,sc_=s):
        for k in range(w*2): x=R.uniform(-w,w); q=(1-abs(x)/w)*2.6+1.1; ball((x*1.3,R.uniform(-1.5,1.5),q*.45),(q*1.25,q,q*.9),m)
def door(c,w=7,h=8,d=2.6,rz=0,fr=CH,seat=RED,sill=True,shut=False,rim=ME):
    with at(c,rz):
        z=h-w/2
        with at((0,0,z),rot=X90):
            arc(w/2,w/2+.95,0,d,0,180,fr,.18,20); arc(w/2-.22,w/2+.1,d-.3,d+.14,0,180,rim,0,20); arc(w/2+.95,w/2+1.25,d*.35,d*.7,0,180,YE,.08,20); cyl((0,0,.1),w/2,.2,INT if not shut else STL,b=0)
        for s in (-1,1): box((s*(w/2+.47),-d/2,z/2),(.95,d,z),fr,.18); box((s*(w/2-.06),-d-.0,z/2),(.32,.4,z),rim,0); box((s*(w/2+1.05),-d*.52,z/2),(.3,d*.35,z),YE,.08)
        box((0,-.1,z/2),(w,.2,z),INT if not shut else STL,0)
        if not shut:
            for x in (-w*.27,w*.27): box((x,-.7,1.5),(w*.34,1,1),seat,.2); box((x,-.4,2.9),(w*.34,.5,2.6),seat,.2); box((x,-.72,4.0),(w*.2,.12,.6),CRM,.05)
            cyl((0,-.7,h-1.2),.55,.35,BULB); torus((0,-.3,z+.4),w*.16,.16,CH,X90); cyl((0,-.28,z+.4),w*.16,.1,CYE,X90,0)
        else:
            for k in (-1,0,1): box((0,-.5,z*.5+k*2),(w*.94,.5,1.5),STL,.2)
            for k in range(6): box((-w/2+w*(k+.5)/6,-.82,z*.5),(w/12,.12,1),YE if k%2 else BLK,0,(0,.5,0))
            torus((0,-.85,z*.5+2.6),.9,.2,RED,X90)
        if sill: box((0,-d-1.5,.25),(w+.6,4,.4),STL,.12,(.12,0,0)); [box((0,-d-.4-k*.9,.62-k*.12),(w-.4,.25,.1),YE,0) for k in range(3)]
def person(x,z,on,s=1):
    m=MES if on else CH2; ball((x,-.62,z+.62*s),(.3*s,.12,.3*s),m); box((x,-.62,z-.02),(.62*s,.16,.75*s),m,.07)
STATE={0:(ME,'OPEN'),1:(AM,'FILLING'),2:(RE,'SEALING'),3:(CYE,'LAUNCH!')}
def sign(c,n,st,s=1,num=None):
    c=Vector(c); rz=math.atan2(CAM.x-c.x,-(CAM.y-c.y))
    with at(c,rz,s):
        e,t=STATE[st]; box((0,0,0),(10,1,5.6),CH,.6); box((0,-.35,0),(9.4,.6,5),NAVY,.45)
        for z in (-2.62,2.62): box((0,-.3,z),(8.9,.55,.24),e,.1)
        for x in (-4.82,4.82): box((x,-.3,0),(.24,.55,4.5),e,.1)
        text('%d/6'%n,(-1.4,-.72,.75),3.3,WH); text(t,(-1.4,-.72,-1.5),1.05,e)
        for k in range(6): person(2.5+(k%2)*1.15,1.35-(k//2)*1.35,k<n,.95)
        for x in (-4.2,4.2): cyl((x,0,3.3),.14,1.2,GR); cyl((x,0,3.95),1.5,.06,GLS,b=0); torus((x,0,3.95),1.5,.11,YE)
def console(c,rz=0,n=4,s=1):
    with at(c,rz,s):
        cyl((0,0,.3),1.3,.6,CH,b=.15); box((0,.1,1.8),(1,1,3),GR,.2); torus((0,0,.62),1.1,.09,ME)
        with at((0,-.1,4.6),rot=(-.42,0,0)):
            box((0,0,0),(6.4,.8,4.4),YE,.4); box((0,-.35,.15),(5.7,.3,3.6),NAVY,.2); text('PLAYERS',(0,-.56,1.45),.72,HOL)
            for x,t in ((-1.9,'-'),(1.9,'+')): box((x,-.55,.35),(1.05,.3,1.05),BES,.2); text(t,(x,-.75,.35),1.2,WH)
            text(str(n),(0,-.56,.35),1.55,WH); box((0,-.55,-1.0),(3.4,.3,.95),MES,.2); text('START',(0,-.76,-1.0),.72,CH)
def pad(num,r=10,m=CH,ring=ME,m2=GR,n=48):
    cyl((0,0,.45),r+1.2,.9,m,b=.25,v=n); cyl((0,0,.95),r,.5,m2,b=.15,v=n); torus((0,0,1.0),r+.45,.26,ring); torus((0,0,1.2),r*.72,.1,ring)
    for k in range(16):
        if k in (11,12): continue
        a=2*pi*(k+.5)/16; box(((r+.85)*math.cos(a),(r+.85)*math.sin(a),.93),(.5,1.7,.12),YE if k%2 else BLK,0,(0,0,a))
    for k in range(2): box((0,-r-1.6-k*1.3,.35-k*.18),(8.6,1.5,.7-k*.35),STL,.12)
    text(str(num),(-r*.62,-r*.55,1.24),2.6,YE,up=True)
    for a in (35,145): x,y=(r+.6)*math.cos(math.radians(a)),(r+.6)*math.sin(math.radians(a)); cyl((x,y,2.2),.45,3.4,GR); ball((x,y,4.2),(.7,.7,.7),ring)
HAIR=[c_('h%d'%i,h,.7) for i,h in enumerate(('3A2418','E8C15A','1C1C22','B5482C','7A4FD0','F28BB5'))]; SH=[RED,TEAL,PUR,BL,ORG,LIME,PNK,YE,NAVY,CRM]
def crew(c,rz=None,arms=None,sit=False,shirt=None,hat=None,s=1):
    rz=R.uniform(0,2*pi) if rz is None else rz; hat=R.random()<.35 if hat is None else hat
    if abs(rz-pi)<.75 and c[1]>-30 and M[-1]==Matrix.Identity(4) and R.random()<.6: rz-=pi
    old=kit.CH; kit.CH=R.choice(SH)
    with at(c,rz,s):
        avatar((0,0,0),0,shirt or R.choice(SH),(R.choice([.2,-.3,2.7,.5]),R.choice([-.2,.4,2.9,.3])) if arms is None else arms,hat,0,R.choice([SK,SK2,SK]),sit); kit.CH=old
        if not hat:
            z=4.65-(.6 if sit else 0); h=R.choice(HAIR); box((0,.12,z+.55),(1.42,1.35,.5),h,.2); box((0,.55,z+.1),(1.42,.5,1.1),h,.2)
            k=R.randrange(4)
            if k==0: box((0,-.35,z+.95),(1.1,.6,.4),h,.15)
            if k==1: [ball((x,.1,z+1.0),(.4,.4,.4),h) for x in (-.6,.6)]
            if k==2: cone((0,.1,z+.75),.75,1.5,R.choice(SH))
def bulbs(p,q,sag=3,n=10,m=None):
    p,q=Vector(p),Vector(q); P=[p.lerp(q,i/n)-Vector((0,0,sag*4*(i/n)*(1-i/n))) for i in range(n+1)]; horn([tuple(v) for v in P],.07,.07,BLK)
    for i,v in enumerate(P[1:-1]): ball((v.x,v.y,v.z-.45),(.38,.38,.48),m or (BULB,PKE,CYE,BULB,ME)[i%5])
def stall(c,rz,name,m1,m2,goods=0,w=12):
    with at(c,rz):
        box((0,0,1.9),(w,3.4,3.8),WD,.2); box((0,-.1,3.95),(w+.8,4.2,.4),CRM,.12)
        for k in range(int(w//1.5)): box((-w/2+.75+k*1.5,-1.8,2),(1.1,.2,3),(m1,CRM)[k%2],.06)
        for x in (-w/2,w/2): box((x,1.2,5.5),(.5,.5,11),CRUST,.1); box((x,-1.6,5),(.4,.4,10),CRUST,.1)
        n=8
        for k in range(n): box((-w/2+w*(k+.5)/n,-1,10.3),(w/n,6.4,.35),(m1,m2)[k%2],.08,(.3,0,0)); ball((-w/2+w*(k+.5)/n,-4.05,9.25),(w/n/2,.2,.7),(m1,m2)[k%2])
        box((0,-1.6,12.9),(w*.92,.7,2.6),NAVY,.3); text(name,(0,-2.05,12.9),1.5,LWS); point((0,-.5,8.2),500)
        for k in range(5):
            x=-w/2+1.4+k*(w-2.8)/4
            if goods==0: ball((x,-.4,4.9),(.75,.75,.6),(TOAST,ORG)[k%2]); cone((x,-.4,4.1),.7,1,CRM,r2=.9)
            else: ball((x,-.4,4.5),(.8,.9,.7),SH[k]); cyl((x,-.5,4.4),1.05,.12,SH[k])
        with at((0,1.4,0)): crew((0,0,.4),0,(2.6,.4))
def fin3(c,r,m,n=3,s=3,a0=pi/2):
    for k in range(n): a=a0+2*pi*k/n; plate([(0,0),(s,-s*.9),(s*1.05,-s*1.5),(0,-s*.6)],.5,m,(c[0]+r*math.cos(a),c[1]+r*math.sin(a),c[2]),(0,0,a))
def rock(c,s,m=ROCK,sd=0,sub=3):
    def f(bm):
        bmesh.ops.create_icosphere(bm,subdivisions=sub,radius=1); q=random.Random(sd); ks=[(Vector((q.gauss(0,1),q.gauss(0,1),q.gauss(0,1))).normalized(),q.uniform(.7,.98)) for _ in range(16)]
        for v in bm.verts:
            for d,h in ks:
                t=v.co.dot(d)
                if t>h: v.co-=d*(t-h)
    return add(mesh(('rock',sd,sub),f,m,False),c,(0,0,sd),s)
def beam(c,r0,r1,h,m,rot=(0,0,0)): return lathe([(r0,0),(r1,h)],m,c,rot,n=32)
def key(e,col,rot,ang=2):
    d=bpy.data.lights.new('sun','SUN'); d.energy=e; d.color=col; d.angle=math.radians(ang); o=bpy.data.objects.new('sun',d); COL.objects.link(o); o.rotation_euler=Euler([math.radians(a) for a in rot])
def paint(fog,f0,f1,fmax):
    for m in bpy.data.materials:
        if not m.use_nodes: continue
        t=m.node_tree; N=t.nodes; L=t.links; b=N.get('Principled BSDF'); out=N['Material Output']
        def mr(src,a,z,lo=0,hi=1):
            n=N.new('ShaderNodeMapRange'); n.inputs[1].default_value=lo; n.inputs[2].default_value=hi; n.inputs[3].default_value=a; n.inputs[4].default_value=z; L.new(src,n.inputs[0]); return n.outputs[0]
        if b.inputs['Emission Strength'].default_value==0:
            g=N.new('ShaderNodeNewGeometry'); no=N.new('ShaderNodeTexNoise'); no.inputs['Scale'].default_value=.45; no.inputs['Detail'].default_value=4; L.new(g.outputs['Position'],no.inputs['Vector'])
            ao=N.new('ShaderNodeAmbientOcclusion'); ao.samples=6; ao.inputs['Distance'].default_value=2.2
            x=N.new('ShaderNodeMath'); x.operation='MULTIPLY'; L.new(mr(no.outputs[0],.8,1.18,.3,.7),x.inputs[0]); L.new(mr(ao.outputs['AO'],.5,1.05,.15,.9),x.inputs[1])
            h=N.new('ShaderNodeHueSaturation'); h.inputs['Color'].default_value=b.inputs['Base Color'].default_value; h.inputs['Saturation'].default_value=1.12; L.new(x.outputs[0],h.inputs['Value']); L.new(h.outputs[0],b.inputs['Base Color'])
        s=out.inputs[0].links[0].from_socket; cd=N.new('ShaderNodeCameraData'); lp=N.new('ShaderNodeLightPath'); q=N.new('ShaderNodeMath'); q.operation='MULTIPLY'; L.new(mr(cd.outputs['View Distance'],0,fmax,f0,f1),q.inputs[0]); L.new(lp.outputs['Is Camera Ray'],q.inputs[1])
        if m.name.startswith(('glass','fl','beam')): continue
        e=N.new('ShaderNodeEmission'); e.inputs[0].default_value=lin(fog); mx=N.new('ShaderNodeMixShader'); L.new(q.outputs[0],mx.inputs[0]); L.new(s,mx.inputs[1]); L.new(e.outputs[0],mx.inputs[2]); L.new(mx.outputs[0],out.inputs[0])
def finish3(name,cam,to,lens,sky,ws=.6,exp=0,fog=('8899CC',80,320,.6)):
    out,k=sys.argv[sys.argv.index('--')+1],float(sys.argv[sys.argv.index('--')+2]); paint(*fog)
    w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; T=w.node_tree; bg=T.nodes['Background']; bg.inputs[1].default_value=ws
    g=T.nodes.new('ShaderNodeTexCoord'); sp=T.nodes.new('ShaderNodeSeparateXYZ'); rp=T.nodes.new('ShaderNodeValToRGB'); T.links.new(g.outputs['Generated'],sp.inputs[0]); T.links.new(sp.outputs[2],rp.inputs[0]); T.links.new(rp.outputs[0],bg.inputs[0])
    while len(rp.color_ramp.elements)<len(sky): rp.color_ramp.elements.new(.5)
    for e,(p,h) in zip(rp.color_ramp.elements,sky): e.position=p; e.color=lin(h)
    c=bpy.data.objects.new('cam',bpy.data.cameras.new('cam')); COL.objects.link(c); c.location=cam; c.rotation_euler=(Vector(to)-Vector(cam)).to_track_quat('-Z','Y').to_euler(); c.data.lens=lens; c.data.clip_end=2000; sc.camera=c
    r=sc.render; r.resolution_x=int(1536*k); r.resolution_y=int(1024*k); print('OBJ',len(bpy.data.objects),flush=True)
    # ink guides: object ids, surface directions and distance
    r.engine='BLENDER_WORKBENCH'; sc.view_settings.view_transform='Standard'; sc.display.render_aa='OFF'; sh=sc.display.shading; r.resolution_percentage=200
    see=('glass','fl','holo','beam'); hid=[o for o in sc.objects if o.type in('MESH','CURVE','FONT') and o.data.materials and o.data.materials[0].name.startswith(see)]
    soft=[o for o in sc.objects if o.type=='MESH' and o.data.materials and o.data.materials[0].name.startswith(('smoke','cloud'))]
    for o in hid: o.hide_render=True
    q=random.Random(3)
    for o in sc.objects: o.color=(q.random(),q.random(),q.random(),1)
    for o in soft: o.color=(.5,.5,.5,1)
    def shot(s): r.filepath=os.path.join(out,name+s); bpy.ops.render.render(write_still=True)
    sh.color_type='OBJECT'; sh.light='FLAT'; shot('_id.png')
    for o in sc.objects:
        d=min((o.matrix_world@Vector(v)-Vector(cam)).length for v in o.bound_box) if o.type!='LIGHT' else 0; o.color=(min(d/300,1),)*3+(1,)
    sc.view_settings.view_transform='Raw'; shot('_z.png')
    sh.light='MATCAP'; sh.studio_light='check_normal+y.exr'; sh.color_type='SINGLE'; sh.single_color=(1,1,1); shot('_n.png')
    for o in hid: o.hide_render=False
    r.resolution_percentage=100; r.engine='CYCLES'; pr=bpy.context.preferences.addons['cycles'].preferences; pr.compute_device_type='OPTIX'; pr.get_devices()
    for d in pr.devices: d.use=d.type=='OPTIX'
    y=sc.cycles; y.device='GPU'; y.samples=128 if k>=1 else 20; y.use_adaptive_sampling=True; y.use_denoising=True; y.transparent_max_bounces=32; y.max_bounces=5; y.sample_clamp_indirect=4
    sc.view_settings.view_transform='Khronos PBR Neutral'; sc.view_settings.exposure=exp; shot('.png')
    if k>=1: bpy.ops.wm.save_as_mainfile(filepath=os.path.join(out,name+'.blend'),compress=True)

def put(pos,rz,n,f,cnt,st,sz=10,sh=25,m=CH,m2=GR,**k):
    z=pos[2]
    with at(pos,rz): pad(n,sz,m,{0:ME,1:AM,2:RE,3:CYE}[st],m2)
    with at((pos[0],pos[1],z+1.2),rz): f(**k)
    sign((pos[0],pos[1]-2,z+sh),cnt,st)
def stars(n,seed=1):
    q=random.Random(seed); sm=mat('star','FFF3CF',1,0,8)
    for _ in range(n): a=q.uniform(.25,pi-.25); z=q.uniform(60,420); s=q.uniform(.5,1.5); ball((520*math.cos(a),520*math.sin(a),z),(s,s,s),sm)
def tree(c,s=1,m=GRS,trunk=CRUST,lan=True):
    with at(c,sc_=s):
        horn([(0,0,0),(1,0,6),(-1,0,12),(0,0,18)],2.2,1,trunk); [horn([(0,0,9+k),(3*math.cos(k*2.1),3*math.sin(k*2.1),13+k),(8*math.cos(k*2.1),8*math.sin(k*2.1),16+k)],.9,.4,trunk) for k in range(4)]
        for k in range(16): a=k*2.4; r=2.4*math.sqrt(k); ball((r*math.cos(a),r*math.sin(a),20-r*.28+(k%3)),(4.2,4.2,3.4),m)
        if lan:
            for k in range(10): a=k*2.4+.5; r=4+(k%4)*1.8; z=12+(k%3)*1.6; cyl((r*math.cos(a),r*math.sin(a),z+2),.06,4,BLK,b=0); ball((r*math.cos(a),r*math.sin(a),z),(.9,.9,1.1),(BULB,PKE,AM,CYE)[k%4])
def isle(c,r,h,top=GRS,sd=1):
    with at(c):
        q=random.Random(sd); lathe([(0,.0),(r*.96,0),(r,-1.2),(r*.93,-2.4)],top,n=24); lathe([(r*.95,-1.6),(r*.8,-h*.3),(r*.5,-h*.62),(r*.2,-h*.9),(0,-h)],DIRT,n=11,a=10)
        for k in range(9): a=k*.7+q.random(); d=r*.8; rock((d*math.cos(a),d*math.sin(a),-h*q.uniform(.15,.4)),(r*.22,r*.22,h*.28),ROCK,k%4,2)
        for k in range(int(r)): a=q.uniform(0,6.28); l=q.uniform(1.4,4); ball((r*.97*math.cos(a),r*.97*math.sin(a),-l*.6),(1.1,1.1,l),top)

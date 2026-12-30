"""Neutral comparison pages. Executed by cycles_bake.py."""
import json
import math

settings = json.loads((folder/"look.json").read_text())
base = Path(settings["base"])
names = settings["names"]
glows = {"warm": (1,.62,.22), "cyan": (.2,.75,1), "red": (1,.12,.1), "pink": (1,.25,.6),
         "violet": (.45,.25,1), "yellow": (1,.7,.1), "mint": (.15,1,.6)}
scene.world = bpy.data.worlds.new("Sky")
scene.world.use_nodes = True
scene.world.node_tree.nodes["Background"].inputs[0].default_value = (.72,.75,.8,1)
sun = bpy.data.objects.new("Key", bpy.data.lights.new("Key", "SUN"))
sun.data.energy, sun.data.angle = 2.3, .23
sun.rotation_euler = (.65,-.55,-.32)
scene.collection.objects.link(sun)
cam = bpy.data.objects.new("Camera", bpy.data.cameras.new("Camera"))
scene.collection.objects.link(cam)
scene.camera = cam
cam.data.type = "ORTHO"
cam.location = Vector((.47,-1,.49)).normalized()*120
cam.rotation_euler = (-cam.location).to_track_quat("-Z","Y").to_euler()
rotation = cam.rotation_euler.to_matrix()
scene.cycles.samples = 5
scene.cycles.use_denoising = True
scene.render.resolution_percentage = 100
scene.view_settings.view_transform = "AgX"


def surface(slot, sheet):
    key = sheet if slot=="Body" else slot
    if key in bpy.data.materials:
        return bpy.data.materials[key]
    m,nodes,link = material(key)
    bs = nodes["Principled BSDF"]
    if slot.startswith("Glow_"):
        colour = glows.get(slot[5:], (.35,.72,1))
        bs.inputs["Emission Color"].default_value = (*colour,1)
        bs.inputs["Emission Strength"].default_value = 2
    elif slot == "Glass":
        bs.inputs["Alpha"].default_value = .22
    elif slot == "Person":
        bs.inputs["Base Color"].default_value = (.042,.05,.057,1)
    else:
        for suffix, port in (("color","Base Color"),("rough","Roughness"),("metal","Metallic"),("normal","Normal")):
            path = base/"baked/textures"/f"{sheet}_{suffix}.png"
            if sheet == "Palette":
                if suffix == "normal":
                    continue
                path = folder/("Palette"+("" if suffix=="color" else suffix.title())+".png")
            tex = nodes.new("ShaderNodeTexImage")
            tex.image = bpy.data.images.load(str(path), check_existing=True)
            if suffix != "color":
                tex.image.colorspace_settings.name = "Non-Color"
            socket = tex.outputs[0]
            if suffix == "normal":
                normal = nodes.new("ShaderNodeNormalMap")
                link(socket,normal.inputs["Color"])
                socket = normal.outputs[0]
            link(socket,bs.inputs[port])
    return m


def person(anchor, scale):
    # The crown and soles are 5.2 studs apart.
    for x,z,w,h,tilt in [(0,4.77,.37,.43,0),(0,3.28,.58,1.08,0),(0,2.36,.48,.48,0),
                         *[(side*.68,3,.16,1,.14*side) for side in (-1,1)],
                         *[(side*.30,1.14,.22,1.15,.064*side) for side in (-1,1)],
                         *[(side*.38,.12,.24,.12,0) for side in (-1,1)]]:
        bpy.ops.mesh.primitive_uv_sphere_add(segments=12, ring_count=8, location=anchor+Vector((x,0,z))*scale)
        ob = bpy.context.object
        ob.scale = Vector((w,w*.79,h))*scale
        ob.rotation_euler.y = -tilt
        ob.data.materials.append(surface("Person",""))


def panel(name, index, after):
    root = base/"baked/models" if after else base/"models"
    meta = json.loads((root/f"{name}.json").read_text())
    with np.load(root/f"{name}.npz") as src:
        blob = dict(src)
    parts = {}
    for slot,q in blob.items():
        p = q[:,:3]+meta["parts"][slot]["centre"]
        parts[slot] = p[:,[0,2,1]]*[1,-1,1]
    allp = np.concatenate(list(parts.values()))
    plane = allp @ np.array(rotation)
    lo,hi = plane.min(0),plane.max(0)
    foot = (np.array([*np.mean(allp,0)[:2],allp[:,2].min()]) @ np.array(rotation))[1]
    minimum,maximum = min(lo[1],foot),max(hi[1],foot+4.73)
    scale = min(11.1/(hi[0]-lo[0]+2.55),7.25/(maximum-minimum))
    centre = Vector((6 if after else -6,index*8,0))
    origin = rotation @ (centre-Vector(((lo[0]+hi[0]+2.55)*.5,(minimum+maximum)*.5,0))*scale)
    anchor = origin + rotation @ Vector((hi[0]+1.38,foot,0))*scale
    person(anchor, scale)
    for slot,q in blob.items():
        normals = q[:,[3,5,4]]*[1,-1,1]
        uv = q[:,6:8].copy()
        uv[:,1] = 1-uv[:,1]
        mat = surface(slot,meta.get("sheet","Palette"))
        ob = mesh(name,parts[slot]*scale,np.arange(len(q)).reshape(-1,3),normals,uv,mat)
        ob.location = origin


for first in range(0,len(names),5):
    page = names[first:first+5]
    for row,name in enumerate(page):
        for side in (False,True):
            panel(name,(len(page)-1)/2-row,side)
    cam.data.ortho_scale = max(24,len(page)*8)
    scene.render.resolution_x = 2400 if len(page)==1 else 1800
    scene.render.resolution_y = scene.render.resolution_x*len(page)//3
    scene.render.filepath = str(folder/f"page{first}.png")
    bpy.ops.render.render(write_still=True)
    for obj in list(scene.objects):
        if obj.type == "MESH":
            bpy.data.meshes.remove(obj.data)
    for img in list(bpy.data.images):
        if img.source == "FILE":
            bpy.data.images.remove(img)
    for mat in list(bpy.data.materials):
        bpy.data.materials.remove(mat)

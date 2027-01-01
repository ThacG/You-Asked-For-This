"""Pictures of the finished hall from eye height, put together from the same layout, models and tiled pictures as in Studio.
Usage: blender -b -P view.py -- <offices folder> <out folder> [samples] <camera>...   cameras are in CAMS"""
import json
import math
import os
import pathlib
import sys

sys.dont_write_bytecode = True
HERE = pathlib.Path(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, str(HERE))
import bpy
import numpy as np
from mathutils import Matrix, Vector
import layout as L

base, out, *rest = sys.argv[sys.argv.index("--")+1:]
base, out = pathlib.Path(base), pathlib.Path(out)
samples = int(rest.pop(0)) if rest and rest[0].isdigit() else 48
ITEMS = HERE.parents[2]/"assets/.local/Items"
# eye, point looked at, field of view across the picture. Roblox coordinates.
CAMS = {
    "concept": ((0, 13.2, 17), (0, 11.4, -60), 78), "arrive": ((0, 9, 17), (0, 6, -20), 86), "walk": ((26.5, 21.5, -8), (24, 18.5, -60), 84), "office": ((-15, 7.6, -29), (-46, 5, -29), 84),
    "upper": ((22, 23, -55), (55, 20, -55), 84), "inside": ((-30, 8.5, -36), (-46, 5.4, -25), 88), "stairs": ((3, 7, -92), (-12, 8, -130), 84), "lift": ((8, 7, 4), (30, 8, -14), 84), "back": ((0, 8, -112), (0, 9, 10), 84),
    "window": ((-33, 7, -29), (-60, 8.6, -34), 70), "end": ((1.5, 7, -108), (0, 7.2, -133), 70), "endroom": ((-9, 8, -137), (4, 5, -159), 88), "endclose": ((3.4, 5.6, -122), (0, 5.6, -133), 70), "top": ((0, 150, -52), (0, 0, -52.01), 62), "phone": ((-4, 8.5, -20), (-22, 6, -34), 84)}
turn = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))          # Roblox to Blender
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
made, mats = {}, {}
GLOW = {"warm": ("FFD79A", 9), "yellow": ("FFE08A", 16), "mint": ("65F5BE", 3)}


def lin(h):
    c = [int(h[i:i+2], 16)/255 for i in (0, 2, 4)]
    return [(v/12.92 if v < .04045 else ((v+.055)/1.055)**2.4) for v in c]+[1]


AMBIENT = [v/255*.44 for v in L.AMBIENT]


def material(key, picture=None, glow=None, tile=None):
    if key in mats:
        return mats[key]
    m = bpy.data.materials.new(key)
    m.use_nodes = True
    n, link = m.node_tree.nodes, m.node_tree.links.new
    b = n["Principled BSDF"]
    b.inputs["Roughness"].default_value = .62
    b.inputs["Specular IOR Level"].default_value = .3
    if glow:
        b.inputs["Base Color"].default_value = lin(glow[0])
        b.inputs["Emission Color"].default_value = lin(glow[0])
        b.inputs["Emission Strength"].default_value = glow[1]
    else:
        t = n.new("ShaderNodeTexImage")
        t.image = bpy.data.images.load(str(picture), check_existing=True)
        link(t.outputs[0], b.inputs[0])
        mul = n.new("ShaderNodeVectorMath")                       # Lighting.Ambient reaches every surface, also inside a closed box
        mul.operation = "MULTIPLY"
        mul.inputs[1].default_value = AMBIENT
        link(t.outputs[0], mul.inputs[0]), link(mul.outputs[0], b.inputs["Emission Color"])
        b.inputs["Emission Strength"].default_value = 1
        if tile:                                                # blocks take their coordinates from where they are
            geo, mix = n.new("ShaderNodeNewGeometry"), n.new("ShaderNodeMapping")
            t.projection, t.projection_blend = "BOX", 0
            mix.inputs["Scale"].default_value = (1/tile,)*3
            link(geo.outputs["Position"], mix.inputs[0]), link(mix.outputs[0], t.inputs[0])
    mats[key] = m
    return m


def mesh(folder, name, tiles):
    """[(mesh, material)] for a model, around its own origin, in Roblox axes."""
    key = (str(folder), name, *sorted(tiles.items()))
    if key in made:
        return made[key]
    path = folder/"baked/models"/f"{name}.json"
    if not path.exists():
        path = folder/"models"/f"{name}.json"
    meta, blob, res = json.loads(path.read_text()), np.load(path.with_suffix(".npz")), []
    for slot, a in blob.items():
        me = bpy.data.meshes.new(f"{name}_{slot}")
        p = a[:, :3]+np.array(meta["parts"][slot]["centre"])
        me.from_pydata(p.tolist(), [], np.arange(len(p)).reshape(-1, 3).tolist())
        uv = a[:, 6:8].copy()
        uv[:, 1] = 1-uv[:, 1]
        me.uv_layers.new().data.foreach_set("uv", uv.astype("f").ravel())
        me.normals_split_custom_set([tuple(v) for v in a[:, 3:6]])
        if slot.startswith("Glow_"):
            m = material(slot, glow=GLOW.get(slot[5:], ("FFD79A", 5)))
        elif slot.startswith("Tile_"):
            pic = tiles.get(slot[5:], {"felt": "OfficeFelt", "wall": "OfficeWallPlum", "floor": "OfficeFloorOak"}.get(slot[5:]))
            m = material(pic, base/"tiles"/f"{pic}.png")
        elif slot == "Glass":
            m = material("glass", glow=("CFEFFF", .1))
        else:
            sheet = meta.get("sheet")
            m = material(sheet or "palette", folder/"baked/textures"/f"{sheet}_color.png" if sheet else HERE.parents[2]/"assets/.local/BossDesk/textures/Palette.png")
        me.materials.append(m)
        res.append(me)
    made[key] = res
    return res


def place(folder, name, at, yaw, scale=1, tiles=None, lift=False):
    for me in mesh(folder, name, tiles or {}):
        o = bpy.data.objects.new(me.name, me)
        o.matrix_world = turn @ Matrix.Translation(at) @ Matrix.Rotation(math.radians(yaw), 4, "Y") @ Matrix.Scale(scale, 4)
        scene.collection.objects.link(o)


def block(size, at, m, rot=0, tilt=0):
    me = bpy.data.meshes.new("block")
    x, y, z = (v/2 for v in size)
    c = [(sx*x, sy*y, sz*z) for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)]
    me.from_pydata(c, [], [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)])
    me.materials.append(m)
    o = bpy.data.objects.new("block", me)
    o.matrix_world = turn @ Matrix.Translation(at) @ Matrix.Rotation(math.radians(rot), 4, "Y") @ Matrix.Rotation(math.radians(tilt), 4, "Z")
    scene.collection.objects.link(o)


def person(x, y, z, yaw, tone):
    c = [material(f"p{t}", glow=(t, 0)) for t in (tone, "2E3350", "F2C79A")]
    for (w, h, d), (dx, dy), m in (((2, 2, 1), (0, 3), c[0]), ((.95, 2, 1), (-.5, 1), c[1]), ((.95, 2, 1), (.5, 1), c[1]), ((1, 2, 1), (-1.5, 3), c[2]), ((1, 2, 1), (1.5, 3), c[2]), ((1.2, 1.2, 1.2), (0, 4.6), c[2])):
        a, b = L.turned(dx, 0, yaw)
        block((w, h, d), (x+a, y+dy, z+b), m, yaw)


LOOKS = {"planks": ("OfficePlanks", 16), "wood": ("OfficeWood", 24), "cover": ("OfficeCover", 10)}
for s in L.SOLID:
    if s["look"]:
        pic, tile = LOOKS[s["look"]]
        block(s["size"], s["at"], material("block"+pic, base/"tiles"/f"{pic}.png", tile=tile))
VACANT = {"Office5"}
for p in L.P:
    g = L.ANCHORS.get(p["group"], {})
    place(base, p["m"], p["at"], p["yaw"], p["scale"], {k: v for k, v in (("wall", g.get("wall")), ("floor", g.get("paint"))) if v})
place(base, "VacantNote", (45.7, 8.4, L.FIRST-13), -90)
# finds on the stands: every office shows another number of them
names = sorted(f.stem for f in (ITEMS/"baked/models").glob("*.json"))
for n in range(1, 17):
    if f"Office{n}" in VACANT:
        continue
    shown = (24, 14, 20, 6, 0, 18, 9, 24, 16, 24, 11, 20, 24, 8, 24, 12)[n-1]
    for i, (x, y, z, yaw) in enumerate(L.ANCHORS[f"Office{n}"]["Stands"][:shown]):
        item = names[(n*37+i*29) % len(names)]
        e = json.loads((ITEMS/f"baked/models/{item}.json").read_text())
        k = min(1.35, 3/max(e["size"]))
        cx, cz = L.turned(e["centre"][0]*k, e["centre"][2]*k, yaw)
        place(ITEMS, item, (x-cx, y-(e["centre"][1]-e["size"][1]/2)*k, z-cz), yaw, k)
for x, y, z, a, t in ((-5, 0, -8, 150, "3E8A6A"), (6, 0, -14, 200, "D8402F"), (3, 0, -40, 10, "2B7A84"), (-7, 0, -62, 30, "6E49B4"), (4, 0, -80, 0, "3F5CC0"), (-26, 15, -36, 60, "3E8A6A"), (27, 15, -30, -60, "D8402F"), (-33, 0, -30, 120, "F3B038"), (38, 15, -57, 200, "F3B038")):
    person(x, y+.15, z, a, t)
for q in L.LIGHTS:
    d = bpy.data.lights.new(q["name"], "SPOT" if q.get("spot") else "POINT")
    d.color, d.energy, d.shadow_soft_size = [v/255 for v in lin("%02X%02X%02X" % tuple(q["colour"]))[:3]], q["bright"]*q["range"]**2*2.7, 1.2
    d.color = lin("%02X%02X%02X" % tuple(q["colour"]))[:3]
    if q.get("spot"):
        d.spot_size, d.spot_blend = math.radians(q["spot"]), .6
    o = bpy.data.objects.new(q["name"], d)
    o.location = turn @ Vector(q["at"])
    scene.collection.objects.link(o)
world = bpy.data.worlds.new("w")
world.use_nodes = True
world.node_tree.nodes["Background"].inputs[0].default_value = lin("8A6CC8")
world.node_tree.nodes["Background"].inputs[1].default_value = 0
scene.world = world
scene.render.engine = "CYCLES"
prefs = bpy.context.preferences.addons["cycles"].preferences
if any(d.type == "OPTIX" for d in prefs.get_devices_for_type("OPTIX")):
    prefs.compute_device_type = "OPTIX"
    for d in prefs.devices:
        d.use = d.type == "OPTIX"
    scene.cycles.device = "GPU"
scene.cycles.samples, scene.cycles.use_denoising, scene.cycles.max_bounces = samples, True, 4
scene.view_settings.view_transform = "AgX" if False else "Standard"
scene.render.resolution_x, scene.render.resolution_y = 1280, 720
scene.render.image_settings.file_format, scene.render.image_settings.quality = "JPEG", 92
cam = bpy.data.objects.new("c", bpy.data.cameras.new("c"))
scene.collection.objects.link(cam)
scene.camera = cam
out.mkdir(parents=True, exist_ok=True)
for name in rest:
    eye, look, field = CAMS[name]
    if name == "top":                                       # without the ceiling
        cam.data.clip_start = 109
    else:
        cam.data.clip_start = .1
    cam.data.clip_end, cam.data.angle = 1000, math.radians(field)
    e, t = turn @ Vector(eye), turn @ Vector(look)
    cam.location, cam.rotation_euler = e, (t-e).to_track_quat("-Z", "Y").to_euler()
    scene.render.filepath = str(out/f"{name}.jpg")
    bpy.ops.render.render(write_still=True)
    print("VIEW", name, flush=True)

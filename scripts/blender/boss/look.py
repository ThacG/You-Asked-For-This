"""Pictures of the boss, put together from his pieces in any pose. Blender: look.py -- <out.png> <size of one> <samples> <Pose:turn[:zoom[:height]]>...
turn 0 is from the front, 90 shows his left side. zoom 2 shows half as much around that height. --flat: before baking. Used by go.py look."""
import json
import math
import pathlib
import sys

import bpy
import numpy as np
from mathutils import Euler, Matrix, Vector

sys.dont_write_bytecode = True
HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import joints as J

LOCAL = HERE.parents[2]/"assets/.local"
BASE = LOCAL/"CapsuleRun/Boss"
out, size, samples, *shots = sys.argv[sys.argv.index("--")+1:]
size, samples, flat = int(size), int(samples), "--flat" in shots
shots = [s for s in shots if s != "--flat"]
turn = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))        # Roblox to Blender
scene = bpy.context.scene
for o in list(scene.objects):
    bpy.data.objects.remove(o)
mats = {}


def material(png):
    if png not in mats:
        m = mats[png] = bpy.data.materials.new("m")
        m.use_nodes = True
        b, t = m.node_tree.nodes["Principled BSDF"], m.node_tree.nodes.new("ShaderNodeTexImage")
        t.image = bpy.data.images.load(str(png))
        m.node_tree.links.new(t.outputs[0], b.inputs["Base Color"])
        b.inputs["Roughness"].default_value = .6
    return mats[png]


def load(piece):
    f = BASE/"baked/models"/f"Boss{piece}.json"
    if flat or not f.exists():
        f = BASE/"models"/f"Boss{piece}.json"
    head, blob, res = json.loads(f.read_text()), np.load(f.with_suffix(".npz")), []
    for slot, part in head["parts"].items():
        a = blob[slot]
        me = bpy.data.meshes.new(piece)
        p = a[:, :3]+np.array(part["centre"], "f")
        me.from_pydata(p.tolist(), [], np.arange(len(p)).reshape(-1, 3).tolist())
        me.uv_layers.new().data.foreach_set("uv", np.column_stack([a[:, 6], 1-a[:, 7]]).astype("f").ravel())
        me.normals_split_custom_set(a[:, 3:6].tolist())
        me.materials.append(material(BASE/"baked/textures"/f"{head['sheet']}_color.png" if head.get("sheet") else LOCAL/"BossDesk/textures/Palette.png"))
        res.append(me)
    return res


def frames(pose):
    """CFrame of every piece: parent * place * turn, and back again, because the pieces are saved in their place."""
    world, res = {}, {}
    for name, (parent, at) in J.JOINTS.items():
        r = [math.radians(v) for v in J.POSES[pose].get(name, (0, 0, 0))]
        r = Matrix.Rotation(r[0], 4, "X") @ Matrix.Rotation(r[1], 4, "Y") @ Matrix.Rotation(r[2], 4, "Z")
        up = Vector(J.JOINTS[parent][1]) if parent else Vector()
        world[name] = (world[parent] if parent else Matrix()) @ Matrix.Translation(Vector(at)-up) @ r
        res[name] = world[name] @ Matrix.Translation(-Vector(at))
    return res


meshes = {k: load(k) for k in J.JOINTS}
cols = min(len(shots), 3 if len(shots) in (3, 5, 6, 9) else 4)
lines = math.ceil(len(shots)/cols)
W = 10.8
for i, s in enumerate(shots):
    pose, spin, zoom, high = (s.split(":")+["", "", ""])[:4]
    place = Matrix.Translation(((i % cols)*W, 0, -(i//cols)*W)) @ Matrix.Scale(float(zoom or 1), 4) @ Matrix.Translation((0, 0, -float(high or 4.6))) @ Matrix.Rotation(math.radians(-float(spin or 0)), 4, "Z") @ turn
    for name, m in frames(pose).items():
        for me in meshes[name]:
            o = bpy.data.objects.new(name, me)
            o.matrix_world = place @ m
            scene.collection.objects.link(o)
for rot, power, soft in (((52, 0, -38), 2.6, .25), ((66, 0, 55), .9, .6), ((-60, 0, 150), 1.2, .4)):
    d = bpy.data.lights.new("l", "SUN")
    d.energy, d.angle = power, soft
    o = bpy.data.objects.new("l", d)
    o.rotation_euler = Euler([math.radians(v) for v in rot])
    scene.collection.objects.link(o)
w = scene.world = bpy.data.worlds.new("w")
w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value, w.node_tree.nodes["Background"].inputs[1].default_value = (.62, .61, .65, 1), .8
cam = bpy.data.objects.new("c", bpy.data.cameras.new("c"))
cam.data.type, cam.data.ortho_scale = "ORTHO", W*max(cols, lines)
cam.location, cam.rotation_euler = ((cols-1)*W/2, -60, -(lines-1)*W/2+6.3), Euler((math.radians(84), 0, 0))
scene.collection.objects.link(cam)
scene.camera = cam
scene.render.engine = "CYCLES"
scene.cycles.samples, scene.cycles.use_denoising, scene.cycles.max_bounces = samples, True, 3
pref = bpy.context.preferences.addons["cycles"].preferences
try:
    pref.compute_device_type = "OPTIX"
    pref.get_devices()
    for d in pref.devices:
        d.use = d.type == "OPTIX"
    scene.cycles.device = "GPU"
except TypeError:
    pass
scene.view_settings.view_transform = "Standard"
scene.render.resolution_x, scene.render.resolution_y = size*cols, size*lines
scene.render.filepath = out
bpy.ops.render.render(write_still=True)

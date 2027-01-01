"""The whole course as the game puts it together, from the measures in Course.luau, to compare with the picture and to see whether everything fits.

    blender -b --factory-startup -P course.py -- <out folder> [samples] <camera>...     All, Film (how the game opens), Walk1 to Walk6 (over the shoulder), Front1 to Front4, Left, Right, Boss, Desk, Capsule, Inside, Toy1 to Toy3, or the number of a room, 1 to 6"""
import json
import math
import pathlib
import re
import sys

import bpy
import numpy as np
from mathutils import Matrix, Vector

ROOT = pathlib.Path(__file__).resolve().parents[3]
SET = ROOT/"assets/.local/CapsuleRun/Tutorial/baked"
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from table import WHOLE  # noqa: E402

out, *args = sys.argv[sys.argv.index("--")+1:]
out = pathlib.Path(out).resolve().as_posix()
samples = int(args.pop(0)) if args[0].isdigit() and int(args[0]) > 6 else 24
code = (ROOT/"src/tutorial/shared/Course.luau").read_text(encoding="utf-8")
num = r"(-?[\d.]+)"
rooms = [(n, float(l), f, w) for n, l, f, w in re.findall(r'id = "(\w+)", long = (\d+), floor = "(\w+)", wall = "(\w+)"', code)]
starts = [sum(r[1] for r in rooms[:i]) for i in range(len(rooms)+1)]
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
GLOW = {"warm": (1, .55, .14), "yellow": (1, .5, .1), "mint": (.1, .9, .5), "pale": (.45, 1, .85), "cyan": (.1, .8, 1), "violet": (.2, .07, .85)}
LAMPS = {"FrontDesk": 500, "WallLamp": 500, "MugStand": 400, "HangingLamp": 2500, "LunchCapsule": 1500, "HomePad": 400, "Lantern": 3500}


def material(key, colour=None, glow=None, sheet=None):
    if key in bpy.data.materials:
        return bpy.data.materials[key]
    m = bpy.data.materials.new(key)
    m.use_nodes = True
    t, b = m.node_tree, m.node_tree.nodes["Principled BSDF"]
    if glow:
        b.inputs["Base Color"].default_value, b.inputs["Emission Color"].default_value, b.inputs["Emission Strength"].default_value = (0, 0, 0, 1), (*glow, 1), 2
    elif sheet:
        i = t.nodes.new("ShaderNodeTexImage")
        i.image = bpy.data.images.load(str(SET/f"textures/{sheet}_color.png"), check_existing=True)
        t.links.new(i.outputs[0], b.inputs["Base Color"])
        b.inputs["Roughness"].default_value = .6
    else:
        c = [(int(colour[k:k+2], 16)/255)**2.2 for k in (0, 2, 4)]
        b.inputs["Base Color"].default_value, b.inputs["Roughness"].default_value = (*c, 1), .85
    return m


cache = {}


def mesh(name):
    if name not in cache:
        cache[name] = []
        for one in [name, *(f"{name}_{p}" for p in WHOLE.get(name, ()))]:
            head, z = json.loads((SET/f"models/{one}.json").read_text()), np.load(SET/f"models/{one}.npz")
            for s in z.files:
                p = (z[s][:, :3]+head["parts"][s]["centre"])[:, [0, 2, 1]]*[1, -1, 1]
                me = bpy.data.meshes.new(one+s)
                me.from_pydata(p.tolist(), [], np.arange(len(p)).reshape(-1, 3).tolist())
                me.uv_layers.new(name="UV").data.foreach_set("uv", np.stack([z[s][:, 6], 1-z[s][:, 7]], 1).astype("f").ravel())
                me.polygons.foreach_set("use_smooth", [True]*len(me.polygons))
                me.normals_split_custom_set((z[s][:, 3:6][:, [0, 2, 1]]*[1, -1, 1]).tolist())
                me.materials.append(material(s, glow=GLOW[s[5:]]) if s != "Body" else material(head["sheet"], sheet=head["sheet"]))
                cache[name].append((me, s, Vector(np.ptp(p, 0)/2+p.min(0))))
    return cache[name]


def put(name, x, y, z, turn=0, scale=1):
    for me, s, mid in mesh(name):
        o = bpy.data.objects.new(name, me)
        o.location, o.rotation_euler, o.scale = (x, -z, y), (0, 0, math.radians(turn)), (scale,)*3
        sc.collection.objects.link(o)
        if name in LAMPS and s in ("Glow_warm", "Glow_mint", "Glow_yellow"):
            l = bpy.data.lights.new(name, "POINT")
            l.energy, l.color, l.shadow_soft_size, l.use_shadow = LAMPS[name], GLOW[s[5:]], .6, name != "Lantern"
            q = bpy.data.objects.new(name, l)
            q.location = o.location+mid+Vector((0, -1.2 if name in ("FrontDesk", "WallLamp") else 0, -1.5 if name in ("Lantern", "HangingLamp") else .6))
            if name in ("Lantern", "HangingLamp", "MugStand"):
                o.visible_shadow = False
            sc.collection.objects.link(q)


def block(a, b, colour):
    bpy.ops.mesh.primitive_cube_add(size=1)
    o = bpy.context.object
    lo, hi = [min(p, q) for p, q in zip(a, b)], [max(p, q) for p, q in zip(a, b)]
    o.location = ((lo[0]+hi[0])/2, -(lo[2]+hi[2])/2, (lo[1]+hi[1])/2)
    o.scale = (hi[0]-lo[0], hi[2]-lo[2], hi[1]-lo[1])
    o.data.materials.append(material("c"+colour, colour))


for r, p, x, y, z, w, h, d, turn in re.findall(rf'thing\((\d), "(\w+)", {num}, {num}, {num}, {num}, {num}, {num}(?:, (?:true|false|nil)(?:, {num})?)?\)', code):
    put(p, starts[int(r)-1]+float(x), float(y), float(z), float(turn or 0), float(w)/20 if p == "PaintedRing" else 1)
for p, x, y, z in re.findall(rf'piece = "(\w+)", at = V\({num}, {num}, {num}\)', code):
    if p != "BossFigure":
        put(p, float(x), float(y), float(z))
for i in range(5):                                             # the same loop as in Course.luau
    a, b = ("DividerA", "DividerB") if i % 2 else ("DividerB", "DividerA")
    put(a, starts[i+1], 0, -11), put(b, starts[i+1], 0, 11, 180), put("DoorTop", starts[i+1], 9, 0)
put("WindUpDinosaur", starts[3]+26, 0, 10, 60), put("Mug", starts[2]+20, 3, 2)
if any(c.startswith("Toy") for c in args):                       # the toy with its mouth as wide open as it gets, and its key turned
    put("WindUpDinosaur", starts[3]+44, 0, 2, -50)
    bpy.context.view_layer.update()
    base = Matrix.Translation((starts[3]+44, -2, 0)) @ Matrix.Rotation(math.radians(-50), 4, "Z")
    for o in sc.objects:
        if o.type == "MESH" and (o.location-base.translation).length < .01 and "_" in o.data.name:
            at, axis, turn = ((0, -1, 4.5), "X", 20) if "_Jaw" in o.data.name else ((0, 1.3, 0), "Z", 65) if "_Key" in o.data.name else ((0, 0, 0), "X", 0)
            o.matrix_world = base @ Matrix.Translation(at) @ Matrix.Rotation(math.radians(turn), 4, axis) @ Matrix.Translation(-Vector(at))
CARD, half, long = "C79A66", 18, starts[-1]
for i, (_, l, floor, wall) in enumerate(rooms):
    a, b = starts[i], starts[i]+l
    block((a, -1, -half), (b, 0, half), floor), block((a, 0, -half-1), (b, 18, -half), wall)
    if i < 5:
        block((b-.5, 0, -half), (b+.5, 12, -4), CARD), block((b-.5, 0, 4), (b+.5, 12, half), CARD), block((b-.5, 9, -4), (b+.5, 12, 4), CARD)
        put("DoorFlap", b, 0, -4, 75), put("DoorFlap", b, 0, 4, 105)
    for x in (a+9,):                                              # somebody of five studs, to compare with
        block((x-1, 2, 8.5), (x+1, 4, 9.5), "3F6FC0"), block((x-1, 0, 8.5), (x+1, 2, 9.5), "2A3A5A"), block((x-.6, 4, 8.4), (x+.6, 5.2, 9.6), "F2C79A"), block((x-.7, 5, 8.3), (x+.7, 5.6, 9.7), "F2B632")
block((-1, 0, -half-1), (0, 12, half+1), CARD), block((long, 0, -half-1), (long+1, 12, half+1), CARD), block((0, 0, half), (long, 4, half+1), CARD), block((0, -9, half), (long, 0, half+1), CARD)
block((146-320, -13, -150), (146+320, -9, 150), "5A3B2A")
city = next((f for f in (ROOT/"assets/.local").glob("**/CityA*.png")), None)
if city:                                                          # the city behind the windows, as in Evening.luau
    m = bpy.data.materials.new("city")
    m.use_nodes = True
    t, b = m.node_tree, m.node_tree.nodes["Principled BSDF"]
    i = t.nodes.new("ShaderNodeTexImage")
    i.image = bpy.data.images.load(str(city))
    t.links.new(i.outputs[0], b.inputs["Emission Color"])
    b.inputs["Base Color"].default_value, b.inputs["Emission Strength"].default_value = (0, 0, 0, 1), 1
    for at, turn in (((146, 498, 70), 0), ((146+498, 0, 70), -90), ((146-498, 0, 70), 90)):
        bpy.ops.mesh.primitive_plane_add(size=1, location=at, rotation=(math.pi/2, 0, math.radians(turn)))
        bpy.context.object.scale = (1000, 440, 1)
        bpy.context.object.data.materials.append(m)
w = bpy.data.worlds.new("w")
sc.world, w.use_nodes = w, True
w.node_tree.nodes["Background"].inputs[0].default_value, w.node_tree.nodes["Background"].inputs[1].default_value = (.5, .38, .8, 1), .55
s = bpy.data.objects.new("s", bpy.data.lights.new("s", "SUN"))
s.data.energy, s.data.color, s.data.angle, s.rotation_euler = 2.0, (1, .8, .6), .2, (.75, 0, -.5)
sc.collection.objects.link(s)
cam = bpy.data.objects.new("c", bpy.data.cameras.new("c"))
sc.collection.objects.link(cam)
sc.camera, cam.data.clip_end = cam, 3000
sc.render.engine = "CYCLES"
sc.cycles.samples, sc.cycles.use_denoising, sc.cycles.max_bounces = samples, True, 3
prefs = bpy.context.preferences.addons["cycles"].preferences
if any(d.type == "OPTIX" for d in prefs.get_devices_for_type("OPTIX")):
    prefs.compute_device_type = "OPTIX"
    for d in prefs.devices:
        d.use = d.type == "OPTIX"
    sc.cycles.device = "GPU"
sc.view_settings.view_transform = "Standard"
sc.render.resolution_x, sc.render.resolution_y = 1500, 844
sc.render.image_settings.file_format, sc.render.image_settings.quality = "JPEG", 90
for c in args:
    if c == "All":
        at, to, lens = (146, -330, 150), (146, 0, 0), 38
    elif c == "Film":                                              # how the game opens, see BossController.Film
        at, to, lens = (172, -185, 73), (146, 0, 6), 14.5
    elif c.startswith("Walk"):                                    # over the shoulder of somebody in this room
        m = starts[int(c[4:])-1]+14
        at, to, lens = (m-11, -4, 9.5), (m+6, 1, 4.5), 14.5
    elif c in ("Front1", "Front2", "Front3", "Front4", "Left", "Right", "Boss"):        # the outside of the box, and the boss's first close view
        at, to, lens = {"Left": ((-62, -48, 22), (-2, 0, 3), 30), "Right": ((354, -48, 22), (294, 0, 3), 30), "Boss": ((20, -3.5, 29), (16, 21.5, 26), 14.5)}.get(c) or ((36+73*(int(c[-1])-1), -75, 6), (36+73*(int(c[-1])-1), 0, -1), 34)
    elif c == "Desk":
        at, to, lens = (150, -300, 120), (150, 0, 10), 24
    elif c in ("Capsule", "Inside"):
        at, to, lens = ((starts[5]+12, -24, 11), (starts[5]+40, 0, 6.5), 34) if c == "Capsule" else ((starts[5]+22, -1, 5), (starts[5]+44, 0, 5.5), 22)
    elif c.startswith("Toy"):                                     # Toy1 to Toy3, from three sides
        m = (starts[3]+44, -2, 3.8)
        at, to, lens = [(m[0]-9, -15, 6), (m[0]+5, -15, 8), (m[0]-13, 2, 7)][int(c[3:])-1], m, 40
    else:
        m = starts[int(c)-1]+rooms[int(c)-1][1]/2
        at, to, lens = (m, -62, 34), (m, 4, 5), 36
    cam.location, cam.data.lens = at, lens
    cam.rotation_euler = (Vector(to)-Vector(at)).to_track_quat("-Z", "Y").to_euler()
    sc.render.filepath = f"{out}/Course_{c}.jpg"
    bpy.ops.render.render(write_still=True)
    print("VIEW", sc.render.filepath, flush=True)

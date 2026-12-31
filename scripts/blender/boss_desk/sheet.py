"""Models on grey, each filling its own field and seen like on a concept sheet, to compare them with the picture they are built after.

    make.sh sheet <out name> <columns> <Name[:turn[:height]]>...        turn in degrees, 0 looks at the front, height is how far from above, 20 if left out
Shows the baked surfaces when the folder has them, otherwise the plain palette."""
import json
import math
import os
import sys

import bpy
import numpy as np
from mathutils import Vector, Matrix

base, out, cols, *names = sys.argv[sys.argv.index("--")+1:]
cols, W, H = int(cols), 7.2, 5.6
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
GLOW = {"warm": (1, .62, .22), "red": (1, .12, .1), "yellow": (1, .7, .1), "mint": (.15, 1, .6), "state": (.15, 1, .6), "torch": (1, .9, .6), "fire": (1, .3, .04), "cyan": (.2, .75, 1)}


def mat(slot, sheet):
    key = slot if slot != "Body" else sheet or "Palette"
    if key in bpy.data.materials:
        return bpy.data.materials[key]
    m = bpy.data.materials.new(key)
    m.use_nodes = m.use_backface_culling = True
    t, b = m.node_tree, m.node_tree.nodes["Principled BSDF"]
    if slot.startswith("Glow_"):
        c = GLOW.get(slot[5:], (.4, .8, 1))
        b.inputs["Base Color"].default_value, b.inputs["Emission Color"].default_value = (0, 0, 0, 1), (*c, 1)
        b.inputs["Emission Strength"].default_value = 1.25      # brighter turns mint into pale blue
    elif slot == "Glass":
        b.inputs["Base Color"].default_value, b.inputs["Alpha"].default_value, b.inputs["Roughness"].default_value = (.8, .95, 1, 1), .2, .05
        m.surface_render_method = "BLENDED"
    else:
        for suffix, port in (("color", "Base Color"), ("rough", "Roughness"), ("metal", "Metallic"), ("normal", "Normal")):
            path = f"{base}/baked/textures/{sheet}_{suffix}.png" if sheet else f"{base}/textures/{ {'Body': 'Palette', 'Wood': 'Wood', 'WoodDark': 'WoodDark', 'Cork': 'Cork', 'Desk': 'Desk'}[slot]}{'' if suffix == 'color' else suffix.title()}.png"
            if not os.path.exists(path):
                continue
            i = t.nodes.new("ShaderNodeTexImage")
            i.image = bpy.data.images.load(path, check_existing=True)
            socket = i.outputs[0]
            if suffix != "color":
                i.image.colorspace_settings.name = "Non-Color"
            if suffix == "normal":
                n = t.nodes.new("ShaderNodeNormalMap")
                t.links.new(socket, n.inputs["Color"])
                socket = n.outputs[0]
            t.links.new(socket, b.inputs[port])
    return m


cam = bpy.data.objects.new("c", bpy.data.cameras.new("c"))
sc.collection.objects.link(cam)
sc.camera, cam.data.type = cam, "ORTHO"
cam.location = Vector((0, -1, .36)).normalized()*200
cam.data.clip_end = 9000
cam.rotation_euler = (-cam.location).to_track_quat("-Z", "Y").to_euler()
R = cam.rotation_euler.to_matrix()
rows = math.ceil(len(names)/cols)
for i, full in enumerate(names):
    n, turn, height, *_ = full.split(":")+["", ""]
    ready = os.path.exists(f"{base}/baked/models/{n}.json")
    root = f"{base}/{'baked/' if ready else ''}models"
    e, z = json.load(open(f"{root}/{n}.json")), np.load(f"{root}/{n}.npz")
    a = math.radians(float(turn or 32))
    spin = np.array([[math.cos(a), -math.sin(a), 0], [math.sin(a), math.cos(a), 0], [0, 0, 1]])
    low = math.radians(float(height or 19.8)-19.8)      # the model tips instead of the camera
    tip = np.array([[1, 0, 0], [0, math.cos(low), -math.sin(low)], [0, math.sin(low), math.cos(low)]])
    ground = min(float((z[s][:, 1]+e["parts"][s]["centre"][1]).min()) for s in z.files)
    spin = tip @ spin
    parts = {}
    for s in z.files:
        p = z[s][:, :3]+e["parts"][s]["centre"]
        k = z[s][:, 3:6]
        parts[s] = (p[:, [0, 2, 1]]*[1, -1, 1] @ spin.T, k[:, [0, 2, 1]]*[1, -1, 1] @ spin.T)
    seen = np.concatenate([p for p, _ in parts.values()]) @ np.array(R)
    lo, hi = seen.min(0), seen.max(0)
    scale = min((W-.7)/(hi[0]-lo[0]), (H-.9)/(hi[1]-lo[1]))
    x, y = (i % cols-(cols-1)/2)*W, ((rows-1)/2-i//cols)*H
    shift = R @ Vector((x-(lo[0]+hi[0])/2*scale, y-H/2+.45-lo[1]*scale, -(lo[2]+hi[2])/2*scale-i*90))      # one behind the other, so that none stands in the shadow of its neighbour
    for s, (p, k) in parts.items():
        me = bpy.data.meshes.new(n+s)
        me.from_pydata((p*scale).tolist(), [], np.arange(len(p)).reshape(-1, 3).tolist())
        me.uv_layers.new(name="UV").data.foreach_set("uv", np.stack([z[s][:, 6], 1-z[s][:, 7]], 1).astype("f").ravel())
        me.polygons.foreach_set("use_smooth", [True]*len(me.polygons))
        me.normals_split_custom_set(k.tolist())
        me.materials.append(mat(s.split("@")[0], e["parts"][s].get("sheet") or e.get("sheet")))
        o = bpy.data.objects.new(n+s, me)
        o.location = shift
        sc.collection.objects.link(o)
    bpy.ops.mesh.primitive_plane_add(size=1, location=shift+Vector((tip @ [0, 0, max(ground, 0)*scale]).tolist()), rotation=(low, 0, 0))
    floor = bpy.context.object
    span = (hi-lo)[0]*scale
    floor.scale = (span*1.4, span*1.4, 1)
    g = bpy.data.materials.get("floor") or bpy.data.materials.new("floor")
    g.use_nodes = True
    g.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (.44, .45, .47, 1)
    floor.data.materials.append(g)
    floor.is_shadow_catcher, floor.visible_shadow = True, False
w = bpy.data.worlds.new("w")
sc.world, w.use_nodes = w, True
w.node_tree.nodes["Background"].inputs[0].default_value = (.66, .7, .8, 1)
w.node_tree.nodes["Background"].inputs[1].default_value = .62
for power, colour, turn in ((3.6, (1, .84, .62), (.85, 0, -.75)), (.7, (.66, .74, 1), (1.05, 0, 2.5))):
    s = bpy.data.objects.new("s", bpy.data.lights.new("s", "SUN"))
    s.data.energy, s.data.color, s.data.angle, s.rotation_euler = power, colour, .1, turn
    sc.collection.objects.link(s)
cam.data.ortho_scale = max(cols*W, rows*H) if cols*W >= rows*H else rows*H
sc.render.engine = "CYCLES"
sc.cycles.samples, sc.cycles.use_denoising, sc.cycles.max_bounces = 12, True, 4
prefs = bpy.context.preferences.addons["cycles"].preferences
if any(d.type == "OPTIX" for d in prefs.get_devices_for_type("OPTIX")):
    prefs.compute_device_type = "OPTIX"
    for d in prefs.devices:
        d.use = d.type == "OPTIX"
    sc.cycles.device = "GPU"
sc.render.film_transparent = True
sc.view_settings.view_transform = "Standard"
sc.view_settings.exposure = -.25
sc.render.resolution_x, sc.render.resolution_y = int(cols*W*56), int(rows*H*56)
sc.render.resolution_percentage = 100
sc.render.filepath = out
bpy.ops.render.render(write_still=True)

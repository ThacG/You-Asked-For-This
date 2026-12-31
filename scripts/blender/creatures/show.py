"""Whole characters on grey, from several sides, beside the concept picture they are built after.

    python show.py <out name> [--turns 28,-60,180] [--plain] <Name[:turn]>...
One row per character: the picture, then the model from each side. --plain shows the palette without the baked surfaces.
Writes shots/<out name>.jpg in the Creatures folder. Runs its own Blender in the background."""
import os
import json
import math
import pathlib
import subprocess
import sys

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
W, H = 5.6, 5.6                                                       # studs of paper for one view


def configure(whole):
    """A prop has one file with body and optional luminous surfaces."""
    place = os.environ.get("PROP_BOOK")
    if place:
        whole.LOCAL = whole.ROOT / "assets/.local/CapsuleRun" / place
        whole.BOOK = whole.ROOT / "assets/quality" / (place + ".json")
        whole.parts = lambda name: [(name, whole.np.eye(3), (0, 0, 0))]


def inside(jobfile):
    import bpy
    import numpy as np
    from mathutils import Vector
    import whole
    configure(whole)
    job = json.loads(pathlib.Path(jobfile).read_text())
    base = str(whole.LOCAL)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    GLOW = {"warm": (1, .62, .22), "red": (1, .29, .23), "yellow": (1, .82, .25), "mint": (.4, .96, .75), "violet": (.6, .36, 1), "cyan": (.5, .9, 1), "torch": (1, .9, .6)}

    def mat(slot, sheet):
        key = slot if slot != "Body" else sheet or "Palette"
        if key in bpy.data.materials:
            return bpy.data.materials[key]
        m = bpy.data.materials.new(key)
        m.use_nodes = m.use_backface_culling = True
        t, b = m.node_tree, m.node_tree.nodes["Principled BSDF"]
        if slot.startswith("Glow_"):
            b.inputs["Base Color"].default_value, b.inputs["Emission Color"].default_value = (0, 0, 0, 1), (*GLOW.get(slot[5:], (.4, .8, 1)), 1)
            b.inputs["Emission Strength"].default_value = 1.1
        elif slot == "Glass":                                         # the slime, as it is in the game
            b.inputs["Base Color"].default_value, b.inputs["Alpha"].default_value, b.inputs["Roughness"].default_value = (.114, .708, .076, 1), .62, .12
            m.surface_render_method = "BLENDED"
        else:
            for suffix, port in (("color", "Base Color"), ("rough", "Roughness"), ("metal", "Metallic"), ("normal", "Normal")):
                path = pathlib.Path(f"{base}/baked/textures/{sheet}_{suffix}.png" if sheet else f"{base}/textures/Palette{'' if suffix == 'color' else suffix.title()}.png")
                if not path.exists():
                    continue
                i = t.nodes.new("ShaderNodeTexImage")
                i.image = bpy.data.images.load(str(path), check_existing=True)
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
    cam.location = Vector((0, -1, .3)).normalized()*300
    cam.data.clip_end = 9000
    cam.rotation_euler = (-cam.location).to_track_quat("-Z", "Y").to_euler()
    R = cam.rotation_euler.to_matrix()
    views = job["views"]
    cols, rows = job["cols"], math.ceil(len(views)/job["cols"])
    for i, (name, turn) in enumerate(views):
        a = math.radians(turn)
        spin = np.array([[math.cos(a), -math.sin(a), 0], [math.sin(a), math.cos(a), 0], [0, 0, 1]])
        made = []
        for piece, m, move in whole.parts(name):
            head, blob = whole.load(piece, not job["plain"])
            for slot, z in blob.items():
                p = z[:, :3]+np.array(head["parts"][slot]["centre"])
                p, k = p[:, [0, 2, 1]]*[1, -1, 1], z[:, [3, 5, 4]]*[1, -1, 1]
                made.append((slot, head.get("sheet"), (p @ np.array(m).T+np.array(move)) @ spin.T, k @ np.array(m).T @ spin.T, z[:, 6:8]))
        seen = np.concatenate([p for _, _, p, _, _ in made]) @ np.array(R)
        flat = np.concatenate([p for _, _, p, _, _ in made])
        lo, hi = seen.min(0), seen.max(0)
        scale = min((W-.5)/(hi[0]-lo[0]), (H-.6)/(hi[1]-lo[1]))
        x, y = (i % cols-(cols-1)/2)*W, ((rows-1)/2-i//cols)*H
        shift = R @ Vector((x-(lo[0]+hi[0])/2*scale, y-H/2+.35-lo[1]*scale, -(lo[2]+hi[2])/2*scale-i*60))
        for slot, sheet, p, k, uv in made:
            me = bpy.data.meshes.new(name)
            me.from_pydata((p*scale).tolist(), [], np.arange(len(p)).reshape(-1, 3).tolist())
            me.uv_layers.new(name="UV").data.foreach_set("uv", np.stack([uv[:, 0], 1-uv[:, 1]], 1).astype("f").ravel())
            me.polygons.foreach_set("use_smooth", [True]*len(me.polygons))
            me.normals_split_custom_set(k.tolist())
            me.materials.append(mat(slot, sheet))
            o = bpy.data.objects.new(name, me)
            o.location = shift
            sc.collection.objects.link(o)
        bpy.ops.mesh.primitive_plane_add(size=1, location=shift+Vector((0, 0, float(flat[:, 2].min())*scale)))
        bpy.context.object.scale = (W*.99, 5, 1)
        bpy.context.object.is_shadow_catcher, bpy.context.object.visible_shadow = True, False
    w = bpy.data.worlds.new("w")
    sc.world, w.use_nodes = w, True
    w.node_tree.nodes["Background"].inputs[0].default_value, w.node_tree.nodes["Background"].inputs[1].default_value = (.86, .85, .84, 1), .62
    for power, colour, turn in ((2.9, (1, .95, .88), (.8, 0, -.6)), (.6, (.85, .9, 1), (1.05, 0, 2.5))):
        s = bpy.data.objects.new("s", bpy.data.lights.new("s", "SUN"))
        s.data.energy, s.data.color, s.data.angle, s.rotation_euler = power, colour, .35, turn
        sc.collection.objects.link(s)
    cam.data.ortho_scale = max(cols*W, rows*H)
    sc.render.engine = "CYCLES"
    sc.cycles.samples, sc.cycles.use_denoising, sc.cycles.max_bounces, sc.cycles.transparent_max_bounces = 24, True, 4, 12
    prefs = bpy.context.preferences.addons["cycles"].preferences
    if any(d.type == "OPTIX" for d in prefs.get_devices_for_type("OPTIX")):
        prefs.compute_device_type = "OPTIX"
        for d in prefs.devices:
            d.use = d.type == "OPTIX"
        sc.cycles.device = "GPU"
    sc.render.film_transparent = True
    sc.view_settings.view_transform = "Standard"
    sc.view_settings.exposure = -.1
    sc.render.resolution_x, sc.render.resolution_y, sc.render.resolution_percentage = int(cols*job["px"]), int(rows*job["px"]), 100
    sc.render.filepath = job["out"]
    bpy.ops.render.render(write_still=True)


def main():
    import cv2
    import numpy as np
    import whole
    configure(whole)
    name, *rest = sys.argv[1:]
    turns, plain, px, names = [None, -65, 180], False, 420, []
    while rest:
        a = rest.pop(0)
        if a == "--turns":
            turns = [None if t == "x" else float(t) for t in rest.pop(0).split(",")]
        elif a == "--px":
            px = int(rest.pop(0))
        elif a == "--plain":
            plain = True
        else:
            names.append(a)
    book = json.loads(whole.BOOK.read_text(encoding="utf-8"))["models"]
    out = whole.LOCAL / f"shots/{name}.png"
    views = [(n, book[n].get("turn", 25) if t is None else t) for n in names for t in turns]
    job = dict(views=views, cols=len(turns), px=px, plain=plain, out=str(out))
    f = out.with_suffix(".job")
    f.write_text(json.dumps(job))
    exe = "C:/Program Files/Blender Foundation/Blender 5.2/blender.exe"
    done = subprocess.run([exe, "-b", "--factory-startup", "-P", str(HERE / "show.py"), "--", "--job", str(f)], capture_output=True, text=True, errors="replace")
    f.unlink()
    if "Error" in done.stdout+done.stderr or done.returncode:
        print((done.stdout+done.stderr)[-1500:])
    sheet = cv2.imread(str(out), cv2.IMREAD_UNCHANGED).astype("f")
    alpha = sheet[..., 3:]/255
    paper = np.array([184, 187, 190])
    sheet = (sheet[..., :3]*alpha+paper*(1-alpha)).astype("uint8")
    rows = []
    for i, n in enumerate(names):
        art = cv2.imread(str(ROOT_ART / book[n]["picture"]))
        x0, y0, x1, y1 = np.array(book[n]["box"])*np.tile(art.shape[1::-1], 2)
        art = art[int(y0):int(y1), int(x0):int(x1)]
        k = min(px/art.shape[0], px/art.shape[1])
        art = cv2.resize(art, None, fx=k, fy=k, interpolation=cv2.INTER_AREA if k < 1 else cv2.INTER_CUBIC)
        card = np.full((px, px, 3), paper, "uint8")
        y, x = (px-art.shape[0])//2, (px-art.shape[1])//2
        card[y:y+art.shape[0], x:x+art.shape[1]] = art
        cv2.putText(card, n, (8, 24), cv2.FONT_HERSHEY_SIMPLEX, .7, (30, 30, 30), 2, cv2.LINE_AA)
        rows.append(np.hstack([card, sheet[i*px:(i+1)*px]]))
    if len(rows) > 3 and len(turns) < 3:                             # two characters beside each other
        rows += [np.full_like(rows[0], 200)]*(len(rows) % 2)
        rows = [np.hstack(rows[i:i+2]) for i in range(0, len(rows), 2)]
    out.unlink()
    cv2.imwrite(str(out.with_suffix(".jpg")), np.vstack(rows), [cv2.IMWRITE_JPEG_QUALITY, 90])
    print(out.with_suffix(".jpg"))


if __name__ == "__main__":
    if "--job" in sys.argv:
        inside(sys.argv[sys.argv.index("--job")+1])
    else:
        ROOT_ART = HERE.parents[2] / "assets/previews"
        main()

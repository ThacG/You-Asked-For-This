"""Portraits of every monster and everything there is to catch, for the index: cut out of paper like assets/ui/OfficeIcons.png.

    python scripts/art/faces.py            render what changed since the last time, lay out the sheets, write the order, copy into Studio's folder
    python scripts/art/faces.py Bear Cat   render these again, then the same

Reads the ids and their order from src/run/shared/Difficulty.luau and the models from assets/.local/Creatures. Whoever has no model is
left out. Writes assets/ui/OfficeFaces1.png and so on, 8 in a row, 128 px each, and src/lobby/client/Faces.luau. Uploads nothing.
"""
import json
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
LOCAL = ROOT / "assets/.local/Creatures"
WORK = LOCAL / "faces"
CELL, ROW, BIG = 128, 8, 4                                                      # BIG: rendered this many times larger
EDGE, FREE = 4, 3                                                               # white border and what stays empty around it, in px
# Models that are older than whole.py's list: which pieces stand together. Loose things such as a chest or a bat are left out.
PERSON = ("Body", "Head", "Jaw", "ArmL", "ArmR", "ForeL", "ForeR", "LegL", "LegR", "ShinL", "ShinR")
OLDER = {**{n: PERSON for n in ("Skeleton", "Clown", "Pirate", "Vampire", "Statue")},
         "Dinosaur": PERSON + ("Tail", "TailTip"), "Kaiju": PERSON + ("Tail", "TailTip"), "Robot": ("Base", "Body", "Head", "ArmL", "ArmR"),
         "Spider": ("Body", "Back", "Jaw") + tuple(f"Leg{s}{i}" for s in "LR" for i in range(1, 5)),
         "Dragon": ("Body", "Neck", "Head", "Jaw", "Tail", "TailTip", "WingL", "WingR", "TipL", "TipR", "LegFL", "LegFR", "LegBL", "LegBR")}
# How much is shown, from the top, for people and large ones. All others are shown whole.
BUST = {**dict.fromkeys(("Zombie", "Mummy", "Skeleton", "Clown", "Pirate", "Vampire", "Statue", "Teacher", "Alien", "Witch", "Wizard", "Ninja", "Devil", "Werewolf", "Yeti", "Gorilla", "Bear", "Grandma", "Scarecrow", "Brainrot"), .52),
        "Kaiju": .5, "Dinosaur": .55}
TURN = {"Crocodile": 48, "Shark": 48}                                           # degrees, 32 for the others


def ids():
    text = (ROOT / "src/run/shared/Difficulty.luau").read_text(encoding="utf-8")
    text = text[text.index("Difficulty.List"):]
    out = []
    import re
    for kind in ("Monster", "Target"):
        block = text[text.index(f"\t{kind} = {{"):]
        out += [(kind, n) for n in re.findall(r"(\w+) = \d+", block[:block.index("\n\t},")])]
    return out


def pieces(name):
    sys.path.insert(0, str(ROOT / "scripts/blender/creatures"))
    import whole
    rows = [(name + p, whole.np.eye(3), (0, 0, 0)) for p in OLDER[name] if (LOCAL / f"models/{name}{p}.json").exists()] if name in OLDER else whole.parts(name)
    return [(p, [list(map(float, r)) for r in m], list(map(float, at))) for p, m, at in rows]


def ready(rows):
    return bool(rows) and all((LOCAL / f"models/{p}.json").exists() for p, _, _ in rows)


def blender(job):
    """Inside Blender: one square picture for each character."""
    import math
    import os

    import bpy
    import numpy as np
    from mathutils import Vector
    base = LOCAL.as_posix()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    GLOW = {"warm": (1, .62, .22), "red": (1, .12, .1), "yellow": (1, .7, .1), "mint": (.15, 1, .6), "state": (.15, 1, .6), "torch": (1, .9, .6), "fire": (1, .3, .04), "cyan": (.2, .75, 1)}

    def mat(slot, sheet):
        key = f"{slot}@{sheet}"
        if key in bpy.data.materials:
            return bpy.data.materials[key]
        m = bpy.data.materials.new(key)
        m.use_nodes = m.use_backface_culling = True
        t, b = m.node_tree, m.node_tree.nodes["Principled BSDF"]
        if slot.startswith("Glow_"):
            b.inputs["Base Color"].default_value, b.inputs["Emission Color"].default_value = (0, 0, 0, 1), (*GLOW.get(slot[5:], (.4, .8, 1)), 1)
            b.inputs["Emission Strength"].default_value = 1.1
        elif slot == "Glass":
            b.inputs["Base Color"].default_value, b.inputs["Alpha"].default_value, b.inputs["Roughness"].default_value = (.8, .95, 1, 1), .35, .1
        else:
            old = {"Body": "Palette", "Wood": "Wood", "WoodDark": "WoodDark", "Cork": "Cork", "Desk": "Desk"}.get(slot, "Palette")
            for suffix, port in (("color", "Base Color"), ("rough", "Roughness"), ("metal", "Metallic"), ("normal", "Normal")):
                path = f"{base}/baked/textures/{sheet}_{suffix}.png" if sheet else f"{base}/textures/{old}{'' if suffix == 'color' else suffix.title()}.png"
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
    sc.camera, cam.data.type, cam.data.clip_end = cam, "ORTHO", 2000
    way = Vector((0, -1, .2)).normalized()
    cam.rotation_euler = (-way).to_track_quat("-Z", "Y").to_euler()
    R = np.array(cam.rotation_euler.to_matrix())
    w = bpy.data.worlds.new("w")
    sc.world, w.use_nodes = w, True
    w.node_tree.nodes["Background"].inputs[0].default_value, w.node_tree.nodes["Background"].inputs[1].default_value = (.93, .95, 1, 1), 1.0
    for power, colour, turn in ((2.4, (1, .93, .82), (.9, 0, -.6)), (.8, (.85, .9, 1), (1.0, 0, 1.2)), (1.4, (1, 1, 1), (-.9, 0, .4))):
        s = bpy.data.objects.new("s", bpy.data.lights.new("s", "SUN"))
        s.data.energy, s.data.color, s.data.angle, s.rotation_euler = power, colour, .6, turn
        sc.collection.objects.link(s)
    sc.render.engine = "CYCLES"
    sc.cycles.samples, sc.cycles.use_denoising, sc.cycles.max_bounces = 32, True, 4
    prefs = bpy.context.preferences.addons["cycles"].preferences
    if any(d.type == "OPTIX" for d in prefs.get_devices_for_type("OPTIX")):
        prefs.compute_device_type = "OPTIX"
        for d in prefs.devices:
            d.use = d.type == "OPTIX"
        sc.cycles.device = "GPU"
    sc.render.film_transparent = True
    sc.view_settings.view_transform = "Standard"
    sc.view_settings.exposure = -.32
    room = (CELL - 2 * (EDGE + FREE)) * BIG
    sc.render.resolution_x = sc.render.resolution_y = room
    for name, rows in job.items():
        a = math.radians(TURN.get(name, 32))
        spin = np.array([[math.cos(a), -math.sin(a), 0], [math.sin(a), math.cos(a), 0], [0, 0, 1]])
        made, every = [], []
        for piece, m, move in rows:
            root = f"{base}/{'baked/' if os.path.exists(f'{base}/baked/models/{piece}.json') else ''}models"
            e, z = json.load(open(f"{root}/{piece}.json")), np.load(f"{root}/{piece}.npz")
            m = spin @ np.array(m)
            for s in z.files:
                p = (z[s][:, :3] + e["parts"][s]["centre"])[:, [0, 2, 1]] * [1, -1, 1] @ m.T + spin @ np.array(move)
                k = z[s][:, 3:6][:, [0, 2, 1]] * [1, -1, 1] @ m.T
                me = bpy.data.meshes.new(piece + s)
                me.from_pydata(p.tolist(), [], np.arange(len(p)).reshape(-1, 3).tolist())
                me.uv_layers.new(name="UV").data.foreach_set("uv", np.stack([z[s][:, 6], 1 - z[s][:, 7]], 1).astype("f").ravel())
                me.polygons.foreach_set("use_smooth", [True] * len(me.polygons))
                me.normals_split_custom_set(k.tolist())
                me.materials.append(mat(s.split("@")[0], e["parts"][s].get("sheet") or e.get("sheet")))
                o = bpy.data.objects.new(piece + s, me)
                sc.collection.objects.link(o)
                made.append(o), every.append(p @ R)
        seen = np.concatenate(every)
        lo, hi = seen.min(0), seen.max(0)
        low = hi[1] - (hi[1] - lo[1]) * BUST.get(name, 1)
        shown = seen[seen[:, 1] >= low]
        left, right = shown[:, 0].min(), shown[:, 0].max()
        size = max(right - left, hi[1] - low)
        cam.data.ortho_scale = size
        mid = R @ np.array([(left + right) / 2, low + size / 2, hi[2] + 50])      # what is cut off lies under the picture
        if name not in BUST:
            mid = R @ np.array([(left + right) / 2, (low + hi[1]) / 2, hi[2] + 50])
        cam.location = Vector(mid.tolist())
        sc.render.filepath = (WORK / f"{name}.png").as_posix()
        bpy.ops.render.render(write_still=True)
        for o in made:
            me = o.data
            bpy.data.objects.remove(o)
            bpy.data.meshes.remove(me)


def sticker(name):
    """The picture with its white paper edge, in one cell."""
    import cv2
    import numpy as np
    a = cv2.imread(str(WORK / f"{name}.png"), cv2.IMREAD_UNCHANGED).astype("f") / 255
    side = CELL * BIG
    full = np.zeros((side, side, 4), "f")
    o = (EDGE + FREE) * BIG
    full[o:o + a.shape[0], o:o + a.shape[1]] = a
    alpha = full[..., 3]
    if name in BUST:                                                            # round the corners where a bust ends
        ys, xs = np.nonzero(alpha[side - o - 3 * BIG:side - o] > .5)
        if len(xs):
            x0, x1, r = xs.min(), xs.max(), 12 * BIG
            keep = np.zeros((side, side), "uint8")
            y1 = side - o
            cv2.rectangle(keep, (0, 0), (side, y1 - r), 255, -1)
            r = min(r, (x1 - x0) // 2)
            cv2.rectangle(keep, (x0 + r, 0), (x1 - r, y1), 255, -1)
            for c in (x0 + r, x1 - r):
                cv2.circle(keep, (int(c), y1 - r), int(r), 255, -1)
            soft = cv2.GaussianBlur(keep, (5, 5), 0).astype("f") / 255
            full[..., 3] = alpha = alpha * soft
    r = EDGE * BIG
    fat = cv2.dilate((alpha > .3).astype("uint8") * 255, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * r + 1, 2 * r + 1)))
    fat = cv2.morphologyEx(fat, cv2.MORPH_CLOSE, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (4 * BIG + 1, 4 * BIG + 1)))
    paper = np.clip((cv2.GaussianBlur(fat, (0, 0), BIG * .9).astype("f") / 255 - .5) * 6 + .5, 0, 1)
    rim = np.clip(cv2.GaussianBlur(paper, (0, 0), BIG * 1.2), 0, 1)             # the paper gets a little darker towards its edge
    white = np.array([242, 249, 253], "f") / 255 * (.93 + .07 * np.clip(rim * 1.6 - .6, 0, 1))[..., None]
    rgb = full[..., :3] * alpha[..., None] + white * (1 - alpha[..., None])
    out = np.dstack([rgb * paper[..., None], paper])
    out = cv2.resize(out, (CELL, CELL), interpolation=cv2.INTER_AREA)
    k = out[..., 3:]
    return np.dstack([np.where(k > .004, out[..., :3] / np.maximum(k, .004), white.mean()), k])


def main(again):
    import shutil
    import subprocess
    sys.path.insert(0, str(ROOT / "scripts"))
    import cv2
    import numpy as np
    from studio_folder import textures
    WORK.mkdir(exist_ok=True)
    rows = {n: pieces(n) for _, n in ids()}
    names = [n for _, n in ids() if ready(rows[n])]
    print("no model:", *[n for _, n in ids() if n not in names])
    def newest(n):
        return max(f.stat().st_mtime for p, _, _ in rows[n] for f in (LOCAL / f"models/{p}.json", LOCAL / f"baked/models/{p}.json") if f.exists())
    job = {n: rows[n] for n in names if n in again or not (WORK / f"{n}.png").exists() or (WORK / f"{n}.png").stat().st_mtime < newest(n)}
    if job:
        (WORK / "job.json").write_text(json.dumps(job))
        program = max(pathlib.Path("C:/Program Files/Blender Foundation").glob("Blender */blender.exe"), key=lambda f: float(f.parent.name.split()[1]))
        done = subprocess.run([str(program), "-b", "--factory-startup", "--python-exit-code", "1", "-P", __file__], capture_output=True, text=True)
        assert done.returncode == 0, done.stdout[-1500:] + done.stderr[-1500:]
    each = ROW * ROW
    for old in (ROOT / "assets/ui").glob("OfficeFaces*.png"):
        old.unlink()
    for s in range(0, len(names), each):
        part = names[s:s + each]
        sheet = np.zeros((-(-len(part) // ROW) * CELL, ROW * CELL, 4), "f")
        for i, n in enumerate(part):
            y, x = i // ROW * CELL, i % ROW * CELL
            cell = sticker(n)
            border = np.concatenate([cell[0, :, 3], cell[-1, :, 3], cell[:, 0, 3], cell[:, -1, 3]])
            assert border.max() < .02, f"{n} touches the edge of its cell"
            sheet[y:y + CELL, x:x + CELL] = cell
        out = ROOT / f"assets/ui/OfficeFaces{s // each + 1}.png"
        cv2.imwrite(str(out), (sheet * 255 + .5).clip(0, 255).astype("uint8"))
        shutil.copy(out, textures() / out.name)
        print(out.name, len(part), sheet.shape[1], "x", sheet.shape[0])
    lines = ["\t" + ", ".join(f'"{n}"' for n in names[i:i + ROW]) + "," for i in range(0, len(names), ROW)]
    (ROOT / "src/lobby/client/Faces.luau").write_text(
        "--!strict\n-- Who is where on OfficeFaces1.png, OfficeFaces2.png and so on: 8 in a row, 128 px each, 64 on a sheet, monsters first.\n"
        "-- Written by scripts/art/faces.py, do not edit. Whoever is missing here has no model yet.\nreturn {\n" + "\n".join(lines) + "\n} :: { string }\n", encoding="utf-8", newline="\n")


if __name__ == "__main__":
    try:
        import bpy  # noqa: F401
        inside = True
    except ImportError:
        inside = False
    if inside:
        blender(json.loads((WORK / "job.json").read_text()))
    else:
        main(sys.argv[1:])

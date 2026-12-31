"""Place every finished model and stage it for the private lab place.

Reads the models exported by scripts/blender/boss_desk and the collision blocks in draft.json, then writes
.mesh, texture and audio copies plus Build<n>.rbxmx into Studio's own content folder.
Local preview only. Players cannot see these files until the models are uploaded.
Usage: python dress.py   (Python with NumPy), then run the printed line in Studio Edit mode.
       python dress.py code   replaces only the lobby scripts, for quick changes to src/lobby.
"""
import json
import math
import pathlib
import shutil
import struct
import sys
from xml.sax.saxutils import escape

import numpy as np

HERE = pathlib.Path(__file__).parent
ROOT = HERE.parents[1]
LOCAL = ROOT / "assets/.local/BossDesk"
FOLDER = "doubleg_bossdesk"
FX = ("FxStaple", "FxSandwich", "FxBell", "FxRoll", "FxSnowman", "FxGears")   # kept in ReplicatedStorage for the effects
BAKED = ROOT / "assets/.local/CapsuleRun/Lobby/baked"      # models with a picture of their own, see scripts/materials/bake.py
LOOT = ROOT / "assets/.local/CapsuleRun/Loot/models"        # what a crew brings home, for the shelf at the buyer
RUN_CLIENT = {"src/lobby/client": ("Hardware", "Sfx", "Shared/PromptController")}   # shared with the run, in the same places as in lobby.project.json
STAND = (35, -6, -84)                                       # the buyer on the plaza: x, z and yaw, facing the middle
EFFECTS = ("DeskLife", "CapsuleLaunch")
SUN = "40, 9.5"                              # latitude and clock time whose sun shines from the lamp side
sys.path[:0] = [str(HERE), str(ROOT / "scripts")]
import build_plan as plan
from studio_folder import textures
from build_plan import CAPSULES, PLAZA_Y, RING, pad_radius, polar

P = []                                        # model, x, y, z, yaw, scale, tags, name, optional aim point
SCREENS = []                                  # name, the model that holds it, offset, size, tags, lean


def screen(name, on, at, size, tags, lean=0):
    SCREENS.append([name, on, *at, *size, lean, list(tags)])


def put(model, x, y, z, yaw=0, scale=1, tags=(), name=None, aim=None):
    e = [model, round(x, 3), round(y, 3), round(z, 3), round(yaw, 2), scale, list(tags), name or model]
    P.append(e + [[round(v, 3) for v in aim]] if aim else e)


def life(kind):
    """Tags that switch on one part of the DeskLife effect."""
    return "FlareAttach_DeskLife", "Life" + kind


def around(at, yaw, dx, dz):
    """Offset in an object's own frame, dx to its right and dz towards its front."""
    a = math.radians(yaw)
    return at[0] + dx * math.cos(a) + dz * math.sin(a), at[1] - dx * math.sin(a) + dz * math.cos(a)


def ground():
    put("Desk", 0, 0, 0)
    put("Coaster", 0, 0, 0, tags=life("Dust"))
    put("Mat", 0, -.25, 0)
    for m, tags in (("Mug", life("Steam")), ("MugPool", life("Brew")), ("MugBalcony", ())):
        put(m, 0, PLAZA_Y, 24, 180, tags=tags)
    put("Lamp", 122, 0, 92)
    for x, z, yaw in ((0, -490, 0), (0, 490, 180), (490, 0, -90), (-490, 0, 90)):
        put("WindowWall", x, -230, z, yaw)
    put("Ceiling", 0, 390, 0)
    put("BossChair", 176, -230, -318, -16, 1.5)


def rooms():
    models = ("CapsuleStapler", "CapsuleClock", "CapsuleLunchbox", "CapsuleTape", "CapsuleGlobe")
    signs = (24.5, 32.4, 20.4, 24.4, 29.4)
    for k, ((_, deg, size), model) in enumerate(zip(CAPSULES, models), 1):
        yaw, room = -deg, f"Room{k}"
        at, pad = polar(RING, deg), polar(pad_radius(size), deg)
        put(model, at[0], .05, at[1], yaw, 1, (room, "Capsule", *(life("Globe") if k == 5 else ())), f"{room}_Capsule")
        put("Pad", pad[0], .05, pad[1], yaw, 1, (room, *life("Pad")), f"{room}_PadModel")
        x, z = around(at, yaw, 0, size[1] / 2 - 2)
        put("SignFrame", x, signs[k - 1], z, yaw, 1.15, (room, "Sign"), f"{room}_Sign")
        screen("RoomScreen", f"{room}_Sign", (0, 0, .72), (9.5, 5.1), (room, "RoomScreen"))
        x, z = around(pad, yaw, 9.6, 5.4)
        put("Console", x, .05, z, yaw - 14, 1, (room, "Console"), f"{room}_Console")
        screen("RoomConsole", f"{room}_Console", (0, 4.05, .62), (3.6, 2.4), (room, "RoomConsole"), 28)
        for s, dz in ((-1, 0), (1, -2.2)):
            x, z = around(pad, yaw, s * 9.6, dz)
            put("Barrier", x, .05, z, yaw + 90, 1, (room,), f"{room}_Barrier{s + 1}")


def places():
    put("Bonsai", -100, 0, 24, tags=life("Park")), put("PcDeck", -46, 0, 80, 180), put("Monitor", -46, 14, 88, 180)
    screen("CrewScreen", "Monitor", (0, 21.4, 5.05), (37, 26.6), ("CrewScreen",))
    for name, x, y, z, yaw, tag in (("ShopNotice", 39.5, 12, 69.5, 196, "ShopScreen"), ("WorkNotice", 91.5, 4, 31, -100, "WorkScreen")):
        put("Notice", x, y, z, yaw, .82, (), name), screen(tag, name, (0, 7.4, .72), (9.5, 5.1), (tag,))
    for x, a in ((-64, 176), (-55, 184), (-24, 180)):
        put("Terminal", x, 14, 75, a)
    put("PencilShop", 52, 0, 80, 180), put("Drawer", 103, 0, 22, tags=life("Weld"))
    for (n, a, b, _, _) in plan.BRIDGES:
        mid = [(a[0] + b[0]) / 2, (a[2] + b[2]) / 2, (a[1] + b[1]) / 2]
        put(n, *mid, aim=(b[0], b[2], b[1]))


def dressing():
    put("Keyboard", -101.5, 0, -15)
    for i, (x, z) in enumerate(((88, -22), (99, -18), (110, -22), (120, -17))):
        put(f"Note{i + 1}", x, 0, z, i * 8)
    put("MousePad", 0, 0, 88, 180)
    for s, a, b in ((-1, "BooksCorner", "Pen"), (1, "BooksCornerB", "Pen")):
        put(a, s * 106, 0, -96, s * 12), put(b, s * 42, 0, -114, s * -4 + (180 if s > 0 else 0)), put("Eraser", s * 78, 0, -100, s * 30)
        for z, m, deep in ((-62, "BooksA", 26), (-28, "BooksB", 22), (20, "BooksC", 28), (72, "BooksD", 26)):
            put(m, s * (129 + deep / 2), 0, z, -s * 90)
        put("Contract", s * 62, .01, 36, 180 + s * 14)
    put("BooksLow", -83, 0, 112, 180), put("BooksLowB", -37, 0, 112, 180), put("BooksHigh", 37, 0, 112, 180), put("BooksHighB", 83, 0, 112, 180)
    put("NoteBig", 100, 0, 84, 195), put("NoteBigLow", -100, 0, 84, 165)
    # the rest of the desk, out of reach behind the keep-in walls
    put("BigMug", -188, 0, 44, 62), put("Phone", 190, 0, -24, -68), put("Succulent", 160, 0, -152, -20, 1.15), put("Succulent", -176, 0, 118, 30, .9)
    put("Speaker", -184, 0, -62, 60), put("PhotoFrame", -166, 0, -128, 42, 1.1), put("PhotoFrame", 60, 0, 158, 176, 1.0), put("Trays", 196, 0, 62, -86, 1.15)
    put("Pen", 10, 0, -150, 7), put("Pencil", -78, 0, -142, 24, 1.6), put("Pencil", 84, 0, -148, -18, 1.6), put("Clip", 40, 0, -134, 30, 1.2), put("Clip", -30, 0, -134, -50, 1.2)
    put("NoteBig", -120, 0, -146, 22), put("NoteBigLow", 126, 0, -142, -16), put("BooksC", -70, 0, 150, 172, 1.0), put("Contract", -6, .01, 142, 170, 1.4), put("BooksD", 150, 0, 146, 200)
    for x, z, a in ((-70, -98, 40), (72, 100, 10), (-88, 62, 0), (-120, 76, 60)):
        put("Clip", x, 0, z, a, .8)
    for x, z in ((-64, 22), (68, -10), (-84, -46), (80, 54), (18, 74)):
        put("PushPin", x, 0, z, x * 7 % 90, .9)
    # player-sized plaza furniture
    y = PLAZA_Y
    for a in (-45, -15, 15, 45):
        x, z = polar(40.4, a)
        put("Planter", x, y, z, a * 3)
    for s in (-1, 1):
        put("GardenBed", 0, y, 24, 180 + s * 84)
    for x, z, a in ((-20, 57, 20), (20.5, 57, 200)):
        put("PlazaTree", x, 0, z, a)
    posts = {}
    for a in (-111, 111, -128, 128):
        x, z = polar(41, a)
        posts[a] = (x, y + 10.7, z)
        put("LampPost", x, y, z, -a)
    put("CafeRed", -34.5, y, -3)
    for m in ("BuyerStall", "BuyerBody", "BuyerHead", "BuyerArm"):
        put(m, STAND[0], y, STAND[1], STAND[2], .92, ("BuyerStand",) if m == "BuyerStall" else ("BuyerKeeper",))
    for a, p in posts.items():                # festoon from the mug rim to the lamp posts
        x, z = polar(14.6, a)
        string((x, y + 34.6, 24 + z), p)
    for a, b in (((33, 24, 66.4), (71, 24, 66.4)), ((-86, 30, 14), (-100, 38, 38))):
        string(a, b)
    for x, z, a in ((-20, 66.5, 200), (71, 67.4, 180), (33.2, 67.4, 180)):
        put("LampPost", x, 14 if x < 0 else 12, z, a)
    for x, z in ((87, 38), (87, 6)):
        put("LampPost", x, 4, z, -90)
    for x, z, a in ((-60, -46, 120), (60, -46, -120), (-88, -36, 90), (74, 26, -90), (-68, 50, 90), (22, 58, 20)):
        put("Bench", x, 0, z, a)
    for x, z in ((-56, -40), (56, -40), (-70, 40), (74, 34), (-24, 58), (30, 96), (-86, -48), (78, -34)):
        put("Planter", x, 0, z, x)
    for x, z, a in ((-61, -11, 0), (61, -11, 0), (-52, 48, 0), (62, 50, 0), (-90, -6, 0), (84, -8, 0), (18, 100, 0), (-22, 100, 0)):
        put("LampPost", x, 0, z, a + math.degrees(math.atan2(-x, -z)))
    put("Greeter", -15.5, y, -28, 206, 1, ("Wave",), "GreeterA"), put("Greeter", 45, 12, 70, 200, 1, ("Wave",)), put("Greeter", 96, 4, 30, -110, 1, ("Wave",)), put("Greeter", -80, 16.2, 12, 60, 1, ("Wave",))
    for x, h, z, a in ((-40, 26, -42, 40), (46, 30, -30, -60), (84, 24, 52, -120), (-74, 34, 58, 130), (8, 48, 62, 10)):
        put("Drone", x, h, z, a, 1.15, ("Hover",))


def string(a, b):
    mid = [(p + q) / 2 for p, q in zip(a, b)]
    P.append(["StringLights", *[round(v, 3) for v in mid], 0, round(math.dist(a, b) / 26, 4), [], "StringLights", [round(v, 3) for v in b], "side"])


def blockers():
    """Simple solids for the small furniture, as size and position."""
    small = {"Planter": (5.6, 3.4, 5.6), "LampPost": (1.2, 10, 1.2), "Bench": (9, 2.3, 2.6), "Terminal": (5.4, 5, 2.8), "Barrier": (8, 3.6, 1.2), "Console": (3.4, 5, 2.2), "Greeter": (2.6, 5, 2), "PushPin": (3, 7, 3), "PlazaTree": (7.6, 4, 7.6), "Notice": (5, 11, 3.4)}
    out = []
    for model, x, y, z, yaw, scale, *_ in P:
        if model in small:
            w, h, d = (v * scale for v in small[model])
            out.append([w, h, d, x, y + h / 2, z, yaw])
        elif model.startswith("Cafe"):
            out.append([4.6, 3.2, 4.6, x, y + 1.6, z, yaw])
        elif model == "GardenBed":            # the bed is curved, so it gets four short blocks
            for a in (-16.5, -5.5, 5.5, 16.5):
                t = math.radians(yaw + a)
                out.append([5.8, 3, 6.4, x + 28.8 * math.sin(t), y + 1.5, z + 28.8 * math.cos(t), yaw + a])
        elif model == "BuyerStall":           # the register, its open drawer and the roll on top
            for w, h, d, dx, dy, dz in ((20.4, 11.6, 9.8, 0, 5.8, 0), (11.8, 3.3, 3.5, 2.1, 1.65, 6.4), (12, 3, 1.4, 1.5, 13, 1.7), (3, 2.6, 3, 8.6, 13, -.6)):
                sx, sz = around((x, z), yaw, dx * scale, dz * scale)
                out.append([w * scale, h * scale, d * scale, sx, y + dy * scale, sz, yaw])
    return out


def mesh_bytes(a):
    """Roblox mesh 2.00 with tangents."""
    q = np.round(a, 5)
    v, inv = np.unique(q, axis=0, return_inverse=True)
    f = inv.reshape(-1, 3).astype("<u4")
    d = np.zeros(len(v), np.dtype([("p", "<f4", 3), ("n", "<f4", 3), ("u", "<f4", 2), ("t", "i1", 4), ("c", "u1", 4)]))
    n = v[:, 3:6] / np.maximum(np.linalg.norm(v[:, 3:6], axis=1, keepdims=True), 1e-6)
    t = v[:, 8:11] - n * (v[:, 8:11] * n).sum(1, keepdims=True)
    t /= np.maximum(np.linalg.norm(t, axis=1, keepdims=True), 1e-6)
    d["p"], d["n"], d["u"], d["c"] = v[:, :3], n, v[:, 6:8], 255
    d["t"][:, :3], d["t"][:, 3] = np.round(t * 127), 127
    return b"version 2.00\n" + struct.pack("<HBBII", 12, 40, 12, len(v), len(f)) + d.tobytes() + f.tobytes()


def item(name, kind="ModuleScript", text=None, inside=""):
    source = "" if text is None else f'<ProtectedString name="Source">{escape(text)}</ProtectedString>'
    return f'<Item class="{kind}" referent="{name}"><Properties><string name="Name">{name}</string>{source}</Properties>{inside}</Item>'


def code(folder, name, more=""):
    """A source folder as Studio scripts, using the same file names Rojo does."""
    inside, own = more, None
    for f in sorted(folder.iterdir()):
        if f.is_dir():
            inside += code(f, f.name)
        elif f.name.startswith("init."):
            own = ("Script" if ".server." in f.name else "LocalScript" if ".client." in f.name else "ModuleScript", f.read_text(encoding="utf-8"))
        else:
            inside += item(f.stem, text=f.read_text(encoding="utf-8"))
    for n in RUN_CLIENT.get(folder.relative_to(ROOT).as_posix(), ()):
        one = item(n.split("/")[-1], text=(ROOT / f"src/run/client/{n.replace('Shared', 'Controllers')}.luau").read_text(encoding="utf-8"))
        inside += item("Shared", "Folder", inside=one) if "/" in n else one
    return item(name, *(own or ("Folder", None)), inside)


def scripts():
    """src/lobby and src/common as one folder per service."""
    homes = {"ReplicatedFirst": "first", "ReplicatedStorage": "shared", "ServerScriptService": "server", "StarterPlayerScripts": "client"}
    parts = (("Lobby", ROOT / "src/lobby"), ("Common", ROOT / "src/common"))
    looks = code(ROOT / "src/common/client", "Client")                           # scripts of both sides ask for it as ReplicatedStorage.Common.Client
    more = {"ReplicatedStorage": code(ROOT / "src/run/shared", "Run")}          # names, prices and pictures of the loot
    return item("Code", "Folder", inside="".join(item(service, "Folder", inside="".join(code(src / side, name, looks if (name, side) == ("Common", "shared") else "") for name, src in parts if (src / side).is_dir() and (name, side) != ("Common", "client")) + more.get(service, "")) for service, side in homes.items()))


def party_art(dst):                       # placeholder pictures for party look B, never uploaded
    return {pathlib.Path(shutil.copyfile(f, dst / f.name)).name for f in (LOCAL / "PartyUI").glob("*.png")}


def only_code(dst):
    party_art(dst)
    n = 1 + max([int(f.stem[4:]) for f in dst.glob("Code*.rbxmx")] or [0])
    for f in dst.glob("Code*.rbxmx"):
        f.unlink()
    install = """return function()
	local homes = { ReplicatedFirst = game:GetService("ReplicatedFirst"), ReplicatedStorage = game:GetService("ReplicatedStorage"), ServerScriptService = game:GetService("ServerScriptService"), StarterPlayerScripts = game:GetService("StarterPlayer").StarterPlayerScripts }
	for _, folder in script.Code:GetChildren() do
		for _, new in folder:GetChildren() do
			local old = homes[folder.Name]:FindFirstChild(new.Name)
			if old then
				old:Destroy()
			end
			new:Clone().Parent = homes[folder.Name]
		end
	end
	return "lobby scripts replaced"
end"""
    (dst / f"Code{n}.rbxmx").write_text(f'<roblox version="4">{item("Install", text=install, inside=scripts())}</roblox>', encoding="utf-8")
    print(f'return require(game:GetObjects("rbxasset://textures/{FOLDER}/Code{n}.rbxmx")[1])()')


def main():
    dst = textures(FOLDER)
    if "code" in sys.argv[1:]:
        return only_code(dst)
    ground(), rooms(), places(), dressing()
    models, drawn, keep, files = {}, 0, set(), {}
    for name in sorted({p[0] for p in P} | set(FX)):
        home = BAKED / "models" if (BAKED / f"models/{name}.json").exists() else LOCAL / "models"
        e, npz = json.loads((home / f"{name}.json").read_text()), home / f"{name}.npz"
        tag = f"{int(npz.stat().st_mtime) % 10 ** 7}"      # Studio remembers files by name, so every rebuild gets a new one
        if not all((dst / f"{name}_{s}_{tag}.mesh").exists() for s in e["parts"]):
            for part, a in np.load(npz).items():
                (dst / f"{name}_{part}_{tag}.mesh").write_bytes(mesh_bytes(a))
        keep |= {f"{name}_{s}_{tag}.mesh" for s in e["parts"]}
        sheet = e.get("sheet")
        if sheet:
            picture = BAKED / f"textures/{sheet}_color.png"
            files[sheet] = f"{sheet}_{int(picture.stat().st_mtime) % 10 ** 7}.png"
            shutil.copyfile(picture, dst / files[sheet])
        models[name] = {s: [*p["centre"], *p["size"], f"{name}_{s}_{tag}.mesh", *([sheet] if sheet and s == "Body" else [])] for s, p in e["parts"].items()}
        drawn += e["tris"] * sum(q[0] == name for q in P)
    loot = {}                                  # the run's own files, see scripts/blender/capsule/stage.py, so nothing is uploaded twice
    for f in sorted(LOOT.glob("*.json")):
        file = next(textures("doubleg_run").glob(f"LootPieces-{f.stem}-Body-*.mesh"), None)
        if file:
            loot[f.stem] = [*json.loads(f.read_text())["parts"]["Body"]["size"], file.name]
    for f in (LOCAL / "textures").glob("*.png"):
        files[f.stem] = f"{f.stem}_{int(f.stat().st_mtime) % 10 ** 7}.png"
        shutil.copyfile(f, dst / files[f.stem])
    for f in (LOCAL / "audio").glob("*.mp3"):
        shutil.copyfile(f, dst / f.name)
        keep.add(f.name)
    keep |= set(files.values()) | party_art(dst)
    for f in dst.iterdir():                    # this folder holds nothing but our own staged copies
        if f.name not in keep and f.suffix in (".mesh", ".png", ".stamp"):
            f.unlink()
    pieces = json.loads((HERE / "draft.json").read_text())["pieces"]
    skip = ("OfficeFloor", "OfficeWall", "Window", "Chair")
    solid = [[*(p["size"]), *(p["pos"]), *p.get("rot", (0, 0, 0)), p["part"], p["id"], p.get("tags", [])]
             for p in pieces if p.get("collide", True) and not p["id"].startswith(skip) and p["id"] != "BonsaiTrunk" or p["id"] == "BonsaiTrunk"]
    solid = [s for s in solid if not s[10].startswith("BonsaiLeaves")]
    data = json.dumps(dict(models=models, place=P, solid=solid, small=blockers(), screens=SCREENS, fx=FX, files=files, loot=loot), separators=(",", ":"))
    n = 1 + max([int(f.stem[5:]) for f in dst.glob("Build*.rbxmx")] or [0])
    for f in dst.glob("Build*.rbxmx"):
        f.unlink()
    parts = item("Skin", text=(HERE / "skin.luau").read_text().replace("__FILES__", json.dumps(files))) + item("Light", text=(HERE / "light.luau").read_text().replace("__SUN__", SUN).replace("__FILES__", json.dumps(files)))
    parts += scripts()
    effects = [(e, ROOT / f"vfx/{e}/build/flare-preview.luau") for e in EFFECTS]       # written by flare install --preview
    parts += item("Effects", "Folder", inside="".join(item(e, text=f"return function()\n{f.read_text(encoding='utf-8')}\nend") for e, f in effects if f.exists()))
    build = item("Build", text=(HERE / "build.luau").read_text().replace("__DATA__", data), inside=parts)
    (dst / f"Build{n}.rbxmx").write_text(f'<roblox version="4">{build}</roblox>', encoding="utf-8")
    print(len(models), "models,", len(P), "placed,", drawn, "triangles drawn if everything is in view")
    print(f'return require(game:GetObjects("rbxasset://textures/{FOLDER}/Build{n}.rbxmx")[1])()')


if __name__ == "__main__":
    main()

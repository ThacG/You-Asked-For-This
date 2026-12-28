"""Write draft.json for the Scrapyard Launchpad lobby. Studs, Y up, north -Z. Usage: python build_plan.py"""
import json, math, pathlib, random

HERE = pathlib.Path(__file__).parent
MODELS = json.loads((HERE / "models.json").read_text())
MODELS |= {n: MODELS[base] for n, (base, _) in json.loads((HERE / "tints.json").read_text()).items()}
P, used = [], set()
rnd = random.Random(4)
W, NORTH, SOUTH = 80, -80, 66            # hangar half width, north and south walls

# name, model, pad centre x z, yaw, sign height
PADS = [("Trolley", "CapsuleTrolley", -46, 12, 24, 23), ("Submarine", "CapsuleSub", -38, -30, 12, 27), ("Vending", "CapsuleVending", 0, -66, 0, 33),
        ("Toaster", "CapsuleToaster", 38, -30, -12, 26), ("Egg", "CapsuleEgg", 46, 12, -24, 25.5)]
MINT = "#26BE60"                          # neon draws lighter and bluer than its colour
PAD_SCALE, PAD_TOP, SHIFT, DECK = 1.15, 1.2 * 1.15, 1.6, 20.0

def uid(i):
    n, k = i, 2
    while n in used: n = f"{i}_{k}"; k += 1
    used.add(n); return n
def turn(x, z, yaw):
    a = math.radians(yaw); return x * math.cos(a) + z * math.sin(a), -x * math.sin(a) + z * math.cos(a)
def part(i, size, pos, color, material="SmoothPlastic", rot=None, solid=True, alpha=0, tags=None, shape="Block", quiet=False):
    d = dict(id=uid(i), part=shape, size=[round(s, 3) for s in size], pos=[round(p, 3) for p in pos], color=color, material=material)
    if rot: d["rot"] = rot
    if not solid: d["collide"] = False
    if alpha: d["transparency"] = alpha
    if tags: d["tags"] = tags
    if not solid or quiet: d["ignore"] = ["overlap", "float"] + ([] if solid else ["reach"])
    P.append(d)
def model(i, asset, x, y, z, yaw=0, scale=1, tags=None, rot=None):
    """Place an asset by its modelling origin instead of its bounding-box centre."""
    cx, cy, cz = (c * k for c, k in zip(MODELS[asset]["centre"], scale if isinstance(scale, list) else [scale] * 3))
    if rot: P.append(dict(id=uid(i), asset=asset, pos=[round(v, 3) for v in (x, y, z)], rot=rot, scale=scale, collide=False, ignore=["overlap", "float", "reach"], **({"tags": tags} if tags else {}))); return
    dx, dz = turn(cx, cz, yaw)
    P.append(dict(id=uid(i), asset=asset, pos=[round(x + dx, 3), round(y + cy, 3), round(z + dz, 3)], rot=[0, yaw, 0], scale=scale, collide=False, ignore=["overlap", "float", "reach"], **({"tags": tags} if tags else {})))
def shell(i, x, z, yaw, lx, lz, size, y0=0):
    """Invisible collision block for a detailed model."""
    dx, dz = turn(lx, lz, yaw); part("Hit_" + i, size, (x + dx, y0 + size[1] / 2, z + dz), "#808080", rot=[0, yaw, 0], alpha=1, quiet=True)
def beam(i, a, b, scale=1.0, asset="TrussYellow"):
    """Truss module stretched between two points."""
    d = [q - p for p, q in zip(a, b)]; L = math.dist(a, b); n = max(1, round(L / (20 * scale))); yaw = math.degrees(math.atan2(-d[2], d[0])); pitch = math.degrees(math.asin(d[1] / L))
    for k in range(n):
        t = (k + .5) / n; P.append(dict(id=uid(i), asset=asset, pos=[round(p + e * t, 3) for p, e in zip(a, d)], rot=euler(yaw, pitch), scale=[round(L / n / 20.1556, 4), scale, scale], collide=False, ignore=["overlap", "float", "reach"]))
def euler(yaw, pitch):
    """Yaw about Y then pitch about Z, written as Draft's Ry @ Rx @ Rz."""
    return [0, round(yaw, 3), round(pitch, 3)]

# ground and floor ---------------------------------------------------------------------------
part("Desert", (900, 2, 900), (0, -3.2, -60), "#C98B62", "Sand", quiet=True)
for i in range(8):
    for j in range(8):
        w, d = 160 / 8, (SOUTH - NORTH) / 8
        part("Floor", (w, 2, d), (-W + w * (i + .5), -1, NORTH + d * (j + .5)), ("#6F6470", "#7B6F78", "#756974")[(i + 2 * j) % 3], "Concrete")
part("FloorBase", (166, 1.2, 152), (0, -2.6, -7), "#4B434E", "Concrete", quiet=True)
def line(i, a, b, w, color, mat="SmoothPlastic"):
    L = math.dist(a, b); part(i, (w, .06, L), ((a[0] + b[0]) / 2, .04, (a[1] + b[1]) / 2), color, mat, [0, math.degrees(math.atan2(b[0] - a[0], b[1] - a[1])), 0], solid=False)
decks = []
for name, asset, x, z, yaw, sy in PADS:
    dx, dz = turn(0, DECK, yaw); decks.append((x + dx, z + dz))
line("Route", (0, 40), (0, decks[2][1] + 9), 1.0, MINT, "Neon")
for (x, z), start in ((decks[0], 40), (decks[4], 40), (decks[1], 6), (decks[3], 6)):
    s = 1 if x > 0 else -1; e = (x - s * 8.5, z + 1.5); line("Route", (0, start), e, .7, MINT, "Neon")
for z in range(-14, 36, 12):
    for s in (-1, 1): part("Arrow", (.8, .06, 4), (s * 1.25, .05, z), MINT, "Neon", [0, s * 40, 0], solid=False)
for s in (-1, 1): line("LaneEdge", (s * 13, 44), (s * 13, -28), .45, "#FFCA38")
for k in range(24):
    a = 2 * math.pi * k / 24; part("BlastMark", (3, .06, 1), (17.6 * math.sin(a), .035, PADS[2][3] + 17.6 * math.cos(a)), "#FFCA38", rot=[0, math.degrees(a), 0], solid=False)

# walls -----------------------------------------------------------------------------------------
TINT = ["PanelRust", "PanelRust", "PanelTeal", "PanelMauve", "PanelMauve", "PanelMauve"]
for s in (-1, 1):
    part("WallSide", (1.6, 44, 148), (s * (W + 1.2), 22, -7), "#5A4E5C", quiet=True)
    for i in range(10):
        for j in range(3): model("Panel", TINT[rnd.randrange(6)], s * (W - .1), 7.4 + j * 14.4, NORTH + 7.4 + i * 14.6, -90 * s, [1.42, 1.2, 1])
    for z in (-79, -43, -7, 29, 65): model("Rib", "Rib", s * (W - 1), 0, z, -90 * s); shell("Rib", s * (W - 1), z, 90, 0, 0, (6.4, 40, 8))
part("WallNorth", (164, 15, 1.6), (0, 7.5, NORTH - 1.2), "#5A4E5C", quiet=True)
for i in range(11): model("Panel", TINT[rnd.randrange(6)], -W + 7.3 + i * 14.55, 7.4, NORTH + .2, 0, [1.42, 1.2, 1])
part("WallNorthCap", (164, 1, 3), (0, 15.4, NORTH - .8), "#FFCA38", quiet=True)
part("WallSouth", (164, 44, 1.6), (0, 22, SOUTH + 1.2), "#5A4E5C", quiet=True)
for i in range(11):
    for j in range(3): model("Panel", TINT[rnd.randrange(6)], -W + 7.3 + i * 14.55, 7.4 + j * 14.4, SOUTH - .1, 180, [1.42, 1.2, 1])
part("KeepIn", (164, 60, 2), (0, 45, NORTH - 1.2), "#808080", alpha=1, quiet=True)

# open roof, sign gantry and crane -----------------------------------------------------------------
GANTRY = -77.6                             # behind every capsule, so nothing launches through it
for z in (-79, -43, -7, 29, 65):
    for s in (-1, 1): beam("Roof", (s * 78, 46, z), (s * 68, 51, z), 1.0)
for s in (-1, 1): beam("Ridge", (s * 68, 51, -79), (s * 68, 51, 65), 1.0); beam("SignPost", (s * 66, 51, GANTRY), (s * 66, 64, GANTRY), 1.0)
beam("SignSpan", (-66, 64, GANTRY), (66, 64, GANTRY), 1.1)
part("CompanySign", (72, 12, 1.4), (0, 55, GANTRY), "#23356B", tags=["CompanySign"], quiet=True)
for z in (-6.4, 6.4): part("CompanySignTrim", (73, .8, 1.8), (0, 55 + z, GANTRY), "#FFCA38", "Neon", quiet=True)
for x in (-24, 24): part("SignHanger", (.5, 5, .5), (x, 62, GANTRY), "#20262D", solid=False)
beam("CraneMast", (-60, 0, -64), (-60, 66, -64), 1.3); beam("CraneJib", (-70, 66, -64), (-22, 66, -64), 1.0); shell("Crane", -60, -64, 0, 0, 0, (6, 40, 6))
part("CraneBase", (10, 1.6, 10), (-60, .8, -64), "#FFCA38", "DiamondPlate", quiet=True)
model("HangingCrate", "HangingCrate", -28, 23, -64, 8, tags=["Sway"])

# room pads -------------------------------------------------------------------------------------------
BODY = {"Trolley": (19, 12, 17, 0, -1), "Submarine": (28, 17, 14, 0, -1), "Vending": (25, 26, 12, 0, -1), "Toaster": (22, 17, 14, 0, -1), "Egg": (16, 20, 16, 0, -1)}
cams = {}
for k, (name, asset, x, z, yaw, sy) in enumerate(PADS, 1):
    t = [f"Room{k}"]; model(f"Room{k}_Pad", "Pad", x, 0, z, yaw, PAD_SCALE, t); part(f"Hit_Pad{k}", (PAD_TOP, 22, 22), (x, PAD_TOP / 2, z), "#808080", rot=[0, 0, 90], alpha=1, shape="Cylinder", quiet=True)
    bx, bz = turn(0, -SHIFT, yaw); lift = -min(0, MODELS[asset]["centre"][1] - MODELS[asset]["size"][1] / 2)
    model(f"Room{k}_Capsule", asset, x + bx, PAD_TOP + lift, z + bz, yaw, 1, t + ["Capsule"])
    sx, h, sz, ox, oz = BODY[name]; shell(f"Capsule{k}", x, z, yaw, ox, oz, (sx, h, sz), PAD_TOP)
    dx, dz = decks[k - 1]; model(f"Room{k}_Deck", "Deck", dx, 0, dz, yaw, 1, t); part(f"Room{k}_DeckBase", (14.6, .56, 10.6), (dx, .28, dz), "#20262D", rot=[0, yaw, 0], tags=t + ["BoardingDeck"], quiet=True)
    side = (-1 if x > 0 else 1) * (-1 if k in (1, 5) else 1); cx, cz = turn(side * 9.6, DECK + 1, yaw); model(f"Room{k}_Console", "Console", x + cx, 0, z + cz, yaw + side * -14, .9, t + ["Console"]); sa = yaw + side * -14; q = turn(0, .43, sa); part(f"Room{k}_ConsoleScreen", (4, 2.65, .05), (x + cx + q[0], 3.845, z + cz + q[1]), "#23356B", rot=[-24.06, round(sa, 2), 0], solid=False, tags=t + ["RoomConsole"]); shell(f"Console{k}", x + cx, z + cz, yaw, 0, 0, (2.4, 4, 2.4))
    face = math.degrees(math.atan2(0 - x, 46 - z)); fx, fz = turn(0, 20, yaw)  # clear of the rising capsule
    model(f"Room{k}_Sign", "SignFrame", x + fx, sy, z + fz, round(face, 2), 1, t + ["Hover"]); q = turn(0, .72, face); part(f"Room{k}_Screen", (9.5, 5.1, .12), (x + fx + q[0], sy, z + fz + q[1]), "#23356B", rot=[0, round(face, 2), 0], solid=False, tags=t + ["RoomScreen"])
    cams[f"room{k}"] = dict(pos=[round(v, 2) for v in (x + turn(6, 40, yaw)[0], 9, z + turn(6, 40, yaw)[1])], target=[x, 12, z], fov=62)

# services and dressing -------------------------------------------------------------------------------
model("StallFood", "StallFood", -66, 0, 42, 90); shell("StallFood", -66, 42, 90, 0, 0, (13.4, 11, 4.4)); model("StallPaint", "StallPaint", 66, 0, 42, -90); shell("StallPaint", 66, 42, -90, 0, 0, (13.4, 11, 4.4))
model("CrewBoard", "CrewBoard", -73, 0, -12, 90); shell("CrewBoard", -73, -12, 90, 0, 0, (17, 18, 3)); q = -73 + 1.08; part("CrewScreen", (15, 10, .1), (q, 8, -12), "#23356B", rot=[0, 90, 0], solid=False, tags=["CrewScreen"])
model("Shutter", "Shutter", 77, 0, -12, -90); shell("Shutter", 77, -12, -90, 0, 0, (27, 18, 2.4))
model("FuelTank", "FuelTank", 60, 0, -62, -20); shell("FuelTank", 60, -62, -20, 0, 0, (18, 11, 8))
for a, x, z, yaw, s in (("ScrapA", -36, -71, 10, 1), ("ScrapB", 30, -72, -15, 1), ("ScrapA", 72, -38, 80, .9), ("ScrapB", -72, -42, 95, 1), ("ScrapB", 70, 12, 70, .8), ("ScrapA", -71, 14, 100, .8)):
    model("Scrap", a, x, 0, z, yaw, s); shell("Scrap", x, z, yaw, 0, 0, (11 * s, 4 * s, 7 * s))
for x, z, yaw in ((-27, -74, 0), (46, -73, 40), (70, 27, 200), (-64, -50, 80)): model("Drums", "Drums", x, 0, z, yaw); shell("Drums", x, z, yaw, .4, 0, (7, 4, 5))
for x, z, yaw in ((-70, 28, 30), (55, -44, 100), (27, -64, 10)): model("Tyres", "Tyres", x, 0, z, yaw); shell("Tyres", x, z, yaw, 1, 0, (6, 4, 4))
for x, z in ((-20, -47), (20, -47), (-21, -76), (21, -77), (-58, 26), (60, 30)): model("Cone", "Cone", x, 0, z, rnd.randrange(90)); shell("Cone", x, z, 0, 0, 0, (1.6, 2.6, 1.6))
for x, z, yaw in ((-24, 57, 180), (24, 57, 180), (-54, 58, 180), (54, 58, 180)): model("Bench", "Bench", x, 0, z, yaw); shell("Bench", x, z, yaw, 0, 0, (9, 2.4, 2.4))
model("Robot", "Robot", 17, 0, 30, 20, 1.05, ["Greeter"]); shell("Robot", 17, 30, 0, 0, 0, (2.6, 5, 2.6)); model("Chicken", "Chicken", -10, 0, 24, 60, .8, ["Chicken"])
for x, y, z, yaw in ((-16, 26, -8, 30), (21, 30, 2, -40), (-13, 40, -30, 10)): model("Drone", "Drone", x, y, z, yaw, 1.2, ["Hover"])
for x, y, z, yaw, s in [(x, 50, z, 0, 1.05) for x in (-42.7, 0, 42.7) for z in (32, -8.5)] + [(x, 42, z, 90, .9) for x in (-69, 69) for z in (11, -25)]: model("Bulbs", "BulbString", x, y, z, yaw, s)
for x, z, s, yaw in ((-170, -230, 5, 20), (-90, -300, 6.5, 80), (60, -320, 7, 10), (180, -240, 5.5, 50), (270, -120, 6, 0), (-280, -100, 6, 120), (-20, -380, 5, 200)): model("Mesa", "Mesa", x, 4 * s, z, yaw, [s * 1.4, s, s * 1.2])

lamps = [dict(id=f"Room{k}_Lamp", pos=[round(x + turn(0, 13, yaw)[0], 2), 9, round(z + turn(0, 13, yaw)[1], 2)], color="#FFD9A0", brightness=1.4, range=26) for k, (n, a, x, z, yaw, sy) in enumerate(PADS, 1)]
lamps += [dict(id="FoodLamp", pos=[-63, 9, 42], color="#FFB45C", brightness=1.6, range=20), dict(id="PaintLamp", pos=[63, 9, 42], color="#FFB45C", brightness=1.6, range=20), dict(id="BoardLamp", pos=[-66, 12, -12], color="#7FB4FF", brightness=1.2, range=22), dict(id="ShutterLamp", pos=[70, 12, -12], color="#FFCA38", brightness=1.2, range=22)]
cams |= {"spawn": dict(pos=[0, 9, 59], target=[0, 11, -20], fov=70), "eye": dict(pos=[0, 4.5, 46], target=[0, 10, -30], fov=70), "back": dict(pos=[10, 14, -40], target=[0, 10, 60], fov=70), "west": dict(pos=[-30, 9, 50], target=[-70, 9, 0], fov=65), "east": dict(pos=[30, 9, 50], target=[72, 9, 0], fov=65), "aerial": dict(pos=[95, 105, 125], target=[0, 0, -15], fov=55)}
plan = dict(draft=1, name="ScrapyardLobby", size=[900, 900], center=[0, -60], spawn=[0, 3.5, 46], lighting=dict(time=17.45, brightness=2.1, ambient="#927088", sky="#F29A7C", fog=dict(color="#E89A8A", start=260, end=1100)),
            lights=lamps, cameras=cams, asset_dirs=["../../assets/.local/Scrapyard/draft_assets"], reach=dict(targets=[[round(x, 2), 1, round(z, 2)] for x, z in decks] + [[-61, 1, 42], [61, 1, 42], [-66, 1, -12], [68, 1, -12]], clearance=6, no_jump=True), pieces=P)
(HERE / "draft.json").write_text(json.dumps(plan, indent=1) + "\n", newline="\n")
tri = sum(MODELS[p["asset"]]["tris"] for p in P if "asset" in p)
print(len(P), "pieces", sum("asset" in p for p in P), "models", tri, "triangles", "decks", [(round(x, 1), round(z, 1)) for x, z in decks])

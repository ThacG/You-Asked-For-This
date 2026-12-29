"""Write draft.json for the plain Boss's Desk layout, and print the planned distances.

Studs, Y up, north -Z. The plaza centre is the origin. Usage: python build_plan.py
"""
import json
import math
import pathlib

HERE = pathlib.Path(__file__).parent
SPEED, EYE = 16, 4.5
SPAWN = (0, -10)                       # players face north, towards the capsules
PLAZA_R, PLAZA_Y, STEP = 44, 4, 2      # one-stud steps ring the plaza, low enough to see the pads
MUG, MUG_R, MUG_H = (0, 24), 14, 36
RING, PAD = 90, (14, 12)
DESK = (-130, 130, -122, 108)          # play area: west, east, north, south
# name, degrees clockwise from north, (width, depth, height)
CAPSULES = [("Stapler", -60, (24, 16, 14)), ("Alarm clock", -30, (20, 14, 24)), ("Lunchbox", 0, (24, 16, 14)),
            ("Tape dispenser", 30, (24, 16, 16)), ("Snow globe", 60, (22, 22, 22))]
# name, centre, size x z, deck height
PLACES = {"Bonsai": ((-100, 24), (52, 52), 16), "Monitor": ((-46, 80), (56, 28), 14),
          "PencilCup": ((52, 80), (44, 30), 12), "Drawer": ((103, 22), (38, 56), 4)}
# name, start x z height, end x z height, width
BRIDGES = [("RulerBridge", (-42, 11, PLAZA_Y), (-76, 18, 16), 12, "#E9C46A"), ("MonitorRamp", (-25, 35, PLAZA_Y), (-37, 67, 14), 14, "#E9C46A"),
           ("ShopRamp", (26, 34.5, PLAZA_Y), (42, 66, 12), 14, "#F29AC0"), ("DrawerRamp", (42.5, 9, PLAZA_Y), (85, 14, 4), 12, "#F29AC0")]
P = []


def polar(r, deg):
    a = math.radians(deg)
    return r * math.sin(a), -r * math.cos(a)


def pad_radius(size):
    return RING - size[1] / 2 - 1 - PAD[1] / 2


def part(i, size, pos, color, rot=None, shape="Block", solid=True, alpha=0, tags=None, quiet=False, material="SmoothPlastic"):
    d = dict(id=i, part=shape, size=[round(s, 3) for s in size], pos=[round(p, 3) for p in pos], color=color, material=material)
    if rot:
        d["rot"] = [round(r, 3) for r in rot]
    if alpha:
        d["transparency"] = alpha
    if tags:
        d["tags"] = tags
    if not solid:
        d["collide"] = False
    if quiet or not solid:
        d["ignore"] = ["overlap", "float"] + ([] if solid else ["reach"])
    P.append(d)


def disc(i, at, r, y0, h, color, **k):
    part(i, (h, 2 * r, 2 * r), (at[0], y0 + h / 2, at[1]), color, (0, 0, 90), "Cylinder", **k)


def block(i, at, w, d, y0, h, color, yaw=0, **k):
    part(i, (w, h, d), (at[0], y0 + h / 2, at[1]), color, (0, yaw, 0) if yaw else None, **k)


def ramp(i, a, b, width, color):
    """Slab whose top surface runs from a to b, given as x, z, height."""
    dx, dz, dy = b[0] - a[0], b[1] - a[1], b[2] - a[2]
    run = math.hypot(dx, dz)
    pitch, yaw = math.atan2(dy, run), math.atan2(-dx, -dz)
    t = 1.0
    mid = [(a[0] + b[0]) / 2, (a[2] + b[2]) / 2, (a[1] + b[1]) / 2]
    nx, ny, nz = -math.sin(pitch) * dx / run, math.cos(pitch), -math.sin(pitch) * dz / run
    part(i, (width, t, math.hypot(run, dy)), (mid[0] - nx * t / 2, mid[1] - ny * t / 2, mid[2] - nz * t / 2), color,
         (math.degrees(pitch), math.degrees(yaw), 0), quiet=True)


def capsules():
    for k, (name, deg, (w, d, h)) in enumerate(CAPSULES, 1):
        yaw, tag, base = -deg, f"Room{k}", 0.6
        x, z = polar(RING, deg)
        px, pz = polar(pad_radius((w, d, h)), deg)
        block(f"{tag}_Pad", (px, pz), *PAD, 0.05, 0.4, "#65F5BE", yaw, tags=[tag, "BoardingDeck"], quiet=True)
        block(f"{tag}_Base", (x, z), w, d, 0, base, "#20262D", yaw, tags=[tag], quiet=True)

        def bit(n, lx, lz, bw, bd, y, bh, color, shape="Block", rot=(0, 0, 0), **kw):
            a = math.radians(yaw)
            at = (x + lx * math.cos(a) + lz * math.sin(a), base + y + bh / 2, z - lx * math.sin(a) + lz * math.cos(a))
            part(f"{tag}_{n}", (bw, bh, bd), at, color, (rot[0], yaw + rot[1], rot[2]), shape, tags=[tag, "Capsule"], quiet=True, **kw)

        if k == 1:
            bit("Body", 0, 0, w, d, 0, 8, "#D9483B")
            bit("Jaw", -1, 0, w - 2, d - 5, 9.5, 4, "#B5382E", rot=(0, 0, 6))
        elif k == 2:
            bit("Body", 0, 0, d - 2, 20, 0, 20, "#D9483B", "Cylinder", (0, 90, 0))
            for s in (-1, 1):
                bit(f"Bell{s + 1}", s * 6.5, 0, 6.5, 6.5, 17, 6.5, "#EFB53A", "Ball")
        elif k == 3:
            bit("Body", 0, 0, w, d, 0, 11, "#398AFF")
            bit("Handle", 0, 0, 9, 2, 11, 2.4, "#20262D")
        elif k == 4:
            bit("Body", 0, 0, w, d, 0, 8, "#3F9A5C")
            bit("Roll", -2, 0, 8, 14, 1.5, 14, "#EFE6D2", "Cylinder", (0, 90, 0))
        else:
            bit("Foot", 0, 0, 20, 20, 0, 3, "#7A4B2E")
            bit("Globe", 0, 0, 20, 20, 1.4, 20, "#BFE6FF", "Ball", alpha=0.35)
        front = d / 2 + (0.1 if k != 2 else -0.9)
        bit("Door", 0, front, 9, 0.4, 0, 8, "#FFD98A", solid=False)
        block(f"{tag}_Sign", polar(RING - d / 2 - 1.2, deg), 8, 0.6, h + 2.5, 3.6, "#23356B", yaw, solid=False, tags=[tag, "RoomScreen"])


def plaza():
    for k in range(PLAZA_Y):
        disc(f"PlazaStep{k + 1}", (0, 0), PLAZA_R + STEP * (PLAZA_Y - 1 - k), k, 1, "#C98F55" if k == PLAZA_Y - 1 else ("#E8C58F", "#D8B27A")[k % 2], quiet=True)
    disc("Pool", MUG, 19, PLAZA_Y, 0.06, "#4FB8B0", solid=False)
    disc("Mug", MUG, MUG_R, PLAZA_Y, MUG_H, "#F5F0E4", quiet=True)
    disc("Coffee", MUG, MUG_R - 1.5, PLAZA_Y + MUG_H, 0.1, "#4A2C1B", solid=False)
    for i, (x, y, w, h) in enumerate(((-4, 25, 2, 4), (4, 25, 2, 4), (0, 19, 8, 1.4))):
        block(f"Face{i}", (x, MUG[1] - MUG_R - (0.1 if x == 0 else -0.5)), w, 0.5, y, h, "#20262D", solid=False)
    n = 20                               # balcony stair: open at the front so the face stays visible
    for k in range(n):
        a = -(48 + k * 264 / (n - 1))    # starts on the west side and passes under the handle
        x, z = polar(16.6, a)
        block(f"Balcony{k + 1:02}", (MUG[0] + x, MUG[1] + z), 5.4, 5, PLAZA_Y + k, 1, "#A8703F", -a, quiet=True)


def places():
    (x, z), (w, _), y = PLACES["Bonsai"]
    disc("BonsaiPot", (x, z), w / 2, 0, y, "#5C6670", quiet=True)
    disc("BonsaiGrass", (x, z), w / 2 - 1.5, y, 0.1, "#4E8F57", quiet=True)
    disc("BonsaiTrunk", (x - 10, z + 6), 3.5, y, 22, "#6B4630", quiet=True)
    for i, (dx, dz, h, r) in enumerate(((-10, 6, 34, 15), (4, 0, 29, 9), (-20, -6, 28, 9))):
        part(f"BonsaiLeaves{i}", (2 * r, 2 * r, 2 * r), (x + dx, y + h - 6, z + dz), "#3F7F4F", shape="Ball", quiet=True)
    (x, z), (w, d), y = PLACES["Monitor"]
    block("MonitorDeck", (x, z), w, d, 0, y, "#8C7A66", quiet=True)
    block("MonitorBody", (x, z + 8), 46, 12, y, 40, "#D6CDBB", quiet=True)
    block("MonitorScreen", (x, z + 1.8), 38, 0.4, y + 9, 27, "#398AFF", solid=False)
    (x, z), (w, d), y = PLACES["PencilCup"]
    block("ShopDeck", (x, z), w, d, 0, y, "#6F6A8C", quiet=True)
    cx = x + 2                           # walk-in cup: raised floor, three steps, side and back walls, counter
    block("ShopFloor", (cx, z + 3.1), 18.4, 21, y, 3.1, "#C98F55", quiet=True)
    for i in range(3):
        block(f"ShopStep{i}", (cx, z - 10 + i * 0.95), 9, 1.2, y, 0.95 * (i + 1), "#F5F0E4", quiet=True)
    for s in (-1, 1):
        block(f"ShopWall{s + 1}", (cx + s * 10.6, z + 5), 2.4, 20, y, 20, "#9AA3B5", quiet=True)
    block("ShopBack", (cx, z + 14.6), 23, 1.4, y, 22, "#9AA3B5", quiet=True)
    block("ShopCounter", (cx, z + 7.6), 9.6, 3, y + 3.1, 3.3, "#F5F0E4", quiet=True)
    for i, (px, pz) in enumerate(((35, 72), (37, 88))):
        block(f"ShopStock{i}", (px, pz), 7, 7, y, 5, "#A8703F", quiet=True)
    (x, z), (w, d), y = PLACES["Drawer"]
    block("DrawerFloor", (x, z), w, d, 0, y, "#A8703F", quiet=True)
    block("DrawerBack", (x + w / 2 - 1, z), 2, d, y, 14, "#8A5A3B", quiet=True)
    for s in (-1, 1):
        block(f"DrawerSide{s + 1}", (x, z + s * (d / 2 - 1)), w, 2, y, 9, "#8A5A3B", quiet=True)
    block("DrawerBench", (x + 14.2, z + 4), 7, 35, y, 3.45, "#C98F55", quiet=True)
    disc("DrawerTable", (x - 3, z - 1), 4.7, y, 3.6, "#F5F0E4", quiet=True)
    block("DrawerPress", (x - 8, z - 20), 10, 6, y, 7.8, "#3E7C86", quiet=True)
    block("DrawerCrates", (x - 10, z + 19.5), 8, 5, y, 3.6, "#A8703F", quiet=True)
    block("DrawerBarrels", (x + 3.3, z + 18.3), 5.4, 5.4, y, 3.8, "#3E7C86", quiet=True)
    for a in BRIDGES:
        ramp(*a)


def dressing():
    for i in range(4):                  # keyboard: two rows of rising keys
        for j in range(2):
            block(f"Key{i}{j}", (-120 + i * 11 + j * 2, -20 + j * 10), 9, 8, 0, 2 + i + 2 * j, "#6F7C8C", quiet=True)
    for i, (x, z, h) in enumerate(((88, -22, 1), (99, -18, 2), (110, -22, 3), (120, -17, 4.5))):
        block(f"StickyPad{i}", (x, z), 10, 10, 0, h, ("#FFE27A", "#F29AC0", "#65C8F5", "#FF9F6B")[i], i * 8, quiet=True)
    block("MousePad", (0, 88), 26, 26, 0, 0.4, "#4B4F8C", quiet=True)
    part("Mouse", (10, 5, 14), (-2, 2.9, 86), "#D6CDBB", quiet=True)
    for s in (-1, 1):                   # north corners and the low edge behind the capsules
        block(f"CornerBook{s + 1}a", (s * 106, -96), 34, 26, 0, 5, "#5B4A8C", s * 12, quiet=True)
        block(f"CornerBook{s + 1}b", (s * 108, -98), 28, 20, 5, 4, "#D9703B", s * -6, quiet=True)
        block(f"CornerBlock{s + 1}", (s * 78, -100), 12, 8, 0, 5, "#F2C6C0", s * 30, quiet=True)
        block(f"NorthPen{s + 1}", (s * 42, -114), 62, 4, 0, 4, ("#398AFF", "#D9483B")[s > 0], s * -4, quiet=True)
        for i, (z, d, h, c) in enumerate(((-62, 34, 9, "#5B4A8C"), (-28, 28, 15, "#3E7C86"), (20, 58, 7, "#B5573E"), (72, 38, 17, "#7A5BA8"))):
            deep = (26, 22, 28, 26)[i]
            block(f"EdgeBook{s + 1}{i}", (s * (129 + deep / 2), z), deep, d, 0, h, c, quiet=True)
        block(f"SouthBook{s + 1}", (s * 60, 112), 92, 12, 0, 8 + 3 * s, "#3E7C86", quiet=True)
        block(f"SouthNotes{s + 1}", (s * 100, 84), 18, 18, 0, 3 + s, "#FFE27A", 15 * s, quiet=True)
        block(f"Paper{s + 1}", (s * 62, 36), 20, 26, 0, 0.1, "#F5F0E4", s * 14, solid=False)
    # lamp: base in the south-east corner, head over the plaza and clear of every launch
    disc("LampBase", (122, 92), 9, 0, 3, "#B58A3C", quiet=True)
    for n, a, b in (("LampArmLow", (122, 3, 92), (128, 78, 74)), ("LampArmHigh", (128, 78, 74), (34, 104, 38))):
        L = math.dist(a, b)
        dx, dy, dz = (q - p for p, q in zip(a, b))
        part(n, (L, 2.4, 2.4), [(p + q) / 2 for p, q in zip(a, b)], "#B58A3C",
             (0, math.degrees(math.atan2(-dz, dx)), math.degrees(math.asin(dy / L))), "Cylinder", solid=False)
    part("LampHead", (12, 40, 40), (28, 98, 36), "#D9A94A", (0, 0, 90), "Cylinder", solid=False)


def room():
    w, e, n, s = DESK
    block("Desk", (0, 0), 560, 380, -8, 8, "#8A5A3B", material="Wood", quiet=True)
    block("OfficeFloor", (0, -160), 1100, 760, -232, 4, "#2B2438", solid=False)
    block("OfficeWall", (0, -470), 1100, 8, -230, 620, "#2B2438", solid=False)
    for i in range(4):
        block(f"Window{i}", (-330 + i * 220, -465), 190, 2, -20, 330, "#7D63C9", solid=False)
    block("ChairBack", (165, -300), 120, 30, -30, 170, "#191521", solid=False)
    block("ChairSeat", (165, -262), 140, 90, -90, 26, "#191521", solid=False)
    cx, cz = (w + e) / 2, (n + s) / 2
    for i, at, a, b in (("KeepN", (cx, n), e - w, 1), ("KeepS", (cx, s), e - w, 1), ("KeepW", (w, cz), 1, s - n), ("KeepE", (e, cz), 1, s - n)):
        block(i, at, a, b, 0, 70, "#808080", alpha=1, quiet=True)


def corners(at, w, d, yaw):
    a = math.radians(yaw)
    return [(at[0] + lx * w / 2 * math.cos(a) + lz * d / 2 * math.sin(a), at[1] - lx * w / 2 * math.sin(a) + lz * d / 2 * math.cos(a))
            for lx, lz in ((-1, -1), (1, -1), (1, 1), (-1, 1))]


def gap(a, b):
    def seg(p, q, r):
        vx, vz = r[0] - q[0], r[1] - q[1]
        t = max(0, min(1, ((p[0] - q[0]) * vx + (p[1] - q[1]) * vz) / (vx * vx + vz * vz)))
        return math.hypot(p[0] - q[0] - t * vx, p[1] - q[1] - t * vz)
    return min(seg(p, q[i], q[(i + 1) % 4]) for o, q in ((a, b), (b, a)) for p in o for i in range(4))


def report():
    bodies = [corners(polar(RING, deg), w, d, -deg) for _, deg, (w, d, _) in CAPSULES]
    print("capsule gaps", [round(gap(a, b), 1) for a, b in zip(bodies, bodies[1:])])
    for name, deg, size in CAPSULES:
        p, c = polar(pad_radius(size), deg), polar(RING, deg)
        d = math.dist(SPAWN, p)
        look = math.degrees(math.atan2(c[0] - SPAWN[0], SPAWN[1] - c[1]))
        print(f"{name}: {d:.0f} studs, {d / SPEED:.1f} s, {look:+.0f} deg from straight ahead")
    for name, (at, _, _) in PLACES.items():
        print(f"{name}: about {math.dist(SPAWN, at) / SPEED:.1f} s in a straight line")


def main():
    room(), plaza(), capsules(), places(), dressing()
    targets = [f"Room{k}_Pad" for k in range(1, 6)] + [[-92, 17, 14], [-46, 15, 72], [44, 13, 66], [98, 5, 14], [2, 1, 72], "Balcony20"]
    sx, sz = SPAWN
    cams = {"spawn": dict(pos=[sx, PLAZA_Y + 8, sz + 11], target=[0, 9, -90], fov=70),
            "behind": dict(pos=[0, PLAZA_Y + 9, -36], target=[0, 24, 40], fov=70),
            "terrace": dict(pos=[-34, 7, -52], target=[30, 9, -92], fov=70),
            "plan": dict(pos=[0, 420, -5.99], target=[0, 0, -6], fov=36),
            "aerial": dict(pos=[0, 170, 190], target=[0, 0, -20], fov=55),
            "south": dict(pos=[40, 60, -110], target=[0, 10, 40], fov=65)}
    plan = dict(draft=1, name="BossDeskLobby", size=[1200, 1000], center=[0, -100], spawn=[sx, PLAZA_Y + 3.5, sz],
                lighting=dict(time=15, brightness=2, ambient="#8A7F9C", sky="#5B4A8C"), cameras=cams,
                reach=dict(targets=targets, clearance=6, no_jump=True), pieces=P)
    (HERE / "draft.json").write_text(json.dumps(plan, indent=1) + "\n", newline="\n")
    plan["pieces"] = [p for p in P if not p["id"].startswith(("Lamp", "Keep"))]   # overhead picture without the lamp in the way
    (HERE / "out").mkdir(exist_ok=True)
    (HERE / "out/plan_view.json").write_text(json.dumps(plan), newline="\n")
    report()
    print(len(P), "pieces")


if __name__ == "__main__":
    main()

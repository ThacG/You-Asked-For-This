"""The three concepts for the party screen, built from separate layers in PhotoCraft.

    python scripts/art/party_concepts.py phone seats blanks       makes source/Party_*.pcraft and export/Party_*.png in the art folder

The drawn pieces are in its parts folder. What each concept is and which layers it has: docs/ui/PARTY_CONCEPTS.md."""
import math
import sys

from photocraft import Canvas

IVORY, SAND, INK, SLATE = "#EFE6D2", "#CDBF9F", "#20262D", "#4B565F"
MINT, MINT_D, SUN, SUN_D, ORANGE, ORANGE_D, RED, NAVY = "#65F5BE", "#1F8C68", "#FFCA38", "#B57E10", "#FF8A2A", "#A9470B", "#C92F2F", "#0E1626"
FRIENDS = [("PUBLIC", "Anyone on the desk"), ("FRIENDS", "Friends of the host"), ("PRIVATE", "Invite only")]


def dots(x, y, w, h, step, size, inside=lambda px, py: 1.0):
    """Printed dots as one path. inside gives the size of each dot, from 0 to 1."""
    found, k, row = [], 0.5523, 0
    py = y
    while py < y + h:
        px = x + (row % 2) * step / 2
        while px < x + w:
            r = size * inside(px, py)
            if r > 0.6:
                c = r * k
                found.append([{"anchor": [px, py - r], "in": [px - c, py - r], "out": [px + c, py - r]}, {"anchor": [px + r, py], "in": [px + r, py - c], "out": [px + r, py + c]},
                              {"anchor": [px, py + r], "in": [px + c, py + r], "out": [px - c, py + r]}, {"anchor": [px - r, py], "in": [px - r, py + c], "out": [px - r, py - c]}])
            px += step
        py, row = py + step / 2, row + 1
    return found


def print_dots(c, name, found, fill, **more):
    """PhotoCraft 0.25 stops when one path has about a thousand parts, so a field of dots is several layers."""
    for start in range(0, len(found), 240):
        c.shape(f"{name} {start // 240 + 1}", curves=found[start:start + 240], fill=fill, **more)


def person(c, name, x, y, size, color, **more):
    """A head and shoulders, standing on y."""
    r = size * 0.24
    body = [{"anchor": [x - size * .4, y], "in": [x - size * .4, y], "out": [x - size * .4, y - size * .52]}, {"anchor": [x, y - size * .5], "in": [x - size * .22, y - size * .5], "out": [x + size * .22, y - size * .5]},
            {"anchor": [x + size * .4, y], "in": [x + size * .4, y - size * .52], "out": [x + size * .4, y]}]
    head = dots(x, y - size * .76, 1, 1, 1000, r)
    return c.shape(name, fill=color, curves=[body] + head, **more)


def lock(c, name, x, y, size, color, **more):
    c.shape(name + " bow", rect=(x - size * .27, y - size * .55, size * .54, size * .7), radius=size * .27, line=(size * .13, color))
    return c.shape(name, rect=(x - size * .4, y - size * .12, size * .8, size * .6), radius=size * .1, fill=color, **more)


def tick(c, name, x, y, size, color, width):
    s = size / 2
    return c.shape(name, points=[(x - s, y + .05 * s), (x - .62 * s, y - .35 * s), (x - .22 * s, y + .1 * s), (x + .66 * s, y - .75 * s), (x + s, y - .36 * s), (x - .2 * s, y + .85 * s)], fill=color)


def tape(c, words, x, y, size=26, turn=0, fill=INK, color="#FFFFFF"):
    """A strip from a label maker. x is its left edge, y its middle."""
    from photocraft import outline
    w = outline("Montserrat-Bold", words, size, 3)[1] + size * 1.3
    h = size * 1.6
    c.shape("Label " + words, rect=(x, y - h / 2, w, h), radius=4, fill=fill, turn=turn, shadow=dict(distance=4, size=5, opacity=50), inner=dict(distance=2, size=1, opacity=22, color="#FFFFFF", blend="normal"))
    a = math.radians(turn)
    off = size * .36
    c.letters(words, words, x + w / 2 - off * math.sin(a), y + off * math.cos(a), size, color, "Montserrat-Bold", "center", turn, 3)
    return w


# ---------------------------------------------------------------- A · The big red phone
def phone():
    c = Canvas(1920, 1080)
    with c.group("World behind"):
        c.art("Desk, out of focus", "parts/world.png", (960, 540), 1920)
        c.shape("Dim", rect=(0, 0, 1920, 1080), fill="#0B1430", opacity=.66)
        rays = []
        for i in range(16):
            a, b = math.radians(i * 22.5 + 4), math.radians(i * 22.5 + 13)
            rays.append([[960, 590], [960 + 1500 * math.cos(a), 590 + 1500 * math.sin(a)], [960 + 1500 * math.cos(b), 590 + 1500 * math.sin(b)]])
        c.shape("Ringing rays", curves=rays, fill="#3C63C9", opacity=.22)
        print_dots(c, "Printed dots", dots(0, 640, 1920, 440, 36, 13, lambda x, y: max(0, (y - 640) / 440)), "#0B1430", opacity=.55)
    s, left, top = 1500 / 1272, 190, 280
    at = lambda x, y: (left + x * s, top + y * s)
    with c.group("Phone"):
        c.shape("Shadow on the desk", rect=(230, 985, 1420, 80), kind="ellipse", fill="#050912", opacity=.6)
        c.art("Cord", "parts/cord.png", (748, 322), 960)
        c.art("Phone body", "parts/phone.png", (left + 750, top + 325 * s), 1500, shadow=dict(distance=26, size=34, opacity=65))
    with c.group("Crew size dial"):
        cx, cy = at(274, 333)
        R = 158
        c.shape("Dial plate", rect=(cx - R, cy - R, 2 * R, 2 * R), kind="ellipse", fill=IVORY, line=(5, NAVY), shadow=dict(distance=8, size=8, opacity=70), fade=dict([("from", "#CFC2A2"), ("to", "#FBF5E6"), ("angle", 90)]))
        for i, a in enumerate((-150, -100, -50, 0)):
            hx, hy, on = cx + 107 * math.cos(math.radians(a)), cy + 107 * math.sin(math.radians(a)), i == 2
            c.shape(f"Hole {i + 1}", rect=(hx - 40, hy - 40, 80, 80), kind="ellipse", fill=SUN if on else INK, line=(5, NAVY), inner=dict(distance=5, size=5, opacity=10 if on else 80))
            c.letters(f"Number {i + 1}", str(i + 1), hx, hy + 17, 46, INK if on else IVORY, align="center")
        c.shape("Hub", rect=(cx - 53, cy - 53, 106, 106), kind="ellipse", fill=MINT, line=(5, NAVY), inner=dict(distance=-6, size=1, opacity=25))
        c.letters("Crew count", "3", cx, cy + 26, 72, INK, align="center")
        for i in range(4):
            person(c, f"Crew member {i + 1}", cx - 66 + i * 44, cy + 124, 44, INK if i < 3 else "#C4B795")
        stop = [(cx + 152, cy + 62), (cx + 98, cy + 92), (cx + 108, cy + 118), (cx + 166, cy + 92)]
        c.shape("Finger stop", points=stop, fill="#B9C3CB", line=(5, NAVY), shadow=dict(distance=5, size=4, opacity=60))
        tape(c, "CREW SIZE", cx - 92, cy + 208, 27, -2)
    with c.group("Who can join"):
        x0, y0 = at(452, 180)
        x1, y1 = at(1126, 524)
        tape(c, "WHO CAN JOIN?", x0 + 22, y0 + 40, 27, 0, "#3C63C9")
        w, gap = 243, 11
        for i, (name, line) in enumerate(FRIENDS):
            on, x, y = i == 1, x0 + 24 + i * (w + gap), y0 + 84
            push = 8 if on else 0
            c.shape(f"{name} key bed", rect=(x, y, w, 176), radius=14, fill="#070B12")
            c.shape(f"{name} key side", rect=(x + 5, y + 5 + push, w - 10, 163 - push), radius=12, fill=SUN_D if on else "#A3967A", line=(4, NAVY))
            c.shape(f"{name} key face", rect=(x + 5, y + 5 + push, w - 10, 146 - push), radius=12, fill=SUN if on else IVORY, line=(4, NAVY), inner=dict(distance=4, size=0, opacity=65, color="#FFFFFF", blend="normal"))
            c.shape(f"{name} lamp", rect=(x + w - 44, y + 18 + push, 24, 24), kind="ellipse", fill=MINT if on else "#5D625F", line=(4, NAVY), glow=dict(color=MINT, opacity=90, size=16) if on else None)
            iy = y + 66 + push
            if i == 0:
                for n, dx in enumerate((-34, 34, 0)):
                    person(c, f"{name} person {n + 1}", x + w / 2 + dx, iy, 46 if n < 2 else 56, SLATE if n < 2 else INK)
            elif i == 1:
                person(c, f"{name} person", x + w / 2 - 14, iy, 56, INK)
                tick(c, f"{name} tick", x + w / 2 + 32, iy - 22, 34, INK, 8)
            else:
                lock(c, f"{name} lock", x + w / 2, iy - 24, 50, INK)
            c.letters(f"{name} name", name, x + w / 2, y + 106 + push, 36, INK, align="center", wide=w - 40)
            c.text(f"{name} hint", line, x + w / 2, y + 134 + push, 18, INK if on else SLATE, 700, "center")
    with c.group("Buttons"):
        y = y0 + 280
        c.shape("Back side", rect=(x0 + 24, y, 170, 104), radius=14, fill="#0A0E15", line=(4, "#05070B"))
        c.shape("Back face", rect=(x0 + 24, y, 170, 90), radius=14, fill=SLATE, line=(4, "#05070B"), inner=dict(distance=4, size=0, opacity=30, color="#FFFFFF", blend="normal"))
        c.letters("Back", "BACK", x0 + 109, y + 60, 38, IVORY, align="center")
        bx, bw = x0 + 212, x1 - x0 - 236
        c.shape("Create side", rect=(bx, y, bw, 104), radius=14, fill=ORANGE_D, line=(4, "#05070B"))
        c.shape("Create face", rect=(bx, y, bw, 90), radius=14, fill=ORANGE, line=(4, "#05070B"), inner=dict(distance=5, size=0, opacity=55, color="#FFFFFF", blend="normal"), fade=dict([("from", "#F2690E"), ("to", "#FFA23C"), ("angle", 90)]))
        c.letters("Create", "CREATE PARTY", bx + bw / 2 - 30, y + 64, 52, "#FFFFFF", align="center", line=(9, "#5A2404", {"align": "outside"}))
        ax = bx + bw - 62
        c.shape("Create arrow", points=[(ax - 22, y + 22), (ax + 4, y + 45), (ax - 22, y + 68), (ax - 6, y + 68), (ax + 22, y + 45), (ax - 6, y + 22)], fill="#FFFFFF")
    with c.group("Title"):
        bubble = [{"anchor": p, "in": p, "out": p} for p in ([1296, 246], [1232, 262], [1284, 200], [1278, 62], [1318, 36], [1822, 24], [1866, 56], [1876, 226], [1836, 262], [1356, 272])]
        c.shape("Speech plate shadow", curves=[[{k: [v[0] + 12, v[1] + 14] for k, v in p.items()} for p in bubble]], fill=NAVY)
        c.shape("Speech plate", curves=[bubble], fill="#FFFDF4", line=(8, NAVY))
        print_dots(c, "Speech dots", dots(1316, 184, 545, 70, 15, 5.2, lambda x, y: max(0, min(1, (y - 176) / 80)) * (1 if y < 250 and x < 1852 else 0)), "#F7B9A8")
        c.letters("Title", "CREW UP!", 1574, 166, 122, RED, align="center", turn=-1.5, line=(10, NAVY, {"align": "outside"}), shadow=dict(distance=8, size=0, opacity=100, color=NAVY))
        c.letters("Capsule", "LINE 3: STICKY SITUATION", 1576, 226, 30, INK, align="center", turn=-1.5)
    with c.group("Handset in front"):
        c.art("Handset", "parts/receiver.png", (748, 322), 960, shadow=dict(distance=34, size=26, opacity=60))
    with c.group("Clock note"):
        c.shape("Note", rect=(1600, 800, 196, 184), fill="#FFE27A", turn=6, shadow=dict(distance=12, size=14, opacity=55), fade=dict([("from", "#F6C93F"), ("to", "#FFE98E"), ("angle", 90)]))
        c.text("Note line", "Hangs up in", 1702, 868, 24, INK, 700, "center")
        c.letters("Clock", "0:24", 1696, 940, 70, RED, align="center", turn=6)
        c.shape("Pin", rect=(1688, 786, 34, 34), kind="ellipse", fill=MINT, line=(4, NAVY), shadow=dict(distance=6, size=5, opacity=60))
    return c, "Party_A_Phone"


# ---------------------------------------------------------------- B · Room for four
def seats():
    c = Canvas(1920, 1080)
    with c.group("Capsule"):
        c.art("Lunchbox cabin", "parts/raw_cabin.png", (960, 540), 1920)
        c.shape("Floor shade", rect=(0, 780, 1920, 300), fill={"gradient": {"stops": [[0, "#05070C"], [1, "#05070C"]], "angle": 90, "opacityStops": [[0, .95], [.6, .5], [1, 0]]}})
    with c.group("Doorway"):
        c.art("Friends rope", "parts/door_friends.png", (1562, 690), 352, shadow=dict(distance=10, size=14, opacity=55))
    middles = (264, 576, 885, 1191)
    state = [("YOU", SUN), ("OPEN", MINT), ("OPEN", MINT), ("TAKEN", "#A9B0B5")]
    with c.group("Crew"):
        c.art("Worker, stands for the live avatar", "parts/worker.png", (272, 652), 250, shadow=dict(distance=6, size=14, opacity=50))
        c.art("Chicken", "parts/chicken.png", (1206, 706), 516, shadow=dict(distance=8, size=20, opacity=55))
    with c.group("Seat plates"):
        for i, (x, (word, color)) in enumerate(zip(middles, state)):
            w = 262 if i < 3 else 330
            c.shape(f"Plate {i + 1} edge", rect=(x - w / 2, 800, w, 82), radius=12, fill="#0B0F16", shadow=dict(distance=10, size=14, opacity=70))
            c.shape(f"Plate {i + 1}", rect=(x - w / 2, 794, w, 78), radius=12, fill=INK, line=(3, color), inner=dict(distance=3, size=0, opacity=20, color="#FFFFFF", blend="normal"))
            c.shape(f"Plate {i + 1} number back", rect=(x - w / 2 + 10, 804, 62, 58), radius=8, fill=color)
            c.letters(f"Seat {i + 1}", str(i + 1), x - w / 2 + 41, 851, 48, INK, "FredokaOne-Regular", "center")
            c.letters(f"Seat {i + 1} state", ("YOU", "OPEN", "OPEN", "CHICKEN")[i], x - w / 2 + 88, 835, 30, color, "FredokaOne-Regular")
            c.text(f"Seat {i + 1} hint", ("Host", "Tap to close", "Tap to close", "Tap to evict")[i], x - w / 2 + 88, 859, 19, "#C9CFD3", 700)
    with c.group("Door lamp"):
        c.shape("Lamp plate", rect=(1404, 196, 316, 74), radius=10, fill="#0D1118", line=(5, "#7A6A55"), shadow=dict(distance=8, size=10, opacity=60))
        c.text("Lamp line", "DOOR SHUTS", 1422, 242, 23, "#FFB45C", 800)
        c.letters("Clock", "0:24", 1702, 249, 46, SUN, "FredokaOne-Regular", "right", glow=dict(color="#FF9A2E", opacity=70, size=14))
    with c.group("Luggage tag"):
        for shift, color in ((0, "#7C5B36"), (-3, "#C79A62")):
            c.shape("String", curves=[[{"anchor": [735, 40 + shift], "in": [735, 40 + shift], "out": [690, 120]}, {"anchor": [642, 172 + shift], "in": [690, 170], "out": [690, 178]}, {"anchor": [743, 42 + shift], "in": [700, 126], "out": [743, 42 + shift]}]], line=(6, color))
        a = math.radians(-4)
        put = lambda x, y: (360 + x * math.cos(a) - y * math.sin(a), 200 + x * math.sin(a) + y * math.cos(a))
        for name, grow, down, color in (("Tag edge", 5, 9, "#A38E63"), ("Tag", 0, 0, IVORY)):
            pts = [(-300 - grow, -104 - grow), (250, -104 - grow), (322 + grow, -46), (322 + grow, 46), (250, 104 + grow), (-300 - grow, 104 + grow)]
            c.shape(name, points=[(put(*p)[0], put(*p)[1] + down) for p in pts], fill=color, shadow=dict(distance=18, size=22, opacity=60) if down else None, line=None if down else (3, "#FFF9EA"))
        c.shape("Tag hole", rect=(put(286, 0)[0] - 17, put(286, 0)[1] - 17, 34, 34), kind="ellipse", fill="#2A2118", line=(7, "#B8873B"))
        c.letters("Title", "CREW UP!", *put(-20, 26), 112, INK, "FredokaOne-Regular", "center", -4)
        c.letters("Capsule", "PACKED LUNCH", *put(-20, 74), 34, "#17694A", "FredokaOne-Regular", "center", -4)
    with c.group("Lid"):
        rim = [(28, 1080), (28, 938), (66, 900), (1854, 900), (1892, 938), (1892, 1080)]
        c.shape("Lid lip", points=rim, fill="#2456C8", line=(4, "#0C1D4C"), shadow=dict(distance=-10, size=22, opacity=70), fade=dict([("from", "#17398F"), ("to", "#3470EE"), ("angle", 90)]))
        c.shape("Lid light", points=[(74, 908), (1846, 908), (1852, 914), (68, 914)], fill="#A9C6FF", opacity=.8)
        for x in (58, 1862):
            c.shape("Rivet", rect=(x - 11, 960, 22, 22), kind="ellipse", fill="#C7CED6", line=(3, "#0C1D4C"), inner=dict(distance=-3, size=2, opacity=45))
    with c.group("Back"):
        c.shape("Back side", rect=(98, 940, 176, 104), radius=16, fill="#0B1534")
        c.shape("Back face", rect=(98, 934, 176, 94), radius=16, fill="#E8EDF3", inner=dict(distance=-5, size=0, opacity=18))
        c.letters("Back", "BACK", 186, 996, 40, INK, "FredokaOne-Regular", "center")
    with c.group("Who can join"):
        c.shape("Slot", rect=(300, 930, 958, 116), radius=18, fill="#0C1D4C", inner=dict(distance=6, size=8, opacity=80))
        for i, (name, line) in enumerate(FRIENDS):
            on, x, w = i == 1, 310 + i * 314, 310
            if on:
                c.shape("Slider side", rect=(x, 940, w, 100), radius=14, fill=SUN_D)
                c.shape("Slider", rect=(x, 936, w, 94), radius=14, fill=SUN, shadow=dict(distance=6, size=8, opacity=60), inner=dict(distance=4, size=0, opacity=55, color="#FFFFFF", blend="normal"))
            color = INK if on else "#DCE6FF"
            if i == 0:
                person(c, "Public left", x + 34, 1006, 40, color, opacity=.7)
                person(c, "Public right", x + 62, 1006, 48, color)
            elif i == 1:
                person(c, "Friends person", x + 42, 1006, 50, color)
                tick(c, "Friends tick", x + 74, 968, 26, color, 6)
            else:
                lock(c, "Private lock", x + 50, 986, 44, color)
            c.letters(name, name, x + 98, 984, 37, color, "FredokaOne-Regular")
            c.text(name + " hint", line, x + 98, 1012, 20, color, 700)
    with c.group("Create"):
        c.shape("Create side", rect=(1284, 924, 540, 126), radius=20, fill=MINT_D, shadow=dict(distance=6, size=10, opacity=55))
        c.shape("Create face", rect=(1284, 916, 540, 118), radius=20, fill=MINT, inner=dict(distance=5, size=0, opacity=70, color="#FFFFFF", blend="normal"), fade=dict([("from", "#3FDDA0"), ("to", "#86FFD2"), ("angle", 90)]))
        c.letters("Create", "CREATE PARTY", 1520, 992, 53, INK, "FredokaOne-Regular", "center")
        c.shape("Create arrow", points=[(1762, 953), (1787, 975), (1762, 997)], fill=INK, line=(6, INK))
    return c, "Party_B_Seats"


# ---------------------------------------------------------------- C · Fill in the blanks
def blanks():
    c = Canvas(1920, 1080)
    ragged = lambda x0, x1, y, step=46, rise=9: [(x0 + i * step, y + rise * math.sin(i * 2.3) + rise * .6 * math.sin(i * 5.1)) for i in range(int((x1 - x0) / step) + 1)]
    with c.group("Desk"):
        c.shape("Teal paper", rect=(0, 0, 1920, 1080), fill="#17575B")
        c.shape("Lighter strip", points=[(0, 700)] + ragged(0, 1960, 640) + [(1920, 1080), (0, 1080)], fill="#1F6C6D", shadow=dict(distance=-6, size=10, opacity=35))
        c.shape("Darkest strip", points=[(0, 1000)] + ragged(0, 1960, 960) + [(1920, 1080), (0, 1080)], fill="#103F45", shadow=dict(distance=-6, size=10, opacity=35))
        c.shape("Mustard sheet", points=[(150, 250), (1652, 190), (1700, 980), (190, 1024)], fill="#E9A92C", shadow=dict(distance=18, size=26, opacity=50))
        c.shape("Coral sheet", points=[(236, 176), (1590, 240), (1560, 1010), (200, 960)], fill="#E2583E", shadow=dict(distance=8, size=10, opacity=40))
    with c.group("Monster behind"):
        c.art("Monster", "parts/monster.png", (1318, 178), 450, shadow=dict(distance=8, size=12, opacity=45))
    with c.group("Tabs"):
        for i, (name, line) in enumerate(FRIENDS):
            on, y = i == 1, 372 + i * 172
            x1 = 1868 if on else 1800
            color = ("#7CC9A4", "#FFD45C", "#D9A7C7")[i]
            pts = [(1500, y), (x1 - 26, y + 3), (x1, y + 34), (x1 - 3, y + 122), (x1 - 30, y + 150), (1500, y + 153)]
            c.shape(f"Tab {name} core", points=[(px + (4 if px > 1500 else 0), py + (4 if py > y + 100 else -3)) for px, py in pts], fill="#FFFDF6", shadow=dict(distance=10, size=12, opacity=50))
            c.shape(f"Tab {name}", points=pts, fill=color)
            cx = (1568 + x1) / 2 + 6
            c.letters(f"Tab {name} name", name, cx, y + 82, 50 if on else 42, INK, "LuckiestGuy-Regular", "center")
            c.text(f"Tab {name} hint", line, cx, y + 114, 19 if on else 18, INK, 700, "center")
    with c.group("Paper"):
        c.art("Request paper", "parts/paper.png", (840, 632), 1440, shadow=dict(distance=16, size=20, opacity=50))
    with c.group("Sentence"):
        hand = "PermanentMarker-Regular"
        c.letters("Dear boss", "Dear Boss, I am going out with", 270, 408, 46, INK, hand, turn=-1)
        for i in range(4):                                             # a chain of paper people
            on, x = i < 3, 372 + i * 158
            from_, to = ("#E2583E", "#2E8C86", "#E9A92C", None)[i], None
            doll = dots(x, 482, 1, 1, 1000, 36) + [[[x - 80, 556], [x - 74, 530], [x - 30, 526], [x + 30, 526], [x + 74, 530], [x + 80, 556], [x + 36, 566], [x + 50, 660], [x + 12, 660], [x, 610], [x - 12, 660], [x - 50, 660], [x - 36, 566]]]
            if on:
                c.shape(f"Person {i + 1}", curves=doll, fill=from_, line=(5, "#FFFDF6"), shadow=dict(distance=6, size=6, opacity=40))
                c.shape(f"Person {i + 1} eyes", curves=dots(x - 12, 480, 1, 1, 1000, 4.5) + dots(x + 12, 480, 1, 1, 1000, 4.5), fill=INK)
                c.letters(f"Person {i + 1} number", str(i + 1), x, 588, 36, "#FFFDF6" if i < 2 else INK, "LuckiestGuy-Regular", "center")
            else:
                c.shape("Person 4, not cut out", curves=doll, line=(4, "#8C8470", {"dashes": [2.2, 1.6]}))
                c.letters("Person 4 number", "4", x, 588, 36, "#8C8470", "LuckiestGuy-Regular", "center")
        c.letters("Count", "3", 1050, 640, 210, RED, "LuckiestGuy-Regular", "center", -4, shadow=dict(distance=6, size=0, opacity=100, color="#F2C9B8", blend="normal"))
        c.letters("Weirdos", "weirdos", 1140, 632, 74, INK, hand, turn=-3)
        c.letters("Let in", "and we let in", 336, 764, 52, INK, hand, turn=-1)
        c.shape("Marker", points=[(706, 706), (1318, 690), (1330, 726), (1312, 786), (716, 796), (698, 750)], fill="#FFD45C", blend="multiply")
        c.letters("Who", "ONLY FRIENDS", 1014, 772, 80, INK, "LuckiestGuy-Regular", "center", -1)
        c.shape("Blank line", points=[(704, 800), (1326, 789), (1326, 796), (704, 807)], fill=INK)
    with c.group("Title"):
        scraps = [("C", "#E2583E", "#FFFDF6", "LuckiestGuy-Regular", -7), ("R", "#FFFDF6", INK, "SpecialElite-Regular", 5), ("E", INK, "#FFD45C", "Bangers-Regular", -3), ("W", "#7CC9A4", INK, "LuckiestGuy-Regular", 4),
                  (None,) * 5, ("U", "#FFD45C", INK, "PermanentMarker-Regular", -5), ("P", "#8E3E7C", "#FFFDF6", "LuckiestGuy-Regular", 6), ("!", "#FFFDF6", RED, "LuckiestGuy-Regular", -4)]
        x = 214
        for i, (letter, paper, color, font, turn) in enumerate(scraps):
            if not letter:
                x += 50
                continue
            w, h = (132, 164) if letter != "!" else (84, 164)
            y, a = 118 + (i % 3) * 14, math.radians(turn)
            cx, cy = x + w / 2, y + h / 2
            corner = [(-w / 2 + 6 * (i % 2), -h / 2), (w / 2, -h / 2 + 8 * (i % 3) - 6), (w / 2 - 5 * (i % 3), h / 2), (-w / 2, h / 2 - 7 * (i % 2))]
            c.shape(f"Scrap {letter}", points=[(cx + px * math.cos(a) - py * math.sin(a), cy + px * math.sin(a) + py * math.cos(a)) for px, py in corner], fill=paper, shadow=dict(distance=8, size=9, opacity=50))
            size = {"SpecialElite-Regular": 168, "Bangers-Regular": 160, "PermanentMarker-Regular": 140}.get(font, 132 if letter == "W" else 156)
            c.letters(f"Letter {letter}", letter, cx - 54 * math.sin(a) * -1, cy + 54 * math.cos(a), size, color, font, "center", turn)
            x += w + 6
    with c.group("Claw in front"):
        c.art("Claw", "parts/claw.png", (88, 706), 470, shadow=dict(distance=12, size=12, opacity=55))
    with c.group("Buttons"):
        put = [(822, 880), (1428, 862), (1444, 984), (836, 1006)]
        c.shape("Create core", points=[(px + (6 if i in (1, 2) else -6), py + (7 if i > 1 else -5)) for i, (px, py) in enumerate(put)], fill="#FFFDF6", shadow=dict(distance=14, size=16, opacity=55))
        c.shape("Create", points=put, fill="#E2583E")
        c.letters("Create words", "CREATE PARTY", 1130, 958, 76, "#FFFDF6", "LuckiestGuy-Regular", "center", -1.8)
        c.shape("Back core", points=[(494, 904), (752, 896), (758, 996), (500, 1004)], fill="#FFFDF6", shadow=dict(distance=9, size=10, opacity=45))
        c.shape("Back", points=[(500, 910), (746, 902), (752, 990), (506, 998)], fill="#C9D6CF")
        c.letters("Back words", "BACK", 626, 966, 50, INK, "LuckiestGuy-Regular", "center", -1.8)
    with c.group("Pencil in front"):
        c.art("Pencil", "parts/pencil.png", (1648, 972), 236, shadow=dict(distance=22, size=14, opacity=45))
    with c.group("Clock"):
        c.shape("Clock scrap", points=[(1668, 60), (1866, 78), (1852, 246), (1660, 232)], fill="#FFFDF6", shadow=dict(distance=10, size=12, opacity=50))
        c.text("Clock line", "Boss bins this in", 1764, 122, 20, SLATE, 700, "center")
        c.letters("Clock", "0:24", 1762, 206, 78, RED, "LuckiestGuy-Regular", "center", 4)
    return c, "Party_C_Blanks"


if __name__ == "__main__":
    for word in sys.argv[1:] or ["phone", "seats", "blanks"]:
        canvas, name = {"phone": phone, "seats": seats, "blanks": blanks}[word]()
        canvas.save(f"source/{name}.pcraft")
        canvas.export(f"export/{name}.png")
        canvas.close()
        print(name)

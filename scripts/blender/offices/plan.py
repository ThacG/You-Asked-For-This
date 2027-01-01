"""Draws the plan of the office hall from layout.py: both floors, the routes, the anchors and a legend.
Usage: uv run --with pillow python scripts/blender/offices/plan.py. Writes assets/previews/OfficeHall_Plan.png, and OfficeHall_Compare.jpg if view.py has made concept.jpg and office.jpg."""
import json
import math
import pathlib
import sys

from PIL import Image, ImageDraw, ImageFont

sys.dont_write_bytecode = True
import layout as L

ROOT = pathlib.Path(__file__).resolve().parents[3]
OUT, SHOTS = ROOT/"assets/previews", ROOT/"assets/.local/CapsuleRun/Offices/shots"
S, TOP, GAP = 7, 190, 60                                       # pixels for a stud, space above, space between the floors
PAPER, INK, ROOM, HALL, WALK, WALL, STAND = "#f6ecd9", "#3a2740", "#c9b3d4", "#eadcc0", "#d9b27c", "#6d4c75", "#8a5a2b"
MINT, BLUE, YELLOW, RED = "#1f9d78", "#2f6fc4", "#d99a00", "#c8413b"
WIDE = 2*62*S


def font(size, bold=True):
    return ImageFont.truetype("C:/Windows/Fonts/"+("segoeuib.ttf" if bold else "segoeui.ttf"), size)


def draw():
    high = int((L.SOUTH-L.END)*S)
    im = Image.new("RGB", (2*WIDE+3*GAP, TOP+high+250), PAPER)
    d = ImageDraw.Draw(im)
    d.text((GAP, 24), "Office hall: plan of both floors", fill=INK, font=font(46))
    d.text((GAP, 88), f"1 square = 10 studs. Visitors arrive at the bottom and look up, to -Z. An office is 24 x {L.DEEP} studs and {L.CLEAR} high.", fill=INK, font=font(24, False))
    for floor in (0, 1):
        ox = GAP+floor*(WIDE+GAP)
        X, Z = lambda x: ox+(x+62)*S, lambda z: TOP+(z-L.END)*S
        def box(x0, z0, x1, z1, **k):
            a, b = sorted((X(x0), X(x1)))
            c, e = sorted((Z(z0), Z(z1)))
            d.rectangle((a, c, b, e), **k)
        def way(points, colour):
            q = [(X(x), Z(z)) for x, z in points]
            d.line(q, fill=colour, width=6, joint="curve")
            (ax, ay), (bx, by) = q[-2:]
            t = math.atan2(by-ay, bx-ax)
            d.polygon([(bx+14*math.cos(t+k), by+14*math.sin(t+k)) for k in (0, 2.4, -2.4)], fill=colour)
        box(-62, L.END, 62, L.SOUTH, fill=HALL if not floor else PAPER, outline=INK, width=4)
        if floor:
            box(-L.HALF, L.END, L.HALF, L.SOUTH, fill="#efe6d4")
            d.text((X(0), Z(-60)), "open, down to\nthe hall", fill="#a08fa6", font=font(26), anchor="mm", align="center")
        else:
            box(-L.CARPET[0]/2, L.FIRST-46-L.CARPET[1]/2, L.CARPET[0]/2, L.FIRST-46+L.CARPET[1]/2, fill="#a9cdb4")
        for g in range(-60, 61, 10):
            d.line((X(g), Z(L.END), X(g), Z(L.SOUTH)), fill="#dccfb8")
        for g in range(-130, 21, 10):
            d.line((X(-62), Z(g), X(62), Z(g)), fill="#dccfb8")
        for side in (-1, 1):
            face = side*(L.HALF+floor*L.WALK)
            if floor:
                box(side*L.HALF, L.END, side*(L.HALF+L.WALK), L.FIRST, fill=WALK)
                box(side*(L.HALF+L.WALK), L.END, side*(L.HALF+L.WALK+13), L.LAST, fill=WALK)
            run = side*(L.HALF-L.STAIR["run"])
            box(run, L.END+.9, side*L.HALF, L.LAST-.9, fill="#caa06a" if not floor else "#e3cda9", outline=INK, width=2)
            for k in range(1, 12):
                x = run+side*L.STAIR["run"]*k/12
                d.line((X(x), Z(L.END+.9), X(x), Z(L.LAST-.9)), fill=INK)
            lift = L.ANCHORS["LiftL" if side < 0 else "LiftR"]["Low"]
            box(lift[0]-4.2, lift[2]-4.2, lift[0]+4.2, lift[2]+4.2, fill="#8fd6bd", outline=INK, width=3)
            d.text((X(lift[0]), Z(lift[2])), "LIFT", fill=INK, font=font(20), anchor="mm")
            if not floor:
                box(side*33, L.FIRST+17.5, side*62, L.FIRST+.6, fill="#d7c3a4", outline=INK)
                box(side*18.5, 1.5, side*62, L.SOUTH, fill="#b98a55", outline=INK, width=2)
                d.text((X(side*40), Z(12)), "archive boxes", fill="white", font=font(20), anchor="mm")
        for name, a in L.ANCHORS.items():
            if not name.startswith("Office") or a["floor"] != floor+1:
                continue
            side, face = a["side"], a["side"]*(L.HALF+floor*L.WALK)
            z = L.FIRST-L.PITCH*(a["bay"]-.5)
            box(face, z-12, face+side*L.DEEP, z+12, fill=ROOM, outline=WALL, width=7)
            d.line((X(face), Z(z-9.4), X(face), Z(z+9.4)), fill=ROOM, width=9)
            for i, (sx, _, sz, _) in enumerate(a["Stands"], 1):
                shelf = L.STANDS[i-1][4] == "Shelf"
                r = .95
                box(sx-r, sz-r, sx+r, sz+r, fill="#f2dfb0" if shelf else STAND, outline=INK)
            desk = L.turned(10.1, -5.8, a["yaw"])
            box(face+desk[0]-3.2, z+desk[1]-1.8, face+desk[0]+3.2, z+desk[1]+1.8, fill="#e8b45c", outline=INK, width=2)
            d.text((X(face+side*12), Z(z)), name[6:], fill=INK, font=font(48), anchor="mm")
            for key, colour in (("Door", YELLOW), ("Spawn", MINT)):
                p = a[key]
                d.ellipse((X(p[0])-7, Z(p[2])-7, X(p[0])+7, Z(p[2])+7), fill=colour, outline=INK, width=2)
        z = lambda bay: L.FIRST-L.PITCH*(bay-.5)
        for side in (-1, 1):
            if floor:
                way([(side*20, L.LAST-6.5), (side*26.5, L.LAST-6.5), (side*26.5, z(2.4)), (side*26.5, z(2)), (side*36, z(2))], RED)
                way([(side*26.5, -14), (side*26.5, z(1)), (side*36, z(1))], BLUE)
            else:
                way([(0, 6), (side*14, -14), (side*14, z(3)), (side*28, z(3))], MINT)
                way([(0, 6), (0, L.LAST-6.5), (side*18, L.LAST-6.5)], RED)
                way([(0, 6), (side*18, -9), (side*23, -10.5)], BLUE)
        if not floor:
            d.ellipse((X(0)-12, Z(6)-12, X(0)+12, Z(6)+12), fill=MINT, outline=INK, width=3)
            d.text((X(0), Z(11)), "ARRIVE", fill=INK, font=font(24), anchor="mm")
            d.rectangle((X(-6), Z(L.SOUTH)-10, X(6), Z(L.SOUTH)+4), fill=RED)
            d.rectangle((X(-2.6), Z(L.END)-5, X(2.6), Z(L.END)+7), fill="#573A98", outline=INK, width=2)
            d.text((X(0), Z(L.SOUTH)-26), "EXIT", fill=INK, font=font(24), anchor="mm")
        d.text((ox+WIDE/2, TOP-14), "GROUND FLOOR, height 0" if not floor else f"UPPER FLOOR, height {L.STOREY}", fill=INK, font=font(28), anchor="mb")
    y, x = TOP+high+34, GAP
    for colour, text in ((MINT, "to an office downstairs, 64 to 142 studs, 4 to 9 s"), (RED, "upstairs by the stairs, 200 to 278 studs, 13 to 17 s"), (BLUE, "by the lift, 33 studs to it and 32 from it")):
        d.line((x, y+16, x+60, y+16), fill=colour, width=8)
        d.text((x+74, y), text, fill=INK, font=font(24, False))
        y += 42
    y, x = TOP+high+34, GAP+WIDE+GAP
    for fill, text in ((STAND, "Stand on the floor, 1.9 studs, 2.9 at the back wall"), ("#f2dfb0", "Stand on a shelf, 7.5 studs up"), ("#e8b45c", "Desk with lamp and chair")):
        d.rectangle((x, y+4, x+26, y+30), fill=fill, outline=INK, width=2)
        d.text((x+44, y), text, fill=INK, font=font(24, False))
        y += 42
    for colour, text in ((YELLOW, "Door"), (MINT, "Spawn")):
        d.ellipse((x, y+6, x+22, y+28), fill=colour, outline=INK, width=2)
        d.text((x+34, y), text, fill=INK, font=font(24, False))
        x += 150
    im.save(OUT/"OfficeHall_Plan.png")


def compare():
    rows = [ROOT/"assets/previews/Concept_Offices_A.png", SHOTS/"concept.jpg"]
    if not rows[1].exists():
        return
    w = 1400
    pics = [Image.open(p).convert("RGB") for p in rows]
    pics = [p.resize((w, round(p.height*w/p.width))) for p in pics]
    im = Image.new("RGB", (w, sum(p.height for p in pics)+90), PAPER)
    d, y = ImageDraw.Draw(im), 0
    for p, t in zip(pics, ("Concept", "Our models, rendered in Blender from the same view")):
        d.text((20, y+6), t, fill=INK, font=font(26))
        im.paste(p, (0, y+45))
        y += p.height+45
    im.save(OUT/"OfficeHall_Compare.jpg", quality=88)


draw()
compare()

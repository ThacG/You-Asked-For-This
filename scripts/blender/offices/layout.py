"""Where everything in the office hall stands. The one source of its measures: models.py, build.py, view.py and plan.py all read it.

Studs, as in Roblox: Y up. The hall runs along Z. Visitors arrive at z 0 on the ground floor and look towards -Z, the end with the brass handle.
A model looks towards its own +Z. yaw turns it around Y, in degrees."""
import math

PITCH, DEEP, CLEAR, STOREY = 26, 24, 13, 15           # from office to office, how deep a room is, how high, from floor to floor
BAYS, FIRST = 4, -16                                   # offices on each side of a floor, where the first one begins
HALF, WALK = 22, 9                                     # half of the hall between the lower fronts, how wide the walk upstairs is
WINDOW = (8.8, 5.7, 11.3)                              # width, sill and top
CARPET = (22, 126)
STAIR = {"run": 18, "wide": 10.5}
LAST = FIRST-BAYS*PITCH                                # -120
STRIP = 13                                             # the part behind the last office, with the stairs
END, SOUTH, SIDE, TOP = LAST-STRIP, 22, 78, 42      # the four walls of the drawer
OUT = 6.5                                              # the lift is this far from the hall's edge

END_DOOR = {"wide": 5.2, "high": 9, "gap": .24}        # one more door, between the stairs

AMBIENT = (66, 52, 88)                                 # what Lighting.Ambient should be in here
P, SOLID, SHEETS, LIGHTS, ANCHORS = [], [], [], [], {}  # models, collision, wooden floors, lamps, named places
DROP = .02                                             # a wooden floor lies this far above its block


def put(model, x, y, z, yaw=0, name=None, group="Hall", scale=1):
    P.append({"m": model, "at": [round(x, 3), round(y, 3), round(z, 3)], "yaw": yaw, "name": name or model, "group": group, "scale": scale})


def solid(name, lo, hi, look=None, tilt=0, faces=None):
    """A block from corner to corner. look: the tiled picture if one can see it, else it only stops people. tilt: degrees around Z. faces: the ones
    with the picture, both large ones if left out. Roblox draws such a picture towards the camera, .16 studs at 140 studs away: whatever lies flat and
    close in front of it flickers. So floors are sheets, and clash.py looks for the rest."""
    SOLID.append({"name": name, "size": [round(b-a, 3) for a, b in zip(lo, hi)], "at": [round((a+b)/2, 3) for a, b in zip(lo, hi)], "look": look, "tilt": tilt, "faces": faces})


def sheet(lo, hi, y, nx, nz):
    """A wooden floor as nx times nz flat meshes, which keep their place in depth. A mesh has three tiles each way, 16 studs is what a tile should measure."""
    w, d = (hi[0]-lo[0])/nx, (hi[1]-lo[1])/nz
    for i in range(nx):
        for k in range(nz):
            SHEETS.append({"at": [round(lo[0]+(i+.5)*w, 3), y, round(lo[1]+(k+.5)*d, 3)], "size": [round(w, 3), round(d, 3)]})


def turned(x, z, yaw):
    """From the axes of a model to those of the hall."""
    a = math.radians(yaw)
    return x*math.cos(a)+z*math.sin(a), -x*math.sin(a)+z*math.cos(a)


# Stands in the order in which they appear: x across the room (left is minus, seen from the door), depth from the door, height, the way they look, model.
# 6 for an intern, two more with nearly every rank, 24 for the boss. The first six stand where one looks first.
LEFT, RIGHT, BACK, X = 90, -90, 0, 10.1
STANDS = [
    (-X, 16, 0, LEFT, "Plinth"), (-X, 8, 0, LEFT, "Plinth"), (-2, 22, 0, BACK, "PlinthHigh"), (2, 22, 0, BACK, "PlinthHigh"), (X, 16, 0, RIGHT, "Plinth"), (X, 6, 7.5, RIGHT, "Shelf"),
    (-X, 12, 0, LEFT, "Plinth"), (X, 10, 7.5, RIGHT, "Shelf"), (-6, 22, 0, BACK, "PlinthHigh"), (6, 22, 0, BACK, "PlinthHigh"), (X, 20, 0, RIGHT, "Plinth"), (-X, 20, 0, LEFT, "Plinth"),
    (-X, 4, 0, LEFT, "Plinth"), (X, 12, 0, RIGHT, "Plinth"), (-X, 14, 7.5, LEFT, "Shelf"), (-X, 10, 7.5, LEFT, "Shelf"), (X, 14, 7.5, RIGHT, "Shelf"), (-X, 6, 7.5, LEFT, "Shelf"),
    (-X, 18, 7.5, LEFT, "Shelf"), (X, 18, 7.5, RIGHT, "Shelf"), (-6.6, 22.1, 7.5, BACK, "Shelf"), (6.6, 22.1, 7.5, BACK, "Shelf"), (-X, 2, 7.5, LEFT, "Shelf"), (X, 2, 7.5, RIGHT, "Shelf"),
]
TALL = {"Plinth": 1.9, "PlinthHigh": 2.9, "Shelf": 0}
LOW, HIGH = ("FrontLowA", "FrontLowB"), ("FrontUpA", "FrontUpB", "FrontUpC", "FrontUpB")
# Wallpaper and floor every office begins with. Everybody can change theirs.
WALLS = ("OfficeWallPlum", "OfficeWallStripe", "OfficeWallTeal", "OfficeWallPlum")
FLOORS = ("OfficeFloorOak", "OfficeFloorPlum", "OfficeFloorOak", "OfficeFloorCheck")


def office(n, side, floor, bay):
    """n 1 to 16. side -1 is left. The numbers run down the left side, then the right one, first downstairs."""
    y, face = floor*STOREY, side*(HALF+(WALK if floor else 0))
    z, yaw, group = FIRST-PITCH*(bay+.5), -90*side, f"Office{n}"
    def spot(x, deep, up=0):
        dx, dz = turned(x, -deep, yaw)
        return face+dx, y+up, z+dz
    def place(model, x, deep, up=0, turn=0, name=None):
        put(model, *spot(x, deep, up), yaw+turn, name, group)
    place((HIGH[(bay+(side > 0)*2) % 4] if floor else LOW[(bay+(side > 0)) % 2]), 0, 0, name="Front")
    place("Nameplate", 0, -1.02 if not floor else -1.02, 12.45 if not floor else 13.1, name="Plate")
    place("RoomWall", 0, 0, name="Wall"), place("RoomFloor", 0, 0, .04, name="Floor"), place("RoomTrim", 0, 0, name="Trim")
    place("OfficeDesk", 10.1, 5.8, turn=-90, name="Desk"), place("DeskBits", 10.1, 5.8, 3.1, -90, "DeskThings")
    place("OfficeLamp", 10.6, 8.3, 3.1, -60, "DeskLamp"), place("OfficeChair", 6.7, 5.4, turn=112, name="Chair")
    place("Planter", -11.9, -1.7), place("LikeStamp", 12.1, -1.9, name="LikeSpot")
    stands = []
    for i, (x, deep, up, turn, model) in enumerate(STANDS, 1):
        place(model, x, deep, up, turn, f"Stand{i}")
        stands.append([*spot(x, deep, up+TALL[model]), yaw+turn])
    ANCHORS[group] = {"side": side, "floor": floor+1, "bay": bay+1, "yaw": yaw, "Door": [*spot(0, -.2, 5.4), yaw], "Spawn": [*spot(0, -4.4, .1), yaw+180], "Inside": [*spot(-1, 9, .1), yaw+180], "Stands": stands,
                      "wall": WALLS[(bay+floor) % 4], "paint": FLOORS[(bay+side+floor) % 4]}
    LIGHTS.append({"at": list(map(lambda v: round(v, 2), spot(0, 11, 11.6))), "colour": [255, 184, 104], "range": 24, "bright": 1.15, "name": "RoomLight", "group": group})
    # collision
    lo, hi = sorted((face, face+side*DEEP))
    front, back = (face, face+side*DEEP)
    solid("OfficeFloor", (min(face, back), y-1, z-PITCH/2), (max(face, back), y+.04, z+PITCH/2))
    solid("OfficeBack", (min(back, back+side), y, z-12), (max(back, back+side), y+CLEAR, z+12))
    for s in (-1, 1):                                    # posts beside the door
        solid("OfficePost", (min(face-side*1.6, face+side*.6), y, z+s*11.2-1.8), (max(face-side*1.6, face+side*.6), y+11, z+s*11.2+1.8))
    solid("OfficeLintel", (min(face-side, face+side*.5), y+11.2, z-13), (max(face-side, face+side*.5), y+STOREY-1, z+13))


def build():
    n = 0
    for floor in (0, 1):
        for side in (-1, 1):
            for bay in range(BAYS):
                n += 1
                office(n, side, floor, bay)
    for side in (-1, 1):
        yaw, a = -90*side, side*HALF
        for bay in range(BAYS):
            z = FIRST-PITCH*(bay+.5)
            put("RulerEdge", a-side*.45, STOREY, z, yaw)
            for k in (-1, 0, 1):
                put("ClipRail", a+side*.35, STOREY, z+k*PITCH/3, yaw)
        for k in range(BAYS+1):                          # between two rooms
            z = FIRST-PITCH*k
            for floor in (0, 1):
                f = side*(HALF+floor*WALK)
                solid("Between", (min(f, f+side*DEEP), floor*STOREY, max(z-1, LAST)), (max(f, f+side*DEEP), floor*STOREY+CLEAR+(0 if floor == 0 else 1), min(z+1, FIRST)))
        # the walk upstairs, with the part in front of the stairs
        solid("Walk", tuple(sorted((a, a+side*WALK))[:1])+(STOREY-1.9, LAST-STRIP), (max(a, a+side*WALK), STOREY+.02-DROP, FIRST), "planks", faces=[])
        solid("WalkBack", (min(a+side*WALK, a+side*(WALK+13)), STOREY-1.9, LAST-STRIP), (max(a+side*WALK, a+side*(WALK+13)), STOREY+.02-DROP, LAST), "planks", faces=[])
        sheet((min(a, a+side*(WALK+DEEP)), END), (max(a, a+side*(WALK+DEEP)), FIRST), STOREY+.02, 1, 3)   # on below the rooms, so that its tiles stay nearly square
        put("RulerEdge", a-side*.45, STOREY, LAST-PITCH/2, yaw)
        solid("Rail", (min(a, a+side*.7), STOREY, LAST), (max(a, a+side*.7), STOREY+3.6, FIRST))
        # stairs
        put("FoldStairs", side*(HALF-STAIR["run"]), 0, LAST-STRIP/2, 0 if side > 0 else 180)
        # the lift stands where the walk ends, beside the first office
        x, z = side*(HALF+OUT-1.5), FIRST+4
        put("LiftFrame", x, 0, z, yaw), put("LiftCar", x, .95, z, yaw, "LiftCarL" if side < 0 else "LiftCarR")
        put("LiftBell", side*(HALF-1.2), 0, FIRST+9.8, yaw, "LiftBellLowL" if side < 0 else "LiftBellLowR"), put("LiftBell", side*(HALF+WALK-1.2), STOREY, FIRST-1.6, 180, "LiftBellHighL" if side < 0 else "LiftBellHighR")
        ANCHORS["LiftL" if side < 0 else "LiftR"] = {"Low": [x, .95, z, yaw], "High": [x, STOREY+.02, z, 0], "BellLow": [side*(HALF-1.2), 0, FIRST+9.8, yaw], "BellHigh": [side*(HALF+WALK-1.2), STOREY, FIRST-1.6, 180]}
        # entrance: boxes on both sides
        put("ArchiveBox" if side < 0 else "ArchiveBoxB", side*27, 0, 14, -90*side-side*4), put("ArchiveBoxB" if side < 0 else "ArchiveBox", side*43, 0, 8, 90)
        solid("Boxes", (min(side*18.5, side*76), 0, 1.5), (max(side*18.5, side*76), 30, SOUTH))
        solid("LiftSide", (min(side*33, side*76), 0, FIRST), (max(side*33, side*76), 30, FIRST+17.5))
        for k, zz in enumerate((FIRST-22, FIRST-68)):
            put("Yonder", side*66, 0, zz, yaw, "Yonder")
            LIGHTS.append({"at": [side*58, 17, zz], "colour": [255, 190, 130], "range": 40, "bright": .46, "name": "DrawerLight", "group": "Hall"})
        solid("RoomEnd", (min(a, side*46), 0, LAST-1), (max(a, side*46), CLEAR+1.9, LAST), "cover")
        solid("RoomEndUp", (min(side*31, side*55), STOREY, LAST-1), (max(side*31, side*55), STOREY+CLEAR+3, LAST), "cover")
        solid("RoomStart", (min(a, side*46), 0, FIRST), (max(a, side*46), CLEAR+1.9, FIRST+.6), "cover")
        solid("RoomStartUp", (min(side*31, side*55), STOREY, FIRST), (max(side*31, side*55), STOREY+CLEAR+3, FIRST+.6), "cover")
        solid("Under", (min(side*44, side*46), 0, END), (max(side*44, side*46), 34, LAST), "cover")        # closes the corner behind the stairs
        solid("DrawerSide", (min(side*SIDE, side*(SIDE+2)), -1, END), (max(side*SIDE, side*(SIDE+2)), TOP, SOUTH), "wood")
        solid("StairFoot", (min(side*HALF, side*(HALF+.6)), 0, LAST-STRIP), (max(side*HALF, side*(HALF+.6)), STOREY-2, LAST), "cover")
        for s in (-1, 1):
            zz = LAST-STRIP/2+s*5.35
            solid("StairRail", (min(side*4, side*HALF), 0, zz-.3), (max(side*4, side*HALF), STOREY+4, zz+.3))
        run, angle = STAIR["run"], math.degrees(math.atan2(STOREY, STAIR["run"]))
        long, mid = math.hypot(run, STOREY), side*(HALF-run/2)
        c, n = math.cos(math.radians(angle)), math.sin(math.radians(angle))
        solid("Ramp", (mid+side*n*.5-long/2, STOREY/2-c*.5-.5, LAST-STRIP+.9), (mid+side*n*.5+long/2, STOREY/2-c*.5+.5, LAST-.9), tilt=side*angle)
    for side, model, yaw in ((-1, "ArchiveBox", 12), (1, "ArchiveBoxB", -14)):      # small ones that frame the view from the door
        put(model, side*16.6, 0, 1, yaw, "EntryBox", scale=.5)
        solid("EntryBox", (side*16.6-4, 0, -2.4), (side*16.6+4, 5.5 if side < 0 else 7.5, 4.4))
    put("NoteBlock", 16.6, 7.5, 1, -30, scale=.62), put("Carpet", 0, 0, FIRST-46, 0), put("PencilLamp", 0, TOP, -40, 27)
    put("DrawerHandle", 0, 25, END, 0, scale=1.2), put("ExitDoor", 0, 0, SOUTH, 180)
    solid("Ground", (-SIDE, -1, END), (SIDE, -DROP, SOUTH), "planks", faces=[]), sheet((-SIDE, END), (SIDE, SOUTH), 0, 3, 3), solid("Ceiling", (-SIDE, TOP, END), (SIDE, TOP+2, SOUTH), "wood")
    a, top, back = END_DOOR["wide"]/2, END_DOOR["high"], END-2-DEEP       # the end of the drawer with the way through. The long seam lies behind a beam.
    solid("DrawerEnd", (-SIDE, 14.6, END-2), (SIDE, TOP, END), "wood", faces=["Back"]), solid("DrawerEnd", (-a, top, END-2), (a, 14.6, END), "wood", faces=["Back"])
    for s in (-1, 1):
        solid("DrawerEnd", (min(s*a, s*SIDE), -1, END-2), (max(s*a, s*SIDE), 14.6, END), "wood", faces=["Back"])
        solid("EndSide", (min(s*12, s*13), 0, back), (max(s*12, s*13), CLEAR, END-2))
    solid("EndGround", (-13, -1, back-1), (13, .04, END)), solid("EndBack", (-13, 0, back-1), (13, CLEAR, back)), solid("EndTop", (-13, CLEAR, back-1), (13, CLEAR+1, END-2))
    put("EndDoor", 0, 0, END), put("EndDoorLeaf", -a, 0, END-.1)
    put("RoomWall", 0, 0, END-2, 0, "Wall", "EndRoom"), put("RoomFloor", 0, .04, END-2, 0, "Floor", "EndRoom"), put("EndRoom", 0, 0, END-2.06, 0, "Trim", "EndRoom")
    solid("DrawerBack", (-SIDE, -1, SOUTH), (SIDE, TOP, SOUTH+2), "wood")
    ANCHORS["Hall"] = {"Arrive": [0, .2, 6, 180], "Exit": [0, 5, SOUTH-1.2, 180], "EndSign": [0, 10.42, END+.84, 0], "EndGlow": [0, .12, END-.6, 0], "EndSpot": [0, .1, back+DEEP/2, 180]}
    LIGHTS.extend([{"at": [0, 27.5, z], "colour": [255, 214, 150], "range": 60, "bright": b, "name": "HallLight", "group": "Hall"} for z, b in ((-40, 1.1), (-98, .7), (4, .6))])
    LIGHTS.append({"at": [0, 26.5, -40], "colour": [255, 214, 150], "range": 60, "bright": .6, "name": "LampShadow", "group": "Hall", "spot": 150, "shadows": True})


build()

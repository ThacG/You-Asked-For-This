"""Whole characters, put together from their pieces, for the quality gate and for looking at them.

The gate rates a character as one model, but the game needs it in pieces that move. This puts the pieces where the joints in
src/run/shared hold them and saves the result beside the pieces, as models/<Name> and, once every piece is baked, baked/models/<Name>.
Usage: python whole.py [names]      after building or baking, without names everything that is in assets/quality/Creatures.json
"""
import json
import math
import pathlib
import sys

import numpy as np

import joints7
import joints_huge

ROOT = pathlib.Path(__file__).resolve().parents[3]
LOCAL = ROOT / "assets/.local/Creatures"
BOOK = ROOT / "assets/quality/Creatures.json"
FOUR = ("Body", "Head", "Lids", "Tail", "TailTip", "PawFL", "PawFR", "PawBL", "PawBR")
BIRD = ("Body", "Head", "Jaw", "Lids", "WingL", "WingR", "LegL", "LegR")
PERSON = ("Body", "Head", "Jaw", "ArmL", "ArmR", "ForeL", "ForeR", "LegL", "LegR", "ShinL", "ShinR")
# Where the shared eyes and arms go on each thing: eye height and front, arm side, height and front. The numbers of PetArt.luau.
THINGS = {"Balloon": (2.75, .86, 1.2), "Football": (2.75, .86, 1.2), "Magnet": (4.05, .72, 1.88, 2.7),
          "Pizza": (2.85, .2, .9), "Burger": (2.85, 1.38, 1.4), "Donut": (3.47, .55, 1.4, 2.5), "Banana": (2.75, .86, .62), "Taco": (2.3, .6, 1.3, 1.9),
          "Cake": (2.2, .98, 1.1), "IceCream": (3.1, 1.05, 1), "Cheese": (2.22, .78, 1.25), "Coffee": (2.75, .95, 1), "Phone": (2.75, .3, 1.05),
          "Toilet": (3.3, -.3, 1, 2.6, -.7), "Money": (2.65, 1, 1.3), "Diamond": (2.7, 1.4, 1.4, 2.6), "Sock": (2.75, .72, .75), "Homework": (2.7, .52, 1.15), "Fish": (2.85, 1.1, 1.05)}
PEOPLE = ("Alien", "Bear", "Brainrot", "Devil", "Gorilla", "Mummy", "Ninja", "Werewolf", "Witch", "Wizard", "Yeti", "Zombie")
OTHER = {"Snowman": ("Ball", "Body", "Head", "ArmL", "ArmR"), "Goose": ("Body", "NeckA", "NeckB", "Head", "Beak", "WingL", "WingR", "LegL", "LegR", "FootL", "FootR"), "Ghost": ("Body", "Hem", "ArmL", "ArmR"), "Shark": ("Body", "Jaw", "Hat", "Tail", "TailTip", "FinL", "FinR"), "Slime": ("Body", "Face", "Bits")}


OPEN = {"Dog": (.8, 3.45, 2.3), "Pig": (.5, 3, 2.34), "Rabbit": (.9, 2.94, 2.12), "Monkey": (.7, 3.34, 2.24), "Duck": (.7, 3.62, .86), "Penguin": (.7, 3.9, .86)}      # awake in PetArt


RUNNER = ("Body", "Eyes", "Lids", "WingL", "WingR", "LegL", "LegR")
# How the game holds a piece while it is awake or runs: axis, radians, and the joint it turns around, in Blender's axes.
BENT = {"Potato": {"Lids": ("x", -1.05, (0, -1.12, 2.55)), "WingL": ("y", -2.5, (1.45, 0, 2.15)), "WingR": ("y", 2.5, (-1.45, 0, 2.15))},
        "Unicorn": {"Lids": ("x", -1.05, (0, -2.06, 3.2))},
        "LuckyBlock": {"Lids": ("x", -1.05, (0, -1.08, 2.84))}, "Umbrella": {"Lids": ("x", -1.05, (0, -.44, 2.5))},
        "TreasureMap": {"Lids": ("x", -1.05, (0, -.21, 2.18))}, "Chest": {"Lids": ("x", -1.05, (0, -.64, 2.2))},
        "Star": {"Lids": ("x", -1.05, (0, -.88, 2.5))}, "Crown": {"Lids": ("x", -1.05, (0, -1.3, 2.16))}}


def turned(axis, a, pivot):
    c, s = math.cos(a), math.sin(a)
    m = np.array({"x": [[1, 0, 0], [0, c, -s], [0, s, c]], "y": [[c, 0, s], [0, 1, 0], [-s, 0, c]]}[axis])
    p = np.array(pivot, float)
    return m, tuple(p - m @ p)


def parts(name):
    """[(piece, matrix, offset)] in studs, Z up, front -Y."""
    I = np.eye(3)
    if name in SINGLE:
        return [(name, I, (0, 0, 0))]
    if name in joints7.JOINTS:                                       # held as in the concept picture
        poses = {k: np.array(joints7.place(name, k)) for k in joints7.JOINTS[name]}
        if name == "Bat":                                            # it hangs from something, so lift it off the ground
            poses = {k: np.array(joints7.shift(0, 0, 2.3)) @ m for k, m in poses.items()}
        return [(f"{name}_{k}", m[:3, :3], tuple(m[:3, 3])) for k, m in poses.items() if (LOCAL / f"models/{name}_{k}.json").exists()]
    if name in joints_huge.JOINTS:
        out = []
        for k in joints_huge.JOINTS[name]:
            like, (x, h, z) = joints_huge.model(name, k)                 # four legs, one model
            m = np.array(joints_huge.place(name, k)) @ joints7.shift(x, -z, h)
            out.append((f"{name}_{like}", m[:3, :3], tuple(m[:3, 3])))
        return [p for p in out if (LOCAL / f"models/{p[0]}.json").exists()]
    if name in STORM:
        return storm(name)
    if name in PAIRS:
        return [(f"{name}_{k}", I, (0, 0, 0)) for k in PAIRS[name]]
    wave = {"Gingerbread": PERSON, "Gnome": ("Body", "Head", "LegL", "LegR"),
            "Octopus": ("Body", "Head", "ForeL", "ForeR", "ArmL", "ArmR", "CurlL", "CurlR"),
            "Frog": ("Body", "Head", "Jaw", "ArmL", "ArmR", "LegL", "LegR"), "Grandma": PERSON,
            "Crocodile": ("Body", "Head", "Jaw", "LegL", "LegR"), "Santa": ("Body", "Head", "Jaw", "ArmL", "ArmR", "ForeL", "ForeR", "LegL", "LegR"), "Rat": ("Body", "Head", "LegL", "LegR"),
            "Potato": RUNNER, "NestEgg": [k for k in RUNNER if k != "Lids"], "Teddy": [k for k in RUNNER if k != "Lids"],
            "Trophy": [k for k in RUNNER if k != "Lids"], "TreasureMap": RUNNER, "Chest": RUNNER, "Turtle": [k for k in FOUR if k != "TailTip"], "RobotDog": ("Body", "Head", "Tail", "PawFL", "PawFR", "PawBL", "PawBR"),
            "Unicorn": [k for k in FOUR if k != "TailTip"], "ToyCar": ("Body", "PawFL", "PawFR", "PawBL", "PawBR"),
            "LuckyBlock": RUNNER, "Umbrella": RUNNER[:5], "Star": RUNNER, "Crown": RUNNER}
    if name in wave:
        bent = BENT.get(name, {})
        return [(name+"_"+k, *(turned(*bent[k]) if k in bent else (I, (0, 0, 0)))) for k in wave[name]]
    if name in ("Pumpkin", "Piano", "Train"):
        return [(name+"_"+k, I, (0, 0, 0)) for k in ("Body", "Eyes", "Lids", "WingL", "WingR", "LegL", "LegR")]
    if name in ("Teacher", "Scarecrow", "Crow"):
        return [(name+"_"+k, I, (0, 0, 0)) for k in (("Body", "WingL", "WingR") if name == "Crow" else PERSON)]
    if name in THINGS:
        eye, front, side, high, ahead = (*THINGS[name], 2.3, 0)[:5] if len(THINGS[name]) == 3 else (*THINGS[name], 0)[:5]
        look = (0, 1-front, eye-2.6)
        out = [(name+"Body", I, (0, 0, 0)), ("WalkerEyes", I, look), ("WalkerLids", I, look), ("WalkerLegL", I, (0, 0, 0)), ("WalkerLegR", I, (0, 0, 0))]
        if name == "Magnet":
            out[-2:] = [(f"WalkerLeg{k}", I, (s*.93, 0, 0)) for k,s in (("L",1),("R",-1))]
        return out + [(f"WalkerWing{k}", I, (s*(side-1.1), -ahead, high-2.3)) for k, s in (("L", 1), ("R", -1))]
    if name == "Bees":
        return [("BeesQueen", I, (0, 0, 0))] + [("BeesOne", I, at) for at in ((1.7, .5, 1.2), (-1.8, .7, .3), (1.5, -.6, -1.3))]
    if name == "Snake":                                              # as it sits when it waits: coils in a ring under the neck
        out = [(f"Snake{p}", I, (0, 0, 0)) for p in ("Neck", "Head", "Jaw")]
        return out + coils()
    kinds = OTHER.get(name) or (PERSON if name in PEOPLE else BIRD if name in ("Duck", "Penguin") else FOUR)
    out = [(name+k, I, (0, 0, 0)) for k in kinds if (LOCAL / f"models/{name}{k}.json").exists()]
    if name in OPEN:                                                # the game opens the lids this far, around the middle of the eyes
        a, z, front = OPEN[name]
        c, s = math.cos(a), math.sin(a)
        out = [(k, np.array([[1, 0, 0], [0, c, s], [0, -s, c]]), (0, -front+c*front-s*z, z-s*front-c*z)) if k.endswith("Lids") else (k, m, at) for k, m, at in out]
    if name == "Brainrot":                                          # it never stops talking: the jaw as the game holds it while it hunts
        c, s = math.cos(.4), math.sin(.4)
        out = [(k, np.array([[1, 0, 0], [0, c, -s], [0, s, c]]), (0, -.5+c*.5+s*5.2, 5.2+s*.5-c*5.2)) if k.endswith("Jaw") else (k, m, at) for k, m, at in out]
    return out


STORM = {"Tornado": ("Shout", "Fist"), "TornadoSuck": ("Suck", "HandL")}      # its two moods: the mouth and what the left arm ends in


def storm(name):
    """The tornado as in its picture. Its arms are the same whirl again and again, along a bow from the shoulder to the hand."""
    I, mouth, left = np.eye(3), *STORM[name]
    out = [(f"Tornado_{k}", I, (0, 0, 0)) for k in ("Low", "Waist", "Chest", "Head", mouth, "EyeL", "EyeR", "PupilL", "PupilR", "Lids", "Cone", "Belt", "HandR", left)]
    full = mouth == "Suck"
    out += [("Tornado_Moustache", I, (0, -.35*full, .3*full)), ("Tornado_Nose", I, (0, -.35*full, .15*full))]      # the cheeks push them up
    out += [(f"Tornado_Brow{s}", I, (0, 0, .3*full)) for s in "LR"]
    bows = [((-2.3, .1, 5.3), (-3.4, .1, 6.0), (-4.75, -.35, 5.65)), ((2.2, .1, 5.2), (4.3, .1, 4.9), (5.55, -.1, 6.2)) if left == "Fist" else ((2.3, .1, 5.3), (3.4, .1, 6.0), (4.75, -.35, 5.65))]
    for a, b, c in np.array(bows):
        for t in (.1, .36, .62, .88):
            at, way = a*(1-t)**2+b*2*t*(1-t)+c*t*t, (b-a)*(1-t)+(c-b)*t
            z = way/np.linalg.norm(way)
            x = np.cross((0, 1, 0), z)
            x /= np.linalg.norm(x)
            size = np.array([1.06-.2*t, 1.06-.2*t, .95])
            out.append(("Tornado_Arm", np.column_stack([x, np.cross(z, x), z])*size, tuple(at)))
    return out


def coils():
    out, turn, low = [], 0.0, 0.0
    for k in range(1, 11):
        a = math.radians(turn)
        r = 1.5-.055*k
        c, s = math.cos(a), math.sin(a)
        out.append((f"SnakeCoil{k}", np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]]), (r*math.cos(a), r*math.sin(a)+.5, low)))
        turn, low = turn+48, low+.085
    return out


def load(piece, baked=True):
    root = LOCAL / ("baked/models" if baked and (LOCAL / f"baked/models/{piece}.json").exists() else "models")
    return json.loads((root / f"{piece}.json").read_text()), dict(np.load(root / f"{piece}.npz"))


def save(name, baked):
    rows, tris = {}, 0
    for piece, m, move in parts(name):
        head, blob = load(piece, baked)
        M = np.array([[m[0][0], m[0][2], -m[0][1]], [m[2][0], m[2][2], -m[2][1]], [-m[1][0], -m[1][2], m[1][1]]], "f")     # the pieces are saved with Y up
        for slot, a in blob.items():
            a = a.copy()
            a[:, :3] = (a[:, :3]+np.array(head["parts"][slot]["centre"], "f")) @ M.T + np.array([move[0], move[2], -move[1]], "f")
            a[:, 3:6] = a[:, 3:6] @ M.T
            rows.setdefault(f"{slot}@{head['sheet']}" if baked and head.get("sheet") else slot, []).append(a)      # its pieces can lie on different sheets
    ent, blob = {"parts": {}, "whole": True}, {}
    for slot, r in rows.items():
        a = np.concatenate(r)
        lo, hi = a[:, :3].min(0), a[:, :3].max(0)
        a[:, :3] -= (lo+hi)/2
        blob[slot] = a
        ent["parts"][slot] = {**({"sheet": slot.split("@")[1]} if "@" in slot else {}), "tris": len(a)//3, "centre": [round(float(v), 4) for v in (lo+hi)/2], "size": [round(float(v), 4) for v in hi-lo]}
        tris += len(a)//3
    c = np.array([p["centre"] for p in ent["parts"].values()])
    z = np.array([p["size"] for p in ent["parts"].values()])
    lo, hi = (c-z/2).min(0), (c+z/2).max(0)
    ent.update(centre=((lo+hi)/2).round(4).tolist(), size=(hi-lo).round(4).tolist(), tris=tris)
    out = LOCAL / ("baked/models" if baked else "models")
    np.savez_compressed(out / f"{name}.npz", **blob)
    (out / f"{name}.json").write_text(json.dumps(ent))
    return tris, ent["size"]


PAIRS = {"RaceFlag": ("Pole", "Cloth"), "OfficeHorn": ("Pole", "Bell")}
SINGLE = {"WinnerPodium", "RaceBell", "TreasureMound", "PhoneHandset", "Snowball", "SnowDrift", "BirthdayHat", "BubbleHorn", "PartyGift", "Gingerbread_Pieces"}


def write(names):
    for n in names:
        if n in SINGLE:  # Never overwrite a standalone export with a composite.
            continue
        tris, size = save(n, False)
        need = [p for p, *_ in parts(n)]
        ready = [p for p in need if (LOCAL / f"baked/models/{p}.json").exists()]
        done = len(ready) == len(need)
        if done:
            save(n, True)
        print(f"{n:<10} {tris:>5} triangles, {' x '.join(f'{v:.2f}' for v in size)}, {'baked' if done else 'not baked: '+' '.join(p for p in need if p not in ready)}")


def wholes():
    return set(json.loads(BOOK.read_text(encoding="utf-8"))["models"]) if BOOK.exists() else set()


if __name__ == "__main__":
    write(sys.argv[1:] or sorted(wholes()))

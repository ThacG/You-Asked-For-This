"""The joints of the monsters that are bigger than houses, in the units they are modelled in: to the side, height, to the front. L is +x. The same numbers
stand in src/run/shared/HugeArt.luau, where GROWN says how many studs one unit is. POSE is how each one is put together for the quality gate, in the game's own
turns (radians around x, y, z) and, where there are six numbers, moved by the last three. Needs nothing but Python."""
import math

from joints7 import mul, shift, turn

PI = math.pi
GROWN = {"Sandworm": 6, "Cyclops": 6, "HauntedHouse": 6}

# ---- the sandworm: how long and how thick each collar with its bellows is, from the head to the tail
LONG = (1.62, 1.66, 1.64, 1.56, 1.45, 1.3, 1.16, 1.02, .9, 1.25)
THICK = (2.3, 2.4, 2.38, 2.26, 2.06, 1.84, 1.6, 1.36, 1.12, .9)
PETALS, HINGE = 5, (1.98, 1.0)                                                   # how far the hinges are from the middle, and in front of the joint of the head
AXIS = 2.5                                                                       # how high the middle of the head is


def front(i):
    """Where collar i (from 0) begins, on the line from head to tail."""
    return -sum(LONG[:i])


def petal(k):
    """The hinge of a petal: where it is, and the way it points away from the middle. The first one is on top."""
    a = 2 * PI * k / PETALS
    return math.sin(a), math.cos(a)


def both(side):
    return {**side, **{k[:-1] + "R": (-x, h, z) for k, (x, h, z) in side.items() if k.endswith("L")}}


JOINTS = {
    "Sandworm": {"Body": (0, AXIS, 0), **{f"Seg{i + 1}": (0, AXIS, round(front(i), 3)) for i in range(1, 10)}, "Head": (0, AXIS, 0),
                 **{f"Petal{k + 1}": (round(petal(k)[0] * HINGE[0], 3), round(AXIS + petal(k)[1] * HINGE[0], 3), HINGE[1]) for k in range(PETALS)}, "Mound": (0, 0, 0)},
    "Cyclops": both({"Body": (0, 6.2, 0), "Kilt": (0, 6.4, 0), "Head": (0, 9.0, .2), "Eye": (0, 10.456, 1.338), "Lids": (0, 10.456, 1.338), "ArmL": (2.5, 8.5, -.3), "ForeL": (3.66, 6.45, -.15), "HandL": (3.82, 4.9, .3),
                     "LegL": (1.42, 4.3, -.1), "ShinL": (1.5, 2.5, -.1)}),
    "HauntedHouse": {"Body": (0, 4.5, 0), **both({"DoorL": (.95, 4.66, 1.0), "ShutOutL": (2.54, 8.42, 1.33), "ShutInL": (1.42, 8.42, 1.33)}), "Chimney": (2.72, 9.5, -1.2), "Carpet": (0, 4.7, .95), "Tongue": (0, 4.7, 2.76),
                     **{f"{k}{f}{s}": (x if s == "L" else -x, h, z if f == "F" else z - 3.5) for f in "FB" for s in "LR" for k, (x, h, z) in (("Leg", (2.55, 4.3, 1.75)), ("Shin", (2.55, 2.85, 2.09)), ("Foot", (2.55, 1.4, 1.75)))}},
}
LIKE = {"HauntedHouse": {f"{k}{c}": f"{k}FL" for k in ("Leg", "Shin", "Foot") for c in ("FR", "BL", "BR")}}      # one model stands for all four
UP = {
    "Sandworm": {"Seg2": "Body", **{f"Seg{i}": f"Seg{i - 1}" for i in range(3, 11)}, "Head": "Body", **{f"Petal{k + 1}": "Head" for k in range(PETALS)}},
    "Cyclops": {"Kilt": "Body", "Head": "Body", "Eye": "Head", "Lids": "Head", **{f"{a}{s}": b + (s if b != "Body" else "") for s in "LR" for a, b in (("Arm", "Body"), ("Fore", "Arm"), ("Hand", "Fore"), ("Leg", "Body"), ("Shin", "Leg"))}},
    "HauntedHouse": {**{k: "Body" for k in ("DoorL", "DoorR", "ShutOutL", "ShutInL", "ShutOutR", "ShutInR", "Chimney", "Carpet")}, "Tongue": "Carpet",
                     **{f"{k}{c}": b + (c if b != "Body" else "") for c in ("FL", "FR", "BL", "BR") for k, b in (("Leg", "Body"), ("Shin", "Leg"), ("Foot", "Shin"))}},
}


def around(axis, a):
    """A turn by a around an axis, as a 4x4 matrix."""
    x, y, z = axis
    c, s, t = math.cos(a), math.sin(a), 1 - math.cos(a)
    return [[t * x * x + c, t * x * y - s * z, t * x * z + s * y, 0], [t * x * y + s * z, t * y * y + c, t * y * z - s * x, 0], [t * x * z - s * y, t * y * z + s * x, t * z * z + c, 0], [0, 0, 0, 1]]


def opened(k, a):
    """A petal that opens by a radians: it folds away from the middle."""
    x, y = petal(k)
    return around((-y, x, 0), a)


POSE = {
    # out of the ground with its mouth open, and the back half still in its furrow
    "Sandworm": {"Body": (-.72, 0, 0, 0, 2.9, 6.0), "Head": (.4, .1, 0), "Seg2": (.03, .06, 0), "Seg3": (.1, .07, 0), "Seg4": (.16, .07, 0), "Seg5": (.2, .07, 0), "Seg6": (.2, .07, 0), "Seg7": (.12, .05, 0),
                 "Seg8": (.02, .05, 0), "Seg9": (-.05, .04, 0), "Seg10": (-.1, .03, 0), **{f"Petal{k + 1}": opened(k, 1.35) for k in range(PETALS)}},
    "HauntedHouse": {"DoorL": (0, -1.95, 0), "DoorR": (0, 1.95, 0), "ShutOutL": (0, 2.75, 0), "ShutInL": (0, -2.75, 0), "ShutOutR": (0, -2.75, 0), "ShutInR": (0, 2.75, 0)},
}


def place(who, joint, pose=None):
    """Where a piece goes when its joints are turned, as a 4x4 matrix in Blender's axes (front -Y, Z up)."""
    pose, m, chain = POSE.get(who, {}) if pose is None else pose, shift(0, 0, 0), []
    while joint:
        chain.append(joint)
        joint = UP[who].get(joint)
    for j in chain[::-1]:
        if j in pose:
            p, (x, h, z) = pose[j], JOINTS[who][j]
            t = p if isinstance(p[0], list) else mul(shift(*p[3:]), turn(*p[:3])) if len(p) == 6 else turn(*p)
            m = mul(m, mul(shift(x, h, z), mul(t, shift(-x, -h, -z))))
    a, b = [[1, 0, 0, 0], [0, 0, -1, 0], [0, 1, 0, 0], [0, 0, 0, 1]], [[1, 0, 0, 0], [0, 0, 1, 0], [0, -1, 0, 0], [0, 0, 0, 1]]      # x, height, front -> x, y, z and back
    return mul(mul(a, m), b)


def model(who, joint):
    """Which model a joint shows, and how far it was modelled from there (x, height, front)."""
    k = LIKE.get(who, {}).get(joint, joint)
    return k, tuple(a - b for a, b in zip(JOINTS[who][joint], JOINTS[who][k]))

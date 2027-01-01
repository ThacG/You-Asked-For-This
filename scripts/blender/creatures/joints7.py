"""The joints of the seven monsters of wave seven, in studs as the game counts them: to the side, height, to the front. The same numbers stand in
src/run/shared/CrowdArt.luau. POSE is how each one is seen in Concept_Monsters8_A.png, in the game's own turns (radians around x, y, z), so that arms can be
modelled where they belong in the picture and still hang when nobody moves them. Used by wave7a.py, wave7b.py and whole.py, needs nothing but Python."""
import math

UP = {"Head": "Body", "Jaw": "Head", "ArmL": "Body", "ArmR": "Body", "ForeL": "ArmL", "ForeR": "ArmR", "ShinL": "LegL", "ShinR": "LegR"}


def both(side):
    """Rows with an L are mirrored."""
    return {**side, **{k[:-1] + "R": (-x, h, z) for k, (x, h, z) in side.items() if k.endswith("L")}}


JOINTS = {
    "Baby": both({"Body": (0, 1.2, 0), "Head": (0, 5.2, 0), "Jaw": (0, 6.4, 1.6), "ArmL": (2.0, 4.3, 0), "ForeL": (3.0, 3.3, .35), "LegL": (1.4, 1.3, .5)}),
    "Elephant": both({"Body": (0, 3.6, 0), "Head": (0, 6, 2.4), "Jaw": (0, 5.3, 4.5), "ArmL": (1.45, 3.4, 1.9), "LegL": (1.45, 3.4, -2)}),
    "Troll": both({"Body": (0, 1.2, 0), "Head": (0, 4.9, .4), "Jaw": (0, 5.4, .6), "ArmL": (2.3, 4.2, 0), "ForeL": (3.0, 2.9, .3), "LegL": (1.4, 1.3, .5)}),
    "GiantCrab": both({"Body": (0, 1.6, 0), "Head": (0, 2.5, 1.6), "Jaw": (1.2, 4.4, .4), "ArmL": (1.9, 2.1, 1.2), "ForeL": (3.1, 2.5, 2.1), "LegL": (1.9, 1.8, -.1)}),
    "Bat": both({"Body": (0, 2, 0), "Head": (0, 2.9, 0), "Jaw": (0, 3.1, .7), "ArmL": (.8, 2.6, 0), "ForeL": (2.5, 2.9, 0), "LegL": (.4, 1.1, 0)}),
    "Nutcracker": both({"Body": (0, 2.45, 0), "Head": (0, 4.6, 0), "Jaw": (0, 5.0, 0), "ArmL": (1.35, 4.15, 0), "ForeL": (1.4, 3.1, 0), "LegL": (.52, 2.3, 0), "ShinL": (.52, 1.55, 0)}),
    "Noob": both({"Body": (0, 1.7, 0), "Head": (0, 3.1, 0), "Jaw": (0, 3.6, .2), "ArmL": (1.15, 3.0, 0), "ForeL": (1.5, 2.25, 0), "LegL": (.7, 1.5, 0), "ShinL": (.75, .8, 0)}),
}
PI = math.pi
POSE = {
    "Troll": {"ArmR": (-1.1, 0, -.1), "ForeR": (-.45, 0, 0)},
    "Nutcracker": {"Jaw": (.1, 0, 0)},
    "Noob": {"ArmL": (-.55, 0, .1), "ArmR": (-.55, 0, -.1), "ForeL": (-.9, 0, 0), "ForeR": (-.9, 0, 0), "Head": (.1, 0, 0)},
    "Bat": {"Body": (0, 0, PI), "ArmL": (-.25, 0, -.8), "ArmR": (-.25, 0, .8), "ForeL": (0, 0, -1.0), "ForeR": (0, 0, 1.0)},
}


def mul(a, b):
    return [[sum(a[i][k] * b[k][j] for k in range(4)) for j in range(4)] for i in range(4)]


def turn(x, y, z):
    """CFrame.Angles."""
    (a, b), (c, d), (e, f) = ((math.cos(q), math.sin(q)) for q in (x, y, z))
    rx, ry, rz = [[1, 0, 0, 0], [0, a, -b, 0], [0, b, a, 0], [0, 0, 0, 1]], [[c, 0, d, 0], [0, 1, 0, 0], [-d, 0, c, 0], [0, 0, 0, 1]], [[e, -f, 0, 0], [f, e, 0, 0], [0, 0, 1, 0], [0, 0, 0, 1]]
    return mul(mul(rx, ry), rz)


def shift(x, y, z):
    return [[1, 0, 0, x], [0, 1, 0, y], [0, 0, 1, z], [0, 0, 0, 1]]


def place(who, joint, pose=None):
    """Where a piece goes when its joints are turned, as a 4x4 matrix in Blender's axes (front -Y, Z up)."""
    pose, m, chain = POSE.get(who, {}) if pose is None else pose, shift(0, 0, 0), []
    while joint:
        chain.append(joint)
        joint = UP.get(joint) or ("Body" if who == "Bat" and joint.startswith("Leg") else None)
        if who == "GiantCrab" and chain[-1] == "Jaw":                       # a drawer belongs to the chest
            joint = "Body"
    for j in chain[::-1]:
        if j in pose:
            x, h, z = JOINTS[who][j]
            m = mul(m, mul(shift(x, h, z), mul(turn(*pose[j]), shift(-x, -h, -z))))
    a, b = [[1, 0, 0, 0], [0, 0, -1, 0], [0, 1, 0, 0], [0, 0, 0, 1]], [[1, 0, 0, 0], [0, 0, 1, 0], [0, -1, 0, 0], [0, 0, 0, 1]]      # x, height, front -> x, y, z and back
    return mul(mul(a, m), b)

"""The joints of the monsters that are bigger than houses, in the units they are modelled in: to the side, height, to the front. L is +x. The same numbers
stand in src/run/shared/HugeBodies.luau, where GROWN says how many studs one unit is. POSE is how each one is put together for the quality gate, in the game's own
turns (radians around x, y, z) and, where there are six numbers, moved by the last three. Needs nothing but Python."""
import math

from joints7 import mul, shift, turn

PI = math.pi
GROWN = {"Sandworm": 4.4, "Cyclops": 4.45, "HauntedHouse": 3.6, "Sandworm_Mound": 2.6, "Colossus": 4, "Flytrap": 4, "FlytrapVine": 4, "Hydra": 2, "Jellyfish": 2, "Centipede": 2, "WalkingVolcano": 2, "SkyWhale": 2, "SkyWhaleRoom": 2}      # the hill is smaller than the worm in it, or nobody could walk around it
DOWN = {"HauntedHouse": 4.51, "Colossus": 5.25}                                                     # this height is 0 in the game: a house that sits has its floor on the ground
WAKE = 1.25                                                                      # how far the lid of the cyclops opens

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


def stone(x, h, z):
    """A place on the colossus from studs of the game, where the ground it sits on is 0. Modelled standing, with its soles on 0."""
    return x / 4, h / 4 + 5.25, z / 4


def half(places):
    """Places in studs of the game for a model that is half as big."""
    return {k: tuple(v / 2 for v in p) for k, p in places.items()}


HEADS, NECKS, THREADS, RIBBONS, CHAINS = range(1, 6), "ABCDE", range(1, 7), "ABCDE", range(1, 7)
SHELLS = range(1, 17)
JOINTS = {
    "SkyWhale": half({"Body": (0, 48, 0), "Head": (0, 49, 12), "Jaw": (0, 43.4, 11), "Chimney": (0, 58.9, 3), "Vane": (0, 59.3, 10.6), "FinL": (13, 43.5, 4.6), "FinR": (-13, 43.5, 4.6),
                      "Tail": (0, 48, -14), "TailB": (0, 52, -27), "Fluke": (0, 61.5, -39.8)}),
    "SkyWhaleRoom": half({"Room": (0, 0, 0), "Shell": (0, 0, 0), **{f"Chair{i + 1}": p for i, p in enumerate(((5.4, 0, 3), (-5.4, 0, 3), (5.4, 0, -5), (-5.4, 0, -5)))}, "Mill": (0, 2.4, -1), "MillTop": (0, 4.9, -1)}),
    "WalkingVolcano": half({"Body": (0, 17, 0), "Crater": (0, 46, 0), "Smoke": (0, 52, 0), "Brows": (0, 40.9, 11), "Mouth": (0, 32.4, 14.9), "MouthOpen": (0, 32.4, 14.9), "Hut": (-15, 33, 6), "Woods": (0, 34, 0),
                            **{k + n: (s * x, h, z) for k, (x, h, z) in {"Eye": (3.2, 37.8, 11.4), "Cheek": (6.6, 33.2, 12.6), "Arm": (16.8, 28.6, 1.4), "Hand": (18.6, 21.3, 15), "Leg": (8, 17, 0), "Shin": (8, 9, 0)}.items() for n, s in (("L", 1), ("R", -1))}}),
    "Centipede": half({"Head": (0, 8, 0), "FeelerL": (1.8, 14, 2), "FeelerR": (-1.8, 14, 2), "PincerL": (3.6, 4.6, 5.4), "PincerR": (-3.6, 4.6, 5.4), "Glasses": (0, 8.6, 7.2), "Tail": (0, 7, -121),
                       **{f"Seg{i}": (0, 7, -2 - 7 * i) for i in SHELLS}, **{f"Shoe{n}{i}": (s * 4.84, 5, -2 - 7 * i) for i in SHELLS for n, s in (("L", 1), ("R", -1))},
                       **{f"Lace{i}": (0, 0, 0) for i in range(1, 4)}, **{f"LaceTied{i}": (0, 0, 0) for i in range(1, 4)}}),
    "Hydra": half({"Body": (0, 8, 0), "Tail": (0, 6, -11), "TailTip": (0, 4, -21), "LegFL": (8, 5, 6), "LegFR": (-8, 5, 6), "LegBL": (8, 5, -7), "LegBR": (-8, 5, -7), "Bubble": (0, 0, 0),
                   **{f"Neck{i}{n}": ((i - 3) * 3, 16 + k * 4, 8) for i in HEADS for k, n in enumerate(NECKS)},
                   **{f"Head{i}": ((i - 3) * 9, 36, 12) for i in HEADS}, **{f"Jaw{i}": ((i - 3) * 9, 34.8, 12.6) for i in HEADS}}),
    "Jellyfish": half({"Bell": (0, 52, 0), "Rim": (0, 48, 0), "Lamp": (0, 50, 0), "LampOff": (0, 50, 0), **{f"Thread{i}{n}": (0, 0, 0) for i in THREADS for n in RIBBONS},
                       **{f"Hook{i}": (0, 0, 0) for i in THREADS}, **{f"Cord{i}": (0, 0, 0) for i in CHAINS}}),
    "Flytrap": {"Pot": (0, 0, 0), **{f"Stem{i + 1}": (0, (7 + 4.6 * i) / 4, 0) for i in range(5)}, "Head": (0, 7.5, 0), "Jaw": (0, 7.25, .125), "Leaf1": (0, 1.75, 1), "Leaf2": (.9, 1.75, -.5), "Leaf3": (-.9, 1.75, -.5)},
    "FlytrapVine": {"VineA": (0, .15, 0), "VineB": (0, .15, 3), "Flower": (0, .5, 5.5), "Bud": (0, .5, 5.5)},
    "Colossus": both({"Body": stone(0, 8, 0), "Head": stone(-5.5, 21, 8), "Lids": stone(-5.5, 24, 14.6), "ArmL": stone(14, 18.5, .5), "HandL": stone(16.2, 2.6, 1.5), "LegL": stone(7, 8, 1), "ShinL": stone(8, -7, 2),
                      "Ladder": stone(0, 24, -12), "Chest": stone(11.6, 24, 4.5)}),
    "Sandworm": {"Head": (0, AXIS, 0), **{f"Petal{k + 1}": (round(petal(k)[0] * HINGE[0], 3), round(AXIS + petal(k)[1] * HINGE[0], 3), HINGE[1]) for k in range(PETALS)},
                 **{f"Seg{i + 1}": (0, AXIS, round(front(i) - LONG[i] / 2, 3)) for i in range(10)}, "Mound": (0, 0, 3.8)},
    "Cyclops": both({"Body": (0, 5.393, 0), "Head": (0, 9.213, .225), "Eye": (0, 10.456, 1.338), "Lid": (0, 10.456, 1.338), "ArmL": (2.247, 8.539, 0), "HandL": (3.82, 4.9, .3), "LegL": (1.236, 5.393, 0), "ShinL": (1.5, 2.7, -.05)}),
    "HauntedHouse": {"Body": (0, 4.51, 0), **both({"DoorL": (.9, 4.66, 2.58), "ShutOutL": (2.54, 8.42, 2.96), "ShutInL": (1.42, 8.42, 2.96)}), "Chimney": (2.72, 9.5, -1.2), "Tongue": (0, 4.7, 3.96),
                     **{f"{k}{f}{s}": (x if s == "L" else -x, h, z if f == "F" else -z) for f in "FB" for s in "LR" for k, (x, h, z) in (("Leg", (1.667, 4.51, 1.667)), ("Shin", (2.083, 1.593, 2.222)))}},
}
CORNERS = ("FL", "FR", "BL", "BR")
OPEN = 2.75                                                                      # how far the shutters turn between open and shut
SOLE = 2.9                                                                       # from the knee of the house down to the ground
# How the worm bends for the gate: one collar hangs on the next, at its front edge. In the game they follow each other along a line.
BEND = {"Sandworm": {f"Seg{i + 1}": (0, AXIS, front(i)) for i in range(10)}}
UP = {
    "SkyWhale": {**{k: "Body" for k in ("Head", "Jaw", "Chimney", "Vane", "FinL", "FinR", "Tail")}, "TailB": "Tail", "Fluke": "TailB"},
    "SkyWhaleRoom": {**{k: "Room" for k in ("Shell", "Chair1", "Chair2", "Chair3", "Chair4", "Mill")}, "MillTop": "Mill"},
    "WalkingVolcano": {**{k: "Body" for k in ("Crater", "Brows", "Mouth", "MouthOpen", "Hut", "Woods", "EyeL", "EyeR", "CheekL", "CheekR")}, "Smoke": "Crater", **{f"{a}{s}": b + (s if b != "Body" else "") for s in "LR" for a, b in (("Arm", "Body"), ("Hand", "Arm"), ("Leg", "Body"), ("Shin", "Leg"))}},
    "Centipede": {**{k: "Head" for k in ("FeelerL", "FeelerR", "PincerL", "PincerR", "Glasses")}, **{f"Shoe{n}{i}": f"Seg{i}" for i in SHELLS for n in "LR"}},
    "Hydra": {"Tail": "Body", "TailTip": "Tail", **{f"Leg{k}": "Body" for k in ("FL", "FR", "BL", "BR")}, **{f"Jaw{i}": f"Head{i}" for i in HEADS}},
    "Jellyfish": {"Rim": "Bell", "Lamp": "Bell", "LampOff": "Bell"},
    "Flytrap": {"Jaw": "Head", "Leaf1": "Pot", "Leaf2": "Pot", "Leaf3": "Pot"}, "FlytrapVine": {},
    "Colossus": {"Head": "Body", "Lids": "Head", "Ladder": "Body", "Chest": "Body", **{f"{a}{s}": b + (s if b != "Body" else "") for s in "LR" for a, b in (("Arm", "Body"), ("Hand", "Arm"), ("Leg", "Body"), ("Shin", "Leg"))}},
    "Sandworm": {**{f"Seg{i}": f"Seg{i - 1}" for i in range(2, 11)}, "Head": "Seg1", **{f"Petal{k + 1}": "Head" for k in range(PETALS)}},
    "Cyclops": {"Head": "Body", "Eye": "Head", "Lid": "Head", **{f"{a}{s}": b + (s if b != "Body" else "") for s in "LR" for a, b in (("Arm", "Body"), ("Hand", "Arm"), ("Leg", "Body"), ("Shin", "Leg"))}},
    "HauntedHouse": {**{k: "Body" for k in ("DoorL", "DoorR", "ShutOutL", "ShutInL", "ShutOutR", "ShutInR", "Chimney", "Tongue")},
                     **{f"{k}{c}": b + (c if b != "Body" else "") for c in ("FL", "FR", "BL", "BR") for k, b in (("Leg", "Body"), ("Shin", "Leg"))}},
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


def bow(c, lift=5.556, side=1.944):
    """A leg of the house like HugeArt.leg bends it: the floor lift above the ground, the knee away from the middle."""
    hip, knee = JOINTS["HauntedHouse"]["Leg" + c], JOINTS["HauntedHouse"]["Shin" + c]
    sx, sz = math.copysign(1, hip[0]), math.copysign(1, hip[2])
    sub, dot = lambda a, b: [p - q for p, q in zip(a, b)], lambda a, b: sum(p * q for p, q in zip(a, b))
    size = lambda a: math.sqrt(dot(a, a))
    thigh, to = sub(knee, hip), [sx * side - hip[0], -lift, sz * side - hip[2]]
    a, b, far = size(thigh), SOLE, min(size(to), size(thigh) + SOLE - .01)
    way = [q / size(to) for q in to]
    out = [sx / math.sqrt(2), 0, sz / math.sqrt(2)]
    out = sub(out, [q * dot(out, way) for q in way])
    out = [q / size(out) for q in out]
    co = (a * a + far * far - b * b) / (2 * a * far)
    bent = [w * a * co + o * a * math.sqrt(max(0, 1 - co * co)) for w, o in zip(way, out)]
    shin = sub([w * far for w in way], bent)

    def between(p, q):
        p, q = [v / size(p) for v in p], [v / size(q) for v in q]
        ax = [p[1] * q[2] - p[2] * q[1], p[2] * q[0] - p[0] * q[2], p[0] * q[1] - p[1] * q[0]]
        return around([v / (size(ax) or 1) for v in ax], math.acos(max(-1, min(1, dot(p, q)))))
    up = between(thigh, bent)
    back = [[up[j][i] for j in range(3)] + [0] for i in range(3)] + [[0, 0, 0, 1]]
    return {"Leg" + c: up, "Shin" + c: mul(back, between([0, -1, 0], shin))}


def stems(to=(.3, 6.5, 1), open_=.5):
    """The plant as src/run/client/HugeBodies/Flytrap.luau draws it: five pieces along a bow from the pot to the head, and its leaves around it."""
    a, far = (0, 1.75, 0), lambda p, q, t: [x + (y - x) * t for x, y in zip(p, q)]
    bend = (a[0] - to[0] * .5, a[1] + 3.75, -to[2] * .5)
    at = lambda t: far(far(a, bend, t), far(bend, to, t), t)
    out = {}
    for i in range(5):
        p, q = at(i / 5), at((i + 1) / 5)
        d = [y - x for x, y in zip(p, q)]
        n = math.sqrt(sum(v * v for v in d))
        d = [v / n for v in d]                                                   # its front looks along d
        yaw, tip = math.atan2(d[0], d[2]), -math.asin(d[1])
        out[f"Stem{i + 1}"] = mul(shift(*[u - v for u, v in zip(p, JOINTS["Flytrap"][f"Stem{i + 1}"])]), mul(turn(0, yaw, 0), turn(tip, 0, 0)))
    return {**out, "Head": (.1, .5, 0, *[u - v for u, v in zip(to, JOINTS["Flytrap"]["Head"])]), "Jaw": (open_, 0, 0), **{f"Leaf{i + 1}": mul(turn(0, i * 2.1, 0), turn(.35, 0, 0)) for i in range(3)}}


def lay(way, back, longer=1):
    """How a long piece lies along a way: back is where its top looks while it stands upright. Like HugeArt.lay."""
    n = math.sqrt(sum(v * v for v in way)) or 1
    w = [v / n for v in way]
    ax = [w[2], 0, -w[0]]                                                         # from straight up to the way, by the shortest turn
    k = math.hypot(ax[0], ax[2])
    up = back if k < 1e-3 else [sum(a * b for a, b in zip(row[:3], back)) for row in around([v / k for v in ax], math.acos(max(-1, min(1, w[1]))))[:3]]
    x = [up[1] * w[2] - up[2] * w[1], up[2] * w[0] - up[0] * w[2], up[0] * w[1] - up[1] * w[0]]
    return [[x[i], up[i], w[i] * longer, 0] for i in range(3)] + [[0, 0, 0, 1]]


def bent(a, b, c, d):
    """A line with two handles."""
    return lambda t: [p * (1 - t) ** 3 + q * 3 * t * (1 - t) ** 2 + r * 3 * t * t * (1 - t) + s * t ** 3 for p, q, r, s in zip(a, b, c, d)]


def piece(who, joint, at_, turned):
    """The turn of a joint that puts it at a place in studs."""
    return mul(shift(*[v / GROWN[who] - j for v, j in zip(at_, JOINTS[who][joint])]), turned)


NECK = 4.4                                                                        # how long a piece of neck is, from joint to joint
SHOULDER = {0: (0, 15.9, 5.6), 1: (5.5, 15.0, 5.0), 2: (10.0, 12.6, 4.4)}          # where the necks leave the body, from the middle one out
LEAVES = {0: (0, 1, .3), 1: (.5, 1, .26), 2: (.8, .95, .3)}                     # and which way
LOOKS = (.75, .68, .55, .42, -.62)                                                   # to which side they look
OPEN = (.34, .05, .46, .3, .38)                                                   # how far their mouths are open, from the red one to the purple one


def hydra():
    """The hydra as src/run/client/HugeBodies/Hydra.luau draws it while it roams in the open: every neck on a line from the shoulder to its head."""
    out = {"Tail": (0, -.6, 0), "TailTip": (0, -.7, 0)}
    for i in HEADS:
        d, fan = i - 3, (i - 3) * .5
        side = math.copysign(1, d)
        sh = [v * (side if k == 0 else 1) for k, v in enumerate(SHOULDER[abs(d)])]
        way = [v * (side if k == 0 else 1) for k, v in enumerate(LEAVES[abs(d)])]
        at_ = [side * (0, 12.4, 25)[abs(d)], (33.6, 31.2, 24.4)[abs(d)], 9 + math.cos(fan) * 5]
        face = mul(turn(0, LOOKS[i - 1], 0), turn(.12, 0, 0))
        span = math.dist(at_, sh)
        into = [face[k][2] * .3 + face[k][1] * .7 + (at_[k] - sh[k]) / span * .55 for k in range(3)]      # from below and behind, and a little from where it comes from
        size = math.hypot(*into)
        on = bent(sh, [p + q * span * .36 / math.hypot(*way) for p, q in zip(sh, way)], [p - q * span * .34 / size for p, q in zip(at_, into)], at_)
        for n, name in enumerate(NECKS):
            p, q = on(n / 5), on((n + 1) / 5)
            t = LOOKS[i - 1] * (n + .5) / len(NECKS)                                # the neck turns with its head, bit by bit
            out[f"Neck{i}{name}"] = piece("Hydra", f"Neck{i}{name}", p, lay([b - a for a, b in zip(p, q)], [-math.sin(t), 0, -math.cos(t)], math.dist(p, q) / NECK))
        out[f"Head{i}"] = piece("Hydra", f"Head{i}", at_, face)
        if i == 4:                                                                # on its nose, while it sleeps
            out["Bubble"] = piece("Hydra", "Bubble", [at_[k] + face[k][0] * 1 + face[k][1] * 2.9 + face[k][2] * 9.3 for k in range(3)], face)
        out[f"Jaw{i}"] = (OPEN[i - 1], 0, 0)
    return out


RIBBON, BEADS = 6.5, 8.8                                                            # how long a piece of ribbon and a piece of chain is


def strand(names, on, back, full, least=1):
    """Pieces along a line from its lower end upwards. What is left over is shorter, and goes up into the bell. The rest is away."""
    long = sum(math.dist(on(k / 20), on(k / 20 + .05)) for k in range(20))
    each, out = max(full * least, long / len(names)), {}
    for n, name in enumerate(names):
        if n * each < long - .3:
            p, q = on(1 - n * each / long), on(1 - min(1, (n + 1) * each / long))
            out[name] = piece("Jellyfish", name, p, lay([b - a for a, b in zip(p, q)], back, math.dist(p, q) / full))
        else:
            out[name] = piece("Jellyfish", name, (4.5, 50.3, 0), shrunk())
    return out


def shrunk():
    return [[.01, 0, 0, 0], [0, .01, 0, 0], [0, 0, .01, 0], [0, 0, 0, 1]]


def jelly(high=(25, 26, 27, 26, 27, 26), ring=21):
    """The jellyfish as src/run/client/HugeBodies/Jellyfish.luau draws it, with its handles pulled up a bit, and all of it set down on the lowest of them."""
    out = {}
    for i in THREADS:
        a = -(i - .5) * math.pi / 3                                                     # its face looks out between two ribbons
        o, s = (math.sin(a), 0, math.cos(a)), (math.cos(a), 0, -math.sin(a))
        top, bar = [v * 13.4 + (49.2 if k == 1 else 0) for k, v in enumerate(o)], [v * ring + (high[i - 1] if k == 1 else 0) for k, v in enumerate(o)]
        end = [bar[0], bar[1] + 3.85, bar[2]]
        span = math.dist(top, end)
        w = .12 * (1 if i in (1, 2, 3) else -1)
        on = bent(top, [t + span * ((-.4 if k == 1 else 0) - .14 * o[k] + w * s[k]) for k, t in enumerate(top)], [t + span * ((.4 if k == 1 else 0) + .26 * o[k] - w * s[k]) for k, t in enumerate(end)], end)
        out.update(strand([f"Thread{i}{n}" for n in RIBBONS], on, o, RIBBON, .7))
        out[f"Hook{i}"] = piece("Jellyfish", f"Hook{i}", bar, turn(0, a, 0))
    low = lambda t: [0, 50 - 15 * t, 4.3]
    out.update(strand([f"Cord{i}" for i in range(1, 6)], low, [0, 0, 1], BEADS))
    out["Cord6"] = piece("Jellyfish", "Cord6", low(1.05), turn(0, 0, 0))
    out["LampOff"] = piece("Jellyfish", "LampOff", (4.5, 50.3, 0), shrunk())                                                         # it is lit
    sink = [[1, 0, 0, 0], [0, 1, 0, -(min(high) - .45) / GROWN["Jellyfish"]], [0, 0, 1, 0], [0, 0, 0, 1]]
    return {"Bell": sink, **{k: v if k == "LampOff" else mul(sink, v) for k, v in out.items()}}


def crawl():
    """The centipede as it rests on the ground: on a winding way, everything behind the head where the head has been."""
    way, spot, step = [], [0.0, 0.0, .5], .25                                      # backwards from its nose
    for n in range(620):
        s = n * step
        way.append((spot[0], spot[1], spot[2]))
        spot[2] = .5 + 1.5 * math.sin(s / 21) + .9 * (s > 70) * (s - 70) / 52
        spot[0] -= math.sin(spot[2]) * step
        spot[1] -= math.cos(spot[2]) * step
    def on(s):
        return way[int(s / step)]
    out = {}
    def at_(joint, s, high):
        x, z, yaw = on(s)
        return piece("Centipede", joint, (x, high, z), turn(0, yaw, 0))
    out["Head"] = at_("Head", 0, 8)
    for i in SHELLS:
        out[f"Seg{i}"] = at_(f"Seg{i}", 2 + 7 * i, 7)
    out["Tail"] = at_("Tail", 121, 7)
    for k, (i, side) in enumerate(((1, 1), (5, -1), (9, 1)), 1):
        x, z, yaw = on(2 + 7 * i)
        p = (x + side * 5.0 * math.cos(yaw) + 1.5 * math.sin(yaw), 2.9, z - side * 5.0 * math.sin(yaw) + 1.5 * math.cos(yaw))
        out[f"Lace{k}"] = piece("Centipede", f"Lace{k}", p, turn(0, yaw, 0))
        out[f"LaceTied{k}"] = piece("Centipede", f"LaceTied{k}", p, shrunk())
    return out


POSE = {
    "SkyWhale": {"Body": (0, 0, 0, 0, -17, 0)},                     # it is set down on its belly
    "SkyWhaleRoom": {"Room": (0, 0, 0, 0, .45, 0), **{f"Chair{i + 1}": turn(0, a, 0) for i, a in enumerate((-1.25, 1.25, -.8, .8))}},
    "WalkingVolcano": {"MouthOpen": shrunk()},
    "Centipede": crawl(),
    "Jellyfish": jelly(),
    "Hydra": hydra(),
    "Flytrap": stems(),
    "FlytrapVine": {"VineA": (0, PI / 2, 0, -3, .45, 0), "VineB": (0, PI / 2, 0, 0, .45, -3), "Flower": (0, 0, 0, -1.2, 1.5, -5.3), "Bud": (PI, 0, 0, 1.5, 1.4, -5.3)},
    "Colossus": {"Lids": (0, 0, 0, 0, .85, 0)},
    # out of the ground with its mouth open, and the back half still in its furrow
    "Sandworm": {"Seg1": (-.72, 0, 0, 0, 2.9, 6.0), "Head": (.4, .1, 0), "Seg2": (.03, .06, 0), "Seg3": (.1, .07, 0), "Seg4": (.16, .07, 0), "Seg5": (.2, .07, 0), "Seg6": (.2, .07, 0), "Seg7": (.12, .05, 0),
                 "Seg8": (.02, .05, 0), "Seg9": (-.05, .04, 0), "Seg10": (-.1, .03, 0), **{f"Petal{k + 1}": opened(k, 1.35) for k in range(PETALS)}},
    "Cyclops": {"Lid": (-WAKE, 0, 0)},
    "HauntedHouse": {"Body": (0, 0, 0, 0, 1.045, 0), "DoorL": (0, 1.95, 0), "DoorR": (0, -1.95, 0), **{k: m for c in CORNERS for k, m in bow(c).items()}},
}


def place(who, joint, pose=None):
    """Where a piece goes when its joints are turned, as a 4x4 matrix in Blender's axes (front -Y, Z up)."""
    pose, m, chain = POSE.get(who, {}) if pose is None else pose, shift(0, 0, 0), []
    while joint:
        chain.append(joint)
        joint = UP[who].get(joint)
    for j in chain[::-1]:
        if j in pose:
            p, (x, h, z) = pose[j], BEND.get(who, {}).get(j, JOINTS[who][j])
            t = p if isinstance(p[0], list) else mul(shift(*p[3:]), turn(*p[:3])) if len(p) == 6 else turn(*p)
            m = mul(m, mul(shift(x, h, z), mul(t, shift(-x, -h, -z))))
    a, b = [[1, 0, 0, 0], [0, 0, -1, 0], [0, 1, 0, 0], [0, 0, 0, 1]], [[1, 0, 0, 0], [0, 0, 1, 0], [0, -1, 0, 0], [0, 0, 0, 1]]      # x, height, front -> x, y, z and back
    return mul(mul(a, m), b)



SAME = {**{f"SkyWhaleRoom_Chair{i}": "Chair1" for i in (2, 3, 4)}, **{f"Centipede_Seg{i}": "Seg1" for i in range(2, 17)}, **{f"Centipede_Shoe{n}{i}": f"Shoe{n}{(i - 1) % 4 + 1}" for i in range(5, 17) for n in "LR"},
        **{f"Centipede_{k}{i}": f"{k}1" for i in (2, 3) for k in ("Lace", "LaceTied")},
        "Flytrap_Leaf2": "Leaf1", "Flytrap_Leaf3": "Leaf1", **{f"Hydra_Neck{i}{n}": f"Neck1{n}" for i in range(2, 6) for n in NECKS},
        **{f"Jellyfish_Thread{i}{n}": "Thread1A" for i in THREADS for n in RIBBONS if (i, n) != (1, "A")}, **{f"Jellyfish_Hook{i}": "Hook1" for i in range(2, 7)}, **{f"Jellyfish_Cord{i}": "Cord1" for i in range(2, 6)}}                       # one model for several joints


def laid(who, joint):
    """Which piece a joint shows, and where it goes in the picture."""
    like, m = SAME.get(f"{who}_{joint}", joint), place(who, joint)
    (x, h, z), (a, b, c) = JOINTS[who][joint], JOINTS[who][like]
    return f"{who}_{like}", mul(m, shift(x - a, c - z, h - b)) if like != joint else m


def grown(piece):
    """How big a piece is in the game, and the height that is 0 there: (times, height). For stage.py and the upload."""
    who = piece.split("_")[0]
    return GROWN.get(piece, GROWN.get(who, 1)), DOWN.get(who, 0)


def studs(who, joint):
    """Where a joint is in the game: left, up, front."""
    k, down = grown(f"{who}_{joint}")
    x, h, z = JOINTS[who][joint]
    return round(x * k, 2), round((h - down) * k, 2), round(z * k, 2)


if __name__ == "__main__":                                                     # the numbers of src/run/shared/HugeBodies.luau
    for w in JOINTS:
        print(w, {j: studs(w, j) for j in JOINTS[w]})

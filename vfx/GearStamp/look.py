"""Draws what film.luau wrote down, as a strip of pictures. numpy and Pillow only, for instance the Python of Flare.

  python vfx/GearStamp/look.py film.json strip.png [columns] [width of one picture]
"""
import json, math, pathlib, subprocess, sys
from concurrent.futures import ProcessPoolExecutor

import numpy as np
from PIL import Image, ImageDraw

ROOT = pathlib.Path(__file__).resolve().parents[2]
MODELS = ROOT / "assets/.local/CapsuleRun/Gear/baked"
if not MODELS.exists():  # a worktree has no models of its own
    MODELS = pathlib.Path(subprocess.run(["git", "rev-parse", "--path-format=absolute", "--git-common-dir"], cwd=ROOT, capture_output=True, text=True).stdout.strip()).parent / "assets/.local/CapsuleRun/Gear/baked"
CREATURES = MODELS.parents[2] / "Creatures/baked"
pictures, meshes = {}, {}
SUN = np.array([.45, .8, -.38]); SUN /= np.linalg.norm(SUN)


def art(name):
    if name not in pictures:
        bare = name[2:] if name.startswith("Fx") else name
        found = [MODELS / "textures" / name] if name.startswith("Gear_") else [CREATURES / "textures" / name] if name.startswith("Creatures_") else list((ROOT / "vfx").glob("*/baked/" + bare)) + list((ROOT / "vfx").glob("*/baked/" + name))
        a = np.asarray(Image.open(found[0]).convert("RGBA"), dtype=np.float32) / 255 if found else np.ones((2, 2, 4), np.float32) * [1, 0, 1, 1]
        levels = [a]  # smaller and smaller, as Studio does
        while min(levels[-1].shape[:2]) > 8:
            b = levels[-1]
            b = b[:b.shape[0] // 2 * 2, :b.shape[1] // 2 * 2]
            levels.append((b[::2, ::2] + b[1::2, ::2] + b[::2, 1::2] + b[1::2, 1::2]) / 4)
        pictures[name] = levels
    return pictures[name]


def mesh(name):
    """A finished model: its triangles round its own middle, and its picture."""
    if name not in meshes and "#" in name:  # a piece of a creature, and which of its surfaces
        bare, slot = name.split("#")
        row = json.loads((CREATURES / "models" / f"{bare}.json").read_text())
        blob = np.load(CREATURES / "models" / f"{bare}.npz")[slot].reshape(-1, 3, 11)
        meshes[name] = blob, np.array(row["parts"][slot]["size"]), row["sheet"] + "_color.png" if slot == "Body" else None
    if name not in meshes:
        row = json.loads((MODELS / "models" / f"{name}.json").read_text())
        blob = np.load(MODELS / "models" / f"{name}.npz")["Body"].reshape(-1, 3, 11)
        meshes[name] = blob, np.array(row["parts"]["Body"]["size"]), row["sheet"] + "_color.png"
    return meshes[name]


def place(c):
    return np.array(c[3:]).reshape(3, 3), np.array(c[:3])


class Shot:
    def __init__(self, data, wide, dark):
        self.w, self.h = wide * 2, wide * 9 // 8
        self.dark, self.data = dark, data
        self.turn, self.at = place(data["camera"])
        self.scale = self.h / 2 / math.tan(math.radians(data["view"] / 2))
        self.depth = np.full((self.h, self.w), 1e9, np.float32)
        sky = np.linspace(0, 1, self.h)[:, None, None]
        top, low = ([.05, .05, .07], [.10, .09, .10]) if dark else ([.47, .68, .92], [.85, .90, .94])
        self.image = np.broadcast_to(np.array(top) * (1 - sky) + np.array(low) * sky, (self.h, self.w, 3)).astype(np.float32).copy()
        self.later = []
        self.marks, self.under, self.mark = np.zeros((self.h, self.w), np.int16), [None], 0

    def eye(self, p):
        return (np.asarray(p, float) - self.at) @ self.turn

    def light(self, spots, normal, glow, two=False):
        """How bright a surface is at these places."""
        if glow:
            return np.ones(spots.shape[:-1] + (3,), np.float32) * 1.25
        bounce = .5 + .5 * normal[1]
        if self.dark:
            out = np.ones(spots.shape) * np.array([.26, .25, .28]) * (.65 + .35 * bounce)
        else:
            sun = abs(normal @ SUN) if two else max(0, normal @ SUN)
            out = np.ones(spots.shape) * (np.array([.42, .45, .52]) * (.7 + .3 * bounce) + np.array([.62, .58, .48]) * sun)
        for one in self.data["lights"]:
            to = np.array(one["at"]) - spots
            far = np.linalg.norm(to, axis=-1)
            hits = np.clip((to @ normal) / np.maximum(far, .01), .12, 1)
            out = out + (np.clip(1 - far / one["range"], 0, 1) ** 1.6 * hits * one["bright"] * .30)[..., None] * np.array(one["color"])
        return out

    def triangle(self, p, uv, normal, color, picture=None, clear=0, glow=False, write=True, lit=1, two=False, tint=(1, 1, 1), push=0, adds=0, bright=1):
        """p: three places in the world. uv: where in the picture, already for this face."""
        e = self.eye(p)
        z = -e[:, 2]
        if (z < .15).any():
            if (z < .15).all():
                return
            return self.clip(p, uv, normal, color, picture, clear, glow, write, lit, two, tint, push, adds, bright)
        x, y = self.w / 2 + e[:, 0] / z * self.scale, self.h / 2 - e[:, 1] / z * self.scale
        x0, x1 = max(0, int(x.min())), min(self.w, int(x.max()) + 2)
        y0, y1 = max(0, int(y.min())), min(self.h, int(y.max()) + 2)
        if x0 >= x1 or y0 >= y1:
            return
        area = (x[1] - x[0]) * (y[2] - y[0]) - (x[2] - x[0]) * (y[1] - y[0])
        if abs(area) < 1e-6:
            return
        gx, gy = np.meshgrid(np.arange(x0, x1) + .5, np.arange(y0, y1) + .5)
        b = ((gx - x[0]) * (y[2] - y[0]) - (x[2] - x[0]) * (gy - y[0])) / area
        c = ((x[1] - x[0]) * (gy - y[0]) - (gx - x[0]) * (y[1] - y[0])) / area
        a = 1 - b - c
        inside = (a >= -1e-5) & (b >= -1e-5) & (c >= -1e-5)
        w = a / z[0] + b / z[1] + c / z[2]
        with np.errstate(divide="ignore", invalid="ignore"):
            deep = 1 / w
        near = self.depth[y0:y1, x0:x1]
        inside &= (w > 0) & (deep - push <= near)
        if not inside.any():
            return
        a, b, c, deep = a[inside] / z[0], b[inside] / z[1], c[inside] / z[2], deep[inside]
        spots = (a[:, None] * p[0] + b[:, None] * p[1] + c[:, None] * p[2]) * deep[:, None]
        base, alpha = np.array(color, np.float32)[None, :], np.full(len(deep), 1 - clear, np.float32)
        if picture is not None:
            u = (a[:, None] * uv[0] + b[:, None] * uv[1] + c[:, None] * uv[2]) * deep[:, None]
            levels = art(picture)
            d, f = uv[1] - uv[0], uv[2] - uv[0]
            size = abs(d[0] * f[1] - d[1] * f[0]) * levels[0].shape[0] * levels[0].shape[1]
            level = levels[int(np.clip(.5 * math.log2(max(1, size / abs(area))), 0, len(levels) - 1))]
            hh, ww = level.shape[:2]
            fx, fy = u[:, 0] * ww - .5, u[:, 1] * hh - .5
            ix, iy = np.floor(fx).astype(int), np.floor(fy).astype(int)
            tx, ty = (fx - ix)[:, None], (fy - iy)[:, None]
            s = (level[iy % hh, ix % ww] * (1 - tx) + level[iy % hh, (ix + 1) % ww] * tx) * (1 - ty) + (level[(iy + 1) % hh, ix % ww] * (1 - tx) + level[(iy + 1) % hh, (ix + 1) % ww] * tx) * ty
            base, alpha = s[:, :3] * np.array(tint), alpha * s[:, 3]
        shade = self.light(spots, normal, glow, two)
        out = np.clip(base * (shade * lit + 1 - lit) * bright, 0, 1)
        if self.mark and self.under[self.mark]:
            row = self.under[self.mark]
            out = out * row["clear"] + np.array(row["fill"]) * (1 - row["clear"])
        part = self.image[y0:y1, x0:x1]
        part[inside] = part[inside] * (1 - alpha[:, None] * (1 - adds)) + np.clip(out, 0, 1) * alpha[:, None]   # adds: LightEmission, which lets what is behind shine through
        if write:
            near[inside] = deep
            self.marks[y0:y1, x0:x1][inside] = self.mark

    def clip(self, p, uv, *rest):
        """A triangle that reaches behind the eyes is cut off in front of them."""
        e = -self.eye(p)[:, 2]
        points, marks = [], []
        for i in range(3):
            j = (i + 1) % 3
            if e[i] >= .2:
                points.append(p[i]); marks.append(uv[i])
            if (e[i] >= .2) != (e[j] >= .2):
                t = (.2 - e[i]) / (e[j] - e[i])
                points.append(p[i] + (p[j] - p[i]) * t); marks.append(uv[i] + (uv[j] - uv[i]) * t)
        for k in range(1, len(points) - 1):
            self.triangle(np.array([points[0], points[k], points[k + 1]]), np.array([marks[0], marks[k], marks[k + 1]]), *rest)

    def quad(self, p, uv, normal, *rest, **more):
        p, uv = np.asarray(p, float), np.asarray(uv, float)
        self.triangle(p[[0, 1, 2]], uv[[0, 1, 2]], normal, *rest, **more)
        self.triangle(p[[0, 2, 3]], uv[[0, 2, 3]], normal, *rest, **more)

    # corners of each face, seen from outside: top left, top right, bottom right, bottom left, as Roblox lays a Decal on them.
    # On a top side the upper edge of a picture is at +Z, measured in Studio. The bottom side has not been measured.
    FACES = {"Top": ([(1, 1, 1), (-1, 1, 1), (-1, 1, -1), (1, 1, -1)], (0, 1, 0)), "Bottom": ([(1, -1, -1), (-1, -1, -1), (-1, -1, 1), (1, -1, 1)], (0, -1, 0)),
             "Front": ([(1, 1, -1), (-1, 1, -1), (-1, -1, -1), (1, -1, -1)], (0, 0, -1)), "Back": ([(-1, 1, 1), (1, 1, 1), (1, -1, 1), (-1, -1, 1)], (0, 0, 1)),
             "Right": ([(1, 1, 1), (1, 1, -1), (1, -1, -1), (1, -1, 1)], (1, 0, 0)), "Left": ([(-1, 1, -1), (-1, 1, 1), (-1, -1, 1), (-1, -1, -1)], (-1, 0, 0))}

    def part(self, one):
        turn, at = place(one["at"])
        half, clear = np.array(one["size"]) / 2, one["clear"]
        color = one["color"]
        if one.get("mesh"):
            blob, size, picture = mesh(one["mesh"])
            scale = half * 2 / size
            p = (blob[:, :, :3] * scale) @ turn.T + at
            normals = (blob[:, :, 3:6] / np.maximum(scale, 1e-6)) @ turn.T
            normals /= np.maximum(np.linalg.norm(normals, axis=2, keepdims=True), 1e-6)
            flat = np.cross(p[:, 1] - p[:, 0], p[:, 2] - p[:, 0])
            flat *= np.sign((flat * normals.sum(1)).sum(1))[:, None]
            seen = (flat * (self.at - p.mean(1))).sum(1) > 0

            def body():
                keep = self.depth.copy() if clear >= .01 else None
                for i in np.flatnonzero(seen):
                    n = normals[i].mean(0)
                    n /= max(np.linalg.norm(n), 1e-6)
                    look = self.at - p[i].mean(0)
                    shine = max(0, n @ (lambda h: h / np.linalg.norm(h))(look / np.linalg.norm(look) + SUN)) ** 60 * .55
                    self.triangle(p[i], blob[i, :, 6:8], n, color, picture=picture, clear=clear, glow=one["glows"], tint=np.array(color) * (1 + shine))
                if keep is not None:
                    self.depth[:] = keep
            if clear < .01:
                body()
            elif clear < .99:
                self.later.append((np.linalg.norm(at - self.at), 0, body))
            return
        faces = []  # corners, normal
        if one["shape"] == "Cylinder":
            ring = [(math.cos(a), math.sin(a)) for a in np.linspace(0, 2 * math.pi, 25)]
            for (a, b), (c, d) in zip(ring, ring[1:]):
                n = np.array([0, a + c, b + d]); n = n / np.linalg.norm(n)
                faces.append(([(-1, a, b), (1, a, b), (1, c, d), (-1, c, d)], n))
                faces.append(([(1, 0, 0), (1, a, b), (1, c, d), (1, 0, 0)], (1, 0, 0)))
                faces.append(([(-1, 0, 0), (-1, a, b), (-1, c, d), (-1, 0, 0)], (-1, 0, 0)))
        elif one["shape"] == "Ball":
            def on(i, j):
                a, b = i * math.pi / 9, j * math.pi / 9
                return (math.sin(a) * math.cos(b), math.cos(a), math.sin(a) * math.sin(b))
            for i in range(9):
                for j in range(18):
                    faces.append(([on(i, j), on(i, j + 1), on(i + 1, j + 1), on(i + 1, j)], on(i + .5, j + .5)))
        elif one["shape"] == "Wedge":
            n = np.array([0, half[2], -half[1]]); n = n / np.linalg.norm(n)
            faces = [([(-1, 1, 1), (1, 1, 1), (1, -1, -1), (-1, -1, -1)], n), ([(1, 1, 1), (1, -1, 1), (1, -1, -1), (1, 1, 1)], (1, 0, 0)), ([(-1, 1, 1), (-1, -1, 1), (-1, -1, -1), (-1, 1, 1)], (-1, 0, 0)),
                     self.FACES["Back"], self.FACES["Bottom"]]
        else:
            faces = list(self.FACES.values())
        for corners, n in faces:
            p, normal = at + (np.array(corners) * half) @ turn.T, turn @ np.array(n, float)
            if normal @ (self.at - p.mean(0)) <= 0:
                continue
            if clear < .01:
                self.quad(p, np.zeros((4, 2)), normal, color, glow=one["glows"])
            elif clear < .99:
                far = np.linalg.norm(p.mean(0) - self.at)
                self.later.append((far, 0, lambda p=p, normal=normal: self.quad(p, np.zeros((4, 2)), normal, color, clear=clear, glow=one["glows"], write=False)))
        for order, pic in enumerate(one["pictures"]):
            corners, n = self.FACES[pic["face"]]
            p, normal = at + (np.array(corners) * half) @ turn.T, turn @ np.array(n, float)
            if normal @ (self.at - p.mean(0)) <= 0:
                continue
            uv = np.array([(0, 0), (1, 0), (1, 1), (0, 1)], float)
            if pic.get("tile"):
                a, b, c, d = pic["tile"]
                wide, high = np.linalg.norm(p[1] - p[0]), np.linalg.norm(p[3] - p[0])
                uv = uv * [wide / a, high / b] + [c / a, d / b]
            far = np.linalg.norm(p.mean(0) - self.at) + 1000 - at[1] * 5 if abs(normal[1]) > .9 else np.linalg.norm(p.mean(0) - self.at) + 900
            self.later.append((far, order, lambda p=p, uv=uv, normal=normal, pic=pic: self.quad(p, uv, normal, (1, 1, 1), picture=pic["art"], clear=pic["clear"], tint=pic["color"], write=False, push=.04)))

    def beam(self, one):
        (ta, a), (tb, b) = place(one["a"]), place(one["b"])
        p1, p2 = a + ta[:, 0] * one["c0"], b - tb[:, 0] * one["c1"]
        count = max(2, one["segments"])
        t = np.linspace(0, 1, count + 1)[:, None]
        line = (1 - t) ** 3 * a + 3 * (1 - t) ** 2 * t * p1 + 3 * (1 - t) * t * t * p2 + t ** 3 * b
        along = np.gradient(line, axis=0)
        long = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(line, axis=0), axis=1))])
        if long[-1] < .02:
            return
        if one["face"]:
            side = np.cross(along, self.at - line)
        else:
            side = ta[:, 1] * (1 - t) + tb[:, 1] * t
        side = side / np.maximum(np.linalg.norm(side, axis=1, keepdims=True), 1e-6)
        wide = one["w0"] * (1 - t) + one["w1"] * t
        v = long / one["tile"] - one["move"] if one["tile"] else long / long[-1]
        left, right = line - side * wide / 2, line + side * wide / 2
        for i in range(count):
            p = np.array([left[i], right[i], right[i + 1], left[i + 1]])
            uv = np.array([(0, v[i]), (1, v[i]), (1, v[i + 1]), (0, v[i + 1])])
            n = np.cross(side[i], along[i]); n = n / max(np.linalg.norm(n), 1e-6)
            k = float(t[i, 0])
            clear = np.interp(k, [0, .5, 1], one["clear"])
            self.later.append((np.linalg.norm(p.mean(0) - self.at) - 1 - one.get("push", 0), 50, lambda p=p, uv=uv, n=n, clear=clear, k=k: self.quad(p, uv, n, (1, 1, 1), picture=one["art"], clear=clear, tint=np.array(one["color"]) if "colors" not in one else np.array([np.interp(k, [0, .25, .5, .75, 1], [c[j] for c in one["colors"]]) for j in range(3)]), write=False, two=True, push=max(.02, one.get("push", 0)), adds=one.get("adds", 0), bright=one.get("bright", 1), lit=one["lit"])))

    def particle(self, one):
        if one["size"] < .01 or one["clear"] > .99:
            return
        at, half = np.array(one["at"]), one["size"] / 2
        right, up = self.turn[:, 0], self.turn[:, 1]
        if one["along"] == "VelocityParallel":
            way = np.array(one["move"]); way = way / max(np.linalg.norm(way), 1e-6)
            right = way
            up = np.cross(self.at - at, way); up = up / max(np.linalg.norm(up), 1e-6)
            c, s = math.cos(math.radians(one["turn"])), math.sin(math.radians(one["turn"]))
            right, up = right * c + up * s, up * c - right * s
        elif one["along"] == "VelocityPerpendicular":
            right, up = np.array([1., 0, 0]), np.array([0, 0, -1.])
        else:
            c, s = math.cos(math.radians(one["turn"])), math.sin(math.radians(one["turn"]))
            right, up = right * c + up * s, up * c - right * s
        p = np.array([at - right * half + up * half, at + right * half + up * half, at + right * half - up * half, at - right * half - up * half])
        k, x, y = one["sheet"], one["cell"] % one["sheet"], one["cell"] // one["sheet"]
        uv = (np.array([(0, 0), (1, 0), (1, 1), (0, 1)], float) * .98 + .01 + [x, y]) / k
        n = self.turn[:, 2] * .5 + np.array([0, .7, 0]); n = n / np.linalg.norm(n)
        self.later.append((np.linalg.norm(at - self.at) - one["front"], 60, lambda: self.quad(p, uv, n, (1, 1, 1), picture=one["art"], clear=one["clear"], tint=one["color"], write=False, lit=one["lit"], two=True, push=one["front"])))

    def paste(self, name, cut, x, y, wide, high, turn, clear, color=(1, 1, 1)):
        """A flat picture over the finished view, in pixels round its middle."""
        level = art(name)[0]
        if cut and cut[2]:
            level = level[int(cut[1]):int(cut[1] + cut[3]), int(cut[0]):int(cut[0] + cut[2])]
        gx, gy = np.meshgrid(np.arange(self.w) + .5 - x, np.arange(self.h) + .5 - y)
        c, s = math.cos(math.radians(turn)), math.sin(math.radians(turn))
        u, v = (gx * c + gy * s) / wide + .5, (gy * c - gx * s) / high + .5
        inside = (u >= 0) & (u < 1) & (v >= 0) & (v < 1)
        px = level[(v[inside] * level.shape[0]).astype(int), (u[inside] * level.shape[1]).astype(int)]
        alpha = (px[:, 3] * (1 - clear))[:, None]
        self.image[inside] = self.image[inside] * (1 - alpha) + px[:, :3] * np.array(color) * alpha

    def draw(self):
        known = {}
        for one in self.data["parts"]:
            row = one.get("marked")
            if row and row["id"] not in known:
                known[row["id"]] = len(self.under)
                self.under.append(row)
            self.mark = known[row["id"]] if row else 0
            self.part(one)
        self.mark = 0
        for k, row in enumerate(self.under):                           # a line of two pixels round everything under one Highlight
            if row and row["lineClear"] < .99:
                inside = self.marks == k
                wide = inside.copy()
                for shift in ((2, 0), (-2, 0), (0, 2), (0, -2), (1, 1), (-1, -1), (1, -1), (-1, 1)):
                    wide |= np.roll(inside, shift, (0, 1))
                edge = wide & ~inside
                self.image[edge] = self.image[edge] * row["lineClear"] + np.array(row["line"]) * (1 - row["lineClear"])
        for one in self.data["beams"]:
            self.beam(one)
        for one in self.data["particles"]:
            self.particle(one)
        for _, _, act in sorted(self.later, key=lambda x: (-x[0], x[1])):
            act()
        for one in self.data["boards"]:
            e = self.eye(one["at"])
            if e[2] < -.2:
                size = one["size"] / -e[2] * self.scale
                self.paste(one["art"], one["cut"], self.w / 2 + e[0] / -e[2] * self.scale, self.h / 2 - e[1] / -e[2] * self.scale, size, size, one["turn"], 0)
        if self.data["ink"]:
            grey = self.image @ np.array([.3, .59, .11])
            grey = np.clip((grey - .5) * 1.85 + .42, 0, 1)[..., None]
            self.image = (grey * np.array([.91, .87, 1])).astype(np.float32)
        for one in self.data["gui"]:
            wide, high = one["size"][0] * self.w, one["size"][1] * self.h
            x, y = one["at"][0] * self.w + (.5 - one["pin"][0]) * wide, one["at"][1] * self.h + (.5 - one["pin"][1]) * high
            self.paste(one["art"], one.get("cut"), x, y, wide, high, one["turn"], one["clear"], one["color"])
        a = np.clip(self.image, 0, 1)
        a = (a[::2, ::2] + a[1::2, ::2] + a[::2, 1::2] + a[1::2, 1::2]) / 4
        return Image.fromarray((a * 255).astype(np.uint8))


def one(job):
    return Shot(*job).draw()


def main():
    film = json.loads(pathlib.Path(sys.argv[1]).read_text())
    across, wide = int(sys.argv[3]) if len(sys.argv) > 3 else 4, int(sys.argv[4]) if len(sys.argv) > 4 else 480
    only = [int(i) for i in sys.argv[5].split(",")] if len(sys.argv) > 5 else range(len(film["shots"]))
    with ProcessPoolExecutor(4) as pool:
        shots = list(zip((film["shots"][i]["t"] for i in only), pool.map(one, [(film["shots"][i], wide, film["dark"]) for i in only])))
    w, h = shots[0][1].size
    sheet = Image.new("RGB", (across * (w + 6) + 6, -(-len(shots) // across) * (h + 6) + 6), (18, 16, 22))
    pen = ImageDraw.Draw(sheet)
    for i, (t, picture) in enumerate(shots):
        x, y = 6 + i % across * (w + 6), 6 + i // across * (h + 6)
        sheet.paste(picture, (x, y))
        pen.rectangle((x, y, x + 46, y + 14), fill=(18, 16, 22))
        pen.text((x + 4, y + 2), "%.2f s" % t, fill=(255, 241, 210))
    sheet.save(sys.argv[2])


if __name__ == "__main__":
    main()

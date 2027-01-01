"""The rubber of the belts: meshes whose picture runs evenly along the belt, and the picture itself (python rubber.py <folder>).

The picture is one belt wide and 4 studs long with four cross plates, and repeats along v. A game script scrolls it with v."""
import json
import os
import sys

import numpy as np

SHEET = "Airport_Belt"


def export(name, out, rows):
    """rows: points across the belt and their v. Same file as kit.export writes, with coordinates for the belt picture."""
    tris = []
    for (a, va), (b, vb) in zip(rows, rows[1:]):
        n = len(a) - 1
        for k in range(n):
            p = [np.array(q, float) for q in (a[k], a[k + 1], b[k + 1], b[k])]
            t = [(k / n, va), ((k + 1) / n, va), ((k + 1) / n, vb), (k / n, vb)]
            tris += [[(p[i], t[i]) for i in tri] for tri in ((0, 1, 2), (0, 2, 3))]
    flat = []
    for tri in tris:
        nrm = np.cross(tri[1][0] - tri[0][0], tri[2][0] - tri[0][0])
        nrm /= max(np.linalg.norm(nrm), 1e-9)
        if nrm[2] < -.95:                                   # only the lips at the ends may look a little down
            raise ValueError(f"{name}: a face looks down {nrm}")
        flat.append((tri, nrm))
    rows_ = []
    for tri, nrm in flat:
        e, f = tri[1][0] - tri[0][0], tri[2][0] - tri[0][0]
        du, dv = np.subtract(tri[1][1], tri[0][1]), np.subtract(tri[2][1], tri[0][1])
        det = du[0] * dv[1] - dv[0] * du[1]
        tan = (e * dv[1] - f * du[1]) / det
        tan /= np.linalg.norm(tan)
        for (x, y, z), (u, v) in tri:
            rows_.append((x, z, -y, nrm[0], nrm[2], -nrm[1], u, v, tan[0], tan[2], -tan[1]))
    data = np.array(rows_, np.float32)
    lo, hi = data[:, :3].min(0), data[:, :3].max(0)
    mid = (lo + hi) / 2
    data[:, :3] -= mid
    part = {"tris": len(flat), "centre": [round(float(v), 4) for v in mid], "size": [round(float(v), 4) for v in hi - lo]}
    row = {"parts": {"Body": part}, "raw": len(flat), "made": {"names": ["arub:rubber"], "faces": [0] * len(flat)}, "centre": part["centre"], "size": part["size"], "tris": len(flat)}
    os.makedirs(out, exist_ok=True)
    np.savez_compressed(os.path.join(out, name + ".npz"), Body=data)
    with open(os.path.join(out, name + ".json"), "w") as f:
        json.dump(row, f)
    print("MODEL", name, len(flat), part["size"], flush=True)


def publish(out, names):
    """The meshes already have their coordinates, so they only get the name of their picture."""
    for folder in ("models", "textures"):
        (out / "baked" / folder).mkdir(parents=True, exist_ok=True)
    for name in names:
        row = json.loads((out / "models" / (name + ".json")).read_text())
        row["sheet"] = SHEET
        (out / "baked/models" / (name + ".npz")).write_bytes((out / "models" / (name + ".npz")).read_bytes())
        (out / "baked/models" / (name + ".json")).write_text(json.dumps(row))
    paint(out / "baked/textures")


def paint(folder, wide=1024, high=512):
    import cv2
    rnd = np.random.default_rng(5)

    def noise(a, b):
        """Smooth noise that repeats in both directions: a cells across, b along."""
        g = rnd.random((b, a)).astype("f")
        g = np.pad(g, 4, mode="wrap")
        k = (wide // a, high // b)
        return cv2.resize(g, None, fx=k[0], fy=k[1], interpolation=cv2.INTER_CUBIC)[4 * k[1]:4 * k[1] + high, 4 * k[0]:4 * k[0] + wide]
    x, y = np.meshgrid((np.arange(wide) + .5) / wide, (np.arange(high) + .5) / high)
    plate_ = y * 4 % 1                                     # 0 to 1 along one cross plate
    edge = np.minimum(plate_, 1 - plate_)
    height = np.clip((edge - .028) / .05, 0, 1)
    rim = np.clip(1 - abs(edge - .085) / .035, 0, 1)
    ribs = .5 + .5 * np.cos(plate_ * 2 * np.pi * 5)        # five low ribs on every plate
    tone = .80 + .10 * ribs * height + .22 * rim * (plate_ < .5) + .08 * rim * (plate_ >= .5)
    tone *= .22 + .78 * height
    which = (y * 4).astype(int) % 4
    tone *= np.array([1.0, .93, 1.06, .97])[which]
    walked = np.exp(-((x - .5) / .27) ** 2)                # what lay on it rubbed the middle lighter
    tone += height * (.16 * walked * noise(16, 8) + .16 * (noise(32, 16) - .5) + .1 * (noise(128, 64) - .5))
    colour = np.stack([tone * 64, tone * 62, tone * 61], 2)     # blue, green, red
    dust = np.clip(noise(8, 4) * 1.5 - .75, 0, 1) * np.clip(1.2 - 3.2 * np.minimum(x, 1 - x) * 2, 0, 1) * (.35 + .65 * noise(128, 64))
    colour += (np.array([96, 116, 130]) - colour) * (dust * .55)[..., None]
    marks = np.zeros((high, wide), "f")
    for _ in range(70):                                    # scratches from cases
        a = np.array([rnd.uniform(.08, .92) * wide, rnd.uniform(0, high)])
        b = a + [rnd.normal(0, 26), rnd.normal(0, 60)]
        for d in (-high, 0, high):
            cv2.line(marks, tuple(int(v) for v in a + [0, d]), tuple(int(v) for v in b + [0, d]), float(rnd.uniform(.15, .55)), 1, cv2.LINE_AA)
    colour += (np.array([128, 132, 136]) - colour) * (cv2.GaussianBlur(marks, (0, 0), .8) * height)[..., None]
    for s in (.028, .972):                                 # a bolt at both ends of every plate
        for k in range(4):
            c = (int(s * wide), int((k + .5) / 4 * high))
            cv2.circle(colour, c, 11, (30, 30, 30), -1, cv2.LINE_AA)
            cv2.circle(colour, c, 8, (122, 126, 130), -1, cv2.LINE_AA)
            cv2.circle(colour, (c[0] - 2, c[1] - 2), 3, (176, 180, 184), -1, cv2.LINE_AA)
    bump = height * 4 + ribs * height * .8 + noise(128, 64) * .5
    gx = (np.roll(bump, -1, 1) - np.roll(bump, 1, 1)) * .7
    gy = (np.roll(bump, -1, 0) - np.roll(bump, 1, 0)) * .7
    normal = np.dstack([np.ones_like(gx), gy, -gx])
    normal /= np.linalg.norm(normal, axis=2, keepdims=True)
    for kind, im in (("color", colour), ("normal", normal * 127.5 + 127.5), ("rough", 255 * (.82 - .18 * walked * height)), ("metal", np.zeros((high, wide)))):
        cv2.imwrite(str(folder / f"{SHEET}_{kind}.png"), np.clip(im, 0, 255).astype("uint8"))


if __name__ == "__main__":
    from pathlib import Path
    paint(Path(sys.argv[1]))

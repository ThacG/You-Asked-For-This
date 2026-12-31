"""Weld for charting only. Keep the original triangle soup for export."""
from collections import defaultdict
import json

import cv2
import numpy as np

import palette
import looks

SIDE, LARGE = 1024, 2048      # pixels of a sheet. Buildings that would come out blurred get a large one, Roblox takes up to 4096.
BLURRED = 9                   # pixels per stud
PAD = 4


def unit(x):
    return x / np.maximum(np.linalg.norm(x, axis=-1, keepdims=True), 1e-12)


def dot(a, b):
    return (a * b).sum(-1)


def topology(points):
    _, index = np.unique(points.reshape(-1, 3).round(5), axis=0, return_inverse=True)
    faces = index.reshape(-1, 3)
    edges = defaultdict(list)
    for i, (a, b, c) in enumerate(faces.tolist()):
        for u, v in ((a,b), (b,c), (c,a)):
            edges[min(u,v), max(u,v)].append(i)
    adj = [[] for _ in faces]
    for pair in edges.values():
        if len(pair) == 2:
            a, b = pair
            adj[a].append(b)
            adj[b].append(a)
    return faces, adj


def groups(order, adj, normals=None, tags=None, turn=.735):
    seen = bytearray(len(adj))
    for seed in order:
        if seen[seed]:
            continue
        queue = [seed]
        seen[seed] = 1
        for i in queue:
            for j in adj[i]:
                if seen[j]:
                    continue
                if tags is not None and (tags[j] != tags[seed] or normals[j] @ normals[seed] < turn):
                    continue
                seen[j] = 1
                queue.append(j)
        yield queue


def overlaps(uv):
    # Test non-adjacent folds in projection. Neighbours may share a whole edge.
    if len(uv) < 2:
        return False
    lo, hi = uv.min(1), uv.max(1)
    a, b = np.where(np.triu((lo[:, None] < hi - 1e-6).all(2) & (hi[:, None] > lo + 1e-6).all(2), 1))
    if not len(a):
        return False
    def outside(p, q):
        edge = np.roll(p, -1, axis=1) - p
        d = q[:, None] - p[:, :, None]
        side = edge[:, :, None, 0] * d[..., 1] - edge[:, :, None, 1] * d[..., 0]
        return (side.max(2) <= 1e-8).any(1)
    return not (outside(uv[a], uv[b]) | outside(uv[b], uv[a])).all()


class Model:
    def __init__(self, path):
        self.path, self.name = path, path.stem
        self.meta = json.loads(path.with_suffix(".json").read_text())
        with np.load(path) as src:
            self.blob = dict(src)
        self.charts = []
        self.density = 0
        self.side = SIDE
        if "Body" not in self.blob:
            return
        q = self.blob["Body"].reshape(-1, 3, 11)
        made = self.meta.get("made")
        if made:
            tags = [made["names"][i] for i in made["faces"]]
        else:
            tags = [palette.NAMES[i] for i in (q[:,0,6:8]*8).astype(int) @ [1,8]]
        assert len(tags) == len(q)
        place = path.parents[1].name
        table = {t: (t.split(":")[0], looks.family(place, self.name, t)) for t in set(tags)}
        self.labels = [table[t] for t in tags]
        self.points = p = q[:,:,:3].astype(float)
        self.normals = unit(q[:,:,3:6])
        cross = np.cross(p[:,1]-p[:,0], p[:,2]-p[:,0])
        n = self.flat = unit(cross)
        area = np.linalg.norm(cross, axis=1) / 2
        self.density = 64 if area.sum() < 10 else 42 if area.sum() < 40 else 34
        self.faces, adj = topology(p)
        self.piece = np.empty(len(q), int)
        frames, sizes = [], []
        for ids in groups(range(len(q)), adj):
            verts = np.unique(p[ids].reshape(-1,3), axis=0)
            d = verts - verts.mean(0)
            frame = np.linalg.eigh(d.T @ d)[1][:,::-1]
            self.piece[ids] = len(frames)
            frames.append(frame)
            sizes.append(np.ptp(verts @ frame, axis=0))
        self.frames = np.array(frames)
        self.sizes = np.array(sizes)

        self.uv = np.empty_like(p[:,:,:2])
        for ids in groups(np.argsort(-area).tolist(), adj, n, tags):
            self.project(ids, adj, tags)

    def project(self, ids, adj=None, tags=None, turn=.735):
        n = self.flat[ids[0]]
        ref = np.eye(3)[np.argmin(abs(n))]
        x = unit(np.cross(n, ref))
        axes = np.stack([x, np.cross(n, x)], 1)
        local = self.points[ids] - self.points[ids[0],0]
        uv = local @ axes
        if overlaps(uv):
            # It folds over itself. Try flatter pieces first, single faces would waste most of the sheet.
            if turn < .96:
                inside = {i: k for k, i in enumerate(ids)}
                near = [[inside[j] for j in adj[i] if j in inside] for i in ids]
                for part in groups(range(len(ids)), near, self.flat[ids], [tags[i] for i in ids], turn+.09):
                    self.project([ids[k] for k in part], adj, tags, turn+.09)
            else:
                for i in ids:
                    self.project([i])
            return
        angle = np.radians(cv2.minAreaRect(uv.reshape(-1,2).astype("f"))[2])
        c, s = np.cos(angle), np.sin(angle)
        axes = axes @ [[c,-s],[s,c]]
        uv = local @ axes
        if np.ptp(uv[:,:,0]) < np.ptp(uv[:,:,1]):
            axes = axes @ [[0,-1],[1,0]]
            uv = local @ axes

        uv -= uv.min((0,1))
        self.uv[ids] = uv
        self.charts.append((ids, uv.max((0,1))))

    def finish(self):
        if not self.charts:
            return
        # Project +U back onto each triangle, then onto the stored normal.
        a, b = (self.points[:,k] - self.points[:,0] for k in (1,2))
        dv = self.uv[:,1:,1] - self.uv[:,0:1,1]
        t = unit(a*dv[:,1:] - b*dv[:,:1])[:,None]
        n = self.normals
        tangents = unit(t - n*dot(t,n)[...,None])
        q = self.blob["Body"].reshape(-1,3,11)
        q[:,:,6:8] = self.uv / self.side
        q[:,:,7] = 1 - q[:,:,7]
        q[:,:,8:11] = tangents
        self.tangent = tangents
        u = np.round(q[:,:,6:8], 5).astype(float)
        e, f = u[:,1]-u[:,0], u[:,2]-u[:,0]
        flat = e[:,0]*f[:,1] >= e[:,1]*f[:,0]
        if flat.mean() > .005:
            raise ValueError(f"{self.name}: collapsed or reversed UV")
        if flat.any():                                       # slivers of a very large model: a tiny triangle at the same spot
            middle = u[flat].mean(1, keepdims=True)
            q[flat,:,6:8] = middle + 4e-5*np.array([[-1,-1],[-1,1],[1,-1]])


def layout(models, scale=1, side=SIDE):
    rects = []
    for m in models:
        for ids, size in m.charts:
            w, h = np.ceil(size * m.density * scale).astype(int).clip(2) + PAD*2
            rects.append((int(w), int(h), m, ids, size))
    rects.sort(key=lambda r: (-r[1], -r[0]))
    rows, used, plan = [], 0, []
    for w, h, m, ids, size in rects:
        if w > side:
            return
        for row in rows:
            if row[0] + w <= side:
                break
        else:
            if used + h > side:
                return
            row = [0, used]
            rows.append(row)
            used += h
        plan.append((m, ids, (row[0]+PAD,row[1]+PAD), np.array([w,h])-PAD*2, size))
        row[0] += w
    return plan


def pack(models):
    for side in (SIDE, LARGE):
        scale = 1
        plan = layout(models, 1, side)
        while plan is None and scale > .1:
            scale *= .955
            plan = layout(models, scale, side)
        if plan and max(m.density for m in models)*scale >= BLURRED:
            break
    if plan is None:
        raise ValueError("Too many islands for one sheet")
    for m, ids, origin, extent, size in plan:
        m.uv[ids] = origin + m.uv[ids] * (extent/size)
    for m in models:
        m.side = side
        m.finish()
        m.density *= scale


def batches(models):
    # First fit, largest first. Small items fill the gaps on larger sheets.
    def cost(m):
        return sum((max(2, int(x*m.density)+1)+8)*(max(2, int(y*m.density)+1)+8) for _,(x,y) in m.charts)
    sheets = []
    for size, m in sorted(((cost(m), m) for m in models), key=lambda v: -v[0]):
        for entry in sheets:
            if entry[0]+size < SIDE**2*.89 and layout(entry[1]+[m]) is not None:
                entry[0] += size
                entry[1].append(m)
                break
        else:
            sheets.append([size, [m]])
    return [batch for _, batch in sheets]

def job(batch, file):
    arrays = []
    offset = 0
    for i, m in enumerate(batch):
        if not m.charts:
            continue
        p = np.empty((m.faces.max()+1, 3))
        p[m.faces] = m.points
        # Keep shadows within a model. Cycles can use the kit's Y-up space.
        arrays.append((p + [i*64,0,0], m.faces+offset, m.normals, m.uv/m.side, m.tangent))
        offset += len(p)
    if arrays:
        np.savez(file, side=batch[0].side, **{k:np.concatenate(items) for k, items in zip(("p","f","n","uv","t"), zip(*arrays))})


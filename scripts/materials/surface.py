"""Resolve photo detail and weathering in the atlas tangent frame."""
from functools import lru_cache
from pathlib import Path
from zlib import crc32

import cv2
import numpy as np

import looks
import palette
from atlas import SIDE, dot, unit

PHOTOS = Path(__file__).resolve().parents[2] / "assets/.local/Materials"


def rgb(hexcode):
    return np.array(list(bytes.fromhex(hexcode)), np.float32)


@lru_cache(maxsize=32)
def photo(name, width):
    def load(kind, grey=False):
        img = cv2.imread(str(PHOTOS/f"{name}_{kind}.jpg"), 0 if grey else 1)
        if img is None:
            raise FileNotFoundError(f"{name}_{kind}.jpg")
        return cv2.resize(img, (width,width), interpolation=cv2.INTER_AREA).astype("f")
    colour = load("diff")[:,:,::-1]
    normal = load("nor_gl")[:,:,2:0:-1]/127.5 - 1
    r, h = load("rough", True), load("disp", True)
    mean = colour.mean((0,1))
    contrast = max(12, colour.mean(2).std())
    detail = (colour-mean) / contrast
    rough = np.clip(.5+(r-r.mean())/max(r.std()*4, 36), 0, 1)
    height = np.clip((h-h.mean())/max(h.std()*2, 24), -1, 1)
    return mean, np.dstack((detail, normal, rough, height)).astype("f")


def pixels(model):
    # Vectorised barycentric raster. Use the same half-pixel centres as Cycles.
    uv = model.uv
    lo = np.floor(uv.min(1)).astype(int)
    wh = np.ceil(uv.max(1)).astype(int)-lo
    count = wh.prod(1)
    end = count.cumsum()
    start = end - count
    ix = np.repeat(np.arange(len(uv), dtype=np.int32), count)
    step = np.arange(len(ix))-start[ix]
    x = lo[ix,0] + step % wh[ix,0]
    y = lo[ix,1] + step // wh[ix,0]
    a,b,c = uv.transpose(1,0,2)
    u,v = b-a,c-a
    det = u[:,0]*v[:,1]-u[:,1]*v[:,0]
    dx,dy = x+.5-a[ix,0], y+.5-a[ix,1]
    s = (dx*v[ix,1]-dy*v[ix,0])/det[ix]
    t = (dy*u[ix,0]-dx*u[ix,1])/det[ix]
    ok = (s>=0) & (t>=0) & (s+t<=1)
    # Seed hairline strokes in the gutter too, even if no sample hit them.
    misses = np.flatnonzero(np.bincount(ix[ok], minlength=len(uv))==0)
    extra = uv[misses].mean(1).astype(int)
    x,y = np.r_[extra[:,0],x[ok]],np.r_[extra[:,1],y[ok]]
    w = np.column_stack((1-s[ok]-t[ok],s[ok],t[ok]))
    return x,y,np.r_[misses,ix[ok]],np.vstack((np.full((len(misses),3),1/3),w)).astype("f")


def sample(finish, pos, frame, flat, offset, density):
    # Keep the long axis across side faces. End caps use the two short axes.
    axis = np.einsum("ij,ijk->ik", flat, frame)
    pole = np.argmax(abs(axis),axis=1)
    u = frame[np.arange(len(pos)),:,(pole==0).astype(int)]
    v = frame[np.arange(len(pos)),:,np.where(pole==2,1,2)]
    if finish.vertical:
        u,v = v,u
    tex = np.column_stack((dot(pos,u),dot(pos,v)))/finish.tile + offset
    size = min(768, max(64, round(density*finish.tile*1.15/32)*32))
    mean, tile = photo(finish.photo, size)
    # OpenCV limits remap dimensions to 32766.
    xy = ((tex % 1) * [size,-size] - .5).astype("f")
    grid = np.pad(xy, ((0,-len(xy)%512),(0,0))).reshape(-1,512,2)
    values = cv2.remap(tile, grid, None, cv2.INTER_LINEAR, borderMode=cv2.BORDER_WRAP).reshape(-1,7)[:len(pos)]
    relief = u*values[:,3:4] + v*values[:,4:5]
    return mean, values[:,:3], relief, values[:,5], values[:,6]


def paint(model, bake, out):
    x,y,ids,w = pixels(model)
    seed = crc32(model.name.encode())
    rand = np.random.default_rng(seed).random((len(model.frames),3), dtype="f")
    frame = model.frames.astype("f")
    light = bake[y,x]
    light[~light[:,:3].any(1)] = (.5,.5,1,1)
    colours = sorted(set(model.labels))
    order = np.array([colours.index(label) for label in model.labels])[ids]
    for j, (key,family) in enumerate(colours):
        finish = looks.FINISH[family]
        select = np.flatnonzero(order==j)
        for begin in range(0,len(select),100000):
            k = select[begin:begin+100000]
            tri = ids[k]
            piece = model.piece[tri]
            def interp(a):
                return np.einsum("ij,ijk->ik",w[k],a[tri].astype("f"))
            pos = interp(model.points)
            normal = unit(interp(model.normals))
            tangent = unit(interp(model.tangent))
            bitangent = np.cross(normal, tangent)
            flat = model.flat[tri].astype("f")
            jitter = rand[piece]
            mean, detail, relief, rough, height = sample(finish, pos, frame[piece], flat, jitter[:,:2], model.density)
            bevel = light[k,:2]*2-1
            ao = light[k,2].clip(0,1)
            old = rgb(palette.SWATCHES[key][0])
            tint = old*.80 + old.mean()*.20
            base = tint*finish.tint + mean*(1-finish.tint)
            strength = min(1, finish.relief*1.65)
            # Preserve print and fine inlays.
            small = model.sizes[piece,1] < .18
            grain = np.where(small, .23, 1).astype("f") * strength
            shade = (jitter[:,2:3]-.5)*.095
            colour = base*(1+shade) + (detail*.55 + detail.mean(1,keepdims=True)*.45)*grain[:,None]*min(20,base.mean()*.16)
            z = pos[:,1] + model.meta["parts"]["Body"]["centre"][1]
            outside = model.path.parents[1].name in looks.OUTSIDE
            fade = (.055 if outside else .012)*normal[:,1].clip(0,1)
            dirt = ((1-ao)**1.5*.16 + np.exp(-np.maximum(z,0)*2.6)*(.16 if outside else .065))*(1-height*.38)
            edge = np.linalg.norm(bevel, axis=1)
            wear = np.clip((edge-.065)*2.4+height*.18,0,1) * finish.wear * grain
            if family == "paintwood":
                wear += np.clip((detail.mean(1)-1.65)*.15,0,.67)*grain
            wear = wear.clip(0,1)
            if finish.under:
                colour += (rgb(finish.under)-colour)*wear[:,None]
            colour += (244-colour)*fade[:,None]
            colour *= 1 - (1-ao[:,None])*.16 - dirt[:,None]*[.53,.72,.84]
            r0,r1 = finish.rough
            r = r0+(r1-r0)*rough + dirt*.21
            metal = np.full(len(r), finish.metal)
            if family == "paint":
                metal += wear*.9
                r -= wear*.08
            if family == "eye":
                colour[:] = old
                bevel[:] = 0
            delta = np.column_stack((dot(relief,tangent), dot(relief,bitangent)))
            slope = bevel*.84 + delta*finish.relief
            nz = np.sqrt(np.maximum(1-dot(slope,slope),.12))
            normalmap = unit(np.column_stack((slope,nz)))*127.5+127.5
            out[y[k],x[k]] = np.column_stack((colour,normalmap,r*255,metal*255)).round().clip(0,255).astype("uint8")
    return y,x


def save(batch, path, dest, sheet):
    if not path.exists():
        return
    bake = np.load(path)
    out = np.zeros((SIDE,SIDE,8), np.uint8)
    out[:,:,3:6] = [128,128,255]
    mask = np.ones((SIDE,SIDE), np.uint8)
    for m in batch:
        if m.charts:
            mask[paint(m,bake,out)] = 0
    dist, label = cv2.distanceTransformWithLabels(mask, cv2.DIST_L2, 5, labelType=cv2.DIST_LABEL_PIXEL)
    border = (dist>0) & (dist<5.7)
    out[border] = out[mask==0][label[border]-1]
    for kind, data in zip(("color","normal","rough","metal"), (out[:,:,2::-1],out[:,:,5:2:-1],out[:,:,6],out[:,:,7])):
        if not cv2.imwrite(str(dest/f"{sheet}_{kind}.png"), data[::-1], [cv2.IMWRITE_PNG_COMPRESSION,2]):
            raise IOError(sheet)

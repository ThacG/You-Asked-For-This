"""Resolve photo detail and weathering in the atlas tangent frame."""
from functools import lru_cache
from pathlib import Path
from zlib import crc32

import cv2
import numpy as np

import looks
import palette
from atlas import dot, unit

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


def cells(p, step, seed):
    """Distance to the nearest and second nearest of scattered points, and a number that belongs to the nearest one."""
    q = p/step
    at = np.floor(q).astype(np.int64)
    one, two, who = np.full(len(p), 9, "f"), np.full(len(p), 9, "f"), np.zeros(len(p), "f")
    def number(c, k):
        h = (c[:,0]*73856093) ^ (c[:,1]*19349663) ^ (c[:,2]*83492791) ^ (seed*2654435+k*961748927)
        h = (h ^ (h >> 13))*1274126177 & 0x7fffffff
        return ((h ^ (h >> 16)) & 0xffff).astype("f")/65535
    for dx in (-1,0,1):
        for dy in (-1,0,1):
            for dz in (-1,0,1):
                c = at+np.array([dx,dy,dz])
                d = np.sqrt(sum((c[:,i]+.12+.76*number(c,i)-q[:,i])**2 for i in range(3))).astype("f")
                near = d < one
                two = np.where(near, one, np.minimum(two,d))
                who = np.where(near, number(c,7), who)
                one = np.where(near, d, one)
    return one*step, two*step, who


def edges(model):
    """How much each side of each triangle sticks out, 0 to 1, and how far the opposite corner is from it."""
    p = model.points
    _, v = np.unique(np.round(p.reshape(-1,3),3), axis=0, return_inverse=True)
    v = v.reshape(-1,3)
    n, mid = model.flat, p.mean(1)
    sides = np.concatenate([np.column_stack([np.sort(v[:,[(k+1)%3,(k+2)%3]],axis=1), np.arange(len(v)), np.full(len(v),k)]) for k in range(3)])
    sides = sides[np.lexsort((sides[:,1],sides[:,0]))]
    same = np.flatnonzero((sides[1:,:2]==sides[:-1,:2]).all(1))
    a, b = sides[same], sides[same+1]
    out = (n[a[:,2]]*(mid[b[:,2]]-mid[a[:,2]])).sum(1) < 0
    turn = np.degrees(np.arccos((n[a[:,2]]*n[b[:,2]]).sum(1).clip(-1,1)))
    sharp = np.clip((turn-14)/34,0,1)*out
    keen = np.zeros((len(v),3),"f")
    keen[a[:,2],a[:,3]] = keen[b[:,2],b[:,3]] = sharp
    high = np.stack([np.linalg.norm(np.cross(p[:,(k+1)%3]-p[:,k],p[:,(k+2)%3]-p[:,k]),axis=1)/np.maximum(np.linalg.norm(p[:,(k+1)%3]-p[:,(k+2)%3],axis=1),1e-6) for k in range(3)],1)
    return keen, high.astype("f")


def weather(colour, pos, family):
    """Pits, cracks with a light rim, and stains, all of them in the space of the model so that they run across every edge."""
    deep, many, wide, stay, stain = looks.WEAR[family]
    bend = np.column_stack([np.sin(pos[:,1]*1.9+pos[:,2]*1.1), np.sin(pos[:,2]*2.1+pos[:,0]*.9), np.sin(pos[:,0]*1.7+pos[:,1]*1.3)])*.22
    fine = np.column_stack([np.sin(pos[:,1]*7.3+pos[:,0]*3), np.sin(pos[:,2]*8.1-pos[:,1]*4), np.sin(pos[:,0]*6.7+pos[:,2]*5)])*.045
    if stain:
        one, _, who = cells(pos+bend*1.6+fine*2, 1.5, 5)
        spot = np.clip((.62*who-one+.1)*7, 0, 1)*(who > .45)
        colour += (rgb(stain)-colour)*spot[:,None]*.62
    one, two, who = cells(pos+bend+fine, wide, 1)
    gap = two-one
    keep = np.clip((np.sin(pos[:,0]*.9+1.3)+np.sin(pos[:,1]*.8+who*9)+np.sin(pos[:,2]*.95+4))/3+stay*1.1, 0, 1)
    line = np.clip(1-gap/.075, 0, 1)*np.clip(keep*3-.6, 0, 1)
    rim = np.clip(1-np.abs(gap-.13)/.07, 0, 1)*np.clip(keep*3-.6, 0, 1)
    one, _, who = cells(pos*[1,1.35,1]+fine*2.4, .95, 2)
    size = .12+.62*who
    pit = np.clip((size-one)/.05, 0, 1)*(who < many)
    glint = np.clip(1-np.abs(one-size-.05)/.05, 0, 1)*(who < many)
    dark = 1-np.maximum(line, pit)*deep
    colour *= dark[:,None]*np.array([1,.96,.92])**(1-dark[:,None])
    colour += (245-colour)*(np.maximum(rim,glint)*.16)[:,None]


def tiger_coat(name, points, colour):
    """Paint in bind space so a stripe crosses UV seams and stays on its limb."""
    x, z, front = points.T
    x, y = np.abs(x), -front
    dark = np.zeros_like(x)
    cream = np.zeros_like(x)

    def stroke(distance, half_width):
        np.maximum(dark, np.clip((half_width-np.abs(distance))*28+.5, 0, 1)*(np.asarray(half_width) > .007), out=dark)

    if name == "TigerBody":
        cream = np.clip((1.94-z+.18*np.cos(2*y))*10,0,1)
        cream = np.maximum(cream, np.clip((-y-2.03-.46*x)*9,0,1))
        for i, centre in enumerate((-1.88,-1.13,-.43,.26,1.01,1.76,2.47)):
            t = np.clip((z-1.9-.52*(i%2))/1.85,0,1)
            stroke(y-centre+.37*(1-t)+.18*np.sin(3.8*t+i), (.19+.04*np.sin(i))*t**.74)
    elif name.startswith("TigerPaw"):
        v = y-(-1.72 if name[8]=="F" else 1.99)
        cream = np.clip((.86-z-.17*v)*14,0,1)
        for i in range(3):
            t = np.clip(.51+.51*(x-1.3)+.32*v,0,1)
            stroke(z-1.32-i*.69-.24*v+.12*np.sin(3*v+i),.21*t)
    elif name.startswith("TigerTail"):
        # Distance along the crook, measured about the centre of each bend.
        u = np.arctan2(y-2.55,5.78-z)*2.35
        if name.endswith("Tip"):
            u = 3.69+1.2*np.arctan2(z-5.78,y-3.6)
            cream = np.clip((u-4.92)*13,0,1)
        for a in (.78,1.77,2.8,3.92,4.79):
            stroke(u-a+.12*np.sin(5*x+a),.23+.09*np.cos(4*x))
    elif name == "TigerHead":
        for a in (0,.54):
            t = np.clip((z-5.61-.32*a)*1.6,0,1)
            stroke(x-a-.13*np.sin(y*3)*t,.148*t)
        for i in range(3):
            t = np.clip((x-.94)*1.55,0,1)
            stroke(z-4.33-i*.55-.18*np.sin(2*y+i),.17*t)
    colour += (rgb("38212A")-colour)*dark[:,None]*.97
    colour += (rgb("FFE6BD")-colour)*cream[:,None]*.92




def paint(model, bake, out):
    x,y,ids,w = pixels(model)
    seed = crc32(model.name.encode())
    rand = np.random.default_rng(seed).random((len(model.frames),3), dtype="f")
    frame = model.frames.astype("f")
    light = bake[y,x]
    light[~light[:,:3].any(1)] = (.5,.5,1,1)
    keen, high = edges(model)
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
            if model.name.startswith("Tiger") and key == "orange" and family == "fur":
                tiger_coat(model.name, pos + model.meta["parts"]["Body"]["centre"], colour)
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
            if family in looks.WEAR:
                side = keen[tri]*np.clip(1-w[k]*high[tri]/(.13+.1*height[:,None]),0,1)
                worn = np.clip(side.max(1)*1.5-.25-.45*(height<-.2),0,1)
                colour += (rgb(finish.under)-colour)*worn[:,None]*finish.wear
                weather(colour, pos + np.array(model.meta["parts"]["Body"]["centre"]), family)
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
    side = batch[0].side
    out = np.zeros((side,side,8), np.uint8)
    out[:,:,3:6] = [128,128,255]
    mask = np.ones((side,side), np.uint8)
    for m in batch:
        if m.charts:
            mask[paint(m,bake,out)] = 0
    dist, label = cv2.distanceTransformWithLabels(mask, cv2.DIST_L2, 5, labelType=cv2.DIST_LABEL_PIXEL)
    border = (dist>0) & (dist<5.7)
    out[border] = out[mask==0][label[border]-1]
    for kind, data in zip(("color","normal","rough","metal"), (out[:,:,2::-1],out[:,:,5:2:-1],out[:,:,6],out[:,:,7])):
        if not cv2.imwrite(str(dest/f"{sheet}_{kind}.png"), data[::-1], [cv2.IMWRITE_PNG_COMPRESSION,2]):
            raise IOError(sheet)

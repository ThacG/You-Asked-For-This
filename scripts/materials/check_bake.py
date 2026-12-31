"""Validate saved sheets and make four-map contact pages under baked/."""
from pathlib import Path
import json
import sys

import cv2
import numpy as np

LOCAL = Path(__file__).resolve().parents[2]/"assets/.local"


def check(place):
    root = LOCAL/("Creatures" if place=="Creatures" else "CapsuleRun/"+place)
    out = root/"baked"
    info = json.loads((out/"sheets.json").read_text())
    source = set(p.stem for p in (root/"models").glob("*.npz"))
    names = [n for entry in info.values() for n in entry["names"]]
    assert len(names)==len(source) and set(names)==source
    total = size = 0
    densities = []
    for i,(sheet,entry) in enumerate(info.items()):
        if i%12==0:
            page = np.zeros((3*362,4*336,3),np.uint8)
        row, col = (i%12)//4*362, i%4*336
        cv2.putText(page,sheet,(col+4,row+20),0,.53,(225,225,225),1,cv2.LINE_AA)
        for k,kind in enumerate(("color","normal","rough","metal")):
            if not any(entry["labels"].values()):
                break
            p = out/"textures"/f"{sheet}_{kind}.png"
            img = cv2.imread(str(p),cv2.IMREAD_UNCHANGED)
            side = img.shape[0]                  # a very large model gets 2048
            assert img.dtype==np.uint8 and side in (1024,2048) and img.shape==((side,side,3) if k<2 else (side,side)),p
            size += p.stat().st_size
            if k==1:
                assert img[:,:,0].min()>=128,p
            if k<3:
                assert np.any(img),p
            thumb = cv2.resize(img,(166,166),interpolation=cv2.INTER_AREA)
            x,y = col+k%2*168,row+24+k//2*168
            page[y:y+166,x:x+166] = thumb if k<2 else thumb[:,:,None]
        if i%12==11 or i+1==len(info):
            assert cv2.imwrite(str(out/f"maps{i//12}.jpg"),page[:row+362],[cv2.IMWRITE_JPEG_QUALITY,94])
        for name in entry["names"]:
            before,after = root/"models",out/"models"
            meta = json.loads((after/f"{name}.json").read_text())
            assert meta.pop("sheet")== (sheet if "Body" in meta["parts"] else None)
            assert meta==json.loads((before/f"{name}.json").read_text())
            total += meta["tris"]
            with np.load(before/f"{name}.npz") as a, np.load(after/f"{name}.npz") as b:
                assert a.files==b.files
                for slot in a.files:
                    original,q = a[slot],b[slot]
                    assert q.shape==original.shape and q.dtype==original.dtype
                    assert len(q)==3*meta["parts"][slot]["tris"]
                    if slot!="Body":
                        assert np.array_equal(original,q)
                        continue
                    densities.append(entry["density"][name])
                    assert np.isfinite(q).all() and np.array_equal(original[:,:6],q[:,:6])
                    assert abs(np.linalg.norm(q[:,8:],axis=1)-1).max()<1e-4,name
                    assert abs((q[:,3:6]*q[:,8:]).sum(1)).max()<1e-4,name
                    uv = q[:,6:8].round(5).astype(float).reshape(-1,3,2)
                    assert uv.min()>.0038 and uv.max()<.9962
                    e,f = uv[:,1]-uv[:,0], uv[:,2]-uv[:,0]
                    assert (e[:,0]*f[:,1]<e[:,1]*f[:,0]).all(),name
    print(place,len(names),total,len(info),round(size/2**20,1),min(densities),np.median(densities),max(densities))


if __name__=="__main__":
    for place in sys.argv[1:]:
        check(place)

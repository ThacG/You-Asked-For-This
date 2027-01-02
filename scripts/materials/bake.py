"""python scripts/materials/bake.py [--look] Beach [RowBoat ...]"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import time

sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
LOCAL = HERE.parents[1]/"assets/.local"
sys.path.insert(0, str(HERE.parent/"blender/boss_desk"))

import cv2
import numpy as np
import atlas
import hides
import crag
import nightskin
import plates
import looks
import palette
import pastry
import petals
import surface

pastry.add()
petals.add()
hides.add()
plates.add()
crag.add()
nightskin.add()

cv2.setNumThreads(2)
MAPS = ("color","normal","rough","metal")


def blender(tmp, review=False, cpu=False):
    exe = os.getenv("BLENDER") or shutil.which("blender")
    if not exe:
        installs = sorted(Path("C:/Program Files/Blender Foundation").glob("Blender */blender.exe"))
        if not installs:
            raise SystemExit("Set BLENDER to the Blender executable")
        exe = installs[-1]
    cache = LOCAL/"optix"
    cache.mkdir(exist_ok=True)
    cmd = [str(exe), "-b", "--factory-startup", "-t", "6", "--python-exit-code", "1",
           "-P", str(HERE/"cycles_bake.py"), "--", str(tmp)]
    if review:
        cmd.append("--look")
    if cpu:
        cmd.append("--cpu")
    return subprocess.Popen(cmd, env=dict(os.environ, OPTIX_CACHE_PATH=str(cache), PYTHONDONTWRITEBYTECODE="1"),
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, errors="replace")


def worker(tmp, done, review=False):
    for cpu in (False, True):
        with blender(tmp,review,cpu) as proc:
            for line in proc.stdout:
                if line.startswith("BAKED "):
                    done(line.split()[1])
                elif "Fra:" not in line:
                    print(line.rstrip(),flush=True)
            if proc.wait()==0:
                return
        print("Cycles failed" if cpu else "Retrying on CPU",flush=True)
    raise RuntimeError("Blender failed")


def preview(base, names, tmp):
    palette.paint(tmp)
    (tmp/"look.json").write_text(json.dumps(dict(base=str(base),names=names)))
    worker(tmp, None, True)
    pages = []
    for i in range(0,len(names),5):
        image = cv2.imread(str(tmp/f"page{i}.png"))
        h,w = image.shape[:2]
        for row, name in enumerate(names[i:i+5]):
            for x,label in ((22,name+"   /   Palette"),(w//2+22,"Baked")):
                cv2.putText(image,label,(x,row*w//3+32),0,.72,(52,45,40),2,cv2.LINE_AA)
        if len(names)>5:
            image = cv2.resize(image,(1200,400*min(5,len(names)-i)),interpolation=cv2.INTER_AREA)
        pages.append(image)
    # Bound overview size on long sets. Named comparisons retain full resolution.
    if len(names)>20:
        cols = int(np.ceil(np.sqrt(len(pages)/2)))
        grid = np.full((2000*((len(pages)+cols-1)//cols),1200*cols,3),220,np.uint8)
        for i,img in enumerate(pages):
            x,y = i%cols*1200,i//cols*2000
            grid[y:y+len(img),x:x+1200] = img
    else:
        grid = np.vstack(pages)
    if not cv2.imwrite(str(base/"baked/look.png"),grid):
        raise IOError("Could not save comparison")


def digest(*paths):
    h = hashlib.sha256()
    for p in paths:
        h.update(p.read_bytes())
    return h.hexdigest()


def outputs(out, sheet, names):
    for name in names:
        for ext in ("npz","json"):
            yield out/"models"/f"{name}.{ext}"
    if sheet:
        for kind in MAPS:
            yield out/"textures"/f"{sheet}_{kind}.png"


def settings(labels):
    return {n:sorted((c,f,str(looks.FINISH[f])+str(looks.WEAR.get(f,''))) for c,f in pairs) for n,pairs in labels.items()}


def run(place, requested, look=False):
    start = time.monotonic()
    if not place.isidentifier():
        raise ValueError("Invalid set name")
    base = LOCAL/("Creatures" if place=="Creatures" else "CapsuleRun/"+place)
    paths = {p.stem:p for p in sorted((base/"models").glob("*.npz"))}
    if not paths or set(requested)-paths.keys():
        raise ValueError(f"Unknown set or names: {place} {set(requested)-paths.keys()}")
    out = base/"baked"
    for folder in ("textures","models"):
        (out/folder).mkdir(parents=True, exist_ok=True)
    state = out/"sheets.json"
    old = json.loads(state.read_text()) if state.exists() else {}
    selected = set(requested or paths)
    if requested:
        for info in old.values():
            if selected.intersection(info["names"]):
                selected.update(info["names"])
    # Retain existing sheet membership when a single source changes.
    todo = selected.intersection(paths)
    groups = {}
    for sheet, info in old.items():
        if todo.intersection(info["names"]):
            names = [n for n in info["names"] if n in paths]
            groups[sheet] = names
            todo.difference_update(names)
    loaded = {n:atlas.Model(paths[n]) for n in sorted(todo)}
    fresh = atlas.batches(list(loaded.values()))
    next_id = 1
    for batch in fresh:
        while f"{place}_{next_id}" in old:
            next_id += 1
        groups[f"{place}_{next_id}"] = [m.name for m in batch]
        next_id += 1
    code = digest(HERE/"atlas.py", HERE/"cycles_bake.py", HERE/"surface.py", Path(palette.__file__))
    rules = digest(HERE/"looks.py")
    jobs = {}
    stats = {}
    dest = old.copy() if requested else {}
    for sheet, names in groups.items():
        source = {n:digest(paths[n],paths[n].with_suffix(".json")) for n in names}
        prior = old.get(sheet,{})
        same = prior.get("source")==source and prior.get("code")==code
        if same:
            labels = prior["labels"]
        else:
            for n in names:
                if n not in loaded:
                    loaded[n] = atlas.Model(paths[n])
            labels = {n:sorted(set(getattr(loaded[n],"labels",[]))) for n in names}
        if same and prior.get("rules")!=rules:
            labels = {}
            for n in names:
                made = json.loads(paths[n].with_suffix(".json").read_text()).get("made")
                tags = made["names"] if made else [c for c,_ in prior["labels"][n]]
                labels[n] = sorted({(t.split(":")[0],looks.family(place,n,t)) for t in tags})
        photos = sorted({looks.FINISH[f].photo for pairs in labels.values() for _,f in pairs})
        stamp = {p.name:p.stat().st_mtime_ns for photo in photos for p in surface.PHOTOS.glob(photo+"_*.jpg")}
        style = json.dumps([settings(labels),place in looks.OUTSIDE],sort_keys=True)
        texture = sheet if any(labels.values()) else None
        if same and prior["style"]==style and prior["photos"]==stamp and all(p.exists() for p in outputs(out,texture,names)):
            dest[sheet] = dict(prior,rules=rules)
            continue
        batch = [loaded[n] if n in loaded else atlas.Model(paths[n]) for n in names]
        atlas.pack(batch)
        stats[sheet] = dict(names=names,source=source,code=code,rules=rules,labels=labels,style=style,photos=stamp,
                            density={m.name:round(m.density,2) for m in batch})
        jobs[f"job{len(jobs):04}"] = (sheet,batch)
    with tempfile.TemporaryDirectory(dir=out) as work:
        tmp = Path(work)
        def publish(key):
            sheet,batch = jobs[key]
            surface.save(batch,tmp/f"{key}.npy",tmp,sheet)
            for m in batch:
                m.meta["sheet"] = sheet if m.charts else None
                np.savez_compressed(tmp/m.path.name,**m.blob)
                (tmp/f"{m.name}.json").write_text(json.dumps(m.meta))
            texture = sheet if any(m.charts for m in batch) else None
            for p in outputs(out,texture,stats[sheet]["names"]):
                (tmp/p.name).replace(p)
            dest[sheet] = stats[sheet]
            (tmp/"state").write_text(json.dumps({**old,**dest},indent=1))
            (tmp/"state").replace(state)
            print(sheet,*stats[sheet]["names"],flush=True)
        if jobs:
            for key,(_,batch) in jobs.items():
                atlas.job(batch,tmp/f"{key}.npz")
                if not any(m.charts for m in batch):
                    publish(key)
            if any(tmp.glob("job*.npz")):
                worker(tmp,publish)
        if dest!=old:
            (tmp/"state").write_text(json.dumps(dest,indent=1))
            (tmp/"state").replace(state)
        seconds = round(time.monotonic()-start,2)
        print(f"{place} {len(jobs)}/{len(groups)} sheets baked in {seconds}s",flush=True)
        if look:
            preview(base,requested or list(paths),tmp)


if __name__=="__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("place")
    parser.add_argument("names", nargs="*")
    parser.add_argument("--look", action="store_true")
    args = parser.parse_args()
    run(args.place,args.names,args.look)

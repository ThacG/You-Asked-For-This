"""The quality gate. Nothing gets into the game below its target. The rules are in docs/QUALITY_GATE.md.

    python scripts/quality/gate.py art Concept_Farm_A.png kind=map recognise=9 brief=8 style=8 design=6 build=8 clean=9
        fault="no landmark" change="put a tall red barn with a broken roof on the hill in the middle"     concept art, before anything is built after it
    python scripts/quality/gate.py compare Desert Saguaro Hoodoo     the picture beside the model, to judge from
    python scripts/quality/gate.py rate Desert Saguaro recognise=9 match=8 detail=8 surface=8 clean=9 fault="thorns too small"
    python scripts/quality/gate.py rate Desert map recognise=8 ... shot=assets/previews/Desert_Play1.jpg
    python scripts/quality/gate.py made screen HUD picture=Concept_HUD_A.jpg match=9 readable=9 devices=8 touch=9 clean=9
        shot=assets/previews/Screen_HUD_Phone.jpg shot=... fault="..."     finished work: screen, effect or animation
    python scripts/quality/sounds.py                                 sounds and music have their own gate, sounds.py
    python scripts/quality/gate.py check [Desert]                     what passes and what has to be done again

QUALITY_MODELS=<folder> looks at models that are still being built somewhere else.
QUALITY_PREVIEWS=<folder> the same for pictures, such as assets/previews of a worktree."""
import datetime
import hashlib
import inspect
import json
import os
import pathlib
import re
import subprocess
import sys

import numpy as np

ROOT = pathlib.Path(__file__).resolve().parents[2]
MAIN = ROOT                                                         # where models and pictures are. A worktree has neither, the main folder does
if not (ROOT/"assets/.local").exists():
    MAIN = pathlib.Path(subprocess.run(["git", "rev-parse", "--path-format=absolute", "--git-common-dir"], cwd=ROOT, capture_output=True, text=True, check=True).stdout.strip()).parent
KNOWN = MAIN/"assets/.local/tools/gate"
BOOK, LOCAL, HELD = ROOT/"assets/quality", MAIN/"assets/.local", ROOT/"src/run/shared/Unfinished.luau"
# What gets judged, from 0 to 10.
MODEL = ("recognise", "match", "detail", "surface", "clean")
MAP = ("recognise", "match", "landmarks", "life", "light", "ground", "play")
ART = ("recognise", "brief", "style", "design", "build", "clean")
KINDS = ("map", "models", "creature", "effect", "screen")
# Finished work that is no model and no map, and how many captures from the game it takes to judge it.
MADE = {"screen": (("match", "readable", "devices", "touch", "clean"), 2), "effect": (("match", "story", "timing", "readable", "clean"), 3),
        "animation": (("weight", "poses", "timing", "contact", "clean"), 3)}
TARGET = {"hero": 9, "normal": 8, "small": 7, "map": 8, "art": 8}
MOST = {"hero": 20000, "normal": 8000, "small": 3000}               # triangles, set by Thac. Roblox takes 20,000 per mesh.
TRIES = 3
PICTURES, WORKS, PREVIEWS = BOOK/"Pictures.json", BOOK/"Made.json", pathlib.Path(os.environ.get("QUALITY_PREVIEWS") or MAIN/"assets/previews")
# Effects that were finished before concept art had to pass.
OLD_EFFECTS = {"CapsuleLaunch", "CapsuleRun", "DeskLife", "OfficeSurfaces", "PlaceSurfaces", "PodLaunch", "ShopSurfaces", "SpaceSky"}
# In the game before the gate existed. They stay until they are built again, and have to pass then.
OLDER = {"Supermarket", "Backrooms", "School", "Hospital", "Prison", "Mansion", "Station", "Forest", "City", "Beach", "Museum", "Circus", "Castle"}


def folder(place):
    return pathlib.Path(os.environ.get("QUALITY_MODELS") or (LOCAL/place if place in ("Creatures", "Items") else LOCAL/"CapsuleRun"/place))


def book(place):
    f = BOOK/f"{place}.json"
    return json.loads(f.read_text(encoding="utf-8")) if f.exists() else None


def pictures():
    return json.loads(PICTURES.read_text(encoding="utf-8")) if PICTURES.exists() else {}


def print_of(picture):
    return hashlib.sha1((PREVIEWS/picture).read_bytes()).hexdigest()[:12]


def art_state(picture):
    """Whether something may be built after this picture."""
    row = pictures().get(picture)
    if not (PREVIEWS/picture).exists():
        return "FAIL", None, "no such picture"
    if not row:
        return "FAIL", None, "the picture is not rated"
    if row["stamp"] != print_of(picture):
        return "FAIL", None, "the picture changed since its rating"
    got = score(row["marks"])
    return ("PASS", got, "; ".join(row.get("faults", []))) if got >= TARGET["art"] else ("FAIL", got, "the picture failed: "+"; ".join(row.get("faults", [])))


def art(picture, *marks):
    """Rates concept art. Below the target it prints what the next drawing has to be told."""
    row, got = {"kind": None, "by": "Claude Code", "faults": [], "change": [], "after": None}, {}
    for m in marks:
        k, _, v = m.partition("=")
        if k in ("fault", "change"):
            row["faults" if k == "fault" else k].append(v)
        elif k in ("kind", "by", "after"):
            row[k] = v
        elif k in ART and 0 <= float(v) <= 10:
            got[k] = float(v)
        else:
            sys.exit(f"{m}? Known: {', '.join(ART)} from 0 to 10, kind, fault, change, after, by")
    if row["kind"] not in KINDS:
        sys.exit(f"kind= is one of {', '.join(KINDS)}")
    if set(got) != set(ART):
        sys.exit(f"Missing: {', '.join(k for k in ART if k not in got)}")
    if min(got.values()) < 9 and not row["faults"]:
        sys.exit("Below 9 there is always something to name, with fault=")
    good = score(got) >= TARGET["art"]
    if not good and not row["change"]:
        sys.exit("It fails, so say what the next drawing has to do differently, with change=")
    all_ = pictures()
    if row["after"] and row["after"] not in all_:
        sys.exit(f"{row['after']} is not rated")
    all_[picture] = {k: v for k, v in {**row, "on": str(datetime.date.today()), "marks": got, "stamp": print_of(picture)}.items() if v}
    PICTURES.write_text(json.dumps(all_, indent=1), encoding="utf-8", newline="\n")
    print(picture, "PASS" if good else "FAIL", score(got), "of", TARGET["art"])
    if not good:
        tries, back = 1, row["after"]
        while back:
            tries, back = tries+1, all_[back].get("after")
        print("Give this to the next drawing, together with the failed picture:")
        print("  Keep everything that is not named here.\n  Weak: "+"; ".join(row.get("faults", []))+"\n  Change: "+"; ".join(row["change"]))
        print(f"  Save it under a new name and rate it with after={picture}" if tries < TRIES else f"  {tries} tries, so start from a new idea or with another drawing model")


def made(kind, name, *marks):
    """Rates finished screens, effects and animations from captures of the running game."""
    if kind not in MADE:
        sys.exit(f"{kind}? Known: {', '.join(MADE)}")
    ask, few = MADE[kind]
    row, got = {"kind": kind, "by": "Claude Code", "picture": None, "faults": [], "shots": []}, {}
    for m in marks:
        k, _, v = m.partition("=")
        if k in ("fault", "shot"):
            row[k+"s"].append(v)
        elif k in ("by", "picture"):
            row[k] = v
        elif k in ask and 0 <= float(v) <= 10:
            got[k] = float(v)
        else:
            sys.exit(f"{m}? Known: {', '.join(ask)} from 0 to 10, picture, shot, fault, by")
    if set(got) != set(ask):
        sys.exit(f"Missing: {', '.join(k for k in ask if k not in got)}")
    if min(got.values()) < 9 and not row["faults"]:
        sys.exit("Below 9 there is always something to name, with fault=")
    all_ = works()
    old = all_.get(f"{kind}/{name}", {})
    all_[f"{kind}/{name}"] = {**{k: v for k, v in row.items() if v}, "on": str(datetime.date.today()), "marks": got, "before": old.get("before", [])+([score(old["marks"])] if old else [])}
    WORKS.write_text(json.dumps(all_, indent=1), encoding="utf-8", newline="\n")
    print(f"{kind}/{name}", *made_state(all_[f"{kind}/{name}"]))


def works():
    return json.loads(WORKS.read_text(encoding="utf-8")) if WORKS.exists() else {}


def made_state(row):
    why, got = [], score(row["marks"])
    if row["kind"] != "animation" and art_state(row.get("picture", ""))[0] != "PASS":
        why.append(f"{row.get('picture', 'no picture')} has not passed")
    if len([s for s in row.get("shots", []) if (MAIN/s).exists()]) < MADE[row["kind"]][1]:
        why.append(f"fewer than {MADE[row['kind']][1]} captures")
    if got < 8:
        why.append("; ".join(row.get("faults", [])))
    return "FAIL" if why else "PASS", got, "; ".join(why)


def points(place, name):
    z = np.load(folder(place)/f"models/{name}.npz")
    e = json.loads((folder(place)/f"models/{name}.json").read_text())["parts"]
    return np.concatenate([z[s][:, :3]+np.array(e[s]["centre"], "f") for s in z.files]), np.concatenate([z[s][:, 3:8] for s in z.files])


def stamp(place, name):
    """Changes when the shape or a colour changes, not when it is only built again."""
    p, r = points(place, name)
    return hashlib.sha1(np.round(p, 2).tobytes()+np.round(r[:, 3:], 3).tobytes()).hexdigest()[:12]


def floating(p):
    """Where pieces hang in the air. The answer is kept for this exact shape, because working it out takes seconds."""
    key = hashlib.sha1(np.ascontiguousarray(p).tobytes()+inspect.getsource(hanging).encode()).hexdigest()
    known = KNOWN/f"{key}.json"
    try:
        return [tuple(at) for at in json.loads(known.read_text())]
    except (OSError, ValueError):
        pass
    out = hanging(p)
    KNOWN.mkdir(parents=True, exist_ok=True)
    fresh = known.with_suffix(f".{os.getpid()}")
    fresh.write_text(json.dumps(out))
    os.replace(fresh, known)
    return out


def hanging(p):
    """Pieces that touch neither the ground nor anything that stands on it."""
    tri = p.reshape(-1, 3, 3)
    _, v = np.unique(np.round(p, 2), axis=0, return_inverse=True)
    v = v.reshape(-1, 3)
    root = np.arange(v.max()+1)
    while True:                                                     # pieces that share corners belong together
        low = root[v].min(1)
        new = root.copy()
        np.minimum.at(new, v.ravel(), np.repeat(low, 3))
        new = new[new]
        if (new == root).all():
            break
        root = new
    _, piece = np.unique(root[v[:, 0]], return_inverse=True)
    step, cells = .3, []
    long = np.linalg.norm(tri-np.roll(tri, 1, 1), axis=2).max(1)
    for n in range(1, 121):                                          # points all over the surface, close enough to meet
        some = (np.minimum(120, np.ceil(long/(step*.7))) == n)
        if some.any():
            i, j = np.meshgrid(np.arange(n+1), np.arange(n+1))
            i, j = i[i+j <= n]/n, j[i+j <= n]/n
            t = tri[some]
            q = t[:, None, 0]*(1-i-j)[None, :, None]+t[:, None, 1]*i[None, :, None]+t[:, None, 2]*j[None, :, None]
            cells.append(np.column_stack([np.floor(q.reshape(-1, 3)/step).astype(int), np.repeat(piece[some], len(i))]))
    cells = np.unique(np.concatenate(cells), axis=0)
    group = np.arange(piece.max()+1)

    def find(a):
        while group[a] != a:
            a = group[a]
        return a
    where = {}
    for x, y, z, k in cells.tolist():
        where.setdefault((x, y, z), set()).add(k)
    for (x, y, z), here in where.items():
        near = set(here)
        for d in ((1, 0, 0), (0, 1, 0), (0, 0, 1), (1, 1, 0), (1, 0, 1), (0, 1, 1), (1, -1, 0), (1, 0, -1), (0, 1, -1)):
            near |= where.get((x+d[0], y+d[1], z+d[2]), set())
        first = find(next(iter(near)))
        for k in near:
            group[find(k)] = first
    ends = np.array([find(a) for a in range(len(group))])
    down = {ends[k] for k in np.unique(piece[tri[:, :, 1].min(1) < .35])}
    mid = tri.mean(1)
    return [tuple(np.round(mid[ends[piece] == k].mean(0), 1).tolist()) for k in sorted(set(ends.tolist())-down)]


def stops(place, name, row):
    """What no rating can make up for."""
    out = []
    if not row.get("picture") or not (PREVIEWS/row["picture"]).exists():
        out.append("no picture")
    elif art_state(row["picture"])[0] != "PASS":
        out.append(art_state(row["picture"])[2])
    if name == "map":
        shots = row["rounds"][-1].get("shots", []) if row.get("rounds") else []
        if len([s for s in shots if (MAIN/s).exists()]) < 3:
            out.append("fewer than 3 pictures from the game")
        bad = [n for n in book(place)["models"] if state(place, n)[0] != "PASS"]
        if bad:
            out.append(f"{len(bad)} of its models have not passed")
        return out
    if not (folder(place)/f"models/{name}.npz").exists():
        return out+["not built"]
    p, r = points(place, name)
    t = p.reshape(-1, 3, 3)
    face = np.cross(t[:, 1]-t[:, 0], t[:, 2]-t[:, 0])
    most = row.get("most", MOST[row["class"]])
    if len(t) > most:
        out.append(f"{len(t)} triangles, {most} allowed")
    wrong = ((face*r[:, :3].reshape(-1, 3, 3).sum(1)).sum(1) < 0).mean()
    if wrong > .01:
        out.append(f"{wrong:.0%} of the faces look the wrong way")
    if not row.get("hangs"):
        loose = floating(p)
        if loose:
            out.append(f"{len(loose)} loose pieces in the air, at {loose[:3]}")
    if not (folder(place)/f"baked/models/{name}.json").exists():
        out.append("surface not baked")
    return out


def score(marks):
    """The average, but one weak point holds everything back."""
    return round(min(sum(marks.values())/len(marks), min(marks.values())+1), 1)


def state(place, name):
    b = book(place)
    row = b.get("map") if name == "map" else b["models"].get(name)   # models may be rated before their place is
    if not row:
        return "FAIL", None, ["not in the book"], None
    need = TARGET["map" if name == "map" else row["class"]]
    why, last = stops(place, name, row), (row.get("rounds") or [None])[-1]
    if not last:
        return "FAIL", None, why+["not rated"], need
    got = score(last["marks"])
    if name != "map" and last["stamp"] != (stamp(place, name) if "not built" not in why else None):
        why.append("changed since its rating")
    if got < need:
        why.append(f"needs {need}: "+"; ".join(last["faults"] or ["no fault named"]))
        if len(row["rounds"]) >= TRIES:
            why.append(f"{len(row['rounds'])} tries, so build it another way")
    return "FAIL" if why else "PASS", got, why, need


def refused(place):
    """For the stage scripts: the models that may not go into the game yet. Places without a book are older than the gate."""
    b = book(place)
    if b is None:
        return {}
    names = set(b["models"]) | {f.stem for f in (folder(place)/"models").glob("*.json")}
    return {n: w for n in sorted(names) for s, _, w, _ in [state(place, n)] if s != "PASS"}


HALLS = {"Prison": "PrisonHall", "School": "SchoolHall", "Station": "StationHall", "Hospital": "HospitalHall", "Mansion": "Manor"}


def bare():
    """Every item without an uploaded model. LootArt never lets one appear, so the index must not ask for it either."""
    rows = (ROOT/"src/common/shared/Items.luau").read_text(encoding="utf-8")
    ready = (ROOT/"assets/published.json").read_text(encoding="utf-8")
    general, places = rows.split("Items.Places = {")
    kinds, place = re.findall(r"^\t([A-Z]\w+) = \{ name", general, re.M), ""
    for line in places.splitlines():
        if head := re.match(r"\t([A-Z]\w+) = \{$", line):
            place = head.group(1)
        elif own := re.search(r'trait = "(\w+)"', line):
            kinds.append(place + own.group(1))
    return [k for k in kinds if not re.search(rf'"{k}[ "]', ready)]


def hold():
    """Writes down which places nobody can be sent to yet."""
    places = re.search(r"Contract\.places = \{(.+?)\}", (ROOT/"src/shared/Contract.lua").read_text(encoding="utf-8")).group(1)
    sys.path.insert(0, str(ROOT/"scripts/publish"))
    import waiting                                                  # passed or not, their models are not on Roblox yet
    out = []
    for p in re.findall(r'"(\w+)"', places):
        name = waiting.BOOKS.get(p) or HALLS.get(p, p)             # the book of a place has the name of its models
        if (p not in OLDER or book(name)) and (not book(name) or state(name, "map")[0] != "PASS"):
            out.append(p)
    kinds = {"Place": sorted({*out, *waiting.PLACES}), "Monster": waiting.MONSTERS, "Target": waiting.TARGETS, "Twist": waiting.PROBLEMS, "Objective": waiting.OBJECTIVES, "Item": bare()}
    rows = ", ".join(f"{k} = {{ " + ", ".join(f'"{n}"' for n in v) + " }" for k, v in kinds.items())
    text = "--!strict\n-- Written by scripts/quality/gate.py, never by hand. These have not passed the quality gate or are not uploaded yet, so only Studio offers them.\nreturn { " + rows + " } :: { [string]: { string } }\n"
    if not HELD.exists() or HELD.read_text(encoding="utf-8") != text:
        HELD.write_text(text, encoding="utf-8", newline="\n")
    return out


def check(place=None):
    bad = 0
    for b in [place] if place else sorted(f.stem for f in BOOK.glob("*.json") if f.name not in ("Pictures.json", "Sounds.json", "Made.json")):
        print(b)
        for n in [*book(b)["models"], *(["map"] if book(b).get("map") else [])]:
            s, got, why, need = state(b, n)
            bad += s != "PASS"
            print(f"  {s}  {n:<20} {'  - ' if got is None else f'{got:4.1f}'} of {need}  {'. '.join(why)}")
    if not place:
        print("Concept art")
        for p, row in pictures().items():
            s, got, why = art_state(p)
            replaced = s != "PASS" and any(o.get("after") == p for o in pictures().values())
            bad += s != "PASS" and not replaced
            print(f"  {'REDONE' if replaced else s}  {p:<34} {'  - ' if got is None else f'{got:4.1f}'} of {TARGET['art']}  {why}")
        for f in sorted((ROOT/"vfx").glob("*/BRIEF.md")):
            if f.parent.name not in OLD_EFFECTS and not any(art_state(p)[0] == "PASS" for p in re.findall(r"[\w.-]+\.(?:png|jpg)", f.read_text(encoding="utf-8"))):
                bad += 1
                print(f"  FAIL  effect {f.parent.name}: its BRIEF.md names no picture that passed")
        print("Finished work")
        for n, row in works().items():
            s, got, why = made_state(row)
            bad += s != "PASS"
            print(f"  {s}  {n:<34} {got:4.1f} of 8  {why}")
        import sounds
        bad += sounds.check()
    held = hold()
    print("Kept out of the game:", ", ".join(held) or "nothing")
    import waiting
    print("Never rated, older than the gate:", ", ".join(sorted(p for p in OLDER if not book(waiting.BOOKS.get(p) or HALLS.get(p, p)))) or "nothing")
    return bad


def compare(place, names):
    """Left the picture, right the model, and both once more as small as they are from far away."""
    import cv2
    rows, wide, high = book(place)["models"], 5, 480
    names = names or list(rows)
    env = dict(os.environ, BOSSDESK=str(folder(place)).replace("\\", "/"))
    subprocess.run(["bash", "scripts/blender/boss_desk/make.sh", "sheet", "gate", str(wide), *[f"{n}:{rows[n].get('turn', 20)}:{rows[n].get('height', '')}" for n in names]], cwd=ROOT, env=env, check=True)
    sheet = cv2.imread(str(folder(place)/"shots/gate.png"), cv2.IMREAD_UNCHANGED).astype("f")
    alpha = sheet[..., 3:]/255
    sheet = (sheet[..., :3]*alpha+np.array([200, 198, 196])*(1-alpha)).astype("uint8")
    w, h = 7.2*56, 5.6*56
    out = []

    def fit(im, a, b):
        k = min(a/im.shape[1], b/im.shape[0])
        im = cv2.resize(im, None, fx=k, fy=k, interpolation=cv2.INTER_AREA if k < 1 else cv2.INTER_CUBIC)
        card = np.full((b, a, 3), (200, 198, 196), "uint8")
        y, x = (b-im.shape[0])//2, (a-im.shape[1])//2
        card[y:y+im.shape[0], x:x+im.shape[1]] = im
        return card
    for i, n in enumerate(names):
        art = cv2.imread(str(PREVIEWS/rows[n]["picture"]))
        x0, y0, x1, y1 = np.array(rows[n]["box"])*np.tile(art.shape[1::-1], 2)
        mine = sheet[int(i//wide*h):int((i//wide+1)*h), int(i % wide*w):int((i % wide+1)*w)]
        pair = [art[int(y0):int(y1), int(x0):int(x1)], mine]
        card = np.hstack([fit(p, high, 380) for p in pair])
        far = np.hstack([fit(cv2.resize(fit(p, 60, 48), None, fx=1, fy=1), high, 70) for p in pair])
        cv2.putText(card, n, (8, 24), cv2.FONT_HERSHEY_SIMPLEX, .7, (30, 30, 30), 2, cv2.LINE_AA)
        out.append(np.vstack([card, far]))
    while len(out) % 2:
        out.append(np.full_like(out[0], 200))
    f = folder(place)/"shots/compare.jpg"
    cv2.imwrite(str(f), np.vstack([np.hstack(out[i:i+2]) for i in range(0, len(out), 2)]), [cv2.IMWRITE_JPEG_QUALITY, 88])
    print(f)


def rate(place, name, *marks):
    b = book(place)
    row = b["map"] if name == "map" else b["models"][name]
    ask, got, faults, shots, by = MAP if name == "map" else MODEL, {}, [], [], "Claude Code"
    for m in marks:
        k, _, v = m.partition("=")
        if k == "fault":
            faults.append(v)
        elif k == "shot":
            shots.append(v)
        elif k == "by":
            by = v
        elif k in ask and 0 <= float(v) <= 10:
            got[k] = float(v)
        else:
            sys.exit(f"{m}? Known: {', '.join(ask)} from 0 to 10, fault, shot, by")
    if set(got) != set(ask):
        sys.exit(f"Missing: {', '.join(k for k in ask if k not in got)}")
    if min(got.values()) < 9 and not faults:
        sys.exit("Below 9 there is always something to name, with fault=")
    row.setdefault("rounds", []).append({"on": str(datetime.date.today()), "by": by, "marks": got, "faults": faults, **({"shots": shots} if name == "map" else {"stamp": stamp(place, name)})})
    (BOOK/f"{place}.json").write_text(json.dumps(b, indent=1), encoding="utf-8", newline="\n")
    print(name, *state(place, name)[:3])


if __name__ == "__main__":
    todo, *rest = sys.argv[1:] or ["check"]
    if todo == "check":
        sys.exit(1 if check(*rest[:1]) else 0)
    elif todo == "compare":
        compare(rest[0], rest[1:])
    elif todo == "art":
        art(*rest)
    elif todo == "made":
        made(*rest)
    elif todo == "rate":
        rate(*rest)
    else:
        sys.exit(__doc__)
    if todo in ("art", "made", "rate"):
        import ratings
        ratings.write()                                             # docs/RATINGS.md, everything on one page

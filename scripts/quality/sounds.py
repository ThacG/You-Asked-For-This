"""The quality gate for sounds and music. The rules are in docs/QUALITY_GATE.md. The marks come from the listener in ears.py, which runs on this computer, and
Thac's or Mint's ear is worth more than the listener.

    python scripts/quality/sounds.py hear [names]                       listens to what is new or changed and gives marks
    python scripts/quality/sounds.py check [names]                      what passes and what has to be made again
    python scripts/quality/sounds.py ear DinosaurRoar 9 "scary now"     what a person heard, by=Mint for Mint
    python scripts/quality/sounds.py limit SnowRoll tries=7 stopped           its tries are used up, so this best take is used below 8 (Thac, 1 January 2027)
    python scripts/quality/sounds.py add Name kind=sound words="a cow mooing" kin="a cow mooing" [scary=1] [brief="..."] [like=GraveBell]

kind: sound, loop, room (quiet background, a loop) or music. words: what it should be recognised as. kin: names from ears.py that are right as well.
like: for a new sound, one in the game that is as loud as it should be. astra_make.py needs the row and this before it starts."""
import datetime
import hashlib
import json
import pathlib
import shutil
import subprocess
import sys

sys.path.insert(0, str(pathlib.Path(__file__).parent))
import ears  # noqa: E402

ROOT = ears.ROOT
BOOK, LOCAL = ROOT / "assets/quality/Sounds.json", ROOT / "assets/.local"
if not LOCAL.exists():  # a worktree, the sounds are in the main folder
    LOCAL = pathlib.Path(subprocess.run(["git", "rev-parse", "--path-format=absolute", "--git-common-dir"], cwd=ROOT, capture_output=True, text=True, check=True).stdout.strip()).parent / "assets/.local"
FOLDERS = [LOCAL / p for p in ("Creatures/audio", "CapsuleRun/audio", "CapsuleRun/Film/audio", "Music", "BossDesk/audio")]
KINDS, TARGET = ("sound", "loop", "room", "music"), 8


def book():
    return json.loads(BOOK.read_text(encoding="utf-8"))


def save(rows):
    BOOK.write_text(json.dumps(dict(sorted(rows.items())), indent=1, ensure_ascii=False), encoding="utf-8", newline="\n")
    import ratings
    ratings.write()                                                 # docs/RATINGS.md, everything on one page


def find(name):
    return next((f / f"{name}.mp3" for f in FOLDERS if (f / f"{name}.mp3").exists()), None)


def print_of(at):
    return hashlib.sha1(at.read_bytes()).hexdigest()[:12]


def step(value, *stairs):
    return next(mark for least, mark in stairs if value >= least)


def marks(row, got):
    """What the listener heard, as marks from 0 to 10, and what is wrong in words."""
    like = {w.rsplit(" ", 1)[0]: float(w.rsplit(" ", 1)[1][:-1]) / 100 for w in got["like"]}
    kin = sum(v for k, v in like.items() if k in row.get("kin", []))
    known = max(step(kin, (.8, 9.5), (.5, 9), (.25, 8), (.1, 7), (-1, 3)), step(got["fits"], (.9, 9), (.5, 8), (.2, 6), (-1, 3)))
    quiet = row["kind"] == "room"
    if row["kind"] == "music":
        known = 9
    out = {"recognise": known, "loud": step(got["peak"], (.1, 9.5), (.045, 8), (-1, 6)) if quiet else step(got["peak"], (.3, 9.5), (.2, 8.5), (.12, 7.5), (.06, 5), (-1, 3)),
           "real": step(got["film"], (.5, 9.5), (.1, 8.5), (-1, 7.5)), "clean": 5 if got["cut"] and row["kind"] == "sound" else 6 if got["clips"] > 40 else 9.5}
    faults = []
    if row["kind"] == "music" and got["rank"] > 5:                # a hint, no mark: our tracks have similar moods
        faults.append(f"{got['rank'] - 1} of our other tracks fit '{row['words']}' better")
    if known < 8:
        faults.append(f"sounds like {got['like'][0]}, not like {row['words']}")
    if row.get("scary"):
        out["scary"] = step(got["size"], (.9, 9.5), (.6, 8.5), (.3, 7), (-1, 5)) - (0 if got["deep"] >= .05 else 1)
        if out["scary"] < 8:
            faults.append("sounds small" if got["size"] < .6 else "no bass")
    if row["kind"] == "music":                                    # a machine cannot tell whether music is good, only whether it fits
        out.pop("real")
    if out["loud"] < 8:
        faults.append(f"too quiet, {got['peak']} of 1 at its loudest")
    if out["clean"] < 8:
        faults.append("cut off at the end" if got["cut"] else "distorted")
    return out, faults


def score(got):
    return round(min(sum(got.values()) / len(got), min(got.values()) + 1), 1)


def state(name, row=None):
    """PASS, FAIL, GONE, or LIMIT: below the target, but its tries are used up and this very file may go in."""
    row = row or book().get(name)
    s, got, why = judged(name, row)
    if s == "FAIL" and got is not None and row.get("limit", {}).get("stamp") == print_of(find(name)):
        return "LIMIT", got, why
    return s, got, why


def judged(name, row=None):
    row, at = row or book().get(name), find(name)
    if not row:
        return "FAIL", None, "not in the book, sounds.py add"
    if not at:
        return "GONE", None, "no such file"
    now = print_of(at)
    ear = row.get("ear")
    if ear and ear["stamp"] == now:
        return "PASS" if ear["mark"] >= TARGET else "FAIL", ear["mark"], f"{ear['by']}: {ear.get('why', '')}"
    if not row.get("heard") or row["heard"]["stamp"] != now:
        return "FAIL", None, "not heard yet"
    got, judge = score(row["heard"]["marks"]), row.get("judge")
    if judge and judge["stamp"] == now and judge.get("listened"):  # Astra has heard it, hearing.py. What was measured can still fail it.
        solid = min(row["heard"]["marks"][m] for m in ("loud", "clean"))
        got = judge["mark"] if solid >= TARGET - 1 else min(judge["mark"], solid)
        return "PASS" if got >= TARGET else "FAIL", got, f"{judge['by']}: {judge['improve'] if got < TARGET else judge['good']}"
    return "FAIL", None, "; ".join([*row["heard"]["faults"], "the judge has not heard it yet, hearing.py"])


def old(name, row, at=None):
    """In the game since before there was a gate, and not touched since."""
    at = at or find(name)
    return bool(at) and row.get("older") == print_of(at)


def refused(files):
    """For the stage scripts: the files that may not go into the game."""
    rows, out = book(), {}
    for f in map(pathlib.Path, files):
        row = rows.get(f.stem)
        if row and old(f.stem, row, f):
            continue
        s, _, why = state(f.stem, row)
        if s not in ("PASS", "EAR", "LIMIT"):                     # music may be tried in Studio before somebody has judged it
            out[f.stem] = why
    return out


def stage(folder, dst):
    """Copies the sounds of a folder into the game, except what failed."""
    files = sorted(folder.glob("*.mp3"))
    bad = refused(files)
    for f in files:
        if f.stem in bad:
            print("LEFT OUT", f.name, "-", bad[f.stem])
        elif not (dst / f.name).exists() or (dst / f.name).read_bytes() != f.read_bytes():
            shutil.copyfile(f, dst / f.name)


def hear(names=()):
    rows = book()
    todo = [n for n in names or rows if n in rows and find(n) and (names or rows[n].get("heard", {}).get("stamp") != print_of(find(n)))]
    rivals = [r["words"] for r in rows.values() if r["kind"] == "music"]
    for music in (False, True):
        some = [n for n in todo if (rows[n]["kind"] == "music") == music]
        if not some:
            continue
        ask = ears.HOME / "ask.json"
        ask.write_text(json.dumps([[str(find(n)), rows[n]["words"], *([rivals] if music else [])] for n in some]), encoding="utf-8")
        for n, got in zip(some, ears.run("many", ask)):
            out, faults = marks(rows[n], got)
            rows[n]["heard"] = {"on": str(datetime.date.today()), "stamp": print_of(find(n)), "marks": out, "faults": faults}
    save(rows)
    return check(todo, quiet=True)


def check(names=(), quiet=False):
    rows, bad, later, used, unheard = book(), 0, 0, 0, []
    for n in names or rows:
        s, got, why = state(n, rows.get(n))
        used += s == "LIMIT"
        if s not in ("PASS", "EAR", "LIMIT") and n in rows and old(n, rows[n]):
            s, later = "OLD", later + 1
        bad += s in ("FAIL", "GONE")
        if rows.get(n, {}).get("kind") == "music" and not rows[n].get("ear") and not rows[n].get("judge"):
            unheard.append(n)
        if s not in ("PASS", "EAR") or names:
            print(f"  {s:<4}  {n:<18} {'  - ' if got is None else f'{got:4.1f}'} of {TARGET}  {why}")
    print(f"Sounds: {bad} failed, {later} older than the gate and still to be made again, {used} at their limit and used as they are." + (f" Music nobody has listened to yet: {', '.join(unheard)}" if unheard else ""))
    return bad


if __name__ == "__main__":
    todo, *rest = sys.argv[1:] or ["check"]
    if todo == "hear":
        hear(rest)
    elif todo == "check":
        sys.exit(1 if check(rest) else 0)
    elif todo == "ear" and len(rest) >= 2:
        rows, by = book(), next((r[3:] for r in rest if r.startswith("by=")), "Thac")
        rows[rest[0]]["ear"] = {"by": by, "on": str(datetime.date.today()), "mark": float(rest[1]), "why": " ".join(r for r in rest[2:] if not r.startswith("by=")), "stamp": print_of(find(rest[0]))}
        save(rows)
        check([rest[0]])
    elif todo == "limit" and rest:
        rows = book()
        tries = next((int(r[6:]) for r in rest if r.startswith("tries=")), 0)
        early = "stopped" in rest and tries >= 4                     # three in a row did not beat the best one
        if not (tries >= 10 or early) or judged(rest[0], rows[rest[0]])[1] is None:
            sys.exit("Only after 10 finished versions or 3 in a row that do not beat the best, and only a file that was heard. See docs/QUALITY_GATE.md")
        rows[rest[0]]["limit"] = {"stamp": print_of(find(rest[0])), "tries": tries, **({"stopped": True} if early and tries < 10 else {}), "on": str(datetime.date.today())}
        save(rows)
        check([rest[0]])
    elif todo == "add" and rest:
        rows, new = book(), dict(r.split("=", 1) for r in rest[1:])
        if new.get("kind") not in KINDS or not new.get("words"):
            sys.exit(__doc__)
        kin = [k.strip() for k in new.pop("kin", "").split(",") if k.strip()]
        if set(kin) - set(ears.OTHER):
            sys.exit(f"Not in ears.py: {set(kin) - set(ears.OTHER)}")
        rows[rest[0]] = {**rows.get(rest[0], {}), **new, "kin": kin, **({"scary": True} if new.pop("scary", None) else {})}
        save(rows)
    else:
        sys.exit(__doc__)

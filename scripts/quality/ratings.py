"""Writes docs/RATINGS.md: every rating of everything in the game on one page, worst first. gate.py and sounds.py run it after each new mark.

    python scripts/quality/ratings.py                                   writes the page
    python scripts/quality/ratings.py mark Places/Beach 3 "no sea" by=Thac     what a person thinks. It counts more than any other mark.
    python scripts/quality/ratings.py mark Models/Beach/SurfBoard 5 "too flat"

What is older than the gate has one mark from a first look, in assets/quality/look/First.json. It locks nothing. Marks of people are in look/Thac.json, those for sounds in Sounds.json."""
import datetime
import json
import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
BOOK, PAGE = ROOT / "assets/quality", ROOT / "docs/RATINGS.md"
FIRST, PEOPLE = BOOK / "look/First.json", BOOK / "look/Thac.json"
GATE_BOOKS = ("Pictures", "Sounds", "Made")
GOOD = 8
LOCAL = ROOT / "assets/.local"
SHEETS = "../assets/previews/sheets"


def load(path):
    return json.loads(path.read_text(encoding="utf-8")) if path.exists() else {}


def score(marks):  # the same rule as in gate.py: the average, but one weak point holds everything back
    return round(min(sum(marks.values()) / len(marks), min(marks.values()) + 1), 1)


def words(name):
    return re.sub(r"(?<=[a-z])(?=[A-Z0-9])", " ", name.replace("_", " "))


def built(place):
    at = LOCAL / ("BossDesk" if place == "Lobby" else "CapsuleRun" if place == "Capsule" else f"CapsuleRun/{place}") / "models"
    return sorted(f.stem for f in at.glob("*.json"))


def everything():
    """All ratings as (group, name, mark, why, how). how: gate, look, ear (a computer listened), or the name of a person."""
    first, out = load(FIRST), []
    people = load(PEOPLE)

    def add(group, name, mark, why, how):
        said = people.get(f"{group}/{name}") or people.get(name)
        if said:
            mark, why, how = said["mark"], said["why"] or why, said["by"]
        out.append((group, name, mark, why, how))
    books = {f.stem: load(f) for f in sorted(BOOK.glob("*.json")) if f.stem not in GATE_BOOKS}
    for place, b in books.items():
        if b.get("map", {}).get("rounds"):
            last = b["map"]["rounds"][-1]
            add("Places", place, score(last["marks"]), "; ".join(last["faults"]), "gate")
        for name, row in b["models"].items():
            if row.get("rounds"):
                last = row["rounds"][-1]
                add("Characters" if place == "Creatures" else f"Models/{place}", name, score(last["marks"]), "; ".join(last["faults"]), "gate")
    for name, row in first["map"].items():
        if name not in books:
            add("Places", name, row["mark"], row["why"], "look")
    known = {n for g, n, *_ in out if g == "Characters"}
    for name, row in first["character"].items():
        if name not in known:
            add("Characters", name, row["mark"], row["why"], "look")
    for place, row in first["models"].items():
        if place not in books:
            unseen = first["unseen"].get(place, [])
            names = built(place) or sorted(row["but"])
            for name in names:
                add(f"Models/{place}", name, None if name in unseen else row["but"].get(name, row["mark"]), "" if name in unseen else row["why"], "look")
    made = load(BOOK / "Made.json")
    for key, row in made.items():
        kind, _, name = key.partition("/")
        add({"screen": "Screens", "effect": "Effects", "animation": "Animations"}[kind], name, score(row["marks"]), "; ".join(row["faults"] if "faults" in row else []), "gate")
    for kind, group in (("screen", "Screens"), ("effect", "Effects"), ("film", "Film")):
        for name, row in first[kind].items():
            if f"{kind}/{name}" not in made:
                add(group, name, row["mark"], row["why"], "look")
    import sounds
    for name, row in load(BOOK / "Sounds.json").items():
        group = "Music" if row["kind"] == "music" else "Sounds"
        if row.get("ear"):
            out.append((group, name, row["ear"]["mark"], row["ear"].get("why", ""), row["ear"]["by"]))
        elif row.get("heard") and (group == "Sounds" or row.get("judge")):
            _, mark, why = sounds.state(name, row)                    # the same mark as the gate, with what Codex or Antigravity said
            judged = row.get("judge") and row["judge"]["stamp"] == row["heard"]["stamp"]
            out.append((group, name, mark, why, row["judge"]["by"] if judged else "ear"))
        else:
            out.append((group, name, None, "nobody has judged it yet", "ear"))
    pictures = load(BOOK / "Pictures.json")
    redone = {r.get("after") for r in pictures.values()}
    for name, row in pictures.items():
        if name not in redone:
            add("Concept art", name, score(row["marks"]), "; ".join(row.get("faults", [])), "gate")
    return out


HOW = {"gate": "gate", "look": "first look", "ear": "computer"}


def shown(mark):
    return "–" if mark is None else f"{mark:g}"


def table(rows, link=None):
    out = ["| Mark | What | What is weak | Judged by |", "| ---: | --- | --- | --- |"]
    for _, name, mark, why, how in sorted(rows, key=lambda r: (r[2] is None, r[2] or 0, r[1])):
        what = words(name.rsplit(".", 1)[0]).replace("Concept ", "")
        at = link and link(name)
        out.append(f"| **{shown(mark)}** | {f'[{what}]({at})' if at else what} | {why.replace('|', '/')} | {HOW.get(how, how)} |")
    return out


def picture(place):
    for name in (f"Place_{place}.jpg", f"{place}_Play1.jpg", *{"Lobby": ["BossDesk_Overview.jpg"], "Capsule": ["Capsule_Docked.jpg"], "Backrooms": ["BackOffice_Hunter.jpg"]}.get(place, [])):
        if (ROOT / "assets/previews" / name).exists():
            return f"../assets/previews/{name}"
    return None


def write():
    rows = everything()
    groups = {}
    for r in rows:
        groups.setdefault(r[0], []).append(r)
    models = {g.split("/")[1]: v for g, v in groups.items() if g.startswith("Models/")}
    rated = [r for r in rows if r[2] is not None and r[0] != "Concept art"]
    weak = sorted((r for r in rated if r[2] < 6), key=lambda r: r[2])
    text = ["# Ratings", "",
            "Everything in the game with its rating, worst first. Written by `scripts/quality/ratings.py`, never by hand. It is written again after every new rating.", "",
            f"**{GOOD} or more is good enough for the game.** 6 and 7 can stay for now. Below 6 should be made again.", "",
            "**To change a mark,** tell Claude or Codex, for example “the beach is a 3, there is no sea”. What Thac or Mint says counts more than any other mark.", "",
            "| Judged by | Means |", "| --- | --- |",
            "| gate | Rated on several points with the [quality gate](QUALITY_GATE.md). It had to pass to get into the game. |",
            "| first look | Older than the gate. One mark from one look on 30 December 2026. |",
            "| computer | A program listened and compared it with what it should sound like |", "| Thac, Mint | Their own verdict |", "",
            "## Overview", "", "| | How many | Average | Good (8 and up) | Make again (below 6) | Not judged |", "| --- | ---: | ---: | ---: | ---: | ---: |"]
    order = ["Places", "Characters", "Models", "Screens", "Effects", "Film", "Animations", "Sounds", "Music", "Concept art"]
    all_models = [r for v in models.values() for r in v]
    for g in order:
        some = all_models if g == "Models" else groups.get(g, [])
        got = [r[2] for r in some if r[2] is not None]
        if some:
            text.append(f"| [{g}](#{g.lower().replace(' ', '-')}) | {len(some)} | {f'{sum(got) / len(got):.1f}' if got else '–'} | {sum(m >= GOOD for m in got)} | {sum(m < 6 for m in got)} | {len(some) - len(got)} |")
    text += ["", "## Make these again first", "", "The lowest marks of everything players see or hear. Small models are listed further down.", ""]
    text += ["| Mark | What | What is weak |", "| ---: | --- | --- |"]
    text += [f"| **{shown(m)}** | {words(n)} ({g.lower()}) | {w.replace('|', '/')} |" for g, n, m, w, _ in weak if not g.startswith("Models/")]
    text += ["", "## Places", "", *table(groups["Places"], picture)]
    sheets = ", ".join(f"[{i}]({SHEETS}/Characters{i}.jpg)" for i in range(1, 5) if (ROOT / f"assets/previews/sheets/Characters{i}.jpg").exists())
    text += ["", "## Characters", "", f"Animals, monsters and things to catch. Pictures: {sheets}.", "", *table(groups["Characters"])]
    text += ["", "## Models", "", "One table for each place. Models with the same mark share a row."]
    for place, some in sorted(models.items(), key=lambda p: sum(r[2] or 0 for r in p[1]) / max(1, sum(r[2] is not None for r in p[1]))):
        sheet = f" · [picture]({SHEETS}/{place}.jpg)" if (ROOT / f"assets/previews/sheets/{place}.jpg").exists() else ""
        got = [r[2] for r in some if r[2] is not None]
        why = load(FIRST)["models"].get(place, {}).get("why", "") if some[0][4] != "gate" else ""
        text += ["", f"### {place}", "", f"Average {sum(got) / len(got):.1f}{sheet}{'. ' + why[0].upper() + why[1:] if why else ''}", "", "| Mark | Models |", "| ---: | --- |"]
        for m in sorted({r[2] for r in some}, key=lambda m: (m is None, m or 0)):
            text.append(f"| **{shown(m)}** | {', '.join(words(r[1]) + (f' ({r[4]})' if r[4] not in HOW else '') for r in some if r[2] == m)} |")
    for g in ("Screens", "Effects", "Film", "Animations"):
        if g in groups:
            text += ["", f"## {g}", "", *table(groups[g])]
    good = [r for r in groups["Sounds"] if r[2] is not None and r[2] >= GOOD]
    text += ["", "## Sounds", "", *table([r for r in groups["Sounds"] if r not in good])]
    text += ["", f"<details><summary>{len(good)} sounds that are good enough</summary>", "", *table(good), "", "</details>"]
    text += ["", "## Music", "", *table(groups["Music"])]
    text += ["", "## Concept art", "", "Pictures from before the gate are not listed. Every new one is rated before anything is built after it.", "",
             *table(groups["Concept art"], lambda n: f"../assets/previews/{n}")]
    PAGE.write_text("\n".join(text) + "\n", encoding="utf-8", newline="\n")
    return rows


def mark(name, value, why="", by="by=Thac"):
    by, value = by.partition("=")[2], float(value)
    if not 0 <= value <= 10:
        sys.exit("A mark is from 0 to 10")
    hits = [g for g, n, *_ in everything() if name in (n, f"{g}/{n}")]
    if len(hits) != 1:
        sys.exit(f"{name}: " + (f"there are several, say which: {', '.join(h + '/' + name.split('/')[-1] for h in hits)}" if hits else "nothing with this name"))
    if hits[0] in ("Sounds", "Music"):
        return subprocess.run([sys.executable, str(pathlib.Path(__file__).with_name("sounds.py")), "ear", name.split("/")[-1], f"{value:g}", why, f"by={by}"], check=True)
    people = load(PEOPLE)
    people[f"{hits[0]}/{name.split('/')[-1]}"] = {"mark": value, "why": why, "by": by, "on": str(datetime.date.today())}
    PEOPLE.write_text(json.dumps(people, indent=1, ensure_ascii=False), encoding="utf-8", newline="\n")
    write()
    print(f"{hits[0]}/{name.split('/')[-1]}", value, "by", by)


if __name__ == "__main__":
    if sys.argv[1:2] == ["mark"] and len(sys.argv) > 3:
        mark(*sys.argv[2:])
    elif not sys.argv[1:]:
        done = write()
        print(len(done), "ratings,", sum(r[2] is not None and r[2] < 6 for r in done), "below 6, in docs/RATINGS.md")
    else:
        sys.exit(__doc__)

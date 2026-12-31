"""Rates new versions of sounds before they replace anything.

    python scripts/quality/trial.py <folder> hear                 measures every sound of the folder that has a row in the book or in its words.json
    python scripts/quality/trial.py <folder> judge <names>        Codex rates up to 8 of them
    python scripts/quality/trial.py <folder> take                 what passes goes into assets/.local/Creatures/audio and into the book, what does not stays in the folder

The marks are kept in <folder>/book.json until then, so the real book never shows a mark for a sound that is not in use.
words.json: {"Name": {"kind": "sound", "words": "what an ear should call it", "brief": "what it is for"}}, only needed for names that are new."""
import json
import pathlib
import shutil
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import sounds  # noqa: E402

if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    folder, what, names = pathlib.Path(sys.argv[1]).resolve(), sys.argv[2], sys.argv[3:]
    real, homes = sounds.BOOK, list(sounds.FOLDERS)
    rows, mine = sounds.book(), folder / "book.json"
    own = json.loads(mine.read_text(encoding="utf-8")) if mine.exists() else {}
    more = folder / "words.json"
    more = json.loads(more.read_text(encoding="utf-8")) if more.exists() else {}
    for at in sorted(folder.glob("*.mp3")):
        name = at.stem
        if name not in own and (name in rows or name in more):
            row = more.get(name) or rows[name]
            own[name] = {k: v for k, v in row.items() if k not in ("heard", "judge", "ear")}
    mine.write_text(json.dumps(own, indent=1, ensure_ascii=False), encoding="utf-8")
    sounds.BOOK, sounds.FOLDERS[:] = mine, [folder, *homes]
    if what == "hear":
        sounds.hear(names or [n for n in own if (folder / f"{n}.mp3").exists()])
    elif what == "judge":
        import judge
        judge.judge(names)
    elif what == "take":
        good = [n for n in own if (folder / f"{n}.mp3").exists() and sounds.state(n)[0] == "PASS" and own[n].get("judge", {}).get("stamp") == sounds.print_of(folder / f"{n}.mp3")]  # never by measurement alone
        for name in good:
            home = next((h for h in homes if (h / f"{name}.mp3").exists()), homes[0])
            shutil.copyfile(folder / f"{name}.mp3", home / f"{name}.mp3")
            rows[name] = own[name]
        sounds.BOOK = real
        sounds.save(rows)
        print(f"{len(good)} taken: {', '.join(good)}")

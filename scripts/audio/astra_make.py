"""Astra makes sounds in code and hears them itself: it writes a script, gets the result back as sound together with the
verdict of a second Astra that knows nothing, and goes on until it is right. No ElevenLabs credits.

    python scripts/audio/astra_make.py <jobs.json> <folder> [rounds]

jobs.json: [{"name", "kind", "brief", "seconds", "loop", "takes": [paths], "notes": [what a judge said about earlier tries]}], 6 to 12 of one family.
The best of each is <folder>/best/Name_f.mp3, at the volume of the file in use. Those marks are single hearings of many tries, so hear the best ones again,
three times, with hearing.py rate 3 before anything goes into the game."""
import json
import pathlib
import shutil
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts/quality"))
import astra  # noqa: E402
import hearing  # noqa: E402

PYTHON = ROOT / "assets/.local/Tools/ears/venv/Scripts/python.exe"
BRIEF = """You are the sound designer of a funny co-op game for all ages on Roblox. Make the sounds below as finished files. A strict judge who has not seen this
will listen to each one, say what it hears, and give marks for: recognise (is it the brief at once), mood, body (weight and detail fitting the size of the source),
shape (attack, course, tail), clean (no artefacts). 8 of 10 is ready for a commercial game, and that is the target for every single one.

Write one Python script, make.py, in this folder that builds all of them, and run it with:
    "{python}"
It has numpy, miniaudio (decode_file reads mp3 and wav), soundfile and scipy if installed. No network, install nothing, write only in this folder.
Work mostly from the takes: real recordings and earlier generations, good material with single faults. Cut, layer, pitch, filter, put in room and tail, and take
only the good moment of a take. You may use takes of any sound in the list and any file in the folder Library named below for layers. Synthesise in code
only what synthesis is good at: chimes, beeps, zaps, hums, sub bass, sweeps, dust and air. A purely synthetic animal or voice always sounds wrong.
Read what the judge said about earlier tries and repair exactly that. If a take came close, change it little.

Output for each: out/<Name>_m.wav, 48000 Hz, mono, 16 bit, peak about 0.8, no silence before the sound (under 10 ms), an ending that dies away inside the file
and is not cut. Where loop is true the end must run into the beginning without a click or a gap, with no fade at the ends. Keep near the length given.
No blood, nothing really frightening, no real words.

Library: {library}
Jobs:
{jobs}

Finish this turn when every file exists. You will then get the results back as sound, in the order of the list, and can improve them. Reply in at most five lines."""
AGAIN = """These are your files as sound, in this order: {names}
A strict listener who did not know the brief has heard them. This is what it says, and only its mark counts:
{verdict}
Listen yourself to those, honestly: do you hear what it hears? Then rebuild every one of them in make.py. If a mark rose, go on that way. If it did not, throw the
idea away and start from other takes or other parts of them. "Heard" matters most: when it names something else, the main layer is wrong, not the detail.
{done}
Run make.py again. Reply with one line per sound: name, what you changed."""
GOOD = 8.3                                                                # one hearing is off by up to half a mark


def judge(home, names, i):
    """A fresh listener hears the finished files. Returns {name: (mark, what it said)}."""
    at = home / f"round{i}"
    (home / "list.json").write_text(json.dumps({n: str(home / "out" / f"{n}_m.wav") for n in names}), encoding="utf-8")
    subprocess.run([str(PYTHON), str(ROOT / "scripts/audio/finish.py"), str(home / "list.json"), str(at)], check=True, capture_output=True, cwd=ROOT)
    hearing.tape(at / "tape", [], at)
    out = {}
    for tape in sorted((at / "tape").glob("tape*.ask.txt")):
        tape = tape.with_name(tape.name[:-8])
        hearing.rate(tape)
        hearing.read(tape, tape.with_suffix(".answer.txt").read_text(encoding="utf-8"))
        for r in json.loads(tape.with_suffix(".marks.json").read_text(encoding="utf-8")):
            out[r["name"]] = (r["mark"], f"{r['name']}: mark {r['mark']} ({', '.join(f'{k} {v}' for k, v in r['marks'].items())}). Heard: {r['heard']}. Good: {r['good']}. Improve: {r['improve']}")
    return out


def main(jobs, home, rounds=4):
    strange = [j["name"] for j in jobs if j["name"] not in hearing.sounds.book()]
    if strange:
        sys.exit(f"Add these with sounds.py add first, or nobody can mark them: {strange}")
    home.mkdir(parents=True, exist_ok=True)
    (home / "out").mkdir(exist_ok=True)
    (home / "best").mkdir(exist_ok=True)
    names, best = [j["name"] for j in jobs], {}
    worker = astra.Session(home=home, effort="medium")
    log = home / "log.txt"
    try:
        text = BRIEF.format(python=PYTHON, library=(ROOT / "assets/.local/Creatures/audio").as_posix(), jobs="\n".join(json.dumps(j, ensure_ascii=False) for j in jobs))
        said = worker.turn(text, wait=1500)
        log.write_text(said + "\n", encoding="utf-8")
        for i in range(1, rounds + 1):
            open_ = [n for n in names if best.get(n, 0) < GOOD and (home / "out" / f"{n}_m.wav").exists()]
            if not open_:
                break
            marks = judge(home, open_, i)
            for n, (mark, _) in marks.items():
                if mark > best.get(n, 0):
                    best[n] = mark
                    shutil.copyfile(home / f"round{i}" / f"{n}_f.mp3", home / "best" / f"{n}_f.mp3")
            (home / "best.json").write_text(json.dumps(best, indent=1), encoding="utf-8")
            print(f"round {i}: " + ", ".join(f"{n} {best.get(n, 0)}" for n in names), flush=True)
            still = [n for n in open_ if best.get(n, 0) < GOOD]
            if i == rounds or not still:
                break
            done = [n for n in names if n not in still]
            verdict = "\n".join(marks[n][1] + (f" Your best so far had {best[n]}." if best[n] > marks[n][0] else "") for n in still if n in marks)
            said = worker.turn(AGAIN.format(names=", ".join(still), verdict=verdict, done=f"These are good and stay exactly as they are: {', '.join(done)}." if done else ""),
                               [home / "out" / f"{n}_m.wav" for n in still], wait=1200)
            with log.open("a", encoding="utf-8") as f:
                f.write(f"\n== after round {i}\n{verdict}\n--\n{said}\n")
    finally:
        worker.close()


if __name__ == "__main__":
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    sys.stdout.reconfigure(encoding="utf-8")
    main(json.loads(pathlib.Path(sys.argv[1]).read_text(encoding="utf-8")), pathlib.Path(sys.argv[2]).resolve(), int(sys.argv[3]) if len(sys.argv) > 3 else 4)

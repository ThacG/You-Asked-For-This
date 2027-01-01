"""A model that really hears rates our sounds: gpt-6.3-astra, through Codex (astra.py) or, with credits, through ElevenLabs.

    python scripts/quality/hearing.py tape OUT [names]        packs sounds into black videos with pauses. Without names: everything nobody has heard yet.
    python scripts/quality/hearing.py rate [3] OUT/tape1      sends a tape to Astra through Codex and writes OUT/tape1.answer.txt. Costs no credits.
                                                              One hearing of 8 or more is enough (Thac, 1 January 2027). 3: the average of three, when in doubt. Then save or read it.
    python scripts/quality/hearing.py save OUT/tape1 answer   writes the marks of an answer (a text file) into assets/quality/Sounds.json
    python scripts/quality/hearing.py try OUT DIR [names]     the same for new takes that are not in the game yet: files called Name_1.mp3, Name_b.mp3 ... in DIR
    python scripts/quality/hearing.py read OUT/tape1 answer   shows the marks of takes, best first for every name, and writes OUT/tape1.marks.json. Changes nothing else.
    python scripts/quality/hearing.py put OUT/tape1 OLD      puts the takes of 8 and more into the game, with their marks. The files they replace go to the folder OLD. Then sounds.py hear.

Through ElevenLabs, for every tape: creative_create_asset_upload (video/mp4), PUT the file, creative_finalize_asset_upload with a flow, then creative_generate_in_flow with node_type llm,
model gpt-6.3-astra-llm, connect_from the node, the text of tapeN.ask.txt as the prompt and max_output_tokens as printed. Without max_output_tokens it reserves 13,000
credits. A short sound costs about 5 credits, a room or a piece of music about 25."""
import datetime
import json
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile
import wave

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import ears  # noqa: E402
import sounds  # noqa: E402

MARKS = ("recognise", "mood", "body", "shape", "clean")
RATE, GAP = 32000, 1.2
LONGEST = {"sound": 8, "loop": 7, "room": 14, "music": 16}             # seconds that are played of each
ASK = """You are a strict sound designer judging the audio of a funny co-op game for all ages. The video is black, only its AUDIO matters. It holds separate clips with a pause between them. Loudness is evened out, so do not judge level. Loops, rooms and music are excerpts, so a sudden end of those is right.
{rows}
For every clip: first what you would honestly say it is if nobody had told you. Then marks 0-10 with one decimal: recognise (is it the brief at once), mood, body (weight and detail fitting the size of the source), shape (attack, course, tail), clean (no artefacts). 8 means ready for a commercial game, 6 is a placeholder. Do not be kind. One line per clip, no other text, in this form:
1 | heard: ... | recognise 0.0 mood 0.0 body 0.0 shape 0.0 clean 0.0 | good: ... | improve: ...
Under 35 words per line. If you cannot hear audio, say only NO AUDIO."""


def ffmpeg():
    known = pathlib.Path.home() / "Downloads/LosslessCut-win-x64/resources/ffmpeg.exe"
    return shutil.which("ffmpeg") or str(known)


def heard(row, at):
    judge = row.get("judge")
    return bool(judge and judge.get("listened") and judge["stamp"] == sounds.print_of(at)) or bool(row.get("ear") and row["ear"]["stamp"] == sounds.print_of(at))


def tape(out, names, takes=None):
    out.mkdir(parents=True, exist_ok=True)
    rows = sounds.book()
    if takes:                                                               # takes stand in the book under the name of their sound
        found = {f.stem: f for f in sorted(takes.glob("*_*.mp3")) if f.stem.rsplit("_", 1)[0] in rows and (not names or f.stem.rsplit("_", 1)[0] in names)}
        rows, find, names = {n: rows[n.rsplit("_", 1)[0]] for n in found}, found.get, list(found)
    else:
        find = sounds.find
    todo = [n for n in names or rows if n in rows and find(n) and (names or not heard(rows[n], find(n)))]
    short, long = [n for n in todo if rows[n]["kind"] == "sound"], [n for n in todo if rows[n]["kind"] != "sound"]
    groups = [part[i:i + size] for part, size in ((short, 22), (long, 11)) for i in range(0, len(part), size)]
    (out / "jobs.json").write_text(json.dumps([{"at": str(out / f"tape{i}"), "clips": [[n, str(find(n)), LONGEST[rows[n]["kind"]]] for n in group]} for i, group in enumerate(groups, 1)]), encoding="utf-8")
    done = subprocess.run([str(ears.PYTHON), str(pathlib.Path(__file__).resolve()), "--pack", str(out / "jobs.json")], capture_output=True, text=True, encoding="utf-8")
    if done.returncode:
        sys.exit(done.stderr[-900:])
    for i, (group, times) in enumerate(zip(groups, json.loads(done.stdout)), 1):
        at = out / f"tape{i}"
        told = "\n".join(f"{k} ({a}-{b}s), {rows[n]['kind']}: {rows[n].get('brief') or rows[n]['words']}" for k, (n, (a, b)) in enumerate(zip(group, times), 1))
        at.with_suffix(".ask.txt").write_text(ASK.format(rows=told), encoding="utf-8")
        at.with_suffix(".json").write_text(json.dumps({str(k): [n, sounds.print_of(find(n))] for k, n in enumerate(group, 1)}), encoding="utf-8")
        subprocess.run([ffmpeg(), "-v", "error", "-y", "-f", "lavfi", "-i", "color=black:s=128x128:r=5", "-i", str(at.with_suffix(".wav")), "-shortest", "-c:v", "libx264", "-pix_fmt", "yuv420p",
                        "-c:a", "aac", "-b:a", "160k", str(at.with_suffix(".mp4"))], check=True)
        at.with_suffix(".wav").unlink()
        print(at.with_suffix(".mp4"), at.with_suffix(".mp4").stat().st_size, "bytes,", len(group), "clips,", times[-1][1], "s, max_output_tokens", 100 * len(group) + 200)


def pack(jobs):
    import miniaudio
    import numpy as np
    out = []
    for job in jobs:
        parts, times, t = [], [], 0.0
        for _, at, longest in job["clips"]:
            x = np.frombuffer(miniaudio.decode_file(at, nchannels=1, sample_rate=RATE).samples, dtype=np.int16)[:RATE * longest] / 32768
            n = RATE // 20
            loud = np.sort(np.sqrt((x[:len(x) // n * n].reshape(-1, n) ** 2).mean(1))) if len(x) >= n else np.array([.1])
            x = x * min(.1 / (loud[-max(1, len(loud) // 2):].mean() + 1e-9), .9 / (abs(x).max() + 1e-9))
            parts += [x, np.zeros(int(RATE * GAP))]
            times.append([round(t, 1), round(t + len(x) / RATE, 1)])
            t += len(x) / RATE + GAP
        with wave.open(job["at"] + ".wav", "wb") as w:
            w.setnchannels(1), w.setsampwidth(2), w.setframerate(RATE)
            w.writeframes((np.concatenate(parts) * 32767).astype("<i2").tobytes())
        out.append(times)
    print(json.dumps(out))


def rate(at, times=1):
    """times: how often it listens. One is enough for the game (Thac, 1 January 2027). One hearing is off by up to half a mark, three give a steadier average."""
    import astra
    answers = []
    with tempfile.TemporaryDirectory() as room:
        clip = pathlib.Path(room) / "clips.wav"
        subprocess.run([ffmpeg(), "-v", "error", "-y", "-i", str(at.with_suffix(".mp4")), "-vn", "-ac", "1", "-ar", "24000", str(clip)], check=True)
        text = at.with_suffix(".ask.txt").read_text(encoding="utf-8").replace("The video is black, only its AUDIO matters. It holds", "The attached audio holds")
        for _ in range(times):
            answers.append(astra.ask(text + "\nDo not run any command or tool, only listen.", [clip], wait=280))
    if times > 1:
        given = {}
        for answer in answers:
            for line in answer.splitlines():
                if got := re.match(r"\s*(\d+) \| heard: (.*?) \| (.*?) \| (good: .*)", line):
                    given.setdefault(got[1], []).append((dict(re.findall(r"(\w+) (\d+(?:\.\d+)?)", got[3])), got[2], got[4]))
        answers = ["\n".join(f"{k} | heard: {v[0][1]} | " + " ".join(f"{m} {sum(float(x[0][m]) for x in v) / len(v):.2f}" for m in MARKS) + f" | {v[0][2]}" for k, v in given.items()
                             if len(v) == times and all(set(x[0]) == set(MARKS) for x in v))]
    at.with_suffix(".answer.txt").write_text(answers[0], encoding="utf-8")
    print(at.name, len(list(lines(at, answers[0]))), "of", len(json.loads(at.with_suffix(".json").read_text(encoding="utf-8"))), "clips rated", flush=True)


def lines(at, answer):
    key = json.loads(at.with_suffix(".json").read_text(encoding="utf-8"))
    for line in answer.splitlines():
        got = re.match(r"\s*(\d+) \| heard: (.*?) \| (.*?) \| good: (.*?) \| improve: (.*)", line)
        given = {m: float(v) for m, v in re.findall(r"(\w+) (\d+(?:\.\d+)?)", got[3])} if got else {}
        if got and got[1] in key and set(given) == set(MARKS):
            yield *key[got[1]], given, got


def read(at, answer):
    out = sorted(({"name": n.rsplit("_", 1)[0], "take": n, "stamp": s, "mark": sounds.score(g), "marks": g, "heard": got[2], "good": got[4], "improve": got[5].strip()} for n, s, g, got in lines(at, answer)),
                 key=lambda r: (r["name"], -r["mark"]))
    at.with_suffix(".marks.json").write_text(json.dumps(out, indent=1, ensure_ascii=False), encoding="utf-8")
    for r in out:
        print(f"{r['mark']:4.1f} {r['take']:<22} {r['heard']} | {r['improve']}")


def save(at, answer):
    key, rows, seen = json.loads(at.with_suffix(".json").read_text(encoding="utf-8")), sounds.book(), []
    for name, stamp, given, got in lines(at, answer):
        if sounds.print_of(sounds.find(name)) != stamp:
            print(name, "has changed since it was put on the tape, left out")
            continue
        rows[name]["judge"] = {"by": "Astra", "on": str(datetime.date.today()), "stamp": stamp, "listened": True, "mark": sounds.score(given), "marks": given, "heard": got[2], "good": got[4], "improve": got[5].strip(), "redo": ""}
        seen.append(name)
    sounds.save(rows)
    print(len(seen), "of", len(key), "marks saved")
    sounds.check(seen)


def put(at, old, least):
    """Takes that passed go into the game with the mark of exactly that file. The file they replace is kept in old."""
    old.mkdir(parents=True, exist_ok=True)
    jobs = {pathlib.Path(p).stem: pathlib.Path(p) for job in json.loads((at.parent / "jobs.json").read_text(encoding="utf-8")) for _, p, _ in job["clips"]}
    rows, done = sounds.book(), []
    for r in json.loads(at.with_suffix(".marks.json").read_text(encoding="utf-8")):
        now, judge = sounds.find(r["name"]) or sounds.find(rows[r["name"]].get("like", "")).with_name(r["name"] + ".mp3"), rows[r["name"]].get("judge") or {}   # a new one goes beside the one it is as loud as
        better = r["mark"] > judge.get("mark", 0) or judge.get("stamp") != sounds.print_of(now)
        if r["mark"] < least or not better or sounds.print_of(jobs[r["take"]]) != r["stamp"]:
            continue
        if now.exists() and not (old / now.name).exists():
            shutil.copy2(now, old / now.name)
        shutil.copyfile(jobs[r["take"]], now)
        rows[r["name"]]["judge"] = {"by": "Astra", "on": str(datetime.date.today()), "listened": True, "redo": "", **{k: r[k] for k in ("stamp", "mark", "marks", "heard", "good", "improve")}}
        done.append(r["name"])
    sounds.save(rows)
    print(len(done), "put in:", " ".join(done))


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    todo, *rest = sys.argv[1:] or [""]
    if todo == "--pack":
        pack(json.loads(pathlib.Path(rest[0]).read_text(encoding="utf-8")))
    elif todo == "tape" and rest:
        tape(pathlib.Path(rest[0]).resolve(), rest[1:])
    elif todo == "try" and len(rest) > 1:
        tape(pathlib.Path(rest[0]).resolve(), rest[2:], pathlib.Path(rest[1]).resolve())
    elif todo == "rate" and rest:
        often = int(rest.pop(0)) if rest[0].isdigit() else 1
        for tape_at in rest:
            rate(pathlib.Path(tape_at), often)
    elif todo == "read" and len(rest) == 2:
        read(pathlib.Path(rest[0]), pathlib.Path(rest[1]).read_text(encoding="utf-8"))
    elif todo == "put" and len(rest) > 1:
        put(pathlib.Path(rest[0]), pathlib.Path(rest[1]), float(rest[2]) if len(rest) > 2 else sounds.TARGET)
    elif todo == "save" and len(rest) == 2:
        save(pathlib.Path(rest[0]), pathlib.Path(rest[1]).read_text(encoding="utf-8"))
    else:
        sys.exit(__doc__)

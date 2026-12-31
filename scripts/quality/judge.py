"""A free first look at sounds by Codex (gpt-6.3-astra), from a picture of them. The rating that counts is hearing.py, where the same model really hears.
Antigravity takes over when Codex has nothing left.

    python scripts/quality/judge.py DinosaurRoar MusicShop          up to 8 at once, rated in one go
    python scripts/quality/judge.py DinosaurRoar --by antigravity   ask the second one on purpose

The files need a row in the book first (sounds.py add) and sounds.py hear, because its measurements go along. The answer is saved in assets/quality/Sounds.json.
scripts/codex_job.sh keeps the last 20% of Codex's five hours for this. A judgement takes about 1 to 3% of them.

Codex cannot be sent sound. It gets a picture of every sound (loudness and all pitches over time), the measurements, and the brief. So it judges shape, weight, build-up,
gaps, noise and fit, and it can be wrong about taste. Antigravity can listen to the file itself. A verdict from Thac or Mint (sounds.py ear) always counts more."""
import argparse
import datetime
import json
import pathlib
import shutil
import struct
import subprocess
import sys
import tempfile
import zlib

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import ears  # noqa: E402

MARKS = ("recognise", "mood", "body", "shape", "clean")
SCHEMA = {"type": "object", "additionalProperties": False, "required": ["sounds"], "properties": {"sounds": {"type": "array", "items": {
    "type": "object", "additionalProperties": False, "required": ["name", *MARKS, "good", "improve", "redo", "listened"],
    "properties": {"name": {"type": "string"}, **{m: {"type": "number"} for m in MARKS}, "good": {"type": "string"}, "improve": {"type": "string"},
                   "redo": {"type": "string"}, "listened": {"type": "boolean"}}}}}}
ASK = """You are the sound judge of a co-op Roblox game. Rate each sound below against its brief, strictly: 10 is a cinema film, 8 is good enough for a polished game, 6 is a placeholder.

Marks from 0 to 10: recognise (is it what the brief says at once), mood (does it make the player feel what it should: fear, comedy, calm), body (weight, layers, bass and detail fitting the size of the source), shape (attack, build-up, tail, or for a loop and music an even flow without a hole or a hard seam), clean (no hiss, clicks, clipping, sudden end).
{how}
good: one or two sentences on what works. improve: the most important changes, concrete enough for the person who mixes it (which layer, how long, how loud, which pitch). redo: one prompt for a sound generator that would fix it, or an empty string when it passes. listened: true only when you really heard the audio, false when you judged from the picture and the numbers. Never claim to have listened when you did not.

Do not change any file. Answer only with JSON of this form: {{"sounds": [{{"name": "...", "recognise": 0, "mood": 0, "body": 0, "shape": 0, "clean": 0, "good": "...", "improve": "...", "redo": "...", "listened": false}}]}}

{rows}
"""
SEEN = """Picture {n} attached belongs to sound {n}. Upper strip: loudness over time. Below: pitch from 40 Hz at the bottom to 16,000 Hz at the top, brighter is louder. Horizontal lines stand at 100, 1,000 and 10,000 Hz, a vertical line at every second. "film" compares a cinema recording (1) with a cheap toy (0) and "size" a huge monster (1) with a small animal (0), both from a small listening model that is often but not always right."""


def picture(listener, at, out):
    """Loudness and pitches of a sound as a PNG, and its loudness in 24 steps."""
    np = listener.np
    x = listener.load(at)
    power = listener.power(np.concatenate([x, np.zeros(2048, "f4")]))
    seconds, wide = len(x) / ears.RATE, 1200
    columns = np.linspace(0, len(power) - 1, wide).astype(int)
    pitch = np.geomspace(16000, 40, 480)
    image = 10 * np.log10(power[columns][:, np.clip((pitch / (ears.RATE / 2) * 512).round().astype(int), 0, 512)].T + 1e-9)
    image = np.clip((image - image.max() + 75) / 75, 0, 1) ** 1.4
    rgb = (np.stack([np.clip(image * 1.7, 0, 1), np.clip(image * 1.7 - .55, 0, 1), np.clip(.25 + image * .5 - (image > .6) * (image - .6) * 1.5, 0, 1)], 2) * 255).astype("u1")
    loud = np.array([np.sqrt(np.mean(part ** 2)) if len(part) else 0 for part in np.array_split(x, wide)])
    strip = np.full((120, wide, 3), 24, "u1")
    for i, high in enumerate((loud / (loud.max() + 1e-9) * 112).astype(int)):
        strip[118 - high:118, i] = (101, 245, 190)
    for hertz in (100, 1000, 10000):
        rgb[abs(pitch - hertz).argmin()] = 150
    whole = np.concatenate([strip, rgb])
    for second in range(1, int(seconds) + 1 if seconds < 40 else 0):
        whole[:, min(wide - 1, int(second / seconds * wide))] = 110
    lines = b"".join(b"\0" + row.tobytes() for row in whole)
    part = lambda kind, data: struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))
    out.write_bytes(b"\x89PNG\r\n\x1a\n" + part(b"IHDR", struct.pack(">IIBBBBB", wide, len(whole), 8, 2, 0, 0, 0)) + part(b"IDAT", zlib.compress(lines, 9)) + part(b"IEND", b""))
    return [round(float(np.sqrt(np.mean(piece ** 2))), 3) for piece in np.array_split(x, 24) if len(piece)]


def read(text):
    start, end = text.find('{"sounds"'), text.rfind("}")
    if start < 0:
        start = text.find("{")
    return json.loads(text[start:end + 1])["sounds"]


def codex(folder, ask, pictures):
    left = subprocess.run([sys.executable, str(HERE.parent / "codex_usage.py"), "left"], capture_output=True, text=True).stdout.strip()
    if not left.isdigit() or int(left) < 3:
        raise RuntimeError(f"Codex has {left or 'an unknown amount'}% left")
    (folder / "form.json").write_text(json.dumps(SCHEMA), encoding="utf-8")
    off = [word for name in ("Roblox_Studio", "blender", "penui", "forge-mcp", "node_repl") for word in ("-c", f"mcp_servers.{name}.enabled=false")]
    off += [word for name in ("apps", "plugins", "browser_use", "browser_use_external", "computer_use") for word in ("--disable", name)]
    done = subprocess.run([shutil.which("codex") or "codex", "exec", "-s", "read-only", "--ephemeral", "--skip-git-repo-check", *off, "-c", 'model_reasoning_effort="medium"', "-c", 'service_tier="default"',
                           "--output-schema", "form.json", "-o", "reply.txt", *[word for at in pictures for word in ("-i", at.name)], "-"],
                          cwd=folder, input=ask, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=420)
    if not (folder / "reply.txt").exists():
        raise RuntimeError(done.stderr[-500:])
    return read((folder / "reply.txt").read_text(encoding="utf-8"))


def antigravity(folder, ask, pictures):
    sys.path.insert(0, str(HERE.parent / "art"))
    import draw
    (folder / "ask.txt").write_text(ask, encoding="utf-8")
    status, text = draw.answer(draw.agy(folder, "Read ask.txt in this folder, listen to the sound files it names and answer with the JSON it asks for.", 300))
    if '"recognise"' not in text:
        raise RuntimeError(f"{status}: {text[:300]}")
    return read(text)


def judge(names, first="codex"):
    import sounds
    rows = sounds.book()
    for name in names:
        if name not in rows or not sounds.find(name):
            sys.exit(f"{name} is not in the book or has no file. sounds.py add")
    with tempfile.TemporaryDirectory(prefix="judge_", ignore_cleanup_errors=True) as place:
        folder = pathlib.Path(place)
        (folder / "todo.json").write_text(json.dumps([[str(sounds.find(n)), rows[n]["words"]] for n in names]), encoding="utf-8")
        done = subprocess.run([str(ears.PYTHON), str(pathlib.Path(__file__).resolve()), "--measure", str(folder)], capture_output=True, text=True, encoding="utf-8")
        if done.returncode:
            sys.exit(done.stderr[-900:])
        facts, pictures, told = json.loads(done.stdout), [], []
        for i, (name, fact) in enumerate(zip(names, facts), 1):
            shutil.copyfile(sounds.find(name), folder / f"{i}.mp3")
            pictures.append(folder / f"{i}.png")
            told.append(f"Sound {i}, file {i}.mp3\nname: {name}\nkind: {rows[name]['kind']}\nbrief: {rows[name].get('brief') or rows[name]['words']}\nmeasured: {json.dumps(fact)}")
        for who in (first, "antigravity" if first == "codex" else "codex"):
            how = "\n".join(SEEN.format(n=i) if i == 1 else f"Picture {i} belongs to sound {i}." for i in range(1, len(names) + 1)) if who == "codex" else "Listen to each file."
            try:
                got = {codex: "Codex", antigravity: "Antigravity"}[globals()[who]], globals()[who](folder, ASK.format(how=how, rows="\n\n".join(told)), pictures)
                break
            except (RuntimeError, ValueError, KeyError, subprocess.TimeoutExpired) as problem:
                print(f"{who} did not answer: {problem}")
        else:
            sys.exit("Nobody could rate it now. Try again after the reset (codex_usage.py), or listen yourself with sounds.py ear.")
    rows = sounds.book()
    told = []
    for name, one in zip(names, got[1]):
        given = {m: float(one[m]) for m in MARKS}
        rows[name]["judge"] = {"by": got[0], "on": str(datetime.date.today()), "stamp": sounds.print_of(sounds.find(name)), "listened": bool(one["listened"]) and got[0] != "Codex", "mark": sounds.score(given),
                               "marks": given, **{k: one[k] for k in ("good", "improve", "redo")}}
        told.append(f"\n{name}: {rows[name]['judge']['mark']} from {got[0]}{'' if rows[name]['judge']['listened'] else ', from the picture and the measurements'}  {given}\n  good     {one['good']}\n  improve  {one['improve']}" + (f"\n  redo     {one['redo']}" if one["redo"] else ""))
    sounds.save(rows)
    print("\n".join(told) + "\n")
    sounds.check(names)


if __name__ == "__main__":
    if sys.argv[1:2] == ["--measure"]:
        sys.stdout.reconfigure(encoding="utf-8")
        folder, listener, out = pathlib.Path(sys.argv[2]), ears.Ears(), []
        for i, (at, words) in enumerate(json.loads((folder / "todo.json").read_text(encoding="utf-8")), 1):
            fact = listener.judge(at, words)
            fact.pop("file")
            out.append({**fact, "loudness in 24 steps": picture(listener, at, folder / f"{i}.png")})
        print(json.dumps(out))
        sys.exit()
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("names", nargs="+")
    ap.add_argument("--by", choices=("codex", "antigravity"), default="codex")
    args = ap.parse_args()
    sys.stdout.reconfigure(encoding="utf-8")
    if len(args.names) > 8:
        sys.exit("At most 8 at once.")
    judge(args.names, args.by)

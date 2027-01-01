"""Packs all sounds of the game into a few long files, because Roblox counts how many files are uploaded in a month.

    <ears python> scripts/publish/sounds.py pack      writes new packs to assets/.local/Upload and says what to send up
    <ears python> scripts/publish/sounds.py done Pack1 1234567890    enters the number of an uploaded pack

<ears python> is assets/.local/Tools/ears/venv/Scripts/python.exe. The book is assets/published_sounds.json. A sound that has not changed
stays where it is, so new sounds make new packs and nothing is sent twice. Afterwards run book.py, and give our experience the right to
use the new pack (docs/TESTER_RELEASE.md, step 1). Without it the pack plays in Studio and is silent in the live game."""
import hashlib
import json
import pathlib
import re
import sys

import miniaudio
import numpy as np
import soundfile

ROOT = pathlib.Path(__file__).resolve().parents[2]
LOCAL, OUT, BOOK = ROOT / "assets/.local", ROOT / "assets/.local/Upload", ROOT / "assets/published_sounds.json"
SOURCES = {"Creatures/audio": "", "CapsuleRun/Film/audio": "", "Music": "", "BossDesk/audio": "doubleg_bossdesk/"}
RATE, LONGEST, GAP, SEAM = 44100, 395, 0.35, 0.12                    # Roblox takes 7 minutes and 20 MB
# These go round and round. The last moment is repeated before the start and the first one after the end, so the seam stays clean
# even when the player is a few milliseconds off.
LOOPS = re.compile(r"^(Room.*|.*Loop|.*Hum|ShopHeartbeat|Waterfall|RoverMotor|TractorMotor|ProblemMusic|BrainrotSong)$")
ONCE = re.compile(r"^(Win|Lose|Film.*)$")


def book():
    return json.loads(BOOK.read_text(encoding="utf-8")) if BOOK.exists() else {"packs": {}, "sounds": {}}


def save(b):
    BOOK.write_text(json.dumps(b, indent=1, sort_keys=True) + "\n", encoding="utf-8")


def files():
    sys.path.insert(0, str(ROOT / "scripts/quality"))
    import sounds
    for where, prefix in SOURCES.items():
        found = sorted((LOCAL / where).glob("*.mp3"))
        bad = sounds.refused(found) if not prefix else {}
        for f in found:
            yield prefix + f.stem, f, where, f.stem in bad


def pack():
    b, todo = book(), []
    now = {}
    for name, f, where, bad in files():
        if bad:                                                      # never sent up, but an older version that is online stays instead of silence
            if name in b["sounds"]:
                now[name] = b["sounds"][name]["sha"]
            continue
        s = hashlib.sha1(f.read_bytes()).hexdigest()[:16]
        now[name] = s
        if b["sounds"].get(name, {}).get("sha") != s:
            wave = miniaudio.decode(f.read_bytes(), nchannels=2, sample_rate=RATE, output_format=miniaudio.SampleFormat.FLOAT32)
            loop = bool(LOOPS.match(f.stem)) or (where == "Music" and not ONCE.match(f.stem)) or name == "doubleg_bossdesk/Music"
            todo.append((where == "Music", name, s, np.array(wave.samples, dtype=np.float32).reshape(-1, 2), loop))
    b["sounds"] = {n: v for n, v in b["sounds"].items() if n in now}
    if not todo:
        save(b)
        return print("Nothing new.")
    OUT.mkdir(parents=True, exist_ok=True)
    todo.sort(key=lambda t: (t[0], t[1].count("/"), t[1]))
    number = 1 + max([int(p[4:]) for p in b["packs"]] or [0])
    gap, seam = np.zeros((int(GAP * RATE), 2), np.float32), int(SEAM * RATE)
    parts, at = [gap], len(gap)

    def close():
        nonlocal parts, at, number
        wave = np.concatenate(parts)
        path = OUT / f"Pack{number}.ogg"
        with soundfile.SoundFile(path, "w", RATE, 2, format="OGG", subtype="VORBIS", compression_level=0.35) as f:
            for i in range(0, len(wave), RATE):                       # the encoder falls over long blocks
                f.write(wave[i:i + RATE])
        b["packs"][f"Pack{number}"] = b["packs"].get(f"Pack{number}", 0)
        print(path, round(len(wave) / RATE, 1), "s", round(path.stat().st_size / 1e6, 1), "MB", "peak", round(float(np.abs(wave).max()), 2))
        parts, at, number = [gap], len(gap), number + 1

    for _, name, s, wave, loop in todo:
        if (at + len(wave)) / RATE > LONGEST:
            close()
        pads = (wave[-seam:], wave[:seam]) if loop and len(wave) > seam * 2 else (gap[:0], gap[:0])
        start = at + len(pads[0])
        b["sounds"][name] = {"sha": s, "pack": f"Pack{number}", "from": round(start / RATE, 4), "to": round((start + len(wave)) / RATE, 4), **({"loop": True} if loop else {})}
        parts += [pads[0], wave, pads[1], gap]
        at = start + len(wave) + len(pads[1]) + len(gap)
    close()
    save(b)
    print(len(todo), "sounds packed. Upload every pack whose number is still 0:", [p for p, i in b["packs"].items() if not i])


def done(name, number):
    b = book()
    b["packs"][name] = int(number)
    save(b)


if __name__ == "__main__":
    {"pack": pack, "done": done}[sys.argv[1]](*sys.argv[2:]) if len(sys.argv) > 1 else print(__doc__)

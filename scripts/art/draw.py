"""Draws a picture with Nano Banana 3 on Thac's Google plan, the first choice for all concept art. The order of the drawing AIs is in docs/MAP_WORKFLOW.md.

    python scripts/art/draw.py --check                                          is everything set up? Draws nothing
    python scripts/art/draw.py assets/previews/Concept_Farm_A.jpg "a farm at dusk ..." --ref assets/previews/Lobby_Concept_v4A.png
    python scripts/art/draw.py assets/previews/Concept_Farm_B.jpg notes.txt --ref assets/previews/Concept_Farm_A.jpg --shape 16:9

It asks Google's Antigravity program (agy), which is signed in with Thac's account, so a picture uses the plan and is not paid for one by one.
Never use an API key, buy credits or switch on overages for this. When Google's servers are full it waits and asks again, because then nothing was drawn."""
import argparse
import hashlib
import json
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile
import time

AGY = pathlib.Path(os.environ.get("LOCALAPPDATA", "")) / "agy/bin/agy.exe"
BRAIN = pathlib.Path.home() / ".gemini/antigravity-cli/brain"
PRIVATE = {"Capsule_Docked.jpg"}                      # shows a player's name, so it never leaves this computer
KINDS = {".png", ".jpg", ".jpeg", ".webp"}
SETUP = "Draw with gpt-image-2.6-sunburst on ElevenLabs instead, or with Codex when that fails."
ASK = """Use your image generation tool exactly once to make ONE picture. Shape {shape}, the largest size you can choose.
{refs}Do not run commands, do not write code, do not draw it any other way and do not try again if it fails. If it fails, answer with the exact error.
Name the picture drawing.

What to draw:

{words}
"""


def agy(folder, words, seconds, *more):
    """One question to Antigravity. Returns everything it said."""
    if not AGY.exists():
        raise SystemExit(f"Antigravity is not installed: {AGY}\n{SETUP}")
    try:
        done = subprocess.run([str(AGY), "-p", words, "--output-format", "stream-json", *more], cwd=folder, stdin=subprocess.DEVNULL,
                              capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=seconds)
    except subprocess.TimeoutExpired as e:
        said = e.stdout or ""
        return (said.decode("utf-8", "replace") if isinstance(said, bytes) else said) + "\nNO ANSWER IN TIME"
    return done.stdout + done.stderr


def answer(said):
    for line in reversed(said.splitlines()):
        if '"event":"result"' in line:
            result = json.loads(line)["result"]
            return result.get("status"), (result.get("response") or result.get("error") or "").strip()
    return "NONE", said.strip()[-600:]


def pictures(folders, since, known):
    """New pictures, biggest first. The program keeps copies of what it was shown, so those do not count."""
    found = []
    for folder in folders:
        for at in folder.rglob("*"):
            if at.suffix.lower() in KINDS and at.stat().st_mtime >= since and hashlib.md5(at.read_bytes()).hexdigest() not in known:
                found.append(at)
    return sorted(found, key=lambda at: at.stat().st_size, reverse=True)


def save(at, out):
    """Google sends a JPG. It is kept as it is, unless a PNG was asked for."""
    if at.suffix.lower() == out.suffix.lower():
        shutil.copy(at, out)
    import cv2
    import numpy
    picture = cv2.imdecode(numpy.frombuffer(at.read_bytes(), "u1"), cv2.IMREAD_UNCHANGED)
    if not out.exists():
        out.write_bytes(cv2.imencode(out.suffix, picture)[1].tobytes())
    return picture.shape[1::-1]


def draw(out, words, refs, shape, tries, wait):
    if out.exists():
        raise SystemExit(f"{out} is already there. Every try gets its own name.")
    if out.suffix.lower() not in (".jpg", ".png"):
        raise SystemExit("Save it as .jpg, which is what Google sends, or as .png")
    for ref in refs:
        if ref.name in PRIVATE:
            raise SystemExit(f"{ref.name} shows a player's name and must not be sent")
    with tempfile.TemporaryDirectory(prefix="draw_", ignore_cleanup_errors=True) as name:
        folder, names = pathlib.Path(name), []
        for i, ref in enumerate(refs):
            names.append(f"reference{i + 1}{ref.suffix.lower()}")
            shutil.copy(ref, folder / names[-1])
        known = {hashlib.md5(ref.read_bytes()).hexdigest() for ref in refs}
        given = f"Give the tool these pictures from this folder as references: {', '.join(names)}.\n" if names else ""
        (folder / "ask.txt").write_text(ASK.format(shape=shape, refs=given, words=words), encoding="utf-8")
        for turn in range(1, tries + 1):
            since = time.time() - 1
            said = agy(folder, "Read ask.txt in this folder and do exactly what it says.", 300, "--mode", "accept-edits", "--model", "gemini-helium-low")
            chats = [BRAIN / one for one in set(re.findall(r'conversation_id\\?":\s*\\?"([0-9a-f-]{36})', said, re.I)) if (BRAIN / one).is_dir()]
            chats += [at for at in BRAIN.iterdir() if at.is_dir() and at.stat().st_mtime >= since] if BRAIN.is_dir() else []
            new = [at for at in pictures([folder, *set(chats)], since, known) if ".tempmediaStorage" not in at.parts]
            status, text = answer(said)
            if new:
                out.parent.mkdir(parents=True, exist_ok=True)
                size = save(new[0], out)
                print(f"{out}, {size[0]} x {size[1]}. Look at it, then rate it: python scripts/quality/gate.py art {out.name} kind=... by=\"Nano Banana 3\"")
                return
            full = re.search(r"no capacity|503|overloaded|unavailable", text, re.I)
            print(f"Try {turn} of {tries}: {'Google has no free capacity' if full else text[:500]}", flush=True)
            if not full:
                break
            if turn < tries:
                time.sleep(wait)
    raise SystemExit(f"No picture. {SETUP}")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("out", nargs="?", type=pathlib.Path)
    ap.add_argument("words", nargs="?", help="what to draw, or a text file with it")
    ap.add_argument("--ref", action="append", default=[], type=pathlib.Path, help="a picture to follow, up to 14")
    ap.add_argument("--shape", default="16:9")
    ap.add_argument("--tries", type=int, default=4, help="how often to ask while Google's servers are full")
    ap.add_argument("--wait", type=int, default=45, help="seconds between two tries")
    ap.add_argument("--check", action="store_true")
    a = ap.parse_args()
    if a.check:
        status, text = answer(agy(tempfile.gettempdir(), "Answer with the word ready and nothing else.", 60, "--model", "gemini-helium-low"))
        print("Ready." if "ready" in text.lower() else f"Not ready ({status}): {text[:400]}\nIf it asks to sign in, Thac types agy in a new terminal once. {SETUP}")
        sys.exit("ready" not in text.lower())
    elif not (a.out and a.words):
        ap.error("say where to save it and what to draw")
    else:
        said = pathlib.Path(a.words).read_text(encoding="utf-8-sig") if a.words.endswith(".txt") else a.words
        draw(a.out, said, a.ref, a.shape, a.tries, a.wait)

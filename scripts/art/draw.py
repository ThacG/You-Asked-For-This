"""Draws a picture with Nano Banana 3 on Thac's Google account, the first choice for all concept art. The order of the drawing AIs is in docs/MAP_WORKFLOW.md.

    python scripts/art/draw.py --check                                          is everything set up? Costs nothing
    python scripts/art/draw.py assets/previews/Concept_Farm_A.png "a farm at dusk ..." --ref assets/previews/Lobby_Concept_v4A.png
    python scripts/art/draw.py assets/previews/Concept_Farm_B.png notes.txt --ref assets/previews/Concept_Farm_A.png --shape 16:9 --size 2K

The key is the Windows user variable GEMINI_API_KEY. It is never printed or saved. Every drawing costs money, so nothing is tried twice by itself."""
import argparse
import base64
import json
import mimetypes
import os
import pathlib
import sys
import urllib.error
import urllib.request

MODEL, HOST = "gemini-nano-banana-3", "https://generativelanguage.googleapis.com/v1beta"
PRICE = {"1K": .034, "2K": .05, "4K": .113}          # dollars for each picture, from Google's price list in December 2026
PRIVATE = {"Capsule_Docked.jpg"}                      # shows a player's name, so it never leaves this computer
SETUP = """There is no GEMINI_API_KEY yet. Draw with gpt-image-2.6-sunburst on ElevenLabs instead, or with Codex when that fails.
Thac can set it up once: make a key at https://aistudio.google.com/apikey, switch on billing there, and save the key
in Windows under "Edit environment variables for your account" as GEMINI_API_KEY. Never put it into a chat or a file."""


def key():
    value = os.environ.get("GEMINI_API_KEY")
    if not value and sys.platform == "win32":        # new variables only reach programs that start later, so look at the source
        import winreg
        try:
            with winreg.OpenKey(winreg.HKEY_CURRENT_USER, "Environment") as at:
                value = winreg.QueryValueEx(at, "GEMINI_API_KEY")[0]
        except OSError:
            pass
    if not value:
        raise SystemExit(SETUP)
    return value.strip()


def ask(path, body=None):
    head = {"x-goog-api-key": key(), "Content-Type": "application/json", "Api-Revision": "2026-05-20"}
    try:
        with urllib.request.urlopen(urllib.request.Request(f"{HOST}/{path}", body and json.dumps(body).encode(), head), timeout=300) as r:
            return json.load(r)
    except urllib.error.HTTPError as e:
        try:
            why = json.loads(e.read())["error"]["message"]
        except (ValueError, KeyError, TypeError):
            why = e.reason
        raise SystemExit(f"Google said no ({e.code}): {why}\nNothing was saved. Use the next drawing AI if this does not go away.")
    except OSError as e:
        raise SystemExit(f"No answer from Google: {e}. Look at the usage in AI Studio before trying again, it may have been charged.")


def draw(out, words, refs, shape, size):
    if out.exists():
        raise SystemExit(f"{out} is already there. Every try gets its own name.")
    if out.suffix.lower() != ".png":
        raise SystemExit("Save it as .png")
    parts = [{"type": "text", "text": words}]
    for ref in refs:
        if ref.name in PRIVATE:
            raise SystemExit(f"{ref.name} shows a player's name and must not be sent")
        parts.append({"type": "image", "data": base64.b64encode(ref.read_bytes()).decode(), "mime_type": mimetypes.guess_type(ref.name)[0] or "image/png"})
    answer = ask("interactions", {"model": MODEL, "input": parts,
                                  "response_format": {"type": "image", "mime_type": "image/png", "aspect_ratio": shape, "image_size": size}})
    pictures = [c for step in answer.get("steps", []) if step.get("type") == "model_output" for c in step.get("content", []) if c.get("type") == "image"]
    if not pictures:
        said = " ".join(c.get("text", "") for step in answer.get("steps", []) for c in step.get("content") or [])
        raise SystemExit(f"No picture came back. {said[:400]}")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_bytes(base64.b64decode(pictures[-1]["data"]))
    print(f"{out}, about ${PRICE[size]:.3f}. Now rate it: python scripts/quality/gate.py art {out.name} kind=...")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("out", nargs="?", type=pathlib.Path)
    ap.add_argument("words", nargs="?", help="what to draw, or a text file with it")
    ap.add_argument("--ref", action="append", default=[], type=pathlib.Path, help="a picture to follow, up to 14")
    ap.add_argument("--shape", default="16:9")
    ap.add_argument("--size", default="2K", choices=PRICE)
    ap.add_argument("--check", action="store_true")
    a = ap.parse_args()
    if a.check:
        print("Ready:", ask(f"models/{MODEL}").get("displayName", MODEL))
    elif not (a.out and a.words):
        ap.error("say where to save it and what to draw")
    else:
        text = pathlib.Path(a.words).read_text(encoding="utf-8") if a.words.endswith(".txt") else a.words
        draw(a.out, text, a.ref, a.shape, a.size)

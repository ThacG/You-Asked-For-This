"""Nothing in the game may be silent (Thac, 1 January 2027). Lists every sound the code asks for that is in no pack, and every finished sound
that no code ever names.

    python scripts/publish/silent.py"""
import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
packed = json.loads((ROOT/"assets/published_sounds.json").read_text(encoding="utf-8"))["sounds"]
rows = json.loads((ROOT/"assets/quality/Sounds.json").read_text(encoding="utf-8"))
have = {n.split("/")[-1] for n in packed}
CALLS = re.compile(r'(?:Sfx\.(?:play|at|make|loop|hear)|Click\.Say|Art\.hear|\bsay|\bsound|act\.sound|\bplay|\bhear)\(([^\n]*)')
WORD = re.compile(r'"([A-Z][A-Za-z]+\d?)"')
code = {f: f.read_text(encoding="utf-8") for f in sorted((ROOT/"src").rglob("*.luau")) if f.name != "Published.luau"}
asked = {}
for f, text in code.items():
    for call in CALLS.findall(text):
        for name in WORD.findall(call):
            asked.setdefault(name, f.name)
    for name in re.findall(r'"Sfx", (?:if [^\n]*? then )?"([A-Z]\w+)"', text):
        asked.setdefault(name, f.name)
quiet = {n: f for n, f in asked.items() if n in rows and n not in have}
everything = "\n".join(code.values())
families = {re.sub(r"\d+$", "", n) for n in rows}
never = [n for n in rows if f'"{n}"' not in everything and f"{re.sub(chr(92)+'d+$', '', n)}" not in everything]
print("SILENT, in no pack:", ", ".join(f"{n} ({f})" for n, f in sorted(quiet.items())) or "none")
print("No pack for a sound in the book:", ", ".join(n for n in sorted(rows) if n not in have) or "none")
print("Finished and never named in code:", ", ".join(never) or "none")
sys.exit(1 if quiet else 0)

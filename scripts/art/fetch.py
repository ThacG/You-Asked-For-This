"""Saves pictures that ElevenLabs drew in this Claude session: python scripts/art/fetch.py FOLDER SESSIONID=Name ...
Poll creative_get_flow_run_status first. The links are read from the newest session log, so they need not be copied by hand."""
import pathlib
import re
import sys
import time
import urllib.request

home = pathlib.Path.home() / ".claude/projects/c--Users-thacg-Documents-Roblox-Studio-You-Asked-For-This"
logs = [f for f in home.rglob("*") if f.is_file() and f.suffix in (".jsonl", ".txt") and time.time() - f.stat().st_mtime < 7200]
out = pathlib.Path(sys.argv[1])
out.mkdir(parents=True, exist_ok=True)
wanted = dict(pair.split("=") for pair in sys.argv[2:])
for log in logs:
    with open(log, "rb") as h:
        h.seek(-min(8_000_000, h.seek(0, 2)), 2)
        text = h.read().decode("utf-8", "replace")
    for sid, name in list(wanted.items()):
        found = re.findall(r'https://elevenlabsusercontent\.com/database/workspace/\w+/content_generation/' + sid + r'/\w+/content\.(?:png|jpg|webp)\?[^"\\ ]+', text)
        if found:
            ask = urllib.request.Request(found[-1], headers={"User-Agent": "Mozilla/5.0"})
            (out / f"{name}.png").write_bytes(urllib.request.urlopen(ask, timeout=60).read())
            print(name, (out / f"{name}.png").stat().st_size)
            del wanted[sid]
print("missing:", *wanted.values()) if wanted else None

"""Saves ElevenLabs results as sound files. Usage: python fetch_sounds.py <out folder> <status.txt>... -- <name>...
The status files are saved answers of creative_get_flow_run_status, the names go in the same order as the sessions."""
import json
import pathlib
import sys
import urllib.request

cut = sys.argv.index("--")
out, names, links = pathlib.Path(sys.argv[1]), sys.argv[cut + 1:], []
for f in sys.argv[2:cut]:
    text = pathlib.Path(f).read_text(encoding="utf-8")
    data = json.JSONDecoder().raw_decode(text[text.index("{"):])[0]
    assert data.get("all_completed", True), f"{f} is not finished"
    links += [g["download_url"] for g in data["generation_links"]]
assert len(links) == len(names), f"{len(links)} sounds, {len(names)} names"
for name, link in zip(names, links):
    data = urllib.request.urlopen(link, timeout=60).read()
    assert not (out / f"{name}.mp3").exists(), f"{name} is already there"
    (out / f"{name}.mp3").write_bytes(data)
    print(name, len(data), link.split("v3_")[1].split("_2026")[0].replace("%20", " "))

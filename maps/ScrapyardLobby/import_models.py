"""Import every exported model into a Draft asset folder, with coloured copies of the plain modules.

Usage: python import_models.py <draft install> <models folder> <draft assets folder>
"""
import concurrent.futures as cf, json, pathlib, struct, subprocess, sys

draft, src, dst = map(pathlib.Path, sys.argv[1:4]); tmp = dst / "tinted"; tmp.mkdir(parents=True, exist_ok=True)
TINTS = json.loads(pathlib.Path(__file__).with_name("tints.json").read_text()); names = json.loads(pathlib.Path(__file__).with_name("models.json").read_text())
def lin(h): return [((c / 12.92) if c <= .04045 else ((c + .055) / 1.055) ** 2.4) for c in (int(h[i:i+2], 16) / 255 for i in (1, 3, 5))] + [1]
def tinted(name, base, colour):
    b = (src / f"{base}.glb").read_bytes(); n = struct.unpack("<I", b[12:16])[0]; j = json.loads(b[20:20+n]); rest = b[20+n:]
    for m in j["materials"]:
        if m["name"] not in ("mintE", "black"): m.setdefault("pbrMetallicRoughness", {})["baseColorFactor"] = lin(colour)
    t = json.dumps(j).encode(); t += b" " * (-len(t) % 4); out = tmp / f"{name}.glb"; out.write_bytes(b"glTF" + struct.pack("<II", 2, 20 + len(t) + len(rest)) + struct.pack("<I", len(t)) + b"JSON" + t + rest); return out
jobs = [(n, src / f"{n}.glb") for n in names] + [(n, tinted(n, b, c)) for n, (b, c) in TINTS.items()]
def run(j): r = subprocess.run([str(draft / ".venv/Scripts/python.exe"), "-m", "mapstudio", "import", str(j[1]), "--name", j[0], "--scale", "1", "--assets", str(dst)], cwd=draft, capture_output=True, text=True); return j[0], r.returncode, (r.stdout + r.stderr).strip().splitlines()[:1]
bad = [r for r in map(run, jobs) if r[1]]
print(len(jobs) - len(bad), "imported", bad)

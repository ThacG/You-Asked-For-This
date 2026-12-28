"""Build the private lab place with the map, model and effect installers packed in ServerStorage.LabBuild.

Order: build_plan.py, draft export, studio_assets.py, flare preview and install --preview, then this file.
Open the result, then run assets, map, light and effect in that order in Edit mode (see README.md).
Usage: python build_lab.py [output.rbxlx]
"""
import json, pathlib, shutil, subprocess, sys

HERE = pathlib.Path(__file__).parent; ROOT = HERE.parents[1]; LOCAL = ROOT / "assets/.local/Scrapyard"; pack = LOCAL / "build"; pack.mkdir(parents=True, exist_ok=True)
for name, src in dict(assets=HERE / "out/assets.luau", map=HERE / "out/draft.import.luau", light=HERE / "out/light.luau", effect=ROOT / "vfx/PodLaunch/build/flare-preview.luau").items(): shutil.copyfile(src, pack / f"{name}.luau")
project = json.loads((ROOT / "lobby.project.json").read_text()); project["tree"]["ServerStorage"] = {"LabBuild": {"$path": "assets/.local/Scrapyard/build"}}
f = ROOT / "lab.project.json"; f.write_text(json.dumps(project))
out = sys.argv[1] if len(sys.argv) > 1 else str(LOCAL / "Scrapyard_Lab.rbxlx")
try: subprocess.run(["rojo", "build", str(f), "-o", out], check=True)
finally: f.unlink()

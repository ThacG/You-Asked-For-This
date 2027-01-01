"""Puts the pictures four.png and faces.png of go.py look under the concept: assets/previews/Boss_Compare.jpg.
Usage: uv run --with pillow python scripts/blender/boss/compare.py"""
import pathlib

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parents[3]
shots, out = ROOT/"assets/.local/CapsuleRun/Boss/shots", ROOT/"assets/previews"
pics = [Image.open(p).convert("RGB") for p in (out/"Concept_Boss_A.png", shots/"four.png", shots/"faces.png")]
pics = [p.resize((1400, round(p.height*1400/p.width))) for p in pics]
im, y = Image.new("RGB", (1400, sum(p.height for p in pics))), 0
for p in pics:
    im.paste(p, (0, y))
    y += p.height
im.save(out/"Boss_Compare.jpg", quality=88)

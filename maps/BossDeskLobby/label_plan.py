"""Add names to Draft's overhead still. Usage: python label_plan.py <plan still> <output.png>. Needs Pillow."""
import math
import sys

from PIL import Image, ImageDraw, ImageFont

from build_plan import CAPSULES, MUG, PLACES, PLAZA_Y, SPAWN, pad_radius, polar

im = Image.open(sys.argv[1]).convert("RGB")
W, H = im.size
f = H / 2 / math.tan(math.radians(18))      # matches the "plan" camera: 420 up, 36 degree view
d = ImageDraw.Draw(im)
font = ImageFont.truetype("arialbd.ttf", max(14, H // 42))
labels = [("SPAWN", SPAWN, PLAZA_Y), ("MUG", MUG, 40), ("BONSAI PARK", PLACES["Bonsai"][0], 30), ("MONITOR\nleaderboard", PLACES["Monitor"][0], 14),
          ("PENCIL CUP\nshop", PLACES["PencilCup"][0], 24), ("DRAWER\nworkshop", PLACES["Drawer"][0], 4), ("KEYBOARD\nSTEPS", (-102, -15), 5), ("STICKY NOTES", (104, -20), 3)]
labels += [(f"{k} {n.upper()}", polar(103, deg), 5) for k, (n, deg, _) in enumerate(CAPSULES, 1)]
labels += [("PAD", polar(pad_radius(s), deg), 0) for _, deg, s in CAPSULES]
for text, (x, z), y in labels:
    k = f / (420 - y)
    d.multiline_text((W / 2 + x * k, H / 2 + (z + 6) * k), text, font=font, fill="white", anchor="mm", align="center", stroke_width=3, stroke_fill="#15111C")
im.save(sys.argv[2])

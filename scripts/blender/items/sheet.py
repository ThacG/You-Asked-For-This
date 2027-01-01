"""boss_desk/sheet.py with the glow colours it does not know yet and glass as thin as in the game."""
import os
import sys

f = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../boss_desk/sheet.py")
code = open(f, encoding="utf-8").read()
code = code.replace('"cyan": (.2, .75, 1)}', '"cyan": (.2, .75, 1), "pink": (1, .16, .5), "violet": (.45, .3, 1), "blue": (.12, .4, 1)}')
code = code.replace('elif slot == "Glass":', 'elif slot == "Ice":\n        b.inputs["Base Color"].default_value, b.inputs["Alpha"].default_value, b.inputs["Roughness"].default_value = (.35, .63, .79, 1), .55, .3\n        m.surface_render_method = "BLENDED"\n    elif slot == "Glass":')
# the ground lies behind each model, or it would hide the row below
code = code.replace("(tip @ [0, 0, max(ground, 0)*scale])", "(tip @ [0, (hi-lo)[0]*scale*.42, max(ground, 0)*scale])")
assert "scale*.42" in code
exec(compile(code, f, "exec"))

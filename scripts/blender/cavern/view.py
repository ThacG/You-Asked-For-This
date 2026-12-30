"""The shared sheet of scripts/blender/boss_desk, with violet light added to what it knows."""
import pathlib

f = pathlib.Path(__file__).resolve().parents[1]/"boss_desk/sheet.py"
exec(compile(f.read_text(encoding="utf-8").replace('GLOW = {', 'GLOW = {"violet": (.62, .3, 1), ', 1).replace('floor.visible_shadow = True, False', 'floor.hide_render = True, True'), str(f), "exec"))

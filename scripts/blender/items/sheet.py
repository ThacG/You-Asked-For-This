"""boss_desk/sheet.py with the glow colours it does not know yet and glass as thin as in the game."""
import os
import sys

f = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../boss_desk/sheet.py")
code = open(f, encoding="utf-8").read()
code = code.replace('"cyan": (.2, .75, 1)}', '"cyan": (.2, .75, 1), "pink": (1, .16, .5), "violet": (.45, .3, 1), "blue": (.12, .4, 1)}')
exec(compile(code, f, "exec"))

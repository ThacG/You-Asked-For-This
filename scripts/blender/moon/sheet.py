"""Writes sheet.json: which piece of which picture every model of the moon is built after, its class and its triangle limit."""
import json
from pathlib import Path
from solids import made

HERE = Path(__file__).parent
SHEET = 'Concept_Moon_Models1.png'
rows = """
FreightRocket hero 100 10 350 345 28
BaseDome normal 450 80 810 312 22
GlassTunnel normal 858 118 1225 322 40
AirLock normal 1290 65 1570 330 28
MoonRover normal 1650 45 2000 348 -38
Wheels normal 1650 45 2000 348 -38
RoverWheel normal 1650 45 2000 348 -38
SolarPanel small 90 390 385 625 -25
RadarDish normal 510 340 750 632 30
Dish normal 510 340 750 632 30
CraterRim small 812 422 1232 605 25
MoonRockA small 1258 400 1608 610 25
MoonRockB small 1730 518 1945 600 25
CrystalCluster small 75 650 355 890 20
MoonDrill normal 485 645 755 895 25
BlankFlag small 935 640 1130 898 10
OxygenTank small 1295 668 1565 896 15
LandingLamp small 1748 665 1905 896 20
StrapCrate small 78 955 355 1140 35
LunarLander normal 468 895 782 1146 28
Telescope small 905 895 1160 1145 -40
WalkPlate small 1278 968 1600 1135 35
ShyAlien normal 1760 920 1905 1135 -15
"""
LIMIT = {'Wheels': 5000, 'RoverWheel': 1400, 'Dish': 4000}      # parts of their own
HANGS = ('Wheels', 'RoverWheel', 'Dish', 'MoonRover')     # parts of their own, and the body of the rover that stands on its wheels
MORE = {'FreightRocket': {'over': 4.6}, 'BaseDome': {'over': 1.1}, 'BlankFlag': {'over': .65}, 'CraterRim': {'over': .8}}     # porch, foot, pebbles; the ramp lies flat on the ground in front of the hold
models = {}
for line in rows.strip().splitlines():
    n, kind, *px, turn = line.split()
    models[n] = {'class': kind, 'most': LIMIT.get(n) or made[n]['limit'], 'px': [int(v) for v in px], 'turn': int(turn), **({'hangs': True} if n in HANGS else {}), **MORE.get(n, {})}
(HERE / 'sheet.json').write_text(json.dumps({'picture': SHEET, 'pixels': {SHEET: [2048, 1152]}, 'models': models}, indent=1) + '\n', encoding='utf-8')

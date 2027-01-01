"""Writes sheet.json: which piece of which picture every model of the sea floor is built after, its class and its triangle limit."""
import json
from pathlib import Path
from solids import made

HERE = Path(__file__).parent
SHEET = 'Concept_Underwater_Models1.png'
rows = """
SunkenShip hero 55 10 425 325 50
ShipStern normal 465 12 820 325 40
SeaDome normal 880 15 1330 322 22
DivingBell normal 1390 0 1590 318 0
KelpBlock small 1700 5 1995 320 15
CoralFan small 30 340 330 588 10
CoralTubes small 395 358 680 588 10
CoralArch normal 730 340 1175 590 20
GiantClam normal 1210 355 1535 588 155
Lid normal 1210 355 1535 588 155
TempleGate normal 1585 325 2030 603 15
TempleColumn small 90 598 240 850 20
BubbleVent small 355 665 670 858 15
WhaleBones normal 730 605 1185 858 35
Anchor small 1230 598 1600 860 15
TreasureCrate small 1675 635 1995 850 35
DiverLamp small 80 855 270 1135 -50
SeaRock small 345 905 675 1122 15
ReefShelf normal 715 885 1125 1125 20
SeaTurtle normal 1175 910 1520 1115 125
FlipperL normal 1175 910 1520 1115 125
FlipperR normal 1175 910 1520 1115 125
FindWhale normal 1560 870 2045 1125 -50
"""
LIMIT = {'Lid': 1500, 'FlipperL': 400, 'FlipperR': 400}      # parts of their own, they count with the model they belong to
HANGS = tuple(LIMIT)
# the wreck stands in rocks that nobody can bump into; the whale is long from front to back, as DeepController swims it; the turtle hangs under its rider
MORE = {'SunkenShip': {'over': 3.2}, 'ShipStern': {'over': 2.7}, 'SeaDome': {'over': 2.2}, 'FindWhale': {'along': True, 'hangs': True}, 'SeaTurtle': {'swims': True, 'over': 1.2},
        'CoralArch': {'over': .9}, 'TempleGate': {'over': .9}, 'CoralFan': {'over': .8}, 'DiverLamp': {'over': .8}}
models = {}
for line in rows.strip().splitlines():
    n, kind, *px, turn = line.split()
    models[n] = {'class': kind, 'most': LIMIT.get(n) or made[n]['limit'], 'px': [int(v) for v in px], 'turn': int(turn), **({'hangs': True} if n in HANGS else {}), **MORE.get(n, {})}
(HERE / 'sheet.json').write_text(json.dumps({'picture': SHEET, 'pixels': {SHEET: [2048, 1152]}, 'models': models}, indent=1) + '\n', encoding='utf-8')

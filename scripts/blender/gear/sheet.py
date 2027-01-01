"""Writes sheet.json: which piece of the picture every model of the gear is built after, and its triangle limit."""
import json
from pathlib import Path

HERE = Path(__file__).parent
SHEET = 'Concept_Gear_Models2.png'
ROWS = """
GearStampGiant hero 8000 1455 10 2045 1070 38
GearStampHand small 3000 495 190 710 530 35
GearWrapRoll small 3000 745 200 1070 550 8
GearWrapWorn small 2500 1125 120 1450 545 24
GearStapler small 3000 15 560 585 1080 62
GearHook small 3000 590 740 825 1040 20
GearClip small 400 835 790 950 1020 -20
GearCard small 3000 940 720 1150 1045 14
GearClock small 3000 1155 720 1440 1055 28
"""
models = {}
for line in ROWS.strip().splitlines():
    n, kind, most, *px, turn = line.split()
    models[n] = {'class': kind, 'most': int(most), 'px': [int(v) for v in px], 'turn': int(turn), **({'hangs': True} if n == 'GearWrapWorn' else {})}      # it hangs on a body
(HERE / 'sheet.json').write_text(json.dumps({'picture': SHEET, 'pixels': {SHEET: [2048, 1152]}, 'models': models}, indent=1) + '\n', encoding='utf-8')

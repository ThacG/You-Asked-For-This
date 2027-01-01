"""Writes sheet.json: which piece of the picture every model of the gear is built after, and its triangle limit."""
import json
from pathlib import Path

HERE = Path(__file__).parent
SHEET, SECOND = 'Concept_Gear_Models2.png', 'Concept_Gear_Models3.png'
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
LATER = """
GearGlueBottle small 3000 45 5 240 345 -14
GearGluePuddle small 3000 275 150 575 325 25
GearGlueDry small 3000 275 150 575 325 25
GearGlueCrown small 3000 590 75 900 315 12
GearGlueBlob small 500 590 75 900 315 60
GearGlueLump small 700 590 75 900 315 12
"""
PAPER = """
GearPaperStack small 3000 915 35 1270 330 -32
GearPaperBird small 400 5 395 305 660 -62
GearPaperSheet small 400 940 365 1250 685 -12
"""
STORM = """
GearPaperCore small 3000 370 90 860 590 10
GearPaperCoat small 3000 370 90 860 590 10
GearPaperFlock small 3000 275 110 970 430 40
GearPaperBack small 3000 275 110 970 430 -40
GearPaperLitter small 3000 300 480 1060 690 0
"""
FAN = '''
GearFan small 5000 318 345 618 695 148
GearFanBlades small 1500 318 345 548 588 148
GearFanHand small 3000 318 345 618 695 148
'''
WIND = '''
GearFanBurst small 3000 220 10 1280 500 118
GearFanCurl small 400 1110 15 1275 100 92
'''
FOURTH = 'Concept_Effect_GearFan_A.png'
THIRD = 'Concept_Effect_GearPaper_A.png'
LOOSE = ('GearWrapWorn', 'GearGlueDry', 'GearPaperBird', 'GearPaperSheet', 'GearPaperCore', 'GearPaperCoat', 'GearPaperFlock', 'GearPaperBack', 'GearFanBlades', 'GearFanBurst', 'GearFanCurl')
models = {}
for line in (ROWS.strip() + LATER + PAPER.strip() + STORM + FAN.strip() + WIND).strip().splitlines():
    n, kind, most, *px, turn = line.split()
    models[n] = {'class': kind, 'most': int(most), 'px': [int(v) for v in px], 'turn': int(turn), **({'hangs': True} if n in LOOSE else {}), **({'picture': SECOND} if n in LATER + PAPER + FAN else {'picture': FOURTH} if n in WIND else {'picture': THIRD} if n in STORM else {})}      # it hangs on a body
(HERE / 'sheet.json').write_text(json.dumps({'picture': SHEET, 'pixels': {SHEET: [2048, 1152], SECOND: [1280, 720], THIRD: [1280, 720], FOURTH: [1280, 720]}, 'models': models}, indent=1) + '\n', encoding='utf-8')

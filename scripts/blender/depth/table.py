"""Every model of docs/plans/DEPTH_MODELS.md that is built here: which sheet of surfaces it shares, its box in studs as the game counts (width, height,
depth), its limit, how much larger it is built, and where it is in which picture, in pixels, with the turn and height it is seen from there.

What the list names and is made elsewhere: ToolCamera and the things to carry of every place are items, see scripts/blender/items."""
P = "Concept_Depth_Models%d.png"
WIDE = {1: (2048, 1152), 2: (2048, 1152), 3: (2048, 1152), 4: (2048, 1152), 5: (1280, 720), 6: (1280, 720), 7: (1280, 720)}
OTHER = {6: "Concept_Monsters8_A.png", 7: "Concept_Targets6_A.png"}      # where the trophies of wave seven are seen
TOOL, TROPHY = (1.1, .85, 1.45), (1.2, 1.6, 1.2)
ROWS = """
ToolCabinet Work 3 5 2 1 115 0 465 405 24 14
Vending Work 3 5 2 1 560 0 930 405 24 14
Briefing Work 5 3 .3 1 995 0 1535 395 12 14
Machine Work 3 4 2 1 1585 0 1965 405 22 14
Safe Work 3 3 3 1 60 410 490 780 24 14
TargetCrate Work 5 5 5 1 545 425 1000 770 20 14
Generator Work 4 4 3 1 1045 390 1510 775 18 14
Intern Work 2 4 1.5 1 1640 385 1910 785 -12 10
Shutter Work 12 10 1 1 60 790 515 1140 -14 10
Flagpole Work 1 6 1 1 625 780 810 1140 10 14
Flag Work 1 6 1 5 1020 20 1250 650 10 14
ParcelDesk Work 1.6 1.6 1.6 1 1540 800 2000 1140 -24 18
Staples Small 3 .3 3 2 60 5 490 300 30 32
Decoy Small 1 1 1 2 620 10 940 285 -60 16
CompanyDuck Small 1.6 1.6 1.6 2 1120 0 1400 300 -12 12
Snack Small 1.6 1.6 1.6 2 1595 5 1940 285 20 16
Fragile Small 1.6 1.6 1.6 2 90 310 450 605 26 20
CodeSign Small 2 3 .5 2 620 290 915 610 -28 14
BaitTray Small 4 .6 3 2 1040 355 1470 580 4 30
Scale Small 3 1 2 2 1570 285 1950 610 28 24
Bait Small 2 2 1 2 85 590 440 905 8 20
CardHolder Small 2 2 1 2 590 610 965 905 -24 14
HunterCard Small 1 1.5 .2 2 1070 605 1410 895 -14 10
ToolNet Small T 2 1510 620 1965 895 112 14
ToolTrap Small T 2 95 910 425 1145 112 14
ToolGlove Small T 2 540 920 950 1145 104 14
ToolCrackers Small T 2 1030 910 1480 1145 90 30
ToolDuck Small T 2 1555 930 1950 1145 112 14
TrophyDinosaur TrophyA . 3 0 60 345 420 30 12
TrophyZombie TrophyA . 3 400 0 705 420 0 12
TrophyGhost TrophyA . 3 785 20 1120 420 0 12
TrophyStatue TrophyA . 3 1170 0 1480 420 0 12
TrophyClown TrophyA . 5 20 185 405 670 0 12
TrophySpider TrophyA . 3 1525 5 1875 420 0 12
TrophyShark TrophyA . 3 1845 140 2045 420 0 12
TrophyRobot TrophyA . 3 20 435 245 775 -25 12
TrophySlime TrophyA . 3 310 455 545 775 0 12
TrophySkeleton TrophyA . 3 580 425 865 775 0 12
TrophyVampire TrophyA . 3 895 440 1115 775 0 12
TrophyAlien TrophyA . 3 1150 445 1450 775 0 12
TrophyWerewolf TrophyA . 3 1465 425 1745 775 0 12
TrophyMummy TrophyA . 3 1780 460 2040 775 0 14
TrophyWitch TrophyA . 3 30 785 225 1140 0 12
TrophyPirate TrophyA . 3 285 810 505 1140 0 12
TrophyNinja TrophyA . 3 580 790 850 1140 0 12
TrophyDragon TrophyA . 3 860 785 1100 1140 0 12
TrophyBear TrophyA . 3 1140 790 1390 1140 0 14
TrophyGorilla TrophyA . 3 1415 805 1750 1140 0 12
TrophySnake TrophyA . 5 715 85 980 645 0 12
TrophyBees TrophyB . 4 25 5 385 415 0 12
TrophyWizard TrophyB . 4 385 25 770 415 0 12
TrophyDevil TrophyB . 4 805 5 1110 415 0 12
TrophyYeti TrophyB . 4 1155 20 1525 415 20 12
TrophyBrainrot TrophyB . 4 1530 30 1860 415 0 12
TrophyGoose TrophyB . 5 390 95 705 640 0 12
TrophyTeacher TrophyB . 4 1815 95 2045 415 0 12
TrophyScarecrow TrophyB . 4 5 435 335 770 0 14
TrophySnowman TrophyB . 4 345 430 585 770 20 12
TrophyLoafer TrophyB . 4 590 490 925 770 0 22
TrophyTiger TrophyB . 4 930 425 1190 770 0 12
TrophyGingerbread TrophyB . 4 1215 455 1475 770 0 12
TrophyGnome TrophyB . 4 1495 435 1765 770 0 12
TrophyTornado TrophyB . 4 1800 435 2040 770 0 12
TrophyOctopus TrophyB . 4 20 795 265 1140 0 12
TrophyFrog TrophyB . 4 285 810 575 1140 0 12
TrophyGrandma TrophyB . 4 575 790 845 1140 0 12
TrophyCrocodile TrophyB . 4 890 780 1115 1140 0 12
TrophySanta TrophyB . 4 1145 790 1440 1140 0 12
TrophyRat TrophyB . 4 1445 780 1700 1140 0 12
TrophyDoppelganger TrophyB . 4 1725 775 2045 1140 0 12
TrophyBaby TrophyC . 6 143 97 214 168 0 12
TrophyElephant TrophyC . 4 590 490 925 770 0 16
TrophyTroll TrophyC . 4 1445 780 1700 1140 0 12
TrophyGiantCrab TrophyC . 6 1200 112 1250 212 0 12
TrophyBat TrophyC . 6 228 562 343 650 0 12
TrophyNutcracker TrophyC . 7 162 434 256 524 0 12
TrophyNoob TrophyC . 4 1725 775 2045 1140 0 12
"""
TABLE = {}
for line in ROWS.strip().splitlines():
    name, sheet, *rest = line.split()
    kind = {"T": "tool", ".": "trophy"}.get(rest[0], "fixture")
    size, rest = (tuple(float(v) for v in rest[:3]), rest[3:]) if kind == "fixture" else (TOOL if kind == "tool" else TROPHY, rest[1:])
    pic, x0, y0, x1, y1, turn, height = (int(v) for v in rest)
    w, h = WIDE[pic]
    TABLE[name] = dict(sheet=sheet, kind=kind, size=size, most={"fixture": 3000, "tool": 1500, "trophy": 1200}[kind], k=2 if sheet == "Work" and name != "ParcelDesk" else 4,
                       picture=OTHER.get(pic) or P % pic, box=[round(x0/w, 4), round(y0/h, 4), round(x1/w, 4), round(y1/h, 4)], turn=turn, height=height)
GROUPS = ("Work", "Small", "TrophyA", "TrophyB", "TrophyC")

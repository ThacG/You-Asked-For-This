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
POOL = """
GearGlueCore small 3000 20 370 1260 700 25
GearGlueGleam small 1000 20 370 1260 700 25
GearGlueGleamB small 1000 20 370 1260 700 25
GearGlueBubble small 400 650 485 820 570 0
GearGlueBubbleGleam small 600 650 485 820 570 0
GearGlueNote small 300 805 515 960 585 40
GearGlueString small 600 420 225 690 425 118
GearGlueBlot small 200 275 150 575 325 25
GearGlueMound small 400 430 350 560 430 30
GearGlueTorn small 400 505 350 615 470 118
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
GearPaperDust small 3000 300 470 890 605 0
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
SWAP = '''
GearSwapCards small 3000 640 378 918 682 -24
'''
TEAR = '''
GearSwapTwist small 3000 620 70 980 300 118
GearSwapFigure small 800 950 35 1118 235 12
GearSwapRag small 800 1030 255 1235 455 12
'''
BOSS = '''
GearBossBody hero 3000 68 125 525 535 180
GearBossHead hero 2500 220 28 390 140 180
GearBossArm small 700 430 130 568 235 180
GearBossTie small 400 240 130 345 385 180
GearBossTape small 200 375 300 460 390 180
GearBossPlug small 700 930 695 1160 855 110
GearBossPack small 3000 10 635 345 895 -25
GearBossRag small 800 355 640 630 890 215
GearBossMoustache small 1400 645 720 900 855 180
GearBossLimp small 3000 1250 700 1550 850 180
'''
OPENER = '''
GearOpenerBlade small 3000 80 85 595 440 -62
GearOpenerSheath small 3000 670 100 1045 340 -60
GearOpenerCrescent small 3000 30 445 595 880 180
GearOpenerEdge small 400 30 445 595 880 180
GearOpenerLetter small 400 645 535 985 860 180
'''
SLIDE = '''
GearSlideSegment normal 3000 25 45 590 455 38
GearSlideEnd normal 3000 585 60 1105 460 38
GearSlideFlat small 1600 1105 125 1660 460 38
GearSlideRoll normal 3000 30 570 410 880 -52
GearSlideCase small 3000 455 585 800 875 -24
GearSlideBox small 3000 875 690 1245 875 -24
GearSlideLid small 3000 900 500 1195 705 -24
'''
DOORS = '''
GearDoorsFoot normal 1500 1135 415 1625 545 0
GearDoorsCanopy normal 3000 1135 20 1630 210 0
GearDoorsSide normal 1500 1515 150 1625 520 30
GearDoorsPane small 200 1545 180 1605 395 30
GearDoorsWings normal 3000 645 120 1030 540 40
GearDoorsSeam small 1000 1135 110 1630 510 0
GearDoorsWhirl normal 3000 195 260 770 740 0
GearDoorsRubble normal 3000 75 0 905 705 180
GearDoorsHub small 1500 325 685 480 845 0
GearDoorsPack small 3000 550 690 920 835 0
GearDoorsShoe small 3000 970 645 1305 890 62
'''
LUNCH = '''
GearLunchDial hero 8000 30 0 355 385 0
GearLunchLong small 900 415 45 490 350 0
GearLunchShort small 800 492 152 580 350 0
GearLunchWheelA normal 1500 620 50 832 262 0
GearLunchWheelB normal 1100 822 78 946 200 0
GearLunchGlassA small 300 20 410 300 685 0
GearLunchGlassB small 300 178 420 292 522 0
GearLunchGlassC small 300 200 512 300 640 0
GearLunchGlassD small 300 68 570 236 682 0
GearLunchFloorA normal 800 320 400 690 695 0
GearLunchFloorB normal 800 320 400 690 695 0
GearLunchFloorC normal 800 320 400 690 695 0
GearLunchFigures normal 1500 320 400 690 695 0
GearLunchHoop normal 8000 715 430 975 635 0
GearLunchPaneA normal 1500 715 430 975 635 0
GearLunchPaneB normal 1500 715 430 975 635 0
GearLunchPaneC normal 1500 715 430 975 635 0
GearLunchLeads normal 8000 715 430 975 635 0
GearLunchCrown normal 2500 320 400 690 695 0
GearLunchClods normal 2500 320 400 690 695 0
GearLunchBolt small 600 20 410 300 685 0
GearLunchStar small 600 715 430 975 635 0
GearLunchStep small 300 320 400 690 695 0
GearLunchSweep normal 1500 715 430 975 635 0
GearLunchWall normal 1500 715 430 975 635 0
GearLunchWatch small 3000 990 40 1262 375 0
GearLunchSandwich small 3000 985 434 1258 676 25
'''
SHOCK = '''
GearShockSlabA small 800 505 535 615 655 0
GearShockSlabB small 800 640 560 780 655 0
GearShockSlabC small 800 290 540 515 660 0
GearShockSlabD small 800 780 545 935 620 0
GearShockStones small 1200 500 530 640 590 0
GearShockPuffsA small 2000 275 590 640 720 0
GearShockPuffsB small 2000 640 560 1060 720 0
GearShockRays small 600 0 0 1280 720 0
GearSpaceSign normal 4000 400 290 880 540 0
'''
SHAKE = '''
GearShockWind normal 5000 540 60 850 425 30
GearShakeNose normal 3000 540 180 720 420 60
GearShakeStreaks small 600 600 180 1000 420 80
GearShakeTrough small 2500 620 340 1050 720 0
GearShakeCloud small 2000 905 0 1170 320 0
GearShakeCuff small 1200 400 265 560 410 90
GearShakeRag small 200 160 0 520 190 0
'''
LIFT = '''
GearLiftDeck normal 6000 440 75 935 275 20
GearLiftFrame small 1000 440 140 820 210 15
GearLiftArrow small 100 615 120 680 175 10
GearLiftArmA normal 2500 500 185 830 420 20
GearLiftArmB normal 2500 500 185 830 420 20
GearLiftGate small 1500 565 430 625 670 15
GearLiftCabin normal 8000 490 395 850 680 25
GearLiftLamp small 700 490 395 850 680 25
GearLiftCable small 1500 610 195 690 400 10
GearLiftButton small 1500 615 120 680 175 30
'''
MEET = '''
GearMeetCrust normal 5000 460 490 810 680 0
GearMeetMud normal 5000 440 115 850 295 0
GearMeetFlowerA small 1200 440 220 510 290 0
GearMeetFlowerB small 1200 500 255 560 305 0
GearMeetHole normal 5000 50 455 380 660 0
GearMeetFloe small 600 110 555 210 610 0
GearMeetDrop small 3000 70 80 240 225 0
'''
ROWM = '''
GearMeetRow small 3000 380 420 900 640 0
'''
NOTE = '''
GearNote small 2000 905 120 1200 440 -25
GearNotePad small 3000 905 120 1200 440 -25
GearNoteStreak small 1000 255 215 910 440 90
GearNoteLeaf small 300 770 260 970 615 20
GearNoteTop small 400 95 375 430 520 10
GearNoteLegs small 200 95 375 430 520 10
'''
ESPRESSO = '''
GearEspressoCup normal 5000 965 20 1185 255 -15
GearEspressoWave small 3000 95 380 520 690 70
GearEspressoCrown small 3000 360 560 480 700 10
GearEspressoDrop small 400 850 485 950 560 60
GearEspressoWheel small 2600 540 440 1010 720 75
GearEspressoEye small 1100 755 130 840 220 0
GearEspressoBean small 600 280 440 350 500 30
'''
UNDO = '''
GearUndoKeys small 3000 655 425 1005 605 -12
GearUndoKeyA small 1500 655 425 850 590 -12
GearUndoKeyB small 1500 815 435 1005 605 -12
GearUndoRunA small 1500 530 170 655 365 20
GearUndoRunB small 1500 625 160 745 400 20
GearUndoFall small 1500 385 240 490 315 20
GearUndoStand small 1500 725 125 930 440 20
GearUndoDots small 2500 175 145 240 245 10
GearUndoBall small 400 600 180 680 260 0
GearUndoBoard small 400 150 485 270 600 20
'''
MAGNET = '''
GearMagnet hero 12000 465 235 805 440 -20
GearMagnetArch normal 4000 270 0 520 250 0
GearMagnetLobe normal 4000 640 0 1000 240 0
GearMagnetFurrow small 3000 250 450 480 590 20
GearMagnetTuft small 3000 440 165 560 260 20
GearMagnetTail small 1500 85 95 200 185 60
GearMagnetSpoon small 800 1040 630 1125 670 20
GearMagnetFork small 800 220 325 295 385 20
GearMagnetPan small 1500 235 250 355 320 20
GearMagnetCan small 800 1140 255 1195 320 20
'''
SCROLL = '''
GearScrollBandA normal 4000 100 430 420 690 0
GearScrollBandB normal 4000 420 590 800 705 0
GearScrollRoller normal 4000 825 535 1170 715 30
GearScrollSign small 3000 360 590 580 660 0
GearScrollTicks small 3000 255 575 330 655 0
GearScrollSeal small 3000 515 625 600 695 0
GearScrollStaple normal 3000 295 310 425 460 -20
GearScrollPage small 3000 1060 0 1230 100 0
GearScrollShadow small 3000 165 375 480 460 0
GearScrollCrack small 3000 880 395 960 450 0
GearScrollStreaks small 2000 640 0 800 60 0
'''
STAFF = '''
GearStaffFrame normal 8000 365 65 675 510 -14
GearStaffLeaf normal 8000 195 50 400 550 156
GearStaffHandle small 3000 205 290 265 410 0
GearStaffLamp small 3000 465 30 595 105 -14
GearStaffLens small 3000 465 30 595 105 -14
'''
DRILL = '''
GearDrillBell hero 9000 495 22 838 297 8
GearDrillHammer normal 4000 755 120 900 235 0
GearDrillStrap normal 8000 420 0 930 235 8
GearDrillPipe small 3000 220 165 380 230 0
GearDrillKnee small 3000 185 0 225 45 0
GearDrillHead small 3000 180 30 238 66 0
GearDrillUmbrella normal 4000 608 344 722 430 0
GearDrillMan small 3000 1016 360 1086 486 90
GearDrillHandbell small 3000 498 325 566 395 0
GearDrillArc small 1000 285 45 402 262 0
GearDrillPuddle small 3000 690 520 1185 720 0
'''
HITS = '''
GearHitsStroke hero 9000 355 10 790 490 0
GearHitsTorn normal 6000 355 10 790 490 0
GearHitsEdge small 3000 355 10 790 490 0
GearHitsDrop small 400 430 52 462 88 0
GearHitsPen small 3000 222 238 300 408 0
GearHitsCap small 3000 222 238 300 408 0
GearHitsReceipt small 3000 300 60 362 172 0
GearHitsManA small 3000 622 315 805 482 0
GearHitsManB small 3000 222 352 455 588 0
GearHitsManC small 3000 938 285 1040 440 0
GearHitsManD small 3000 222 352 455 588 0
'''
PROMO = '''
GearPromotionBadge normal 3000 320 100 395 205 0
GearPromotionTie small 1500 440 20 520 90 0
GearPromotionTip small 1500 510 10 565 75 0
GearPromotionKnot small 2500 300 85 350 135 0
GearPromotionCloudA small 3000 95 155 260 245 0
GearPromotionCloudB small 3000 60 165 155 240 0
GearPromotionButton small 1500 140 120 165 150 0
GearPromotionLetter small 1500 30 165 80 200 0
'''
PROMO_ = 'Concept_Effect_GearPromotion_A.png'
NOTICE = '''
GearNoticeBoard normal 6000 140 275 490 650 0
GearNoticeClock normal 4000 590 10 800 240 0
GearNoticeHand small 1000 590 10 800 240 0
GearNoticeBox normal 8000 530 330 775 530 0
GearNoticeMug small 3000 615 395 675 440 0
'''
NOTICE_ = 'Concept_Effect_GearNotice_A.png'
CLAUSE = '''
GearClauseWingArmR normal 8000 690 165 960 310 0
GearClauseWingArmL normal 8000 330 165 600 310 0
GearClauseWingHandR normal 8000 820 0 1270 290 0
GearClauseWingHandL normal 8000 15 0 470 290 0
GearClauseTrimArmR small 3000 690 165 960 310 0
GearClauseTrimArmL small 3000 330 165 600 310 0
GearClauseTrimHandR small 3000 820 0 1270 290 0
GearClauseTrimHandL small 3000 15 0 470 290 0
GearClauseSeal normal 5000 600 218 682 295 0
GearClauseBand small 1500 510 455 760 530 0
GearClauseRing small 3000 480 55 795 245 0
GearClausePen normal 3000 510 455 760 530 0
GearClauseWorn normal 6000 600 218 682 295 0
'''
CLAUSE_ = 'Concept_Effect_GearClause_B.png'
LATE = '''
GearDeadlineBall normal 5000 165 320 325 490 0
GearDeadlineInk normal 6000 320 235 760 470 0
GearDeadlineVein small 3000 320 235 760 470 0
GearDeadlineCore small 1500 300 290 720 390 0
GearDeadlineInkMouth normal 5000 270 250 560 470 0
GearDeadlineVeinMouth small 3000 270 250 560 470 0
GearDeadlineCoreMouth small 1500 270 290 480 390 0
GearDeadlineSheetA small 1500 415 365 520 500 0
GearDeadlineSheetB small 1500 500 235 585 310 0
GearDeadlineScrap small 300 320 225 370 255 0
GearDeadlineCorner normal 3000 840 90 1060 290 0
GearDeadlineEmber small 1500 740 130 1000 385 0
'''
LATE_ = 'Concept_Effect_GearDeadline_A.png'
HITS_ = 'Concept_Effect_GearHits_A.png'
DRILL_ = 'Concept_Effect_GearDrill_A.png'
STAFF_ = 'Concept_Effect_GearStaff_A.png'
SCROLL_ = 'Concept_Effect_GearScroll_A.png'
MAGNET_ = 'Concept_Effect_GearMagnet_A.png'
UNDO_ = 'Concept_Effect_GearUndo_A.png'
ESPRESSO_ = 'Concept_Effect_GearEspresso_A.png'
NOTE_ = 'Concept_Effect_GearNote_A.png'
MEET_, ROWM_ = 'Concept_Meet_Places_A.png', 'Concept_Meet_FloodVolcano_A.png'
TWELFTH = 'Concept_Gear_Lunch.png'
LIFT_ = 'Concept_Effect_GearLift_A.png'
SPACE_, SHAKE_ = 'Concept_Effect_GearSpace_A.png', 'Concept_Effect_GearShake_A.png'
TENTH, ELEVENTH = 'Concept_Gear_Doors.png', 'Concept_Effect_GearDoors_A.png'
NINTH = 'Concept_Gear_Slide.png'
EIGHTH = 'Concept_Gear_Opener.png'
SEVENTH = 'Concept_Gear_Boss.png'
SIXTH = 'Concept_Effect_GearSwap_A.png'
FOURTH = 'Concept_Effect_GearFan_A.png'
THIRD, FIFTH = 'Concept_Effect_GearPaper_A.png', 'Concept_Effect_GearGlue_A.png'
LOOSE = ('GearLiftLamp', 'GearWrapWorn', 'GearGlueDry', 'GearPaperBird', 'GearPaperSheet', 'GearPaperCore', 'GearPaperCoat', 'GearPaperFlock', 'GearGlueCore', 'GearGlueGleam', 'GearGlueGleamB', 'GearGlueString', 'GearGlueTorn', 'GearFanBlades', 'GearFanBurst', 'GearFanCurl', 'GearSwapTwist', 'GearSwapCards', *(w for w in (BOSS + OPENER + SLIDE + DOORS + LUNCH + SHOCK + SHAKE + MEET + ROWM + NOTE + ESPRESSO + UNDO + MAGNET + SCROLL + STAFF + DRILL + HITS + LATE + PROMO + CLAUSE + NOTICE).split() if w.startswith('Gear')))
models = {}
for line in (ROWS.strip() + LATER + POOL.strip() + '\n' + PAPER.strip() + STORM + FAN.strip() + WIND + SWAP.strip() + TEAR + BOSS.strip() + OPENER.rstrip() + SLIDE.rstrip() + DOORS.rstrip() + LUNCH.rstrip() + SHOCK.rstrip() + SHAKE.rstrip() + LIFT.rstrip() + MEET.rstrip() + ROWM.rstrip() + NOTE.rstrip() + ESPRESSO.rstrip() + UNDO.rstrip() + MAGNET.rstrip() + SCROLL.rstrip() + STAFF.rstrip() + DRILL.rstrip() + HITS.rstrip() + LATE.rstrip() + PROMO.rstrip() + CLAUSE.rstrip() + NOTICE).strip().splitlines():
    n, kind, most, *px, turn = line.split()
    models[n] = {'class': kind, 'most': int(most), 'px': [int(v) for v in px], 'turn': int(turn), **({'hangs': True} if n in LOOSE else {}), **({'picture': NOTICE_} if n in NOTICE else {'picture': CLAUSE_} if n in CLAUSE else {'picture': PROMO_} if n in PROMO else {'picture': LATE_} if n in LATE else {'picture': HITS_} if n in HITS else {'picture': DRILL_} if n in DRILL else {'picture': STAFF_} if n in STAFF else {'picture': SCROLL_} if n in SCROLL else {'picture': MAGNET_} if n in MAGNET else {'picture': UNDO_} if n in UNDO else {'picture': ESPRESSO_} if n in ESPRESSO else {'picture': NOTE_} if n in NOTE else {'picture': MEET_} if n in MEET else {'picture': ROWM_} if n in ROWM else {'picture': SECOND} if n in LATER + PAPER + FAN + SWAP else {'picture': SIXTH} if n in TEAR else {'picture': SPACE_} if n in SHOCK else {'picture': SHAKE_} if n in SHAKE else {'picture': LIFT_} if n in LIFT else {'picture': TWELFTH} if n in LUNCH else {'picture': SEVENTH} if n in BOSS else {'picture': EIGHTH} if n in OPENER else {'picture': ELEVENTH} if n in ('GearDoorsWhirl', 'GearDoorsRubble') else {'picture': NINTH} if n in SLIDE else {'picture': TENTH} if n in DOORS else {'picture': FIFTH} if n in POOL else {'picture': FOURTH} if n in WIND else {'picture': THIRD} if n in STORM else {})}      # it hangs on a body
(HERE / 'sheet.json').write_text(json.dumps({'picture': SHEET, 'pixels': {SHEET: [2048, 1152], SECOND: [1280, 720], THIRD: [1280, 720], FOURTH: [1280, 720], FIFTH: [1280, 720], SIXTH: [1280, 720], SEVENTH: [1672, 941], EIGHTH: [1672, 941], NINTH: [1672, 941], TENTH: [1672, 941], ELEVENTH: [1672, 941], TWELFTH: [1280, 720], SPACE_: [1280, 720], MEET_: [1280, 720], ROWM_: [1280, 720], SHAKE_: [1280, 720], LIFT_: [1280, 720], NOTE_: [1280, 720], UNDO_: [1280, 720], MAGNET_: [1280, 720], SCROLL_: [1280, 720], STAFF_: [1280, 720], DRILL_: [1280, 720], LATE_: [1280, 720], PROMO_: [1280, 720], CLAUSE_: [1280, 720], NOTICE_: [1280, 720], HITS_: [1280, 720], ESPRESSO_: [1280, 720]}, 'models': models}, indent=1) + '\n', encoding='utf-8')

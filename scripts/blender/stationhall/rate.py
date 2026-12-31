"""python scripts/blender/stationhall/rate.py: enters the marks below, judged from the baked proofs beside the crops."""
from go import gate

MARKS = {  # recognise, match, detail, surface, clean
    "ReactorColumn": (9.5, 9, 9, 8.5, 9, "the glow tube is one flat colour, the picture has a soft bright core"),
    "PlanetWindow": (9, 8, 8.5, 8.5, 9, "no planet of its own, the game hangs a plain ball and ring before one window; frame slimmer than drawn"),
    "DeckRail": (9, 8.5, 8, 8, 9, "rails and knobs thinner and less glossy than drawn"),
    "DeckStair": (9, 8, 8, 8, 8.5, "newels and handrails slimmer than drawn, the flank is a plain panel"),
    "HangingSatellite": (9, 8.5, 8.5, 8, 9, "three ropes meet one bar instead of hanging free, body less banded than drawn"),
    "PilotDesk": (9, 8, 8.5, 8, 8.5, "chair back is a flat slab, hood squarer than drawn"),
    "GreenShelf": (9, 7.5, 7.5, 8, 9, "lettuces are lumps without leaves, taller than drawn (the plan's 9 x 11)"),
    "PipeRun": (9, 8.5, 8, 8, 9, "bends coarser and flanges darker than drawn"),
    "GripBar": (9, 8.5, 8, 7.5, 8.5, "the gold finish is grainy, knobs faceted"),
}
for name, (*marks, fault) in MARKS.items():
    gate.rate("StationHall", name, *[f"{k}={v}" for k, v in zip(gate.MODEL, marks)], "fault=" + fault)

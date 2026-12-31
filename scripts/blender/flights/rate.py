"""Enters the marks: python scripts/blender/flights/rate.py. recognise, match, detail, surface, clean."""
import go
MARKS = {
    "FlightSchool": (9, 8, 8, 8, 9, "corner posts and rails slimmer than drawn, the clear width leaves them .66 studs"),
    "FlightHospital": (9, 8, 8, 8, 9, "straight instead of the drawn curve, treads are plain vinyl"),
    "FlightPrison": (9, 8.5, 8, 8, 9, "lamp posts at the foot are narrower than drawn"),
    "FlightMansion": (9, 8.5, 8.5, 8.5, 9, "newel posts slimmer than drawn, the carpet has no fringe"),
    "FlightStation": (9, 8.5, 8.5, 8, 9, "corner posts slimmer than drawn, the wide orange treads are loud"),
    "FlightHotel": (9, 8, 8.5, 8, 9, "marble lighter than in the dim picture, straight instead of curved"),
    "FlightMuseum": (9, 8, 8, 8, 9, "the carpet is plain and the steps have less carving than drawn"),
    "FlightMine": (9, 7.5, 8.5, 8.5, 9, "more timber than the bare stone steps of the picture, as the task asked")}
for name, (*marks, fault) in MARKS.items():
    go.gate.rate("Flights", name, *[f"{k}={v}" for k, v in zip(go.gate.MODEL, marks)], "fault=" + fault)

"""Walks the routes of the office hall in small steps, without Studio: the ground may only change by a small step and nothing may be in the way of the
body, 2 wide and 5.4 high. Also measures the way in seconds at 16 studs a second. Usage: python walk.py"""
import json
import math
import pathlib
import sys

import numpy as np

sys.dont_write_bytecode = True
import layout as L

BAKED = pathlib.Path(__file__).resolve().parents[3]/"assets/.local/CapsuleRun/Offices/baked/models"
STOPS = ("Plinth", "PlinthHigh", "OfficeDesk", "LiftCar")
rows = []                                                      # centre, half, the turn into the box, name
for s in L.SOLID:
    t = math.radians(s["tilt"])
    rows.append((s["at"], s["size"], [[math.cos(t), math.sin(t), 0], [-math.sin(t), math.cos(t), 0], [0, 0, 1]], s["name"]))
for p in L.P:
    if p["m"] in STOPS:
        e = json.loads((BAKED/f"{p['m']}.json").read_text())
        dx, dz = L.turned(e["centre"][0], e["centre"][2], p["yaw"])
        a = math.radians(p["yaw"])
        rows.append(([p["at"][0]+dx, p["at"][1]+e["centre"][1], p["at"][2]+dz], e["size"], [[math.cos(a), 0, -math.sin(a)], [0, 1, 0], [math.sin(a), 0, math.cos(a)]], p["name"]))
C, H, M, NAME = np.array([r[0] for r in rows]), np.array([r[1] for r in rows])/2, np.array([r[2] for r in rows]), [r[3] for r in rows]


def hits(p, room=(0, 0, 0)):
    q = np.abs(np.einsum("nij,nj->ni", M, np.array(p)-C))
    return np.flatnonzero((q < H+np.array(room)+.01).all(1))


def walk(name, points):
    y, long = points[0][1], 0
    for a, b in zip(points, points[1:]):
        a, b = np.array([a[0], 0, a[2]], float), np.array([b[0], 0, b[2]], float)
        n = int(np.ceil(np.linalg.norm(b-a)/.5))
        for k in range(n+1):
            x, _, z = a+(b-a)*k/n
            ground = next((y+h for h in np.arange(1.6, -1.6, -.05) if len(hits((x, y+h, z)))), None)
            if ground is None or ground > y+1.4:
                return print(f"BLOCKED  {name}: {'a wall' if ground else 'no ground'} at {x:.1f} {y:.1f} {z:.1f}") or 1
            y = ground
            way = hits((x, y+3.5, z), (.95, 1.9, .95))
            if len(way):
                return print(f"BLOCKED  {name}: {NAME[way[0]]} at {x:.1f} {y:.1f} {z:.1f}") or 1
        long += np.linalg.norm(b-a)
    print(f"{name:<34}{long:5.0f} studs {long/16:5.1f} s   ends at height {y:.1f}")
    return 0


bad = 0
for side in (-1, 1):
    who, z = "left" if side < 0 else "right", lambda bay: L.FIRST-L.PITCH*(bay-.5)
    for bay in (1, 2, 3, 4):
        bad += walk(f"{who} {bay} downstairs", [(0, 0, 6), (side*14, 0, -14), (side*14, 0, z(bay)), (side*33, 0, z(bay)), (side*39, 0, z(bay))])
        bad += walk(f"{who} {bay} upstairs by the stairs", [(0, 0, 6), (0, 0, L.LAST-6.5), (side*26.5, 0, L.LAST-6.5), (side*26.5, 0, z(bay)), (side*48, 0, z(bay))])
    bad += walk(f"{who} to the lift", [(0, 0, 6), (side*18, 0, -9), (side*27, 0, -12)])
    bad += walk(f"{who} 1 upstairs from the lift", [(side*26.5, 15, -18), (side*26.5, 15, z(1)), (side*48, 15, z(1))])
bad += walk("to the door at the end", [(0, 0, 6), (0, 0, L.END+1.6)])
bad += walk("through it, once it is open", [(0, 0, L.END+1.6), (0, 0, L.END-2-L.DEEP/2)])
sys.exit(bool(bad))

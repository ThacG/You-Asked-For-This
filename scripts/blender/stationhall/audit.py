"""python scripts/blender/stationhall/audit.py: limits, sizes, inside-out faces and loose pieces."""
import sys
import numpy as np
from go import gate, book

ok = True
for n in sys.argv[1:] or book['models']:
    row = book['models'][n]
    p, r = gate.points('StationHall', n)
    t, k = p.reshape(-1, 3, 3), r[:, :3].reshape(-1, 3, 3)
    face = np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0])
    wrong = int(((face * k.sum(1)).sum(1) < 0).sum())
    size = np.ptp(p, axis=0)
    loose = [] if row.get('hangs') else gate.floating(p)
    over = len(t) > row['most']
    print(n, len(t), 'OVER' if over else '', 'w h d', np.round(size, 1).tolist(), 'plan', row['size'], 'wrong', wrong, 'loose', loose[:4], flush=True)
    ok = ok and not (over or wrong or loose)
sys.exit(not ok)

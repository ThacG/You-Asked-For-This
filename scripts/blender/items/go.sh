#!/usr/bin/env bash
# go.sh <batch>... builds batches and puts their comparisons side by side, at half size, in shots/both.jpg
cd "$(dirname "$0")/../../.."; S=assets/.local/Items/shots
for b in "$@"; do set -- $b; python scripts/blender/items/make.py $b 2>&1 | grep -v "Info\|Deprec\|use_nodes\|Blender\|^$\|OptiX\|compare.jpg\|baked in"; cp $S/compare.jpg $S/c_$1.jpg; L="$L $1"; done
python - $L <<'P'
import sys, cv2, numpy as np
im = [cv2.imread(f"assets/.local/Items/shots/c_{b}.jpg") for b in sys.argv[1:]]
h = max(i.shape[0] for i in im)
im = [np.vstack([i, np.full((h-i.shape[0], i.shape[1], 3), 200, "uint8")]) for i in im]
cv2.imwrite("assets/.local/Items/shots/both.jpg", cv2.resize(np.hstack(im), None, fx=.52, fy=.52, interpolation=cv2.INTER_AREA))
P

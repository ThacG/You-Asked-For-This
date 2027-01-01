#!/usr/bin/env bash
# go.sh <batch>... builds batches and puts their comparisons side by side, at half size, in shots/both.jpg
cd "$(dirname "$0")/../../.."; S="$(git rev-parse --path-format=absolute --git-common-dir)/../assets/.local/Items/shots"
for b in "$@"; do python scripts/blender/items/make.py $b 2>&1 | grep -v "Info\|Deprec\|use_nodes\|Blender\|^$\|OptiX\|compare.jpg\|baked in"; cp "$S/compare.jpg" "$S/c_${b%% *}.jpg"; L="$L ${b%% *}"; done
python - "$S" $L <<'P'
import sys, cv2, numpy as np
im = [cv2.imread(f"{sys.argv[1]}/c_{b}.jpg") for b in sys.argv[2:]]
h = max(i.shape[0] for i in im)
im = [np.vstack([i, np.full((h-i.shape[0], i.shape[1], 3), 200, "uint8")]) for i in im]
cv2.imwrite(sys.argv[1]+"/both.jpg", cv2.resize(np.hstack(im), None, fx=.52, fy=.52, interpolation=cv2.INTER_AREA))
P

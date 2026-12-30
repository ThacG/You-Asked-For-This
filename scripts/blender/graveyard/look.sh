#!/bin/sh
# One picture: the comparison of a model, and the model from two more sides. sh look.sh Chapel [height]
cd "$(dirname "$0")"; S=../../../assets/.local/CapsuleRun/Graveyard/shots; H=${2:-14}
python go.py --compare $1 > /dev/null; python go.py --look -70 $H $1 > /dev/null; cp $S/turned.jpg $S/t1.jpg; python go.py --look 150 $H $1 > /dev/null
python - $S <<'P'
import sys, cv2, numpy as np
a = [cv2.imread(f"{sys.argv[1]}/{f}.jpg") for f in ("compare", "t1", "turned")]
a[0] = a[0][:380, :a[0].shape[1]//2]
a = [cv2.resize(i, (round(i.shape[1]*400/i.shape[0]), 400), interpolation=cv2.INTER_AREA) for i in a]
cv2.imwrite(f"{sys.argv[1]}/x.jpg", np.hstack(a), [cv2.IMWRITE_JPEG_QUALITY, 88])
P

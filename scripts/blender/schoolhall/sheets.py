"""One contact sheet of the proofs, three models high: python sheets.py <scratch folder>"""
import sys
from pathlib import Path
import cv2
import numpy as np
from go import OUT, book
names = list(book['models'])
for part in range(0, len(names), 4):
    cards = [cv2.resize(cv2.imread(str(OUT / 'review' / (n + '.jpg'))), None, fx=.5, fy=.5, interpolation=cv2.INTER_AREA) for n in names[part:part + 4]]
    cv2.imwrite(str(Path(sys.argv[1]) / f'sh_{part // 4}.jpg'), np.vstack(cards))

"""Contact sheets of the proofs, three models high: python sheets.py <scratch folder> [names]"""
import sys
import cv2
import numpy as np
from go import OUT, book
names = sys.argv[2:] or list(book['models'])
for part in range(0, len(names), 3):
    cards = [cv2.resize(cv2.imread(str(OUT / 'review' / (n + '.jpg'))), None, fx=.55, fy=.55, interpolation=cv2.INTER_AREA) for n in names[part:part + 3]]
    cv2.imwrite(f'{sys.argv[1]}/hh_{part // 3}.jpg', np.vstack(cards))

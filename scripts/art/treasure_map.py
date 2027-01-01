"""Cuts the empty parchment of the treasure map out of its magenta background: assets/ui/OfficeMap.png.

    python scripts/art/treasure_map.py assets/.local/Drawn/Sheet_TreasureMap.png

The picture was drawn from assets/previews/Concept_TreasureMap_A.png with everything taken off that the game draws itself: rooms,
cross, markers and words. Also copies it into Studio's own folder for tests. Uploads nothing.
"""
import shutil
import sys
from pathlib import Path

import cv2
import numpy as np

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))


def cut(source, wide=1024):
    image = cv2.imread(str(source)).astype(np.float32)
    blue, green, red = image[..., 0], image[..., 1], image[..., 2]
    pink = np.clip((np.minimum(blue, red) - green) / 255, 0, 1)       # 1 on the background, about 0 on paper
    alpha = np.clip(1 - (pink - .06) / .72, 0, 1)
    for channel in (0, 2):                                            # the background's colour goes out of the soft edge
        image[..., channel] = np.clip((image[..., channel] - 255 * (1 - alpha)) / np.maximum(alpha, .05), 0, 255)
    image[..., 1] = np.clip(green / np.maximum(alpha, .05), 0, 255)
    count, labels, stats, _ = cv2.connectedComponentsWithStats((alpha > .5).astype(np.uint8))
    sheet = labels == 1 + int(np.argmax(stats[1:, cv2.CC_STAT_AREA]))  # only the sheet, no specks
    near = cv2.dilate(sheet.astype(np.uint8), np.ones((5, 5)))
    alpha *= near
    full = np.dstack([image, alpha * 255])
    ys, xs = np.where(alpha > .02)
    full = full[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    full[..., :3] *= full[..., 3:] / 255
    size = (wide, round(full.shape[0] * wide / full.shape[1]))
    full = cv2.resize(full, size, interpolation=cv2.INTER_AREA)
    clear = full[..., 3:] < 2
    full[..., :3] = full[..., :3] * 255 / np.maximum(full[..., 3:], 1)
    full[..., :3] = np.where(clear, (60, 96, 140), full[..., :3])      # no dark fringe when Roblox scales it
    return np.clip(full, 0, 255).astype(np.uint8)


if __name__ == "__main__":
    out = ROOT / "assets/ui/OfficeMap.png"
    sheet = cut(sys.argv[1])
    cv2.imwrite(str(out), sheet)
    print(out.name, sheet.shape[1], "x", sheet.shape[0])
    from studio_folder import textures
    shutil.copy(out, textures() / out.name)

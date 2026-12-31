"""The stone of the cavern where it is flat: behind the rock of the walls and on the floor. Both repeat without a seam.

python scripts/materials/cave.py assets/.local/CapsuleRun/Foam
"""
import sys
from pathlib import Path

import cv2
import numpy as np

PHOTOS = Path(__file__).resolve().parents[2] / "assets/.local/Materials"


def stone(photo, tint, light, contrast, damp=0.0):
    pic = cv2.resize(cv2.imread(str(PHOTOS / f"{photo}_diff.jpg")), (1024, 1024), interpolation=cv2.INTER_AREA).astype(np.float32) / 255
    # Broad stains of the photo repeat visibly over a whole hall, so most of them go.
    broad = cv2.GaussianBlur(cv2.copyMakeBorder(pic, 256, 256, 256, 256, cv2.BORDER_WRAP), (0, 0), 70)[256:-256, 256:-256]
    grain = (pic / np.maximum(broad, .02)).mean(2, keepdims=True)
    colour = np.array([int(tint[i:i + 2], 16) / 255 for i in (4, 2, 0)], np.float32)
    own = pic / np.maximum(pic.mean((0, 1)), .02)
    out = colour * light * (.6 + .4 * own) * grain ** contrast
    if damp:  # the low places are darker, as if water stood in them
        high = cv2.imread(str(PHOTOS / f"{photo}_disp.jpg"), 0).astype(np.float32)
        high = cv2.resize(high, (1024, 1024), interpolation=cv2.INTER_AREA)
        out *= 1 - damp * np.clip((high.mean() - high) / (high.std() * 2), 0, 1)[..., None]
    return (np.clip(out, 0, 1) * 255).astype(np.uint8)


if __name__ == "__main__":
    cv2.imwrite(sys.argv[1] + "/PlaceSurfaceCavernWall.png", stone("rock_face_03", "8A6E58", 1, 1.3))
    cv2.imwrite(sys.argv[1] + "/PlaceSurfaceCavernFloor.png", stone("sandstone_cracks", "7A5F4C", 1, 1.9, .08))

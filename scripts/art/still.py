"""Makes the steel-blue second picture of every sheet on the maps, for the moment the lunch break stops time there (see client/Still.luau).

    python scripts/art/still.py            every staged sheet that has none yet, and takes away those whose sheet is gone

Run it after staging and before upload.py. Sheet-Beach_1-123.png gives Still-Beach_1-123.png, half as big. Gear and the lobby are left
out. Needs cv2."""
import pathlib
import re
import sys
from concurrent.futures import ProcessPoolExecutor

ROOT = pathlib.Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT / "scripts"), str(ROOT / "maps/BossDeskLobby")]
from studio_folder import textures

LEFT = re.compile(r"^Sheet-(Gear|Tutorial|Offices?|Film|Boss|Shell)_?")
WIDE = 512
RAMP = [(0.0, (8, 15, 32)), (0.35, (36, 60, 94)), (0.7, (96, 132, 170)), (1.0, (204, 226, 244))]   # shade: colour, red first


def one(pair):
    import cv2
    import numpy as np
    source, target = pair
    picture = cv2.imread(str(source), cv2.IMREAD_UNCHANGED)
    picture = cv2.resize(picture, (min(WIDE, picture.shape[1]), min(WIDE, picture.shape[0])), interpolation=cv2.INTER_AREA)
    shade = cv2.cvtColor(picture[:, :, :3], cv2.COLOR_BGR2GRAY).astype(np.float32) / 255
    shade = np.clip((shade - 0.45) * 1.18 + 0.47, 0, 1)
    at = [s for s, _ in RAMP]
    new = np.stack([np.interp(shade, at, [c[i] for _, c in RAMP]) for i in (2, 1, 0)], axis=2).astype(np.uint8)
    if picture.shape[2] == 4:
        new = np.dstack([new, picture[:, :, 3]])
    cv2.imwrite(str(target), new, [cv2.IMWRITE_PNG_COMPRESSION, 7])


def main():
    home = textures("doubleg_run")
    want = {f.name.replace("Sheet-", "Still-", 1): f for f in home.glob("Sheet-*.png") if not LEFT.match(f.name)}
    want |= {"Still-" + f.name: f for f in home.glob("CreaturePalette[0-9]*.png")}
    for old in home.glob("Still-*.png"):
        if old.name not in want:
            old.unlink()
    todo = [(f, home / n) for n, f in want.items() if not (home / n).exists()]
    with ProcessPoolExecutor(6) as pool:
        list(pool.map(one, todo, chunksize=8))
    print(len(want), "sheets,", len(todo), "made now")


if __name__ == "__main__":
    main()

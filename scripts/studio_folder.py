"""Finds the content folder of the Roblox Studio on this computer. Import `textures`, or run it to print the path.

Studio updates move to a new version folder, and the registry only follows at the next start, so the newest folder that holds the
program is the right one. The preview files have to be staged again after every update.
"""
import os
import pathlib


def textures(folder="doubleg_run"):
    versions = pathlib.Path(os.environ["LOCALAPPDATA"]) / "Roblox/Versions"
    studios = sorted(versions.glob("*/RobloxStudioBeta.exe"), key=lambda f: f.stat().st_mtime)
    assert studios, "Roblox Studio is not installed"
    home = studios[-1].parent / "content/textures" / folder
    home.mkdir(parents=True, exist_ok=True)
    return home


if __name__ == "__main__":
    print(textures().as_posix())

"""Where the files outside Git are. They lie in the main folder, also when a script runs from a worktree."""
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def main():
    try:
        found = subprocess.run(["git", "rev-parse", "--path-format=absolute", "--git-common-dir"], cwd=ROOT, capture_output=True, text=True).stdout.strip()
    except OSError:
        found = ""
    return Path(found).parent if found else ROOT


MAIN = main()
LOCAL = MAIN/"assets/.local"

"""The optional modules of this computer, ServerScriptService.Extras. They are not in the repository, and the game runs without them.

    python scripts/publish/extras.py project scripts/publish/run.project.json   prints the project to build: the same one, or a copy beside it with the modules
    python scripts/publish/extras.py folder                                     prints where they lie, or nothing
"""
import json
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]


def folder():
    for root in (ROOT, *ROOT.parents):  # a worktree lies inside the main folder, which has them
        place = root / "assets/.local/Lore/src"
        if place.is_dir() and any(place.glob("*.luau")):
            return place
    return None


def project(path):
    path, place = pathlib.Path(path), folder()
    if not place:
        return path
    data = json.loads(path.read_text(encoding="utf-8"))
    data["tree"]["SSS"]["Extras"] = {"$path": place.as_posix()}
    out = path.with_name(path.name.replace(".project.json", ".packed.project.json"))  # ignored by Git, and pack.sh takes it away again
    out.write_text(json.dumps(data), encoding="utf-8")
    return out


if __name__ == "__main__":
    if sys.argv[1:2] == ["project"] and len(sys.argv) == 3:
        print(project(sys.argv[2]).as_posix())
    elif sys.argv[1:] == ["folder"]:
        print(folder() or "")
    else:
        sys.exit(__doc__)

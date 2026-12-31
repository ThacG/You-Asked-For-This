"""python scripts/blender/finds/go.py [names] [--build] [--bake] [--look] [--check]"""
import json
import os
from pathlib import Path
import subprocess
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
OUT = ROOT / "assets/.local/CapsuleRun/Finds"
BOOK = json.loads((ROOT / "assets/quality/Finds.json").read_text())["models"]


def main():
    flags = {a for a in sys.argv[1:] if a.startswith("--")} or {"--build", "--bake", "--look", "--check"}
    names = [n for n in sys.argv[1:] if n not in flags] or list(BOOK)
    os.environ.update(BOSSDESK=OUT.relative_to(ROOT).as_posix(), PROP_BOOK="Finds")
    def run(*args):
        subprocess.run(args, cwd=ROOT, check=True)
    if "--build" in flags:
        run("bash", "scripts/blender/boss_desk/make.sh", "build", "../finds/pieces.py", *names)
        log = (OUT / "logs" / ("pieces"+names[0]+".log")).read_text(errors="replace")
        for n in names:
            if "MODEL "+n+" " not in log:
                raise RuntimeError(log[-1300:])
            row = json.loads((OUT / "models" / (n+".json")).read_text())
            w,d,h = BOOK[n]["size"]
            if max(abs(x-y) for x,y in zip(row["size"],(w,h,d)))>.002 or abs(row["centre"][1]-h/2)>.002:
                raise ValueError((n,row["size"],row["centre"]))
    if "--bake" in flags:
        run(sys.executable, "scripts/materials/bake.py", "Finds", *names)
    if "--look" in flags:
        (OUT / "shots").mkdir(parents=True, exist_ok=True)
        for i in range(0,len(names),5):
            group = names[i:i+5]
            run(sys.executable, HERE.parent / "creatures/show.py", group[0], "--turns", "16,92,182,-69", "--px", "320", *group)
    if "--check" in flags:
        # Scope the check to these props. The global CLI also writes the game's hold list.
        sys.path.insert(0, str(ROOT / "scripts/quality"))
        import gate
        failed = False
        for name in names:
            status, mark, faults, target = gate.state("Finds", name)
            print(status, name, mark, "of", target, *faults)
            failed |= status != "PASS"
        raise SystemExit(int(failed))


if __name__ == "__main__":
    main()

# Boss's Desk lobby build

Rebuilds the lobby in a private local place. The [brief](../../docs/maps/BossDeskLobby/BRIEF.md) holds the design and the measured results. Nothing here uploads or touches the cloud place.

"Draft Python" below means the Python inside the Draft Pro folder, which has NumPy and Pillow. All generated files go to `assets/.local/BossDesk`, which is outside Git.

| Step | Command | Result |
| --- | --- | --- |
| 1 | `python build_plan.py`, then `draft check draft.json --clearance 6 --no-jump` | Layout and collision in `draft.json`. Expect no errors or warnings. |
| 2 | `bash scripts/blender/boss_desk/make.sh all` | 77 models. Takes about 75 seconds with five Blender processes. |
| 3 | Draft Python: `scripts/blender/boss_desk/textures.py <folder>` and `palette.py <folder>`, where the folder is `assets/.local/BossDesk/textures` | Wood, cork, desk, sky, city and the shared colour palette |
| 4 | Put the ten MP3 files in `assets/.local/BossDesk/audio` | Sound. They come from the ElevenLabs flow "Boss's Desk lobby audio". The names are in [SoundIds](../../src/lobby/shared/SoundIds.luau). |
| 5 | For `vfx/CapsuleLaunch` and `vfx/DeskLife`: `flare bake`, `flare preview`, then `flare install <effect> --preview` | Effect installers in each `build` folder |
| 6 | Draft Python: `dress.py` | Copies everything into Studio's content folder and prints one line of Luau |
| 7 | Open `assets/.local/BossDesk/BossDesk_Lab.rbxlx` and run the printed line in Edit mode | The finished lobby with room code, lighting and both effects. Save the place. |

## What to repeat after a change

| Change | Repeat |
| --- | --- |
| One model | `make.sh build <file.py> <Model>`, then steps 6 and 7 |
| Position of a model | Edit `dress.py`, then steps 6 and 7 |
| Floors, stairs or collision | Edit `build_plan.py`, not `draft.json`. Then steps 1, 6 and 7. |
| Lighting | Steps 6 and 7 |
| Room code only | Draft Python: `dress.py code`, then step 7. It replaces only the lobby scripts. |
| Effect code | `flare install` from step 5, then steps 6 and 7 |

## Good to know

- `make.sh view <name> <spacing> <turn> <models>` renders models for review. Set `BOSSDESK=<folder>` to build somewhere else.
- After the saved place is reopened, Edit mode shows flat surfaces until step 7 runs again. Play mode restores them by itself.
- A Studio update moves the content folder. Repeat the `flare preview` part of step 5, then steps 6 and 7.
- Other computers and players see nothing until the files are uploaded and the asset IDs are swapped in.
- `labels.luau` and `label_plan.py` were for reviewing the plain layout only.

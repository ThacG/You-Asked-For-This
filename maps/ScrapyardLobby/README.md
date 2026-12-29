# Scrapyard Launchpad build

Rebuilds the lobby in a private local place. The [brief](../../docs/maps/ScrapyardLobby/BRIEF.md) holds the design and the measured results. Nothing here uploads or touches the cloud place.

This lobby was dropped. The shared room code in `src/lobby` now belongs to the [Boss's Desk](../BossDeskLobby/README.md), so check out commit 0c59dfd before rebuilding this one.

Use the Python inside the Draft Pro folder, which has NumPy and Pillow. Run Blender scripts one at a time.

| Step | Command or file | Result |
| --- | --- | --- |
| 1 | `scripts/blender/scrapyard_lobby/capsules.py` and `props.py` in headless Blender | Models and textures in `assets/.local/Scrapyard/models` |
| 2 | `stage.py <models folder>` | Local `.mesh` files in Studio's content folder, and `models.json` |
| 3 | `sky.py <folder>`, then copy the three images to `textures/doubleg_scrapyard` in Studio's content folder | Sunset sky |
| 4 | `import_models.py` | Draft copies of the models |
| 5 | `build_plan.py`, then `draft check draft.json --clearance 6 --no-jump` | `draft.json`. Expect no errors or warnings. |
| 6 | `draft export draft.json --out out/draft.import.luau` and `studio_assets.py` | Installers in `out` |
| 7 | `flare preview PodLaunch` and `flare install PodLaunch --preview --out PodLaunch/build/flare-preview.luau`, from the `vfx` folder | Launch effect installer |
| 8 | `build_lab.py` | A fresh lab place. It overwrites the old lab file, so close that place first. |
| 9 | In Studio Edit mode, run the sources in `ServerStorage.LabBuild` in this order: assets, map, light, effect | The finished lobby. Save the place. |

Edit `build_plan.py`, not `draft.json`. After a layout change, repeat steps 5, 6, 8 and 9.

The models, sky and effect images are local files. A Studio update moves the content folder, so repeat steps 2, 3 and 7 afterwards. Other computers and players see nothing until the files are uploaded and the asset IDs are swapped in.

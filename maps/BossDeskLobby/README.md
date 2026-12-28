# Boss's Desk plain layout

The [brief](../../docs/maps/BossDeskLobby/BRIEF.md) holds the design. This is simple blocks only, with no uploads and no link to the cloud place.

1. `python build_plan.py` writes `draft.json` and prints the distances. Edit this file, not `draft.json`.
2. `draft check draft.json --clearance 6 --no-jump`. Expect no errors or warnings.
3. `draft shot out/plan_view.json --cams plan --out out/stills`, then `label_plan.py out/stills/plan.png <output.png>` with the Python inside the Draft Pro folder.
4. `draft export draft.json --out out/draft.import.luau`.
5. In the private place `assets/.local/BossDesk/BossDesk_Lab.rbxlx`, run the export and then `labels.luau` in Edit mode. The labels are for review only.

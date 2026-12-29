# You Asked For This!

A cooperative contract game for 1 to 4 players. Your crew picks a capsule, flies to an absurd contract, grabs loot, finishes the job and gets back before closing time. Then you vote: return and bank it, or go deeper.

## Play the capsule run

This is the current direction. Build it with `rojo build run.project.json -o Run.rbxlx`, open the file in Studio and press Play. The [test page](docs/testing/CAPSULE_RUN_TEST.md) explains the controls and what has been checked. The [plan](docs/plans/CAPSULE_RUN.md) explains how it works.

## Play the first prototype

The default Rojo project is still the older single-round supermarket. Its green block is the way out. The capsule run will replace it once Thac approves the loop.

1. In a fresh private baseplate with the Rojo 7 plugin, run `rojo serve` from this folder and connect Studio. Alternatively build with `rojo build -o Shift.rbxlx` and open the place.
2. Press Play. Follow the HUD, use the bird prompt and get back to the green block. Test again with two clients and the touch emulator.
3. Run `lua5.4 tests/contracts.lua` from the repository root. The pure module supports standard Lua. The CI check parses the source and exercises round rules. Roblox physics, inputs and replication still need Studio.

The server owns the clock, proximity checks and result. A five-second interval separates shifts. The prototype cycles through 16 configurations, including two objective labels with the same capture mechanic. It has one greybox supermarket and no persistence, backend secrets, AI requests or automatic publishing.

See [design](docs/DESIGN.md), [production checklist](docs/QA.md) and [asset guide](docs/ASSETS.md).
For source models and Studio exports, follow the [Blender setup and handoff](docs/BLENDER_SETUP.md).

## DoubleG development

Start with the [repository instructions](AGENTS.md), [current progress](docs/ai/CURRENT_STATE.md) and [workstation guide](docs/DEVELOPMENT_SETUP.md). Agents taking over read the [handoff](docs/ai/HANDOVER.md). See [art direction](docs/ART_DIRECTION.md), [maps](docs/MAP_WORKFLOW.md), [meshes](docs/ASSET_PIPELINE.md), [animation](docs/ANIMATION_WORKFLOW.md) and [effects](docs/VFX_WORKFLOW.md). The [private elevator rehearsal](tests/elevator/README.md) is separate from the supermarket and the default Rojo project.

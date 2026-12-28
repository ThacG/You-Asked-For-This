# You Asked For This!

A cooperative contract game. Catch the bird at the far end of the supermarket and return to the green elevator before closing time. Red sends you back. One teammate can extract for everyone, including a teammate waiting in the lift.

## Play the first test floor

1. In a fresh private baseplate with the Rojo 7 plugin, run `rojo serve` from this folder and connect Studio. Alternatively build with `rojo build -o Shift.rbxlx` and open the place.
2. Press Play. Follow the HUD, use the bird prompt and get back to the lift. Test again with two clients and the touch emulator.
3. Run `lua5.4 tests/contracts.lua` from the repository root. The pure module supports standard Lua. The CI check parses the source and exercises round rules. Roblox physics, inputs and replication still need Studio.

The server owns the clock, proximity checks and result. A five-second interval separates shifts. The prototype cycles through 16 configurations, including two objective labels with the same capture mechanic. It has one greybox supermarket and no persistence, backend secrets, AI requests or automatic publishing.

See [design](docs/DESIGN.md), [production checklist](docs/QA.md) and [asset guide](docs/ASSETS.md).
For source models and Studio exports, follow the [Blender setup and handoff](docs/BLENDER_SETUP.md).

## DoubleG development

Start with the [repository instructions](AGENTS.md), [current progress](docs/ai/CURRENT_STATE.md) and [workstation guide](docs/DEVELOPMENT_SETUP.md). Agents taking over read the [handoff](docs/ai/HANDOVER.md). See [art direction](docs/ART_DIRECTION.md), [maps](docs/MAP_WORKFLOW.md), [meshes](docs/ASSET_PIPELINE.md), [animation](docs/ANIMATION_WORKFLOW.md) and [effects](docs/VFX_WORKFLOW.md). The [private elevator rehearsal](tests/elevator/README.md) is separate from the supermarket and the default Rojo project.

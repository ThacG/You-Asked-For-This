# Tasks

Statuses: Planned, In progress, Implemented, Tested, Blocked. Use Tested only with recorded evidence.

## Roadmap

Order set by Thac on 29 December 2026. Tool setup is complete.

1. Visual identity and lobby concept art. **Current.**
2. Lobby greybox and player flow
3. Room capsules and matchmaking, with a teleport to the real game
4. Modular Blender environment assets
5. Production-quality lobby
6. Production supermarket map
7. Chicken and dinosaur models
8. Animations, cinematics and VFX
9. Progression, rewards and cosmetics
10. Multiplayer optimisation and testing. Critical before release.

## Backlog

| Priority | Task | Status | Notes |
| --- | --- | --- | --- |
| 1 | Lobby brief and concept art | In progress | Version 1 was too simple. Thac rejected versions 1 and 2. Version 3 has several room capsules and no lift. Four illustrated takes are waiting to be drawn. See the [brief](../maps/DispatchLobby/BRIEF.md). |
| 1 | Lobby greybox | Blocked | Needs a chosen version 3 take and a new layout |
| 3 | Playtest the supermarket with two clients | Planned | Deferred by Thac. Follow [QA](../QA.md). Include simultaneous catches, disconnects and resets. |
| 2 | Touch, small-screen and low-end checks | Planned | Supermarket and elevator lab |
| 3 | Set the server size to 6 | Planned | Deferred by Thac. Players.MaxPlayers read 60 in the cloud place, but the design is 1 to 6. Change it in the experience settings. |
| 2 | Place the toolbox in the game | Planned | Use Box collision. See its [card](../assets/DG_MaintenanceToolbox_01.md). |
| 2 | Two-client elevator rehearsal | Planned | One-client pass recorded in [current state](CURRENT_STATE.md) |
| 2 | Align Rojo versions | Planned | CLI 7.7.0, Studio plugin 7.8.1 |
| 3 | Pin Selene and StyLua for the repository | Planned | Rokit shims exist, but no project manifest lists the tools |
| 3 | Correct the toolbox status light | Planned | Emission shifts mint towards cyan |
| 3 | Contract blank entry in the lift | Planned | See [design](../DESIGN.md) |
| 3 | Replacement maps | Planned | Follow the [map workflow](../MAP_WORKFLOW.md) |
| Done | Contract rules and catalogue | Tested | 16 configurations pass in Lua 5.4 |
| Done | Supermarket greybox round | Implemented | No multiplayer evidence yet |
| Done | Asset Studio setup and first asset | Tested | Doctor, generation, Showcase, export and verification |
| Done | Respawn and fall recovery | Tested | One client in a local copy, before and after the fix. Two clients untested. |
| Done | Git LFS for .blend, .fbx and PNG files under assets | Implemented | DoubleGLiftPanel committed and pushed. |

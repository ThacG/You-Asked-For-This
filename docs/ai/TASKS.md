# Tasks

Statuses: Planned, In progress, Implemented, Tested, Blocked. Use Tested only with recorded evidence.

| Priority | Task | Status | Notes |
| --- | --- | --- | --- |
| 1 | Playtest the supermarket with two clients | Planned | Follow [QA](../QA.md). Include simultaneous catches, disconnects and resets. |
| 2 | Touch, small-screen and low-end checks | Planned | Supermarket and elevator lab |
| 2 | Set the server size to 6 | Planned | Players.MaxPlayers read 60 in the cloud place, but the design is 1 to 6. Change it in the experience settings. |
| 2 | Place the toolbox in the game | Planned | Use Box collision. See its [card](../assets/DG_MaintenanceToolbox_01.md). |
| 2 | Two-client elevator rehearsal | Planned | One-client pass recorded in [current state](CURRENT_STATE.md) |
| 2 | Align Rojo versions | Planned | CLI 7.7.0, Studio plugin 7.8.1 |
| 3 | Pin Selene and StyLua for the repository | Planned | Rokit shims exist, but no project manifest lists the tools |
| 3 | Correct the toolbox status light | Planned | Emission shifts mint towards cyan |
| 3 | Contract blank entry in the lift | Planned | See [design](../DESIGN.md) |
| 3 | Lobby and replacement maps | Planned | Follow the [map workflow](../MAP_WORKFLOW.md) |
| Done | Contract rules and catalogue | Tested | 16 configurations pass in Lua 5.4 |
| Done | Supermarket greybox round | Implemented | No multiplayer evidence yet |
| Done | Asset Studio setup and first asset | Tested | Doctor, generation, Showcase, export and verification |
| Done | Respawn and fall recovery | Tested | One client in a local copy, before and after the fix. Two clients untested. |
| Done | Git LFS for .blend, .fbx and PNG files under assets | Implemented | DoubleGLiftPanel committed. Nothing pushed yet. |

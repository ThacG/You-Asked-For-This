# Tasks

Statuses: Planned, In progress, Implemented, Tested, Blocked. Use Tested only with recorded evidence.

| Priority | Task | Status | Notes |
| --- | --- | --- | --- |
| 1 | Export DG_MaintenanceToolbox_01 | Blocked | Waiting on Thac to press Export in the lab window |
| 1 | Verify the exported toolbox | Planned | Size, triangles, maps, asset IDs, owner and loading. Follows the export. |
| 1 | Close the respawn extraction shortcut | Planned | Found by reading Shift.server.lua. Characters respawn inside the lift zone, so resetting after a catch should win at once. Reproduce it first. Teammates waiting in the lift are allowed by design, so confirm the intended rule. |
| 1 | Playtest the supermarket with two clients | Planned | Follow [QA](../QA.md). Include simultaneous catches, disconnects and resets. |
| 2 | Touch, small-screen and low-end checks | Planned | Supermarket and elevator lab |
| 2 | Check falling off the market floor | Planned | The floor sits above the cloud place's Baseplate. A fallen player may be stuck until the next round. |
| 2 | Two-client elevator rehearsal | Planned | One-client pass recorded in [current state](CURRENT_STATE.md) |
| 2 | Align Rojo versions | Planned | CLI 7.7.0, Studio plugin 7.8.1 |
| 2 | Agree Git LFS patterns, then commit DoubleGLiftPanel | Blocked | Needs a decision from Thac or Mint |
| 3 | Pin Selene and StyLua for the repository | Planned | Rokit shims exist, but no project manifest lists the tools |
| 3 | Correct the toolbox status light | Planned | Emission shifts mint towards cyan |
| 3 | Contract blank entry in the lift | Planned | See [design](../DESIGN.md) |
| 3 | Lobby and replacement maps | Planned | Follow the [map workflow](../MAP_WORKFLOW.md) |
| Done | Contract rules and catalogue | Tested | 16 configurations pass in Lua 5.4 |
| Done | Supermarket greybox round | Implemented | No multiplayer evidence yet |
| Done | Asset Studio setup and first asset | Tested | Doctor, generation, plugin Library and Showcase |

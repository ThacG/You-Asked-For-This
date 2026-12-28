# Tasks

Statuses: Planned, In progress, Implemented, Tested, Blocked. Use Tested only with recorded evidence.

## Roadmap

Order set by Thac on 29 December 2026. Tool setup is complete.

1. Visual identity and lobby concept art. **Current.** The Scrapyard lobby was built and dropped. Thac chose concept v4A, the Boss's Desk.
2. Lobby greybox and player flow. The plain layout is built and waits for Thac's approval.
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
| 1 | New lobby concept images | Implemented | Thac chose v4A, the Boss's Desk |
| 1 | New lobby brief, then plain layout | In progress | [Brief](../maps/BossDeskLobby/BRIEF.md) approved. Plain layout walked by one client and waiting for approval. Each needs Thac's approval before the next step |
| 1 | Room rules and teleport | Planned | Host, player limit, friends-only, leave, then teleport to the game. Extend RoomService. |
| 2 | Lobby on phones, with several players and with reduced motion | Planned | One desktop client only so far |
| 2 | Lobby sound | Planned | No audio exists yet. Use ElevenLabs. |
| 3 | Split Shift.server.lua into services | Planned | Matches the lobby code layout. Do it as its own change with the contract tests. |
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

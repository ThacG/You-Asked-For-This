# Current state · 29 December 2026

## Current playable

One server-built supermarket, one capture mechanic and 16 deterministic combinations of objective label, bird, hazard and timer. Extraction by one player can complete the contract for the group. The design backlog and blank-entry proposal are future work. The Scrapyard Launchpad lobby exists only in a private local place and was dropped by Thac.

| Area | Status |
| --- | --- |
| Contract catalogue and round rules | Tested outside Roblox, 16 configurations |
| Server round loop, prompts, hazard and extraction | Implemented and synced to the cloud place. One client tested catching, extraction, reset, respawning and falling. No multiplayer test. |
| HUD | Implemented as one status label. Touch layout untested. |
| Elevator interaction with animation and effects | One-client test passed in the private lab. Not part of the game. |
| [Scrapyard lobby](../maps/ScrapyardLobby/BRIEF.md) space, models and launch effect | Runtime tested with one desktop client in the private lab. All five capsules launched and reset, two overlapped, and a launch pressed from off the deck was refused. Not uploaded and not in the cloud place. |
| [Boss's Desk lobby](../maps/BossDeskLobby/BRIEF.md) plain layout | Runtime tested with one desktop client in a private place on 29 December 2026. Blocks only, waiting for Thac's approval. |
| Lobby room rules and teleport | Not built. The console only has a Studio test button. |
| Contract selection, inventory, NPCs, progression, rewards, moderation, analytics | Planned only |

The cloud place contains the synced scripts, a Baseplate, a SpawnLocation and lighting. The market is built at runtime. Open problems are in [tasks](TASKS.md).

## Private tool rehearsal

The local DoubleG Elevator Interaction Test is isolated from Rojo. See [run instructions](../../tests/elevator/README.md), [QA](../QA.md) and [setup](../DEVELOPMENT_SETUP.md). Generated art, temporary IDs, workstation previews, vendor payloads and the private place stay out of the default build.

| Area | Evidence |
| --- | --- |
| Blender 5.2 LTS and rust-blender-mcp 0.7.0 | Guarded doctor and live scene query passed. A scratch session exported and reimported a 12-triangle cube and 11-mesh, 7,072-triangle panel. |
| Roblox Studio 0.751 and Studio MCP | Local Baseplate targeted by session ID. Created DG_ImportTests, ran Play, inspected client and server, captured a recording, stopped and saved locally. Production place untouched. |
| Rojo 7.7.0 | Existing server returned the expected project on 34872. Default build succeeded. The three script lengths in the cloud place match the source. A live source edit reached the cloud place. The Studio plugin is 7.8.1, so align the versions. |
| Draft Pro 1.0.5 | Corrected a 0.2-stud trim collision. The 44-piece fixture passed checks, with an open 23.16-stud sightline and two-view sheet. Imported the room, pulled one gauge and applied one colour edit with no deletions. FBX study retained 7,072 triangles. |
| Roblox Anim Studio 0.8.3 | Companion on 3078. R6/R15 self-tests, standard R15 press and direct take passed. Generated RBXMX, contact sheets, lint reports and video. Client marker observed on R15. |
| Flare 1.8.1 | Activated locally. One 128 × 128 mask and 128-triangle double-sided wave baked. Preview install, removal and reinstall verified. Client cleanup and mint confirmation observed. |
| Roblox Asset Studio 0.8.3 | Doctor reported 16 passes and no failures. Companion on 3077, plugin paired, Codex signed in, Open Cloud export configured for the studio group. [Toolbox](../assets/DG_MaintenanceToolbox_01.md) generated once, showcased, exported to the studio group and verified in the lab. |
| Source checks | Lua 5.4 parsed the existing source and passed all 16 contract cases. Selene found zero errors and 12 existing warnings in src. The isolated lab Luau passed Selene and StyLua. |

A single client triggered the real prompt. A distant request failed, one of two immediate requests succeeded, and the door and display reset. Tested walking away, character reload and interrupting playback. The private demo uses a fixed R15 stance and a server clock. The panel measured 1.286 × 2.857 × 0.357 studs and the cube measured 4 × 4 × 4 using an explicit local FBX conversion. The base-colour atlas rendered correctly. Full panel PBR and native importer defaults remain unverified.

## Next milestone

Rehearse with two actual clients, then touch emulation and low-end hardware. Verify simultaneous requests, camera clearance, cancellation, scaled avatars, streaming, plugin previews and performance before considering transfer. Keep the test isolated. Open Cloud is configured for Asset Studio exports. The toolbox is the only recorded upload. The game has not been published. See [handoff](HANDOVER.md) for the current step. The private mesh URLs are version-specific and need restaging after Studio updates. Draft is still installed under Downloads. Preserve its folder until a planned relocation.

# Tasks

Statuses: Planned, In progress, Implemented, Tested, Blocked. Use Tested only with recorded evidence.

## Roadmap

Order set by Thac on 29 December 2026. Tool setup is complete.

1. Visual identity and lobby concept art. Done. The Scrapyard lobby was built and dropped. Thac chose concept v4A, the Boss's Desk.
2. Lobby greybox and player flow. Done. Thac approved the plain layout.
3. Room capsules and matchmaking, with a teleport to the real game. **Current.** The capsule run works in a private place. The generated shop, the chicken and the dinosaur are playable. Thac's second playtest passed. Players now write the contract themselves and get surprised on the job, in two places with two monsters, which waits for Thac to play it.
4. Modular Blender environment assets
5. Production-quality lobby. Built in a private place and waiting for Thac's review.
6. Production supermarket map
7. Chicken and dinosaur models
8. Animations, cinematics and VFX
9. Progression, rewards and cosmetics
10. Multiplayer optimisation and testing. Critical before release.

## Backlog

| Priority | Task | Status | Notes |
| --- | --- | --- | --- |
| 1 | The 12 changes after the first playtest | Tested | One player. See the [handover](HANDOVER.md). Waits for Thac to publish and play. |
| 1 | Pick a party panel | Blocked | [A, B or C](../ui/PARTY_CONCEPTS.md), Thac chooses |
| 1 | New lobby concept images | Implemented | Thac chose v4A, the Boss's Desk |
| 1 | Boss's Desk lobby | Tested | [Built](../maps/BossDeskLobby/BRIEF.md) with one desktop client in a private place. Waiting for Thac's review. Uploading needs a separate yes. |
| 1 | penui setup and UI workflow | Implemented | Ping and usage work. 1 of 3 weekly builds used. [UI style](../art/UI_STYLE.md) and two HUD ideas wait for Thac's choice. |
| 1 | Party panel, CREW UP! | Tested | Replaces A and B. 36 checks with two simulated players. [Details](../testing/CAPSULE_UI_COMPARISON.md). Waiting for Thac's look. |
| 1 | Upload five pictures | Tested | Done with Thac's approval. All five load in Studio. |
| 1 | Pick a look for the shop, dinosaur and chicken | Implemented | Thac chose shop B, dinosaur B and chicken C |
| 1 | Modelled shop, restyled animals, faster attacks, space view, finished film | Tested | One and two players. [Results](../plans/SUPERMARKET_SLICE.md). Passed Thac's second playtest. |
| 1 | Writing the contract, problems, harder depths | Tested | One and two players. [Results](../plans/SUPERMARKET_SLICE.md). **Waiting for Thac to play it.** |
| 1 | Surprises during a contract, universal problems, fit rules | Tested | One player in both shops, regression with two. [Results](../plans/SUPERMARKET_SLICE.md). **Waiting for Thac to play it.** |
| 1 | Count words the game does not know | Blocked | Merged and online in the website and the bots. Needs a key in Netlify and Creator Hub, and a real server to send the first word. |
| 1 | Back office, kaiju, cat, breaking furniture | Tested | One and two players. [Results](../plans/SUPERMARKET_SLICE.md). **Waiting for Thac to play it.** |
| 1 | Custom prompts and slots, empty hands | Tested | One player in Studio as desktop, phone and PS5. [Picture](../../assets/previews/Concept_Prompt_Slots_A.jpg). |
| 1 | Rework every screen after a rated picture | Tested | All pass the gate, the loading screen too. Storage, selling and the return card are new since 31 December. CREW UP keeps its older look until Thac picks one. |
| 1 | Music for mood, situation, place and the film | Tested | Thac likes it. Three tracks are not judged yet. |
| 1 | Tester version | Blocked | Two files are ready. Waits for Thac: allow the upload folder for the sounds, publish both files, word key. [Steps](../TESTER_RELEASE.md). Then test teleports, saves, text filter and word count live, and set the server size to 4. |
| 1 | Finish the deeper gameplay | Merged, switched off | Rules and 6 suites pass. Open: taking a tool from a cabinet, a rated picture for its screens, 150 models, sounds. See [the plan](../plans/GAMEPLAY_DEPTH.md). |
| 1 | Beach and forest as open ground | Paused | Thac says when to continue. Weakest places on the [ratings page](../RATINGS.md). Same way as the desert: rated picture, models, map. Then city, castle, circus and museum. |
| 1 | The 14 weak sounds and the weakest characters | Planned | Cheese, fish, phone, money, banana first. See the [ratings page](../RATINGS.md). |
| 1 | The words people are most likely to type | In progress | 26 targets, 26 monsters, 19 problems and 13 places work with one player. Next: a two-player test of the newest monsters and places after the Studio update, then more places. |
| 2 | Depths 4 and 5 | Planned | Designed in the [plan](../plans/SUPERMARKET_SLICE.md) |
| 1 | Rerun the two-player and old-shop checks | Tested | All pass. Keep about 8 GB of memory free for them. |
| 1 | Capsule interior, window views, four slots, heavy items, Flare effects | Tested | [Results](../plans/SUPERMARKET_SLICE.md). Passed Thac's second playtest. |
| 2 | Capsule outside in the run | Tested | One airlock for all, with tanks and a top for each of the five capsules |
| 1 | Upload models, pictures and sounds | Blocked | The mesh pieces of the capsule, shop, back office and animals, their pictures and 34 sounds. Count the pieces again before asking. Needs Thac's approval. |
| 1 | Capsule run, steps 1 to 5 | Tested | Thac's verdict: the map is too small and the threats too predictable. The rest stays. |
| 1 | Supermarket phase 1, the generated shop | Tested | 200 shops pass every rule. [Results](../plans/SUPERMARKET_SLICE.md). Size approved by Thac. Not tried on a real phone. |
| 1 | Supermarket phase 2, the chicken | Tested | 38 rule checks and played in Studio. [Results](../plans/SUPERMARKET_SLICE.md) |
| 1 | Supermarket phase 3, the dinosaur and rescues | Tested | Made scarier after Thac's playtest. 45 rule checks now, and rescue checks with two simulated players. Passed the second playtest. |
| 1 | Published private test of the capsule run | Blocked | Needs Thac's approval to create a run place. Then fill in RunPlace and LobbyPlace in the two TravelService files. |
| 2 | Clean up old run records | Planned | Finished runs stay saved forever for now |
| 1 | Loading screen and film | Tested | Follows Thac's reference. Film rebuilt with six sounds and effects, 11.4 seconds. [Plan and checks](../plans/LOADING_SEQUENCE.md) |
| 1 | Room rules | Tested | Host, player limit, friends only, private, invites, leave, start now. 20 rule tests pass in Studio. Tested with two simulated players. |
| 1 | Lobby on phones, with several players and with reduced motion | Planned | One desktop client only so far. The widest view draws about 665,000 triangles, so phones are the main risk. |
| 2 | Lobby sound | Implemented | Ten ElevenLabs sounds play in Studio. Thac still needs to judge them by ear. |
| 3 | Playtest the supermarket with two clients | Planned | Deferred by Thac. Follow [QA](../QA.md). Include simultaneous catches, disconnects and resets. |
| 2 | Touch, small-screen and low-end checks | Planned | Supermarket |
| 2 | Set the game server size to 4 | Planned | Needs Thac. The maximum party is now 4, but the cloud place still read 60 on 29 December 2026. Change it in Creator Hub under the place's Access settings. Scripts cannot change it. The lobby place can stay larger, because it holds several parties. |
| 2 | Place the toolbox in the game | Planned | Use Box collision. See its [card](../assets/DG_MaintenanceToolbox_01.md). |
| 2 | Align Rojo versions | Planned | CLI 7.7.0, Studio plugin 7.8.1 |
| 3 | Pin Selene and StyLua for the repository | Planned | Rokit shims exist, but no project manifest lists the tools |
| 3 | Correct the toolbox status light | Planned | Emission shifts mint towards cyan |
| 3 | Replacement maps | Planned | Follow the [map workflow](../MAP_WORKFLOW.md) |
| Done | Contract rules and catalogue | Tested | 16 configurations pass in Lua 5.4 |
| Done | Supermarket greybox round | Implemented | No multiplayer evidence yet |
| Done | Asset Studio setup and first asset | Tested | Doctor, generation, Showcase, export and verification |
| Done | Respawn and fall recovery | Tested | One client in a local copy, before and after the fix. Two clients untested. |
| Done | Git LFS for .blend, .fbx and PNG files under assets | Implemented | DoubleGLiftPanel committed and pushed. |

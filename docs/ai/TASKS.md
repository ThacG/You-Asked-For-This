# Tasks

## Story, 2 January 2027

Start a chapter in Studio with the Workspace attributes DevMode = Story, DevChapter and DevCheckpoint. Look at the chapter note on the party panel (phone, tablet, desktop, controller), films and skipping, checkpoints, going down alone and together, leaving and coming back with two players, and the result screen. The picture of the note is [Concept_Party_D_Chapter](../../assets/previews/Concept_Party_D_Chapter.png) and passes. The note was built before it, so compare the two in Studio, bring the note up to it and rate the finished screen. The list of models for the chapters lies with the private chapters.

## Quick shift, 2 January 2027

Quick shift is implemented. Check the paper ballot in Studio on phone, tablet and desktop, with gamepad and first-person mouse. Measure opening within 30 seconds with four clients, verify teleport return and repeated shifts, and review the finished screen before release.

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
| 1 | The big update, 20 points from Thac's playtest and wishes of 2 January | Planned | The [list](../plans/BIG_UPDATE.md). Begins when Thac types `/start`. |
| 1 | More places, monsters, objectives and problems | Stopped by Thac | Airport, jungle, wave 7 and swimming pool done. Zoo: 8 of 32 models built, none rated. Cruise ship: items and plan only, see [more words](../plans/MORE_WORDS.md). Theme park: rules, map and client written, it needs a look in Studio, its items, 39 models and 31 sounds. |
| 1 | Sounds at 8 or more by ear | Tested | 399 of 402 pass, three are used at the limit of ten versions. |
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
| 1 | Live checks after publishing | Planned | Teleports between the places, saves, text filter, invitations, word count, buying a pass. Nothing of this can be tested in Studio. |
| 1 | Beach and forest as open ground | Tested | 8.6 and 8.7, one player. City, castle, circus, museum, desert and arctic followed the same way. |
| 1 | Upload of sound pack 8 | Tested | Thac uploaded it by hand. Later packs go the same way. |
| 1 | Passes and gifts | Implemented | Online and on sale. Needs a real purchase and a real gift with two accounts. |
| 2 | Depths without an end | Tested | One player. After depth 5 every level comes from a formula. |
| 1 | Rerun the two-player and old-shop checks | Tested | All pass. Keep about 8 GB of memory free for them. |
| 1 | Capsule interior, window views, four slots, heavy items, Flare effects | Tested | [Results](../plans/SUPERMARKET_SLICE.md). Passed Thac's second playtest. |
| 2 | Capsule outside in the run | Tested | One airlock for all, with tanks and a top for each of the five capsules |
| 1 | Upload models, pictures and sounds | Tested | Approved by Thac. 3,910 models and pictures are online, each once by its content. New ones go up with scripts/publish/upload.py. |
| 1 | Capsule run, steps 1 to 5 | Tested | Thac's verdict: the map is too small and the threats too predictable. The rest stays. |
| 1 | Supermarket phase 1, the generated shop | Tested | 200 shops pass every rule. [Results](../plans/SUPERMARKET_SLICE.md). Size approved by Thac. Not tried on a real phone. |
| 1 | Supermarket phase 2, the chicken | Tested | 38 rule checks and played in Studio. [Results](../plans/SUPERMARKET_SLICE.md) |
| 1 | Supermarket phase 3, the dinosaur and rescues | Tested | Made scarier after Thac's playtest. 45 rule checks now, and rescue checks with two simulated players. Passed the second playtest. |
| 1 | Publish the files of the holiday run | Blocked | Thac publishes both places, then puts the five passes on sale. [Clicks](../TESTER_RELEASE.md). |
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

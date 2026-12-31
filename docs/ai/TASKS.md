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
| 1 | Fixes after the third playtest and watching teammates while down | Tested | One player and stand-ins. Waits for Thac to publish the Capsule Run file and play it with somebody. |
| 1 | Fixes of 1 January, second list: maps, roofs, carrying, mutations, pads, hosting form, boards | Tested | One player. Waits for Thac to publish **both** files. |
| 1 | A closing sound of its own for all 20 places besides the supermarket | In progress | Astra makes and rates them. Until each one passes and pack 9 is uploaded, CUES in MoodController uses fitting sounds that exist. |
| 1 | Sounds at 8 or more by ear | In progress | Astra makes and rates them through Codex. The new ones then need sound pack 9, which Thac uploads by hand. |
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
| 1 | Live checks after publishing | Planned | Teleports between the places, saves, text filter, invitations, word count, buying a pass. Nothing of this can be tested in Studio. |
| 1 | Finish the deeper gameplay | Merged, switched off | Rules and 6 suites pass. Open: taking a tool from a cabinet, a rated picture for its screens, 150 models, sounds. See [the plan](../plans/GAMEPLAY_DEPTH.md). |
| 1 | Beach and forest as open ground | Tested | 8.6 and 8.7, one player. City, castle, circus, museum, desert and arctic followed the same way. |
| 1 | The weak sounds | In progress | All characters pass. 103 of 254 sounds and tunes are below 8 by ear. Astra makes new ones, see the [handover](HANDOVER.md). |
| 1 | Upload of sound pack 8 | Tested | Thac uploaded it by hand. Later packs go the same way. |
| 1 | Passes and gifts | Implemented | Online and on sale. Needs a real purchase and a real gift with two accounts. |
| 1 | The words people are most likely to type | Stopped by Thac | Everything offered has its models. Underwater, the moon, 6 characters and 9 targets have only rules, see scripts/publish/waiting.py and [more words](../plans/MORE_WORDS.md). |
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

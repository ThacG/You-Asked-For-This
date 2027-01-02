# Current state · 1 January 2027

## Story, 2 January 2027

The machinery is implemented and tested without Studio: Chapters in src/common/server (what a chapter is, who has opened which one), Story and StoryService in src/run/server (time, pay, checkpoints, the stage a chapter plays on), hooks in RunDirector and ContractService, and the choice of a chapter on the party panel. Chapters come from an optional private module. Suites: story-rules, story-solo and story-crew with two dummy chapters, and tests/story-stage.luau plays any chapter with one to four pretend players. In those tests the monsters really hunt. A chapter may also hang signs on players, decide whom hunters see, and keep the rules of its place (field lives, such as the air under water). Nothing was seen in Studio yet, and no two real players have tried it.

## Quick shift, 2 January 2027

Implemented the mode catalogue, host choice, saved ticket, Quick ballot, one-contract settlement and another shift. See GAME_RULES for map selection and timings. Lune measured 200 trios for each crew size. All 2,400 offers across eight places printed 300 seconds. The quick suite reuses route measurements for identical place and seed pairs across crew sizes. The modes, run, party, ages and objectives suites passed, including 1,620 objective rounds. The compiler accepted 445 scripts. No Studio, upload or production verification in this worktree.

## Current playable

One server-built supermarket, one capture mechanic and 16 deterministic combinations of objective label, bird, hazard and timer. Extraction by one player can complete the contract for the group. The design backlog is future work. The Boss's Desk lobby is built in a private local place and is not part of the game yet. The Scrapyard Launchpad lobby was dropped by Thac.

The **capsule run** is the new direction: launch, contract, storage, vote and depths without an end. Since 30 December 2026 the lobby and the run are published as two places of one experience. The version online is older than this repository, see the [tester release](../TESTER_RELEASE.md). The default Rojo project does not contain them.

| Area | Status |
| --- | --- |
| Contract catalogue and round rules | Tested outside Roblox, 16 configurations |
| Server round loop, prompts, hazard and extraction | Implemented and synced to the cloud place. One client tested catching, extraction, reset, respawning and falling. No multiplayer test. |
| HUD | Implemented as one status label. Touch layout untested. |
| **The big update, 1 January 2027** | Tutorial place, sixteen offices, endless inventory, index, levels, profiles, daily and playtime rewards, contract of the day, crew awards, side jobs, locks, trouble, working tools, tornado, moon and underwater, six more monsters and nine more targets. Runtime tested in Studio with one player from the release files. **Waits for Thac to publish.** Not tested: two real players, the trips between the places, a real phone or controller, purchases. Its list was replaced on 2 January by a [new one](../plans/BIG_UPDATE.md) that has not been started. |
| **The holiday run of 31 December** | Finished and stopped. It is part of the version published on 1 January 2027. |
| Quality gate | All concept pictures, characters, items, places, screens and effects pass. **Sounds do not:** heard three times each by Astra, 311 of 402 sounds and tunes are at 8 or more. Making new ones is stopped. The [ratings](../RATINGS.md) list every mark. |
| Passes and gifts | Five passes are on sale since 1 January 2027. Gifts to people here or away, by name or number, are implemented, with 90 checks and a try with stand-ins in Studio. Everything is published and on sale. No real purchase or gift has been made. |
| Fixes after the second playtest | Skipping the loading screen, lobby screens without a dark room, lobby music and a run that ends when it is empty. Published on 1 January 2027, runtime tested in Studio with one player. The end of an empty run only by rule suites. |
| Fixes after the third playtest, 1 January 2027 | The cavern no longer has rock in front of the capsule, a failing rule cannot stop the clock, the doors or LEAVE any more, no marker for the capsule, items can be swapped with full slots, and whoever is down watches a teammate. In the release file, runtime tested in Studio with one player and stand-ins. **Not published yet. Not tested with two real players, a real phone or a real controller. The exact error behind the frozen round was never found.** |
| Fixes while Thac played with somebody, 1 January 2027 | Exact cause of the stuck depth 2 found (two arguments of Halls.ready were swapped, which only mattered in the published game), roofs on every floor, carried things in sight, multiplying mutations, river direction, bare ground at the capsule, full contract sheet, a map in every place, closing sound per place, lobby pads, hosting form, money and find boards. Runtime tested in Studio with one player. **Published by Thac on 1 January 2027 at 05:45.** |
| Places | 23 in the release files, 21 in the published game. The moon and the underwater place are new. The airport (8.5), the jungle (8.4) and the swimming pool (8.4) are finished and uploaded and come with the next release files. The zoo is merged and held back until it has models. The theme park has rules, map, server and screen, tested without Studio and never seen there, and is held back in the same way, see [more words](../plans/MORE_WORDS.md#theme-park-in-detail). Looked at in Studio with one player. Not tested with two: waves, slides and the duck. |
| Floors | School, mansion, museum, station, city and supermarket 2, hospital, prison, hotel and castle keep 3, the cavern has a second one below. All walked in Studio with one player. |
| Difficulty that is felt | Hard contracts get more and worse traps, stronger monsters and targets that are harder to fetch. Rule suites `traps`, `trapservice`, `difficulty`, `objectives` and hunts with one player. |
| Two players on the newest code | Two simulated players in Studio on the newest code: seat for a late joiner, catching, carrying a downed teammate home, both votes, going deeper, loot into the cargo and full pay. No server errors, 60 fps on both. The old test scripts still expect earlier rules, and each of their failures was explained by one. Not tested: two real accounts, a real phone, a real controller, the trip between the published places. |
| Capsule run, steps 1 to 5 | Runtime tested on 29 December 2026 with one player and two simulated players, in plain parts. Real teleports, saves, phones and controllers are unproven. See the [test page](../testing/CAPSULE_RUN_TEST.md). |
| Loading screen and cinematic | Runtime tested with one player, on desktop and phone sizes. The screen follows Thac's reference. The rebuilt 11.4 second film has sound and effects and ran at 60 fps. It is in the run lab only. Skip, respawning and reduced shaking work with it too. See the [plan](../plans/LOADING_SEQUENCE.md). |
| Generated supermarket | Phases 1 to 3 runtime tested, Studio only: the shop, the chicken, a scarier dinosaur, four item slots, heavy items, and carrying downed teammates with two simulated players. The shop is now dressed with 190 modelled parts and both animals are restyled, tested with one player and with two simulated players. Thac's second playtest passed. See the [plan](../plans/SUPERMARKET_SLICE.md). |
| Writing the contract | Runtime tested on 30 December 2026 with one player and two simulated players, Studio only. One word per blank, a dice, seven universal problems and three depths that get harder. The on-screen keyboard, a real controller and Roblox's text filter are unproven. See the [plan](../plans/SUPERMARKET_SLICE.md). |
| Surprises and fit rules | Runtime tested on 30 December 2026 with one player in both shops, Studio only. Five surprises, and monsters that shrink, stay outside or are swapped. |
| Back office, kaiju, cat and breaking furniture | Runtime tested on 30 December 2026 with one player and two simulated players, Studio only. Every blank now has at least two real choices. Phones, controllers and more than two players are unproven. See the [plan](../plans/SUPERMARKET_SLICE.md). |
| Tester version | Two files are ready to publish, a lobby and a capsule run, made of uploaded models and pictures only. Both runtime tested with one player on 30 December 2026. Made again on 31 December from uploaded files only, with sounds. An older version is published. Real teleports, saves, the text filter and real phones are unproven. See the [tester release](../TESTER_RELEASE.md). |
| Loading screen with real progress | Runtime tested on 30 December 2026: 277 files in the lobby, 1,460 in the run, counted on the bar. Three painted 4K backgrounds in twelve tiles, on desktop and phone size. |
| Desert, the first open place | Passed the quality gate with 8.7. Every desert has a pyramid with a room inside: a bridge, floor plates, mirrors, darts, sand and a golden cat. One player only. |
| First person in a run, seats you sit on by walking over them, 16 locker and 12 cargo slots on one screen, labels and outlines only within sight | Runtime tested on 31 December 2026 with one player. Touch in first person, a controller and two players are unproven. |
| Free mouse while a screen is open, and own arms that hold things in first person | Runtime tested on 31 December 2026 with one player, in the release files too. A carried teammate only with a stand-in. |
| Goods that come home and the buyer in the lobby | Runtime tested with one player in each place. The trip from one place to the other needs the published game. |
| Ratings of everything | [One page](../RATINGS.md), worst first, written again after each new rating |
| Many more words: 26 things to catch, 26 monsters, 19 problems and 14 places, each with something of its own | Runtime tested on 30 December 2026 with one player, Studio only. The places up to the station are also tested with two simulated players. The eight newest monsters and the beach, museum, circus and castle are not, and phones and controllers are untested. See the [plan](../plans/SUPERMARKET_SLICE.md) and [adding content](../ADDING_CONTENT.md). |
| The look of every screen in the run: clock, crew, belt, order form, contract, vote, pay slip, drawers, signs and wall screens | Runtime tested on 30 December 2026 with one player, on simulated phones, a tablet, a desktop and a console. Built after rated pictures, and each screen is rated itself in assets/quality/Made.json. Taps work. A real phone and a real controller are unproven. |
| Music for every situation and place, and a score for the launch film | Runtime tested on 30 December 2026 with one player. The right track plays while flying, searching, hunted and going back, and none during FREEZE. Nobody has judged the tunes yet. The kaiju, win and lose tracks were not heard in a run. |
| Realistic dinosaur voice | All 14 sounds pass the gate. Staged, not yet judged by Thac. |
| Matching a word nobody listed to the closest thing | Implemented with Roblox's TextGenerator, in GuessService. |
| Counting unknown words | Implemented in the game, the website and the bots. Tested on one computer except for the call from a Roblox server. Website and bots are merged and online: the public list answered on 30 December 2026. The key and a first word from a real server are unproven. |
| Capsule interior, space view, loot, shop and animal models, Flare effects | Runtime tested in Studio with local preview files. All are uploaded to the experience since 30 December, but no place is published. |
| Elevator interaction with animation and effects | Retired. One-client test passed in the private lab. Files stay for reference. |
| [Scrapyard lobby](../maps/ScrapyardLobby/BRIEF.md) space, models and launch effect | Runtime tested with one desktop client in the private lab. All five capsules launched and reset, two overlapped, and a launch pressed from off the deck was refused. Not uploaded and not in the cloud place. |
| [Boss's Desk lobby](../maps/BossDeskLobby/BRIEF.md) models, lighting, effects, signs and sound | Runtime tested with one desktop client in a private place on 29 December 2026. All routes walked, all five capsules launched together twice, 60 fps on the workstation. Waiting for Thac's review. Not uploaded and not in the cloud place. |
| Lobby room rules | Implemented in src/lobby. 20 rule tests passed in Studio on 29 December 2026, and one client standing on a pad became host. The code checker reports nothing. Two script errors found in that test were fixed, and later tests ran cleanly. |
| Party panel | CREW UP! is runtime tested, including 36 checks with two simulated players and a phone size. See the [test page](../testing/CAPSULE_UI_COMPARISON.md). |
| Teleport between lobby and run | Implemented with retries, rejoin and late pay. Tested only with pretend teleports, because no run place is published. |
| Moderation | Planned only |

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

Thac publishes both files and plays with two people and on a phone. After that: new recordings for the sounds that do not pass, then models for underwater, the moon and the newest characters, if Thac wants to go on with more words.

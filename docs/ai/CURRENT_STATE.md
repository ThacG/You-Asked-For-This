# Current state · 3 January 2027

## The big update, 2 and 3 January 2027

Everything here is merged into feature/doubleg-development-pipeline and not online. The state of every point stands in the [list](../plans/BIG_UPDATE.md). No two real players, no real phone and no real controller have tried any of it.

| Area | Rule tested | Seen in Studio, one player | Rated |
| --- | --- | --- | --- |
| Bugs and changes of the playtest (1 to 12, 21, 22, 24) | Yes | Yes, except the plate for LEAVE with a name, currents under water and the marker of the generators through walls | Tornado |
| Compass in four levels, signs, light over the capsule | Yes | Signs and light | – |
| Red pen, excuse form, review | Yes | Yes | Model of the pen |
| Word pairs (content private) | Yes | No | – |
| All 30 items and abilities | Yes, also against each other (`gearcases`) | Yes | Effects 8.6 to 9.1. Overtime made again, 9.1 |
| Quests and found copies | Yes | No | – |
| Ten huge monsters | Yes | Yes, for the rated effects. Frame rate not measured | Models 9.0 and 9.1, effects 8.8 to 9.0 |
| Monsters on stairs, upper floors and roofs | Yes, `routes-<place>` in every place, `upstairs`, `pace-city`, `pace-castle` | One zombie, up the stairs and onto a roof | – |
| Zoo, cruise ship | Yes | Yes | 8.7 and 8.8 |
| Theme park | Yes | Yes, every ride ridden | 9.0 |
| Places and problems that clash | Yes, all 1,044 pairs reviewed, 28 with rules of their own | Volcano, moon, desert, sea and Arctic | 8.6 and 8.8 |
| Quick shift, Monster shift | Yes | Yes | – |
| 40 looks, ten decorations | Yes | Yes, not every lamp, torch and wall one by one | Models |
| Run screen, floating signs, prompts | – | Run screen on five simulated devices, prompts for keyboard, phone and controller layout. Floating signs are being checked | Run screen 9.1, vote and pay slip 9.0, excuse form 8.9. Signs and prompts not yet |
| Training inside the real run | Yes, `training` | Played through | – |
| Screen editor for computer and console | Yes | With the mouse, and its look on a phone and with a controller | – |
| Loot with habits of its own | Yes, `loot-life`, also against a real monster | Being checked | – |
| Stamina bar and panting | Yes, `breath` | Bar on five simulated devices | – |
| Rides, lifts and monsters that no longer jerk | Yes, `carried` and `glide-parts` | No record yet | – |
| Whoever trips falls over | Yes, `flop` | No record yet | – |

**Checked on 2 January for houses:** on the grid of the 13 open places a zombie can walk into the surf shack, lifeguard station, log cabin, ranger hut, trading post, keeper's shed, feed store, farmhouse, castle kitchen, caravans, big igloo and sea dome. `routes-city` and `routes-castle` show hunters reaching people on upper floors. The gorilla and the dinosaur find no room on their ground floors.

**Last full run of the rule tests:** 1194 suites on 2 January at 12:00. Five failed for real. Alien and pirate were balanced again, and suites that depend on luck play 40 rounds since then. No later full run is recorded.

**Sounds:** packs 1 to 16 are uploaded and booked. Pack17 (31 sounds of the theme park) and Pack18 (loot and others) wait for their upload by Thac. Until then stand-ins play where there is one. No sound failed, 147 are at their limit and used with their real mark, not counting Pack18 (`python scripts/quality/sounds.py`).

## Story, 2 January 2027

The machinery: Chapters in src/common/server (what a chapter is, who has opened which one), Story and StoryService in src/run/server (time, pay, checkpoints, the stage a chapter plays on), hooks in RunDirector and ContractService, and the choice of a chapter on the party panel. Chapters come from an optional private module. Suites: story-rules, story-solo and story-crew with two dummy chapters, and tests/story-stage.luau plays any chapter with one to four pretend players, with monsters that really hunt. All ten chapters were played by one player. They are not rated, and no two real players have tried them.

## Quick shift, 2 January 2027

Implemented the mode catalogue, host choice, saved ticket, Quick ballot, one-contract settlement and another shift. See GAME_RULES for map selection and timings. Lune measured 200 trios for each crew size. All 2,400 offers across eight places printed 300 seconds. The quick suite reuses route measurements for identical place and seed pairs across crew sizes. The modes, run, party, ages and objectives suites passed, including 1,620 objective rounds. The compiler accepted 445 scripts. Tried in Studio with one player since then.

## Current playable

One server-built supermarket, one capture mechanic and 16 deterministic combinations of objective label, bird, hazard and timer. Extraction by one player can complete the contract for the group. The design backlog is future work. The Boss's Desk lobby is built in a private local place and is not part of the game yet. The Scrapyard Launchpad lobby was dropped by Thac.

The **capsule run** is the new direction: launch, contract, storage, vote and depths without an end. Since 30 December 2026 the lobby and the run are published as two places of one experience. The version online is older than this repository, see the [tester release](../TESTER_RELEASE.md). The default Rojo project does not contain them.

| Area | Status |
| --- | --- |
| Contract catalogue and round rules | Tested outside Roblox, 16 configurations |
| Server round loop, prompts, hazard and extraction | Implemented and synced to the cloud place. One client tested catching, extraction, reset, respawning and falling. No multiplayer test. |
| HUD | Implemented as one status label. Touch layout untested. |
| **The update of 1 January 2027** | Tutorial place, sixteen offices, endless inventory, index, levels, profiles, daily and playtime rewards, contract of the day, crew awards, side jobs, locks, trouble, working tools, tornado, moon and underwater, six more monsters and nine more targets. Runtime tested in Studio with one player from the release files. Published by Thac on 1 January at 20:39 (Tutorial, Capsule Run version 12, Lobby version 20), with the airport, the jungle, the swimming pool and wave 7. Three newer files of 23:25 wait for Thac's word that they are published. Not tested: two real players, the trips between the places, a real phone or controller, purchases. |
| **The holiday run of 31 December** | Finished and stopped. It is part of the version published on 1 January 2027. |
| Quality gate | All concept pictures, characters, items, places, screens and effects pass. So do the sounds, or they are used at their limit with their real mark. The [ratings](../RATINGS.md) list every mark. |
| Passes and gifts | Five passes are on sale since 1 January 2027. Gifts to people here or away, by name or number, are implemented, with 90 checks and a try with stand-ins in Studio. Everything is published and on sale. No real purchase or gift has been made. |
| Fixes after the second playtest | Skipping the loading screen, lobby screens without a dark room, lobby music and a run that ends when it is empty. Published on 1 January 2027, runtime tested in Studio with one player. The end of an empty run only by rule suites. |
| Fixes after the third playtest, 1 January 2027 | The cavern no longer has rock in front of the capsule, a failing rule cannot stop the clock, the doors or LEAVE any more, no marker for the capsule, items can be swapped with full slots, and whoever is down watches a teammate. Runtime tested in Studio with one player and stand-ins. **Not tested with two real players, a real phone or a real controller. The exact error behind the frozen round was never found.** |
| Fixes while Thac played with somebody, 1 January 2027 | Exact cause of the stuck depth 2 found (two arguments of Halls.ready were swapped, which only mattered in the published game), roofs on every floor, carried things in sight, multiplying mutations, river direction, bare ground at the capsule, full contract sheet, a map in every place, closing sound per place, lobby pads, hosting form, money and find boards. Runtime tested in Studio with one player. **Published by Thac on 1 January 2027 at 05:45.** |
| Places | The published game has the moon, the underwater place, the airport (8.5), the jungle (8.4) and the swimming pool (8.4) as well. The zoo (8.7), the cruise ship (8.8) and the theme park (9.0) are finished and held back until they are uploaded. Looked at in Studio with one player. Not tested with two: waves, slides and the duck. |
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

## Where things are

**Rule tests without Studio:** `sh scripts/luau/test.sh`, or with suite names after it. Use JOBS=3 and names, all at once overload the computer. Before a two-player test check that about 8 GB of memory is free.

**A release file** is made from the last one in Release/New (the one of the Tutorial from the newest Capsule Run, see [tester release](../TESTER_RELEASE.md#the-file-of-the-tutorial)): load the newest pack and model packs, run `scripts/publish/release.py Run|Lobby|Tutorial`, run its two lines in Studio, save, play it. It may contain no RunDrive, no LabHelp and no `rbxasset://textures/doubleg`.

**Capsule run code:** a run goes Boarding, Write, Reveal, Travel, Contract, Vote, and back to Write. The words and their matching are in src/run/shared/Blanks.luau, turning them into a contract in src/run/server/Desk.luau, the text filter in RunDirector, and the form in WriteController on the client. SlipController does the slippery floors. Bodies that share nothing with a person move in BeastRigs, what a monster does to you for longer (snake, ice, the wizard's ball) is shown by BeastController, and Props.luau holds the flames, lamps and dust they all use. What fits where is in src/run/shared/Fit.luau, when surprises come in src/run/server/Surprises.luau, what they do in SurpriseService, and how they look in SurpriseController. WordService sends the unknown words, packed by Words.luau. DevSurprise and DevGiant on Workspace force them for testing. DevPlace, DevTarget and DevMonster are only read by the test driver. The shop rules are in src/run/server/Shop/Layout.luau, the solid parts in src/run/server/Maps/BigShop.luau, and the models placed over them in ShopDress.luau beside it. Breaking is decided in src/run/server/Smash.luau. The offices come from src/run/server/Backrooms (Maze and Shifts) and Maps/Rooms.luau, with one theme per place in Backrooms/Themes. Creature brains are in src/run/server/Creatures without any Roblox parts, and Prey.luau holds what the chicken and the cat share. KaijuController draws the kaiju outside, SurpriseController its foot and tail. CreatureService puts them in the map, CarryService handles rescues. The attacks only one monster has are in Creatures/Moves, what they leave behind in CurseService, and what flies through the air in CurseController. PlaceService and PlaceController run what is special about a place, for the beach, museum, circus and castle with PlaceActs.luau and SightsController. Poses.luau holds a character in a pose, such as surfing. TrafficController draws the cars of the city, and Backrooms/Lanes.luau finds its roads. StorageService owns the slots. On the client, CreatureController draws the animals, SceneryController the space view and cabin light, MoodController the shop's lamps, blackouts and torches, MirrorController the reflections in the wet floor (off on touch devices), and Fx.luau every Flare effect. The Workspace attribute BigShop turns the new shop on, in Studio only. Run rules and services are in src/run, shared saves, teleports and the loading screen in src/common, the film in src/run/first (Cinematic.luau for the shots, Sets.luau for the scenery), launch and rejoin in src/lobby. The two places find each other by name through src/common/server/Atlas.luau. In a file that was never published every teleport is a labelled stand-in. Art.luau turns a file name into its uploaded number from Published.luau, which scripts/publish/book.py writes. The lab holds a test-only script called RunDrive that is not in the repository.

**Lab places, outside Git**

| File | For |
| --- | --- |
| assets/.local/CapsuleRun/CapsuleRun_Work.rbxlx | **The newest capsule run.** K shows the loading screen, L the film. |
| assets/.local/CapsuleRun/CapsuleRun_Lab.rbxlx | The first version Thac played, kept for comparison |
| assets/.local/CapsuleRun/Recovery_2026-12-29 | Two safety copies from the crash. Both are older than the newest run. |
| assets/.local/BossDesk/CapsuleUI_Slim.rbxlx | Party panel. Press Play and step on a pad. |
| assets/.local/BossDesk/BossDesk_Lab.rbxlx | The full lobby. It still has the older lobby scripts. |

**Models:** build with `scripts/blender/boss_desk/make.sh build <file>` and BOSSDESK set to the output folder. Then stage them and run the line that prints in Studio, in Edit.

| Pieces | Build file | BOSSDESK | Stage |
| --- | --- | --- | --- |
| All animals, monsters and things to catch | ../creatures/*.py, the people in people.py and people2.py, dragon to yeti in beasts.py | assets/.local/Creatures | scripts/blender/creatures/stage.py |
| Capsule inside and outside | ../capsule/interior.py, outside.py | assets/.local/CapsuleRun | scripts/blender/capsule/stage.py |
| Loot, window rocks and moon | ../capsule/loot.py, scenery.py | its Loot or Window folder | The same |
| Film | ../capsule/film.py | its Film folder | The same |
| Shop and offices | ../shop/shell.py, goods.py, fixtures.py, rooms.py, extras.py, office.py | its Shop folder | The same |

Bake the effects, skies and shop surfaces with `flare bake` on vfx/CapsuleRun, vfx/SpaceSky and vfx/ShopSurfaces. The capsule stage script copies them too. The first dinosaur and chicken are in assets/.local/Creatures/first. LightingStyle is Realistic, a place setting that must be set in Edit. Sounds are in assets/.local/Creatures/audio.

**To switch the word count on:** set `GAME_WORDS_KEY` in Netlify, save the same value as the secret `WordsKey` for doubleg.cc in Creator Hub, and allow HTTP requests in the experience. Without the key the words wait in a data store. Studio sends nothing.

**Boss's Desk lobby:** finished and waiting for review. The [brief](../maps/BossDeskLobby/BRIEF.md) has the numbers and the [map README](../../maps/BossDeskLobby/README.md) rebuilds it. The widest view draws about 665,000 triangles, so measure on a phone before any upload. The default Rojo project does not map src/lobby or src/run, so the cloud place is unaffected.

**Scrapyard lobby:** dropped, kept as reference. Rebuild its lab only from commit 0c59dfd.

**Other local files:** models, textures and sounds are in assets/.local/BossDesk, the old party looks in its PartyUI_old folder, and the loading and party pictures in assets/.local/LoadingArt. Studio's content folder holds preview copies. A full `dress.py` run deletes the older pad meshes that BossDesk_Lab still uses. Copies of them are in the Windows temp folder under padkeep.

**To force things in Studio** set Workspace attributes: DevPlace, DevTarget, DevMonster (the id of a real hunter, Chicken is not one), DevSize, DevDepth, DevSeed, DevObjective, DevItem, DevMutations, DevFind, DevGearFind, DevSurprise, DevGiant, DevLevel and DevMode. DevMode takes Quick, Monster (with DevCrew 2 to 4) or Story.

**New sounds into the game:** one hearing of 8 or more is enough. A file that got a much lower mark in another hearing counts as failed. Then `sounds.py pack`, copy the pack to Downloads/DoubleG Upload, Thac uploads it and sends the number, `sounds.py done`, `book.py`, the right to use it in the experience ([how](../TESTER_RELEASE.md)), code packs and release files again. Check that the code really names a finished sound and not its stand-in: scripts/publish/silent.py finds names without a sound.

### Traps in Studio

Kit.button returns the face of a button. To hide or move it use its Parent, or its frame stays behind. A Texture on a block is drawn towards the camera, .16 studs at 140 studs away. Whatever lies flat and closer in front of it flickers, so large floors are flat meshes with a picture. scripts/blender/offices/clash.py finds such places in the office hall. ViewportFrames only draw on a SurfaceGui in PlayerGui with an Adornee. Kit.gui shows every screen again after a film, so a display that is only there sometimes needs `Kit.show`. Words and models of two places may not share a name. The loading screen is called Common in ReplicatedFirst in all three places. Run rule suites with JOBS=3 and by name, all at once overload the computer. DevMonster has to be the id of a real hunter, Chicken is not one. A MeshPart with a picture never shows its Color, so coloured versions need a picture each.

A modal button outside the screen does not free the mouse in the first person, so screens call Ui.freeMouse. Studio's capture tool leaves out labels that are always on top, so look at the window itself. Studio scripts may not call this computer, so the word count cannot be tested end to end there. The Output tool of the Studio MCP can stay empty although a script failed, so read LogService:GetLogHistory() on the client and the server. A night ClockTime turns the space sky black, so it stays at 14. Studio does not load local pictures into MaterialVariants, so surfaces are plain Textures. Anything behind Glass material hides pictures and particles, so the window pane is plain plastic. Call Body.unseat before moving a player by script, because a seated player drags the seat along. Lights without shadows shine through walls, so aim them away from rooms. Phones on the lowest graphics level clip bright walls to white. The Studio test tool sends controller buttons as keyboard keys, so it cannot test them. Studio's screenshot tool leaves the CameraType on Scriptable, so set it back to Custom before filming through the player's eyes. "attempt to call a nil value after 0 s" from the test runner means that there is no suite of that name.

## Next milestone

Finish the open points of the [big update](../plans/BIG_UPDATE.md) and upload. Only then does Thac publish and play it with two people and on a phone.

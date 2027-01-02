# Agent handover

## Quick shift, 2 January 2027

Quick shift lives on feature/quick-shift. In a private run place set Workspace.DevMode to Quick for practice. Check pad signs, reconnect, phone and controller voting, actual seat-to-door times and the second shift. Compare the slips with assets/previews/Concept_Paper_A.jpg. The existing click and reveal sounds are reused.

Story has its machinery, see [game rules](../GAME_RULES.md#story) and [tasks](TASKS.md). Its chapters are private and lie with the other extras. Nothing of it was seen in Studio yet.

Codex and Claude Code alternate on this repository. When one reaches its usage limit, the other continues. [AGENTS.md](../../AGENTS.md) governs both. Keep only the latest session here and move lasting evidence to [current state](CURRENT_STATE.md).

## Taking over

1. Read AGENTS.md, this page and [current state](CURRENT_STATE.md). Check Git status, branch and recent commits. Treat uncommitted files as the other agent's work until shown otherwise.
2. Verify the claims you depend on. Check for existing output before any generation. Look in the Asset Studio Library, its assets folder and the ignored assets/.local folder.
3. List Studio instances and pin the intended one by ID. Session IDs change on restart.
4. If the other agent is still working, follow [working together](TEAMWORK.md). Only one agent at a time uses Studio, Blender or an Asset Studio build, or edits the main folder.

## Handing over

Update the section below before stopping and after each milestone, since a limit can arrive without warning. Record what is verified, what is only assumed, the next step, anything waiting on Thac or Mint, and local files outside Git. Leave uncommitted work described here. Name the agent in the commit trailer. Never record keys, tokens or session IDs.

## Latest session · 1 January 2027, evening · Claude Code

**2 January 2027: the [big update](../plans/BIG_UPDATE.md) is a new list now, from Thac's latest playtest. It has 20 points and has not been started. It begins when Thac types `/start` and ends with `/stop`. The line at its top says whether it is running.** The task numbers further down belong to the old list. Thac's screenshots show the newest run being played, but Thac has not said that all three files are published, and the servers were not restarted. One change to the extras is built after those files and needs a new Capsule Run file.

**The big update is online since 20:39**: Tutorial (place 124443130075415, one player per server), Capsule Run version 12, Lobby version 20, with the sound packs 9, 10 and 11. It contains the airport, the jungle, the swimming pool and wave 7. The trips between the three places and two real players are untested until Thac has played.

**Three files wait for Thac to publish them** (Release/New, 1 January 2027, 23:25): pack 12 is uploaded and may be used, each file was played once from the uploaded files without an error. Afterwards restart the servers. The files that are online now are in Release/old/2027-01-01_2036.

**In this release (all three places together):** experience only from contracts, side jobs, the contract of the day and new entries of the index, the MAPS page of the index, keys and controller buttons that can be changed, thumb buttons that can be moved ([how](../plans/LOBBY_SYSTEM.md#keys)), and the office hall without flickering floors (the lobby file needs the line that scripts/blender/offices/stage.py prints, before its Swap line), loot and debris that no longer stay in the air (dropped in a jump, or on something that broke), index cards that keep their picture when another one is picked, and the plate for full arms the POINT button without an empty frame, and the toy car that can be rescued (its own driving and the task both moved it, so it blinked and could not be finished). The last four were seen in Studio on 1 January, except debris on slopes. Also a slider for the walking speed in the lobby, under Controls. The pointer shows on every screen that frees the mouse (Ui.wantsMouse). A failed contract only costs what it brought. After a run everybody chooses ANOTHER RUN or LOBBY (Encore.luau, RunDirector onward): tried in Studio with one player, paid once per run, a new run on the same server. **Untested:** two players who choose differently, the real trip home, and coming back into a second run from the lobby (Records.server and Records.follow), because that needs the published places. The three places have to be published together, the lobby reads the new fields. New as well: the inventory with LOOT, ITEMS and ABILITIES (BagView, BagController), two item slots and an empty ability slot on the run screen (HudController drawGear), seen in Studio on desktop and iPhone. Tools found in a run still go into the loot pockets, which should change when the first active items come. Rule suites pass, the screens were seen in Studio as desktop, PlayStation and iPhone. Studio cannot press real controller buttons, so that is untested.

**Sounds:** one hearing of 8 or more is enough. A sound whose same file got a much lower mark in another hearing counts as failed and is made again (Thac). What passes from now on goes into pack 12: `sounds.py pack`, copy it to Downloads/DoubleG Upload, Thac uploads it and sends the number, `sounds.py done`, `book.py`, the right to use it through a Studio window that shows one of our published places, code packs and release files again. `python scripts/quality/sounds.py` lists what is open. Forty finished sounds were never played because the code still named their stand-ins. Check that whenever a sound is finished.

| Work | State when it stopped |
| --- | --- |
| Airport | Finished, passed with 8.5, online |
| Jungle | Finished with 8.4, online |
| Swimming pool | Finished with 8.4, online. Waves, slides and duck not tested with two players |
| Zoo | Rules, map, server and screen merged and tested without Studio, held back. Its six items pass and are not uploaded. **Models unfinished:** 8 of 32 are built (the animals, scripts/blender/zoo/animals.py), none is rated. Hippo, meerkat, lion and lion's head break the strict size or triangle check of `go.py --audit`. The last bake of the helper was blocked by auto mode because it had loosened that check just before. The check is strict again, and baking needs Thac's yes. Some triangle limits in solids.py were raised, look at them first. 24 pieces are not begun. No test walks the stairs of the lookout yet |
| Cruise ship | Pictures pass, the six items are built and pass (8.2 to 8.5), not uploaded. No rules, no map, no models. The building plan is in [more words](../plans/MORE_WORDS.md#cruise-ship-in-detail), untried |
| Theme park | Rules, map, server and screen written on 2 January 2027 and tested without Studio, held back. No models, items or sounds. Not seen in Studio. Lists in [more words](../plans/MORE_WORDS.md#theme-park-in-detail) |
| Western town | Only an idea and one picture (9.1). Thac has not seen it |
| Wave 7 | Finished, uploaded, no longer held back |
| Sounds | Finished. 399 of 402 pass, SnowRoll 7.8, RobotRoll 7.5 and StatueScrape 7.7 are used at their limit, see the [quality gate](../QUALITY_GATE.md). scripts/publish/silent.py finds names without a sound. First takes for the zoo are in pool_zoo, nobody has heard them |
| Extras (20 to 26) | Built. Their content is not in Git, on purpose. It is in assets/.local/Lore on Thac's computer, has no backup, and must never get into code, docs, commit messages or file names |

**Tests at the stop:** about 300 of 1,021 rule suites on the merged code, every one that is not a hunt and a hunt with the dinosaur and the bat in the open places. Four were out of date and are corrected (depth, decks, wave7-problems, wave7-targets). The other hunts did not run on this code. Nothing of this evening was seen in Studio.

**Lab places:** assets/.local/RunLab, LobbyLab and Tutorial/TutorialLab. Load code with `sh scripts/publish/pack.sh run|lobby|tutorial`, models with the line that scripts/blender/capsule/stage.py prints. Studio stands on one window at a time, with about 7 GB of memory and 12 GB of disk free.

**A release file** is made from the last one in Release/New: load the newest pack and model packs, run `scripts/publish/release.py Run|Lobby|Tutorial`, run its two lines in Studio, save, play it. It may contain no RunDrive, no LabHelp and no `rbxasset://textures/doubleg`.

**Traps:** Kit.button returns the face of a button. To hide or move it use its Parent, or its frame stays behind. A Texture on a block is drawn towards the camera, .16 studs at 140 studs away. Whatever lies flat and closer in front of it flickers, so large floors are flat meshes with a picture. scripts/blender/offices/clash.py finds such places in the office hall. ViewportFrames only draw on a SurfaceGui in PlayerGui with an Adornee. Kit.gui shows every screen again after a film, so a display that is only there sometimes needs `Kit.show`. Words and models of two places may not share a name. The loading screen is called Common in ReplicatedFirst in all three places. Run rule suites with JOBS=3 and by name, all at once overload the computer. DevMonster has to be the id of a real hunter, Chicken is not one. A MeshPart with a picture never shows its Color, so coloured versions need a picture each.

## The holiday run · 31 December 2026 · Claude Code

**The holiday run is finished and stopped, on Thac's word.** Do not go on with new words or places unless Thac says so. Its list was deleted on 2 January because it is no longer needed.

**Waiting for Thac:** a real purchase and a real gift with two accounts, and a round in the published game with music in the lobby.

| What the run added | Where |
| --- | --- |
| Shop, passes, four leaderboards, invitations, settings and saved profiles | [lobby system](../plans/LOBBY_SYSTEM.md), src/lobby, src/common |
| Ten objectives besides catching | src/run/shared/Objectives.luau, ContractService |
| Endless depths, rarities, unique items, mutations | RunConfig, Treasures and the mutations in src/common/shared |
| The tomb of the pyramid as its own room | PyramidService, PyramidController, Maps/Tomb.luau |
| Eight more places on open ground or in corridors, 21 offered in all | Backrooms and Open in src/run/server, Maps |
| Floors and halls, with the time of a contract measured from the map | Places.Floors, [game rules](../GAME_RULES.md#floors-and-time) |
| Difficulty that is felt: traps, tougher monsters, harder targets | Difficulty, Toughness and Traps in src/run/shared |
| Everything breaks, monsters from small to 96 studs | Smash.luau, Creatures/Sizes.luau, Giant.luau |
| Special finds with their own chance | [finds](../plans/FINDS.md), Finds.luau, Secrets.luau, FindService |

**Held back outside Studio:** underwater, the moon and the newest characters and targets. They have rules but only stand-in shapes, see [more words](../plans/MORE_WORDS.md) and src/run/shared/Unfinished.luau.

**Known and open:** the hotel's own actions have no test outside Studio. Nobody has decided whether a teammate may be carried into the tomb. Two real accounts, a real phone and a real controller are untested.

In Studio, force things with the Workspace attributes DevPlace, DevTarget, DevMonster, DevSize, DevDepth, DevSeed, DevObjective, DevItem, DevMutations, DevFind and DevSurprise. Late joiners in Studio practice get a seat too.

**Thac's list of 12 changes after the first playtest is done.** It is part of the version that is online.

| Point | State |
| --- | --- |
| Party panel size, one planet in the film, seats without prompts, 16 locker slots with one screen for pockets and storage, vote lamps per player, cork floor, labels only within sight, warning only where a giant does not fit, first person, breaking things in every place | Runtime tested with one player |
| Coming back to a run, goods that travel home and are sold to the buyer in the lobby | Rules tested, 21 of 21 in tests/travel.luau. The real trip between the places only works when published. |
| Server size | Capsule Run 4, lobby 16. Set and read back on 31 December. |
| The pyramid of the desert | Stands in every desert. 20 checks in Studio, also from the uploaded files. Rated 8.1 to 9.1. |

Not tested: two players for any of this, a real phone, a real controller, touch in first person. The computer had only 5 GB free, a two-player test needs 8.

**The session before, 30 December.** Thac wants the words people are most likely to type to exist, each with something of its own. 26 things to catch, 26 monsters, 19 problems and 13 places are built and tested with one player. The [plan](../plans/SUPERMARKET_SLICE.md) lists them. Read [adding content](../ADDING_CONTENT.md) before adding more.

| Work | State |
| --- | --- |
| Beach, museum, circus and castle | 24 checks in Studio with one player, looked at in play, rule suites. **Not tested with two players.** |
| Forest and city, the first places outdoors | 8 checks each in Studio with one player, rule suites. Campfires keep hunters away. Traffic hits everybody, and a button calls a taxi. |
| Eight newest monsters (dragon, bear, gorilla, snake, bees, wizard, devil, yeti) | 26 checks in Studio with one player, looked at in play, rule suites for the shop and the corridors. **Not tested with two players.** |
| Skeleton to ninja | 25 checks in Studio with one player, rule suites |
| What the new places do, with two simulated players | 15 checks, 60 fps on both clients |
| Storage, winning and going deeper | Pass on the final code, one player |
| Unknown words | Merged and online in the website and the bots, seen on 30 December: doubleg.cc/.netlify/functions/words answers with an empty list, which needs both. Whether the key is set is unknown. No real Roblox server has sent a word yet. |
| Desert, the first open place | Passed the gate with 8.7, played by one player |
| Codex | Side jobs, tools and trouble are merged and switched off, see the [plan](../plans/GAMEPLAY_DEPTH.md). The surfaces job in -codex3 gave us its scripts, which are in scripts/materials. The open places job in -codex stopped early and its beach needs a rated picture first. |

[Ratings](../RATINGS.md) shows every mark in the game, worst first. The game is for [all ages](../ALL_AGES.md), and the suite `ages` watches the words. Softening it further to reach Mild was postponed by Thac.

**Images:** the weekly allowance of Antigravity is used up until about 6 January 2027. Until then pictures come from ElevenLabs, then Codex.

**Studio has been updated** on 30 December. Pictures and sounds live in the folder of the installed version, so stage them again after every update. The stage scripts find the folder through scripts/studio_folder.py.

**Knowledge vault:** Thac's computer has an Obsidian vault with a Graphify map in C:/Users/thacg/Documents/Graphify. It holds what spans the game, the website and the bots: purpose, decisions, what Thac likes, what comes next. Claude Code and Codex are told about it by their global rules. This repository stays the source for everything that changes with the code.

**Rule tests without Studio:** `sh scripts/luau/test.sh`, or with suite names after it. All of them take over two minutes, so run them in the background.

**Codex:** rules from Thac on 30 December, see [working together](TEAMWORK.md). One run at a time, medium reasoning, standard speed, large tasks only. Start it with scripts/codex_job.sh.

**To switch the word count on:** set `GAME_WORDS_KEY` in Netlify, save the same value as the secret `WordsKey` for doubleg.cc in Creator Hub, and allow HTTP requests in the experience. Without the key the words wait in a data store. Studio sends nothing.

**Before any two-player test, check that about 8 GB of memory is free.** Run one check at a time. The lowest today was 6.4 GB free.

**Needed from Thac or Mint**

- A playtest of the contract writing, the surprises, the back office, the kaiju and the cat
- The key for the word count, if it is not set yet. See above.
- The clicks in the [tester release](../TESTER_RELEASE.md): allow the upload folder, publish the two files
- Marks for anything on the [ratings page](../RATINGS.md). Enter them with `ratings.py mark`.
- A verdict on the lobby
- A quick check with a real controller and a real phone, including typing in the form

**Git:** the lobby and the run up to the second playtest are committed in 50fa78c, a556500, 342455e and 859a2da. The contract writing is f4821d6, the surprises 6dece71, the word count 5848a67, breaking furniture 806bfce, the back office 58f1cff, and the kaiju and cat a37cc85. The many words came after that, one commit per group. Thac allows committing and pushing at any time.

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

**Traps:** A modal button outside the screen does not free the mouse in the first person, so screens call Ui.freeMouse. Studio's capture tool leaves out labels that are always on top, so look at the window itself. Studio scripts may not call this computer, so the word count cannot be tested end to end there. The Output tool of the Studio MCP can stay empty although a script failed, so read LogService:GetLogHistory() on the client and the server. A night ClockTime turns the space sky black, so it stays at 14. Studio does not load local pictures into MaterialVariants, so surfaces are plain Textures. Anything behind Glass material hides pictures and particles, so the window pane is plain plastic. Call Body.unseat before moving a player by script, because a seated player drags the seat along. Lights without shadows shine through walls, so aim them away from rooms. Phones on the lowest graphics level clip bright walls to white. The Studio test tool sends controller buttons as keyboard keys, so it cannot test them.

**Boss's Desk lobby:** finished and waiting for review. The [brief](../maps/BossDeskLobby/BRIEF.md) has the numbers and the [map README](../../maps/BossDeskLobby/README.md) rebuilds it. The widest view draws about 665,000 triangles, so measure on a phone before any upload. The default Rojo project does not map src/lobby or src/run, so the cloud place is unaffected.

**Scrapyard lobby:** dropped, kept as reference. Rebuild its lab only from commit 0c59dfd.

**Other local files:** models, textures and sounds are in assets/.local/BossDesk, the old party looks in its PartyUI_old folder, and the loading and party pictures in assets/.local/LoadingArt. Studio's content folder holds preview copies. A full `dress.py` run deletes the older pad meshes that BossDesk_Lab still uses. Copies of them are in the Windows temp folder under padkeep.

# Agent handover

Codex and Claude Code alternate on this repository. When one reaches its usage limit, the other continues. [AGENTS.md](../../AGENTS.md) governs both. Keep only the latest session here and move lasting evidence to [current state](CURRENT_STATE.md).

## Taking over

1. Read AGENTS.md, this page and [current state](CURRENT_STATE.md). Check Git status, branch and recent commits. Treat uncommitted files as the other agent's work until shown otherwise.
2. Verify the claims you depend on. Check for existing output before any generation. Look in the Asset Studio Library, its assets folder and the ignored assets/.local folder.
3. List Studio instances and pin the intended one by ID. Session IDs change on restart.
4. If the other agent is still working, follow [working together](TEAMWORK.md). Only one agent at a time uses Studio, Blender or an Asset Studio build, or edits the main folder.

## Handing over

Update the section below before stopping and after each milestone, since a limit can arrive without warning. Record what is verified, what is only assumed, the next step, anything waiting on Thac or Mint, and local files outside Git. Leave uncommitted work described here. Name the agent in the commit trailer. Never record keys, tokens or session IDs.

## Latest session · 1 January 2027, 05:45 · Claude Code

**Next: the [big update](../plans/BIG_UPDATE.md), 16 tasks picked by Thac. Approved on 1 January 2027 and in work until Thac says stop.** The state of each task is in that list. ElevenLabs has 121,000 credits until February, split up there. Astra also hears through ElevenLabs, so Codex is not needed for that.

**Thac's second list while playing live with Aki. Published by Thac at 05:45, both places, old servers restarted**, see the [tester release](../TESTER_RELEASE.md).

| Point | State |
| --- | --- |
| Depth 2 stuck, bar at 97% | **Exact cause found:** the arguments of `Halls.ready` in Maps/Rooms.luau were swapped, which only runs outside Studio, so every place with halls failed there. No stand-in map any more. 84 loads in all 21 places on the final code, before that 490 |
| Roofs on every floor, things in hand, river, grass in the capsule | Fixed, looked at in Studio. The clear way before the doors is `Field.Lane`, bare ground is `Field.bare` |
| Mutations multiply in full | `times` in Mutations.luau |
| Contract sheet, a map outside in every place | ScreenController, Maps/MapBoard.luau |
| Closing sound per place | `CUES` in MoodController, with sounds that exist. **Astra makes own ones**, work in assets/.local/SoundRound_2027-01-01/closing |
| Lobby pads, hosting form | RoomService `fence`, PartyView. Walked, jumped and clicked with one player |
| Money board, best find | Only treasures had counted as finds, now everything does. Money is written up and down. Rule suites, money also in Studio |

**Closing sounds so far**, heard three times by Astra: ClosingSchool 8.5 and ClosingCandyland 8.2 pass and are in the audio folder and the sound book. ClosingPrison 7.9, ClosingStation 7.8, ClosingCircus 7.4 and ClosingCity 7.2 do not, their best takes are in closing/job2/best and what to improve in closing/job2/log.txt. The other places have none yet. `CUES` still names the older sounds on purpose: point it to the new ones only when sound pack 9 is uploaded, or those places are silent in the published game.

Codex has 3% left this week, reset 6 January 12:29. The next sounds have to wait for it.

## Before that · 1 January 2027, early morning · Claude Code

**Thac's list after the third playtest, played live with Aki. Done and in the release file, waiting for Thac to publish the capsule run.** The lobby did not change.

| Point | State |
| --- | --- |
| Rock or walls in front of the capsule | Fixed in Maps/Rock.luau. The text key `-0` filled half of the middle of every cavern. All 21 places checked with several seeds, no door blocked |
| LEAVE did nothing, the clock stood at 0 | Each rule now runs through src/run/server/Guard.luau, so one error cannot stop the round. Played: LEAVE, going deeper, time out aboard and outside. **The exact error was never found.** If it comes back, the server log names the rule, so look there first |
| No marker for the capsule | Done. The column of light and the HOME signs outdoors are still there |
| Watching a teammate while down | SpectateController on the client, Watch.luau for the rules, `watch` in RunDirector. Rated 8.4. Tried with stand-ins on desktop and phone size, **not with two real players** |
| Dropping an item on a full slot | Fixed in Drag.luau, Hardware.luau and ShelfController. Pockets, cargo and locker tried with a real mouse |
| Stuck on the way to depth 2, loading bar stuck at 97% | A map that failed to build was never tried again. RunDirector now builds it up to five times and ends with the plain shop, and each part of the clean-up runs through Guard. The loading screen stops waiting after 1 second without an answer once 95% are there. **Compiled only, not played, on Thac's word. The error behind it is unknown.** The lobby file still has the old loading screen |
| Sounds at 8 or more | Astra goes on by itself, see `loop.sh` below |

A two-player test needs `ExecuteMultiplayerTestAsync(1, "none")`, the second argument is required now. With Thac's own Studio open only 3.1 GB stayed free after the first player, so it was stopped.

## Before that · 1 January 2027 · Claude Code

**Thac's list after the second playtest. Published by Thac on 1 January 2027 at 03:15**, checked in the online places: lobby version 18, capsule run version 8. Old servers were restarted and the five gift products are on sale.

| Point | State |
| --- | --- |
| Loading screen can be skipped, mouse is free | Clicked in Studio, in the release file |
| Lobby screens cover only what they need, nothing behind them gets dark | Looked at in Studio, in the release file |
| Music in the lobby | Pack 7 had no right to play in our experience. It has it now. Plays in Studio, **not heard in the published game** |
| An empty run is over for good, no free second try | Rule suites. The real trip needs the published game |
| Passes on sale, gifts to people here or away by name or number | Passes and gifts are on sale, and the game sees the gifts as on sale. 90 checks and a try with stand-ins in Studio. **No real purchase or gift yet**, that needs two accounts. An account with Roblox Plus sees every price 20% lower |
| Every sound at 8 or more by ear | **Not done.** 151 of 254 sounds and tunes pass, 103 are below. Astra makes and rates them, see below |

**Sounds, how to go on:** ElevenLabs has no credits until about 12 January. Astra makes them through Codex and hears them with scripts/quality/astra.py. Work is in assets/.local/SoundRound_2027-01-01: `sh loop.sh w1` runs the jobs without a .done file (7 to 15 are open) and stops at 28% of the five hours. Then rate the best with `hearing.py rate 3`, install with `hearing.py put`, and run `sounds.py hear`.

**Sound pack 8 is online** (Thac uploaded it by hand, since Studio refuses the folder to the agent), has the right to play in our experience and is in the release files. Ten of its sounds were played from there. The next pack has to go the same way.

**Trap:** the loading screen is called Common in ReplicatedFirst in both places. A pack that calls it something else runs both.

## The holiday run · 31 December 2026 · Claude Code

**The holiday run is finished and stopped, on Thac's word.** Do not go on with new words or places unless Thac says so. The [holiday run](../plans/HOLIDAY_RUN.md) has the list, the state of each point and the log. Everything is on the branch feature/doubleg-development-pipeline.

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

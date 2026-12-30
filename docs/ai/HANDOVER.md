# Agent handover

Codex and Claude Code alternate on this repository. When one reaches its usage limit, the other continues. [AGENTS.md](../../AGENTS.md) governs both. Keep only the latest session here and move lasting evidence to [current state](CURRENT_STATE.md).

## Taking over

1. Read AGENTS.md, this page and [current state](CURRENT_STATE.md). Check Git status, branch and recent commits. Treat uncommitted files as the other agent's work until shown otherwise.
2. Verify the claims you depend on. Check for existing output before any generation. Look in the Asset Studio Library, its assets folder and the ignored assets/.local folder.
3. List Studio instances and pin the intended one by ID. Session IDs change on restart.
4. If the other agent is still working, follow [working together](TEAMWORK.md). Only one agent at a time uses Studio, Blender or an Asset Studio build, or edits the main folder.

## Handing over

Update the section below before stopping and after each milestone, since a limit can arrive without warning. Record what is verified, what is only assumed, the next step, anything waiting on Thac or Mint, and local files outside Git. Leave uncommitted work described here. Name the agent in the commit trailer. Never record keys, tokens or session IDs.

## Latest session · 30 December 2026 · Claude Code

Thac wants the words people are most likely to type to exist, each with something of its own, for as long as usage lasts. **26 things to catch, 26 monsters, 19 problems and 13 places are built, tested with one player and pushed.** The [plan](../plans/SUPERMARKET_SLICE.md) lists them and what makes each unique. Read [adding content](../ADDING_CONTENT.md) before adding more.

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

**Later on 30 December:** all screens, the music, the dinosaur and the desert are done and passed the gate. Then came the tester version. Two files in assets/.local/Release are ready to publish and use uploaded models and pictures only. **[Tester release](../TESTER_RELEASE.md) has the steps for Thac and how the files are made.** The loading screen counts real files. [Ratings](../RATINGS.md) shows every mark in the game, worst first.

**Evening of 30 December:** sounds are uploaded, both places are published and belong to the group. Then Thac asked for a game for [all ages](../ALL_AGES.md). Wine, rum, a brewery and a blood bank are out, and the suite `ages` watches the words. The local release file has it (runtime tested with one player), Thac still has to publish Capsule Run again. That file is built from code before the side jobs, so patch it or make a new release from the working place, which does not have this change yet.

**Next step after that:** upload the sounds as soon as the folder is allowed, live tests once the places are published, merge feature/side-jobs switched off, then beach and forest as open ground. Likely words that are still missing: farm, graveyard, volcano, zoo, house, hotel, scarecrow, teacher, boss and giant.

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
- The clicks in the [tester release](../TESTER_RELEASE.md): allow the upload folder, publish the two files, allow HTTP requests
- Marks for anything on the [ratings page](../RATINGS.md). Enter them with `ratings.py mark`.
- A verdict on the lobby
- The game server size set to 4 in Creator Hub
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

**Traps:** Studio's capture tool leaves out labels that are always on top, so look at the window itself. Studio scripts may not call this computer, so the word count cannot be tested end to end there. The Output tool of the Studio MCP can stay empty although a script failed, so read LogService:GetLogHistory() on the client and the server. A night ClockTime turns the space sky black, so it stays at 14. Studio does not load local pictures into MaterialVariants, so surfaces are plain Textures. Anything behind Glass material hides pictures and particles, so the window pane is plain plastic. Call Body.unseat before moving a player by script, because a seated player drags the seat along. Lights without shadows shine through walls, so aim them away from rooms. Phones on the lowest graphics level clip bright walls to white. The Studio test tool sends controller buttons as keyboard keys, so it cannot test them.

**Boss's Desk lobby:** finished and waiting for review. The [brief](../maps/BossDeskLobby/BRIEF.md) has the numbers and the [map README](../../maps/BossDeskLobby/README.md) rebuilds it. The widest view draws about 665,000 triangles, so measure on a phone before any upload. The default Rojo project does not map src/lobby or src/run, so the cloud place is unaffected.

**Scrapyard lobby:** dropped, kept as reference. Rebuild its lab only from commit 0c59dfd.

**Other local files:** models, textures and sounds are in assets/.local/BossDesk, the old party looks in its PartyUI_old folder, and the loading and party pictures in assets/.local/LoadingArt. Studio's content folder holds preview copies. A full `dress.py` run deletes the older pad meshes that BossDesk_Lab still uses. Copies of them are in the Windows temp folder under padkeep.

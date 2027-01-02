# Tester release

How the game gets from this repository to testers. The lobby and the capsule run are two places of the one experience “You Asked For This!”. Testers join the start place, which is the lobby, and it sends crews on.

## The file of the Tutorial

Since the [training](GAME_RULES.md#the-training) the place Tutorial is the capsule run with a mark. Its file is made from a copy of the newest `Capsule Run.rbxlx`, never from the old `Tutorial.rbxlx`, because it needs the models of the run.

1. Copy the finished Capsule Run file to `Tutorial.rbxlx` and open it. Replace the code with the pack of `sh scripts/publish/pack.sh tutorial`. `ReplicatedStorage.Tutorial` has to be there afterwards, as one small ModuleScript.
2. Run `python scripts/publish/release.py Tutorial` and its two lines, save and play it. It has to begin with the form, without DevMode.
3. Publish it over the existing place `Tutorial`. The name and the server size of 1 stay.

The file grows from about 7 to about 19 MB. The loading screen only waits for what the training needs, ten seconds at most, and the rest loads on the way.

## What Thac clicks

1. **Sounds.** Done on 30 December 2026: all six packs are uploaded and both files have their numbers. For new sounds, the folder `assets/.local/Upload` has to stay allowed in Studio under MCP → Permissions → Local file access. **Every new pack also needs the right to be used in our experience**, otherwise it is silent in the live game although it plays in Studio (pack 7, 1 January 2027: 38 sounds and the lobby music). PATCH `/asset-permissions-api/v1/assets/permissions` with subjectType Universe, action Use, scope asset-permissions:write. Afterwards look for "does not have permission" in the log of the Roblox player.
2. **Capsule run.** Open `assets/.local/Release/Capsule Run.rbxlx`. File → Publish to Roblox As → “You Asked For This!” → Add as a new place. The name has to be exactly `Capsule Run`, because the lobby finds it by that name.
3. **Lobby.** Open `assets/.local/Release/Lobby.rbxlx`. File → Publish to Roblox As → “You Asked For This!” → choose the start place → overwrite. This replaces the old baseplate prototype. Its earlier versions stay in the version history.
4. **Settings.** Creator Hub → the experience → Security: allow HTTP requests, which the word count needs. Server size: 4 for Capsule Run. The agent can set that once the place exists.
5. **Testers.** In Studio: File → Invite early testers.

Step 3 decides what people get when they press Play. An agent never does it without a yes from Thac.

## The big update · published by Thac on 1 January 2027 at 20:39

Tutorial (new, place 124443130075415, one player per server, as Thac wants), Capsule Run version 12 and Lobby version 20. Old servers restarted at 20:42.

Three places this time. They share their saved data, so publish all of them one right after the other.

**First the sounds.** Packs 9 and 10 are uploaded, entered and allowed in the experience since 20:04. Upload `Pack11.ogg`, and `Pack12.ogg` if there is one, from `Downloads/DoubleG Upload` on create.roblox.com (Creations → Development Items → Audio) as `YAFT Sounds 11` and `YAFT Sounds 12`, and send the agent the numbers. It enters them into the three files and says when they are ready.

1. Open `assets/.local/Release/New/Tutorial.rbxlx`. File → Publish to Roblox As → “You Asked For This!” → **Add as a new place**. The name has to be exactly `Tutorial`, because the lobby finds it by that name. Until it exists the lobby shows no tutorial.
2. Open `assets/.local/Release/New/Capsule Run.rbxlx`. File → Publish to Roblox As → “You Asked For This!” → the place `Capsule Run` → overwrite.
3. Open `assets/.local/Release/New/Lobby.rbxlx`. File → Publish to Roblox As → “You Asked For This!” → the start place → overwrite.
4. Tell the agent. It checks the versions and restarts the old servers.

**New in the lobby:** the tutorial with the boss, sixteen offices behind the workshop, inventory without a limit, the index, levels and ranks, profiles, daily and playtime rewards, the contract of the day, buttons on both sides of the screen.

**New in the capsule run:** the moon and the underwater place, octopus, frog, grandma, crocodile, Santa and rat as monsters, nine new things to catch from the potato to the crown, a real tornado, working tools, side jobs, locks and trouble on the way, crew awards, new effects, and the capsule no longer runs away with SWAP.

**Also new since the files of 14:05:** the airport, the jungle and the swimming pool, the seven monsters, four objectives and four problems of the newest wave, a closing sound of its own for every place, and about forty sounds that had been finished but were never played: the game still used stand-ins for them.

**Repaired:** the published game only ever gave 14 kinds of items, because 116 finished models had never been installed, and the lobby showed them with the wrong picture. The extra pocket was lost after the first contract. Things a trick had thrown sank into the floor. Monsters that attack from a distance could stop inside a wall. Displays such as WARMTH stayed on in the next place.

**Checked:** each of the three files was played in Studio with one player from the uploaded models and pictures, without script errors. All 738 new files load. **Not tested:** two real players, the trips between the places, a real phone or controller, real purchases. The version before is in `assets/.local/Release/old/0101f`.

## Published by Thac on 1 January 2027 at 05:45, old servers restarted

**Both places changed.** Publish both, one right after the other.

1. Close the Studio window that still shows the old Capsule Run, without saving.
2. Open `assets/.local/Release/New/Capsule Run.rbxlx`. File → Publish to Roblox As → “You Asked For This!” → the place `Capsule Run` → overwrite.
3. Open `assets/.local/Release/New/Lobby.rbxlx`. File → Publish to Roblox As → “You Asked For This!” → the start place → overwrite.
4. Tell the agent, or shut down all servers in Creator Hub.

**Capsule run:** the asked place always loads, roofs break on every floor, whatever is carried is seen in front, mutations multiply, the chocolate river carries downstream, bare ground around the capsule, a sheet with every monster and problem, a map outside in every place, a closing sound per place, every item counts as a find.

**Lobby:** pads with invisible walls that only LEAVE opens, a hosting form with − and + and three clear keys, the money board shows what is owned now, best find works.

**Checked:** 84 loads of 21 places in the way the published game runs, both files started in Studio with one player without errors or warnings, the pads walked and jumped against, the form with a real mouse. **Not tested:** two real players, a real phone or controller, and both boards in the published game. The version before is in `assets/.local/Release/old/0101e`.

## The capsule run of 1 January 2027, 04:15

Only the capsule run changed. The lobby that is online stays.

1. Open `assets/.local/Release/New/Capsule Run.rbxlx`. File → Publish to Roblox As → “You Asked For This!” → the place `Capsule Run` → overwrite.
2. Tell the agent. It checks the version and restarts the old servers.

**New:** no rock in front of the capsule, the round always ends when the clock does, LEAVE works after every task, no marker for the capsule, items can be dropped on full slots, and whoever is down watches a teammate.

**Checked in this very file, one player:** the cavern with feeding and the kaiju, LEAVE with the E key, the vote, going deeper, the clock running out aboard and outside. No script errors in the game's own code. The version before is in `assets/.local/Release/old/0101c`.

**Try first, with two people:** go down and watch the other one, switch with the arrows, get carried home.

## Newest files, 1 January 2027

**Published on 1 January 2027 at 03:15**, lobby version 18 and capsule run version 8. The steps, for the next time: publish both, one right after the other.

1. Open `assets/.local/Release/New/Capsule Run.rbxlx`. File → Publish to Roblox As → “You Asked For This!” → the place `Capsule Run` → overwrite.
2. Open `assets/.local/Release/New/Lobby.rbxlx`. File → Publish to Roblox As → “You Asked For This!” → the start place → overwrite.
3. Creator Hub → the experience → shut down all servers, so that nobody stays on the old version.
4. The agent can restart the old servers itself (POST /cloud/v2/universes/{id}:restartServers), so step 3 is only a fallback. The five gift products are on sale. They stay off the store page, because a gift bought there has nobody to go to.

The five passes have been on sale since 1 January.

**New:** the loading screen can be skipped, lobby screens no longer darken the room, music in the lobby, an empty run is over, and passes can be given to anybody by name or number.

**Checked:** both files played in Studio with one player. The skip buttons, the shop, the passes and the start of a contract work without script errors. The capsule run file of 31 December still had a test helper in it, AutoTask. It is gone, and release.luau removes it from now on.

**Try with two real accounts first:** buy a pass, give a pass to somebody here and to somebody away, the trip to the run and back, and leaving a run until it is empty.

**Sounds:** the 70 newest are in, from pack 8. Three are too weak and stay silent: the brainrot song, the goose hiss and the graveyard air.

The files before this are in `assets/.local/Release/old/0101`, the same version without pack 8 in `old/0101b`.

## Files of 31 December 2026, the holiday run

Published on 1 January 2027 at 00:03. The files of 03:15 replace them.

Done already: the content questionnaire, data deletion and the leaderboard template `TopFind`.

**What is new for testers**

| Area | New |
| --- | --- |
| Places | Cavern, graveyard, farm, arctic, hotel, Candyland and volcano. City, castle, circus and museum made again. Tall halls in school, hospital, prison, station and mansion |
| Floors | School, mansion, museum, station, city and supermarket 2, hospital, prison, hotel and the castle keep 3, the cavern has a second one below |
| Jobs | Ten objectives besides catching, items with rarities and mutations, special finds, depths without an end |
| Difficulty | Hard words mean more traps, stronger monsters and targets that are harder to fetch, and they pay more |
| Lobby | Shop, passes, four leaderboards, invitations, settings |

**Checked before the handover:** both files were opened and played in Studio with uploaded files only. All 950 pictures load. The lobby opens its shop, passes and leaderboards, and the run goes from the film to the contract. Two simulated players finished contracts together on the same code.

**Try with two real people first:** an invitation, the trip from the lobby to the run and back, carrying somebody up a staircase, leaving and coming back. Studio cannot test the trip.

Warnings such as “No asset content representation found” in the Output are harmless. Roblox asks for a newer format first and then loads the picture.

The files before this are in `assets/.local/Release/old/1231b`.

## Earlier files, 31 December 2026, first person

These are the ones online now.

- The mouse is free whenever a screen is open, in the run and in the lobby.
- You see your own arms, and things lie in your hands. A carried teammate lies lower, so you can see where you walk.
- The files before this are in `assets/.local/Release/old/1231`.

## New files, 31 December 2026

Both files hold the 12 changes from Thac's first playtest. Publish both, because the goods, the buyer and coming back need the new lobby and the new run together.

1. Open `assets/.local/Release/Capsule Run.rbxlx`. File → Publish to Roblox As → “You Asked For This!” → the place `Capsule Run` → overwrite.
2. Open `assets/.local/Release/Lobby.rbxlx`. File → Publish to Roblox As → “You Asked For This!” → the start place → overwrite.

Server sizes are set: 4 for Capsule Run, 16 for the lobby. The files before this are in `assets/.local/Release/old/1230`. New pictures can report “No asset content representation found” for a while after the upload. Roblox is still preparing them then, so wait and look again.

What to try with two people: leave in the middle of a run and come back from the lobby, bring something home in your hands and sell it to the raccoon, and vote with two lamps.

## State on the evening of 30 December 2026

- Both places are published, and the experience belongs to the group DoubleG Studio. HTTP requests are allowed. Server size was 16 for both.
- The icon is assets/previews/Concept_Game_Icon_A.png and the thumbnail Concept_Game_Thumbnail_A.png, in upload size in assets/.local/Upload.
- Capsule Run and Tutorial have their own since 1 January 2027: Concept_Run_Icon_A, Concept_Run_Thumbnail_A, Concept_Tutorial_Icon_A and Concept_Tutorial_Thumbnail_A in assets/previews, drawn with gpt-image-2.6-sunburst on ElevenLabs. Upload sizes are in assets/.local/Upload. Thac sets them in Creator Hub.
- **The agent cannot upload to the group.** Roblox answers 403 for the group although asset:write is granted. Everything uploaded before belongs to Thac's own account. The six sound packs still loaded in Studio after the transfer. Whether they do in the published game is open.
- The content questionnaire is answered as in [all ages](ALL_AGES.md).
- Still open: one full round in the published game, with the trip to the run and back, saved money and sound.

## The word count

Words the game does not know go to the website, which shows them publicly and hands them to the Discord bots.

1. Make up one long random text.
2. Netlify → site doubleg.cc → environment variables: `GAME_WORDS_KEY` with this text. Deploy again.
3. Creator Hub → the experience → Secrets: name `WordsKey`, the same text, domain `doubleg.cc`.

Never put the text into this repository or a chat. Without it the words wait in a data store and are not lost.

## How the files are made

Nothing in them may point to this computer. Pictures and models are uploaded one by one, sounds in six packs, because Roblox takes only 100 sounds in 30 days.

| Step | Command |
| --- | --- |
| What still has to be uploaded | `python scripts/publish/upload.py plan`, then the printed line in Edit in the Studio window of the **published** lobby. A file that is only on this computer has no right to upload. |
| Take the numbers over | `python scripts/publish/upload.py take <answer.json>` |
| Sounds into packs | `python scripts/publish/sounds.py pack`, afterwards `sounds.py done Pack1 <number>` for each |
| Numbers into the code | `python scripts/publish/book.py` writes src/common/shared/Published.luau |
| Optional modules | Modules for ServerScriptService.Extras lie outside Git. pack.sh and release.py take them along when they are on this computer and leave them out otherwise, see src/common/server/Extras.luau and scripts/publish/extras.py |
| Clean a place | `python scripts/publish/release.py Run` or `Lobby` prints two lines for Studio, in Edit. The first swaps every model and picture for the uploaded one, the second removes test parts. Save afterwards. |

- Start the capsule run from a fresh copy of `CapsuleRun_Work.rbxlx` and install the newest code before the swap. The lobby only needs `dress.py code` when no model changed.
- Never save a release file with the test driver in it. Search the file for `RunDrive` and `rbxasset://textures/doubleg`, both have to be missing.
- Roblox keeps at most 1024 pixels a side. A sharper picture has to be cut into tiles, like the loading screen in scripts/art/loading.py.
- No SurfaceAppearance and no MaterialVariant goes into a published place. Roblox merges their pictures into texture packs, and on 30 December 2026 it could not find ours, which made the lobby grey. release.luau takes them off, so surfaces show their plain colour picture and the desert uses Roblox's own ground materials. **Always look at a capture after opening the saved file again**, because it still looked right before saving.

## Checks

| Check | State on 30 December 2026 |
| --- | --- |
| Lobby file from uploaded files only | 277 of 277 files in 3.2 seconds, 60 fps, party panel opens, no errors |
| Capsule Run file from uploaded files only | 1,460 of 1,460 files in 10.8 seconds, film, contract and 12 places load, no errors. The desert was checked in the version before, with the same files. |
| Loading screen on a phone screen | Looked at in Studio's phone view |
| Sounds from uploaded packs | Three sounds from each of the six packs play in Studio, all 222 lie inside their pack, music plays in both files. Roblox was still reviewing the packs. |
| Teleport from lobby to run and back, saved money, text filter, word count | Open. They only work in the published game. |
| Two to four real players, a real phone, a controller | Open |

## What makes a better prototype after that

1. Sounds in, and one full round with two people.
2. The deeper gameplay: side jobs, tools, locked doors, treasures and trouble. The code is finished on the branch feature/side-jobs. Its models are missing, so it stays off.
3. Beach and forest as open ground like the desert. They are the weakest places on the [ratings page](RATINGS.md).
4. The 14 weak sounds and the five weakest characters from the same page.
5. Fewer triangles in the lobby for weak phones, after measuring on one.

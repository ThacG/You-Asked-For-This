# Agent handover

Codex and Claude Code alternate on this repository. When one reaches its usage limit, the other continues. [AGENTS.md](../../AGENTS.md) governs both. Keep only the latest session here and move lasting evidence to [current state](CURRENT_STATE.md).

## Taking over

1. Read AGENTS.md, this page and [current state](CURRENT_STATE.md). Check Git status, branch and recent commits. Treat uncommitted files as the other agent's work until shown otherwise.
2. Verify the claims you depend on. Check for existing output before any generation. Look in the Asset Studio Library, its assets folder and the ignored assets/.local folder.
3. List Studio instances and pin the intended one by ID. Session IDs change on restart.
4. Confirm the other agent is idle. Only one agent at a time edits the repository, Studio, Blender or an Asset Studio build.

## Handing over

Update the section below before stopping and after each milestone, since a limit can arrive without warning. Record what is verified, what is only assumed, the next step, anything waiting on Thac or Mint, and local files outside Git. Leave uncommitted work described here. Name the agent in the commit trailer. Never record keys, tokens or session IDs.

## Latest session · 29 December 2026 · Claude Code

Thac picked shop B, dinosaur B and chicken C, and asked for a very detailed shop that is still generated, faster dinosaur attacks, a full outer-space view, and a finished film that stays clear of the capsule doors. **All of it is built and tested**, and the capsule now has a modelled outside too. The PC hung at 22:42 during a test run. Nothing was lost.

| Work | State |
| --- | --- |
| Shop, animals, attacks, space view, film, capsule outside | Runtime tested with one and two players. [Results](../plans/SUPERMARKET_SLICE.md) |
| Rule tests on the final code | 61 run, 60 shops, 38 chicken and 41 dinosaur checks pass |
| Two simulated players on the final code | 60 rescue checks, left behind three times, and the old shop all pass |

**Next step:** Thac's second playtest. Phase 4, events and twists, waits for a good verdict.

**Before any two-player test, check that about 8 GB of memory is free.** The test opens three more Studio windows and used about 5 GB. With a Roblox game, Medal and Discord open it ran out, which is the likely cause of the hang. Close other programs first and run one check at a time.

**Needed from Thac or Mint**

- A second playtest
- Approval to upload: about 325 mesh pieces, their pictures and 22 sounds
- A HUD choice and approval of [UI style](../art/UI_STYLE.md). The run uses plain placeholder panels until then.
- A verdict on the lobby
- Permission to create a private run place, for real teleports and saves
- The game server size set to 4 in Creator Hub
- A quick check with a real controller and a real phone
- Permission to commit

**Git:** nothing from this session or the Boss's Desk build is committed. Thac asked for no commit or push, so wait for a clear yes.

**Capsule run code:** the shop rules are in src/run/server/Shop/Layout.luau, the solid parts in src/run/server/Maps/BigShop.luau, and the models placed over them in ShopDress.luau beside it. Creature brains are in src/run/server/Creatures without any Roblox parts, CreatureService puts them in the map, CarryService handles rescues. StorageService owns the slots. On the client, CreatureController draws the animals, SceneryController the space view and cabin light, MoodController the shop's lamps, MirrorController the reflections in the wet floor (off on touch devices), and Fx.luau every Flare effect. The Workspace attribute BigShop turns the new shop on, in Studio only. Run rules and services are in src/run, shared saves, teleports and the loading screen in src/common, the film in src/run/first (Cinematic.luau for the shots, Sets.luau for the scenery), launch and rejoin in src/lobby. RunPlace and LobbyPlace are 0, which keeps every teleport a labelled stand-in. The lab holds a test-only script called RunDrive that is not in the repository.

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
| Dinosaur, chicken | ../creatures/dinosaur.py, chicken.py | assets/.local/Creatures | scripts/blender/creatures/stage.py |
| Capsule inside and outside | ../capsule/interior.py, outside.py | assets/.local/CapsuleRun | scripts/blender/capsule/stage.py |
| Loot, window rocks and moon | ../capsule/loot.py, scenery.py | its Loot or Window folder | The same |
| Film | ../capsule/film.py | its Film folder | The same |
| Shop | ../shop/shell.py, goods.py, fixtures.py, rooms.py, extras.py | its Shop folder | The same |

Bake the effects, skies and shop surfaces with `flare bake` on vfx/CapsuleRun, vfx/SpaceSky and vfx/ShopSurfaces. The capsule stage script copies them too. The first dinosaur and chicken are in assets/.local/Creatures/first. LightingStyle is Realistic, a place setting that must be set in Edit. Sounds are in assets/.local/Creatures/audio.

**Traps:** a night ClockTime turns the space sky black, so it stays at 14. Studio does not load local pictures into MaterialVariants, so surfaces are plain Textures. Anything behind Glass material hides pictures and particles, so the window pane is plain plastic. Call Body.unseat before moving a player by script, because a seated player drags the seat along.

**Boss's Desk lobby:** finished and waiting for review. The [brief](../maps/BossDeskLobby/BRIEF.md) has the numbers and the [map README](../../maps/BossDeskLobby/README.md) rebuilds it. The widest view draws about 665,000 triangles, so measure on a phone before any upload. The default Rojo project does not map src/lobby or src/run, so the cloud place is unaffected.

**Scrapyard lobby:** dropped, kept as reference. Rebuild its lab only from commit 0c59dfd.

**Other local files:** models, textures and sounds are in assets/.local/BossDesk, the old party looks in its PartyUI_old folder, and the loading and party pictures in assets/.local/LoadingArt. Studio's content folder holds preview copies. A full `dress.py` run deletes the older pad meshes that BossDesk_Lab still uses. Copies of them are in the Windows temp folder under padkeep.

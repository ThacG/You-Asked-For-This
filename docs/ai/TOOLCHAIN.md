# Toolchain

Last checked 29 December 2026 on the Windows 11 workstation with an RTX 5070 Ti. Rerun the check before relying on a row. Setup steps are in [development setup](../DEVELOPMENT_SETUP.md).

| Tool | Version | Check | State |
| --- | --- | --- | --- |
| Rojo | CLI 7.7.0, plugin 7.8.1 | `rojo build` | Build passes and the server answers on 34872. The cloud place holds a Rojo session lock. Live edits to src reach its Edit session, so test risky changes in a local build first. |
| Blender and rust-blender-mcp | 5.2 LTS and 0.7.0 | `rust-blender-mcp doctor` | Connected in guarded mode |
| Roblox Studio MCP | Bundled with Studio | List Studio instances | Connected |
| Asset Studio | 0.8.3 | `asset.bat doctor` | No failures. Companion on 3077, plugin paired, upload configured. |
| Anim Studio | 0.8.4 | `anim.cmd doctor` | Updated on 1 January 2027, all good. To update, run `anim service uninstall`, rename the old folder in the home folder and run the new installer. Companion on 3078. FFmpeg missing from PATH, so previews use mp4v. |
| Flare | 2.0.0 | `flare.bat doctor` | Updated from 1.8.1 on 1 January 2027, activated, skills new for Claude Code, Codex and Antigravity. CapsuleLaunch and DeskLife bake to the same files as before. Update with `flare update`. Its own cloud upload is not configured. A terminal that was open before the update still starts 1.8.1. |
| ElevenLabs | claude.ai connector | `claude mcp list` | Connected for Claude Code on 29 December 2026. Drew three lobby concept images and made the ten lobby sounds, for about 983 credits. On 30 December it drew the last cat and kaiju pictures (623 credits) and made seven sounds (about 58). Codex access is not set up or checked. |
| penui | 1.4.0 | `ping` and `usage` tools | Works in Claude Code. Codex: installed, not yet verified. See [penui notes](#penui-notes). |
| PhotoCraft | 0.25.0 | `claude mcp get photocraft`, or `python scripts/art/photocraft.py` from a script | Works, tested on 30 December 2026. Local scope for Claude Code in this folder. See [PhotoCraft notes](#photocraft-notes). |
| Draft Pro | 1.0.7 | `draft.bat tier` | Updated on 1 January 2027, checks and draws the Boss's Desk map. Installed under Downloads, so do not move or clean that folder. Use `draft.bat`, the launcher for Git Bash does not find its Python. Its installer cannot replace an existing skill file, so move the old SKILL.md files away first. |
| Codex CLI and Claude Code | 0.170.0 and 2.1.358 | `--version` | Codex signed in |
| Studio Mode for Claude Code | Own skill | `python ~/.claude/skills/studio/scripts/test_studio.py` | On Thac's computer, not in Git. `/studio help` lists the commands. See [working together](TEAMWORK.md#studio-mode). |
| Node, Git, Git LFS | 26.13.0, 2.55.0, 3.7.1 | `--version` | LFS patterns are in .gitattributes |
| Graphify | 0.9.138 | `graphify query` | Map of Thac's knowledge vault, only on Thac's computer. Installed on 30 December 2026 as the package graphifyy. |
| Selene and StyLua | Unpinned | None | Rokit shims fail because no manifest lists them |

## Differences between agents

| Capability | Codex | Claude Code |
| --- | --- | --- |
| Instructions | AGENTS.md | CLAUDE.md, which imports AGENTS.md |
| Studio and Blender MCP | Global Codex configuration | Roblox_Studio at local scope for this folder, blender at user scope |
| Draft, Asset Studio, Anim Studio, Flare | Skills in the user's .agents/skills | Skills in the user's .claude/skills |
| Concept images | Built-in image generation | `codex exec` draws them on the same subscription. When Codex is out, use ElevenLabs. Thac allowed that on 30 December 2026. |
| Asset Studio generation | Uses the Codex subscription | Runs the same CLI and still uses the Codex subscription. It stops when that limit runs out. |

The `claude` command is not on PATH. The VS Code extension bundles it. After a paid tool updates, check that both skill copies changed.

## Sound tools of our own

| Script | For |
| --- | --- |
| scripts/quality/ears.py | CLAP, a free listener on this computer. It says how well a sound fits words. It lives in assets/.local/Tools/ears. |
| scripts/quality/sounds.py | The rating of sounds and music, see the [quality gate](../QUALITY_GATE.md) |
| scripts/quality/hearing.py | gpt-6.3-astra hears sounds and music and rates them, through Codex (scripts/quality/astra.py) without credits, or through ElevenLabs. The average of three hearings counts. |
| scripts/audio/astra_make.py | Astra makes sounds in code from takes we have, hears them and improves them until a second Astra lets them pass. No credits, but Codex usage. |
| scripts/quality/judge.py | A free first look by Codex from a picture of the sound. Passes nothing. |
| scripts/audio/mix.py | Layers takes, changes pitch, adds bass and echo, and brings files to one loudness. `music` does a whole folder in stereo. |

`lune run scripts/luau/compile` compiles every script. It finds broken syntax that selene overlooks.

## Studio MCP notes

- Which hint shows follows PreferredInput. A key or a click from the test tool switches a simulated console to keyboard. Stop the device simulation and choose the console again to get the controller back.
- Studio blocks HTTP requests to localhost. To run a large installer, pack it into a local place with Rojo and load its source in Edit mode, as in the [lobby build](../../maps/ScrapyardLobby/README.md).
- A large local build can also be one `.rbxmx` file in Studio's content folder, loaded in Edit mode with `game:GetObjects`. The [Boss's Desk build](../../maps/BossDeskLobby/README.md) works this way.
- Studio remembers `rbxasset://` files by name. Give a changed file a new name or the old version stays.
- Flare's `review record` films the screen, so it fails when Studio is covered. Use the Studio MCP video capture instead.
- Local `rbxasset://` meshes and images live in a version-specific Studio folder and show only on this computer.
- Closing a place gives that Studio a new ID. Save first to avoid a prompt.
- Several Studios, Blender and a video recording can exhaust memory. If a tool reports an allocation failure, close what you started before retrying.
- **Multiplayer tests:** each simulated player needs about 2 GB of RAM and so does the server. Thac's page file now grows by itself. Judge by free RAM, because free virtual memory looks nearly empty while the page file grows. A test with 2 players left 6 GB of RAM free. Start tests with `StudioTestService:ExecuteMultiplayerTestAsync(1, "none")` and add players one at a time.
- Several places can be open together. List instances and pass the studio ID on every call. The ID changes a few seconds after a place closes.
- With a phone simulated, a click by instance path misses. Click the middle of the button plus the safe area on the left and top, and check with InputBegan where it landed.
- To test the camera in a small room, ask the Popper module inside PlayerModule where it would put the camera. Setting the camera from a script fights the player camera and gives false results.
- Plugin management APIs are denied to agents. To open Text to 3D, enable its widget in PluginGuiService, then use the plugin GUI tools.
- Selecting an asset in the Library starts Showcase. Press Export only with explicit approval, and never read Settings fields. Textures can take several seconds to load.
- Saving the cloud place creates a Roblox version. Saving the lab writes a local file.

## penui notes

- Registered at user scope for Claude Code by `npx -y penui-mcp@latest setup --client claude-code`. The key lives only in each agent's own settings. Never open, print or commit it. Setup does not write to this repository.
- Ping succeeds even with a rejected key. Only `usage` proves that the key works. A new key needs a window reload.
- **Free plan on 29 December 2026:** 3 builds a week and 8 a month, 30 icons a week and 90 a month, no AI images. Packs: Starter Frames, Game Buttons, Game Icon Pack and Penui Icons.
- **Cost:** `compose_units` uses 1 build for every 10 different pieces that are not icons. `get_luau` uses 1. Searching, previewing and `usage` are free.
- **Verified in Claude Code:** ping, usage, start_build, get_studio_workflow, list_packs, search_units, get_unit, suggest_icons and preview_units.
- Check the art before composing. Some local files hold the wrong picture, such as the green button's main layer, and `resize` tears art wider than 1,024 px.
- Artwork must be uploaded to Roblox before players can see it. Shapes and text made with `overlay` and `glyph` need no upload.
- Reading penui documents through the resource reader failed. Use `get_studio_workflow` instead.

## PhotoCraft notes

- Official build from the storytold/photocraft releases, checked against its SHA-256 list, portable in `%LOCALAPPDATA%/Programs/PhotoCraftPortable`. Undo: `claude mcp remove photocraft --scope local` and delete that folder.
- It may only read and write `%LOCALAPPDATA%/RobloxArt/You-Asked-For-This`: `parts` for drawn pieces, `source` for layered .pcraft files, `export` for pictures. That folder is outside Git and Rojo. Copy approved pictures to assets/previews.
- scripts/art/photocraft.py drives the same server from Python, also for Codex. It needs `fonttools` and `pillow`. scripts/art/party_concepts.py is a full example.
- One path with about a thousand parts makes version 0.25 stop. Split fields of dots.
- It only sees fonts that are installed in Windows. `letters()` turns Studio's own fonts into shapes. `text()` stays live text, but shows Inter where the game has Montserrat.
- Placing files works only through `doc_place`, never through `file.placeEmbedded`.

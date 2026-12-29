# DoubleG development setup

Start in the existing GitHub Desktop clone of ThacG/You-Asked-For-This. AI-Game-Studio and DoubleG-Website are separate projects. Game development needs no website, bot or deployment credentials.

## Establish the target

1. Read [AGENTS.md](../AGENTS.md), [progress](ai/CURRENT_STATE.md) and [design](DESIGN.md). Check status, origin, branch and recent commits. Preserve local art and any unfinished work.
2. In native Windows PowerShell check Git, Git LFS, Rojo, Node and npm versions. Use `py -0p` then `py -3.12 -c "import platform,sys; print(sys.version,platform.machine())"`. Look for x64 Python 3.12. Check `ffmpeg -version` in the shell that runs the animation build. A bundled executable can be added to that process's PATH. Keep dependencies in each vendor's private environment.
3. Verify global Codex registrations using `codex mcp list`. In Claude Code use `claude mcp get Roblox_Studio`. See [handoff](ai/HANDOVER.md) for tool access in each agent. Check the active profile's settings without printing secrets. Run [Blender doctor](BLENDER_SETUP.md), list sessions and read the scene at an explicit PID. Keep unsaved work separate and close only scratch instances you own.
4. List Studio instances with the official Studio MCP. Record the file or place ID, cloud state and Edit/Play mode. Pin every call to the chosen instance and recheck before mutating or saving. Start tests in a separate local Baseplate. No cloud save is needed. Local Ctrl+S writes a file. In a cloud place the same action can write a new version.
5. Inspect listening processes and the project's name in the Rojo UI. Reuse a matching server. Only when absent, run `rojo serve default.project.json` from the root. Verify the plugin connection and change preview separately. A listening port does not prove sync. For a disconnected check, run `rojo build default.project.json -o "$env:TEMP\DoubleGCheck.rbxlx"`. Never connect the supermarket project to the isolated elevator lab.

## Ownership and architecture

| Authority | Scope |
| --- | --- |
| Git and Rojo | `src/shared` → ReplicatedStorage/Contracts, `src/server` → ServerScriptService/StudioGame, `src/client` → StarterPlayer/StarterPlayerScripts/StudioGame |
| Capsule run | run.project.json builds its own place from `src/run`, `src/common` and `src/shared`. It borrows Loader, Ui and Kit from `src/lobby`. In Studio, saves and teleports are stand-ins that forget everything on stop. |
| Lobby | `src/lobby` and `src/common`, installed into the local lobby places by maps/BossDeskLobby/dress.py |
| Shared contract | Contract.lua rolls a fixed catalogue and advances deterministic round rules. Validate the catalogue before use. |
| Server | Shift.server.lua constructs Workspace/ShiftPrototype at runtime, validates proximity and deadlines, runs hazards and resets rounds. Keep persistent art outside this runtime tree. |
| Client | Hud.client.lua displays replicated status. Client input, visuals and markers have no authority over outcomes. |
| Studio | Manually placed instances, imported meshes, collision proxies, lighting and private test places. Review any proposal to sync Workspace for deletion risk first. |
| Art and plans | Reviewed original plans, Blender sources, exports, texture maps and cards follow [asset policy](ASSETS.md). Local bakes, generated installation payloads and test places remain private and ignored. |
| Published references | Record approved creator, asset ID, revision and consuming feature on the card only after verification. Local content URLs and temporary animation IDs are workstation previews. |

## Discover paid tools locally

Read the matching user skill under `%USERPROFILE%\.agents\skills\<name>\SKILL.md` and resolve its install folder. Check the installed buyer guide, licence and CLI help. Use a fresh Codex thread after adding skills. Reload VS Code if discovery remains stale. Use the installed copy when the package in Downloads is older. If a skill points into Downloads, preserve it until a planned relocation. Never move a working virtual environment in place.

| Skill | Verify in its own install directory | Follow-up |
| --- | --- | --- |
| draft | `./draft.bat tier`, `./draft.bat assets`, `./draft.bat gen --status` | Check both standalone detection and bundled fallback. Read [map workflow](MAP_WORKFLOW.md). |
| asset-studio | `./asset.bat doctor`, `./asset.bat models`, `./asset.bat service status` | Prefer the standalone user installation RobloxAssetStudio. Check Codex sign-in, reference route, Blender and companion on loopback 3077. See [asset pipeline](ASSET_PIPELINE.md). |
| anim-studio | `./anim.cmd doctor` | Check R6/R15, FFmpeg, paired plugin and companion on loopback 3078. See [animation](ANIMATION_WORKFLOW.md). |
| flare | `./flare.bat doctor --check-write --json` | Review readiness flags privately. Separate activation, local content writes and optional uploads. Read [VFX](VFX_WORKFLOW.md). |

For missing Asset Studio pairing, verify the personal plugin folder and run documented setup only for the affected installation. Use `start.bat` for a stopped manual companion. Avoid a second listener. Restart Studio after saving if a newly installed plugin is missing. Grant only the intended local companion permission when prompted. Keep cloud APIs and production settings unchanged.

Treat vendor code and diagnostics as private. Never paste keys, log pairing records or commit installed runtimes. For a new licence, show the agreement and obtain explicit acceptance where required. Enter purchase keys directly into the official installer. Use the signed-in Codex subscription, never shared service keys.

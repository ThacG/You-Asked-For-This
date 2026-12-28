# Toolchain

Last checked 29 December 2026 on the Windows 11 workstation with an RTX 5070 Ti. Rerun the check before relying on a row. Setup steps are in [development setup](../DEVELOPMENT_SETUP.md).

| Tool | Version | Check | State |
| --- | --- | --- | --- |
| Rojo | CLI 7.7.0, plugin 7.8.1 | `rojo build` | Build passes and the server answers on 34872. The cloud place holds a Rojo session lock. Live edits to src reach its Edit session, so test risky changes in a local build first. |
| Blender and rust-blender-mcp | 5.2 LTS and 0.7.0 | `rust-blender-mcp doctor` | Connected in guarded mode |
| Roblox Studio MCP | Bundled with Studio | List Studio instances | Connected |
| Asset Studio | 0.8.3 | `asset.bat doctor` | No failures. Companion on 3077, plugin paired, upload configured. |
| Anim Studio | 0.8.3 | `anim.cmd doctor` | All good. Companion on 3078. FFmpeg missing from PATH, so previews use mp4v. |
| Flare | 1.8.1 | `flare.bat doctor` | Activated. Its own cloud upload is not configured. |
| ElevenLabs | claude.ai connector | `claude mcp list` | Connected for Claude Code on 29 December 2026. Drew three lobby concept images. No audio generated yet. Codex access is not set up or checked. |
| Draft Pro | 1.0.5 | `draft.bat tier` | Works. Installed under Downloads, so do not move or clean that folder. |
| Codex CLI and Claude Code | 0.170.0 and 2.1.358 | `--version` | Codex signed in |
| Node, Git, Git LFS | 26.13.0, 2.55.0, 3.7.1 | `--version` | LFS patterns are in .gitattributes |
| Selene and StyLua | Unpinned | None | Rokit shims fail because no manifest lists them |

## Differences between agents

| Capability | Codex | Claude Code |
| --- | --- | --- |
| Instructions | AGENTS.md | CLAUDE.md, which imports AGENTS.md |
| Studio and Blender MCP | Global Codex configuration | Roblox_Studio at local scope for this folder, blender at user scope |
| Draft, Asset Studio, Anim Studio, Flare | Skills in the user's .agents/skills | Skills in the user's .claude/skills |
| Concept images | Built-in image generation | Draft can call Codex for images, using the same subscription. Blender renders are the fallback. |
| Asset Studio generation | Uses the Codex subscription | Runs the same CLI and still uses the Codex subscription. It stops when that limit runs out. |

The `claude` command is not on PATH. The VS Code extension bundles it. After a paid tool updates, check that both skill copies changed.

## Studio MCP notes

- Studio blocks HTTP requests to localhost. To run a large installer, pack it into a local place with Rojo and load its source in Edit mode, as in the [lobby build](../../maps/ScrapyardLobby/README.md).
- Local `rbxasset://` meshes and images live in a version-specific Studio folder and show only on this computer.
- Closing a place gives that Studio a new ID. Save first to avoid a prompt.
- Several Studios, Blender and a video recording can exhaust memory. If a tool reports an allocation failure, close what you started before retrying.
- The cloud game and the elevator lab can be open together. List instances and pass the studio ID on every call.
- Plugin management APIs are denied to agents. To open Text to 3D, enable its widget in PluginGuiService, then use the plugin GUI tools.
- Selecting an asset in the Library starts Showcase. Press Export only with explicit approval, and never read Settings fields. Textures can take several seconds to load.
- Saving the cloud place creates a Roblox version. Saving the lab writes a local file.

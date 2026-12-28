# Agent handoff

Codex and Claude Code alternate on this repository. When one reaches its usage limit, the other continues. [AGENTS.md](../AGENTS.md) governs both. Keep only the current handoff here and move finished evidence to [progress](PROGRESS.md).

## Taking over

1. Read AGENTS.md, this page and progress. Check Git status, branch and recent commits. Treat uncommitted files as the other agent's work until shown otherwise.
2. Verify the claims you depend on. Check for existing output before any generation. Look in the Asset Studio Library, its assets folder and the ignored assets/.local folder.
3. List Studio instances and pin the intended one by ID. Session IDs change on restart.
4. Confirm the other agent is idle. Only one agent at a time edits the repository, Studio, Blender or an Asset Studio build.

## Handing over

Update the section below before stopping and after each milestone, since a limit can arrive without warning. Record what is verified, what is only assumed, the next step, anything waiting on Thac or Mint, and local files outside Git. Commit finished work with the agent named in the commit trailer. Never record keys, tokens or session IDs.

## Tool access

| Tool | Codex | Claude Code |
| --- | --- | --- |
| Studio MCP | Global Codex configuration | Local project scope, server name Roblox_Studio. Reload the VS Code window after adding it. |
| Blender MCP | Global Codex configuration | Not registered. Use the same guarded executable and arguments. See [Blender setup](BLENDER_SETUP.md). |
| Draft, Asset Studio, Anim Studio, Flare | Skills under .agents/skills | Skills under .claude/skills |
| Asset Studio generation | Signed-in Codex | The same CLI. It still uses the Codex subscription, so it stops when that limit runs out. |

## Current state · 29 December 2026

Last agent: Claude Code, continuing from Codex.

- DG_MaintenanceToolbox_01 is generated, reviewed and showcased. Do not regenerate it. See its [card](assets/DG_MaintenanceToolbox_01.md).
- **Waiting on Thac:** press Export to Studio in the DG_Elevator_Lab window, not in the cloud game.
- **Next:** inspect the exported MeshPart in the lab for size, triangle count, SurfaceAppearance maps, asset IDs and owner. Record the results on the card.
- **Then:** the two-client and touch rehearsals listed in progress.
- DoubleGLiftPanel files are untracked on purpose. LFS patterns must be agreed before committing binaries.

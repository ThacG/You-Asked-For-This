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

**Completed:** verified, exported and checked DG_MaintenanceToolbox_01 with approval from Thac. Set up this shared documentation and Git LFS. Fixed players being stranded under the market after dying or falling.

**Files:** src/server/Shift.server.lua, .gitattributes, DoubleGLiftPanel files, CLAUDE.md, AGENTS.md, README.md, docs/ai, the asset [cards](../assets/DG_MaintenanceToolbox_01.md) and the setup and asset pipeline guides.

**Gameplay change:** joining and respawning players now arrive in the lift. After a catch, dying or falling sends them to the same setback point as the hazard, so nobody can extract by resetting.

**Outside Git:** registered Studio and Blender MCP for Claude Code and installed its Flare skill. The Codex configuration is unchanged. The exported toolbox is saved in the ignored lab file.

**Tests:** runtime tested with one client in a throwaway local place: joining, respawning and falling in both phases, extraction and the next round. The original script reproduced the fault. Contract cases passed 16 of 16, all source parsed and the Rojo build passed. Two clients, touch and the cloud place in Play mode are untested.

**Git:** feature/doubleg-development-pipeline is pushed to GitHub with its LFS files. No pull request is open. The source fix synced through Rojo to the open cloud place, which has not been published.

**Needed from Thac:** choose a lobby concept direction. The server size and two-client test are deferred.

**Next:** lobby brief and concept art, then the greybox. See the roadmap in [tasks](TASKS.md). Do not regenerate or export the toolbox again.

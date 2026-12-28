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

**Completed:** wrote the Dispatch HQ lobby [brief](../maps/DispatchLobby/BRIEF.md) and rendered concept version 1 in Blender. Thac chose this direction with pneumatic tubes. Earlier the same day: exported and verified the toolbox, set up shared documentation and Git LFS, and fixed respawning.

**Files:** docs/maps/DispatchLobby, assets/previews/DispatchLobby_Concept_v1.png, the matching Blender scene in assets/blender/environments, scripts/blender/dispatch_lobby_concept.py, CLAUDE.md and docs/ai.

**Outside Git:** Blender MCP for Claude Code moved from local to user scope. The Codex registration is unchanged. The exported toolbox is saved in the ignored lab file.

**Tests:** Blender doctor and a live scene read passed. Concept renders were reviewed by eye. The brief's acceptance numbers have not been measured. The respawn fix was tested earlier with one client. Two clients and touch are untested.

**Git:** the lobby work is committed locally on feature/doubleg-development-pipeline and not pushed.

**Needed from Thac or Mint:** approve or change the lobby brief and concept.

**Next:** after approval, greybox the lobby in Draft Pro from the brief and measure its acceptance numbers. An illustrated concept is optional once the Codex limit resets. Do not regenerate or export the toolbox again.

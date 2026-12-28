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

**Completed:** drew five version 2 lobby concepts in Blender, takes A to E, with the futuristic layer Thac asked for. Earlier the same day: wrote the Dispatch HQ lobby [brief](../maps/DispatchLobby/BRIEF.md) and concept version 1, exported and verified the toolbox, set up shared documentation and Git LFS, and fixed respawning.

**Files:** docs/maps/DispatchLobby, the DispatchLobby_Concept files in assets/previews and assets/blender/environments, scripts/blender/dispatch_lobby_v2, scripts/blender/dispatch_lobby_concept.py, CLAUDE.md and docs/ai.

**Outside Git:** Blender MCP for Claude Code moved from local to user scope. The Codex registration is unchanged. The exported toolbox is saved in the ignored lab file.

**Tests:** Blender doctor and a live scene read passed. All concept renders were reviewed by eye. The brief's acceptance numbers have not been measured. The respawn fix was tested earlier with one client. Two clients and touch are untested.

**Git:** the lobby work is committed locally on feature/doubleg-development-pipeline and not pushed.

**Feedback:** Thac rejected all lobby concepts so far. The lobby needs several room capsules where a host sets the player count, then launches the group into the real game. It needs no lift, bolder capsule designs, and illustrated images instead of Blender renders.

**Waiting:** the Codex image limit resets at 05:56 on 29 December 2026. Claude Code scheduled the four version 3 takes for shortly after 06:00, but only while its session stays open. Check assets/previews for Lobby_Concept_v3 files first, then draw only the missing ones with docs/maps/DispatchLobby/concept_prompts_v3.py, using the Python in the Draft install.

**Needed from Thac or Mint:** choose a version 3 take once drawn.

**Next:** draw and review the version 3 takes. After one is chosen, write its layout and numbers in the brief, get approval, then greybox in Draft Pro. Do not regenerate or export the toolbox again.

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

**Completed:** drew four version 3 lobby concepts in Blender with ink lines and a painted finish. Each shows several themed room capsules and no lift. Earlier the same day: concept versions 1 and 2, both rejected, the toolbox export, shared documentation, Git LFS and the respawn fix.

**Files:** docs/maps/DispatchLobby, the Lobby_Concept_v3 files in assets/previews and assets/blender/environments, scripts/blender/lobby_v3, which imports scripts/blender/dispatch_lobby_v2/kit.py, and docs/ai.

**Outside Git:** Blender MCP for Claude Code moved from local to user scope. The Codex registration is unchanged. The exported toolbox is saved in the ignored lab file.

**Tests:** Blender doctor and a live scene read passed. All concept renders were reviewed by eye. The brief's acceptance numbers have not been measured. The respawn fix was tested earlier with one client. Two clients and touch are untested.

**Git:** the lobby work is committed locally on feature/doubleg-development-pipeline and not pushed.

**Feedback:** Thac rejected versions 1 and 2. The lobby needs several room capsules where a host sets the player count, then launches the group into the real game. It needs no lift and bolder capsule designs. Thac first asked for illustrated images, then asked for Blender because Codex was the only image generator and was locked.

**Waiting:** nothing is scheduled. The planned Codex image run was cancelled.

**Needed from Thac or Mint:** choose a version 3 take or a mix. The recommendation is B, the Scrapyard Launchpad.

**Next:** write the layout and numbers for the chosen take in the brief, get approval, then greybox in Draft Pro. Render the concept scenes one at a time, since two at once ran out of GPU memory. Do not regenerate or export the toolbox again.

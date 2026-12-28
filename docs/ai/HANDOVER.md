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

**Completed:** Thac chose take B. Built the Scrapyard Launchpad lobby in a private local place: five detailed capsules, about 30 supporting models, the Draft layout, a sunset sky, live signs and consoles, and the PodLaunch effect made with the Story Method.

**Outcome:** Thac does not like this lobby and will try a new one once image generation is available. Do not continue, upload or refine it. The reason was not given, so ask. The files stay as reference, and the room code, launch effect and build tools may be reusable.

**Files:** docs/maps/ScrapyardLobby, maps/ScrapyardLobby, scripts/blender/scrapyard_lobby, vfx/PodLaunch, src/lobby, lobby.project.json and two captures in assets/previews. The default Rojo project does not map src/lobby, so the cloud place is unaffected.

**Outside Git:** models, textures and the lab place are in assets/.local/Scrapyard. Studio's content folder holds preview copies. The [map README](../../maps/ScrapyardLobby/README.md) rebuilds all of it.

**Tests:** Draft reported no errors or warnings. One desktop client walked to every deck, launched all five capsules, overlapped two launches and was refused when pressing from off the deck. Every capsule returned and the effect cleaned up. Output had no errors. The measured numbers are in the [brief](../maps/ScrapyardLobby/BRIEF.md).

**Not tested:** phones, several players, reduced motion, late joining, streaming on slow devices.

**Not built:** host choice, player limit, friends-only rooms, leaving, the teleport and sound. The "Test launch" button exists only in Studio.

**Git:** committed locally on feature/doubleg-development-pipeline and not pushed.

**Audio:** use ElevenLabs for music, voice lines and sound effects. The connector works in new Claude Code sessions. Nothing has been generated.

**Needed from Thac or Mint:** what they disliked, and the direction for the new lobby.

**Next:** when Codex image generation is available, draw new illustrated lobby concepts with several room capsules and no lift. After a concept is chosen, get the brief approved, then show a plain Draft Pro layout and wait for approval before any detailed models or effects.

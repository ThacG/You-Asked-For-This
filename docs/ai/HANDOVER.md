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

**Outcome:** Thac does not like this lobby and will try a new one once image generation is available. Do not continue, upload or refine it. Thac found the walls bland and disliked the overall look. The files stay as reference, and the room code, launch effect and build tools may be reusable.

**New concepts:** three images drawn with ElevenLabs are in assets/previews. The prompts are in the ElevenLabs flow "Lobby concepts v4".

- Lobby_Concept_v4A: the Boss's Desk, a tiny village on a giant office desk at night.
- Lobby_Concept_v4B: the Wandering Head Office, a town on a giant tortoise above the clouds.
- Lobby_Concept_v4C: Grocery Falls, a valley village among giant spilled groceries.

**Chosen:** Thac picked v4A. The [Boss's Desk brief](../maps/BossDeskLobby/BRIEF.md) is approved, with players spawning in the middle and the capsules in a half ring facing them.

**Plain layout:** built in Draft Pro from maps/BossDeskLobby and imported into a private place, assets/.local/BossDesk/BossDesk_Lab.rbxlx. Draft reported no errors or warnings. One desktop client reached every pad and place and climbed the mug balcony without jumping. It is blocks only, with daylight and review labels. Room code, lighting, models, effects and sound are not in it. The [map README](../../maps/BossDeskLobby/README.md) rebuilds it.

**Scrapyard files:** docs/maps/ScrapyardLobby, maps/ScrapyardLobby, scripts/blender/scrapyard_lobby, vfx/PodLaunch, src/lobby, lobby.project.json and two captures in assets/previews. The default Rojo project does not map src/lobby, so the cloud place is unaffected.

**Outside Git:** models, textures and the lab place are in assets/.local/Scrapyard. Studio's content folder holds preview copies. The [map README](../../maps/ScrapyardLobby/README.md) rebuilds all of it.

**Scrapyard tests:** Draft reported no errors or warnings. One desktop client walked to every deck, launched all five capsules, overlapped two launches and was refused when pressing from off the deck. Every capsule returned and the effect cleaned up. Output had no errors. The measured numbers are in the [brief](../maps/ScrapyardLobby/BRIEF.md).

**Not tested:** phones, several players, reduced motion, late joining, streaming on slow devices.

**Not built:** host choice, player limit, friends-only rooms, leaving, the teleport and sound. The "Test launch" button exists only in Studio.

**Git:** committed locally on feature/doubleg-development-pipeline and not pushed.

**Audio:** use ElevenLabs for music, voice lines and sound effects. Thac gave standing permission for anything sound related. The connector works in Claude Code. No audio has been generated.

**Needed from Thac or Mint:** approval of the Boss's Desk plain layout.

**Next:** After the layout is approved, finish only the mug, the lunchbox capsule and the lighting, then show Thac before making the rest.

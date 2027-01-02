# Agent handover

Codex and Claude Code alternate on this repository. When one reaches its usage limit, the other continues. [AGENTS.md](../../AGENTS.md) governs both. Keep only the latest session here and move lasting evidence to [current state](CURRENT_STATE.md). Where code, lab places and model scripts are, and the Studio traps, stands [there too](CURRENT_STATE.md#where-things-are).

## Taking over

1. Read AGENTS.md, this page and [current state](CURRENT_STATE.md). Check Git status, branch and recent commits. Treat uncommitted files as the other agent's work until shown otherwise.
2. Verify the claims you depend on. Check for existing output before any generation. Look in the Asset Studio Library, its assets folder and the ignored assets/.local folder.
3. List Studio instances and pin the intended one by ID. Session IDs change on restart.
4. If the other agent is still working, follow [working together](TEAMWORK.md). Only one agent at a time uses Studio, Blender or an Asset Studio build, or edits the main folder.

## Handing over

Update the section below before stopping and after each milestone, since a limit can arrive without warning. Record what is verified, what is only assumed, the next step, anything waiting on Thac or Mint, and local files outside Git. Leave uncommitted work described here. Name the agent in the commit trailer. Never record keys, tokens or session IDs.

## Latest session · 2 January 2027 · Claude Code

**The [big update](../plans/BIG_UPDATE.md) runs around the clock since 01:35, on Thac's word.** It ends with `/stop`. Several helpers work in worktrees of their own, and everything is merged into feature/doubleg-development-pipeline. Studio, Blender and the main folder belong to the lead. The state of every point is in the list itself. Nothing of this day is online.

| Work | State at about 11:15 |
| --- | --- |
| Points 1 to 12, 14, 16, 17, 21, 22, 24, 25 | Done, most of it seen in Studio with one player. What was not seen stands behind each point |
| 13, the change to the extras | Built, needs a new Capsule Run file |
| 15, word pairs | Rules and code done. Three pictures missing, not played. Content is private |
| 18, items and abilities | All 30 built, seen and rated. Conflict of interest (9.1, with a film), Out of office (9.1), Notice of termination (9.1, with a film and its own form), Immortality clause (9.1, with a film), Promotion (9.1, with a film), Final deadline (9.1, with a film), Hundred-hit shift (9.1, with a film), Fire drill (9.1), Staff entrance (9.0), Forbidden stapler scroll (9.0), Company magnet (8.9), Ctrl+Z (8.9), Triple espresso (8.9), Sticky note (9.0), Going up (8.9), Lunch break stops time inside a ball of 32 studs (9.0), Personal space (8.9), Firm handshake (9.0, with a film). The 114 sounds of the first 25 are made and rated (67 passed, 47 at their limit) and wait in Pack15.ogg for the upload by Thac, stand-ins play until then. Book them with assets/.local/SoundRound_2027-01-02f/book15.py. Those of the last five (Pr*, Cl*, Nt*, Aw*, Ci*) are being made for Pack16 |
| 19, huge monsters | All ten have rules, models and effects. All effects rated 8.6 to 9.0. They wait for their upload |
| 29, places and problems that clash | Rules, contract lines, index page and tests done (28 pairs, src/run/shared/Meets.luau). Own models and effects (MeetFx, rated 8.6 and 8.8), seen with one player |
| 20, new places | Zoo (8.7) and cruise ship (8.8) finished, wait for uploads. Rules and map of the theme park are merged, its 31 sounds wait as Pack17 for the upload by Thac, its models are missing |
| 23 and 28, houses and stairs | Every place tested without Studio. Monsters follow people upstairs, two at once at most, tall ones wait outside. **Houses are no longer safe** from monsters of a person's size. Their searches pause and are shared out over several steps of the server |
| 26, looks and decorations | 40 looks and ten decorations built and seen in Studio by one player |
| 27, modes | Quick shift and Monster shift tried with one player. Story: all ten chapters built and played by one player, not rated. They are private |
| Sounds | Packs 13 and 14 are uploaded and booked. Packs 15 to 18 wait for the upload by Thac. Pack18 holds 20 sounds for [what loot does](../plans/LOOT.md#the-sounds-of-the-habits) and OtSurge and OtSnuff for Overtime, book it with assets/.local/SoundRound_2027-01-03b/book18.py. None failed, 154 are used at their limit |

**Held back outside Studio:** zoo, cruise ship, their twelve items and the ten huge monsters. `Unfinished.luau` and `scripts/publish/waiting.py` hold them until their models are uploaded.

**Up to five helpers beside the lead again** (Thac, 2 January, 21:55), each in a worktree of its own. Codex still runs one job at a time.

**Full test run of 1194 suites at 12:00:** five failed for real. Alien and pirate are balanced again, and those that hit by luck are played 40 times instead of ten, so that chance no longer decides.

**Next:** the index page for items and abilities (30), then the 13 designed items and abilities and a new Overtime after the [film study](../VFX_WORKFLOW.md#rounds-after-the-first-version). Then look at houses and a large group of monsters in Studio.

**Waiting for Thac**

- Whether the three files of 1 January, 23:25 (Release/New: Tutorial, Capsule Run, Lobby) are published. They belong together. Afterwards the servers are restarted. Thac has not said so yet
- Two real accounts: the trips between the places, coming back into a second run, a real purchase and a real gift, Quick shift, Monster shift
- A real phone and a real controller
- The key for the word count, see [current state](CURRENT_STATE.md#where-things-are)
- A verdict on the lobby, and marks for anything in the [ratings](../RATINGS.md)

**Pictures:** the weekly allowance of Antigravity is used up until about 6 January 2027. Until then they come from ElevenLabs, then Codex.

**Private:** the extras, the chapters of the story and the word pairs lie only in assets/.local/Lore on Thac's computer, without a backup. Nothing of their content may get into code, docs, commit messages or file names.

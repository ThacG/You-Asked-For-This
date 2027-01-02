# Agent handover

Codex and Claude Code alternate on this repository. When one reaches its usage limit, the other continues. [AGENTS.md](../../AGENTS.md) governs both. Keep only the latest session here and move lasting evidence to [current state](CURRENT_STATE.md). Where code, lab places and model scripts are, and the Studio traps, stands [there too](CURRENT_STATE.md#where-things-are).

## Taking over

1. Read AGENTS.md, this page and [current state](CURRENT_STATE.md). Check Git status, branch and recent commits. Treat uncommitted files as the other agent's work until shown otherwise.
2. Verify the claims you depend on. Check for existing output before any generation. Look in the Asset Studio Library, its assets folder and the ignored assets/.local folder.
3. List Studio instances and pin the intended one by ID. Session IDs change on restart.
4. If the other agent is still working, follow [working together](TEAMWORK.md). Only one agent at a time uses Studio, Blender or an Asset Studio build, or edits the main folder.

## Handing over

Update the section below before stopping and after each milestone, since a limit can arrive without warning. Record what is verified, what is only assumed, the next step, anything waiting on Thac or Mint, and local files outside Git. Leave uncommitted work described here. Name the agent in the commit trailer. Never record keys, tokens or session IDs.

## Latest session · 3 January 2027, about 01:00 · Claude Code

**The [big update](../plans/BIG_UPDATE.md) has run around the clock since 2 January, 01:35, on Thac's word.** It ends with `/stop`. Up to five helpers work beside the lead, each in a worktree of its own, and everything is merged into feature/doubleg-development-pipeline. Studio, Blender and the main folder belong to the lead. Codex runs one job at a time. Nothing of these two days is online.

**Thac publishes nothing and plays no test with two people until they hear that everything is finished.** Uploads of sound packs by hand are the exception.

| Work | State |
| --- | --- |
| Points 1 to 14, 16, 17, 21 to 26, 28, 29 | Done. What was not seen in Studio stands behind each point of the list. 13 needs a new Capsule Run file |
| 15, word pairs | Rules, code and pictures done. Pictures not uploaded, none played in Studio. Content is private |
| 18, items and abilities | All 30 built, seen and rated 8.6 to 9.1. Overtime was made again (9.1). Tested against each other, twelve faults fixed. Their sounds are in (packs 15 and 16) |
| 30, rarity, limits, quests, finds | Built and tested without Studio. Quests and found copies not yet seen there |
| 19, huge monsters | All ten finished, wait for their upload |
| 20, new places | Zoo (8.7), cruise ship (8.8) and theme park (9.0) finished, each tried by one player. They wait for their uploads |
| 27, modes | Quick shift, Monster shift and all ten chapters of the story tried by one player. Story not rated |
| 31 to 36, from players | Built: run screen, training inside the real run, floating signs, see-through prompts, screen editor for computer and console, loot with habits of its own. The run screen (9.1), vote, pay slip (9.0) and excuse form (8.9) are rated. **The looks of the rest are being checked in Studio now** |
| Nothing jerks | Whatever carries a player is placed before the camera in each frame, and what the server moves in steps glides. Rules in [adding content](../ADDING_CONTENT.md#anything-that-moves) |
| Whoever trips | Falls over, bounces, sees stars and gets up again (src/run/client/Flop.luau). Giants stagger |
| Sounds | Packs 1 to 16 are uploaded and booked. **Pack17** (theme park) and **Pack18** (loot and others) are for Thac to upload |

**Held back outside Studio:** zoo, cruise ship, theme park, their eighteen items and the ten huge monsters. `Unfinished.luau` and `scripts/publish/waiting.py` hold them until their models are uploaded.

**Next**

1. Finish the look at points 32 to 36 in Studio, and rate what has no mark yet
2. See quests, found copies and the habits of loot in Studio
3. Walk the remaining houses, and try a large group of monsters upstairs
4. Rate the chapters of the story
5. Upload models and pictures, book packs 17 and 18, and make the three release files again. The Tutorial is now made from the Capsule Run file

**Waiting for Thac**

- Upload Pack17 and Pack18 from Downloads/DoubleG Upload
- When everything is finished: publish the new files, then restart the servers. Whether the three files of 1 January, 23:25 went online was never said
- After that, two real accounts: the trips between the places, coming back into a second run, a real purchase and a real gift, Quick shift, Monster shift
- A real phone and a real controller
- The key for the word count, see [current state](CURRENT_STATE.md#where-things-are)
- A verdict on the lobby, and marks for anything in the [ratings](../RATINGS.md)

**Pictures:** the weekly allowance of Antigravity is used up until about 6 January 2027. Until then they come from ElevenLabs, then Codex.

**Private:** the extras, the chapters of the story and the word pairs lie only in assets/.local/Lore on Thac's computer, without a backup. Nothing of their content may get into code, docs, commit messages or file names.

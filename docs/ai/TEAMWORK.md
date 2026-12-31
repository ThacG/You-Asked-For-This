# Claude Code and Codex at the same time

Thac set these rules on 30 December 2026. Claude Code is the primary developer, and Codex helps with large tasks so that its usage lasts. The approvals in [AGENTS.md](../../AGENTS.md) stay as they are: merging to main, uploads, publishing and anything paid still need a yes.

## Rules for using Codex

| Rule | What it means |
| --- | --- |
| One at a time | At most one Codex run is active. Look for a running one before starting the next. |
| Medium reasoning | The default for gpt-6.3-astra. High is only for genuinely complex problems, such as a new engine or a bug nobody could explain. |
| Standard speed | `service_tier="default"`, never fast mode. |
| Large, independent tasks only | A task is worth handing over when it would take the lead long, has clear limits and touches none of the lead's files. |
| Not for Codex | Trivial fixes, documentation, routine testing, and anything that has to be seen in Studio. |
| One session for related work | Put related tasks into one brief. Continue that session for corrections instead of starting a new one. |
| Little context | Name the few files and sections it has to read. Paste the interface it needs instead of sending it through the whole project. |
| No pictures in parallel | One picture after another, in one session. |
| Usage first | Run `python scripts/codex_usage.py` before every job. When little is left, wait or do it yourself. |
| 20% stay for sounds | Codex rates sounds, effects and music with `python scripts/quality/judge.py <names>`, about 1% for three. scripts/codex_job.sh does not start a job below 30% and stops it at 20%. Antigravity is the fallback. |
| After a reset | Stopped work may be picked up again automatically, one job at a time, after checking the usage. |

Quality and checks stay the same for everything Codex makes. Its models go through the same [quality gate](../QUALITY_GATE.md) with the same triangle limits, and the lead gives the marks. The same goes for its pictures: a job that builds something names a concept picture that has passed, and a picture that fails goes back to Codex with what is weak and what has to change.

## Who does what

The agent Thac is talking to is the **lead**, normally Claude Code. It does most of the work, writes the briefs, checks the results and merges them. The other one is the **helper**.

| | Lead | Helper |
| --- | --- | --- |
| Folder | The normal repository folder | Its own worktree beside it, `You-Asked-For-This-codex` |
| Branch | The current feature branch | One branch for each job, such as `feature/backrooms` |
| Studio, Blender, Asset Studio | Yes, one user at a time | No, unless the lead hands one over for the job |
| Files | Everything else | Only the files named in the brief |
| Handover and other docs in docs/ai | Yes | No, it reports to the lead instead |

Good jobs for the helper: a whole set of models for a place, a large rule system with its tests, or a new module that nothing uses yet.

## How a job runs

1. **Check.** See that no Codex run is active and how much usage is left.
2. **Brief.** One text file with the goal, the files it may touch, the few it has to read, the interfaces to keep, how to test, and what done means. The helper has not seen the conversation.
3. **Start it** from the lead, without a window, and keep working meanwhile:

   ```sh
   sh scripts/codex_job.sh <worktree> <brief.txt> <folder for log and reply>
   ```

   The script refuses a second run, checks the usage, sets medium reasoning and standard speed, copies the newest committed rules into the worktree, and keeps Codex away from Thac's connected accounts, such as mail. Commit new rules before starting a job. Name files and folders in the brief, never "your connected tools". An Asset Studio build uses the same subscription and counts as a run.
4. **At the usage limit,** its files stay in the worktree. Note the reset time and the session number from the top of the log. After the reset, run the script again with a short brief and the session number at the end.
5. **Review.** The lead reads the whole diff, runs every suite itself and tries it in Studio. A helper's "it passes" is not evidence.
6. **Merge.** The helper cannot commit, because its sandbox may not write to the shared Git folder. The lead copies the checked files over, commits them and names both agents. Then it brings the worktree's branch up to date for the next job.

## Studio Mode

A team of Claude agents in one Claude Code session, switched on by Thac with `/studio`. Everything on this page about folders, one user at a time, briefs and merging applies to it too. Differences:

- The session Thac talks to is the lead. Its workers are Claude agents and work in the same folder on files that a task gives them, or in their own worktree.
- Codex is used in every run whenever it has usage left (Thac, 31 December 2026). The rules above stay: one job at a time, and the last 20% for rating sounds.
- "Ready" lines in [tasks](TASKS.md) are the approved backlog of `/studio start` and `/studio sprint`. Blocked and paused ones need Thac to name them. So keep the Status column right.
- Codex, when it takes over: a Studio run only lives in a Claude session. Its results are in the files and in the [handover](HANDOVER.md), as always.

## Tests without Studio

```sh
sh scripts/luau/test.sh              # every rule suite side by side, about half a minute
sh scripts/luau/test.sh run shop     # only these
```

It needs [Lune](https://github.com/lune-org/lune). The program is in assets/.local/tools, outside Git. In a worktree, set LUNE to its full path. Random numbers come out exactly as in Studio, so a seed shows the same map in both. Only Studio can judge parts, players, looks and speed.

# Claude Code and Codex at the same time

Thac asked for this on 30 December 2026 and allows full use of the ChatGPT plan for it. It does not change the approvals in [AGENTS.md](../../AGENTS.md): merging to main, uploads, publishing and anything paid still need a yes.

## Who does what

The agent Thac is talking to is the **lead**. It writes the briefs, checks the results and merges them. The other one is the **helper**.

| | Lead | Helper |
| --- | --- | --- |
| Folder | The normal repository folder | Its own worktree beside it, `You-Asked-For-This-codex` |
| Branch | The current feature branch | One branch for each job, such as `feature/backrooms` |
| Studio, Blender, Asset Studio | Yes, one user at a time | No, unless the lead hands one over for the job |
| Files | Everything else | Only the files named in the brief |
| Handover and other docs in docs/ai | Yes | No, it reports to the lead instead |

Good jobs for the helper: concept pictures, pure rules with tests, new modules that nothing uses yet, reviews of a finished change. Bad jobs: anything that has to be seen in Studio, or that touches the same files as the lead.

## How a job runs

1. **Brief.** One text file with the goal, the files it may touch, the interfaces to keep, how to test, and what done means. The helper has not seen the conversation.
2. **Start it** from the lead, without a window, and keep working meanwhile:

   ```sh
   codex exec -C <worktree> -s workspace-write -c 'mcp_servers.Roblox_Studio.enabled=false' -o reply.txt - < brief.txt > job.log
   ```

   Pictures are quick at low effort and can run five at a time. Code runs at high effort, two jobs at most.
3. **Check.** The lead reads the whole diff, runs every suite itself and tries it in Studio. A helper's "it passes" is not evidence.
4. **Merge.** The helper cannot commit, because its sandbox may not write to the shared Git folder. The lead copies the checked files over, commits them and names both agents. Then it brings the worktree's branch up to date for the next job.

## Tests without Studio

```sh
sh scripts/luau/test.sh              # every rule suite side by side, about half a minute
sh scripts/luau/test.sh run shop     # only these
```

It needs [Lune](https://github.com/lune-org/lune). The program is in assets/.local/tools, outside Git. In a worktree, set LUNE to its full path. Random numbers come out exactly as in Studio, so a seed shows the same map in both. Only Studio can judge parts, players, looks and speed.

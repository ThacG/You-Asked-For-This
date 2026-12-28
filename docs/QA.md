# Release rehearsal

1. Use a fresh build reference for each revision. Record the tested commit and client count.
2. Try solo, then multiple clients. Trigger the same bird twice. No duplicate completion.
3. Check keyboard and touch. Verify a distant player cannot trigger progress.
4. Run into red both ways. Fall off, disconnect and respawn during the return.
5. Verify the deadline wins a tie. Reset twice and check for leftover birds and prompts.
6. Save evidence in Echo against the tested build. A review decision never publishes to Roblox.

## Private elevator rehearsal

Use the [lab instructions](../tests/elevator/README.md). Run the existing contract tests and build the default Rojo project independently. Check that no test scripts or test assets appear there. Parse changed Luau, run available static analysis and inspect Output in both client and server.

| Case | Expected evidence |
| --- | --- |
| Remote or invalid actor | A distant, dead or stale character request fails without changing the doors. |
| R15 contact | A real prompt press plays the 42-frame clip. The hand approaches button 4, the cap depresses, the signal travels and the display switches to 05. |
| Two clients | Trigger together and during cooldown. There is one acceptance and one door cycle. Both nearby viewers see the same reveal. Repeat with the second actor. |
| Abort | Walk away, disconnect or respawn before contact and during opening. The prompt recovers, doors close and local signal folders disappear. |
| Visual interruption | Stop the track. No marker grants authority. The server timer and cancellation rules still work. |
| Mobile and cost | Check touch, narrow camera, the reduced-effects setting, streaming and low-end profiling. Compare memory, events, instances and particles before and after repeated cycles. |

Record test mode, device, actual client count, failure details, captures and untested cases. A duplicate request from one player exercises the lock only. It cannot establish cross-client replication.
